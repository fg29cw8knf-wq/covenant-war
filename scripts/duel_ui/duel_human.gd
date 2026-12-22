class_name DuelHuman
extends RefCounted
## Connects the duel rules to the player's taps on the Duel screen. Each
## request puts the screen into an input mode and waits for `responded`.

signal responded(value)

var screen = null   # DuelScreen


func choose_action(game: DuelGame, pi: int) -> Dictionary:
	if screen.tutor != null:
		await screen.tutor.at_main()   # the tutorial's next lesson, before the player can act
		await screen.lessons_at_main()   # and anything new on the table (an Ascension)
		# with phases on, the tutorial asks for something the turn's phase
		# doesn't allow yet (an attack in the Main, a Rite after the Clash):
		# the turn moves on by itself (Bram's lessons were written before the
		# phases; with them off, phase_problem never objects and this is skipped)
		var kind := tutor_step_kind(game, pi, screen.tutor._current_do())
		if DuelRules.phases and kind != "" and game.phase_problem(kind) != "" and game.next_phase(pi) != "end":
			return {"type": "next"}
	screen.begin_main()
	var r = await responded
	return r


## The kind of action a tutorial step asks for ("" when it isn't one that
## has a phase): an attack for a Totem, move or target step, a card's play
## for a card step.
static func tutor_step_kind(game: DuelGame, pi: int, step: Dictionary) -> String:
	if step.is_empty():
		return ""
	var d := String(step.get("do", ""))
	var want := d.get_slice(":", 0)
	match want:
		"totem", "move", "target":
			return "attack"
		"card":
			var id := d.get_slice(":", 1) if d.contains(":") else ""
			for c in game.players[pi].hand:
				if (c as DuelCard).id == id:
					if c.kind() == "totem":
						return "call" if c.is_basic_totem() else "ascend"
					return c.kind()
		"slot":
			return "call"
	return ""


## An answer on the rival's turn (Phase A): the Respond strip, with the
## answers in hand; null lets the action be.
func choose_response(_game: DuelGame, _pi: int, event: Dictionary, cards: Array) -> DuelCard:
	if not screen.wants_respond(event, cards):
		return null
	screen.begin_respond(event, cards)
	var r = await responded
	return r if r is DuelCard else null   # (anything else, a turn ended from outside, lets it be)


func choose_cards(_game: DuelGame, _pi: int, prompt: String, cards: Array, min_n: int, max_n: int, context: Dictionary) -> Array:
	screen.begin_pick_cards(prompt, cards, min_n, max_n, context)
	var r = await responded
	return r


func choose_totems(_game: DuelGame, _pi: int, prompt: String, totems: Array, min_n: int, max_n: int) -> Array:
	screen.begin_pick_cards(prompt, totems, min_n, max_n, {})
	var r = await responded
	return r


func choose_slot(_game: DuelGame, _pi: int, prompt: String, slots: Array, context: Dictionary) -> int:
	screen.begin_pick_slot(prompt, slots, context)
	var r = await responded
	return r


func choose_reroll(_game: DuelGame, _pi: int, info: Dictionary) -> bool:
	screen.begin_reroll(info)
	var r = await responded
	return r


func choose_scry(_game: DuelGame, _pi: int, card: DuelCard) -> bool:
	screen.begin_scry(card)
	var r = await responded
	return r


## The computer duellist, slowed down so a person can follow what it does.
## (4 November, Gary: "Battle needs to go a little faster": its thinking
## pauses are about half what they were, in the duel's own seconds, which
## pause() divides by the battle speed; and it takes no time at all to end
## its turn or move the turn on, which it used to think about for half a
## second as if it were a play.)
class Paced:
	extends RefCounted
	var ai: DuelAI
	var screen = null

	const THINK_ACTION := 0.25     # before each play of its turn (was 0.5)
	const THINK_RESPONSE := 0.35   # before an answer on your turn (was 0.6)
	const THINK_CARDS := 0.2       # picking cards or Totems for a Rite's choice (was 0.4)
	const THINK_SLOT := 0.15       # picking a slot, or whether to reroll (was 0.3)
	const THINK_END := 0.0         # ending its turn, or moving the turn on (was 0.5)

	func _init(difficulty: float = 1.0) -> void:
		ai = DuelAI.new(difficulty)

	func _pause(sec: float) -> void:
		if screen != null and sec > 0.0:
			await screen.pause(sec)

	func choose_action(game: DuelGame, pi: int) -> Dictionary:
		# (the choice itself is instant: it's made first, so ending the turn
		# can go straight through while a play still looks thought about)
		var a := ai.choose_action(game, pi)
		var ending: bool = a.get("type", "") in ["end", "next"]
		await _pause(THINK_END if ending else THINK_ACTION)
		if screen != null and not ending:
			await screen.preview_ai_action(pi, a)
		return a

	func choose_response(game: DuelGame, pi: int, event: Dictionary, cards: Array) -> DuelCard:
		var c := ai.choose_response(game, pi, event, cards)
		if c != null:
			await _pause(THINK_RESPONSE)
			if screen != null:
				await screen.preview_ai_action(pi, {"type": "answer", "card": c})
		return c

	func choose_cards(game: DuelGame, pi: int, prompt: String, cards: Array, min_n: int, max_n: int, context: Dictionary) -> Array:
		await _pause(THINK_CARDS)
		return ai.choose_cards(game, pi, prompt, cards, min_n, max_n, context)

	func choose_totems(game: DuelGame, pi: int, prompt: String, totems: Array, min_n: int, max_n: int) -> Array:
		await _pause(THINK_CARDS)
		return ai.choose_totems(game, pi, prompt, totems, min_n, max_n)

	func choose_slot(game: DuelGame, pi: int, prompt: String, slots: Array, context: Dictionary) -> int:
		await _pause(THINK_SLOT)
		return ai.choose_slot(game, pi, prompt, slots, context)

	func choose_reroll(game: DuelGame, pi: int, info: Dictionary) -> bool:
		await _pause(THINK_SLOT)
		return ai.choose_reroll(game, pi, info)

	func choose_scry(game: DuelGame, pi: int, card: DuelCard) -> bool:
		return ai.choose_scry(game, pi, card)


## A tutorial rival: plays the turns it's given, in order, then falls back to
## the computer duellist. Each turn is a list of actions by card id:
##   {"type": "call", "card": "cinderpup", "slot": "mirror"}      (mirror = across from the player's Totem)
##   {"type": "attack", "attacker": "cinderpup", "move": 1, "target": "brookfin" | "life", "roll": 12}
##   {"type": "rite", "card": "firebrand", "target": "brookfin"}
## A step that can't be done (the card isn't in hand, say) is skipped.
class Scripted:
	extends Paced
	var turns: Array = []
	var _queue: Array = []
	var _turn_seen := -1
	var _scripted := 0

	func _init(script_turns: Array, difficulty: float = 0.25) -> void:
		super(difficulty)
		turns = script_turns

	func choose_action(game: DuelGame, pi: int) -> Dictionary:
		if game.turn != _turn_seen:
			_turn_seen = game.turn
			_queue = (turns[_scripted] as Array).duplicate() if _scripted < turns.size() else []
			_scripted += 1
		if _scripted > turns.size():
			return await super.choose_action(game, pi)
		while not _queue.is_empty():
			var a := _resolve(game, pi, _queue[0])
			if DuelRules.phases and not a.is_empty() and game.phase_problem(String(a.type)) != "":
				# (phases on) a step for a later phase (an attack while the turn
				# is in its Main): the turn moves on to it, the step kept; with
				# no later phase to come, the step can't be done this turn. With
				# phases off every step is done in the order written.
				if game.next_phase(pi) != "end":
					await _pause(THINK_END)
					return {"type": "next"}
				_queue.pop_front()
				continue
			_queue.pop_front()
			if a.is_empty() or game.action_problem(pi, a) != "":
				continue
			if a.has("_roll"):
				(game.forced_rolls[pi] as Array).append(int(a._roll))   # the Fate roll this lesson needs
				a.erase("_roll")
			await _pause(THINK_ACTION)
			if screen != null:
				await screen.preview_ai_action(pi, a)
			return a
		# a story rule may still owe an attack (Showboat): make it before ending
		var owed := game.showboat_attack(pi)
		if not owed.is_empty():
			if DuelRules.phases and game.phase != "clash":
				return {"type": "next"}   # (on to the Clash, where the attack is owed)
			await _pause(THINK_ACTION)
			if screen != null:
				await screen.preview_ai_action(pi, owed)
			return owed
		await _pause(THINK_END)
		return {"type": "end"}

	static func _resolve(game: DuelGame, pi: int, step: Dictionary) -> Dictionary:
		var me: DuelPlayer = game.players[pi]
		var foe: DuelPlayer = game.players[1 - pi]
		match String(step.get("type", "")):
			"call":
				var c := _in_hand(me, String(step.card))
				if c == null:
					return {}
				var slot := -1
				# (22 December: a place named by its number, if it's empty: the
				# White Sky's first call, across from the Warg)
				if step.get("slot") is int and int(step.slot) >= 0 and int(step.slot) < me.slots.size() and me.slots[int(step.slot)] == null:
					slot = int(step.slot)
				elif String(step.get("slot", "")) == "mirror":
					for t in foe.totems():
						if me.slots[t.slot] == null:
							slot = t.slot
							break
				if slot < 0:
					slot = me.empty_slots()[0] if not me.empty_slots().is_empty() else -1
				return {"type": "call", "card": c, "slot": slot}
			"attack":
				var att := _totem(me, String(step.attacker))
				if att == null:
					return {}
				var tg = DuelGame.LIFE if String(step.target) == "life" else _totem(foe, String(step.target))
				if tg == null:
					return {}
				var act := {"type": "attack", "attacker": att, "move": int(step.get("move", 0)), "target": tg}
				if step.has("roll"):
					act["_roll"] = int(step.roll)
				return act
			"rite":
				var c := _in_hand(me, String(step.card))
				if c == null:
					return {}
				var a := {"type": "rite", "card": c}
				if step.has("target"):
					var tg = _totem(foe, String(step.target))
					if tg == null:
						tg = _totem(me, String(step.target))
					if tg == null:
						return {}
					a["target"] = tg
				return a
		return {}

	static func _in_hand(p: DuelPlayer, id: String) -> DuelCard:
		for c in p.hand:
			if c.id == id:
				return c
		return null

	static func _totem(p: DuelPlayer, id: String) -> DuelTotem:
		for t in p.totems():
			if t.id() == id:
				return t
		return null

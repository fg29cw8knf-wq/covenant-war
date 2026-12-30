extends Node
## (29 December, Gary: "Bram says about a totem only reaches the duelist but it's
## not true as some attacks can attack the duelist directly even if they have
## totems on the board".) Every rule anyone teaches, held to the engine that
## plays the duels. Each is [words that have to be in the story still, what the
## engine says of them]; one whose words have gone is a fault too, so a line
## can't be changed without what it says being looked at again.
##   godot --headless --path . res://tests/rules_said_test.tscn -- [plant]
## Ends "RULES SAID: ok" or the faults.

var g: DuelGame
var src := ""
var faults: Array = []


func _ready() -> void:
	for d in ["res://scripts/world/areas", "res://scripts/duel_ui", "res://scripts/ui", "res://scripts/story"]:
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".gd"):
				src += FileAccess.get_file_as_string(d + "/" + f)
	g = DuelGame.new()
	g.setup(["emberstorm", "tidegrove"], ["A", "B"], [DuelAI.new(1.0, 1), DuelAI.new(1.0, 2)], [], 7)
	g.turn = 5
	var rules := [
		["with that place empty, a Totem can go straight for the duellist", _empty_place()],
		["most blows stop at it. Some Totems can go over it or under it, and their cards say so", _past_a_totem()],
		["The wall takes the next fifty damage", _bulwark()],
		["One attack a turn from each Totem", _one_attack()],
		["Nobody attacks on a duel's first turn", _first_turn()],
		["Five to start, and one more every turn", "" if DuelRules.start_hand == 5 else "a hand is %d to start" % DuelRules.start_hand],
		["does half as much again", "" if is_equal_approx(DuelRules.weakness_mult, 1.5) else "weakness is %.2f" % DuelRules.weakness_mult],
		["a proper one is sixty", "" if DuelRules.deck_size == 60 else "a deck is %d" % DuelRules.deck_size],
		["four of any Spark or Glimmer card, two of a Crystal, and one of anything rarer", "" if DuelCards.TIER_MAX_COPIES == [0, 4, 4, 2, 1, 1, 1, 1] else "a deck can hold %s" % str(DuelCards.TIER_MAX_COPIES)],
		["The cards you can only have one of are always somewhere in the top half", _rarest_in_the_top_half()],
		["Only a Guardian stops it", _guardian_stops_burrow()],
	]
	if "plant" in OS.get_cmdline_user_args():
		rules.append(["PLANTED", _said_wrong()])
	var bad := 0
	for r: Array in rules:
		if r[0] != "PLANTED" and not src.contains(String(r[0])):
			faults.append("nobody says \"%s\" any more: look at what's said in its place, and change this test" % r[0])
		elif r[1] != "":
			if r[0] == "PLANTED":
				bad += 1
			else:
				faults.append("\"%s\" isn't so: %s" % [r[0], r[1]])
	if "plant" in OS.get_cmdline_user_args():
		print("PLANTED: found %d of 1" % bad)
		if bad != 1:
			faults.append("PLANTED and missed: a Totem only ever reaches the duellist past an empty place")
	print("RULES SAID: ", "ok (%d rules)" % rules.size() if faults.is_empty() else "%d faults" % faults.size())
	for f in faults:
		print("  FAULT ", f)
	get_tree().quit()


func _rarest_in_the_top_half() -> String:
	for i in 60:
		var d := DuelGame.new()
		d.setup(["emberstorm", "tidegrove"], ["A", "B"], [DuelAI.new(1.0, 1), DuelAI.new(1.0, 2)], [], 100 + i)
		for p in d.players:
			if p.deck.size() != 60:
				return "a deck came with %d cards" % p.deck.size()
			for k in p.deck.size():
				if int((p.deck[k] as DuelCard).def.get("tier", 1)) >= 4 and k < 30:
					return "it was %d cards down" % (60 - k)
	return ""


func _stand(id: String, side: int, slot: int) -> DuelTotem:
	var t := g._new_totem(DuelCard.new(9000 + side * 10 + slot, id, side), side, slot, 1)
	g.players[side].slots[slot] = t
	return t


func _clear() -> void:
	for s in 2:
		g.players[s].slots = [null, null, null]


func _empty_place() -> String:
	_clear()
	var t := _stand("brookfin", 0, 1)
	_stand("cinderpup", 1, 0)
	return "" if g.can_hit_life(0, t) else "an empty place opposite doesn't let Brookfin through"


## Every Totem there is, with a plain one across from it: which get past, and does
## each one's card say so?
func _past_a_totem() -> String:
	var past: Array = []
	for id: String in DuelCards.CARDS:
		var d: Dictionary = DuelCards.CARDS[id]
		if d.kind != "totem":
			continue
		_clear()
		var t := _stand(id, 0, 1)
		_stand("cinderpup", 1, 1)
		if g.can_hit_life(0, t):
			past.append(id)
			var says := (DuelCards.card_text(id) + " " + " ".join((d.get("keywords", []) as Array).map(func(k) -> String: return DuelCards.keyword_text(String(k), d)))).to_lower()
			if not (says.contains("life") or says.contains("duellist") or says.contains("burrow")):
				return "%s gets past a Totem and its card doesn't say so" % d.name
	var all := DuelCards.CARDS.values().filter(func(x) -> bool: return x.kind == "totem").size()
	if past.is_empty():
		return "nothing gets past a Totem"
	if past.size() * 3 > all:
		return "%d of %d get past: that's not a few" % [past.size(), all]
	return ""


func _guardian_stops_burrow() -> String:
	_clear()
	var t := _stand("burrowmole", 0, 1)
	var guard := ""
	for id: String in DuelCards.CARDS:
		if DuelCards.CARDS[id].kind == "totem" and "guardian" in DuelCards.CARDS[id].get("keywords", []):
			guard = id
			break
	_stand(guard, 1, 0)
	return "" if not g.can_hit_life(0, t) else "a Burrower goes under %s" % guard


func _bulwark() -> String:
	var e: Array = DuelCards.CARDS.bulwark.effects
	return "" if int(e[0].amount) == 50 and String(e[0].op) == "shield" else "a Bulwark is %s" % str(e)


func _one_attack() -> String:
	_clear()
	var t := _stand("brookfin", 0, 1)
	if g.ready_problem(0, t) != "":
		return "Brookfin can't attack at all: " + g.ready_problem(0, t)
	t.attacked = true
	return "" if g.ready_problem(0, t) != "" else "a Totem may attack twice"


func _first_turn() -> String:
	_clear()
	var t := _stand("brookfin", 0, 1)
	var was := g.turn
	g.turn = 1
	var said := g.ready_problem(0, t)
	g.turn = was
	return "" if said != "" else "it can attack on turn 1"


## What Bram said until today, for `plant`: it has to come out false.
func _said_wrong() -> String:
	_clear()
	var t := _stand("burrowmole", 0, 1)
	_stand("cinderpup", 1, 1)
	return "a Burrower reaches past a Totem" if g.can_hit_life(0, t) else ""

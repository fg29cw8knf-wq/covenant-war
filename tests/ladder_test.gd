extends Node
## The afternoon's games as they stand since 16 December (Gary: "you only have
## one totem for a while might be boring", "those you face only have 1 card",
## "the battle explanations aren't good enough"; the story critic's 1, 2, 6,
## 7, 9, 24, 26 to 29, 31 and 33, his "implement all of the suggestions"):
## two Totems a side, Tam's River Hound held in his hand until she's wanted,
## fewer rules switched on in the two friendly games, the Salamander into the
## deck in place of a card of the player's choosing, the Lantern lesson's
## second and third turns the other way round, what a duellist's Guard took
## off a blow passed to the screen, and "will remember that" kept for what
## was chosen.
##
##   godot --headless --path . res://tests/ladder_test.tscn

var _fails := 0
var _hits: Array = []


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		print("ladder_test: FAIL ", what)


## (the rules engine's presenter: only what this test listens for)
func fx_life_hit(pi: int, amount: int, info: Dictionary) -> void:
	_hits.append([pi, amount, info])


func _ready() -> void:
	var A: GDScript = load("res://scripts/world/areas/ashford.gd")
	Game.new_game("Rowan", "tidegrove")
	Game.v2.deck = []   # (no deck of his own yet: the afternoon's, as it's measured)
	# ---- the specs
	var tam: Dictionary = A.duel_spec({"id": "tam_friendly"})
	var nell: Dictionary = A.duel_spec({"id": "nell_friendly"})
	for sp in [tam, nell]:
		_expect((sp.get("synergy", []) as Array).has("side") and not (sp.synergy as Array).has("kin") and not (sp.synergy as Array).has("grace") and not (sp.synergy as Array).has("chain"),
			"a friendly game keeps side by side and leaves families, the gods' grace and chains for later")
		_expect(bool(sp.get("no_comeback", false)), "and Rallying Light")
	var mine: Array = tam.decks[0]
	_expect(mine.size() == 12 and mine[0] == "brookfin" and mine[1] == "hearth_salamander", "the player's two Totems are dealt first (%s, %s)" % [mine[0], mine[1]])
	_expect((tam.decks[1] as Array).slice(0, 2) == ["pebblit", "river_hound"], "Tam's Pebblit and River Hound are in his opening hand")
	# (18 December, the evening review's 6: 55 Life to the player's 40, his Hound on 50 Health)
	_expect((tam.holds as Array)[1].has("river_hound") and (tam.lives as Array)[1] == 55 and (tam.lives as Array)[0] == 40, "he holds the Hound, on 55 Life to the player's 40 (%s)" % [tam.lives])
	_expect(int(((tam.get("hp_mods", [{}, {}]) as Array)[1] as Dictionary).get("river_hound", 0)) == -50, "his Hound has 50 Health in his game")
	# (18 December, the evening review's 7: his line when he wins on the
	# clock, the duel screen's duel_end_clock; by blows, the Hound's)
	var tam_lose: Array = (A.call("_tam_game") as Array)[0].get("lose", [])
	var clock_ok := tam_lose.size() == 1 and String(tam_lose[0].get("if", "")) == "duel_end_clock" \
		and String(((tam_lose[0].then as Array)[0] as Dictionary).say) == "Slow gets there, Sprout. Ask my wheel." \
		and String((((tam_lose[0] as Dictionary)["else"] as Array)[0] as Dictionary).say).begins_with("Forty years of mornings")
	_expect(clock_ok, "Tam wins on the clock with 'Slow gets there', by blows with the Hound's line")
	_expect(bool(tam.get("gentle_deck", false)) and not bool(tam.get("friendly", false)), "his game has the gentle empty deck, and only that")
	_expect((nell.decks[1] as Array).count("mossling") == 1 and (nell.decks[1] as Array)[0] == "shellguard", "Nell has her Shellguard and a Mossling")
	_expect((nell.get("lesson_skip", []) as Array).has("ward_spring"), "Bram's memory of a Ward springing is left to Nell in her game")
	_expect(DuelSkills.skill_name("loyal_hound") == "Won't Let Go", "Tam's skill is Won't Let Go (%s)" % DuelSkills.skill_name("loyal_hound"))
	# ---- the Hound, held
	var g := DuelGame.new()
	g.stacked = [true, true]
	g.setup([mine.duplicate(), (tam.decks[1] as Array).duplicate()], ["Rowan", "Tam"], [DuelAI.new(0.3), DuelAI.new(0.65)],
		[Lore.new_profile("Rowan"), Lore.new_profile("Tam")], 7)
	g.start_life = 60
	g.start_lives = [60, 70]
	g.holds = (tam.holds as Array).duplicate(true)
	g.presenter = self
	var t: DuelPlayer = g.players[1]
	# (the hand as dealt: the first five of his deck)
	if t.hand.is_empty():
		for id in (tam.decks[1] as Array).slice(0, 5):
			t.hand.append(g._new_card(String(id), 1))
	t.life = 70
	t.essence = 3
	t.essence_max = 3
	var hound: DuelCard = null
	var peb: DuelCard = null
	for c in t.hand:
		if c.id == "river_hound":
			hound = c
		elif c.id == "pebblit":
			peb = c
	_expect(hound != null and peb != null, "both are in his hand")
	if hound != null and peb != null:
		_expect(g.held(1, hound), "with the Pebblit still to call, the Hound is held")
		_expect(not g.held(1, peb), "the Pebblit isn't")
		t.hand.erase(peb)
		_expect(not g.held(1, hound), "with nothing else of his to stand, she's called")
		t.hand.append(peb)
		t.life = 44
		_expect(not g.held(1, hound), "and under 45 Life she's called anyway")
		t.life = 70
	# ---- what Guard took off a blow
	var gd: int = t.guard()
	await g._hit_life(1, 30, {})
	_expect(_hits.size() == 1 and int(_hits[0][1]) == 30 - gd, "a 30 lands as %d with Guard %d" % [30 - gd, gd])
	if not _hits.is_empty():
		_expect(gd == 0 or int((_hits[0][2] as Dictionary).get("guarded", 0)) == gd, "and the screen is told what the Guard took")
	_hits.clear()
	await g._hit_life(1, 30, {"no_guard": true})
	_expect(not _hits.is_empty() and not (_hits[0][2] as Dictionary).has("guarded"), "nothing's said of Guard where it took nothing")
	# ---- the Salamander into the deck, and the moth
	Game.give_first_deck(A.PLAYER_DECK)
	A.deck_swap("hearth_salamander", "healing_draught")
	var deck: Array = Game.v2.deck
	_expect(deck.size() == 12 and deck.has("hearth_salamander") and deck.count("healing_draught") == 2 and deck.count("essence_flask") == 4,
		"the Salamander takes a Healing Draught's place: %s" % str(deck))
	A.deck_swap("hearth_salamander", "bulwark")
	_expect((Game.v2.deck as Array).count("bulwark") == 3 and (Game.v2.deck as Array).count("hearth_salamander") == 1, "and only once")
	A.deck_swap("lantern_moth", "essence_flask")
	deck = Game.v2.deck
	_expect(deck.size() == 12 and deck.has("lantern_moth") and deck.count("essence_flask") == 3, "Tilly's moth takes a Flask's place")
	_expect(int(Game.v2.collection.get("lantern_moth", 0)) == 1 and int(Game.v2.collection.get("essence_flask", 0)) == 4, "and the Flask is still the player's")
	# ---- "will remember that", kept for what was chosen
	var told: Array = []
	Game.standing_changed.connect(func(who: String, _by: int, _why: String) -> void: told.append(who))
	var tam_was := Standing.value("tam")
	Game.set_flag("ash_tam")
	_expect(not told.has("tam") and Standing.value("tam") == tam_was + 1, "helping Tam counts, and no note's shown for it")
	Game.set_flag("ash_won_lantern")
	_expect(not told.has("corin"), "nor for a duel that can't be lost")
	Game.set_flag("ash_tilly")
	_expect(told.has("tilly"), "Tilly's, after his answer to her, is")
	# ---- the Lantern lesson
	var turns: Array = A.LESSON.turns
	var dos := func(turn: Array) -> Array:
		var out: Array = []
		for st in turn:
			if (st as Dictionary).has("do"):
				out.append(String(st["do"]))
		return out
	_expect(dos.call(turns[1]) == ["totem:brookfin", "move:1", "target:cinderpup", "card:bulwark", "target:brookfin", "end"], "turn two: Undertow, then the Bulwark (%s)" % str(dos.call(turns[1])))
	_expect(dos.call(turns[2]) == ["totem:brookfin", "move:0", "target:cinderpup", "end"], "turn three: Splash to finish (%s)" % str(dos.call(turns[2])))
	_expect(int(A.LESSON.idle_hint.turn) == turns.size() and String(A.LESSON.idle_hint.say).begins_with("("), "the last turn has the game's own hint, in brackets")
	var pup: int = DuelCards.CARDS.cinderpup.hp
	var und := int(round(30 * DuelRules.weakness_mult / 10.0)) * 10
	var spl := int(round(10 * DuelRules.weakness_mult / 10.0)) * 10
	_expect(und + spl == pup, "Undertow's %d and Splash's %d on its weakness are the Cinderpup's %d" % [und, spl, pup])
	for turn in turns:
		for st in turn:
			var say := String((st as Dictionary).get("say", ""))
			var words := say.split(" ", false).size()
			_expect(words <= 36, "no box over 36 words (%d): %s" % [words, say.left(50)])
	print("ladder_test: %s" % ("PASS" if _fails == 0 else "%d FAILED" % _fails))
	get_tree().quit(1 if _fails > 0 else 0)

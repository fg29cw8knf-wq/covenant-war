extends Node
## Corin's evening can't be missed (8 November, Gary: "You can miss talk with
## Corin by talking to Bram first in the evening. I don't want that to be
## possible: if you talk to Bram first have him say Corin was looking for you
## over by the mill"). Headless, on the green after the sunset:
##   1. (18 November, Gary: "Says about Corin at the mill before anyone has
##      even mentioned anything shouldn't come up till Bram tells you") the
##      evening's words and its arrow are Bram's, and say nothing of Corin
##      or the mill, until Bram has spoken;
##   2. Bram talked to before Corin: his lines send the player to the mill,
##      and now the words put Corin first and the arrow points down the lane
##      to him; "It's nearly midnight." isn't offered and midnight doesn't
##      start; talked to again, the short reminder, and still no midnight;
##   3. once Corin's been seen (corin_pond), Bram's hub offers "It's nearly
##      midnight." and it starts midnight.
## Every line said is printed.
##
##   godot --headless --fixed-fps 30 --path . res://tests/evening_order_test.tscn
## Ends with "EVENING ORDER: ok" or the problems.

var world: World
var problems: Array = []
var said: Array = []
var offered: Array = []
var want := ""       # the answer to pick when it's offered ("" the first)
var first: Array = []        # answers to pick before `want`, in this order, as each comes up
var asked: Array = []        # every answer picked that was wanted, in order
var first_seen := {}         # answer -> the round of choices it was first offered in ("asked:<answer>": the round it was picked)
var _round := 0
const Ashford_BAILIFFS := "Ironvault's bailiffs were on the road early today."
const Ashford_STERNE := "Is Sterne really as dangerous as people say?"
var _last := ""


var _qa = null


func _ready() -> void:
	Game.new_game("Sprout", "")
	Game.set_flag("arrived_ashford")
	for f in ["ash_started", "p1_crate_down", "corin_met", "first_deck", "ash_won_lantern", "ash_tam", "ash_tilly", "ash_nell",
			"tam_letter_seen", "ash_evening", "tilly_thanks", "has_lantern_moth",
			# (17 December, the afternoon review's 8: as a real evening starts,
			# the lanterns hung and lit, so Bram's line is the one a player hears)
			"p1_hung", "p1_lit"]:
		Game.set_flag(f)
	Game.settings["first_steps"] = 2
	world = World.new().setup("ashford", "green")
	add_child(world)
	await _frames(30)
	# (the world's staged itself by now, Ashford.before_seen: staged again here,
	# Bram was sat down on his stool a second time in front of the watch)
	# (he's walked here, in the game: he isn't stood as he was made)
	world.player_doll.snap_face((world._npc_by_id("bram").body as Node3D).global_position - world.player.global_position)
	await _frames(20)
	# (28 December: the watch from here, not over the test's own scene-shifting)
	if "qa" in OS.get_cmdline_user_args():
		_qa = preload("res://tests/qa_monitor.gd").watch(world)
	# 1. the words and the arrow
	var obj := String(Game.flag("objective", ""))
	# (17 December: the day's objective names what's left, Hob's game too,
	# after its first line: AshfordDay.day_objective)
	_expect(obj.begins_with(AshfordDay.EVENING), "the evening's objective isn't Bram's before he's spoken: %s" % obj)
	_expect(not obj.contains("Corin") and not obj.contains("mill"), "the objective speaks of Corin or the mill before anyone has")
	AshfordDay.show_way(world)
	var way_label := _way_label()
	print("  objective: ", obj.replace("\n", " / "))
	print("  arrow: ", way_label)
	_expect(not way_label.contains("Corin") and not way_label.contains("mill"), "the arrow points to Corin before anyone has spoken of him (%s)" % way_label)
	_expect(AshfordP1.meta(AshfordDay.village(world), "lane_glow") == null, "the light's at the lane's gate before Bram has spoken")
	_expect(AshfordDay.lane_wanted(), "the lane isn't open to someone who wanders down it")
	# 2. Bram first
	var bram = world._npc_by_id("bram")
	world.busy = false
	await _talk(bram)
	_expect(not Game.flag("ash_lantern_duel"), "talking to Bram before Corin started midnight")
	_expect(Game.flag("bram_sent_corin"), "Bram didn't send the player to Corin")
	_expect(not offered.has("It's nearly midnight."), "\"It's nearly midnight.\" was offered before Corin")
	_expect(said.any(func(s: String) -> bool: return s.contains("Corin came looking for you") or s.contains("Corin came by while you had the taper")), "Bram didn't say Corin was looking for them")
	_expect(said.any(func(s: String) -> bool: return s.contains("by the mill")), "Bram didn't say where Corin is")
	_expect(String(Game.flag("objective", "")).begins_with(AshfordDay.EVENING_CORIN), "the objective after Bram isn't Corin first")
	AshfordDay.show_way(world)
	AshfordDay.lane_sign(world)
	print("  after Bram, arrow: ", _way_label())
	_expect(_way_label().contains("Corin"), "the arrow doesn't point to Corin after Bram's words (%s)" % _way_label())
	_expect(AshfordP1.meta(AshfordDay.village(world), "lane_glow") != null, "no light at the lane's gate after Bram's words")
	said.clear()
	offered.clear()
	await _talk(bram)
	_expect(not Game.flag("ash_lantern_duel"), "talking to Bram again before Corin started midnight")
	_expect(said.any(func(s: String) -> bool: return s.contains("still down at the mill race")), "no reminder from Bram the second time")
	_expect(not said.any(func(s: String) -> bool: return s.contains("Corin came looking for you") or s.contains("Corin came by while you had the taper")), "Bram's first lines again the second time")
	# 3. after Corin
	Game.set_flag("corin_pond")
	AshfordDay.stage(world)
	_expect(String(Game.flag("objective", "")).begins_with(AshfordDay.EVENING), "after Corin the objective isn't Bram's")
	AshfordDay.show_way(world)
	print("  after Corin, arrow: ", _way_label())
	said.clear()
	offered.clear()
	want = "It's nearly midnight."
	# (2 January 2027, Gary's "yes for 1-7": the bailiffs and Sterne, asked about
	# here now and not at breakfast. Each comes up once the one before it's been
	# asked: the roof, then the bailiffs, then Sterne.)
	first = ["Every roof but ours.", Ashford_BAILIFFS, Ashford_STERNE]
	world.busy = false
	var go := func() -> void: await world._talk(bram)
	go.call()
	var t := 0.0
	while t < 90.0 and not Game.flag("ash_lantern_duel"):
		await get_tree().process_frame
		t += get_process_delta_time()
	_expect(asked == ["Every roof but ours.", Ashford_BAILIFFS, Ashford_STERNE, "It's nearly midnight."], "the evening's questions weren't asked in their order: %s" % [asked])
	_expect(first_seen.get(Ashford_BAILIFFS, -1) > first_seen.get("asked:Every roof but ours.", 99), "the bailiffs were offered before the roof was asked about")
	_expect(first_seen.get(Ashford_STERNE, -1) > first_seen.get("asked:" + Ashford_BAILIFFS, 99), "Sterne was offered before the bailiffs were asked about")
	for line: String in ["They're always early when a note falls due.", "They hold paper on every roof in Ashford but this one.", "Sterne doesn't raise a sword.", "Three winters on, it's cost you the roof."]:
		_expect(said.any(func(x: String) -> bool: return x.contains(line)), "Bram's \"%s\" wasn't said in the evening" % line)
	_expect(offered.has("It's nearly midnight."), "\"It's nearly midnight.\" not offered after Corin")
	_expect(Game.flag("ash_lantern_duel"), "\"It's nearly midnight.\" didn't start midnight after Corin")
	print("EVENING ORDER: ", "ok" if problems.is_empty() else "%d problems: %s" % [problems.size(), "; ".join(problems)])
	if _qa != null:
		print(_qa.summary())
	get_tree().quit(0 if problems.is_empty() else 1)


func _way_label() -> String:
	var wy = world.hud.way
	if wy == null or wy.target == Vector3.INF:
		return "(none)"
	return String(wy.label)


func _talk(n) -> void:
	await world._talk(n)
	await _frames(3)


func _process(_d: float) -> void:
	if world == null or world.hud == null:
		return
	var dlg := world.hud.dialogue
	if dlg._choices.visible:
		var opts: Array = []
		for b in dlg._choices.get_children():
			if b is Button:
				opts.append(String((b as Button).text))
		if opts.size() > 0 and opts != offered.slice(offered.size() - opts.size()):
			for o in opts:
				offered.append(o)
			print("    [", " | ".join(opts), "]")
		_round += 1
		for o: String in opts:
			if not first_seen.has(o):
				first_seen[o] = _round
		var k := -1
		# (whatever's to be asked first, in its order, as it comes up)
		for f: String in first:
			if not asked.has(f):
				k = opts.find(f)
				break
		if k < 0:
			k = opts.find(want) if want != "" else -1
		if k >= 0:
			asked.append(opts[k])
			first_seen["asked:" + String(opts[k])] = _round
		# the wanted answer, else the leave line (the last), so a hub ends
		dlg._chosen.emit(k if k >= 0 else opts.size() - 1)
	elif dlg._waiting:
		if dlg._typing:
			dlg._tap()
		var t := String(dlg._text.text)
		if t != _last:
			_last = t
			said.append(t)
			print("    ", (dlg._name.text + ": ") if dlg._name.text != "" else "", t.left(120))
		dlg._advance.emit()


func _expect(ok: bool, what: String) -> void:
	if not ok:
		problems.append(what)
		print("  PROBLEM: ", what)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame

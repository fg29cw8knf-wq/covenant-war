extends Node
## Stills of the things to do added on 17 December (the critic's night review,
## 12 to 21), each staged straight from its own routine so a drawn run takes a
## minute or two and not the whole day:
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 \
##       --fixed-fps 12 --path . res://tests/things_shot.tscn -- <dir> <which> [every=<frames>]
## which: hang (the three lanterns on the line), light (lit at sundown), names
## (the stake's board and his name cut), riddle (the barrel by Bram's stool),
## stall (holding Tam's stall, and the clap), shutter (the attic's shutter),
## cellar (the barrel moved off the marked timber).
## Headless it plays each through and says whether it finished.

var out := ""
var which := "hang"
var every := 8
var world: World
var _frame := 0
var _shots := 0
var _wait := 0
var _uses := {}
var _hold_lines := false


var _body: Node = null


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = String(args[0])
		DirAccess.make_dir_recursive_absolute(out)
	if args.size() > 1:
		which = String(args[1])
	for a in args.slice(2):
		if String(a).begins_with("every="):
			every = int(String(a).substr(6))
	Game.new_game("Rowan", "")
	Game.set_flag("arrived_ashford")
	var flags := ["ash_started", "p1_crate_down", "corin_met"]
	if which != "hang":
		flags += ["p1_hung", "first_deck", "ash_won_lantern"]
	if which in ["light", "stall"]:
		flags += ["ash_tam", "ash_tilly", "ash_nell", "tam_letter_seen"]
	if which == "stall":
		flags += ["ash_evening", "p1_lit", "tam_bread", "nell_waiting"]
	# (17 December, the critic's question 3: stills of the wall and the look
	# back as well, the two it most needed and couldn't see)
	if which in ["wall", "look_back"]:
		flags += ["ash_tam", "ash_tilly", "ash_nell", "tam_letter_seen", "ash_evening", "p1_lit", "held_stall",
			"clapped_first", "bram_sent_corin", "corin_letter", "name_cut", "corin_truth"]
	for f in flags:
		Game.set_flag(f)
	Game.set_flag("p1_stage", "done")
	Game.settings["first_steps"] = 2
	world = World.new().setup("ashford", "green")
	add_child(world)
	for k in 30:
		await get_tree().process_frame
	AshfordP1.dress(world)
	AshfordDay.stage(world)
	for k in 10:
		await get_tree().process_frame
	# (21 December) "body": the body check over it too (tests/body_check.gd:
	# hands and bodies through things and people, twisted joints), headless or
	# drawn, its findings summed up at the end: Bram's new body where his
	# hands meet things, the critic's 1
	if "body" in args:
		_body = load("res://tests/body_check.gd").watch(world, out.path_join("body"))
	var v: AshfordVillage = world.get_meta("village")
	var base := Vector3(0, v.height(0, 0), 0)
	world.busy = true
	world.cine = true
	world.hud.set_controls_visible(false)
	match which:
		"hang":
			AshfordP1.put(world, "player", base + AshfordP1.GREEN_SPOT, base)
			AshfordP1.put(world, "bram", base + Vector3(2.22, 0, 2.34), base + AshfordP1.GREEN_SPOT)
			await _frames(6)
			await AshfordP1._hang_three(world)
		"apron":
			# (18 December, the evening review's 8: That Day's end only, the
			# apron onto its peg and the old coat on, in the cellar as That Day
			# leaves it)
			var r := AshfordNight.cellar(v)
			InnRooms.inside(v)
			var lamp := r.get("lamp") as Node3D
			if lamp != null:
				lamp.visible = true
			var wall: Vector3 = r.marks_at
			AshfordP1.put(world, "bram", wall + AshfordNight.TALK_BRAM, wall + AshfordNight.TALK_PLAYER)
			AshfordP1.put(world, "player", wall + AshfordNight.TALK_PLAYER, wall + AshfordNight.TALK_BRAM)
			Cine.shot(world, wall + AshfordNight.TALK_CAM, wall + AshfordNight.TALK_LOOK, AshfordNight.TALK_LENS)
			# (on their knees, as the basket scene leaves them: the afternoon
			# check's G9, the stills stood them up and cut them at the neck)
			for who in ["bram", "player"]:
				var kf = Cine.fig(world, who)
				if kf is Figure3D:
					(kf as Figure3D).kneel(0.9, 0.0)
			await _frames(12)
			await AshfordNight._apron_off(world, r)
			await _frames(12)
		"coat_hand":
			# (18 December, the afternoon check's 1: the hero holding Bram's
			# coat out to him by the pegs, Bram turned to him; then the
			# apron's close-up and the side shot, to see who stands in them)
			var r := AshfordNight.cellar(v)
			InnRooms.inside(v)
			var lamp := r.get("lamp") as Node3D
			if lamp != null:
				lamp.visible = true
			var root: Node3D = r.root
			var stand := root.to_global(AshfordNight.APRON_STAND)
			var hstand := root.to_global(AshfordNight.COAT_STAND)
			AshfordP1.put(world, "bram", stand, hstand)
			AshfordP1.put(world, "player", hstand, stand)
			var pf = Cine.fig(world, "player")
			if pf is Figure3D:
				AshfordNight._hold_out(pf as Figure3D, r)
			var bf0 = Cine.fig(world, "bram")
			if bf0 is Figure3D:
				AshfordNight._unbuckle(bf0 as Figure3D)
			var shots: Array = AshfordNight.coat_hand_shots(r)
			for i in shots.size():
				# (the night check's G6: the close-up and the side shot as the
				# scene has them: the apron on its peg and the two of them out
				# of the close-up; then Bram in the coat, his hand to its strap)
				if i == 2:
					(r.apron as Node3D).visible = true
					if pf is Figure3D:
						(pf as Figure3D).let_go(0.0)
					AshfordNight._coat_back(r)
				if i == 3:
					Game.set_flag("bram_in_coat")
					world.swap_npc_look("bram")
					var peg := root.to_global(AshfordNight.PEG_APRON)
					var tip := Node3D.new()
					world.add_child(tip)
					tip.global_position = root.to_global(AshfordNight.PEG_APRON + Vector3(0, -0.04, -0.1))
					var nf = Cine.fig(world, "bram")
					if nf is Figure3D:
						(nf as Figure3D).snap_face(peg - stand)
						(nf as Figure3D).reach(tip, null, 0.12)
					if pf is Figure3D:
						(pf as Figure3D).snap_face(peg - hstand)
				for who in ["bram", "player"]:
					var hf = Cine.fig(world, who)
					if hf is Node3D:
						(hf as Node3D).visible = i != 2
				Cine.shot(world, shots[i][0], shots[i][1], shots[i][2])
				await _frames(24)
		"barrel":
			# (18 December, the afternoon check's 5: That Day's cellar shots as
			# it opens, the coat on its peg in them or not)
			var r := AshfordNight.cellar(v)
			InnRooms.inside(v)
			var lamp := r.get("lamp") as Node3D
			if lamp != null:
				lamp.visible = true
			var wall: Vector3 = r.marks_at
			# (Bram down on his knees at the marks and the hero packing by the
			# steps, as That Day has them: the night check's G6, the stills had
			# them at the talk's places)
			var kneel_at := wall + AshfordNight.MARKS_KNEEL
			AshfordP1.put(world, "bram", kneel_at, kneel_at + Vector3(-1, 0, 0))
			var pack: Vector3 = (r.stairs as Vector3) + AshfordNight.PACK_AT
			AshfordP1.put(world, "player", pack, pack + Vector3(-1, 0, 0))
			var bk = Cine.fig(world, "bram")
			if bk is Figure3D:
				(bk as Figure3D).kneel(0.8, AshfordNight.MARKS_LEAN, true)
			var tds: Array = AshfordNight.that_day_shots(r)
			for i in tds.size():
				# (the morning check's G10: the opening's push-in played, so
				# its stills show where it ends as well as where it starts)
				if i == 0:
					AshfordNight.coat_seen(world, r)
				else:
					Cine.shot(world, tds[i][0], tds[i][1], tds[i][2])
				await _frames(24)
		"light":
			v.set_daylight(0.0)
			# (as sunset leaves it: the green dark until his hand, the critic's 7)
			for g in ["lantern", "bulb", "window"]:
				v.set_lamp_hold(g, 0.0)
			await _frames(6)
			await AshfordP1.light_three(world)
			for g in ["lantern", "bulb", "window"]:
				v.set_lamp_hold(g, 1.0)
		"wall":
			# (17 December, the evening review's G6a: as the game has it, down
			# the lane to the mill race, the set built and the player arriving;
			# it was Corin's talk on the green, in a black void)
			v.set_daylight(0.0)
			var lane := AshfordDay.LANE
			lane.y = v.height(lane.x, lane.z)
			AshfordP1.put(world, "player", lane - AshfordDay.LANE_DIR * 0.6, lane + AshfordDay.LANE_DIR)
			await _frames(6)
			await AshfordDay.to_mill(world)
			await _frames(20)
		"look_back":
			await AshfordNight.look_back(world)
		"names":
			AshfordP1.put(world, "player", base + Vector3(3.6, 0, 1.6), base)
			await _frames(6)
			await AshfordDay._names(world)
		"riddle":
			AshfordP1.put(world, "player", base + AshfordP1.RIDDLE_AT + Vector3(-0.2, 0, 0.95), base + AshfordP1.RIDDLE_AT)
			var at := base + AshfordP1.RIDDLE_AT
			Cine.shot(world, at + Vector3(-1.8, 1.5, 2.6), at + Vector3(0.3, 0.7, -0.2), 40.0)
			await _frames(20)
			Cine.shot(world, at + Vector3(-0.5, 1.5, 1.0), at + Vector3(0, 0.8, 0), 36.0)
			await _frames(20)
			# the scene's own picture, held on its first line (the game of
			# cards it opens is the bot's to play, not this test's)
			_hold_lines = true
			AshfordDay._riddle(world)
			await _frames(70)
		"stall":
			v.set_daylight(0.0)
			AshfordDay.festival_loaf(world)
			var tb := Cine.body(world, "tam")
			var tp: Vector3 = tb.global_position if tb != null else AshfordDay.TAM_BREAD
			AshfordP1.put(world, "player", tp + Vector3(1.6, 0, 1.4), tp)
			await _frames(6)
			await AshfordDay.tam_to_nell(world)
			await AshfordDay.hold_stall(world)
		"cellar":
			await AshfordDay.cellar_barrel(world)
		"shutter":
			var a := InnRooms.attic(v)
			AshfordP1.go_inside(v)
			AshfordP1.put(world, "player", a.shutter_stand + Vector3(1.4, 0, 0.3), a.window)
			Cine.shot(world, (a.root as Node3D).to_global(Vector3(-0.9, 1.75, 1.25)), a.window + Vector3(0.25, -0.15, 0), 44.0)
			await _frames(10)
			await AshfordP1._latch_shutter(world, a)
			await _frames(10)
	await _frames(12)
	if _body != null:
		print(_body.summary())
	print("THINGS SHOT %s: done, %d stills" % [which, _shots])
	get_tree().quit()


## Frames a line stays up: drawn, long enough that a still has every line.
func _line_wait() -> int:
	return maxi(10, every + 2) if out != "" and DisplayServer.get_name() != "headless" else 10


func _frames(n: int) -> void:
	for k in n:
		await get_tree().process_frame


func _process(_d: float) -> void:
	_frame += 1
	if world == null or world.hud == null:
		return
	if out != "" and every > 0 and _frame % every == 0:
		_still()
	var dlg := world.hud.dialogue
	var ov := Cine.overlay(world)
	if dlg._choices.visible:
		_wait += 1
		if _wait > 6:
			_wait = 0
			dlg._chosen.emit(0)
	elif ov._choices.visible and ov._choices.get_child_count() > 0:
		# (a choice in a cutscene: the first, once a still has it)
		_wait += 1
		if _wait > _line_wait():
			_wait = 0
			ov._chosen.emit(0)
	elif ov._waiting and not ov._choices.visible:
		_wait += 1
		if _wait > _line_wait():
			_wait = 0
			ov._next.emit()
	elif dlg._waiting:
		if dlg._typing:
			dlg._tap()
		_wait += 1
		if _wait > _line_wait() and not _hold_lines:
			_wait = 0
			dlg._advance.emit()
	else:
		_wait = 0
	# (the scene staged here has the player: the day's own coroutines, which
	# AshfordDay.stage starts, hand him back a second later, and the things
	# left about the green would then be there to be used in the middle of it)
	world.busy = true
	for u in world.get_children():
		if u is AshfordP1.Use and not u.only_free and not _uses.has(u.get_instance_id()):
			_uses[u.get_instance_id()] = true
			_press(u)


func _press(u) -> void:
	await get_tree().create_timer(0.8).timeout
	if not is_instance_valid(u):
		return
	_still()
	while is_instance_valid(u) and not u._done and Time.get_ticks_msec() - int(u._armed) < 400:
		await get_tree().process_frame
	if is_instance_valid(u) and u.hold > 0.0:
		u._holding = true
		return
	for k in 12:
		if not is_instance_valid(u) or u._done:
			return
		world.hud.tapped.emit(world.cam.unproject_position(u.target.global_position))
		await get_tree().create_timer(0.8).timeout


func _still() -> void:
	if out == "" or DisplayServer.get_name() == "headless":
		return
	_shots += 1
	var n := _shots
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img != null:
		img.save_png(out.path_join("%s_%03d.png" % [which, n]))


## Who is standing within `r` of `at` (the area's people and the scene's extras).
func _who_near(at: Vector3, r: float) -> void:
	for n in world.npcs:
		var b: Node3D = n.body
		if is_instance_valid(b) and b.global_position.distance_to(at) <= r:
			print("NEAR ", n.def.get("id", "?"), " ", n.def.get("name", ""), " ", b.global_position)
	var ex: Dictionary = world.get_meta("extras", {}) if world.has_meta("extras") else {}
	for id in ex:
		var b2: Node3D = ex[id].body
		if is_instance_valid(b2) and b2.global_position.distance_to(at) <= r:
			print("NEAR extra ", id, " ", b2.global_position)

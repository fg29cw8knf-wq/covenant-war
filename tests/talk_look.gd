extends Node
## (29 December) A talk as it's filmed (TalkCam): the player's stood in front of
## each of the people named and talks to them, a still at every line, and every
## picture is measured: the speaker's face on the screen, clear of the box and
## the answers, big enough to read, with nothing solid in front of it.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --rendering-method gl_compatibility \
##       --resolution 1280x720 --fixed-fps 30 --path . res://tests/talk_look.tscn -- <out_dir> [who ...] [flags=a,b] [area=..] [spawn=..] [max=<lines>] [order=0,1,..] [nostills]
## With no picture (--headless) it only measures. Ends "TALK LOOK: ok" or the faults.
const DrawHold = preload("res://tests/draw_hold.gd")

var out := "/tmp/talk"
var world: World
var faults: Array = []
var blind: Array = []
var seen := 0
var most := 40
var order: Array = []
var asked := 0
var stills := true
var shown := ""


func _ready() -> void:
	var who: Array = []
	var flags: Array = []
	var area := "ashford"
	var spawn := "green"
	var stage := "done"
	var a := Array(OS.get_cmdline_user_args())
	if not a.is_empty():
		out = String(a[0])
	for s: String in a.slice(1):
		if s.begins_with("flags="):
			flags = Array(s.substr(6).split(","))
		elif s.begins_with("area="):
			area = s.substr(5)
		elif s.begins_with("spawn="):
			spawn = s.substr(6)
		elif s.begins_with("stage="):
			stage = s.substr(6)
		elif s.begins_with("max="):
			most = int(s.substr(4))
		elif s.begins_with("order="):
			order = Array(s.substr(6).split(","))
		elif s == "nostills":
			stills = false
		elif s == "old":
			TalkCam.on = false
		else:
			who.append(s)
	DirAccess.make_dir_recursive_absolute(out)
	if DisplayServer.get_name() == "headless":
		stills = false
	Game.new_game("Sprout", "emberstorm")
	Game.player_name = "Rowan"
	Game.settings["first_steps"] = 0
	for f in ["arrived_ashford", "p1_ate", "p1_menu_shown", "p1_shutter", "p1_hung"]:
		Game.set_flag(f)
	Game.set_flag("p1_stage", stage)
	for f: String in flags:
		if f != "":
			Game.set_flag(f)
	if stills:
		DrawHold.start_keys()
	world = World.new().setup(area, spawn)
	add_child(world)
	await _secs(1.5)
	if who.is_empty():
		for n in world.npcs:
			who.append(String(n.def.id))
	for id: String in who:
		var n = world._npc_by_id(id)
		if n == null or not (n.def.has("talk")) or n.def.get("muted", false):
			print("  (%s isn't here to talk)" % id)
			continue
		await _one(id, n)
		if world.busy:
			print("  (the talk went off into a scene or a duel: the rest need a run of their own)")
			break
	print("TALK LOOK: ", "ok, %d pictures" % seen if faults.is_empty() else "%d faults in %d pictures" % [faults.size(), seen])
	for f in faults:
		print("  FAULT ", f)
	for f in blind:
		print("  NO CLEAR VIEW ", f)
	RenderingServer.render_loop_enabled = true
	get_tree().quit()


func _one(id: String, n: Dictionary) -> void:
	# in front of them, as he'd come up to them
	var t := 0.0
	while (world.busy or world.cine) and t < 20.0:
		await _secs(0.25)
		t += 0.25
	var b: Node3D = n.body
	var f := (n.doll as Figure3D).facing() if n.doll is Figure3D else Vector3.BACK
	var at := b.global_position + f * 1.6
	at.y = Cine.ground(world, at) if absf(Cine.ground(world, b.global_position) - b.global_position.y) < 0.6 else b.global_position.y
	world.player.global_position = at
	if world.player_doll is Figure3D:
		(world.player_doll as Figure3D).snap_face(-f)
	await _secs(0.8)
	print("TALK LOOK: ", id)
	world._talk(n)
	var tc = world.get_meta("talk_cam") if world.has_meta("talk_cam") else null
	var last := ""
	var lines := 0
	var idle := 0.0
	while world.busy and lines < most and idle < 30.0:
		await _secs(0.1)
		idle += 0.1
		var dlg := world.hud.dialogue
		for l in world.find_children("*", "LetterView", true, false) + get_tree().root.find_children("*", "LetterView", true, false):
			if not (l as LetterView)._done and (l as LetterView)._t > 1.3:
				await _still("%s_letter" % id)
				(l as LetterView)._close()
		if dlg._choices.visible:
			await _secs(0.7)
			await _look(id, "?", "(the answers)")
			idle = 0.0
			lines += 1
			var c := dlg._choices.get_child_count()
			var o := String(order[asked % order.size()]) if not order.is_empty() else "0"
			asked += 1
			# (1 January 2027: Corin's rematch, offered at the end of his talk at
			# the carts, isn't played here: a duel is a run of its own)
			if String((dlg._choices.get_child(0) as Button).text) == "Lantern rules, then.":
				o = "leave"
			dlg._chosen.emit(c - 1 if o == "leave" else mini(int(o), c - 1))
			last = ""
			await _secs(0.2)
		elif dlg._waiting:
			if dlg._typing:
				dlg._tap()
			var txt := dlg._text.text
			if txt != last:
				last = txt
				idle = 0.0
				lines += 1
				await _secs(1.3)
				await _look(id, String(dlg._name.text), txt)
			dlg._advance.emit()
	if tc != null:
		for x in tc.bad:
			blind.append("%s: %s" % [id, x])
	if world.busy:
		print("  (stopped at %d lines; %s at %s, the player at %s, %s)" % [lines, id, str(b.global_position.snappedf(0.1)), str(world.player.global_position.snappedf(0.1)), "in a scene" if world.cine else ""])
		# (left where it is: the rest of the people are talked to in a world of their own)
		for k in 200:
			if not world.busy:
				break
			var dl := world.hud.dialogue
			if dl._choices.visible:
				dl._chosen.emit(dl._choices.get_child_count() - 1)
			elif dl._waiting:
				dl._advance.emit()
			await _secs(0.1)


func _look(id: String, who: String, line: String) -> void:
	seen += 1
	var tc = world.get_meta("talk_cam") if world.has_meta("talk_cam") else null
	var pic := String(tc.shown) if tc != null else "-"
	print("  %-14s %s: %s" % [pic, who, line.left(70)])
	await _still("%s_%s" % [id, pic.replace(":", "-")])
	if tc == null or pic == "theirs" or pic == "":
		return
	var speaker := ""
	if who == "?":
		speaker = id
	elif who == Game.player_name:
		speaker = "player"
	else:
		for n in world.npcs:
			if String(n.def.name) == who.get_slice(" (", 0):
				speaker = String(n.def.id)
	if speaker == "" or not DialogueBox.is_said(line):
		return
	var cam := world.cam
	# (a word or two from one is heard over the other's face: TalkCam.SHORT)
	if line.length() < TalkCam.SHORT and not pic.ends_with(":" + speaker) and pic.contains(":"):
		speaker = pic.get_slice(":", 1)
	var h := Cine.head(world, speaker)
	var vs := Vector2(get_viewport().get_visible_rect().size)
	if cam.is_position_behind(h):
		faults.append("%s, \"%s\": %s's face is behind the camera" % [pic, line.left(40), speaker])
		return
	var p := cam.unproject_position(h) / vs
	var tall := absf(cam.unproject_position(h + cam.global_basis.y * 0.12).y - cam.unproject_position(h - cam.global_basis.y * 0.12).y) / vs.y
	if p.x < 0.08 or p.x > 0.92 or p.y < 0.08 or p.y > 0.62:
		faults.append("%s, \"%s\": %s's face is at %.0f%%, %.0f%% of the picture" % [pic, line.left(40), speaker, p.x * 100, p.y * 100])
	if who == "?" and p.x > 0.5:
		faults.append("%s, \"%s\": %s's face is under the answers" % [pic, line.left(40), speaker])
	if tall < 0.09:
		faults.append("%s, \"%s\": %s's face is %.0f%% of the picture's height" % [pic, line.left(40), speaker, tall * 100])


func _still(label: String) -> void:
	if not stills:
		return
	DrawHold.hold()
	for k in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	DrawHold.release()
	get_viewport().get_texture().get_image().save_png("%s/%03d_%s.png" % [out, seen, label])


func _secs(s: float) -> void:
	await get_tree().create_timer(s, true).timeout

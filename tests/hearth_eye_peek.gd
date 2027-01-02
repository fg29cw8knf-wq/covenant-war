extends Node3D
## (2 January 2027) The eye in the taproom fire, looked at.
##   model   the Hearth Salamander's model: its size, bones and moves (headless)
##   head    stills of its head, its own colours, markers on the head's bones
##   room    the taproom alone with the fire in it (HearthEye): from the room's
##           own camera and close to, asleep, the coals shifting, the eye open
##           and shut. Headless it checks the eye opens and shuts and ends
##           "HEARTH EYE: ok".
##   VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a -s "-screen 0 1280x720x24" godot \
##       --rendering-driver vulkan --resolution 960x540 --fixed-fps 30 --path . res://tests/hearth_eye_peek.tscn -- head <dir>

const DrawHold = preload("res://tests/draw_hold.gd")

var out := "/home/claude/out/eye"
var cam: Camera3D


func _ready() -> void:
	var mode := "model"
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		mode = String(a[0])
	if a.size() > 1 and not String(a[1]).contains("="):
		out = String(a[1])
	DirAccess.make_dir_recursive_absolute(out)
	match mode:
		"model":
			_model()
			get_tree().quit()
		"head":
			DrawHold.start_keys()   # (only the frames kept are drawn: it needs --fixed-fps)
			await _head()
			RenderingServer.render_loop_enabled = true
			get_tree().quit()
		"room":
			if DisplayServer.get_name() != "headless":
				DrawHold.start_keys()
			await _room()
			RenderingServer.render_loop_enabled = true
			get_tree().quit()


func _model() -> void:
	var ps: PackedScene = load("res://assets/models/creatures/hearth_salamander.glb")
	var inst: Node3D = ps.instantiate()
	add_child(inst)
	for mi: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
		var ab := mi.get_aabb()
		print("mesh ", mi.name, " aabb ", ab, " surfaces ", mi.mesh.get_surface_count(), " at ", mi.global_transform.origin, " scale ", mi.global_transform.basis.get_scale())
	var sk := inst.find_child("Skeleton3D", true, false) as Skeleton3D
	if sk != null:
		print("bones ", sk.get_bone_count(), " skeleton at ", sk.global_transform.origin, " scale ", sk.global_transform.basis.get_scale())
		for i in sk.get_bone_count():
			var p := (sk.global_transform * sk.get_bone_global_rest(i)).origin
			print("  ", i, " ", sk.get_bone_name(i), " parent ", sk.get_bone_parent(i), " at (%.3f, %.3f, %.3f)" % [p.x, p.y, p.z])
	var ap := inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap != null:
		for an in ap.get_animation_list():
			print("anim ", an, " ", ap.get_animation(an).length)
	# the left side of its head as a map of how far out the skin is (x, in mm),
	# row by row down from its brow, nose to the right: the eye's the hollow
	# with a bulge in it. And the bones that skin hangs on.
	if sk != null:
		for mi: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
			var arr := mi.mesh.surface_get_arrays(0)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var ns: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
			var bs: PackedInt32Array = arr[Mesh.ARRAY_BONES]
			var ws: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
			var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
			var per := bs.size() / maxi(1, vs.size())
			var step := 0.006
			var y := 0.232
			print("      z: ", " ".join(range(0, 20).map(func(k): return "%4d" % int(round((0.380 + k * step) * 1000)))))
			while y > 0.160:
				var row := "y %3d: " % int(round(y * 1000))
				for k in 20:
					var z := 0.380 + k * step
					var far := -INF
					for vi in vs.size():
						var v := vs[vi]
						if v.x > 0.02 and absf(v.y - y) < step * 0.6 and absf(v.z - z) < step * 0.6:
							far = maxf(far, v.x)
					row += ("%4d " % int(round(far * 1000))) if far > -1.0 else "   . "
				print(row)
				y -= step
			var tally := {}
			var nsum := Vector3.ZERO
			var usum := Vector2.ZERO
			var n := 0
			for vi in vs.size():
				var v := vs[vi]
				if v.x > 0.06 and absf(v.y - 0.197) < 0.014 and absf(v.z - 0.447) < 0.024:
					nsum += ns[vi]
					usum += uv[vi]
					n += 1
					for k in per:
						var b := bs[vi * per + k]
						tally[b] = float(tally.get(b, 0.0)) + ws[vi * per + k]
			var names := []
			for b in tally:
				names.append([tally[b], mi.skin.get_bind_name(b) if mi.skin != null else str(b)])
			names.sort_custom(func(p, q): return p[0] > q[0])
			print("round the eye: verts ", n, " faces ", (nsum / maxi(1, n)).normalized(), " uv about ", usum / maxi(1, n), " bones ", names.slice(0, 5))


func _stage() -> void:
	var env := WorldEnvironment.new()
	var en := Environment.new()
	en.background_mode = Environment.BG_COLOR
	en.background_color = Color(0.12, 0.12, 0.14)
	en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	en.ambient_light_color = Color(0.8, 0.8, 0.8)
	en.ambient_light_energy = 0.7
	en.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = en
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 140, 0)
	sun.light_energy = 1.6
	add_child(sun)
	cam = Camera3D.new()
	cam.fov = 35.0
	add_child(cam)
	cam.current = true


func _shot(name: String) -> void:
	print("  drawing ", name)
	DrawHold.hold()
	for k in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	DrawHold.release()
	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/%s.png" % [out, name])
	print("  still ", name)


## The model by itself in its own colours, the lit eye on it and open: is it
## where its own eye is? `at=x,y,z` and `out=x,y,z` try another place.
func _head() -> void:
	_stage()
	var tries: Array = []
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("at="):
			var p := a.substr(3).split_floats(",")
			tries.resize(maxi(1, tries.size()))
			tries[0] = Vector3(p[0], p[1], p[2])
		elif a.begins_with("out="):
			var p := a.substr(4).split_floats(",")
			if tries.is_empty():
				tries.append(HearthEye.EYE_AT)
			tries.resize(2)
			tries[1] = Vector3(p[0], p[1], p[2])
	HearthEye.eye_try = tries
	var inst: Node3D = (load(HearthEye.MODEL) as PackedScene).instantiate()
	add_child(inst)
	var ap := inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var parts := HearthEye.eye_on(inst)
	var eye: Node3D = parts.eye
	for pose in ["made", "rest"]:
		if pose == "rest" and ap != null and ap.has_animation("rest"):
			ap.play("rest")
			ap.seek(2.0, true)
		for k in 3:
			await get_tree().process_frame
		var at := eye.global_position
		for v in [["front_left", Vector3(0.45, 0.16, 0.5)], ["side", Vector3(0.7, 0.05, 0.02)], ["front", Vector3(0.12, 0.1, 0.75)], ["above", Vector3(0.3, 0.6, 0.25)]]:
			cam.fov = 24.0
			cam.look_at_from_position(at + v[1], at, Vector3.UP)
			await _shot("eye_%s_%s" % [pose, String(v[0])])
	print("EYE AT ", tries)


func _wait(secs: float) -> void:
	var n := int(ceil(secs * 30.0))
	for i in n:
		await get_tree().process_frame


## The taproom alone (as tests/wipe_probe.gd builds it), the player stood where
## he looks into the fire from, and the fire's own scene a step at a time.
func _room() -> void:
	var drawn := DisplayServer.get_name() != "headless"
	Game.new_game("Sprout", "")
	var v := AshfordVillage.new()
	v.spread = true
	add_child(v)
	v.make_materials()
	var e: Dictionary = InnRooms.eve(v)
	var root: Node3D = e.root
	var env := WorldEnvironment.new()
	var en := Environment.new()
	en.background_mode = Environment.BG_COLOR
	en.background_color = Color(0.05, 0.05, 0.07)
	en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	en.ambient_light_color = Color(0.75, 0.6, 0.45)
	en.ambient_light_energy = 0.45
	en.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	en.glow_enabled = true
	env.environment = en
	add_child(env)
	var he := HearthEye.make(v)
	root.add_child(he)
	var me := Figure3D.make("player")
	root.add_child(me)
	me.global_position = root.to_global(HearthEye.STAND)
	if me is Figure3D:
		(me as Figure3D).snap_face(he.head() - me.global_position)
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	await _wait(0.5)
	var problems: Array = []
	print("its eye's at ", root.to_local(he.head()), " in the room, looking out along ", (root.global_transform.basis.inverse() * he._eye.global_transform.basis.z).normalized() if he._eye != null else Vector3.ZERO)
	if he._eye == null:
		problems.append("there's no eye: the Salamander's model or its eye bone isn't there")
	var views := {
		"room": [root.to_global(Vector3(0.2, 2.6, 2.6)), root.to_global(Vector3(2.6, 0.9, 1.0)), 42.0],
		"near": [root.to_global(Vector3(1.9, 1.25, 1.9)), root.to_global(Vector3(3.5, 0.25, 0.9)), 38.0],
		"close": [root.to_global(HearthEye.SHOT_FROM), he.head() + Vector3(0, 0.0, 0.0), HearthEye.SHOT_FOV],
		# (as the coals shift by themselves: AshfordP1._fire_stirs)
		"glance": [root.to_global(AshfordP1.FIRE_GLANCE_FROM), he.to_global(HearthEye.BED[0] + Vector3(0, 0.12, 0)), 40.0],
		# (Bram's card box on the counter, as he reaches for it: AshfordP1._box_hands)
		"box": [root.to_global(Vector3(InnRooms.BAR_X + 1.75, 1.55, 0.55)), root.to_global(Vector3(InnRooms.BAR_X + 0.05, 1.2, -0.6)), 38.0],
	}
	var see := func(tag: String, which: Array) -> void:
		if not drawn:
			return
		for k: String in which:
			cam.fov = float(views[k][2])
			cam.look_at_from_position(views[k][0], views[k][1], Vector3.UP)
			await _shot("room_%s_%s" % [tag, k])
	# the card box on the counter, Bram behind it, him stood to it
	var green = load("res://scripts/world/areas/ashford.gd")
	var box: Node3D = green._card_box()
	root.add_child(box)
	var high: Vector3 = green.box_size(box)
	box.position = AshfordP1.BAR_BOX_AT + Vector3(0, high.y * 0.5, 0)
	box.rotation = Vector3(0, AshfordP1.BAR_BOX_YAW, 0)
	var bram := Figure3D.make("bram")
	root.add_child(bram)
	bram.global_position = e.bar_behind
	if bram is Figure3D:
		(bram as Figure3D).snap_face(root.to_global(AshfordP1.BAR_BOX_STAND) - bram.global_position)
	me.global_position = root.to_global(AshfordP1.BAR_BOX_STAND)
	if me is Figure3D:
		(me as Figure3D).snap_face(box.global_position - me.global_position)
	await _wait(0.4)
	await see.call("0_counter", ["box", "room"])
	# the cut to the hearth as the coals shift, as the player gets it: the boy's
	# at the counter then, not stood in front of it (the critic's G12, 2 January)
	me.global_position = root.to_global(Vector3(InnRooms.BAR_X + 0.85, 0, 0.35))
	await _wait(0.2)
	await see.call("a_asleep", ["glance"])
	he.stir()
	await _wait(0.25)
	await see.call("b_stir", ["glance"])
	# (the sparks cleared: they only move on frames that are drawn, and would
	# hang in every still after this)
	if he._sparks != null:
		he._sparks.emitting = false
		he._sparks.restart()
		he._sparks.emitting = false
	me.global_position = root.to_global(HearthEye.STAND)
	if me is Figure3D:
		(me as Figure3D).snap_face(he.head() - me.global_position)
	await _wait(1.2)
	await see.call("a_asleep", ["room", "near", "close"])
	await _wait(1.0)
	await he.open(me.global_position + Vector3(0, 1.5, 0))
	if not he.open_now or (he._eye != null and he._eye.scale.y < 0.9):
		problems.append("the eye didn't open")
	views["close"][1] = he.head()
	await see.call("c_open", ["close", "near", "room"])
	await he.shut()
	if he.open_now or (he._eye != null and he._eye.visible):
		problems.append("the eye didn't shut")
	await see.call("d_shut", ["close"])
	print("HEARTH EYE: ", "ok" if problems.is_empty() else "; ".join(problems))
	get_tree().quit()

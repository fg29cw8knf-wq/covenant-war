extends Node
## (1 January 2027, Gary: "When you click on the barrel beams arms go into his
## body".) Somebody sat on a stool on a plain stage, their hands on their thighs
## and then rubbed together in their lap (Figure3D's sit life, made to), with how
## far each forearm and hand is inside their own body and legs by the skin
## (tests/touch_check.gd), how near each elbow, forearm and wrist comes to the
## middle of them, and stills from the front, a side and above. Then what they
## do of their own accord, sat, eighty times over: Bram doesn't rub his hands now
## (Figure3D.NO_RUB), and it ends "SIT RUB: ok" if that's so for whoever it is.
## `search`: every place down the lap and over it, and every elbow, the best ten.
##   xvfb-run -a -s "-screen 0 1280x960x24" godot --rendering-driver vulkan --rendering-method forward_plus \
##       --resolution 900x900 --fixed-fps 30 res://tests/sit_rub_peek.tscn -- <dir> [model=bram] [try=along,up,out,back] [old] [views=front,left,over]
## `old`: as it was before today. Headless: the numbers alone.
const DrawHold = preload("res://tests/draw_hold.gd")
const TOUCH = preload("res://tests/touch_check.gd")

var out := "/tmp/rub"
var cam: Camera3D
var fig: Figure3D
var _due := ""
var _last := {}


func _ready() -> void:
	var a := Array(OS.get_cmdline_user_args())
	if a.size() > 0:
		out = String(a[0])
	DirAccess.make_dir_recursive_absolute(out)
	var nm := "bram"
	var views := ["front", "left", "over"]
	for x in a.slice(1):
		var s := String(x)
		if s.begins_with("model="):
			nm = s.substr(6)
		elif s.begins_with("views="):
			views = Array(s.substr(6).split(","))
		elif s.begins_with("try="):
			Figure3D.rub_try = Array(s.substr(4).split_floats(","))
	if a.has("old"):
		pass   # (the rub as it's always been, made to: what was seen at the riddle)
	if a.has("all"):
		await _all()
		get_tree().quit()
		return
	var drawn := DisplayServer.get_name() != "headless"
	if drawn:
		DrawHold.start_keys()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.16, 0.15, 0.17)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.68, 0.8)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38, 150, 0)
	key.light_color = Color(1.0, 0.9, 0.78)
	key.light_energy = 1.25
	add_child(key)
	cam = Camera3D.new()
	cam.fov = 28.0
	cam.near = 0.05
	cam.far = 30.0
	add_child(cam)
	cam.make_current()
	# a stool under them
	var stool := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.19
	cm.bottom_radius = 0.19
	cm.height = 0.46
	stool.mesh = cm
	stool.position = Vector3(0, 0.23, 0)
	add_child(stool)
	fig = Figure3D.new().setup(nm) as Figure3D
	add_child(fig)
	await _wait(0.4)
	fig.snap_face(Vector3(0, 0, 1))
	fig.sit(0.46, 0.0)
	fig._skel.skeleton_updated.connect(func() -> void:
		if _due != "":
			_measure(_due)
			_due = "")
	fig._sit_t = 99.0
	TOUCH.watch(fig)
	if a.has("search"):
		await _search()
		get_tree().quit()
		return
	await _wait(2.0)
	await _see("a_resting", views, drawn)
	_skin("a_resting")
	fig._sit_move = "rub"
	fig._sit_t = 99.0
	await _wait(1.6)
	await _see("b_rubbing", views, drawn)
	_skin("b_rubbing")
	await _wait(0.31)
	await _see("c_rubbing", ["front"] if drawn else [], drawn)
	var deep := _skin("c_rubbing")
	# what they do by themselves, sat: every choice of eighty
	fig._sit_move = ""
	var did := {}
	for i in 80:
		fig._sit_move = ""
		fig._sit_t = 0.0
		await get_tree().process_frame
		did[fig._sit_move] = int(did.get(fig._sit_move, 0)) + 1
	print("SIT RUB: sat, of their own accord: ", did)
	var bad := did.has("rub") and deep > 0.03
	print("SIT RUB: ", "ok" if not bad else "they rub their hands, and it puts %.1f cm of a forearm inside them" % (deep * 100.0))
	RenderingServer.render_loop_enabled = true
	get_tree().quit()


func _wait(secs: float) -> void:
	var t := 0.0
	while t < secs:
		await get_tree().process_frame
		t += 1.0 / 30.0


func _see(name: String, views: Array, drawn: bool) -> void:
	_due = name
	await get_tree().process_frame
	if not drawn:
		return
	var mid: Vector3 = fig.bone_pos("Spine1")
	for v: String in views:
		var from := Vector3(0.15, 0.25, 1.0)
		match v:
			"left":
				from = Vector3(0.95, 0.2, 0.45)
			"over":
				from = Vector3(0.1, 1.0, 0.55)
		cam.look_at_from_position(mid + from.normalized() * 2.3, mid + Vector3(0, -0.05, 0.05), Vector3.UP)
		DrawHold.hold()
		for i in 3:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		DrawHold.release()
		get_viewport().get_texture().get_image().save_png(out.path_join("%s_%s.png" % [name, v]))


func _measure(name: String) -> void:
	var sk: Skeleton3D = fig._skel
	var hips := sk.get_bone_global_pose(sk.find_bone("Hips")).origin
	var neck := sk.get_bone_global_pose(sk.find_bone("Neck")).origin
	var ab := neck - hips
	var line := name + ": rub %.2f" % float(fig._sit_k.rub)
	for side: String in ["Left", "Right"]:
		var el := sk.get_bone_global_pose(sk.find_bone(side + "ForeArm")).origin
		var wr := sk.get_bone_global_pose(sk.find_bone(side + "Hand")).origin
		var sh := sk.get_bone_global_pose(sk.find_bone(side + "Arm")).origin
		var near := func(p: Vector3) -> float:
			var k := clampf((p - hips).dot(ab) / ab.length_squared(), 0.0, 1.0)
			return p.distance_to(hips + ab * k)
		var bend := rad_to_deg((el - sh).angle_to(wr - el))
		line += "  %s: elbow %.2f from his middle (%.2f out, %.2f ahead, bent %.0f)  mid-forearm %.2f (%.2f ahead)  wrist %.2f (%.2f ahead, %.2f over his hips)" % [
			side.to_lower(), near.call(el), absf(el.x - hips.x), el.z - hips.z, bend, near.call((el + wr) * 0.5), ((el + wr) * 0.5).z - hips.z, near.call(wr), wr.z - hips.z, wr.y - hips.y]
	var lf := sk.get_bone_global_pose(sk.find_bone("LeftForeArm")).origin
	_last = {"bend": rad_to_deg((lf - sk.get_bone_global_pose(sk.find_bone("LeftArm")).origin).angle_to(sk.get_bone_global_pose(sk.find_bone("LeftHand")).origin - lf))}
	if name == "search":
		return
	print("SIT RUB ", line)


## How far each forearm and hand is inside their own body and legs, by the skin (cm).
func _skin(name: String) -> float:
	var worst := 0.0
	var line := ""
	for part: String in ["left fore", "right fore", "left", "right"]:
		var h: Dictionary = TOUCH.read(fig, part, fig, ["body", "legs"], 2)
		line += "  %s %.1f cm in (%d points, %s)" % [part, float(h.deep) * 100.0, int(h.n), String(h["in"])]
		# (a palm on a thigh is on it, not in it: the hands count from a centimetre)
		worst = maxf(worst, float(h.deep) - (0.0 if part.ends_with("fore") else 0.01))
	if name != "":
		print("SIT RUB skin ", name, ":", line)
	return worst


## Every place down the lap and over it, and every elbow: how deep the forearms
## are in him at each, and how bent his arms, the best ten printed.
func _search() -> void:
	fig._sit_move = "rub"
	var found: Array = []
	for along in [0.68, 0.74, 0.8]:
		for up in [0.15, 0.19, 0.23]:
			for eo in [0.4, 0.6, 0.8]:
				for ebk in [0.3, 0.5, 0.8]:
					Figure3D.rub_try = [along, up, eo, ebk]
					fig._sit_t = 99.0
					await _wait(0.7)
					_last = {}
					_due = "search"
					await get_tree().process_frame
					await get_tree().process_frame
					var deep := _skin("")
					var bend: float = _last.get("bend", 0.0)
					# (an arm nearly straight is a reach, not a rest: 40 degrees of bend and more)
					found.append([deep * 100.0 + maxf(0.0, 40.0 - bend) * 0.2, along, up, eo, ebk, snappedf(deep * 100.0, 0.1), snappedf(bend, 1.0)])
	found.sort_custom(func(p, q): return float(p[0]) < float(q[0]))
	for k in mini(12, found.size()):
		print("SIT RUB SEARCH ", found[k])


## Everyone who has a sit life (Figure3D.ARM_EASE), each sat and made to rub their
## hands: how deep in them it puts a forearm, and whether they're let (NO_RUB).
## Ends "SIT RUB ALL: ok" if nobody who rubs their hands does it through themself.
func _all() -> void:
	var bad: Array = []
	var names: Array = Figure3D.ARM_EASE.keys()
	names.sort()
	for nm: String in names:
		if not Figure3D.has_model(nm):
			continue
		var f := Figure3D.new().setup(nm) as Figure3D
		add_child(f)
		fig = f
		await _wait(0.3)
		f.snap_face(Vector3(0, 0, 1))
		f.sit(0.46, 0.0)
		TOUCH.watch(f)
		f._sit_t = 99.0
		await _wait(1.2)
		var rest := _skin("")
		f._sit_move = "rub"
		f._sit_t = 99.0
		await _wait(1.5)
		var deep := 0.0
		for i in 4:
			await _wait(0.16)
			deep = maxf(deep, _skin(""))
		var lets := not Figure3D.NO_RUB.has(nm)
		print("SIT RUB ALL %-14s at rest %4.1f cm in, rubbing %4.1f cm in, %s" % [nm, rest * 100.0, deep * 100.0, "rubs" if lets else "doesn't rub"])
		if lets and deep > 0.03:
			bad.append(nm)
		f.queue_free()
		await _wait(0.1)
	print("SIT RUB ALL: ", "ok" if bad.is_empty() else "these rub their hands through themselves: %s" % ", ".join(bad))

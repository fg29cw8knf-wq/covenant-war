extends Node
## (1 January 2027, Gary: "Players face now has brown marks over it", "half his neck
## is a different colour", "Player looks really weird with the shirt inside and it
## doesn't match his picture", "players face doesn't really seem to show emotion".)
## Somebody alone on a plain stage, lit as a talk is (a warm key, a cool fill), seen
## as a talk's close shot sees them: as made, with their collar done up, and every
## way a line can be felt (Figure3D.FEELS), each a still.
##   xvfb-run -a -s "-screen 0 1280x960x24" godot --rendering-driver vulkan --rendering-method forward_plus \
##       --resolution 960x960 --fixed-fps 30 res://tests/hero_look_peek.tscn -- <dir> [model=player_a] \
##       [collar] [doing] [feels] [talk] [views=front,three,side,far] [only=hurt,glad]
## `collar`: done up (CollarUp.put 1); `doing`: the doing up, five stills of it;
## `feels`: one still a feeling, the face at rest first; `talk`: said, the mouth going.
const DrawHold = preload("res://tests/draw_hold.gd")

var out := "/tmp/hero"
var cam: Camera3D


func _ready() -> void:
	var a := Array(OS.get_cmdline_user_args())
	if a.size() > 0:
		out = String(a[0])
	DirAccess.make_dir_recursive_absolute(out)
	var nm := "player_a"
	var views := ["front", "three"]
	var only: Array = []
	for x in a.slice(1):
		var s := String(x)
		if s.begins_with("model="):
			nm = s.substr(6)
		elif s.begins_with("views="):
			views = Array(s.substr(6).split(","))
		elif s.begins_with("only="):
			only = Array(s.substr(5).split(","))
	DrawHold.start_keys()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.16, 0.15, 0.17)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.68, 0.8)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-32, 152, 0)
	key.light_color = Color(1.0, 0.9, 0.78)
	key.light_energy = 1.25
	key.shadow_enabled = true
	add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-10, -140, 0)
	fill.light_color = Color(0.7, 0.8, 1.0)
	fill.light_energy = 0.35
	add_child(fill)
	cam = Camera3D.new()
	cam.fov = 26.0
	cam.near = 0.05
	cam.far = 30.0
	add_child(cam)
	cam.make_current()
	var fig: Figure3D = Figure3D.new().setup(nm) as Figure3D
	add_child(fig)
	await _wait(0.5)
	fig.snap_face(Vector3(0, 0, 1))
	await _wait(0.6)
	if a.has("oldcloth"):
		CollarUp.own_cloth = false
	if a.has("collar") or a.has("doing"):
		print("flap picture: ", CollarUp.flap_picture(fig._model_name) != null, "  cloth piece: ", CollarUp.on(fig) != null)
	if a.has("collar"):
		CollarUp.put(fig, 1.0)
	for v: String in views:
		await _shot(fig, v, "made_" + v)
	if a.has("doing"):
		for k in [0.2, 0.4, 0.6, 0.8, 1.0]:
			CollarUp.put(fig, k)
			await _shot(fig, "three", "doing_%02d" % int(k * 10))
			await _shot(fig, "front", "doing_%02d_front" % int(k * 10))
	if a.has("feels"):
		var list: Array = Figure3D.FEELS.keys() if only.is_empty() else only
		for how: String in list:
			if how == "plain":
				continue
			fig.feel(how)
			await _wait(1.3)
			await _shot(fig, "close" if views.has("close") else "front", "feel_" + how)
			if views.has("three"):
				await _shot(fig, "three", "feel_" + how + "_three")
			fig.feel("plain")
			fig._feel_left = 0.0
			await _wait(1.0)
	if a.has("diag"):
		# each part of a face moved as far as it goes, alone: where it is on them
		for d: Array in [["rest", 0.0, 0.0, 0.0], ["brow_up", 1.0, 0.0, 0.0], ["brow_down", -1.0, 0.0, 0.0], ["brow_worry", 0.0, 1.0, 0.0],
				["brow_cross", 0.0, -1.0, 0.0], ["smile", 0.0, 0.0, 1.0], ["smile_off", 0.0, 0.0, -1.0]]:
			fig.brows(float(d[1]), float(d[2]), 0.0)
			fig.smile(float(d[3]))
			fig._set_jaw()
			await _wait(0.2)
			await _shot(fig, "close", "diag_" + String(d[0]))
		fig.brows(0.0, 0.0, -1.0)
		fig.smile(0.0)
	if a.has("talk"):
		fig.talking = true
		fig.feel("glad")
		for i in 4:
			await _wait(0.23)
			await _shot(fig, "front", "talk_%d" % i)
		fig.talking = false
	RenderingServer.render_loop_enabled = true
	get_tree().quit()


func _wait(secs: float) -> void:
	var t := 0.0
	while t < secs:
		await get_tree().process_frame
		t += 1.0 / 30.0


func _shot(fig: Figure3D, view: String, name: String) -> void:
	var sk: Skeleton3D = fig._skel
	var head := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head"))
	var lips: Vector3 = (Figure3D.MOUTHS[fig._model_name] as Array)[0] if Figure3D.MOUTHS.has(fig._model_name) else Vector3(0, 0.04, 0.12)
	var b := head.basis.orthonormalized()
	var face := head.origin + b * Vector3(0, lips.y + 0.03, 0.03)
	var fwd := fig.facing()
	var side := fwd.cross(Vector3.UP).normalized()
	var from := face + fwd * 1.15
	var at := face
	match view:
		"three":
			from = face + (fwd * 0.82 + side * 0.62).normalized() * 1.25 + Vector3(0, 0.02, 0)
			at = face + Vector3(0, -0.08, 0)
		"side":
			from = face + (fwd * 0.12 + side).normalized() * 1.25
			at = face + Vector3(0, -0.08, 0)
		"other":
			from = face + (fwd * 0.82 - side * 0.62).normalized() * 1.25 + Vector3(0, 0.02, 0)
			at = face + Vector3(0, -0.08, 0)
		"far":
			from = face + (fwd * 0.9 + side * 0.4).normalized() * 2.6 + Vector3(0, -0.1, 0)
			at = face + Vector3(0, -0.32, 0)
		"close":
			from = face + fwd * 0.62 + Vector3(0, 0.015, 0)
			at = face + Vector3(0, 0.015, 0)
		"chest":
			from = face + fwd * 1.5 + Vector3(0, -0.08, 0)
			at = face + Vector3(0, -0.2, 0)
	cam.look_at_from_position(from, at, Vector3.UP)
	DrawHold.hold()
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	DrawHold.release()
	get_viewport().get_texture().get_image().save_png(out.path_join(name + ".png"))
	print("shot ", name)

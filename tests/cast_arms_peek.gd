extends Node
## The cast walking, each from the front with their arms as their walking clip
## has them and then drawn in (Figure3D.ARM_EASE), in one run (2 December,
## night, Gary's "3 yes" to "the same arm fix for Hob, and a look at the rest of
## the cast's walks for it"). Saved as <dir>/<model>_before.png,
## <model>_after.png and <model>_after2.png (two moments of the stride).
##   VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a -s "-screen 0 1100x800x24" godot \
##       --rendering-driver vulkan --rendering-method forward_plus --resolution 480x540 --fixed-fps 30 \
##       --path . res://tests/cast_arms_peek.tscn -- <dir> [model ...]
var out := "/tmp/cast_arms"


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		out = a[0]
	DirAccess.make_dir_recursive_absolute(out)
	get_window().size = Vector2i(480, 540)
	var models: Array = Array(a).slice(1)
	# (nohandstand: hands eased walking only, as before Gary's "2 yes")
	if models.has("nohandstand"):
		models.erase("nohandstand")
		Figure3D.hand_stand = false
	if models.is_empty():
		models = Figure3D.ARM_EASE.keys()
	_run.call_deferred(models)


func _shot(nm: String) -> void:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(nm + ".png"))


func _run(models: Array) -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.42, 0.45, 0.5)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.6, 0.6, 0.65)
	e.ambient_light_energy = 0.8
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 150, 0)
	sun.light_energy = 1.4
	add_child(sun)
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 30.0
	cam.current = true
	var dt := 1.0 / 30.0
	for m: String in models:
		var f := Figure3D.make(m, m) as Figure3D
		if f == null:
			continue
		add_child(f)
		f.snap_face(Vector3.FORWARD)
		# (stood still first: as the clip has it, then drawn in)
		Figure3D.arm_ease = false
		Figure3D.hand_ease = false
		for k in 20:
			await get_tree().process_frame
		var p0 := f.position
		cam.global_position = p0 + Vector3(0.0, 1.1, -4.2)
		cam.look_at(p0 + Vector3(0, 0.95, 0), Vector3.UP)
		await _shot("%s_stand_before" % m)
		cam.global_position = p0 + Vector3(0.0, 0.95, -1.9)
		cam.look_at(p0 + Vector3(0, 0.88, 0), Vector3.UP)
		await _shot("%s_stand_before_close" % m)
		cam.global_position = p0 + Vector3(0.0, 1.1, -4.2)
		cam.look_at(p0 + Vector3(0, 0.95, 0), Vector3.UP)
		Figure3D.arm_ease = true
		Figure3D.hand_ease = true
		for k in 20:
			await get_tree().process_frame
		await _shot("%s_stand_after" % m)
		cam.global_position = p0 + Vector3(0.0, 0.95, -1.9)
		cam.look_at(p0 + Vector3(0, 0.88, 0), Vector3.UP)
		await _shot("%s_stand_after_close" % m)
		cam.global_position = p0 + Vector3(0.0, 1.1, -4.2)
		cam.look_at(p0 + Vector3(0, 0.95, 0), Vector3.UP)
		Figure3D.arm_ease = false
		Figure3D.hand_ease = false
		for k in 20:
			await get_tree().process_frame
		f.walking = true
		f.pace = 1.4
		var t := 0.0
		var steps := [[1.2, "before"], [0.6, "after"], [0.27, "after2"]]
		for st: Array in steps:
			var until := t + float(st[0])
			while t < until:
				await get_tree().process_frame
				t += dt
				f.position.z -= 1.4 * dt
			var p := f.position
			cam.global_position = p + Vector3(0.0, 1.1, -4.2)
			cam.look_at(p + Vector3(0, 0.95, 0), Vector3.UP)
			await _shot("%s_%s" % [m, st[1]])
			Figure3D.arm_ease = true
			Figure3D.hand_ease = true
		f.queue_free()
		await get_tree().process_frame
		print("cast_arms_peek: ", m)
	print("cast_arms_peek: done")
	get_tree().quit()

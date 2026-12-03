extends Node3D
## Stills of the cast standing square, then with their weight shifted onto
## their left (Figure3D's Shift), from the front.
##   (Forward+ on lavapipe) godot --path . res://tests/shift_peek.tscn -- <dir> <models...>

var out := "/tmp/shift_peek"


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		out = a[0]
	DirAccess.make_dir_recursive_absolute(out)
	get_window().size = Vector2i(480, 540)
	_run.call_deferred(Array(a).slice(1))


func _shot(nm: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(nm + ".png"))


func _run(models: Array) -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.4, 0.42, 0.46)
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
	Figure3D.idle_glance = false
	for m: String in models:
		var f := Figure3D.make(m, m) as Figure3D
		add_child(f)
		f.snap_face(Vector3.FORWARD)
		cam.global_position = f.position + Vector3(-3.2, 1.0, -3.2)
		cam.look_at(f.position + Vector3(0, 0.9, 0), Vector3.UP)
		Figure3D.idle_shift = false
		for k in 30:
			await get_tree().process_frame
		await _shot("%s_square" % m)
		Figure3D.idle_shift = true
		f._shift_goal = 1.0
		f._shift_t = 999.0
		for k in 60:
			await get_tree().process_frame
		await _shot("%s_shifted" % m)
		# (a nod, at its lowest; a child rocking, at its furthest forward)
		f._shift_goal = 0.0
		for k in 40:
			await get_tree().process_frame
		Figure3D.looking = false
		f.nod()
		for k in 9:
			await get_tree().process_frame
		await _shot("%s_nod" % m)
		Figure3D.looking = true
		if f._is_child():
			f._rock_left = 999.0
			f._shift_t = 999.0
			for k in 30:
				await get_tree().process_frame
			while sin(f._t * Figure3D.ROCK_HZ * TAU) < 0.97:
				await get_tree().process_frame
			await _shot("%s_rock_fwd" % m)
			while sin(f._t * Figure3D.ROCK_HZ * TAU) > -0.97:
				await get_tree().process_frame
			await _shot("%s_rock_back" % m)
		# (in the cold: hugging themselves, then hunched)
		f._rock_left = 0.0
		for mv in ["hug", "hunch"]:
			f.cold_left = 999.0
			f._cold_move = mv
			f._cold_t = 999.0
			for k in 35:
				await get_tree().process_frame
			await _shot("%s_cold_%s" % [m, mv])
			var keep := cam.global_transform
			cam.global_position = f.position + Vector3(0.0, 1.3, -2.3)
			cam.look_at(f.position + Vector3(0, 1.15, 0), Vector3.UP)
			await _shot("%s_cold_%s_front" % [m, mv])
			cam.global_transform = keep
			f._cold_move = ""
			for k in 30:
				await get_tree().process_frame
		f.queue_free()
		await get_tree().process_frame
		print("shift_peek: ", m)
	get_tree().quit()

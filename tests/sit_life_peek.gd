extends Node3D
## Stills of the cast sitting (on a seat 0.45 m up): at rest, leaning back,
## ankles crossed, rubbing their hands (Figure3D's sitting life, each held).
##   (Forward+ on lavapipe) godot --path . res://tests/sit_life_peek.tscn -- <dir> <models...>

var out := "/tmp/sit_life_peek"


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
		f.sit(0.45, 0.0)
		cam.global_position = f.position + Vector3(-1.6, 1.0, -2.6)
		cam.look_at(f.position + Vector3(0, 0.55, 0), Vector3.UP)
		f._sit_t = 999.0
		for k in 40:
			await get_tree().process_frame
		await _shot("%s_rest" % m)
		for mv in ["lean", "ankles", "rub"]:
			f._sit_move = mv
			f._ankle_side = "Left"
			f._sit_t = 999.0
			for k in 45:
				await get_tree().process_frame
			await _shot("%s_%s" % [m, mv])
			f._sit_move = ""
			for k in 40:
				await get_tree().process_frame
		f.queue_free()
		await get_tree().process_frame
		print("sit_life_peek: ", m)
	get_tree().quit()

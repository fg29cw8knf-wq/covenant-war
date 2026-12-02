extends Node
## The hooded figure's fan of cards close to, from Bram's side and from
## behind it (2 December, Gary's "4 yes": its master's mark burned into each,
## WhiteSky.master_mark). A few seconds:
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --rendering-method gl_compatibility \\
##       --resolution 1280x720 --path . res://tests/hunter_cards_peek.tscn -- <dir> [plain]
## `plain`: the cards as they were, no mark.

var out := "/tmp/hunter_cards"


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		out = a[0]
	DirAccess.make_dir_recursive_absolute(out)
	get_window().size = Vector2i(1280, 720)
	WhiteSky.mark_hunter_cards = not ("plain" in a)
	_run.call_deferred()


func _shot(nm: String) -> void:
	for k in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(nm + ".png"))
	print("hunter_cards_peek: ", nm)


func _run() -> void:
	var stage := Node3D.new()
	add_child(stage)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.04, 0.05, 0.1)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.35, 0.4, 0.6)
	e.ambient_light_energy = 0.6
	env.environment = e
	stage.add_child(env)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-30, 20, 0)
	moon.light_color = Color(0.7, 0.78, 1.0)
	stage.add_child(moon)
	var h := WhiteSky.Hunter.new()
	stage.add_child(h)
	for k in 6:
		await get_tree().process_frame
	h.look_at_dir(Vector3.BACK)
	h._set_fade(1.0)
	h.visible = true
	h.raise_cards()
	var t := 0.0
	while t < 2.0:
		await get_tree().process_frame
		t += get_process_delta_time()
	var cam := Camera3D.new()
	stage.add_child(cam)
	cam.current = true
	var top := Vector3(0, h._card_top, 0.7)
	for side: Array in [["bram_side_close", Vector3(0.4, 0.1, 3.2), 34.0], ["bram_side_far", Vector3(1.0, -0.4, 9.0), 30.0], ["behind_it", Vector3(-0.3, 0.2, -2.6), 34.0]]:
		cam.global_position = top + (side[1] as Vector3)
		cam.look_at(top, Vector3.UP)
		cam.fov = float(side[2])
		await _shot(String(side[0]))
	get_tree().quit()

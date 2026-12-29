extends Node3D
## (29 December, Gary: "what do those lanterns go up to they now just sit in the
## air random with no other ones".) Stills of the Great Lantern's hoist with the
## player's three at the top hook, from the haul's own camera, from below, and
## from the green, by day.
##   xvfb-run ... godot --rendering-driver opengl3 --resolution 1280x720 res://tests/hoist_look.tscn -- <out_dir>
var out := "/tmp/draw/hoist"


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		out = a[0]
	DirAccess.make_dir_recursive_absolute(out)
	Game.new_game("Sprout", "emberstorm")
	Game.set_flag("p1_hung")
	if "lit" in a:
		Game.set_flag("p1_lit")
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.55, 0.66, 0.78)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.7, 0.75, 0.85)
	e.ambient_light_energy = 0.7
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 40, 0)
	sun.light_energy = 1.2
	add_child(sun)
	var v := AshfordVillage.new()
	add_child(v)
	if v.has_method("build"):
		v.call("build")
	await get_tree().process_frame
	if v.get_node_or_null("P1") == null and not v.has_meta("p1_hoist"):
		AshfordP1._dress_hoist(v, v)
	var base := Vector3(0, v.height(0, 0), 0)
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	for s in [["top", Vector3(3.2, 4.4, 5.6), AshfordP1.TOP_HOOK + Vector3(0, -0.4, 0), 42.0], ["below", Vector3(2.4, 1.6, 4.2), Vector3(0.6, 5.6, 0), 55.0], ["green", Vector3(5.5, 2.4, 11.5), Vector3(0, 4.2, 0), 50.0], ["south", Vector3(0.4, 1.7, 9.0), Vector3(0, 4.6, 0), 60.0]]:
		cam.position = base + s[1]
		cam.look_at(base + s[2])
		cam.fov = s[3]
		for k in 3:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, s[0]])
		print("HOIST LOOK: ", s[0])
	get_tree().quit()

extends Node3D
## A face that goes with its head (27 December: tools/mend_face_weights.py):
## someone looking round to each side, up and down, their eyes open and then
## shut (the lids are drawn where the head is: off his eyes, his face isn't
## there), from in front of the face and from under the jaw.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 480x480 --fixed-fps 20 \
##       res://tests/head_turn_peek.tscn -- <dir> [model] [collar]

const WAYS := {"ahead": Vector3(0, 0, 3), "left": Vector3(3, 0, 0.9), "right": Vector3(-3, 0, 0.9), "up": Vector3(0.6, 2.0, 2.0), "down": Vector3(-0.6, -2.0, 1.6)}


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var out: String = a[0] if a.size() > 0 else "/tmp/head_turn"
	var model: String = a[1] if a.size() > 1 else "player_a"
	DirAccess.make_dir_recursive_absolute(out)
	Game.new_game("Sprout", "")
	if a.has("collar"):
		Game.set_flag("collar_up")
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.42, 0.45, 0.5)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.75, 0.75, 0.8)
	env.environment.ambient_light_energy = 0.8
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-30, 30, 0)
	add_child(sun)
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 20.0
	cam.current = true
	RenderingServer.render_loop_enabled = false   # (needs --fixed-fps)
	var f: Figure3D = Figure3D.new().setup(model) as Figure3D
	add_child(f)
	for k in 6:
		await get_tree().process_frame
	var hb := f._skel.find_bone("Head")
	var head := [Transform3D.IDENTITY]
	f._skel.skeleton_updated.connect(func() -> void: head[0] = f._skel.global_transform * f._skel.get_bone_global_pose(hb))
	var n := 0
	for way: String in WAYS:
		f.eyes_on(f.global_transform * (WAYS[way] as Vector3) + Vector3(0, 1.6, 0))
		f.eyes_shut(0.0)
		await get_tree().create_timer(1.6).timeout
		for shut in [0.0, 1.0]:
			f.eyes_shut(shut)
			await get_tree().process_frame
			await get_tree().process_frame
			for v: Array in [["front", Vector3(0, 0.02, 1.0)], ["under", Vector3(-0.55, -0.5, 0.75)]]:
				if v[0] == "under" and shut == 1.0:
					continue
				var h: Transform3D = (head[0] as Transform3D).orthonormalized()
				var mid := h * Vector3(0, 0.02, 0.05)
				cam.global_position = mid + h.basis * (v[1] as Vector3)
				cam.look_at(mid, h.basis.y)
				RenderingServer.render_loop_enabled = true
				for i in 3:
					await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/%02d_%s_%s_%s.png" % [out, n, way, v[0], "shut" if shut > 0.0 else "open"])
				RenderingServer.render_loop_enabled = false
				n += 1
	RenderingServer.render_loop_enabled = true
	print("HEAD TURN PEEK: %d stills in %s" % [n, out])
	get_tree().quit()

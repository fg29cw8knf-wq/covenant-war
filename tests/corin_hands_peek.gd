extends Node3D
## Corin's hands in the moves he makes all day (27 December, new hands:
## tools/make_corin_hands.py): each hand from two sides in each clip.
## Stills in <dir>.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 480x400 --fixed-fps 20 \
##       res://tests/corin_hands_peek.tscn -- <dir> [model]

const CLIPS := [["idle", 0.6], ["walk", 0.45], ["talk", 1.2], ["duel_idle", 0.8], ["play_card", 0.7], ["cheer", 0.8]]


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var out: String = a[0] if a.size() > 0 else "/tmp/corin_hands"
	var model: String = a[1] if a.size() > 1 else "corin"
	DirAccess.make_dir_recursive_absolute(out)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.42, 0.45, 0.5)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.7, 0.7, 0.75)
	env.environment.ambient_light_energy = 0.8
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 40, 0)
	sun.light_energy = 1.2
	add_child(sun)
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 24.0
	cam.current = true
	for n in CLIPS.size():
		RenderingServer.render_loop_enabled = false   # (needs --fixed-fps)
		var clip: String = CLIPS[n][0]
		var f: Figure3D = Figure3D.new().setup(model) as Figure3D
		add_child(f)
		for k in 6:
			await get_tree().process_frame
		if clip == "walk":
			f.walking = true
		elif clip == "talk":
			f.talking = true
		elif clip != "idle":
			f.hold(clip)
		await get_tree().create_timer(CLIPS[n][1]).timeout
		f.anim.pause()
		f.set_process(false)
		await get_tree().process_frame
		for side: String in ["left", "right"]:
			var mid := f.palm_frame(side).origin
			var sx := 1.0 if side == "left" else -1.0
			for v: Array in [["front", Vector3(0.15 * sx, 0.12, 0.85)], ["out", Vector3(0.82 * sx, 0.2, -0.15)]]:
				cam.global_position = mid + (v[1] as Vector3)
				cam.look_at(mid, Vector3.UP)
				RenderingServer.render_loop_enabled = true
				for i in 4:
					await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/%d_%s_%s_%s.png" % [out, n, clip, side, v[0]])
				RenderingServer.render_loop_enabled = false
		f.queue_free()
	RenderingServer.render_loop_enabled = true
	print("CORIN HANDS PEEK: stills in ", out)
	get_tree().quit()

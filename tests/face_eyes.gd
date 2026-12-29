extends Node
## (29 December) Each model's eyes, square on, for Figure3D.EYES: 14 cm of the
## face, its middle 6.5 cm over the lips (MOUTHS), one picture each; with `face`
## after the names, how it looks with the lids and the brows moved as well
## (blink, up, worried, cross), in a row.
##   xvfb-run ... godot --rendering-driver opengl3 --resolution 360x360 --fixed-fps 30 --path . res://tests/face_eyes.tscn -- <dir> [face] [model ...]
const DrawHold = preload("res://tests/draw_hold.gd")


func _ready() -> void:
	var a := Array(OS.get_cmdline_user_args())
	var out := String(a[0])
	DirAccess.make_dir_recursive_absolute(out)
	var face := a.has("face")
	var names: Array = a.slice(1).filter(func(x): return String(x) != "face")
	if names.is_empty():
		names = Figure3D.MOUTHS.keys()
	DrawHold.start_keys()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.35, 0.37, 0.4)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1, 1, 1)
	env.ambient_light_energy = 0.75
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-25, 160, 0)
	sun.light_energy = 0.9
	add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 0.14 if not face else 0.24
	cam.near = 0.05
	cam.far = 5.0
	add_child(cam)
	cam.make_current()
	for nm: String in names:
		var fig: Figure3D = Figure3D.new().setup(nm) as Figure3D
		add_child(fig)
		await get_tree().process_frame
		var sk: Skeleton3D = fig._skel
		if sk == null or sk.find_bone("Head") < 0 or not Figure3D.MOUTHS.has(fig._model_name):
			print("no face: ", nm)
			fig.queue_free()
			continue
		if fig.anim != null:
			fig.anim.stop()
		sk.reset_bone_poses()
		await get_tree().process_frame
		var head := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head"))
		var b := head.basis.orthonormalized()
		var lips: Vector3 = (Figure3D.MOUTHS[fig._model_name] as Array)[0]
		var mid := head.origin + b * (Vector3(0, lips.y + (0.065 if not face else 0.05), 0) * 1.0)
		cam.look_at_from_position(mid + b.z * 1.2, mid, b.y)
		var looks: Array = [["", 0.0, 0.0, 0.0]]
		if face:
			looks = [["0plain", 0.0, 0.0, 0.0], ["1blink", 1.0, 0.0, 0.0], ["2up", 0.0, 1.0, 0.0], ["3worried", 0.0, 0.2, 1.0], ["4cross", 0.0, -0.4, -1.0]]
		for l: Array in looks:
			if face:
				fig.eyes_shut(float(l[1]))
				fig.brows(float(l[2]), float(l[3]), 0.0)
				fig._set_jaw()
			DrawHold.hold()
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			DrawHold.release()
			var img := get_viewport().get_texture().get_image()
			img.save_png(out.path_join("%s%s.png" % [nm, l[0]]))
		print("eyes: ", nm, " lips ", lips)
		fig.queue_free()
		await get_tree().process_frame
	RenderingServer.render_loop_enabled = true
	get_tree().quit()

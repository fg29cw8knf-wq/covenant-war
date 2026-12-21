extends Node3D
## Gary's open lantern crate (21 December, AshfordP1.crate: lantern_crate.glb
## and the lanterns packed in it) on its own, lit as at dusk, from the
## front, the side, above and behind, without the village (which this
## machine can't draw): for checking the lanterns sit inside its walls and on
## its floor, nothing through the wood.
##   VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a -s "-screen 0 1280x720x24" \
##       godot --rendering-driver vulkan --resolution 960x540 --path . res://tests/crate_model_peek.tscn -- <dir>

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var out := String(a[0]) if a.size() > 0 else "/tmp/crate_model"
	DirAccess.make_dir_recursive_absolute(out)
	# (the village's materials only: left out of the tree, it builds nothing)
	var v := AshfordVillage.new()
	v.make_materials()
	var c := AshfordP1.crate(v)
	add_child(c)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.12, 0.13, 0.17)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.6, 0.62, 0.7)
	e.ambient_light_energy = 0.5
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.glow_enabled = true
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 35, 0)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	add_child(sun)
	var floor := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(6, 6)
	floor.mesh = pm
	add_child(floor)
	var cam := Camera3D.new()
	cam.fov = 40
	add_child(cam)
	var size: Vector3 = c.get_meta("size")
	var mid := Vector3(0, size.y * 0.6, 0)
	var views := {"front": Vector3(0, 0.7, 1.3), "side": Vector3(1.3, 0.6, 0.2), "above": Vector3(0.15, 1.5, 0.5), "back": Vector3(-0.3, 0.8, -1.2)}
	for k in views:
		cam.position = mid + views[k]
		cam.look_at(mid, Vector3.UP)
		for f in 4:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/crate_%s.png" % [out, k])
	print("CRATE MODEL PEEK: size %s, %d packed lanterns" % [size, c.find_children("Packed*", "", false, false).size()])
	v.free()
	get_tree().quit()

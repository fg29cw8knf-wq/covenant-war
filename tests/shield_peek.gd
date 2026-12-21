extends Node3D
## The taproom's west wall over the bar (21 December): Gary's model of
## Bram's shield and sword where the drawn one hung (InnRooms._shield_model),
## Bram behind the bar in his Smart Mesh body, and Player A with his card
## case, built without the village (which this machine can't draw).
##   VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a -s "-screen 0 1280x720x24" \
##       godot --rendering-driver vulkan --resolution 960x540 --path . res://tests/shield_peek.tscn -- <dir> [shapes]
## `shapes`: the shield as it was drawn, for a before.

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var out := String(a[0]) if a.size() > 0 else "/tmp/shield"
	DirAccess.make_dir_recursive_absolute(out)
	InnRooms.shield_shapes = a.has("shapes")
	Game.new_game("Sprout", "")
	Game.set_flag("first_deck")
	var v := AshfordVillage.new()
	v.spread = true   # (in the tree, but nothing of the village built)
	add_child(v)
	v.make_materials()
	var e: Dictionary = InnRooms.eve(v)
	var root: Node3D = e.root
	var env := WorldEnvironment.new()
	var en := Environment.new()
	en.background_mode = Environment.BG_COLOR
	en.background_color = Color(0.05, 0.05, 0.07)
	en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	en.ambient_light_color = Color(0.75, 0.6, 0.45)
	en.ambient_light_energy = 0.35
	en.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = en
	add_child(env)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.75, 0.45)
	lamp.light_energy = 2.2
	lamp.omni_range = 7.0
	lamp.shadow_enabled = true
	root.add_child(lamp)
	lamp.position = Vector3(-1.6, 2.4, 1.0)
	var bram := Figure3D.make("bram")
	root.add_child(bram)
	bram.position = Vector3(InnRooms.BAR_X - 0.75, 0, 0.6)
	if bram is Figure3D:
		(bram as Figure3D).snap_face(Vector3(1, 0, 0))
	var me := Figure3D.make("player")
	root.add_child(me)
	me.position = Vector3(-1.4, 0, 0.3)
	if me is Figure3D:
		(me as Figure3D).snap_face(Vector3(0, 0, 1))
	var cam := Camera3D.new()
	cam.fov = 45
	root.add_child(cam)
	for k in 20:
		await get_tree().process_frame
	var views := {
		"wall": [Vector3(-1.2, 1.9, 1.3), Vector3(-4.5, 2.4, 1.3)],
		"shield": [Vector3(-3.0, 2.3, 1.35), Vector3(-4.6, 2.45, 1.35)],
		"bram": [Vector3(-1.5, 1.7, 0.6), Vector3(-4.0, 1.4, 0.6)],
		"case": [Vector3(-2.15, 1.25, 1.15), Vector3(-1.53, 0.95, 0.39)],
		"case_side": [Vector3(-2.3, 1.05, 0.35), Vector3(-1.53, 0.95, 0.35)],
	}
	for k in views:
		cam.position = views[k][0]
		cam.look_at(root.to_global(views[k][1]), Vector3.UP)
		for f in 4:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s%s.png" % [out, k, "_before" if InnRooms.shield_shapes else ""])
	var apw := me.find_child("AnimationPlayer", true, false) as AnimationPlayer
	for t in [0.3, 0.6, 0.9]:
		apw.play("walk")
		apw.seek(t, true)
		apw.pause()
		cam.position = Vector3(-2.15, 1.2, 1.1)
		cam.look_at(root.to_global(Vector3(-1.53, 0.95, 0.39)), Vector3.UP)
		for f in 4:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/case_walk_%.1f.png" % [out, t])
	print("SHIELD PEEK: shield model %s, case %s" % [root.get_node_or_null("BramShield") != null,
		me.find_child("CardCase", true, false) != null])
	var cs := me.find_child("Case", true, false) as Node3D
	if cs != null:
		var sk := me.find_child("Skeleton3D", true, false) as Skeleton3D
		var hips := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Hips"))
		print("SHIELD PEEK: case at %s (from the feet %s), scale %s; hips at %s" % [cs.global_position, me.to_local(cs.global_position), cs.global_transform.basis.get_scale(), hips.origin])
		var inv := sk.global_transform.affine_inverse()
		for clip in ["idle", "walk", "talk"]:
			var ap := me.find_child("AnimationPlayer", true, false) as AnimationPlayer
			for t in [0.0, 0.3, 0.6, 0.9]:
				ap.play(clip)
				ap.seek(t, true)
				await get_tree().process_frame
				await get_tree().process_frame
				var pts := []
				for b in ["RightForeArm", "RightHand", "RightHandMiddle1"]:
					pts.append(inv * (sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b))).origin)
				print("SHIELD PEEK: %s %.1f: case %s, right elbow %s wrist %s knuckles %s" % [clip, t, inv * cs.global_position, pts[0], pts[1], pts[2]])
	get_tree().quit()

extends Node3D
## The Great Lantern's hoist with the player's three lanterns on it, drawn
## without the village (22 December, Gary: "Putting lanterns on pole can you
## make that look better you can't see rope clearly or what's really
## happening with the lanterns and they are just stacked on top of each
## other"): the line, its hook and what hangs from it at hand height, from
## where the scene's camera stands as he hangs them (AshfordP1._hook_cam's
## first place), wider, and hauled to the top hook; a post and a crossbeam
## stand in for the Great Lantern.
##   VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a -s "-screen 0 1280x720x24" \
##       godot --rendering-driver vulkan --resolution 960x540 --path . res://tests/hoist_peek.tscn -- <dir> [old]
## `old`: as it was (AshfordP1.hoist_old), for a before.

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var out := String(a[0]) if a.size() > 0 else "/tmp/hoist"
	DirAccess.make_dir_recursive_absolute(out)
	var old := a.has("old")
	AshfordP1.hoist_old = old
	Game.new_game("Sprout", "")
	var v := AshfordVillage.new()
	v.spread = true
	add_child(v)
	v.make_materials()
	var env := WorldEnvironment.new()
	var en := Environment.new()
	en.background_mode = Environment.BG_COLOR
	en.background_color = Color(0.45, 0.6, 0.78)
	en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	en.ambient_light_color = Color(0.7, 0.75, 0.85)
	en.ambient_light_energy = 0.6
	en.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = en
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 150, 0)
	sun.light_energy = 1.3
	sun.shadow_enabled = true
	add_child(sun)
	var g := Node3D.new()
	add_child(g)
	var base := Vector3(0, v.height(0, 0), 0)
	var grass := StandardMaterial3D.new()
	grass.albedo_color = Color(0.3, 0.42, 0.2)
	v.box(g, Vector3(30, 0.1, 30), base + Vector3(0, -0.05, 0), grass)
	# a post and a crossbeam where the Great Lantern stands
	v.cyl(g, 0.16, 0.2, 6.3, base + Vector3(0, 3.15, 0), v.mats.beam_v, 12)
	v.box(g, Vector3(3.0, 0.14, 0.14), base + Vector3(0, 6.2, 0), v.mats.beam)
	AshfordP1._dress_hoist(v, g)
	var hoist: Node3D = v.get_meta("p1_hoist")
	var hook: Node3D = hoist.get_node("Hook")
	var me := Figure3D.make("player")
	g.add_child(me)
	me.global_position = base + AshfordP1.HOOK_STAND
	if me is Figure3D:
		(me as Figure3D).snap_face(base + AshfordP1.LOW_HOOK - me.global_position)
	var bram := Figure3D.make("bram")
	g.add_child(bram)
	bram.global_position = base + Vector3(2.23, 0, 2.34)
	if bram is Figure3D:
		(bram as Figure3D).snap_face(me.global_position - bram.global_position)
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	for k in 12:
		await get_tree().process_frame
	var look := base + AshfordP1.LOW_HOOK
	var work := look + (Vector3(0, 0.25, 0) if old else AshfordP1.HOOK_WORK_LOOK)
	var from := look + (Vector3(2.1, 0.15, -2.0) if old else AshfordP1.HOOK_CAM_FROM)
	var lens := 40.0 if old else AshfordP1.HOOK_WORK_LENS
	var tag := "_before" if old else ""
	# the empty line; then one, two and three hung
	await _shot(cam, from, work, lens, "%s/0_empty%s.png" % [out, tag])
	var drops: Array = []
	for k in 3:
		var l := AshfordP1.own_lantern(v)
		drops.append(AshfordP1._hang_on(v, hook, l, k))
		if k == 1 and me is Figure3D:
			# his right hand at the middle hook, as it is hanging the last
			var to := Node3D.new()
			hook.add_child(to)
			to.position = AshfordP1.hang_point(2) + Vector3(0, 0.02, 0.07)
			(me as Figure3D).reach(null, to, 0.2)
		for f in 10:
			await get_tree().process_frame
		await _shot(cam, from, work, lens, "%s/%d_hung%s.png" % [out, k + 1, tag])
	# a moment into its swing
	AshfordP1._swing(drops[2])
	for f in 6:
		await get_tree().process_frame
	await _shot(cam, from, work, lens, "%s/4_swing%s.png" % [out, tag])
	if me is Figure3D:
		(me as Figure3D).let_go(0.1)
	# the whole line, from where the haul's picture has pulled back to
	var far := from + (from - look).normalized() * 2.4 + Vector3(0, -0.5, 0)
	await _shot(cam, far, look.lerp(base + AshfordP1.TOP_HOOK, 0.5), 42.0, "%s/5_line%s.png" % [out, tag])
	# up on the top hook
	AshfordP1._set_hook(v, AshfordP1.TOP_HOOK + Vector3(0, -0.08, 0))
	for f in 4:
		await get_tree().process_frame
	await _shot(cam, far, base + AshfordP1.TOP_HOOK + Vector3(0, -0.45, 0), 42.0, "%s/6_top%s.png" % [out, tag])
	await _shot(cam, base + Vector3(4.5, 1.7, 5.5), base + AshfordP1.TOP_HOOK + Vector3(-0.6, -0.6, 0), 30.0, "%s/7_top_from_green%s.png" % [out, tag])
	# the cleat and the hauling end
	await _shot(cam, base + AshfordP1.STAKE + Vector3(-1.3, 1.25, 0.9), base + AshfordP1.STAKE + AshfordP1.CLEAT, 30.0, "%s/8_cleat%s.png" % [out, tag])
	print("HOIST PEEK: done")
	get_tree().quit()


func _shot(cam: Camera3D, from: Vector3, look: Vector3, lens: float, path: String) -> void:
	cam.global_position = from
	cam.look_at(look, Vector3.UP)
	cam.fov = lens
	for f in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("HOIST PEEK: ", path)

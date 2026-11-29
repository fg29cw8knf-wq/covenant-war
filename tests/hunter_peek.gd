extends Node
## Stills of the hooded figure on its own (29 November, Gary: "When hooded
## figure reaches out his hands they are all distorted in fact everytime we
## see the hooded figure its model looks broken with holes in it"): the White
## Sky's Hunter (WhiteSky.Hunter, as the walk, the rim, the duel and the look
## back all have it: its wind shader, its normal map, its idle) on a plain
## snowfield in a cold key light and a fill, from the front, three-quarters,
## the side, behind and far off; then its arm put out to a point in front of
## it as it reaches for the child (reach_for, and its shard_cast), close and
## from the side; and its cards raised.
##   VK_ICD_FILENAMES=<lvp_icd.json> xvfb-run -a -s "-screen 0 1280x720x24" godot \
##       --rendering-driver vulkan --rendering-method forward_plus --resolution 960x540 \
##       --path . res://tests/hunter_peek.tscn -- <out_dir> [tag]
var out := "/tmp/hunter_peek"
var tag := ""
var how := "both"   # the reach: "both" (its arm put out and its shard_cast, as the rim has it), "aim", "clip"
var cam: Camera3D


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0: out = a[0]
	if a.size() > 1: tag = a[1] + "_"
	if a.size() > 2: how = a[2]
	DirAccess.make_dir_recursive_absolute(out)
	_run.call_deferred()


func _shot(name: String) -> void:
	for k in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s%s.png" % [out, tag, name])
	print("hunter_peek: ", name)


func _view(pos: Vector3, look: Vector3, fov := 40.0) -> void:
	cam.position = pos
	cam.fov = fov
	cam.look_at(look, Vector3.UP)


func _run() -> void:
	get_window().size = Vector2i(960, 540)
	var stage := Node3D.new()
	add_child(stage)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.5, 0.55, 0.66)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.55, 0.6, 0.75)
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	stage.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-30, 35, 0)
	sun.light_energy = 1.6
	sun.light_color = Color(0.85, 0.9, 1.0)
	sun.shadow_enabled = true
	stage.add_child(sun)
	var floor_mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(30, 30)
	floor_mi.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.8, 0.83, 0.9)
	floor_mi.material_override = fm
	stage.add_child(floor_mi)
	cam = Camera3D.new()
	stage.add_child(cam)
	cam.current = true
	var h := WhiteSky.Hunter.new()
	stage.add_child(h)
	h.scale = Vector3.ONE * 1.15
	h.look_at_dir(Vector3(0, 0, 1))
	h._set_fade(1.0)
	h.wind(0.6)
	for k in 30:
		await get_tree().process_frame
	var mid := Vector3(0, 1.3, 0)
	_view(Vector3(0, 1.6, 4.2), mid)
	await _shot("1_front")
	_view(Vector3(2.8, 1.7, 3.0), mid)
	await _shot("2_three_quarter")
	_view(Vector3(4.2, 1.4, 0.2), mid)
	await _shot("3_side")
	_view(Vector3(-1.4, 1.8, -4.0), mid)
	await _shot("4_behind")
	_view(Vector3(0.6, 2.4, 1.3), Vector3(0, 2.0, 0.1), 38.0)
	await _shot("5_hood_close")
	_view(Vector3(3.0, 3.0, 16.0), mid, 22.0)
	await _shot("6_far")
	# the arm put out, as for the child on the rim
	var at := h.global_position + Vector3(-0.3, 1.2, 1.6)
	if how != "clip":
		h.reach_for(at, 0.4)
	if how != "aim":
		h.act("shard_cast")
	for k in 40:
		await get_tree().process_frame
	# (the camera on its right hand, wherever the move has put it)
	# (read inside the skeleton's own pass, after the arm is put out)
	var got := [mid]
	if h._skel != null and h._skel.find_bone("RightHand") >= 0:
		var sk := h._skel
		var on_upd := func() -> void:
			got[0] = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("RightHand")).origin
		sk.skeleton_updated.connect(on_upd)
		for k in 3:
			await get_tree().process_frame
		sk.skeleton_updated.disconnect(on_upd)
	var hand: Vector3 = got[0]
	print("hunter_peek: right hand at ", hand)
	_view(Vector3(2.6, 1.9, 3.6), Vector3(0, 1.5, 0.4))
	await _shot("7_reach_three_quarter")
	_view(Vector3(4.2, 1.6, 0.8), Vector3(0, 1.5, 0.6))
	await _shot("8_reach_side")
	_view(hand + Vector3(0.5, 0.15, 0.7), hand, 30.0)
	await _shot("9_reach_hand_close")
	h.drop_arm(0.2)
	h.raise_cards()
	for k in 30:
		await get_tree().process_frame
	_view(Vector3(0.4, 1.9, 4.0), Vector3(0, 1.8, 0))
	await _shot("10_cards")
	print("HUNTER PEEK: done in ", out)
	get_tree().quit()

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
	if how == "claim":
		await _claim_looks(h, e, fm)
		print("HUNTER PEEK: done in ", out)
		get_tree().quit()
		return
	if how == "arms":
		await _arm_looks(h)
		print("HUNTER PEEK: done in ", out)
		get_tree().quit()
		return
	if how == "poses":
		await _pose_looks(h, e, sun, fm)
		print("HUNTER PEEK: done in ", out)
		get_tree().quit()
		return
	if how == "burn" or how == "gust":
		await _burn_looks(h, e, sun, fm)
		print("HUNTER PEEK: done in ", out)
		get_tree().quit()
		return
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


## (30 November, Gary: "Shadow hunters form looks weird before he
## disappears") Its two goings, as the game films them, a still every few
## tenths of a second: "burn", the end of Bram's duel (WhiteSky._hunter_burns:
## its cards torn away, an arm up against the light, driven back, burned from
## the hem up; from WhiteSky.FIN_ON_HUNTER's camera, in the dark with the
## light on it from in front), and "gust", the walk out (it stands on its
## rim, seen from behind and above, and comes apart: burn_away, cold).
func _burn_looks(h: WhiteSky.Hunter, e: Environment, sun: DirectionalLight3D, fm: StandardMaterial3D) -> void:
	e.background_color = Color(0.02, 0.03, 0.07)
	e.ambient_light_color = Color(0.3, 0.37, 0.58)
	e.ambient_light_energy = 0.5
	e.glow_enabled = true
	e.glow_intensity = 0.55
	fm.albedo_color = Color(0.42, 0.46, 0.6)
	sun.rotation_degrees = Vector3(-24.0, 160.0, 0.0)   # (low, from behind it)
	sun.light_color = Color(0.76, 0.74, 1.0)
	sun.light_energy = 1.7
	var hp := h.position
	if how == "burn":
		var face := OmniLight3D.new()   # (the Last Page's light on it, from the Circle)
		face.light_color = WhiteSky.PAGE_PAPER
		face.light_energy = 5.0
		face.omni_range = 9.0
		face.position = hp + Vector3(0, 1.6, 2.4)
		add_child(face)
		h.wind(0.0)
		h.raise_cards()
		for k in 16:
			await get_tree().process_frame
		var c: Array = WhiteSky.FIN_ON_HUNTER
		var from: Vector3 = hp + c[0]
		var look: Vector3 = hp + (c[1] as Vector3) * WhiteSky.HUNTER_SCALE
		_view(from, look, float(c[2]))
		await _shot("b0_before")
		h.burn_cards(Vector3(0.0, 2.5, 6.6))
		for k in 3:
			await get_tree().process_frame
		var hood := hp + Vector3(0, 2.15 * WhiteSky.HUNTER_SCALE, 0)
		if WhiteSky.FIN_ARM_UP:
			h.reach_for(hood + Vector3(0.0, 0.25, 1.2), 0.35, "Left")
		else:
			h.recoil(1.0, 0.45)
			h.wind(1.25)
		create_tween().tween_property(h, "position", hp + Vector3(0, 0, -0.55), 0.5)
		for k in 4:
			await get_tree().process_frame
		await _shot("b1_arm_up")
		_view(from.lerp(look, 0.06), look, float(c[2]) - 1.5)
		h.burn_away(WhiteSky.FIN_BURN, WhiteSky.PAGE_PAPER)
		for i in 12:
			for k in 2:
				await get_tree().process_frame
			await _shot("b%02d_burn_%02d" % [2 + i, int(h.burning * 100.0)])
	else:
		h.scale = Vector3.ONE
		h.wind(0.7)
		h.hem_ash(true)
		var cold := OmniLight3D.new()
		cold.light_color = Color(0.72, 0.8, 1.0)
		cold.light_energy = 0.4
		cold.omni_range = 4.5
		cold.position = Vector3(0.0, 2.0, 1.6)
		h.add_child(cold)
		e.background_color = Color(0.2, 0.2, 0.26)   # (first light)
		for k in 20:
			await get_tree().process_frame
		_view(hp + Vector3(1.3, 2.6, -4.4), hp + Vector3(0, 1.0, 14.0), 30.0)
		await _shot("g0_watching")
		h.hem_ash(false)
		h.burn_away(2.2, Color(0.62, 0.68, 0.85), true)
		for i in 6:
			for k in 4:
				await get_tree().process_frame
			await _shot("g%d_gone_%02d" % [1 + i, int(h.burning * 100.0)])


## Ways it might take the light at the end of the duel, each from the
## finale's camera and from its side: as it stands, its own hit_react,
## recoil() alone, and the two together.
## "claim" (30 November): its one line, "The child is owed.", as the duel
## films it (WhiteSky._hunter_claims: the film's own shot of it from Bram's
## side, _on_hunter, creeping in): with its fan of cards raised, which stood
## right across its hood, and then sunk and opened (Hunter.part_cards).
func _claim_looks(h: WhiteSky.Hunter, e: Environment, fm: StandardMaterial3D) -> void:
	e.background_color = Color(0.62, 0.66, 0.86)
	fm.albedo_color = Color(0.7, 0.74, 0.92)
	h.wind(0.35)
	h._ap.play("idle", 0.0)
	h.raise_cards()
	for k in 40:
		await get_tree().process_frame
	var hd := h.position + Vector3(0, 1.75 * WhiteSky.HUNTER_SCALE, 0)
	var look := hd + Vector3(0, 0.15, 0)
	for near in [0.35, 0.0]:
		var from: Vector3 = hd + Vector3(1.5, 1.2, 7.6).lerp(Vector3(1.1, 0.9, 4.6), near)
		_view(from, look, 19.0)
		await _shot("claim_up_%d" % int(near * 100.0))
	h.part_cards(1.0, 0.5)
	for k in 30:
		await get_tree().process_frame
	for near in [0.35, 0.0]:
		var from2: Vector3 = hd + Vector3(1.5, 1.2, 7.6).lerp(Vector3(1.1, 0.9, 4.6), near)
		_view(from2, look, 19.0)
		await _shot("claim_parted_%d" % int(near * 100.0))
		_view(from2.lerp(look, 0.1), look, 17.0)
		await _shot("claim_parted_in_%d" % int(near * 100.0))
	h.part_cards(0.0, 0.5)
	for k in 30:
		await get_tree().process_frame
	_view(hd + Vector3(1.36, 1.1, 6.55), look, 19.0)
	await _shot("claim_back_up")


func _pose_looks(h: WhiteSky.Hunter, e: Environment, sun: DirectionalLight3D, fm: StandardMaterial3D) -> void:
	e.background_color = Color(0.16, 0.18, 0.26)
	fm.albedo_color = Color(0.42, 0.46, 0.6)
	h.wind(0.0)
	var hp := h.position
	var c: Array = WhiteSky.FIN_ON_HUNTER
	var from: Vector3 = hp + c[0]
	var look: Vector3 = hp + (c[1] as Vector3) * WhiteSky.HUNTER_SCALE
	var views := [[from, look, float(c[2])], [hp + Vector3(5.0, 1.5, 0.3), hp + Vector3(0, 1.5, 0), 34.0]]
	var ways := [["stand", "", 0.0], ["hit_react", "hit_react", 0.0], ["recoil", "", 1.0], ["both", "hit_react", 1.0], ["look_up", "look_up", 0.0], ["recoil_wind", "", 1.0]]
	for w in ways:
		h._ap.play("idle", 0.0)
		h.recoil(0.0, 0.0)
		h.wind(1.2 if String(w[0]) == "recoil_wind" else 0.0)
		for k in 6:
			await get_tree().process_frame
		if String(w[1]) != "":
			h._ap.play(String(w[1]), 0.1)
		h.recoil(float(w[2]), 0.3)
		for k in 16:
			await get_tree().process_frame
		for vi in views.size():
			_view(views[vi][0], views[vi][1], views[vi][2])
			await _shot("p_%s_%d" % [w[0], vi])


## (30 November, evening, Gary: "Shard hunter arms are still weird and
## deformed") Its arms, as tools/hunter_arms.py remade them: at rest from
## four sides and close on a hand; then the reach for the child as the rim
## films it (WhiteSky._the_demand: from beside it on its left, close, the
## child down in the bowl 8.6 m off and under it), a still every half second
## of it, the same from where Bram stands, close on the hand, and its cards
## raised (its "intimidate").
func _arm_looks(h: WhiteSky.Hunter) -> void:
	h.scale = Vector3.ONE
	var mid := Vector3(0, 1.3, 0)
	_view(Vector3(0, 1.5, 4.4), mid)
	await _shot("arms_1_front")
	_view(Vector3(3.0, 1.6, 3.0), mid)
	await _shot("arms_2_its_left")
	_view(Vector3(-3.0, 1.6, 3.0), mid)
	await _shot("arms_3_its_right")
	_view(Vector3(4.2, 1.4, 0.3), mid)
	await _shot("arms_4_side")
	_view(Vector3(1.7, 1.25, 1.5), Vector3(0.45, 1.15, 0.5), 34.0)
	await _shot("arms_5_left_hand_close")
	# the reach, from the rim's own camera
	var child := Vector3(0.0, -1.9, 8.6)
	var p0 := Vector3(3.3, 1.95, 1.0)
	var arm_at := Vector3(0.0, 1.72, 0.45)
	_view(p0, arm_at, 30.0)
	if "cast" in OS.get_cmdline_user_args():
		h.act("shard_cast", 0.4)   # (as it was until 30 November: both arms thrown wide first)
	else:
		h.lean_in(1.0, WhiteSky.DEMAND_REACH)
	h.reach_for(child, WhiteSky.DEMAND_REACH)
	var el := 0.0
	var k := 0
	# (run with --fixed-fps 10 these are a third of a second apart: a still
	# takes three frames)
	for want: float in [0.3, 0.6, 0.9, 1.2, 1.5, 1.8, 2.1, 2.4, 2.7]:
		while el < want - 0.3:
			await get_tree().process_frame
			el += get_process_delta_time()
		k += 1
		await _shot("arms_6_reach_%d" % k)
		el += 0.3
	_view(Vector3(0.95, -1.65, 11.6), Vector3(0.0, -1.45 + 2.6, 5.6 - 4.0), 40.0)
	await _shot("arms_7_from_bram")
	_view(Vector3(0.6, 0.2, 5.2), Vector3(0.0, 1.55, 0.6), 30.0)
	await _shot("arms_7b_from_below")
	# close on the hand put out (read inside the skeleton's own pass)
	var got := [mid]
	if h._skel != null and h._skel.find_bone("RightHand") >= 0:
		var sk := h._skel
		var on_upd := func() -> void:
			got[0] = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("RightHand")).origin
		sk.skeleton_updated.connect(on_upd)
		for q in 3:
			await get_tree().process_frame
		sk.skeleton_updated.disconnect(on_upd)
	var hand: Vector3 = got[0]
	print("hunter_peek: right hand at ", hand)
	_view(hand + Vector3(1.1, 0.25, 0.25), hand + Vector3(0, -0.05, 0.05), 30.0)
	await _shot("arms_8_hand_close")
	_view(hand + Vector3(-0.9, 0.3, 0.6), hand + Vector3(0, -0.05, 0.0), 30.0)
	await _shot("arms_8b_hand_other_side")
	# its cards: the lead into the duel
	h.drop_arm(0.7)
	h.act("intimidate", 0.35)
	h.raise_cards()
	_view(Vector3(2.4, 1.7, 4.2), Vector3(0, 1.6, 0), 38.0)
	el = 0.0
	k = 0
	for want: float in [0.6, 1.2, 1.9]:
		while el < want:
			await get_tree().process_frame
			el += get_process_delta_time()
		k += 1
		await _shot("arms_9_cards_%d" % k)

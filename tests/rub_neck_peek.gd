extends Node
## Stills of the hero rubbing the side of his neck, stood (2 December, night,
## Gary's "1 yes": after waking with a start in the attic he rubs his neck
## where it burned, AshfordP1._rub_neck, in place of a stretch). The attic
## can't be drawn on a machine with 7 GB, so his model is stood on its own in
## a plain light, the hand put on his neck as _rub_neck puts it, and drawn
## from the front, three-quarters, his side and the attic's camera height, as
## it comes up, through the rub and down.
##
##   VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a -s "-screen 0 1280x720x24" godot \
##       --rendering-driver vulkan --rendering-method forward_plus --resolution 960x540 \
##       --fixed-fps 30 --path . res://tests/rub_neck_peek.tscn -- <dir>

var out := "/tmp/rub_neck"
var cam: Camera3D


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	get_window().size = Vector2i(960, 540)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.16, 0.17, 0.2)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.55, 0.55, 0.6)
	e.ambient_light_energy = 0.7
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 30, 0)
	sun.light_energy = 1.4
	add_child(sun)
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	var f := Figure3D.new().setup("player_a") as Figure3D
	add_child(f)
	f.position = Vector3.ZERO
	await _frames(6)
	if args.has("sweat"):
		# (3 December, night, Gary's "3": the sweat on his face and neck,
		# Figure3D.sweat: dry, damp and soaked, close and at the attic's
		# distance, in a low warm light from one side as the window's; with
		# `mask`, where it is painted green)
		sun.rotation_degrees = Vector3(-12, 65, 0)
		sun.light_color = Color(1.0, 0.82, 0.62)
		sun.light_energy = 1.7
		e.ambient_light_color = Color(0.42, 0.45, 0.55)
		e.ambient_light_energy = 0.55
		e.background_color = Color(0.1, 0.1, 0.13)
		var hd := f.bone_pos("Head")
		var nk2 := f.bone_pos("Neck")
		var fw2 := f.facing()
		fw2.y = 0.0
		fw2 = fw2.normalized()
		var rt2 := fw2.cross(Vector3.UP).normalized()
		var look := hd * 0.6 + nk2 * 0.4
		var vs := [["close", look + (fw2 * 0.8 - rt2 * 0.6).normalized() * 0.62, 30.0],
			["front", look + fw2 * 0.75, 30.0],
			["neck", look + (fw2 * 0.3 - rt2).normalized() * 0.7 + Vector3(0, -0.05, 0), 30.0],
			["attic", look + (fw2 * 0.6 - rt2).normalized() * 2.2 + Vector3(0, 0.1, 0), 30.0]]
		var ks := [["0_dry", 0.0], ["1_damp", 0.5], ["2_soaked", 1.0]]
		if args.has("mask"):
			ks = [["mask", 1.0]]
			for pair: Array in f._jaw_mats:
				(pair[1] as ShaderMaterial).set_shader_parameter("sweat_debug", true)
		for kk in ks:
			f.sweat(float(kk[1]))
			if args.has("mask"):
				for pair: Array in f._jaw_mats:
					(pair[1] as ShaderMaterial).set_shader_parameter("sweat_debug", true)
			for v in vs:
				cam.global_position = v[1]
				cam.look_at(look, Vector3.UP)
				cam.fov = float(v[2])
				await _frames(3)
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(out.path_join("sweat_%s_%s.png" % [kk[0], v[0]]))
		# (3 December, night, Gary's "2 yes": the drop on its way down the
		# side of his face the close camera sees, a third, two thirds and
		# nearly off his jaw; `mask` paints it red, the wet hair blue)
		f.sweat(0.9)
		if args.has("nohair"):
			for pair: Array in f._jaw_mats:
				(pair[1] as ShaderMaterial).set_shader_parameter("wet_hair_row", 0)
		var side := f.face_side_to(vs[0][1])
		f.drip(side, 100.0)
		if f._drip_tw != null:
			f._drip_tw.kill()
		for dk in [0.3, 0.62, 0.9]:
			f._set_drip(dk)
			for v in [vs[0], vs[2]]:
				cam.global_position = v[1]
				cam.look_at(look, Vector3.UP)
				cam.fov = float(v[2])
				await _frames(3)
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(out.path_join("drip_%s%.2f_%s.png" % ["mask_" if args.has("mask") else "", dk, v[0]]))
		print("rub_neck_peek: sweat ", f.sweat_now(), " drip side ", side, " done in ", out)
		get_tree().quit()
		return
	if args.has("pant"):
		# (2 December, night: his hard breathing, Figure3D.pant, from his side:
		# a breath in and a breath out, and from the front)
		f.pant(1.0, 1.0, 0.01)
		var nk := f.bone_pos("Neck")
		var fw := f.facing()
		var rt := fw.cross(Vector3.UP).normalized()
		for v in [["side", nk + rt * 1.1 + Vector3(0, -0.1, 0)], ["front", nk + fw * 1.2 + Vector3(0, -0.1, 0)]]:
			cam.global_position = v[1]
			cam.look_at(nk + Vector3(0, -0.2, 0), Vector3.UP)
			cam.fov = 34.0
			var hm = f._skel.get_node("Heave")
			for want in [["out", 0.0], ["in", PI]]:
				hm.phase = float(want[1]) - 1.0 / 30.0 * TAU * hm.rate
				await _frames(2)
				hm.phase = float(want[1])
				hm.rate = 0.0
				await _frames(2)
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(out.path_join("pant_%s_%s.png" % [v[0], want[0]]))
				hm.rate = 1.0
		print("rub_neck_peek: done in ", out)
		get_tree().quit()
		return
	var mi := SealMark.mark_on(f)
	await _frames(3)
	var n := mi.global_transform.basis.z.normalized()
	var up_skin := (Vector3.UP - n * Vector3.UP.dot(n)).normalized()
	var across := up_skin.cross(n).normalized()
	var t := Node3D.new()
	mi.get_parent().add_child(t)
	var pt := (mi.get_parent() as Node3D).global_transform.affine_inverse()
	t.global_position = mi.global_position + n * AshfordP1.NECK_HAND_OUT - up_skin * AshfordP1.RUB_DOWN_BY
	var base := t.position
	var al := pt.basis * across
	var ul := pt.basis * up_skin
	var fwd := f.facing()
	fwd.y = 0.0
	fwd = fwd.normalized()
	var right := fwd.cross(Vector3.UP).normalized()
	var neck := f.bone_pos("Neck")
	var head := f.bone_pos("Head")
	f.elbow_to("right", f.bone_pos("RightArm") + Vector3.DOWN * 0.24 + right * 0.14 + fwd * 0.06)
	var from_l := pt * (f.bone_pos("RightHand") + Vector3.UP * 0.04)
	var by_l := pt * (f.bone_pos("RightArm") + right * 0.1 + fwd * 0.12 + Vector3.DOWN * 0.12)
	t.position = from_l
	f._reach("right", t, 0.08)
	var views := [["front", neck + fwd * 1.3 + Vector3(0, 0.05, 0)], ["three_quarter", neck + (fwd + right).normalized() * 1.3],
		["side", neck + right * 1.2], ["attic", neck + (fwd * 0.6 + right).normalized() * 2.2 + Vector3(0, 0.15, 0)]]
	var upn := int(AshfordP1.RUB_UP * 30.0)
	for i in upn + 1:
		var u := smoothstep(0.0, 1.0, float(i) / float(upn))
		var q := 1.0 - u
		t.position = from_l * q * q + by_l * 2.0 * q * u + base * u * u
		await _frames(1)
		if i == upn / 3 or i == 2 * upn / 3:
			await _views(views.slice(0, 2), neck, head, "1_coming_up_%d" % i)
	var steps := int(AshfordP1.RUB_SECS * 30.0)
	for i in steps:
		var u := float(i) / float(steps)
		var a := u * TAU * AshfordP1.RUB_TURNS
		t.position = base + (al * cos(a) + ul * sin(a) * 0.7) * AshfordP1.RUB_R * sin(u * PI)
		await _frames(1)
		if i == steps / 4:
			await _views(views, neck, head, "2_rubbing")
	f._reach("right", null, AshfordP1.RUB_DOWN)
	await _frames(int(AshfordP1.RUB_DOWN * 30.0 * 0.5))
	await _views(views.slice(0, 1), neck, head, "3_going_down")
	print("rub_neck_peek: done in ", out)
	get_tree().quit()


func _views(views: Array, neck: Vector3, head: Vector3, nm: String) -> void:
	for v in views:
		cam.global_position = v[1]
		cam.look_at((neck * 0.6 + head * 0.4) + Vector3(0, -0.12, 0), Vector3.UP)
		cam.fov = 34.0
		await _frames(2)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("%s_%s.png" % [nm, v[0]]))


func _frames(k: int) -> void:
	for i in k:
		await get_tree().process_frame

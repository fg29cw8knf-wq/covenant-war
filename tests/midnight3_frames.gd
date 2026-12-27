extends Node
## The start pictures for the midnight film's part 3 (27 December, Gary's yes
## to the 21 shots; docs/script/films_plan.md): every new shot staged on the
## game's own green, one still each, for Kit to make film-look frames from.
##   xvfb-run -a -s "-screen 0 1920x1080x24" godot --rendering-driver opengl3 --resolution 1920x1080 --fixed-fps 30 \
##       res://tests/midnight3_frames.tscn -- <out_dir> [only=09,10b]

const Ashford = preload("res://scripts/world/areas/ashford.gd")

var out := "/tmp/m3"
var only: Array = []
var w: World
var v: AshfordVillage
var props: Array = []


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	for a in args.slice(1):
		if String(a).begins_with("only="):
			only = Array(String(a).substr(5).split(","))
	DirAccess.make_dir_recursive_absolute(out)
	Game.new_game("Sprout", "")
	Game.settings["first_steps"] = 0
	for f in ["arrived_ashford", "ash_started", "p1_crate_down", "corin_met", "first_deck", "ash_won_lantern", "ash_tam", "ash_tilly", "ash_nell", "ash_evening", "tilly_thanks", "collar_done", "collar_up", "has_lantern_moth", "moth_given"]:
		Game.set_flag(f)
	Game.set_flag("p1_stage", "done")
	w = World.new().setup("ashford", "green")
	add_child(w)
	await _wait(3.0)
	v = Ashford.village(w)
	w.busy = true
	w.cine = true
	w.hud.set_controls_visible(false)
	w.hud.visible = false
	AshfordP1.undress(w)
	Ashford._lantern_burning(v)
	await _run()
	get_tree().quit()


func _wait(secs: float) -> void:
	RenderingServer.render_loop_enabled = false   # (needs --fixed-fps)
	await get_tree().create_timer(secs).timeout
	RenderingServer.render_loop_enabled = true


func _want(id: String) -> bool:
	return only.is_empty() or id in only


func _still(id: String) -> void:
	for l in get_tree().get_nodes_in_group("subtitle"):
		l.visible = false
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/mid_%s.png" % [out, id])
	print("STILL mid_", id)


func _f(who: String) -> Figure3D:
	return Cine.fig(w, who) as Figure3D


func _at(who: String) -> Vector3:
	return Cine.body(w, who).global_position


## Everyone back on their marks, hands empty.
func _marks() -> void:
	for p in props:
		if is_instance_valid(p):
			(p as Node).queue_free()
	props.clear()
	for who in ["player", "corin", "bram", "tilly", "tam", "nell"]:
		_f(who).let_go(0.0)
		_f(who).eyes_on(null)
		for s in ["left", "right"]:
			_f(who).palm(s, Vector3.ZERO, 0.0)
			_f(who).close_hand(s, 0.0, 0.01)
	Ashford._stage(w, Ashford.MID)
	Ashford._crowd(w)


## A point in someone's own frame, their hand on it.
func _hand(who: String, side: String, at: Vector3) -> Node3D:
	var n := Node3D.new()
	_f(who).carry(n, at)
	props.append(n)
	if side == "left":
		_f(who)._reach("left", n, 0.05)
	else:
		_f(who)._reach("right", n, 0.05)
	return n


## A point in the world, their hand on it.
func _hand_to(who: String, side: String, at: Vector3) -> Node3D:
	var n := Node3D.new()
	w.add_child(n)
	n.global_position = at
	props.append(n)
	_f(who)._reach(side, n, 0.05)
	return n


## One of the village's paper lanterns, lit.
func _lantern(at: Vector3, sc := 1.0) -> Node3D:
	var n := Node3D.new()
	w.add_child(n)
	var mi := v.multimesh(n, v.lantern_mesh(), v.mats.lantern, [Transform3D(Basis.from_scale(Vector3.ONE * sc), Vector3.ZERO)], [Color(1.0, 0.5, 0.16, 0.4)], false)
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.66, 0.32)
	l.light_energy = 1.6
	l.omni_range = 3.0
	n.add_child(l)
	n.global_position = at
	props.append(n)
	return n


## A soft lamp for the picture (`warm`: firelight and lanterns; else the torn sky's).
func _lamp(at: Vector3, energy := 1.0, warm := true, rng := 5.0) -> void:
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.72, 0.45) if warm else Color(0.78, 0.8, 1.0)
	l.light_energy = energy
	l.omni_range = rng
	l.omni_attenuation = 1.2
	l.shadow_enabled = false
	w.add_child(l)
	l.global_position = at
	props.append(l)


## Someone's face turned up to the sky, as far as their neck goes.
func _face_up(who: String) -> void:
	var f = Cine.fig(w, who)
	if f is Figure3D:
		(f as Figure3D).eyes_on(Cine.head(w, who) + (f as Figure3D).facing() * 5.0 + Vector3(0, 7.0, 0))


func _ball(node: Node3D, r: float, col: Color, metal := 0.0) -> void:
	var m := CylinderMesh.new()
	m.top_radius = r
	m.bottom_radius = r
	m.height = r * 0.35
	var mi := MeshInstance3D.new()
	mi.mesh = m
	var s := StandardMaterial3D.new()
	s.albedo_color = col
	s.metallic = metal
	s.roughness = 0.45
	mi.material_override = s
	node.add_child(mi)


func _run() -> void:
	var cc := v.cart_centre()
	var fd := v.cart_fall_dir()
	var al := v.cart_along()
	print("CART ", cc, " fall ", fd, " along ", al)
	var top := AABB()
	for mi in v.hay_cart.find_children("*", "MeshInstance3D", true, false):
		var bb := (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
		top = bb if top.size == Vector3.ZERO else top.merge(bb)
	print("CART BOX ", top)
	print("CLIPS ", (_f("corin").anim.get_animation_list() as PackedStringArray))
	print("CLIPS tilly ", (_f("tilly").anim.get_animation_list() as PackedStringArray))
	for k in ["inn_door", "well_at", "WELL", "INN"]:
		print(k, " ", v.get(k))
	var up := Vector3.UP
	var bed := top.end.y - 0.35   # (stood in the loose hay to the shins)

	# ---------------------------------------- the lanterns going up
	_marks()
	v.release_lanterns()
	v.lantern_t = 5.2
	v.set_process(true)
	await _wait(0.4)
	if _want("09"):
		var pa := Vector3(-2.4, 0, 6.6)
		var ta := pa + Vector3(0.95, 0, 0.35)
		Cine.place(w, "player", pa, ta)
		Cine.place(w, "tilly", ta, pa)
		Cine.place(w, "bram", Vector3(3.6, 0, 6.4), Vector3.ZERO)
		var lan := _lantern(Vector3.ZERO, 0.58)
		_f("tilly").carry(lan, Vector3(0, 0.86, 0.34))
		_hand("tilly", "left", Vector3(0.12, 0.76, 0.3))
		_hand("tilly", "right", Vector3(-0.12, 0.76, 0.3))
		_hand("player", "left", Vector3(0.0, 1.2, 0.17))
		_f("player").palm("left", -_f("player").facing(), 0.05, 0.7)
		_f("tilly").eyes_on(Cine.head(w, "player"))
		_f("player").eyes_on(Cine.head(w, "tilly"))
		await _wait(1.0)
		var mid := (Cine.head(w, "player") + Cine.head(w, "tilly")) * 0.5
		var side := (ta - pa).normalized().cross(up)
		Cine.shot(w, mid + side * 2.3 + Vector3(0, -0.12, 0), mid + Vector3(0, -0.14, 0), 38.0)
		await _still("09")
	_marks()
	var pp := Vector3(-0.8, 0, 4.6)
	var cp := pp + Vector3(-0.5, 0, 0.0)
	if _want("10") or _want("10b"):
		Cine.place(w, "player", pp, pp + Vector3(0, 0, 4))
		Cine.place(w, "corin", cp, cp + Vector3(0, 0, 4))
		Ashford._crowd(w, [], Vector3(0, 0, 20))
		_f("player").pose("look_up", 0.42, 0.0)
		var b := Node3D.new()
		w.add_child(b)
		_ball(b, 0.014, Color(0.55, 0.45, 0.28), 0.8)
		props.append(b)
		_f("player").carry(b, Vector3(0.02, 1.14, 0.3))
		_hand("player", "left", Vector3(0.05, 1.11, 0.28))
		await _wait(0.8)
		var h := (Cine.head(w, "player") + Cine.head(w, "corin")) * 0.5
		_f("corin").eyes_on(b.global_position)
		await _wait(0.6)
		if _want("10"):
			Cine.shot(w, h + Vector3(0.25, -0.35, 2.0), h + Vector3(0, -0.1, 0), 36.0)
			await _still("10")
		if _want("10b"):
			_f("player").release(0.0)
			_f("corin").eyes_on(null)
			var cp2 := pp + Vector3(-0.43, 0, 0.0)
			Cine.place(w, "corin", cp2, cp2 + Vector3(0, 0, 4))
			var m2 := (pp + cp2) * 0.5 + Vector3(0, 0.84, 0.1)
			_hand_to("player", "right", m2 + Vector3(0.03, 0.0, 0.0))
			_hand_to("corin", "left", m2 + Vector3(-0.03, 0.01, 0.0))
			_f("player").palm("right", Vector3(1, 0, 0), 0.05, 0.5)
			_f("corin").palm("left", Vector3(-1, 0, 0), 0.05, 0.5)
			_lamp(m2 + Vector3(0.3, 0.6, 1.0), 0.8)
			await _wait(0.8)
			Cine.shot(w, m2 + Vector3(0.12, 0.2, 1.1), m2 + Vector3(0, 0.05, 0), 30.0)
			await _still("10b")
	# Tilly up on the cart
	_marks()
	var on := cc + fd * 0.25 + al * 0.1
	if _want("11"):
		_tilly_up(on, bed, on + fd)
		var lt := _lantern(on + Vector3(0, bed + 1.62, 0) + fd * 0.3, 0.7)
		_reach_up(lt.global_position + Vector3(0, -0.24, 0), 0.13)
		_f("tilly").eyes_on(lt.global_position)
		await _wait(0.8)
		_tilly_up(on, bed, on + fd)
		_lamp(on + fd * 1.6 + Vector3(0, bed + 0.8, 0), 0.9)
		Cine.shot(w, cc + fd * 4.3 - al * 0.9 + Vector3(0, 1.0, 0), on + Vector3(0, bed + 0.75, 0), 40.0)
		await _still("11")
	# ---------------------------------------- they stop dead
	v.lantern_t = 1000.0
	await _wait(0.2)
	if _want("13"):
		_tilly_up(on, bed, on + fd)
		for p in props:
			p.queue_free()
		props.clear()
		var lt2 := _lantern(on + Vector3(0, bed + 1.72, 0) + fd * 0.3, 0.7)
		_f("tilly").let_go(0.0)
		await _wait(0.2)
		_hand_to("tilly", "right", lt2.global_position + Vector3(0, -0.3, 0))
		_lamp(on + fd * 1.3 + Vector3(0, bed + 0.8, 0), 0.7)
		_f("tilly").eyes_on(lt2.global_position)
		await _wait(0.8)
		_tilly_up(on, bed, on + fd)
		var th := Cine.head(w, "tilly")
		var lside := _f("tilly").facing().cross(up) * -1.0
		Cine.shot(w, th + fd * 1.25 + lside * 0.95 + Vector3(0, -0.28, 0), th + Vector3(0, 0.2, 0) + fd * 0.12, 44.0)
		await _still("13")
	v.tear_target = 0.14
	v.tear = 0.14
	_marks()
	if _want("15"):
		Cine.place(w, "player", pp, pp + Vector3(0, 0, 4))
		Cine.place(w, "corin", cp, cp + Vector3(0, 0, 4))
		_f("player").pose("look_up", 0.42, 0.0)
		_f("corin").pose("look_up", 0.36, 0.0)
		await _wait(0.8)
		var hh := Cine.head(w, "corin")
		Cine.shot(w, hh + Vector3(-0.42, -0.2, 1.25), hh + Vector3(0.1, 0.02, 0), 32.0)
		await _still("15")
	_marks()
	if _want("16"):
		# the crowd bunched on the near side, their faces up over the camera; he
		# comes through them
		var c0 := Vector3(0.4, 0, 3.4)
		var spots := [Vector3(-1.5, 0, 0.2), Vector3(-0.75, 0, -0.5), Vector3(0.95, 0, -0.35), Vector3(1.6, 0, 0.3), Vector3(-0.55, 0, 0.75),
			Vector3(0.8, 0, 0.8), Vector3(-1.9, 0, -0.9), Vector3(2.1, 0, -0.8), Vector3(1.15, 0, 1.35), Vector3(-1.2, 0, 1.3)]
		var at: Array = []
		for s in spots:
			at.append(c0 + (s as Vector3))
		Ashford._crowd(w, at, c0 + Vector3(0, 0, 30))
		for c in Ashford.CROWD:
			var cf = Cine.fig(w, String(c[0]))
			if cf is Figure3D:
				(cf as Figure3D).release(0.0)
				_face_up(String(c[0]))
		for who in ["tam", "nell"]:
			Cine.place(w, who, c0 + (Vector3(-0.1, 0, -1.5) if who == "tam" else Vector3(1.0, 0, -1.5)), c0 + Vector3(0, 0, 30))
			_face_up(who)
		for who in ["player", "corin", "tilly"]:
			Cine.place(w, who, Vector3(-9, 0, -9), Vector3.ZERO)
		Cine.place(w, "bram", c0 + Vector3(0.12, 0, 0.15), c0 + Vector3(-1.2, 0, 6))
		_f("bram").pose("run", 0.3, 0.0)
		_f("bram").eyes_on(c0 + Vector3(-1.6, 1.3, 6))
		await _wait(0.8)
		var bh := Cine.head(w, "bram")
		Cine.shot(w, bh + Vector3(-0.35, 0.05, 3.4), bh + Vector3(0.0, -0.12, 0), 38.0)
		await _still("16")
	# ---------------------------------------- the sky torn
	_marks()
	v.start_sigilfall()
	v.tear = 0.999
	await _wait(0.6)
	if _want("18"):
		var d: Array = Ashford._dance_spot()
		var a: Vector3 = d[0]
		var bb2: Vector3 = d[1]
		var m := (a + bb2) * 0.5
		var gap := (bb2 - a).normalized()
		Cine.place(w, "tam", m - gap * 0.62, m)
		Cine.place(w, "nell", m + gap * 0.62, m)
		Cine.place(w, "hob", Vector3(9.6, 0, 7.6), m)
		var hv := _hand("tam", "right", Vector3(-0.08, 1.02, 0.5))
		_f("tam").palm("right", Vector3.UP, 0.05, 0.6)
		_f("nell").eyes_on(hv.global_position)
		_f("tam").eyes_on(Cine.head(w, "nell"))
		Cine.place(w, "v5", m + Vector3(-1.0, 0, -2.3), m + Vector3(0, 0, 5))
		Cine.place(w, "v9", m + Vector3(0.5, 0, -2.7), m + Vector3(0, 0, 5))
		for id in ["v5", "v9"]:
			var kf = Cine.fig(w, id)
			if kf is Figure3D:
				(kf as Figure3D).pose("cheer", 0.4, 0.0)
		await _wait(0.8)
		_lamp(m + Vector3(0.2, 2.2, 2.4), 1.0, false)
		Cine.shot(w, m + Vector3(-0.6, 1.3, 2.9), m + Vector3(-0.1, 1.12, 0), 38.0)
		await _still("18")
	if _want("19"):
		_marks()
		Cine.shot(w, Vector3(-6.0, 3.5, 12.0), Vector3(-24.0, 6.0, -26.0), 46.0)
		v.first_impact()
		for k in 5:
			await _wait(0.2)
			await _still("19_%d" % k)
	if _want("20c"):
		_marks()
		var mc0 := v.merchant_carts[0] as Node3D
		var mp := mc0.global_position
		var to_c := Vector3(-mp.x, 0, -mp.z).normalized()
		var sd := to_c.cross(up)
		Cine.place(w, "v7", mp + to_c * 2.6 - sd * 1.5, mp + to_c * 9.0 - sd * 2.0)
		Cine.place(w, "v2", mp + to_c * 2.0 - sd * 2.6, mp + to_c * 9.0 - sd * 5.0)
		Cine.place(w, "hob", Vector3(16, 0, 9), mp)
		for id in ["v7", "v2"]:
			if Cine.fig(w, id) is Figure3D:
				(Cine.fig(w, id) as Figure3D).eyes_on(null)
				(Cine.fig(w, id) as Figure3D).pose("run", 0.4 if id == "v7" else 0.15, 0.0)
		_lamp(mp + to_c * 2.4 + sd * 1.0 + Vector3(0, 1.8, 0), 1.2, false)
		Cine.shot(w, mp + to_c * 5.0 + sd * 1.1 + Vector3(0, 0.9, 0), mp + Vector3(0, 0.95, 0) - sd * 0.5, 46.0)
		await _wait(0.3)
		v.call_deferred("shatter_carts")
		v.dust_puff(mp)
		for k in 3:
			await _wait(0.13)
			await _still("20c_%d" % k)
	v.carts_down()
	if _want("20"):
		_marks()
		var d2: Array = Ashford._dance_spot()
		var m3: Vector3 = ((d2[0] as Vector3) + (d2[1] as Vector3)) * 0.5
		Cine.place(w, "tam", m3 + Vector3(-0.4, 0, 0), m3 + Vector3(3, 0, 4))
		Cine.place(w, "nell", m3 + Vector3(0.45, 0, 0.1), m3 + Vector3(-1.5, 0, 4))
		_f("tam").pose("sit", 0.24, 0.0)
		_f("nell").pose("sit", 0.2, 0.0)
		var hh2 := _hand_to("tam", "left", m3 + Vector3(0.05, 0.95, 0.28))
		_f("nell")._reach("right", hh2, 0.05)
		Cine.place(w, "hob", Vector3(16, 0, 9), m3)
		await _wait(0.7)
		for mc in v.merchant_carts:
			print("MERCHANT CART ", (mc as Node3D).global_position)
			v.dust_puff((mc as Node3D).global_position)
		await _wait(0.25)
		_lamp(m3 + Vector3(0.6, 2.0, 2.6), 1.1, false)
		Cine.shot(w, m3 + Vector3(-1.5, 0.95, 2.7), m3 + Vector3(0.05, 0.8, 0), 42.0)
		await _still("20")
	# ---------------------------------------- the green alight
	v.burn_roofs(false)
	_marks()
	for c in Ashford.CROWD:
		var way = Ashford.RUN_DOORS[c[0]]
		Cine.place(w, String(c[0]), way[0] if way is Array else way)
	Cine.place(w, "hob", Vector3(16, 0, 6))
	Cine.place(w, "tam", Vector3(12, 0, -14))
	Cine.place(w, "nell", Vector3(-10, 0, 12))
	if _want("22"):
		var ps := Vector3(-2.6, 0, 5.4)
		var bs := ps + Vector3(1.05, 0, -0.25)
		Cine.place(w, "player", ps, bs)
		Cine.place(w, "bram", bs, ps)
		_hand_to("bram", "left", ps + Vector3(0.1, 1.42, 0.19))
		_hand_to("bram", "right", ps + Vector3(0.1, 1.42, -0.19))
		_f("bram").eyes_on(Cine.head(w, "player"))
		_f("bram").jaw(0.7)
		await _wait(0.6)
		_lamp(bs + Vector3(-0.9, 1.7, 1.3), 0.9)
		Cine.over_shoulder(w, "player", "bram", 1.0, 32.0)
		await _still("22")
		_f("bram").jaw(0.0)
	_marks_night()
	if _want("24"):
		_tilly_up(on, bed, on + fd)
		var lt3 := _lantern(on + Vector3(0, bed + 2.1, 0) + fd * 0.35, 0.7)
		_reach_up(lt3.global_position + Vector3(0, -0.62, 0), 0.07)
		_f("tilly").eyes_on(lt3.global_position)
		Cine.place(w, "corin", Vector3(-9, 0, -9))
		Cine.place(w, "player", Vector3(-9, 0, -10))
		await _wait(0.8)
		_tilly_up(on, bed, on + fd)
		_lamp(on + fd * 1.5 - al * 0.8 + Vector3(0, bed + 0.9, 0), 1.0)
		Cine.shot(w, cc + fd * 3.7 - al * 2.0 + Vector3(0, 1.15, 0), on + Vector3(0, bed + 0.8, 0), 42.0)
		await _still("24")
	_marks_night()
	if _want("25") or _want("25b"):
		var ps2 := Vector3(-3.4, 0, 5.6)
		var gd := (ps2 - cc)
		gd.y = 0.0
		gd = gd.normalized()
		var cs := ps2 - gd * 0.72
		_tilly_up(on, bed, on + fd)
		_reach_up(on + Vector3(0, bed + 1.5, 0) + fd * 0.3, 0.07)
		Cine.place(w, "player", ps2, cs)
		Cine.place(w, "corin", cs, ps2)
		var sdv := gd.cross(up)
		var hm := (ps2 + cs) * 0.5 + Vector3(0, 0.98, 0) + sdv * 0.16
		_hand_to("corin", "left" if sdv.dot(_f("corin").facing().cross(up)) < 0 else "right", hm)
		_hand_to("player", "left" if sdv.dot(_f("player").facing().cross(up)) < 0 else "right", hm)
		_f("corin").eyes_on(cc + Vector3(0, bed + 1.2, 0))
		_f("player").eyes_on(Cine.head(w, "corin"))
		await _wait(0.8)
		_tilly_up(on, bed, on + fd)
		if _want("25"):
			var hx := (Cine.head(w, "player") + Cine.head(w, "corin")) * 0.5
			_lamp(hx + gd * 0.6 + sdv * 1.6 + Vector3(0, 0.3, 0), 0.8)
			Cine.shot(w, hx + gd * 2.2 + sdv * 0.95 + Vector3(0, 0.05, 0), hx + Vector3(0, -0.18, 0) - sdv * 0.25, 40.0)
			await _still("25")
		if _want("25b"):
			Cine.shot(w, hm + sdv * 0.95 + gd * 0.35 + Vector3(0, 0.12, 0), hm, 32.0)
			await _still("25b")
	_marks_night()
	if _want("26"):
		var tl := cc + fd * 0.7 + al * 0.1
		var ca := cc + fd * 1.5 + al * 0.05
		var low := 1.12   # (down at the cart's side, behind its boards)
		_tilly_up(tl, low, ca)
		Cine.place(w, "corin", ca, tl)
		Cine.place(w, "player", RUN())
		_f("tilly").pose("sit", 0.16, 0.0)
		await _wait(0.4)
		_tilly_up(tl, low, ca)
		var hq := Cine.head(w, "tilly") * 0.5 + Cine.head(w, "corin") * 0.5 + al * 0.18 + Vector3(0, -0.08, 0)
		_hand_to("corin", "right" if al.dot(_f("corin").facing().cross(up)) > 0 else "left", hq)
		_hand_to("tilly", "right" if al.dot(_f("tilly").facing().cross(up)) > 0 else "left", hq + Vector3(0, 0.02, 0))
		_f("corin").eyes_on(Cine.head(w, "tilly"))
		_f("tilly").eyes_on(Cine.head(w, "corin"))
		_lamp(hq + al * 1.6 + fd * 0.6 + Vector3(0, 0.5, 0), 1.0)
		await _wait(0.8)
		_tilly_up(tl, low, ca)
		print("26 hands ", _f("corin").palm_frame("left").origin, _f("corin").palm_frame("right").origin, " meet ", hq, " tilly ", _f("tilly").palm_frame("left").origin, _f("tilly").palm_frame("right").origin)
		Cine.shot(w, hq + al * 2.3 + fd * 0.7 + Vector3(0, -0.05, 0), hq + Vector3(0, -0.12, 0), 36.0)
		await _still("26")
	_marks_night()
	if _want("27") or _want("28"):
		Cine.place(w, "player", RUN(), cc)
		_f("player").pose("run", 0.55, 0.0)
		Cine.place(w, "corin", cc + fd * 1.75, cc)
		_tilly_up(cc + fd * 0.55, bed, cc + fd * 3)
		await _wait(0.6)
		var toc := (cc - RUN())
		toc.y = 0.0
		toc = toc.normalized()
		var ph := Cine.head(w, "player")
		if _want("27"):
			Cine.shot(w, ph + toc * 3.4 + toc.cross(up) * 1.0 + Vector3(0, -0.2, 0), ph + Vector3(0, -0.3, 0), 44.0)
			await _still("27")
		if _want("28"):
			_f("player").release(0.0)
			var hn := _hand("player", "right", Vector3(-0.12, 1.32, 0.62))
			_f("player").palm("right", up * -1.0, 0.05, 0.8, false, toc)
			_lamp(hn.global_position + toc.cross(up) * 0.8 + Vector3(0, 0.6, 0), 0.8)
			await _wait(0.8)
			Cine.shot(w, hn.global_position - toc * 0.5 + toc.cross(up) * 0.8 + Vector3(0, 0.16, 0), hn.global_position - toc * 0.05, 36.0)
			await _still("28")


func RUN() -> Vector3:
	return Ashford.RUN_END


func _marks_night() -> void:
	for p in props:
		if is_instance_valid(p):
			(p as Node).queue_free()
	props.clear()
	for who in ["player", "corin", "bram", "tilly"]:
		_f(who).let_go(0.0)
		_f(who).eyes_on(null)
		_f(who).release(0.0)
	Cine.place(w, "bram", Vector3(-15, 0, 22), Vector3.ZERO)


func _tilly_up(at: Vector3, bed: float, to: Vector3) -> void:
	Cine.place(w, "tilly", at, to)
	var b := Cine.body(w, "tilly")
	b.global_position = Vector3(at.x, bed, at.z)


func _reach_up(at: Vector3, half: float) -> void:
	var f := _f("tilly").facing().cross(Vector3.UP)
	_hand_to("tilly", "right", at + f * half)
	_hand_to("tilly", "left", at - f * half)

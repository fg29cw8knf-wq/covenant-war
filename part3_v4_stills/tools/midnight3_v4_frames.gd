extends Node
## Storyboard version 4 (29 December, Gary's yes): every NEW shot of the midnight
## film's part 3 staged on the game's own green, one still each (tests/midnight3_frames.gd
## was the 27 December set). Stand-ins and rough poses: these fix where things are.
## The start pictures for the midnight film's part 3 (27 December, Gary's yes
## to the 21 shots; docs/script/films_plan.md): every new shot staged on the
## game's own green, one still each, for Kit to make film-look frames from.
##   xvfb-run -a -s "-screen 0 1920x1080x24" godot --rendering-driver opengl3 --resolution 1920x1080 --fixed-fps 30 \
##       res://tests/midnight3_frames.tscn -- <out_dir> [only=09,10b]

const Ashford = preload("res://scripts/world/areas/ashford.gd")

var out := "/tmp/sb4"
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


func _pose(who: String, clip: String, t: float) -> void:
	var f = Cine.fig(w, who)
	if f is Figure3D:
		(f as Figure3D).eyes_on(null)
		(f as Figure3D).pose(clip, t, 0.0)


func _up_faces(ids: Array) -> void:
	for id in ids:
		_face_up(String(id))


func _crowd_up() -> void:
	for c in Ashford.CROWD:
		var cf = Cine.fig(w, String(c[0]))
		if cf is Figure3D:
			(cf as Figure3D).release(0.0)
			_face_up(String(c[0]))


## The first flash, where the script has it: the top field, beyond the mill.
func _flash_ne() -> void:
	var at := Vector3(84, v.height(84, -100), -100)
	v.add_streak(at + Vector3(0, 1.5, 0), Vector3(0.28, -1.0, 0.16).normalized(), 40, Color(1.0, 0.45, 0.15), true)
	var st: Dictionary = v.streaks[-1]
	st.node.visible = true
	st.glow.visible = true
	st.speed = 0.0
	if st.light:
		st.light.visible = true
	v.impact(at, Color(1.0, 0.45, 0.15))


func _run() -> void:
	var cc := v.cart_centre()
	var fd := v.cart_fall_dir()
	var al := v.cart_along()
	var up := Vector3.UP
	var top := AABB()
	for mi in v.hay_cart.find_children("*", "MeshInstance3D", true, false):
		var bb := (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
		top = bb if top.size == Vector3.ZERO else top.merge(bb)
	var bed := top.end.y - 0.35
	var on := cc + fd * 0.25 + al * 0.1            # where Tilly stands in the hay
	var L9 := on + Vector3(0, bed + 1.72, 0) + fd * 0.3   # her lantern, hanging: the same in 9, 15, 20, 25
	var camT := cc + fd * 3.7 - al * 2.0 + Vector3(0, 1.15, 0)   # one camera for 9, 20 and 25
	var lookT := on + Vector3(0, bed + 0.95, 0)
	var pp := Vector3(-0.8, 0, 4.6)                 # Sprout, at the Lantern's foot, south side
	var cp := pp + Vector3(0.5, 0, 0.05)            # Corin, on Sprout's right (east)
	var FN := pp + Vector3(2.2, 0, -4.5)            # they face north-north-east: the Lantern, and the sky that tears
	var TEAR := Vector3(34, 0, -40)
	var stall := Vector3(7.5, 0, 6.0)
	var bram_stall := Vector3(6.3, 0, 5.2)
	var mcA := v.merchant_carts[0] as Node3D
	var mcB := v.merchant_carts[1] as Node3D
	var restA := mcA.transform
	var restB := mcB.transform
	var S33 := Vector3(-6.0, 0, 7.4)                # where Sprout stops, by the well
	var SIG30 := Vector3(-3.0, 0, 1.2)              # the Sigil behind Corin (the game's own second strike)
	print("CART ", cc, " bed ", bed, " on ", on, " L9 ", L9)

	# ------------------------------------------------ the lanterns lifting off
	_marks()
	v.release_lanterns()
	v.lantern_t = 1.6
	v.set_process(true)
	await _wait(0.4)
	if _want("s01"):
		Cine.place(w, "player", pp, FN)
		Cine.place(w, "corin", cp, FN + Vector3(0.5, 0, 0))
		Cine.place(w, "bram", bram_stall, bram_stall + Vector3(-1, 0, 0.3))
		Cine.place(w, "tilly", pp + Vector3(-1.6, 0, -2.4), pp)
		_crowd_up()
		_up_faces(["player", "corin", "tam", "nell"])
		await _wait(0.8)
		Cine.shot(w, Vector3(-2.0, 9.5, 26.5), Vector3(-7.0, 2.0, 1.0), 62.0)   # over the southern roofs: the inn left, the hay cart right
		await _still("s01")
	_marks()
	if _want("s02") or _want("s02b"):
		Cine.place(w, "corin", cp, FN + Vector3(0.5, 0, 0))
		_face_up("corin")
		Cine.place(w, "bram", bram_stall, bram_stall + Vector3(-1, 0, 0.3))
		Cine.place(w, "v6", bram_stall + Vector3(-1.0, 0, 0.3), bram_stall)
		var lan := _lantern(Vector3.ZERO, 0.58)
		_f("tilly").carry(lan, Vector3(0, 0.86, 0.34))
		if _want("s02"):
			var t0 := pp + Vector3(-0.3, 0, -2.5)
			Cine.place(w, "player", pp, t0)
			Cine.place(w, "tilly", t0, pp)
			_pose("tilly", "run", 0.3)
			_f("player").eyes_on(Cine.head(w, "tilly"))
			await _wait(0.8)
			Cine.shot(w, pp + Vector3(-3.0, 1.35, -1.2), pp + Vector3(0.5, 1.1, -1.1), 42.0)
			await _still("s02")
		if _want("s02b"):
			var t1 := pp + Vector3(-0.1, 0, -1.0)
			Cine.place(w, "player", pp, t1)
			Cine.place(w, "tilly", t1, pp)
			_f("tilly").release(0.0)
			_hand("tilly", "left", Vector3(0.12, 0.76, 0.3))
			_hand("tilly", "right", Vector3(-0.12, 0.76, 0.3))
			_hand("player", "left", Vector3(0.0, 1.2, 0.17))
			_f("player").palm("left", -_f("player").facing(), 0.05, 0.7)
			_f("tilly").eyes_on(Cine.head(w, "player"))
			_f("player").eyes_on(Cine.head(w, "tilly"))
			await _wait(1.0)
			Cine.shot(w, pp + Vector3(-2.0, 1.3, -0.7), pp + Vector3(0.4, 1.12, -0.45), 36.0)
			await _still("s02b")
	_marks()
	if _want("s03"):
		# the two-shot for 3 and 6, from in front: Corin on Sprout's right (screen left)
		Cine.place(w, "player", pp, FN)
		Cine.place(w, "corin", cp, FN + Vector3(0.5, 0, 0))
		Cine.place(w, "bram", bram_stall, bram_stall + Vector3(-1, 0, 0.3))
		Cine.place(w, "tilly", Vector3(7, 0, -3), cc)
		_face_up("corin")
		_face_up("player")
		_hand("player", "left", Vector3(0.16, 1.12, 0.3))
		var dn3 := (FN - pp).normalized()
		await _wait(0.8)
		Cine.shot(w, pp + dn3 * 2.7 + Vector3(0.25, 1.35, 0), pp + Vector3(0.25, 1.3, 0), 38.0)
		await _still("s03")
		_marks()
	if _want("s07"):
		var g := cc + fd * 1.55 + al * 0.1
		Cine.place(w, "tilly", g, cc)
		var lan7 := _lantern(Vector3.ZERO, 0.58)
		_f("tilly").carry(lan7, Vector3(0, 0.86, 0.34))
		_hand("tilly", "left", Vector3(0.12, 0.76, 0.3))
		_hand("tilly", "right", Vector3(-0.12, 0.76, 0.3))
		_f("tilly").eyes_on(cc + Vector3(0, bed + 0.6, 0))
		await _wait(0.8)
		_lamp(g + fd * 1.4 + Vector3(0, 1.4, 0), 0.8)
		Cine.shot(w, cc + fd * 5.2 - al * 1.6 + Vector3(0, 1.3, 0), cc + fd * 0.7 + Vector3(0, 1.25, 0), 46.0)
		await _still("s07")
	# ------------------------------------------------ they stop dead
	v.lantern_t = 1000.0
	await _wait(0.2)
	_marks()
	if _want("s09"):
		_tilly_up(on, bed, on + fd)
		_lantern(L9, 0.7)
		_f("tilly").let_go(0.0)
		await _wait(0.2)
		_hand_to("tilly", "right", L9 + Vector3(0, -0.3, 0))
		_f("tilly").eyes_on(L9)
		_lamp(on + fd * 1.3 + Vector3(0, bed + 0.8, 0), 0.7)
		await _wait(0.8)
		_tilly_up(on, bed, on + fd)
		Cine.shot(w, camT, lookT, 40.0)
		await _still("s09")
	if _want("s11"):
		_marks()
		Cine.place(w, "player", pp, FN)
		Cine.place(w, "corin", cp, FN + Vector3(0.5, 0, 0))
		_face_up("corin")
		_face_up("player")
		_f("corin").jaw(0.5)
		var dn11 := (FN - pp).normalized()
		await _wait(0.8)
		Cine.shot(w, pp + dn11 * 1.5 + Vector3(0.25, 1.55, 0), pp + Vector3(0.25, 1.6, 0), 30.0)
		await _still("s11")
		_f("corin").jaw(0.0)
	# ------------------------------------------------ the sky torn
	_marks()
	v.tear_target = 1.0
	v.start_sigilfall()
	v.tear = 0.999
	await _wait(0.6)
	if _want("s14"):
		Cine.place(w, "player", pp, TEAR)
		Cine.place(w, "corin", cp, TEAR)
		_f("player").pose("look_up", 0.42, 0.0)
		_f("corin").pose("look_up", 0.36, 0.0)
		var bh := pp.lerp(bram_stall, 0.5) + Vector3(0, 0, 0.4)
		Cine.place(w, "bram", bh, pp)
		_pose("bram", "run", 0.3)
		_crowd_up()
		_up_faces(["tam", "nell"])
		_lamp(pp + Vector3(0.5, 3.0, -2.5), 1.6, false, 9.0)
		await _wait(0.8)
		Cine.shot(w, pp + Vector3(-1.2, 1.5, -3.0), pp + Vector3(0.5, 1.25, 0.3), 46.0)
		await _still("s14")
	_marks()
	if _want("s15"):
		var tw := (pp - on)
		tw.y = 0.0
		tw = tw.normalized()
		_tilly_up(on, bed, on + tw)
		_lantern(L9, 0.7)
		await _wait(0.2)
		var clap := on + Vector3(0, bed + 1.05, 0) + tw * 0.3
		_hand_to("tilly", "right", clap + tw.cross(up) * 0.03)
		_hand_to("tilly", "left", clap - tw.cross(up) * 0.03)
		_f("tilly").eyes_on(pp + Vector3(0, 1.6, 0))
		Cine.place(w, "v5", on + tw * 2.0 + tw.cross(up) * 0.9, on)
		Cine.place(w, "v9", on + tw * 2.3 - tw.cross(up) * 0.6, on)
		for id in ["v5", "v9"]:
			_pose(id, "cheer", 0.4)
		_lamp(on + tw * 1.5 + Vector3(0, bed + 1.0, 0), 1.2, false)
		await _wait(0.8)
		_tilly_up(on, bed, on + tw)
		Cine.shot(w, on + tw * 3.9 + tw.cross(up) * 1.1 + Vector3(0, 1.45, 0), on + Vector3(0, bed + 0.85, 0), 40.0)
		await _still("s15")
	_marks()
	var d: Array = Ashford._dance_spot()
	var m: Vector3 = ((d[0] as Vector3) + (d[1] as Vector3)) * 0.5
	var gap := ((d[1] as Vector3) - (d[0] as Vector3)).normalized()
	if _want("s16"):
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
			_pose(id, "cheer", 0.4)
		await _wait(0.8)
		_lamp(m + Vector3(0.2, 2.2, 2.4), 1.0, false)
		Cine.shot(w, m + Vector3(-0.6, 1.3, 2.9), m + Vector3(-0.1, 1.12, 0), 38.0)
		await _still("s16")
	if _want("s17"):
		# up the mill lane, over the hay cart: Tilly and the children still cheering, their
		# backs to it (from the Lantern's south side its own post stood in front of the mill)
		_marks()
		var tw17 := (pp - on)
		tw17.y = 0.0
		tw17 = tw17.normalized()
		_tilly_up(on, bed, on + tw17)
		_lantern(L9, 0.7)
		await _wait(0.2)
		var above := on + Vector3(0, bed + 1.5, 0) + tw17 * 0.15
		_hand_to("tilly", "right", above + tw17.cross(up) * 0.22)
		_hand_to("tilly", "left", above - tw17.cross(up) * 0.22)
		Cine.place(w, "v5", on + tw17 * 2.0 + tw17.cross(up) * 0.9, pp)
		Cine.place(w, "v9", on + tw17 * 2.3 - tw17.cross(up) * 0.6, pp)
		for id in ["v5", "v9"]:
			_pose(id, "cheer", 0.4)
		for who in ["player", "corin", "bram", "tam", "nell", "hob"]:
			Cine.place(w, who, Vector3(-9, 0, 14), Vector3.ZERO)
		var cam17 := Vector3(3.0, 3.4, 4.0)
		var mill := Vector3(66, v.height(66, -79) + 8.0, -79)
		await _wait(0.6)
		_tilly_up(on, bed, on + tw17)
		Cine.shot(w, cam17, mill + Vector3(0, -20.0, 0), 36.0)
		await _still("s17_before")
		_flash_ne()
		for k in 3:
			await _wait(0.2)
			await _still("s17_%d" % k)
	# ------------------------------------------------ the shock
	var cam18 := Vector3(-3.6, 1.7, -0.6)
	var look18 := Vector3(-11.2, 0.9, -5.8)
	if _want("s18") or _want("s18b"):
		_marks()
		Cine.place(w, "v7", Vector3(-8.2, 0, -3.6), Vector3(-3, 0, 4))
		Cine.place(w, "v2", Vector3(-6.6, 0, -5.4), Vector3(-2, 0, 6))
		Cine.place(w, "v4", Vector3(-9.4, 0, -5.6), Vector3(-2, 0, 6))
		for who in ["player", "corin", "bram", "tilly", "nell", "ned", "hob", "tam"]:
			Cine.place(w, who, Vector3(-2, 0, 16), Vector3.ZERO)
		_lamp(Vector3(-8.5, 2.4, -3.0), 1.3, false, 9.0)
		Cine.shot(w, cam18, look18, 52.0)
		await _wait(0.6)
		if _want("s18"):
			await _still("s18")
		v.carts_down()
		mcB.transform = restB
		for id in ["v7", "v2", "v4"]:
			_pose(id, "fall", 0.2)
		v.dust_puff(mcA.global_position)
		await _wait(0.3)
		if _want("s18b"):
			await _still("s18b")
	mcA.transform = restA
	mcB.transform = restB
	v.carts_down()
	if _want("s19"):
		_marks()
		Cine.place(w, "tam", m + Vector3(-0.4, 0, 0), m + Vector3(3, 0, 4))
		Cine.place(w, "nell", m + Vector3(0.45, 0, 0.1), m + Vector3(-1.5, 0, 4))
		_f("tam").pose("sit", 0.24, 0.0)
		_f("nell").pose("sit", 0.2, 0.0)
		var hh2 := _hand_to("tam", "right", m + Vector3(0.05, 0.95, 0.28))
		_f("nell")._reach("right", hh2, 0.05)
		Cine.place(w, "hob", Vector3(16, 0, 9), m)
		await _wait(0.7)
		_lamp(m + Vector3(0.6, 2.0, 2.6), 1.1, false)
		Cine.shot(w, m + Vector3(-1.5, 0.95, 2.7), m + Vector3(0.05, 0.8, 0), 42.0)
		await _still("s19")
	_marks()
	if _want("s20"):
		_tilly_up(on, bed - 0.42, on + fd)
		_lantern(L9, 0.7)
		_f("tilly").pose("sit", 0.16, 0.0)
		_f("tilly").eyes_on(L9)
		_lamp(on + fd * 1.3 + Vector3(0, bed + 0.8, 0), 0.9, false)
		await _wait(0.8)
		_tilly_up(on, bed - 0.42, on + fd)
		Cine.shot(w, camT, lookT, 40.0)
		await _still("s20")
	_marks()
	v.burn_roofs(true)
	for i in v.CHARRED:
		print("BURNS ", i, " ", (v.houses[i].root as Node3D).global_position)
	if _want("s21"):
		for c in Ashford.CROWD:
			_pose(String(c[0]), "fall", 0.15)
		await _wait(2.6)
		Cine.shot(w, Vector3(-18.0, 2.0, 13.5), Vector3(-10.5, 2.6, -5.0), 66.0)   # the inn's east wall down the left edge
		await _still("s21")
	if _want("s22"):
		_marks()
		Cine.place(w, "player", pp, TEAR)
		var bs := pp + Vector3(0.55, 0, -0.8)
		Cine.place(w, "bram", bs, pp)
		_hand_to("bram", "left", pp + Vector3(0.22, 1.42, -0.05))
		_hand_to("bram", "right", pp + Vector3(-0.18, 1.42, -0.12))
		_f("bram").eyes_on(Cine.head(w, "player"))
		Cine.place(w, "corin", pp + Vector3(-1.5, 0, -0.3), TEAR)
		_f("corin").pose("fall", 0.1, 0.0)
		_lamp(pp + Vector3(1.5, 2.6, -2.5), 1.8, false, 9.0)
		await _wait(0.8)
		Cine.shot(w, pp + Vector3(-3.0, 1.8, 2.8), pp + Vector3(-0.3, 0.8, -0.3), 50.0)
		await _still("s22")
	# ------------------------------------------------ the green alight
	await _wait(1.2)
	_marks()
	for c in Ashford.CROWD:
		var way = Ashford.RUN_DOORS[c[0]]
		Cine.place(w, String(c[0]), way[0] if way is Array else way)
	Cine.place(w, "hob", Vector3(16, 0, 6))
	Cine.place(w, "tam", Vector3(12, 0, -14))
	Cine.place(w, "nell", Vector3(-10, 0, 12))
	if _want("s23"):
		Cine.place(w, "player", pp, pp + Vector3(-5, 0, 0.6))
		_f("player").pose("fall", 0.26, 0.0)
		Cine.place(w, "corin", pp + Vector3(-0.3, 0, 1.0), pp + Vector3(-5, 0, 1.2))
		_f("corin").pose("sit", 0.2, 0.0)
		var b23 := pp + Vector3(0.1, 0, -0.9)
		Cine.place(w, "bram", b23, pp)
		_hand_to("bram", "left", pp + Vector3(0.2, 0.7, -0.1))
		_hand_to("bram", "right", pp + Vector3(-0.2, 0.7, -0.1))
		_f("bram").eyes_on(pp + Vector3(0, 0.5, 0))
		_f("bram").jaw(0.7)
		await _wait(0.8)
		_lamp(pp + Vector3(1.6, 1.8, 0.6), 0.9)
		Cine.shot(w, pp + Vector3(3.2, 1.25, -0.2), pp + Vector3(-0.6, 0.75, -0.5), 50.0)
		await _still("s23")
		_f("bram").jaw(0.0)
	_marks_night()
	if _want("s24"):
		var s24 := Vector3(-2.4, 0, 5.2)
		var c24 := s24 + Vector3(0.35, 0, 0.7)
		Cine.place(w, "player", s24, RUN())
		Cine.place(w, "corin", c24, RUN() + Vector3(0, 0, 0.7))
		_f("player").pose("run", 0.55, 0.0)
		_f("corin").pose("run", 0.2, 0.0)
		_hand_to("corin", "right", s24 + Vector3(0.05, 1.2, 0.22))
		Cine.place(w, "bram", Vector3(-1.4, 0, 2.4), Vector3(-2.4, 0, 2.0))
		Cine.place(w, "v6", Vector3(-2.3, 0, 2.1), Vector3(-1.4, 0, 2.4))
		_pose("v6", "fall", 0.26)
		Cine.place(w, "v1", Vector3(-5.0, 0, 4.2), Vector3(-6, 0, 14))
		Cine.place(w, "v4", Vector3(-6.4, 0, 7.6), Vector3(-17, 0, 8))
		Cine.place(w, "v7", Vector3(-4.2, 0, 7.0), Vector3(-6, 0, 14))
		for id in ["v1", "v4", "v7"]:
			_pose(id, "run", 0.3)
		await _wait(0.8)
		Cine.shot(w, Vector3(1.6, 1.55, 5.3), Vector3(-8.0, 1.15, 6.4), 46.0)
		await _still("s24")
	_marks_night()
	if _want("s25"):
		_tilly_up(on, bed, on + fd)
		_lantern(L9, 0.7)
		_f("tilly").let_go(0.0)
		await _wait(0.2)
		_reach_up(L9 + Vector3(0, -0.32, 0), 0.07)
		_f("tilly").eyes_on(L9)
		Cine.place(w, "corin", Vector3(-9, 0, -9))
		Cine.place(w, "player", Vector3(-9, 0, -10))
		_lamp(on + fd * 1.5 - al * 0.8 + Vector3(0, bed + 0.9, 0), 1.0)
		await _wait(0.8)
		_tilly_up(on, bed, on + fd)
		Cine.shot(w, camT, lookT, 40.0)
		await _still("s25")
	_marks_night()
	if _want("s26"):
		var c26 := Vector3(-3.0, 0, 5.9)
		var p26 := Vector3(-3.4, 0, 5.2)
		Cine.place(w, "player", p26, RUN())
		Cine.place(w, "corin", c26, RUN() + Vector3(0, 0, 0.7))
		_f("player").pose("run", 0.55, 0.0)
		_f("corin").pose("run", 0.2, 0.0)
		_f("corin").eyes_on(cc + Vector3(0, 2.6, 0))
		await _wait(0.8)
		Cine.shot(w, c26 + Vector3(1.7, 1.55, -0.5), c26 + Vector3(0, 1.55, 0), 32.0)
		await _still("s26")
		_marks_night()
	if _want("s28"):
		var s28 := Vector3(-3.6, 0, 5.6)
		var c28 := s28 + Vector3(0.75, 0, 0.45)
		Cine.place(w, "player", s28, RUN())
		Cine.place(w, "corin", c28, s28)
		_f("player").pose("run", 0.55, 0.0)
		_hand_to("corin", "right", s28 + Vector3(0.2, 1.25, 0.1))
		_f("corin").eyes_on(Cine.head(w, "player"))
		_tilly_up(on, bed, on + fd)
		await _wait(0.8)
		_tilly_up(on, bed, on + fd)
		Cine.shot(w, Vector3(2.5, 1.7, 8.4), Vector3(-6.0, 1.1, 5.7), 50.0)
		await _still("s28")
	_marks_night()
	if _want("s29"):
		var p29 := Vector3(-4.6, 0, 6.3)
		Cine.place(w, "player", p29, S33)
		_f("player").pose("run", 0.55, 0.0)
		Cine.place(w, "corin", Vector3(-1.0, 0, 4.4), cc)
		_f("corin").pose("run", 0.3, 0.0)
		await _wait(0.8)
		Cine.shot(w, Vector3(-1.6, 1.5, 5.4), Vector3(-8.0, 1.1, 7.0), 44.0)
		await _still("s29")
		_marks_night()
	if _want("s30") or _want("s31") or _want("s33") or _want("s34") or _want("s35") or _want("s36") or _want("s37"):
		_tilly_up(on, bed, on + fd)
		_lantern(L9, 0.7)
		_reach_up(L9 + Vector3(0, -0.32, 0), 0.07)
		if _want("s30"):
			var c30 := Vector3(2.4, 0, 1.9)
			Cine.place(w, "corin", c30, cc)
			_f("corin").pose("run", 0.3, 0.0)
			Cine.place(w, "player", Vector3(-5.6, 0, 6.6), RUN())
			_f("player").pose("run", 0.55, 0.0)
			Cine.place(w, "v1", Vector3(4.6, 0, 1.0), Vector3(-6, 0, 6))
			Cine.place(w, "v7", Vector3(5.4, 0, 3.0), Vector3(-6, 0, 12))
			for id in ["v1", "v7"]:
				_pose(id, "run", 0.3)
			Cine.shot(w, Vector3(1.0, 1.7, 10.4), Vector3(1.4, 1.5, 0.0), 48.0)
			await _wait(0.6)
			_tilly_up(on, bed, on + fd)
			await _still("s30_before")
			v.strike(SIG30, Ashford.SIGIL_COLS[1], 0.25)
			await get_tree().create_timer(0.2).timeout
			await _still("s30_fall")
			await get_tree().create_timer(0.25).timeout
			await _still("s30_hit")
		else:
			await v.strike(SIG30, Ashford.SIGIL_COLS[1], 0.25)
		await _wait(0.6)
	if _want("s31"):
		_marks_night()
		_tilly_up(on, bed, on + fd)
		_lantern(L9, 0.7)
		var c31 := cc + fd * 1.45 - al * 0.2
		Cine.place(w, "corin", c31, on)
		Cine.place(w, "player", S33, cc)
		await _wait(0.3)
		var grip := on + fd * 0.75 + Vector3(0, bed + 0.55, 0)
		_hand_to("corin", "right", grip)
		_hand_to("tilly", "right", grip)
		_f("tilly").eyes_on(Cine.head(w, "corin"))
		_f("corin").eyes_on(Cine.head(w, "tilly"))
		await _wait(0.8)
		_tilly_up(on, bed, on + fd)
		Cine.shot(w, cc + fd * 3.4 + al * 2.8 + Vector3(0, 1.7, 0), on + Vector3(0, bed + 0.2, 0) - al * 1.5, 46.0)
		await _still("s31")
	# the end: Corin and Tilly on the grass by the cart, her hand in his
	_marks_night()
	var lane_b := cc + fd * (Ashford.CART_PIN - 0.1) + al * 0.1
	var lane_a := lane_b - al * 2.4
	Cine.place(w, "corin", lane_a, RUN())
	Cine.place(w, "tilly", lane_a + Ashford._his_right(lane_a, lane_b), RUN())
	_lantern(L9, 0.7)
	if Cine.fig(w, "tilly") is Figure3D and Cine.fig(w, "corin") is Figure3D:
		Cine.hold_hands(w, "corin", "tilly", 0.0)
	for c in Ashford.CROWD:
		var cb := Cine.body(w, String(c[0]))
		if cb != null:
			cb.visible = false
	for who in ["tam", "nell", "hob", "ned"]:
		if Cine.body(w, who) != null:
			Cine.body(w, who).visible = false
	if _want("s33"):
		Cine.place(w, "player", S33, Vector3(-1.5, 0, 5.2))
		_f("player").eyes_on(Vector3(-1.5, 1.5, 5.2))
		await _wait(0.8)
		Cine.shot(w, Vector3(-3.2, 1.5, 7.9), S33 + Vector3(0, 1.3, 0), 42.0)
		await _still("s33")
	if _want("s34"):
		Cine.body(w, "player").visible = false
		await _wait(0.4)
		var eye := S33 + Vector3(0.5, 1.6, 0.1)
		var aim := Vector3(1.6, 1.3, -1.2)
		Cine.shot(w, eye, aim, 40.0)
		await _still("s34")
		Cine.body(w, "player").visible = true
	if _want("s35"):
		Cine.place(w, "player", S33, cc)
		_f("player").release(0.0)
		var h35 := _hand("player", "left", Vector3(0.2, 1.05, 0.38))
		_f("player").eyes_on(h35.global_position)
		await _wait(0.8)
		Cine.shot(w, Vector3(-3.2, 1.5, 7.9), S33 + Vector3(0, 1.3, 0), 42.0)
		await _still("s35")
	if _want("s36"):
		Cine.place(w, "player", S33, cc)
		_f("player").release(0.0)
		_hand("player", "left", Vector3(0.12, 1.32, 0.62))
		_f("player").eyes_on(cc + Vector3(0, 1.2, 0))
		await _wait(0.8)
		Cine.shot(w, S33 + Vector3(-1.5, 1.7, 0.9), Vector3(1.6, 1.3, -1.2), 40.0)
		await _still("s36")
	if _want("s37"):
		Cine.place(w, "player", S33, cc)
		_f("player").release(0.0)
		var hn := _hand("player", "left", Vector3(0.12, 1.32, 0.62))
		_f("player").eyes_on(cc + Vector3(0, 1.2, 0))
		await _wait(0.8)
		Cine.shot(w, Vector3(-3.6, 1.3, 10.6), S33 + Vector3(-0.2, 1.0, 0.0), 44.0)   # from the south-east: clear of the bunting pole, the well and the inn behind him
		await _still("s37")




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

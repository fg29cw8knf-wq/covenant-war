extends Node
## The green as the game has it at midnight, for the film's storyboard check:
## a plan from above and the sightlines the last shots depend on.
##   xvfb-run ... godot ... res://tests/map_check.tscn -- <out_dir>

const Ashford = preload("res://scripts/world/areas/ashford.gd")

var out := "/tmp/mapcheck"
var w: World
var v: AshfordVillage


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	Game.new_game("Sprout", "")
	Game.settings["first_steps"] = 0
	for f in ["arrived_ashford", "ash_started", "p1_crate_down", "corin_met", "first_deck", "ash_won_lantern", "ash_tam", "ash_tilly", "ash_nell", "ash_evening", "tilly_thanks", "collar_done", "collar_up"]:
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
	RenderingServer.render_loop_enabled = false
	await get_tree().create_timer(secs).timeout
	RenderingServer.render_loop_enabled = true


func _still(id: String) -> void:
	for l in get_tree().get_nodes_in_group("subtitle"):
		l.visible = false
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, id])
	print("STILL ", id)


func _box(n: Node3D) -> AABB:
	var top := AABB()
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var bb := (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
		top = bb if top.size == Vector3.ZERO else top.merge(bb)
	return top


func _run() -> void:
	Ashford._stage(w, Ashford.MID)
	Ashford._crowd(w)
	var cc := v.cart_centre()
	print("CART centre ", cc, " fall ", v.cart_fall_dir(), " along ", v.cart_along(), " box ", _box(v.hay_cart))
	for i in v.stalls.size():
		print("STALL ", i, " ", (v.stalls[i] as Node3D).global_position, " box ", _box(v.stalls[i]))
	for i in v.merchant_carts.size():
		print("MCART ", i, " ", (v.merchant_carts[i] as Node3D).global_position, " box ", _box(v.merchant_carts[i]))
	for who in ["player", "corin", "bram", "tilly", "tam", "nell"]:
		print("WHO ", who, " ", Cine.body(w, who).global_position)
	for h in v.houses:
		print("HOUSE ", h.id, " ", (h.root as Node3D).global_position, " inn ", h.inn)
	# from above, north up the picture: 56 m across
	Cine.shot(w, Vector3(0, 70, 0.01), Vector3.ZERO, 40.0)
	w.cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	w.cam.size = 40.0
	w.cam.global_transform = Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)), Vector3(0, 70, 0))
	w.cam.near = 1.0
	w.cam.far = 200.0
	await _wait(0.6)
	await _still("plan")
	w.cam.size = 64.0
	w.cam.global_transform = Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)), Vector3(4, 70, -2))
	await _wait(0.3)
	await _still("plan_wide")
	w.cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	# the village as the film leaves it: sky torn, carts over, roofs alight
	v.release_lanterns()
	v.lantern_t = 1000.0
	v.start_sigilfall()
	v.tear = 0.999
	v.carts_down()
	v.burn_roofs(false)
	for c in Ashford.CROWD:
		var cb := Cine.body(w, String(c[0]))
		if cb != null:
			cb.visible = false
	for who in ["bram", "tam", "nell"]:
		Cine.body(w, who).visible = false
	var fd := v.cart_fall_dir()
	var al := v.cart_along()
	var lane_b := cc + fd * (Ashford.CART_PIN - 0.1) + al * 0.1
	var lane_a := lane_b - al * 2.4
	Cine.place(w, "corin", lane_a, lane_b)
	Cine.place(w, "tilly", lane_a + Vector3(0.6, 0, 0.3), lane_b)
	Cine.place(w, "player", Ashford.RUN_END, cc)
	print("LANE a ", lane_a, " b ", lane_b)
	await _wait(1.0)
	# Sprout's eyes by the well, looking back east at the hay cart
	var eye := Ashford.RUN_END + Vector3(0.0, 1.55, 0.0)
	Cine.body(w, "player").visible = false
	Cine.shot(w, eye, cc + Vector3(0, 1.2, 0), 40.0)
	await _wait(0.4)
	await _still("from_well_40")
	Cine.shot(w, eye, cc + Vector3(0, 1.2, 0), 14.0)
	await _wait(0.4)
	await _still("from_well_14")
	Cine.body(w, "player").visible = true
	# from behind Corin and Tilly by the cart, looking back west over the green
	var behind := lane_a + (lane_a - Ashford.RUN_END).normalized() * 3.0 + Vector3(0, 1.7, 0)
	Cine.shot(w, behind, Ashford.RUN_END + Vector3(0, 1.0, 0), 46.0)
	await _wait(0.4)
	await _still("from_cart_west")
	# and up the lane from the same place
	Cine.shot(w, lane_a - al * 3.5 + Vector3(0, 1.7, 0), lane_b + al * 12.0 + Vector3(0, 1.2, 0), 46.0)
	await _wait(0.4)
	await _still("up_the_lane")
	# the game's own two strikes on the green during the run, and the third
	v.strike(Vector3(-3.0, 0, 1.2), Ashford.SIGIL_COLS[1], 0.25)
	await get_tree().create_timer(0.32).timeout
	Cine.body(w, "player").visible = false
	Cine.shot(w, eye, cc + Vector3(0, 1.2, 0), 40.0)
	await _still("from_well_strike")

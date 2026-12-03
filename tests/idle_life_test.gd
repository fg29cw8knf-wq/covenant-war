extends Node3D
## Half a minute of a group standing about (headless): their weight shifts
## with their feet kept where the clip has them, and they glance about.
##   godot --headless --fixed-fps 30 --path . res://tests/idle_life_test.tscn

func _ready() -> void:
	var ms := ["tam", "farmer", "corin_mam", "merchant", "bram_coat", "ysa"]
	for i in ms.size():
		var f := Figure3D.make(ms[i], ms[i]) as Figure3D
		add_child(f)
		f.position = Vector3(float(i % 3) * 1.6, 0, float(i / 3) * 1.8)
		f.snap_face(Vector3.FORWARD if i < 3 else Vector3.BACK)
	for i in 30 * 30:
		await get_tree().process_frame
	var figs := get_children().filter(func(c: Node) -> bool: return c is Figure3D)
	for f in figs:
		f.queue_free()
	await get_tree().process_frame
	# the hero walks close past a villager: the villager watches him
	var v := Figure3D.make("farmer", "farmer") as Figure3D
	add_child(v)
	v.snap_face(Vector3.FORWARD)
	var hero := Figure3D.make("player") as Figure3D
	add_child(hero)
	hero.position = Vector3(-4.0, 0.0, -1.5)
	hero.snap_face(Vector3.RIGHT)
	hero.walking = true
	hero.pace = 1.4
	var watched := 0
	var frames_near := 0
	for i in 30 * 6:
		hero.position.x += 1.4 / 30.0
		await get_tree().process_frame
		if hero.position.distance_to(v.position) < 3.0 and absf(hero.position.x) < 1.2:
			frames_near += 1
			if v._look_at == hero:
				watched += 1
	hero.walking = false
	hero.position = Vector3(30.0, 0.0, 0.0)
	for i in 60:
		await get_tree().process_frame
	var let_go := v._look_at != hero
	v.queue_free()
	hero.queue_free()
	await get_tree().process_frame
	# two talking side by side, facing the same way: they turn a little to each other
	var a := Figure3D.make("tam", "tam") as Figure3D
	var b := Figure3D.make("corin_mam", "corin_mam") as Figure3D
	add_child(a)
	add_child(b)
	a.position = Vector3(0.0, 0.0, 0.0)
	b.position = Vector3(1.6, 0.0, 0.0)
	a.snap_face(Vector3.FORWARD)
	b.snap_face(Vector3.FORWARD)
	for i in 20:
		await get_tree().process_frame
	b.talking = true
	for i in 60:
		await get_tree().process_frame
	var a_turn := rad_to_deg(a._body_turn)
	var b_turn := rad_to_deg(b._body_turn)
	var a_to_b := a.facing().dot(Vector3.RIGHT)
	var b_to_a := b.facing().dot(Vector3.LEFT)
	b.talking = false
	for i in 150:
		await get_tree().process_frame
	var back := rad_to_deg(absf(a._body_turn)) < 1.0 and rad_to_deg(absf(b._body_turn)) < 1.0
	var talk_ok := a_to_b > 0.25 and b_to_a > 0.25 and absf(a_turn) <= Figure3D.BODY_TURN_MAX + 0.5 and back
	print("idle_life_test: the hero watched in %d of %d frames he was close, let go after %s; talking, Tam turned %.1f and Corin's mam %.1f degrees to each other, back after %s" % [watched, frames_near, let_go, a_turn, b_turn, back])
	var ok := watched > frames_near / 2 and let_go and talk_ok and Figure3D.shift_foot_err < 0.01 and Figure3D.shift_most > 0.8 and Figure3D.glances >= 6 \
		and Figure3D.shift_checked > 0 and Figure3D.shift_roll_wrong == 0
	print("idle_life_test: %s (feet left %.1f mm from the clip at most, weight shifted %.2f of the way at most, the hip over the standing leg higher in %d of %d frames, %d glances)" % ["PASS" if ok else "FAIL", Figure3D.shift_foot_err * 1000.0, Figure3D.shift_most, Figure3D.shift_checked - Figure3D.shift_roll_wrong, Figure3D.shift_checked, Figure3D.glances])
	get_tree().quit()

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
	var hero_nods := Figure3D.nods_given
	hero.walking = false
	hero.position = Vector3(30.0, 0.0, 0.0)
	for i in 60:
		await get_tree().process_frame
	var let_go := v._look_at != hero
	# the hero comes back and stops in front of him, facing him: a nod (before
	# a word's said); a talk begun at once after opens with no second one
	var before := Figure3D.nods_given
	hero.position = Vector3(0.0, 0.0, -1.6)
	hero.snap_face(Vector3.BACK)
	v._nodded.clear()
	var greeted_stop := false
	for i in 60:
		await get_tree().process_frame
		if Figure3D.nods_given > before and v._look_at == hero:
			greeted_stop = true
	var lead := 0.0
	var again := v.greet(hero)
	var greeted := greeted_stop and not again
	v._nodded.clear()
	greeted = greeted and v.greet(hero)
	for i in 30:
		await get_tree().process_frame
	v.queue_free()
	hero.queue_free()
	await get_tree().process_frame
	# two walking towards each other pass close: they look and nod
	var w1 := Figure3D.make("farmer", "farmer") as Figure3D
	var w2 := Figure3D.make("trader", "trader") as Figure3D
	add_child(w1)
	add_child(w2)
	w1.position = Vector3(-0.6, 0.0, 6.0)
	w2.position = Vector3(0.6, 0.0, -6.0)
	w1.snap_face(Vector3.FORWARD)
	w2.snap_face(Vector3.BACK)
	w1.walking = true
	w2.walking = true
	w1.pace = 1.3
	w2.pace = 1.3
	var looked_pass := false
	before = Figure3D.nods_given
	for i in 30 * 6:
		w1.position.z -= 1.3 / 30.0
		w2.position.z += 1.3 / 30.0
		await get_tree().process_frame
		if w1._look_at == w2 and w2._look_at == w1:
			looked_pass = true
	var pass_nods := Figure3D.nods_given - before
	w1.queue_free()
	w2.queue_free()
	await get_tree().process_frame
	# a child fidgets more than a grown man stood beside it
	var kid := Figure3D.make("child_b", "child_b") as Figure3D
	var man := Figure3D.make("farmer", "farmer") as Figure3D
	add_child(kid)
	add_child(man)
	kid.position = Vector3(20.0, 0.0, 0.0)
	man.position = Vector3(26.0, 0.0, 0.0)
	kid.snap_face(Vector3.FORWARD)
	man.snap_face(Vector3.FORWARD)
	var kid_glances := 0
	var man_glances := 0
	var kid_was := 0.0
	var man_was0 := 0.0
	var rocked := 0.0
	for i in 30 * 40:
		await get_tree().process_frame
		rocked = maxf(rocked, kid._rock)
		if kid._glance_left > kid_was + 0.3:
			kid_glances += 1
		if man._glance_left > man_was0 + 0.3:
			man_glances += 1
		kid_was = kid._glance_left
		man_was0 = man._glance_left
	var all_glances := kid_glances + man_glances
	print("idle_life_test: the hero nodded to as he passed: %s; greeted with a nod as he stopped before him, the talk then opening without another, or with one if none yet (%.0f): %s; two passing looked at each other: %s, nodded %d times; in 40 s the child glanced %d times of %d, rocked %.2f" % [hero_nods > 0, lead, greeted, looked_pass, pass_nods, kid_glances, all_glances, rocked])
	var nod_ok := hero_nods > 0 and greeted and looked_pass and pass_nods >= 2 and kid_glances > man_glances and rocked > 0.8 \
		and Figure3D.nods_back > 0
	kid.queue_free()
	man.queue_free()
	await get_tree().process_frame
	# an old woman beside a grown man: she glances less often and turns slower
	var old := Figure3D.make("nell", "nell") as Figure3D
	var man2 := Figure3D.make("farmer", "farmer") as Figure3D
	add_child(old)
	add_child(man2)
	old.position = Vector3(40.0, 0.0, 0.0)
	man2.position = Vector3(46.0, 0.0, 0.0)
	old.snap_face(Vector3.FORWARD)
	man2.snap_face(Vector3.FORWARD)
	var old_n := 0
	var man_n := 0
	var old_was := 0.0
	var man_was := 0.0
	for i in 30 * 90:
		await get_tree().process_frame
		if old._glance_left > old_was + 0.5:
			old_n += 1
		if man2._glance_left > man_was + 0.5:
			man_n += 1
		old_was = old._glance_left
		man_was = man2._glance_left
	var elder_ok := old_n < man_n
	old.queue_free()
	man2.queue_free()
	await get_tree().process_frame
	# the cold: three stood about in it hunch and hug themselves, feet planted
	var cold_figs := []
	for m in ["farmer", "trader", "corin_mam"]:
		var c := Figure3D.make(m, m) as Figure3D
		add_child(c)
		c.position = Vector3(60.0 + float(cold_figs.size()) * 1.6, 0.0, 0.0)
		c.snap_face(Vector3.FORWARD)
		cold_figs.append(c)
	var hunch_frames := 0
	var hug0 := Figure3D.cold_hugs_frames
	Figure3D.cold_hug = true   # (off in the game until it's made again, 27 December; it's still built)
	for i in 30 * 40:
		for c in cold_figs:
			(c as Figure3D).cold_left = 1.0
			if float((c as Figure3D)._cold_k.hunch) > 0.5:
				hunch_frames += 1
		await get_tree().process_frame
	var hug_frames := Figure3D.cold_hugs_frames - hug0
	Figure3D.cold_hug = false
	for c in cold_figs:
		(c as Figure3D).queue_free()
	await get_tree().process_frame
	# the misty morning's breath (Weather's: everyone under the world) makes
	# them cold; one figure's own breath (Bram's memory) doesn't
	var place := Node3D.new()
	add_child(place)
	var villager := Figure3D.make("farmer", "farmer") as Figure3D
	place.add_child(villager)
	villager.position = Vector3(80.0, 0.0, 0.0)
	var alone := Figure3D.make("trader", "trader") as Figure3D
	add_child(alone)
	alone.position = Vector3(84.0, 0.0, 0.0)
	var morning := Breath.new()
	morning.under = place
	add_child(morning)
	var memory := Breath.new()
	memory.who = [alone]
	add_child(memory)
	for i in 30:
		await get_tree().process_frame
	var breath_cold := villager.cold_left > 0.0 and alone.cold_left <= 0.0
	place.queue_free()
	alone.queue_free()
	morning.queue_free()
	memory.queue_free()
	await get_tree().process_frame
	nod_ok = nod_ok and breath_cold
	print("idle_life_test: the morning's breath makes them cold: %s" % breath_cold)
	print("idle_life_test: the hero nodded back %d times; in a minute and a half Nell glanced %d times, the farmer beside her %d; in 40 s of cold, %d frames hunched, %d hugging" % [Figure3D.nods_back, old_n, man_n, hunch_frames, hug_frames])
	nod_ok = nod_ok and elder_ok and hunch_frames > 30 and hug_frames > 30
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
	var ok := watched > frames_near / 2 and let_go and talk_ok and nod_ok and Figure3D.shift_foot_err < 0.01 and Figure3D.shift_most > 0.8 and Figure3D.glances >= 6 \
		and Figure3D.shift_checked > 0 and Figure3D.shift_roll_wrong == 0
	print("idle_life_test: %s (feet left %.1f mm from the clip at most, weight shifted %.2f of the way at most, the hip over the standing leg higher in %d of %d frames, %d glances)" % ["PASS" if ok else "FAIL", Figure3D.shift_foot_err * 1000.0, Figure3D.shift_most, Figure3D.shift_checked - Figure3D.shift_roll_wrong, Figure3D.shift_checked, Figure3D.glances])
	get_tree().quit()

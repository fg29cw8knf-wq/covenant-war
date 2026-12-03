extends Node3D
## How long a frame takes with a dozen of the cast standing and walking,
## hands kept clear or not (Figure3D.hand_clear).
##   godot --headless --path . res://tests/clear_bench.tscn


func _ready() -> void:
	var ms := ["tam", "merchant", "ned", "krell", "bram_coat", "hob", "farmer", "corin_mam", "sun_guard", "ysa", "enforcer", "tobin"]
	var figs := []
	for i in ms.size():
		var f := Figure3D.make(ms[i], ms[i]) as Figure3D
		add_child(f)
		f.position = Vector3(float(i) * 1.5, 0, 0)
		f.snap_face(Vector3.FORWARD)
		f.walking = i % 2 == 0
		f.pace = 1.4
		figs.append(f)
	for on in [false, true, false, true]:
		Figure3D.hand_clear = on
		Figure3D.stand_wrist = on
		for i in 30:
			await get_tree().process_frame
		var t0 := Time.get_ticks_usec()
		for i in 120:
			await get_tree().process_frame
		print("clear_bench: hand_clear %s: %.2f ms a frame" % [on, float(Time.get_ticks_usec() - t0) / 120000.0])
	# (the check itself, called straight)
	var t1 := Time.get_ticks_usec()
	var n := 0
	for f: Figure3D in figs:
		for i in 200:
			f._clear_need("left")
			f._clear_need("right")
			n += 2
	print("clear_bench: one hand's check %.1f us" % (float(Time.get_ticks_usec() - t1) / float(n)))
	var t2 := Time.get_ticks_usec()
	for f: Figure3D in figs:
		for i in 100:
			f._wrist_room("left", 0.6)
	print("clear_bench: a standing wrist's search %.1f us" % (float(Time.get_ticks_usec() - t2) / float(figs.size() * 100)))
	get_tree().quit()

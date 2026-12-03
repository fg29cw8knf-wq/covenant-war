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
	var ok := Figure3D.shift_foot_err < 0.01 and Figure3D.shift_most > 0.8 and Figure3D.glances >= 6 \
		and Figure3D.shift_checked > 0 and Figure3D.shift_roll_wrong == 0
	print("idle_life_test: %s (feet left %.1f mm from the clip at most, weight shifted %.2f of the way at most, the hip over the standing leg higher in %d of %d frames, %d glances)" % ["PASS" if ok else "FAIL", Figure3D.shift_foot_err * 1000.0, Figure3D.shift_most, Figure3D.shift_checked - Figure3D.shift_roll_wrong, Figure3D.shift_checked, Figure3D.glances])
	get_tree().quit()

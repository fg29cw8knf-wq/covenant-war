extends Node3D
## Nobody hops on their seat as they start to talk or stop (27 December:
## Figure3D._play, sat_whole). Corin, the hero and Bram sat down, each made to
## talk and stop three times: how far their hips move up or down as their clip
## changes. Then the same as it was before, to see that this would show it.
##   godot --headless --fixed-fps 20 --path . res://tests/sat_talk_test.tscn


func _ready() -> void:
	var bad := []
	for whole in [true, false]:
		Figure3D.sat_whole = whole
		var most := 0.0
		for nm: String in ["corin", "player_a", "bram"]:
			var f: Figure3D = Figure3D.new().setup(nm) as Figure3D
			add_child(f)
			f.sit(0.5)
			await get_tree().create_timer(1.5).timeout
			var h := f._skel.find_bone("Hips")
			var lo := INF
			var hi := -INF
			var turned := 0
			var was := f._clip
			var t := 0.0
			while t < 5.9:
				f.talking = int(t) % 2 == 1
				await get_tree().process_frame
				t += get_process_delta_time()
				var y := f._skel.get_bone_pose_position(h).y
				lo = minf(lo, y)
				hi = maxf(hi, y)
				turned += int(f._clip != was)
				was = f._clip
			print("SAT TALK TEST: %s, %s: hips moved %.1f cm over %d changes of clip" % [nm, "now" if whole else "before", (hi - lo) * 100.0, turned])
			if turned < 5:
				bad.append("%s changed clip only %d times" % [nm, turned])
			most = maxf(most, hi - lo)
			f.queue_free()
		if whole and most > 0.006:
			bad.append("someone hops %.1f cm on their seat as they talk" % (most * 100.0))
		if not whole and most < 0.02:
			bad.append("the old way didn't show the hop, so this test can't")
	Figure3D.sat_whole = true
	print("SAT TALK TEST: ", "ok" if bad.is_empty() else "; ".join(bad))
	get_tree().quit(0 if bad.is_empty() else 1)

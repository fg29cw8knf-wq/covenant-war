extends SceneTree
## The pace a walk or a run goes at by its own feet (1 January): how fast the planted
## foot goes back under them, for Figure3D.OWN_GAIT on a new body.
##   godot --headless --path . --script res://tools/gait_pace.gd -- <id> [id ...]
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	for id: String in OS.get_cmdline_user_args():
		var f = load("res://scripts/world/figure_3d.gd").new().setup(id)
		root.add_child(f)
		await process_frame
		var sk: Skeleton3D = f._skel
		var line := id
		for c: String in ["walk", "run", "sneak"]:
			if not f.anim.has_animation(c):
				continue
			f.anim.speed_scale = 1.0
			f.anim.play(c)
			var n := 240
			var len: float = f.anim.get_animation(c).length
			var z := {"LeftToeBase": [], "RightToeBase": []}
			var y := {"LeftToeBase": [], "RightToeBase": []}
			for k in n:
				f.anim.seek(len * k / n, true)
				for b: String in z:
					var p := sk.get_bone_global_pose(sk.find_bone(b)).origin
					z[b].append(p.z)
					y[b].append(p.y)
			var v := []
			for b: String in z:
				var lo: float = y[b].min()
				var hi: float = y[b].max()
				for k in n:
					if y[b][k] < lo + (hi - lo) * 0.12:
						v.append((z[b][(k + n - 1) % n] - z[b][(k + 1) % n]) / (2.0 * len / n))
			v.sort()
			line += "  %s %.2f m/s (now %s)" % [c, v[v.size() / 2], f.OWN_GAIT.get(f._model_name, {}).get(c, "-")]
		print("GAIT ", line)
		f.free()
	quit()

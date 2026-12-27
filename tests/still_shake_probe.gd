extends Node
## Hands (and the whole body) shaking while a figure stands still (7 December,
## Gary: "Players hand also shakes when not moving"; "Bram body glitches
## before you press something to pick up the baby"). Each model named stands
## in its standing clip for a few seconds at a fixed 60 frames a second;
## every frame, as the skeleton is drawn (after every modifier: the clip,
## the arms drawn in, the hands eased and kept clear), each bone's turn and
## place in the figure's own frame is noted. A standing body moves smoothly:
## from one frame to the next its bones turn by about as much as the frame
## before. A shake is a bone that turns one way and back again, frame to
## frame. For each bone, the "jerk": the second difference of its turn
## (degrees) and of its place (mm), its worst and how often it's over a
## threshold, and the worst bones of each model.
##
##   godot --headless --fixed-fps 60 --path . res://tests/still_shake_probe.tscn -- [model ...] [secs=4] [before]
##
## `before`: Figure3D.wrist_room_keeps_fore false (the forearm's roll left as
## the room's search left it: the shake). Prints "SHAKE:" lines.

var secs := 4.0
var stop := false   # walk first, then measure from the moment they stop
var walk := false   # walking on the spot the whole time
var pace_walk := 1.2
var _rows := {}      # bone -> Array of [Quaternion, Vector3] each frame
var _f: Figure3D
var _on := false


func _ready() -> void:
	var models: Array = []
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("secs="):
			secs = float(s.substr(5))
		elif s == "before":
			Figure3D.wrist_room_keeps_fore = false
			Figure3D.clear_still = false
			Figure3D.arm_turn_exact = false
			Figure3D.wrist_back_eased = false
			Figure3D.clear_walk_eased = false
		elif s.begins_with("down="):
			Figure3D.clear_down_in = float(s.substr(5))
		elif s == "slowdown":
			# (27 December's before: the push off his clothes as slow to come in
			# while an arm's still coming down as when it's at rest)
			Figure3D.clear_down_quick = false
			Figure3D.clear_way_kept = false
		elif s == "nofade":
			Figure3D.clear_fades = false   # (8 December's before)
		elif s == "fore_only":
			Figure3D.clear_still = false
		elif s == "log":
			Figure3D.clear_log = true
		elif s == "stop":
			stop = true
		elif s == "walk":
			walk = true
		elif s.begins_with("pace="):
			pace_walk = float(s.substr(5))
		elif s == "noarm":
			Figure3D.arm_ease = false
		elif s == "noclear":
			Figure3D.hand_clear = false
		elif s == "nohand":
			Figure3D.hand_ease = false
		elif s == "noroom":
			Figure3D.stand_wrist = false
		elif s.begins_with("trace="):
			trace = s.substr(6)
		else:
			models.append(s)
	if models.is_empty():
		models = ["player_a", "bram_coat", "bram"]
	var cam := Camera3D.new()
	add_child(cam)
	cam.position = Vector3(0, 1.2, 4)
	for m in models:
		await _probe(String(m))
	get_tree().quit()


func _probe(mname: String) -> void:
	_f = Figure3D.new().setup(mname) as Figure3D
	add_child(_f)
	for i in 3:
		await get_tree().process_frame
	if _f._skel == null:
		print("SHAKE: %s has no skeleton" % mname)
		_f.queue_free()
		return
	_rows.clear()
	_f._skel.skeleton_updated.connect(_on_skel)
	# (settled into its standing clip and the arms drawn in first; with
	# `stop`, walking on the spot first, then stopped as the count starts)
	if stop or walk:
		_f.walking = true
		_f.pace = pace_walk
	for i in 60 if not stop else 100:
		await get_tree().process_frame
	if stop and not walk:
		_f.walking = false
		_f.pace = 0.0
	_on = true
	for i in int(secs * 60.0):
		await get_tree().process_frame
	_on = false
	_f._skel.skeleton_updated.disconnect(_on_skel)
	_report(mname)
	_f.queue_free()
	await get_tree().process_frame


var trace := ""     # a side ("left"/"right"): its arm's bones each frame, with the hand's ease
var _tn := 0
var _prev := {}


func _on_skel() -> void:
	if not _on:
		return
	var sk := _f._skel
	if trace != "":
		_trace_frame(sk)
	for b in sk.get_bone_count():
		var g := sk.get_bone_global_pose(b)
		var nm := sk.get_bone_name(b)
		if not _rows.has(nm):
			_rows[nm] = []
		(_rows[nm] as Array).append([g.basis.orthonormalized().get_rotation_quaternion(), g.origin])


func _trace_frame(sk: Skeleton3D) -> void:
	_tn += 1
	var pre := "Left" if trace == "left" else "Right"
	var he = sk.get_node_or_null("HandEase")
	var line := "TRACE %3d" % _tn
	for b in ["Arm", "ForeArm", "Hand", "HandIndex1", "HandIndex3"]:
		var i := sk.find_bone(pre + b)
		var q := sk.get_bone_global_pose(i).basis.orthonormalized().get_rotation_quaternion()
		var d := 0.0
		if _prev.has(b):
			d = rad_to_deg((q * (_prev[b] as Quaternion).inverse()).get_angle())
			if d > 180.0:
				d = 360.0 - d
		_prev[b] = q
		line += "  %s %5.2f" % [b, d]
	if he != null:
		line += "  k %.2f ka %.2f ws %.3f room %.3f age %d" % [float(he.k[trace]), float(he.ka[trace]), float(he.ws[trace]), float(he.room[trace]), int(he.room_age[trace])]
	line += "  held %.2f deg age %.2f" % [rad_to_deg(float(_f._clear_held[trace])), float(_f._clear_age[trace])]
	line += "  clip %s walking %s" % [_f._clip, _f.walking]
	print(line)


func _report(mname: String) -> void:
	var worst: Array = []
	for nm: String in _rows:
		var r: Array = _rows[nm]
		if r.size() < 4:
			continue
		var jerk_a := 0.0
		var jerk_p := 0.0
		var over := 0
		var at := -1
		for i in range(2, r.size()):
			var q0: Quaternion = r[i - 2][0]
			var q1: Quaternion = r[i - 1][0]
			var q2: Quaternion = r[i][0]
			# (the turn from frame to frame, and how much that changed)
			var d1 := q1 * q0.inverse()
			var d2 := q2 * q1.inverse()
			var j := rad_to_deg((d2 * d1.inverse()).get_angle())
			if j > 180.0:
				j = 360.0 - j
			var p0: Vector3 = r[i - 2][1]
			var p1: Vector3 = r[i - 1][1]
			var p2: Vector3 = r[i][1]
			var jp := ((p2 - p1) - (p1 - p0)).length() * 1000.0
			if j > 0.6 or jp > 2.0:
				over += 1
			if j > jerk_a:
				jerk_a = j
				at = i
			jerk_p = maxf(jerk_p, jp)
		worst.append([nm, jerk_a, jerk_p, over, at])
	worst.sort_custom(func(a, b): return float(a[1]) + float(a[2]) * 0.3 > float(b[1]) + float(b[2]) * 0.3)
	var hands := 0
	for w in worst:
		if String(w[0]).contains("Hand") or String(w[0]).contains("ForeArm"):
			hands = maxi(hands, int(w[3]))
	print("SHAKE: %s %s%s: frames over (turn 0.6 deg or place 2 mm, second difference), worst hand/forearm bone %d of %d" % [
		mname, "walking, " if walk else ("stopping, " if stop else ""), "before" if not Figure3D.wrist_room_keeps_fore else ("forearm fix only" if not Figure3D.clear_still else "now"), hands, int(secs * 60.0) - 2])
	for i in mini(8, worst.size()):
		var w: Array = worst[i]
		print("SHAKE:   %-22s jerk %.2f deg (frame %d), %.1f mm, %d frames over" % [w[0], w[1], w[4], w[2], w[3]])

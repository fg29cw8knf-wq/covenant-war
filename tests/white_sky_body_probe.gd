extends Node
## Bram's body from the rim of the crater to the pick-up (7 December, Gary:
## "Bram body glitches before you press something to pick up the baby").
## Plays the Night of the White Sky as the player would (walking on, each
## line tapped on), and from his first sight of the bowl to two seconds after
## the pick-up prompt comes up (it's then left waiting), every frame as his
## skeleton is drawn notes each bone's turn and place in his own frame, and
## his body's turn in the world. A bone that turns one way and back from one
## frame to the next (its second difference) is a glitch; so is the body
## turning by more in a frame than a man turns. Prints "BODY:" lines: the
## frames over, and the worst moments with the time before the prompt.
##
##   godot --headless --fixed-fps 60 --path . res://tests/white_sky_body_probe.tscn -- [before]
##
## `before`: the standing hands as they were (Figure3D's fixes of 7 December off).

var m: WhiteSky
var _t := 0.0
var _line_t := 0.0
var _on := false
var _prompt_t := -1.0
var _rows := {}       # bone -> [[t, Quaternion, Vector3]]
var _yaw: Array = []  # [t, yaw]
var _done := false
var _hooked := false
const DrawHold = preload("res://tests/draw_hold.gd")
var _stills := ""     # stills=<dir>: a still every STILL_EVERY s from the bowl to the prompt's end
const STILL_EVERY := 0.1
var _next_still := 0.0
var _n := 0
var _shooting := false


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("before"):
		Figure3D.wrist_room_keeps_fore = false
		Figure3D.clear_still = false
		Figure3D.arm_turn_exact = false
		Figure3D.wrist_back_eased = false
		Figure3D.clear_walk_eased = false
		WhiteSky.SlopeFeet.steady = false
		WhiteSky.approach_curved = false
	for a in args:
		if String(a).begins_with("stills="):
			_stills = String(a).substr(7)
			DirAccess.make_dir_recursive_absolute(_stills)
			get_window().size = Vector2i(640, 360)
			DrawHold.start_keys()
	get_tree().root.theme = UITheme.make()
	Game.settings["seen_white_sky"] = false
	m = WhiteSky.new()
	add_child(m)
	await get_tree().process_frame
	m.play()


func _process(delta: float) -> void:
	_t += delta
	if m == null or not is_instance_valid(m) or _done:
		return
	# (on to the crater by a tap on the snow at it, whenever the walk is his)
	if m._roam and not m._out and m._open_k <= 0.0:
		m._move_target = Vector3(WhiteSky.CRATER.x, 0.0, WhiteSky.CRATER.z)
	var ov = m._ov
	if ov != null and ov._waiting:
		_line_t += delta
		if _line_t > 1.6:
			_line_t = 0.0
			ov._next.emit()
	if not _hooked and m._bram is Figure3D and (m._bram as Figure3D)._skel != null:
		_hooked = true
		(m._bram as Figure3D)._skel.skeleton_updated.connect(_on_skel)
	# (from the first sight of the bowl: the reveal sets where he'll kneel)
	if not _on and m._bottom != Vector3.ZERO:
		_on = true
		WhiteSky.SlopeFeet.log_feet = OS.get_cmdline_user_args().has("feet")
		print("BODY: watching from %.2f s (the bowl seen)" % _t)
	if _prompt_t < 0.0 and m._hint != null and m._hint.modulate.a > 0.9 and m._hint.text.contains("pick up"):
		_prompt_t = _t
		print("BODY: the prompt at %.2f s" % _t)
	if _stills != "" and _on and not _shooting and _t >= _next_still:
		_next_still = _t + STILL_EVERY
		_still()
	if _prompt_t > 0.0 and _t > _prompt_t + 2.0 and not _shooting:
		_done = true
		_report()
		get_tree().quit(0)
	if false:
		print("BODY dbg t %.1f roam %s open %.2f dist %.1f bottom %s waiting %s hint '%s' %.2f" % [_t, m._roam, m._open_k, m._crater_dist(), m._bottom, ov._waiting if ov != null else false, m._hint.text if m._hint != null else "", m._hint.modulate.a if m._hint != null else 0.0])
	if _t > 240.0:
		print("BODY: no prompt by 240 s")
		get_tree().quit(1)


func _still() -> void:
	_shooting = true
	var t := _t
	DrawHold.hold()
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	DrawHold.release()
	_n += 1
	get_viewport().get_texture().get_image().save_png(_stills.path_join("%03d_t%05.2f.png" % [_n, t]))
	_shooting = false


func _on_skel() -> void:
	if not _on or _done:
		return
	var fig := m._bram as Figure3D
	var sk := fig._skel
	for b in sk.get_bone_count():
		var g := sk.get_bone_global_pose(b)
		var nm := sk.get_bone_name(b)
		if not _rows.has(nm):
			_rows[nm] = []
		(_rows[nm] as Array).append([_t, g.basis.orthonormalized().get_rotation_quaternion(), g.origin])
	var f := fig._pivot.global_transform.basis.z
	_yaw.append([_t, atan2(f.x, f.z)])


func _report() -> void:
	var events: Array = []
	var over := 0
	var frames := 0
	for nm: String in _rows:
		var r: Array = _rows[nm]
		frames = maxi(frames, r.size())
		for i in range(2, r.size()):
			var d1 := (r[i - 1][1] as Quaternion) * (r[i - 2][1] as Quaternion).inverse()
			var d2 := (r[i][1] as Quaternion) * (r[i - 1][1] as Quaternion).inverse()
			var j := rad_to_deg((d2 * d1.inverse()).get_angle())
			if j > 180.0:
				j = 360.0 - j
			var jp := (((r[i][2] as Vector3) - (r[i - 1][2] as Vector3)) - ((r[i - 1][2] as Vector3) - (r[i - 2][2] as Vector3))).length() * 1000.0
			if (j > 3.0 or jp > 15.0) and not (nm.contains("Toe") or nm.ends_with("4")):
				events.append([float(r[i][0]) - _prompt_t, nm, j, jp])
	events.sort_custom(func(a, b): return float(a[2]) + float(a[3]) * 0.2 > float(b[2]) + float(b[3]) * 0.2)
	# (one line a moment: the worst bone in it)
	var seen := {}
	var shown := 0
	var moments := 0
	for e in events:
		var k := snappedf(float(e[0]), 0.05)
		if seen.has(k):
			continue
		seen[k] = true
		moments += 1
		if shown < 14:
			shown += 1
			print("BODY:   %+6.2f s from the prompt  %-18s jerk %5.1f deg, %6.1f mm" % [e[0], e[1], e[2], e[3]])
	# (and in time order, the worst bone of each moment)
	var by_t: Array = []
	var seen2 := {}
	for e in events:
		var k2 := snappedf(float(e[0]), 0.05)
		if not seen2.has(k2):
			seen2[k2] = true
			by_t.append(e)
	by_t.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for e in by_t:
		print("BODY  t %+6.2f  %-18s %5.1f deg %6.1f mm" % [e[0], e[1], e[2], e[3]])
	var turns := 0
	var worst_turn := 0.0
	for i in range(2, _yaw.size()):
		var a := wrapf(float(_yaw[i][1]) - float(_yaw[i - 1][1]), -PI, PI)
		var b := wrapf(float(_yaw[i - 1][1]) - float(_yaw[i - 2][1]), -PI, PI)
		var jj := rad_to_deg(absf(a - b))
		worst_turn = maxf(worst_turn, jj)
		if jj > 2.0:
			turns += 1
	print("BODY: %s: %d moments with a bone kicking (over 3 deg or 15 mm, toes and fingertips aside) in %d frames; body's turn kicked %d times (worst %.1f deg)" % [
		"before" if not Figure3D.clear_still else "now", moments, frames, turns, worst_turn])

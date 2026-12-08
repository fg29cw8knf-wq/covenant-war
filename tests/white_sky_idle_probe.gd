extends Node
## Bram's arms while the player isn't doing anything (8 December, Gary: "Brams
## arms shake when player not moving"). Plays the Night of the White Sky as a
## player would, but slowly: he's left standing a few seconds when the walk
## first becomes his, again part way in, at the pick-up prompt, at each of the
## duel's three asks, and twice on the walk out; and every line is left up a
## while before it's tapped on. Every frame, as his skeleton is drawn (after
## every modifier), each bone of his arms and trunk is noted in his own frame.
## A bone that goes one way and back from one frame to the next (its second
## difference) is a shake. Reported by where in the memory he is and by
## whether he's standing still, at the frame rate the run is given:
##
##   godot --headless --fixed-fps 120 --path . res://tests/white_sky_idle_probe.tscn -- [idle=4] [trace=<phase>] [duel]
##
## Run it at 60 and at 120 (the Mac's and the iPhone's screens): a correction
## that's right at one rate can ring at the other. Prints "IDLE:" lines.

var m: WhiteSky
var idle := 4.0
var trace := ""
var _t := 0.0
var _line_t := 0.0
var _hold_hint := 0.0
var _ask_hold := 0.0
var _hooked: Skeleton3D = null
var _phase := "start"
var _last := {}        # bone -> [q1, p1, q0, p0] the two frames before
var _stats := {}       # phase|still -> bone -> [frames, max j, over j, max jp, over jp 1mm, over jp 3mm, sum jp]
var _frames := {}      # phase|still -> frames
var _pos_was := Vector3.INF
var _still_for := 0.0
var _dt := 1.0 / 60.0
var _in_from := -1.0
var _out_from := -1.0
var _was_roam := false
var _trace_n := 0
var _ev_n := 0
var _moving_for := 0.0
var _was_moving_for := 0.0
var stop_trace := false
var _stop_n := 0
var _sprev := {}
var max_t := 900.0
var tl_from := -1.0
var tl_secs := 6.0
var _pop_n := 0
var _duel_only := false
const BONES := ["Spine", "Spine1", "Spine2", "Neck", "Head", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand",
	"RightShoulder", "RightArm", "RightForeArm", "RightHand"]


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("idle="):
			idle = float(s.substr(5))
		elif s.begins_with("trace="):
			trace = s.substr(6)
		elif s == "duel":
			_duel_only = true
		elif s.begins_with("tl="):
			tl_from = float(s.substr(3))
		elif s.begins_with("tls="):
			tl_secs = float(s.substr(4))
		elif s.begins_with("max="):
			max_t = float(s.substr(4))
		elif s == "stops":
			stop_trace = true
		elif s == "nofade":
			Figure3D.clear_fades = false
		elif s == "before":
			# (the standing hands as they were before 7 December)
			Figure3D.wrist_room_keeps_fore = false
			Figure3D.clear_still = false
			Figure3D.arm_turn_exact = false
			Figure3D.wrist_back_eased = false
			Figure3D.clear_walk_eased = false
			WhiteSky.SlopeFeet.steady = false
			WhiteSky.approach_curved = false
	get_tree().root.theme = UITheme.make()
	Game.settings["seen_white_sky"] = false
	m = WhiteSky.new()
	add_child(m)
	await get_tree().process_frame
	if _duel_only:
		m._ov = m._own_overlay()
		m._black.modulate.a = 0.0
		m._ad = m._kneel_dir(Vector3.FORWARD)
		m._bottom = m._kneel_spot(m._ad)
		_carry(m)
		await m._duel()
		await m._walk_out()
		await m._close()
	else:
		m.play()


func _process(delta: float) -> void:
	_t += delta
	_dt = maxf(delta, 0.0001)
	if m == null or not is_instance_valid(m):
		return
	if m._done:
		_report()
		get_tree().quit(0)
		set_process(false)
		return
	if _t > max_t:
		print("IDLE: stopped at %.0f s (phase %s)" % [max_t, _phase])
		_report()
		get_tree().quit(1)
		set_process(false)
		return
	_hook()
	# where in the memory he is
	var ask := m.asking()
	if ask != "":
		_phase = "duel_ask_" + ask
	elif is_instance_valid(m._screen) and m._screen.game != null and not m._out:
		_phase = "duel"
	elif m._out:
		_phase = "out"
	elif m._hint != null and m._hint.modulate.a > 0.9 and m._hint.text.contains("pick up"):
		_phase = "prompt"
	elif _phase == "prompt" or _phase == "held":
		_phase = "held"
	elif m._roam:
		_phase = "in"
	# the walk: stand, walk, stand, walk on
	var walk := false
	if m._roam and (m._open_k <= 0.0 and m._signed_k <= 0.0):
		if not m._out:
			if _in_from < 0.0:
				_in_from = _t
			var k := _t - _in_from
			walk = k > idle and not (k > idle + 6.0 and k < idle * 2.0 + 6.0)
		else:
			if _out_from < 0.0:
				_out_from = _t
			var k2 := _t - _out_from
			walk = k2 > idle and not (k2 > idle + 4.0 and k2 < idle * 2.0 + 4.0)
	if walk:
		if not m._out:
			Input.action_release("move_up")
			m._move_target = Vector3(WhiteSky.CRATER.x, 0.0, WhiteSky.CRATER.z)
		else:
			Input.action_press("move_up")
	else:
		Input.action_release("move_up")
		if m._roam and m._move_target != Vector3.INF and not m._out:
			m._move_target = Vector3.INF
	if tl_from >= 0.0 and trace == "" and _t >= tl_from and _t < tl_from + tl_secs:
		var fg := m._bram as Figure3D
		print("IDLE tl %7.3f phase %s walk %s roam %s out %s open_k %.2f vel %.3f pos %s clip %s target %s climb %.2f" % [_t, _phase, walk, m._roam, m._out, m._open_k, m._vel.length(),
			fg.global_position if fg != null else Vector3.ZERO, fg._clip_now if fg != null and "_clip_now" in fg else "?", m._move_target != Vector3.INF, m._climb_k])
	# the lines, left up a while
	var ov = m._ov
	if ov != null and ov._waiting:
		_line_t += delta
		if _line_t > 3.0:
			_line_t = 0.0
			ov._next.emit()
	else:
		_line_t = 0.0
	# the pick-up, after standing at it
	if m._hint != null and m._hint.modulate.a > 0.9 and m._hint.text.contains("pick up"):
		_hold_hint += delta
		if _hold_hint > idle:
			m._tapped = true
			_hold_hint = 0.0
	# the duel's asks, each left waiting
	if ask != "":
		if m._hint.modulate.a > 0.9:
			_ask_hold += delta
		if _ask_hold > idle:
			_ask_hold = 0.0
			m.play_move()
	else:
		_ask_hold = 0.0
	if is_instance_valid(m) and m.get("_summon_clip") != null and m._summon_clip:
		m._skip_summon_clip()


func _hook() -> void:
	if not (m._bram is Figure3D):
		return
	var sk: Skeleton3D = (m._bram as Figure3D)._skel
	if sk == null or sk == _hooked:
		return
	_hooked = sk
	_last.clear()
	sk.skeleton_updated.connect(_on_skel.bind(sk))


func _on_skel(sk: Skeleton3D) -> void:
	if sk != _hooked or not is_instance_valid(m) or m._done:
		return
	var fig := m._bram as Figure3D
	var here: Vector3 = fig.global_position
	var moved := 0.0 if _pos_was == Vector3.INF else (here - _pos_was).length() / _dt
	_pos_was = here
	_still_for = _still_for + _dt if moved < 0.03 else 0.0
	var seen: bool = fig.is_visible_in_tree()
	# (still: stood a second and more; stopping: the second after he stops)
	var how := "still" if _still_for > 1.0 else ("stopping" if _still_for > 0.0 and _was_moving_for > 0.5 else "moving")
	if moved >= 0.03:
		_moving_for += _dt
		_was_moving_for = _moving_for
	else:
		_moving_for = 0.0
		if _still_for > 1.0:
			_was_moving_for = 0.0
	var key := "%s|%s" % [_phase, how if seen else "unseen"]
	if how == "stopping" and stop_trace and _stop_n < 140 and (_phase == "in" or _phase == "out"):
		_stop_n += 1
		var ln := "IDLE stop %7.3f %s +%.3f vel %.2f clip %s walking %s pace %.2f" % [_t, _phase, _still_for, m._vel.length(), fig._clip, fig.walking, fig.pace]
		for nm2: String in ["LeftArm", "RightArm", "LeftHand", "RightHand"]:
			var bi := sk.find_bone(nm2)
			var q2 := sk.get_bone_global_pose(bi).basis.orthonormalized().get_rotation_quaternion()
			var dd := 0.0
			if _sprev.has(nm2):
				dd = rad_to_deg((q2 * (_sprev[nm2] as Quaternion).inverse()).get_angle())
				dd = 360.0 - dd if dd > 180.0 else dd
			ln += "  %s %5.2f" % [nm2.replace("Left", "L").replace("Right", "R"), dd]
		print(ln)
	for nm3: String in ["LeftArm", "RightArm", "LeftHand", "RightHand"]:
		_sprev[nm3] = sk.get_bone_global_pose(sk.find_bone(nm3)).basis.orthonormalized().get_rotation_quaternion()
	_frames[key] = int(_frames.get(key, 0)) + 1
	if not _stats.has(key):
		_stats[key] = {}
	var st: Dictionary = _stats[key]
	var line := ""
	for nm: String in BONES:
		var b := sk.find_bone(nm)
		if b < 0:
			continue
		var g := sk.get_bone_global_pose(b)
		var q := g.basis.orthonormalized().get_rotation_quaternion()
		var p := g.origin
		if _last.has(nm):
			var l: Array = _last[nm]
			if l.size() == 4:
				var d1 := (l[0] as Quaternion) * (l[2] as Quaternion).inverse()
				var d2 := q * (l[0] as Quaternion).inverse()
				var j := rad_to_deg((d2 * d1.inverse()).get_angle())
				if j > 180.0:
					j = 360.0 - j
				var jp := ((p - (l[1] as Vector3)) - ((l[1] as Vector3) - (l[3] as Vector3))).length() * 1000.0
				if not st.has(nm):
					st[nm] = [0, 0.0, 0, 0.0, 0, 0, 0.0, 0]
				var r: Array = st[nm]
				r[0] += 1
				r[1] = maxf(r[1], j)
				r[2] += 1 if j > 0.5 else 0
				r[3] = maxf(r[3], jp)
				r[4] += 1 if jp > 1.0 else 0
				r[5] += 1 if jp > 3.0 else 0
				r[6] += jp
				if jp > 5.0 and key.ends_with("|still") and nm.ends_with("Hand") and _pop_n < 200:
					_pop_n += 1
					if _pop_n == 1 and trace == "auto":
						tl_from = _t
						trace = "x"
						var ovv = m._ov
						print("IDLE first pop at %.3f: clip %s, line waiting %s line_t %.2f, glimpsing %s, hint '%s' %.2f" % [_t, fig._clip, ovv._waiting if ovv != null else false, _line_t, m._glimpsing, m._hint.text if m._hint != null else "", m._hint.modulate.a if m._hint != null else 0.0])
					print("IDLE pop  %7.3f %-20s %-9s %.1f mm, %.1f deg (still for %.1f s; gust %.2f; clip %s action %s; hint %.2f)" % [_t, key, nm, jp, j, _still_for, m._gust_k, fig._clip, fig._action, m._hint.modulate.a if m._hint != null else 0.0])
				# (a shake proper: it went one way, and back the next frame)
				var s1 := (l[1] as Vector3) - (l[3] as Vector3)
				var s2 := p - (l[1] as Vector3)
				if s1.length() > 0.0004 and s2.length() > 0.0004 and s1.normalized().dot(s2.normalized()) < -0.5:
					r[7] += 1
					if key.ends_with("|still") and nm.ends_with("Hand") and _ev_n < 260 and (trace == "" or key.begins_with(trace)):
						_ev_n += 1
						print("IDLE back %7.3f %-20s %-9s %.1f mm then %.1f mm back (still for %.1f s)" % [_t, key, nm, s1.length() * 1000.0, s2.length() * 1000.0, _still_for])
				if trace != "" and _t >= tl_from and _t < tl_from + tl_secs and (nm.ends_with("Hand") or nm == "Spine2"):
					line += " %s jp %5.1f (%.3f %.3f %.3f)" % [nm.substr(0, 1), jp, p.x, p.y, p.z]
			_last[nm] = [q, p, l[0], l[1]]
		else:
			_last[nm] = [q, p]
	if line != "" and _trace_n < 1200:
		_trace_n += 1
		print("IDLE trace %7.3f %s%s" % [_t, key, line])


func _report() -> void:
	var keys := _frames.keys()
	keys.sort()
	print("IDLE: at %d frames a second (idle %.1f s); a bone's kick: its turn's second difference over 0.5 degrees, its place's over 1 mm and 3 mm" % [roundi(1.0 / _dt), idle])
	for key: String in keys:
		var st: Dictionary = _stats[key]
		var worst: Array = []
		for nm: String in st:
			var r: Array = st[nm]
			worst.append([nm, r])
		worst.sort_custom(func(a, b): return int(a[1][7]) * 1000.0 + float(a[1][3]) > int(b[1][7]) * 1000.0 + float(b[1][3]))
		var s := ""
		for w in worst.slice(0, 5):
			var r: Array = w[1]
			s += "  %s: back %d, %d/%d/%d of %d, worst %.1f mm %.1f deg" % [w[0], r[7], r[4], r[5], r[2], r[0], r[3], r[1]]
		print("IDLE: %-22s %5d frames |%s" % [key, int(_frames[key]), s])


func _carry(ws: WhiteSky) -> void:
	if not (ws._bram is Figure3D) or not is_instance_valid(ws._baby):
		return
	var fig := ws._bram as Figure3D
	ws._baby.reparent(fig._pivot, false)
	ws._baby.basis = Basis(Vector3.UP, -PI * 0.5)
	ws._baby.position = ws._tuck_point(fig)
	ws.hold_tucked(fig, 0.01)

extends Node
## Watches a World while a test plays the story, frame by frame, and prints
## anything that would look like a glitch to a player (lines start "QA:"):
##   cut      the camera jumps (a cut); listed so the rest can be read against it
##   pop      someone or something on screen jumps more than a stride in one
##            frame without a cut (teleport), or just after a cut (a frame of
##            the new shot with them in the wrong place)
##   snap     a hand or the head of someone on screen jumps in one frame (a
##            clip changed with no blend, a hand put on something at once)
##   turn     someone on screen turns round in one frame
##   slide    someone on screen moves along the ground without a walking clip
##   float    someone on screen stands well above or below the ground
##   tiny     the hero, his to walk about, no bigger than a thumbnail
##   hidden   ... or behind something, so he can't be seen
##   vis      someone on screen appears or vanishes without a cut
##   lines    a subtitle and the dialogue box up at the same time
##   short    a subtitle gone (or replaced) in under 20 frames: too quick to read
##   control  the player could walk during a film (busy off while cine is on)
##   stuck    nothing on (no film, no line, no menu) but the player can't move
##   music    the music changes track, stops, or starts a track from the top
##   hands    a hand inside somebody else, or inside its own owner, by the skin
##            (tests/hands_watch.gd); each also ends with a line starting
##            "HANDS THROUGH", which fails the part for the playtest bot
##   hitch    a frame that took far longer than those around it (with what
##            was happening): a load, many nodes at once, a shader compiling
## Add it with preload("res://tests/qa_monitor.gd").watch(world); it reports as it goes and sums up when
## the test quits (summary()).

var w: World
var frame := 0
var events: Array = []
var counts := {}
var _cam_xf := Transform3D()
var _cam_ok := false
var _last_cut := -100
var _prev := {}            # body instance id -> {pos, vis, on}
var _slide := {}
var _slide_from := {}           # id -> frames sliding
var _float := {}           # id -> frames off the ground
var _t_prev := 0
var _dts: Array = []
var _music := ""
var _stuck_frames := 0
var _last_line := ""
var quiet_kinds: Array = []
var body = null   # the body check, when asked for
var hands = null  # whose hand is in whom ("nohands" leaves it out)
var things = null # ... and in what, and what's got nobody carrying it


static func watch(world: World) -> Node:
	var m = load("res://tests/qa_monitor.gd").new()
	m.w = world
	m.name = "QAMonitor"
	world.add_child(m)
	return m


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# sampled as each frame begins: what the last frame drew, after every
	# script and tween had moved things
	get_tree().process_frame.connect(_sample)
	_t_prev = Time.get_ticks_usec()
	if not "nohands" in OS.get_cmdline_user_args():
		hands = load("res://tests/hands_watch.gd").watch(w, self)
	if not "nothings" in OS.get_cmdline_user_args():
		things = load("res://tests/things_watch.gd").watch(w, self)
	# "body" on the command line: the body check too (tests/body_check.gd:
	# joints, skin, hands and bodies through things), its stills in
	# <the run's folder>/body
	if "body" in OS.get_cmdline_user_args():
		var args := OS.get_cmdline_user_args()
		var out := String(args[0]).path_join("body") if args.size() > 0 and not String(args[0]).contains("=") else ""
		body = load("res://tests/body_check.gd").watch(w, out)


func _exit_tree() -> void:
	if get_tree().process_frame.is_connected(_sample):
		get_tree().process_frame.disconnect(_sample)


func _note(kind: String, text: String, whose := 0) -> void:
	counts[kind] = int(counts.get(kind, 0)) + 1
	var line := "QA: %-7s f%-6d %s  [%s]" % [kind, frame, text, _context()]
	events.append(line)
	if not kind in quiet_kinds:
		print(line)
		for q: Array in _past.get(whose, []):
			print("QA-WAS f%d at %s clip %s/%s%s yaw %.0f seat %.2f lying %.2f%s%s" % [q[0], _v(q[1]), q[2], q[3],
				" walking" if q[4] else "", rad_to_deg(q[5]), q[6], q[7], " busy" if q[8] else "", " cine" if q[9] else ""], " feet %s %s v %s%s" % [_v(q[10]), _v(q[11]), _v(q[12]), " sent" if q[13] else ""])


## Everybody's last few frames, printed under whatever they're flagged for: what
## they'd been doing is what says why (28 December, Gary: "fix the bits that are
## still not right": there were forty, and each had taken a run to run down).
const PAST := 9
var _past := {}

func _keep_past(key: int, pos: Vector3, f: Figure3D) -> void:
	if not _past.has(key):
		_past[key] = []
	var q: Array = _past[key]
	q.append([frame, pos, f._clip, String(f.anim.current_animation) if f.anim != null else "", f.walking, f._yaw, f.seat, f._lying, w.busy, w.cine, f.bone_pos("LeftFoot"), f.bone_pos("RightFoot"), w.player.velocity, w._move_target != null])
	if q.size() > PAST:
		q.pop_front()


## What's on screen now, to find the moment again: the line up, if any.
func _context() -> String:
	var s := ""
	if w.has_meta("cine_overlay"):
		var ov = w.get_meta("cine_overlay")
		if is_instance_valid(ov) and ov._line.modulate.a > 0.01:
			s = ov._line.get_parsed_text().strip_edges()
	if s == "" and w.hud != null and w.hud.dialogue.visible:
		s = String(w.hud.dialogue._name.text) + ": " + w.hud.dialogue._text.get_parsed_text()
	if s == "":
		s = "(%s)" % _last_line.left(50) if _last_line != "" else "-"
	return s.left(70)


## qa_trace=<who>:<from>-<to> on the command line prints that person's state
## every frame in that window (clip, facing, head and hands, where they are).
var _trace_who := ""
var _trace_from := 0
var _trace_to := -1


## qa_cam=<from>-<to> prints the camera every frame in that window (where it
## is, where it looks, its lens, and which shot has it).
var _cam_from := 0
var _cam_to := -1


func _read_trace_arg() -> void:
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("qa_cam="):
			var ab := String(a).substr(7).split("-")
			_cam_from = int(ab[0])
			_cam_to = int(ab[1]) if ab.size() > 1 else _cam_from + 30
		if String(a).begins_with("qa_trace="):
			var s := String(a).substr(9)
			_trace_who = s.get_slice(":", 0)
			var ab := s.get_slice(":", 1).split("-")
			_trace_from = int(ab[0])
			_trace_to = int(ab[1]) if ab.size() > 1 else _trace_from + 30


func _trace() -> void:
	if frame >= _cam_from and frame <= _cam_to:
		print("QA-CAM f%d at %s looking %s fov %.0f shot %d cine %s busy %s  [%s]" % [frame, _v(w.cam.global_position),
			_v(-w.cam.global_transform.basis.z), w.cam.fov, int(w.get_meta("cine_cam", 0)), w.cine, w.busy, _context()])
	if _trace_who == "" or frame < _trace_from or frame > _trace_to:
		return
	for row in _people():
		if String(row[0]) != _trace_who:
			continue
		var b: Node3D = row[1]
		var f = row[2]
		var s := "QA-TRACE f%d %s at %s" % [frame, _trace_who, _v(b.global_position)]
		if f is Figure3D:
			var g := f as Figure3D
			s += " clip %s (anim %s %.2f/%.2f) yaw %.0f->%.0f lying %.2f seat %.2f walking %s head %s rhand %s" % [g._clip,
				g.anim.current_animation, g.anim.current_animation_position, g.anim.current_animation_length,
				rad_to_deg(g._yaw), rad_to_deg(g._want_yaw), g._lying, g.seat, g.walking,
				_v(g.bone_pos("Head") - b.global_position), _v(g.bone_pos("RightHand") - b.global_position)]
		print(s)


func _sample() -> void:
	if not is_instance_valid(w) or w.cam == null or not w.is_inside_tree():
		return
	if frame == 0:
		_read_trace_arg()
	frame += 1
	_game_secs += get_process_delta_time()
	_trace()
	var now := Time.get_ticks_usec()
	var dt := float(now - _t_prev) / 1000.0
	_t_prev = now
	_check_hitch(dt)
	var cut := _check_cam()
	if cut:
		_last_cut = frame
	_check_people(cut)
	_check_hero()
	_check_lines()
	_check_control()
	_check_music()


# ------------------------------------------------------------------ frames ---

var _nodes := 0
var _objs := 0
var _res := 0


func _check_hitch(ms: float) -> void:
	var nodes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var objs := int(Performance.get_monitor(Performance.OBJECT_COUNT))
	var res := int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
	var dn := nodes - _nodes
	var dobj := objs - _objs
	var dres := res - _res
	_nodes = nodes
	_objs = objs
	_res = res
	if frame < 30:
		_dts.append(ms)
		return
	var sorted_dts := _dts.duplicate()
	sorted_dts.sort()
	var med: float = sorted_dts[sorted_dts.size() / 2]
	if ms > maxf(med * 3.0, 45.0):
		_note("hitch", "%.0f ms (usual %.0f): %+d nodes, %+d objects, %+d resources%s" % [ms, med, dn, dobj, dres,
			", screen black" if _black() else ""])
	_dts.append(ms)
	if _dts.size() > 90:
		_dts.pop_front()


var _dark_was := 0.0

func _darkness() -> float:
	var d := 0.0
	if w.has_meta("cine_overlay"):
		var ov = w.get_meta("cine_overlay")
		if is_instance_valid(ov):
			d = ov._black.modulate.a if ov._black.visible else 0.0
	if w.hud != null and w.hud._fade != null and w.hud._fade.visible:
		d = maxf(d, w.hud._fade.modulate.a)
	return d


func _black() -> bool:
	if w.has_meta("cine_overlay"):
		var ov = w.get_meta("cine_overlay")
		if is_instance_valid(ov) and ov._black.modulate.a > 0.9:
			return true
	return w.hud != null and w.hud._fade != null and w.hud._fade.modulate.a > 0.9


# ------------------------------------------------------------------ camera ---

func _check_cam() -> bool:
	var xf := w.cam.global_transform
	var cut := false
	if _cam_ok:
		var moved := xf.origin.distance_to(_cam_xf.origin)
		var turned := rad_to_deg((-xf.basis.z).angle_to(-_cam_xf.basis.z))
		if moved > 0.6 or turned > 14.0:
			cut = true
			var short := float(w.get_meta("cine_cam_cut_short", 0.0))
			_note("cut", "camera %.1f m, %.0f deg%s" % [moved, turned,
				(", cutting short a camera move with %.1f s to go" % short) if short > 0.0 else ""])
			w.set_meta("cine_cam_cut_short", 0.0)
	_cam_xf = xf
	_cam_ok = true
	return cut


# ------------------------------------------------------------------ people ---

func _people() -> Array:
	var out := []
	if w.player != null:
		out.append(["player", w.player, w.player_doll])
	for n in w.npcs:
		out.append([String(n.def.get("id", "?")), n.body, n.doll])
	var ex: Dictionary = w.get_meta("extras", {}) if w.has_meta("extras") else {}
	for id in ex:
		out.append([String(id), ex[id].get("body"), ex[id].get("doll")])
	return out


func _on_screen(p: Vector3) -> bool:
	if not w.cam.is_position_in_frustum(p):
		return false
	return not _black()   # (hidden by a fade to black)


const GAITS := ["walk", "run", "sneak", "strafe_left", "roll", "flying_kick", "jump", "punch_combo", "death", "lift", "fall"]


## (28 December, Gary: "Make sure the bot really looks for anything that isn't
## right and flags anything that is out of place or glitchy". These were measures
## by the frame, set at 30 a second; the bot plays at 8 and 10, where somebody
## turning round as they walk off is 72 degrees a frame, so there were a thousand
## of them a day and nobody read them. Now they're speeds no person goes at, and
## one is enough to fail a part: tools/playtest_bot.py.)
const POP_SPEED := 7.0      # m/s (a run is 3.6)
const SNAP_SPEED := 7.0     # m/s, a hand or a head against its own body
const TURN_SPEED := 690.0   # degrees a second (Figure3D turns at 573)
const SLIDE_SPEED := 0.25   # m/s
const SLIDE_SECS := 0.5
## Called up out of the air, so they do appear and go: the wheel's pictures at
## Nell's reading, and what's summoned in a duel seen from outside.
const CONJURED := ["wheel_hound", "wheel_fin", "river_hound"]


func _check_people(cut: bool) -> void:
	var dt := get_process_delta_time()
	# (gone to black this frame, or nearly: the next scene's set out behind it.
	# At the bot's 5 and 8 frames a second a fade's over between two of them)
	var dark := _darkness()
	cut = cut or maxf(dark, _dark_was) > 0.3
	_dark_was = dark
	var seen := {}
	for row in _people():
		var id: String = row[0]
		var b = row[1]
		var d = row[2]
		if b == null or not is_instance_valid(b) or not (b as Node3D).is_inside_tree():
			continue
		var body := b as Node3D
		var key := body.get_instance_id()
		seen[key] = true
		var pos := body.global_position
		var vis: bool = body.is_visible_in_tree() and (d == null or not is_instance_valid(d) or (d as Node3D).is_visible_in_tree())
		var on := vis and (_on_screen(pos + Vector3(0, 1.0, 0)) or _on_screen(pos + Vector3(0, 0.2, 0)))
		var p = _prev.get(key)
		_prev[key] = {"pos": pos, "vis": vis, "on": on, "id": id}
		if p == null:
			if on and not cut and frame > 5 and not id in CONJURED:
				_note("vis", "%s appears on screen at %s" % [id, _v(pos)])
			continue
		var was_on: bool = p.on
		var step := Vector2(pos.x - p.pos.x, pos.z - p.pos.z).length()
		var dy := absf(pos.y - p.pos.y)
		# a jump
		if body.has_meta("qa_moved"):
			body.remove_meta("qa_moved")   # (the test put them there, not the game)
		elif (step > maxf(0.7, POP_SPEED * dt) or dy > 0.6) and (on or was_on):
			if cut:
				pass   # put on their mark as the shot changed: fine
			elif frame - _last_cut <= 3:
				_note("pop", "%s jumps %.1f m %d frame(s) after a cut (%s -> %s)" % [id, maxf(step, dy), frame - _last_cut, _v(p.pos), _v(pos)], key)
			else:
				_note("pop", "%s jumps %.1f m on screen (%s -> %s)" % [id, maxf(step, dy), _v(p.pos), _v(pos)], key)
		# appearing / vanishing
		if vis != bool(p.vis) and (on or was_on) and not cut and not id in CONJURED:
			_note("vis", "%s %s on screen" % [id, "appears" if vis else "vanishes"])
		var fig3 := d as Figure3D if d is Figure3D else null
		if fig3 != null:
			_keep_past(key, pos, fig3)
		# a pose that snaps (a clip changed with no blend, a hand grabbing at
		# something at once): a hand or the head jumps against the body
		if fig3 != null and fig3._skel != null:
			# (where they were drawn, not where the clip had them: a hand held
			# to something, a head lifted onto a mattress. 28 December)
			var parts: Dictionary = _as_drawn(fig3, body)
			var yaw: float = fig3._yaw
			var pp = p.get("parts")
			if pp != null and not (pp as Dictionary).is_empty() and on and was_on and not cut and step < 0.7:
				for bn in parts:
					var jump: float = ((parts[bn] as Vector3) - (pp[bn] as Vector3)).length()
					# (and where they are as well as against the body: a clip that
					# carries them along puts its body where they've got to)
					var in_world: float = ((parts[bn] as Vector3) + pos - (pp[bn] as Vector3) - (p.pos as Vector3)).length()
					if minf(jump, in_world) > maxf(0.35, SNAP_SPEED * dt):
						_note("snap", "%s's %s jumps %.2f m (clip %s)" % [id, bn, jump, fig3._clip], key)
						break
				var turn := rad_to_deg(absf(angle_difference(yaw, float(p.get("yaw", yaw)))))
				if turn > maxf(50.0, TURN_SPEED * dt):
					_note("turn", "%s turns %.0f deg in one frame (clip %s)" % [id, turn, fig3._clip], key)
			_prev[key]["parts"] = parts
			_prev[key]["yaw"] = yaw
		# sliding: moving without a walking clip, and both feet with it. (Getting
		# up off a stool his body comes forward over his feet, half a metre, and
		# they don't move: that's standing up, not sliding.)
		var moving := step > maxf(0.012, SLIDE_SPEED * dt) and step <= 0.7
		if fig3 != null and fig3._skel != null:
			var feet := [fig3.bone_pos("LeftFoot"), fig3.bone_pos("RightFoot")]
			var fp = p.get("feet")
			if fp != null and moving:
				var least := INF
				for i in 2:
					least = minf(least, Vector2(feet[i].x - fp[i].x, feet[i].z - fp[i].z).length())
				moving = least > maxf(0.012, SLIDE_SPEED * dt)
			_prev[key]["feet"] = feet
		var gait := false
		if fig3 != null:
			gait = fig3._clip in GAITS or fig3.walking or fig3._lying > 0.01 or fig3._clip.begins_with("dance") or fig3._clip.begins_with("rooted")
		elif d is PaperDoll:
			gait = (d as PaperDoll).walking
		if moving and on and not gait and fig3 != null and fig3.seat < 0.0:
			var slid := float(_slide.get(key, 0.0))
			_slide[key] = slid + dt
			if slid <= 0.0:
				_slide_from[key] = [fig3.bone_pos("LeftFoot"), fig3.bone_pos("RightFoot")]
			var gone := INF
			for i in 2:
				var fa: Vector3 = _slide_from[key][i]
				var fb: Vector3 = fig3.bone_pos(["LeftFoot", "RightFoot"][i])
				gone = minf(gone, Vector2(fa.x - fb.x, fa.z - fb.z).length())
			# (and his feet are somewhere else for it: getting up, they shift about
			# and stay where they were)
			if slid < SLIDE_SECS and slid + dt >= SLIDE_SECS and gone > 0.15:
				_note("slide", "%s moves without walking (clip %s) at %s" % [id, fig3._clip, _v(pos)], key)
		else:
			_slide[key] = 0.0
		# off the ground
		if on and fig3 != null and fig3.seat < 0.0 and fig3._lying < 0.01 and Cine._on_terrain(w, body):
			var g := Cine.ground(w, pos)
			var off := pos.y - g
			if absf(off) > 0.15:
				_float[key] = int(_float.get(key, 0)) + 1
				if _float[key] == 8:
					_note("float", "%s stands %.2f m %s the ground at %s (clip %s)" % [id, absf(off), "above" if off > 0 else "below", _v(pos), fig3._clip])
			else:
				_float[key] = 0
		# a cut-out showing its back picture (once a shot)
		if on and d is PaperDoll and not (d is Figure3D) and (d as PaperDoll).facing_back:
			if int(p.get("back_shot", -1)) != _last_cut:
				_note("back", "%s's cut-out shows its back" % id)
			_prev[key]["back_shot"] = _last_cut
		elif p.has("back_shot"):
			_prev[key]["back_shot"] = p.back_shot
	for key in _prev.keys():
		if not seen.has(key):
			var p = _prev[key]
			if p.on and not cut and not p.id in CONJURED:
				_note("vis", "%s removed while on screen" % p.id)
			_prev.erase(key)


## The hero as the player has him to walk about: how much of the picture he is
## high, and whether anything's in front of him. (Gary, 27 December: "when player
## goes down stairs it took ages then he walks out from between the counter and
## he's tiny": nothing here had ever looked.)
const TINY := 0.085          # of the picture's height
const TINY_SECS := 0.8
const HIDDEN_SECS := 1.5
var _tiny := 0.0
var _lost := 0.0
var _hidden_for := 0.0
var hero_least := INF

func _check_hero() -> void:
	if w.player == null or w.busy or w.cine or _black() or get_tree().paused or not w.player_doll is Figure3D:
		_tiny = 0.0
		_lost = 0.0
		_hidden_for = 0.0
		return
	var dt := get_process_delta_time()
	var fig := w.player_doll as Figure3D
	var foot := fig.global_position
	var head := fig.bone_pos("Head") + Vector3(0, 0.15, 0)
	# out of the picture altogether, or only his head in it
	var lost := _lost
	_lost = _lost + dt if not w.cam.is_position_in_frustum(foot.lerp(head, 0.6)) else 0.0
	if lost < TINY_SECS and _lost >= TINY_SECS:
		_note("hidden", "the hero's out of the picture at %s, the camera at %s" % [_v(foot), _v(w.cam.global_position)], w.player.get_instance_id())
	if w.cam.is_position_behind(foot) or w.cam.is_position_behind(head):
		return
	var high := absf(w.cam.unproject_position(foot).y - w.cam.unproject_position(head).y) / maxf(1.0, w.cam.get_viewport().get_visible_rect().size.y)
	hero_least = minf(hero_least, high)
	var was := _tiny
	_tiny = _tiny + dt if high < TINY else 0.0
	if was < TINY_SECS and _tiny >= TINY_SECS:
		_note("tiny", "the hero's only %.0f%% of the picture high, %.1f m from the camera, at %s" % [high * 100.0, w.cam.global_position.distance_to(foot), _v(foot)])
	# (what the game itself bumps into: walls, counters, carts)
	var ss := w.get_world_3d().direct_space_state
	var shut := 0
	var by := ""
	for at: Vector3 in [head - Vector3(0, 0.1, 0), foot.lerp(head, 0.65), foot.lerp(head, 0.4)]:
		var q := PhysicsRayQueryParameters3D.create(w.cam.global_position, at)
		if w.player is CollisionObject3D:
			q.exclude = [(w.player as CollisionObject3D).get_rid()]
		var hit := ss.intersect_ray(q)
		if not hit.is_empty() and (hit.position as Vector3).distance_to(at) > 0.35 and not hit.collider is CharacterBody3D:
			shut += 1
			by = String((hit.collider as Node).name)
	var hid := _hidden_for
	_hidden_for = _hidden_for + dt if shut == 3 else 0.0
	if hid < HIDDEN_SECS and _hidden_for >= HIDDEN_SECS:
		# (what they bump into is taller than what's drawn, a barrel's by two
		# metres: so by what's drawn, before it's said)
		by = _drawn_between(w.cam.global_position, foot.lerp(head, 0.65))
		# (28 December: and either shoulder. Straight behind the Great Lantern's pole
		# there's half of him showing each side of it)
		var out := w.cam.global_basis.x * 0.2
		if by == "" or [head - Vector3(0, 0.1, 0), foot.lerp(head, 0.75) + out, foot.lerp(head, 0.75) - out].any(func(at: Vector3) -> bool: return _drawn_between(w.cam.global_position, at) == ""):
			_hidden_for = 0.0
			return
		_note("hidden", "the hero can't be seen for %s, at %s, the camera at %s" % [by, _v(foot), _v(w.cam.global_position)], w.player.get_instance_id())


var _solid := {}   # a mesh -> its triangles

## What's drawn, and solid, between the camera and `at` ("" for nothing).
func _drawn_between(from: Vector3, at: Vector3) -> String:
	for n in w.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree() or mi.skin != null or float(mi.get_meta("past_left", 1.0)) < 0.6:   # (a house gone thin for him: World._see_past)
			continue
		var mat := mi.get_active_material(0)
		if mat is BaseMaterial3D and (mat as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			continue
		var inv := mi.global_transform.affine_inverse()
		var a := inv * from
		var b := inv * at
		if not mi.get_aabb().grow(0.01).intersects_segment(a, b):
			continue
		if not _solid.has(mi.mesh):
			_solid[mi.mesh] = mi.mesh.generate_triangle_mesh()
		var tm: TriangleMesh = _solid[mi.mesh]
		if tm == null:
			continue
		var hit := tm.intersect_segment(a, b)
		if not hit.is_empty() and (mi.global_transform * (hit.position as Vector3)).distance_to(at) > 0.35:
			return String(mi.name) if not String(mi.name).begins_with("@") else String(mi.get_parent().name)
	return ""


## Someone's head and hands off their body's place, as last drawn (kept as the
## skeleton's put up: any other time it's the clip's pose, before the holds).
var _drawn_parts := {}


func _as_drawn(f: Figure3D, body: Node3D) -> Dictionary:
	var id := f.get_instance_id()
	if not f.has_meta("qa_parts"):
		f.set_meta("qa_parts", true)
		f._skel.skeleton_updated.connect(func() -> void:
			if not is_instance_valid(body) or not body.is_inside_tree():
				return
			var got := {}
			for bn in ["Head", "LeftHand", "RightHand"]:
				got[bn] = f.bone_pos(bn) - body.global_position
			_drawn_parts[id] = got)
		# (nothing till they've been drawn once: where the clip has them isn't where
		# they are, and Bram's hands on his knees "jumped" 40 cm at the first look)
		_drawn_parts[id] = {}
	return _drawn_parts[id]


func _v(p: Vector3) -> String:
	return "(%.1f, %.1f, %.1f)" % [p.x, p.y, p.z]


# ------------------------------------------------------------------- lines ---

func _check_lines() -> void:
	var sub := false
	var txt := ""
	if w.has_meta("cine_overlay"):
		var ov = w.get_meta("cine_overlay")
		if is_instance_valid(ov) and ov._line.modulate.a > 0.5:
			sub = true
			txt = ov._line.get_parsed_text().strip_edges()
	var box: bool = w.hud != null and w.hud.dialogue.visible and w.hud.dialogue.modulate.a > 0.5
	if box:
		txt = w.hud.dialogue._text.get_parsed_text()
	if txt != "":
		_last_line = txt
	if sub and box:
		_note("lines", "a subtitle and the dialogue box at once")
	# a subtitle that goes (or is replaced) before anyone could read it
	var now_sub := txt if sub else ""
	if now_sub != _sub_text:
		# (17 December, the afternoon review's 14: by the game's own clock, not
		# frames: up for less than its reading time, at least a second, less
		# the fade in. It was 20 frames, 2.5 s at the bot's 8 a second and
		# 0.7 s at 30, whatever the line)
		var up := _game_secs - _sub_secs
		if _sub_text != "" and up < CineOverlay.read_secs(_sub_text) * 0.85:
			_note("short", "the subtitle \"%s\" was up for only %.1f s (%d frames; reading time %.1f s)" % [_sub_text.left(50), up, frame - _sub_from, CineOverlay.read_secs(_sub_text)])
		_sub_text = now_sub
		_sub_secs = _game_secs
		_sub_from = frame


var _sub_text := ""
var _sub_from := 0
var _sub_secs := 0.0
var _game_secs := 0.0   # (the game's clock: the sum of each frame's delta)


# ----------------------------------------------------------------- control ---

func _check_control() -> void:
	var ov_choice := false
	if w.has_meta("cine_overlay"):
		var ov = w.get_meta("cine_overlay")
		ov_choice = is_instance_valid(ov) and (ov._choices.visible or ov._bars_on)
	if w.cine and not w.busy:
		counts["control"] = int(counts.get("control", 0)) + 1
		if int(counts.control) % 60 == 1:
			_note("control", "a film has the camera but the player can walk")
	# stuck: nothing going on, and still no walking
	var talking: bool = w.hud != null and (w.hud.dialogue.visible or w.hud.menu_open())
	# (a sheet of its own over the square: Tamsin's stall)
	if w.busy and not talking and not w.find_children("StallSheet", "", true, false).is_empty():
		talking = true
	if w.busy and not w.cine and not talking and not ov_choice and not get_tree().paused:
		_stuck_frames += 1
		if _stuck_frames == 90:
			_note("stuck", "3 s with no film, no line and no menu, and the player can't move")
	else:
		_stuck_frames = 0


# ------------------------------------------------------------------- music ---

func _check_music() -> void:
	var cur: String = Music.current
	if cur == _music:
		return
	var pos := -1.0
	if cur != "" and Music._players.size() > 0:
		var p: AudioStreamPlayer = Music._players[Music._active]
		if p.playing:
			pos = p.get_playback_position()
	_note("music", "%s -> %s%s" % [_music if _music != "" else "(none)", cur if cur != "" else "(stopped)",
		(" at %.1f s" % pos) if pos >= 0.0 else ""])
	_music = cur


func summary() -> String:
	var parts := []
	for k in counts:
		parts.append("%s %d" % [k, counts[k]])
	return "QA SUMMARY (%d frames): %s" % [frame, ", ".join(parts) if not parts.is_empty() else "nothing"] \
		+ ("\n" + hands.summary() if hands != null and is_instance_valid(hands) else "") \
		+ ("\n" + things.summary() if things != null and is_instance_valid(things) else "") \
		+ ("\n" + body.summary() if body != null and is_instance_valid(body) else "")

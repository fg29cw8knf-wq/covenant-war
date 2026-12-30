extends Node
## Watches people's hands, heads and what they hold, and the camera, for a jump
## of a single frame while they're looked at: the jerk a player sees as somebody
## goes to take a letter out, or as the questions come up.
##
## (29 December, Gary: "Corin glitches when he goes to take the letter out of
## his pocket and then glitches again when options come up for talking". The bot
## had passed both. The glitch watch's `snap` (qa_monitor.gd) reads the day at 8
## frames a second, so an arm crossing in one real frame looks, there, like an
## arm crossing in an eighth of a second. This one is for a run at 60:
##
##   godot --headless --fixed-fps 60 --path . res://tests/p1_v7_test.tscn -- <dir> from=green pose stop=Lantern
##
## and it goes by how a jump looks, not by how fast anybody is: a move of one
## frame many times the one before it and the one after. A quick arm speeds up
## and slows down over several.)
##
## "JERK: who, what, how far, when, the line" for each; `found` counts them.
## p1_v7_test fails on them.

const FAR := 9.0            # looked at from no further than this (m)
const STEP := 0.022         # a one-frame move worth calling a jump (m) ...
const TURN := 7.0           # ... or turn (degrees)
const ALONE := 0.34         # and those either side of it no more than this much of it
const LURCH := 0.021        # a gain in speed of this in one frame (m a frame at 60: 1.25 m/s)
const LURCH_SAT := 0.036    # ... sat down (a hand comes up off the thigh and back over it quicker: Figure3D.Soften), or jumping
const SHAKE := 0.006        # there and back and there again, a frame each, by more than this (m)
const CAM_CUT := 0.35       # the camera further than this in a frame has cut (m)
const CAM_STEP := 0.05      # less than a cut and more than this, alone: it's hopped

const KNOWN := [
	["player's ", "[center]Every soul in my book"],   # (he wakes with a jolt, and sits bolt up)
	["player's left hand", "[i](The menu stops"], ["player's right hand", "[i](The menu stops"], ["player's what's in the", "[i](The menu stops"],   # (the crate and the lanterns, again: the last thing said when there's the menu's tip)
	["player's left elbow", "[i](The menu stops"], ["player's right elbow", "[i](The menu stops"],
	["player's left hand", ""], ["player's right hand", ""], ["player's what's in the", ""],   # (before anybody's spoken: the crate and the lanterns)
	["player's right hand", "Top hook's yours"], ["player's what's in the", "Top hook's yours"],
	["player's left elbow", ""], ["player's right elbow", ""],   # (the same crate: an arm coming out straight)
	["corin's left elbow", "[b]I only lost because"], ["corin's right elbow", "[b]I only lost because"],
	["corin's right hand", "All right, all right!"], ["corin's left hand", "[b]I only lost because"],   # (his arms thrown up)
	["player's right hand", "I always said: when you're ready"], ["bram's right hand", "I always said: when you're ready"],   # (the deck's box between them)
]
var known := 0
var trail: Array = []       # the last three frames' moves, for whoever reads the log

var w: World
var found: Array = []
var frames := 0
var _hist := {}             # key -> [position, rotation] for the last frames
var _cut_at := -100
var _easy := {}            # who's sat, or in the air (LURCH_SAT)
var _cam := []
var line := func() -> String: return ""
## "trace=corin:LeftHand:75.1-75.4": where that bone is after each thing that's
## worked on it, a line a frame (mm from where it was the frame before), to see
## which of them jumps.
var trace: PackedStringArray = []
var _tr_was := {}
var _tr_said := ""


static func watch(world: World) -> Node:
	var n = load("res://tests/pose_watch.gd").new()
	n.w = world
	n.name = "PoseWatch"
	world.add_child(n)
	return n


## The same for a scene that isn't the world (the Night of the White Sky): anyone
## under `root`, by their node's name.
static func watch_under(root: Node) -> Node:
	var n = load("res://tests/pose_watch.gd").new()
	n.under = root
	n.name = "PoseWatch"
	root.add_child(n)
	return n


var under: Node = null
## What somebody carries, watched against their body as a hand is: [its name, the
## thing, whose] (30 December: the child in Bram's coat went up out of his arm by
## 20 cm and dropped back in a frame, twice, and only his elbow was noticed).
var carried: Callable = Callable()
var _found_at := -1000
var _cam_under: Camera3D = null
var _folk := {}


func _people() -> Dictionary:
	if w != null:
		var ids := {"player": w.player_doll}
		for n in w.npcs:
			ids[String(n.def.id)] = n.doll
		return ids
	if frames - _found_at > 30:
		_found_at = frames
		_folk.clear()
		for n in under.find_children("*", "Node3D", true, false):
			if n is Figure3D:
				_folk["%s" % (n as Figure3D)._model_name] = n
	for k in _folk.keys():
		if not is_instance_valid(_folk[k]):
			_folk.erase(k)
	return _folk


func _camera_now() -> Camera3D:
	if w != null:
		return w.cam
	var c := get_viewport().get_camera_3d()
	if c == null and frames % 30 == 0 or not is_instance_valid(_cam_under):
		for n in under.find_children("*", "Camera3D", true, false):
			if (n as Camera3D).current:
				_cam_under = n
	return c if c != null else _cam_under


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().process_frame.connect(_sample)


func _sample() -> void:
	if (under == null and not is_instance_valid(w)) or _camera_now() == null or get_tree().paused:
		return
	frames += 1
	if trace.size() == 3:
		_trace()
	# (nothing's seen of them behind a page held up to the screen, or a black)
	if _covered():
		_hist.clear()
		_cam.clear()
		return
	var cam := _camera_now().global_transform
	_cam.append(cam)
	if _cam.size() > 4:
		_cam.pop_front()
	if _cam.size() >= 2 and (_cam[-1] as Transform3D).origin.distance_to((_cam[-2] as Transform3D).origin) > CAM_CUT:
		_cut_at = frames
	_camera()
	var ids := _people()
	if carried.is_valid():
		var held: Array = carried.call()
		if held.size() == 3 and is_instance_valid(held[1]) and is_instance_valid(held[2]) and (held[1] as Node3D).is_visible_in_tree():
			_one(held[0], "place in his arm", (held[2] as Figure3D)._pivot.global_transform.orthonormalized().affine_inverse() * (held[1] as Node3D).global_transform, Vector3.ZERO)
	for id: String in ids:
		var f = ids[id]
		if not (f is Figure3D) or not (f as Figure3D).is_visible_in_tree() or (f as Figure3D)._skel == null:
			_hist.erase(id)
			continue
		var fig := f as Figure3D
		_easy[id] = fig.seat >= 0.0 or fig._clip == "jump"
		var at := fig.global_position
		if at.distance_to(cam.origin) > FAR or not _camera_now().is_position_in_frustum(at + Vector3(0, 1.2, 0)):
			for k in _hist.keys():
				if String(k).begins_with(id + ":"):
					_hist.erase(k)
			continue
		# (as drawn: outside the skeleton's own update a bone reads as its clip
		# has it, without the reaches or anything else laid over it)
		if not fig._skel.has_meta("pose_watch"):
			fig._skel.set_meta("pose_watch", {})
			fig._skel.skeleton_updated.connect(_drawn.bind(fig._skel, fig))
			continue
		var drawn: Dictionary = fig._skel.get_meta("pose_watch")
		for part in drawn:
			_one(id, part, drawn[part], Vector3.ZERO)
		for hand in ["left", "right"]:
			var held = fig.pinching(hand)
			if held is Node3D and is_instance_valid(held) and (held as Node3D).is_visible_in_tree():
				_one(id, "what's in the %s hand" % hand, (held as Node3D).global_transform, at)


func _trace() -> void:
	if _tr_said != "":
		print("  trace %.2f s %s" % [frames / 60.0, _tr_said])
	_tr_said = ""
	var fig = _people().get(trace[0])
	if not (fig is Figure3D) or (fig as Figure3D)._skel == null:
		return
	# (30 December: and what the arm's reaching for, in the body's frame: the
	# mark, the hint for the elbow, where it's put, and how much of the reach is on)
	var sd := "left" if trace[1].begins_with("Left") else "right"
	var rk = (fig as Figure3D)._ik.get(sd)
	var sp := trace[2].split("-")
	if rk is TwoBoneIK3D and is_instance_valid(rk) and frames / 60.0 >= float(sp[0]) and frames / 60.0 <= float(sp[1]):
		var pv := (fig as Figure3D)._pivot
		var tn := (rk as Node).get_node_or_null((rk as TwoBoneIK3D).get_target_node(0)) as Node3D
		var hn := pv.get_node_or_null(sd.capitalize() + "Elbow") as Node3D
		var ln := pv.get_node_or_null(sd.capitalize() + "ElbowLies") as Node3D
		print("  arm %.2f s reach %.2f on %s at %s; hint %s, put %s; way %s, round %.2f" % [frames / 60.0, (rk as TwoBoneIK3D).influence,
			tn.name if tn != null else "nothing", (pv.global_transform.affine_inverse() * tn.global_position).snapped(Vector3.ONE * 0.001) if tn != null else Vector3.ZERO,
			hn.position.snapped(Vector3.ONE * 0.001) if hn != null else Vector3.ZERO, ln.position.snapped(Vector3.ONE * 0.001) if ln != null else Vector3.ZERO,
			(rk.get_meta("elbow_n", Vector3.ZERO) as Vector3).snapped(Vector3.ONE * 0.01), float(rk.get_meta("elbow_v", 0.0))])
	var sk := (fig as Figure3D)._skel
	for m in sk.get_children():
		if m is SkeletonModifier3D and not m.has_meta("traced"):
			m.set_meta("traced", true)
			m.modification_processed.connect(func() -> void:
				var span := trace[2].split("-")
				if frames / 60.0 < float(span[0]) or frames / 60.0 > float(span[1]):
					return
				var t := sk.global_transform * sk.get_bone_global_pose(sk.find_bone(trace[1]))
				var was: Vector3 = _tr_was.get(m.name, t.origin)
				_tr_was[m.name] = t.origin
				var q := t.basis.orthonormalized().get_rotation_quaternion()
				var q0: Quaternion = _tr_was.get(m.name + "q", q)
				_tr_was[m.name + "q"] = q
				_tr_said += "%s %s %.0f, %.0f deg; " % [m.name, ((t.origin - was) * 1000.0).snapped(Vector3.ONE), was.distance_to(t.origin) * 1000.0, rad_to_deg(q.angle_to(q0))])


const PARTS := [["left hand", "LeftHand"], ["right hand", "RightHand"], ["head", "Head"], ["chest", "Spine2"],
	["left elbow", "LeftForeArm"], ["right elbow", "RightForeArm"]]


func _drawn(sk: Skeleton3D, fig: Figure3D) -> void:
	var d: Dictionary = sk.get_meta("pose_watch")
	for part in PARTS:
		var b := sk.find_bone(part[1])
		if b >= 0:
			# (how they move themselves, not where they walk to or which way they
			# turn: a crate at arm's length goes round at 4 m/s)
			var t := fig._pivot.global_transform.orthonormalized().affine_inverse() * sk.global_transform * sk.get_bone_global_pose(b)
			d[part[0]] = t


## `t` now; judged on the frame before, once the one after it is known.
var judged := {}   # how many frames each person was watched for (nobody watched is no pass)
func _one(id: String, what: String, t: Transform3D, body: Vector3) -> void:
	if what == "head":
		judged[id] = int(judged.get(id, 0)) + 1
	var key := id + ":" + what
	var h: Array = _hist.get(key, [])
	h.append([t.origin - body, t.basis.orthonormalized().get_rotation_quaternion(), frames])
	if h.size() > 4:
		h.pop_front()
	_hist[key] = h
	if h.size() < 4 or int(h[3][2]) - int(h[0][2]) != 3:
		return
	var d: Array = []
	var a: Array = []
	for i in 3:
		d.append((h[i + 1][0] as Vector3).distance_to(h[i][0]))
		a.append(rad_to_deg((h[i + 1][1] as Quaternion).angle_to(h[i][1])))
	var how := ""
	# (29 December: a jump is one frame on its own, so an arm going to and fro
	# every frame, 3 cm each way as it let go of a letter, passed for ten frames)
	var v: Array = []
	for i in 3:
		v.append((h[i + 1][0] as Vector3) - (h[i][0] as Vector3))
	if minf(d[0], minf(d[1], d[2])) > SHAKE * 0.6 and d[1] > SHAKE and (v[0] as Vector3).dot(v[1]) < 0.0 and (v[1] as Vector3).dot(v[2]) < 0.0:
		how = "shaking, %.0f mm to and fro" % (d[1] * 1000.0)
	var lurch := LURCH_SAT if _easy.get(id, false) else LURCH
	if how != "":
		pass
	elif d[1] > STEP and d[0] < d[1] * ALONE and d[2] < d[1] * ALONE:
		how = "%.0f mm" % (d[1] * 1000.0)
	elif (d[1] - d[0]) > lurch and (d[2] - d[1]) < (d[1] - d[0]):
		how = "from still to %.1f m/s" % (d[1] * 60.0) if d[0] < 0.004 else "from %.1f to %.1f m/s" % [d[0] * 60.0, d[1] * 60.0]
	elif (d[0] - d[1]) > lurch and d[1] < 0.004:
		how = "from %.1f m/s to a dead stop" % (d[0] * 60.0)
	elif a[1] > TURN and a[0] < a[1] * ALONE and a[2] < a[1] * ALONE:
		how = "%.0f degrees" % a[1]
	# (what's done behind a cut isn't seen)
	if how == "" or absi(frames - 1 - _cut_at) <= 1:
		return
	trail = d.map(func(m: float) -> float: return snappedf(m * 1000.0, 0.1))
	_say("%s's %s: %s in one frame" % [id, what, how])


func _covered() -> bool:
	if w == null:
		return false
	for c in w.hud._root.get_children():
		if c is LetterView:
			return true
	for l in w.get_children():
		if l is CanvasLayer:
			for c in l.get_children():
				if c is DeckReveal:
					return true
	return w.hud._fade.modulate.a > 0.9 or (w.has_meta("cine_overlay") and is_instance_valid(w.get_meta("cine_overlay")) and Cine.overlay(w)._black.modulate.a > 0.9)


func _camera() -> void:
	if _cam.size() < 4:
		return
	var d: Array = []
	for i in 3:
		d.append((_cam[i + 1] as Transform3D).origin.distance_to((_cam[i] as Transform3D).origin))
	# (turned a good way as well, it's a cut, and a fair one)
	var turned := rad_to_deg((_cam[1] as Transform3D).basis.z.angle_to((_cam[2] as Transform3D).basis.z))
	if d[1] > CAM_STEP and d[1] <= CAM_CUT and d[0] < d[1] * 0.2 and d[2] < d[1] * 0.2 and turned < 18.0:
		_say("the camera hopped %.0f mm" % (d[1] * 1000.0))


func _say(what: String) -> void:
	var l: String = line.call()
	var says := "JERK: %s, at %.2f s (%s)" % [what, frames / float(maxi(1, Engine.get_frames_per_second() if false else 60)), l.left(70)]
	# (the work of the hands: a crate put down stops dead, a lantern's hung. Looked
	# at on the 29th and let be; anything that isn't one of these is a fault)
	for k: Array in KNOWN:
		if what.contains(k[0]) and (l == "" if k[1] == "" else l.begins_with(k[1])):
			known += 1
			print("  known ", says)
			return
	found.append(says)
	print(says)
	# (what they were doing: the clip, how far in, and what's still settling)
	var who := what.get_slice("'s ", 0)
	var fig = _people().get(who)
	if fig is Figure3D and (fig as Figure3D).anim != null:
		var st = (fig as Figure3D)._skel.get_node_or_null("Settle")
		var side := "left" if what.contains("left hand") else "right"
		var e: Dictionary = (fig as Figure3D)._pinches.get(side, {})
		var ik = (fig as Figure3D)._ik.get(side)
		print("    (%s hand: %s; reach %.2f; last moves %s mm)" % [side,
			"free" if e.is_empty() else "pinch %.2f%s%s" % [e.k, " going" if e.has("going") else "", " letting" if e.has("letting") else ""],
			(ik as SkeletonModifier3D).influence if ik is SkeletonModifier3D and (ik as SkeletonModifier3D).active else 0.0, trail])
		print("    (in %s at %.2f s; %d settling; talking %s)" % [(fig as Figure3D).anim.current_animation, (fig as Figure3D).anim.current_animation_position if (fig as Figure3D).anim.is_playing() else -1.0,
			st.layers.size() if st != null else 0, (fig as Figure3D).talking])

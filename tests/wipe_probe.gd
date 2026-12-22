extends Node3D
## Bram wiping the taproom's counter (AshfordP1.wipe), with no village round
## it (22 December, Gary: "Bram's arm changes as he's wiping counter in the
## inn"). The taproom built alone, Bram behind its bar where the morning has
## him, the player across it; he wipes, and every frame his right arm is
## read as it's drawn (inside the skeleton's own pass): how bent his elbow
## is, how far each of the upper arm, the forearm and the hand is rolled
## about its own length from how it rests, where his elbow is, and how far
## each of those jumps from one frame to the next. Part way through he turns
## to the player as the talk has him do ("rag_stops"), and talks.
##
##   godot --headless --path . res://tests/wipe_probe.tscn -- [old]
## and drawn, stills of his arm from the room and from close by:
##   VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a -s "-screen 0 1280x720x24" godot \
##       --rendering-driver vulkan --resolution 960x540 --fixed-fps 30 --path . res://tests/wipe_probe.tscn -- <dir> [old]
## `old`: as it was (AshfordP1.wipe_fixed false). Ends "WIPE PROBE: ok" or the problems.

## The most any of the arm's bones may roll about its own length through a
## stroke, and jump in one frame (degrees), and the most the elbow may move
## in a frame (m, at 30 frames a second).
const ROLL_SWING_MOST := 40.0
const ROLL_JUMP_MOST := 8.0
const ELBOW_JUMP_MOST := 0.03

var out := ""
var fig: Figure3D
var rec: Recorder
var cam: Camera3D
var problems: Array = []


class Recorder:
	extends SkeletonModifier3D
	var fig: Figure3D
	var rows: Array = []
	var on := false
	var tag := ""

	func _twist(sk: Skeleton3D, bone: int, child: int) -> float:
		# how far the bone is rolled about its own length from its rest (degrees)
		var rest := sk.get_bone_rest(bone).basis.get_rotation_quaternion()
		var pose := sk.get_bone_pose_rotation(bone)
		# (as drawn: the modifiers' pose, local to its parent)
		var par := sk.get_bone_parent(bone)
		var gl := sk.get_bone_global_pose(bone).basis.get_rotation_quaternion()
		if par >= 0:
			pose = sk.get_bone_global_pose(par).basis.get_rotation_quaternion().inverse() * gl
		var d := rest.inverse() * pose
		var axis := sk.get_bone_rest(child).origin.normalized()
		var proj := Vector3(d.x, d.y, d.z).dot(axis)
		return rad_to_deg(2.0 * atan2(proj, d.w))

	func _process_modification_with_delta(_delta: float) -> void:
		if not on or not is_instance_valid(fig):
			return
		var sk := get_skeleton()
		var ua := sk.find_bone("RightArm")
		var fa := sk.find_bone("RightForeArm")
		var hd := sk.find_bone("RightHand")
		var mid := sk.find_bone("RightHandMiddle1")
		if ua < 0 or fa < 0 or hd < 0:
			return
		var xf := sk.global_transform
		var s := xf * sk.get_bone_global_pose(ua).origin
		var e := xf * sk.get_bone_global_pose(fa).origin
		var h := xf * sk.get_bone_global_pose(hd).origin
		var bend := rad_to_deg((e - s).normalized().angle_to((h - e).normalized()))
		rows.append({"tag": tag, "bend": bend, "elbow": fig.to_own(e), "hand": h,
			"roll_upper": _twist(sk, ua, fa), "roll_fore": _twist(sk, fa, hd), "roll_hand": _twist(sk, hd, mid) if mid >= 0 else 0.0})


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var drawn := DisplayServer.get_name() != "headless"
	for x in a:
		if String(x) != "old":
			out = String(x)
	if drawn and out == "":
		out = "/tmp/wipe"
	if out != "":
		DirAccess.make_dir_recursive_absolute(out)
	AshfordP1.wipe_fixed = not a.has("old")
	Game.new_game("Sprout", "")
	var v := AshfordVillage.new()
	v.spread = true
	add_child(v)
	v.make_materials()
	var e: Dictionary = InnRooms.eve(v)
	var root: Node3D = e.root
	var env := WorldEnvironment.new()
	var en := Environment.new()
	en.background_mode = Environment.BG_COLOR
	en.background_color = Color(0.05, 0.05, 0.07)
	en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	en.ambient_light_color = Color(0.75, 0.6, 0.45)
	en.ambient_light_energy = 0.45
	en.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = en
	add_child(env)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.78, 0.5)
	lamp.light_energy = 2.4
	lamp.omni_range = 7.0
	root.add_child(lamp)
	lamp.position = Vector3(-2.2, 2.3, 0.8)
	var me_at := root.to_global(Vector3(InnRooms.BAR_X + 0.85, 0, 0.35))
	fig = Figure3D.make("bram") as Figure3D
	root.add_child(fig)
	fig.global_position = e.bar_behind
	fig.snap_face(me_at - fig.global_position)
	var me := Figure3D.make("player")
	root.add_child(me)
	me.global_position = me_at
	if me is Figure3D:
		(me as Figure3D).snap_face(fig.global_position - me_at)
	cam = Camera3D.new()
	cam.fov = 42.0
	add_child(cam)
	cam.current = true
	await _frames(12)
	rec = Recorder.new()
	rec.fig = fig
	fig._skel.add_child(rec)
	var wiping := [true]
	AshfordP1.wipe(self, fig, e, root, wiping)
	await _frames(40)   # (his hand down onto the rag)
	# (after the reach, the hand's turn and the counter's solid: what's drawn)
	fig._skel.move_child(rec, -1)
	rec.on = true
	# three strokes facing as he's stood; then turned to the player where he
	# stands, and to a player who's walked round to the hearth; then talking
	rec.tag = "wiping"
	await _span(root, 3.3, "a_wipe")
	rec.tag = "turned to the player"
	fig.look_toward(me_at, null)
	await _span(root, 3.3, "b_turned")
	rec.tag = "turned to the hearth"
	fig.look_toward(root.to_global(Vector3(1.5, 0, 2.6)), null)
	await _span(root, 3.3, "c_hearth")
	rec.tag = "talking"
	fig.talking = true
	await _span(root, 3.3, "d_talking")
	fig.talking = false
	rec.tag = "the rag still"
	AshfordP1.rag_still = true
	await _span(root, 1.5, "e_still")
	AshfordP1.rag_still = false
	rec.on = false
	wiping[0] = false
	_report()
	get_tree().quit(0 if problems.is_empty() else 1)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


var _shots := 0
func _span(root: Node3D, secs: float, name: String) -> void:
	var t := 0.0
	var next := 0.0
	while t < secs:
		await get_tree().process_frame
		t += get_process_delta_time()
		if out != "" and DisplayServer.get_name() != "headless" and t >= next:
			next += secs / 4.0
			var hand := fig.bone_pos("RightHand")
			var elbow := fig.bone_pos("RightForeArm")
			# from the room, across the counter; and close on his arm from his right
			for view in [["room", root.to_global(Vector3(-1.9, 1.55, 1.3)), (hand + elbow) * 0.5 + Vector3(0, 0.1, 0), 36.0],
					["close", (hand + elbow) * 0.5 + (fig.facing().cross(Vector3.UP) * 0.5 + fig.facing() * 0.75 + Vector3(0, 0.35, 0)), (hand + elbow) * 0.5, 40.0]]:
				cam.global_position = view[1]
				cam.look_at(view[2], Vector3.UP)
				cam.fov = view[3]
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/%s_%02d_%s.png" % [out, name, _shots, view[0]])
			_shots += 1


func _report() -> void:
	var tags: Array = []
	for r in rec.rows:
		if not tags.has(r.tag):
			tags.append(r.tag)
	for tag in tags:
		var rows := rec.rows.filter(func(r): return r.tag == tag)
		if rows.size() < 3:
			continue
		var line := "WIPE PROBE: %s (%d frames):" % [tag, rows.size()]
		for key in ["bend", "roll_upper", "roll_fore", "roll_hand"]:
			var lo := INF
			var hi := -INF
			var jump := 0.0
			for i in rows.size():
				var val: float = rows[i][key]
				lo = minf(lo, val)
				hi = maxf(hi, val)
				if i > 0:
					jump = maxf(jump, absf(wrapf(val - float(rows[i - 1][key]), -180.0, 180.0)))
			line += " %s %.0f..%.0f (jump %.1f)" % [key, lo, hi, jump]
			if key != "bend":
				if hi - lo > ROLL_SWING_MOST and tag in ["wiping", "talking"]:
					problems.append("%s: his %s rolls %.0f degrees through the stroke (%.0f to %.0f)" % [tag, key, hi - lo, lo, hi])
				if jump > ROLL_JUMP_MOST:
					problems.append("%s: his %s jumps %.1f degrees in a frame" % [tag, key, jump])
		var ej := 0.0
		var hmin := Vector3(INF, INF, INF)
		var hmax := -hmin
		for i in rows.size():
			if i > 0:
				ej = maxf(ej, (rows[i].elbow as Vector3).distance_to(rows[i - 1].elbow))
			hmin = hmin.min(rows[i].hand)
			hmax = hmax.max(rows[i].hand)
		line += "; elbow's biggest move in a frame %.3f m; his hand ranges %.2f by %.2f m on the counter" % [ej, hmax.x - hmin.x, hmax.z - hmin.z]
		if ej > ELBOW_JUMP_MOST and tag != "turned to the player" and tag != "turned to the hearth":
			problems.append("%s: his elbow moves %.3f m in a frame" % [tag, ej])
		print(line)
	# (turning to someone, the rag stays where it is on the counter)
	var first: Array = rec.rows.filter(func(r): return r.tag == "wiping")
	var turned: Array = rec.rows.filter(func(r): return r.tag == "turned to the hearth")
	if not first.is_empty() and not turned.is_empty():
		var c0 := Vector3.ZERO
		for r in first:
			c0 += r.hand
		c0 /= first.size()
		var c1 := Vector3.ZERO
		for r in turned.slice(turned.size() / 2):
			c1 += r.hand
		c1 /= maxi(1, turned.size() - turned.size() / 2)
		var moved := Vector2(c1.x - c0.x, c1.z - c0.z).length()
		print("WIPE PROBE: turned to the hearth, the middle of his stroke moved %.2f m along the counter" % moved)
		if moved > 0.08:
			problems.append("turning to look at someone slid his wiping %.2f m along the counter" % moved)
	if problems.is_empty():
		print("WIPE PROBE: ok")
	else:
		for p in problems:
			print("WIPE PROBE: FAIL: ", p)

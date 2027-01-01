extends Node
## (1 January 2027, Gary: "Corins arm distorts when he takes letter out of his
## pocket".) Corin alone on a plain stage, his letter in his vest's pocket, and
## his hand sent to it as the scene sends it (AshfordP1._sheet_hand to the
## pocket, then to where he holds it). At each moment: his arm as a doctor would
## measure it (tests/arm_limits.gd), how near his elbow, forearm and wrist come to
## the middle of his chest (inside it is under about 0.13 m), and a still from his
## front and from each side.
##   xvfb-run -a -s "-screen 0 1280x960x24" godot --rendering-driver vulkan --rendering-method forward_plus \
##       --resolution 960x960 --fixed-fps 30 res://tests/pocket_reach_peek.tscn -- <dir> [old] [views=front,left,right]
## `old`: as it was before today (the elbow of the hold, used for the pocket too).
## Headless: the numbers alone.
const DrawHold = preload("res://tests/draw_hold.gd")
const ArmLimits = preload("res://tests/arm_limits.gd")
const TOUCH = preload("res://tests/touch_check.gd")
## His forearm in his own chest, by the skin (m), and his arm past where an arm
## goes (degrees): more is a fault. (As it was: 9 cm and 13 degrees.)
const DEEP := 0.03
const OVER := 12.0
## ... and his elbow losing more speed than this in one frame as it's put away
## (m/s: tests/pose_watch.gd's LURCH, 21 mm a frame at sixty, is what the bot goes by).
const STOP := 1.25
## The hold he read it in until 1 January, which the pocket had too (`old`).
const OLD_HOLD := [Vector2(0.0350, -0.0311), 0.750, 0.832, Vector3(0.113, -0.234, -0.252)]

var out := "/tmp/pocket"
var cam: Camera3D
var fig: Figure3D
var _due := ""
var _worst := {}
var faults: Array = []
var _side := "left"
var _track := false
var _path: Array = []
var _stage := ""
var _last := {}


func _ready() -> void:
	var a := Array(OS.get_cmdline_user_args())
	if a.size() > 0:
		out = String(a[0])
	DirAccess.make_dir_recursive_absolute(out)
	var views := ["front", "left"]
	var steps: Array = []
	for x in a.slice(1):
		var s := String(x)
		if s.begins_with("views="):
			views = Array(s.substr(6).split(","))
		elif s.begins_with("steps="):
			steps = Array(s.substr(6).split(","))
	var drawn := DisplayServer.get_name() != "headless"
	if drawn:
		DrawHold.start_keys()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.16, 0.15, 0.17)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.68, 0.8)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-32, 152, 0)
	key.light_color = Color(1.0, 0.9, 0.78)
	key.light_energy = 1.25
	add_child(key)
	cam = Camera3D.new()
	cam.fov = 26.0
	cam.near = 0.05
	cam.far = 30.0
	add_child(cam)
	cam.make_current()
	fig = Figure3D.new().setup("corin") as Figure3D
	add_child(fig)
	await _wait(0.5)
	fig.snap_face(Vector3(0, 0, 1))
	await _wait(0.5)
	# his letter, in his pocket as AshfordP1.pose puts it
	var l := Node3D.new()
	l.name = "Letter"
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.14, 0.095, 0.006)
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color(0.88, 0.82, 0.68)
	bm.material = paper
	mi.mesh = bm
	l.add_child(mi)
	AshfordP1.attach(fig, AshfordP1.COAT_LETTER_BONE, l, AshfordP1.COAT_LETTER, AshfordP1.COAT_LETTER_ROT)
	l.scale = Vector3.ONE * AshfordP1.COAT_LETTER_SCALE
	fig._skel.skeleton_updated.connect(func() -> void:
		if _track:
			_path.append([fig._skel.global_transform * fig._skel.get_bone_global_pose(fig._skel.find_bone("LeftForeArm")).origin, _stage, get_process_delta_time()])
		if _due != "":
			_measure(_due)
			_due = "")
	TOUCH.watch(fig)
	await _wait(0.3)
	if a.has("search"):
		# every elbow, finger angle and lean about the pocket: the arm's worst joint
		# and how clear of his chest it is, the best twelve printed
		var base: Array = AshfordP1.SHEETS["corin"]["left"]
		var found: Array = []
		for ex in [0.2, 0.28, 0.36]:
			for ey in [-0.4, -0.3, -0.2, -0.1, 0.0]:
				for ez in [0.0, 0.1, 0.2, 0.3]:
					for da in [-0.6, -0.3, 0.0, 0.3, 0.6]:
						for lean in [0.3, 0.83, 1.3]:
							var h := [base[0], float(base[1]) + da, lean, Vector3(ex, ey, ez)]
							AshfordP1._fingers(fig, l, "left", h, 0.12, false, false)
							await _wait(0.4)
							_last = {}
							_due = "search"
							await get_tree().process_frame
							if _last.is_empty():
								continue
							var clear: float = minf(float(_last.elbow), float(_last.mid))
							var score: float = float(_last.over) + maxf(0.0, 0.2 - clear) * 300.0 + maxf(0.0, 0.03 - float(_last.ahead)) * 300.0
							found.append([score, h[1], lean, Vector3(ex, ey, ez), _last.over, _last.which, clear, _last.ahead, _last.text])
		found.sort_custom(func(p, q): return float(p[0]) < float(q[0]))
		for k in mini(12, found.size()):
			print("POCKET SEARCH ", found[k])
		get_tree().quit()
		return
	if a.has("old"):
		AshfordP1._fingers(fig, l, "left", OLD_HOLD, 0.45, false, false)
	else:
		AshfordP1._pocket_hand(fig, l, "corin", "left", 0.45)
	# on his way to it, and there
	for step: Array in [["a_going", 0.2], ["b_going", 0.12], ["c_at_pocket", 0.2]]:
		await _wait(float(step[1]))
		await _see(String(step[0]), views, drawn and (steps.is_empty() or String(step[0]).left(1) in steps))
	# out of it, to where he holds it (for a camera on his right)
	AshfordP1._sheet_hand(fig, l, "corin", -1.0, "left", 0.45)
	AshfordP1._sheet_to(null, fig, l, AshfordP1._sheet_at(fig, "corin", -1.0), 0.5)
	for step: Array in [["d_coming_out", 0.15], ["e_coming_out", 0.15], ["f_held", 0.4]]:
		await _wait(float(step[1]))
		await _see(String(step[0]), views, drawn and (steps.is_empty() or String(step[0]).left(1) in steps))
	# his other hand onto it, as the scene has it: held in both
	AshfordP1._sheet_hand(fig, l, "corin", -1.0, "right", 0.4)
	await _wait(0.6)
	await _see("g_in_both", views, drawn and (steps.is_empty() or "g" in steps))
	if a.has("search_hold"):
		# each hand's elbow as he holds it: the forearm clear of him, no joint past a person's
		for hand: String in ["left", "right"]:
			var base: Array = AshfordP1.SHEETS["corin"][hand]
			var found: Array = []
			for ex in [0.1, 0.2, 0.3, 0.4]:
				for ey in [-0.55, -0.4, -0.25, -0.1]:
					for ez in [-0.25, -0.1, 0.05, 0.2]:
						AshfordP1._fingers(fig, l, hand, [base[0], base[1], base[2], Vector3(ex, ey, ez)], 0.12, false, false)
						await _wait(0.45)
						_last = {}
						_side = hand
						_due = "search"
						await get_tree().process_frame
						await get_tree().process_frame
						var h: Dictionary = TOUCH.read(fig, hand + " fore", fig, ["body", "head"], 2)
						found.append([float(h.deep) * 100.0 + float(_last.get("over", 0.0)) * 0.3, Vector3(ex, ey, ez), snappedf(float(h.deep) * 100.0, 0.1), snappedf(float(_last.get("over", 0.0)), 0.1), _last.get("which", "")])
			found.sort_custom(func(p, q): return float(p[0]) < float(q[0]))
			for k in mini(6, found.size()):
				print("POCKET HOLD SEARCH ", hand, " ", found[k])
			AshfordP1._fingers(fig, l, hand, base, 0.12, false, false)
			await _wait(0.4)
		get_tree().quit()
		return
	# ... and back into his pocket, as AshfordP1._letter_into has it, his elbow's
	# speed written down every frame: it mustn't stop dead (the bot's pose watch,
	# 1 January: "corin's left elbow: from 1.7 m/s to a dead stop in one frame")
	_track = true
	AshfordP1._sheet_off(fig, "right", 0.3)
	var pb := fig._skel.find_bone(AshfordP1.COAT_LETTER_BONE)
	var own := fig._pivot.global_transform.affine_inverse() * fig._skel.global_transform * fig._skel.get_bone_global_pose(pb)
	var to := own * Transform3D(Basis.from_euler(AshfordP1.COAT_LETTER_ROT).scaled_local(Vector3.ONE * AshfordP1.COAT_LETTER_SCALE), AshfordP1.COAT_LETTER)
	var go: float = 0.5 if a.has("old") else AshfordP1.POCKET_BACK
	AshfordP1._pocket_hand(fig, l, "corin", "left", go - 0.05)
	_mark("to the pocket")
	await AshfordP1._sheet_to(null, fig, l, to, go).finished
	_mark("lets go")
	AshfordP1._sheet_off(fig, "left", AshfordP1.POCKET_OFF if a.has("old") == false else 0.7)
	await _wait((AshfordP1.POCKET_OFF if a.has("old") == false else 0.7) + 0.05)
	_mark("in his pocket")
	AshfordP1.attach(fig, AshfordP1.COAT_LETTER_BONE, l, AshfordP1.COAT_LETTER, AshfordP1.COAT_LETTER_ROT)
	l.scale = Vector3.ONE * AshfordP1.COAT_LETTER_SCALE
	await _wait(0.6)
	_track = false
	var worst_stop := 0.0
	var where := ""
	for i in range(2, _path.size()):
		var d0: float = (_path[i - 1][0] as Vector3).distance_to(_path[i - 2][0])
		var d1: float = (_path[i][0] as Vector3).distance_to(_path[i - 1][0])
		var fps := 1.0 / maxf(0.0001, float(_path[i][2]))
		if (d0 - d1) * fps > worst_stop:
			worst_stop = (d0 - d1) * fps
			where = "%s: from %.2f to %.2f m/s in one frame" % [String(_path[i][1]), d0 * fps, d1 * fps]
	if a.has("speeds"):
		var row := ""
		var last := ""
		for i in range(1, _path.size()):
			if String(_path[i][1]) != last:
				last = String(_path[i][1])
				row += "\n  [%s] " % last
			row += "%.2f " % ((_path[i][0] as Vector3).distance_to(_path[i - 1][0]) / maxf(0.0001, float(_path[i][2])))
		print("POCKET REACH speeds (m/s, a frame each):", row)
	print("POCKET REACH away: his left elbow's sharpest slowing, ", where)
	_worst["stop"] = [snappedf(worst_stop, 0.01), where]
	if worst_stop > STOP:
		faults.append("his left elbow stops short putting it away (%s)" % where)
	for k in _worst:
		print("POCKET REACH worst: ", k, " ", _worst[k])
	if float(_worst.get("skin", [0.0])[0]) > DEEP * 100.0:
		faults.append("his forearm is %.1f cm inside his own body (%s)" % [float(_worst.skin[0]), String(_worst.skin[1])])
	if float(_worst.get("joint", [0.0])[0]) > OVER:
		faults.append("his arm is %.0f degrees past where an arm goes (%s, %s)" % [float(_worst.joint[0]), String(_worst.joint[1]), String(_worst.joint[2])])
	for f: String in faults:
		print("  FAULT ", f)
	print("POCKET REACH: ", "ok" if faults.is_empty() else "%d faults" % faults.size())
	RenderingServer.render_loop_enabled = true
	get_tree().quit()


func _mark(stage: String) -> void:
	_stage = stage


func _wait(secs: float) -> void:
	var t := 0.0
	while t < secs:
		await get_tree().process_frame
		t += get_process_delta_time()


func _see(name: String, views: Array, drawn: bool) -> void:
	_due = name
	await get_tree().process_frame
	await get_tree().process_frame
	for hand: String in ["left", "right"]:
		var h: Dictionary = TOUCH.read(fig, hand + " fore", fig, ["body", "head"], 2)
		print("POCKET REACH %s: his %s forearm %.1f cm inside his own body (%d points, %s)" % [name, hand, float(h.deep) * 100.0, int(h.n), String(h["in"])])
		if float(h.deep) * 100.0 > float(_worst.get("skin", [0.0])[0]):
			_worst["skin"] = [snappedf(float(h.deep) * 100.0, 0.1), name + ", his " + hand]
	if not drawn:
		return
	var mid: Vector3 = fig.bone_pos("Spine2")
	var fwd := fig.facing()
	var side := fwd.cross(Vector3.UP).normalized()   # (to his right)
	for v: String in views:
		var from := fwd * 1.0
		match v:
			"left":
				from = fwd * 0.55 - side * 0.85
			"right":
				from = fwd * 0.55 + side * 0.85
			"over":
				from = fwd * 0.45 - side * 0.3 + Vector3(0, 0.9, 0)
		cam.look_at_from_position(mid + from.normalized() * 2.0 + Vector3(0, 0.1, 0), mid + Vector3(0, 0.02, 0), Vector3.UP)
		DrawHold.hold()
		for i in 3:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		DrawHold.release()
		get_viewport().get_texture().get_image().save_png(out.path_join("%s_%s.png" % [name, v]))


func _measure(name: String) -> void:
	var sk: Skeleton3D = fig._skel
	var m: Dictionary = ArmLimits.measure(fig, _side)
	var ov: Array = ArmLimits.over(m)
	var hips := sk.get_bone_global_pose(sk.find_bone("Hips")).origin
	var neck := sk.get_bone_global_pose(sk.find_bone("Neck")).origin
	var ab := neck - hips
	var el := sk.get_bone_global_pose(sk.find_bone("LeftForeArm")).origin
	var wr := sk.get_bone_global_pose(sk.find_bone("LeftHand")).origin
	var sh := sk.get_bone_global_pose(sk.find_bone("LeftArm")).origin
	var near := func(p: Vector3) -> float:
		var k := clampf((p - hips).dot(ab) / ab.length_squared(), 0.0, 1.0)
		return p.distance_to(hips + ab * k)
	# (how far ahead of his spine each is: a forearm across his front is well ahead of it)
	var line := "%s: over %.0f (%s)  %s  elbow %.2f from his middle (%.2f ahead, %.2f to his left)  mid-forearm %.2f (%.2f ahead)  wrist %.2f (%.2f ahead)  upper arm's middle %.2f" % [
		name, float(ov[0]), String(ov[1]), ArmLimits.text(m), near.call(el), el.z - hips.z, el.x, near.call((el + wr) * 0.5), ((el + wr) * 0.5).z - hips.z,
		near.call(wr), wr.z - hips.z, near.call((sh + el) * 0.5)]
	_last = {"over": float(ov[0]), "which": String(ov[1]), "elbow": near.call(el), "mid": near.call((el + wr) * 0.5), "ahead": el.z - hips.z, "text": ArmLimits.text(m)}
	if name == "search":
		return
	print("POCKET REACH ", line)
	for k: Array in [["elbow", near.call(el)], ["mid-forearm", near.call((el + wr) * 0.5)]]:
		if not _worst.has(k[0]) or float(k[1]) < float(_worst[k[0]][0]):
			_worst[k[0]] = [snappedf(float(k[1]), 0.001), name]
	if float(ov[0]) > float(_worst.get("joint", [0.0])[0]):
		_worst["joint"] = [snappedf(float(ov[0]), 0.1), String(ov[1]), name]

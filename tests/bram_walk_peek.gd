extends Node
## Old Bram (the taproom's, bram.glb) walking, at eight moments of a stride,
## from the front, the side and behind, with his hands' numbers (2 December,
## Gary: "The way old Bram walks is really weird with his hands swinging as
## his hands are in a weird position"): how far each hand is turned from
## hanging palm-in at his side, how far it's bent off his forearm's line,
## and how far out from his hip it swings.
##   xvfb-run -a -s "-screen 0 1100x800x24" godot --rendering-driver opengl3 --rendering-method gl_compatibility \
##       --resolution 640x720 --path . res://tests/bram_walk_peek.tscn -- <out_dir> <tag> [model=bram] [pace=1.4] [noease]
## (`noease`: his hands as the walking clip has them, Figure3D.hand_ease off: the before.)
var out := "/tmp/bram_walk"
var tag := "now"
var _f: Figure3D
var _lines: Array = []
var _grab := false


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0: out = a[0]
	if a.size() > 1: tag = a[1]
	DirAccess.make_dir_recursive_absolute(out)
	get_window().size = Vector2i(640, 720)
	Figure3D.hand_ease = not ("noease" in a)
	Figure3D.arm_ease = not ("noarms" in a)
	Figure3D.arm_stand = not ("nostand" in a)
	_run.call_deferred()


func _shot(nm: String) -> void:
	await get_tree().process_frame
	# (headless: the numbers only, no stills)
	if DisplayServer.get_name() == "headless":
		await get_tree().process_frame
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/" + nm + ".png")


## His hands as the skeleton has just been posed.
func _measure() -> void:
	if not _grab or _f == null:
		return
	_grab = false
	var sk := _f._skel
	var xf := sk.global_transform
	var fw := _f.facing()
	var rt := fw.cross(Vector3.UP)
	var s := ""
	for side in ["left", "right"]:
		var pre := "Left" if side == "left" else "Right"
		var h := sk.find_bone(pre + "Hand")
		var fa := sk.find_bone(pre + "ForeArm")
		if h < 0 or fa < 0:
			continue
		var pf := _f.palm_frame(side)
		var wrist := xf * sk.get_bone_global_pose(h).origin
		var elbow := xf * sk.get_bone_global_pose(fa).origin
		var fore := (wrist - elbow).normalized()
		var hips := xf * sk.get_bone_global_pose(sk.find_bone("Hips")).origin
		var out_side := (wrist - hips).dot(rt) * (1.0 if side == "right" else -1.0)
		# the palm's way against "in to his leg" (right hand: to his left)
		var inward := -rt if side == "right" else rt
		var pn := pf.basis.y.normalized()
		# (2 December, evening) how far out from his side his upper arm and
		# his forearm stand (degrees: + out, - in across him)
		var outw := rt if side == "right" else -rt
		var sh := xf * sk.get_bone_global_pose(sk.find_bone(pre + "Arm")).origin
		var up_dir := (elbow - sh).normalized()
		var arm_out := rad_to_deg(asin(clampf(up_dir.dot(outw), -1.0, 1.0)))
		var fore_out := rad_to_deg(asin(clampf(fore.dot(outw), -1.0, 1.0)))
		var sh_out := (sh - hips).dot(outw)
		s += "%s: arm out %4.1f deg, forearm out %4.1f deg, wrist %4.1f cm outside his shoulder; palm %3.0f deg off in-to-his-leg (fwd %.2f up %.2f in %.2f), wrist bent %2.0f, %4.1f cm out from his hips' middle, %5.1f cm ahead; " % [
			side, arm_out, fore_out, (out_side - sh_out) * 100.0, rad_to_deg(pn.angle_to(inward)), pn.dot(fw), pn.y, pn.dot(inward), rad_to_deg(fore.angle_to(pf.basis.z.normalized())),
			out_side * 100.0, (wrist - hips).dot(fw) * 100.0]
	_lines.append(s)


func _run() -> void:
	var a := OS.get_cmdline_user_args()
	var model := "bram"
	var pace := 1.4
	for s in a:
		if String(s).begins_with("model="): model = String(s).substr(6)
		if String(s).begins_with("pace="): pace = float(String(s).substr(5))
	var stage := Node3D.new()
	add_child(stage)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.42, 0.45, 0.5)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.6, 0.6, 0.65)
	e.ambient_light_energy = 0.8
	env.environment = e
	stage.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 150, 0)
	sun.light_energy = 1.4
	stage.add_child(sun)
	var floor_mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(40, 40)
	floor_mi.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.3, 0.3, 0.32)
	floor_mi.material_override = fm
	stage.add_child(floor_mi)
	var cam := Camera3D.new()
	stage.add_child(cam)
	cam.fov = 30.0
	cam.current = true
	_f = Figure3D.make(model, model) as Figure3D
	stage.add_child(_f)
	_f.snap_face(Vector3.FORWARD)
	# (long enough for anything eased in as he stands to be in: run with
	# --fixed-fps 30)
	for k in 20:
		await get_tree().process_frame
	_f._skel.skeleton_updated.connect(_measure)
	# standing first
	var p0 := _f.position
	cam.global_position = p0 + Vector3(0.0, 1.1, -4.2)
	cam.look_at(p0 + Vector3(0, 0.95, 0), Vector3.UP)
	_grab = true
	await _shot("%s_stand_front" % tag)
	print("BRAM WALK PEEK stand: ", _lines[-1] if not _lines.is_empty() else "")
	_f.walking = true
	_f.pace = pace
	var t := 0.0
	var dt := 1.0 / 30.0
	# (a stride and a half first, so the walk is fully blended in)
	while t < 1.2:
		await get_tree().process_frame
		t += dt
		_f.position.z -= pace * dt
	var quick := "quick" in OS.get_cmdline_user_args()
	for k in 8:
		if quick and k % 2 == 1:
			# ("quick": four moments, from the front only)
			var skip_until := t + 0.13
			while t < skip_until:
				await get_tree().process_frame
				t += dt
				_f.position.z -= pace * dt
			continue
		var until := t + 0.13
		while t < until:
			await get_tree().process_frame
			t += dt
			_f.position.z -= pace * dt
		var p := _f.position
		cam.global_position = p + Vector3(0.0, 1.1, -4.2)
		cam.look_at(p + Vector3(0, 0.95, 0), Vector3.UP)
		_grab = true
		await _shot("%s_front_%d" % [tag, k])
		print("BRAM WALK PEEK %d: %s" % [k, _lines[-1] if not _lines.is_empty() else ""])
		if quick:
			continue
		cam.global_position = p + Vector3(4.2, 1.05, 0.0)
		cam.look_at(p + Vector3(0, 0.95, 0), Vector3.UP)
		await _shot("%s_side_%d" % [tag, k])
		cam.global_position = p + Vector3(0.0, 1.2, 4.2)
		cam.look_at(p + Vector3(0, 0.95, 0), Vector3.UP)
		await _shot("%s_back_%d" % [tag, k])
	print("BRAM WALK PEEK: done in ", out, " (speed_scale ", _f.anim.speed_scale, ", clip ", _f._clip, ", hands eased ", Figure3D.hand_ease, ")")
	get_tree().quit()

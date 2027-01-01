extends Node
## (1 January 2027, Gary: "Corins arm distorts when he takes letter out of his
## pocket", "When you click on the barrel beams arms go into his body".) The two
## moments staged straight from their own routines on the afternoon's green, and
## only the frames kept are drawn (a frame of Ashford is ten seconds and more
## here): a still every `every` s of game time, each from close on whoever it's
## about (from his front and from each side) and as the scene's own camera has it.
## With each, their arms as a doctor would measure them (tests/arm_limits.gd), and
## how far each hand and elbow is inside their own body (their capsule: a guide).
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver vulkan --rendering-method forward_plus \
##       --resolution 960x540 --fixed-fps 30 res://tests/arms_peek.tscn -- <dir> riddle|letter [every=0.3] [secs=5] [taps=2]
## Headless: no stills, the numbers alone.
const DrawHold = preload("res://tests/draw_hold.gd")
const ArmLimits = preload("res://tests/arm_limits.gd")

var out := "/tmp/arms"
var which := "riddle"
var every := 0.3
var secs := 5.0
var taps := 2
var tap_every := 4
var views := ""
var _hooked := false
var _due := -1.0
var world: World
var peek: Camera3D
var _worst := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = String(args[0])
	if args.size() > 1:
		which = String(args[1])
	for a in args.slice(2):
		var s := String(a)
		if s.begins_with("every="):
			every = float(s.substr(6))
		elif s.begins_with("secs="):
			secs = float(s.substr(5))
		elif s.begins_with("views="):
			views = s.substr(6)
		elif s.begins_with("tap_every="):
			tap_every = int(s.substr(10))
		elif s.begins_with("taps="):
			taps = int(s.substr(5))
	DirAccess.make_dir_recursive_absolute(out)
	Game.new_game("Rowan", "")
	Game.set_flag("arrived_ashford")
	for f in ["ash_started", "p1_crate_down", "corin_met", "p1_hung", "first_deck", "ash_won_lantern"]:
		Game.set_flag(f)
	Game.set_flag("p1_stage", "done")
	Game.settings["first_steps"] = 2
	var drawn := DisplayServer.get_name() != "headless"
	if drawn:
		DrawHold.start_keys()
	world = World.new().setup("ashford", "green")
	add_child(world)
	for k in 30:
		await get_tree().process_frame
	AshfordP1.dress(world)
	AshfordDay.stage(world)
	for k in 20:
		await get_tree().process_frame
	var v: AshfordVillage = world.get_meta("village")
	var base := Vector3(0, v.height(0, 0), 0)
	world.busy = true
	world.cine = true
	world.hud.set_controls_visible(false)
	peek = Camera3D.new()
	peek.fov = 30.0
	peek.near = 0.05
	add_child(peek)
	var who := "bram"
	match which:
		"riddle":
			AshfordP1.put(world, "player", base + AshfordP1.RIDDLE_AT + Vector3(-0.2, 0, 0.95), base + AshfordP1.RIDDLE_AT)
			await _wait(1.2)
			# (as he sits before it's pressed)
			if drawn:
				await _stills(who, 0)
			AshfordDay._riddle(world)
		"letter":
			who = "corin"
			AshfordP1.pose(world)
			await _wait(0.3)
			var cb := Cine.body(world, "corin")
			var at: Vector3 = cb.global_position + Vector3(1.3, 0, 0.4)
			at.y = v.height(at.x, at.z)
			AshfordP1.put(world, "player", at, cb.global_position)
			Cine.look(world, "corin", at)
			await _wait(0.8)
			Cine.shot(world, (cb.global_position + at) * 0.5 + Vector3(-0.6, 1.5, 3.2), (cb.global_position + at) * 0.5 + Vector3(0, 1.2, 0), 36.0)
			_letter()
	var t := 0.0
	var n := 0
	var tapped := 0
	while t < secs:
		await _wait(every)
		t += every
		n += 1
		# (with the hands' and the turn's own poses on the bones: they're only
		# there as the skeleton's updated, and gone again by the frame's end)
		var mf = Cine.fig(world, who)
		if mf is Figure3D and not _hooked:
			_hooked = true
			(mf as Figure3D)._skel.skeleton_updated.connect(func() -> void:
				if _due >= 0.0:
					_measure(who, _due)
					_due = -1.0)
		_due = t
		await get_tree().process_frame
		if drawn:
			await _stills(who, n)
		# a line tapped on now and then, so more than its first pose is seen
		var dlg := world.hud.dialogue
		print("ARMS PEEK   line up: ", dlg._waiting, "  paused: ", get_tree().paused, "  scene: ", get_tree().current_scene.name if get_tree().current_scene != null else "-")
		if tapped < taps and dlg._waiting and n % tap_every == 0:
			if dlg._typing:
				dlg._tap()
			dlg._advance.emit()
			tapped += 1
	for k in _worst:
		print("ARMS PEEK worst: ", k, " ", _worst[k])
	print("ARMS PEEK %s: done" % which)
	RenderingServer.render_loop_enabled = true
	get_tree().quit()


func _letter() -> void:
	await AshfordP1.corin_letter_out(world)
	await _wait(0.6)
	await AshfordP1.corin_letter_looks(world)
	await AshfordP1.corin_letter_away(world)


func _wait(s: float) -> void:
	var t := 0.0
	while t < s:
		await get_tree().process_frame
		t += 1.0 / float(maxi(1, Engine.max_fps if Engine.max_fps > 0 else 30))


## Each arm's joints against what a person's go to, and how deep each hand, wrist
## and elbow is in their own trunk (a tube from hips to neck, as wide as they are).
func _measure(who: String, t: float) -> void:
	var f = Cine.fig(world, who)
	if not (f is Figure3D):
		return
	var fig := f as Figure3D
	var sk: Skeleton3D = fig._skel
	var line := "t %.1f %s clip %s" % [t, who, fig._clip]
	for side: String in ["left", "right"]:
		var m: Dictionary = ArmLimits.measure(fig, side)
		var ov: Array = ArmLimits.over(m)
		line += "  %s over %.0f (%s)" % [side, float(ov[0]), String(ov[1])]
		var key := who + " " + side + " joint"
		if float(ov[0]) > float(_worst.get(key, [0.0])[0]):
			_worst[key] = [float(ov[0]), String(ov[1]), t]
		# in the trunk?
		var hips := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Hips")).origin
		var neck := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Neck")).origin
		for bone: String in ["Hand", "ForeArm"]:
			var bi := sk.find_bone(("Left" if side == "left" else "Right") + bone)
			if bi < 0:
				continue
			var p := sk.global_transform * sk.get_bone_global_pose(bi).origin
			var ab := neck - hips
			var k := clampf((p - hips).dot(ab) / ab.length_squared(), 0.0, 1.0)
			var d := p.distance_to(hips + ab * k)
			var key2 := who + " " + side + " " + bone.to_lower() + " from his middle (m)"
			if not _worst.has(key2) or d < float(_worst[key2][0]):
				_worst[key2] = [snappedf(d, 0.001), t]
			line += "  %s %.2f" % [bone.to_lower().left(4), d]
	print("ARMS PEEK ", line)


func _stills(who: String, n: int) -> void:
	var f = Cine.fig(world, who)
	if not (f is Figure3D):
		return
	var fig := f as Figure3D
	var mid: Vector3 = fig.bone_pos("Spine2")
	var fwd := fig.facing()
	var side := fwd.cross(Vector3.UP).normalized()
	var was := get_viewport().get_camera_3d()
	var all := [["a_front", fwd * 1.0 + side * 0.25], ["b_left", fwd * 0.45 - side * 0.9], ["c_right", fwd * 0.45 + side * 0.9], ["d_scene", Vector3.ZERO]]
	for view: Array in all:
		if views != "" and not String(view[0]).left(1) in views:
			continue
		if String(view[0]) == "d_scene":
			if was != null and is_instance_valid(was) and was != peek:
				was.make_current()
			else:
				continue
		else:
			peek.look_at_from_position(mid + (view[1] as Vector3).normalized() * 1.7 + Vector3(0, 0.15, 0), mid + Vector3(0, 0.02, 0), Vector3.UP)
			peek.make_current()
		DrawHold.hold()
		for i in 2:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		DrawHold.release()
		get_viewport().get_texture().get_image().save_png(out.path_join("%s_%02d_%s.png" % [which, n, view[0]]))
	if was != null and is_instance_valid(was) and was != peek:
		was.make_current()

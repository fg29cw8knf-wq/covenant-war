extends Node
## (16 December, Gary: "When Bram picks up baby his hand is deformed in a
## weird way".) The pick-up in the crater played as the memory plays it
## (WhiteSky._lift_child, the held shot, _tuck), from the memory's own
## cameras, a still every few frames; with "close", from close on his hands
## instead (the camera a metre off, in front of him and to his right, on the
## bundle), so each hand's shape can be seen.
##
##   VK_ICD_FILENAMES=<lvp_icd.json> xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver vulkan \
##       --rendering-method forward_plus --resolution 1280x720 --fixed-fps 10 --disable-vsync --path . \
##       res://tests/lift_peek.tscn -- <dir> [close] [every=<frames>] [old]

var out := "/tmp/lift_peek"
var m: WhiteSky
var _n := 0
var _f := 0
var _every := 3
var _close := false
var _on := false
var _tag := "lift"
var a_numbers := false   # ("numbers": no stills, where his hands are at each)
var _watching := false
var _seen := {}
const DrawHold = preload("res://tests/draw_hold.gd")


func _ready() -> void:
	process_priority = 100
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		out = a[0]
	for s in a:
		if String(s).begins_with("every="):
			_every = maxi(1, int(String(s).substr(6)))
	_close = a.has("close")
	a_numbers = a.has("numbers")
	WhiteSky.fit_hands = not a.has("old")
	DirAccess.make_dir_recursive_absolute(out)
	get_window().size = Vector2i(1280, 720)
	get_tree().root.theme = UITheme.make()
	Game.settings["seen_white_sky"] = false
	Gfx.setup(get_tree())
	m = WhiteSky.new()
	m.prep_early = false
	add_child(m)
	DrawHold.start_keys()
	_run.call_deferred()


func _process(_d: float) -> void:
	if not _on or m == null or m._cam == null:
		return
	if _close and is_instance_valid(m._baby) and m._bram != null:
		var fig := m._bram as Node3D
		var ad := m._ad
		var rt := ad.cross(Vector3.UP)
		var at: Vector3 = m._baby.global_position
		m._cam_mode = "peek"
		m._cam_pos = at + ad * 0.55 + rt * 0.75 + Vector3(0, 0.5, 0)
		m._cam_look = at
		m._cam.fov = 38.0
		m._apply_cam()
	_f += 1
	if _f % _every == 0:
		_still()


## Where each hand is against the bundle (cm, the bundle's own frame: x
## across it, y up, z along it): the wrist, the middle finger's tip.
func _measure() -> String:
	if not (m._bram is Figure3D) or not is_instance_valid(m._baby):
		return ""
	var fig := m._bram as Figure3D
	# (as the skeleton finishes each frame, every reach and turn done: read
	# between frames a bone has only its clip's pose)
	if not _watching and fig._skel != null:
		_watching = true
		fig._skel.skeleton_updated.connect(func() -> void:
			var sk := fig._skel
			for b in ["LeftHand", "LeftHandMiddle1", "LeftHandMiddle4", "RightHand", "RightHandMiddle1", "RightHandMiddle4"]:
				_seen[b] = sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b)).origin)
	if _seen.is_empty():
		return ""
	var inv := m._baby.global_transform.affine_inverse()
	var out_s := ""
	for side in ["Left", "Right"]:
		var wr: Vector3 = inv * (_seen[side + "Hand"] as Vector3)
		var tip: Vector3 = inv * (_seen[side + "HandMiddle4"] as Vector3)
		var kn: Vector3 = inv * (_seen[side + "HandMiddle1"] as Vector3)
		out_s += "  %s wrist (%.0f, %.0f, %.0f) knuckle (%.0f, %.0f, %.0f) tip (%.0f, %.0f, %.0f)" % [side, wr.x * 100, wr.y * 100, wr.z * 100, kn.x * 100, kn.y * 100, kn.z * 100, tip.x * 100, tip.y * 100, tip.z * 100]
	return out_s


func _still() -> void:
	if a_numbers:
		print("lift_peek: %s %03d%s" % [_tag, _n + 1, _measure()])
		_n += 1
		return
	DrawHold.hold()
	await RenderingServer.frame_post_draw
	_n += 1
	get_viewport().get_texture().get_image().save_png(out.path_join("%s_%03d.png" % [_tag, _n]))
	DrawHold.release()


func _run() -> void:
	await get_tree().process_frame
	m._ov = m._own_overlay()
	m._black.modulate.a = 0.0
	m.tear_now()
	var kd := m._kneel_dir(Vector3.FORWARD)
	var bottom := m._kneel_spot(kd)
	m._ad = kd
	m._bottom = bottom
	m._bram.position = bottom
	if m._bram is Figure3D:
		(m._bram as Figure3D).snap_face(kd)
	m._shaft_k = 0.0
	m._child_beacon(false)
	m._crater_k = 0.32
	m._raining = false
	m._shot(WhiteSky.lift_cam(bottom, kd), m._baby.position + Vector3(0, 0.2, 0), 40.0)
	for k in 12:
		await get_tree().process_frame
	_measure()
	_on = true
	await m._lift_child()
	_tag = "held"
	var held: Array = m._held_shot()
	if not _close:
		m._shot(held[0], held[1], 36.0)
	for k in 9:
		await get_tree().process_frame
	_tag = "tuck"
	m._tuck()
	for k in 18:
		await get_tree().process_frame
	_on = false
	for k in 3:
		await get_tree().process_frame
	print("lift_peek: ", _n, " stills in ", out)
	get_tree().quit()

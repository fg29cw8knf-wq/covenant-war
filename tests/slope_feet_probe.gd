extends Node
## Bram's feet on the crater's wall (30 November, evening, Gary: "Brams foot
## goes through the ground when he's walking up the hill after the battle").
## He's walked over level snow, then up out of the bowl the way the walk out
## goes, and each frame, once his bones are posed (after everything done to
## them), each foot's ankle and toe are measured against the snow under them.
## What's printed: how high each stands over the snow when it's planted on
## the level (its own height off a floor), and how far under that it goes on
## the way up (0: never under; the tests' limit SUNK).
##
##   VK_ICD_FILENAMES=<lvp_icd.json> xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver vulkan \
##       --rendering-method forward_plus --resolution 1280x720 --fixed-fps 30 --path . \
##       res://tests/slope_feet_probe.tscn -- <dir> [oldfeet] [dawn] [nostills]
## (or `godot --headless --fixed-fps 30 ... -- <dir> nostills` for the numbers alone, in half a minute)
##
## `oldfeet`: as it was (WhiteSky.slope_feet off), for the before. `dawn`:
## the walk out's own light. Stills: from the walk's camera behind him and
## from beside his feet, at three places up the wall.
const DrawHold = preload("res://tests/draw_hold.gd")
## (a toe pressed a couple of centimetres into the snow as he pushes off is as it should be)
const SUNK := 0.04
var out := "/tmp/slope_feet"
var m: WhiteSky
var _pos := Vector3.ZERO
var _look := Vector3.ZERO
var _fov := 50.0
var _n := 0
var _feet: Array = []        # [bone, bone] each foot's ankle and toe
var _seen: Array = [[INF, INF], [INF, INF]]
var _off := -INF
var _rows: Array = []        # each frame walked: [left ankle, left toe, right ankle, right toe] over the snow
var _stills := true


func _ready() -> void:
	process_priority = 100
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		out = a[0]
	DirAccess.make_dir_recursive_absolute(out)
	_stills = not ("nostills" in a)
	get_window().size = Vector2i(1280, 720)
	get_tree().root.theme = UITheme.make()
	Game.settings["seen_white_sky"] = false
	Gfx.setup(get_tree())
	WhiteSky.slope_feet = not ("oldfeet" in a)
	m = WhiteSky.new()
	m.prep_early = false
	add_child(m)
	_run.call_deferred()


func _process(_d: float) -> void:
	if m != null and m._cam != null:
		m._cam_mode = "peek"
		m._cam_pos = _pos
		m._cam_look = _look
		m._cam.fov = _fov
		m._apply_cam()


func _shot(nm: String) -> void:
	if not _stills:
		return
	DrawHold.hold()
	for k in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_n += 1
	get_viewport().get_texture().get_image().save_png(out.path_join("%02d_%s.png" % [_n, nm]))
	DrawHold.release()
	print("slope_feet: ", nm)


## Each foot's ankle and toe over the snow under them, as they're drawn.
func _measure() -> void:
	var fig := m._bram as Figure3D
	var sk := fig._skel
	var xf := sk.global_transform
	var row: Array = []
	for i in 2:
		for k in 2:
			var p := xf * sk.get_bone_global_pose(int(_feet[i][k])).origin
			var over := p.y - m._walk_ground(p.x, p.z)
			_seen[i][k] = minf(float(_seen[i][k]), over)
			row.append(over)
	if m._vel.length() > 0.5:
		_rows.append(row)


## The most that the part of him nearest the snow (an ankle or a toe, each
## against its own height off a floor) was off it, over the frames walked.
func _hang(fa: float, ft: float) -> float:
	var most := 0.0
	for row: Array in _rows:
		most = maxf(most, minf(minf(float(row[0]) - fa, float(row[1]) - ft), minf(float(row[2]) - fa, float(row[3]) - ft)))
	return most


func _walk(from: Vector3, way: Vector3, secs: float, stills: Array = []) -> void:
	var fig := m._bram as Figure3D
	m._flat = Vector3(from.x, 0.0, from.z)
	m._bram.position = Vector3(from.x, m._walk_ground(from.x, from.z), from.z)
	fig.snap_face(way)
	m._vel = Vector3.ZERO
	m._roam = false
	m._auto = way
	m._auto_on = true
	_seen = [[INF, INF], [INF, INF]]
	_off = -INF
	_rows.clear()
	var el := 0.0
	var k := 0
	while el < secs:
		await get_tree().process_frame
		el += get_process_delta_time()
		var p := m._bram.position
		var r := way.cross(Vector3.UP)
		_pos = p - way * 3.0 + r * 0.75 + Vector3(0, 1.85, 0)
		_look = p + way * 7.0 + Vector3(0, 1.35, 0)
		_fov = 50.0
		if k < stills.size() and el >= float(stills[k]):
			await _shot("up_%d_behind" % (k + 1))
			# (from beside his feet, low, the snow's line across the picture)
			_pos = p + r * 2.8 + Vector3(0, 0.75, 0)
			_pos.y = maxf(_pos.y, m._walk_ground(_pos.x, _pos.z) + 0.5)
			_look = p + Vector3(0, 0.45, 0)
			_fov = 36.0
			await _shot("up_%d_feet" % (k + 1))
			k += 1
	m._auto = Vector3.ZERO
	m._auto_on = false
	m._vel = Vector3.ZERO


func _run() -> void:
	await get_tree().process_frame
	m._ov = m._own_overlay()
	m._black.modulate.a = 0.0
	m._cam_mode = "peek"
	for k in 20:
		await get_tree().process_frame
	var fig := m._bram as Figure3D
	if fig == null or fig._skel == null:
		print("SLOPE FEET: no figure to measure")
		get_tree().quit(1)
		return
	for side in ["Left", "Right"]:
		_feet.append([fig._skel.find_bone(side + "Foot"), fig._skel.find_bone(side + "ToeBase")])
	fig._skel.skeleton_updated.connect(_measure)
	var away := -m._ad
	if "dawn" in OS.get_cmdline_user_args():
		m._first_light(away)
	DrawHold.start_keys()   # (only the stills are drawn)
	# over level snow: each foot's own height off a floor when it's planted
	await _walk(Vector3(6.0, 0.0, -4.0), Vector3(0, 0, 1), 3.0)
	# (the two feet are the same foot: the lower reading of each is its height)
	var fa := minf(float(_seen[0][0]), float(_seen[1][0]))
	var ft := minf(float(_seen[0][1]), float(_seen[1][1]))
	var floor_h: Array = [[fa, ft], [fa, ft]]
	var off_level := _hang(fa, ft)
	print("slope_feet: planted on the level, over the snow: ankle %.3f, toe %.3f (the foot he stands on never more than %.3f off it)" % [fa, ft, off_level])
	# up out of the bowl, the way the walk out goes
	var c := WhiteSky.CRATER
	var from := c + away * 1.0
	var steep := 0.0
	for d: float in [3.0, 4.0, 5.0, 5.5, 6.0, 6.5]:
		var p0 := c + away * d
		var p1 := c + away * (d + 0.1)
		steep = maxf(steep, (WhiteSky.height(p1.x, p1.z) - WhiteSky.height(p0.x, p0.z)) / 0.1)
	await _walk(from, away, 6.4, [2.6, 3.6, 4.4])
	var worst := 0.0
	var parts: Array = []
	for i in 2:
		for k in 2:
			var under := maxf(0.0, float(floor_h[i][k]) - float(_seen[i][k]))
			worst = maxf(worst, under)
			parts.append("%s %s %.3f" % [["left", "right"][i], ["ankle", "toe"][k], under])
	print("slope_feet: up the wall (its steepest %.0f degrees), under the snow at the worst: %s" % [rad_to_deg(atan(steep)), ", ".join(parts)])
	var hang := _hang(fa, ft)
	print("slope_feet: the foot he stands on never more than %.3f m off the snow (%.3f on the level)" % [hang, off_level])
	print("slope_feet: he got to %.1f m from the crater's middle" % Vector2(m._bram.position.x - c.x, m._bram.position.z - c.z).length())
	if WhiteSky.slope_feet:
		print("SLOPE FEET: %s (worst %.3f m under, %.2f allowed)" % ["PASS" if worst <= SUNK else "FAIL", worst, SUNK])
	else:
		print("SLOPE FEET: as it was (worst %.3f m under)" % worst)
	get_tree().quit(0 if (worst <= SUNK or not WhiteSky.slope_feet) else 1)

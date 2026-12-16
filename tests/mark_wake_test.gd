extends Node
## The memory's end handed on to the attic (15 November, Gary's yes to "the
## mark links the two times" and "the title after the memory"). A new game
## with the Night of the White Sky skipped to its end, as a player who has
## seen it can: the child's mark comes up on the black (SealMark.Held),
## Morrowen's last line under it, the game's title under it, the attic's
## caption under it; then the attic's first picture, the hero's own mark
## where the child's was (AshfordP1._wake_on_the_mark), the camera a little
## way back from it as it goes out, and through the dark to the bed's own
## shot, where he wakes.
##
## Checks: the held mark came up and was let go; the title was shown; the
## attic opened on the mark, with the hero's own within a fiftieth of the
## screen of where the held one was and the same size to a fifth; the child's
## he gets up and the walk is handed to the player (the washbasin's lesson).
## Stills of each moment in <dir> when it's drawn:
##
##   godot --headless --fixed-fps 10 --path . res://tests/mark_wake_test.tscn
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --rendering-method gl_compatibility \
##       --resolution 1280x720 --fixed-fps 10 --path . res://tests/mark_wake_test.tscn -- <dir>

var out := ""
var world: World
var _t := 0.0
var _n := 0
var _m: WhiteSky
var _skipped := false
## (3 December) "button": the memory skipped by its held Skip, as a player who
## has finished the Prologue once can (Game.prologue_finished), not by skip()
## straight; "skipat=<s>": that many game seconds in, not the first moment of
## the walk (later: in Bram's duel, on the walk out). Without "button" the
## Prologue's not been finished, and there must be no Skip at all.
var _button := false
var _skip_at := -1.0
var _no_button_ok := true
var _button_seen := false
var _line_t := 0.0
var _title_t := 0.0
var _held_at := Vector2.ZERO
var _held_size := 0.0
var _held_seen := false
var _held_gone := false
var _title := false
var _wake_t := -1.0
var _off := -1.0
var _wander := 0.0
var _through_off := 0.0
var _w_cam0 := Vector3.INF
var _w_mark0 := Vector3.INF
var _w_head0 := Vector3.INF
var _w_cam := 0.0
var _w_mark := 0.0
var _w_body := 0.0
var _size_k := -1.0
var _done := false
var _taken := {}
var _lesson := false
## (16 December) his head in the window shot: the crown and the chin from his
## Head bone (m; Player A's is at the base of his skull)
const WIN_CROWN := 0.19
const WIN_CHIN := 0.07
var _win_seen := {}
const WALK_SETTLE := 3.0
var _walk_seen := 0.0
var _walk_crown := Vector2(-1, -1)
var _walk_behind := false
var _walk_dist := 0.0
var _win_last := {}
var _win_frames := 0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
		DirAccess.make_dir_recursive_absolute(out)
	get_tree().root.theme = UITheme.make()
	# ("shape=<w>x<h>": the screen's shape, 16 December: a Mac's is 2336x1510,
	# less wide than the 16:9 the shots were set on; "oldwindow": the room's
	# camera looking at his middle however near it is, the before)
	for a in args:
		if String(a).begins_with("shape="):
			var wh := String(a).substr(6).split("x")
			if wh.size() == 2:
				get_window().size = Vector2i(int(wh[0]), int(wh[1]))
	AshfordP1.near_look = not args.has("oldwindow")
	Game.new_game("Sprout", "")
	Game.settings["first_steps"] = 0
	Game.settings["seen_white_sky"] = true   # (so it can be skipped)
	_button = args.has("button")
	Game.settings["prologue_finished"] = _button
	for a in args:
		if String(a).begins_with("skipat="):
			_skip_at = float(String(a).substr(7))
	# ("look=<b|c|d>": as another of the four looks, Gary's standing rule)
	if args.has("notent"):
		AshfordP1.lift_blanket = false
	for a in args:
		if String(a).begins_with("look="):
			DollArt.test_look = String(a).substr(5)
	AshfordP1.test_memory = true
	AshfordP1.mark_wakes = 0
	if args.has("oldmark"):
		AshfordP1.mark_out_first = false   # (2 December, evening: the before)
		AshfordP1.settle_mark = false
	if args.has("nosettle"):
		AshfordP1.settle_mark = false
	if OS.get_cmdline_user_args().has("oldrise"):
		AshfordP1.rise_arms_down = false   # (19 November: the clip to its end, for the before)
	# ("oldwake": his eyes open in bed, the slow hand and the slow rise, as
	# until 2 December, night)
	if args.has("oldwake"):
		AshfordP1.jolt_wake = false
		AshfordP1.eyes_shut_asleep = false
	AshfordP1.jolted = 0
	AshfordP1.jolt_sat = false
	AshfordP1.rubbed = 0
	AshfordP1.at_window = 0
	AshfordP1.gasped = 0
	world = World.new().setup("ashford", "green")
	add_child(world)
	# ("body": the body check over the waking, tests/body_check.gd: 2 December,
	# night, his start up out of sleep with the blanket flung off)
	if args.has("body"):
		_bc = preload("res://tests/body_check.gd").watch(world, out if out != "" else "/tmp/mark_wake_body")


var _bc = null


func _still(nm: String) -> void:
	if out == "" or DisplayServer.get_name() == "headless" or _taken.has(nm):
		return
	_taken[nm] = true
	await RenderingServer.frame_post_draw
	_n += 1
	get_viewport().get_texture().get_image().save_png(out.path_join("%02d_%s.png" % [_n, nm]))
	print("mark_wake_test: still ", nm)
	# ("views": the hand at his neck seen from over the bed and from the
	# wall's side too, where the arm comes up out of the blanket)
	if OS.get_cmdline_user_args().has("views") and (nm == "7c_hand_on_his_neck" or nm == "7b2_hand_nearly_there"):
		var pf = world.player_doll
		if pf is Figure3D:
			var fig := pf as Figure3D
			var chest: Vector3 = fig.bone_pos("Spine2")
			var to_head := (fig.bone_pos("Head") - fig.bone_pos("Hips")).normalized()
			var left := to_head.cross(Vector3.UP).normalized()
			var c := Camera3D.new()
			world.add_child(c)
			c.fov = 45.0
			var k := _n
			# (close on his neck: from his right, the room's side, and from
			# over his chest)
			var neck: Vector3 = fig.bone_pos("Neck")
			for v in [[-left * 0.42 + Vector3.UP * 0.12 - to_head * 0.08, "close_right"], [-to_head * 0.45 + Vector3.UP * 0.32 - left * 0.12, "close_chest"]]:
				c.global_position = neck + (v[0] as Vector3)
				c.look_at(neck - to_head * 0.03, Vector3.UP)
				c.make_current()
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(out.path_join("%02d_%s_%s.png" % [k, nm, v[1]]))
			c.queue_free()
			if world.cam != null:
				world.cam.make_current()


func _process(delta: float) -> void:
	if _done:
		return
	_t += delta
	if _m == null:
		for c in world.get_children():
			if c is WhiteSky:
				_m = c
	# (and the walk is handed to the player after it: the washbasin's lesson)
	if _wake_t >= 0.0 and String(Game.flag("objective_key", "")) == "basin":
		_lesson = true
	# (16 December, Gary: "When player is standing at window you can't see
	# his head") stood at the window, before the walk is his: where the top
	# of his head and his chin are in the picture, under the film's top bar
	if AshfordP1.at_window >= 1 and not _lesson and world.player_doll is Figure3D and world.cam != null:
		var wf := world.player_doll as Figure3D
		var hb := wf.bone_pos("Head")
		var vs := get_viewport().get_visible_rect().size
		var bar := Cine.overlay(world)._bar_h() / vs.y if Cine.overlay(world)._bars_on else 0.0
		for pair in [["crown", Vector3(0, WIN_CROWN, 0)], ["chin", Vector3(0, -WIN_CHIN, 0)]]:
			var p3: Vector3 = hb + pair[1]
			var sp := world.cam.unproject_position(p3) / vs
			var behind := world.cam.is_position_behind(p3)
			var key := String(pair[0])
			if not _win_seen.has(key):
				_win_seen[key] = [sp, behind, bar, world.cam.global_position.distance_to(p3)]
			# (the worst of it: the highest the crown got, the lowest the chin)
			var was: Array = _win_seen[key]
			if behind or (key == "crown" and sp.y < (was[0] as Vector2).y) or (key == "chin" and sp.y > (was[0] as Vector2).y):
				_win_seen[key] = [sp, behind or bool(was[1]), bar, world.cam.global_position.distance_to(p3)]
		_win_frames += 1
		# (and at rest there, once the camera has settled)
		_win_last = {"crown": world.cam.unproject_position(hb + Vector3(0, WIN_CROWN, 0)) / vs, "chin": world.cam.unproject_position(hb + Vector3(0, -WIN_CHIN, 0)) / vs, "bar": bar,
			"side": world.cam.unproject_position(hb) / vs, "dist": world.cam.global_position.distance_to(hb)}
	# (and once the walk is his, stood there still: the room's own camera has
	# come round to him; where the top of his head is then, WALK_SETTLE s on)
	if _lesson and world.player_doll is Figure3D and world.cam != null and _walk_seen < WALK_SETTLE:
		_walk_seen += delta
		var wf2 := world.player_doll as Figure3D
		var hb2 := wf2.bone_pos("Head")
		var vs2 := get_viewport().get_visible_rect().size
		_walk_crown = world.cam.unproject_position(hb2 + Vector3(0, WIN_CROWN, 0)) / vs2
		_walk_behind = world.cam.is_position_behind(hb2)
		_walk_dist = Vector2(world.cam.global_position.x - hb2.x, world.cam.global_position.z - hb2.z).length()
	# the memory, skipped a moment in (or at skipat=), by its button with
	# "button", where the Prologue's been finished; without, there's none
	if _m != null and is_instance_valid(_m) and not _button and _m._skip_btn != null:
		_no_button_ok = false
	if _m != null and is_instance_valid(_m) and not _skipped and _m._roam and (_skip_at < 0.0 or _t >= _skip_at):
		_skipped = true
		if _button:
			_button_seen = _m._skip_btn != null and _m._skip_btn.is_visible_in_tree()
			print("mark_wake_test: Skip held at %.1f s (the button there: %s)" % [_t, _button_seen])
			if _m._skip_hs != null:
				_m._skip_hs.done.emit()
		else:
			_m.skip()
	# its last line, and the attic's lines: read a moment, then tapped on
	var ov := Cine.overlay(world)
	if ov._waiting:
		_line_t += delta
		if _line_t > 0.7 and _held_seen and not _title:
			_still("1_the_line")
		if _line_t > 1.4:
			_line_t = 0.0
			ov._next.emit()
	else:
		_line_t = 0.0
	if _m != null and is_instance_valid(_m) and _m.title_shown:
		_title = true
		_title_t += delta
		# (18 November: the title takes WhiteSky.TITLE_IN to come in, a part at a time)
		# (and, later that day, the mark's light falling to draw its rule)
		for st: Array in [[0.6, "2a_light_leaving"], [0.9, "2b_light_falling"], [1.15, "2c_landed"], [1.6, "2d_rule_drawn_out"], [2.5, "2e_name_coming"]]:
			if _title_t > float(st[0]) and _title_t < float(st[0]) + 0.25:
				_still(String(st[1]))
		if _title_t > WhiteSky.TITLE_IN + 0.9:
			_still("2_the_title")
		if _title_t > WhiteSky.TITLE_IN + 1.5:
			_m._tapped = true
	var held := SealMark.held(get_tree())
	if held != null:
		_held_seen = true
		_held_at = held.at
		_held_size = held.size
		if _title and (_m == null or not is_instance_valid(_m) or _m._done) and ov._cap != null and ov._cap.visible and ov._cap.modulate.a > 0.9:
			_still("3_the_caption")
	elif _held_seen:
		_held_gone = true
	if AshfordP1.mark_wakes > 0 and _wake_t < 0.0:
		_wake_t = _t
		# where his own mark is on the picture, against where the held one was
		var mi := SealMark.on_hero(world)
		var view := world.get_viewport().get_visible_rect().size
		if mi != null and world.cam != null and view.y > 0.0:
			var at := mi.global_position
			var px := world.cam.unproject_position(at)
			_off = (Vector2(px.x / view.x, px.y / view.y) - _held_at).length()
			var d := world.cam.global_position.distance_to(at)
			var tall := 2.0 * d * tan(deg_to_rad(world.cam.fov) * 0.5)
			_size_k = (SealMark.SIZE / tall) / maxf(_held_size, 0.001)
	if _wake_t >= 0.0 and world.cam != null:
		# (2 December, evening) while the mark is seen through what lies over
		# it, the camera stays near square on to it: swung round off its face
		# it was drawn over his jaw and cheek, as if it had moved there
		var mi3 := SealMark.on_hero(world)
		if mi3 != null and mi3.visible:
			var m3 := mi3.material_override as StandardMaterial3D
			if m3 != null and m3.no_depth_test and m3.albedo_color.a > 0.05:
				var to_cam := (world.cam.global_position - mi3.global_position).normalized()
				_through_off = maxf(_through_off, rad_to_deg(to_cam.angle_to(mi3.global_transform.basis.z.normalized())))
	if _wake_t >= 0.0 and _t - _wake_t < AshfordP1.MARK_WAKE_HOLD - 0.1:
		# (and where it is on the picture while the close shot holds: it
		# mustn't wander off from where it came up)
		var mi2 := SealMark.on_hero(world)
		var view2 := world.get_viewport().get_visible_rect().size
		if mi2 != null and world.cam != null and view2.y > 0.0:
			var px2 := world.cam.unproject_position(mi2.global_position)
			_wander = maxf(_wander, (Vector2(px2.x / view2.x, px2.y / view2.y) - _held_at).length())
			if _w_cam0 == Vector3.INF:
				_w_cam0 = world.cam.global_position
				_w_mark0 = mi2.global_position
				_w_head0 = (world.player_doll as Node3D).global_position if world.player_doll is Node3D else Vector3.ZERO
			_w_cam = maxf(_w_cam, world.cam.global_position.distance_to(_w_cam0))
			_w_mark = maxf(_w_mark, mi2.global_position.distance_to(_w_mark0))
			if OS.get_cmdline_user_args().has("trace") and world.player_doll is Figure3D:
				var fg := world.player_doll as Figure3D
				print("TRACE t=%.1f mark %s clip %s pos %.2f/%.2f head %s" % [_t - _wake_t, str((mi2.global_position - _w_mark0) * 100.0), fg._clip, fg.anim.current_animation_position if fg.anim != null else -1.0, fg.anim.current_animation_length if fg.anim != null and fg.anim.current_animation != "" else -1.0, str(fg.bone_pos("Head"))])
			if world.player_doll is Node3D:
				_w_body = maxf(_w_body, (world.player_doll as Node3D).global_position.distance_to(_w_head0))
	if _wake_t >= 0.0:
		var since := _t - _wake_t
		# (15 November, evening, Gary: "have camera draw back to show all of
		# him": drawn back from the mark to the whole of him, head to foot,
		# held, then round to the bed's shot as he stirs)
		var whole_at := AshfordP1.MARK_WAKE_HOLD + AshfordP1.MARK_WAKE_BACK
		# (and "31 yes": the first thing he does, his hand to his neck where
		# the mark was, before the camera goes round to the bed)
		var hand_at := whole_at + AshfordP1.MARK_WAKE_WHOLE_HOLD
		var round_at := hand_at + AshfordP1.NECK_HAND_UP + AshfordP1.NECK_HAND_HOLD + AshfordP1.NECK_HAND_DOWN
		for pair in [["4_attic_coming_up", 0.5], ["5_his_own_mark", 1.7], ["6_drawing_back", AshfordP1.MARK_WAKE_HOLD + AshfordP1.MARK_WAKE_BACK * 0.5],
				["7_the_whole_of_him", whole_at + 0.4], ["7a_hand_starting", hand_at + AshfordP1.NECK_HAND_UP * 0.25],
				["7b_hand_going_up", hand_at + AshfordP1.NECK_HAND_UP * 0.5], ["7b2_hand_nearly_there", hand_at + AshfordP1.NECK_HAND_UP * 0.8],
				["7c_hand_on_his_neck", hand_at + AshfordP1.NECK_HAND_UP + AshfordP1.NECK_HAND_HOLD * 0.5],
				["7d_hand_going_down", hand_at + AshfordP1.NECK_HAND_UP + AshfordP1.NECK_HAND_HOLD + AshfordP1.NECK_HAND_DOWN * 0.5],
				["7e_hand_down", hand_at + AshfordP1.NECK_HAND_UP + AshfordP1.NECK_HAND_HOLD + AshfordP1.NECK_HAND_DOWN + 0.3],
				["8_round_to_the_bed", round_at + 1.2], ["9_waking", round_at + 4.5]]:
			if since > float(pair[1]):
				_still(String(pair[0]))
		# (19 November, Gary: getting out of bed "more natural": each part of
		# it at its own pace, AshfordP1.rise_pace) the rise by the clip's own
		# clock: sitting up, the legs round, on the edge, rising, stood
		var rf = world.player_doll
		if rf is Figure3D and (rf as Figure3D).anim != null and String((rf as Figure3D).anim.current_animation).begins_with("rooted_get_out_of_bed"):
			var cp: float = (rf as Figure3D).anim.current_animation_position
			if _rise_from < 0.0:
				_rise_from = _t
			_rise_to = _t
			# ("knee": where his knees go against the bed's frame as he gets up)
			if OS.get_cmdline_user_args().has("knee"):
				var at := AshfordP1.village(world).find_child("Attic", true, false)
				var n69 := at.find_child("n69", true, false) as MeshInstance3D if at != null else null
				var fg2 := rf as Figure3D
				var line := "KNEE cp %.2f L %s R %s pos %s" % [cp, str(fg2.bone_pos("LeftLeg").snapped(Vector3.ONE * 0.01)), str(fg2.bone_pos("RightLeg").snapped(Vector3.ONE * 0.01)), str(world.player.global_position.snapped(Vector3.ONE * 0.01))]
				if n69 != null and _knee_box == "":
					var bb := n69.global_transform * n69.get_aabb()
					_knee_box = "n69 %s mesh %s at %s" % [str(bb), str(n69.mesh), str(n69.get_path())]
					print(_knee_box)
					# (as drawn: read in the skeleton's own pass)
					fg2._skel.skeleton_updated.connect(func() -> void:
						if fg2.anim != null and String(fg2.anim.current_animation).begins_with("rooted_get_out") and fg2.anim.current_animation_position < 2.0:
							print("KNEE-DRAWN cp %.2f L %s hips %s" % [fg2.anim.current_animation_position, str(fg2.bone_pos("LeftLeg").snapped(Vector3.ONE * 0.01)), str(fg2.bone_pos("Hips").snapped(Vector3.ONE * 0.01))]))
				print(line)
			for pair in [["9a_sitting_up", 1.6], ["9b_legs_round", 2.4], ["9c_on_the_edge", 3.0], ["9d_rising", 3.7], ["9e_nearly_up", 4.05]]:
				if cp > float(pair[1]):
					_still(String(pair[0]))
		elif _rise_from >= 0.0:
			# (the idle takes him over as he straightens: AshfordP1.RISE_ARMS_AT)
			if _t - _rise_to > 0.35:
				_still("9f_coming_up")
			if _t - _rise_to > 1.0:
				_still("9g_stood")
		if since > whole_at + 0.3 and _whole_in < 0.0:
			_whole_in = _in_picture()
		# ("arm": where his left arm is, as drawn, against the mattress and
		# the blanket, through his hand to his neck)
		if OS.get_cmdline_user_args().has("arm") and since > hand_at - 0.3 and since < round_at + 0.5:
			_arm_dump(since - hand_at)
		# (16 November) the blanket lifted over his arm as it goes up under it
		var bl = InnRooms.attic(AshfordP1.village(world)).get("blanket", null)
		var tent := BlanketTent.on(bl) if bl is Node else null
		if tent != null:
			_tent_seen = true
			_tent_most = maxf(_tent_most, tent.lifted)

		# (2 December, night, Gary: his eyes shut in bed, and he wakes with a
		# start, his neck burning)
		var lf = world.player_doll
		if lf is Figure3D:
			var lk: float = (lf as Figure3D).lids_now()
			# (3 December, night: the sweat on him, asleep, sat up and walking)
			var sw: float = (lf as Figure3D).sweat_now()
			if AshfordP1.jolted == 0 and since > whole_at:
				_sweat_asleep = maxf(_sweat_asleep, sw)
			if AshfordP1.jolt_sat:
				_sweat_sat = maxf(_sweat_sat, sw)
			if _lesson and _sweat_walking < 0.0:
				_sweat_walking = sw
			# (the drop down his face, and how close the camera came to see it)
			if AshfordP1.dripped > 0:
				_drip_most = maxf(_drip_most, (lf as Figure3D).drip_now())
				var vc := world.get_viewport().get_camera_3d()
				if vc != null and (lf as Figure3D).drip_now() >= 0.0 and (lf as Figure3D).drip_now() < 1.0:
					_drip_cam = minf(_drip_cam, vc.global_position.distance_to((lf as Figure3D).bone_pos("Head")))
			if AshfordP1.jolted == 0 and since > whole_at:
				_lids_asleep = maxf(_lids_asleep, lk) if _lids_asleep >= 0.0 else lk
				_head_lying = (lf as Figure3D).bone_pos("Head").y
				if _cloth_lying < 0:
					_cloth_lying = _cloth_inside(lf as Figure3D)
			if AshfordP1.jolted > 0 and _jolt_t < 0.0:
				_jolt_t = _t
				# (his hips as drawn, frame to frame, through the start: the
				# clip's first frame threw him a third of a metre up for a frame)
				var fg3 := lf as Figure3D
				fg3._skel.skeleton_updated.connect(func() -> void:
					if _t - _jolt_t > AshfordP1.JOLT_LIE + 2.5:
						return
					var hp := fg3.bone_pos("Hips")
					# (2 December, night: his chest heaving as he sits there)
					if AshfordP1.jolt_sat and fg3.anim != null and fg3.anim.speed_scale == 0.0:
						var ch := fg3.bone_pos("Neck").y - hp.y
						_chest_lo = minf(_chest_lo, ch)
						_chest_hi = maxf(_chest_hi, ch)
						_pant_most = maxf(_pant_most, fg3.pant_now())
					if _hips_last != Vector3.INF:
						_hips_jump = maxf(_hips_jump, hp.distance_to(_hips_last))
					_hips_last = hp
					if OS.get_cmdline_user_args().has("knee") and _t - _jolt_t < AshfordP1.JOLT_LIE + AshfordP1.JOLT_TORSO_AT + 0.25:
						print("PRE-DRAWN t %.2f %s cp %.2f hips %s" % [_t - _jolt_t, fg3.anim.current_animation, fg3.anim.current_animation_position, str(hp.snapped(Vector3.ONE * 0.01))]))
			if _jolt_t >= 0.0 and AshfordP1.jolt_sat and _sat_t < 0.0:
				_sat_t = _t
				_head_sat = (lf as Figure3D).bone_pos("Head").y
			if _jolt_t >= 0.0 and _t - _jolt_t > AshfordP1.JOLT_LIE + 0.8 and _lids_woke < 0.0:
				_lids_woke = lk
			# (and the blanket clear of him as he comes up through where it lay:
			# its points inside his chest, belly or head, the most at once)
			if _jolt_t >= 0.0 and _t - _jolt_t < AshfordP1.JOLT_LIE + 1.2:
				var ci := _cloth_inside(lf as Figure3D)
				_cloth_in = maxi(_cloth_in, ci)
				_cloth_trace += " %.1f:%d" % [_t - _jolt_t - AshfordP1.JOLT_LIE, ci]
		# (16 December: a moment stood at the window with the walk his, for
		# where the room's own camera puts his head)
		if (_lesson and _walk_seen >= WALK_SETTLE) or since > 40.0:
			_finish()


var _cloth_in := 0
var _sweat_asleep := 0.0
var _sweat_sat := 0.0
var _sweat_walking := -1.0
var _drip_most := -1.0
var _drip_cam := INF
var _chest_lo := INF
var _chest_hi := -INF
var _pant_most := 0.0
var _hips_last := Vector3.INF
var _hips_jump := 0.0
var _cloth_lying := -1
var _cloth_trace := ""

func _cloth_inside(fig: Figure3D) -> int:
	var bl := InnRooms.attic(AshfordP1.village(world)).get("blanket", null) as MeshInstance3D
	if bl == null or bl.mesh == null:
		return 0
	var pts: Array = []
	for bn: String in ["Spine", "Spine1", "Spine2", "Neck", "Head"]:
		pts.append(fig.bone_pos(bn))
	var n := 0
	var xf := bl.global_transform
	var faces := bl.mesh.get_faces()
	for i in range(0, faces.size(), 3):
		var v := xf * faces[i]
		for k in pts.size() - 1:
			var a: Vector3 = pts[k]
			var b: Vector3 = pts[k + 1]
			var ab := b - a
			var u := clampf((v - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
			if v.distance_to(a + ab * u) < 0.085:
				n += 1
				break
	return n


var _lids_asleep := -1.0
var _lids_woke := -1.0
var _jolt_t := -1.0
var _sat_t := -1.0
var _head_lying := 0.0
var _head_sat := 0.0


var _knee_box := ""
var _arm_last := -9.0
var _rise_from := -1.0
var _rise_to := -1.0

func _arm_dump(t: float) -> void:
	if t - _arm_last < 0.15:
		return
	_arm_last = t
	var pf = world.player_doll
	if not (pf is Figure3D):
		return
	var fig := pf as Figure3D
	var sk := fig._skel
	var a := InnRooms.attic(AshfordP1.village(world))
	var top: float = (a.lie_at as Vector3).y + float(a.bed_top)
	var bl := a.get("blanket", null) as MeshInstance3D
	var cb := func() -> void:
		var line := "mark_wake_test: arm at %+.2f s:" % t
		for bn in ["LeftArm", "LeftForeArm", "LeftHand", "LeftHandIndex3", "LeftHandMiddle3"]:
			var i := sk.find_bone(bn)
			if i < 0:
				continue
			var p := sk.global_transform * sk.get_bone_global_pose(i).origin
			var over := "-"
			if bl != null:
				# the blanket's height over that point (its mesh as it is now)
				var lp := bl.to_local(p)
				var best := INF
				var hy := 0.0
				for v in bl.mesh.get_faces():
					var d := Vector2(v.x - lp.x, v.z - lp.z).length()
					if d < best:
						best = d
						hy = v.y
				over = ("%+.0f" % ((lp.y - hy) * 100.0)) if best < 0.06 else "off"
			line += "  %s %+.0f cm over the mattress, %s cm over the blanket;" % [bn.replace("Left", ""), (p.y - top) * 100.0, over]
		print(line)
	sk.skeleton_updated.connect(cb, CONNECT_ONE_SHOT)


## How much of him is in the picture now, head to foot: his head, hips, both
## hands and both feet each inside the screen (with a margin), as a share.
var _whole_in := -1.0
var _tent_seen := false
var _tent_most := 0.0
var _whole_misses: Array = []

func _in_picture() -> float:
	var pf = world.player_doll
	if not (pf is Figure3D) or world.cam == null:
		return 0.0
	var view := world.get_viewport().get_visible_rect().size
	var n := 0
	var bones := ["Head", "Hips", "LeftHand", "RightHand", "LeftFoot", "RightFoot", "LeftToeBase", "RightToeBase"]
	for b in bones:
		var p := (pf as Figure3D).bone_pos(b)
		if world.cam.is_position_behind(p):
			_whole_misses.append(b)
			continue
		var px := world.cam.unproject_position(p)
		if px.x > view.x * 0.03 and px.x < view.x * 0.97 and px.y > view.y * 0.05 and px.y < view.y * 0.95:
			n += 1
		else:
			_whole_misses.append(b)
	return float(n) / float(bones.size())


func _finish() -> void:
	_done = true
	var fails: Array = []
	print("mark_wake_test: the whole of him in the picture when it had drawn back: %.2f (out of it: %s)" % [_whole_in, str(_whole_misses)])
	# (where the hand got to is seen in the stills, 7b and 7c: the bones read
	# here are the clip's, before the arm's reach is put on them)
	print("mark_wake_test: his hand to his neck where the mark was: %d time(s)" % AshfordP1.hand_to_neck)
	# (2 December, Gary's "4 yes": Bram's five notes, faint, as it gets there)
	print("mark_wake_test: Bram's five notes as his hand came to his neck: %d time(s) (white_sky_motif there: %s)" % [AshfordP1.neck_motif, str(Music.has(WhiteSky.MOTIF))])
	# (19 November) how long the get-up clip took, its parts at their own pace
	if _rise_from >= 0.0:
		print("mark_wake_test: up out of bed (the clip) over %.1f s" % (_rise_to - _rise_from))
	if AshfordP1.hand_to_neck != AshfordP1.mark_wakes:
		fails.append("his hand didn't go to his neck as he woke on the mark")
	if AshfordP1.hand_to_neck > 0 and Music.has(WhiteSky.MOTIF) and AshfordP1.neck_motif != AshfordP1.hand_to_neck:
		fails.append("Bram's five notes weren't begun as his hand came to his neck")
	# (16 November, Gary: "When player puts hand to neck in bed his hand goes
	# through the bed") the blanket lifted over his arm while it's under it
	print("mark_wake_test: the blanket lifted over his arm %s, at most %.1f cm" % [str(_tent_seen), _tent_most * 100.0])
	if world.player_doll is Figure3D:
		# (18 November: his arm's thickness, sleeve and all, off his own model)
		var rr: Array = BlanketTent.radii_of(world.player_doll as Figure3D, "left")
		print("mark_wake_test: his arm as the blanket takes it: upper arm %.1f cm, forearm %.1f cm, hand %.1f cm from the bone (it was 5.0, 4.2, 3.6)" % [float(rr[0]) * 100.0, float(rr[1]) * 100.0, float(rr[2]) * 100.0])
	if not _tent_seen and AshfordP1.lift_blanket and not AshfordP1.jolt_wake:
		fails.append("the blanket wasn't lifted over his arm as his hand went to his neck")
	# (2 December, night) his eyes shut asleep, and the start he wakes with
	print("mark_wake_test: his eyes asleep: lids %.2f (1 shut); woke with a start %d time(s), sat bolt upright %.2f s after the start (his head up %.0f cm), his eyes then %.2f" % [
		_lids_asleep, AshfordP1.jolted, (_sat_t - _jolt_t - AshfordP1.JOLT_LIE) if _sat_t >= 0.0 else -1.0, (_head_sat - _head_lying) * 100.0, _lids_woke])
	if AshfordP1.eyes_shut_asleep and world.player_doll is Figure3D and (world.player_doll as Figure3D).has_lids() and _lids_asleep < 0.99:
		fails.append("his eyes weren't shut as he lay asleep (lids %.2f)" % _lids_asleep)
	print("mark_wake_test: the blanket's points inside his body as he came up: %d at most (lying still: %d); by time from the start:%s" % [_cloth_in, _cloth_lying, _cloth_trace])
	print("mark_wake_test: his hips moved at most %.1f cm in a frame as he started up; stood, he rubbed his neck %d time(s); the gasp %d time(s) (hero_gasp there: %s)" % [_hips_jump * 100.0, AshfordP1.rubbed, AshfordP1.gasped, str(Sfx.has_file(AshfordP1.JOLT_GASP))])
	print("mark_wake_test: sat holding his neck, he breathed hard at most %.2f; his neck rose and fell %.1f cm over his hips" % [_pant_most, (_chest_hi - _chest_lo) * 100.0 if _chest_hi > -INF else -1.0])
	if AshfordP1.jolt_wake and (_pant_most < 0.5 or _chest_hi - _chest_lo < 0.008):
		fails.append("he sat stock still holding his neck (breathing %.2f, his chest moved %.1f cm)" % [_pant_most, (_chest_hi - _chest_lo) * 100.0])
	print("mark_wake_test: over to the window %d time(s)" % AshfordP1.at_window)
	# (16 December, Gary: "When player is standing at window you can't see his head")
	if not _win_last.is_empty():
		var cr: Vector2 = _win_last.crown
		var ch: Vector2 = _win_last.chin
		var shape := get_viewport().get_visible_rect().size
		print("mark_wake_test: stood at the window (%d frames, the picture %.2f to 1): the top of his head %.0f%% down the picture, his chin %.0f%% (the film's bar ends at %.0f%%); across it %.0f%%; the camera %.2f m from his head" % [
			_win_frames, shape.x / maxf(shape.y, 1.0), cr.y * 100.0, ch.y * 100.0, float(_win_last.bar) * 100.0, float((_win_last.side as Vector2).x) * 100.0, float(_win_last.dist)])
		# (his head is about a ninth of the picture's height across: all of it in)
		var hw := 0.06 * shape.y / maxf(shape.x, 1.0) * 1.2
		if AshfordP1.to_window and (cr.y < float(_win_last.bar) + 0.02 or ch.y > 0.6 or cr.x < hw + 0.03 or cr.x > 1.0 - hw - 0.03):
			fails.append("stood at the window his head isn't in the picture (its top %.0f%% down it, the bar to %.0f%%; across %.0f%%)" % [cr.y * 100.0, float(_win_last.bar) * 100.0, cr.x * 100.0])
	if _walk_seen > 0.0:
		print("mark_wake_test: the walk his, still stood at the window %.1f s: the top of his head %.0f%% down the picture (under 0: off the top of it), %.0f%% across; the room's camera %.2f m from him" % [
			_walk_seen, _walk_crown.y * 100.0, _walk_crown.x * 100.0, _walk_dist])
		if _walk_behind or _walk_crown.y < 0.04 or _walk_crown.x < 0.04 or _walk_crown.x > 0.96:
			fails.append("with the walk his, stood at the window, his head is out of the picture (its top %.0f%% down it, %.0f%% across, the camera %.2f m off)" % [_walk_crown.y * 100.0, _walk_crown.x * 100.0, _walk_dist])
	print("mark_wake_test: sweat %.2f asleep, %.2f sat up, %.2f as he set off walking" % [_sweat_asleep, _sweat_sat, _sweat_walking])
	print("mark_wake_test: a drop down his face %d time(s), %.2f of the way down; the camera %.2f m off his head as it ran" % [AshfordP1.dripped, _drip_most, _drip_cam])
	if AshfordP1.jolt_wake and AshfordP1.sweats and AshfordP1.drips and (AshfordP1.dripped != 1 or _drip_most < 0.95 or _drip_cam > 1.3):
		fails.append("the drop of sweat didn't run down his face where it was seen (%d, %.2f, camera %.2f m)" % [AshfordP1.dripped, _drip_most, _drip_cam])
	if AshfordP1.jolt_wake and AshfordP1.sweats and (_sweat_asleep < 0.3 or _sweat_sat < 0.8 or _sweat_walking < 0.0 or _sweat_walking > 0.6):
		fails.append("the sweat wasn't on him as it should be (asleep %.2f, sat %.2f, walking %.2f)" % [_sweat_asleep, _sweat_sat, _sweat_walking])
	if AshfordP1.jolt_wake and AshfordP1.to_window and AshfordP1.at_window != 1:
		fails.append("he didn't go over to the window once he was up (%d)" % AshfordP1.at_window)
	if AshfordP1.jolt_wake and AshfordP1.rubbed != 1:
		fails.append("he didn't rub his neck once he was up (%d)" % AshfordP1.rubbed)
	if AshfordP1.jolt_wake:
		if _hips_jump > 0.09:
			fails.append("his body jumped %.0f cm in a frame as he started up" % (_hips_jump * 100.0))
		if _cloth_in > maxi(_cloth_lying, 0) + 24:
			fails.append("he came up through the blanket (%d of its points inside him at once)" % _cloth_in)
		if AshfordP1.jolted != 1:
			fails.append("he didn't wake with a start (%d)" % AshfordP1.jolted)
		elif _sat_t < 0.0:
			fails.append("he never sat bolt upright")
		elif _sat_t - _jolt_t - AshfordP1.JOLT_LIE - AshfordP1.JOLT_TORSO_AT > 0.6:
			fails.append("he took %.2f s to sit up once he'd started: not a start" % (_sat_t - _jolt_t - AshfordP1.JOLT_LIE - AshfordP1.JOLT_TORSO_AT))
		if _head_sat - _head_lying < 0.3:
			fails.append("his head came up only %.0f cm as he started up" % ((_head_sat - _head_lying) * 100.0))
		if _lids_woke > 0.05:
			fails.append("his eyes didn't open as he woke (lids %.2f)" % _lids_woke)
	if _whole_in < 0.99:
		fails.append("the camera didn't draw back to all of him (%.2f in the picture; out: %s)" % [_whole_in, str(_whole_misses)])
	if not _held_seen:
		fails.append("the mark never came up on the black")
	if not _held_gone:
		fails.append("the held mark was never let go")
	if not _title:
		fails.append("the title wasn't shown")
	if not _no_button_ok:
		fails.append("a Skip button on the memory before the Prologue had been finished")
	if _button and not _button_seen:
		fails.append("no Skip button to hold on the memory, with the Prologue finished")
	Game.settings["prologue_finished"] = false
	Game.save_settings()
	if AshfordP1.mark_wakes != 1:
		fails.append("the attic opened on the mark %d times" % AshfordP1.mark_wakes)
	print("mark_wake_test: his mark came up %.3f of the screen from the held one, and wandered at most %.3f from it while the close shot held (the camera moved %.1f cm, the mark %.1f cm, his body %.1f cm)" % [_off, _wander, _w_cam * 100.0, _w_mark * 100.0, _w_body * 100.0])
	if _off < 0.0 or _off > 0.02:
		fails.append("his own mark was %.3f of the screen from the held one" % _off)
	print("mark_wake_test: seen through his collar and the pillow, his mark was at most %.0f degrees off square to the camera" % _through_off)
	if AshfordP1.mark_out_first and _through_off > 30.0:
		fails.append("his mark was drawn through what lies over it with the camera %.0f degrees off its face (it slides onto his jaw)" % _through_off)
	if _wander > 0.04:
		fails.append("his mark wandered %.3f of the screen while the close shot held" % _wander)
	if _size_k < 0.8 or _size_k > 1.2:
		fails.append("his own mark was %.2f of the held one's size" % _size_k)
	var a := InnRooms.attic(AshfordP1.village(world))
	var wide: Vector3 = (a.root as Node3D).to_global(Vector3(2.45, 1.6, 1.3))
	var cam_off := world.cam.global_position.distance_to(wide)
	if not _lesson:
		fails.append("he never got up to be walked to the washbasin")
	print("mark_wake_test: the held mark at (%.2f, %.2f), %.2f of the screen tall; his own %.3f of the screen from it, %.2f of its size; the walk his at the washbasin's lesson %s, %.1f s after the attic came up (the camera %.1f m from the bed's shot by then)" % [
		_held_at.x, _held_at.y, _held_size, _off, _size_k, str(_lesson), _t - _wake_t, cam_off])
	if _bc != null:
		print(_bc.summary())
	if fails.is_empty():
		print("mark_wake_test: PASS")
	else:
		for f in fails:
			print("mark_wake_test: FAIL: ", f)
	get_tree().quit(0 if fails.is_empty() else 1)

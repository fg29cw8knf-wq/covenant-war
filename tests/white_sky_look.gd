extends Node
## Stills of the Night of the White Sky's look, without playing it (14
## November, Gary: "make the bram bit at the beginning look visually better
## and smoother - I want best looking graphics and scenery"): the walk under
## the night sky, the same with the sky torn, half way to the crater, a wide
## view of the Shardlands, the rim and the bowl. A handful of frames, so a
## change to the set (ShardSet, WhiteSky._build_set) can be looked at in a
## couple of minutes on a machine with no graphics card.
##
##   VK_ICD_FILENAMES=<lvp_icd.json> xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver vulkan \
##       --rendering-method forward_plus --resolution 1280x720 --fixed-fps 10 --path . \
##       res://tests/white_sky_look.tscn -- <dir> [night open torn mid wide back rim bowl held flash eyes close demand out fight] [-- --phone]
##
## (The second pass of 14 November: "open" the opening's wide shot, as it
## begins, on its way down and nearly home; "flash" the lightning behind the
## rim with the hunter black against it; "eyes" the pack's eyes open along
## the rim; "close" Bram near, his coat in a gust and the snow on him.
## "demand" (the same evening): the child picked up, then the hunter's arm
## put out for it, the mark's light and him turning it away, and the lead-in
## to the duel: its cards, his, and the Circle drawn in the snow. Slow: the
## pick-up is played.)
##
## (15 November) "fight": the three flashes of the fight before "The end of
## the duel", two stills of each. "out": the walk out after the Last Page
## (first light, the small hand taking its card and his line over it, the
## hunter watching and gone, the mark's light, the mark held on black,
## Morrowen's line and the title). Both play the pick-up first and draw only
## the frames they keep; five to seven minutes each. "hand" (not one of
## "all"): "out" as far as the hand going back down with its card.
##
## "drift" (29 November; not one of "all"): the great crystal nearest the
## crater, the drift at its foot from across the wind and from its lee, and
## the snow streaming off its point, close and from further off.
##
## `flat` (18 November): without the set's baked light (BakedLight), to set
## beside the same still with it.
##
## "first handonly" (2 December): first light as far as his hand and its
## mark, with what the camera sees of them measured at each still (how square
## the back of his hand and the mark are to it, how far his wrist is bent
## and rolled): for Gary's "When we see the mark on Bram's hand it's
## deformed". WhiteSky.old_look = true for the before.
##
## With no names, all of them. `-- --phone` (Gfx) draws the phone's Smooth
## picture; `-- --best` a Mac's "Best picture" (Gfx.Best); `-- --rebuild` a
## Mac's picture at two-thirds size, rebuilt (Gfx.Guard, 18 November);
## `--rendering-driver opengl3 --rendering-method gl_compatibility` the phone
## link's.

var out := "/tmp/ws_look"
var m: WhiteSky
var _peek := false
var _pos := Vector3.ZERO
var _look := Vector3.ZERO
var _fov := 50.0
var _n := 0
var _blow := false
var _tt := 0.0   # the "out" view's clock (a lambda keeps a copy of a local, not the local)
const ALL := ["night", "open", "torn", "mid", "wide", "back", "rim", "bowl", "held", "flash", "eyes", "close", "demand", "out", "fight"]
const DrawHold = preload("res://tests/draw_hold.gd")


func _ready() -> void:
	process_priority = 100   # (after WhiteSky's own camera)
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		out = a[0]
	DirAccess.make_dir_recursive_absolute(out)
	get_window().size = Vector2i(1280, 720)
	get_tree().root.theme = UITheme.make()
	Game.settings["seen_white_sky"] = false
	# (`-- --best`: a Mac's "Best picture", Gfx.Best, to set beside the same still without)
	Game.settings["best_picture"] = "--best" in OS.get_cmdline_user_args()
	Gfx.setup(get_tree())
	# (`flat`: no baked light on the set, the before beside BakedLight's after)
	BakedLight.enabled = not ("flat" in OS.get_cmdline_user_args())
	# (`-- --rebuild`: the 3D at two-thirds size and rebuilt, as a Mac's
	# frame-rate guard brings a smaller picture back up since 18 November;
	# here the engine uses FSR 2 where a Mac uses MetalFX)
	if "--rebuild" in OS.get_cmdline_user_args():
		Gfx.Guard.force_rebuild = true
		Gfx.Guard.step = 3
		Gfx.Guard._apply_all()
	WhiteSky.flat_mark = "flatmark" in OS.get_cmdline_user_args()
	# (30 November) `lining`: the child's bundle with the copy inside it
	# (WhiteSky.fill_cracks, off since Gary's closed bundle)
	WhiteSky.fill_cracks = "lining" in OS.get_cmdline_user_args()
	m = WhiteSky.new()
	m.prep_early = false
	add_child(m)
	_run.call_deferred()


func _process(_d: float) -> void:
	if _blow and m != null:
		m._gust_k = 1.0   # (a gust held at its height for a still)
	if _peek and m != null and m._cam != null:
		m._cam_mode = "peek"
		m._cam_pos = _pos
		m._cam_look = _look
		m._cam.fov = _fov
		m._apply_cam()


func _at(pos: Vector3, look: Vector3, fov := 50.0) -> void:
	_peek = true
	_pos = pos
	_look = look
	_fov = fov


func _shot(nm: String, settle := 8) -> void:
	for k in settle:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_n += 1
	get_viewport().get_texture().get_image().save_png(out.path_join("%02d_%s.png" % [_n, nm]))
	print("white_sky_look: ", nm)


## Bram stood at (x, z) facing the crater, and the walk's camera behind him.
func _stand(x: float, z: float) -> void:
	var p := Vector3(x, WhiteSky.height(x, z), z)
	m._flat = Vector3(x, 0, z)
	m._bram.position = p
	var f := (WhiteSky.CRATER - p)
	f.y = 0.0
	f = f.normalized()
	WhiteSky._face(m._bram, f)
	if m._bram is Figure3D:
		(m._bram as Figure3D).snap_face(f)
	var r := -f.cross(Vector3.UP)
	_at(p - f * 3.0 - r * 0.75 + Vector3(0, 1.85, 0), p + f * 7.0 + Vector3(0, 1.35, 0))


## The sky torn (WhiteSky.tear_now), and the Sigils coming down.
func _tear() -> void:
	m.tear_now()
	m._rain_cards(true)


func _run() -> void:
	var names: Array = Array(OS.get_cmdline_user_args()).slice(1).filter(func(a): return ALL.has(String(a)) or String(a) == "hand" or String(a) == "first" or String(a) == "mark" or String(a) == "drift" or String(a) == "pages")
	if names.is_empty():
		names = ALL.duplicate()
	await get_tree().process_frame
	m._ov = m._own_overlay()
	m._black.modulate.a = 0.0
	m._cam_mode = "peek"
	var c := WhiteSky.CRATER
	if names.has("night"):
		_stand(0.0, -2.0)
		await _shot("night", 30)
	if OS.get_cmdline_user_args().has("cloak"):
		# (18 November, Gary's yes: the hooded figure's cloak in the wind.)
		# Stood in the open by the walk's start, seen from beside it and
		# from in front: hanging still, in the rim's wind, in a gust, two
		# moments of each.
		var hp := Vector3(1.5, WhiteSky.height(1.5, -6.0), -6.0)
		_stand(0.0, 6.0)
		var was_weather := m._weather
		m._weather = null   # (so the walk doesn't set its wind over the still's)
		m._hunter.position = hp
		m._hunter.visible = true
		m._hunter._set_fade(1.0)
		var sc := m._hunter.scale.y
		for view in [["side", hp + Vector3(5.2, 1.5 * sc, 0.6), 30.0], ["front", hp + Vector3(0.8, 1.3 * sc, 5.6), 30.0]]:
			_at(view[1], hp + Vector3(0, 1.15 * sc, 0), view[2])
			for wk in [[0.0, "still"], [WhiteSky.HUNTER_WIND, "rim"], [1.25, "gust"]]:
				m._hunter.wind(float(wk[0]))
				await _shot("cloak_%s_%s_a" % [view[0], wk[1]], 6)
				if float(wk[0]) > 0.0:
					await _shot("cloak_%s_%s_b" % [view[0], wk[1]], 3)
		m._hunter.visible = false
		m._weather = was_weather
	if OS.get_cmdline_user_args().has("frost"):
		# (18 November, Gary's yes: a puff of frost off a crystal he brushes.)
		# Stood against the tall crystal nearest the walk's start, pushed at
		# it (WhiteSky._brush_ice), and three stills as the puff goes.
		var best: Array = []
		var bd := INF
		for ic: Array in m._ice:
			var a3: Vector3 = ic[8]
			var b3: Vector3 = ic[9]
			var d := Vector2(float(ic[5]), float(ic[6]) + 2.0).length()
			if b3.y - a3.y > 1.9 and float(ic[10]) > 0.25 and d < bd and d > 4.0:
				bd = d
				best = ic
		if not best.is_empty():
			var mid := Vector3(float(best[5]), 0.0, float(best[6]))
			var side := Vector3(-mid.x, 0.0, -2.0 - mid.z).normalized()
			var stood := mid + side * (float(best[4]) + 0.004)
			_stand(stood.x, stood.z)
			var bp := m._bram.position
			WhiteSky._face(m._bram, side.cross(Vector3.UP))
			if m._bram is Figure3D:
				(m._bram as Figure3D).snap_face(side.cross(Vector3.UP))
			_at(bp + side * 2.3 + side.cross(Vector3.UP) * 1.5 + Vector3(0, 1.35, 0), bp - side * 0.2 + Vector3(0, 1.05, 0), 42.0)
			await _shot("frost_0_before", 12)
			for k in 3:
				m._frost_wait = 0.0
				m._brush_ice(Vector3(stood.x, 0, stood.z) - side * 0.05, Vector3(stood.x, 0, stood.z), 0.0)
				await _shot("frost_%d" % (k + 1), 2 + k)
			print("white_sky_look: frost puffs ", m.frost_puffs, " at ", m.frost_at.snappedf(0.01), " him ", bp.snappedf(0.01))
	if names.has("open"):
		# the opening's wide shot (WhiteSky._open_k: 1, on its way, nearly home)
		_stand(0.0, -2.0)
		var op := m._bram.position
		var roam_pos := op + Vector3(0.75, 1.85, 3.0)
		var roam_look := op + Vector3(0.0, 1.35, -7.0)
		for k: float in [1.0, 0.62, 0.3]:
			var e := smoothstep(0.0, 1.0, k)
			_at(roam_pos.lerp(op + WhiteSky.OPEN_FROM, e), roam_look.lerp(op + WhiteSky.OPEN_LOOK, e), lerpf(50.0, WhiteSky.OPEN_LENS, e))
			await _shot("open_%03d" % int(k * 100.0), 20)
	_tear()
	if names.has("torn"):
		_stand(0.0, -2.0)
		await _shot("torn", 30)
	if names.has("mid"):
		_stand(1.5, -15.0)
		# (prints, as if someone had walked across ahead of him: the walk's
		# camera keeps his own behind it)
		for i in 12:
			var x := -1.5 + 0.7 * i
			var z := -19.0 + (0.11 if i % 2 == 0 else -0.11) - 0.12 * i
			m._prints.step(Vector3(x, WhiteSky.height(x, z), z), Vector3.UP, Vector3(1, 0, -0.17))
		await _shot("mid", 20)
	if names.has("wide"):
		_stand(-6.0, -9.0)
		_at(Vector3(-16.0, 4.5, 6.0), c + Vector3(0, 6.0, 0), 58.0)
		await _shot("wide", 12)
	if names.has("drift"):
		# (29 November, Gary's yes to snow piled at the crystals' feet and
		# blowing off their points) the great crystal nearest the crater,
		# its drift from across the wind and from its lee, and its plume
		var sd: Array = m._spindrift
		if not sd.is_empty():
			var tip: Vector3 = (sd[0] as Node3D).global_position
			var foot := Vector3(tip.x, WhiteSky.height(tip.x, tip.z), tip.z)
			var w := Vector3(ShardSet.WIND.x, 0.0, ShardSet.WIND.z).normalized()
			var acr := w.cross(Vector3.UP)
			_stand(foot.x + acr.x * 9.0, foot.z + acr.z * 9.0)
			_at(foot + acr * 11.0 - w * 3.0 + Vector3(0, 1.8, 0), foot + w * 2.0 + Vector3(0, 0.6, 0), 50.0)
			await _shot("drift_across", 20)
			_at(foot + w * 14.0 + acr * 3.0 + Vector3(0, 2.4, 0), foot + Vector3(0, 0.8, 0), 50.0)
			await _shot("drift_lee", 12)
			var hgt2 := tip.y - foot.y
			_at(foot + acr * (hgt2 * 1.3) + Vector3(0, hgt2 * 0.45, 0), foot + w * (hgt2 * 0.25) + Vector3(0, hgt2 * 0.75, 0), 55.0)
			await _shot("drift_plume", 12)
			_at(foot + acr * (hgt2 * 2.6) - w * (hgt2 * 0.6) + Vector3(0, hgt2 * 0.5, 0), foot + w * (hgt2 * 0.5) + Vector3(0, hgt2 * 0.8, 0), 55.0)
			await _shot("drift_plume_far", 12)
			var sp := sd[0] as GPUParticles3D
			print("white_sky_look: plume at %s, speed %.2f, amount %.2f, %d wisps, %.1f s" % [str(tip.snappedf(0.1)), sp.speed_scale, sp.amount_ratio, sp.amount, sp.lifetime])
	if names.has("back"):
		# looking back the way he came, along the light: the drifts lit square on
		_stand(0.0, -12.0)
		_at(Vector3(2.0, 1.7, -22.0), Vector3(0.0, 1.0, -6.0), 46.0)
		await _shot("back", 12)
	if names.has("rim"):
		var b := c + Vector3(0, 0, WhiteSky.RIM_AT)
		_stand(b.x, b.z)
		var ad := Vector3.FORWARD
		var rt := ad.cross(Vector3.UP)
		m._child_beacon(true)
		m._shaft_k = 0.0
		_at(m._bram.position - ad * 2.6 + rt * 1.3 + Vector3(0, 3.4, 0), m._baby.position + Vector3(0, 0.3, 0), 44.0)
		await _shot("rim", 14)
	if names.has("mark"):
		# (24 November, Gary: "the baby's sigil is floating above him rather
		# then on him") the child's mark close to, from low beside it and from
		# over it; `flatmark` the square it was, for the before
		m._bram.position = c + Vector3(6.0, 0.0, 6.0)
		m._bram.position.y = WhiteSky.height(m._bram.position.x, m._bram.position.z)
		m._child_beacon(false)
		m._shaft_k = 0.0
		var bp: Vector3 = m._baby.global_position
		var bx: Vector3 = m._baby.global_basis.x.normalized()
		var bz: Vector3 = m._baby.global_basis.z.normalized()
		var mz: float = WhiteSky.MARK_Z if WhiteSky.flat_mark else WhiteSky.mark_at.y
		var mx: float = 0.0 if WhiteSky.flat_mark else WhiteSky.mark_at.x
		var on := bp + bz * mz + bx * mx + Vector3(0, 0.1, 0)
		# (its light turned down for the stills: at its own strength the wool is burnt out white)
		m._crater_light.light_energy = 0.5
		var glow := m._baby.get_node_or_null("MarkGlow") as OmniLight3D
		if glow != null:
			glow.light_energy = 0.15
		_at(on + bx * 0.42 + Vector3(0, 0.035, 0), on, 30.0)
		await _shot("mark_side", 10)
		_at(on - bz * 0.4 + Vector3(0, 0.06, 0), on, 30.0)
		await _shot("mark_head_end", 10)
		_at(on + bx * 0.22 - bz * 0.18 + Vector3(0, 0.34, 0), on, 30.0)
		await _shot("mark_over", 10)
		_at(on + Vector3(0, 0.5, 0.001), on, 30.0)
		await _shot("mark_above", 10)
		print("white_sky_look: the mark laid at (%.3f, %.3f) of the bundle, %.1f to %.1f mm over the wool" % [WhiteSky.mark_at.x, WhiteSky.mark_at.y, WhiteSky.mark_gap.x * 1000.0, WhiteSky.mark_gap.y * 1000.0])
	if names.has("bowl"):
		var kd := m._kneel_dir(Vector3.FORWARD)
		var bottom := m._kneel_spot(kd)
		m._bram.position = bottom
		if m._bram is Figure3D:
			(m._bram as Figure3D).snap_face(kd)
		m._child_beacon(true)
		m._shaft_k = 0.0
		_at(WhiteSky.lift_cam(bottom, kd), m._baby.position + Vector3(0, 0.2, 0), 40.0)
		await _shot("bowl", 14)
		# (`bowlwhy`: the same, with one thing at a time taken away, to find
		# what lights the pale sheet on its floor)
		if "bowlwhy" in OS.get_cmdline_user_args():
			for gr in [0.2, 0.12]:
				m._ground_mat.set_shader_parameter("glass_rough", gr)
				await _shot("bowl_rough%02d" % int(gr * 100), 10)
			m._ground_mat.set_shader_parameter("glass_rough", 0.05)
	if names.has("held"):
		# the hush before the hunter: wide and low behind him in the bowl
		var kd2 := m._kneel_dir(Vector3.FORWARD)
		var bottom2 := m._kneel_spot(kd2)
		m._bram.position = bottom2
		m._shaft_k = 0.0
		m._child_beacon(false)
		m._crater_k = 0.32
		var rt2 := kd2.cross(Vector3.UP)
		var rim := c + kd2 * WhiteSky.RIM_AT
		var rim_look := Vector3(rim.x, WhiteSky.height(rim.x, rim.z) + 1.1, rim.z)
		var w0 := bottom2 - kd2 * 6.2 + rt2 * 2.2 + Vector3(0, 0.9, 0)
		w0.y = maxf(w0.y, WhiteSky.height(w0.x, w0.z) + 0.4)
		_at(w0, bottom2 + kd2 * 1.4 + Vector3(0, 1.9, 0), 46.0)
		await _shot("held", 14)
	if names.has("pages"):
		# (6 December) Orlanthe's pages close against the torn night: as
		# they were (`PageSwirl.pages_glow` false) and as they are
		_tear()
		var at := c + Vector3(0.0, 0.0, 8.0)
		at.y = WhiteSky.height(at.x, at.z)
		for glow_on in [false, true]:
			WhiteSky.PageSwirl.pages_glow = glow_on
			var ps := WhiteSky.PageSwirl.new()
			ps.mode = "fall"
			ps.centre = at + Vector3(0, 0, -3.0)
			ps.radius = 2.2
			ps.top = 5.0
			ps.n = 24
			ps.col = WhiteSky.PAGE_PAPER
			m._set.add_child(ps)
			_at(at + Vector3(0, 1.7, 0), at + Vector3(0, 3.2, -6.0), 50.0)
			await _shot("pages_glow" if glow_on else "pages_before", 12)
			ps.queue_free()
		WhiteSky.PageSwirl.pages_glow = true
	if names.has("flash") or names.has("eyes"):
		var kd3 := m._kneel_dir(Vector3.FORWARD)
		var bottom3 := m._kneel_spot(kd3)
		m._ad = kd3
		m._bram.position = bottom3
		if m._bram is Figure3D:
			(m._bram as Figure3D).snap_face(kd3)
		m._shaft_k = 0.0
		m._child_beacon(false)
		m._crater_k = 0.32
		m._baby.visible = false   # (in his coat by now)
		var rt3 := kd3.cross(Vector3.UP)
		var rim3 := c + kd3 * WhiteSky.RIM_AT
		if names.has("flash"):
			# the lightning behind the rim, the hunter black against it (held
			# at its brightest for the still: WhiteSky._rim_flash)
			var w3 := bottom3 - kd3 * 5.6 + rt3 * 2.0 + Vector3(0, 1.0, 0)
			w3.y = maxf(w3.y, WhiteSky.height(w3.x, w3.z) + 0.4)
			_at(w3, bottom3 + kd3 * 1.8 + Vector3(0, 2.0, 0), 46.0)
			var form := rim3 + kd3 * WhiteSky.RIM_BACK
			form.y = WhiteSky.height(form.x, form.z)
			await _shot("flash_before", 14)
			m._cam_pos = w3   # (the bolt falls behind it as this camera sees it)
			m._rim_flash_on(form)
			m._rim_bolt.secs = 9.0
			m._rim_light(1.0)
			await _shot("flash", 1)
			m._rim_light(0.0)
			m._rim_bolt.queue_free()
			m._rim_sheet.queue_free()
			# (18 November, Gary: "the hooded figure appears then disappears
			# then reappears again": it stays where the lightning showed it.
			# The same wide shot once the flash has died, the cold light just
			# finding it; then the close shot, the light up on it. "gone" hides
			# it after the flash, as it was, for the before.)
			if "gone" in OS.get_cmdline_user_args():
				m._hunter.visible = false
			else:
				m._hunter_cold_light()
				m._hunter_light.light_energy = WhiteSky.RIM_LIGHT * WhiteSky.RIM_STAYS
			await _shot("flash_after_in_the_dark", 6)
			if not ("gone" in OS.get_cmdline_user_args()):
				m._hunter_light.light_energy = WhiteSky.RIM_LIGHT
				_at(bottom3 - kd3 * 2.6 + rt3 * 0.6 + Vector3(0, 1.0, 0), form + Vector3(0, 1.8, 0), WhiteSky.RIM_LENS)
				await _shot("flash_then_close", 6)
				m._hunter_light.light_energy = 0.0
			m._hunter.visible = false
		if names.has("eyes"):
			# the pack's eyes along the rim (the memory's own camera for it)
			m._hunter.position = Vector3(rim3.x, WhiteSky.height(rim3.x, rim3.z), rim3.z)
			m._hunter.look_at_dir(m._bram.position - m._hunter.position)
			m._hunter.visible = true
			m._hunter._set_fade(1.0)
			_peek = false
			m._rim_pack(rim3, bottom3, rt3)
			await _shot("eyes", 44)
			m._hunter.visible = false
		m._baby.visible = true
	if names.has("close"):
		# him, near: from behind, from his side and from over his shoulder (his
		# coat and hair in the wind, the snow lying on him)
		if m._weather != null:
			m._snow_on = 0.5   # (about what's on him by the crater)
			m._weather.set_shader_parameter("snow_k", 0.5)
		_stand(1.5, -15.0)
		var bp := m._bram.position
		var fw := (WhiteSky.CRATER - bp)
		fw.y = 0.0
		fw = fw.normalized()
		var sd := -fw.cross(Vector3.UP)
		_at(bp - fw * 2.3 + Vector3(0, 1.3, 0), bp + Vector3(0, 1.05, 0), 44.0)
		await _shot("close_behind", 24)
		_at(bp + sd * 2.4 - fw * 0.5 + Vector3(0, 1.3, 0), bp + Vector3(0, 1.05, 0), 44.0)
		await _shot("close_side", 10)
		# (and in a gust: WhiteSky._weather_step takes his coat's wind up with it)
		_blow = true
		await _shot("close_side_gust", 16)
		_at(bp - fw * 2.3 + Vector3(0, 1.3, 0), bp + Vector3(0, 1.05, 0), 44.0)
		await _shot("close_behind_gust", 8)
		_blow = false
		_at(bp - fw * 1.1 - sd * 0.5 + Vector3(0, 1.95, 0), bp + Vector3(0, 1.5, 0), 40.0)
		await _shot("close_shoulder", 10)
		# (and at its most, as after a long wander)
		if m._weather != null:
			m._weather.set_shader_parameter("snow_k", WhiteSky.SNOW_ON_MAX)
		await _shot("close_shoulder_most", 6)
		_at(bp - fw * 2.3 + Vector3(0, 1.3, 0), bp + Vector3(0, 1.05, 0), 44.0)
		await _shot("close_behind_most", 6)
	if names.has("demand"):
		# the child picked up and tucked in his coat, as the memory does it
		var kd4 := m._kneel_dir(Vector3.FORWARD)
		var bottom4 := m._kneel_spot(kd4)
		m._ad = kd4
		m._bottom = bottom4
		m._bram.position = bottom4
		if m._bram is Figure3D:
			(m._bram as Figure3D).snap_face(kd4)
		m._shaft_k = 0.0
		m._child_beacon(false)
		m._crater_k = 0.32
		m._raining = false
		_peek = false
		var rt4 := kd4.cross(Vector3.UP)
		m._shot(bottom4 - kd4 * 1.9 + rt4 * 1.45 + Vector3(0, 1.15, 0), m._baby.position + Vector3(0, 0.2, 0), 40.0)
		await m._lift_child()
		m._tuck()
		for k in 14:
			await get_tree().process_frame
		# the hunter on the rim, looking down at him
		var rim4 := c + kd4 * WhiteSky.RIM_AT
		rim4.y = WhiteSky.height(rim4.x, rim4.z)
		m._hunter.position = rim4
		m._hunter.look_at_dir(m._bram.position - rim4)
		m._hunter.visible = true
		m._hunter._set_fade(1.0)
		var lamp := OmniLight3D.new()
		lamp.light_color = Color(0.72, 0.8, 1.0)
		lamp.light_energy = WhiteSky.RIM_LIGHT
		lamp.omni_range = 4.5
		lamp.position = Vector3(0.0, 2.0, 1.6)
		m._hunter.add_child(lamp)
		if m._bram is Figure3D:
			(m._bram as Figure3D).eyes_on(rim4 + Vector3(0, 2.0, 0))
		m._shot(bottom4 - kd4 * 2.0 + rt4 * 0.45 + Vector3(0, 1.2, 0), rim4 + Vector3(0, 1.9, 0), WhiteSky.RIM_LENS)
		await _shot("demand_0_before", 8)
		m._the_demand(rim4, bottom4, rt4)
		await _shot("demand_1_arm_coming", 13)
		await _shot("demand_1_arm_out", 9)
		await _shot("demand_2_the_mark", 12)
		await _shot("demand_3_turned_away", 22)
		for k in 6:
			await get_tree().process_frame
		m._to_the_duel(rim4, bottom4, rt4)
		await _shot("lead_1_its_cards", 10)
		await _shot("lead_2_his_cards", 12)
		await _shot("lead_3_the_circle", 12)
		await _shot("lead_4_closed", 14)
	if names.has("out"):
		await _out_view(c)
	elif names.has("hand"):
		await _out_view(c, true)   # (the walk out as far as the small hand has taken its card)
	elif names.has("first"):
		await _out_view(c, false, true)   # (first light alone, him left standing: his hand, the page, and out)
	if names.has("fight"):
		await _fight_view()
	print("WHITE SKY LOOK: done in ", out)
	get_tree().quit()


## His right hand as the skeleton has just been posed (first light: a bone
## asked after between frames is where its clip has it): how far the back of
## his hand is turned from square on to the camera, how far the hand is bent
## at the wrist off his forearm's line and rolled about it, and where his
## mark lies and how square it is to the camera (degrees, cm).
var _hand_now := ""

func _measure_hand() -> void:
	if m == null or not (m._bram is Figure3D) or m._cam == null:
		return
	var fig := m._bram as Figure3D
	var sk := fig._skel
	var h := sk.find_bone("RightHand")
	var fa := sk.find_bone("RightForeArm")
	if h < 0 or fa < 0:
		return
	var pf := fig.palm_frame("right")
	var cam := m._cam.global_position
	var to_cam := (cam - pf.origin).normalized()
	var back := -pf.basis.y.normalized()
	var xf := sk.global_transform
	var wrist := xf * sk.get_bone_global_pose(h).origin
	var elbow := xf * sk.get_bone_global_pose(fa).origin
	var fore := (wrist - elbow).normalized()
	var bend := rad_to_deg(fore.angle_to(pf.basis.z.normalized()))
	# (the hand's roll off the forearm's own: the forearm bone's "across" against the hand's)
	var fq := (xf.basis * sk.get_bone_global_pose(fa).basis).orthonormalized() * sk.get_bone_global_rest(fa).basis.orthonormalized().inverse()
	var hq := (xf.basis * sk.get_bone_global_pose(h).basis).orthonormalized() * sk.get_bone_global_rest(h).basis.orthonormalized().inverse()
	var rel := (fq.inverse() * hq).get_rotation_quaternion()
	var roll := rad_to_deg(Figure3D._twist_about(rel, (fq.inverse() * fore).normalized()))
	var s := "back of hand %.0f deg off the camera, wrist bent %.0f, rolled %.0f" % [rad_to_deg(back.angle_to(to_cam)), bend, roll]
	var own := fig.global_basis.orthonormalized() * Basis(Vector3.UP, fig._yaw)
	s += "; forearm %s, palm %s (his own frame)" % [str((own.inverse() * fore).snapped(Vector3.ONE * 0.01)), str((own.inverse() * pf.basis.y.normalized()).snapped(Vector3.ONE * 0.01))]
	if fig._palms.has("right"):
		s += ", asked %s" % str((own.inverse() * (fig._palms["right"][0] as Vector3)).snapped(Vector3.ONE * 0.01))
	if is_instance_valid(m._name_mark):
		var d := m._name_mark as Decal
		var dg := d.global_transform
		var on := pf.affine_inverse() * dg.origin
		s += "; mark at (%.1f across, %.1f out, %.1f along) cm of the palm, %.0f deg off the camera, %.1f cm across" % [
			on.x * 100.0, on.y * 100.0, on.z * 100.0, rad_to_deg(dg.basis.y.normalized().angle_to(-to_cam if dg.basis.y.dot(to_cam) < 0.0 else to_cam)), d.size.x * 100.0]
	_hand_now = s


## One frame drawn and kept (the rest of an "out" run isn't drawn: far quicker).
func _key(nm: String) -> void:
	DrawHold.hold()
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	DrawHold.release()
	if _hand_now != "" and nm.begins_with("first_") and m._signed_k >= 1.99:
		print("white_sky_look: %s: %s" % [nm, _hand_now])
	_n += 1
	get_viewport().get_texture().get_image().save_png(out.path_join("%02d_%s.png" % [_n, nm]))
	print("white_sky_look: ", nm)


## "fight" (15 November): the three flashes of the fight before "The end of
## the duel", played as the memory plays them (the pick-up first, so the
## child's in his coat; the duel's screen built and warmed, as it is by then):
## two stills of each.
func _fight_view() -> void:
	DrawHold.start_keys()
	var kd := m._kneel_dir(Vector3.FORWARD)
	var bottom := m._kneel_spot(kd)
	m._ad = kd
	m._bottom = bottom
	m._bram.position = bottom
	if m._bram is Figure3D:
		(m._bram as Figure3D).snap_face(kd)
	m._shaft_k = 0.0
	m._child_beacon(false)
	m._raining = false
	_peek = false
	var rt := kd.cross(Vector3.UP)
	m._shot(bottom - kd * 1.9 + rt * 1.45 + Vector3(0, 1.15, 0), m._baby.position + Vector3(0, 0.2, 0), 40.0)
	await m._lift_child()
	m._tuck()
	for k in 14:
		await get_tree().process_frame
	m._prepare_duel()
	var waited := 0
	while not m._prep_done and waited < 400:
		await get_tree().process_frame
		waited += 1
	m._white.modulate.a = 1.0
	var done := [false]
	var run := func() -> void:
		await m._flashes()
		done[0] = true
	run.call()
	var seen := 0
	while not done[0]:
		await get_tree().process_frame
		if m.flashes > seen and m._white.modulate.a < 0.2:
			seen = m.flashes
			await _key("fight_%d_a" % seen)
			await get_tree().process_frame
			await _key("fight_%d_b" % seen)
	print("white_sky_look: %d flashes of the fight" % m.flashes)


## "out" (15 November): the walk out after the Last Page, played as the
## memory plays it (the pick-up first, so the child's in his coat): first
## light in the bowl, the climb, the small hand and its light, over the lip,
## the hunter watching from its rim and gone, the mark's light round him,
## the mark held on black, Morrowen's line under it and the title.
## "first" (30 November, night; not one of "all"): first light as it's seen
## if he's left standing (_signed_dawn): the mark on his hand, the picture
## coming down to the page at his feet, his name going dark on it, and out to
## the walk's own picture; then a few steps on, the page left behind him.
func _out_view(c: Vector3, hand_only := false, first_only := false) -> void:
	DrawHold.start_keys()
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
	_peek = false
	var rt := kd.cross(Vector3.UP)
	m._shot(bottom - kd * 1.9 + rt * 1.45 + Vector3(0, 1.15, 0), m._baby.position + Vector3(0, 0.2, 0), 40.0)
	await m._lift_child()
	m._tuck()
	for k in 14:
		await get_tree().process_frame
	m._white.modulate.a = 1.0
	var done := [false]
	var run := func() -> void:
		await m._walk_out()
		done[0] = true
	run.call()
	if not first_only:
		Input.action_press("move_up")
	_tt = 0.0
	var got := {}
	var at := {}
	var want := func(nm: String, when: bool, after := 0.0) -> bool:
		if got.has(nm) or not when:
			return false
		if not at.has(nm):
			at[nm] = _tt
		if _tt - float(at[nm]) < after:
			return false
		got[nm] = true
		return true
	var out_line_t := 0.0
	# ("first handonly", 2 December: first light as far as his hand, with what
	# his hand and its mark are to the camera measured at each still)
	var hand_stop := first_only and "handonly" in OS.get_cmdline_user_args()
	if first_only and m._bram is Figure3D and (m._bram as Figure3D)._skel != null:
		(m._bram as Figure3D)._skel.skeleton_updated.connect(_measure_hand)
	while not done[0] and _tt < 90.0:
		await get_tree().process_frame
		_tt += 0.1
		if first_only:
			var st := m._signed_t if m._signed_go else -1.0
			var all := WhiteSky.SIGNED_HANG + WhiteSky.SIGNED_DOWN + WhiteSky.SIGNED_LEAF + WhiteSky.SIGNED_OUT
			if _tt > 40.0:
				break
			if m._paging or m.page_stowed:
				# (2 December, evening: the card he called her with turning into
				# his page in his hand, and put away in his coat)
				if want.call("page_1_hand_up", st > WhiteSky.LOOK_UP - 0.15):
					await _key("page_1_hand_up")
				if want.call("page_2_turned_over", st > WhiteSky.LOOK_UP + WhiteSky.LOOK_TURN + 0.1):
					await _key("page_2_turned_over")
				if want.call("page_3_white", st > WhiteSky.PAGE_T_OPEN + WhiteSky.PAGE_CARD_SECS * WhiteSky.PAGE_WHITE_AT - 0.05):
					await _key("page_3_white")
				if want.call("page_4_opening", st > WhiteSky.PAGE_T_OPEN + WhiteSky.PAGE_CARD_SECS * 0.72):
					await _key("page_4_opening")
				if want.call("page_5_his_page", st > WhiteSky.PAGE_T_CARD + 0.2):
					await _key("page_5_his_page")
				if want.call("page_6_name_dark", st > WhiteSky.PAGE_NAME_DARK + 0.05):
					await _key("page_6_name_dark")
				if want.call("page_7_to_coat", st > WhiteSky.PAGE_T_AWAY + WhiteSky.POCKET_ACROSS * 0.6):
					await _key("page_7_to_coat")
				if want.call("page_8_going_in", st > WhiteSky.PAGE_T_AWAY + WhiteSky.POCKET_ACROSS + WhiteSky.POCKET_SLIDE * 0.5):
					await _key("page_8_going_in")
				if want.call("page_9_pat", st > WhiteSky.PAGE_T_AWAY + WhiteSky.POCKET_ACROSS + WhiteSky.POCKET_SLIDE + 0.15):
					await _key("page_9_pat")
				if want.call("page_10_drawing_back", st > WhiteSky.PAGE_T_AWAY + WhiteSky.SIGNED_OUT * 0.8):
					await _key("page_10_drawing_back")
				if want.call("page_11_the_walk", got.has("page_10_drawing_back") and m._signed_k <= 0.0, 0.5):
					await _key("page_11_the_walk")
					break
				continue
			if want.call("first_1_white_lifting", st > 0.7):
				await _key("first_1_white_lifting")
			if want.call("first_1b_palm_up", st > WhiteSky.LOOK_UP + 0.05):
				await _key("first_1b_palm_up")
			if want.call("first_1c_turning", st > WhiteSky.LOOK_UP + WhiteSky.LOOK_TURN * 0.55):
				await _key("first_1c_turning")
			if want.call("first_2_his_hand", st > WhiteSky.LOOK_UP + WhiteSky.LOOK_TURN + 0.25):
				await _key("first_2_his_hand")
			if want.call("first_3_his_hand_dark", st > WhiteSky.SIGNED_HANG - 0.1):
				await _key("first_3_his_hand_dark")
				if hand_stop:
					break
			if want.call("first_4_coming_down", st > WhiteSky.SIGNED_HANG + WhiteSky.SIGNED_DOWN * 0.55):
				await _key("first_4_coming_down")
			if want.call("first_5_the_page", st > WhiteSky.SIGNED_HANG + WhiteSky.SIGNED_DOWN + 0.2):
				await _key("first_5_the_page")
			if want.call("first_6_the_page_dark", st > WhiteSky.SIGNED_HANG + WhiteSky.SIGNED_DOWN + WhiteSky.SIGNED_LEAF - 0.1):
				await _key("first_6_the_page_dark")
			if want.call("first_7_drawing_back", st > all - WhiteSky.SIGNED_OUT * 0.55):
				await _key("first_7_drawing_back")
			if want.call("first_8_the_walk", got.has("first_7_drawing_back") and m._signed_k <= 0.0, 0.5):
				await _key("first_8_the_walk")
				Input.action_press("move_up")
			if want.call("first_9_walking_on", got.has("first_8_the_walk") and m._crater_dist() > 1.6):
				await _key("first_9_walking_on")
				break
			continue
		if want.call("out_1_first_light", _tt > 3.4):
			await _key("out_1_first_light")
		if want.call("out_2_climbing", _tt > 3.4 and m._crater_dist() > 3.2 and m._hand_k < 0.01):
			await _key("out_2_climbing")
		# (15 November, later: the card coming down, the open hand, the take,
		# his line over it held in the fist, and down into his coat)
		# (2 December: the last of the night's cards still coming down at first
		# light, and the child's among them, high ahead of him, before the
		# picture comes in over his shoulder)
		if want.call("out_2b_cards_in_the_air", _tt > 3.4 and m._crater_dist() > 5.0 and m._hand_k < 0.01 and m.last_rained > 2):
			await _key("out_2b_cards_in_the_air")
		if want.call("hand_0a_card_far", m._hand_on and m._mote_far > 0.12 and m._mote_far < 0.45):
			await _key("hand_0a_card_far")
		if want.call("hand_0b_card_nearer", m._hand_on and m._mote_far > 0.55 and m._mote_far < 0.8):
			await _key("hand_0b_card_nearer")
		if want.call("hand_0c_coming_in", m._hand_on and m._mote_far > 0.9 and m._mote_far < 1.0):
			await _key("hand_0c_coming_in")
		if want.call("hand_1_card_coming", m._hand_k > 0.6 and m._mote_k > 0.35 and m._tiny_curl < 0.1):
			await _key("hand_1_card_coming")
		if want.call("hand_1b_card_nearer", m._hand_k > 0.9 and m._mote_k > 0.7 and m._tiny_curl < 0.1):
			await _key("hand_1b_card_nearer")
		if want.call("hand_2_open", m._tiny_rise > 0.97 and m._tiny_curl < 0.1, 0.1):
			await _key("hand_2_open")
		if want.call("hand_3_taken", m._tiny_curl > 0.97, 0.3):
			await _key("hand_3_taken")
		# (15 November, evening: it's one of the night's own cards, and it turns
		# white in the small hand for a moment, and back as it goes down)
		if want.call("hand_3b_turning_white", m._mote_white > 0.45 and m._mote_white < 0.75):
			await _key("hand_3b_turning_white")
		if want.call("hand_3c_white", m.card_whitened, 0.2):
			await _key("hand_3c_white")
		if want.call("hand_4_come_on_then", m.out_line_said and m._ov.passing, 0.9):
			await _key("hand_4_come_on_then")
		# (2 December, evening: the child keeps its card as he walks on)
		if want.call("hand_5_kept", m.card_kept and m._hand_k < 0.05, 0.4):
			await _key("hand_5_kept")
			if hand_only:
				break
		if want.call("hand_6_kept_walking", m.card_kept and m._hand_k < 0.01 and m._crater_dist() > 7.5, 0.2):
			await _key("hand_6_kept_walking")
		# (18 November: Bram takes it from the small fist, brings it down onto
		# the bundle and in under the blanket)
		if want.call("hand_5_his_hand_on_it", m.tucking and not m.card_taken, WhiteSky.TAKE_UP + 0.1):
			await _key("hand_5_his_hand_on_it")
		if want.call("hand_6_his", m.card_taken and m._take_k > 0.15):
			await _key("hand_6_his")
		if want.call("hand_7_coming_down", m._take_k > 0.6):
			await _key("hand_7_coming_down")
		if want.call("hand_8_on_the_blanket", m._take_k > 0.99):
			await _key("hand_8_on_the_blanket")
		if want.call("hand_9_tucked", m.card_tucked, 0.2):
			await _key("hand_9_tucked")
			if hand_only:
				break
		if want.call("out_3_over_the_lip", m.hand_caught and m._hand_k < 0.02 and m._crater_dist() > 8.6):
			await _key("out_3_over_the_lip")
		if want.call("far_1_watching", m.walked_out, 1.4):
			await _key("far_1_watching")
		# (19 November: the hooded figure on its rim again, watching him go,
		# and going with the gust)
		if want.call("far_1b_still_watching", m.walked_out and m.hunter_watched and not m.hunter_gone, 3.4):
			await _key("far_1b_still_watching")
		if want.call("far_1c_going", is_instance_valid(m._hunter) and m.hunter_watched and m._hunter.burning > 0.45 and not m.hunter_gone):
			await _key("far_1c_going")
		# (2 December, night: on her last line he walks off and the picture
		# pulls right back: her line heard out, not tapped past)
		if want.call("off_1_setting_off", m.walked_off, 0.7):
			await _key("off_1_setting_off")
		if want.call("off_2_pulling_back", m.walked_off, 2.6):
			await _key("off_2_pulling_back")
		if want.call("off_3_far_back", m.walked_off, 5.2):
			await _key("off_3_far_back")
		if want.call("off_4_black_coming", m.walked_off and m._black.modulate.a > 0.35):
			await _key("off_4_black_coming")
		# (19 November: Morrowen's line over him with the child waits for a tap)
		if m._ov != null and m._ov._waiting and not m.walked_off:
			out_line_t += 0.1
			if want.call("mark_1b_her_line", out_line_t > 0.8):
				await _key("mark_1b_her_line")
			if out_line_t > 1.6:
				out_line_t = 0.0
				m._ov._next.emit()
		if want.call("far_2_going", m.hunter_gone, 0.5):
			await _key("far_2_going")
		if want.call("far_3_gone", m.hunter_gone, 1.6):
			await _key("far_3_gone")
		var marking: bool = m.hunter_gone and m._cam != null and absf(m._cam.fov - WhiteSky.MARK_LENS) < 0.01
		if want.call("mark_1_behind_him", marking, 0.5):
			await _key("mark_1_behind_him")
		if want.call("mark_2_its_light", marking, WhiteSky.MARK_PUSH - 0.2):
			await _key("mark_2_its_light")
		# (1 December: his own mark answering it)
		if want.call("mark_2b_his_answers", m.mark_answered, WhiteSky.ANSWER_UP + 0.2):
			await _key("mark_2b_his_answers")
		if want.call("mark_2c_his_dying", m.mark_answered, WhiteSky.ANSWER_UP + WhiteSky.ANSWER_HOLD + WhiteSky.ANSWER_DOWN * 0.6):
			await _key("mark_2c_his_dying")
		if want.call("mark_3_closing", marking, WhiteSky.MARK_PUSH + WhiteSky.MARK_DARK * 0.55):
			await _key("mark_3_closing")
	Input.action_release("move_up")
	print("white_sky_look: walked out %s, the small hand %s, the hunter gone %s, the mark held %s, the tune %d, %.1f s" % [
		str(m.walked_out), str(m.hand_caught), str(m.hunter_gone), str(m.mark_held), m.tune_played, _tt])
	if hand_only:
		return
	await _key("mark_4_held")
	var closed := [false]
	var end := func() -> void:
		await m._close()
		closed[0] = true
	end.call()
	var line_t := 0.0
	var title_t := 0.0
	_tt = 0.0
	while not closed[0] and _tt < 40.0:
		await get_tree().process_frame
		_tt += 0.1
		if m._ov != null and m._ov._waiting:
			line_t += 0.1
			if want.call("end_1_line", line_t > 0.8):
				await _key("end_1_line")
			if line_t > 1.6:
				line_t = 0.0
				m._ov._next.emit()
		if m.title_shown:
			title_t += 0.1
			# (18 November: it comes in a part at a time, TitleCard)
			if want.call("end_2a_title_rule", title_t > 1.2):
				await _key("end_2a_title_rule")
			if want.call("end_2b_title_coming", title_t > 1.9):
				await _key("end_2b_title_coming")
			if want.call("end_2c_title_sweep", title_t > 2.9):
				await _key("end_2c_title_sweep")
			if want.call("end_2_title", title_t > 4.6):
				await _key("end_2_title")
	print("white_sky_look: the title shown %s, closed %s" % [str(m.title_shown), str(closed[0])])

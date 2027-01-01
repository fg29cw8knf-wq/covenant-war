extends Node
## Plays the Night of the White Sky (WhiteSky) on its own, as a player would
## (walking on with the up key, tapping to pick up the child, tapping each
## line on after a moment) and takes a still every few seconds and at each beat, then checks
## it ran to the end: the duel was played (12 November: the player's three
## moves each waited for, a tap off the glowing card or the ringed hound
## doing nothing, then made), Bram's Summon (WhiteSkyDuel.SUMMON, Orlanthe)
## was called and the memory finished; and when the first card was played.
## Run (stills in <dir>):
##
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 \
##       --rendering-method gl_compatibility --fixed-fps 10 res://tests/white_sky_test.tscn -- <dir> [every s] [skip]
##
## Forward+ (the Mac's look): --rendering-driver vulkan --rendering-method forward_plus,
## with VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json on a machine with no GPU.
## "keys" draws only the stills' frames (much faster); "body" runs the body
## check (tests/body_check.gd) over it, its stills in <dir>/body.
## "ahead" makes it ahead first and lets it go, as New Game does since 9
## December (WhiteSky.prepare, release). "skip" presses Skip a few seconds in, to check skipping; "duel" plays only
## the filmed duel and the end; "skip_at=<s>" presses Skip then (32: in the
## crater, the duel built and waiting behind it); "calltap=<s>" taps that
## long into his first call (the Hour's face close-up must not come, the duel
## must go on: 22 December, night, the critic's G15); "callskip=<s>" presses
## Skip that long into it (G18); "max=<s>" stops after that much game time (a
## look at the walk in Forward+, where a frame takes seconds).
##
## (14 November, the second pass) it also checks: the opening's wide shot (the
## camera starts high over him and comes down behind him; "hurry" steers him
## from the first frame instead, and it must then come in quickly), a gust on
## the walk that slows him, the snow gathering on him, the lightning and the
## pack's eyes on the rim, Bram down on his knee when his second Totem falls
## (the child going down with him) and up as the Last Page is played, the ice
## breaking, the phone's buzzes asked for (Haptics.count) and the ice's
## sounds.
##
## (15 November, evening) "knee_only" stops once his word to the child on
## his knee has been seen (with "page keys": a few minutes to look at it).
##
## (15 November: "i still feel something more is missing from the prologue")
## the three flashes of the fight before the caption; after the Last Page,
## the walk out (walked by the up key as the walk in is: out of the crater,
## the small hand closing on its light, the hunter watching from its rim and
## gone, the mark's light round him); the mark left up on black; the child's
## tune asked for (at the pick-up and at the small hand); and the title
## after Morrowen's last line. "duel" plays the duel, the walk out and the
## end. Skipped, the mark and the title still come.
## (The same day, later) the first move is a choice of two cards, both
## glowing: the first is taken by default; "serpent" taps the other. Either
## must be called and break the hound. And the Last Page as it was rebuilt:
## the calling before the Summon's video, the arrival after it, the pages
## flung out at the blow with Orlanthe still standing. "page" plays the duel
## to the Last Page's white and stops (the quick look at the summon).
##
## (And that evening's four) the hunter's arm put out for the child and Bram
## turning it away before "Not this one."; the lead-in (his cards up, the
## Circle drawn in the snow); the caption before the duel; and the Summon's
## video when the Last Page is played (asked for and begun: headless, a
## video is over in a frame).

var out_dir := "/tmp/white_sky"
var every := 4.0
var m: WhiteSky
var _shots := 0
var _t := 0.0
var _next_still := 0.5
var _phase := ""
var _line_t := 0.0
var _called := false
var _filmed := false
var _skip := false
var _hold_hint := 0.0
var _hint_with_line := 0.0
var _only := ""
var _hint_under_line := 0.0
var _duel_only := false
var _ahead := false
var _sw: Node = null
var _kinds := false
var _max := 0.0
var _from := 0.0
var _skip_at := 8.0
var _call_tap := -1.0     # ("calltap=<s>")
var _call_skip := -1.0    # ("callskip=<s>")
var _call_from := -1.0    # when his first call began (the test's clock)
var _call_tapped := false
## (11 November) when the duel was built and warmed, against when the walk
## began and the pick-up prompt came up: it's built under the opening's black
## now ("late" builds it at the prompt, as it was until then).
var _late := false
var _built_t := -1.0
var _warm_t := -1.0
var _roam_t := -1.0
var _prompt_t := -1.0
var _stood_t := -1.0
## (12 November) the player's three moves: when each was asked for and made,
## and that a tap somewhere else didn't make it
var _asked: Array = []        # [move, asked at, made at]
var _blow_at := -1.0          # (22 December) the blow on his back
var _call_at := -1.0          # his first Totem called
var _first_slot := -1         # and the place it was called into
var _move_lines := 0          # Bram's lines at the moves, seen (12 November)
var _line_was := false
var _ask_hold := 0.0
var _missed := false          # the tap off the mark has been tried for this move
var _miss_failed: Array = []
## (16 December, Gary: "Click the hound doesn't disappear off screen")
## "quick": each move made the frame after its instruction begins to come up,
## as a player does who's made it before; and for every run, the instruction
## must be gone a little after each move ("hint_old": the two tweens of
## before, WhiteSky.hint_one_tween false, which "quick" must fail).
var _pose_on := false
var _try_on: Array = []   # ("on=ease_turns": what as_signed_off leaves off, on after all; "off=settle,go_over": as it was till 30 December)
var _try_off: Array = []
var _pose: Node = null
var _quick := false
var _hint_check := -1.0
var _hint_left: Array = []
var _quick_frames := 0
## (14 November, the second pass)
var _hurry := false
var _listen := false
var _open_top := 0.0          # the highest the opening's camera stood over him (m)
var _open_from := -1.0        # when the wide shot began, and when it was down
var _open_down := -1.0
var _gust_slow := INF         # his slowest pace in a gust at its height (m/s)
var _snow_at_rim := -1.0
var _knee_head := Vector3.INF # his head from where he stands, down on his knee
var _knee_drop := 0.0         # how far the child came down with him (m)
var _baby_y := INF
var _stilled := {}            # the new moments a still has been asked for
var _reach_most := 0.0        # how far the hunter's arm came out (0..1)
var _turned_most := 0.0       # how far Bram turned the child away (degrees)
var _ring_drawn := 0.0        # how much of the Circle was drawn (0..1)
const DrawHold = preload("res://tests/draw_hold.gd")
var _keys := false
var _body = null
## (2 December) walking at the hooded figure in the snow: tried, and the
## nearest he got to it (m, on the plan)
var _nofigure := false
var _figure_tried := false
var _figure_least := INF
var _figure_secs := 0.0
var _figure_slowest := INF
## (2 December, Gary's yes to "a mischief pass") "mischief": wherever the walk
## is his, before going on, walks straight at the ice round him (the nearest
## crystals, one after another, by a tap on the snow at each, kept tapping as
## a player would) and off three ways; on the walk out, at the crystals in the
## bowl and the page in the snow. Fails if he's ever inside a crystal; a
## MISCHIEF line for each says how near he got. (The hooded figure is walked
## at every run, above.)
var _mis := false
var _mis_in := false
var _mis_out := false
var _mis_queue: Array = []
var _mis_cur: Array = []
var _mis_t := 0.0
var _mis_still := 0.0
var _mis_last := Vector3.ZERO
var _mis_near := INF
var _mis_tries := 0
var _mis_bad: Array = []
var _corner_at := Vector3.INF     # stood still on his way back to the crater: where, how long
var _corner_t := 0.0
var _corners := 0
var _round_t := 0.0               # going round what's in his way: how much longer, and to where
var _round_to := Vector3.ZERO
const MIS_ICE := 6
const MIS_WALK := 5.0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	if args.size() > 1:
		every = float(args[1])
	_skip = args.has("skip")
	_strikes_only = args.has("strikes")
	_page_only = args.has("page")
	_duel_only = args.has("duel") or _page_only
	_ahead = args.has("ahead")
	_serpent = args.has("serpent")
	_quick = args.has("quick")
	# (30 December: "pose" watches everybody's hands, elbows, heads and bodies, at
	# --fixed-fps 60; "wasarms" with the arms as they were till Gary's yes that day)
	Figure3D.arms_steady = not args.has("wasarms")
	_pose_on = args.has("pose")
	_try_on = []
	for a4 in args:
		if String(a4).begins_with("on="):
			_try_on = Array(String(a4).substr(3).split(","))
		if String(a4).begins_with("off="):
			_try_off = Array(String(a4).substr(4).split(","))
	WhiteSky.hint_one_tween = not args.has("hint_old")
	_hurry = args.has("hurry")
	_listen = args.has("listen")
	_nofigure = args.has("nofigure")
	_mis = args.has("mischief")
	# ("walkthrough": the hooded figure stands its time whatever he does, as
	# until 2 December: the test must then fail, having walked up to it.
	# 2 December, night: it goes if he comes near, nothing slowing him)
	WhiteSky.figure_goes = not args.has("walkthrough")
	# ("oldorder": the hooded figure's line after his name is written, as it
	# was until 2 December; "norain": no cards left in the air at first light,
	# and the child's made over his shoulder)
	WhiteSky.claim_before_sign = not args.has("oldorder")
	# ("standstill": stood through her last line, the picture pushing in, as
	# until 2 December, night; "oldtune": the music cut under the child's tune)
	WhiteSky.walk_off = not args.has("standstill")
	WhiteSky.tune_blend = not args.has("oldtune")
	WhiteSky.last_rain = not args.has("norain")
	WhiteSky.mote_from_afar = not args.has("norain")
	Haptics.count = 0
	for a in args:
		if String(a).begins_with("max="):
			_max = float(String(a).substr(4))
		if String(a).begins_with("only="):
			_only = String(a).substr(5)
		if String(a).begins_with("from="):
			_from = float(String(a).substr(5))
		if String(a).begins_with("skip_at="):
			_skip = true
			_skip_at = float(String(a).substr(8))
		if String(a).begins_with("calltap="):
			_call_tap = float(String(a).substr(8))
		if String(a).begins_with("callskip="):
			_call_skip = float(String(a).substr(9))
			_skip = true
			_skip_at = INF
		# (15 November) "skip_out=<s>": Skip pressed that long into the walk out
		# (the Summon's video before it runs by the wall's clock, so its
		# place in the test's own time isn't known beforehand)
		if String(a).begins_with("skip_out="):
			_skip = true
			_skip_at = INF
			_skip_out = float(String(a).substr(9))
	DirAccess.make_dir_recursive_absolute(out_dir)
	# ("small": a quarter of the pixels, for a strip of stills to judge movement by)
	get_window().size = Vector2i(640, 360) if args.has("small") else Vector2i(1280, 720)
	# ("tiny": a picture the size of a stamp, so a machine with no graphics
	# card can draw every frame of it: for "pipes", below)
	if args.has("tiny"):
		get_window().size = Vector2i(256, 144)
		_tiny = true
	get_tree().root.theme = UITheme.make()
	Game.settings["seen_white_sky"] = false
	# (the Summon's video as a new game has it: on, and not seen yet; this
	# machine's own Options may say otherwise)
	Game.settings[SummonVideo.SETTING] = "full"
	# ("novideo": Summon videos Off in Options. The calling and the arrival
	# are still played, one after the other.)
	if args.has("novideo"):
		Game.settings[SummonVideo.SETTING] = "off"
	Game.v2.erase("summon_seen")
	Sfx.listen = true
	# ("oldstrikes": the duel's blows as they were until 24 November, for the before)
	WhiteSky.staged_strikes = not args.has("oldstrikes")
	# ("oldboard": his Scrivener and Loomwarden standing, as until 7 December)
	WhiteSkyDuel.shield_first = not args.has("oldboard")
	WhiteSky.charge_after_blow = not args.has("line_early")   # (8 December; "line_early": as on the 7th)
	WhiteSky.shield_turns_seen = not args.has("turn_cuts")   # (8 December; "turn_cuts": turned at the cuts, as it was)
	WhiteSky.not_yet_bowed = not args.has("not_yet_late")    # (8 December, evening; "not_yet_late": said once he's round, as that morning)
	WhiteSky.not_yet_at_page = not args.has("not_yet_blow")  # (8 December, night; "not_yet_blow": said at the blow, as that evening)
	WhiteSky.warg_comes_again = not args.has("warg_stays")   # (the same evening; "warg_stays": on its ring through his line)
	# ("nokeep": no kind's shader kept once built, and a Totem's tinted copy
	# made afresh each time, as until 22 December: for the before)
	ShaderKeep.on = not args.has("nokeep")
	DuelField3D.tint_copy_kept = not args.has("nokeep")
	# ("tap_late": "Get back from him." said before the cards come up, to a
	# Warg that stops on the word, as from 8 to 22 December: for the before)
	WhiteSky.tap_says_it = not args.has("tap_late")
	# ("nopin": the screen's lean at the called Totem left to fall on the shot
	# held over his shoulder, as first built: the test must then fail)
	WhiteSky.rescue_pin = not args.has("nopin")
	# (22 December, night, the critic's 12, 13, 14 and 16, each with its
	# before: "nohold" the picture goes up to the cards 0.35 s after he's
	# round; "noalive" the Warg's ember a flash on each growl and its shiver;
	# "nosave" the cream flash, the yelp and 0.2 s held; "noearly" a tap made
	# while the cards are coming up is dropped. "dither=<s>": the first call
	# made that long after its instruction, to hear how the growls go for a
	# player who takes his time. "earlytap": a tap on the card as his hand is
	# still coming up, and nothing more.)
	WhiteSky.coil_hold = not args.has("nohold")
	WhiteSky.coil_alive = not args.has("noalive")
	WhiteSky.save_staged = not args.has("nosave")
	WhiteSky.keep_early_tap = not args.has("noearly")
	# (23 December, the critic's 17 to 21, Gary's "yes to all 5"; each one's
	# before: "no17" its spring quickest at first, the shot eased round and
	# open, its ember out on the tap; "no18" a kept tap played MOVE_SHOWN
	# after the cards are up; "no19" the two dark ruts; "no20" 18 cm forward
	# and back and a buzz on every growl; "no21" the Hour's light strikes
	# it as the Serpent's does)
	WhiteSky.spring_steady = not args.has("no17")
	WhiteSky.rescue_composed = not args.has("no17")
	WhiteSky.ember_rides = not args.has("no17")
	WhiteSky.early_quick = not args.has("no18")
	WhiteSky.ruts_as_snow = not args.has("no19")
	WhiteSky.rock_big = not args.has("no20")
	WhiteSky.hour_turns_back = not args.has("no21")
	# ("nohead": the low shot after the held one as every call's is, the
	# critic's G31 before)
	WhiteSky.hero_keeps_head = not args.has("nohead")
	for a in args:
		if String(a).begins_with("headshot="):
			var hs: Array = []
			for v in String(a).substr(9).split(","):
				hs.append(float(v))
			WhiteSky.HEAD_SHOT = hs
	_early_tap = args.has("earlytap")
	_early_ghost = args.has("earlyghost")
	# ("bed=<sound>": a sound to stand in for the long low growl Gary may
	# make for under the wait (WhiteSky.coil_bed_sound), so its playing,
	# beginning again and stopping at the tap can be checked without it)
	for a3 in args:
		if String(a3).begins_with("bed="):
			WhiteSky.coil_bed_sound = String(a3).substr(4)
			_bed = true
	for a2 in args:
		if String(a2).begins_with("dither="):
			_dither = float(String(a2).substr(7))
	m = WhiteSky.new()
	if _pose_on:
		_pose = preload("res://tests/pose_watch.gd").watch_under(m)
		_pose.carried = func() -> Array: return ["the child", m._baby, m._bram] if m._carry_on or m._hug > 0.0 else []
		for a5 in args:
			if String(a5).begins_with("trace="):
				_pose.trace = String(a5).substr(6).split(":")
	_late = args.has("late")
	m.prep_early = not _late
	# ("nowarmout": the walk out's first things made as they're first wanted,
	# as until 18 November, for the before)
	m.warm_out = not args.has("nowarmout")
	add_child(m)
	if _try_off.has("settle"): Figure3D.settle = false
	if _try_off.has("go_over"): Figure3D.go_over = false
	if _try_on.has("ease_turns"): Figure3D.ease_turns = true
	m.finished.connect(func() -> void:
		_phase = "done"
		if _pose != null:
			print("pose watch: %d frames, %d jerks; watched %s" % [_pose.frames, _pose.found.size(), str(_pose.judged)]))
	# ("pipes", 22 December: every frame a shader or pipeline is built in,
	# with what was new in the picture, tests/pipe_watch.gd: what a Mac
	# builds in play, and when, after the making-ahead)
	if args.has("pipes"):
		var pw: Node = preload("res://tests/pipe_watch.gd").start(self, func() -> String: return "%s %.1f" % [_phase, _t])
		# ("full": each new drawn thing set out, to find what made it)
		pw.set("full", args.has("full"))
	# ("shaders", 22 December: what's first drawn with a new shader, or a
	# shader on a new kind of mesh, after the making-ahead: needs nothing
	# drawn, so it runs headless in half a minute, tests/shader_watch.gd)
	if args.has("shaders"):
		_sw = preload("res://tests/shader_watch.gd").start(self, func() -> String: return "%s %.1f" % [_phase, _t])
	# ("shaders kinds": and the built-in kinds found written to <dir>/kinds.res,
	# added to what's there (run it once for each of the two Totems he can
	# call, then copy it to WarmKinds.WHITE_SKY). The list as it stands isn't
	# drawn ahead for this run, so everything it should hold is found.)
	_kinds = args.has("kinds")
	if _kinds:
		WarmKinds.on = false
	# ("noaheadout": the walk out's first things not made ahead under the
	# title, as until 22 December, for the before)
	m.warm_out_ahead = not args.has("noaheadout")
	# keys: draw only the stills' frames (much faster); body: the body check
	# (tests/body_check.gd), its stills in <dir>/body
	_keys = args.has("keys")
	_summon_only = args.has("summon")
	_blend_stills = args.has("blend")
	WhiteSky.page_blend = not args.has("page_cut")   # (8 December; "page_cut": his film cut to and from, as it was)
	for a in args:
		if String(a).begins_with("fast="):
			_fast = maxf(1.0, float(String(a).substr(5)))
	if _keys:
		DrawHold.start_keys()
	if args.has("body"):
		_body = preload("res://tests/body_check.gd").watch(m, out_dir.path_join("body"))
	_run()


func _run() -> void:
	await get_tree().process_frame
	var t0 := Time.get_ticks_msec()
	if _duel_only:
		# ("ahead duel", 22 December: made ahead as under the title, then
		# straight to the duel: what's still built in the duel and the walk
		# out once the making-ahead has done its work, without the walk in)
		if _ahead:
			await m.prepare()
			m.release()
			print("white_sky_test: made ahead, then the duel alone")
		if _sw != null:
			_sw.call("begin")
		m._ov = m._own_overlay()
		m._black.modulate.a = 0.0
		# (where he'd have knelt to the child, for the walk out to start from)
		m._ad = m._kneel_dir(Vector3.FORWARD)
		m._bottom = m._kneel_spot(m._ad)
		# (and the child in his coat, in his left arm, as the pick-up leaves it:
		# his word to it on his knee is filmed down at it)
		_carry(m)
		await m._duel()
		if _page_only:
			# ("page": the duel to the Last Page's white, for a look at the summon)
			await _still("page_end")
			print("white_sky_test: the Last Page: called %s, arrived %s, the pages flung out %s, Orlanthe standing at the blow %s (stopped at the white)" % [
				str(m.page_called), str(m.page_arrived), str(m.page_blown), str(m.page_stood)])
			get_tree().quit(0)
			return
		if not m._skipping:
			await m._walk_out()
		await m._close()
	else:
		if _ahead:
			# (9 December: made ahead, as under the title screen, then let go)
			# (15 December, Gary, from his Mac: slow once started, then frozen
			# before New Game. The made-ahead picture was drawn every frame of
			# the making, the waiting duel's under it too: counted here, the
			# frames each was drawn, and those both were)
			var drew := [0, 0, 0]   # the memory's, both at once, every frame of the making
			var count := func() -> void:
				drew[2] += 1
				if not m.held or m._vp == null:
					return
				var mem_on := m._vp.render_target_update_mode != SubViewport.UPDATE_DISABLED
				var duel_on := is_instance_valid(m._prep) and m._prep.field != null and m._prep.field.vp != null \
						and m._prep.field.vp.render_target_update_mode != SubViewport.UPDATE_DISABLED
				if mem_on:
					drew[0] += 1
					if duel_on:
						drew[1] += 1
			get_tree().process_frame.connect(count)
			await m.prepare()
			get_tree().process_frame.disconnect(count)
			print("white_sky_test: made ahead in %d frames; its picture drawn in %d, the duel's with it in %d" % [drew[2], drew[0], drew[1]])
			if drew[0] > WhiteSky.AHEAD_FRAMES_MOST + 2:
				print("white_sky_test: FAIL: made ahead, its picture was drawn %d frames (all of the making), not just while it was built" % drew[0])
			if drew[1] > 0:
				print("white_sky_test: FAIL: made ahead, the memory and the waiting duel were drawn together %d frames" % drew[1])
			# (16 December: the flashes' creatures loaded and held while it's made)
			var held_models := 0
			for path in m._flash_scenes.keys():
				if m._flash_scenes[path] is PackedScene:
					held_models += 1
			print("white_sky_test: made ahead, %d of the flashes' %d creatures held" % [held_models, WhiteSky.FLASH_MODELS.size()])
			for fm in WhiteSky.FLASH_MODELS:
				var fp := DuelField3D.model_path(String(fm[0]))
				print("white_sky_test:   %s: %s, %s" % [fm[0], fp, "held" if m._flash_scenes.get(fp) is PackedScene else "status %d" % ResourceLoader.load_threaded_get_status(fp)])
			if held_models < WhiteSky.FLASH_MODELS.size():
				print("white_sky_test: FAIL: made ahead, only %d of the flashes' creatures were loaded and held" % held_models)
			# (22 December: what's built ahead stays built, the walk out's first
			# things and the duel's models as they stand are among it)
			var f0: DuelField3D = m._prep.field if is_instance_valid(m._prep) else null
			print("white_sky_test: made ahead: %d kinds of material kept built; the walk out's hand and card drawn %s; %d models drawn as they stand; the duel's pits gone %s" % [
				ShaderKeep.kept.size(), str(m.warmed_out_ahead), f0.warm_stood if f0 != null else -1,
				str(f0 != null and not WhiteSky.warming(f0.world))])
			if ShaderKeep.on and ShaderKeep.kept.size() < 20:
				print("white_sky_test: FAIL: made ahead, only %d kinds of material are kept built" % ShaderKeep.kept.size())
			if m.warm_out and m.warm_out_ahead and not m.warmed_out_ahead:
				print("white_sky_test: FAIL: made ahead, the walk out's small hand and card weren't drawn")
			if DuelField3D.warm_as_stood and f0 != null and f0.warm_stood < 3:
				print("white_sky_test: FAIL: made ahead, only %d of the duel's models were drawn as they stand" % f0.warm_stood)
			if f0 != null and WhiteSky.warming(f0.world):
				print("white_sky_test: FAIL: made ahead, the duel's warm-up was still going when it was left")
			if not m._flash_bits.is_empty():
				print("white_sky_test: FAIL: made ahead, the flashes' warm-up creatures were left on the duel's field")
			if not m.made or not m.held or m.visible:
				print("white_sky_test: FAIL: made ahead, it wasn't left made, held and hidden")
			m.release()
			# (13 December, Gary, from his Mac: the snow came up frozen on the
			# warm-up's last picture, from under the snow, and stayed there:
			# let go, the memory's picture must be drawn again, and the
			# waiting duel's not, until the cut)
			if m._vp.render_target_update_mode == SubViewport.UPDATE_DISABLED:
				print("white_sky_test: FAIL: let go, the memory's picture isn't drawn (frozen on the warm-up's last frame)")
			if is_instance_valid(m._prep) and m._prep.field != null and m._prep.field.vp.render_target_update_mode != SubViewport.UPDATE_DISABLED:
				print("white_sky_test: FAIL: let go, the waiting duel's picture is drawn under the walk")
			var cam_y := m._cam.global_position.y - m.height(m._cam.global_position.x, m._cam.global_position.z)
			if cam_y < 1.0:
				print("white_sky_test: FAIL: let go, the camera is %.1f m off the snow (the warm-up drew from under it)" % cam_y)
		await m.play()
	await _still("end")
	if _sw != null and _kinds:
		_sw.call("save_kinds", out_dir.path_join("kinds.res"))
	var ok := _phase == "done" and (_skip or (_filmed and _called))
	# (22 December: at first light the mark on the back of his hand takes the
	# light his name had on the page)
	if not _skip and m.page_opened and WhiteSky.mark_takes_light:
		print("white_sky_test: first light: the mark on his hand took the page's light %s" % str(m.mark_took_light))
		if not m.mark_took_light:
			print("white_sky_test: FAIL: at first light the mark on the back of his hand never came up as his name on the page went dark")
			ok = false
	# (14 November: the duel's blows slow the clock; it must never be left slow)
	if Engine.time_scale < 0.99:
		print("white_sky_test: FAIL: the clock was left slow (%.2f)" % Engine.time_scale)
		ok = false
	if not _skip:
		var moves: Array = _asked.map(func(a): return a[0])
		print("white_sky_test: the player's moves: %s" % ", ".join(_asked.map(func(a): return "%s asked at %.1f s, made at %.1f s" % [a[0], a[1], a[2]])))
		if moves != WhiteSkyDuel.PLAY_GATES:
			print("white_sky_test: FAIL: the moves waited for were %s, not %s" % [moves, WhiteSkyDuel.PLAY_GATES])
			ok = false
		if not _miss_failed.is_empty():
			print("white_sky_test: FAIL: a tap away from it made the move: %s" % [_miss_failed])
			ok = false
		if not _hint_left.is_empty():
			print("white_sky_test: FAIL: the instruction was still on the screen after the move: %s" % [_hint_left])
			ok = false
		elif _quick:
			print("white_sky_test: every move made as its instruction came up, and the instruction gone after each")
		if not _duel_only and not _asked.is_empty():
			print("white_sky_test: the first card was played %.0f s in (%.1f min)" % [float(_asked[0][2]), float(_asked[0][2]) / 60.0])
		# (12 November) a sound at each of the three moves, and the Totems' voices
		var names: Array = Sfx.heard.map(func(h): return String(h[1]))
		var steps: Array = Sfx.heard.filter(func(h): return String(h[1]).begins_with("step_"))
		print("white_sky_test: heard: %s" % ", ".join(Sfx.heard.filter(func(h): return not String(h[1]).begins_with("step_")).map(func(h): return "%s@%d" % [h[1], h[0]])))
		print("white_sky_test: %d of Bram's breaths shown in the cold" % Breath.count)
		if not _duel_only and Breath.count < 3:
			print("white_sky_test: FAIL: Bram's breath didn't show on the walk (%d)" % Breath.count)
			ok = false
		print("white_sky_test: %d footsteps heard, the first at frame %s, the last at %s" % [steps.size(),
			str(steps[0][0]) if not steps.is_empty() else "-", str(steps[-1][0]) if not steps.is_empty() else "-"])
		var wanted := ["card_draw", "card_lift", "cry_astral", "ward_set", "cry_hound", "hound_whine", "page_turn", "cry_orlanthe"]
		# (7 December: with nothing of his standing, the Totem he calls is the only
		# one of his that cries: the Weft Serpent's is its own)
		if WhiteSkyDuel.shield_first and _serpent:
			wanted[wanted.find("cry_astral")] = "cry_serpent"
		if not _duel_only:
			wanted.append("step_snow")   # (his boots in the snow, on the walk)
		print("white_sky_test: %d of Bram's lines at the moves" % _move_lines)
		# (2 December, night: his short calls as he makes his moves)
		if WhiteSky.move_calls:
			print("white_sky_test: his calls at the moves: %s" % str(m.calls_said))
			if not m.calls_said.has(WhiteSky.SHOUT_ATTACK) or not (m.calls_said.has(WhiteSky.SHOUT_HOUR) or m.calls_said.has(WhiteSky.SHOUT_SERPENT)):
				print("white_sky_test: FAIL: his calls at the moves weren't said (%s)" % str(m.calls_said))
				ok = false
		# (3 December: the strike has its call alone, no line after it)
		var want_moves := WhiteSkyDuel.PLAY_GATES.size() if WhiteSky.move_calls else WhiteSky.MOVE_LINES.size()
		if _move_lines != want_moves:
			print("white_sky_test: FAIL: Bram's lines at the moves: %d, not %d" % [_move_lines, want_moves])
			ok = false
		# (14 November, the second pass: the ice's sounds)
		wanted.append_array(["ice_ring", "ice_crack", "ice_shatter"])
		ok = _second_pass() and ok
		ok = _third_pass(false) and ok
		for want: String in wanted:
			if not names.has(want):
				print("white_sky_test: FAIL: the sound '%s' was never played" % want)
				ok = false
	if _skip:
		ok = _third_pass(true) and ok
		if not _duel_only:
			print("white_sky_test: (skipped) the duel built at %.1f s and warmed by %.1f s; the walk began at %.1f s" % [_built_t, _warm_t, _roam_t])
	if not _duel_only and not _skip:
		print("white_sky_test: the duel built at %.1f s and warmed by %.1f s; the walk began at %.1f s, the pick-up prompt at %.1f s, the child in his arms by %.1f s (%s)" % [
			_built_t, _warm_t, _roam_t, _prompt_t, _stood_t, "built at the prompt, the before" if _late else "built under the opening's black"])
		if not _late and (_built_t < 0.0 or _warm_t < 0.0 or _warm_t > _roam_t):
			print("white_sky_test: FAIL: the duel wasn't built and warmed before the walk began")
			ok = false
		if not _late and _stood_t - _prompt_t > 6.0:
			print("white_sky_test: FAIL: the pick-up took %.1f s from the prompt" % (_stood_t - _prompt_t))
			ok = false
	print("white_sky_test: the walk hint and a line up together %.1f s, overlapping %.1f s" % [_hint_with_line, _hint_under_line])
	print("white_sky_test: %s (filmed %s, summon called %s, %d stills, %.1f s of game time)" % [
		"PASS" if ok else "FAIL", str(_filmed), str(_called), _shots, _t])
	if _body != null:
		print(_body.summary())
	print("real time %.0f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	get_tree().quit(0 if ok else 1)


## (18 November, Gary: "When you walk out of the crater ... takes a while to
## load") how long each frame of the walk out really took (ms by the clock,
## whatever --fixed-fps says), by where in it: under the white as it begins,
## the walk, and the small hand's moment.
var _last_us := 0
var _real := {}   # where -> [frames, the longest ms, its game time, the ms in all]

func _clock() -> void:
	var now := Time.get_ticks_usec()
	if _last_us > 0 and m != null and is_instance_valid(m) and m._out:
		var ms := (now - _last_us) / 1000.0
		var where := "the walk"
		if m._white.modulate.a > 0.98:
			where = "under the white"
		elif m._hand_on:
			where = "the small hand"
		var r: Array = _real.get(where, [0, 0.0, 0.0, 0.0])
		r[0] = int(r[0]) + 1
		r[3] = float(r[3]) + ms
		if ms > float(r[1]):
			r[1] = ms
			r[2] = _t
		_real[where] = r
	_last_us = now


## ("tiny") What costs a machine with no graphics card the same whatever the
## picture's size is made small too, every second or so (the game sets some
## of it back): the shadows' maps and the mist's volume. None of it changes
## which shaders and pipelines are built, only how long a frame takes.
var _tiny := false
var _tiny_frames := 0

func _shrink() -> void:
	RenderingServer.directional_shadow_atlas_set_size(256, true)
	RenderingServer.environment_set_volumetric_fog_volume_size(16, 16)
	for vp: SubViewport in find_children("*", "SubViewport", true, false):
		if vp.positional_shadow_atlas_size > 256:
			vp.positional_shadow_atlas_size = 256
	get_viewport().positional_shadow_atlas_size = 256


## (22 December, Gary: "Light in brams hand at end should be back of his
## hand at the moment it's on the front".) As his mark answers the child's in
## the last picture: how far the back of his right hand is turned from the
## camera, each time his skeleton is posed while it glows (0: square to it;
## over 90: his palm is what's seen), and how far off the middle of the back
## of his hand the mark's lamp stands.
var _answer_on := false
var _answer_worst := -1.0
var _answer_best := 999.0
var _answer_n := 0

func _answer_measure() -> void:
	if not is_instance_valid(m) or not (m._bram is Figure3D) or m._cam == null:
		return
	var fig := m._bram as Figure3D
	var pf := fig.palm_frame("right")
	var to_cam := (m._cam.global_position - pf.origin).normalized()
	var off := rad_to_deg((-pf.basis.y.normalized()).angle_to(to_cam))
	_answer_worst = maxf(_answer_worst, off)
	_answer_best = minf(_answer_best, off)
	_answer_n += 1


func _process(delta: float) -> void:
	_t += delta
	if not _answer_on and is_instance_valid(m) and m.mark_answered and m._bram is Figure3D and (m._bram as Figure3D)._skel != null:
		_answer_on = true
		(m._bram as Figure3D)._skel.skeleton_updated.connect(_answer_measure)
		# (for as long as it glows: up, held, and most of its dying)
		get_tree().create_timer(WhiteSky.ANSWER_UP + WhiteSky.ANSWER_HOLD + 0.6, false).timeout.connect(func() -> void:
			if is_instance_valid(m) and m._bram is Figure3D and (m._bram as Figure3D)._skel.skeleton_updated.is_connected(_answer_measure):
				(m._bram as Figure3D)._skel.skeleton_updated.disconnect(_answer_measure)
			print("white_sky_test: his mark answers: the back of his hand %.0f to %.0f degrees off the camera over %d frames (under 90: its back is what's seen)" % [_answer_best, _answer_worst, _answer_n])
			if _answer_n > 0 and _answer_worst > 75.0:
				print("white_sky_test: FAIL: as his mark answers, the back of his hand is turned %.0f degrees from the camera: its light isn't seen on the back of his hand" % _answer_worst))
	if _tiny:
		if _tiny_frames % 10 == 0:
			_shrink()
		_tiny_frames += 1
	# ("fast=<n>" with "summon": the duel up to the Last Page played n times
	# as fast, by the game's own clock, and at its own pace from there; a
	# slow motion of the duel's own is left to run)
	if _fast > 1.0 and is_instance_valid(m) and not m._slowed:
		var want := 1.0 if (m.rose or m.page_called) else _fast
		if Engine.time_scale > 0.99 and not is_equal_approx(Engine.time_scale, want):
			Engine.time_scale = want
	# ("summon": the Summon's own video is tapped away a second in; it's
	# Gary's film, not the game's, and headless it runs a quarter of an hour)
	if _summon_only and is_instance_valid(m) and m._summon_clip:
		_clip_secs += delta
		# ("blend": two seconds of it left to play, to see it come up out of the light)
		if _clip_secs > (2.0 if _blend_stills else 1.0):
			m._skip_summon_clip()
	_clock()
	if m == null or m._done:
		return
	if _max > 0.0 and _t > _max:
		_max = 0.0
		await _still("max")
		print("white_sky_test: stopped at %.1f s (max)" % _t)
		# (16 December: "quick" with "max": the first two moves alone)
		if _quick:
			if not _hint_left.is_empty():
				print("white_sky_test: FAIL: the instruction was still on the screen after the move: %s" % [_hint_left])
				get_tree().quit(1)
				return
			print("white_sky_test: %d moves made as their instructions came up, and the instruction gone after each" % _asked.size())
		print("white_sky_test: the walk hint and a line up together %.1f s, overlapping %.1f s" % [_hint_with_line, _hint_under_line])
		# (2 December: a short run for the walk in alone says how near the hooded figure he got)
		print("white_sky_test: walked at the hooded figure %s: the nearest he got %.2f m while it stood (it goes at %.1f; it went for him coming near %s; his slowest walking at it %.2f m/s); glimpsed %s; %.1f m from the crater" % [
			str(_figure_tried), _figure_least, WhiteSky.FIGURE_GONE_AT, str(m.figure_fled), _figure_slowest, str(m.glimpse_seen), m._crater_dist()])
		get_tree().quit(0)
		return
	if _built_t < 0.0 and is_instance_valid(m._prep):
		_built_t = _t
	if _warm_t < 0.0 and m._prep_done:
		_warm_t = _t
	if _roam_t < 0.0 and m._roam:
		_roam_t = _t
	if _prompt_t < 0.0 and m._hint != null and m._hint.modulate.a > 0.9 and m._hint.text.contains("pick up"):
		_prompt_t = _t
	# (in his arms: the bundle his, lifted off the snow to his chest)
	if _stood_t < 0.0 and _prompt_t >= 0.0 and m._baby != null and m._bram != null and m._baby.get_parent() != m._set and m._baby.global_position.y - m._bram.global_position.y > 0.9:
		_stood_t = _t
	_watch_second_pass()
	_watch_third_pass()
	# (2 December: the child's card while it's still high ahead of him, and
	# as the picture starts in over his shoulder)
	if m._hand_on and m._mote_far > 0.2 and m._mote_far < 1.0 and not _stilled.has("card_from_afar"):
		_stilled["card_from_afar"] = true
		_still("card_from_afar")
	if m._hand_on and m._mote_far > 0.7 and m._mote_far < 1.0 and not _stilled.has("card_nearer"):
		_stilled["card_nearer"] = true
		_still("card_nearer")
	# walk on, the way the camera looks (the pad's up, as a key), whenever the
	# walk is his (4 November: he walks about freely, no longer held forward)
	# (14 November: left alone until the opening's wide shot has come down,
	# unless "hurry")
	# (30 November, night: nor while the picture at first light is still on
	# his hand and the page, _signed_dawn)
	# (2 December, Gary: "you can now walk through shadow hunter before he
	# disappears". The test only ever walked on up the way: it never did what
	# a player does when something stands in the snow, which is walk at it.
	# Now, the moment the hooded figure is seen on the way in, he's sent
	# straight at it, a tap on the snow at its feet, again every frame, until
	# it's gone; "nofigure" leaves it as it was, walking on past.)
	var at_figure := not _nofigure and not m._out and m._roam and m._glimpsing and is_instance_valid(m._hunter) and m._hunter.visible
	if _mis and m._roam:
		if not _mis_in and not m._out and m._open_k <= 0.0 and m._crater_dist() > WhiteSky.TEAR_AT + 1.0:
			_mis_in = true
			_mis_queue = _mis_targets("the walk in", 18.0, true)
		if not _mis_out and m._out and m._signed_k <= 0.0 and not m._hand_on and not m.hand_caught and m._crater_dist() < WhiteSky.HAND_AT - 1.0:
			_mis_out = true
			_mis_queue = _mis_targets("the walk out", 9.0, false)
	if _mis and m._roam and _mis_step(delta):
		pass
	elif at_figure:
		Input.action_release("move_up")
		m._move_target = Vector3(m._hunter.position.x, 0.0, m._hunter.position.z)
		_figure_tried = true
		_figure_least = minf(_figure_least, Vector2(m._flat.x - m._hunter.position.x, m._flat.z - m._hunter.position.z).length())
		# (2 December, night: his pace walking at it, once he's been at it a
		# second, gusts aside: nothing of the figure's may slow him now)
		_figure_secs += delta
		if _figure_secs > 1.0 and m._gust_k < 0.05 and m._climb_k > 0.97:
			_figure_slowest = minf(_figure_slowest, m._vel.length())
		if not _stilled.has("at_the_figure") and _figure_least < WhiteSky.FIGURE_GONE_AT + 1.5:
			_stilled["at_the_figure"] = true
			_still("at_the_figure")
	elif (_figure_tried or _mis_in) and m._roam and not m._out:
		# (and once it's gone, back to the way in by a tap on the snow at the
		# crater: he was turned to the figure, and "up" is the way he's facing)
		Input.action_release("move_up")
		# (29 December: walked at from there the crater can be straight through a
		# corner between two pieces of ice, and he stood in it for ever, one run in
		# five: a player steps back out and goes round, first one side, then the other)
		if m._flat.distance_to(_corner_at) > 0.02:
			_corner_at = m._flat
			_corner_t = 0.0
		else:
			_corner_t += delta
		if _corner_t > 1.2 and _round_t <= 0.0:
			_corners += 1
			_round_t = 2.2
			var on := Vector3(WhiteSky.CRATER.x - m._flat.x, 0.0, WhiteSky.CRATER.z - m._flat.z).normalized()
			_round_to = m._flat - on * 2.0 + on.cross(Vector3.UP) * (3.0 if _corners % 2 == 1 else -3.0) * ceilf(_corners * 0.5)
		if _round_t > 0.0:
			_round_t -= delta
			_corner_t = 0.0
			m._move_target = _round_to
		else:
			m._move_target = Vector3(WhiteSky.CRATER.x, 0.0, WhiteSky.CRATER.z)
	elif _mis_out and m._roam and m._out:
		# (the same on the walk out, after the mischief: on out of the bowl the
		# way the walk out goes, by a tap on the snow beyond the rim)
		Input.action_release("move_up")
		var away: Vector3 = -m._ad
		m._move_target = Vector3(WhiteSky.CRATER.x + away.x * 16.0, 0.0, WhiteSky.CRATER.z + away.z * 16.0)
	elif m._roam and (_hurry or (m._open_k <= 0.0 and m._signed_k <= 0.0)):
		Input.action_press("move_up")
	else:
		Input.action_release("move_up")
	# the lines: read for a moment, then tap
	var ov := m._ov
	# (6 December, the critic's 10: the walk hint never under the line)
	if ov != null and m._hint != null and m._hint.modulate.a > 0.3 and ov._line.modulate.a > 0.3 \
			and ov._line.text != "" and m._hint.text != "":
		var hr: Rect2 = m._hint.get_global_rect()
		var lr: Rect2 = ov._line.get_global_rect()
		_hint_with_line += delta
		if hr.intersects(lr):
			_hint_under_line += delta
	# (1 December: "listen" leaves Morrowen's first line to be heard out, not
	# tapped past: thirteen seconds of it, the walk going on under it. With
	# "hurry" that's the man who walks from the first second and listens: the
	# sky must tear for where he is, and the hooded figure be seen.)
	if ov != null and ov._waiting and not (_listen and not m._line_over):
		_line_t += delta
		if _line_t > 1.6:
			_line_t = 0.0
			ov._next.emit()
	else:
		_line_t = 0.0
	# the pick-up prompt: tap it after a beat
	if m._hint.modulate.a > 0.9 and m._hint.text.contains("pick up"):
		_hold_hint += delta
		if _hold_hint > 1.0:
			m._tapped = true
			_hold_hint = 0.0
			# (6 December, the critic's 15: the pick-up, frame by frame, to see
			# it isn't from straight above)
			for pair in [["lift_a", 0.6], ["lift_b", 1.3], ["lift_c", 2.0], ["lift_d", 2.7], ["lift_e", 3.4]]:
				_once(String(pair[0]), float(pair[1]))
	if m._move_line_on and not _line_was:
		_move_lines += 1
	_line_was = m._move_line_on
	# (7 December) the Warg at the child: as it gathers, his back to it as it
	# comes, the blow, his turn back; the card he draws coming into his hand;
	# the Veilfox's Mirage at him past his Totem, and down on his knee
	if m.shield_gathered:
		_once("shield_gather_a", 0.1)
		_once("shield_gather_b", 0.55)
	# (8 December: both his turns made in the picture; strips of them, to be
	# drawn at --fixed-fps 30)
	if m.shield_taken:
		for i in 12:
			_once("shield_turn_%02d" % i, float(i) * 0.067)
	if m.shield_round_deg > 0.0:
		for i in 12:
			_once("shield_round_%02d" % i, 0.02 + float(i) * 0.1)
	# (22 December: the Warg gathered while the player chooses; the tap, its
	# spring and "Get back."; and the Totem landing in its way)
	if m._coiled or m.coil_began >= 0.0:
		for i in 8:
			_once("tapsays_coil_%02d" % i, 0.1 + float(i) * 0.6)
	# (the ember at its jaws: as it reaches its mark, and at each growl)
	if m.coiled_at >= 0.0:
		_once("tapsays_ember_mark", 0.0)
		# (22 December, night: gathered and lit in the shot behind him, then up)
		for i in 4:
			_once("tapsays_gather_%02d" % i, 0.12 + float(i) * 0.3)
	if m.coil_growls > 0:
		_once("tapsays_ember_%d" % m.coil_growls, 0.0)
		_once("tapsays_rock_%d" % m.coil_growls, 0.2)
	# (the Totem's light crossing to it, its breaking against it, the furrow)
	if m.blade_at >= 0.0:
		for i in 8:
			_once("tapsays_blade_%02d" % i, float(i) * 0.1)
	if m.tap_rescued:
		for i in 12:
			_once("tapsays_rescue_%02d" % i, 0.03 + float(i) * 0.12)
	if m.sprang_to >= 0.0:
		for i in 10:
			_once("tapsays_landed_%02d" % i, 0.03 + float(i) * 0.2)
	if m.hour_face_seen:
		for i in 5:
			_once("tapsays_face_%02d" % i, 0.05 + float(i) * 0.55)
	# (the critic's G9: through the shot held over his shoulder, from the call
	# to the cut to the Totem, his head stays in the picture)
	if m.rescue_call_at >= 0.0 and m.rescue_cut_at < 0.0 and is_instance_valid(m._dir_f) and m._dir_f.cam != null:
		_hold_frames += 1
		var cam3: Camera3D = m._dir_f.cam
		var head: Vector3 = m._bram_head()
		var vp := cam3.get_viewport().get_visible_rect().size if cam3.get_viewport() != null else Vector2(1280, 720)
		if cam3.is_position_behind(head):
			_bram_out_in_hold += 1
		else:
			var at := cam3.unproject_position(head)
			_hold_w = vp.x
			_hold_at.append("%.0f,%.0f" % [at.x, at.y])
			# (the critic's 14: the place his Totem is called into, in the
			# picture when its light comes)
			var place: Vector3 = (m._dir_f.slots[0][WhiteSkyDuel.PLAY_CALL_SLOT] as Node3D).global_position + Vector3(0, 1.0, 0)
			_place_at.append("%.0f" % (cam3.unproject_position(place).x if not cam3.is_position_behind(place) else -9999.0))
			# (well out: past the picture's edge by 3% of its width. At the
			# call itself his head is at the very edge for a frame or two,
			# the wind-up of his throw; the lean had it a tenth of the
			# picture's width outside)
			var edge := vp.x * 0.03
			if at.x < -edge or at.x > vp.x + edge or at.y < -edge or at.y > vp.y + edge:
				_bram_out_in_hold += 1
	# (the critic's G31: through the low shot up the Totem after the held
	# one, where the top of its model stands in the picture, down it: 0 its
	# top, 1 its foot. Not the Hour's: its face is the close-up that follows.)
	if _serpent and m.rescue_cut_at >= 0.0 and m._t >= m.rescue_cut_at + 0.05 and m._t <= m.rescue_cut_at + 1.5 and m._asking == "" and is_instance_valid(m._dir_f) and m._dir_f.cam != null:
		var hs = m._dir_f.slots[0][WhiteSkyDuel.PLAY_CALL_SLOT]
		var tp: Vector3 = m._model_top(hs)
		var c3: Camera3D = m._dir_f.cam
		if tp != Vector3.INF and c3.get_viewport() != null:
			var vh := c3.get_viewport().get_visible_rect().size.y
			_head_at.append(-1.0 if c3.is_position_behind(tp) else snappedf(c3.unproject_position(tp).y / maxf(1.0, vh), 0.01))
			var wg = m._warg_slot
			if wg != null and is_instance_valid(wg):
				var wp: Vector3 = (wg as Node3D).global_position + Vector3(0, 0.9, 0)
				var vw := c3.get_viewport().get_visible_rect().size.x
				var sp2 := c3.unproject_position(wp)
				_warg_in.append("%.2f,%.2f" % [sp2.x / maxf(1.0, vw), sp2.y / maxf(1.0, vh)])
			var sp3 := c3.unproject_position(tp)
			_head_x.append(snappedf(sp3.x / maxf(1.0, c3.get_viewport().get_visible_rect().size.x), 0.01))
	# ("only=...savestrip", the critic's G25: every frame drawn from the
	# Totem's call to the child's face in the glass: the light crossing, the
	# Warg thrown, the hold, the cut to the Totem and the cut to the face)
	if _strip == 0 and _only.contains("savestrip") and m.rescue_call_at >= 0.0 and DisplayServer.get_name() != "headless":
		_save_strip()
	# ("only=...rockstrip", 23 December: every frame of its first rock on a
	# growl, from the high shot; "only=...earlystrip": every frame from a tap
	# made while the cards are coming up to the cut over his shoulder)
	if not _strips.has("rock") and _only.contains("rockstrip") and m.coil_growl_at.size() >= 1 and DisplayServer.get_name() != "headless":
		_frames_strip("rock", 13, func() -> bool: return false)
	if not _strips.has("early") and _only.contains("earlystrip") and _early_done and DisplayServer.get_name() != "headless":
		_frames_strip("early", 14, func() -> bool: return m.tap_rescued)
	# ("only=...facecut": every frame drawn from under a second before the cut
	# to the child's face in the glass to three frames after it: the frame the
	# cut is made in was drawn a frame late until 22 December, _face_cut_frames)
	if _facecut == 0 and _only.contains("facecut") and m.rescue_cut_at >= 0.0 and m._t >= m.rescue_cut_at + 0.7 and DisplayServer.get_name() != "headless":
		_face_cut_frames()
	# (8 December: "Get back from him." after the blow, at the Warg)
	if m.beat_lines_said.has("charge") and WhiteSky.charge_after_blow and WhiteSkyDuel.shield_first:
		for pair in [["shield_warn_a", 0.05], ["shield_warn_b", 0.5], ["shield_warn_c", 1.1], ["shield_warn_d", 1.8]]:
			_once(String(pair[0]), float(pair[1]))
	# (8 December, evening: "Not yet. Not yet." from under the blow, through
	# his turn back, to the cut over his shoulder and the Warg coming again;
	# and the Warg giving ground as his Totem is called)
	if m.not_yet_at >= 0.0:
		for i in 16:
			_once("eve_notyet_%02d" % i, float(i) * 0.3)
	# (8 December, night: no line at the blow now; his breath bowed over the
	# child, his turn back and the cut over his shoulder; and "Not yet. Not
	# yet." on his knee, before "Write it in my name, then.")
	if m.shield_taken and WhiteSky.not_yet_at_page:
		for i in 10:
			_once("night_round_%02d" % i, 0.3 + float(i) * 0.3)
	if m.not_yet_page_at >= 0.0:
		for i in 8:
			_once("night_page_%02d" % i, float(i) * 0.6)
	if m.warg_at_call >= 0.0:
		for i in 6:
			_once("eve_wargback_%02d" % i, 0.05 + float(i) * 0.3)
	if m.shield_taken and _blow_at < 0.0:
		_blow_at = _t
	if m.shield_taken:
		for pair in [["shield_a", 0.0], ["shield_b", 0.12], ["shield_c", 0.24], ["shield_d", 0.36], ["shield_e", 0.5],
				["shield_f", 0.7], ["shield_g", 0.95], ["shield_h", 1.3], ["shield_i", 1.8], ["shield_j", 2.4], ["shield_k", 3.0]]:
			_once(String(pair[0]), float(pair[1]))
	if m.draws_shown > 0:
		for pair in [["shield_draw_a", 0.2], ["shield_draw_b", 0.45], ["shield_draw_c", 0.8], ["shield_draw_d", 1.3]]:
			_once(String(pair[0]), float(pair[1]))
	if m._life_strikes >= 2:
		for pair in [["shield_down_a", 0.0], ["shield_down_b", 0.35], ["shield_down_c", 0.7], ["shield_down_d", 1.1], ["shield_down_e", 1.6], ["shield_down_f", 2.3]]:
			_once(String(pair[0]), float(pair[1]))
	# (when the kept early tap's move was made: looked at every frame, not
	# only while something's asked for, which gave the time of the next ask;
	# the critic's G24)
	if _early_done and _early_played < 0.0 and m.tap_rescued:
		_early_played = _t
	# the player's three moves: a tap off the mark first (nothing happens),
	# then the move, a second after it's asked for
	var ask := m.asking()
	if ask != "":
		if _asked.is_empty() or _asked[-1][0] != ask:
			_asked.append([ask, _t, -1.0])
			_ask_hold = 0.0
			_missed = false
			_still_later("ask_" + ask, 1.4)
		if m._hint.modulate.a > 0.9:
			_ask_hold += delta
		# ("quick": the move made the frame after its instruction begins to
		# come up, with no stray tap first)
		if _quick and m.hint_shown and float(_asked[-1][2]) < 0.0:
			_quick_frames += 1
			if _quick_frames >= 2:
				_missed = true
				_ask_hold = 2.1
		else:
			_quick_frames = 0
		if ask == "call" and m._hint.modulate.a > 0.5:
			_hints_at_call += 1
		# ("earlytap": on the card while his hand is still coming up, three
		# frames after it's in the picture; the test makes no other move)
		if _early_tap and ask == "call" and not _early_done and m._hand_lit.size() > 0 and m._hint.modulate.a < 0.05:
			var want: Control = m._hand_lit[0]
			for c in m._hand_lit:
				if is_instance_valid(c) and String(c.id) == String(WhiteSkyDuel.PLAY_CHOICE[1 if _serpent else 0]):
					want = c
			# (once the card is in the picture: the Serpent is drawn in after the Hour)
			if is_instance_valid(want) and want.modulate.a > 0.9 and want.get_global_rect().get_center().y < get_viewport().get_visible_rect().size.y:
				_early_frames += 1
			# (and down in his hand, if it's the one drawn in: a tap on it in
			# flight isn't kept, the critic's G20)
			if _early_frames >= 3 and (want != m._draw_card or m._t >= m._draw_lands):
				_early_done = true
				_early_at = _t
				_asked[-1][2] = _t
				m._tap_at = want.get_global_rect().get_center()
				m._tapped = true
				print("white_sky_test: tapped the card as his hand was coming up")
		# ("earlyghost", the critic's G20: a tap where the drawn card waits
		# unseen, up and to the right of his hand, before it flies in. It
		# mustn't be kept: nothing is there to be tapped yet.)
		if _early_ghost and ask == "call" and not _ghost_done and is_instance_valid(m._draw_card) and m._draw_card.modulate.a < 0.1 and m._t < m._draw_lands:
			_ghost_done = true
			m._tap_at = m._draw_card.get_global_rect().get_center()
			m._tapped = true
			print("white_sky_test: tapped where the drawn card waits unseen (%d, %d)" % [int(m._tap_at.x), int(m._tap_at.y)])
		if _ask_hold > 0.6 and not _missed:
			_missed = true
			m._tap_at = Vector2(6, 6)
			m._tapped = true
		if _ask_hold > (_dither if ask == "call" and _dither > 0.0 else 2.0) and not (_early_tap and ask == "call"):
			_asked[-1][2] = _t
			_ask_hold = 0.0
			_hint_check = _t + 2.5
			# ("serpent": the other of the first move's two cards, by a tap on it)
			var other: Control = null
			if ask == "call" and _serpent:
				for c in m._hand_lit:
					if is_instance_valid(c) and String(c.id) == String(WhiteSkyDuel.PLAY_CHOICE[1]):
						other = c
			if other != null:
				m._tap_at = other.get_global_rect().get_center()
				m._tapped = true
			else:
				m.play_move()
	elif not _asked.is_empty() and float(_asked[-1][2]) < 0.0:
		# (no longer asking, and the test didn't make the move: the stray tap did)
		_miss_failed.append(_asked[-1][0])
		_asked[-1][2] = _t
	# (16 December) the instruction gone a little after the move was made
	# (unless the next one's is up by then)
	if _hint_check > 0.0 and _t >= _hint_check:
		_hint_check = -1.0
		if not m.hint_shown and m._hint.modulate.a > 0.01 and not _asked.is_empty():
			_hint_left.append("%s (%.2f)" % [String(_asked[-1][0]), m._hint.modulate.a])
	if is_instance_valid(m._screen) and m._screen.game != null and not _filmed:
		_filmed = true
		m._screen.game.logged.connect(func(t: String, who: int) -> void:
			print("  [duel %5.1fs] %s%s" % [_t, "    " if who == 1 else "", t])
			if who == 0 and t.contains(" calls ") and not t.contains("calls down"):
				if _first_call == "":
					_call_at = _t
					for i in m._screen.game.players[0].slots.size():
						if m._screen.game.players[0].slots[i] != null:
							_first_slot = i
				_first_call = t if _first_call == "" else _first_call
			if t.contains("Blazehound is knocked out"):
				_hound_broke = true
			if who == 0 and t.contains("calls down") and t.contains(WhiteSkyDuel.summon_name()):
				_called = true
				_still_later("summon", 1.5)
				_still_later("summon_b", 3.5))
		_still_later("duel_start", 2.0)
	if _skip and _t > _skip_at and not m._skipping:
		m.skip()
	if (_call_tap >= 0.0 or _call_skip >= 0.0) and not m._skipping:
		if _call_from < 0.0 and m.calls_said.size() >= 1:
			_call_from = _t
		elif _call_from >= 0.0:
			if _call_tap >= 0.0 and not _call_tapped and _t - _call_from >= _call_tap and m._ov != null:
				_call_tapped = true
				print("white_sky_test: tapped %.2f s into his call" % (_t - _call_from))
				m._ov._next.emit()
			if _call_skip >= 0.0 and not _call_tapped and _t - _call_from >= _call_skip:
				_call_tapped = true
				print("white_sky_test: Skip pressed %.2f s into his call" % (_t - _call_from))
				m.skip()
	if _skip_out >= 0.0 and m._out and not m._skipping:
		if _skip_out_from < 0.0:
			_skip_out_from = _t
		elif _t - _skip_out_from > _skip_out:
			m.skip()
	if _t >= _next_still:
		# ("strikes": a still every `every` s only while a blow is being
		# struck, from its gathering to a second and a half after it lands;
		# one every 3 s otherwise, so the duel's blows can be looked at
		# closely without drawing the whole of it)
		_next_still = _t + (every if not _strikes_only or _strike_on() else 3.0)
		# ("from=<s>": none of the stills by the clock before that, to look
		# at the end of something without drawing its beginning)
		if _t >= _from:
			_still("t%05.1f" % _t)


## The child put straight into his coat, held in his left arm as WhiteSky's
## pick-up and _tuck leave it (the duel played on its own has no pick-up).
func _carry(ws: WhiteSky) -> void:
	if not (ws._bram is Figure3D) or not is_instance_valid(ws._baby):
		return
	var fig := ws._bram as Figure3D
	ws._baby.reparent(fig._pivot, false)
	ws._baby.basis = Basis(Vector3.UP, -PI * 0.5)
	# (where the pick-up leaves it, and his arm under it: 16 November)
	ws._baby.position = ws._tuck_point(fig)
	ws.hold_tucked(fig, 0.01)
	var glow := ws._baby.get_node_or_null("MarkGlow") as OmniLight3D
	if glow != null:
		glow.light_energy = 0.15


var _facecut := 0
var _bram_out_in_hold := 0    # frames of the held shot with his head outside the picture
var _hold_frames := 0
var _hold_at: Array = []      # where his head was in the picture, each frame of it
var _hold_w := 1920.0         # the picture's width as it was measured
var _place_at: Array = []     # where the Totem's place was in the picture, each frame of it
var _bed := false             # ("bed=<sound>")
var _early_tap := false       # ("earlytap")
var _head_at: Array = []      # (the Serpent's low shot) where its model's top stood down the picture, each frame
var _head_x: Array = []       # ...and across it
var _warg_in: Array = []      # ...and the Warg's middle, across and down
var _early_ghost := false     # ("earlyghost")
var _ghost_done := false
var _early_done := false
var _early_frames := 0
var _early_played := -1.0     # when the kept tap's move was made
var _early_at := -1.0
var _dither := -1.0           # ("dither=<s>")
var _hints_at_call := 0       # how many frames the first call's instruction was up

## Every frame up to the cut to the child's face in the Hour's glass and three
## after it, each drawn and kept: "facecut_NN.png", "_face" on those from the
## cut on. The first "_face" one is the frame the cut is made in: it must be
## the close-up, not the shot before with the glass's clean face already on.
func _face_cut_frames() -> void:
	_facecut = 1
	DrawHold.hold()
	var n := 0
	var after := 0
	while n < 30 and after < 3 and is_instance_valid(m):
		await RenderingServer.frame_post_draw
		n += 1
		get_viewport().get_texture().get_image().save_png(out_dir.path_join("facecut_%02d%s.png" % [n, "_face" if m.hour_face_seen else ""]))
		if m.hour_face_seen:
			after += 1
	DrawHold.release()
	_facecut = 2


## Every frame from the Totem's call at the first move to four after the
## cut to the child's face (or sixty, if that never comes), each drawn and
## kept: "strip_NN.png", with "_low" from the cut to the Totem's own shot
## and "_face" from the cut to the face. The stills (_still) are each two or
## three frames late and can't be nearer together than that.
var _strip := 0

func _save_strip() -> void:
	_strip = 1
	DrawHold.hold()
	var n := 0
	var after := 0
	while n < 60 and after < 4 and is_instance_valid(m):
		await RenderingServer.frame_post_draw
		n += 1
		var tag := "_face" if m.hour_face_seen else ("_low" if m.rescue_cut_at >= 0.0 else "")
		get_viewport().get_texture().get_image().save_png(out_dir.path_join("strip_%02d%s.png" % [n, tag]))
		if m.hour_face_seen:
			after += 1
	DrawHold.release()
	_strip = 2
	print("white_sky_test: the save drawn frame by frame: %d frames" % n)


## `n` frames from now, each drawn and kept, "<name>_NN.png"; three more
## once `until` says so, and then it stops.
var _strips := {}

func _frames_strip(nm: String, n: int, until: Callable) -> void:
	_strips[nm] = true
	DrawHold.hold()
	var i := 0
	var after := 0
	while i < n and after < 3 and is_instance_valid(m):
		await RenderingServer.frame_post_draw
		i += 1
		get_viewport().get_texture().get_image().save_png(out_dir.path_join("%s_%02d.png" % [nm, i]))
		if until.call():
			after += 1
	DrawHold.release()


## A still of one of the new moments, once.
func _once(label: String, secs: float) -> void:
	# (`only=<word>`: only the named stills with that in their names, to look
	# again at one moment without drawing the rest)
	# (22 December: several words, with commas between)
	if _only != "":
		var wanted := false
		for word in _only.split(",", false):
			wanted = wanted or label.contains(word)
		if not wanted:
			return
	if not _stilled.has(label):
		_stilled[label] = true
		_still_later(label, secs)


## What 15 November added, watched as it plays (the flashes of the fight,
## the walk out, the mark, the title) ...
var _skip_out := -1.0
var _skip_out_from := -1.0
## (15 November) the first move's choice of two cards: "serpent" taps the
## other one; what was called, and that the hound broke to it
var _serpent := false
var _page_only := false
var _first_call := ""
var _hound_broke := false
## (15 November, evening) when the shot down at the child came, and whether
## the child was still crying then
var _child_cry_at := -1.0
var _child_crying := false
var _pack_checked := false
var _knee_done := false
var _pack_left: Array = []
var _flash_seen := 0
var _fan_most := 0
var _long_buzz := false
var _out_from := -1.0
var _out_walked := 0.0
var _out_stood := 0.0
var _hunter_near := INF
var _seal_at := Vector2.ZERO
## (15 November, later) "Come on then, Sprout." over the start of the walk
## out: when it came up and when it was last up, whether it ever waited for
## a tap or took one, the press on the screen put in under it, and whether
## it was left up over a skip
var _sprout_from := -1.0
var _sprout_to := -1.0
var _sprout_caught := false
var _sprout_pressed := false
var _sprout_stuck := false
var _sprout_after_hand := false   # (it came once the small hand had taken its card)
## (15 November, later still) Bram's lines at the duel's beats (BEAT_LINES):
## when each was seen on the screen, and whether a move's prompt was ever up
## under one
var _beat_seen := {}
var _beat_under_prompt := false

func _watch_third_pass() -> void:
	_fan_most = maxi(_fan_most, m._bram_fan.size())
	if int(Haptics.last[0]) == int(Haptics.LONG[0]):
		_long_buzz = true
	if m.flashes > _flash_seen:
		_flash_seen = m.flashes
		_still_later("flash_%d_early" % _flash_seen, 0.1)   # (7 December: what breaks, before it does)
		_still_later("flash_%d" % _flash_seen, 0.35)
	if m._out and is_instance_valid(m._bram):
		if _out_from < 0.0 and m._white.modulate.a < 0.5:
			_out_from = _t
			_still_later("out_first_light", 1.2)
		var ov: CineOverlay = m._ov
		if ov != null and ov.passing and ov._line.text.contains("Sprout"):
			if m._skipping:
				_sprout_stuck = true
			if _sprout_from < 0.0:
				_sprout_from = _t
				_sprout_after_hand = m.hand_caught
				_still_later("out_line", 0.6)
			_sprout_to = _t
			if ov._waiting or ov._catch.mouse_filter != Control.MOUSE_FILTER_IGNORE:
				_sprout_caught = true
			# (a press on the screen under it, as a player setting off would
			# make: it's the walk's, and the line stays)
			if not _sprout_pressed and _t - _sprout_from > 0.7 and not m._skipping:
				_sprout_pressed = true
				for down: bool in [true, false]:
					var ev := InputEventMouseButton.new()
					ev.button_index = MOUSE_BUTTON_LEFT
					ev.pressed = down
					ev.position = get_viewport().get_visible_rect().size * Vector2(0.5, 0.2)
					get_viewport().push_input(ev)
		if m._roam:
			_out_walked = maxf(_out_walked, m._crater_dist())
			if is_instance_valid(m._hunter) and m._hunter.visible:
				_hunter_near = minf(_hunter_near, m._hunter.position.distance_to(m._bram.position))
		if m._hand_k > 0.9 and m._tiny_rise > 0.9 and m._tiny_curl < 0.2:
			_once("out_hand_open", 0.1)
		if m._tiny_curl > 0.9:
			_once("out_hand_closed", 0.5)
		if m.card_whitened:
			_once("out_card_white", 0.1)
		if m.walked_out:
			_once("out_hunter_watching", 1.5)
		if m.hunter_gone:
			_once("out_hunter_gone", 1.5)
			# (4 December: "out_mark_light" was timed from the hunter burning at
			# the duel's end, which has long since moved, and came in the
			# middle of first light on an empty sky; the mark's own stills are
			# answer_a to answer_c, at its answering)
	# (his lines at the duel's beats)
	var lov: CineOverlay = m._ov
	if lov != null and lov._line.modulate.a > 0.5:
		for key: String in WhiteSky.BEAT_LINES:
			if lov._line.text.contains(String(WhiteSky.BEAT_LINES[key].say)):
				if not _beat_seen.has(key):
					_beat_seen[key] = _t
					_still_later("line_" + key, 0.5)
					# (Gary's 26 - b: the charge's line as it first shows, over the
					# Warg gathering itself)
					if key == "charge" and (_only == "" or "line_charge_first".contains(_only)):
						_still_later("line_charge_first", 0.05)
				if key != "rise" and m._hint != null and m._hint.modulate.a > 0.5:
					_beat_under_prompt = true
		# (6 December: his decision, said before the hold now, WhiteSky._decide)
		if m.decided and lov._line.text.contains(String(WhiteSky.MOVE_LINES[WhiteSkyDuel.PLAY_GATES[-1]].say)):
			_once("line_decide", 0.3)
	# (the Last Page: the calling, the arrival, the blow)
	if m.page_called:
		for pair in [["page_call_a", 0.5], ["page_call_b", 1.4], ["page_call_c", 2.2], ["page_call_d", 3.2]]:
			_once(String(pair[0]), float(pair[1]))
	if m.page_arrived:
		for pair in [["page_arrive_a", 0.4], ["page_arrive_b", 1.3], ["page_arrive_c", 2.2], ["page_arrive_d", 3.1]]:
			_once(String(pair[0]), float(pair[1]))
	if m.page_blown:
		_once("page_blow_a", 0.1)
		_once("page_blow_b", 0.4)
	# (15 November, evening) his word to the child, down into his coat; the
	# end of the duel: the pack wiped out, the hunter burned away, Orlanthe
	# back up its light
	# ("knee_only": stop once his word to the child has been seen, for a
	# quick look at it)
	if "knee_only" in OS.get_cmdline_user_args() and _stilled.has("knee_child_b") and not _knee_done:
		_knee_done = true
		get_tree().create_timer(2.0).timeout.connect(func() -> void: get_tree().quit(0))
	if m.to_child_shot:
		_once("knee_child_a", 0.4)
		_once("knee_child_b", 1.6)
		if _child_cry_at < 0.0 and m._cry != null:
			_child_cry_at = _t
			_child_crying = m._cry.playing
	if m.pack_wiped > 0:
		_once("fin_pack_a", 0.15)
		_once("fin_pack_b", 0.7)
		_once("fin_pack_c", 1.4)
	if m.cards_burned:
		_once("fin_hunter_a", 0.2)
		_once("fin_hunter_b", 0.9)
		_once("fin_hunter_c", 1.5)
		_once("fin_hunter_d", 2.1)
		_once("fin_hunter_e", 2.7)
	# (30 November, night: the Last Page signed, held down: _sign_page)
	if m.sign_begun > 0:
		_once("sign_a_begun", 0.5)
		_once("sign_b_half", 1.1)
		_once("sign_c_nearly", 1.75)
	if m.signed:
		_once("sign_d_signed", 0.1)
	if m.leaf_fell:
		_once("fin_leaf_a", 0.7)
		_once("fin_leaf_b", 1.4)
		_once("fin_leaf_c", 1.9)
		_once("fin_leaf_d", 2.4)
	if m._out and m._signed_go and m._paging:
		_once("dawn_p1_hand_up", WhiteSky.LOOK_UP - 0.1)
		_once("dawn_p2_turned_over", WhiteSky.LOOK_UP + WhiteSky.LOOK_TURN + 0.1)
		_once("dawn_p3_card_white", WhiteSky.PAGE_T_OPEN + WhiteSky.PAGE_CARD_SECS * WhiteSky.PAGE_WHITE_AT - 0.05)
		_once("dawn_p4_page_opening", WhiteSky.PAGE_T_OPEN + WhiteSky.PAGE_CARD_SECS * 0.7)
		_once("dawn_p5_his_page", WhiteSky.PAGE_T_CARD + 0.3)
		# (4 December: at its name gone to ink, the page still on his hand)
		_once("dawn_p6_name_dark", WhiteSky.PAGE_NAME_DARK + 0.05)
		_once("dawn_p7_to_his_coat", WhiteSky.PAGE_T_AWAY + WhiteSky.POCKET_ACROSS * 0.7)
		_once("dawn_p8_in", WhiteSky.PAGE_T_AWAY + WhiteSky.POCKET_ACROSS + WhiteSky.POCKET_SLIDE * 0.6)
	elif m._out and m._signed_go:
		_once("dawn_a_hand_coming_up", 0.7)
		_once("dawn_a2_turning", WhiteSky.LOOK_UP + WhiteSky.LOOK_TURN * 0.5)
		_once("dawn_b_his_hand", WhiteSky.LOOK_UP + WhiteSky.LOOK_TURN + 0.3)
		_once("dawn_b2_gone_dark", WhiteSky.SIGNED_HANG - 0.15)
		_once("dawn_c_coming_down", WhiteSky.SIGNED_HANG + WhiteSky.SIGNED_DOWN * 0.5)
		_once("dawn_d_the_page", WhiteSky.SIGNED_HANG + WhiteSky.SIGNED_DOWN + 0.3)
		_once("dawn_e_the_page_dark", WhiteSky.SIGNED_HANG + WhiteSky.SIGNED_DOWN + WhiteSky.SIGNED_LEAF - 0.1)
		_once("dawn_f_out", WhiteSky.SIGNED_HANG + WhiteSky.SIGNED_DOWN + WhiteSky.SIGNED_LEAF + WhiteSky.SIGNED_OUT * 0.5)
		_once("dawn_g_walk", WhiteSky.SIGNED_HANG + WhiteSky.SIGNED_DOWN + WhiteSky.SIGNED_LEAF + WhiteSky.SIGNED_OUT + 0.4)
	if m.sent_said:
		_once("sent_a", 1.0)
		_once("sent_b", 3.6)
	# (1 December: the sky tearing for where he is; his mark answering the boy's)
	if m.tore_at >= 0.0:
		_once("tear_a", 0.6)
		_once("tear_b", 2.2)
	if m.mark_answered:
		_once("answer_a", WhiteSky.ANSWER_UP * 0.6)
		_once("answer_b", WhiteSky.ANSWER_UP + 0.3)
		_once("answer_c", WhiteSky.ANSWER_UP + WhiteSky.ANSWER_HOLD + WhiteSky.ANSWER_DOWN * 0.7)
	# (30 November, evening: the Last Page closes, _page_closes)
	if m.page_closed:
		_once("fin_close_a_still", 0.3)
		_once("fin_close_b_gather", WhiteSky.END_STILL + 0.5)
		_once("fin_close_c_gather", WhiteSky.END_STILL + 1.2)
	if m.book_shut:
		_once("fin_close_d_shut", 0.12)
		_once("fin_close_e_shut", 0.5)
	if m.page_departed:
		_once("fin_depart_a", 0.5)
		_once("fin_depart_b", 1.3)
		_once("fin_depart_c", 1.9)
		_once("fin_depart_d", WhiteSky.END_RISE + 0.25)
		if not _pack_checked and is_instance_valid(m._screen) and m._screen.field != null:
			_pack_checked = true
			for i in m._screen.field.slots[1].size():
				var sl = m._screen.field.slots[1][i]
				if sl != null and String(sl.card_id) != "" and sl.model != null and is_instance_valid(sl.model) and sl.model.visible and not sl.dying:
					_pack_left.append(String(sl.card_id))
	if m.mark_held:
		_once("mark_held", 0.4)
	if m.title_shown:
		_once("title", 2.8)
	var held := SealMark.held(get_tree())
	if held != null:
		_seal_at = held.at


## ... and checked at the end (`skipped`: only what a skipped memory still shows).
func _third_pass(skipped: bool) -> bool:
	var fails: Array = []
	var held := SealMark.held(get_tree())
	for where: String in _real:
		var r: Array = _real[where]
		print("white_sky_test: the walk out, %s: %d frames, %.0f ms in all, the longest %.0f ms (at %.1f s)" % [where, int(r[0]), float(r[3]), float(r[1]), float(r[2])])
	print("white_sky_test: the walk out's first things made under the white: %s" % str(m.warmed_out))
	print("white_sky_test: the end: the mark held on black %s (at %.2f, %.2f), the title shown %s" % [str(held != null), _seal_at.x, _seal_at.y, str(m.title_shown)])
	if not m.mark_held or held == null or held.k < 0.9:
		fails.append("the mark wasn't left up on the black")
	elif absf(_seal_at.x - 0.5) > 0.21 or _seal_at.y < 0.2 or _seal_at.y > 0.44:
		fails.append("the held mark is at (%.2f, %.2f), where the title or a caption goes" % [_seal_at.x, _seal_at.y])
	if not m.title_shown:
		fails.append("the title wasn't shown")
	if _hint_under_line > 0.3:
		fails.append("the walk hint sat on Morrowen's line for %.1f s" % _hint_under_line)
	elif TitleScreen.has_art() and not m.title_backdrop:
		fails.append("the title came up without the title screen's painting behind it")
	if not skipped:
		# (15 November, evening) his word to the child was filmed down at the
		# child, crying as he began it; and the end of the duel played out
		print("white_sky_test: \"%s\": the shot down at the child %s, the child crying as it began %s" % [
			String(WhiteSky.BEAT_LINES.knee.say), str(m.to_child_shot), str(_child_crying)])
		if not m.to_child_shot:
			fails.append("his word to the child wasn't filmed down at the child")
		elif m._cry != null and not _child_crying:
			fails.append("the child had stopped crying before he spoke to it")
		print("white_sky_test: the end of the duel: %d of the pack wiped out by the light, the hunter's cards burned %s, the hunter burned away %s, Orlanthe gone back up %s, done %s" % [
			m.pack_wiped, str(m.cards_burned), str(m.hunter_burned), str(m.page_departed), str(m.finale_done)])
		if m.pack_wiped < 1 or not m.cards_burned or not m.hunter_burned or not m.page_departed or not m.finale_done:
			fails.append("the end of the duel: %d wiped out, cards burned %s, hunter burned %s, Orlanthe up %s, done %s" % [
				m.pack_wiped, str(m.cards_burned), str(m.hunter_burned), str(m.page_departed), str(m.finale_done)])
		for id in _pack_left:
			fails.append("one of the pack (%s) still stood as Orlanthe went back up" % id)
		# (30 November, evening, Gary: "When the summon is finished give it a
		# better ending with better sound effects") her pages come back to her
		# book, the book shuts, and she goes up her light, each with its sound
		print("white_sky_test: the Last Page closes: played %s, %d pages drawn back to her book, the book shut %s, her going heard in its own sound %s" % [
			str(m.page_closed), m.pages_gathered, str(m.book_shut), str(m.ascend_heard)])
		if not m.page_closed or m.pages_gathered < 10 or not m.book_shut:
			fails.append("the Last Page's ending: played %s, %d pages gathered, the book shut %s" % [str(m.page_closed), m.pages_gathered, str(m.book_shut)])
		if Sfx.has_file("page_ascend") and not m.ascend_heard:
			fails.append("Orlanthe went up her light without her own sound (page_ascend)")
		# (30 November, night: Gary's "1 yes 2 yes 3 yes 4 yes 5 yes") the
		# Last Page signed by being held down; one page left, coming down as
		# she goes and lying in the snow at first light; the mark on his hand;
		# his music for the quiet after, if he's made it
		print("white_sky_test: the Last Page signed: begun %d, let go of %d, signed %s; a page left: fell %s, lies in the snow %s; the mark on his hand %s; his music after %s (white_sky_after there: %s)" % [
			m.sign_begun, m.sign_let_go, str(m.signed), str(m.leaf_fell), str(m.leaf_left), str(m.name_marked), str(m.after_music), str(Music.has("white_sky_after"))])
		if WhiteSky.hold_to_sign and (m.sign_begun < 1 or not m.signed):
			fails.append("the Last Page wasn't signed (begun %d, signed %s)" % [m.sign_begun, str(m.signed)])
		if WhiteSky.page_in_hand:
			# (2 December, evening, Gary: the card he called her with turns
			# into the page in his hand, and he puts it away; nothing falls or
			# lies in the snow. And the child keeps its card as he walks away.)
			print("white_sky_test: his own page: the card in his hand %s, opened into the page %s, put away %s; nothing fell %s, nothing in the snow %s; the child kept its card %s (taken %s)" % [
				str(m.page_carded), str(m.page_opened), str(m.page_stowed), str(not m.leaf_fell), str(not m.leaf_left), str(m.card_kept), str(m.card_taken)])
			if m.walked_out and not (m.page_carded and m.page_opened and m.page_stowed):
				fails.append("the card in his hand didn't open into his page and go into his coat (card %s, opened %s, away %s)" % [str(m.page_carded), str(m.page_opened), str(m.page_stowed)])
			if m.leaf_fell or m.leaf_left:
				fails.append("a page came down or lay in the snow (fell %s, lies %s)" % [str(m.leaf_fell), str(m.leaf_left)])
		else:
			if not m.leaf_fell:
				fails.append("no page came down as Orlanthe went")
			if m.walked_out and not m.leaf_left:
				fails.append("no page lay in the snow at first light")
		if WhiteSky.child_keeps_card and m.hand_caught and (not m.card_kept or m.card_taken):
			fails.append("the child didn't keep its card (kept %s, taken %s)" % [str(m.card_kept), str(m.card_taken)])
		if m.walked_out and not m.name_marked:
			fails.append("the mark wasn't on Bram's hand at first light")
		if Music.has("white_sky_after") and not m.after_music:
			fails.append("his music for the quiet after (white_sky_after) wasn't begun at the book's shutting")
		# (30 November, Gary: "Can we do something about the summon animation I
		# want it still more dramatic") she's filmed close under her as she
		# lands and as her seal gathers; the pages are drawn into a wheel
		# behind her; lightning walks in as it's written
		print("white_sky_test: Orlanthe: landed %s, close under her then %s; her seal: close on her %s (from straight in front %s), the pages in a wheel %s, %d bolts as it was written, her moves %s, %d hounds sealed; the cast seen from over the hunter's hood %s" % [
			str(m.page_landed), str(m.landed_close), str(m.seal_close), str(m.seal_axis), str(m.seal_wheel), m.seal_bolts, str(m.orlanthe_moves), m.orlanthe_sealed, str(m.wide_over)])
		# (30 November, Gary's "1 the child is owed": the hooded figure's one
		# line, after the Last Page is tapped and before Bram's two)
		print("white_sky_test: the hooded figure's line (\"%s\"): said %s, in its own voice %s (%.2f s)" % [WhiteSky.CLAIM_SAY, str(m.claimed), str(m.claim_voice > 0.0), m.claim_voice])
		if m.page_called and not m.claimed:
			fails.append("the hooded figure's line wasn't said before the Last Page was called")
		# (2 December, Gary: his name comes after it's said the child is owed)
		print("white_sky_test: the hooded figure spoke before his name was begun: %s" % str(m.claimed_before_signing))
		# (2 December, Gary's "2 yes") Morrowen's line of his last errand,
		# over the first sight of the bowl, before the pick-up prompt
		print("white_sky_test: \"%s\": said %s, in her own voice %s (%.2f s)" % [WhiteSky.ERRAND_SAY, str(m.errand_said), str(m.errand_voice > 0.0), m.errand_voice])
		# (4 December: not in "duel", which starts at the duel, after the bowl)
		if WhiteSky.errand_line and not _skip and not _duel_only and not m.errand_said:
			fails.append("Morrowen's line of his last errand wasn't said")
		# (2 December, night, Gary: half a second after the child's first cry
		# before she speaks)
		print("white_sky_test: her line at the bowl began %.2f s after the child's first cry (wanted %.1f or more)" % [m.errand_after_cry, WhiteSky.CRY_BEAT])
		if m.errand_said and not _skip and m.errand_after_cry >= 0.0 and m.errand_after_cry < WhiteSky.CRY_BEAT - 0.05:
			fails.append("Morrowen spoke %.2f s after the child's first cry (wanted %.1f)" % [m.errand_after_cry, WhiteSky.CRY_BEAT])
		if WhiteSky.claim_before_sign and WhiteSky.hold_to_sign and m.claimed and m.signed and not m.claimed_before_signing:
			fails.append("his name was written before the hooded figure had said the child is owed")
		# (6 December, Gary's "1 yes" to the sign-off review: "Write it in my
		# name, then." said before the hold, his decision before the deed)
		print("white_sky_test: \"Write it in my name, then.\" said before his name was begun: %s" % str(m.decided_before_signing))
		if WhiteSky.decide_before_sign and WhiteSky.claim_before_sign and m.claimed and m.signed and not _skip and not m.decided_before_signing:
			fails.append("\"Write it in my name, then.\" wasn't said before the player signed")
		# (its recording came in on 30 November: Gary's 0620)
		if m.claimed and not _skip and m.claim_voice <= 0.0:
			fails.append("the hooded figure's line was shown but its recording wasn't played")
		if m.page_stood and not m.page_landed:
			fails.append("Orlanthe stood on the Circle but her landing wasn't filmed")
		if m.page_stood and (not m.landed_close or not m.seal_close):
			fails.append("no shot close under Orlanthe (landing %s, her seal %s)" % [str(m.landed_close), str(m.seal_close)])
		if m.page_stood and (not m.seal_wheel or m.seal_bolts < 3):
			fails.append("her seal: the pages in a wheel %s, %d bolts (wanted 5)" % [str(m.seal_wheel), m.seal_bolts])
		# (29 November, Gary's yeses) the drifts at the crystals' feet with the
		# snow off their points, and Orlanthe's seal heard as its own sound.
		# (30 November, Gary: "The white eyes dotted around during the battle
		# look weird. Remove them": no pair of eyes anywhere in the duel, by
		# the end of it; the rim's, before the duel, are the memory's own set's)
		var duel_eyes := 0
		for e in get_tree().get_nodes_in_group("pack_eyes"):
			if is_instance_valid(m._set) and not m._set.is_ancestor_of(e):
				duel_eyes += 1
		print("white_sky_test: the duel: %d pairs of eyes in it (wanted none); %d crystals with drifts at their feet, %d blowing snow off their points; Orlanthe's own seal heard %s" % [
			duel_eyes, m.drifts, m._spindrift.size() + m._duel_spindrift.size(), str(m.seal_heard)])
		if duel_eyes > 0:
			fails.append("%d pairs of eyes in the duel (Gary: remove them)" % duel_eyes)
		if m.drifts < 1 or m._spindrift.is_empty() or m._duel_spindrift.is_empty():
			fails.append("the crystals have no drifts (%d) or no snow off their points (%d on the walk, %d in the duel)" % [m.drifts, m._spindrift.size(), m._duel_spindrift.size()])
		if Sfx.has_file("orlanthe_seal") and not m.seal_heard:
			fails.append("Orlanthe's seal didn't play its own sound")
		# (30 November, Gary's yeses) the ridge behind the hunter, the pack's
		# tracks down off it, and the snow off the crystals' points lit by the
		# torn sky
		var crest := WhiteSky.ridge_point(0.0)
		print("white_sky_test: the ridge stands %.1f m behind the hunter, %d pawprints down off it, %d plumes lit by the sky" % [crest.y, m.pack_prints, WhiteSky._plume_mats.size()])
		if crest.y < 2.0:
			fails.append("no ridge behind the hunter (%.2f m)" % crest.y)
		if m.pack_prints < 60:
			fails.append("too few of the pack's prints (%d)" % m.pack_prints)
		var lit := 0
		for pl in WhiteSky._plume_mats:
			if (pl[0] as StandardMaterial3D).albedo_color.r > 1.0 or (pl[0] as StandardMaterial3D).albedo_color.b > 1.0:
				lit += 1
		if WhiteSky._ice_sky > 0.9 and lit == 0:
			fails.append("the snow off the crystals' points isn't lit by the open sky")
		# (30 November, Gary's yeses) the hound on the ridge, the look up at
		# the lit snow at the calling, Bram's own tracks into the Circle
		print("white_sky_test: %d hounds along the ridge; %d looks up at the lit snow; %d of Bram's prints into the Circle" % [m.prowls, m.plume_looks, m.bram_prints])
		if m.prowls < 1:
			fails.append("no hound came along the ridge")
		if m.page_called and m.plume_looks < 1:
			fails.append("the calling didn't look up at the lit snow")
		if not m.plume_seen.is_empty():
			print("white_sky_test: the look up %s: the plume at %s in its picture, the light at %s" % [str(m.plume_seen[2]), str(m.plume_seen[0]), str(m.plume_seen[1])])
			for v in m.plume_seen.slice(0, 2):
				var sv: Vector3 = v
				if sv.z <= 0.0 or absf(sv.x) > 1.7 or absf(sv.y) > 0.95:
					fails.append("the look up at the lit snow lost the plume or the light (%s)" % str(sv))
		if m.bram_prints < 20:
			fails.append("too few of Bram's prints into the Circle (%d)" % m.bram_prints)
		# (18 November) Gary's own sounds for it, where he has made them: his
		# light_wave as the light rolls out, his hunter_burn as the hunter
		# goes, and his end music from the blow
		var end_heard: Array = Sfx.heard.map(func(h): return String(h[1]))
		print("white_sky_test: Gary's sounds for the end: light_wave %s, hunter_burn %s, the end music (white_sky_end) begun at the blow %s" % [
			("heard" if "light_wave" in end_heard else "not heard") if Sfx.has_file("light_wave") else "no file",
			("heard" if "hunter_burn" in end_heard else "not heard") if Sfx.has_file("hunter_burn") else "no file",
			str(m.end_music) if Music.has("white_sky_end") else "no file"])
		if Sfx.has_file("light_wave") and not ("light_wave" in end_heard):
			fails.append("Gary's light_wave wasn't played as the light rolled out")
		var wave_at: Array = Sfx.heard.filter(func(h): return String(h[1]) == "light_wave").map(func(h): return int(h[0]))
		if Sfx.heard.any(func(h): return String(h[1]) == "summon_boom" and int(h[0]) in wave_at):
			fails.append("the stand-in boom played with Gary's light_wave")
		if Sfx.has_file("hunter_burn") and not ("hunter_burn" in end_heard):
			fails.append("Gary's hunter_burn wasn't played as the hunter burned")
		if Music.has("white_sky_end") != m.end_music:
			fails.append("the end music: there %s, begun %s" % [str(Music.has("white_sky_end")), str(m.end_music)])
		var want_id := String(WhiteSkyDuel.PLAY_CHOICE[1 if _serpent else 0])
		var want_name := String(DuelCards.CARDS[want_id].name)
		print("white_sky_test: the first move: %d cards offered, '%s' picked; the duel: \"%s\", the hound broken %s" % [m.call_offered, m.call_picked, _first_call, str(_hound_broke)])
		if m.call_offered != WhiteSkyDuel.PLAY_CHOICE.size() or m.call_picked != want_id or not _first_call.contains(want_name) or not _hound_broke:
			fails.append("the first move's choice: %d offered, '%s' picked (wanted '%s'), \"%s\", the hound broken %s" % [m.call_offered, m.call_picked, want_id, _first_call, str(_hound_broke)])
		print("white_sky_test: the Last Page: called %s, arrived %s, the pages flung out %s, Orlanthe standing at the blow %s" % [
			str(m.page_called), str(m.page_arrived), str(m.page_blown), str(m.page_stood)])
		if not (m.page_called and m.page_arrived and m.page_blown and m.page_stood):
			fails.append("the Last Page: called %s, arrived %s, the pages flung out %s, Orlanthe standing at the blow %s" % [
				str(m.page_called), str(m.page_arrived), str(m.page_blown), str(m.page_stood)])
		if not _duel_only:
			# (30 November, night: Morrowen's line over the walk in, 0621)
			print("white_sky_test: Morrowen's line over the walk in (\"%s\"): said %s, in her own voice %s (%.2f s)" % [WhiteSky.SENT_SAY, str(m.sent_said), str(m.sent_voice > 0.0), m.sent_voice])
			if not m.sent_said:
				fails.append("Morrowen's line over the walk in wasn't said")
			# (its recording came in on 2 December: Gary's 0621)
			if m.sent_said and not _skip and m.sent_voice <= 0.0:
				fails.append("Morrowen's line over the walk in was shown but its recording wasn't played")
			# (1 December, Gary's "1 yes 2 yes 3 yes": the sky tears at a place
			# on the walk, so the hooded figure is glimpsed however he walks;
			# he turns his hand over and looks at the mark; his mark answers
			# the boy's at the end)
			print("white_sky_test: the sky tore with him %.1f m from the crater (for where he was: %s); the hooded figure glimpsed on the way %s; he looked at his mark %s; his mark answered the boy's %s" % [
				m.tore_at, str(m.tore_by_place), str(m.glimpse_seen), str(m.mark_looked), str(m.mark_answered)])
			if m.tore_at < WhiteSky.GLIMPSE_AT - 6.0:
				fails.append("the sky tore with him only %.1f m from the crater" % m.tore_at)
			if _hurry and _listen and not m.tore_by_place:
				fails.append("walked from the first second with her line heard out, the sky didn't tear for where he was (at %.1f m)" % m.tore_at)
			if not m.glimpse_seen:
				fails.append("the hooded figure wasn't glimpsed on the walk in")
			# (2 December) walked straight at it for as long as it stood: he
			# mustn't get to it, let alone through it
			print("white_sky_test: walked at the hooded figure %s: the nearest he got %.2f m while it stood (it goes at %.1f; it went for him coming near %s)" % [
				str(_figure_tried), _figure_least, WhiteSky.FIGURE_GONE_AT, str(m.figure_fled)])
			print("white_sky_test: his slowest walking at it (no gust) %.2f m/s, of his %.2f" % [_figure_slowest, WhiteSky.WALK_SPEED])
			# (2 December, night, Gary: "Shard hunter should disappear if Bram
			# gets to close. Slowing Bram down looks weird": walked at, it goes
			# before he's near it, and he's never slowed for it)
			if _figure_tried and _figure_least < WhiteSky.FIGURE_GONE_AT - 1.5:
				fails.append("he walked up to the hooded figure in the snow (%.2f m from it)" % _figure_least)
			if _figure_tried and WhiteSky.figure_goes and not m.figure_fled:
				fails.append("walked at, the hooded figure didn't go for him coming near")
			if _figure_tried and _figure_slowest < INF and _figure_slowest < WhiteSky.WALK_SPEED * 0.8:
				fails.append("he was slowed walking at the hooded figure (%.2f m/s)" % _figure_slowest)
			if _corners > 0:
				print("white_sky_test: stepped back out of a corner in the ice %d times" % _corners)
			if _mis:
				print("white_sky_test: mischief: %d things walked at, on the walk in %s and out %s; inside the ice %d times" % [_mis_tries, str(_mis_in), str(_mis_out), _mis_bad.size()])
				for b in _mis_bad:
					fails.append(String(b))
				if not _mis_in or not _mis_out:
					fails.append("the mischief didn't get its turn (walk in %s, walk out %s)" % [str(_mis_in), str(_mis_out)])
			if WhiteSky.look_at_mark and not _hurry and m.walked_out and not m.mark_looked:
				fails.append("he didn't turn his hand over and look at the mark at first light")
			if m.walked_out and m.name_marked and not m.mark_answered:
				fails.append("his mark didn't answer the boy's at the end of the walk out")
			# (2 December, night, Gary: "When morroween says last line have
			# camera zoom right back as Bram walks off")
			print("white_sky_test: on her last line he walked off %s, %.1f m; the picture came back %.1f m, %.1f m from him at the end; he was at %s of the picture as the black began" % [
				str(m.walked_off), m.off_walked, m.off_back, m.off_from, str(m.off_mark_at)])
			if WhiteSky.walk_off and m.walked_out and not _skip:
				if not m.walked_off:
					fails.append("he didn't walk off on her last line")
				elif m.off_walked < 3.0 or m.off_back < 8.0:
					fails.append("on her last line he walked %.1f m and the picture came back %.1f m (wanted 3 and 8 at least)" % [m.off_walked, m.off_back])
				elif m.off_mark_at.y < 0.2 or m.off_mark_at.y > 0.43 or absf(m.off_mark_at.x - 0.5) > 0.08:
					fails.append("he wasn't where the mark is left on the black as it came down (%s)" % str(m.off_mark_at))
				# (2 December, night, Gary's "2 yes": the sun up ahead of him)
				print("white_sky_test: the sun rose to %.1f degrees over the horizon as he walked off" % rad_to_deg(m.sun_up))
				if WhiteSky.sunrise and m.sun_up < 0.0:
					fails.append("the sun didn't come up as he walked off (%.1f degrees)" % rad_to_deg(m.sun_up))
			# (2 December, Gary's "1 yes 3 yes": the wind kept down under his
			# music for the quiet after until it fades; the five high notes
			# once more as his mark answers)
			print("white_sky_test: the wind under white_sky_after: held %s, back up as it faded %s; the five notes as his mark answered %s (white_sky_motif there: %s)" % [
				str(m.after_wind_held), str(m.after_wind_rose), str(m.motif_played), str(Music.has(WhiteSky.MOTIF))])
			if m.mark_answered and Music.has(WhiteSky.MOTIF) and not m.motif_played:
				fails.append("his mark answered but the five notes (white_sky_motif) weren't played")
			print("white_sky_test: %d flashes of the fight before the caption" % m.flashes)
			if m.flashes != 3:
				fails.append("the flashes of the fight: %d, not 3" % m.flashes)
		print("white_sky_test: the walk out: walked to %.1f m from the crater's middle (the walk ends at %.1f), never nearer the hunter than %.1f m; the small hand %s; the hunter gone %s; the child's tune asked for %d times" % [
			_out_walked, WhiteSky.OUT_AT, _hunter_near, str(m.hand_caught), str(m.hunter_gone), m.tune_played])
		if not m.walked_out or _out_walked < WhiteSky.OUT_AT - 0.3:
			fails.append("the walk out wasn't walked (%s, %.1f m)" % [str(m.walked_out), _out_walked])
		# (2 December, Gary: the card the child catches "just appears out of
		# nowhere ... still cards floating around just less of them and one
		# ends up in the baby's hand")
		print("white_sky_test: at first light %d of the last Sigils came down; the child's card seen coming from among them %s" % [m.last_rained, str(m.mote_far_seen)])
		if WhiteSky.last_rain and m.walked_out and m.last_rained < WhiteSky.LAST_RAIN_FIRST + 2:
			fails.append("no cards were left coming down at first light (%d)" % m.last_rained)
		if WhiteSky.mote_from_afar and m.hand_caught and not m.mote_far_seen:
			fails.append("the child's card wasn't seen coming down from among the others")
		# ("Come on then, Sprout.": said, up for its reading time through a
		# press on the screen, holding nothing)
		var read := CineOverlay.READ_BASE + String(WhiteSky.COME_ON.say).length() * CineOverlay.READ_PER_CHAR
		print("white_sky_test: \"%s\": said %s, up for %.1f s (its reading time %.1f); a press under it %s; it waited for or took a tap %s" % [
			String(WhiteSky.COME_ON.say), str(m.out_line_said), _sprout_to - _sprout_from, read, str(_sprout_pressed), str(_sprout_caught)])
		if not m.out_line_said or _sprout_from < 0.0:
			fails.append("\"%s\" was never said on the walk out" % String(WhiteSky.COME_ON.say))
		elif not _sprout_pressed or _sprout_to - _sprout_from < read - 0.2:
			fails.append("\"%s\" was up for %.1f s of its %.1f (pressed under it: %s)" % [String(WhiteSky.COME_ON.say), _sprout_to - _sprout_from, read, str(_sprout_pressed)])
		if _sprout_caught:
			fails.append("\"%s\" waited for a tap, or took one from the walk" % String(WhiteSky.COME_ON.say))
		if _sprout_from >= 0.0 and not _sprout_after_hand:
			fails.append("\"%s\" came before the small hand had taken its card" % String(WhiteSky.COME_ON.say))
		# (his three lines at the duel's beats: each said, in its order, each
		# seen, and never with a move's prompt up under it)
		var seen: Array = []
		for key: String in WhiteSky.BEAT_LINES:
			seen.append("%s %s" % [key, ("at %.1f s" % float(_beat_seen[key])) if _beat_seen.has(key) else "never"])
		print("white_sky_test: his lines at the duel's beats: said %s; seen: %s; a prompt up under one %s" % [str(m.beat_lines_said), ", ".join(seen), str(_beat_under_prompt)])
		if WhiteSkyDuel.shield_first and WhiteSky.charge_after_blow:
			var his_word := String(WhiteSky.BEAT_LINES["charge"].say)
			print("white_sky_test: \"%s\" said after the blow, at the Warg %s (as it gathered %s)" % [his_word, str(m.charge_said_after), str(m.charge_said_early)])
			# (8 December, Gary: attacked while he shields the child, then he says it, then the Totem's called)
			if WhiteSky.shield_staged and WhiteSky.staged_strikes:
				if not m.charge_said_after or m.charge_said_early:
					fails.append("\"%s\" wasn't said after the blow (after %s, as it gathered %s)" % [his_word, str(m.charge_said_after), str(m.charge_said_early)])
				var said_at := float(_beat_seen.get("charge", -1.0))
				var asked_at := -1.0
				var tapped_at := -1.0
				for a in _asked:
					if String(a[0]) == "call":
						asked_at = float(a[1])
						tapped_at = float(a[2])
				if WhiteSky.tap_says_it:
					# (22 December, Gary's "1 and 3": the player's tap is what
					# makes him say it, as the Warg springs; and the Totem is
					# called when he has)
					print("white_sky_test: the tap says it: the Warg gathered %.2f m off its ring, growled %d times while the player chose; the Totem asked for at %.1f s, tapped at %.1f, his word seen at %.1f, the Totem called at %.1f; its spring had carried it %.2f m by then; the tap answered with the cut %s" % [
						m.coiled_at, m.coil_growls, asked_at, tapped_at, said_at, _call_at, m.sprang_to, str(m.tap_rescued)])
					if _blow_at >= 0.0 and asked_at >= 0.0:
						print("white_sky_test: from the blow on his back to the player's cards coming up: %.1f s" % (asked_at - _blow_at))
					if not m.tap_rescued or not m.charge_on_tap:
						fails.append("the tap for his Totem wasn't answered with the Warg's spring and \"%s\" (the cut %s, his word on the tap %s)" % [his_word, str(m.tap_rescued), str(m.charge_on_tap)])
					if said_at < 0.0 or tapped_at < 0.0 or said_at < tapped_at:
						fails.append("\"%s\" (%.1f s) was said before the player's tap (%.1f s): the tap is meant to be what says it" % [his_word, said_at, tapped_at])
					# (a tap kept from while the cards were coming up is played
					# when both are up, up to 1.2 s on)
					if said_at - tapped_at > (2.1 if _early_tap else 0.8):
						fails.append("\"%s\" came %.1f s after the tap: it should be on it" % [his_word, said_at - tapped_at])
					if _call_at < 0.0 or _call_at < said_at:
						fails.append("the Totem was called (%.1f s) before his word (%.1f s)" % [_call_at, said_at])
					# (the critic's G9 to G11: thrown as the Totem's light comes
					# up, seen back on its ring, and then the cut; the screen's
					# lean let go of again)
					# (22 December, night: the critic's 12, 13, 14 and 16)
					var due := WhiteSky.RESCUE_PILLAR + (WhiteSky.RESCUE_CROSS if WhiteSky.save_staged else 0.0) + WhiteSky.RESCUE_BACK + (WhiteSky.RESCUE_SEEN if WhiteSky.save_staged else 0.2)
					if m.turned_back:
						due = WhiteSky.RESCUE_PILLAR + WhiteSky.TURN_SPRING + WhiteSky.TURN_RING + WhiteSky.TURN_SEEN
					print("white_sky_test: it had gathered %.2f s before the picture began up to the cards (held for it %s); its ember lit %s, still lit at the tap %s, flared %d times; it rocked %d times, never further than %.2f m off its ring, and sprang from %.2f; growls at %s" % [
						m.call_asked_at - m.coil_ready_at, str(WhiteSky.coil_hold), str(m.ember_lit_at >= 0.0), str(m.ember_at_tap), m.ember_flares, m.coil_rocks, m.coil_rock_most, m.warg_at_cut,
						str(m.coil_growl_at.map(func(v): return snappedf(float(v) - m.coil_ready_at, 0.1)))])
					print("white_sky_test: the Totem's light crossed %.1f m to it %.2f s after the call; a furrow of %d marks; its whine %s; the shot eased %.1f degrees towards the Totem's place, which was at %s of %d across through the hold" % [
						m.blade_len, m.blade_at - m.rescue_call_at, m.furrow_marks, str(m.whine_heard), m.warn_pan_deg, " ".join(_place_at), int(_hold_w)])
					if WhiteSky.coil_hold and (m.coil_ready_at < 0.0 or m.call_asked_at < m.coil_ready_at + WhiteSky.COIL_SEEN - 0.11):
						fails.append("the picture went up to the cards before the Warg had gathered and been seen to (gathered at %.1f, up at %.1f)" % [m.coil_ready_at, m.call_asked_at])
					if WhiteSky.coil_alive:
						if not m.ember_at_tap:
							fails.append("the Warg's ember wasn't lit while the player chose")
						if m.ember_flares < 1 + m.coil_growls or m.coil_rocks != m.coil_growls:
							fails.append("the Warg didn't flare and rock with each growl (%d growls, %d flares, %d rocks)" % [m.coil_growls, m.ember_flares, m.coil_rocks])
						var rock_to := WhiteSky.COIL_ROCK_FWD if WhiteSky.rock_big else WhiteSky.COIL_ROCK
						# (a tap can come in the middle of a rock: it's within
						# the rock's reach then, and springs from its mark,
						# which the spring's own check below holds it to)
						if m.coil_rock_most > WhiteSky.WARG_COMES + rock_to + 0.03 or m.warg_at_cut > WhiteSky.WARG_COMES + (rock_to if m.coil_rocks > 0 else 0.0) + 0.03:
							fails.append("the Warg came nearer while the player chose (%.2f m at the most, %.2f at the tap; its mark is %.1f)" % [m.coil_rock_most, m.warg_at_cut, WhiteSky.WARG_COMES])
						# (the critic's 20: its weight back and then forward,
						# 40 cm in all; a buzz with its first three growls only)
						if WhiteSky.rock_big:
							print("white_sky_test: it rocked back to %.2f m and forward to %.2f (its mark %.1f); %d of its %d growls came with a buzz" % [m.coil_rock_least, m.coil_rock_most, WhiteSky.WARG_COMES, m.coil_buzzes, m.coil_growls])
							if m.coil_buzzes != mini(m.coil_growls, WhiteSky.COIL_GROWLS_QUICK):
								fails.append("%d of its %d growls came with a buzz: the first %d only" % [m.coil_buzzes, m.coil_growls, WhiteSky.COIL_GROWLS_QUICK])
							if _dither >= 12.0 and (m.coil_rock_least > WhiteSky.WARG_COMES - WhiteSky.COIL_ROCK_BACK + 0.04 or m.coil_rock_most < WhiteSky.WARG_COMES + WhiteSky.COIL_ROCK_FWD - 0.04):
								fails.append("its rock on a growl was from %.2f to %.2f m: %.2f back and %.2f forward of its mark" % [m.coil_rock_least, m.coil_rock_most, WhiteSky.COIL_ROCK_BACK, WhiteSky.COIL_ROCK_FWD])
						if is_instance_valid(m._ember) or is_instance_valid(m._ember_light):
							fails.append("the Warg's ember was left lit after the tap")
						if _dither >= 12.0:
							if m.coil_growl_at.size() < WhiteSky.COIL_GROWLS_QUICK + 1:
								fails.append("only %d growls in %.0f s of choosing" % [m.coil_growl_at.size(), _dither])
							for gi in range(WhiteSky.COIL_GROWLS_QUICK, m.coil_growl_at.size()):
								var gap := float(m.coil_growl_at[gi]) - float(m.coil_growl_at[gi - 1])
								if gap < float(WhiteSky.COIL_GROWL_LATER[0]) - 0.15:
									fails.append("growl %d came %.1f s after the one before: after the third they're %.0f to %.0f s apart" % [gi + 1, gap, float(WhiteSky.COIL_GROWL_LATER[0]), float(WhiteSky.COIL_GROWL_LATER[1])])
					if WhiteSky.save_staged:
						# (the critic's 21: the Hour turns its spring back; the
						# Serpent's light strikes it)
						var turn_due := WhiteSky.hour_turns_back and m.call_picked == "unspent_hour"
						print("white_sky_test: 17: it had come %.2f m and was still coming when the light reached it (steady %s); the shot taken already turned and opened %s, lens %s, the Totem's place %.0f%% across at the cut; its ember lit to that moment %s. 19: %d dark marks, %d pale. 21: turned back %s (due %s), through its gather at %.2f m, the snow turned %d times (each turn %.2f s, the storm at %.2f of its speed), the tick %s" % [
							m.sprang_to, str(WhiteSky.spring_steady), str(m.warn_composed), str(m.warn_lens), m.warn_place_at * 100.0, str(m.ember_at_strike), m.furrow_marks, m.rim_marks, str(m.turned_back), str(turn_due), m.turn_crouch, m.snow_turned, m.snow_flip, m.snow_speed, str(m.tick_heard)])
						if turn_due:
							if not m.turned_back or m.furrow_marks > 0 or m.blade_at >= 0.0 or m.whine_heard:
								fails.append("the Hour didn't turn the Warg's spring back, or struck it as well (turned %s, %d marks, blade %s, whine %s)" % [str(m.turned_back), m.furrow_marks, str(m.blade_at >= 0.0), str(m.whine_heard)])
							if absf(m.turn_crouch - WhiteSky.WARG_COMES) > 0.1:
								fails.append("turned back, the Warg didn't go through where it gathered (%.2f m off its ring there; its mark is %.1f)" % [m.turn_crouch, WhiteSky.WARG_COMES])
							if m.snow_turned != 1 or not m.tick_heard:
								fails.append("turned back without the snow rising or the tick (snow %d, tick %s)" % [m.snow_turned, str(m.tick_heard)])
							if m._warg_off() > 0.05:
								fails.append("turned back, the Warg isn't on its ring (%.2f m off it)" % m._warg_off())
						else:
							if m.turned_back or m.snow_turned > 0:
								fails.append("the Warg's spring was turned back for a Totem that isn't the Hour")
							if m.blade_at < 0.0 or m.blade_len < 2.0:
								fails.append("the Totem's light didn't cross to the Warg (%.1f m)" % m.blade_len)
							if m.furrow_marks < 8:
								fails.append("the Warg left no furrow where it was driven back (%d marks)" % m.furrow_marks)
							if WhiteSky.ruts_as_snow and (m.rim_marks < 12 or m.furrow_marks < 20):
								fails.append("the ruts aren't drawn as snow (%d dark marks, %d pale)" % [m.furrow_marks, m.rim_marks])
							if not m.whine_heard:
								fails.append("the Warg's hurt cry wasn't heard as it broke against the light")
						if WhiteSky.spring_steady and (m.sprang_to < 2.9 or m.sprang_to > WhiteSky.SPRING_TO - 0.02):
							fails.append("the Warg wasn't still coming when the light reached it (%.2f m off its ring; %.1f is as far as it goes)" % [m.sprang_to, WhiteSky.SPRING_TO])
						if WhiteSky.rescue_composed and (not m.warn_composed or m.warn_place_at < 0.08 or m.warn_place_at > 0.92):
							fails.append("the shot over his shoulder wasn't taken with the Totem's place in it (composed %s, the place %.0f%% across)" % [str(m.warn_composed), m.warn_place_at * 100.0])
						print("white_sky_test: its ember on its head's bone %s, last %.2f m ahead of its middle" % [str(m.ember_at_head), m.ember_reach])
						if WhiteSky.coil_alive and (not m.ember_at_head or m.ember_reach < 0.5 or m.ember_reach > 2.6):
							fails.append("the Warg's ember isn't at its jaws (on its head's bone %s, %.2f m ahead of its middle)" % [str(m.ember_at_head), m.ember_reach])
						if WhiteSky.ember_rides and WhiteSky.coil_alive and not m.ember_at_strike:
							fails.append("the Warg's ember wasn't lit through its spring, for the Totem's light to put out")
						if _place_at.size() > 0:
							var px := float(_place_at[-1])
							if px < _hold_w * 0.08 or px > _hold_w * 0.92:
								fails.append("the Totem's place isn't inside the picture when its light comes (%.0f of %d across)" % [px, int(_hold_w)])
					if _bed:
						var left_on := m._coil_bed != null
						print("white_sky_test: the growl under the wait (%s) asked for %d times, begun %d; let go of at the tap %s" % [WhiteSky.coil_bed_sound, m.coil_bed_tries, m.coil_bed_plays, str(not left_on)])
						if m.coil_bed_tries < 1 or left_on:
							fails.append("the growl under the wait wasn't asked for, or wasn't let go of at the tap (asked for %d times)" % m.coil_bed_tries)
					if _serpent and not _skip:
						print("white_sky_test: the Serpent's head (the top of its model) down the picture through the low shot up it (0 the top, 1 the foot; kept %s, the %d-th place taken, its model %.2f m tall, tried %s): %s" % [str(m.hero_head_kept), m.hero_cand, m.hero_h2, str(m.hero_why), str(_head_at)])
						print("white_sky_test: ...its head across the picture %s; the Warg's middle across,down %s" % [str(_head_x), " ".join(_warg_in)])
						if WhiteSky.hero_keeps_head and WhiteSky.save_staged:
							var outs := 0
							for v in _head_at:
								if float(v) < 0.1 or float(v) > 0.6:
									outs += 1
							if not m.hero_head_kept or _head_at.is_empty() or outs > 0:
								fails.append("the Serpent's head isn't in the picture through the low shot up it (kept %s; out in %d of %d frames)" % [str(m.hero_head_kept), outs, _head_at.size()])
					if _early_ghost and not _skip:
						print("white_sky_test: a tap where the drawn card waited unseen: made %s, kept %s, '%s' called" % [str(_ghost_done), str(m.early_tap_kept), m.call_picked])
						if not _ghost_done or m.early_tap_kept:
							fails.append("a tap on the drawn card before it was in his hand was kept (made %s, kept %s)" % [str(_ghost_done), str(m.early_tap_kept)])
					if _early_tap and not _skip:
						print("white_sky_test: the tap made as his hand came up was kept %s; the first call's instruction was up for %d frames; the move made %.1f s after that tap, the Totem called %.1f s after it" % [str(m.early_tap_kept), _hints_at_call, _early_played - _early_at, _call_at - _early_at])
						if WhiteSky.keep_early_tap and (not m.early_tap_kept or _hints_at_call > 0):
							fails.append("a tap on the card as his hand came up wasn't kept and played (kept %s, the instruction up for %d frames)" % [str(m.early_tap_kept), _hints_at_call])
						# (the critic's 18: played as the second card lands;
						# the other card dimmed, if it's down in his hand)
						if WhiteSky.keep_early_tap and WhiteSky.early_quick:
							print("white_sky_test: 18: %d taps taken early, %d cards dimmed for it" % [m.early_taps, m.early_dimmed])
							if _early_played - _early_at > 0.9:
								fails.append("a tap kept from while the cards came up was played %.1f s later: it's played as the second card lands" % (_early_played - _early_at))
							if _serpent and m.early_dimmed < 1:
								fails.append("the other card wasn't dimmed for the one tapped early")
					var shot_held := m.rescue_cut_at - m.rescue_call_at
					print("white_sky_test: the shot over his shoulder held %.2f s from the call to the cut to the Totem (the throw %.1f s in, %.1f s long); the field's lean let go again %s; his head well out of the picture in %d of its %d frames" % [
						shot_held, WhiteSky.RESCUE_PILLAR + (WhiteSky.RESCUE_CROSS if WhiteSky.save_staged else 0.0), WhiteSky.RESCUE_BACK, str(not (is_instance_valid(m._dir_f) and m._dir_f.focus_held)), _bram_out_in_hold, _hold_frames])
					print("white_sky_test: his head in the picture through it (%d across; on his left, the child's side %s): %s" % [int(_hold_w), str(m.warn_side_left), " ".join(_hold_at)])
					if m.rescue_cut_at < 0.0 or shot_held < due - 0.05 or shot_held > due + 0.35:
						fails.append("the cut to the Totem came %.2f s after it was called: the Warg should be seen thrown back first (%.1f s), and no longer than that" % [shot_held, due])
					if is_instance_valid(m._dir_f) and m._dir_f.focus_held:
						fails.append("the field's lean was left held after the shot over his shoulder")
					if not m.warn_side_left:
						fails.append("the shot over his shoulder wasn't taken on the child's side (his left)")
					# (the Weft Serpent's cry answers "Serpent," in his call:
					# put back with his call at this move, or it's under the name)
					if WhiteSky.move_calls and not m.serpent_cry_kept:
						fails.append("the Weft Serpent's cry wasn't put back with his call at the first move (it's timed to the gap after \"Serpent,\")")
					# (well inside: his head not within 4% of the picture's
					# width of its side at the shot's end, when the push-in is
					# done)
					if _hold_at.size() > 0:
						var last := String(_hold_at[-1]).split(",")
						if float(last[0]) < _hold_w * 0.04 or float(last[0]) > _hold_w * 0.96:
							fails.append("at the end of the shot held over his shoulder his head is at the picture's side (%s of %d across)" % [last[0], int(_hold_w)])
					if not m.rescue_pinned:
						fails.append("the shot over his shoulder wasn't kept on him through the call (the screen's lean at the Totem's foot takes it off him)")
					if _bram_out_in_hold > 0:
						fails.append("Bram's head was well out of the picture for %d frames of the shot held over his shoulder" % _bram_out_in_hold)
					if m.coiled_at < WhiteSky.WARG_COMES * 0.9:
						fails.append("the Warg wasn't gathered off its ring while the player chose (%.2f m)" % m.coiled_at)
					if m.sprang_to <= m.coiled_at + 0.3 or m.sprang_to > WhiteSky.SPRING_TO + 0.05:
						fails.append("the Warg's spring on the tap carried it %.2f m off its ring (gathered at %.2f; never past %.1f)" % [m.sprang_to, m.coiled_at, WhiteSky.SPRING_TO])
					# (the Hour in the middle place stood between Bram and the
					# close-up of the child's face in its glass, and every shot
					# of it was turned down for showing his: 22 December)
					if _first_call.contains("Unspent Hour"):
						print("white_sky_test: the child's face in the Hour's glass shown as he says \"Buy me some time.\" %s (shot %d)" % [str(m.hour_face_seen), m.hour_face_shot])
						if _call_tap >= 0.0 and _call_tap < WhiteSky.HOUR_FACE_AT:
							# (his call cut short before "Buy": no close-up, G15)
							if m.hour_face_seen:
								fails.append("the close-up of the child's face came after his call was tapped away %.2f s in (it hides the ring to tap)" % _call_tap)
						elif not m.hour_face_seen and not _skip:
							fails.append("the close-up of the child's face in the Hour's glass wasn't shown (no shot of it kept Bram's face out)")
					if _first_slot != WhiteSkyDuel.PLAY_CALL_SLOT:
						fails.append("his Totem was called into place %d, not %d across from the Warg" % [_first_slot, WhiteSkyDuel.PLAY_CALL_SLOT])
				else:
					if _blow_at >= 0.0 and asked_at >= 0.0:
						print("white_sky_test: from the blow on his back to the player's cards coming up: %.1f s (his word at %.1f s after it)" % [asked_at - _blow_at, said_at - _blow_at])
					if said_at < 0.0 or asked_at < 0.0 or said_at > asked_at:
						fails.append("\"%s\" (%.1f s) didn't come before the Totem was asked for (%.1f s)" % [his_word, said_at, asked_at])
		elif WhiteSkyDuel.shield_first:
			print("white_sky_test: \"Get back from him.\" said as the Warg gathered %s, then over him %s" % [str(m.charge_said_early), str(m.charge_on_him)])
		# (8 December, Gary: "you never see him turn around to shield the baby then turn back")
		if WhiteSkyDuel.shield_first and WhiteSky.shield_staged and WhiteSky.staged_strikes and WhiteSky.shield_turns_seen and m._bram is Figure3D:
			print("white_sky_test: his turn from the Warg %.0f degrees, %.0f made at the cut to his side; back to them %.0f, %.0f made at the cut behind him" % [m.shield_turn_deg, m.shield_turn_at_cut, m.shield_round_deg, m.shield_round_at_cut])
			# (at this test's ten frames a second each cut comes a frame late:
			# 47 degrees round and 116; at the game's sixty, 28 and 109)
			if m.shield_turn_deg < 120.0 or m.shield_turn_at_cut < 8.0 or m.shield_turn_at_cut > 75.0:
				fails.append("his turn from the Warg wasn't made in the picture (%.0f degrees, %.0f at the cut)" % [m.shield_turn_deg, m.shield_turn_at_cut])
			if m.shield_round_deg < 120.0 or m.shield_round_at_cut < 25.0 or m.shield_round_at_cut > 135.0:
				fails.append("his turn back to them wasn't made in the picture (%.0f degrees, %.0f at the cut)" % [m.shield_round_deg, m.shield_round_at_cut])
		else:
			print("white_sky_test: \"Get back from him.\" said as the Warg gathered %s, then over him %s, the Warg seen past the loom %s" % [str(m.charge_said_early), str(m.charge_on_him), str(m.charge_saw_warg)])
		# (7 December, Gary: the Warg goes for the child and Bram shields him)
		print("white_sky_test: the Warg went for the child and he took it on his back %s, filmed from its side %s; the card he drew shown coming in %d times" % [str(m.shield_taken), str(m.shield_filmed), m.draws_shown])
		if WhiteSkyDuel.shield_first and WhiteSky.shield_staged and WhiteSky.staged_strikes:
			if not m.shield_taken or not m.shield_filmed:
				fails.append("the Warg's charge at the child wasn't taken on his back (%s), or wasn't filmed (%s)" % [str(m.shield_taken), str(m.shield_filmed)])
			# (7 December, the critic's 21: the child in the gather shot from its first frame)
			if m.clutched_on_cut < 1:
				fails.append("the child was brought round into the Warg's gather shot after the cut, not on it")
			if WhiteSky.draw_shown and m.draws_shown < 2:
				fails.append("the cards he drew weren't shown coming into his hand (%d of 2)" % m.draws_shown)
		# (3 December, the critic's 1 and 3) her price over him on his knee,
		# and the blow's wide
		print("white_sky_test: the price over him on his knee %s; the blow seen wide %s" % [str(m.price_shot_taken), str(m.blow_wide_taken)])
		if WhiteSky.price_on_him and m.knelt and not m.price_shot_taken:
			fails.append("Morrowen's price wasn't said over him on his knee")
		if WhiteSky.blow_wide and m.page_blown and not m.blow_wide_taken:
			fails.append("the Last Page's blow wasn't seen from the wide")
		if WhiteSky.charge_line_early and m.beat_lines_said.has("charge") and not m.charge_said_early and not (WhiteSkyDuel.shield_first and WhiteSky.charge_after_blow):
			fails.append("\"Get back from him.\" wasn't said as the Warg gathered itself")
		if m.cards_burned and not m.fin_hunter_framed:
			fails.append("the hooded figure's end wasn't filmed close")
		if WhiteSky.charge_sees_warg and m.charge_on_him and not m.charge_saw_warg:
			fails.append("\"Get back from him.\" was filmed with the Warg hidden behind the loom")
		if m.beat_lines_said != WhiteSky.beat_order() or _beat_seen.size() != WhiteSky.BEAT_LINES.size():
			fails.append("his lines at the duel's beats: said %s, seen %s" % [str(m.beat_lines_said), str(_beat_seen.keys())])
		if _beat_under_prompt:
			fails.append("a move was asked for while one of his lines at a beat was still up")
		if _hunter_near < WhiteSky.HUNTER_KEEP - 0.3:
			fails.append("he came within %.1f m of the hunter on the walk out" % _hunter_near)
		if not m.hand_caught:
			fails.append("the small hand never closed on its light")
		elif not m.card_whitened:
			fails.append("the card in the small hand never turned white")
		elif m._mote_white > 0.01 and is_instance_valid(m._mote):
			fails.append("the card in the small hand was still white as it went into his coat")
		if not m.hunter_gone or (is_instance_valid(m._hunter) and m._hunter.visible):
			fails.append("the hunter was still on its rim at the end")
		if m.tune_played < (1 if _duel_only else 2):
			fails.append("the child's tune was asked for %d times" % m.tune_played)
		# (2 December, night, Gary: the music and the child's tune blended, not cut)
		if WhiteSky.tune_blend and not _duel_only and not _skip and m.tune_played > 0 and not m.tune_blended:
			fails.append("the child's tune in his arms wasn't blended with the music")
		if not Sfx.heard.any(func(h): return String(h[1]) == "child_tune"):
			fails.append("the sound 'child_tune' was never played")
	if _sprout_stuck or (m._ov != null and m._ov.passing):
		fails.append("\"%s\" was left up over a skip, or at the end" % String(WhiteSky.COME_ON.say))
	for f in fails:
		print("white_sky_test: FAIL: ", f)
	return fails.is_empty()


## What the second pass of 14 November added, watched as it plays ...
func _watch_second_pass() -> void:
	if not is_instance_valid(m._bram):
		return   # (the memory's over, or skipped: the duel's screen has gone, and him with it)
	if m._roam and m._open_k > 0.0:
		_once("open_a", 1.2)
		_once("open_b", 3.6)
	if m._gust_k > 0.5:
		_once("gust", 0.9)
	if m.rim_flashed:
		_once("rim_flash", 0.0)
		_once("rim_flash_b", 0.15)
	if m.rim_eyes >= WhiteSky.RIM_EYES * 2:
		_once("rim_eyes", 0.5)
	if m.demanded and m._dir_f == null and is_instance_valid(m._hunter):
		_once("demand_arm", 1.5)
		_reach_most = maxf(_reach_most, m._hunter.reaching())
	if m.shielded and m._dir_f == null:
		_once("demand_mark", 0.0)
		_once("demand_turned", WhiteSky.DEMAND_TURN + 0.2)
		if m._bram is Figure3D and not m.led_in and m._bram_fan.is_empty():
			var f: Vector3 = (m._bram as Figure3D).facing()
			_turned_most = maxf(_turned_most, rad_to_deg(absf(Vector2(f.x, f.z).angle_to(Vector2(m._ad.x, m._ad.z)))))
	if not m._bram_fan.is_empty():
		_once("lead_cards", 0.9)
	if m.led_in and m._dir_f == null:
		_once("lead_circle", WhiteSky.LEAD_RING_SECS * 0.6)
		_once("lead_circle_b", WhiteSky.LEAD_RING_SECS + 0.6)
		if m._ground_mat != null:
			var sw = m._ground_mat.get_shader_parameter("ring_sweep")
			if sw != null:
				_ring_drawn = maxf(_ring_drawn, float(sw))
	if m.later_shown:
		_once("later", 1.6)
	if m._summon_clip:
		_once("summon_video", 0.6)
	# (8 December: the light before his film, the film coming up out of it,
	# and the light clearing off the arrival after)
	if m.page_bloomed:
		for pair in [["blend_bloom_a", 0.15], ["blend_bloom_b", 0.45], ["blend_bloom_c", 0.7], ["blend_bloom_d", 0.9]]:
			_once(String(pair[0]), float(pair[1]))
	if m._summon_clip and _blend_stills:
		for pair in [["blend_in_a", 0.1], ["blend_in_b", 0.4], ["blend_in_c", 0.7], ["blend_in_d", 1.1], ["blend_in_e", 1.7]]:
			_once(String(pair[0]), float(pair[1]))
	if m.summon_clips > 0 and not m._summon_clip and m.page_bloomed:
		for pair in [["blend_out_a", 0.05], ["blend_out_b", 0.3], ["blend_out_c", 0.6], ["blend_out_d", 1.0], ["blend_out_e", 1.6]]:
			_once(String(pair[0]), float(pair[1]))
	if m.knelt:
		_once("knee", WhiteSky.KNEE_AFTER + 0.2)
		_once("knee_b", WhiteSky.KNEE_AFTER + WhiteSky.KNEE_DOWN + 0.5)
	if m.rose:
		_once("rise", 0.45)
	if m.shattered > 0:
		_once("shatter", 0.2)
		_once("shatter_b", 0.5)
	if not is_instance_valid(m._bram):
		return   # (skipped: the duel's screen has gone, and him with it)
	if m._roam and m._open_k > 0.0:
		if _open_from < 0.0:
			_open_from = _t
		_open_top = maxf(_open_top, m._cam_pos.y - m._bram.position.y)
	elif _open_from >= 0.0 and _open_down < 0.0:
		_open_down = _t
	if m._roam and m._gust_k > 0.97:
		_gust_slow = minf(_gust_slow, m._vel.length())
	if _snow_at_rim < 0.0 and _open_down >= 0.0 and not m._roam:
		_snow_at_rim = m._snow_on
	if m._dir_f != null and is_instance_valid(m._baby) and m._baby.is_inside_tree():
		if not m.knelt:
			_baby_y = m._baby.global_position.y
		elif _baby_y != INF:
			_knee_drop = maxf(_knee_drop, _baby_y - m._baby.global_position.y)
	if m._kneeling and m.knelt and not m.rose and is_instance_valid(m._bram) and m._bram is Figure3D and m._asking != "":
		# (settled on his knee: the Last Page is being waited for)
		_knee_head = (m._bram as Figure3D).bone_pos("Head") - m._bram.global_position


## ... and checked at the end.
func _second_pass() -> bool:
	var ok := true
	var fails: Array = []
	if not _duel_only:
		print("white_sky_test: the opening's camera stood %.1f m over him and was down behind him %.1f s after the walk was his%s" % [
			_open_top, _open_down - _open_from, " (steered from the first frame)" if _hurry else ""])
		if _open_top < 9.0:
			fails.append("the opening's wide shot didn't start high over him (%.1f m)" % _open_top)
		var limit := WhiteSky.OPEN_HURRY + 0.5 if _hurry else WhiteSky.OPEN_HANG + WhiteSky.OPEN_SECS + 0.5
		if _open_down < 0.0 or _open_down - _open_from > limit:
			fails.append("the opening's camera took %.1f s to come down (at most %.1f)" % [_open_down - _open_from, limit])
		print("white_sky_test: %d gusts on the walk, his pace down to %.2f m/s in one (%.2f without); the snow on him %.2f by the rim" % [
			m.gusts, _gust_slow, WhiteSky.WALK_SPEED, _snow_at_rim])
		if m.gusts < 1 or _gust_slow > WhiteSky.WALK_SPEED * 0.75:
			fails.append("no gust slowed him on the walk")
		if m._weather == null or _snow_at_rim < 0.15:
			fails.append("no snow gathered on him (weather %s, %.2f)" % [str(m._weather != null), _snow_at_rim])
		print("white_sky_test: the rim: the howl before it %s, lightning %s, %d pairs of eyes" % [str(m.howl_heard), str(m.rim_flashed), m.rim_eyes])
		if not m.rim_flashed or m.rim_eyes != WhiteSky.RIM_EYES * 2:
			fails.append("the hunter's arrival: lightning %s, %d pairs of eyes (wanted %d)" % [str(m.rim_flashed), m.rim_eyes, WhiteSky.RIM_EYES * 2])
		# (30 November, Gary: "The sound after Bram picks up the baby as shard
		# hunter appears is weird": one wolf's howl in the hush, where his
		# hound_whine was played slowed)
		if Sfx.has_file("hunter_howl") and not m.howl_heard:
			fails.append("the howl before the hunter is seen on the rim wasn't played")
		if _knee_drop < 0.25:
			fails.append("the child didn't go down on the knee with him (%.2f m)" % _knee_drop)
		# (that evening's: what comes before "Not this one.", the lead-in, the caption)
		print("white_sky_test: before his line: the hunter's arm out %.2f, Bram turned the child %.0f degrees away; the lead-in: %d of his cards up, the Circle drawn %.2f; the caption before the duel %s" % [
			_reach_most, _turned_most, _fan_most, _ring_drawn, str(m.later_shown)])
		if not m.demanded or _reach_most < 0.9:
			fails.append("the hunter's arm didn't come out for the child (%.2f)" % _reach_most)
		if not m.shielded or _turned_most < WhiteSky.SHIELD_TURN * 0.7:
			fails.append("Bram didn't turn the child away (%.0f degrees)" % _turned_most)
		if not m.led_in or _fan_most != WhiteSky.LEAD_CARDS or _ring_drawn < 0.95:
			fails.append("the lead-in: %d of his cards, the Circle drawn %.2f" % [_fan_most, _ring_drawn])
		if not m.later_shown:
			fails.append("no caption before the duel")
	print("white_sky_test: the Summon's video: wanted %s, begun %d; the light took the screen before it %s" % [str(m._clip_wanted), m.summon_clips, str(m.page_bloomed)])
	# (8 December, Gary: "a better way to blend into the movie")
	if WhiteSky.page_blend and m._clip_wanted and m.page_called and not m.page_bloomed:
		fails.append("his film wasn't led into by the page's light")
	if is_instance_valid(m._bloom):
		fails.append("the page's light was left on the screen")
	if m.page_bloomed:
		print("white_sky_test: Gary's swell under the flood of light (page_flood): %s" % (("heard" if m.flood_heard else "not heard") if Sfx.has_file("page_flood") else "no file yet"))
		if Sfx.has_file("page_flood") and not m.flood_heard:
			fails.append("Gary's page_flood wasn't played as the page's light took the screen")
	if WhiteSky.page_blend and m.page_bloomed and m.summon_clips > 0:
		print("white_sky_test: out of his film, the bars brought up with the picture: %d (half way through: %.2f up)" % [m.bars_faded, m.bars_half_up])
		if m.bars_faded >= 1 and (m.bars_half_up < 0.1 or m.bars_half_up > 0.9):
			fails.append("out of the film, the bars were %.2f up half way through being brought up with the picture: something cut that short" % m.bars_half_up)
		if m.bars_faded < 1:
			fails.append("out of the film led off through the page's light, its bars slid back on black over the white (the critic's glitch 1, 8 December)")
	if WhiteSky.charge_after_blow and m.charge_said_after and WhiteSky.shield_turns_seen:
		# (8 December, evening, Gary's yes to the critic's 1 and 2)
		if not WhiteSky.not_yet_at_page:
			print("white_sky_test: \"Not yet. Not yet.\" begun %.2f s after the blow, turned %.0f degrees from the pack (round to within %.0f as it ended)" % [m.not_yet_at, m.not_yet_back_deg, m.not_yet_round_deg])
		else:
			print("white_sky_test: round to within %.0f degrees of the pack at the cut over his shoulder" % m.not_yet_round_deg)
		if WhiteSky.not_yet_at_page:
			# (8 December, night, Gary: "put the lone not yet not yet just
			# before put it in my name")
			var said: Array = m.beat_lines_said
			print("white_sky_test: \"Not yet. Not yet.\" on his knee: begun %s, after the hooded figure's line %s; at the blow %s" % [
				("%.1f s in" % m.not_yet_page_at) if m.not_yet_page_at >= 0.0 else "never", str(m.not_yet_after_claim), str(m.not_yet_at >= 0.0)])
			if m.not_yet_at >= 0.0 or said.count("first_loss") != 1:
				fails.append("\"Not yet. Not yet.\" was said at the blow, or more than once (%s)" % str(said))
			if WhiteSky.decide_before_sign and WhiteSky.claim_before_sign and m.claimed and not _skip:
				if m.not_yet_page_at < 0.0 or not m.not_yet_after_claim or not m.decided_before_signing:
					fails.append("\"Not yet. Not yet.\" wasn't said on his knee after \"The child is owed.\" and before \"Write it in my name, then.\" (at %.1f, after it %s)" % [m.not_yet_page_at, str(m.not_yet_after_claim)])
		elif WhiteSky.not_yet_bowed:
			if m.not_yet_at < 0.3 or m.not_yet_at > 1.0:
				fails.append("\"Not yet. Not yet.\" wasn't begun from under the blow (%.2f s after it)" % m.not_yet_at)
			if m.not_yet_back_deg < 100.0:
				fails.append("\"Not yet. Not yet.\" was begun with him turned only %.0f degrees from the pack: his back should still be to them" % m.not_yet_back_deg)
			if m.not_yet_round_deg > 15.0:
				fails.append("\"Not yet. Not yet.\" ended with him still %.0f degrees from facing the pack" % m.not_yet_round_deg)
			var said: Array = m.beat_lines_said
			if said.find("first_loss") < 0 or said.find("charge") < said.find("first_loss"):
				fails.append("the lines are out of Gary's order: %s" % str(said))
		print("white_sky_test: the Warg came for the child again: %.2f m off its ring at the cut over his shoulder, %.2f as his line ended, %.2f as the player's Totem was called; backed onto its ring %s" % [m.warg_at_cut, m.warg_came, m.warg_at_call, str(m.warg_backed)])
		if WhiteSky.warg_comes_again:
			if m.warg_came < WhiteSky.WARG_COMES * 0.9:
				fails.append("the Warg hadn't come for the child again as he said \"%s\" (%.2f m off its ring)" % [String(WhiteSky.BEAT_LINES["charge"].say), m.warg_came])
			# (22 December: at the cut it's gathered at its mark and springs, tap_says_it)
			if WhiteSky.tap_says_it:
				if m.warg_at_cut < WhiteSky.WARG_COMES * 0.9:
					fails.append("the Warg wasn't at its mark at the cut on the tap (%.2f m off its ring)" % m.warg_at_cut)
			elif (WhiteSky.not_yet_bowed or WhiteSky.not_yet_at_page) and (m.warg_at_cut < 0.3 or m.warg_at_cut > WhiteSky.WARG_COMES * 0.85):
				fails.append("the Warg wasn't on its way at the cut over his shoulder (%.2f m off its ring): it should be seen coming, not starting or arrived" % m.warg_at_cut)
			if m.warg_at_call < WhiteSky.WARG_COMES * 0.9 or not m.warg_backed:
				fails.append("the Warg didn't stand off its ring until the player's Totem was called, and back onto it then (%.2f m, backed %s)" % [m.warg_at_call, str(m.warg_backed)])
			if m._warg_out or m._warg_off() > 0.02:
				fails.append("the Warg was left off its ring (%.2f m)" % m._warg_off())
		print("white_sky_test: the hooded figure stood clear of its Warg for the shots over his shoulder: %d, by %.1f degrees at the least" % [m.hunter_stepped, m.hunter_clear_by])
		if m.hunter_clear_by < -0.05:
			fails.append("over Bram's shoulder the hooded figure is behind its Warg (%.1f degrees short of clear from the lens; the critic's glitch 3, 8 December)" % -m.hunter_clear_by)
		if m._hunter_aside:
			fails.append("the hooded figure was left a step out of its place after the shot it stood aside for")
	if m.wides_in_calling > 0:
		fails.append("a wide shot of the board cut in while the Last Page was being called (%d)" % m.wides_in_calling)
	if SummonVideo.has_clip(WhiteSkyDuel.SUMMON, "full") and SummonVideo.mode() != "off" and (not m._clip_wanted or m.summon_clips < 1):
		fails.append("the Summon's video didn't play at the Last Page (wanted %s, begun %d)" % [str(m._clip_wanted), m.summon_clips])
	print("white_sky_test: his knee: down %s, up %s; his head on it at %s from where he stands (the shots take it at %s); the child came down %.2f m" % [
		str(m.knelt), str(m.rose), str(_knee_head), str(WhiteSky.HEAD_KNELT), _knee_drop])
	if not m.knelt or not m.rose or m._kneeling:
		fails.append("Bram's knee: down %s, up %s, still down at the end %s" % [str(m.knelt), str(m.rose), str(m._kneeling)])
	if _knee_head != Vector3.INF and (_knee_head - WhiteSky.HEAD_KNELT).length() > 0.22:
		fails.append("his head on his knee is at %s, %.2f m from where the shots take it to be" % [str(_knee_head), (_knee_head - WhiteSky.HEAD_KNELT).length()])
	print("white_sky_test: %d shards of ice burst; %d buzzes of the phone asked for (the last %s)" % [m.shattered, Haptics.count, str(Haptics.last)])
	if m.shattered < 3:
		fails.append("the ice didn't break on the Last Page (%d)" % m.shattered)
	# (24 November) every blow of the duel staged to be seen: each attack on a
	# Totem its own shot as it gathers and another for its crossing, cut to as
	# it lands; and the clock never left slow
	if WhiteSky.staged_strikes and not _skip and not _page_only:
		print("white_sky_test: the duel's blows: %d gathered in their own shot, %d seen across the Circle" % [m.strike_shots, m.strikes_seen])
		if m.strike_shots < 4 or m.strikes_seen < 4:
			fails.append("the duel's four blows weren't all staged (%d shots, %d crossings)" % [m.strike_shots, m.strikes_seen])
	if Engine.time_scale < 0.99:
		fails.append("the game's clock was left slow (%.2f)" % Engine.time_scale)
	# (15 November: the last is the small hand's tap on the walk out now; the
	# Last Page's long one is watched for as it goes by)
	if Haptics.count < 5 or not _long_buzz or int(Haptics.last[0]) != int(Haptics.TAP[0]):
		fails.append("the phone's buzzes: %d asked for, the Last Page's long one %s, the last %s (wanted the small hand's, %s)" % [Haptics.count, str(_long_buzz), str(Haptics.last), str(Haptics.TAP)])
	for f in fails:
		print("white_sky_test: FAIL: ", f)
		ok = false
	return ok


var _strikes_only := false
var _strike_until := -1.0
var _strike_hooked := false

## A blow is being struck now (its gathering, its crossing, and a moment after).
func _strike_on() -> bool:
	var sc: DuelScreen = m._screen if is_instance_valid(m) else null
	if sc == null or not is_instance_valid(sc) or sc.game == null:
		return false
	if not _strike_hooked:
		_strike_hooked = true
		sc.game.beat.connect(func(method: String, _args: Array) -> void:
			if method == "fx_attack":
				_strike_until = _t + 4.5
				_next_still = minf(_next_still, _t + 0.05))
	return _t < _strike_until


func _still_later(label: String, secs: float) -> void:
	await get_tree().create_timer(secs, false).timeout
	_still(label)


## "summon" (30 November, with "duel keys page"): no still at all until the
## Last Page is tapped (the hooded figure's line, then Bram up off his
## knee), then every one, so the
## calling, the arrival, the blow and the end of the duel can be looked at
## without drawing the rest (a quarter of an hour on a machine with no GPU,
## where the whole duel's stills take an hour). "fast=4" with it plays the
## duel up to there four times as fast.
var _summon_only := false
var _blend_stills := false
var _clip_secs := 0.0
var _fast := 1.0

## The mischief's targets where he stands: the nearest crystals within
## `near` m, and (`away`) three ways off; on the walk out, the page too.
func _mis_targets(where: String, near: float, away: bool) -> Array:
	var out: Array = []
	var p: Vector3 = m._flat
	var ice: Array = []
	for c: Array in m._ice:
		var d := Vector2(float(c[5]) - p.x, float(c[6]) - p.z).length()
		if d < near:
			ice.append([d, c])
	ice.sort_custom(func(a, b): return a[0] < b[0])
	for i in mini(MIS_ICE, ice.size()):
		var c: Array = ice[i][1]
		out.append([where, "ice at (%.1f, %.1f)" % [float(c[5]), float(c[6])], Vector3(float(c[5]), 0.0, float(c[6])), "ice", c])
	if not away and is_instance_valid(m._leaf):
		out.append([where, "the page in the snow", m._leaf.global_position, "page", null])
	if away:
		var f: Vector3 = m._heading()
		var r := f.cross(Vector3.UP)
		for d: Array in [[r, "right"], [-r, "left"], [-f, "back"]]:
			out.append([where, "off to his %s" % d[1], p + (d[0] as Vector3) * 25.0, "away", null])
	return out


## A frame of the mischief: walking at the one it's on (true while it has
## one).
func _mis_step(delta: float) -> bool:
	if _mis_cur.is_empty():
		if _mis_queue.is_empty():
			return false
		_mis_cur = _mis_queue.pop_front()
		_mis_tries += 1
		_mis_t = 0.0
		_mis_still = 0.0
		_mis_near = INF
		_mis_last = m._flat
	Input.action_release("move_up")
	var tgt: Vector3 = _mis_cur[2]
	m._move_target = Vector3(tgt.x, 0.0, tgt.z)
	_mis_t += delta
	var p: Vector3 = m._flat
	var kind := String(_mis_cur[3])
	if kind == "ice":
		var c: Array = _mis_cur[4]
		var d: float = m._ice_off(c, p) - float(c[4])
		_mis_near = minf(_mis_near, d)
		# (inside it: a crystal walked into)
		if d < -0.05:
			_mis_bad.append("on %s he walked into %s (%.2f m inside its edge)" % [_mis_cur[0], _mis_cur[1], -d])
			_mis_cur[3] = "ice_done"
	else:
		_mis_near = minf(_mis_near, Vector2(tgt.x - p.x, tgt.z - p.z).length())
	if Vector2(p.x - _mis_last.x, p.z - _mis_last.z).length() < 0.002:
		_mis_still += delta
	else:
		_mis_still = 0.0
	_mis_last = p
	if _mis_still > 0.8 or _mis_t > MIS_WALK or Vector2(tgt.x - p.x, tgt.z - p.z).length() < 0.2:
		print("MISCHIEF %s: walked at %s: %.2f m %s at the nearest" % [_mis_cur[0], _mis_cur[1], _mis_near, "from its edge" if kind.begins_with("ice") else "from it"])
		_mis_cur = []
		m._move_target = Vector3.INF
	return true


func _still(label: String) -> void:
	if DisplayServer.get_name() == "headless":
		return   # (nothing's drawn headless: frame_post_draw never comes, and the run would wait on it for ever)
	# (30 November, night: and from the Last Page being asked for and signed)
	if _summon_only and is_instance_valid(m) and (not (m.rose or m.page_called or m.claimed or m.sign_begun > 0 or m.asking() == String(WhiteSkyDuel.PLAY_GATES[-1])) or (m._summon_clip and not _blend_stills)):
		return
	if _keys:
		DrawHold.hold()
		await get_tree().process_frame
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if _keys:
		DrawHold.release()
	_shots += 1
	get_viewport().get_texture().get_image().save_png(out_dir.path_join("%03d_%s.png" % [_shots, label]))

extends Node
## Whose hand is inside whom, for everyone on screen, all through a
## play-through (27 December, Gary: "the hands go through each other - didnt we
## create a bot that is suppose to check and fix all things like this"). The
## body check (tests/body_check.gd) was that, and the playtest bot had never
## been told to run it. This is run by the glitch watch (tests/qa_monitor.gd)
## whenever that is, so whenever the bot plays a part with "qa", and what it
## finds FAILS that part (tools/playtest_bot.py): it isn't a note in a report.
##
## Each hand that the camera can see, near enough for it to show (NEAR), against
## everyone else within reach of it and against its own owner's legs, body and
## head, by the skin itself (tests/touch_check.gd). A finding is a hand deeper in
## than DEEP (in somebody else) or OWN (in themself) for longer than LASTS;
## deeper than GROSS for longer than GROSS_LASTS (a tenth of a second: less
## than that at 60 frames a second nobody sees); or in and out again, FLASHES
## times in FLASH_SECS (a hand going through a leg at every stride):
##
##   QA: hands   f1234  corin's left hand (LeftHand) is 2.3 cm inside player's right hand  [the line up]
##   HANDS THROUGH: corin's left hand in player (RightHand): 2.3 cm at worst, for 1.9 s from f1234, 1.0 m from the camera  [the line up]
##
## And, found by it the first day (the hero's thumb through his thigh at every
## stride, all through Mr Hendry's talk): anyone on screen whose legs are going
## while they stay where they are, for longer than TREAD_SECS:
##
##   ON THE SPOT: player walks (run) and goes nowhere, from f1234, 1.9 m from the camera  [the line up]
##
## And (the same day, his "arm is still twisted in a weird way", twice over, of
## Corin's: tests/arm_limits.gd was made for that and had only been pointed at
## the mill-race wall): an arm held PAST degrees or more beyond what a person's
## does easily, for longer than PAST_SECS:
##
##   ARM TWISTED: player's left arm is 42 degrees past a person's (thumb) for 3.1 s from f1234, 2.4 m from the camera  [the line up]
##
## "handshots" on the command line, drawn (not --headless): nothing's drawn but
## the findings, each one's picture as the player has it with the hand close to
## beside it: <the run's folder>/hands/<number>_<who>.png.

const TOUCH := preload("res://tests/touch_check.gd")
const ARMS := preload("res://tests/arm_limits.gd")
const NEAR := 3.2          # from the camera (m)
const DEEP := 0.008
const OWN := 0.015
## (1 January 2027, Gary: "Corins arm distorts when he takes letter out of his
## pocket", "When you click on the barrel beams arms go into his body". The first
## was 12.8 cm of Corin's forearm through his chest and the second 11 cm of each
## of Bram's through his belly, and neither hand was in anything: the watch had
## hands only. A forearm in its own body now too, from FORE: at rest on a thigh
## several of them brush their own side by 2 cm.)
const FORE := 0.04
const GROSS := 0.03
const LASTS := 0.25        # s
const GROSS_LASTS := 0.1
const FLASHES := 3
const FLASH_SECS := 6.0
const EVERY := 2           # frames between looks
## (28 December: Tilly turned to watch the white light come down with hold of
## Corin's sleeve, and her arm went through herself and out behind her. Further off
## than NEAR nobody's skin is read, but a hand up behind its own back, above the
## waist, is seen from anywhere.) Metres behind the line of the back, and how far up
## from the hips to the neck.
const FAR := 9.0
const BEHIND := 0.05
const BEHIND_UP := 0.35
const PAST := 30.0         # degrees
const PAST_SECS := 0.5
const TREAD_SECS := 0.6
const TREAD_NEAR := 9.0    # m
const TREAD_MOVED := 0.15  # m/s: slower than this isn't going anywhere

var qa: Node
var root: Node
var found := {}            # what's going on now: key -> {start, last, worst, ...}
var said: Array = []
var ms := 0.0
var _figs: Array = []
var _frame := 0
var _t := 0.0
var _shots := ""
var _shot := 0
## (HANDTRACE=<who,who> in the environment: every look at their hands that finds
## one deeper in anybody than HANDLEAST cm, what their arm was doing, and how
## much it needed moving, by Figure3D's own maps, after each step of the pose)
var _trace := OS.get_environment("HANDTRACE")
var _least := OS.get_environment("HANDLEAST").to_float() * 0.01
var _need := {}


static func watch(from: Node, monitor: Node) -> Node:
	var h = load("res://tests/hands_watch.gd").new()
	h.name = "HandsWatch"
	h.qa = monitor
	h.root = from
	from.add_child(h)
	return h


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for f in root.find_children("*", "Node3D", true, false):
		_see(f)
	get_tree().node_added.connect(_see)
	var args := OS.get_cmdline_user_args()
	if "handshots" in args and DisplayServer.get_name() != "headless":
		_shots = String(args[0]).path_join("hands")
		DirAccess.make_dir_recursive_absolute(_shots)
		RenderingServer.render_loop_enabled = false
		get_tree().root.disable_3d = _lens_only
	get_tree().process_frame.connect(_look)


func _exit_tree() -> void:
	for k: String in found.keys():
		_end(k)
	for k: String in _bent.keys():
		_bent_end(k)


func _see(n: Node) -> void:
	if n is Figure3D and not n in _figs:
		_figs.append(n)


## (HANDSHOT="<words in the line>:<frames after it comes>|..." with `handshots`:
## pictures of those moments as well, whatever's found)
var _ask := []
func _asked() -> void:
	if _ask.is_empty() and OS.has_environment("HANDSHOT"):
		for a in OS.get_environment("HANDSHOT").split("|"):
			_ask.append([a.rsplit(":", true, 1)[0], int(a.rsplit(":", true, 1)[1]), -1])
	for a: Array in _ask:
		if int(a[2]) == -1 and qa._context().contains(a[0]):
			a[2] = _frame
		if int(a[2]) > 0 and _frame >= int(a[2]) + int(a[1]) and _want.is_empty():
			a[2] = -2
			var cam := root.get_viewport().get_camera_3d()
			if cam != null and root is World:
				_picture(cam, (root as World).player_doll.palm_frame("right").origin, "asked")


## (HANDFILM="<words in the line>:<from>:<to>:<step>[:<left|right|both, or tilly.right>[:<m off>]]|..."
## with `handshots`: that stretch of the day, counted in frames from when the
## words come, close to on the hero's hands, every `step` frames; and
## HANDLENS=1: only the close picture is drawn, never the whole place, which is
## ten times as quick)
var _films := []
var _lens_only := OS.get_environment("HANDLENS") != ""
func _filmed() -> void:
	if _films.is_empty() and OS.has_environment("HANDFILM"):
		for a in OS.get_environment("HANDFILM").split("|"):
			var b := a.split(":")
			_films.append({"words": b[0], "from": int(b[1]), "to": int(b[2]), "step": int(b[3]), "side": b[4] if b.size() > 4 else "right", "off": float(b[5]) if b.size() > 5 else 0.62, "at": -1})
	for f: Dictionary in _films:
		if int(f.at) < 0 and (f.words == "" or qa._context().contains(f.words)):   # (no words: from the start)
			f.at = _frame
		var n: int = _frame - int(f.at)
		if int(f.at) >= 0 and n >= int(f.from) and n <= int(f.to) and (n - int(f.from)) % int(f.step) == 0 and _want.is_empty() and root is World:
			var cam := root.get_viewport().get_camera_3d()
			var me = (root as World).player_doll
			var hand := String(f.side)
			if "." in hand:   # ("tilly.right")
				me = Cine.fig(root as World, hand.get_slice(".", 0))
				hand = hand.get_slice(".", 1)
			if cam != null and me is Figure3D:
				# (as drawn: read here, a bone's where the clip has it)
				var at := TOUCH.hand(me as Figure3D, "right" if hand == "both" else hand)
				if hand == "both":
					at = at.lerp(TOUCH.hand(me as Figure3D, "left"), 0.5)
				# ("bram.Head", "tilly.LeftUpLeg": any bone, by its name)
				if hand != "" and hand != hand.to_lower():
					at = TOUCH.bone(me as Figure3D, hand)
				if at == Vector3.INF:
					continue
				_lens_off = f.off
				_picture(cam, at, "film%d" % _films.find(f))


func _look() -> void:
	_frame += 1
	_t += get_process_delta_time()
	if _shots != "":
		_filmed()
		_asked()
		# (one in sixty drawn all the same: parts of the day wait for a frame to
		# have been drawn, and with none it stood in the attic for ever)
		if _want.is_empty():
			RenderingServer.render_loop_enabled = _frame % 60 == 0
	if not _want.is_empty():
		_take()
	if _frame % EVERY != 0 or qa._black():
		return
	var t0 := Time.get_ticks_usec()
	var near: Array = []
	for f in _figs.duplicate():
		if not is_instance_valid(f):
			_figs.erase(f)
			continue
		var fig := f as Figure3D
		if fig._skel == null or not fig.is_inside_tree() or not fig.is_visible_in_tree():
			continue
		var cam := fig.get_viewport().get_camera_3d()
		if cam == null:
			continue
		var far := cam.global_position.distance_to(fig.global_position + Vector3(0, fig.stature(), 0))
		if far > FAR:
			continue
		TOUCH.watch(fig)
		_behind(fig, cam)
		if far > NEAR + 1.0:
			continue
		_measure(fig)
		if _trace != "" and not _need.has([fig, "left"]) and _who(fig) in _trace.split(","):
			for sd: String in ["left", "right"]:
				_need[[fig, sd]] = "?"
				for c in fig._skel.get_children():
					if c is SkeletonModifier3D:
						(c as SkeletonModifier3D).modification_processed.connect(func() -> void:
							var had := String(_need[[fig, sd]])
							_need[[fig, sd]] = ("" if had.length() > 400 or c.get_index() == 0 else had) + " %s %.1f" % [c.name, float(fig._clear_need(sd)[0]) * 100.0])
		near.append([fig, cam])
	for row: Array in near:
		var fig: Figure3D = row[0]
		var cam: Camera3D = row[1]
		for side: String in ["left", "right"]:
			var at := TOUCH.hand(fig, side)
			if at == Vector3.INF or cam.global_position.distance_to(at) > NEAR or not cam.is_position_in_frustum(at):
				continue
			_arm(fig, side, cam.global_position.distance_to(at))
			for other: Array in near:
				var o: Figure3D = other[0]
				if o.get_viewport() != fig.get_viewport():
					continue
				if o == fig:
					_judge(fig, side, o, TOUCH.read(fig, side, o, ["legs", "body", "head"], 4), OWN, cam, at)
					_judge(fig, side, o, TOUCH.read(fig, side + " fore", o, ["body", "head"], 4), FORE, cam, at, true)
				elif TOUCH.near(o, at) < 0.22:
					_judge(fig, side, o, TOUCH.read(fig, side, o, ["left", "right", "left arm", "right arm", "body", "head", "legs"], 2), DEEP, cam, at)
	for k: String in found.keys():
		if _frame - int(found[k].last) > EVERY * 2:
			_end(k)
	for k: String in _bent.keys():
		if _frame - int(_bent[k].last) > EVERY * 2:
			_bent_end(k)
	_treading()
	ms += (Time.get_ticks_usec() - t0) / 1000.0


## A hand up behind their own back, at any distance they're seen from.
func _behind(f: Figure3D, cam: Camera3D) -> void:
	var lo := TOUCH.bone(f, "Hips")
	var hi := TOUCH.bone(f, "Neck")
	var l := TOUCH.bone(f, "LeftArm")
	var r := TOUCH.bone(f, "RightArm")
	if Vector3.INF in [lo, hi, l, r]:
		return
	var up := hi - lo
	var ahead := up.cross(r - l).normalized()
	for side: String in ["left", "right"]:
		var wrist := TOUCH.bone(f, side.capitalize() + "Hand")
		if wrist == Vector3.INF or not (_everywhere or cam.is_position_in_frustum(wrist)):
			continue
		var u := (wrist - lo).dot(up) / up.length_squared()
		var on_back := lo + up * u
		var across := absf((wrist - on_back).dot((r - l).normalized()))
		if u < BEHIND_UP or u > 1.2 or across > (r - l).length() or (wrist - on_back).dot(ahead) > -BEHIND:
			continue
		var key := "%s's %s hand up behind their own back" % [_who(f), side]
		if not found.has(key):
			found[key] = {"start": _frame, "t": _t, "last": _frame, "t2": _t, "worst": 0.0, "in": "back", "far": cam.global_position.distance_to(wrist), "ctx": qa._context(), "told": false}
		var e: Dictionary = found[key]
		e.last = _frame
		e.t2 = _t
		e.worst = maxf(float(e.worst), -(wrist - on_back).dot(ahead))
		if not e.told and float(e.t2) - float(e.t) >= GROSS_LASTS:
			e.told = true
			_picture(cam, wrist, _who(f))
			qa._note("hands", "%s (%s)" % [key, _doing(f, side)])

## (HANDEVERYWHERE=1: out of the picture as well)
var _everywhere := OS.get_environment("HANDEVERYWHERE") != ""


## Both arms of someone, read as they're drawn.
var _arms := {}        # figure -> {side: arm_limits.over}
var _bent := {}        # "who's side" -> what's going on now
func _measure(f: Figure3D) -> void:
	var key := f.get_instance_id()
	if _arms.has(key):
		return
	_arms[key] = {}
	f._skel.skeleton_updated.connect(func() -> void:
		if _frame % EVERY == EVERY - 1 or EVERY == 1:
			for side: String in ["left", "right"]:
				var m: Dictionary = ARMS.measure(f, side)
				_arms[key][side] = ARMS.over(m) + [ARMS.text(m)])


func _arm(f: Figure3D, side: String, far: float) -> void:
	var o: Array = (_arms[f.get_instance_id()] as Dictionary).get(side, [])
	if o.is_empty() or float(o[0]) < PAST:
		return
	var key := "%s's %s arm" % [_who(f), side]
	if not _bent.has(key):
		_bent[key] = {"start": _frame, "t": _t, "worst": 0.0, "what": "", "ctx": qa._context(), "doing": _doing(f, side)}
	var e: Dictionary = _bent[key]
	e.last = _frame
	e.t2 = _t
	if float(o[0]) > float(e.worst):
		e.worst = o[0]
		e.what = "%s: %s" % [o[1], String(o[2]).strip_edges()]
		e.far = far


func _bent_end(k: String) -> void:
	var e: Dictionary = _bent[k]
	_bent.erase(k)
	if float(e.t2) - float(e.t) < PAST_SECS:
		return
	var s := "ARM TWISTED: %s is %.0f degrees past a person's (%s) for %.1f s from f%d, %.1f m from the camera (%s)  [%s]" % [k, e.worst, e.what, float(e.t2) - float(e.t), e.start, e.far, e.doing, e.ctx]
	said.append(s)
	print(s)


## Whose legs are going with them stood where they were.
var _treads := {}      # figure -> {at, t, since, told}
func _treading() -> void:
	for f in _figs:
		if not is_instance_valid(f):
			continue
		var fig := f as Figure3D
		var key := fig.get_instance_id()
		var going := fig.is_inside_tree() and fig.is_visible_in_tree() and fig.walking and fig.seat < 0.0 \
			and (fig._clip.begins_with("walk") or fig._clip.begins_with("run"))
		if not going:
			_treads.erase(key)
			continue
		var at := fig.global_position
		if not _treads.has(key):
			_treads[key] = {"at": at, "t": _t, "since": _t, "f": _frame, "told": false}
			continue
		var e: Dictionary = _treads[key]
		var dt := _t - float(e.t)
		var moved := Vector2(at.x - (e.at as Vector3).x, at.z - (e.at as Vector3).z).length()
		e.at = at
		e.t = _t
		if dt <= 0.0 or moved / dt > TREAD_MOVED:
			e.since = _t
			e.f = _frame
			continue
		if e.told or _t - float(e.since) < TREAD_SECS:
			continue
		var cam := fig.get_viewport().get_camera_3d()
		var mid := at + Vector3(0, fig.stature() * 0.5, 0)
		if cam == null or cam.global_position.distance_to(mid) > TREAD_NEAR:
			continue
		# (any of him in the picture: over his shoulder, his middle isn't)
		var seen := [mid]
		for b: String in ["Head", "LeftArm", "RightArm", "LeftHand", "RightHand", "LeftFoot", "RightFoot"]:
			seen.append(fig.bone_pos(b))
		if not seen.any(func(q: Vector3) -> bool: return cam.is_position_in_frustum(q)):
			continue
		e.told = true
		var s := "ON THE SPOT: %s walks (%s) and goes nowhere, from f%d, %.1f m from the camera  [%s]" % [_who(fig), fig._clip, e.f, cam.global_position.distance_to(mid), qa._context()]
		said.append(s)
		print(s)


func _who(f: Figure3D) -> String:
	if root is World:
		if f == (root as World).player_doll:
			return "player"
		for n in (root as World).npcs:
			if n.doll == f:
				return String(n.def.get("id", f._model_name))
	return f._model_name


func _judge(f: Figure3D, side: String, o: Figure3D, h: Dictionary, most: float, cam: Camera3D, at: Vector3, fore := false) -> void:
	if not fore and _trace != "" and _who(f) in _trace.split(",") and float(h.deep) > _least:
		var he = f._skel.get_node_or_null("HandEase")
		print("  trace f%d %s %s %.1f cm (%s in %s) %s; held %.1f deg, ka %.2f kt %.2f k %.2f ws %.2f; need %s" % [_frame, _who(f), side, float(h.deep) * 100.0, h.part, ("" if o == f else _who(o) + "'s ") + String(h["in"]), _doing(f, side),
			rad_to_deg(float(f._clear_held[side])), he.ka[side] if he else -1.0, he.kt[side] if he else -1.0, he.k[side] if he else -1.0, he.ws[side] if he else -1.0, _need.get([f, side], "?")])
	if float(h.deep) < most:
		return
	if o == f and _hidden(f, at, cam):
		return
	var key := "%s's %s %s in %s" % [_who(f), side, "forearm" if fore else "hand", "their own body" if o == f else _who(o)]
	if not found.has(key):
		found[key] = {"start": _frame, "t": _t, "last": _frame, "t2": _t, "worst": 0.0, "in": "", "far": cam.global_position.distance_to(at), "ctx": qa._context(), "told": false}
	var e: Dictionary = found[key]
	e.last = _frame
	e.t2 = _t
	if float(h.deep) > float(e.worst):
		e.worst = h.deep
		e["in"] = h["in"]
		e["part"] = h.part
		e.far = cam.global_position.distance_to(at)
	var secs := float(e.t2) - float(e.t)
	e.looks = int(e.get("looks", 0)) + 1
	# (seen by three looks at least: eight frames a second, as the bot plays the
	# day, two looks are a quarter of a second apart and a brush that's over in
	# four frames of a real sixty, as a hand comes to rest, is caught by both)
	if not e.told and ((secs >= LASTS and int(e.looks) >= 3) or (float(e.worst) >= GROSS and (secs >= GROSS_LASTS or _flash(key, float(e.t))))):
		e.told = true
		_picture(cam, at, _who(f))
		qa._note("hands", "%s's %s %s (%s) is %.1f cm inside %s's %s (%s)" % [_who(f), side, "forearm" if fore else "hand", h.part, float(h.deep) * 100.0, "their own" if o == f else _who(o), h["in"], _doing(f, side)])


## Whether a hand's round the far side of them, where the picture hasn't got it
## (at rest there, its little finger's in his trousers and nobody could tell).
func _hidden(f: Figure3D, at: Vector3, cam: Camera3D) -> bool:
	# (or under the bedclothes: the hero's hands, flat on his back at midnight)
	if f._seat_pose == "lying" and root is World and (root as World).has_meta("village"):
		var bl = InnRooms.attic((root as World).get_meta("village")).get("blanket", null)
		if bl is MeshInstance3D and (bl as MeshInstance3D).is_visible_in_tree() \
				and ((bl as MeshInstance3D).global_transform * (bl as MeshInstance3D).get_aabb()).has_point(at):
			return true
	var mid := f.global_position
	var to_cam := cam.global_position - mid
	var to_hand := at - mid
	to_cam.y = 0.0
	to_hand.y = 0.0
	return to_cam.length() > 0.5 and to_hand.dot(to_cam.normalized()) < -0.08


## Whether that hand's been in and out of the same place lately (`t`: when this
## time began).
var _flashes := {}
func _flash(key: String, t: float) -> bool:
	var had: Array = _flashes.get(key, [])
	if had.is_empty() or float(had[-1]) != t:
		had.append(t)
	had = had.filter(func(x: float) -> bool: return t - x < FLASH_SECS)
	_flashes[key] = had
	return had.size() >= FLASHES


## What that figure's body was doing: its clip, and whatever has hold of the arm.
func _doing(f: Figure3D, side: String) -> String:
	var s := "%s, clip %s at %.2f" % [f._model_name, f._clip, f.anim.current_animation_position if f.anim != null and f.anim.is_playing() else 0.0]
	if f._action != "":
		s += ", doing " + f._action
	if f.walking:
		s += ", walking"
	if f.seat >= 0.0:
		s += ", sat"
	if f.reaching(side):
		s += ", reaching"
	if f._palms.has(side):
		s += ", palm turned"
	s += ", arm %s" % ("eased in" if f._arm_wanted(side) else ("talking, kept clear" if f._talk_clear_wanted(side) else "as the clip has it"))
	return s


## (drawn over the next two frames, not then and there: a frame forced from
## inside a frame never came back)
var _want := []
func _picture(cam: Camera3D, at: Vector3, who: String) -> void:
	if _shots != "" and _want.is_empty():
		_want = [cam, at, who, 0]
		RenderingServer.render_loop_enabled = true
		_close_up(cam, at)


## (27 December: a hand a third of the picture's height, blown up, hid fingers
## through a letter from me. A second camera goes up to it, on the player's side)
var _lens: SubViewport
var _lens_off := 0.62
func _close_up(cam: Camera3D, at: Vector3) -> void:
	if _lens == null:
		_lens = SubViewport.new()
		_lens.size = Vector2i(720, 720)
		_lens.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
		add_child(_lens)
		var c := Camera3D.new()
		c.near = 0.02
		_lens.add_child(c)
	_lens.world_3d = cam.get_world_3d()
	_lens.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var c := _lens.get_child(0) as Camera3D
	c.environment = cam.environment if cam.environment != null else null
	c.fov = 32.0
	var off := (cam.global_position - at)
	c.look_at_from_position(at + off.normalized() * minf(off.length(), _lens_off), at)
	_lens_off = 0.62
	c.make_current()


func _take() -> void:
	_want[3] += 1
	if int(_want[3]) < (2 if _lens_only else 3):
		return
	RenderingServer.render_loop_enabled = false
	var cam = _want[0]
	var at: Vector3 = _want[1]
	var who: String = _want[2]
	_want = []
	if not is_instance_valid(cam):
		return
	if _lens_only:
		var only: Image = _lens.get_texture().get_image()
		only.convert(Image.FORMAT_RGB8)
		_lens.render_target_update_mode = SubViewport.UPDATE_DISABLED
		_shot += 1
		only.save_png("%s/%s_%05d.png" % [_shots, who, _frame])
		return
	var img: Image = (cam as Camera3D).get_viewport().get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var lens: Image = _lens.get_texture().get_image()
	lens.convert(Image.FORMAT_RGB8)
	_lens.render_target_update_mode = SubViewport.UPDATE_DISABLED
	lens.resize(img.get_height(), img.get_height(), Image.INTERPOLATE_CUBIC)
	var close := lens
	var both := Image.create(img.get_width() + close.get_width(), img.get_height(), false, Image.FORMAT_RGB8)
	both.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)
	both.blit_rect(close, Rect2i(Vector2i.ZERO, close.get_size()), Vector2i(img.get_width(), 0))
	_shot += 1
	both.save_png("%s/%02d_%s_f%d.png" % [_shots, _shot, who, _frame])


func _end(k: String) -> void:
	var e: Dictionary = found[k]
	found.erase(k)
	if e.told:
		var s := "HANDS THROUGH: %s (%s): %.1f cm at worst, for %.1f s from f%d, %.1f m from the camera  [%s]" % [k, e["in"], float(e.worst) * 100.0, float(e.t2) - float(e.t), e.start, e.far, e.ctx]
		said.append(s)
		print(s)


func summary() -> String:
	return "HANDS WATCH: %d found (%.0f s of looking)" % [said.size() + found.values().filter(func(e: Dictionary) -> bool: return e.told).size(), ms / 1000.0]

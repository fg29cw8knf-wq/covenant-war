class_name TalkCam
extends RefCounted
## The camera of a conversation (29 December, Gary: "is there anything in the
## game settings that can make the whole thing look even better. Especially with
## our models so they actually look and act more real especially with the
## dioloige bits").
##
## Every talk had been one picture from start to end: the two of them side on,
## head to foot, their faces a thumbnail's size, with half the frame under the
## box. So the faces, which do a good deal (they look at each other, their
## mouths move with the words, they blink), were never near enough to see. Now a
## talk is filmed the way a scene is: over the listener's shoulder onto whoever's
## speaking, nearer when they go on, back to the two of them now and then, all
## from the one side of the pair so nobody swaps places, and never through a
## wall, a post or a passer-by. The film's own light and its soft background
## (Cine.light_shot) come with it.
##
## World._talk makes one for any talk nothing else is directing. A scene that
## takes the camera in the middle keeps it through the line it was for.
##
##   TalkCam.on = false      the talks as they were (or the setting talk_camera, which
##                           isn't on the Options page: that page is full)

static var on := true

## A line shorter than this from the other of them doesn't get a cut of its own
## (letters): "Hm." is heard over the one who's being talked to.
const SHORT := 12
## The shortest a picture stays up before it's cut away from (s).
const SHORTEST := 1.1
## How tall the picture is at the face (m): over the shoulder, close, the two.
const TALL := {"over": 1.12, "close": 0.72, "two": 2.0}
## Where the eyes sit, down from the top of the picture (0..1): the box has the
## bottom third.
const EYES_AT := 0.33
## How far the picture goes in while it's held (of its distance), and over how long.
const PUSH := 0.07
const PUSH_SECS := 9.0
## How bright the picture is by day, of the game's own.
const DAY_STOP := 0.84
## A new picture taken from this near the last one, looking the same way, isn't a
## cut but a hop (m).
const NEAR_CUT := 0.9
## How far off the camera may be from anyone who isn't talking (m).
const ELBOW := 0.5

var w: World
var id := ""            # who the player's talking to
var side := 0.0         # which side of the pair the camera's on (1, -1), once it's chosen
var said := 0           # lines so far
var run_on := 0         # lines in a row from the same one
var last := ""
var shown := ""         # the picture that's up: "over:<who>", "close:<who>", "two"
var token := -1         # the camera's, as this left it (Cine.take_camera)
var let_be := 0         # lines left to a scene's own picture
var fresh: SceneTreeTimer    # running while the picture up is too new to cut away from
var cuts: Array = []    # the pictures taken, in order (for the tests)
var bad: Array = []     # nothing clear was to be had for these
var _why := {}


## A talk's camera, begun; null if this one's being directed, or can't be.
static func begin(p_w: World, npc: Dictionary) -> TalkCam:
	if not on or not bool(Game.settings.get("talk_camera", true)) or p_w == null or p_w.director.is_valid():
		return null
	var who := String(npc.def.get("id", ""))
	if who == "" or not (npc.doll is Figure3D) or not (p_w.player_doll is Figure3D):
		return null
	var t := TalkCam.new()
	t.w = p_w
	t.id = who
	t.token = int(p_w.get_meta("cine_cam", 0))
	p_w.director = t.cut
	p_w.set_meta("talk_cam", t)
	return t


## The talk's over: the camera back behind the player, if it's still this one's.
func end() -> void:
	if w == null or not is_instance_valid(w):
		return
	w.director = Callable()
	w.remove_meta("talk_cam")
	var ca := w.cam.attributes as CameraAttributesPractical if w.cam != null else null
	if ca != null:
		ca.exposure_multiplier = 1.0
		ca.dof_blur_near_enabled = false
	if shown == "" or not w.is_inside_tree() or not w.cine:
		return
	if int(w.get_meta("cine_cam", 0)) != token:
		return   # (a scene has it, and takes it home itself)
	w.cine_hand_back()


## Before each line (World.run_steps): who has it, or "?" for a choice.
func cut(who: String) -> void:
	if w == null or not is_instance_valid(w) or w.player == null:
		return
	# a scene has taken the camera since: its picture stays for the line it was for
	var now_token := int(w.get_meta("cine_cam", 0))
	if now_token != token:
		token = now_token
		shown = "theirs"
		let_be = 1
		last = who
		run_on = 0
		return
	if let_be > 0 and who != "?":
		let_be -= 1
		if who == last:
			return
	if who == "narrator" or (who != "?" and not _said()):
		return   # (a thought, or the game's own words: the picture as it is)
	said += 1
	run_on = run_on + 1 if who == last else 1
	var was := last
	last = who
	var line := _line()
	var on_whom := id if who == "?" else who
	if on_whom != "player" and on_whom != id:
		if Cine.body(w, on_whom) == null or not (Cine.fig(w, on_whom) is Figure3D):
			return
	var want := "over:" + on_whom
	if who == "?":
		pass   # the one who's waiting for the answer, on the left, clear of the answers
	elif run_on >= 3 or (run_on == 2 and line.length() > 60):
		want = "close:" + on_whom
	elif said % 7 == 0 and was != "":
		want = "two"
	if shown != "" and shown != "theirs" and _framed(on_whom if shown == "two" or shown.ends_with(":" + on_whom) else shown.get_slice(":", 1)):
		if want == shown or (shown == "close:" + on_whom and who != "?"):
			return   # (it goes on in the picture that's up)
		if who != "?" and line.length() < SHORT and was != "?":
			return
		if fresh != null and fresh.time_left > 0.0 and who != "?":
			_in_a_moment(want, on_whom, said)
			return
	_cut_to(want, on_whom)


func _cut_to(want: String, on_whom: String) -> void:
	for kind: String in [want, "over:" + on_whom, "close:" + on_whom, "two"]:
		if _take(kind, on_whom):
			fresh = w.get_tree().create_timer(SHORTEST, false)
			return
	bad.append("%s: %s (%s)" % [on_whom, _line().left(40), ", ".join(_why.keys())])
	_why.clear()


## The picture up has only just been cut to: the next waits till it's been seen,
## if it's still wanted by then.
func _in_a_moment(want: String, on_whom: String, line_no: int) -> void:
	await fresh.timeout
	if w != null and is_instance_valid(w) and w.has_meta("talk_cam") and w.get_meta("talk_cam") == self and said == line_no and int(w.get_meta("cine_cam", 0)) == token:
		_cut_to(want, on_whom)


## Is their face still well in the picture that's up? (They may have sat down, or
## walked, since it was cut to.)
func _framed(whom: String) -> bool:
	var h := Cine.head(w, whom)
	if w.cam.is_position_behind(h):
		return false
	var p := w.cam.unproject_position(h) / Vector2(w.get_viewport().get_visible_rect().size)
	return p.x > 0.12 and p.x < 0.88 and p.y > 0.1 and p.y < 0.58


func _line() -> String:
	return String(w.get_meta("line_now", ""))


func _said() -> bool:
	var l := _line()
	return l == "" or DialogueBox.is_said(l)


## Cuts to `kind` if there's somewhere clear to take it from.
func _take(kind: String, whom: String) -> bool:
	var other := "player" if whom != "player" else id
	var a := Cine.head(w, whom)
	var b := Cine.head(w, other)
	var axis := a - b
	axis.y = 0.0
	if axis.length() < 0.45:
		_why["stood too near"] = true
		return false
	var apart := axis.length()
	axis = axis.normalized()
	# which side: the one that has the other person on the left, looking right,
	# and the answers (which are on the right) over the player's shoulder; the
	# other if there's no seeing from it. Chosen once.
	var sides: Array = [side] if side != 0.0 else [1.0, -1.0]
	for sd: float in sides:
		# (to the camera's right as it looks from the player to them, and so the
		# same way round the world whoever's speaking)
		var from_player := axis if whom != "player" else -axis
		var out := from_player.cross(Vector3.UP).normalized() * -sd
		for shot: Array in _shots(kind, a, b, axis, apart, out):
			if not _clear(shot[0], shot[1], whom, other):
				continue
			side = sd
			_show(kind, shot[0], shot[1], shot[2], a)
			return true
	return false


## The places to take `kind` from: [from, at, how tall the picture is there].
func _shots(kind: String, a: Vector3, b: Vector3, axis: Vector3, apart: float, out: Vector3) -> Array:
	var got: Array = []
	if kind == "two":
		var mid := (a + b) * 0.5
		# (both faces well inside it, however square the screen)
		var size := Vector2(w.get_viewport().get_visible_rect().size)
		var tall := maxf(TALL.two, apart * maxf(1.15, 1.6 / maxf(size.x / maxf(size.y, 1.0), 0.5)))
		for back: float in [maxf(2.9, tall * 1.2), 2.4]:
			got.append([mid + out * back + axis * 0.25 + Vector3(0, 0.02, 0), mid, tall])
		return got
	if kind.begins_with("close"):
		for k: Array in [[1.35, 0.5], [1.15, 0.62], [1.0, 0.34], [1.3, 0.95], [0.95, 1.05]]:
			got.append([a - axis * float(k[0]) + out * float(k[1]) + Vector3(0, -0.02, 0), a, TALL.close])
		return got
	for k: Array in [[0.9, 0.56, 0.07], [0.7, 0.6, 0.1], [0.45, 0.64, 0.06], [1.15, 0.62, 0.12], [0.6, 0.45, 0.1]]:
		var up := maxf(b.y - a.y, -0.25) * 0.8   # (someone sat, or a child: from the other's own height, nearly)
		got.append([Vector3(b.x, a.y + up, b.z) - axis * float(k[0]) + out * float(k[1]) + Vector3(0, float(k[2]), 0), a, TALL.over])
	return got


func _show(kind: String, from: Vector3, face: Vector3, tall: float, a: Vector3) -> void:
	var d := from.distance_to(face)
	var fov := clampf(rad_to_deg(2.0 * atan(tall * 0.5 / maxf(0.4, d))), 15.0, 46.0)
	var h := 2.0 * d * tan(deg_to_rad(fov) * 0.5)
	# the eyes a third of the way down; over a shoulder, whoever it's of on the
	# side they look from
	var at := face - Vector3(0, h * (0.5 - EYES_AT), 0)
	if not kind.begins_with("two"):
		var right := (face - from).cross(Vector3.UP).normalized()
		var other := Cine.head(w, "player" if not kind.ends_with(":player") else id)
		var lean := signf(right.dot(other - from))
		at += right * lean * h * (0.2 if kind.begins_with("over") else 0.14)
	var to := from.lerp(at, PUSH)
	if shown == "" and not w.cine:
		# out of the walking about: the camera comes in to them, no cut
		_glide(from, at, to, fov)
	elif w.cam.global_position.distance_to(from) < NEAR_CUT and (-w.cam.global_basis.z).angle_to(at - from) < 0.4 and absf(w.cam.fov - fov) < 22.0:
		# (nearly the picture that's up: cut to, it's a hop; so it eases over)
		_glide(from, at, to, fov)
	else:
		Cine.drift(w, from, to, at, at, PUSH_SECS, fov)
	token = int(w.get_meta("cine_cam", 0))
	_lens(kind.begins_with("over"), d)
	shown = kind
	cuts.append([kind, from, at, fov])


## Whoever the picture's over the shoulder of goes soft, on a machine that can
## (Gfx.level 2: the Mac, or a phone on Full).
func _lens(over: bool, d: float) -> void:
	var ca := w.cam.attributes as CameraAttributesPractical
	if ca == null:
		return
	# (by day, stopped down a little: exposed for the green, a face near to in
	# the sun came out white down one side)
	ca.exposure_multiplier = DAY_STOP if Cine._fill_energy(w) < Cine.FILL_DAY else 1.0
	if Gfx.level() < 2:
		return
	ca.dof_blur_near_enabled = over
	if over:
		ca.dof_blur_near_distance = d * 0.72
		ca.dof_blur_near_transition = d * 0.3


## How a line's felt when nothing says so: by how it ends.
static func sense(line: String) -> String:
	var l := line.strip_edges()
	# (1 January: a thought's read too, out of its brackets: it's felt, if it isn't said)
	var thought := false
	for wrap: Array in [["[i]", "[/i]"], ["(", ")"], ["[i]", "[/i]"]]:
		if l.begins_with(String(wrap[0])) and l.ends_with(String(wrap[1])):
			l = l.substr(String(wrap[0]).length(), l.length() - String(wrap[0]).length() - String(wrap[1]).length()).strip_edges()
			thought = true
	l = l.trim_suffix("'").trim_suffix("\"")
	if l.ends_with("?"):
		return "thinks" if thought else "asks"
	if l.ends_with("!"):
		return "shock" if thought else "loud"
	# (a few words that are never said any other way; everything else is the line's own
	# to say: {"feel": ...})
	var low := " " + l.to_lower() + " "
	for cue: Array in [[" thank you", "warm"], [" thanks", "warm"], ["i'm sorry", "sad"], [" i am sorry", "sad"], ["well done", "warm"],
			["be careful", "worried"], ["promise me", "worried"], ["forgive me", "sad"]]:
		if low.contains(String(cue[0])):
			return String(cue[1])
	return "thinks" if thought and l.ends_with("...") else ""


func _glide(from: Vector3, at: Vector3, to: Vector3, fov: float) -> void:
	var world := w
	Cine.move(world, from, at, 0.7, fov)
	var mine := int(world.get_meta("cine_cam", 0))
	await world.get_tree().create_timer(0.72, false).timeout
	if is_instance_valid(world) and Cine.has_camera(world, mine):
		Cine.drift(world, from, to, at, at, PUSH_SECS, fov)
		if token == mine:
			token = int(world.get_meta("cine_cam", 0))


## Nothing solid between the camera and the face, the camera in nothing, and
## nobody else stood in the way or at the lens.
func _clear(from: Vector3, face: Vector3, whom: String, other: String) -> bool:
	# (the ground's height is the village's own: in the mill or a room, set far off
	# to one side, it's a hill that isn't there, so the floor's where they stand)
	var pp := w.player.global_position
	var floor_y := Cine.ground(w, from) if absf(Cine.ground(w, pp) - pp.y) < 0.6 else pp.y
	if from.y < floor_y + 0.35:
		_why["under the ground"] = true
		return false
	if w._clear_way(face, from) < 0.97:
		_why["inside something"] = true
		return false
	var space := w.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(from, face)
	var skip: Array[RID] = []
	for p: String in [whom, other, "player", id]:
		var bd := Cine.body(w, p)
		if bd is CollisionObject3D:
			skip.append((bd as CollisionObject3D).get_rid())
	q.exclude = skip
	q.hit_from_inside = true
	var hit := space.intersect_ray(q) if space != null else {}
	if not hit.is_empty():
		_why["behind " + String((hit.collider as Node).name)] = true
		return false
	var a2 := Vector2(from.x, from.z)
	var b2 := Vector2(face.x, face.z)
	for e: Node3D in _others([whom, other]):
		var g := e.global_position
		if absf(g.y - from.y) > 3.0:
			continue
		var e2 := Vector2(g.x, g.z)
		if e2.distance_to(a2) < ELBOW or (e2.distance_to(Geometry2D.get_closest_point_to_segment(e2, a2, b2)) < 0.4 and e2.distance_to(b2) > 0.5):
			_why["someone in the way"] = true
			return false
	return true


func _others(but: Array) -> Array:
	var out: Array = []
	for n in w.npcs:
		if not (String(n.def.get("id", "")) in but) and (n.body as Node3D).is_visible_in_tree():
			out.append(n.body)
	var ex: Dictionary = w.get_meta("extras", {})
	for k in ex:
		var eb = ex[k].get("body", null)
		if not (String(k) in but) and eb != null and is_instance_valid(eb) and (eb as Node3D).is_visible_in_tree():
			out.append(eb)
	if not ("player" in but):
		out.append(w.player)
	return out

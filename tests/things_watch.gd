extends Node
## Hands and the things they hold, for everyone on screen, all through a
## play-through (27 December, Gary, an hour after the bot had been given eyes for
## hands: "button jumps from one hand to the other", "holding tams letter hand
## goes through", "why isnt the bot getting any of this". It looked at hands in
## PEOPLE. Nothing looked at a hand in a thing, nor at whether a thing had anyone
## carrying it). Run by the glitch watch with tests/hands_watch.gd, and what it
## finds fails the bot's part as that does:
##
##   HAND IN THING: player's left hand goes through Letter (LeftHandMiddle2): 9 mm of finger the other side, for 3.1 s from f1234, 2.4 m from the camera  [the line up]
##     A finger or a palm with the surface of something inside it. Each point of
##     the hand's skin is looked at from the bone under it: a surface met on the
##     way out is in the flesh by what's left of the way. A few millimetres is a
##     grip (IN). `right through`: the bones themselves cross it.
##   NOBODY'S CARRYING: Button goes 15 cm by itself (last in corin's hand), from f1234 ...
##     Something that's been in a hand, moving with no hand taking it.
##
##   NOBODY'S HAND ON: MothCard hangs in front of tilly, 9 cm from anyone's hand, for 5.8 s from f1234 ...
##     Something carried in front of somebody (Figure3D.carry) and no hand by it.
##
## A thing that's meant to fly (a card thrown, a coin tossed) says so:
## set_meta("flies", true) on it.

const TOUCH := preload("res://tests/touch_check.gd")
const NEAR := 3.2          # from the camera (m)
const SMALL := 0.5         # the longest side of what counts as a thing (m)
const IN := 0.0045         # m
const LASTS := 0.25        # s
const EVERY := 2
const GAP := 0.03
const SLIP := 0.004        # m a frame: what a finger rolls it
const AIR := 0.05
const HANGS := 0.05        # m from the nearest hand
const HANGS_SECS := 0.4
const FINGERS := ["Hand", "HandMiddle1", "HandIndex1", "HandPinky1", "HandIndex2", "HandMiddle2", "HandRing2", "HandIndex3", "HandMiddle3", "HandRing3", "HandPinky3", "HandThumb2", "HandThumb3"]

var qa: Node
var root: Node
var said: Array = []
var ms := 0.0
var _figs: Array = []
var _things: Array = []
var _known := {}
var _space: RID
var _solid := {}           # a mesh's RID -> [body, place, shape] (or null)
var _frame := 0
var _t := 0.0
var _found := {}
var _held := {}            # a held node's id -> {node, by, at, hands, own}
var _cam_was := Transform3D()
var _cam_f := -1
var _cam_cut := false
var _trace := OS.get_environment("THINGTRACE") != ""


static func watch(from: Node, monitor: Node) -> Node:
	var h = load("res://tests/things_watch.gd").new()
	h.name = "ThingsWatch"
	h.qa = monitor
	h.root = from
	from.add_child(h)
	return h


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_space = PhysicsServer3D.space_create()
	PhysicsServer3D.space_set_active(_space, true)
	for f in root.find_children("*", "Node3D", true, false):
		_see(f)
	get_tree().node_added.connect(_see)
	get_tree().physics_frame.connect(_look)
	get_tree().process_frame.connect(_look)


func _exit_tree() -> void:
	for k: String in _found.keys():
		_end(k)
	for k in _solid:
		if _solid[k] != null:
			PhysicsServer3D.free_rid(_solid[k][0])
	PhysicsServer3D.free_rid(_space)


func _see(n: Node) -> void:
	if n is Figure3D:
		if not n in _figs:
			_figs.append(n)
	elif n is MeshInstance3D and not _known.has(n.get_instance_id()):   # (moved to another's hands, it's added again)
		_known[n.get_instance_id()] = true
		_things.append(n)


## What a mesh is as a solid, stood in a space of this check's own, each at its
## own place in it, so nothing has to be moved.
func _body(mi: MeshInstance3D):
	var key := mi.mesh.get_rid()
	if not _solid.has(key):
		_solid[key] = null
		var sh := mi.mesh.create_trimesh_shape()
		if sh != null and not (sh as ConcavePolygonShape3D).get_faces().is_empty():
			(sh as ConcavePolygonShape3D).backface_collision = true
			var b := PhysicsServer3D.body_create()
			PhysicsServer3D.body_set_mode(b, PhysicsServer3D.BODY_MODE_STATIC)
			PhysicsServer3D.body_add_shape(b, sh.get_rid())
			var place := Vector3(500.0 * (_solid.size() % 60), 500.0 * int(_solid.size() / 60.0), 0.0)
			PhysicsServer3D.body_set_state(b, PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D(Basis.IDENTITY, place))
			PhysicsServer3D.body_set_space(b, _space)
			_solid[key] = [b, place, sh]
	return _solid[key]


func _name(n: Node) -> String:
	var c := n
	for i in 6:
		if c == null or c == root:
			break
		if not String(c.name).begins_with("@") and not c is MeshInstance3D:
			return String(c.name)
		c = c.get_parent()
	return String(n.name)


## Whether a mesh is a thing a hand could be in: small, solid, drawn, nobody's body.
func _is_thing(mi: MeshInstance3D, most := SMALL) -> bool:
	if mi.mesh == null or mi.skin != null or not mi.is_inside_tree() or not mi.is_visible_in_tree():
		return false
	if String(mi.get_parent().name) == "UseGlow":
		return false   # (the ring round what can be used)
	var s := mi.global_transform.basis.get_scale()
	var a := mi.get_aabb().size * s
	if maxf(a.x, maxf(a.y, a.z)) > most or a.length() < 0.004:
		return false
	var m := mi.material_override if mi.material_override != null else mi.get_active_material(0)
	if m is BaseMaterial3D and ((m as BaseMaterial3D).billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED or (m as BaseMaterial3D).blend_mode != BaseMaterial3D.BLEND_MODE_MIX
			or ((m as BaseMaterial3D).transparency == BaseMaterial3D.TRANSPARENCY_ALPHA and (m as BaseMaterial3D).albedo_color.a < 0.7)):
		return false   # (a glow, a light's halo)
	if m is ShaderMaterial and (m as ShaderMaterial).shader != null and "blend_add" in (m as ShaderMaterial).shader.code:
		return false   # (the same, the village's own: AshfordVillage.glow_sprite)
	return true


## A hand against one mesh: {deep (m), n, part, core}.
func read(f: Figure3D, side: String, mi: MeshInstance3D) -> Dictionary:
	var out := {"deep": 0.0, "n": 0, "part": "", "core": false}
	var solid = _body(mi)
	var at: Array = TOUCH._pose.get(f.get_instance_id(), [])
	if solid == null or at.is_empty():
		return out
	var ss := PhysicsServer3D.space_get_direct_state(_space)
	var place: Vector3 = solid[1]
	var xf := mi.global_transform
	var inv := xf.affine_inverse()
	var box := mi.get_aabb()
	var q := PhysicsRayQueryParameters3D.new()
	q.hit_back_faces = true
	q.hit_from_inside = false
	var sk := f._skel
	var pre := side.capitalize() + "Hand"
	var hit_part := func(a: Vector3, b: Vector3) -> float:
		# how much of a-b (world) is past the surface, 0 if it doesn't meet it
		var la := inv * a
		var lb := inv * b
		if not box.grow(box.size.length() * 0.02 + 0.0001).intersects_segment(la, lb):
			return 0.0
		q.from = place + la
		q.to = place + lb
		var h := ss.intersect_ray(q)
		if h.is_empty():
			return 0.0
		return ((h.position as Vector3) - q.to).length() / maxf((lb - la).length(), 1e-9) * a.distance_to(b)
	# the bones themselves, finger by finger to its tip
	for fn: String in ["Index", "Middle", "Ring", "Pinky", "Thumb"]:
		var last := sk.find_bone(pre)
		for i in [1, 2, 3, 4]:
			var a: Vector3 = (at[last] as Transform3D).origin
			var b := sk.find_bone(pre + fn + str(i)) if i < 4 else -1
			var p: Vector3 = (at[b] as Transform3D).origin if b >= 0 else (a + _on(sk, at, last) if i == 4 else Vector3.INF)
			if p == Vector3.INF:
				continue
			# (the palm's bones run under the skin: from the wrist to the knuckles they count too)
			if hit_part.call(a, p) > 0.0:
				out.core = true
				out.part = pre + fn + str(mini(i, 3))
				out.deep = maxf(out.deep, 0.008)
				out.n += 1
			if b >= 0:
				last = b
	var fm := TOUCH._build(f)
	var mid := TOUCH.hand(f, side)
	var mine := TOUCH._drawn(f, fm, [side], mid, 0.24)
	var dom: PackedInt32Array = fm.dom
	var hb := sk.find_bone(pre)
	var i1 := sk.find_bone(pre + "Index1")
	var p1 := sk.find_bone(pre + "Pinky1")
	if p1 < 0:
		p1 = sk.find_bone(pre + "Ring1")
	var w0: Vector3 = (at[hb] as Transform3D).origin
	var flat := Plane(w0, (at[i1] as Transform3D).origin, (at[p1] as Transform3D).origin) if i1 >= 0 and p1 >= 0 else Plane()
	var near_box := (xf * box).grow(0.02)
	for i: int in mine:
		var v: Vector3 = mine[i]
		if not near_box.has_point(v):
			continue
		var b := dom[i]
		var o: Vector3 = (at[b] as Transform3D).origin
		var c := o
		if b == hb:
			c = flat.project(v)
		else:
			var kids := sk.get_bone_children(b)
			var e: Vector3 = (at[kids[0]] as Transform3D).origin if kids.size() > 0 else o + _on(sk, at, b)
			c = Geometry3D.get_closest_point_to_segment(v, o, e)
		if c.distance_to(v) < 0.002 or c.distance_to(v) > 0.04:
			continue
		var d: float = hit_part.call(c, v)
		if d > 0.002:
			out.n += 1
			if d > float(out.deep):
				out.deep = d
				if not out.core:
					out.part = sk.get_bone_name(b)
	return out


## A finger's end from its last joint: on the way it was made to go, as turned.
func _on(sk: Skeleton3D, at: Array, b: int) -> Vector3:
	var r := sk.get_bone_global_rest(b)
	var g := at[b] as Transform3D
	return g.basis * (r.basis.inverse() * ((r.origin - sk.get_bone_global_rest(sk.get_bone_parent(b)).origin) * 0.7))


## Once a frame, before anything's been moved for the next: as it was drawn (a
## thing moved in the physics' step is off again by the time process_frame comes).
var _looked := -1
func _look() -> void:
	if Engine.get_process_frames() == _looked:
		return
	_looked = Engine.get_process_frames()
	_frame += 1
	_t += get_process_delta_time()
	if qa._black():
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
		if cam == null or cam.global_position.distance_to(fig.global_position + Vector3(0, fig.stature(), 0)) > NEAR + 1.0:
			continue
		TOUCH.watch(fig)
		near.append([fig, cam])
	_carried(near)
	if _frame % EVERY == 0:
		_hung(near)
	if _frame % EVERY == 0 and not near.is_empty():
		_hands_in(near)
	for k: String in _found.keys():
		if _frame - int(_found[k].last) > EVERY * 2:
			_end(k)
	ms += (Time.get_ticks_usec() - t0) / 1000.0


func _hands_in(near: Array) -> void:
	var hands: Array = []
	for row: Array in near:
		for side: String in ["left", "right"]:
			var at := TOUCH.hand(row[0], side)
			var cam: Camera3D = row[1]
			if at != Vector3.INF and cam.global_position.distance_to(at) < NEAR and cam.is_position_in_frustum(at):
				hands.append([row[0], side, at, cam])
	if hands.is_empty():
		return
	for i in range(_things.size() - 1, -1, -1):
		var m = _things[i]
		if not is_instance_valid(m):
			_things.remove_at(i)
			continue
		var mi := m as MeshInstance3D
		if not mi.is_inside_tree():
			continue
		var g := mi.global_position
		for h: Array in hands:
			# (cloth gives: a hand on a rag)
			if g.distance_squared_to(h[2]) > 0.5 or mi.has_meta("cloth") or mi.get_parent().has_meta("cloth") or not _is_thing(mi) or mi.get_viewport() != (h[0] as Node).get_viewport():
				continue
			if not (mi.global_transform * mi.get_aabb()).grow(0.13).has_point(h[2]):
				continue
			var r := read(h[0], h[1], mi)
			if _trace and float(r.deep) > 0.002:
				print("  thing f%d %s %s in %s: %.1f mm, %d points, %s%s" % [_frame, _who(h[0]), h[1], _name(mi) + "/" + String(mi.name) + str(mi.get_aabb().size * mi.global_transform.basis.get_scale()), float(r.deep) * 1000.0, r.n, r.part, " THROUGH" if r.core else ""], " thumb %s k %s" % [(mi.global_transform.affine_inverse() * ((TOUCH._pose[(h[0] as Figure3D).get_instance_id()] as Array)[(h[0] as Figure3D)._skel.find_bone(String(h[1]).capitalize() + "HandThumb3")] as Transform3D).origin).snappedf(0.001), (h[0] as Figure3D)._pinches.get(h[1], {}).get("k")])
			if float(r.deep) < IN or (int(r.n) < 4 and not r.core):
				continue
			var key := "%s's %s hand goes through %s" % [_who(h[0]), h[1], _name(mi)]
			if not _found.has(key):
				_found[key] = {"start": _frame, "t": _t, "looks": 0, "worst": 0.0, "n": 0, "part": "", "core": false, "ctx": qa._context(), "far": (h[3] as Camera3D).global_position.distance_to(h[2])}
			var e: Dictionary = _found[key]
			if int(e.get("last", -1)) != _frame:
				e.looks += 1
			e.last = _frame
			e.t2 = _t
			if int(e.looks) in [3, 24] and not e.has("shot%d" % e.looks) and qa.hands != null:
				e["shot%d" % e.looks] = true
				qa.hands._picture(h[3], h[2], "%s_%s_in_%s" % [_who(h[0]), h[1], _name(mi)])
			e.core = e.core or r.core
			if float(r.deep) >= float(e.worst):
				e.worst = r.deep
				e.n = maxi(e.n, r.n)
				e.part = r.part


func _end(k: String) -> void:
	var e: Dictionary = _found[k]
	_found.erase(k)
	if int(e.looks) < 3 or float(e.t2) - float(e.t) < LASTS:
		return
	_say("HAND IN THING: %s (%s): %s, for %.1f s from f%d, %.1f m from the camera  [%s]" % [k, e.part, "right through" if e.core else "%.0f mm of it the other side" % (float(e.worst) * 1000.0),
		float(e.t2) - float(e.t), e.start, e.far, e.ctx])


func _say(s: String) -> void:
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


## What there is of a thing to touch.
func _bits(node: Node3D) -> Array:
	var all: Array = [node] if node is MeshInstance3D else []
	all.append_array(node.find_children("*", "MeshInstance3D", true, false))
	return all.filter(func(mi) -> bool: return _is_thing(mi as MeshInstance3D, 1.5))


## The hands near a thing: [[how far (m), whose, which, where the hand is], ...].
func _hands_by(node: Node3D, near: Array) -> Array:
	var out: Array = []
	var parts := _bits(node)
	if parts.is_empty():
		return out
	for row: Array in near:
		var f: Figure3D = row[0]
		var at: Array = TOUCH._pose.get(f.get_instance_id(), [])
		if at.is_empty():
			continue
		for side: String in ["Left", "Right"]:
			var hb := f._skel.find_bone(side + "Hand")
			if hb < 0 or (at[hb] as Transform3D).origin.distance_to(node.global_position) > 0.9:
				continue
			var best := INF
			for m: MeshInstance3D in parts:
				var inv := m.global_transform.affine_inverse()
				var box := m.get_aabb()
				for bn: String in FINGERS:
					var b := f._skel.find_bone(side + bn)
					if b < 0:
						continue
					var p: Vector3 = (at[b] as Transform3D).origin
					best = minf(best, (m.global_transform * (inv * p).clamp(box.position, box.end)).distance_to(p) - 0.012)
			out.append([best, _who(f), side.to_lower(), (at[hb] as Transform3D).orthonormalized()])
	return out


## A thing goes where a hand takes it, or it stays put. What it moves that isn't
## either (against the hands touching it, and against the room) it does by
## itself: AIR of that in a second is a thing going from hand to hand on its own.
func _carried(near: Array) -> void:
	for row: Array in near:
		var f: Figure3D = row[0]
		var n := f.holding()
		if n == null and f._grip.has("node") and is_instance_valid(f._grip.node):
			n = f._grip.node
		if n == null or not n.is_inside_tree():
			continue
		var id := n.get_instance_id()
		if not _held.has(id):
			_held[id] = {"node": n, "by": _who(f), "at": n.global_position, "hands": {}, "own": [], "new": true}
		else:
			_held[id].by = _who(f)
	for id in _held.keys():
		var e: Dictionary = _held[id]
		if not is_instance_valid(e.node) or not (e.node as Node3D).is_inside_tree():
			_held.erase(id)
			continue
		var n := e.node as Node3D
		var was: Vector3 = e.at
		var now := n.global_position
		var hands_were: Dictionary = e.hands
		e.at = now
		e.hands = {}
		if near.is_empty() or not n.is_visible_in_tree() or n.has_meta("flies"):
			e.own = []
			continue
		var by := _hands_by(n, near)
		var least := was.distance_to(now)
		var moved := least
		for h: Array in by:
			var k := "%s %s" % [h[1], h[2]]
			e.hands[k] = [h[0], h[3]]
			# (touching it before or after: it's the hand it left, or the one it came to)
			if hands_were.has(k) and minf(float(h[0]), float(hands_were[k][0])) < GAP:
				var would := (h[3] as Transform3D) * ((hands_were[k][1] as Transform3D).affine_inverse() * was)
				least = minf(least, would.distance_to(now))
		if not _seen(n, near[0][1]) or qa_cut():
			e.own = []
			continue
		if _trace and least > 0.004:
			print("  own f%d %s moved %.1f cm, %.1f of it by itself (%s)" % [_frame, _name(n), moved * 100.0, least * 100.0, e.by])
		if least > SLIP:
			(e.own as Array).append([_t, least, _frame])
		while not (e.own as Array).is_empty() and _t - float(e.own[0][0]) > 1.0:
			(e.own as Array).pop_front()
		var sum := 0.0
		for o: Array in e.own:
			sum += o[1]
		if sum > AIR and least <= SLIP:   # (it's come to rest: said once, whole)
			_say("NOBODY'S CARRYING: %s goes %.0f cm by itself (last in %s's hand), from f%d, %.1f m from the camera  [%s]" % [_name(n), sum * 100.0, e.by, e.own[0][2], (near[0][1] as Camera3D).global_position.distance_to(now), qa._context()])
			e.own = []


## Whether the picture's just cut: things are put where the next shot wants them.
func qa_cut() -> bool:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return true
	var x := cam.global_transform
	var cut := _cam_was.origin.distance_to(x.origin) > 0.3 or _cam_was.basis.z.angle_to(x.basis.z) > 0.35
	if _cam_f != _frame:
		_cam_f = _frame
		_cam_cut = cut
		_cam_was = x
	return _cam_cut


var _hanging := {}
func _hung(near: Array) -> void:
	for row: Array in near:
		var f: Figure3D = row[0]
		for n in f._pivot.get_children():
			if not n is Node3D or n == f.model or n.has_meta("flies") or not (n as Node3D).is_visible_in_tree() or not _seen(n, row[1]):
				continue
			var by := _hands_by(n, near)
			if by.is_empty() and _bits(n).is_empty():
				continue   # (a mark, a light: nothing to see)
			var gap := INF
			for h: Array in by:
				gap = minf(gap, h[0])
			var id := n.get_instance_id()
			if gap < HANGS:
				_hang_end(id)
				continue
			if not _hanging.has(id):
				_hanging[id] = {"what": _name(n), "who": _who(f), "t": _t, "f": _frame, "gap": gap, "ctx": qa._context()}
			_hanging[id].t2 = _t
			_hanging[id].last = _frame
			_hanging[id].gap = maxf(_hanging[id].gap, gap if gap < INF else 1.0)
	for id in _hanging.keys():
		if _frame - int(_hanging[id].last) > EVERY * 2:
			_hang_end(id)


func _hang_end(id: int) -> void:
	if not _hanging.has(id):
		return
	var e: Dictionary = _hanging[id]
	_hanging.erase(id)
	if float(e.t2) - float(e.t) >= HANGS_SECS:
		_say("NOBODY'S HAND ON: %s hangs in front of %s, %.0f cm from anyone's hand, for %.1f s from f%d  [%s]" % [e.what, e.who, float(e.gap) * 100.0, float(e.t2) - float(e.t), e.f, e.ctx])


func _seen(n: Node3D, cam: Camera3D) -> bool:
	return cam != null and cam.global_position.distance_to(n.global_position) < NEAR and cam.is_position_in_frustum(n.global_position)


func summary() -> String:
	return "THINGS WATCH: %d found (%.0f s of looking)" % [said.size(), ms / 1000.0]

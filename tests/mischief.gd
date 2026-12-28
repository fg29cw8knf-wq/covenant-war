extends Node
## The mischief pass for any part of the game where the player has the
## controls (2 December; Gary's yes to "a mischief pass", and his "2 yes" to
## running it over Chapter 1 too). The same round p1_v7_test plays in Ashford,
## for the other play-throughs to use (solhaven_test first): where the player
## stands, it plays a player who isn't doing as they're told. It stands still
## a while (and fails if nothing on screen says what to do), walks straight at
## the nearest people and the nearest solid small things, one after another,
## by the keys as a player pushes into them, then off in four directions as
## far as they'll go, put back where the round began after each. It fails on
## walking into someone (middles nearer than PERSON), through anything solid
## (a box or round on the set, by its real shape, or a wall), or on the
## player's body being able to stop at nothing. If the story starts something
## (a film, a talk) the round ends there and the story is left to it.
##
##   var m = preload("res://tests/mischief.gd").new()
##   add_child(m)
##   m.setup(world, func(what): <record a problem>)
##   await m.round("by the fountain")

const IDLE := 6.0       # stood doing nothing (s)
const NEAR := 12.0      # how far round them it looks for people and things (m)
const PEOPLE := 6       # at most, nearest first
const THINGS := 8
const WALK := 5.0       # the longest it walks at one (s)
const AWAY := 30.0      # how far off the four directions are (m)
const PERSON := 0.42    # middles nearer than this: walked into them (m)

var world: World
var expect: Callable    # (ok: bool, what: String)
var rounds := 0
var tries := 0
var problems := 0
var _steer := Vector3.ZERO
var _steering := false
var _target := ""
var _solids: Array = []   # [Transform3D, half size (x, z), or (r, -1) for a round, what]
var _walls: Array = []
var _solids_at := -99.0
var _through := {}


func setup(w: World, expect_cb: Callable) -> void:
	world = w
	expect = expect_cb


func _fail(ok: bool, what: String) -> void:
	if not ok:
		problems += 1
	expect.call(ok, what)


## The story has the player (a film, a line, a talk, a chase): mischief waits.
func _story_has_them() -> bool:
	if world == null or world.player == null:
		return true
	if world.busy or world.cine:
		return true
	var hud := world.hud
	if hud != null and (hud.dialogue.visible or hud.dialogue._waiting):
		return true
	if world.has_meta("cine_overlay") and (world.get_meta("cine_overlay") as CineOverlay)._waiting:
		return true
	return world.has_node("Chase")


func _objective() -> String:
	return String(Game.flag("objective_key", "")) + String(Game.flag("objective", ""))


## One round where the player stands now (`where`: for the lines it prints).
## `away` false leaves out the walks off four ways (where one would set the
## story's next part going, which the play-through still has to reach).
## `keep` (a position -> bool), if given, leaves out targets where it's false.
func round(where: String, away := true, keep := Callable()) -> void:
	if _story_has_them():
		return
	rounds += 1
	var obj := _objective()
	var hud := world.hud
	await _secs(IDLE)
	if _story_has_them():
		print("MISCHIEF %s: the story moved on while stood still, round over" % where)
		return
	var told := _objective() != "" or (hud._hint != null and hud._hint.visible) or hud.way.target != Vector3.INF
	for n in world.npcs:
		var mk = n.doll.get("_marker") if n.doll != null else null
		if mk is Node3D and (mk as Node3D).visible:
			told = true
	print("MISCHIEF %s: stood %.0f s, the objective \"%s\"" % [where, IDLE, _objective()])
	_fail(told, "stood still at %s: nothing on screen said what to do" % where)
	var shape_off := true
	for c in world.player.get_children():
		if c is CollisionShape3D and not (c as CollisionShape3D).disabled:
			shape_off = false
	_fail(not shape_off and world.player.collision_mask & 1 != 0, "at %s the player's body stops at nothing (its shape %s, mask %d)" % [where, "off" if shape_off else "on", world.player.collision_mask])
	_read_solids(true)
	var p0: Vector3 = world.player.global_position
	var flat := func(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
	var people: Array = []
	var who := {}
	for n in world.npcs:
		who[String(n.def.id)] = n.body
	var ex: Dictionary = world.get_meta("extras", {}) if world.has_meta("extras") else {}
	for id in ex:
		if ex[id].body is Node3D:
			who[String(id)] = ex[id].body
	for id in who:
		var b = who[id]
		if b is Node3D and is_instance_valid(b) and (b as Node3D).is_visible_in_tree():
			var bp := (b as Node3D).global_position
			if absf(bp.y - p0.y) < 2.0 and flat.call(bp, p0) < NEAR:
				people.append([flat.call(bp, p0), String(id), b])
	people.sort_custom(func(a, b): return a[0] < b[0])
	var things: Array = []
	for sd in _solids:
		var c: Vector3 = (sd[0] as Transform3D).origin
		if absf(c.y - p0.y) < 2.5 and flat.call(c, p0) < NEAR:
			things.append([flat.call(c, p0), sd])
	things.sort_custom(func(a, b): return a[0] < b[0])
	if keep.is_valid():
		people = people.filter(func(e): return keep.call((e[2] as Node3D).global_position))
		things = things.filter(func(e): return keep.call((e[1][0] as Transform3D).origin))
	var targets: Array = []
	for i in mini(PEOPLE, people.size()):
		targets.append(["person", people[i][1], people[i][2]])
	for i in mini(THINGS, things.size()):
		targets.append(["thing", String(things[i][1][3]), things[i][1]])
	var dirs := [Vector3.FORWARD, Vector3.RIGHT, Vector3.BACK, Vector3.LEFT]
	for i in (4 if away else 0):
		targets.append(["away", "off %s" % ["north", "east", "south", "west"][i], dirs[i]])
	for t in targets:
		if _story_has_them() or _objective() != obj:
			print("MISCHIEF %s: the story moved on (\"%s\"), round over" % [where, _objective()])
			break
		await _walk_at(t, where)
		if _story_has_them():
			print("MISCHIEF %s: walking %s started the story (\"%s\"), round over" % [where, String(t[1]), _objective()])
			break
		# (back where the round began, as a player walks back)
		world.player.set_meta("qa_moved", true)   # (the test, not the game: tests/qa_monitor.gd)
		world.player.global_position = p0
		world._focus = world._cam_focus_target()
		world._move_target = null
		await _frames(2)
	_steer = Vector3.ZERO
	await _frames(3)


## Walks straight at a target by the keys until it's stopped, gets there, the
## story takes over, or WALK s go by; then says how near it got.
func _walk_at(t: Array, where: String) -> void:
	tries += 1
	var kind := String(t[0])
	_target = "%s, %s" % [String(t[1]), where]
	var start: Vector3 = world.player.global_position
	var aim: Vector3
	if kind == "person":
		aim = (t[2] as Node3D).global_position
	elif kind == "thing":
		aim = (t[2][0] as Transform3D).origin
	else:
		aim = start + (t[2] as Vector3) * AWAY
	var el := 0.0
	var still := 0.0
	var last := start
	var nearest := INF
	while el < WALK:
		await get_tree().process_frame
		var dt := get_process_delta_time()
		el += dt
		if _story_has_them():
			break
		var p: Vector3 = world.player.global_position
		if kind == "person" and is_instance_valid(t[2]):
			aim = (t[2] as Node3D).global_position
		var to := aim - p
		to.y = 0.0
		if kind == "person" and el > 0.3 and Vector2(p.x - start.x, p.z - start.z).length() > 0.2:
			nearest = minf(nearest, Vector2(to.x, to.z).length())
		elif kind == "thing":
			var l: Vector3 = (t[2][0] as Transform3D).affine_inverse() * p
			var hs: Vector2 = t[2][1]
			var edge := Vector2(l.x, l.z).length() - hs.x if hs.y < 0.0 else maxf(absf(l.x) - hs.x, absf(l.z) - hs.y)
			nearest = minf(nearest, edge)
		if to.length() < 0.15:
			break
		_steer = to.normalized()
		if Vector2(p.x - last.x, p.z - last.z).length() < 0.003:
			still += dt
			if still > 0.7:
				break
		else:
			still = 0.0
		last = p
	_steer = Vector3.ZERO
	await _frames(2)
	var end: Vector3 = world.player.global_position
	match kind:
		"person":
			print("MISCHIEF %s: walked at %s: middles %.2f m apart at the nearest" % [where, t[1], nearest])
			_fail(nearest >= PERSON, "walked into %s at %s (their middles %.2f m apart)" % [t[1], where, nearest])
		"thing":
			print("MISCHIEF %s: walked at %s: %.2f m from its edge at the nearest" % [where, t[1], nearest])
		_:
			print("MISCHIEF %s: walked %s: %.1f m, stopped at (%.1f, %.1f)" % [where, t[1], Vector2(end.x - start.x, end.z - start.z).length(), end.x, end.z])


func _process(_delta: float) -> void:
	if world == null or not is_instance_valid(world) or world.player == null:
		return
	_press_steer()
	if _steer == Vector3.ZERO:
		return
	# walking at something: never inside a solid thing or a wall
	_read_solids(false)
	var pp: Vector3 = world.player.global_position
	for s in _solids + _walls:
		var l := (s[0] as Transform3D).affine_inverse() * pp
		var hs: Vector2 = s[1]
		var inside := Vector2(l.x, l.z).length() < hs.x - 0.12 if hs.y < 0.0 else (absf(l.x) < hs.x - 0.12 and absf(l.z) < hs.y - 0.12)
		if inside:
			var key := String(s[3])
			if not _through.has(key):
				_through[key] = true
				_fail(false, "the player walked into %s, walking at %s" % [s[3], _target])


## The keys held the way it's walking (_steer, in the world), as a player
## holds them: the camera's own forward and right. Let go when it stops.
func _press_steer() -> void:
	var acts := ["move_up", "move_down", "move_left", "move_right"]
	if _steer == Vector3.ZERO:
		if _steering:
			_steering = false
			for a in acts:
				Input.action_release(a)
		return
	_steering = true
	var fwd := -world.cam.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var rt := world.cam.global_transform.basis.x
	rt.y = 0.0
	rt = rt.normalized()
	var x := _steer.dot(rt)
	var y := _steer.dot(fwd)
	var put := func(a: String, v: float) -> void:
		if v > 0.05:
			Input.action_press(a, clampf(v, 0.0, 1.0))
		else:
			Input.action_release(a)
	put.call("move_right", x)
	put.call("move_left", -x)
	put.call("move_up", y)
	put.call("move_down", -y)


## The solid things on the set by their real shape: small ones to walk at,
## long ones (walls, fences) only checked (as p1_v7_test._read_solids).
func _read_solids(now_please: bool) -> void:
	var now := Time.get_ticks_msec() * 0.001
	if not now_please and now - _solids_at < 1.0:
		return
	_solids_at = now
	_solids.clear()
	_walls.clear()
	for n in world.find_children("*", "StaticBody3D", true, false):
		var sb := n as StaticBody3D
		if sb.has_meta("npc") or sb.has_meta("beast") or sb.has_meta("extra_body") or not sb.is_visible_in_tree():
			continue
		if sb.collision_layer & world.player.collision_mask == 0:
			continue   # (not a thing the player is stopped by)
		for c in sb.get_children():
			var cs := c as CollisionShape3D
			if cs == null or cs.shape == null or cs.disabled:
				continue
			var gt := cs.global_transform
			var g := Cine.ground(world, gt.origin)
			if cs.shape is BoxShape3D:
				var sz: Vector3 = (cs.shape as BoxShape3D).size * gt.basis.get_scale()
				if gt.origin.y - sz.y * 0.5 > g + 1.2 or gt.origin.y + sz.y * 0.5 < g + 0.25:
					continue   # (overhead or underfoot)
				var entry := [gt.orthonormalized(), Vector2(sz.x, sz.z) * 0.5, 0, "a solid %.1f x %.1f m at (%.1f, %.1f)" % [sz.x, sz.z, gt.origin.x, gt.origin.z]]
				if maxf(sz.x, sz.z) > 2.5:
					entry[3] = "a wall %.1f x %.1f m at (%.1f, %.1f)" % [sz.x, sz.z, gt.origin.x, gt.origin.z]
					_walls.append(entry)
				else:
					_solids.append(entry)
			elif cs.shape is CylinderShape3D:
				var r := (cs.shape as CylinderShape3D).radius * maxf(gt.basis.get_scale().x, gt.basis.get_scale().z)
				if r > 2.2:
					continue
				_solids.append([gt.orthonormalized(), Vector2(r, -1.0), 0, "a solid round %.1f m across at (%.1f, %.1f)" % [r * 2.0, gt.origin.x, gt.origin.z]])


func _secs(t: float) -> void:
	await get_tree().create_timer(t).timeout


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame

extends Node3D
## (29 December, Gary: "what do those lanterns go up to they now just sit in the
## air random with no other ones". The bot had passed them.) Everything that
## hangs has something it hangs from. The place is built, and every small solid
## thing in it is followed from what it touches to what that touches, till it
## comes to the ground, a building or something big enough to stand by itself; a
## rope holds up what's on its lower end and nothing that's on its upper one.
##   godot --headless --path . res://tests/hangs_test.tscn -- [plant]
## Ends "HANGS: ok" or what's hanging from nothing.
const NEAR := 0.035        # as good as touching (m)
const BIG := 1.6           # a thing this long stands by itself, or is somebody else's business

var plant := false


func _ready() -> void:
	plant = "plant" in OS.get_cmdline_user_args()
	Game.new_game("Sprout", "emberstorm")
	for f in ["arrived_ashford", "p1_hung"]:
		Game.set_flag(f)
	var v := AshfordVillage.new()
	add_child(v)
	await get_tree().process_frame
	if not v.has_meta("p1_hoist"):
		AshfordP1._dress_hoist(v, v)
	await get_tree().process_frame
	if plant:
		var p := MeshInstance3D.new()
		p.name = "PlantedPulley"
		p.mesh = BoxMesh.new()
		(p.mesh as BoxMesh).size = Vector3(0.14, 0.14, 0.05)
		(v.get_meta("p1_hoist") as Node3D).add_child(p)
		p.position = Vector3(2.4, 5.4, 0.0)
	var bad := _hoist(v) + _strings(v)
	if plant:
		var got := bad.filter(func(x: String) -> bool: return x.contains("PlantedPulley")).size()
		print("PLANTED: found %d of 1" % got)
		bad = bad.filter(func(x: String) -> bool: return not x.contains("PlantedPulley"))
		if got != 1:
			bad.append("PLANTED and missed: a pulley in the air")
	print("HANGS: ", "ok" if bad.is_empty() else "%d hang from nothing" % bad.size())
	for b in bad:
		print("  FAULT ", b)
	get_tree().quit()


## The Great Lantern's hoist: its irons, its yokes and every lantern on it.
func _hoist(v: AshfordVillage) -> Array:
	var root: Node3D = v.get_meta("p1_hoist")
	var solid: Array = []      # [name, corners' box (its own way round), transform]
	var ropes: Array = []      # [top, foot]
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		if mi.mesh is CylinderMesh and (mi.mesh as CylinderMesh).height == 1.0 and (mi.mesh as CylinderMesh).top_radius < 0.02:
			var a := mi.global_transform * Vector3(0, 0.5, 0)
			var b := mi.global_transform * Vector3(0, -0.5, 0)
			ropes.append([a, b] if a.y >= b.y else [b, a])
			continue
		solid.append([String(mi.name) + " (" + String(mi.get_parent().name) + ")", mi.get_aabb(), mi.global_transform])
	for mm: MultiMeshInstance3D in root.find_children("*", "MultiMeshInstance3D", true, false):
		solid.append([String(mm.name) + " (" + String(mm.get_parent().name) + ")", AABB(Vector3(-0.13, -0.36, -0.13), Vector3(0.26, 0.33, 0.26)), (mm.get_parent() as Node3D).global_transform])
	# held to start with: whatever touches the pole and its beam (Gary's model), or stands on the ground
	var held := {}
	var foot := root.global_position
	for i in solid.size():
		var c: Vector3 = (solid[i][2] as Transform3D) * (solid[i][1] as AABB).get_center() - foot
		var half: float = (solid[i][1] as AABB).size.length() * 0.5
		var beam := AABB(Vector3(-AshfordP1.BEAM_END, 6.3388, -0.13), Vector3(AshfordP1.BEAM_END * 2.0, 0.25, 0.26))
		if c.y - half < 0.15 or _touch(solid[i], ["pole", AABB(Vector3(-0.27, 0, -0.27), Vector3(0.54, 6.7, 0.54)), Transform3D(Basis(), foot)]) \
				or _touch(solid[i], ["beam", beam, Transform3D(Basis(), foot)]):
			held[i] = true
	var rope_held := {}
	var more := true
	while more:
		more = false
		for i in solid.size():
			if held.has(i):
				continue
			for j in held.keys():
				if _touch(solid[i], solid[j]):
					held[i] = true
					break
			if not held.has(i):
				for r in rope_held.keys():
					if _at(solid[i], ropes[r][1]):
						held[i] = true
						break
			if held.has(i):
				more = true
		for r in ropes.size():
			if rope_held.has(r):
				continue
			for j in held.keys():
				if _at(solid[j], ropes[r][0]):
					rope_held[r] = true
					break
			for q in rope_held.keys():   # (tied to the end of another)
				if (ropes[q][1] as Vector3).distance_to(ropes[r][0]) < 0.05:
					rope_held[r] = true
					break
			if rope_held.has(r):
				more = true
	var out: Array = []
	for i in solid.size():
		if not held.has(i):
			var at := (solid[i][2] as Transform3D) * (solid[i][1] as AABB).get_center() - foot
			out.append("%s, %.1f m up by the Great Lantern (%.2f, %.2f)" % [solid[i][0], at.y, at.x, at.z])
	for r in ropes.size():
		if not rope_held.has(r):
			out.append("a rope, its top at %s" % str(((ropes[r][0] as Vector3) - foot).snappedf(0.01)))
	return out


## The strings across the green: each flag, light and lantern on a string.
func _strings(v: AshfordVillage) -> Array:
	var out: Array = []
	var cords: Array = v.get_meta("strings", [])
	if cords.is_empty():
		return ["the flags and lanterns across the green have no string"]
	for k in v.get_meta("on_strings", []):
		var p: Vector3 = k[1]
		var near := INF
		for c: Array in cords:
			near = minf(near, p.distance_to(Geometry3D.get_closest_point_to_segment(p, c[0], c[1])))
			if near < 0.06:
				break
		if near >= 0.06:
			out.append("a %s, %.2f m off its string" % [k[0], near])
			if out.size() > 6:
				break
	return out


## Do two boxes, each its own way round, touch (to NEAR)? The corners, the edges'
## middles and the faces' middles of each looked for in the other.
func _touch(a: Array, b: Array) -> bool:
	return _in(a, b) or _in(b, a)


func _in(a: Array, b: Array) -> bool:
	var inv := (b[2] as Transform3D).affine_inverse() * (a[2] as Transform3D)
	var box: AABB = a[1]
	var into := (b[1] as AABB).grow(NEAR)
	for x in [0.0, 0.25, 0.5, 0.75, 1.0]:
		for y in [0.0, 0.25, 0.5, 0.75, 1.0]:
			for z in [0.0, 0.5, 1.0]:
				if into.has_point(inv * (box.position + box.size * Vector3(x, y, z))):
					return true
	return false


func _at(a: Array, p: Vector3) -> bool:
	return (a[1] as AABB).grow(0.05).has_point((a[2] as Transform3D).affine_inverse() * p)

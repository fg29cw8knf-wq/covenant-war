extends RefCounted
## Is one person's hand inside another person? By the skin itself, every
## triangle of it as it's drawn (27 December, Gary, of Corin giving the button:
## "the hands go through each other - didnt we create a bot that is suppose to
## check and fix all things like this"). There was one: the body check
## (tests/body_check.gd) has had a "person" test since 12 November. It tries
## half a dozen points down the middle of a hand against a tube round each of
## the other's bones, and leaves out anything thinner than 2 cm, so fingers
## through fingers and a palm through a palm were never there to be found.
##
## This one takes the skin of a hand (its fingers, its wrist) as it's drawn
## and the skin of whoever it's near (or their own body, for a hand on a thigh
## or a chest), and for every point of the one asks whether it's inside the
## other (rays out of it, five ways, counting which side of the skin they meet
## first), and how far it would have to go to be out again. A bone is only where
## it's drawn inside its own skeleton's `skeleton_updated`, and there are two
## people here, so each is watch()ed first: their bones are written down as
## they're drawn, and read() goes by those.
##
##   TOUCH.watch(corin); TOUCH.watch(hero)
##   ... a frame later, and every frame after
##   var hit := TOUCH.read(corin, "left", hero, ["right"])   # his left hand in the hero's right hand and arm
##   {"deep": 0.012, "n": 31, "at": Vector3, "part": "LeftHandIndex2", "in": "RightHandMiddle1", "gap": 0.0}
##
## `gap`, when nothing's inside: how near the two skins come (m). `on`: how many
## of its points lie on the other's skin (within ON of it): held, or only near.
const ON := 0.006

const DIRS: Array[Vector3] = [Vector3(0.93, 0.31, 0.19), Vector3(-0.89, 0.24, 0.39), Vector3(0.21, 0.95, -0.23), Vector3(0.17, -0.94, 0.29), Vector3(0.28, 0.13, 0.95), Vector3(-0.19, -0.27, -0.94),
	Vector3(0.6, 0.6, 0.53), Vector3(-0.6, 0.55, -0.58), Vector3(0.55, -0.6, -0.58), Vector3(-0.58, -0.6, 0.55), Vector3(-0.62, 0.58, 0.53), Vector3(0.58, 0.55, -0.6), Vector3(0.6, -0.58, 0.55), Vector3(-0.55, -0.58, -0.6)]
const VOTE := 5          # the first of them say whether it's inside (most of them)

static var _made := {}   # a model's skin, once: by its name
static var _pose := {}   # whoever's watched: each bone's place as last drawn (world)


static func watch(f: Figure3D) -> void:
	if f == null or f._skel == null or f.has_meta("touch_watched"):
		return
	f.set_meta("touch_watched", true)
	var id := f.get_instance_id()
	var sk := f._skel
	sk.skeleton_updated.connect(func() -> void:
		var all: Array[Transform3D] = []
		var xf := sk.global_transform
		all.resize(sk.get_bone_count())
		for b in all.size():
			all[b] = xf * sk.get_bone_global_pose(b)
		_pose[id] = all)


## [verts, bones (4 a vertex), weights, binds {bone: transform}, tris by part {part: [vertex numbers]}, verts by part, which bone each vertex is most on]
static func _build(f: Figure3D) -> Dictionary:
	var key := f._model_name
	if _made.has(key):
		return _made[key]
	var sk := f._skel
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	var dom := PackedInt32Array()
	var binds := {}
	var tris := {}
	for mi: MeshInstance3D in f.model.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or mi.skeleton == NodePath() or not mi.is_visible_in_tree():
			continue
		var skin: Skin = mi.skin if mi.skin != null else sk.create_skin_from_rest_transforms()
		var bb: Array = []
		for i in skin.get_bind_count():
			var b := skin.get_bind_bone(i)
			bb.append(b if b >= 0 else sk.find_bone(skin.get_bind_name(i)))
		for s in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			if vs.is_empty() or arr[Mesh.ARRAY_BONES] == null or arr[Mesh.ARRAY_WEIGHTS] == null or arr[Mesh.ARRAY_NORMAL] == null:
				continue
			var ns: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
			var bs: PackedInt32Array = arr[Mesh.ARRAY_BONES]
			var ws: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
			var per := int(bs.size() / vs.size())
			var base := verts.size()
			for vi in vs.size():
				verts.append(vs[vi])
				norms.append(ns[vi])
				var best := -1
				var bw := 0.0
				for k in 4:
					var b := -1
					var wv := 0.0
					if k < per:
						wv = ws[vi * per + k]
						b = int(bb[bs[vi * per + k]]) if wv > 0.0 else -1
						if b >= 0 and not binds.has(b):
							binds[b] = skin.get_bind_pose(bs[vi * per + k])
					bones.append(b)
					weights.append(wv if b >= 0 else 0.0)
					if b >= 0 and wv > bw:
						bw = wv
						best = b
				dom.append(best)
			var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(vs.size()))
			for t in range(0, ix.size() - 2, 3):
				var a := base + ix[t]
				var b := base + ix[t + 1]
				var c := base + ix[t + 2]
				# (each wound so its face is outwards by its own normals)
				if (verts[b] - verts[a]).cross(verts[c] - verts[a]).dot(norms[a] + norms[b] + norms[c]) < 0.0:
					var x := b
					b = c
					c = x
				var pt := _part(sk.get_bone_name(dom[a]) if dom[a] >= 0 else "")
				if not tris.has(pt):
					tris[pt] = []
				(tris[pt] as Array).append_array([a, b, c])
	var by := {}
	for pt: String in tris:
		tris[pt] = PackedInt32Array(tris[pt])   # (packed only once it's whole: a packed list taken out of a dictionary is a copy)
		var seen := {}
		var out := PackedInt32Array()
		for v in (tris[pt] as PackedInt32Array):
			if not seen.has(v):
				seen[v] = true
				out.append(v)
		by[pt] = out
	_made[key] = {"verts": verts, "bones": bones, "weights": weights, "dom": dom, "binds": binds, "tris": tris, "by": by}
	return _made[key]


## Which part of them a bone is: "left" and "right" (the hand and its
## fingers), "left fore", "right fore" (the forearm), "left arm", "right arm"
## (the upper arm; asked for, it brings its forearm), "legs", "head", "body".
static func _part(bone: String) -> String:
	for sd in ["Left", "Right"]:
		if bone.begins_with(sd + "Hand"):
			return sd.to_lower()
		if bone == sd + "ForeArm":
			return sd.to_lower() + " fore"
		if bone == sd + "Arm":
			return sd.to_lower() + " arm"
		if bone.begins_with(sd) and not bone.ends_with("Shoulder"):
			return "legs"
	return "head" if bone.begins_with("Head") or bone == "Neck" else "body"


## The points of some parts of them, as drawn (world), by their number.
static func _drawn(f: Figure3D, m: Dictionary, parts: Array, near: Vector3, reach: float) -> Dictionary:
	var at: Array = _pose.get(f.get_instance_id(), [])
	var bt := {}
	var out := {}
	if at.is_empty():
		return out
	var verts: PackedVector3Array = m.verts
	var bones: PackedInt32Array = m.bones
	var weights: PackedFloat32Array = m.weights
	var dom: PackedInt32Array = m.dom
	var far := {}     # (a bone too far off for any of its skin to matter)
	for pt: String in parts:
		if not (m.by as Dictionary).has(pt):
			continue
		for i in (m.by[pt] as PackedInt32Array):
			var d := dom[i]
			if not far.has(d):
				far[d] = d >= 0 and (at[d] as Transform3D).origin.distance_to(near) > reach + 0.45
			if far[d]:
				continue
			var p := Vector3.ZERO
			var tot := 0.0
			for k in 4:
				var b := bones[i * 4 + k]
				var wv := weights[i * 4 + k]
				if b < 0 or wv <= 0.0:
					continue
				if not bt.has(b):
					bt[b] = (at[b] as Transform3D) * (m.binds[b] as Transform3D)
				p += (bt[b] as Transform3D) * verts[i] * wv
				tot += wv
			if tot > 0.0:
				p /= tot
				if p.distance_to(near) < reach:
					out[i] = p
	return out


## The middle of a hand as last drawn (Vector3.INF if they aren't watched yet).
static func hand(f: Figure3D, side: String) -> Vector3:
	var at: Array = _pose.get(f.get_instance_id(), [])
	var hb := f._skel.find_bone(side.capitalize() + "Hand")
	if at.is_empty() or hb < 0:
		return Vector3.INF
	var mb := f._skel.find_bone(side.capitalize() + "HandMiddle1")
	return ((at[hb] as Transform3D).origin + (at[mb if mb >= 0 else hb] as Transform3D).origin) * 0.5


## Where one of someone's bones was drawn (Vector3.INF if they aren't watched yet).
static func bone(f: Figure3D, nm: String) -> Vector3:
	var at: Array = _pose.get(f.get_instance_id(), [])
	var b := f._skel.find_bone(nm)
	return (at[b] as Transform3D).origin if not at.is_empty() and b >= 0 else Vector3.INF


## How near a point is to the nearest of someone's bones (m).
static func near(o: Figure3D, p: Vector3) -> float:
	var at: Array = _pose.get(o.get_instance_id(), [])
	var best := INF
	for b in at.size():
		var par := o._skel.get_bone_parent(b)
		var a: Vector3 = (at[b] as Transform3D).origin
		best = minf(best, Geometry3D.get_closest_point_to_segment(p, a, (at[par] as Transform3D).origin if par >= 0 else a).distance_to(p))
	return best


## `side`: "left" or "right", that hand; "left fore" or "right fore", that forearm.
static func read(f: Figure3D, side: String, o: Figure3D, parts: Array, every := 1) -> Dictionary:
	parts = parts.duplicate()
	for sd in ["left", "right"]:
		if sd + " arm" in parts and not sd + " fore" in parts:
			parts.append(sd + " fore")
	var none := {"deep": 0.0, "n": 0, "at": Vector3.ZERO, "part": "", "in": "", "gap": INF, "on": 0}
	if f == null or o == null or f._skel == null or o._skel == null:
		return none
	var at: Array = _pose.get(f.get_instance_id(), [])
	if at.is_empty():
		return none
	var fore := side.ends_with(" fore")
	var pre := side.get_slice(" ", 0).capitalize()
	var hb := f._skel.find_bone(pre + ("ForeArm" if fore else "Hand"))
	var mb := f._skel.find_bone(pre + ("Hand" if fore else "HandMiddle1"))
	if hb < 0:
		return none
	var mid: Vector3 = ((at[hb] as Transform3D).origin + (at[mb if mb >= 0 else hb] as Transform3D).origin) * 0.5
	var fm := _build(f)
	var om := _build(o)
	var mine := _drawn(f, fm, [side], mid, 0.24)
	if mine.is_empty():
		return none
	var box := AABB(mine.values()[0], Vector3.ZERO)
	for p: Vector3 in mine.values():
		box = box.expand(p)
	box = box.grow(0.03)
	var theirs := _drawn(o, om, parts, mid, 0.42)
	var faces := PackedVector3Array()
	var on := PackedInt32Array()
	for pt: String in parts:
		if not (om.tris as Dictionary).has(pt):
			continue
		var tr: PackedInt32Array = om.tris[pt]
		for t in range(0, tr.size(), 3):
			if not (theirs.has(tr[t]) and theirs.has(tr[t + 1]) and theirs.has(tr[t + 2])):
				continue
			faces.append(theirs[tr[t]])
			faces.append(theirs[tr[t + 1]])
			faces.append(theirs[tr[t + 2]])
			on.append(tr[t])
	if on.is_empty():
		return none
	var near := false
	for p: Vector3 in faces:
		if box.has_point(p):
			near = true
			break
	if not near:
		return none
	var tm := TriangleMesh.new()
	if not tm.create_from_faces(faces):
		return none
	var out := none.duplicate()
	var k := 0
	for i: int in mine:
		k += 1
		if every > 1 and k % every != 0:
			continue
		var p: Vector3 = mine[i]
		var inside := 0
		var within := 0
		var by := INF
		var deep := INF
		var on_t := -1
		for d in DIRS.size():
			if d == VOTE and inside * 2 < VOTE:
				break
			var hit := tm.intersect_ray(p, DIRS[d].normalized())
			if hit.is_empty():
				continue
			var ti: int = hit["face_index"]
			var n := (faces[ti * 3 + 1] - faces[ti * 3]).cross(faces[ti * 3 + 2] - faces[ti * 3])
			var far := p.distance_to(hit["position"])
			if n.dot(DIRS[d]) > 0.0:
				inside += 1 if d < VOTE else 0
				within += 1
				if far < deep:
					deep = far
					on_t = ti
			elif d < VOTE:
				by = minf(by, far)
		# (and nearly every way: only the skin near the hand is here, so it has
		# an edge, and a ray or two can get out past it)
		if inside * 2 < VOTE or on_t < 0 or within < DIRS.size() - 3:
			out["gap"] = minf(out["gap"], by)
			out["on"] += 1 if by < ON else 0
			continue
		out["n"] += 1
		if deep > float(out["deep"]):
			out["deep"] = deep
			out["at"] = p
			out["part"] = f._skel.get_bone_name((fm.dom as PackedInt32Array)[i])
			out["in"] = o._skel.get_bone_name((om.dom as PackedInt32Array)[on[on_t]])
	if int(out["n"]) > 0:
		out["gap"] = 0.0
	return out

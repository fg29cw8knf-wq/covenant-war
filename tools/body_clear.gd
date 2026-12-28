extends SceneTree
## Writes scripts/world/body_clear.gd: for each model whose arms are drawn in
## (Figure3D.ARM_EASE), where its body and clothes are (not its arms or
## hands), as a hand coming in from its side would meet them: for each
## height and each distance out to that side, how far forward and back they
## reach. Its body (the hips and spine and what hangs from them: belts,
## pouches, a coat's skirt) about its hips, and each thigh (and what moves
## with it: an apron's side, a whip) about that thigh's top, so the legs'
## spread in the bind pose doesn't count and the map moves with the leg.
## Figure3D keeps a hand outside it (2 December, late night, Gary's "1 yes 2
## yes 3 yes": hands brushing into Tam's apron, the merchant's pouch, Ned's
## hip, Krell's whip, Bram's coat).
##
## Needs a real renderer to read the meshes back (Forward+ on lavapipe):
##   VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a godot \
##     --rendering-driver vulkan --rendering-method forward_plus \
##     --path . -s res://tools/body_clear.gd [models...]

const OUT := "res://scripts/world/body_clear.gd"
const Y0 := -0.7     # (heights from 0.7 m below the frame's bone)
const Y_STEP := 0.03
const Y_N := 30      # (to 0.2 m above)
const X0 := -0.1     # (out to that side, from 0.1 m across the middle)
const X_STEP := 0.02
const X_N := 25      # (to 0.4 m out)
const SAMPLE := 0.012   # (the surface looked at this close, m)
const ARM_BONES := ["Arm", "ForeArm", "Hand"]


func _is_arm(name: String) -> bool:
	for side in ["Left", "Right"]:
		if name.begins_with(side):
			var rest := name.substr(side.length())
			for a: String in ARM_BONES:
				if rest.begins_with(a):
					return true
	return false


## 0 body, 1 left thigh, 2 right thigh, 3 below a knee, 4 an arm
func _group(name: String) -> int:
	if _is_arm(name):
		return 4
	for side in ["Left", "Right"]:
		if name.begins_with(side):
			var rest := name.substr(side.length())
			if rest.begins_with("UpLeg"):
				return 1 if side == "Left" else 2
			if rest.begins_with("Leg") or rest.begins_with("Foot") or rest.begins_with("Toe"):
				return 3
	return 0


func _blank() -> PackedByteArray:
	var t := PackedByteArray()
	t.resize(Y_N * X_N * 2)
	for i in Y_N * X_N:
		t[i * 2] = 255
		t[i * 2 + 1] = 0
	return t


## (z in cm, 100 on: 1 to 254) Packed arrays are copied when passed, so the
## table comes back.
func _put(t: PackedByteArray, lat: float, y: float, z: float) -> PackedByteArray:
	var yi := floori((y - Y0) / Y_STEP)
	var xi := floori((lat - X0) / X_STEP)
	if yi < 0 or yi >= Y_N or xi < 0 or xi >= X_N:
		return t
	var k := (yi * X_N + xi) * 2
	var zc := clampi(roundi(z * 100.0) + 100, 1, 254)
	t[k] = mini(t[k], zc)
	t[k + 1] = maxi(t[k + 1], zc)
	return t


func _initialize() -> void:
	var models: Array = Array(OS.get_cmdline_user_args())
	if models.is_empty():
		# (28 December: and the three looks who play Dask, Wren and Ironvault's hunters.
		# Their arms aren't drawn in as they walk, but their hands went through
		# them as they talked: Wren's into the pouch on her belt)
		models = Figure3D.ARM_EASE.keys() + ["player_b", "player_c", "player_d"]
	var signs := {}
	var tables := {}
	for m: String in models:
		var path := "res://assets/models/characters/%s.glb" % m
		if not ResourceLoader.exists(path):
			print("body_clear: no ", path)
			continue
		var scene := (load(path) as PackedScene).instantiate()
		root.add_child(scene)
		var skel := scene.find_child("Skeleton3D", true, false) as Skeleton3D
		if skel == null:
			scene.free()
			continue
		var hips_o := skel.get_bone_global_rest(skel.find_bone("Hips")).origin
		var ls := 1.0 if skel.get_bone_global_rest(skel.find_bone("LeftArm")).origin.x - hips_o.x > 0.0 else -1.0
		var origins := [hips_o, skel.get_bone_global_rest(skel.find_bone("LeftUpLeg")).origin,
			skel.get_bone_global_rest(skel.find_bone("RightUpLeg")).origin]
		var rest_g := []
		for b in skel.get_bone_count():
			rest_g.append(skel.get_bone_global_rest(b))
		# body's left, body's right, left thigh, right thigh
		var t0 := _blank()
		var t1 := _blank()
		var t2 := _blank()
		var t3 := _blank()
		var n_v := 0
		var n_kept := 0
		for mi: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
			var mesh := mi.mesh
			var skin := mi.skin
			if mesh == null or skin == null:
				continue
			var bind_bone := []
			var bind_pose := []
			var bind_group := []
			for i in skin.get_bind_count():
				var bb := skin.get_bind_bone(i)
				if bb < 0:
					bb = skel.find_bone(skin.get_bind_name(i))
				bind_bone.append(bb)
				bind_pose.append(skin.get_bind_pose(i))
				bind_group.append(_group(skel.get_bone_name(bb)) if bb >= 0 else 0)
			for s in mesh.get_surface_count():
				var arr := mesh.surface_get_arrays(s)
				var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var bo = arr[Mesh.ARRAY_BONES]
				var we = arr[Mesh.ARRAY_WEIGHTS]
				if bo == null or we == null or vs.is_empty():
					continue
				var per := (bo.size() / vs.size()) as int
				# where each vertex is, stood in the bind pose, and whose it is
				# (-1: an arm's, or below a knee)
				var at := PackedVector3Array()
				var whose := PackedInt32Array()
				at.resize(vs.size())
				whose.resize(vs.size())
				for vi in vs.size():
					n_v += 1
					whose[vi] = -1
					var p := Vector3.ZERO
					var gw := [0.0, 0.0, 0.0, 0.0, 0.0]
					var tw := 0.0
					for j in per:
						var w: float = we[vi * per + j]
						if w <= 0.0:
							continue
						var bi: int = bo[vi * per + j]
						var bb: int = bind_bone[bi]
						if bb < 0:
							continue
						p += ((rest_g[bb] as Transform3D) * ((bind_pose[bi] as Transform3D) * vs[vi])) * w
						tw += w
						gw[bind_group[bi]] += w
					if tw <= 0.0 or gw[4] / tw > 0.5:
						continue
					# its thigh's if the thighs bear more of it than the body,
					# none below a knee
					var g := 0
					if maxf(gw[1], gw[2]) > gw[0]:
						g = 1 if gw[1] > gw[2] else 2
						if gw[3] > gw[g]:
							continue
					elif gw[3] > gw[0]:
						continue
					at[vi] = p / tw
					whose[vi] = g
					n_kept += 1
				# (27 December: the surface, not its corners alone. A coat's flat
				# panels have hardly any: the map was full of holes, and Bram's
				# hand hung 7 cm inside his coat in one of them, found clear)
				var ix = arr[Mesh.ARRAY_INDEX]
				var idx: PackedInt32Array = ix if ix != null else PackedInt32Array(range(vs.size()))
				for t in range(0, idx.size() - 2, 3):
					var ga := whose[idx[t]]
					var gb := whose[idx[t + 1]]
					var gc := whose[idx[t + 2]]
					if ga < 0 or gb < 0 or gc < 0:
						continue
					var g := ga if ga == gb or ga == gc else gb
					var a := at[idx[t]]
					var b := at[idx[t + 1]]
					var c := at[idx[t + 2]]
					var n := maxi(1, ceili(maxf(a.distance_to(b), maxf(b.distance_to(c), c.distance_to(a))) / SAMPLE))
					if n > 60:
						continue
					for i in n + 1:
						for j in n + 1 - i:
							var p := a + (b - a) * (float(i) / n) + (c - a) * (float(j) / n) - (origins[g] as Vector3)
							var x := p.x * ls
							if g == 0:
								t0 = _put(t0, x, p.y, p.z)
								t1 = _put(t1, -x, p.y, p.z)
							elif g == 1:
								t2 = _put(t2, x, p.y, p.z)
							else:
								t3 = _put(t3, -x, p.y, p.z)
		signs[m] = ls
		tables[m] = [t0, t1, t2, t3]
		print("body_clear: %s: %d vertices, %d kept, left is %s x" % [m, n_v, n_kept, "+" if ls > 0.0 else "-"])
		scene.free()
	var out := "## Made by tools/body_clear.gd: don't edit by hand. (Figure3D preloads\n"
	out += "## it as BodyClear.) Where each model's body and clothes are, not its arms\n"
	out += "## or hands, in the skeleton's own axes: its body about its hips (for its\n"
	out += "## left, then for its right), its left thigh about that thigh's top, its\n"
	out += "## right likewise. For each height (from Y0, Y_STEP apart, Y_N) and each\n"
	out += "## distance out to that side (from X0, X_STEP apart, X_N), how far back and\n"
	out += "## how far forward they reach: two bytes, cm and 100 on (255 and 0:\n"
	out += "## nothing there), at (y * X_N + x) * 2. Base64.\n\n"
	out += "const Y0 := %s\nconst Y_STEP := %s\nconst Y_N := %d\n" % [Y0, Y_STEP, Y_N]
	out += "const X0 := %s\nconst X_STEP := %s\nconst X_N := %d\n" % [X0, X_STEP, X_N]
	out += "## (the sign of the skeleton's x on each model's left)\n"
	out += "const LEFT_SIGN := %s\n\n" % JSON.stringify(signs)
	out += "const MAPS := {\n"
	for m: String in tables:
		var tt: Array = tables[m]
		out += "\t\"%s\": [\n" % m
		for q: PackedByteArray in tt:
			out += "\t\t\"%s\",\n" % Marshalls.raw_to_base64(q)
		out += "\t],\n"
	out += "}\n"
	var f := FileAccess.open(OUT, FileAccess.WRITE)
	f.store_string(out)
	f.close()
	print("body_clear: wrote ", OUT)
	quit()

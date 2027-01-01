class_name CollarUp
extends RefCounted
## The hero's collar done up over the mark (26 December, Gary: "When player
## is looking in mirror and talking about collar he should actually do up his
## collar"). His model's shirt is open, its collar lying flat and his neck
## bare to the chest, and the mark sits on the right side of that neck; at the
## glass he said "Every morning since I could manage the buttons, Bram's had
## me do this" with his arms at his sides, and it stayed open.
##
## Done up, the shirt is closed from the chest to the throat, three buttons,
## and the collar stands round his neck to the jaw with a notch under the
## chin: a piece of linen cut from his own model (tools/make_collar.py, which
## writes CollarData), carried on his skeleton by the bones that move the
## skin under it, so it goes with him however he moves. Player A only, as his
## card case is: a look with no cloth cut for it does it up with his hands
## and nothing more.
##
##   CollarUp.do_up(fig, secs)    # drawn across as his hands bring it
##   CollarUp.put(fig, 1.0)       # as it is, done up (0: open, the cloth away)
##   CollarUp.worn()              # is the hero's done up, in this game?
##
## Worn from the moment he does it up (the save's "collar_up") until the mark
## next shows itself: SealMark.show_on opens it (the mark's own scenes were
## all made on a bare neck), and it isn't done up again after.

const SHADER := "res://assets/shaders/collar_up.gdshader"
## (1 January 2027: his own shirt's cloth for it, and his open collar and shirt
## fronts taken away as it closes: tools/collar_cloth.py)
const Cloth := preload("res://scripts/world/collar_cloth_data.gd")
## (false: the flat linen, laid inside his open shirt: the tests' before)
static var own_cloth := true
static var _flap_tex := {}
const INSIDE := "res://assets/shaders/collar_inside.gdshader"
static var _inside: Shader
const FLAG := "collar_up"
const NODE := "CollarUp"

## (false: none of it, the tests' before)
static var enabled := true
static var _shader: Shader
## (the tests) how many pieces have been made, and how many times done up
static var made := 0
static var done_up := 0


## Is the hero's collar done up, in this game?
static func worn() -> bool:
	return enabled and bool(Game.flag(FLAG))


## Has this figure's model cloth cut for it?
static func has_cloth(fig: Figure3D) -> bool:
	return enabled and fig != null and fig.model != null and CollarData.MODELS.has(fig._model_name)


## The cloth on a figure (made the first time it's asked for, away), or null
## if its model has none cut.
static func on(fig: Figure3D) -> MeshInstance3D:
	if not has_cloth(fig):
		return null
	var sk := fig.model.find_child("Skeleton3D", true, false) as Skeleton3D
	if sk == null:
		return null
	var src: MeshInstance3D = null
	for n in fig.model.find_children("*", "MeshInstance3D", true, false):
		var c := n as MeshInstance3D
		if c.skin != null and c.mesh != null and c.mesh.get_surface_count() > 0 and c.name != NODE and not c.has_meta("triangles"):
			src = c
			break
	if src == null:
		return null
	var got := src.get_parent().get_node_or_null(NODE) as MeshInstance3D
	if got != null:
		return got
	var d: Dictionary = CollarData.MODELS[fig._model_name]
	# the cloth's bones, by name, as the body's own skin numbers them
	var binds := {}
	for i in src.skin.get_bind_count():
		var nm := String(src.skin.get_bind_name(i))
		if nm == "":
			var b := src.skin.get_bind_bone(i)
			nm = sk.get_bone_name(b) if b >= 0 and b < sk.get_bone_count() else ""
		binds[nm] = i
	var map := PackedInt32Array()
	for nm: String in d.bones:
		if not binds.has(nm):
			return null
		map.append(int(binds[nm]))
	var p: Array = d.p
	var n: Array = d.n
	var j: Array = d.j
	var wts: Array = d.w
	var uv: Array = d.uv
	var look: Array = d.look
	var along: Array = d.along
	var t: Array = d.t
	var count := int(p.size() / 3)
	var pv := PackedVector3Array()
	var nv := PackedVector3Array()
	var uvv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var cv := PackedColorArray()
	var bv := PackedInt32Array()
	var wv := PackedFloat32Array()
	pv.resize(count)
	nv.resize(count)
	uvv.resize(count)
	uv2.resize(count)
	cv.resize(count)
	bv.resize(count * 4)
	wv.resize(count * 4)
	for i in count:
		pv[i] = Vector3(p[i * 3], p[i * 3 + 1], p[i * 3 + 2])
		nv[i] = Vector3(n[i * 3], n[i * 3 + 1], n[i * 3 + 2])
		uvv[i] = Vector2(uv[i * 2], uv[i * 2 + 1])
		uv2[i] = Vector2(along[i * 2], along[i * 2 + 1])
		cv[i] = Color(look[i * 3], look[i * 3 + 1], look[i * 3 + 2] * 0.5, 1.0)
		for k in 4:
			bv[i * 4 + k] = map[int(j[i * 4 + k])]
			wv[i * 4 + k] = float(wts[i * 4 + k])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pv
	arr[Mesh.ARRAY_NORMAL] = nv
	arr[Mesh.ARRAY_TEX_UV] = uvv
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_COLOR] = cv
	arr[Mesh.ARRAY_BONES] = bv
	arr[Mesh.ARRAY_WEIGHTS] = wv
	arr[Mesh.ARRAY_INDEX] = PackedInt32Array(t)
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var piece := MeshInstance3D.new()
	piece.name = NODE
	piece.mesh = am
	if _shader == null:
		_shader = load(SHADER)
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("amount", 0.0)
	# (the linen his shirt is: the colour the tool read off the shirt round it)
	var tint: Array = d.get("tint", [])
	if tint.size() == 3:
		var lin := Color(float(tint[0]), float(tint[1]), float(tint[2]))
		m.set_shader_parameter("linen", lin)
		m.set_shader_parameter("button", Color(lin.r * 0.9, lin.g * 0.88, lin.b * 0.82))
	var wp: Array = d.get("wipe", [])
	if wp.size() == 3:
		m.set_shader_parameter("wipe", Vector3(float(wp[0]), float(wp[1]), float(wp[2])))
	m.set_shader_parameter("lead", LEAD)
	_wear_his_shirt(fig, m)
	piece.material_override = m
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	piece.layers = src.layers
	piece.extra_cull_margin = src.extra_cull_margin
	piece.visible = false
	src.get_parent().add_child(piece)
	piece.transform = src.transform
	piece.skin = src.skin
	piece.skeleton = src.skeleton
	piece.set_meta("amount", 0.0)
	made += 1
	return piece


## How much of it is drawn across (0 open, the cloth away; 1 done up).
static func amount(fig: Figure3D) -> float:
	if not has_cloth(fig):
		return 0.0
	var sk := fig.model.find_child(NODE, true, false) as MeshInstance3D
	return float(sk.get_meta("amount", 0.0)) if sk != null else 0.0


## The cloth's material given his own shirt to be drawn from: his atlas, its
## shine and its normal map as his skin's material has them, and the two pieces
## of plain shirt in it (Cloth's swatches). Nothing if there's none to be had:
## it's drawn as linen, as it was.
static func _wear_his_shirt(fig: Figure3D, m: ShaderMaterial) -> void:
	if not own_cloth or not Cloth.MODELS.has(fig._model_name):
		return
	var c: Dictionary = Cloth.MODELS[fig._model_name]
	var sw: Array = c.get("swatch", [])
	var sm: Array = c.get("swatch_m", [])
	var means: Array = c.get("swatch_mean", [])
	if sw.size() < 2 or sm.size() < 2:
		return
	fig._own_skin()
	var skin: ShaderMaterial = null
	for pair: Array in fig._jaw_mats:
		if pair[1] is ShaderMaterial and (pair[1] as ShaderMaterial).get_shader_parameter("albedo_tex") != null:
			skin = pair[1] as ShaderMaterial
			break
	if skin == null:
		return
	m.set_shader_parameter("albedo_tex", skin.get_shader_parameter("albedo_tex"))
	m.set_shader_parameter("mr_tex", skin.get_shader_parameter("mr_tex"))
	var nt = skin.get_shader_parameter("normal_tex")
	m.set_shader_parameter("has_normal", nt != null)
	if nt != null:
		m.set_shader_parameter("normal_tex", nt)
	for k: String in ["roughness_k", "normal_strength", "sign_t", "sign_b"]:
		var v = skin.get_shader_parameter(k)
		if v != null:
			m.set_shader_parameter(k, v)
	m.set_shader_parameter("swatch_a", Vector4(sw[0][0], sw[0][1], sw[0][2], sw[0][3]))
	m.set_shader_parameter("swatch_b", Vector4(sw[1][0], sw[1][1], sw[1][2], sw[1][3]))
	m.set_shader_parameter("swatch_a_m", Vector2(sm[0][0], sm[0][1]))
	m.set_shader_parameter("swatch_b_m", Vector2(sm[1][0], sm[1][1]))
	if means.size() > 1:
		m.set_shader_parameter("swatch_b_mean", Vector3(means[1][0], means[1][1], means[1][2]))
	m.set_shader_parameter("has_cloth", true)


## The picture of his open collar and shirt fronts (Cloth's "flap"), made once.
static func flap_picture(model_name: String) -> ImageTexture:
	if _flap_tex.has(model_name):
		return _flap_tex[model_name]
	var tex: ImageTexture = null
	if Cloth.MODELS.has(model_name):
		var n: int = Cloth.FLAP_SIZE
		var raw := Marshalls.base64_to_raw(String((Cloth.MODELS[model_name] as Dictionary).get("flap", "")))
		var bytes := raw.decompress(n * n, FileAccess.COMPRESSION_DEFLATE) if raw.size() > 0 else PackedByteArray()
		if bytes.size() == n * n:
			tex = ImageTexture.create_from_image(Image.create_from_data(n, n, false, Image.FORMAT_R8, bytes))
	_flap_tex[model_name] = tex
	return tex


## His open collar's wings and shirt fronts, gone as far as the cloth's come
## (`k`, CollarUp's amount; 0: all there, as modelled).
static func _open_shirt(fig: Figure3D, k: float) -> void:
	if not own_cloth or not Cloth.MODELS.has(fig._model_name):
		return
	var tex := flap_picture(fig._model_name)
	if tex == null:
		return
	fig._own_skin()
	var when := k * (1.0 + LEAD) if k > 0.0005 else -1.0
	for pair: Array in fig._jaw_mats:
		var sm := pair[1] as ShaderMaterial
		if sm == null:
			continue
		if when >= 0.0 and sm.get_shader_parameter("flap_tex") == null:
			sm.set_shader_parameter("flap_tex", tex)
			var c: Dictionary = Cloth.MODELS[fig._model_name]
			var wr: Array = c.get("waist", [])
			var ws: Array = c.get("waist_scale", [])
			if wr.size() == 4 and ws.size() == 2:
				sm.set_shader_parameter("flap_waist", Vector4(wr[0], wr[1], wr[2], wr[3]))
				sm.set_shader_parameter("flap_scale", Vector2(ws[0], ws[1]))
		sm.set_shader_parameter("flap_when", when)
		# (and his inside drawn dark while any of it's gone: collar_inside.gdshader)
		if when >= 0.0:
			var inside := sm.next_pass as ShaderMaterial
			if inside == null:
				if _inside == null:
					_inside = load(INSIDE)
				inside = ShaderMaterial.new()
				inside.shader = _inside
				inside.set_shader_parameter("flap_tex", tex)
				sm.next_pass = inside
			inside.set_shader_parameter("flap_when", when)
		elif sm.next_pass != null and sm.next_pass is ShaderMaterial and (sm.next_pass as ShaderMaterial).shader == _inside:
			sm.next_pass = null


## Sets it, at once.
static func put(fig: Figure3D, k: float) -> void:
	var piece := on(fig)
	if piece == null:
		return
	k = clampf(k, 0.0, 1.0)
	piece.set_meta("amount", k)
	piece.visible = k > 0.0005
	(piece.material_override as ShaderMaterial).set_shader_parameter("amount", k)
	_open_shirt(fig, k)


## Drawn across over `secs` (to `to`: 1 done up, 0 undone), from where it is.
static func do_up(fig: Figure3D, secs: float, to := 1.0) -> Tween:
	var piece := on(fig)
	if piece == null:
		return null
	if piece.has_meta("tween"):
		var old = piece.get_meta("tween")
		if old is Tween and (old as Tween).is_valid():
			(old as Tween).kill()
	if to > 0.5:
		done_up += 1
	var tw := fig.create_tween()
	tw.tween_method(func(k: float) -> void:
		if is_instance_valid(fig):
			put(fig, k), amount(fig), clampf(to, 0.0, 1.0), maxf(secs, 0.01))
	piece.set_meta("tween", tw)
	return tw


## The hero's, as the save has it: done up on him if it's worn (a figure of
## him made later in the day: Figure3D._ready), away if not.
static func dress(fig: Figure3D) -> void:
	if worn():
		put(fig, 1.0)
	elif has_cloth(fig) and amount(fig) > 0.0:
		put(fig, 0.0)


## The hero's collar open again, at once, and not worn from here on (the
## mark showing itself: SealMark.show_on, blaze). Every scene the mark is
## seen in was made on his bare neck, and it's the mark that's to be seen:
## at midnight it's the cut to his neck as it blazes. Nothing if it isn't
## worn. `opened`: how many times (the tests').
static var opened := 0

static func open(w: World) -> void:
	if not bool(Game.flag(FLAG)):
		return
	Game.set_flag(FLAG, false)
	opened += 1
	var pf = w.player_doll if is_instance_valid(w) else null
	if pf is Figure3D and has_cloth(pf as Figure3D):
		var piece := on(pf as Figure3D)
		if piece != null and piece.has_meta("tween"):
			var old = piece.get_meta("tween")
			if old is Tween and (old as Tween).is_valid():
				(old as Tween).kill()
		put(pf as Figure3D, 0.0)


## A point by the cloth's front line, in his model's own space (his left +x,
## up +y, his front +z): at `height` up him, `aside` to his left of the line
## and `out` off the cloth there. Vector3.INF if no cloth is cut for his model.
static func front_at(fig: Figure3D, height: float, aside := 0.0, out := 0.0) -> Vector3:
	if fig == null or not CollarData.MODELS.has(fig._model_name):
		return Vector3.INF
	var d: Dictionary = CollarData.MODELS[fig._model_name]
	var fr: Array = d.front
	var ys: Array = d.front_y
	var zs: Array = d.front_z
	var z := float(zs[zs.size() - 1])
	if height <= float(ys[0]):
		z = float(zs[0])
	else:
		for i in range(1, ys.size()):
			if height <= float(ys[i]):
				z = lerpf(float(zs[i - 1]), float(zs[i]), (height - float(ys[i - 1])) / (float(ys[i]) - float(ys[i - 1])))
				break
	return Vector3(float(fr[0]) * height + float(fr[1]) + aside, height, z + out)


## The buttons' heights up his model, the collar's first; and how far across
## the cloth must be drawn (CollarUp.put's amount) for each to be there.
static func buttons(fig: Figure3D) -> Array:
	if fig == null or not CollarData.MODELS.has(fig._model_name):
		return []
	var d: Dictionary = CollarData.MODELS[fig._model_name]
	var out := []
	for i in (d.buttons as Array).size():
		out.append([float(d.buttons[i]), amount_for(float(d.button_when[i]))])
	return out


## How far across the cloth must be drawn for the mark to be under it.
static func mark_under(fig: Figure3D) -> float:
	if fig == null or not CollarData.MODELS.has(fig._model_name):
		return 1.0
	return amount_for(float((CollarData.MODELS[fig._model_name] as Dictionary).mark_when))


## How much of the mark's drawing the cloth is cut to cover (0..1; the tests').
static func mark_covered(fig: Figure3D) -> float:
	if fig == null or not CollarData.MODELS.has(fig._model_name):
		return 0.0
	return float((CollarData.MODELS[fig._model_name] as Dictionary).mark_covered)


## The amount at which a corner whose `when` is this has been drawn, and a
## little over (the shader's own sum: collar_up.gdshader's front_at).
const LEAD := 0.16
static func amount_for(when: float) -> float:
	return clampf(when / (1.0 + LEAD) + 0.02, 0.0, 1.0)


## A place in his model's own space carried to the world on one of his
## bones (as the model was bound to it: a point on his chest goes with his
## chest as he breathes). Vector3.INF without the bone.
static func on_bone(fig: Figure3D, bone: String, model_point: Vector3) -> Vector3:
	var sk := fig.model.find_child("Skeleton3D", true, false) as Skeleton3D if fig != null and fig.model != null else null
	var b := sk.find_bone(bone) if sk != null else -1
	if b < 0:
		return Vector3.INF
	return sk.global_transform * (sk.get_bone_global_pose(b) * (sk.get_bone_global_rest(b).affine_inverse() * model_point))

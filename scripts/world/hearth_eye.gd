class_name HearthEye
extends Node3D
## The taproom's fire, and what's asleep in it (2 January 2027, Gary's "yes for
## 1-7" to what could go in before the first duel; the critic's 8 of the night
## before). After the Lantern Duel Bram gives the boy "the salamander out of the
## taproom hearth: twenty years asleep in my fire", and until now nothing in the
## taproom had ever said so: the hearth was a flame in front of a black box. Now
## there's a bed of coals on a stone slab with the Hearth Salamander's own model
## lying in it, as dark as the coals; they shift by themselves as he goes for
## the crate (stir), and if he goes and looks (AshfordP1._fire_eye) one eye
## opens, finds him, and shuts (open, shut). It can be walked past.
##
## Everything is placed in the taproom's own frame (InnRooms.eve's root): the
## chimney breast's face is at x = 3.8, the fire's middle at z = 0.9, and the
## room is to the west of it.

const MODEL := "res://assets/models/creatures/hearth_salamander.glb"
## How big it lies (the model's a metre long as made).
const SIZE := 0.58
## Where it lies in the coals, and which way its nose points: along the fire
## and a little out into the room, so its left eye is the room's.
const LIES := Vector3(3.5, 0.06, 0.98)
const NOSE := Vector3(-0.28, 0.0, -0.96)
## Its glow map: what's hot on it, lit as dully as a banked coal.
const GLOW := "res://assets/models/creatures/hearth_salamander_glow.png"
## The bone the skin round its left eye hangs on (measured: all of it's the
## head's), and where the eye is on the model as made: its middle, set a hair
## proud of the skin, and which way it looks out.
const EYE_BONE := "tripo__Head_0"
const EYE_AT := Vector3(0.121, 0.200, 0.450)
const EYE_OUT := Vector3(0.71, 0.15, 0.69)
## (the tests': a place and a way out to try in their stead)
static var eye_try: Array = []
## The lit eye: how wide and tall (m, on the model as made), and its colours.
const EYE_W := 0.042
const EYE_H := 0.021
const EYE_GOLD := Color(1.0, 0.66, 0.14)
## The slab the fire's on, and the bed of coals: their middles and half-sizes.
const SLAB := [Vector3(3.5, 0.025, 0.9), Vector3(0.6, 0.05, 1.5)]
const BED := [Vector3(3.47, 0.05, 0.9), Vector2(0.27, 0.58)]
## How high the bed's heaped at its middle.
const HEAP := 0.065
## Where someone stands to look into it, and how near is near enough.
const STAND := Vector3(2.78, 0.0, 1.12)
const REACH := 1.05
## The close look at it: where the camera stands, and how wide it looks.
const SHOT_FROM := Vector3(2.97, 0.37, 0.6)
const SHOT_FOV := 27.0
## Kept off it: round things in the way of a walk (InnRooms.eve's "blocks").
const BLOCKS := [[Vector2(3.5, 0.55), 0.42], [Vector2(3.5, 1.25), 0.42]]

var _model: Node3D
var _eye: Node3D
var _iris: MeshInstance3D
var _pupil: MeshInstance3D
var _light: OmniLight3D
var _sparks: GPUParticles3D
var _hot: Array = []      # [material, its own brightness, its own moment]
var _skin: Array = []     # its own materials, that smoulder with the coals
var _ap: AnimationPlayer
var _awake := true        # is anybody near enough to see it? (else it's left be)
## How near the picture has to be for its breathing and the coals' to be kept
## going (m): the room's under the village, and it's in the world all day.
const SEEN_WITHIN := 30.0
var _loose: Array = []    # the lumps that shift: [node, where it lies, how it's turned]
var _t := 0.0
var _flare := 0.0
## Is the eye open (the tests')?
var open_now := false


static func make(v: AshfordVillage) -> HearthEye:
	var h := HearthEye.new()
	h.name = "HearthEye"
	h._build(v)
	return h


func _build(v: AshfordVillage) -> void:
	# the slab: the hearth's stone, let into the boards
	v.box(self, SLAB[1], SLAB[0], v.mats.stone)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1171
	var mid: Vector3 = BED[0]
	var half: Vector2 = BED[1]
	var f := NOSE.normalized()
	var l := Vector3.UP.cross(f)
	# the heart of the fire: a low mound of embers, that shows red between the
	# coals lying on it
	var heart := StandardMaterial3D.new()
	heart.albedo_color = Color(0.1, 0.02, 0.008)
	heart.roughness = 1.0
	heart.emission_enabled = true
	heart.emission = Color(1.0, 0.17, 0.02)
	heart.emission_energy_multiplier = 0.32
	_hot.append([heart, 0.32, 1.3])
	var mound := MeshInstance3D.new()
	var ms := SphereMesh.new()
	ms.radius = 1.0
	ms.height = 2.0
	ms.radial_segments = 20
	ms.rings = 8
	mound.mesh = ms
	mound.material_override = heart
	mound.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mound)
	mound.position = mid
	mound.scale = Vector3(half.x, HEAP, half.y)
	# the coals: small broken lumps of charcoal, most of them black, some gone
	# to grey ash, and three lots still alight that breathe out of step. Heaped
	# higher at the back, and banked up round what's lying in them.
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.03, 0.027, 0.027)
	dark.roughness = 0.95
	var grey := StandardMaterial3D.new()
	grey.albedo_color = Color(0.3, 0.285, 0.27)
	grey.roughness = 1.0
	var kinds: Array = [[dark, []], [grey, []]]
	for k in 3:
		var hm := StandardMaterial3D.new()
		hm.albedo_color = Color(0.2, 0.04, 0.012)
		hm.roughness = 0.9
		hm.emission_enabled = true
		hm.emission = Color(1.0, [0.26, 0.36, 0.2][k], 0.04)
		hm.emission_energy_multiplier = 1.0
		_hot.append([hm, [1.5, 2.1, 1.1][k], float(k) * 3.7 + 0.4])
		kinds.append([hm, []])
	var lump_mesh := _lump(rng)
	for i in 980:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * 1.05
		var at := mid + Vector3(cos(a) * r * half.x, 0.0, sin(a) * r * half.y)
		# how near its flank this is: along it and across it
		var rel := at - LIES
		var along := rel.dot(f) / SIZE
		var across := absf(rel.dot(l)) / SIZE
		var banked := 0.0
		if along > -0.55 and along < 0.46:
			banked = clampf(1.0 - absf(across - 0.2) / 0.17, 0.0, 1.0)
		var big := rng.randf_range(0.019, 0.036)
		# (none heaped before its face, and small ones there: its eye's the
		# room's to see)
		var face := along > 0.2 and along < 0.6 and rel.dot(l) > 0.0 and across < 0.4
		if face:
			banked = 0.0
			big *= 0.75
		# on the mound, higher at the back against the fireback, and banked
		at.y = mid.y + HEAP * sqrt(maxf(0.0, 1.0 - r * r)) + maxf(0.0, at.x - mid.x) * 0.22 + banked * rng.randf() * 0.06 + big * 0.12
		var roll := rng.randf()
		var kind := 0
		if roll < 0.09:
			kind = 1
		elif roll < 0.24 and banked < 0.3:
			kind = 2 + rng.randi() % 3
		var b := Basis.from_euler(Vector3(rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU))
		b = b.scaled(Vector3(big * rng.randf_range(0.8, 1.5), big * rng.randf_range(0.5, 0.9), big * rng.randf_range(0.8, 1.3)))
		(kinds[kind][1] as Array).append(Transform3D(b, at))
	for kd in kinds:
		var xs: Array = kd[1]
		if xs.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = lump_mesh
		mm.instance_count = xs.size()
		for n in xs.size():
			mm.set_instance_transform(n, xs[n])
		var heap := MultiMeshInstance3D.new()
		heap.multimesh = mm
		heap.material_override = kd[0]
		heap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(heap)
	# the few on top that shift when the fire settles
	for k in 6:
		var big := rng.randf_range(0.026, 0.04)
		var lump := MeshInstance3D.new()
		lump.mesh = lump_mesh
		lump.material_override = dark
		lump.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(lump)
		var at := mid + Vector3(rng.randf_range(-0.18, -0.04), 0.0, rng.randf_range(-0.44, 0.42))
		at.y = mid.y + HEAP * sqrt(maxf(0.0, 1.0 - pow((at.x - mid.x) / half.x, 2.0) - pow((at.z - mid.z) / half.y, 2.0))) + big * 0.45
		lump.position = at
		lump.rotation = Vector3(rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU)
		lump.scale = Vector3(big * 1.3, big * 0.7, big)
		_loose.append([lump, at, lump.rotation])
	# the dull red the whole bed gives off, low down
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.36, 0.1)
	glow.light_energy = 0.9
	glow.omni_range = 1.5
	glow.position = mid + Vector3(-0.1, 0.22, 0.0)
	add_child(glow)
	v.flicker_lights.append([glow, 0.9])
	# what's asleep in them
	if ResourceLoader.exists(MODEL):
		_model = (load(MODEL) as PackedScene).instantiate()
		add_child(_model)
		_model.position = LIES
		_model.rotation.y = atan2(NOSE.x, NOSE.z)
		_model.scale = Vector3.ONE * SIZE
		var hot_map: Texture2D = load(GLOW) if ResourceLoader.exists(GLOW) else null
		for mi: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for si in mi.mesh.get_surface_count():
				var was := mi.get_active_material(si) as BaseMaterial3D
				# its own skin gone as black and as dry as the coals it's in (no
				# shine left on it), and what's hot on it banked down to a smoulder
				var d := StandardMaterial3D.new()
				if was != null:
					d.albedo_texture = was.albedo_texture
					d.normal_enabled = was.normal_enabled
					d.normal_texture = was.normal_texture
					d.normal_scale = 1.3
				d.albedo_color = Color(0.05, 0.04, 0.036)
				d.roughness = 1.0
				d.metallic = 0.0
				d.metallic_specular = 0.1
				d.emission_enabled = true
				d.emission = Color(1.0, 0.27, 0.05)
				d.emission_texture = hot_map
				d.emission_energy_multiplier = 0.055 if hot_map != null else 0.02
				mi.set_surface_override_material(si, d)
				_skin.append([d, d.emission_energy_multiplier])
		var ap := _model.find_child("AnimationPlayer", true, false) as AnimationPlayer
		_ap = ap
		if ap != null and ap.has_animation("rest"):
			ap.get_animation("rest").loop_mode = Animation.LOOP_LINEAR
			ap.play("rest", -1.0, 0.35)   # (asleep: a third of its pace)
		_make_eye()
		# a few coals and a drift of ash over its back and tail, so it's in the
		# fire and not on it
		for k in 14:
			var u := float(k) / 13.0
			var along := lerpf(-0.44, 0.02, u) * SIZE
			var side := rng.randf_range(-0.13, 0.13) * SIZE
			var big2 := rng.randf_range(0.018, 0.032)
			var lump2 := MeshInstance3D.new()
			lump2.mesh = lump_mesh
			lump2.material_override = grey if k % 4 == 1 else dark
			lump2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(lump2)
			# (its back's highest along its spine, and falls away to its tail)
			var high := (0.3 - absf(side / SIZE) * 0.5) * lerpf(0.55, 1.0, u) * SIZE
			lump2.position = LIES + f * along + l * side + Vector3(0, high, 0)
			lump2.scale = Vector3(big2 * 1.3, big2 * 0.6, big2 * 1.1)
			lump2.rotation = Vector3(rng.randf() * 0.5, rng.randf() * TAU, rng.randf() * 0.5)
	# the sparks a shifting coal throws up
	_sparks = GPUParticles3D.new()
	_sparks.amount = 18
	_sparks.lifetime = 1.1
	_sparks.one_shot = true
	_sparks.explosiveness = 0.9
	_sparks.emitting = false
	_sparks.position = mid + Vector3(-0.05, 0.1, 0.1)
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(0.1, 0.02, 0.25)
	pm.direction = Vector3(-0.15, 1, 0)
	pm.spread = 28.0
	pm.initial_velocity_min = 0.5
	pm.initial_velocity_max = 1.3
	pm.gravity = Vector3(0, 0.25, 0)
	pm.scale_min = 0.5
	pm.scale_max = 1.0
	_sparks.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.006, 0.006)
	var qm := StandardMaterial3D.new()
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.albedo_color = Color(1.0, 0.72, 0.3)
	qm.emission_enabled = true
	qm.emission = Color(1.0, 0.6, 0.2)
	qm.emission_energy_multiplier = 3.0
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	q.material = qm
	_sparks.draw_pass_1 = q
	_sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_sparks)


## A lump of charcoal, a unit across: twelve corners knocked in and out, flat
## faced (so every lump of a heap, turned and squashed its own way, is its own).
static func _lump(rng: RandomNumberGenerator) -> ArrayMesh:
	var t := (1.0 + sqrt(5.0)) / 2.0
	var pts: Array[Vector3] = [
		Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0),
		Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t),
		Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	for k in pts.size():
		pts[k] = pts[k].normalized() * 0.5 * rng.randf_range(0.68, 1.2)
	var faces := [
		[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11],
		[1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
		[3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9],
		[4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for fc in faces:
		var a: Vector3 = pts[fc[0]]
		var b: Vector3 = pts[fc[1]]
		var c: Vector3 = pts[fc[2]]
		# (out from the middle, whichever way round the corners were listed)
		var nm := (b - a).cross(c - a).normalized()
		if nm.dot(a + b + c) < 0.0:
			nm = -nm
			var sw := b
			b = c
			c = sw
		for v3: Vector3 in [a, c, b]:
			st.set_normal(nm)
			st.add_vertex(v3)
	return st.commit()


## The lit eye, on the bone its own eye is on: an almond of gold with a slit
## down it, shut until open() parts it (its height's its lids).
func _make_eye() -> void:
	var parts := eye_on(_model)
	if parts.is_empty():
		return
	_eye = parts.eye
	_iris = parts.iris
	_pupil = parts.pupil
	_light = parts.light
	_eye.scale = Vector3(1.0, 0.001, 1.0)
	_eye.visible = false


## A lit eye put on a Hearth Salamander's model, where its own left eye is:
## {eye, iris, pupil, light}, or nothing if the model hasn't the bone.
static func eye_on(model: Node3D) -> Dictionary:
	var sk := model.find_child("Skeleton3D", true, false) as Skeleton3D
	if sk == null or sk.find_bone(EYE_BONE) < 0:
		return {}
	var hold := BoneAttachment3D.new()
	hold.name = "LitEye"
	hold.bone_name = EYE_BONE
	sk.add_child(hold)
	# where the eye is, in the skeleton's own frame as the model's made, and so
	# where it is on its bone whatever the bone's doing
	var bone_rest := sk.get_bone_global_rest(sk.find_bone(EYE_BONE))
	var out: Vector3 = (eye_try[1] if eye_try.size() > 1 else EYE_OUT).normalized()
	var across := Vector3.UP.cross(out).normalized()
	var up := out.cross(across).normalized()
	var want := Transform3D(Basis(across, up, out), eye_try[0] if eye_try.size() > 0 else EYE_AT)
	var eye := Node3D.new()
	hold.add_child(eye)
	eye.transform = bone_rest.affine_inverse() * want
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.25, 0.12, 0.02)
	gold.emission_enabled = true
	gold.emission = EYE_GOLD
	gold.emission_energy_multiplier = 3.2
	gold.roughness = 0.25
	var iris := MeshInstance3D.new()
	var im := SphereMesh.new()
	im.radius = 0.5
	im.height = 1.0
	im.radial_segments = 20
	im.rings = 10
	iris.mesh = im
	iris.material_override = gold
	iris.scale = Vector3(EYE_W, EYE_H, 0.008)
	iris.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eye.add_child(iris)
	var black := StandardMaterial3D.new()
	black.albedo_color = Color(0.01, 0.008, 0.006)
	black.roughness = 0.2
	var pupil := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 1.0
	sm.radial_segments = 12
	sm.rings = 8
	pupil.mesh = sm
	pupil.material_override = black
	pupil.scale = Vector3(EYE_W * 0.2, EYE_H * 0.92, 0.008)
	pupil.position = Vector3(0, 0, 0.0026)
	pupil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eye.add_child(pupil)
	var light := OmniLight3D.new()
	light.light_color = EYE_GOLD
	light.light_energy = 0.0
	light.omni_range = 0.55
	light.position = Vector3(0, 0, 0.05)
	eye.add_child(light)
	return {"eye": eye, "iris": iris, "pupil": pupil, "light": light}


func _process(d: float) -> void:
	# (nobody in the room, nothing done: the village's day is long)
	var cam := get_viewport().get_camera_3d()
	var near := cam != null and cam.global_position.distance_to(to_global(LIES)) < SEEN_WITHIN
	if near != _awake:
		_awake = near
		if _ap != null:
			_ap.active = near
	if not near:
		return
	_t += d
	_flare = maxf(0.0, _flare - d * 1.6)
	for h in _hot:
		var m: StandardMaterial3D = h[0]
		var own: float = h[1]
		var at: float = h[2]
		# each coal breathing in its own time, and all of them up when one shifts
		m.emission_energy_multiplier = own * (0.72 + 0.28 * sin(_t * 1.7 + at) * sin(_t * 0.61 + at * 2.3)) * (1.0 + _flare * 1.4)
	# and its own skin with them, slower: a coal that breathes
	for k in _skin:
		(k[0] as StandardMaterial3D).emission_energy_multiplier = float(k[1]) * (0.8 + 0.2 * sin(_t * 0.74)) * (1.0 + _flare * 0.8)


## Where its head is (the eye if there is one), in the world: what a shot of it
## looks at.
func head() -> Vector3:
	if _eye != null:
		return _eye.global_position
	return to_global(LIES + NOSE.normalized() * 0.3 * SIZE + Vector3(0, 0.12, 0))


## The coals shift by themselves: two or three settle, the bed flares, a few
## sparks go up.
func stir() -> void:
	_flare = 1.0
	if _sparks != null:
		_sparks.restart()
		_sparks.emitting = true
	Sfx.prop("fire_flare", -9.0, 1.45)
	for l in _loose:
		var n: MeshInstance3D = l[0]
		if not is_instance_valid(n):
			continue
		var at: Vector3 = l[1]
		var tw := create_tween()
		tw.tween_property(n, "position", at + Vector3(-0.012, -0.008, 0.01), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(n, "rotation:x", n.rotation.x + 0.5, 0.22)
		tw.tween_property(n, "position", at + Vector3(-0.008, -0.012, 0.008), 0.12)


## One eye opens in the coals and finds whoever's at `toward` (0.75 s in all).
func open(toward: Vector3) -> void:
	if _eye == null:
		return
	open_now = true
	_eye.visible = true
	_pupil.position.x = 0.0
	_pupil.scale.x = EYE_W * 0.3
	var tw := create_tween()
	tw.tween_property(_eye, "scale:y", 1.0, 0.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_light, "light_energy", 0.85, 0.34)
	await tw.finished
	await get_tree().create_timer(0.22, false).timeout
	# ... and finds him: the slit slides his way and narrows
	var local := _eye.global_transform.affine_inverse() * toward
	var slide := clampf(local.x, -1.0, 1.0) * EYE_W * 0.22
	var tw2 := create_tween()
	tw2.tween_property(_pupil, "position:x", slide, 0.2).set_trans(Tween.TRANS_SINE)
	tw2.parallel().tween_property(_pupil, "scale:x", EYE_W * 0.16, 0.2)
	await tw2.finished


## ... and shuts (0.3 s).
func shut() -> void:
	if _eye == null:
		return
	var tw := create_tween()
	tw.tween_property(_eye, "scale:y", 0.001, 0.26).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_light, "light_energy", 0.0, 0.26)
	await tw.finished
	_eye.visible = false
	open_now = false

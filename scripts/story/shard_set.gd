class_name ShardSet
extends RefCounted
## The Shardlands' look, shared by the walk and the duel of the Night of the
## White Sky (WhiteSky). 14 November 2026, Gary: "Can we make the bram bit at
## the beginning look visually better and smoother - I want best looking
## graphics and scenery - also how could we make the battle more dramatic".
##
## Until then the walk was a pale lilac haze from edge to edge (the fog lit
## the whole sky), the snow a flat floor with dots on it, the snowflakes
## hard round spots, the wind's streaks stood upright like rain (a
## camera-facing particle ignores the way it's going), nothing stood on the
## horizon and the crater's light couldn't be seen until he stood over it.
## The duel stood on a different ground altogether: a flat dark blue floor
## that read as sea, under a black sky.
##
## What's here:
##   snow_tex()         one tiling texture made once (broad drifts, grain, the
##                      wind's ridges, glints): the ground's shader reads it a
##                      dozen times a pixel where the old one worked eleven
##                      layers of noise out by hand for every pixel
##   ground_material()  the snow: wind-carved ridges in the light, snow
##                      snaking across it on the wind, glints that come and go
##                      as the camera moves, the crater's black glass; and a
##                      Circle that can be drawn on it in light ("ring")
##   ground_mesh()      the snowfield, finer near its middle
##   far_range()        the Shardlands themselves: shards as big as hills
##                      standing round the horizon, dark until the sky opens
##   storm()            the snow: small driven flakes drawn as short streaks
##                      along the wind, big soft ones near the lens, sheets
##                      tearing along the ground, banks of blown snow
##   shaft()            a column of light (the crater's, seen from the start)
##   Prints             his footprints, filling in behind him
##   vignette()         the picture's corners drawn down a little
##   night()            the night's light and air
##   weather()          a figure out in it: his coat's skirt and his hair
##                      taken by the wind, the snow lying on him

## The way the storm blows (m/s).
const WIND := Vector3(-5.5, -2.6, 1.6)

static var _tex: ImageTexture
static var _ground_sh: Shader
static var _streak_sh: Shader
static var _soft: GradientTexture2D


## The snow's texture, 512 square and tiling, made once: R broad drifts, G
## fine grain, B the wind's ridges (sharp crests, smooth hollows), A glints
## (a texel in a hundred).
static func snow_tex() -> ImageTexture:
	if _tex != null:
		return _tex
	const N := 512
	var broad := FastNoiseLite.new()
	broad.seed = 11
	broad.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	broad.frequency = 0.006
	broad.fractal_type = FastNoiseLite.FRACTAL_FBM
	broad.fractal_octaves = 5
	var fine := FastNoiseLite.new()
	fine.seed = 23
	fine.noise_type = FastNoiseLite.TYPE_SIMPLEX
	fine.frequency = 0.045
	fine.fractal_type = FastNoiseLite.FRACTAL_FBM
	fine.fractal_octaves = 3
	var ridge := FastNoiseLite.new()
	ridge.seed = 37
	ridge.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	ridge.frequency = 0.008
	ridge.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	ridge.fractal_octaves = 2
	ridge.fractal_gain = 0.35
	var a := broad.get_seamless_image(N, N).get_data()
	var b := fine.get_seamless_image(N, N).get_data()
	var c := ridge.get_seamless_image(N, N).get_data()
	var r := RandomNumberGenerator.new()
	r.seed = 5
	var data := PackedByteArray()
	data.resize(N * N * 4)
	for i in N * N:
		var k := i * 4
		data[k] = a[i]
		data[k + 1] = b[i]
		data[k + 2] = c[i]
		data[k + 3] = 0
	for i in N * N / 110:
		data[r.randi_range(0, N * N - 1) * 4 + 3] = r.randi_range(110, 255)
	var img := Image.create_from_data(N, N, false, Image.FORMAT_RGBA8, data)
	img.generate_mipmaps()
	_tex = ImageTexture.create_from_image(img)
	return _tex


## The snow's material. `crater_r` 0: no crater (the duel's field).
static func ground_material(crater: Vector3, crater_r: float) -> ShaderMaterial:
	if _ground_sh == null:
		_ground_sh = Shader.new()
		_ground_sh.code = GROUND
	var m := ShaderMaterial.new()
	m.shader = _ground_sh
	m.set_shader_parameter("drift", snow_tex())
	m.set_shader_parameter("crater", crater)
	m.set_shader_parameter("crater_r", crater_r)
	var w := Vector2(WIND.x, WIND.z).normalized()
	m.set_shader_parameter("wind", w)
	return m


## The snowfield: a square `half` m each way from `centre`, `n` squares a
## side: squares `inner` m across over the middle third of them (the crater's
## bowl and lip, the Circle), then each a little bigger than the last out to
## the edge. Each point's height is asked of `hf` (x, z).
static func ground_mesh(centre: Vector3, half: float, n: int, inner: float, hf: Callable) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# one side's steps out from the middle: `flat` of them even, the rest growing
	var side := maxi(4, n / 2)
	var flat := side / 3
	var grow := side - flat
	var lo := 1.0
	var hi := 1.5
	for k in 40:   # (the growth that brings the last step out to `half`)
		var g := (lo + hi) * 0.5
		var reach := inner * flat + inner * g * (pow(g, grow) - 1.0) / maxf(g - 1.0, 0.00001)
		if reach < half:
			lo = g
		else:
			hi = g
	var out := PackedFloat32Array([0.0])
	var step := inner
	for i in side:
		if i >= flat:
			step *= lo
		out.append(out[-1] + step)
	var line := PackedFloat32Array()
	for i in range(side, 0, -1):
		line.append(-out[i])
	for i in side + 1:
		line.append(out[i])
	var m := line.size()
	for iz in m:
		for ix in m:
			var x: float = centre.x + line[ix]
			var z: float = centre.z + line[iz]
			st.set_uv(Vector2(x, z) * 0.1)
			st.add_vertex(Vector3(x, float(hf.call(x, z)), z))
	for iz in m - 1:
		for ix in m - 1:
			var a := iz * m + ix
			var b := a + 1
			var c := a + m
			var d := c + 1
			for k in [a, b, d, a, d, c]:
				st.add_index(k)
	st.generate_normals()
	return st.commit()


## The Shardlands on the horizon: shards as big as hills in a ring `from` to
## `to` m out from `centre`, each on the ground `hf` gives there. They're drawn
## in their own light (RANGE: no fog on them; they stand in the horizon's haze
## by their own shader), dark against the night until the sky opens: then
## the tear's light finds the faces turned to it. `tall` scales their height.
## Returns their material: "lit" 0..1 the sky's light on them, "haze" the
## horizon's colour, "lit_dir" the way to the light.
static func far_range(parent: Node3D, centre: Vector3, quality: int, seed_v: int, from: float, to: float, hf: Callable, tall := 1.0) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = RANGE
	var m := ShaderMaterial.new()
	m.shader = sh
	var r := RandomNumberGenerator.new()
	r.seed = seed_v
	var n: int = [16, 24, 36][clampi(quality, 0, 2)]
	for i in n:
		# round the ring in turn, a little uneven, so no gap is left open
		var ang := TAU * (float(i) + r.randf_range(-0.35, 0.35)) / n
		var dist := r.randf_range(from, to)
		var p := centre + Vector3(cos(ang), 0, sin(ang)) * dist
		var hgt := r.randf_range(30.0, 120.0) * (0.75 + 0.5 * dist / to) * tall
		var rad := hgt * r.randf_range(0.1, 0.17)
		var mi := MeshInstance3D.new()
		mi.mesh = WhiteSky._crystal_mesh(r, hgt, rad, r.randi_range(2, 5))
		mi.material_override = m
		mi.position = Vector3(p.x, float(hf.call(p.x, p.z)) - hgt * 0.06, p.z)
		mi.rotation = Vector3(r.randf_range(-0.2, 0.2), r.randf() * TAU, r.randf_range(-0.2, 0.2))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.extra_cull_margin = 4.0
		parent.add_child(mi)
	return m


## A soft round dot, clear at its edge (the flakes).
static func soft_tex() -> Texture2D:
	if _soft == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
		_soft = GradientTexture2D.new()
		_soft.gradient = g
		_soft.width = 32
		_soft.height = 32
		_soft.fill = GradientTexture2D.FILL_RADIAL
		_soft.fill_from = Vector2(0.5, 0.5)
		_soft.fill_to = Vector2(1.0, 0.5)
	return _soft


## A material for particles drawn as streaks along the way they go (their
## process material sets particle_flag_align_y): facing the camera across
## their length, where the standard particle billboard stands every particle
## upright on the screen whichever way it's going.
static func streak_material(tint: Color) -> ShaderMaterial:
	if _streak_sh == null:
		_streak_sh = Shader.new()
		_streak_sh.code = STREAK
	var m := ShaderMaterial.new()
	m.shader = _streak_sh
	m.set_shader_parameter("tex", soft_tex())
	m.set_shader_parameter("tint", tint)
	return m


## The storm about the camera, blown along `wind`: {"fall": the flakes,
## "near": big soft ones by the lens, "blown": sheets torn along the ground,
## "mist": banks of blown snow}. None follows its node (they're left where
## they were made): move the nodes with the camera (place_storm).
static func storm(parent: Node3D, quality: int, wind: Vector3 = WIND) -> Dictionary:
	var q := clampi(quality, 0, 2)
	var out := {}
	# the flakes: small, many, each a short streak along the wind
	var fall := _particles([1500, 3000, 5200][q], 5.0, Vector3(18, 9, 18), wind, 0.7, 1.25, 12.0, Vector2(0.03, 0.1), Color(0.9, 0.94, 1.0, 0.7))
	(fall.process_material as ParticleProcessMaterial).turbulence_enabled = true
	(fall.process_material as ParticleProcessMaterial).turbulence_noise_strength = 1.3
	(fall.process_material as ParticleProcessMaterial).turbulence_noise_scale = 3.2
	parent.add_child(fall)
	out["fall"] = fall
	# by the lens: a few big soft ones, out of focus
	# (3 December, Gary's yes to the story critic's 9: they read as big flat
	# white discs over the picture; fewer, smaller and fainter)
	var near := _particles([20, 36, 52][q], 3.0, Vector3(4, 3, 4), wind * 0.85, 0.8, 1.2, 14.0, Vector2(0.05, 0.11), Color(0.92, 0.95, 1.0, 0.09))
	parent.add_child(near)
	out["near"] = near
	# along the ground: long thin sheets torn off the drifts
	var flat := Vector3(wind.x, wind.y * 0.05, wind.z)
	var blown := _particles([140, 280, 460][q], 3.0, Vector3(24, 0.7, 24), flat * 1.5, 0.75, 1.3, 7.0, Vector2(0.42, 1.7), Color(0.9, 0.94, 1.0, 0.065))
	(blown.process_material as ParticleProcessMaterial).gravity = Vector3(0, -0.2, 0)
	(blown.process_material as ParticleProcessMaterial).turbulence_enabled = true
	(blown.process_material as ParticleProcessMaterial).turbulence_noise_strength = 1.6
	(blown.process_material as ParticleProcessMaterial).turbulence_noise_scale = 1.8
	parent.add_child(blown)
	out["blown"] = blown
	# banks of blown snow drifting through, low: what gives the storm its depth
	var mist := GPUParticles3D.new()
	mist.amount = [8, 14, 22][q]
	mist.lifetime = 8.0
	mist.preprocess = 8.0
	mist.visibility_aabb = AABB(Vector3(-90, -20, -90), Vector3(180, 50, 180))
	var mp := ParticleProcessMaterial.new()
	mp.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mp.emission_box_extents = Vector3(34, 1.2, 34)
	mp.direction = Vector3(wind.x, 0.0, wind.z).normalized()
	mp.spread = 6.0
	mp.initial_velocity_min = 3.0
	mp.initial_velocity_max = 5.5
	mp.gravity = Vector3.ZERO
	mp.scale_min = 0.7
	mp.scale_max = 1.5
	mp.angle_min = 0.0
	mp.angle_max = 360.0
	var cr := Curve.new()
	cr.add_point(Vector2(0, 0.0))
	cr.add_point(Vector2(0.3, 1.0))
	cr.add_point(Vector2(0.7, 1.0))
	cr.add_point(Vector2(1, 0.0))
	var ct := CurveTexture.new()
	ct.curve = cr
	mp.alpha_curve = ct
	mist.process_material = mp
	var mq := QuadMesh.new()
	mq.size = Vector2(9.0, 4.2)
	var mm := StandardMaterial3D.new()
	mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mm.billboard_keep_scale = true
	mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mm.albedo_texture = soft_tex()
	mm.albedo_color = Color(0.62, 0.68, 0.84, 0.085)
	mm.vertex_color_use_as_albedo = true
	mm.proximity_fade_enabled = quality >= 1   # (no hard line where a bank meets the snow or the lens)
	mm.proximity_fade_distance = 1.6
	mm.disable_receive_shadows = true
	mq.material = mm
	mist.draw_pass_1 = mq
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mist)
	out["mist"] = mist
	return out


## The storm's nodes put about a camera at `cam` looking along `fwd` (flat),
## over ground at height `ground`: each upwind and a little ahead, so what it
## sheds blows through the picture.
static func place_storm(st: Dictionary, cam: Vector3, fwd: Vector3, ground: float) -> void:
	var up := -Vector3(WIND.x, 0.0, WIND.z).normalized()
	var ahead := Vector3(fwd.x, 0.0, fwd.z)
	ahead = ahead.normalized() if ahead.length() > 0.01 else Vector3.FORWARD
	if st.has("fall") and is_instance_valid(st.fall):
		(st.fall as Node3D).position = cam + ahead * 7.0 + up * 6.0 + Vector3(0, 3.5, 0)
	if st.has("near") and is_instance_valid(st.near):
		(st.near as Node3D).position = cam + ahead * 2.2 + up * 2.0 + Vector3(0, 1.0, 0)
	if st.has("blown") and is_instance_valid(st.blown):
		(st.blown as Node3D).position = Vector3(cam.x, ground + 0.5, cam.z) + ahead * 10.0 + up * 9.0
	if st.has("mist") and is_instance_valid(st.mist):
		(st.mist as Node3D).position = Vector3(cam.x, ground + 1.3, cam.z) + ahead * 16.0 + up * 12.0


static func _particles(amount: int, life: float, extents: Vector3, wind: Vector3, v_lo: float, v_hi: float, spread: float, size: Vector2, tint: Color) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = amount
	p.lifetime = life
	p.preprocess = life
	p.visibility_aabb = AABB(-extents * 2.5 - Vector3(0, 14, 0), extents * 5.0 + Vector3(0, 14, 0))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = extents
	pm.direction = wind.normalized()
	pm.spread = spread
	pm.initial_velocity_min = wind.length() * v_lo
	pm.initial_velocity_max = wind.length() * v_hi
	pm.gravity = Vector3(0, -0.5, 0)
	pm.scale_min = 0.55
	pm.scale_max = 1.35
	pm.particle_flag_align_y = true
	var cr := Curve.new()
	cr.add_point(Vector2(0, 0.0))
	cr.add_point(Vector2(0.12, 1.0))
	cr.add_point(Vector2(0.85, 1.0))
	cr.add_point(Vector2(1, 0.0))
	var ct := CurveTexture.new()
	ct.curve = cr
	pm.alpha_curve = ct
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = size
	q.material = streak_material(tint)
	p.draw_pass_1 = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p


## A column of light `hgt` m tall and `wid` across at its foot, standing on
## its node (turned to the camera about its own height). Its material:
## "k" its brightness (0: gone).
static func shaft(hgt: float, wid: float, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(wid, hgt)
	q.center_offset = Vector3(0, hgt * 0.5, 0)
	mi.mesh = q
	# (22 December: one shader for every shaft. A new one was made for each,
	# and built each time one stood up: tests/shader_watch.gd's "made again")
	if _shaft_sh == null:
		_shaft_sh = Shader.new()
		_shaft_sh.code = SHAFT
	var m := ShaderMaterial.new()
	m.shader = _shaft_sh
	m.set_shader_parameter("col", col)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = hgt
	return mi

static var _shaft_sh: Shader


## The picture's corners drawn down (`strength` 0..1 at the very corner).
static func vignette(strength: float) -> ColorRect:
	var r := ColorRect.new()
	r.color = Color.BLACK
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = VIGNETTE
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("strength", strength)
	r.material = m
	return r


## How far the snow's light is thrown up onto what stands near it (m), and
## how strongly (night: SSIL at the full level).
const SNOW_BOUNCE_RADIUS := 4.0
const SNOW_BOUNCE := 1.6
## The soft shade where things meet the snow (night: SSAO), as the duel's
## arena has it (DuelField3D.AO_*): how far it reaches (m), how dark, and how
## much of the moon's own light it takes (by default it shades only the
## sky's light, little on moonlit snow).
const SNOW_AO_RADIUS := 1.1
const SNOW_AO := 2.4
const SNOW_AO_POWER := 1.6
const SNOW_AO_DIRECT := 0.3

## The night's light and air on `env` (the walk's and the duel's): a dark
## clear sky over a low haze (the fog no longer lights the sky), little light
## but what the moon, the tear and the Sigils give.
static func night(env: Environment, quality: int) -> void:
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.24, 0.32, 0.56)
	env.ambient_light_energy = 0.34
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 1.7
	env.glow_enabled = true
	env.glow_intensity = 0.72
	env.glow_bloom = 0.03
	env.glow_hdr_threshold = 1.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.fog_enabled = true
	env.fog_light_color = HAZE_NIGHT
	env.fog_density = 0.021
	env.fog_sky_affect = 0.0
	if quality >= 2:
		env.volumetric_fog_enabled = true
		env.volumetric_fog_density = 0.009
		env.volumetric_fog_albedo = Color(0.78, 0.84, 1.0)
		env.volumetric_fog_length = 56.0
		env.volumetric_fog_anisotropy = 0.35     # (the haze glows towards a light seen through it)
		env.volumetric_fog_ambient_inject = 0.0   # (lit by the lights alone: no flat grey veil)
		env.volumetric_fog_sky_affect = 0.0       # (the sky stays the sky)
		# (18 November, Gary's yes to "live bounced light in the Shardlands":
		# the snow's light thrown up onto what stands near it, the spires'
		# feet, Bram's coat, the crater's walls, and following the moon, the
		# torn sky and dawn as they change, where a bake froze it and paled
		# the ice. Screen-space, a few metres: the frame guard drops it first
		# if the frame rate falls)
		env.ssil_enabled = true
		env.ssil_radius = SNOW_BOUNCE_RADIUS
		env.ssil_intensity = SNOW_BOUNCE
	if quality >= 1:
		# the soft shade where a spire, a shard or a boot meets the snow (18
		# November, Gary's yes: on the iPhone's Smooth too, as the duel's
		# arena has it)
		env.ssao_enabled = true
		env.ssao_radius = SNOW_AO_RADIUS
		env.ssao_intensity = SNOW_AO
		env.ssao_power = SNOW_AO_POWER
		env.ssao_light_affect = SNOW_AO_DIRECT
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.13
	env.adjustment_saturation = 0.94


# --- a figure out in it ---------------------------------------------------------
## 14 November, Gary's yes to "his coat and hair moving in the wind, snow
## settling on his shoulders". Bram's model is one skin over a walking
## skeleton: nothing in it moves but what the bones move, so his long coat
## hung like board and his hair never stirred in a storm, and an hour's walk
## in driving snow left not a flake on him.
##
## weather() gives the figure's mesh a shader of its own (WEATHER: the
## model's own colour and metal-roughness textures, lit as before) and paints
## into its vertex colours where the wind can take hold, worked out once from
## the model at rest (_weather_mesh):
##   red    the coat's skirt, from nothing at the belt to all of it at the
##          hem (what stands clear of the legs between the hips and the knee;
##          not the arms or hands hanging beside it)
##   green  the hair tied back behind his head
##   blue   where round him it is (so the cloth ripples round the coat)
##   alpha  how squarely that part of him faces the sky as he stands (his
##          shoulders, the top of his head and arms): where snow settles.
##          Taken as he stands, not as he's posed: lit by the way he faced
##          the sky each frame, his whole back went white the moment he bent
##          over the child. Less on his hair.
## The shader pushes the skirt down the wind: pressed in a little on the side
## the wind comes from, blown out and flapping on the other, the hem lifting
## in a gust ("wind_k", 0 still .. 1 a gust; "wind_dir", the way it blows in
## the world). And lays snow where he faces the sky (his shoulders, his head,
## the tops of his arms and boots), patchy, with a dusting driven onto the
## side the wind comes from ("snow_k", 0 none .. 1 white-shouldered).
## Returns the material (null if the model isn't one it can dress: no skin,
## more than one surface, no colour texture). A model's own normal map is
## kept under it (18 November: Bram's coat has one now).
const WEATHER := """
shader_type spatial;
render_mode specular_schlick_ggx;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mr_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float metallic_k = 1.0;
uniform float roughness_k = 1.0;
// (18 November: a model with a normal map of its own keeps it under the wind
// and the snow, laid on as the people's shader lays it: character_nm)
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float normal_k = 0.0;
uniform vec3 wind_dir = vec3(-1.0, 0.0, 0.0);
uniform float wind_k = 0.4;
uniform float snow_k = 0.0;
uniform float reach_k = 1.0;
uniform float billow_k = 0.0;
// (18 November: his mouth moves when he speaks, as everyone's does)
#include "res://assets/shaders/jaw.gdshaderinc"

float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n2(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1.0, 0.0)), f.x), mix(h2(i + vec2(0.0, 1.0)), h2(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() {
	mouth_h = jaw_h(VERTEX);
	VERTEX = jaw_move(VERTEX);
	float skirt = COLOR.r;
	float hair = COLOR.g;
	if (skirt + hair > 0.002) {
		// the wind in his own frame (and his own size: the push is in metres)
		vec3 wm = (wind_dir * mat3(MODEL_MATRIX)) / max(dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz), 0.0001);
		vec2 flat_w = normalize(wm.xz + vec2(0.00001));
		float size = length(wm);
		vec2 out_w = normalize(VERTEX.xz + vec2(0.00001));
		// 1 on the side it blows out of, -1 on the side it blows onto
		float lee = dot(out_w, flat_w);
		float side = mix(0.1, 1.0, smoothstep(-0.35, 0.75, lee));
		float ph = COLOR.b * 6.2832;
		float flap = sin(TIME * 5.3 + ph * 2.0 + VERTEX.y * 7.0) * 0.6 + sin(TIME * 8.9 - ph * 3.0 + VERTEX.y * 13.0) * 0.4;
		// (a cloak: a slow heave of the whole length of it under the flapping)
		float heave = billow_k * sin(TIME * 1.9 + ph + VERTEX.y * 1.5);
		float push = skirt * (0.02 + 0.062 * wind_k) * side * (1.0 + 0.55 * flap + 0.6 * heave) * reach_k;
		VERTEX.xz += flat_w * size * push;
		VERTEX.y += size * skirt * side * wind_k * (0.012 + 0.012 * flap);
		float stir = sin(TIME * 9.0 + VERTEX.y * 40.0) * 0.6 + sin(TIME * 14.0 + VERTEX.x * 55.0) * 0.4;
		VERTEX.xz += flat_w * size * hair * (0.006 + 0.022 * wind_k) * (1.0 + 0.7 * stir);
	}
}
void fragment() {
	vec4 a = texture(albedo_tex, UV);
	vec4 mr = texture(mr_tex, UV);
	float snow = 0.0;
	if (snow_k > 0.001) {
		vec3 nw = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
		// fine and soft-edged: seen from a hand's breadth when he lifts the child
		// (6 December: the big patches are in COLOR.a now, measured on him,
		// not on his texture's map, whose seams cut them into square teeth:
		// ShardSet.SNOW_PATCH_K. The map's noise is the fine grain alone.)
		float grain = n2(UV * 330.0) * 0.6 + n2(UV * 900.0) * 0.4;
		// where he faces the sky as he stands (COLOR.a); further down his
		// shoulders as it lies deeper
		float up = COLOR.a + (grain - 0.5) * 0.16;
		float lie = smoothstep(0.92 - 0.55 * snow_k, 1.22 - 0.55 * snow_k, up);
		// and a dusting driven onto the side the wind comes from
		float onto = clamp(dot(nw, -normalize(wind_dir)), 0.0, 1.0);
		float dust = snow_k * 0.4 * smoothstep(0.45, 0.95, onto) * smoothstep(0.5, 0.85, grain);
		snow = clamp(max(lie * smoothstep(0.0, 0.12, snow_k), dust), 0.0, 1.0);
		// (thin at its edges: the cloth shows through it)
		snow *= 0.82 + 0.18 * n2(UV * 1500.0);
	}
	ALBEDO = mix(mouth_shade(a.rgb, mouth_h), vec3(0.82, 0.87, 0.96), snow);
	METALLIC = mr.b * metallic_k * (1.0 - snow);
	ROUGHNESS = mix(mr.g * roughness_k, 0.88, snow);
	if (normal_k > 0.001) {
		highp vec3 n = normalize(NORMAL);
		highp vec3 dp1 = dFdx(VERTEX);
		highp vec3 dp2 = dFdy(VERTEX);
		highp vec2 duv1 = dFdx(UV);
		highp vec2 duv2 = dFdy(UV);
		highp float det = duv1.x * duv2.y - duv2.x * duv1.y;
		highp vec3 t = (dp1 * duv2.y - dp2 * duv1.y) * sign(det);
		highp vec3 b = (dp2 * duv1.x - dp1 * duv2.x) * sign(det);
		t -= n * dot(n, t);
		b -= n * dot(n, b);
		if (det != 0.0 && dot(t, t) > 1e-24 && dot(b, b) > 1e-24) {
			vec3 nm = vec3(texture(normal_tex, UV).rg * 2.0 - 1.0, 0.0);
			nm.z = sqrt(max(0.0, 1.0 - dot(nm.xy, nm.xy)));
			// (the snow lies over the cloth's weave: smooth where it's white)
			nm.xy *= normal_k * (1.0 - snow);
			NORMAL = normalize(normalize(t) * nm.x - normalize(b) * nm.y + n * nm.z);
		}
	}
}
"""

## A cloak's own WEATHER: both sides of its cloth drawn, and able to burn
## away (30 November, Gary: "Shadow hunters form looks weird before he
## disappears". Until then the hooded figure burned in a shader of its own,
## WhiteSky.burn_shader, swapped in for this one as the burning began: its
## robe stopped streaming, lost its weave and its sheen, went flat grey, and
## the burning edge was a band of white blots a third of its height that
## the glow blew out to one bright lump.) Now the burning is part of the
## cloth it wears: nothing changes as it starts.
##   burn       0 whole .. 1 gone
##   burn_o, burn_axis, burn_len   it burns along burn_axis (a way in the
##              world) from burn_o, over burn_len m: from the hem up, or
##              from its trailing tatters forward on the wind
##   burn_col   the light along the burning edge; ember_col the specks left
##              glowing in the char behind it
## Behind the edge (already burned): nothing. At it: a thin ragged line of
## light, as paper burns. Ahead of it, a hand's breadth: the cloth charred
## black, a few embers in it. And the inside of the robe, seen through
## where it has burned away, is dark: there's nothing in it.
static func cloak_code() -> String:
	var c := WEATHER.replace("render_mode specular_schlick_ggx;", "render_mode specular_schlick_ggx, cull_disabled;")
	var at := c.find("float h2(vec2 p)")
	var v_end := c.find("}\nvoid fragment() {")
	var f_end := c.rfind("}")
	if at < 0 or v_end < 0 or f_end < v_end:
		push_error("ShardSet.cloak_code: WEATHER has changed shape; the cloak can't burn")
		return c
	var burn_frag := """	// (6 December: darker for its end, so the light from behind it is an edge
	// on a black shape, not a silver one: WhiteSky's FIN_SHADE)
	ALBEDO *= shade_k;
	if (burn > 0.0) {
		float along = clamp(dot(burn_wpos - burn_o, burn_axis) / max(burn_len, 0.01), 0.0, 1.0);
		float bn = bn3(burn_wpos * 6.0) * 0.5 + bn3(burn_wpos * 17.0) * 0.3 + bn3(burn_wpos * 41.0) * 0.2;
		float bd = along * 0.8 + bn * 0.2 - (burn * 1.34 - 0.16);
		if (bd < 0.0) { discard; }
		float edge = 1.0 - smoothstep(0.0, 0.02, bd);
		float charred = 1.0 - smoothstep(0.015, 0.2, bd);
		float ember = step(0.8, bn3(burn_wpos * 64.0)) * charred * charred * (0.6 + 0.4 * sin(TIME * 9.0 + burn_wpos.x * 31.0 + burn_wpos.y * 17.0));
		ALBEDO = mix(ALBEDO, vec3(0.012, 0.011, 0.012), charred * 0.92);
		METALLIC *= 1.0 - charred;
		ROUGHNESS = mix(ROUGHNESS, 0.96, charred);
		// (its own inside: empty and dark)
		if (!FRONT_FACING) { ALBEDO *= 0.22; }
		EMISSION = burn_col * (edge * edge * burn_glow) + ember_col * (ember * burn_glow * 0.45);
	}
"""
	c = c.substr(0, f_end) + burn_frag + c.substr(f_end)
	c = c.substr(0, v_end) + SLEEVE_HANG + "\tburn_wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;\n" + c.substr(v_end)
	var burn_head := """uniform float burn = 0.0;
uniform float shade_k = 1.0;
uniform vec3 burn_o = vec3(0.0);
uniform vec3 burn_axis = vec3(0.0, 1.0, 0.0);
uniform float burn_len = 2.6;
uniform float burn_glow = 3.0;
uniform vec3 burn_col : source_color = vec3(1.0, 0.93, 0.78);
uniform vec3 ember_col : source_color = vec3(1.0, 0.45, 0.14);
varying vec3 burn_wpos;
float bh3(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float bn3(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	float a = mix(mix(bh3(i), bh3(i + vec3(1, 0, 0)), f.x), mix(bh3(i + vec3(0, 1, 0)), bh3(i + vec3(1, 1, 0)), f.x), f.y);
	float b = mix(mix(bh3(i + vec3(0, 0, 1)), bh3(i + vec3(1, 0, 1)), f.x), mix(bh3(i + vec3(0, 1, 1)), bh3(i + vec3(1, 1, 1)), f.x), f.y);
	return mix(a, b, f.z);
}
"""
	return c.substr(0, at) + burn_head + c.substr(at)


## A sleeve's hang (30 November, evening, Gary: "Shard hunter arms are still
## weird and deformed": tools/hunter_arms.py gives the hooded figure sleeves,
## and marks each corner of them with how far it hangs, UV2.x, in metres).
## What's marked falls straight down by that much whichever way its arm is
## held, the underside of the sleeve all of it, its sides a third, its top
## not at all: an arm held out has a deep sleeve hanging under it, an arm at
## its side has its cuff down over its hand. The wind takes the hanging part
## a little (wind_k). Nothing else in a model is marked.
const SLEEVE_HANG := """	if (UV2.x > 0.0005) {
		vec3 up_m = normalize(vec3(0.0, 1.0, 0.0) * mat3(MODEL_MATRIX));
		float under = pow(0.5 - 0.5 * dot(normalize(NORMAL), up_m), 1.4);
		vec3 wind_m = normalize(wind_dir * mat3(MODEL_MATRIX) + vec3(0.00001));
		float sway = sin(TIME * 2.3 + VERTEX.y * 9.0 + UV2.x * 14.0) * 0.5 + sin(TIME * 3.7 + VERTEX.x * 11.0) * 0.5;
		VERTEX -= up_m * UV2.x * under;
		VERTEX += wind_m * UV2.x * under * (0.08 + 0.24 * wind_k) * (1.0 + 0.5 * sway);
	}
"""

static var _weather_meshes := {}
static var _weather_sh: Shader
## The cloak's own (29 November, Gary: the hooded figure's "model looks
## broken with holes in it"): its robe, hood and tatters are open sheets of
## cloth, one face thick (9,549 open edges where Bram has 46), and drawn one
## side only every sheet seen from behind was a hole: the inside of the
## hood and the robe's hem, the backs of its tatters as the wind turned them.
## Drawn both sides (the side seen from behind lit as its own side).
static var _weather_sh_cloak: Shader


## `cloak` (18 November, Gary's yes: the hooded figure's "cloak moving in
## the wind on the rim"): a figure in a robe to the ground, not a coat to the
## knee. All of it under the shoulders that stands clear of the legs and the
## body takes the wind, more the lower it hangs, and it streams further
## ("reach_k"): a long cloak in a storm, seen from the bowl's floor.
static func weather(model: Node3D, cloak := false) -> ShaderMaterial:
	if model == null:
		return null
	var sk := model.find_child("Skeleton3D", true, false) as Skeleton3D
	var found := model.find_children("*", "MeshInstance3D", true, false)
	if sk == null or found.size() != 1:
		return null
	var mi := found[0] as MeshInstance3D
	if mi.mesh == null or mi.skin == null or mi.mesh.get_surface_count() != 1:
		return null
	# (18 November: what it's painted with, from the model's own material or
	# from the people's shader it's been dressed in since it got a normal map)
	var worn := mi.get_active_material(0)
	var alb: Texture2D = null
	var mr: Texture2D = null
	var nrm: Texture2D = null
	var metal := 1.0
	var rough := 1.0
	var nrm_k := 0.0
	if worn is StandardMaterial3D:
		var src := worn as StandardMaterial3D
		alb = src.albedo_texture
		mr = src.roughness_texture if src.roughness_texture != null else src.metallic_texture
		metal = src.metallic
		rough = src.roughness
		if src.normal_enabled and src.normal_texture != null:
			nrm = src.normal_texture
			nrm_k = src.normal_scale
	elif worn is ShaderMaterial and (worn as ShaderMaterial).get_shader_parameter("albedo_tex") is Texture2D:
		var sm := worn as ShaderMaterial
		alb = sm.get_shader_parameter("albedo_tex")
		mr = sm.get_shader_parameter("mr_tex") as Texture2D
		nrm = sm.get_shader_parameter("normal_tex") as Texture2D
		var v: Variant = sm.get_shader_parameter("metallic_k")
		metal = float(v) if v != null else 1.0
		v = sm.get_shader_parameter("roughness_k")
		rough = float(v) if v != null else 1.0
		v = sm.get_shader_parameter("normal_strength")
		nrm_k = (float(v) if v != null else 1.0) if nrm != null else 0.0
	if alb == null:
		return null
	var key := (mi.mesh.resource_path if mi.mesh.resource_path != "" else str(mi.mesh.get_instance_id())) + (":cloak" if cloak else "")
	if not _weather_meshes.has(key):
		_weather_meshes[key] = _weather_mesh(mi, sk, cloak)
	var mesh := _weather_meshes[key] as ArrayMesh
	if mesh == null:
		return null
	if _weather_sh == null:
		_weather_sh = Shader.new()
		_weather_sh.code = WEATHER
	if cloak and _weather_sh_cloak == null:
		_weather_sh_cloak = Shader.new()
		_weather_sh_cloak.code = cloak_code()
	var m := ShaderMaterial.new()
	m.shader = _weather_sh_cloak if cloak else _weather_sh
	m.set_shader_parameter("albedo_tex", alb)
	m.set_shader_parameter("mr_tex", mr)
	m.set_shader_parameter("metallic_k", metal)
	m.set_shader_parameter("roughness_k", rough)
	if nrm != null:
		m.set_shader_parameter("normal_tex", nrm)
		m.set_shader_parameter("normal_k", nrm_k)
	m.set_shader_parameter("wind_dir", Vector3(WIND.x, 0.0, WIND.z).normalized())
	if cloak:
		m.set_shader_parameter("reach_k", CLOAK_REACH)
		m.set_shader_parameter("billow_k", 1.0)
	mi.mesh = mesh
	mi.set_surface_override_material(0, m)
	return m


## The model's mesh again, with where the wind takes hold painted into its
## vertex colours (weather(), above). Everything is measured on the model at
## rest, in the mesh's own frame, from where its skin says the bones are.
## How much further a cloak streams than a coat's skirt (WEATHER's reach_k).
const CLOAK_REACH := 3.4

## (6 December, the critic's sign-off pass: in the close of him with the
## child, the snow on his shoulder ended in square teeth.) The snow's big
## patches came from a noise over his texture's map (WEATHER's grain, at
## UV x 110), and his coat's map is cut into pieces: where two pieces meet
## on the cloth the noise jumps, and the snow's edge with it, in straight
## steps. The patches are measured on him at rest now, in metres (the same
## point on both sides of a seam has the same value), and laid into how
## much he faces the sky; the map's noise is kept only for the fine grain,
## and at a third of its old weight. SNOW_PATCH_K: how far it moves the edge.
const SNOW_PATCH_K := 0.22
static var _patch_noise: FastNoiseLite

static func _snow_patch() -> FastNoiseLite:
	if _patch_noise == null:
		_patch_noise = FastNoiseLite.new()
		_patch_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		_patch_noise.seed = 2006
		_patch_noise.frequency = 11.0   # (patches a hand's breadth across, as the old ones were on his shoulder)
		_patch_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
		_patch_noise.fractal_octaves = 3
		_patch_noise.fractal_lacunarity = 2.6
		_patch_noise.fractal_gain = 0.45
	return _patch_noise

static func _weather_mesh(mi: MeshInstance3D, sk: Skeleton3D, cloak := false) -> ArrayMesh:
	var src := mi.mesh as ArrayMesh
	if src == null:
		return null
	var arr := src.surface_get_arrays(0)
	var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	if arr[Mesh.ARRAY_BONES] == null or arr[Mesh.ARRAY_WEIGHTS] == null or vs.is_empty():
		return null
	var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
	var wts: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
	var per := bones.size() / vs.size()
	# the skin's bones: each one's name, and where it is at rest
	var skin := mi.skin
	var names := PackedStringArray()
	var at := {}
	for i in skin.get_bind_count():
		var nm := String(skin.get_bind_name(i))
		if nm == "":
			var bi := skin.get_bind_bone(i)
			nm = sk.get_bone_name(bi) if bi >= 0 and bi < sk.get_bone_count() else ""
		names.append(nm)
		at[nm] = skin.get_bind_pose(i).affine_inverse().origin
	for need in ["LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot", "Head"]:
		if not at.has(need):
			return null
	var hip_y: float = ((at["LeftUpLeg"] as Vector3).y + (at["RightUpLeg"] as Vector3).y) * 0.5
	var knee_y: float = ((at["LeftLeg"] as Vector3).y + (at["RightLeg"] as Vector3).y) * 0.5
	var legs := [[at["LeftUpLeg"], at["LeftLeg"]], [at["LeftLeg"], at["LeftFoot"]], [at["RightUpLeg"], at["RightLeg"]], [at["RightLeg"], at["RightFoot"]]]
	var head: Vector3 = at["Head"]
	var crown: Vector3 = at.get("HeadTop_End", head + Vector3(0, 0.24, 0))
	var skull := (head + crown) * 0.5
	# which of the skin's bones are an arm's or a hand's, and which the head's
	var arm := PackedByteArray()
	var of_head := PackedByteArray()
	for nm in names:
		arm.append(1 if (nm.contains("Arm") or nm.contains("Hand") or nm.contains("Shoulder")) else 0)
		of_head.append(1 if nm.begins_with("Head") else 0)
	var hem_y := knee_y - 0.095            # under this it's his boots
	var belt_y := hip_y + 0.02
	var tail_lo := head.y - 0.08           # the hair tied back: behind the skull, this band
	var tail_hi := skull.y
	var nrm: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
	# (the model faces +z: his back is -z; and where his shoulders are)
	var lean_up := Vector3(0.0, 1.0, -0.62).normalized()
	var yoke_y: float = (at["LeftArm"] as Vector3).y if at.has("LeftArm") else head.y - 0.2
	var cols := PackedColorArray()
	cols.resize(vs.size())
	for i in vs.size():
		var p := vs[i]
		# the bone that moves it most
		var top := 0
		var top_w := -1.0
		for k in per:
			var wk := wts[i * per + k]
			if wk > top_w:
				top_w = wk
				top = bones[i * per + k]
		var skirt := 0.0
		var hair := 0.0
		if top >= 0 and top < arm.size():
			if cloak:
				# a robe: under the shoulders, not an arm's or the head's, and
				# clear of the legs (below the belt) or of the body's middle
				# (above it); more the lower it hangs
				if arm[top] == 0 and of_head[top] == 0 and p.y < yoke_y - 0.05:
					var d := INF
					for sg in legs:
						var a: Vector3 = sg[0]
						var ab: Vector3 = (sg[1] as Vector3) - a
						var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1e-9), 0.0, 1.0)
						d = minf(d, p.distance_to(a + ab * t))
					var clear := smoothstep(0.1, 0.2, d) if p.y < belt_y else smoothstep(0.17, 0.3, Vector2(p.x, p.z).length())
					skirt = pow(clampf((yoke_y - 0.05 - p.y) / maxf(0.1, yoke_y - 0.05), 0.0, 1.0), 1.4) * clear
			elif p.y >= hem_y and p.y < belt_y and arm[top] == 0 and absf(p.x) < 0.36:
				var d := INF
				for sg in legs:
					var a: Vector3 = sg[0]
					var ab: Vector3 = (sg[1] as Vector3) - a
					var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1e-9), 0.0, 1.0)
					d = minf(d, p.distance_to(a + ab * t))
				skirt = (1.0 - smoothstep(knee_y + 0.03, belt_y, p.y)) * smoothstep(0.105, 0.15, d)
			elif of_head[top] == 1 and p.y > tail_lo and p.y < tail_hi:
				hair = smoothstep(skull.z - 0.125, skull.z - 0.18, p.z)
		# how squarely it faces the sky as he stands; and across his shoulder
		# blades, how it faces the sky of a man walking bent into the wind
		# (stood bolt upright only a ridge along each shoulder caught any).
		# Less on his head: a dusting in his hair, not a cap of it.
		var sky := 0.0
		if i < nrm.size():
			sky = clampf(nrm[i].y, 0.0, 1.0)
			var bent := clampf(nrm[i].dot(lean_up), 0.0, 1.0) * smoothstep(yoke_y - 0.24, yoke_y - 0.04, p.y)
			sky = maxf(sky, bent)
		if top >= 0 and top < of_head.size() and of_head[top] == 1:
			sky *= 0.72
		# (6 December) the snow's patches, from where the point is on him
		# at rest rather than from his texture's map (SNOW_PATCH: WEATHER)
		if sky > 0.0:
			sky = clampf(sky + _snow_patch().get_noise_3dv(p) * SNOW_PATCH_K, 0.0, 1.0)
		cols[i] = Color(skirt, hair, atan2(p.x, p.z) / TAU + 0.5, sky)
	arr[Mesh.ARRAY_COLOR] = cols
	var out := ArrayMesh.new()
	var flags: int = src.surface_get_format(0) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, flags)
	return out


## The haze's colour at night, and with the sky open; and what the great
## shards on the horizon stand in (the far haze, lit: lighter than the near).
const HAZE_NIGHT := Color(0.055, 0.07, 0.125)
const HAZE_TORN := Color(0.12, 0.12, 0.22)
const FAR_NIGHT := Color(0.11, 0.14, 0.23)
const FAR_TORN := Color(0.25, 0.26, 0.44)


## His footprints (and anyone's): a pool of prints laid on the snow where a
## foot comes down, each darkening the snow under it (pressed snow, in
## shadow), fading as the wind fills it. Nothing is made after the pool is.
class Prints:
	extends Node3D

	const MOST := 60
	const SIZE := Vector2(0.17, 0.36)
	var life := 30.0
	var _pool: Array = []
	var _next := 0
	var _mat: ShaderMaterial
	var _now := 0.0

	func _ready() -> void:
		var sh := Shader.new()
		sh.code = ShardSet.PRINT
		_mat = ShaderMaterial.new()
		_mat.shader = sh
		_mat.set_shader_parameter("life", life)
		var q := QuadMesh.new()
		q.size = SIZE
		q.orientation = PlaneMesh.FACE_Y
		for i in MOST:
			var mi := MeshInstance3D.new()
			mi.mesh = q
			mi.material_override = _mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.set_instance_shader_parameter("born", -1000.0)
			mi.position = Vector3(0, -50, 0)
			add_child(mi)
			_pool.append(mi)

	func _process(delta: float) -> void:
		_now += delta
		_mat.set_shader_parameter("now", _now)

	## A foot down at `at` on ground whose normal is `nrm`, the toe along `dir`.
	func step(at: Vector3, nrm: Vector3, dir: Vector3) -> void:
		dir.y = 0.0
		if dir.length() < 0.01 or _pool.is_empty():
			return
		var mi: MeshInstance3D = _pool[_next]
		_next = (_next + 1) % _pool.size()
		var up := nrm.normalized()
		var fwd := (dir - up * dir.dot(up)).normalized()
		var side := up.cross(fwd).normalized()
		# (the quad lies in x, z: its length, z, along the foot)
		mi.global_transform = Transform3D(Basis(side, up, fwd), at + up * 0.025)
		mi.set_instance_shader_parameter("born", _now)

	func clear() -> void:
		for mi in _pool:
			(mi as MeshInstance3D).set_instance_shader_parameter("born", -1000.0)

	## Prints that stay `secs` from here on (the walk out of the crater: the
	## one line of them is there to the end).
	func long_lived(secs: float) -> void:
		life = secs
		if _mat != null:
			_mat.set_shader_parameter("life", secs)


## A bolt of lightning out of the torn sky, a long way off: `a` in the sky to
## `b` on the ground, jagged by its length, with a fork or two, struck twice
## (bright, gone, bright again, fading) over `secs`; facing `cam`.
class SkyBolt:
	extends MeshInstance3D
	var a := Vector3.ZERO
	var b := Vector3.ZERO
	var col := Color(0.8, 0.8, 1.0)
	var width := 0.7
	var secs := 0.5
	var cam: Camera3D
	var _lines: Array = []   # each a list of points
	var _el := 0.0

	func _ready() -> void:
		mesh = ImmediateMesh.new()
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.vertex_color_use_as_albedo = true
		m.disable_fog = true
		material_override = m
		cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		extra_cull_margin = 200.0
		_lines.append(_jag(a, b, 14))
		var main: Array = _lines[0]
		for k in 2:
			var from: Vector3 = main[randi_range(4, 9)]
			var d := (b - a) * randf_range(0.18, 0.3)
			var out := d.cross(Vector3(randf_range(-1, 1), 0.2, randf_range(-1, 1))).normalized() * d.length() * 0.7
			_lines.append(_jag(from, from + d + out, 6))

	func _jag(from: Vector3, to: Vector3, n: int) -> Array:
		var pts := [from]
		var d := to - from
		var side := d.cross(Vector3.UP)
		if side.length() < 0.01:
			side = d.cross(Vector3.RIGHT)
		side = side.normalized()
		var up := side.cross(d).normalized()
		var amp := d.length() * 0.055
		for i in range(1, n):
			var k := float(i) / n
			pts.append(from + d * k + side * randf_range(-amp, amp) + up * randf_range(-amp, amp))
		pts.append(to)
		return pts

	func _process(delta: float) -> void:
		_el += delta
		var t := _el / maxf(0.05, secs)
		if t >= 1.0:
			queue_free()
			return
		# struck, gone, struck again, dying away
		var al := 1.0 if t < 0.16 else (0.12 if t < 0.3 else (1.0 - (t - 0.3) / 0.7) * 0.9)
		var im := mesh as ImmediateMesh
		im.clear_surfaces()
		if cam == null or not is_instance_valid(cam):
			return
		for li in _lines.size():
			var pts: Array = _lines[li]
			var wk := 1.0 if li == 0 else 0.45
			for layer in [[width * 3.2 * wk, Color(col, 0.3 * al)], [width * wk, Color(col, 0.9 * al)], [width * 0.34 * wk, Color(1, 1, 1, al)]]:
				var w: float = layer[0]
				var c: Color = layer[1]
				im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
				for i in pts.size():
					var p: Vector3 = pts[i]
					var dir: Vector3 = ((pts[mini(i + 1, pts.size() - 1)] as Vector3) - (pts[maxi(i - 1, 0)] as Vector3)).normalized()
					var to_cam := (cam.global_position - p).normalized()
					var sd := dir.cross(to_cam).normalized() * w * 0.5
					im.surface_set_color(c)
					im.surface_add_vertex(p + sd)
					im.surface_set_color(c)
					im.surface_add_vertex(p - sd)
				im.surface_end()


## The picture's edges flared in a colour for a moment (wash's material: "col",
## "k"): a blow's flash, lightning.
static func wash() -> ColorRect:
	var r := ColorRect.new()
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = WASH
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("k", 0.0)
	r.material = m
	return r


# ================================================================ shaders ===

## The snow (ground_material). The drifts' shape in the light comes from the
## texture's heights (broad drifts, and the ridged noise stretched along the
## wind: sastrugi), taken as a slope across three readings; over it snow
## snakes along the wind (two layers of the ridges sliding past each other),
## and glints come and go with the camera. In the crater: black glass.
const GROUND := """
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
uniform sampler2D drift : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 crater = vec3(0.0, 0.0, -30.0);
uniform float crater_r = 7.0;
// (the bowl's black glass, 6 December: how flat, how much of the grain in its colour, how rough, how much it shines)
uniform float glass_flat = 1.0;
uniform float glass_grain = 0.2;
uniform float glass_rough = 0.09;
uniform float glass_spec = 0.18;
// (where the glass meets the snow, 6 December: wavy as melted glass, on a
// slow noise metres across, between glass_out and glass_in of the crater's
// radius. glass_wavy 0 is the edge as it was, broken by the fine grain:
// at a hand's breadth that salted the bowl's walls with flecks of snow and
// glass, the critic's "pocked grey gravel")
uniform float glass_wavy = 1.0;
uniform float glass_out = 0.88;
uniform float glass_in = 0.8;
// (how far the slow noise moves the edge in and out, m: at 1.4, seen from
// the bowl's floor at eye level, the snow's edge hung there like a cloud)
uniform float glass_wobble = 0.8;
// (the dawn caught in the glass from first light on; more of it up the
// bowl's sides, dawn_rim, as a slope of glass facing the sky shows more)
uniform vec3 dawn_glass : source_color = vec3(0.0);
uniform float dawn_rim = 0.7;
uniform float glow = 0.6;
uniform vec2 wind = vec2(-0.96, 0.28);
uniform vec4 ring = vec4(0.0, 0.0, 1.0, 0.0);
uniform vec2 ring_from = vec2(0.0, 1.0);
uniform float ring_sweep = 1.0;
uniform vec3 ring_col : source_color = vec3(0.78, 0.84, 1.0);
uniform float blow = 1.0;
uniform float sparkle = 0.35;
uniform float relief = 0.5;
uniform float tone = 1.0;
// (29 November, Gary: "Can we make the shard lands look more real or better
// graphics"): wind ripples on the crust (ripple), less of the fine grain in
// the light (grain, 1.0 until then), and the light coming through the snow's
// crests where it's lit from behind (glow_through)
uniform float ripple = 1.0;
uniform float grain = 0.3;
uniform float glow_through = 1.0;
varying vec3 wp;
varying vec3 wn0;
// (29 November) how much of a fresh drift this is: the drifts at the
// crystals' feet (WhiteSky._drifts_and_spindrift) carry it in their vertex
// colour's alpha (1 - it); everything else has none (white), so none. A
// drift is smooth, wind-packed and bright, without the field's ripples.
varying float fresh;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn0 = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	fresh = clamp(1.0 - COLOR.a, 0.0, 1.0);
	// (30 November) a drift's light goes softly round it, as deep snow's
	// does, not dark on the side away from the light like a rock
	wn0 = normalize(mix(wn0, vec3(0.0, 1.0, 0.0), fresh * 0.45));
}
float hgt(vec2 p, vec2 a) {
	return texture(drift, p * 0.023).r * 0.55 + texture(drift, vec2(a.x * 0.011, a.y * 0.052)).b * 0.42;
}
void fragment() {
	vec2 p = wp.xz;
	vec2 across = vec2(-wind.y, wind.x);
	vec2 a = vec2(dot(p, wind), dot(p, across));
	float e = 0.3;
	float h0 = hgt(p, a);
	float hx = (hgt(p + vec2(e, 0.0), a + vec2(wind.x, across.x) * e) - h0) / e;
	float hz = (hgt(p + vec2(0.0, e), a + vec2(wind.y, across.y) * e) - h0) / e;
	float fine = texture(drift, p * 0.37).g;
	float fx = texture(drift, (p + vec2(0.05, 0.0)) * 0.37).g - fine;
	float fz = texture(drift, (p + vec2(0.0, 0.05)) * 0.37).g - fine;
	// snow snaking over it on the wind
	float t = TIME * blow;
	float s1 = texture(drift, vec2(a.x * 0.043 - t * 0.09, a.y * 0.19 + 0.13)).b;
	float s2 = texture(drift, vec2(a.x * 0.017 - t * 0.05, a.y * 0.07 + 0.61)).r;
	float sd = smoothstep(0.52, 0.9, s1 * 0.6 + s2 * 0.62) * clamp(blow, 0.0, 1.4);
	// the bowl: black glass, fused by the fall, snow only at its edges
	float inner = 0.0;
	float d = 0.0;
	if (crater_r > 0.0) {
		d = length(p - crater.xz);
		float slow = texture(drift, p * 0.045).r * 0.65 + texture(drift, p * 0.11).g * 0.35;
		float wavy = smoothstep(crater_r * glass_out, crater_r * glass_in, d + (slow - 0.5) * glass_wobble);
		float salted = smoothstep(crater_r * 0.98, crater_r * 0.55, d + (fine - 0.5) * 1.6);
		inner = mix(salted, wavy, glass_wavy);
	}
	// wind ripples: fine parallel ridges across the wind, wandering, fading
	// in and out over the field as real ones do (sastrugi), lying in the
	// troughs of the drifts more than on their crests
	float rph = a.x * 14.0 + texture(drift, p * 0.06).r * 12.0;
	float rk = ripple * smoothstep(0.35, 0.75, texture(drift, p * 0.031 + vec2(0.37, 0.11)).g) * (1.0 - smoothstep(0.55, 0.95, h0)) * (1.0 - inner) * (1.0 - fresh);
	float rs = cos(rph) * 0.5 + 0.5;
	vec2 rgrad = wind * (-sin(rph)) * 0.22 * rk;
	// (and smoother down the crater's walls: lit low across by the child's
	// light, the drifts' grain stood out on them as a blotched crust)
	float bowl = crater_r > 0.0 ? 1.0 - smoothstep(crater_r * 0.9, crater_r * 1.7, d) : 0.0;
	vec3 n = normalize(wn0 + vec3(-hx * relief - fx * 0.18 * grain - rgrad.x, 0.0, -hz * relief - fz * 0.18 * grain - rgrad.y) * (1.0 - sd * 0.6) * (1.0 - inner * glass_flat) * (1.0 - bowl * 0.7) * (1.0 - fresh * 0.75));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float crest = smoothstep(0.3, 0.7, h0 / 1.05);
	vec3 snow = mix(vec3(0.6, 0.67, 0.83), vec3(0.92, 0.94, 0.985), crest * 0.75 + fine * 0.25 * grain + 0.25 * (1.0 - grain) * 0.5);
	// (the ridges' lee a touch bluer: packed snow in its own shade)
	snow *= mix(vec3(1.0), vec3(0.9, 0.94, 1.0), (1.0 - rs) * rk * 0.6);
	snow = mix(snow, vec3(0.96, 0.97, 1.0), sd * 0.55) * tone;
	snow = mix(snow, vec3(0.97, 0.98, 1.0) * tone, fresh * 0.6);
	// the light through the snow where it's lit from behind it: a cold glow
	// in the crests and the wind's edges, as snow is a little clear
	BACKLIGHT = vec3(0.28, 0.4, 0.62) * glow_through * (0.35 + 0.65 * crest) * (1.0 - inner);
	// (dark: lit from a metre or two off by the child's own light, anything
	// paler went grey-white and the bowl was a white dish)
	// (6 December, the critic's sign-off review, 6: it read as pocked grey
	// gravel, a quarry, not a place where something fell and melted the
	// ground. Darker, all but even, its grain gone flat (glass_flat), and a
	// little glossier, to catch the torn sky and the child's glow without
	// being the white sheet of 14 November: glass_rough, glass_spec. The
	// moon's shine on it at 0.2 rough was a pale sheet across the floor with
	// a straight edge where the rim's shadow cut it, the critic's "pale
	// sheet" (found taking the lights away one at a time: the moon's shine
	// alone). Polished, the moon's shine is a small point and the floor
	// dark round it: at 0.05 the point was a bright white ball by his knee,
	// a second light in the bowl, so 0.09 and a little less shine, 0.18.)
	vec3 glass = mix(vec3(0.012, 0.015, 0.026), vec3(0.05, 0.06, 0.09), fine * glass_grain);
	ALBEDO = mix(snow, glass, inner);
	// (and not much of a mirror: it showed the whole torn sky back as a
	// white sheet across the floor)
	ROUGHNESS = mix(mix(0.74, 0.9, sd), glass_rough, inner);
	SPECULAR = mix(0.4, glass_spec, inner);
	// glints: one texel in a hundred, each lit only from some ways of looking
	float spk = texture(drift, p * 0.33).a;
	vec3 vw = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	float tw = fract(spk * 43.0 + dot(vw, vec3(7.1, 3.3, 5.7)) * 2.5);
	// (29 November: fewer and sharper, points of light rather than a speckle
	// over the whole slope; spk * smoothstep(0.62, 1, tw) until then)
	vec3 em = vec3(0.7, 0.82, 1.0) * pow(spk, 2.6) * smoothstep(0.78, 1.0, tw) * sparkle * 2.2 * (1.0 - inner) * (1.0 - sd);
	// the light at the bottom of the bowl: a pool of it under the child (it
	// lay bright three metres out, and every close shot in the bowl had a
	// white floor behind it)
	em += vec3(0.85, 0.9, 1.0) * glow * inner * exp(-d * 1.8) * 1.4;
	em += dawn_glass * inner * (1.0 + dawn_rim * smoothstep(crater_r * 0.3, crater_r * 0.85, d));
	// a Circle drawn on it in light (ring: where, how wide, how lit), lying
	// on the snow and the glass as they lie; drawn round from ring_from both
	// ways as ring_sweep goes 0 to 1
	if (ring.w > 0.001) {
		vec2 rp = p - ring.xy;
		float rd = length(rp);
		float off = abs(rd - ring.z);
		float line = exp(-off * off / 0.0032);
		float halo = exp(-off / 0.4) * 0.1;
		float round_it = acos(clamp(dot(rp / max(rd, 0.0001), ring_from), -1.0, 1.0)) / 3.14159;
		float drawn = 1.0 - smoothstep(ring_sweep - 0.04, ring_sweep, round_it);
		float runes = 0.86 + 0.14 * sin(atan(rp.y, rp.x) * 30.0 + TIME * 1.1);
		// (and where it's being drawn, a bright head on the line)
		float head = exp(-abs(round_it - ring_sweep) / 0.02) * step(ring_sweep, 0.995);
		em += ring_col * (line * (0.95 * runes + head * 2.2) + halo) * drawn * ring.w;
	}
	EMISSION = em;
}
"""


## The far shards (far_range): dark glass in the night's own colour, each
## facet its own shade, a faint rim; `lit` brings the tear's light onto the
## faces turned towards `lit_dir` and along their edges; low down and far
## off they go into the haze.
const RANGE := """
shader_type spatial;
render_mode unshaded, fog_disabled, cull_back, shadows_disabled;
uniform vec3 night : source_color = vec3(0.06, 0.085, 0.16);
uniform vec3 haze : source_color = vec3(0.11, 0.14, 0.23);
uniform vec3 lit_col : source_color = vec3(0.6, 0.56, 1.0);
uniform vec3 lit_dir = vec3(0.03, 0.6, -0.8);
uniform float lit = 0.0;
uniform float haze_top = 26.0;
varying vec3 wp;
varying vec3 wn;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	vec3 n = normalize(wn);
	vec3 vw = normalize(CAMERA_POSITION_WORLD - wp);
	float fres = pow(1.0 - clamp(dot(n, vw), 0.0, 1.0), 2.5);
	float facing = clamp(dot(n, normalize(lit_dir)) * 0.5 + 0.5, 0.0, 1.0);
	vec3 c = night * (0.6 + 0.9 * facing) + vec3(0.2, 0.34, 0.62) * fres * 0.05;
	// the tear's light: on the faces turned to it, along the facets' edges
	// (UV2.y: 1 across a face, 0 at the point; UV.x across it) and at the rim
	float half_w = 0.5 * max(UV2.y, 0.001);
	float edge = 1.0 - smoothstep(0.0, 0.035, min(half_w - abs(UV.x - 0.5), 0.5) / max(UV2.y, 0.05));
	c += lit_col * (pow(facing, 2.5) * 0.3 + fres * 0.2 + edge * 0.16) * lit;
	float low = exp(-max(wp.y - 8.0, 0.0) / haze_top);
	float far = clamp(length(wp.xz - CAMERA_POSITION_WORLD.xz) / 300.0, 0.0, 1.0);
	ALBEDO = mix(c, haze, clamp(low * 0.9 + far * 0.45, 0.0, 0.97));
}
"""


## A particle drawn as a streak along its own y (the way it's going).
const STREAK := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, skip_vertex_transform;
uniform sampler2D tex : source_color, repeat_disable, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(0.92, 0.95, 1.0, 0.8);
// (3 December, Gary's yes to the story critic's 9: a flake passing within a
// hand's breadth of the lens filled the picture as a flat white disc, in
// the duel's low shots and the close ones of the child's bundle. Gone
// under near_fade.x m from the camera, whole by near_fade.y.)
uniform vec2 near_fade = vec2(0.5, 1.8);
varying float cam_d;
void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz;
	vec3 up = MODEL_MATRIX[1].xyz;
	float s = length(up);
	up /= max(s, 0.0001);
	cam_d = length(CAMERA_POSITION_WORLD - c);
	vec3 to_cam = normalize(CAMERA_POSITION_WORLD - c);
	vec3 side = cross(up, to_cam);
	float sl = length(side);
	side = sl > 0.001 ? side / sl : vec3(1.0, 0.0, 0.0);
	vec3 w = c + (side * VERTEX.x + up * VERTEX.y) * s;
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	NORMAL = (VIEW_MATRIX * vec4(to_cam, 0.0)).xyz;
}
void fragment() {
	ALBEDO = tint.rgb * COLOR.rgb;
	ALPHA = texture(tex, UV).a * tint.a * COLOR.a * smoothstep(near_fade.x, near_fade.y, cam_d);
}
"""


## A column of light (shaft): bright up its middle, fading to its sides and
## up its height, drifting a little.
const SHAFT := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform vec4 col : source_color = vec4(0.5, 0.6, 1.0, 1.0);
uniform float k = 1.0;
void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz;
	vec3 to_cam = CAMERA_POSITION_WORLD - c;
	to_cam.y = 0.0;
	to_cam = normalize(to_cam + vec3(0.0001, 0.0, 0.0));
	vec3 side = cross(vec3(0.0, 1.0, 0.0), to_cam);
	vec3 w = c + side * VERTEX.x + vec3(0.0, 1.0, 0.0) * VERTEX.y;
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
}
void fragment() {
	// (14 November, later: kept inside the sheet. Along the sheet's own edge
	// the picture's edge-smoothing works a pixel out from just outside it,
	// where 1 - y was under nothing and its power wasn't a number: a pixel
	// that isn't a number is black, and the glow spreads it. One showed now
	// and then on the line of the halo's top; with four samples a pixel
	// (Gfx.Best) it was a row of dashes with the glow blown out round each.)
	float x = min(abs(UV.x - 0.5) * 2.0, 1.0);
	float y = clamp(1.0 - UV.y, 0.0, 1.0);
	float body = exp(-x * x * 14.0) + exp(-x * x * 3.0) * 0.3;
	float up = pow(1.0 - y, 1.8) * smoothstep(0.0, 0.02, y);
	float drift = 0.86 + 0.14 * sin(TIME * 1.1 + y * 17.0 + x * 3.0);
	ALBEDO = col.rgb * body * up * drift * k * (1.0 - smoothstep(0.85, 1.0, x));
}
"""


## A footprint (Prints): the snow under it darkened, in the shape of a boot's
## sole, fading with its age.
## A print darkens the snow under it. (4 December: it was a multiply blend,
## white round the print; the phone's and the web's renderer scales colour
## down in its buffer, so the white multiplied the snow to near black, and
## every print showed as a dark square. Now nothing round the print is drawn
## at all: only a shadow, premultiplied, that dims what's beneath.)
const PRINT := """
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
instance uniform float born = -1000.0;
uniform float now = 0.0;
uniform float life = 30.0;
uniform float depth = 0.72;
uniform vec3 tint = vec3(0.42, 0.5, 0.7);
void fragment() {
	vec2 q = (UV - 0.5) * 2.0;
	// the ball of the foot wider than the heel (the toe at UV.y 1)
	float wdt = mix(0.62, 0.92, smoothstep(-0.7, 0.5, q.y));
	float dd = length(vec2(q.x / wdt, q.y));
	float m = 1.0 - smoothstep(0.55, 1.0, dd);
	float age = clamp((now - born) / life, 0.0, 1.0);
	float k = m * (1.0 - age * age) * depth;
	ALBEDO = vec3(0.0);
	ALPHA = k * (1.0 - dot(tint, vec3(1.0 / 3.0)));
}
"""


const WASH := """
shader_type canvas_item;
render_mode blend_add;
uniform vec4 col : source_color = vec4(0.8, 0.85, 1.0, 1.0);
uniform float k = 0.0;
void fragment() {
	vec2 q = (UV - 0.5) * vec2(1.0, 0.82);
	float v = smoothstep(0.12, 0.9, length(q) * 1.5);
	COLOR = vec4(col.rgb * (0.22 + 0.78 * v) * k, 1.0);
}
"""


const VIGNETTE := """
shader_type canvas_item;
uniform float strength = 0.4;
void fragment() {
	vec2 q = (UV - 0.5) * vec2(1.0, 0.86);
	float v = smoothstep(0.38, 0.92, length(q) * 1.45);
	COLOR = vec4(0.0, 0.0, 0.02, v * strength);
}
"""

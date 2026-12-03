class_name NameSign
extends RefCounted
## Bram's name as the Last Page takes it, and the mark it leaves on him (30
## November, Gary's "1 yes 2 yes ... 5 yes" to: the Last Page held down to be
## signed, a mark of his own on Bram's hand, and one page left in the snow).
##
## - The name: "Bram" in a running hand with a line swept back under it, one
##   unbroken stroke (NAME: the points it passes through, in a box BOX wide
##   and tall, y up; a smooth curve through them, line()). draw() writes it
##   as far along its length as asked, in light, on anything that draws (the
##   Last Page's card while it's held: WhiteSky.PageSign). ink() is the same
##   stroke as a picture of where the ink is, for the page left lying in the
##   snow (leaf()).
## - The mark: a coil struck through, where his name was taken (MARK). mark()
##   lays it on the back of a figure's hand as a Decal, so it lies on the
##   skin's own shape and takes the light the skin takes: `ember` 1 is fresh,
##   glowing like a coal .. 0 the dark mark it is for the rest of his life.
##   Bram as he is twenty years on wears it wherever he's made
##   (Figure3D._ready). Decals are Forward+'s and Mobile's: the Mac and the
##   iPhone. (The phone link's renderer has none: no mark there.)

const BOX := Vector2(4.14, 1.5)
## (3 December, Gary, to the story critic's question whether "Bram" is the
## name he was born with, Bram later saying "My name is a lie.": "lets have
## him do a signature that doesnt give away what the name is".) A ledger
## hand's signature now, not "Bram": a tall looped first stroke, a run of
## small hurried loops no letter can be read out of, a tall downstroke, and
## the line swept back under it all, still one unbroken stroke. Wherever the
## name was shown it's this: written on the Last Page as it's held, and the
## page in his hand at first light (ink(), held()). NAME_WAS: the "Bram" it
## was (30 November).
## (3 December, the critic's third review: the opening used to read as a capital
## R, "Rner" half written, and a player called Rowan might read his own name
## in it: now a lead-in and a tall narrow loop, a flourish and no letter)
const NAME := [Vector2(0.200, 0.46), Vector2(0.360, 0.58), Vector2(0.500, 0.98), Vector2(0.580, 1.30), Vector2(0.640, 1.40), Vector2(0.680, 1.30), Vector2(0.620, 0.98), Vector2(0.540, 0.60), Vector2(0.600, 0.48), Vector2(0.760, 0.60), Vector2(0.920, 0.80),
	Vector2(1.000, 0.60), Vector2(1.050, 0.44), Vector2(1.120, 0.62), Vector2(1.200, 0.72), Vector2(1.280, 0.62),
	Vector2(1.300, 0.44), Vector2(1.380, 0.50), Vector2(1.480, 0.70), Vector2(1.420, 0.78), Vector2(1.360, 0.66),
	Vector2(1.460, 0.48), Vector2(1.560, 0.42), Vector2(1.660, 0.58), Vector2(1.740, 0.66), Vector2(1.800, 0.54),
	Vector2(1.840, 0.42), Vector2(1.920, 0.52), Vector2(2.000, 0.62), Vector2(2.060, 0.50), Vector2(2.100, 0.42),
	Vector2(2.160, 0.80), Vector2(2.220, 1.24), Vector2(2.280, 1.30), Vector2(2.300, 1.10), Vector2(2.240, 0.70),
	Vector2(2.220, 0.40), Vector2(2.320, 0.52), Vector2(2.420, 0.64), Vector2(2.500, 0.52), Vector2(2.560, 0.42),
	Vector2(2.660, 0.56), Vector2(2.700, 0.66), Vector2(2.640, 0.70), Vector2(2.600, 0.58), Vector2(2.720, 0.44),
	Vector2(2.840, 0.48), Vector2(2.960, 0.58), Vector2(3.100, 0.50), Vector2(3.300, 0.52), Vector2(3.560, 0.56),
	Vector2(3.908, 0.64), Vector2(4.004, 0.52), Vector2(3.726, 0.33), Vector2(2.958, 0.19), Vector2(1.546, 0.13),
	Vector2(0.560, 0.20), Vector2(0.238, 0.29), Vector2(0.128, 0.19), Vector2(0.270, 0.10), Vector2(0.494, 0.17)]
const NAME_WAS := [Vector2(0.292, 0.36), Vector2(0.410, 0.80), Vector2(0.542, 1.26), Vector2(0.796, 1.38), Vector2(1.000, 1.20),
	Vector2(0.808, 0.94), Vector2(0.532, 0.86), Vector2(0.868, 0.84), Vector2(1.024, 0.62), Vector2(0.780, 0.40),
	Vector2(0.452, 0.36), Vector2(0.374, 0.47), Vector2(0.668, 0.44), Vector2(0.996, 0.48), Vector2(1.216, 0.83),
	Vector2(1.266, 0.73), Vector2(1.446, 0.73), Vector2(1.454, 0.52), Vector2(1.544, 0.42), Vector2(1.714, 0.47),
	Vector2(2.000, 0.75), Vector2(1.882, 0.81), Vector2(1.714, 0.62), Vector2(1.764, 0.42), Vector2(1.940, 0.50),
	Vector2(2.074, 0.77), Vector2(2.060, 0.60), Vector2(2.068, 0.44), Vector2(2.186, 0.43), Vector2(2.372, 0.76),
	Vector2(2.510, 0.80), Vector2(2.512, 0.46), Vector2(2.608, 0.74), Vector2(2.760, 0.80), Vector2(2.762, 0.46),
	Vector2(2.858, 0.74), Vector2(3.010, 0.80), Vector2(3.024, 0.47), Vector2(3.162, 0.41), Vector2(3.540, 0.50),
	Vector2(3.908, 0.64), Vector2(4.004, 0.52), Vector2(3.726, 0.33), Vector2(2.958, 0.19), Vector2(1.546, 0.13),
	Vector2(0.560, 0.20), Vector2(0.238, 0.29), Vector2(0.128, 0.19), Vector2(0.270, 0.10), Vector2(0.494, 0.17)]
## The mark, in a box one by one: the coil, and the stroke through it.
const MARK := [
	[Vector2(0.52, 0.93), Vector2(0.24, 0.74), Vector2(0.18, 0.42), Vector2(0.42, 0.17), Vector2(0.74, 0.28), Vector2(0.82, 0.58),
		Vector2(0.62, 0.78), Vector2(0.40, 0.66), Vector2(0.40, 0.44), Vector2(0.58, 0.40), Vector2(0.66, 0.54)],
	[Vector2(0.12, 0.08), Vector2(0.50, 0.50), Vector2(0.90, 0.94)],
]
## How big the mark is on a grown man's hand (m across), how deep its Decal
## reaches (through the skin and no further: not out of his palm), and its
## colour on the skin.
const MARK_SIZE := 0.034
const MARK_DEEP := 0.03
## From the skin of his palm through to the skin on the back of his hand (m,
## a grown man's): where the Decal's middle is put, so it takes in the back
## of the hand and stops short of the palm.
const MARK_BACK := 0.03
const MARK_INK := Color(0.07, 0.045, 0.06)
const MARK_EMBER := Color(1.0, 0.5, 0.2)

static var _line := PackedVector2Array()
static var _run := PackedFloat32Array()
static var _mark_tex: ImageTexture
static var _mark_glow: ImageTexture
static var _leaf_paper: ImageTexture
static var _leaf_ink: ImageTexture
static var _held_paper: ImageTexture
static var _held_ink: ImageTexture
static var _leaf_sh: Shader


## A smooth curve through `pts` (Catmull-Rom), `per` pieces between each two.
static func _spline(pts: Array, per := 12) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := pts.size()
	for i in n - 1:
		var p0: Vector2 = pts[maxi(i - 1, 0)]
		var p1: Vector2 = pts[i]
		var p2: Vector2 = pts[i + 1]
		var p3: Vector2 = pts[mini(i + 2, n - 1)]
		for s in per:
			var t := float(s) / per
			out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t
				+ (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t * t * t))
	out.append(pts[n - 1])
	return out


## The name's stroke, in BOX (y up).
static func line() -> PackedVector2Array:
	if _line.is_empty():
		_line = _spline(NAME)
		_run = PackedFloat32Array()
		_run.append(0.0)
		var d := 0.0
		for i in range(1, _line.size()):
			d += _line[i].distance_to(_line[i - 1])
			_run.append(d)
	return _line


## Where BOX lies in `r` (fitted whole, in its middle): [its corner, the size
## of one of its units].
static func _fit(r: Rect2) -> Array:
	var sc := minf(r.size.x / BOX.x, r.size.y / BOX.y)
	return [r.position + (r.size - BOX * sc) * 0.5, sc]


## The name written as far as `k` of its length (0..1) in `r` of `ci`, from
## its _draw: a dark line under it (it's read on a pale painting), its glow,
## and the line itself in `col`, whiter the more it's `lit` (0..1). `alpha`:
## all of it. Returns where the pen is.
static func draw(ci: CanvasItem, r: Rect2, k: float, col: Color, alpha := 1.0, lit := 1.0) -> Vector2:
	var pts := line()
	var fit := _fit(r)
	var o: Vector2 = fit[0]
	var sc: float = fit[1]
	var upto := clampf(k, 0.0, 1.0) * _run[_run.size() - 1]
	var out := PackedVector2Array()
	for i in pts.size():
		if _run[i] > upto:
			if i > 0:
				var p := pts[i - 1].lerp(pts[i], (upto - _run[i - 1]) / maxf(0.0001, _run[i] - _run[i - 1]))
				out.append(o + Vector2(p.x, BOX.y - p.y) * sc)
			break
		out.append(o + Vector2(pts[i].x, BOX.y - pts[i].y) * sc)
	if out.size() < 2:
		return o + Vector2(pts[0].x, BOX.y - pts[0].y) * sc
	var w := maxf(1.5, sc * 0.05)
	ci.draw_polyline(out, Color(0.03, 0.05, 0.12, 0.5 * alpha), w * 3.4, true)
	ci.draw_polyline(out, Color(col, 0.18 * alpha * lit), w * 5.5, true)
	ci.draw_polyline(out, Color(col, 0.36 * alpha * lit), w * 2.6, true)
	ci.draw_polyline(out, Color(col.lerp(Color.WHITE, 0.55 * lit), alpha), w, true)
	return out[out.size() - 1]


## Strokes drawn into a picture of where the ink is (0..1 a pixel, `w` by
## `h`): each of `lines` a stroke in a box `box` (y up), laid in `into` (px)
## with a soft round pen `pen` px across. A stamp of the pen every half
## pixel along each: a few thousand stamps, some hundredths of a second.
static func _inked(lines: Array, box: Vector2, w: int, h: int, into: Rect2, pen: float) -> PackedByteArray:
	var a := PackedFloat32Array()
	a.resize(w * h)
	var sc := minf(into.size.x / box.x, into.size.y / box.y)
	var o := into.position + (into.size - box * sc) * 0.5
	var rad := pen * 0.5
	var reach := int(ceil(rad + 1.0))
	for ln: PackedVector2Array in lines:
		for i in range(1, ln.size()):
			var p0 := o + Vector2(ln[i - 1].x, box.y - ln[i - 1].y) * sc
			var p1 := o + Vector2(ln[i].x, box.y - ln[i].y) * sc
			var steps := maxi(1, int(ceil(p0.distance_to(p1) * 2.0)))
			for s in steps:
				var p := p0.lerp(p1, float(s) / steps)
				var cx := int(p.x)
				var cy := int(p.y)
				for y in range(maxi(0, cy - reach), mini(h, cy + reach + 1)):
					for x in range(maxi(0, cx - reach), mini(w, cx + reach + 1)):
						var v := clampf(rad + 0.5 - Vector2(x + 0.5, y + 0.5).distance_to(p), 0.0, 1.0)
						if v > a[y * w + x]:
							a[y * w + x] = v
	var out := PackedByteArray()
	out.resize(w * h)
	for i in w * h:
		out[i] = int(a[i] * 255.0)
	return out


## The mark's picture: white, its ink in the alpha (`glow`: its ink white on
## black, for the light in it: a Decal's glow isn't cut to its picture's alpha,
## and with the first the whole square of it glowed).
static func mark_texture(glow := false) -> ImageTexture:
	if _mark_tex == null:
		var s := 96
		var lines: Array = []
		for st: Array in MARK:
			lines.append(_spline(st, 10))
		var ink := _inked(lines, Vector2.ONE, s, s, Rect2(8, 8, s - 16, s - 16), 9.0)
		var img := Image.create(s, s, true, Image.FORMAT_RGBA8)
		var lit := Image.create(s, s, true, Image.FORMAT_RGBA8)
		for y in s:
			for x in s:
				var v := ink[y * s + x] / 255.0
				img.set_pixel(x, y, Color(1, 1, 1, v))
				lit.set_pixel(x, y, Color(v, v, v, 1.0))
		img.generate_mipmaps()
		lit.generate_mipmaps()
		_mark_tex = ImageTexture.create_from_image(img)
		_mark_glow = ImageTexture.create_from_image(lit)
	return _mark_glow if glow else _mark_tex


## The mark laid on the back of `fig`'s hand (`side`), `along` m on from the
## middle of the hand towards the fingers (less than nothing: towards his
## wrist, under a cuff), `size` of MARK_SIZE. `ember` as above (set_ember
## changes it). Returns the Decal (null where the figure has no bones).
static func mark(fig: Figure3D, side := "right", ember := 0.0, along := 0.0, size := 1.0) -> Decal:
	if fig == null or fig._skel == null:
		return null
	var h := fig._skel.find_bone(("Left" if side == "left" else "Right") + "Hand")
	if h < 0:
		return null
	var ba := BoneAttachment3D.new()
	ba.name = "NameMark"
	ba.bone_name = fig._skel.get_bone_name(h)
	fig._skel.add_child(ba)
	var d := Decal.new()
	var st := fig.stature()
	var across := MARK_SIZE * size * st
	d.size = Vector3(across, MARK_DEEP * st, across)
	d.texture_albedo = mark_texture()
	d.texture_emission = mark_texture(true)
	d.modulate = MARK_INK
	d.albedo_mix = 1.0
	d.normal_fade = 0.35
	d.distance_fade_enabled = false
	# the palm's frame on its bone: its y out of the palm, its z on to the
	# fingers. A Decal looks down its own y: turned over, to look at the back
	# of the hand from outside it, its top to his wrist.
	var palm := fig.palm_local(side)
	d.transform = palm * Transform3D(Basis(Vector3.BACK, PI), Vector3(0.0, -MARK_BACK * st, along * st))
	ba.add_child(d)
	set_ember(d, ember)
	return d


## How fresh a mark is: 1 a coal's glow in it .. 0 dark.
static func set_ember(d: Decal, ember: float) -> void:
	if d == null or not is_instance_valid(d):
		return
	var k := clampf(ember, 0.0, 1.0)
	d.emission_energy = 2.6 * k
	d.modulate = MARK_INK.lerp(MARK_EMBER, k * 0.8)


## One page of Orlanthe's book with his name on it, to lie in the snow
## (WhiteSky): a sheet `size` m, its paper and the lines of the page's own
## writing above, his name across the foot of it. Its material's `glow`: 1
## the name alight as it was written .. 0 gone dark, ink; `fade`: how much
## of the page is there at all; `lit`: how much the paper shines by itself
## (next to nothing lying in the snow, where the dawn lights it; most of
## its own colour coming down her light at night, as her other pages are).
## `held` (2 December, evening): the page as he holds it at first light, by
## its foot between his fingers: his name stands a little above the middle
## of it (where his fingers don't cover it) and the page's own writing above
## that, the foot of it bare.
static func leaf(size := Vector2(0.25, 0.35), held := false) -> MeshInstance3D:
	if _leaf_sh == null:
		_leaf_sh = Shader.new()
		_leaf_sh.code = """shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
uniform sampler2D paper : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D ink : filter_linear_mipmap, repeat_disable;
uniform vec3 tint : source_color = vec3(1.0, 0.93, 0.78);
uniform vec3 glow_col : source_color = vec3(1.0, 0.66, 0.26);
uniform float glow = 1.0;
uniform float fade = 1.0;
uniform float lit = 0.04;
uniform float half_w = 0.125;
uniform float curl = 0.008;
void vertex() {
	// (3 December, the critic's third review, 5: an old vellum leaf, not an
	// index card) bowed a little, as a leaf off a book's spine is
	float u = VERTEX.x / half_w;
	VERTEX.z += curl * (u * u - 0.35);
}
void fragment() {
	vec4 pa = texture(paper, UV);
	vec3 p = pa.rgb * tint;
	float k = texture(ink, UV).r;
	ALBEDO = mix(p, vec3(0.07, 0.05, 0.06), k);
	EMISSION = glow_col * k * glow * 3.2 + p * lit * (1.0 - k);
	ROUGHNESS = 0.92;
	// (its edges worn ragged: the leaf's own shape in the paper's alpha)
	ALPHA = fade * step(0.5, pa.a);
	ALPHA_SCISSOR_THRESHOLD = 0.02;
}
"""
	if _leaf_paper == null:
		_leaf_paper = _paper(0.56)
		_leaf_ink = _ink(0.62)
	if held and _held_paper == null:
		_held_paper = _paper(0.36)
		_held_ink = _ink(0.4)
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	var m := ShaderMaterial.new()
	m.shader = _leaf_sh
	m.set_shader_parameter("paper", _held_paper if held else _leaf_paper)
	m.set_shader_parameter("ink", _held_ink if held else _leaf_ink)
	m.set_shader_parameter("half_w", size.x * 0.5)
	m.set_shader_parameter("curl", size.x * 0.035)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## The page's paper: an old vellum leaf (3 December, the critic's third
## review, 5: it was an index card, white with ruled lines). Mottled and
## stained with age, darker towards its worn, ragged edges (alpha: its
## shape), and on it a faded hand, lines that wander and break into words,
## down to `lines_to` of its height (where his name stands).
static func _paper(lines_to: float) -> ImageTexture:
	var w := 96
	var h := 134
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var nz := FastNoiseLite.new()
	nz.seed = 2031
	nz.frequency = 0.045
	var fine := FastNoiseLite.new()
	fine.seed = 77
	fine.frequency = 0.3
	for y in h:
		for x in w:
			var edge_px := minf(minf(x, w - 1 - x), minf(y, h - 1 - y))
			var age := clampf(edge_px / 14.0, 0.0, 1.0)
			var mottle := nz.get_noise_2d(x, y)
			var v := 0.74 + 0.16 * age + 0.07 * mottle + 0.025 * fine.get_noise_2d(x, y)
			# (foxing: a few small brown spots)
			if nz.get_noise_2d(x * 3.7 + 400.0, y * 3.7) > 0.62:
				v *= 0.86
			# (the hand: faded, wandering, broken into words)
			var row := float(y - 16)
			if y > 15 and y < int(h * lines_to):
				var line_no := int(row / 9.0)
				var wob := 1.1 * sin(x * 0.17 + line_no * 2.3)
				var in_row := fposmod(row - wob, 9.0)
				var line_end := w - 13 - ((line_no * 29) % 21)
				if in_row < 1.6 and x > 11 + (line_no * 7) % 6 and x < line_end:
					var word := int((x + line_no * 11) / 5.5) % 6
					if word != 5:
						v *= 0.8 + 0.08 * fine.get_noise_2d(x * 2.0, y * 2.0)
			# (its edge worn ragged, as an old leaf's is)
			var ragged := edge_px + 2.6 * nz.get_noise_2d(x * 4.0, y * 4.0) + 1.2 * fine.get_noise_2d(x, y)
			var a := 1.0 if ragged > 1.4 else 0.0
			img.set_pixel(x, y, Color(v, v * 0.95, v * 0.82, a))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## His name across the page, its top `top` of the way down it.
static func _ink(top: float) -> ImageTexture:
	var iw := 192
	var ih := 268
	var ink := _inked([line()], BOX, iw, ih, Rect2(iw * 0.08, ih * top, iw * 0.84, ih * 0.26), 3.2)
	var im := Image.create_from_data(iw, ih, false, Image.FORMAT_L8, ink)
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)

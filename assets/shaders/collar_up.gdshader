shader_type spatial;
render_mode cull_disabled;
// The hero's collar done up (CollarUp; tools/make_collar.py cuts the cloth
// from his model): his shirt closed from his chest to his throat with three
// buttons, its collar standing round his neck to the jaw.
//
// (1 January 2027, Gary: "half his neck is a different colour", "looks really
// weird with the shift inside". It was linen drawn here in one flat colour,
// read off a shadowed edge of his shirt: greyer and darker than the shirt
// beside it, with none of its creases. Now it IS his shirt: two clean pieces of
// his own sleeve in his atlas (tools/collar_cloth.py: swatch_a, swatch_b, and
// how big each is on him), laid over the cloth at their true size and turned
// over at each edge so they join, with his own normal map and his own shine.
// Two of different shapes, so the joins of one never line up with the other's.
// And the open shirt it was laid inside isn't drawn any more once this has
// closed over it: character_nm.gdshader's flap_when.)
//
// `amount` draws it across as he does it up: 0 is none of it, 1 all. When
// each part comes is worked out here from where it is on him (when_at: the
// shirt's front closes from the bottom of its opening up, its edges a
// little before its middle; then the collar comes round his neck from the
// sides to the button at his throat, and up to its top edge), for every
// pixel, so the cloth's leading edge is a clean line whatever the size of
// the triangles under it. The leading edge is held a little off him, in
// his fingers. tools/make_collar.py and tools/collar_cloth.py have the same
// sum (when_at: change all three), for when each button and the mark are
// reached and when each piece of the open shirt goes.
//
// A corner's COLOR is [how dark, -, what it is: 0 cloth, 0.5 the top edge
// turned in, 1 a button]; its UV2 is [m from the line down his front, m
// under the top edge]; its UV is m round him (0.06 m to a radian, 0 at his
// front) and m up him, for the cloth and for when_at.
// No tangents (a skinned mesh's are wrong on the phone link's renderer:
// character_nm.gdshader): the normal map's frame is worked out per pixel.

uniform float amount = 1.0;
uniform vec3 linen : source_color = vec3(0.81, 0.68, 0.57);
uniform vec3 button : source_color = vec3(0.74, 0.63, 0.5);
// the bottom of the shirt's opening and the hollow of his throat (m up his
// model), and half the opening's width there (m): CollarData's "wipe"
uniform vec3 wipe = vec3(1.335, 1.445, 0.066);
// how much of `when` the leading edge takes, and how far it's held off him (m)
uniform float lead = 0.16;
uniform float lead_off = 0.006;

// his own shirt: his atlas, its metal-roughness and its normal map, as his skin has them
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mr_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_cloth = false;
uniform bool has_normal = false;
uniform float roughness_k = 1.0;
uniform float normal_strength = 1.0;
uniform float sign_t = 1.0;
uniform float sign_b = -1.0;
// the two pieces of it: where in the atlas (u, v, wide, high), how big on him (m),
// and each one's own mean colour (linear), for evening the second against the first
uniform vec4 swatch_a = vec4(0.0, 0.0, 0.05, 0.05);
uniform vec4 swatch_b = vec4(0.0, 0.0, 0.05, 0.05);
uniform vec2 swatch_a_m = vec2(0.1, 0.1);
uniform vec2 swatch_b_m = vec2(0.1, 0.1);
uniform vec3 swatch_b_mean = vec3(0.75, 0.52, 0.37);

varying float v_shade;
varying float v_kind;
varying vec2 v_along;

float when_at(vec2 uv, float along) {
	float y = uv.y;
	float ang = uv.x / 0.06;
	float s = clamp((y - wipe.x) / (wipe.y - wipe.x), 0.0, 1.0);
	float hw = max(0.004, wipe.z * s);
	float e = clamp(1.0 - abs(along) / hw, 0.0, 1.0);
	float bib = 0.5 * s + 0.12 * e;
	float c = clamp(abs(ang) / 1.2, 0.0, 1.0);
	float up = clamp((y - wipe.y) / 0.105, 0.0, 1.0);
	float col = 0.62 + 0.26 * (1.0 - c) + 0.12 * up;
	return mix(bib, col, smoothstep(wipe.y - 0.006, wipe.y + 0.006, y));
}

float front_at() {
	// (a little past 1 at the end, so the last of it is in)
	return amount * (1.0 + lead);
}

void vertex() {
	v_shade = COLOR.r;
	v_kind = COLOR.b;
	v_along = UV2;
	float f = front_at();
	// the cloth's leading edge, in his fingers: off the skin, laid down behind it
	float held = smoothstep(f - lead, f, when_at(UV, UV2.x)) * step(0.0005, amount) * (1.0 - step(0.9995, amount));
	VERTEX += NORMAL * held * lead_off;
}

// A place on the cloth (m) to a place in a swatch: across it and back again,
// so there's no edge where it starts over.
vec2 fold(vec2 p, vec2 size) {
	vec2 t = mod(p / size, 2.0);
	return mix(t, 2.0 - t, step(1.0, t));
}

void fragment() {
	// (a button is there once the cloth it's on is laid down: held off him
	// with the leading edge it was drawn out to twice its size)
	float late = v_kind > 0.75 ? lead : 0.0;
	if (when_at(UV, v_along.x) + late > front_at() || amount <= 0.0005) {
		discard;
	}
	vec3 col = linen;
	float rough = 0.88;
	vec3 nm = vec3(0.0, 0.0, 1.0);
	vec2 uva = vec2(0.0);
	if (has_cloth) {
		// his own cloth, at its own size: the first piece for what it is, the
		// second for the soft lighter and darker places over that
		uva = swatch_a.xy + fold(UV + vec2(0.031, 0.013), swatch_a_m) * swatch_a.zw;
		vec2 uvb = swatch_b.xy + fold(UV + vec2(0.007, 0.047), swatch_b_m) * swatch_b.zw;
		vec3 a = texture(albedo_tex, uva).rgb;
		vec3 b = texture(albedo_tex, uvb).rgb;
		col = a * mix(vec3(1.0), b / max(swatch_b_mean, vec3(0.05)), 0.55);
		rough = clamp(texture(mr_tex, uva).g * roughness_k, 0.3, 1.0);
		if (has_normal) {
			nm = vec3(texture(normal_tex, uva).rg * 2.0 - 1.0, 0.0);
			nm.z = sqrt(max(0.0, 1.0 - dot(nm.xy, nm.xy)));
		}
	}
	if (v_kind > 0.75) {
		// a button: horn, a little shine
		col = mix(col * 0.86, button, has_cloth ? 0.35 : 1.0);
		rough = 0.45;
		nm = vec3(0.0, 0.0, 1.0);
	} else {
		if (!has_cloth) {
			// (no picture of his shirt to hand: the weave drawn, as it was)
			vec2 th = UV / 0.0005;
			float px = max(length(dFdx(th)), length(dFdy(th)));
			float fine = 1.0 - smoothstep(0.18, 0.42, px);
			float warp = 0.5 + 0.5 * cos(th.x * 6.28318);
			float weft = 0.5 + 0.5 * cos(th.y * 6.28318);
			col *= mix(1.0, 0.93 + 0.07 * (warp * 0.5 + weft * 0.5), fine);
		}
		// the placket down his front: its two rows of stitching 21 mm
		// apart, and the edge of the side that laps over
		float a = v_along.x;
		float w = fwidth(a) + 0.0002;
		float stitch = (1.0 - smoothstep(0.0, w * 1.4, abs(abs(a) - 0.0105))) * step(abs(a), 0.02);
		float lap = (1.0 - smoothstep(0.0, w * 1.2, abs(a - 0.0122))) * step(abs(a), 0.02);
		col *= 1.0 - 0.1 * stitch - 0.22 * lap;
		// (the side that laps over stands a cloth's thickness proud: lit on it, shaded under its edge)
		col *= 1.0 + 0.05 * (1.0 - smoothstep(0.0, 0.004, abs(a))) - 0.1 * (1.0 - smoothstep(0.0, 0.003, a - 0.0122)) * step(0.0122, a);
		// the hem along the top edge: its stitching 4 mm under it
		float u = v_along.y;
		float wu = fwidth(u) + 0.0002;
		float hem = (1.0 - smoothstep(0.0, wu * 1.4, abs(u - 0.004))) * step(v_kind, 0.25);
		col *= 1.0 - 0.1 * hem;
	}
	// (its own shade, where it goes in under what's over it: not so dark as to be another cloth)
	ALBEDO = col * mix(1.0, v_shade, 0.7);
	ROUGHNESS = rough;
	METALLIC = 0.0;
	vec3 n = normalize(NORMAL);
	// (its inside, where the top edge shows it: lit as the outside is)
	if (!FRONT_FACING) {
		n = -n;
		ALBEDO *= 0.72;
	}
	if (has_cloth && has_normal && v_kind <= 0.75) {
		// the normal map's frame from how the place and the swatch's own
		// coordinates change across the screen (as character_nm does)
		highp vec3 dp1 = dFdx(VERTEX);
		highp vec3 dp2 = dFdy(VERTEX);
		highp vec2 duv1 = dFdx(uva);
		highp vec2 duv2 = dFdy(uva);
		highp float det = duv1.x * duv2.y - duv2.x * duv1.y;
		highp vec3 t = (dp1 * duv2.y - dp2 * duv1.y) * sign(det);
		highp vec3 b = (dp2 * duv1.x - dp1 * duv2.x) * sign(det);
		t -= n * dot(n, t);
		b -= n * dot(n, b);
		if (det != 0.0 && dot(t, t) > 1e-24 && dot(b, b) > 1e-24) {
			nm.xy *= normal_strength;
			n = normalize(normalize(t) * sign_t * nm.x + normalize(b) * sign_b * nm.y + n * nm.z);
		}
	}
	NORMAL = n;
}

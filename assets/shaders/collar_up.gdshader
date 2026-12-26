shader_type spatial;
render_mode cull_disabled;
// The hero's collar done up (CollarUp; tools/make_collar.py cuts the cloth
// from his model): linen the colour of his shirt, closed from his chest to
// his throat with three buttons and standing round his neck to the jaw.
//
// `amount` draws it across as he does it up: 0 is none of it, 1 all. When
// each part comes is worked out here from where it is on him (when_at: the
// shirt's front closes from the bottom of its opening up, its edges a
// little before its middle; then the collar comes round his neck from the
// sides to the button at his throat, and up to its top edge), for every
// pixel, so the cloth's leading edge is a clean line whatever the size of
// the triangles under it. The leading edge is held a little off him, in
// his fingers. tools/make_collar.py has the same sum (when_at: change
// both), for when each button and the mark are reached.
//
// A corner's COLOR is [how dark, -, what it is: 0 cloth, 0.5 the top edge
// turned in, 1 a button]; its UV2 is [m from the line down his front, m
// under the top edge]; its UV is m round him (0.06 m to a radian, 0 at his
// front) and m up him, for the weave and for when_at.
// No normal map and no tangents (a skinned mesh's are wrong on the phone
// link's renderer: character_nm.gdshader); the weave is drawn in the colour.

uniform float amount = 1.0;
uniform vec3 linen : source_color = vec3(0.81, 0.68, 0.57);
uniform vec3 button : source_color = vec3(0.74, 0.63, 0.5);
// the bottom of the shirt's opening and the hollow of his throat (m up his
// model), and half the opening's width there (m): CollarData's "wipe"
uniform vec3 wipe = vec3(1.335, 1.445, 0.066);
// how much of `when` the leading edge takes, and how far it's held off him (m)
uniform float lead = 0.16;
uniform float lead_off = 0.006;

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

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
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
	if (v_kind > 0.75) {
		// a button: horn, a little shine
		col = button;
		rough = 0.45;
	} else {
		// the weave: threads across and down, 0.5 mm apart, each a soft
		// stripe; seen only close to (it's gone before a thread is as small
		// as a pixel, where it would shimmer)
		vec2 th = UV / 0.0005;
		float px = max(length(dFdx(th)), length(dFdy(th)));
		float fine = 1.0 - smoothstep(0.18, 0.42, px);
		float warp = 0.5 + 0.5 * cos(th.x * 6.28318);
		float weft = 0.5 + 0.5 * cos(th.y * 6.28318);
		col *= mix(1.0, 0.93 + 0.07 * (warp * 0.5 + weft * 0.5), fine);
		// worn linen isn't one flat colour: soft lighter and darker places
		// a few centimetres across, and long slubs along the threads
		vec2 q = UV / 0.021;
		vec2 qi = floor(q);
		vec2 qf = q - qi;
		qf = qf * qf * (3.0 - 2.0 * qf);
		float soft = mix(mix(hash(qi), hash(qi + vec2(1.0, 0.0)), qf.x), mix(hash(qi + vec2(0.0, 1.0)), hash(qi + vec2(1.0, 1.0)), qf.x), qf.y);
		vec2 sc = UV / vec2(0.014, 0.0019);
		float slub = hash(floor(sc)) * (1.0 - smoothstep(0.25, 0.6, length(fwidth(sc))));
		col *= 0.955 + 0.07 * soft + 0.03 * slub;
		// the placket down his front: its two rows of stitching 21 mm
		// apart, and the edge of the side that laps over
		float a = v_along.x;
		float w = fwidth(a) + 0.0002;
		float stitch = (1.0 - smoothstep(0.0, w * 1.4, abs(abs(a) - 0.0105))) * step(abs(a), 0.02);
		float lap = (1.0 - smoothstep(0.0, w * 1.2, abs(a - 0.0122))) * step(abs(a), 0.02);
		col *= 1.0 - 0.13 * stitch - 0.2 * lap;
		// the hem along the top edge: its stitching 4 mm under it
		float u = v_along.y;
		float wu = fwidth(u) + 0.0002;
		float hem = (1.0 - smoothstep(0.0, wu * 1.4, abs(u - 0.004))) * step(v_kind, 0.25);
		col *= 1.0 - 0.12 * hem;
	}
	ALBEDO = col * v_shade;
	ROUGHNESS = rough;
	METALLIC = 0.0;
	SPECULAR = 0.35;
	// (its inside, where the top edge shows it: lit as the outside is)
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
		ALBEDO *= 0.7;
	}
}

shader_type sky;
#include "res://assets/shaders/village/noise.gdshaderinc"
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
#define CUBEPASS false
#else
#define CUBEPASS AT_CUBEMAP_PASS
#endif

uniform vec3 zenith : source_color = vec3(0.006, 0.011, 0.04);
uniform vec3 horizon : source_color = vec3(0.07, 0.085, 0.17);
uniform vec3 moon_dir = vec3(-0.84, 0.45, 0.30);
uniform vec3 tear_a = vec3(0.4777, 0.6691, -0.5693);
uniform vec3 tear_b = vec3(0.3726, 0.1045, -0.9222);
uniform float tear_open : hint_range(0.0, 1.5) = 1.0;
uniform float sky_dim : hint_range(0.0, 1.0) = 1.0;
// 0 = night, 1 = the dawn after the Sigilfall: a low sun in the east, smoke-hazed
uniform float dawn : hint_range(0.0, 1.0) = 0.0;
uniform vec3 sun_dir = vec3(0.86, 0.10, -0.50);
// (2 December, night: the sun coming up ahead of Bram at the end of the Night
// of the White Sky) a warm halo round the dawn's sun, 0 (none, as it always
// was) to 1, so the sunrise reads from far off; the disc blooms past the glow
uniform float sun_glow : hint_range(0.0, 1.5) = 0.0;
// 0 = night, 1 = full day (Master Script v7: the Prologue's morning and
// afternoon, before the festival evening): a clear northern-English sky,
// pale at the horizon, with white clouds and the sun where sun_dir says
uniform float day : hint_range(0.0, 1.0) = 0.0;
// (14 November, the Night of the White Sky) the village's warm glow on the
// horizon and under the clouds: 1 over Ashford, 0 out in the Shardlands
uniform float village_glow : hint_range(0.0, 1.0) = 1.0;
// curtains of the tear's colours hanging under it, wavering (0: none, as
// over Ashford; 1: the Shardlands' sky once it's torn)
uniform float aurora : hint_range(0.0, 1.5) = 0.0;

vec3 tear_light(vec3 d, out float core) {
	vec3 a = normalize(tear_a);
	vec3 b = normalize(tear_b);
	vec3 n = normalize(cross(a, b));
	vec3 b2 = normalize(cross(n, a));
	float ang_total = acos(clamp(dot(a, b), -1.0, 1.0));
	float s = atan(dot(d, b2), dot(d, a)) / ang_total; // 0..1 along the tear
	float ends = smoothstep(-0.02, 0.25, s) * smoothstep(1.02, 0.75, s);
	// jagged path: offset the crack off the great circle
	float seg = s * 9.0;
	float k0 = floor(seg);
	float jag = mix(hash12(vec2(k0, 1.7)), hash12(vec2(k0 + 1.0, 1.7)), fract(seg)) - 0.5;
	float seg2 = s * 31.0;
	float k1 = floor(seg2);
	jag = jag * 0.035 + (mix(hash12(vec2(k1, 5.3)), hash12(vec2(k1 + 1.0, 5.3)), fract(seg2)) - 0.5) * 0.012;
	float dist = abs(dot(d, n) - jag);
	// the crack opens wider as it tears (tear_open 0..1): a rift, not a bolt
	// (23 October: it read as lightning; the script has the sky splitting
	// from one horizon to the other with light pouring down in every colour)
	float open = clamp(tear_open, 0.0, 1.0);
	float width = (0.0010 + 0.0024 * ends) * (1.0 + 2.2 * open);
	core = exp(-dist / width) * ends * step(-0.05, s) * step(s, 1.05);
	float glow1 = exp(-dist / (width * 4.0)) * ends;
	float glow2 = exp(-dist / (0.035 + 0.06 * open)) * ends;
	// light pouring out below the crack: a wide soft spill, more on the
	// side that faces the ground, rippling along the tear
	float spill = exp(-dist / (0.16 + 0.1 * open)) * ends * open;
	spill *= 0.55 + 0.45 * sin(s * 23.0 + TIME * 1.7) * sin(s * 7.0 - TIME * 0.9);
	// colours bleeding out of the tear: violet, teal and gold along its length
	vec3 c = mix(vec3(0.55, 0.25, 1.0), vec3(0.15, 0.85, 0.95), smoothstep(0.15, 0.55, s));
	c = mix(c, vec3(1.0, 0.75, 0.3), smoothstep(0.6, 0.95, s));
	// small forks off the crack
	float fork = 0.0;
	for (int k = 0; k < 4; k++) {
		float fs = 0.18 + float(k) * 0.2;
		float side = (k % 2 == 0) ? 1.0 : -1.0;
		float along = s - fs;
		float fd = abs(dot(d, n) - jag - side * along * 0.35);
		float m = step(0.0, along) * smoothstep(0.08, 0.0, along);
		fork += exp(-fd / 0.0008) * m;
	}
	core = max(core, fork * 0.6);
	vec3 col = vec3(1.0, 0.97, 0.9) * core * 10.0 + c * glow1 * 1.1 + c * glow2 * 0.22 + c * spill * 0.28;
	if (aurora > 0.001) {
		// under the tear (the side of it that faces the ground): light
		// hanging down in folds, brightest at the crack, in its colours
		float below = (dot(d, n) - jag) * (n.y < 0.0 ? 1.0 : -1.0);
		float curtain = smoothstep(0.0, 0.012, below) * exp(-below / 0.085) * ends * open;
		float wav = sin(s * 9.0 + TIME * 0.27) * 1.8 + sin(s * 23.0 - TIME * 0.19) * 0.9;
		float fold = 0.5 + 0.5 * sin(s * 38.0 + wav);
		fold = mix(fold, fold * fold, 0.6) * (0.75 + 0.25 * sin(s * 97.0 - TIME * 0.5 + wav));
		col += c * curtain * (0.1 + fold * 0.34) * aurora;
	}
	if (CUBEPASS) col *= 0.3;
	return col * tear_open;
}

void sky() {
	vec3 d = EYEDIR;
	float h = clamp(d.y, -1.0, 1.0);
	vec3 col = mix(horizon, zenith, pow(clamp(h, 0.0, 1.0), 0.45));
	// faint warm glow on the horizon from the village
	col += vec3(0.10, 0.05, 0.02) * exp(-max(h, 0.0) * 18.0) * 0.6 * village_glow;

	// stars
	if (h > 0.0 && !CUBEPASS) {
		vec3 sp = d * 260.0;
		vec3 cell = floor(sp);
		float r = hash13(cell);
		if (r > 0.985) {
			vec3 cp = cell + vec3(hash13(cell + 1.3), hash13(cell + 2.7), hash13(cell + 4.1));
			float dd = length(sp - cp);
			float tw = 0.7 + 0.3 * sin(TIME * (2.0 + r * 5.0) + r * 40.0);
			float b = smoothstep(0.35, 0.0, dd) * (r - 0.985) * 66.0 * tw;
			vec3 sc = mix(vec3(0.75, 0.85, 1.0), vec3(1.0, 0.9, 0.75), hash13(cell + 7.7));
			col += sc * b * 2.2 * smoothstep(0.0, 0.25, h);
		}
		// milky band
		col += vec3(0.05, 0.05, 0.09) * fbm(d.xz * 6.0) * smoothstep(0.1, 0.7, h) * 0.6;
	}

	// moon
	vec3 md = normalize(moon_dir);
	float mdot = dot(d, md);
	float disc = smoothstep(0.99965, 0.99972, mdot);
	vec2 muv = vec2(dot(d, normalize(cross(md, vec3(0,1,0)))), d.y - md.y) * 900.0;
	float maria = fbm(muv * 0.08 + 3.0);
	vec3 moon = vec3(0.95, 0.93, 0.85) * (0.75 + 0.35 * maria) * 9.0;
	col = mix(col, moon, disc);
	col += vec3(0.5, 0.55, 0.7) * pow(max(mdot, 0.0), 2200.0) * 1.5;
	col += vec3(0.12, 0.14, 0.22) * pow(max(mdot, 0.0), 60.0) * 0.6;

	// the tear
	float core;
	vec3 tl = tear_light(d, core);

	// clouds, lit from beneath by the tear and the village
	if (h > -0.05 && !CUBEPASS) {
		vec2 cuv = d.xz / (h + 0.12) * 0.55;
		float cl = fbm(cuv * 1.3 + vec2(TIME * 0.004, 0.0));
		cl = smoothstep(0.42, 0.78, cl + 0.08 * fbm(cuv * 5.0));
		float tear_near = 0.0;
		float c2;
		vec3 tglow = tear_light(normalize(d + vec3(0.0, 0.0, 0.0)), c2);
		vec3 cloud_col = vec3(0.025, 0.03, 0.06) + tglow * 0.25 + vec3(0.09, 0.06, 0.04) * exp(-h * 9.0) * village_glow;
		cloud_col += vec3(0.12, 0.13, 0.18) * pow(max(mdot, 0.0), 30.0);
		float cover = cl * smoothstep(-0.05, 0.12, h) * 0.92;
		col = mix(col, cloud_col, cover);
		tl *= mix(1.0, 0.55, cover * (1.0 - core));
	}
	col += tl;
	if (h < 0.0) col = mix(col, horizon * 0.4, smoothstep(0.0, -0.1, h));
	col *= sky_dim;
	if (dawn > 0.001) {
		// dawn: a pale blue overhead warming to apricot at the horizon, the sun
		// just up in the east behind a haze of smoke, clouds lit from below
		vec3 sd = normalize(sun_dir);
		float s = max(dot(d, sd), 0.0);
		vec3 zen = vec3(0.16, 0.26, 0.46);
		vec3 hor = vec3(0.98, 0.62, 0.38);
		vec3 dc = mix(hor, zen, pow(clamp(h + 0.02, 0.0, 1.0), 0.42));
		float east = pow(max(dot(normalize(vec3(d.x, 0.0, d.z) + 1e-4), normalize(vec3(sd.x, 0.0, sd.z))), 0.0), 3.0);
		dc += vec3(0.9, 0.42, 0.18) * east * exp(-max(h, 0.0) * 6.0) * 0.55;
		dc += vec3(1.0, 0.72, 0.42) * pow(s, 9.0) * 0.9;
		dc += vec3(1.0, 0.92, 0.75) * (smoothstep(0.9993, 0.9996, s) * 7.0 + pow(s, 600.0) * 3.0);
		if (sun_glow > 0.001) {
			dc += (vec3(1.0, 0.74, 0.44) * pow(s, 28.0) * 1.6 + vec3(1.0, 0.58, 0.32) * pow(s, 5.0) * 0.35
				+ vec3(1.0, 0.95, 0.85) * pow(s, 160.0) * 2.5) * sun_glow;
		}
		if (h > -0.05 && !CUBEPASS) {
			vec2 cuv = d.xz / (h + 0.12) * 0.55;
			float cl = fbm(cuv * 1.3 + vec2(TIME * 0.004, 0.0));
			cl = smoothstep(0.40, 0.80, cl + 0.08 * fbm(cuv * 5.0));
			vec3 ccol = mix(vec3(0.42, 0.40, 0.48), vec3(1.0, 0.66, 0.48), 0.35 + 0.65 * east);
			ccol += vec3(1.0, 0.6, 0.35) * pow(s, 4.0) * 0.8;
			dc = mix(dc, ccol, cl * smoothstep(-0.05, 0.12, h) * 0.85);
		}
		if (h < 0.0) dc = mix(dc, vec3(0.45, 0.36, 0.34), smoothstep(0.0, -0.12, h));
		col = mix(col, dc, dawn);
	}
	if (day > 0.001) {
		vec3 sd = normalize(sun_dir);
		float s = max(dot(d, sd), 0.0);
		vec3 zen = vec3(0.20, 0.40, 0.76);
		vec3 hor = vec3(0.74, 0.82, 0.90);
		vec3 dc = mix(hor, zen, pow(clamp(h + 0.02, 0.0, 1.0), 0.5));
		dc += vec3(1.0, 0.94, 0.82) * pow(s, 10.0) * 0.35;
		dc += vec3(1.0, 0.97, 0.9) * (smoothstep(0.9994, 0.9997, s) * 9.0 + pow(s, 500.0) * 2.5);
		if (h > -0.05 && !CUBEPASS) {
			vec2 cuv = d.xz / (h + 0.12) * 0.55;
			float cl = fbm(cuv * 1.3 + vec2(TIME * 0.004, 0.0));
			cl = smoothstep(0.44, 0.82, cl + 0.08 * fbm(cuv * 5.0));
			vec3 ccol = mix(vec3(0.78, 0.8, 0.86), vec3(1.0, 0.99, 0.96), 0.45 + 0.55 * pow(s, 2.0));
			dc = mix(dc, ccol, cl * smoothstep(-0.05, 0.14, h) * 0.85);
		}
		if (h < 0.0) dc = mix(dc, vec3(0.52, 0.56, 0.5), smoothstep(0.0, -0.12, h));
		col = mix(col, dc, day);
	}
	COLOR = col;
}

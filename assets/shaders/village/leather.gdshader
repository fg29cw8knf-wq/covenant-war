shader_type spatial;
render_mode cull_disabled, diffuse_burley;
#include "res://assets/shaders/village/noise.gdshaderinc"
// Worn leather (18 December: Bram's apron on its peg): mottled brown, paler
// where it's been rubbed, a little sheen where it's been handled smooth.
uniform vec3 col_a : source_color = vec3(0.23, 0.125, 0.07);   // (his apron in the picture: red-brown)
uniform vec3 col_b : source_color = vec3(0.11, 0.06, 0.035);
// (the coat on its peg uses it too, as wool: rougher, no sheen)
uniform float rough_lo = 0.5;
uniform float rough_hi = 0.82;
uniform float sheen = 0.35;
varying vec3 wp;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 p = wp.xy + wp.zz * 0.7;
	float n = fbm(p * 7.0);
	float grain = vnoise(p * 90.0);
	float scuff = smoothstep(0.58, 0.82, fbm(p * 2.6 + vec2(3.1, 7.7)));
	vec3 c = mix(col_b, col_a, n);
	c = mix(c, col_a * 1.7, scuff * 0.55);
	c *= 0.9 + 0.1 * grain;
	ALBEDO = c;
	ROUGHNESS = mix(rough_lo, rough_hi, n) - scuff * 0.15 * sheen / 0.35;
	SPECULAR = sheen;
}

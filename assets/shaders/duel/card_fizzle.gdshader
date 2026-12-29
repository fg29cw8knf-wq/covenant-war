// A card burning away into sparks (DuelScreen._fizzle_card, 29 December): the
// whole card, drawn to one picture by a CanvasGroup, eaten from its edges and
// from a scatter of holes, the rim of what's left alight in its element's colour.
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform vec2 card_size = vec2(200.0, 280.0);
uniform vec4 ember : source_color = vec4(1.0, 0.6, 0.2, 1.0);
uniform float gone : hint_range(0.0, 1.0) = 0.0;
uniform float heat : hint_range(0.0, 1.0) = 0.0;

varying vec2 at;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	at = VERTEX / card_size;
}

void fragment() {
	vec4 c = textureLod(screen_texture, SCREEN_UV, 0.0);
	if (c.a > 0.0001) {
		c.rgb /= c.a;
	}
	vec2 p = at * vec2(card_size.x / card_size.y, 1.0);
	float n = noise(p * 7.0) * 0.55 + noise(p * 17.0) * 0.3 + noise(p * 41.0) * 0.15;
	// (the edges go first, and the bottom before the top)
	vec2 q = abs(at - 0.5) * 2.0;
	float edge = max(q.x, q.y);
	float hold = n * 0.7 + (1.0 - edge * edge) * 0.32 - (at.y - 0.5) * 0.16;
	float cut = mix(-0.12, 1.16, gone);
	float left = smoothstep(cut - 0.012, cut + 0.012, hold);
	float rim = (1.0 - smoothstep(cut, cut + 0.13, hold)) * step(0.001, gone);
	float white = (1.0 - smoothstep(cut, cut + 0.035, hold)) * step(0.001, gone);
	vec3 col = c.rgb * (1.0 - rim * 0.75) + ember.rgb * (rim * 1.7 + heat * 0.55) + vec3(1.0, 0.95, 0.85) * white * 1.2;
	COLOR = vec4(col, c.a * left);
}

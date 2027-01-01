shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;
// The hero's inside, dark (1 January 2027, CollarUp). With his shirt done up his
// open collar's wings and his shirt's front edges aren't drawn
// (character_nm.gdshader's flap_when), and where a wing was joined on, by his neck,
// there was nothing of him under it: the gap showed the room behind him, as his
// skin's back faces aren't drawn. This draws them, his skin's own next pass while
// the collar's worn and not otherwise: only the faces turned away, unlit, the
// dark of the inside of a coat. So a chink there is shadow. The flaps' own back
// faces go with their fronts (the same picture, the same time).
uniform sampler2D flap_tex : hint_default_black, filter_nearest, repeat_disable;
uniform float flap_when = -1.0;
uniform vec3 dark : source_color = vec3(0.035, 0.028, 0.024);

void fragment() {
	if (flap_when >= 0.0) {
		float flap = texture(flap_tex, UV).r * 255.0;
		if (flap > 0.5 && flap < 127.5 && (flap - 1.0) / 126.0 <= flap_when) {
			discard;
		}
	}
	ALBEDO = dark;
}

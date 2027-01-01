shader_type spatial;
// A character with its normal map, lit as StandardMaterial3D lights a glTF
// model (albedo, metal-roughness: roughness in G, metal in B), with the
// normal map's tangent frame worked out per pixel from how the surface and
// its UVs change across the screen (a "cotangent frame") instead of the
// mesh's tangents.
//
// Why (29 October, Player A's head from Gary's own file): on the Compatibility
// renderer (the phone link), a skinned mesh's tangents come out of Godot
// 4.7's skinning pass mangled (its transform-feedback shader decodes the
// tangent it encoded the other way), so a normal map on a rigged character
// shades every island of the atlas from a different side, in patches. The
// unskinned mesh, and Forward+, were fine. This needs no tangents at all.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mr_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float metallic_k = 1.0;
uniform float roughness_k = 1.0;
uniform float normal_strength = 1.0;
// which way the normal map's x and y run against the UVs (Godot's own, as
// StandardMaterial3D reads a glTF normal map: measured with tests/nm_check.gd)
uniform float sign_t = 1.0;
uniform float sign_b = -1.0;

#include "res://assets/shaders/jaw.gdshaderinc"

// How much light the skin lets through it (0: none, the before, and the Night
// of the White Sky's, signed off as it was: Figure3D.as_signed_off).
global uniform float skin_through;

// His shirt done up (1 January 2027, CollarUp): once the closing cloth has
// reached them, the shirt's two open front edges aren't drawn, and his collar's
// wings, which lie on his waistcoat and are all the shoulder he has under them,
// are drawn as his waistcoat's cloth: its lapels. flap_tex is laid out as the
// atlas is (tools/collar_cloth.py): 0 where there's no flap; 1 to 127 it goes, at
// (value - 1) / 126; 128 to 254 it turns, at (value - 128) / 126. flap_when is how
// far the cloth has come (under 0, the default: nothing changes, and the picture
// isn't read). flap_waist is a clean piece of his waistcoat in the atlas (u, v,
// wide, high) and flap_scale how many times the atlas goes across it: a texel of
// his is one size all over him, so his own UVs, scaled, lay it at its true size.
uniform sampler2D flap_tex : hint_default_black, filter_nearest, repeat_disable;
uniform float flap_when = -1.0;
uniform vec4 flap_waist = vec4(0.0, 0.0, 0.05, 0.05);
uniform vec2 flap_scale = vec2(20.0, 20.0);

void vertex() {
	mouth_h = jaw_h(VERTEX);
	wet_hair_k = wet_hair(VERTEX_ID, VERTEX, NORMAL);
	VERTEX = jaw_move(VERTEX);
	hands_move(VERTEX, NORMAL);
}

void fragment() {
	// (where his pictures are read: his own UVs, but for a wing turned to waistcoat)
	vec2 suv = UV;
	if (flap_when >= 0.0) {
		float flap = texture(flap_tex, UV).r * 255.0;
		if (flap > 127.5) {
			if ((flap - 128.0) / 126.0 <= flap_when) {
				vec2 t = mod(UV * flap_scale, 2.0);
				suv = flap_waist.xy + mix(t, 2.0 - t, step(1.0, t)) * flap_waist.zw;
			}
		} else if (flap > 0.5 && (flap - 1.0) / 126.0 <= flap_when) {
			discard;
		}
	}
	vec4 a = texture(albedo_tex, suv);
	// (2 December, night: the lids drawn over the eyes, shut in his sleep; skin
	// there, not the eye's shine, nor its bulge in the normal map)
	float lid = lid_cover(a.rgb, mouth_h);
	ALBEDO = lid_shade(mouth_shade(a.rgb, mouth_h), mouth_h);
	vec4 mr = texture(mr_tex, suv);
	METALLIC = mr.b * metallic_k * (1.0 - lid);
	ROUGHNESS = mix(mr.g * roughness_k, 0.62, lid);
	// (29 December: the wet of the eye, and the light that gets into skin and
	// comes out red where a face turns from it: a painted doll's goes straight
	// to grey)
	ROUGHNESS = mix(ROUGHNESS, 0.16, eye_here(a.rgb, mouth_h) * (1.0 - lid));
	BACKLIGHT = vec3(0.15, 0.045, 0.028) * face_skin(a.rgb, mouth_h) * skin_through;
	vec3 n = normalize(NORMAL);
	// the UVs' way across the surface at this pixel: solved from how the
	// place and the UVs change one pixel right and one down, signed by the
	// UVs' own winding so it comes out the same whichever way the screen's
	// axes run (GL's y is up, Vulkan's and Metal's down: Forward+ on the
	// iPhone and the Mac)
	highp vec3 dp1 = dFdx(VERTEX);
	highp vec3 dp2 = dFdy(VERTEX);
	highp vec2 duv1 = dFdx(suv);
	highp vec2 duv2 = dFdy(suv);
	highp float det = duv1.x * duv2.y - duv2.x * duv1.y;
	highp vec3 t = (dp1 * duv2.y - dp2 * duv1.y) * sign(det);
	highp vec3 b = (dp2 * duv1.x - dp1 * duv2.x) * sign(det);
	t -= n * dot(n, t);
	b -= n * dot(n, b);
	if (det != 0.0 && dot(t, t) > 1e-24 && dot(b, b) > 1e-24) {
		// x and y from the map, z rebuilt (as StandardMaterial3D does: a
		// normal map imported for the GPU may keep only two channels)
		vec3 nm = vec3(texture(normal_tex, suv).rg * 2.0 - 1.0, 0.0);
		nm.z = sqrt(max(0.0, 1.0 - dot(nm.xy, nm.xy)));
		nm.xy *= normal_strength * (1.0 - lid);
		NORMAL = normalize(normalize(t) * sign_t * nm.x + normalize(b) * sign_b * nm.y + n * nm.z);
	}
	// (3 December, night: sweat on his face and neck, jaw.gdshaderinc's
	// sweat_here and sweat_bead: the shine up, the skin a shade darker, and
	// the beads' domes bending the light, drawn only where a pixel is smaller
	// than a bead, so they don't flicker far off; there it's the shine)
	float wet = sweat_here(a.rgb, mouth_h) * (1.0 - lid);
	// (and the drop running down his face, and the wet front of his hair)
	if (wet > 0.001 || drip >= 0.0 || wet_hair_k > 0.001) {
		float px = length(fwidth(mouth_h));
		float near = 1.0 - smoothstep(SWEAT_CELL * 0.18, SWEAT_CELL * 0.45, px);
		vec2 bead = sweat_bead(mouth_h, wet) * near;
		vec3 dr = sweat_drip(mouth_h) * sweat_skin(a.rgb) * (1.0 - smoothstep(0.0012, 0.0032, px));
		// (the drop a touch lighter at its heart, the light through it)
		ALBEDO *= (1.0 - 0.12 * wet) * (1.0 + 0.15 * dr.y) * (1.0 - 0.45 * wet_hair_k);
		ROUGHNESS = mix(ROUGHNESS, 0.24, clamp(wet * 1.15, 0.0, 0.85));
		ROUGHNESS = mix(ROUGHNESS, 0.36, 0.8 * wet_hair_k);
		ROUGHNESS = mix(ROUGHNESS, 0.16, dr.z);
		ROUGHNESS = mix(ROUGHNESS, 0.1, bead.y);
		ROUGHNESS = mix(ROUGHNESS, 0.1, dr.y);
		float bump = bead.x + dr.x + dr.z * 0.00006;
		if (near > 0.001 || dr.y + dr.z > 0.001) {
			// (bumped by the beads' and the drop's height as it changes across
			// the pixels, Mikkelsen's way: no tangents needed)
			vec3 sn = NORMAL;
			vec3 r1 = cross(dp2, sn);
			vec3 r2 = cross(sn, dp1);
			float dt = dot(dp1, r1);
			vec3 grad = sign(dt) * (dFdx(bump) * r1 + dFdy(bump) * r2);
			NORMAL = normalize(abs(dt) * sn - grad);
		}
		if (sweat_debug) {
			ALBEDO = mix(ALBEDO, vec3(0.0, 1.0, 0.0), wet);
			ALBEDO = mix(ALBEDO, vec3(0.1, 0.3, 1.0), wet_hair_k);
			ALBEDO = mix(ALBEDO, vec3(1.0, 0.0, 0.0), max(dr.y, dr.z));
		}
	}
}

// The jaw and the smile, shared by the people's shader (character_nm) and
// the coat-and-cloak wind shader (ShardSet.WEATHER: Bram in the snow, 18
// November, Gary's yes to mouths in time with the voices). Included at the
// top level; jaw_move() is called first thing in vertex().

// The jaw (18 November, Gary: "Can we make the players mouth move when they
// are eating the porridge"). The models have no jaw bone and no face shapes:
// one skin, a painted mouth. So the mouth is opened here: the skin below the
// line of the lips, on the front of the face and no wider than the jaw, is
// moved down the face and a little back (as a jaw swings on its hinge), most
// at the lower lip and the chin, fading out back along the jaw, out at the
// cheeks and down under the chin, so the neck and the collar stay still. The
// upper lip doesn't move, so the lips part. jaw_open 0 (the default) is the
// face as modelled, and costs nothing. jaw_frame takes a point of the mesh's
// own space (as skinned) to the mouth's: its origin between the lips, x
// across the face, y up it, z out of it (Figure3D.jaw sets them, a frame at
// a time, from the Head bone as it's drawn).
uniform float jaw_open = 0.0;
uniform float jaw_drop = 0.015;
uniform mat4 jaw_frame = mat4(1.0);
uniform vec3 jaw_way = vec3(0.0, -1.0, 0.0);
// A smile (18 November, Gary's yes: "Tilly: she gasps and smiles when the
// moth appears"): the corners of the mouth drawn up, out and a little back
// into the cheeks, and the cheeks over them lifted; the middle of the lips
// stays. mouth_half is from the middle of the lips to a corner, and
// mouth_size the face's size against the hero's (a child's is smaller): the
// distances here are his, in metres, and jaw_frame brings a smaller face up
// to them (Figure3D._set_jaw), so what's moved is moved mouth_size as far.
// Below 0 it's the same the other way (27 December, Corin on the wall): the
// smile that's painted on a face taken off it.
uniform float smile = 0.0;
uniform float mouth_half = 0.024;
uniform float mouth_size = 1.0;
// The brows (29 December, Gary: the models to "look and act more real especially
// with the dialogue bits"): brow_up lifts the two of them (or, below 0, brings
// them down), brow_in tips them: over 0 the inner ends up, a worried face; under
// it the inner ends down and together, a cross one. brow_y is how far over the
// lips they are (Figure3D.EYES), in his metres as the smile's are.
uniform float brow_up = 0.0;
uniform float brow_in = 0.0;
uniform float brow_y = 0.106;

// The inside of the mouth (18 November, Gary's yes: "a proper jaw ... so
// mouths really open"). The models have no inside to their mouths and no
// ring of points round the lips to part them along (a split along the lip
// line came out as a jagged black notch). So the opening is drawn instead,
// a pixel at a time, from where each point of the skin was before the jaw
// moved it (mouth_h, in the mouth's own frame): the skin drawn out between
// the lips as the jaw drops is darkened to the dark of a mouth, deepest in
// the middle of that stretch and narrowing to nothing at the corners, with
// the edge of the upper teeth just showing under the upper lip when it's
// open wide. Shut (jaw_open 0) it's the face as modelled.
varying vec3 mouth_h;
uniform vec3 mouth_dark : source_color = vec3(0.13, 0.045, 0.04);
uniform vec3 teeth_col : source_color = vec3(0.74, 0.7, 0.62);
uniform float mouth_k = 1.0;
// (21 December) how much of the upper teeth shows, wide open (Figure3D.MOUTH_LOOK)
uniform float teeth_k = 1.0;

// The eyes shut (2 December, night, Gary: "Players eyes are already open when
// he is in bed"). The faces are one painted skin: no lids to close. So a lid is
// drawn over each eye, a pixel at a time, as the mouth's inside is: over the
// eye's own paint (its white, its iris, the painted lashes: anything not the
// skin's red-brown, found by its colour) inside an almond round each eye
// (lid_a, lid_b: their middles, lid_half: half their width and height, all in
// the mouth's frame, Figure3D.EYES), the lid's skin (lid_col) is laid, with
// the line of its lashes (lash_col) where its edge has come down to. lids 0
// (the default) is the face as modelled and costs nothing; 1 is shut, the
// lash line sagging a little below the eye's middle as a shut eye's does; in
// between, the upper lid partway down (a blink, a waking).
uniform float lids = 0.0;
uniform vec3 lid_a = vec3(-0.04, 0.084, -0.026);
uniform vec3 lid_b = vec3(0.04, 0.084, -0.026);
uniform vec2 lid_half = vec2(0.015, 0.007);
uniform vec3 lid_col : source_color = vec3(0.67, 0.44, 0.38);
uniform vec3 lash_col : source_color = vec3(0.11, 0.07, 0.06);

// One eye's lids over the point at h: [how much the upper lid covers it, how
// much lash, how much the lower lid covers it], 0..1 each.
vec3 lid_one(vec3 albedo, vec3 h, vec3 c) {
	vec2 d = vec2((h.x - c.x) / lid_half.x, (h.y - c.y) / lid_half.y);
	float r = length(d);
	if (r > 1.3 || abs(h.z - c.z) > 0.03) {
		return vec3(0.0);
	}
	float u = clamp(d.x, -1.0, 1.0);
	// the opening's upper edge, and where the upper lid's edge has come down
	// to: shut, a lash line sagging a little below the middle of the eye
	float top = sqrt(max(1.0 - u * u, 0.0)) * 1.08;
	float shut = mix(top, -0.38 * (1.0 - u * u), lids);
	// over the eye's paint only (its white, its iris, the painted lashes: not
	// the skin's red-brown), inside the almond, and wholly at its heart
	float eye = smoothstep(-0.17, -0.08, albedo.b - albedo.r) + (1.0 - smoothstep(0.08, 0.2, max(albedo.r, max(albedo.g, albedo.b))));
	float inside = 1.0 - smoothstep(1.08, 1.3, r);
	float heart = 1.0 - smoothstep(0.6, 0.85, r);
	float cover = clamp(max(eye, heart), 0.0, 1.0) * inside;
	float upper = smoothstep(shut - 0.07, shut + 0.07, d.y) * cover;
	// shut, the lower lid comes up under it to meet it
	float lower = (1.0 - smoothstep(shut - 0.07, shut + 0.07, d.y)) * cover * smoothstep(0.7, 1.0, lids);
	// the lashes along the edge: thickest in the middle, none at the corners
	float lash = (1.0 - smoothstep(0.03, 0.13, abs(d.y - shut + 0.02))) * (1.0 - smoothstep(0.55, 0.95, abs(d.x))) * inside;
	return vec3(upper, lash * smoothstep(0.0, 0.15, lids), lower);
}

// How much of this point is the eye itself (29 December): wet, so it takes a
// catchlight, which is most of what makes a face look back at you. eye_k is 0
// till the face is near enough for its frame to be kept (Figure3D._face_step).
uniform float eye_k = 0.0;
float eye_here(vec3 albedo, vec3 h) {
	if (eye_k < 0.001) {
		return 0.0;
	}
	vec2 a = vec2((h.x - lid_a.x) / lid_half.x, (h.y - lid_a.y) / lid_half.y);
	vec2 b = vec2((h.x - lid_b.x) / lid_half.x, (h.y - lid_b.y) / lid_half.y);
	float r = min(length(a), length(b));
	if (r > 1.0 || h.z < lid_a.z - 0.03) {
		return 0.0;
	}
	float eye = smoothstep(-0.2, -0.1, albedo.b - albedo.r) + (1.0 - smoothstep(0.08, 0.2, max(albedo.r, max(albedo.g, albedo.b))));
	return clamp(eye, 0.0, 1.0) * (1.0 - smoothstep(0.75, 1.0, r)) * eye_k;
}

// How much of a lid lies over this point (0..1, for the normal and the shine).
float lid_cover(vec3 albedo, vec3 h) {
	if (lids < 0.001) {
		return 0.0;
	}
	vec3 a = lid_one(albedo, h, lid_a);
	vec3 b = lid_one(albedo, h, lid_b);
	return max(max(a.x, a.z), max(b.x, b.z));
}

// The skin's colour with the lids drawn over it: the upper lid lighter where
// it rounds over the eye and shadowed at its edge, the lower a shade lighter
// again, and the lashes along the line where they meet.
vec3 lid_shade(vec3 albedo, vec3 h) {
	if (lids < 0.001) {
		return albedo;
	}
	vec3 res = albedo;
	for (int i = 0; i < 2; i++) {
		vec3 c = i == 0 ? lid_a : lid_b;
		vec3 l = lid_one(albedo, h, c);
		if (l.x + l.y + l.z < 0.001) {
			continue;
		}
		vec2 d = vec2((h.x - c.x) / lid_half.x, (h.y - c.y) / lid_half.y);
		float round_over = 1.0 - clamp(d.x * d.x * 0.6 + pow(max(d.y - 0.1, 0.0) * 0.9, 2.0), 0.0, 1.0);
		float near_edge = 1.0 - smoothstep(0.0, 0.35, d.y + 0.38 * (1.0 - d.x * d.x));
		// (and darker up towards the crease under the brow, as the skin over it is)
		float crease = smoothstep(0.35, 1.1, d.y);
		vec3 up = lid_col * (0.9 + 0.14 * round_over) * (1.0 - 0.12 * near_edge * lids) * (1.0 - 0.16 * crease);
		res = mix(res, up, l.x);
		res = mix(res, lid_col * 1.04, l.z);
		res = mix(res, lash_col, clamp(l.y, 0.0, 0.9));
	}
	return res;
}

// Where a point of the mesh is in the mouth's frame (before the jaw moves it).
vec3 jaw_h(vec3 v) {
	return (jaw_frame * vec4(v, 1.0)).xyz;
}

// The skin's colour with the open mouth's inside drawn over it.
vec3 mouth_shade(vec3 albedo, vec3 h) {
	if (jaw_open < 0.02 || mouth_k < 0.001) {
		return albedo;
	}
	float front = smoothstep(-0.08, -0.02, h.z);
	// across: the opening's lens, widest in the middle, shut at the corners
	float ax = abs(h.x) / max(mouth_half * 1.05, 0.005);
	float lens = clamp(1.0 - ax * ax, 0.0, 1.0);
	// up and down: the stretch of skin the jaw drew out (where `below`
	// climbs, jaw_move), most at its middle; and less of it opens the
	// further from the middle of the lips
	float below = smoothstep(0.003, -0.009, h.y);
	float mid = 1.0 - abs(2.0 * below - 1.0);
	float open = clamp(jaw_open * 1.4, 0.0, 1.0);
	float dark = pow(mid, 0.7) * sqrt(lens) * front * open * mouth_k;
	// it narrows as it closes: only the middle of the stretch at first
	dark *= smoothstep(1.0 - open * 0.9, 1.0, mid + 0.35 * lens);
	vec3 c = mix(albedo, mouth_dark, clamp(dark * 1.15, 0.0, 0.92));
	// the upper teeth: the top of the opening, under the upper lip, wide open
	float teeth = smoothstep(0.35, 0.75, open) * smoothstep(0.0, 0.25, below) * (1.0 - smoothstep(0.25, 0.5, below)) * lens * front;
	return mix(c, teeth_col, clamp(teeth * dark * 1.6 * teeth_k, 0.0, 0.55));
}

vec3 jaw_move(vec3 v) {
	vec3 p = v;

	if (jaw_open > 0.001 || abs(smile) > 0.001 || abs(brow_up) + abs(brow_in) > 0.001) {
		vec3 h = (jaw_frame * vec4(p, 1.0)).xyz;
		float front = smoothstep(-0.08, -0.02, h.z);
		if (abs(brow_up) + abs(brow_in) > 0.001) {
			mat3 back = inverse(mat3(jaw_frame));
			vec3 up = normalize(back[1]);
			vec3 across = normalize(back[0]) * sign(h.x);
			float ax = abs(h.x);
			// (the eye under it stays: the band falls away quicker below the brow)
			float dy = h.y - brow_y;
			// (squares written out: pow() of a number below zero is nothing at all on
			// some graphics cards, and every point under the brows went with it)
			float bq = dy / (dy < 0.0 ? 0.0085 : 0.016);
			float band = exp(-bq * bq);
			float span = 1.0 - smoothstep(0.05, 0.078, ax);
			float inner = 1.0 - smoothstep(0.01, 0.042, ax);
			float round_of = smoothstep(-0.12, -0.06, h.z);
			float lift = brow_up * 0.0055 + brow_in * (inner * 0.0062 - (1.0 - inner) * 0.0022);
			p += (up * lift * span + across * min(brow_in, 0.0) * 0.003 * inner * smoothstep(0.002, 0.01, ax)) * (band * round_of * mouth_size);
		}
		if (jaw_open > 0.001) {
			// (18 November, later, for talk: parting the skin on the very line
			// of the lips, with the opening drawn dark, was tried. These
			// faces have no ring of points round the mouth to part along:
			// the opening came out jagged, a black notch across the hero's
			// lip. So the skin is still drawn out smoothly over a centimetre
			// from the lips down, as it was for the porridge.)
			float below = smoothstep(0.003, -0.009, h.y);
			float chin = smoothstep(-0.09, -0.05, h.y);
			float side = 1.0 - smoothstep(0.03, 0.06, abs(h.x));
			p += jaw_way * (jaw_drop * mouth_size * jaw_open * below * chin * front * side);
		}
		if (abs(smile) > 0.001) {
			// the mouth's own ways, in the mesh's space
			mat3 back = inverse(mat3(jaw_frame));
			vec3 across = normalize(back[0]) * sign(h.x);
			vec3 up = normalize(back[1]);
			vec3 out_of = normalize(back[2]);
			float ax = abs(h.x);
			vec2 cq = vec2((ax - mouth_half) / 0.011, h.y / 0.011);
			vec2 kq = vec2((ax - mouth_half * 1.4) / 0.02, (h.y - 0.022) / 0.018);
			float corner = exp(-dot(cq, cq));
			float cheek = exp(-dot(kq, kq));
			p += (up * 0.0048 + across * 0.0032 - out_of * 0.002) * (corner * front * smile * mouth_size);
			p += (up * 0.0022 + out_of * 0.0012) * (cheek * front * smile * mouth_size);
		}
	}
	return p;
}

// The hero's hands closing (18 November, Gary's yes: "let the hero's
// fingers bend ... so he can close his own hand"). His model's finger bones
// sit in a heap at his knuckles and his skin doesn't follow them
// (Figure3D.FROZEN), so his fingers are curled here instead: every point
// of the hand beyond its knuckle line is bent round towards the palm as a
// rod bends, more the further out it is, `grip` 0 open (as modelled, in
// its relaxed curl) to 1 a closed fist (GRIP_MOST at the fingertips). Each
// hand's frame is its knuckle line's middle, x across, y along the
// fingers, z out of the palm (Figure3D.HANDS, from his skin), in metres;
// hand_back its inverse.
uniform float grip_l = 0.0;
uniform float grip_r = 0.0;
uniform mat4 hand_frame_l = mat4(1.0);
uniform mat4 hand_back_l = mat4(1.0);
uniform mat4 hand_frame_r = mat4(1.0);
uniform mat4 hand_back_r = mat4(1.0);
uniform vec2 hand_size_l = vec2(0.09, 0.06);   // the fingers' length, the hand's half width
uniform vec2 hand_size_r = vec2(0.09, 0.06);
const float GRIP_MOST = 2.4;

void hand_curl(inout vec3 v, inout vec3 nrm, mat4 fr, mat4 back, float grip, vec2 size) {
	vec3 h = (fr * vec4(v, 1.0)).xyz;
	if (h.y <= 0.0 || h.y > size.x * 1.5 || abs(h.x) > size.y * 1.2 || abs(h.z) > 0.035) {
		return;
	}
	float k = grip * (1.0 - smoothstep(size.y, size.y * 1.2, abs(h.x))) * (1.0 - smoothstep(0.025, 0.035, abs(h.z)));
	if (k < 0.001) {
		return;
	}
	// a rod of length size.x bent through GRIP_MOST * k: its radius
	float r = size.x / (GRIP_MOST * k);
	float th = min(h.y, size.x * 1.2) / r;
	float rz = r - h.z;
	vec3 hb = vec3(h.x, rz * sin(th), r - rz * cos(th));
	// (past the fingertips' length it goes straight on)
	hb.yz += vec2(cos(th), sin(th)) * max(h.y - size.x * 1.2, 0.0);
	v = (back * vec4(hb, 1.0)).xyz;
	vec3 nh = mat3(fr) * nrm;
	float c = cos(th);
	float sn = sin(th);
	nh = vec3(nh.x, c * nh.y - sn * nh.z, sn * nh.y + c * nh.z);
	nrm = normalize(mat3(back) * nh);
}

void hands_move(inout vec3 v, inout vec3 nrm) {
	if (grip_l > 0.001) {
		hand_curl(v, nrm, hand_frame_l, hand_back_l, grip_l, hand_size_l);
	}
	if (grip_r > 0.001) {
		hand_curl(v, nrm, hand_frame_r, hand_back_r, grip_r, hand_size_r);
	}
}

// Sweat (3 December, night, Gary's "3": his face and neck wet as he wakes
// from the nightmare in the attic, drying as he gets his breath back). The
// skin's own shine turned up (its roughness down), the skin a shade darker
// as wet skin is, and beads of it standing on the skin: drawn, not modelled,
// as tiny domes whose slopes bend the light (the normal), each with a
// highlight of its own. Where: the face, brow and neck (in the mouth's
// frame, as the lids), on the skin's own colour (warm, neither as dark as
// hair and brows nor as pale as the eyes' whites; not the cloth); wettest
// on the brow, the upper lip and down the neck. sweat 0 (the default) is
// dry and costs nothing. sweat_debug paints where it is green (the tests).
uniform float sweat = 0.0;
uniform bool sweat_debug = false;
// (the beads: a few mm across at the hero's size, about one to a cell)
const float SWEAT_CELL = 0.0062;

// How much a colour is the skin's (0..1): warm, neither as dark as hair and
// brows nor as pale as the eyes' whites.
float sweat_skin(vec3 albedo) {
	float warm = smoothstep(0.035, 0.1, albedo.r - albedo.b);
	float lum = dot(albedo, vec3(0.3, 0.59, 0.11));
	return warm * smoothstep(0.1, 0.17, lum) * (1.0 - smoothstep(0.7, 0.85, lum));
}

// The skin of the face and the neck (not red hair, nor a brown coat), while the
// face's frame is kept (eye_k).
float face_skin(vec3 albedo, vec3 h) {
	if (eye_k < 0.001) {
		return 0.0;
	}
	float there = 1.0 - smoothstep(0.1, 0.17, length((h - vec3(0.0, 0.04, -0.06)) * vec3(1.0, 0.8, 1.0)));
	return sweat_skin(albedo) * (1.0 - smoothstep(0.36, 0.46, albedo.r - albedo.b)) * there * eye_k;
}

// How wet the skin is at the point at h (0..1).
float sweat_here(vec3 albedo, vec3 h) {
	if (sweat < 0.001) {
		return 0.0;
	}
	vec3 hd = (h - vec3(0.0, 0.055, -0.1)) / vec3(0.125, 0.175, 0.165);
	float head = 1.0 - smoothstep(0.82, 1.0, length(hd));
	vec2 nk = vec2(h.x / 0.09, (h.z + 0.115) / 0.105);
	float neck = (1.0 - smoothstep(0.8, 1.05, length(nk))) * smoothstep(-0.31, -0.25, h.y) * (1.0 - smoothstep(-0.03, 0.03, h.y));
	float where = max(head, neck);
	if (where < 0.001) {
		return 0.0;
	}
	float skin = sweat_skin(albedo);
	float brow = smoothstep(0.1, 0.135, h.y) * smoothstep(-0.06, -0.02, h.z);
	float lip = (1.0 - smoothstep(0.015, 0.035, abs(h.y - 0.02))) * (1.0 - smoothstep(0.02, 0.045, abs(h.x))) * smoothstep(-0.03, 0.0, h.z);
	float more = 0.72 + 0.28 * max(max(brow, lip), neck);
	return clamp(sweat * where * skin * more, 0.0, 1.0);
}

// Where beads stand (0..1): the brow and the temples and down the neck;
// elsewhere (the cheeks, the nose, the lip) the shine alone.
float sweat_beads_here(vec3 h) {
	// (3 December, night: none over the lip, where drawn this small they read
	// as spots; its shine is enough there)
	float brow = smoothstep(0.095, 0.13, h.y);
	float neck = 1.0 - smoothstep(-0.07, -0.03, h.y);
	return max(brow, neck * 0.7);
}

float sweat_hash(vec3 p) {
	return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}

// The beads at h, where it's `wet`: [how high the bead is here (in the
// mouth frame's metres), how much of a bead this point is on (0..1)].
vec2 sweat_bead(vec3 h, float wet) {
	if (wet < 0.02) {
		return vec2(0.0);
	}
	vec3 p = h / SWEAT_CELL;
	vec3 ip = floor(p);
	float pick = sweat_hash(ip);
	// (more of them the wetter it is, and only where they stand)
	if (pick > wet * 0.5 * sweat_beads_here(h)) {
		return vec2(0.0);
	}
	vec3 c = ip + 0.5 + (vec3(sweat_hash(ip + 3.1), sweat_hash(ip + 7.7), sweat_hash(ip + 11.3)) - 0.5) * 0.3;
	float r = mix(0.2, 0.38, sweat_hash(ip + 5.3)) * (0.7 + 0.3 * wet);
	float d = length(p - c);
	if (d >= r) {
		return vec2(0.0);
	}
	// (a low dome, flattest at its rim, so its edge isn't a dark ring; what
	// shows of it is its highlight)
	float u = d / r;
	float dome = (1.0 - u * u) * (1.0 - u * u) * r;
	return vec2(dome * SWEAT_CELL * 0.3, 1.0 - smoothstep(0.55, 1.0, u));
}

// A drop of sweat running down the side of his face (3 December, night,
// Gary's "2 yes": as he sits holding his neck): from under the hair at the
// temple to the jaw along drip_p (points on the skin there, drip_n its
// normal, both in the mouth's frame: tools/wet_hair.py measured them off his
// mesh), drip the way down it it's come (0..1; below 0, none). The drop a
// teardrop, round below and drawn out above, standing off the skin; a thin
// wet line left behind it; drip_left how much of that's left (it dries).
uniform float drip = -1.0;
uniform float drip_left = 1.0;
uniform vec3 drip_p[7];
uniform vec3 drip_n[7];

// [the drop's height here, how much of the drop this point is on, how much
// of the wet line] (0 where there's none).
vec3 sweat_drip(vec3 h) {
	if (drip < 0.0 || drip_left < 0.001) {
		return vec3(0.0);
	}
	vec3 mid = (drip_p[0] + drip_p[6]) * 0.5;
	if (distance(h, mid) > distance(drip_p[0], drip_p[6]) * 0.5 + 0.03) {
		return vec3(0.0);
	}
	float total = 0.0;
	for (int i = 0; i < 6; i++) {
		total += distance(drip_p[i], drip_p[i + 1]);
	}
	float best = 1.0;
	float s_at = 0.0;
	float acc = 0.0;
	for (int i = 0; i < 6; i++) {
		vec3 a = drip_p[i];
		vec3 ab = drip_p[i + 1] - a;
		float l = length(ab);
		float t = clamp(dot(h - a, ab) / max(l * l, 1e-8), 0.0, 1.0);
		vec3 off = h - (a + ab * t);
		vec3 n = normalize(mix(drip_n[i], drip_n[i + 1], t));
		float dn = dot(off, n);
		float dt = length(off - n * dn);
		if (abs(dn) < 0.009 && dt < best) {
			best = dt;
			s_at = acc + t * l;
		}
		acc += l;
	}
	if (best > 0.008) {
		return vec3(0.0);
	}
	float head_s = drip * total;
	float trail = 0.0;
	if (s_at < head_s) {
		float w = 0.0016 + 0.0008 * (s_at / max(head_s, 1e-4));
		trail = (1.0 - smoothstep(w * 0.3, w, best)) * smoothstep(0.0, 0.006, s_at) * drip_left;
	}
	// (growing out from under the hair as it starts; gone off his jaw at the end)
	float drop_k = smoothstep(0.0, 0.05, drip) * (1.0 - smoothstep(0.95, 1.0, drip)) * drip_left;
	float ds = s_at - head_s;
	vec2 e = vec2(ds / (ds > 0.0 ? 0.0032 : 0.0064), best / 0.0034);
	float r = length(e);
	float hgt = max(0.0, 1.0 - r * r);
	// (a dome of a drop: every way's slope in it, so somewhere on it always
	// catches the light, as a drop does)
	return vec3(hgt * hgt * 0.002 * drop_k, (1.0 - smoothstep(0.75, 1.0, r)) * drop_k, trail);
}

// The front of his hair wet (3 December, night, Gary's "3 yes"): stuck down
// onto his forehead and temples, darker and shinier, as wet as he is
// (smoothstep(0, 0.5, sweat)). Each hair vertex's pressing down (onto the
// skin behind it, along that skin's normal), its wetness, the skin's normal
// and how far it turns to it are read by its number from wet_hair_tex (two
// texels a vertex, wet_hair_row a row: scripts/world/wet_hair.gd, made by
// tools/wet_hair.py off his mesh); wet_hair_row 0, no model of his: none.
uniform sampler2D wet_hair_tex : filter_nearest, repeat_disable;
uniform int wet_hair_row = 0;
varying float wet_hair_k;

// (returns how wet the hair is there, for wet_hair_k: a varying is set in
// vertex() itself)
float wet_hair(int id, inout vec3 v, inout vec3 nrm) {
	if (sweat < 0.001 || wet_hair_row <= 0) {
		return 0.0;
	}
	int t = id * 2;
	vec4 a0 = texelFetch(wet_hair_tex, ivec2(t % wet_hair_row, t / wet_hair_row), 0);
	if (a0.w <= 0.0) {
		return 0.0;
	}
	float k = smoothstep(0.0, 0.5, sweat);
	vec4 a1 = texelFetch(wet_hair_tex, ivec2((t + 1) % wet_hair_row, (t + 1) / wet_hair_row), 0);
	mat3 back = inverse(mat3(jaw_frame));
	v += back * a0.xyz * k;
	if (a1.w > 0.0) {
		nrm = normalize(mix(nrm, normalize(back * a1.xyz), a1.w * k));
	}
	return a0.w * k;
}

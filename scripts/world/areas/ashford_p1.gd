class_name AshfordP1
extends RefCounted
## Prologue P1 on foot, as Master Script v3 has it (docs/script/v3_prologue_p1.md):
## the opening (the attic and its cracked mirror, Bram in the taproom, the
## lantern crate carried to the green, the last lantern hung on the Great
## Lantern's top hook) and the staging for the scenes on the green that
## ashford.gd's talk trees call for: Tam's barrel and his letter, Nell's
## bench, Tilly's moth, Corin's mam and the drum. The words are in ashford.gd;
## this file moves people and things.
##
## Bram teaches the controls in his own words while the Objective line names
## the button for the device in hand (WorldCoach). Every step is gated: it
## waits until it's done, and nothing else can be done meanwhile (no talking
## to anyone else, no pause square until he's mentioned it).
##
## Progress through the opening is saved in the flag p1_stage ("attic",
## "taproom", "street", "green"), so a game closed part-way picks up at the
## start of the part it was in; "ash_started" means it's done.

const STAGES := ["attic", "taproom", "street", "green"]

## The lantern crate: Gary's model (AshfordVillage.make_crate(), 1.11 m
## across as made) at a size one person carries in both arms, its lid left
## off so the lanterns show; a drawn crate if the model isn't there.
const CRATE_SCALE := 0.55
## How far in front of the player's feet the crate goes down at the Lantern
## (m): with their feet clear of it, and near enough to set it down from a
## crouch.
const CRATE_DOWN := 0.66
## How far into the "sit" clip a crouch is (knees bent, back over, hands
## low): putting something down on the ground.
const CROUCH := 0.17
const CRATE_CUT := 0.76            # the model's height (m, as made) above which the lid is left off
## (21 December) Gary's open-topped lantern crate (lantern_crate.glb, the 4K
## remake: Tripo made it lying on its side, open towards the front, so it was
## stood up, tools/slim_glb.py --rot x:-90; its base at 0, its rope handles
## on the front corners) at 60 cm across, a centimetre narrower than the old
## one, so the hands go to its ends as they did (tests/crate_take_probe: the
## same 8.2 cm from the marks, nothing into the wood): no lid to cut off, thin
## walls, the lanterns packed in two layers inside it with the top layer's
## tops at the rim. The closed crates round the village keep crate.glb.
const LANTERN_CRATE_MODEL := "res://assets/models/ashford/lantern_crate.glb"
const LANTERN_CRATE_SCALE := 0.6
## Its size as made (model units: 1.0 across, 0.898 high, 0.879 deep), and
## the inside's half width and half depth (its floor boards are 0.08 up).
const LANTERN_CRATE_MADE := Vector3(1.0, 0.898, 0.879)
const LANTERN_CRATE_INSIDE := Vector2(0.40, 0.32)
## Where the crate rides in the player's arms (their own frame), and where
## their hands go on it.
const CRATE_HOLD := Vector3(0.0, 0.86, 0.34)
## How far off the crate's sides the hands' marks are (m).
const CRATE_HAND_OFF := 0.04

## The Great Lantern's hoist: the top hook at the east end of its crossbeam,
## a pulley there, and the line down to a hook at hand height (from the
## Lantern's foot). The player stands south of the low hook to use it.
## (22 December: the low hook and where he stands at it a hand's width
## nearer the Lantern, 2.12 and 2.32 from 2.3 and 2.5, so the yoke that hangs
## there now and the lantern on its east hook are clear of the stake.)
const TOP_HOOK := Vector3(1.32, 6.05, 0.0)
const LOW_HOOK := Vector3(2.12, 1.45, 0.42)
const HOOK_STAND := Vector3(2.32, 0.0, 1.12)
## The stake the hoist's hauling end is made fast to, clear of the Lantern's stone foot.
const STAKE := Vector3(2.7, 0.0, 0.42)
## The cleat the hauling end is made fast to, from the stake's foot.
const CLEAT := Vector3(-0.09, 1.12, 0.0)
## How close (m) the player has to be to use something they walk up to.
const REACH := 1.5

## Set dressing on the green: Bram's stool by the Lantern, Nell's bench by the
## well (facing the dancing), the festival drum by Corin, and where Corin's
## mam watches from (the bakery: the cottage north-west of the green).
const STOOL := Vector3(3.5, 0, 2.95)
const BENCH := Vector3(-3.7, 0, 1.75)
const BENCH_YAW := 2.62            # its seat faces north-north-east, towards the dancers
const DANCE := Vector3(-1.4, 0, -3.7)
const DRUM := Vector3(-9.8, 0, -1.35)
const KIDS := [["p1_kid_a", "child_b", Vector3(-7.5, 0, -3.3)], ["p1_kid_b", "girl", Vector3(-9.4, 0, -3.5)],
	["p1_kid_c", "child", Vector3(-7.4, 0, -1.4)]]
## (27 October: the fourth was a courtier cut-out, a Solhaven look and the
## last flat figure at the dance; the trader's model dances instead, and the
## refugee look is Gary's travel-worn woman now)
const DANCERS := [["p1_dance_a", "farmer"], ["p1_dance_b", "refugee"], ["p1_dance_c", "merchant"], ["p1_dance_d", "trader"]]


static func village(w: World) -> AshfordVillage:
	return w.get_meta("village") as AshfordVillage


## A meta value, or null if it isn't set (get_meta(key, null) complains).
static func meta(o: Object, key: String) -> Variant:
	return o.get_meta(key) if o != null and o.has_meta(key) else null


static func coach(w: World) -> WorldCoach:
	return WorldCoach.of(w.hud)


# ================================================================== props ===

## How big the lanterns packed in the crate are (the bunting's lantern mesh
## scaled; the ones hung about the green are 0.62).
const PACKED_SCALE := 0.5
## Gary's open crate (21 December): its lanterns a touch smaller (18 cm
## across, the four of a layer side by side inside it), and how far down the
## lower layer hangs from the top one (m): a lantern's height and a gap, its
## bottoms on the floor boards.
const CRATE_PACKED := 0.45
const PACKED_LAYER := 0.28


## The widest a packed lantern is (m): the mesh's top radius at PACKED_SCALE.
static func paper_lantern_size() -> float:
	return 0.2 * PACKED_SCALE


## A paper lantern (the village's own, as on the bunting), glowing; its
## origin is the ring at its top, where it hangs from. `size` scales the
## body (the bunting's 0.62 by default).
static func paper_lantern(v: AshfordVillage, energy := 1.0, size := 0.62) -> Node3D:
	var n := Node3D.new()
	n.name = "PaperLantern"
	var mat: ShaderMaterial = (v.mats.lantern as ShaderMaterial).duplicate()
	# (unlit by day, lit as the light goes: AshfordVillage.lit_by_night)
	mat.set_shader_parameter("energy", 2.2 * energy * v.night_lamps())
	v.lit_by_night.append([mat, 2.2 * energy])
	var body := v.multimesh(n, v.lantern_mesh(), mat, [Transform3D(Basis().scaled(Vector3.ONE * size), Vector3(0, -0.04 - 0.26 * size, 0))],
		[Color(1.0, 0.5 + 0.15 * v.rng.randf(), 0.16, v.rng.randf())], false)
	body.name = "Paper"
	# (21 December, the critic's G2: the dark cap scaled with the lantern, so
	# paper shows round it on a small one as on the bunting's; at the packed
	# size it was as wide as the lantern and they read as black tins)
	var cap := size / 0.62
	v.cyl(n, 0.05 * cap, 0.1 * cap, 0.03, Vector3(0, -0.04, 0), v.mats.dark, 10)
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.012
	tm.outer_radius = 0.026
	ring.mesh = tm
	ring.rotation.x = PI * 0.5
	ring.material_override = v.mats.metal
	n.add_child(ring)
	return n


## The lantern crate, open at the top, with "L" and "R" holds on its sides
## for the hands of whoever carries it. Its origin is the middle of its base.
static func crate(v: AshfordVillage) -> Node3D:
	var n := Node3D.new()
	n.name = "LanternCrate"
	var w := 0.61
	var d := 0.51
	var h := 0.47
	var inside := Vector2(0.5 * 0.5, 0.38 * 0.5)   # (the inside's half width and depth, m)
	var layers := 1
	if ResourceLoader.exists(LANTERN_CRATE_MODEL):
		var lc: Node3D = (load(LANTERN_CRATE_MODEL) as PackedScene).instantiate()
		lc.name = "Crate"
		lc.scale = Vector3.ONE * LANTERN_CRATE_SCALE
		n.add_child(lc)
		for mi: MeshInstance3D in lc.find_children("*", "MeshInstance3D", true, false):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		w = LANTERN_CRATE_MADE.x * LANTERN_CRATE_SCALE
		h = LANTERN_CRATE_MADE.y * LANTERN_CRATE_SCALE
		d = LANTERN_CRATE_MADE.z * LANTERN_CRATE_SCALE
		inside = LANTERN_CRATE_INSIDE * LANTERN_CRATE_SCALE
		layers = 2
	elif ResourceLoader.exists(AshfordVillage.CRATE_MODEL):
		var made := v.make_crate()
		made.scale = Vector3.ONE * CRATE_SCALE
		n.add_child(made)
		for mi: MeshInstance3D in made.find_children("*", "MeshInstance3D", true, false):
			for s in mi.mesh.get_surface_count():
				var m := mi.get_active_material(s)
				if m is StandardMaterial3D:
					mi.set_surface_override_material(s, _lidless(m as StandardMaterial3D))
		w = AshfordVillage.CRATE_SIZE.x * CRATE_SCALE
		d = AshfordVillage.CRATE_SIZE.z * CRATE_SCALE
		h = CRATE_CUT * CRATE_SCALE
	else:
		# planks round an open box, a darker inside
		v.box(n, Vector3(w - 0.04, 0.03, d - 0.04), Vector3(0, 0.03, 0), v.mats.wood_h)
		for s in [-1.0, 1.0]:
			v.box(n, Vector3(w, h, 0.03), Vector3(0, h * 0.5, s * (d * 0.5 - 0.015)), v.mats.wood_h)
			v.box(n, Vector3(0.03, h, d), Vector3(s * (w * 0.5 - 0.015), h * 0.5, 0), v.mats.wood)
			for t in [-1.0, 1.0]:
				v.box(n, Vector3(0.05, h + 0.02, 0.05), Vector3(s * (w * 0.5 - 0.02), h * 0.5 + 0.01, t * (d * 0.5 - 0.02)), v.mats.beam_v)
	# the paper lanterns packed in it, their tops showing (2 November, Gary:
	# "lanterns in the crate show through the crate": Gary's crate's walls
	# are thick, its inside only 0.5 by 0.38 m at this size, and the
	# lanterns, a fifth wider than the ones on the bunting and tipped over up
	# to nine degrees, stood through its sides; they're the bunting's size
	# now, packed inside its walls, and only a touch askew)
	var packed := paper_lantern_size()
	var p_in := Vector2(inside.x - packed * 1.05, inside.y - packed * 1.05)
	var spots := [Vector3(-p_in.x, 0, -p_in.y), Vector3(p_in.x, 0, -p_in.y), Vector3(-p_in.x, 0, p_in.y), Vector3(p_in.x, 0, p_in.y), Vector3(0.0, 0.03, 0.0)]
	var l_size := PACKED_SCALE
	if layers > 1:
		# (21 December: Gary's open crate shows its inside, so it's full: two
		# layers of four, two by two, a touch smaller than the old crate's
		# (CRATE_PACKED, 18 cm across) so the four of a layer fit its inside
		# side by side with a little to spare; the critic's G1 of that night:
		# seven 20 cm lanterns in a layer, 13.5 cm apart, went into each
		# other and read as one yellow block. The lower layer is under the
		# top one, its bottoms on the floor boards.)
		l_size = CRATE_PACKED
		var r := 0.2 * l_size   # (the body's widest, its top)
		var gx := minf(r * 1.33, inside.x - r - 0.005)
		var gz := minf(r * 1.06, inside.y - r - 0.004)
		spots = []
		for drop in [0.0, PACKED_LAYER]:
			for q in [Vector3(-gx, 0, -gz), Vector3(gx, 0, -gz), Vector3(-gx, 0, gz), Vector3(gx, 0, gz)]:
				spots.append(q - Vector3(0, drop, 0))
	for p in spots:
		var l := paper_lantern(v, 0.55, l_size)
		l.position = Vector3(p.x, h + 0.06 + p.y, p.z)
		l.rotation = Vector3(v.rng.randf_range(-0.06, 0.06), v.rng.randf() * TAU, v.rng.randf_range(-0.06, 0.06))
		l.name = "Packed"
		l.set_meta("packed", true)
		n.add_child(l)
	# (the hands' marks off its sides: CRATE_HAND_OFF. 18 November, Gary's
	# yes to the small glitches: at 2 cm his fingers, curled as the clip has
	# them, went 1.9 cm into the wood as he walked off with it)
	for s in [["L", 1.0], ["R", -1.0]]:
		var g := Node3D.new()
		g.name = String(s[0])
		g.position = Vector3(float(s[1]) * (w * 0.5 + CRATE_HAND_OFF), h * 0.55, 0.0)
		n.add_child(g)
	n.set_meta("size", Vector3(w, h, d))
	return n


## Gary's crate's wood, with everything above CRATE_CUT left out: the lid off.
static func _lidless(src: StandardMaterial3D) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode cull_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float cut = 0.76;
uniform float rough = 0.91;
varying float ly;
void vertex() { ly = VERTEX.y; }
void fragment() {
	if (ly > cut) { discard; }
	vec3 c = texture(tex, UV).rgb * tint.rgb;
	ALBEDO = FRONT_FACING ? c : c * 0.55;
	ROUGHNESS = rough;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("tex", src.albedo_texture)
	m.set_shader_parameter("tint", src.albedo_color)
	m.set_shader_parameter("cut", CRATE_CUT)
	m.set_shader_parameter("rough", src.roughness)
	return m


## A folded letter sealed in red wax ("a coin crossed with a key").
static func letter(v: AshfordVillage) -> Node3D:
	var n := Node3D.new()
	n.name = "Letter"
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color(0.88, 0.82, 0.68)
	paper.roughness = 0.9
	paper.emission_enabled = true
	paper.emission = Color(0.16, 0.14, 0.1)
	v.box(n, Vector3(0.14, 0.095, 0.006), Vector3.ZERO, paper)
	var wax := StandardMaterial3D.new()
	wax.albedo_color = Color(0.55, 0.06, 0.05)
	wax.roughness = 0.4
	var seal := Node3D.new()
	seal.name = "Seal"
	seal.position = Vector3(0, -0.005, 0.005)
	n.add_child(seal)
	v.cyl(seal, 0.016, 0.016, 0.006, Vector3.ZERO, wax, 12, Vector3(PI * 0.5, 0, 0))
	return n


## Two worn card boxes, strapped together: Corin's decks.
static func card_boxes(v: AshfordVillage) -> Node3D:
	var n := Node3D.new()
	n.name = "CardBoxes"
	var cols := [Color(0.42, 0.16, 0.08), Color(0.3, 0.2, 0.12)]
	for i in 2:
		var m := StandardMaterial3D.new()
		m.albedo_color = cols[i]
		m.roughness = 0.8
		v.box(n, Vector3(0.075, 0.1, 0.04), Vector3(0, 0, (i - 0.5) * 0.042), m)
	v.box(n, Vector3(0.08, 0.012, 0.09), Vector3(0, 0.02, 0), v.mats.dark)
	return n


## The festival drum: a wide hoop of wood, two skins, a strap.
static func drum(v: AshfordVillage) -> Node3D:
	var n := Node3D.new()
	n.name = "FestivalDrum"
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.86, 0.8, 0.66)
	skin.roughness = 0.8
	v.cyl(n, 0.3, 0.3, 0.26, Vector3.ZERO, v.mats.door_red, 20, Vector3(PI * 0.5, 0, 0))
	for s in [-1.0, 1.0]:
		v.cyl(n, 0.31, 0.31, 0.012, Vector3(0, 0, s * 0.135), skin, 20, Vector3(PI * 0.5, 0, 0))
		v.cyl(n, 0.322, 0.322, 0.03, Vector3(0, 0, s * 0.12), v.mats.wood, 20, Vector3(PI * 0.5, 0, 0))
	for s in [["L", 1.0], ["R", -1.0]]:
		var g := Node3D.new()
		g.name = String(s[0])
		g.position = Vector3(float(s[1]) * 0.3, 0.02, 0.0)
		n.add_child(g)
	return n


## Puts `node` on one of a 3D figure's bones (a letter in Tam's shirt pocket,
## Corin's card boxes at his hip), `at` and `rot` in the bone's own space.
## Returns the attachment, so it can be taken off again.
static func attach(f, bone: String, node: Node3D, at := Vector3.ZERO, rot := Vector3.ZERO) -> Node3D:
	if not (f is Figure3D):
		return null
	var sk := (f as Figure3D).model.find_child("Skeleton3D", true, false) as Skeleton3D
	if sk == null or sk.find_bone(bone) < 0:
		return null
	var ba := BoneAttachment3D.new()
	ba.name = "P1_" + bone
	ba.bone_name = bone
	sk.add_child(ba)
	if node.get_parent() != null:
		node.get_parent().remove_child(node)
	ba.add_child(node)
	node.position = at
	node.rotation = rot
	ba.set_meta("p1_prop", true)
	return ba


## A soft glow and a slowly breathing ring round something that can be used
## now ("When something will let you use it, it lights up a touch").
## Returns the glow; free it (or call unlight) when the step is done.
static func light_up(v: AshfordVillage, parent: Node3D, at: Vector3, size := 0.5) -> Node3D:
	var n := Node3D.new()
	n.name = "UseGlow"
	parent.add_child(n)
	n.position = at
	var g := v.glow_sprite(n, Vector3.ZERO, Color(1.0, 0.8, 0.4), size, 0.75)
	g.name = "Glow"
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = size * 0.42
	tm.outer_radius = size * 0.5
	ring.mesh = tm
	var rm := StandardMaterial3D.new()
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.albedo_color = Color(1.0, 0.82, 0.42, 0.85)
	rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	rm.no_depth_test = true
	ring.material_override = rm
	ring.rotation.x = PI * 0.5
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.name = "Ring"
	n.add_child(ring)
	var tw := n.create_tween().set_loops()
	tw.tween_property(n, "scale", Vector3.ONE * 1.18, 0.7).set_trans(Tween.TRANS_SINE)
	tw.tween_property(n, "scale", Vector3.ONE, 0.7).set_trans(Tween.TRANS_SINE)
	return n


## A wrong tap: the glow flares, so the eye finds it.
static func flare(glow: Node3D) -> void:
	if glow == null or not is_instance_valid(glow):
		return
	var g := glow.get_node_or_null("Glow") as Node3D
	if g == null:
		return
	if not g.has_meta("s0"):
		g.set_meta("s0", g.scale)
	var s0: Vector3 = g.get_meta("s0")
	var tw := g.create_tween()
	tw.tween_property(g, "scale", s0 * 2.2, 0.12)
	tw.tween_property(g, "scale", s0, 0.4).set_trans(Tween.TRANS_SINE)


# ============================================================ the green ===

## The festival on the green before the player gets there: Bram's stool,
## Nell's bench, the drum by Corin, the hoist on the Great Lantern with
## lanterns already on the lower hooks and the top hook empty, the dancers
## round by the fiddler, children with paper lanterns round Corin, and
## Corin's mam at the bakery door. (Gone again at midnight: undress.)
static func dress(w: World) -> void:
	var v := village(w)
	if v == null or v.has_meta("p1_dressed"):
		return
	v.set_meta("p1_dressed", true)
	var g := Node3D.new()
	g.name = "P1Dressing"
	v.add_child(g)
	v.set_meta("p1_root", g)
	# Bram's stool by the Lantern
	var st := STOOL
	st.y = v.height(st.x, st.z)
	v.cyl(g, 0.21, 0.18, 0.46, st + Vector3(0, 0.23, 0), v.mats.wood, 14)
	v.solid_round(st, 0.25)
	# Nell's bench by the well, facing the dancing
	var bn := Node3D.new()
	bn.name = "NellsBench"
	g.add_child(bn)
	bn.position = Vector3(BENCH.x, v.height(BENCH.x, BENCH.z), BENCH.z)
	bn.rotation.y = BENCH_YAW
	v.box(bn, Vector3(1.7, 0.07, 0.42), Vector3(0, 0.44, 0), v.mats.wood_h)
	v.box(bn, Vector3(1.7, 0.32, 0.06), Vector3(0, 0.66, -0.2), v.mats.wood_h, Vector3(-0.15, 0, 0))
	for s in [-1.0, 1.0]:
		v.box(bn, Vector3(0.08, 0.44, 0.38), Vector3(s * 0.7, 0.22, 0), v.mats.beam_v)
	# (the bench and the lantern post at its east end)
	v.solid_box(bn.position + Basis(Vector3.UP, BENCH_YAW) * Vector3(0.12, 1.0, 0), Vector3(2.05, 2.0, 0.6), BENCH_YAW)
	v.set_meta("p1_bench", bn)
	# a lantern on a post at its end, so Nell isn't sat in the dark
	v.box(bn, Vector3(0.08, 1.7, 0.08), Vector3(1.05, 0.85, -0.12), v.mats.beam_v)
	v.box(bn, Vector3(0.36, 0.05, 0.05), Vector3(0.9, 1.68, -0.12), v.mats.beam_v)
	var bl := paper_lantern(v)
	bn.add_child(bl)
	bl.position = Vector3(0.76, 1.64, -0.12)
	var bll := OmniLight3D.new()
	bll.light_color = Color(1.0, 0.64, 0.32)
	bll.light_energy = 1.6
	bll.omni_range = 5.5
	bll.position = Vector3(0.6, 1.3, 0.4)
	bn.add_child(bll)
	v.house_lights.append(bll)   # (out by day: set_daylight)
	bll.visible = v.night_lamps() > 0.1
	# the drum on the grass by Corin
	var dr := drum(v)
	g.add_child(dr)
	dr.position = Vector3(DRUM.x, v.height(DRUM.x, DRUM.z) + 0.31, DRUM.z)
	dr.rotation.y = 0.5
	v.set_meta("p1_drum", dr)
	_dress_hoist(v, g)


## The Great Lantern's hooks: lanterns already on its lower hooks and the
## west end of the crossbeam; on the east end the empty top hook with a
## pulley, its line running down past the Lantern's stone foot to a hook at
## hand height, and the hauling end down to a stake beside it.
static func _dress_hoist(v: AshfordVillage, g: Node3D) -> void:
	var base := Vector3(0, v.height(0, 0), 0)
	var hoist := Node3D.new()
	hoist.name = "Hoist"
	g.add_child(hoist)
	hoist.position = base
	v.set_meta("p1_hoist", hoist)
	# the lanterns already up
	# (29 December, Gary: "what do those lanterns go up to they now just sit in
	# the air random with no other ones". They did: the pulley was a wheel in
	# the air 19 cm past the end of the crossbeam, with nothing holding it, the
	# west lantern hung off nothing the same way, and the ones lower down stood
	# clear of the pole. Now an iron arm comes off each end of the crossbeam, a
	# second beam crosses it well below, and the village's own bunches hang from
	# its three ends already: the player's three go up alone to the top one)
	_iron_arm(v, hoist, 1.0)
	var oak := StandardMaterial3D.new()   # (the colour of the model's own beam)
	oak.albedo_color = Color(0.46, 0.31, 0.19)
	oak.roughness = 0.95
	v.box(hoist, Vector3(0.2, 0.2, 2.44), Vector3(0, CROSS_Y, 0), oak)
	v.box(hoist, Vector3(1.22, 0.2, 0.2), Vector3(-0.61, CROSS_Y, 0), oak)
	v.box(hoist, Vector3(0.07, 0.225, 0.225), Vector3(-1.13, CROSS_Y, 0), v.mats.metal)
	for sz in [-1.0, 1.0]:
		v.box(hoist, Vector3(0.225, 0.225, 0.07), Vector3(0, CROSS_Y, sz * 1.13), v.mats.metal)
	for at in [Vector3(-1.13, CROSS_Y - 0.1, 0), Vector3(0, CROSS_Y - 0.1, -1.13), Vector3(0, CROSS_Y - 0.1, 1.13)]:
		_village_bunch(v, hoist, at, rope_mat())
	for p in [Vector3(0.0, 4.1, 0.42), Vector3(0.0, 4.1, -0.42), Vector3(-0.42, 3.3, 0.0), Vector3(0.0, 2.75, -0.42)]:
		# (a bracket out of the pole, turned up at its end)
		var out := Vector3(p.x, 0, p.z).normalized()
		var arm := v.box(hoist, Vector3(0.026, 0.026, 0.36), p + Vector3(0, 0.05, 0) - out * 0.17, v.mats.metal)
		arm.rotation.y = atan2(out.x, out.z)
		v.box(hoist, Vector3(0.02, 0.07, 0.02), p + Vector3(0, 0.03, 0), v.mats.metal)
		var l := paper_lantern(v)
		hoist.add_child(l)
		l.position = p
	# the pulley: a grooved wheel on its axle, in the arm's fork
	for k in [[0.075, 0.012, -0.016], [0.058, 0.03, 0.0], [0.075, 0.012, 0.016]]:
		var pulley := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = k[0]
		pm.bottom_radius = k[0]
		pm.height = k[1]
		pm.radial_segments = 20
		pulley.mesh = pm
		pulley.material_override = v.mats.wood_h
		pulley.rotation.x = PI * 0.5
		pulley.position = PULLEY + Vector3(0, 0, k[2])
		hoist.add_child(pulley)
	v.box(hoist, Vector3(0.022, 0.022, 0.1), PULLEY, v.mats.metal)
	# the stake the hauling end is made fast to
	v.box(hoist, Vector3(0.09, 1.2, 0.09), STAKE + Vector3(0, 0.6, 0), v.mats.beam_v)
	# (17 December, the evening review's G5: a horn cleat for the hauling end,
	# on the stake's west face, the side the rope comes from, clear above the
	# names board; it was a plain dark block through the board's top edge,
	# and in the names shot read as a placeholder)
	v.box(hoist, Vector3(0.04, 0.03, 0.03), STAKE + CLEAT + Vector3(0.025, 0, 0), v.mats.metal)
	v.box(hoist, Vector3(0.03, 0.026, 0.17), STAKE + CLEAT, v.mats.metal)
	# the line and the hauling end, and the hook on the line (moved by _hang)
	# (22 December, Gary: "Putting lanterns on pole can you make that look
	# better you can't see rope clearly or what's really happening with the
	# lanterns and they are just stacked on top of each other". The rope was
	# a square stick 1.8 cm thick the colour of the post behind it, the hook
	# a ring, and the three hung one under another down the one line. Now:
	# a laid rope as thick as a thumb, pale hemp with its strands turning
	# round it (rope_mat), a turn of it round the cleat; and on the line's
	# end a yoke, _yoke: a bar on a bridle with three iron hooks under it,
	# so the three hang side by side on cords of their own, the middle one
	# lowest. `hoist_old`: as it was, the tests' before.)
	var rope: Material = rope_mat()
	if hoist_old:
		rope = StandardMaterial3D.new()
		(rope as StandardMaterial3D).albedo_color = Color(0.62, 0.53, 0.38)
		(rope as StandardMaterial3D).roughness = 1.0
	var line: MeshInstance3D
	var fall: MeshInstance3D
	if hoist_old:
		line = v.box(hoist, Vector3(0.018, 1.0, 0.018), Vector3.ZERO, rope)
		fall = v.box(hoist, Vector3(0.018, 1.0, 0.018), Vector3.ZERO, rope)
	else:
		line = v.cyl(hoist, ROPE_R, ROPE_R, 1.0, Vector3.ZERO, rope, 8)
		fall = v.cyl(hoist, ROPE_R, ROPE_R, 1.0, Vector3.ZERO, rope, 8)
		# (made fast: three turns round the cleat's horns)
		for k in 3:
			var turn := MeshInstance3D.new()
			var tt := TorusMesh.new()
			tt.inner_radius = 0.022
			tt.outer_radius = 0.022 + ROPE_R * 2.0
			tt.rings = 12
			tt.ring_segments = 6
			turn.mesh = tt
			turn.material_override = rope
			turn.rotation = Vector3(PI * 0.5, 0.0, 0.25 - 0.25 * k)
			turn.position = STAKE + CLEAT + Vector3(-0.005, 0.0, -0.035 + 0.035 * k)
			hoist.add_child(turn)
	line.name = "Line"
	fall.name = "Fall"
	_rope(fall, PULLEY + Vector3(0.05, -0.05, 0), STAKE + CLEAT)
	var hook := Node3D.new()
	hook.name = "Hook"
	hoist.add_child(hook)
	var hm := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.03 if hoist_old else 0.02
	tm.outer_radius = 0.045 if hoist_old else 0.036
	hm.mesh = tm
	hm.rotation.z = PI * 0.5
	hm.material_override = v.mats.metal
	hook.add_child(hm)
	if not hoist_old:
		_yoke(v, hook, rope)
	_set_hook(v, LOW_HOOK)
	_dress_names(v, hoist)
	_dress_riddle(v, g)
	# (17 December: the player's own three, hung that morning, are up on the
	# top hook in a game picked up later; lit if he lit them at sundown)
	if Game.flag("p1_hung"):
		var lit: bool = Game.flag("p1_lit")
		for k in 3:
			var l := own_lantern(v)
			_hang_on(v, hook, l, k)
			if lit:
				light_own(v, l, 0.0)
		_set_hook(v, TOP_HOOK + Vector3(0, -0.08, 0))

## The pulley on the crossbeam's east end, over the top hook.
const PULLEY := Vector3(1.44, 6.25, 0.0)
## The Great Lantern's own crossbeam, measured off Gary's model as it stands
## (its end and its middle's height), and the second beam, which crosses it.
const BEAM_END := 1.2528
const BEAM_Y := 6.464
## (29 December, the critic's 5: level with his hook, they made "No one's hung a light
## up there in two thousand years" untrue to look at. A metre and more lower, on a beam
## of their own, and the top one's bare but for his)
const CROSS_Y := 5.15


## An iron arm off the end of the crossbeam (`side` 1 east, -1 west): a band
## round the beam, a bar out past its end with a knee under it, and a fork down
## off the bar's end that the pulley (or a bunch) hangs in.
static func _iron_arm(v: AshfordVillage, hoist: Node3D, side: float) -> void:
	var m: Material = v.mats.metal
	var end_x := PULLEY.x + 0.02
	v.box(hoist, Vector3(0.09, 0.275, 0.275), Vector3(side * (BEAM_END - 0.075), BEAM_Y, 0), m)
	v.box(hoist, Vector3(end_x - BEAM_END + 0.14, 0.036, 0.05), Vector3(side * (end_x + BEAM_END - 0.14) * 0.5, BEAM_Y + 0.03, 0), m)
	var knee := v.box(hoist, Vector3(0.24, 0.024, 0.03), Vector3(side * (BEAM_END + 0.055), BEAM_Y - 0.045, 0), m)
	knee.rotation.z = side * 0.62
	for sz in [-1.0, 1.0]:
		v.box(hoist, Vector3(0.034, BEAM_Y + 0.03 - PULLEY.y + 0.05, 0.01), Vector3(side * PULLEY.x, (BEAM_Y + 0.03 + PULLEY.y) * 0.5 - 0.02, sz * 0.036), m)
	if side < 0.0:
		v.box(hoist, Vector3(0.022, 0.022, 0.09), Vector3(side * PULLEY.x, PULLEY.y, 0), m)


## Three of the village's lanterns, hung there before the player's: on a yoke
## like theirs, on a cord from `at`.
static func _village_bunch(v: AshfordVillage, hoist: Node3D, at: Vector3, rope: Material) -> void:
	var hook := Node3D.new()
	hook.name = "Bunch"
	hoist.add_child(hook)
	hook.position = at + Vector3(0, -BUNCH_CORD, 0)
	_rope(v.cyl(hoist, 0.009, 0.009, 1.0, Vector3.ZERO, rope, 6), at, hook.position)
	# (each turned its own way, as things hung by different hands are)
	hook.rotation.y = 1.9 * at.x + 0.7 * at.z + 0.25
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.02
	tm.outer_radius = 0.036
	ring.mesh = tm
	ring.rotation.z = PI * 0.5
	ring.material_override = v.mats.metal
	hook.add_child(ring)
	_yoke(v, hook, rope)
	for k in 3:
		_hang_on(v, hook, paper_lantern(v), k)

## How far under its beam a village bunch's yoke is slung (m).
const BUNCH_CORD := 0.42

## (22 December) The hoist's rope: how thick (its radius, m), and the yoke
## on its end, from the line's ring (the "Hook" node): how far down its bar
## hangs on its bridle, how long the bar is, where its three hooks are along
## it and how far under it, in the order they're hung (the two ends, then
## the middle: Bram's "Top hook's yours" is said before the last), and how
## long each lantern's own cord is (the middle one's longest, so the three
## hang in a V and none hides another).
static var hoist_old := false
const ROPE_R := 0.013
const YOKE_DROP := 0.2
const YOKE_LEN := 0.62
const YOKE_HOOKS := [Vector3(-0.24, -0.245, 0.0), Vector3(0.24, -0.245, 0.0), Vector3(0.0, -0.245, 0.0)]
const YOKE_CORDS := [0.12, 0.12, 0.36]
static var _rope_sh: Shader


## Laid rope: pale hemp, three strands turning round it, darker in the
## grooves between them (how many turns a metre: `twist`). On a cylinder a
## metre tall stretched to the rope's length (_rope): the strands keep their
## pitch however long it is.
static func rope_mat() -> ShaderMaterial:
	if _rope_sh == null:
		_rope_sh = Shader.new()
		_rope_sh.code = """shader_type spatial;
uniform vec3 hemp : source_color = vec3(0.80, 0.69, 0.47);
uniform vec3 groove : source_color = vec3(0.42, 0.33, 0.20);
uniform float twist = 16.0;
varying float along;
void vertex() {
	along = (UV.y - 0.5) * length(MODEL_MATRIX[1].xyz);
}
void fragment() {
	float s = fract(UV.x * 3.0 + along * twist);
	float ridge = sin(s * 3.14159);
	float fibre = 0.92 + 0.08 * sin((UV.x * 3.0 - along * twist * 2.0) * 40.0);
	ALBEDO = mix(groove, hemp, smoothstep(0.08, 0.7, ridge)) * fibre;
	ROUGHNESS = 0.95;
	SPECULAR = 0.15;
}
"""
	var m := ShaderMaterial.new()
	m.shader = _rope_sh
	return m


## The yoke on the line's end: a ring, a bridle of two cords down to the ends
## of a wooden bar, and three iron hooks under the bar (YOKE_HOOKS).
static func _yoke(v: AshfordVillage, hook: Node3D, rope: Material) -> void:
	var y := Node3D.new()
	y.name = "Yoke"
	hook.add_child(y)
	var bar := v.box(y, Vector3(YOKE_LEN, 0.045, 0.05), Vector3(0, -YOKE_DROP, 0), v.mats.wood_h)
	bar.name = "Bar"
	for sx in [-1.0, 1.0]:
		var cord := v.cyl(y, 0.008, 0.008, 1.0, Vector3.ZERO, rope, 6)
		_rope(cord, Vector3(0, -0.03, 0), Vector3(sx * (YOKE_LEN * 0.5 - 0.04), -YOKE_DROP + 0.02, 0))
		# (an iron band on each end of the bar, the bridle through it)
		v.box(y, Vector3(0.03, 0.055, 0.06), Vector3(sx * (YOKE_LEN * 0.5 - 0.04), -YOKE_DROP, 0), v.mats.metal)
	for h: Vector3 in YOKE_HOOKS:
		# an S of iron under the bar: a shank and a turned-up tip
		v.box(y, Vector3(0.012, 0.05, 0.012), Vector3(h.x, -YOKE_DROP - 0.045, 0.0), v.mats.metal)
		v.box(y, Vector3(0.012, 0.012, 0.035), Vector3(h.x, h.y - 0.02, 0.012), v.mats.metal)
		v.box(y, Vector3(0.012, 0.03, 0.012), Vector3(h.x, h.y - 0.008, 0.028), v.mats.metal)


## Where the `k`-th of the three hangs from (its hook) and where its ring is,
## from the line's ring.
static func hang_point(k: int) -> Vector3:
	if hoist_old:
		return Vector3(0, -0.03 - k * HANG_GAP, 0)
	var h: Vector3 = YOKE_HOOKS[clampi(k, 0, 2)]
	return h + Vector3(0, -float(YOKE_CORDS[clampi(k, 0, 2)]), 0.012)


## One of his lanterns onto the yoke's `k`-th hook: on a cord of its own that
## swings from the hook (the "Drop" it's put in), its ring at the cord's end.
static func _hang_on(v: AshfordVillage, hook: Node3D, l: Node3D, k: int) -> Node3D:
	if hoist_old:
		if l.get_parent() != null:
			l.reparent(hook)
		else:
			hook.add_child(l)
		l.position = hang_point(k)
		l.rotation = Vector3.ZERO
		return l
	var h: Vector3 = YOKE_HOOKS[clampi(k, 0, 2)]
	var drop := Node3D.new()
	drop.name = "Drop%d" % k
	hook.add_child(drop)
	drop.position = h + Vector3(0, -0.02, 0.012)
	var cord_len := float(YOKE_CORDS[clampi(k, 0, 2)]) - 0.02
	var cord := v.cyl(drop, 0.006, 0.006, 1.0, Vector3.ZERO, rope_mat(), 6)
	_rope(cord, Vector3.ZERO, Vector3(0, -cord_len, 0))
	if l.get_parent() != null:
		l.reparent(drop)
	else:
		drop.add_child(l)
	l.position = Vector3(0, -cord_len, 0)
	l.rotation = Vector3.ZERO
	l.scale = Vector3.ONE
	var own: Array = hook.get_meta("own", [])
	own.append(l)
	hook.set_meta("own", own)
	return drop


## A lantern just hung (or hauled): it swings on its cord and settles.
static func _swing(drop: Node3D, by := 0.22, secs := 1.6) -> void:
	if drop == null or not is_instance_valid(drop) or hoist_old:
		return
	var tw := drop.create_tween()
	tw.tween_method(func(t: float) -> void:
		drop.rotation.z = by * exp(-2.6 * t / secs) * cos(t * TAU * 1.15)
		drop.rotation.x = by * 0.35 * exp(-2.6 * t / secs) * sin(t * TAU * 0.9), 0.0, secs, secs)
	tw.tween_callback(func() -> void: drop.rotation = Vector3.ZERO)

## The board on the hoist's stake (17 December, the morning review's 21 and
## the night review's 18): every Lantern Duel's winner, cut in with a knife,
## newest lowest. Corin's three, Hob's above them, older ones worn smooth;
## no Bram. The player's own goes under them once he's cut it (cut_name).
const NAMES_AT := Vector3(0.0, 0.8, 0.07)      # from the stake's foot, on its south face
const NAMES_SIZE := Vector3(0.3, 0.52, 0.025)
const NAMES := ["HOB", "CORIN", "CORIN", "CORIN"]
const NAMES_INK := Color(0.13, 0.085, 0.05)
## (18 December, the evening review's 1) His own name, fresh cut: pale, raw
## timber against the weathered ones, lit by the scene (the old names are
## dark cuts and drawn unlit); pale the rest of the Prologue.
const NAMES_FRESH := Color(0.88, 0.76, 0.56)


static func _dress_names(v: AshfordVillage, hoist: Node3D) -> void:
	var nb := Node3D.new()
	nb.name = "Names"
	hoist.add_child(nb)
	nb.position = STAKE + NAMES_AT
	v.box(nb, NAMES_SIZE, Vector3.ZERO, v.mats.wood_h)
	var y := NAMES_SIZE.y * 0.5 - 0.05
	# two older years, worn nearly smooth
	for worn in ["· · · · ·", "· · · ·"]:
		_name_line(nb, worn, y, 0.35)
		y -= 0.06
	for nm in NAMES:
		_name_line(nb, nm, y, 0.9)
		y -= 0.06
	v.set_meta("p1_names", nb)
	nb.set_meta("next_y", y)
	if Game.flag("name_cut"):
		_name_line(nb, Game.player_name.to_upper(), y, 1.0, true).name = "Mine"


static func _name_line(nb: Node3D, text: String, y: float, alpha: float, fresh := false) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = 40
	l.pixel_size = 0.0011
	var ink := NAMES_FRESH if fresh else NAMES_INK
	l.modulate = Color(ink.r, ink.g, ink.b, alpha)
	l.outline_size = 0
	l.double_sided = false
	l.shaded = fresh
	l.position = Vector3(0, y, NAMES_SIZE.z * 0.5 + 0.002)
	if fresh:
		# (cut from the left, each letter staying where it's cut: set in the middle,
		# those before it shuffled along as the next came. 28 December)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		l.position.x = -_cut_width(Game.player_name.to_upper()) * 0.5
	nb.add_child(l)
	return l


static func _cut_width(text: String) -> float:
	return ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x * 0.0011


## Where on the board (its own frame) the knife is: the letter after those
## that are cut, or the last of them.
static func name_point(nb: Node3D) -> Vector3:
	var nm := Game.player_name.to_upper()
	var l := nb.get_node_or_null("Mine") as Label3D
	var cut := l.text.length() if l != null else 0
	var i := mini(cut, maxi(nm.length() - 1, 0))
	var x := -_cut_width(nm) * 0.5 + _cut_width(nm.left(i)) + _cut_width(nm.substr(i, 1)) * 0.5
	return Vector3(x, float(nb.get_meta("next_y", -0.2)), NAMES_SIZE.z * 0.5)


## The player's name cut under the rest, a letter at a time (the rest of it,
## if holding the board has cut some already: name_line_held).
static func cut_name(w: World) -> void:
	var v := village(w)
	var nb: Node3D = meta(v, "p1_names")
	if nb == null:
		return
	var nm := Game.player_name.to_upper()
	var l := nb.get_node_or_null("Mine") as Label3D
	if l == null:
		l = _name_line(nb, "", float(nb.get_meta("next_y", -0.2)), 1.0, true)
		l.name = "Mine"
	for i in range(l.text.length(), nm.length()):
		l.text = nm.left(i + 1)
		if i % 2 == 0:
			Sfx.prop("quill_write", -4.0, 0.8)
		await Cine.wait(w, 0.16)


## Where his name goes on the board, under the last name (the press-and-hold's
## bar is drawn there, not across the names he's reading: the evening
## review's 1), and his line, empty, ready to be cut.
static func name_slot(v: AshfordVillage) -> Node3D:
	var nb: Node3D = meta(v, "p1_names")
	if nb == null:
		return null
	var slot := Node3D.new()
	slot.name = "NameSlot"
	nb.add_child(slot)
	slot.position = Vector3(0, float(nb.get_meta("next_y", -0.2)), NAMES_SIZE.z * 0.5 + 0.01)
	if nb.get_node_or_null("Mine") == null:
		_name_line(nb, "", float(nb.get_meta("next_y", -0.2)), 1.0, true).name = "Mine"
	return slot


## While the board's held, his letters come up as the bar fills (and go back
## if he lets go); returns when the hold's done or the slot's gone.
static func name_line_held(w: World, slot: Node3D) -> void:
	var nb := slot.get_parent() as Node3D
	var l := nb.get_node_or_null("Mine") as Label3D
	if l == null:
		return
	var nm := Game.player_name.to_upper()
	while is_instance_valid(w) and is_instance_valid(slot) and is_instance_valid(l):
		var u: Use = null
		for c in w.get_children():
			if c is Use and (c as Use).target == slot:
				u = c
		if u != null and u._done:
			return
		if u != null and u.hold > 0.0:
			var n := int(floor(nm.length() * clampf(u._held / u.hold, 0.0, 1.0)))
			if n > l.text.length() and n % 2 == 1:
				Sfx.prop("quill_write", -4.0, 0.8)
			l.text = nm.left(n)
		await w.get_tree().process_frame


## Bram's riddle (the night review's 13): a cider barrel by his stool with
## three cards laid on its head like the end of a game: two across the top
## (the Cinderpups), one below (the player's Brookfin), a place left open.
## (West of his stool: east of it is where Tam and Nell dance in the evening.)
const RIDDLE_AT := Vector3(2.6, 0.0, 3.9)


static func _dress_riddle(v: AshfordVillage, g: Node3D) -> void:
	var at := RIDDLE_AT
	at.y = v.height(at.x, at.z)
	var b := v.make_barrel()
	b.position = at + Vector3(0, AshfordVillage.BARREL_HALF, 0)
	g.add_child(b)
	v.solid_round(at, 0.36)
	var top := Node3D.new()
	top.name = "RiddleCards"
	g.add_child(top)
	top.position = at + Vector3(0, AshfordVillage.BARREL_HALF * 2.0 + 0.004, 0)
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color(0.86, 0.8, 0.66)
	paper.roughness = 0.9
	var back := StandardMaterial3D.new()
	back.albedo_color = Color(0.32, 0.12, 0.1)
	back.roughness = 0.85
	for c in [[Vector3(-0.09, 0, -0.07), back], [Vector3(0.0, 0, -0.07), back], [Vector3(-0.09, 0, 0.06), paper]]:
		v.box(top, Vector3(0.068, 0.004, 0.096), c[0], c[1], Vector3(0, v.rng.randf_range(-0.06, 0.06), 0))
	v.set_meta("p1_riddle", top)


## A length of rope (a unit-tall box) stretched from `a` to `b`.
static func _rope(r: Node3D, a: Vector3, b: Vector3) -> void:
	var d := b - a
	var l := maxf(0.02, d.length())
	# (22 December: stretched along its own length. It was stretched up and
	# down after being turned, Basis.scaled, which is the same thing only for
	# a rope that hangs straight down: the line, slanting out from the pulley,
	# was a touch fat and short of its hook, and a cord lying nearer level,
	# the yoke's bridle, went yards past its ends)
	if hoist_old:
		r.basis = Basis(Quaternion(Vector3.UP, d / l)).scaled(Vector3(1, l, 1))
	else:
		r.basis = Basis(Quaternion(Vector3.UP, d / l)) * Basis.from_scale(Vector3(1, l, 1))
	r.position = (a + b) * 0.5


## Puts the hoist's hook at `at` (from the Lantern's foot), on its line from
## the pulley.
static func _set_hook(v: AshfordVillage, at: Vector3) -> void:
	var hoist: Node3D = meta(v, "p1_hoist")
	if hoist == null:
		return
	(hoist.get_node("Hook") as Node3D).position = at
	_rope(hoist.get_node("Line") as Node3D, PULLEY + Vector3(-0.05, -0.05, 0), at + Vector3(0, 0.04 if hoist_old else 0.03, 0))


## A point on the hauling end, `k` of the way down from the pulley.
static func fall_at(k: float) -> Vector3:
	return (PULLEY + Vector3(0.05, -0.05, 0)).lerp(STAKE + CLEAT, k)


## The dancers by the fiddler, the children round Corin with their paper
## lanterns, and Corin's mam at the bakery door. Extras (Cine.spawn): looked
## up by id, and gone at midnight.
static func crowd(w: World) -> void:
	var v := village(w)
	if v == null or w.has_meta("p1_crowd"):
		return
	w.set_meta("p1_crowd", true)
	var corin := Cine.body(w, "corin")
	var cp: Vector3 = corin.global_position if corin != null else Vector3(-8.6, 0, -2.4)
	for k in KIDS:
		var at: Vector3 = k[2]
		at.y = v.height(at.x, at.z)
		var d := Cine.spawn(w, String(k[0]), String(k[1]), at)
		d.look_toward(cp, w.cam)
		var l := paper_lantern(v)
		(Cine.body(w, String(k[0]))).add_child(l)
		l.position = Vector3(0.28, 1.0, 0.12)
		AshfordLife.solid(w, String(k[0]), AshfordLife.KID_BODY_R, 1.15)
	var mam := mam_spot(v)
	var md := Cine.spawn(w, "corin_mam", "refugee", mam.at)
	md.look_toward(mam.at + mam.out, w.cam)
	AshfordLife.solid(w, "corin_mam")
	for i in DANCERS.size():
		var a := TAU * i / DANCERS.size()
		Cine.spawn(w, String(DANCERS[i][0]), String(DANCERS[i][1]), DANCE + Vector3(cos(a), 0, sin(a)) * 1.5)
		AshfordLife.solid(w, String(DANCERS[i][0]))
	_dance(w)


## The reel, danced in couples (1 November, Gary: "in Ashford there are 4
## people just walking around in a circle, it makes no sense": they walked
## round and round the spot). Two couples, each pair facing each other and
## dancing (their own dance clip, each at its own moment), turning about
## each other as they go, and the two couples slowly changing places round
## the dancing ground.
## (8 November, Gary: "You can run through the villagers next to Ned": each
## dancer has a body now, AshfordLife.solid, and the reel makes way for the
## player: when a step would bring a dancer into them, the couples' turning
## eases to a stop and they dance on the spot until the player moves, so
## nobody dances through them and nobody shoves them.)
## How far ahead the reel looks for the player (s), and how quickly it eases
## to a stop and back to its pace (1/s).
static var dance_gives_way := true
const DANCE_LOOK := 0.35
const DANCE_EASE := 8.0

static func _dance_at(i: int, t: float) -> Vector3:
	var pair := i / 2
	var side := 1.0 if i % 2 == 0 else -1.0
	var ca := PI * pair + t * 0.16
	var c := DANCE + Vector3(cos(ca), 0, sin(ca)) * 1.35
	var sa := t * 0.7 + pair * 1.3
	return c + Vector3(cos(sa), 0, sin(sa)) * 0.43 * side


static func _dance_mid(i: int, t: float) -> Vector3:
	var ca := PI * (i / 2) + t * 0.16
	return DANCE + Vector3(cos(ca), 0, sin(ca)) * 1.35


## Would the reel, `ahead` s on at its full pace, bring a dancer into the
## player (on the green, not in a room built under it)?
static func _dance_blocked(w: World, t: float, ahead: float) -> bool:
	if w.player == null or not w.player.is_inside_tree():
		return false
	var pp := w.player.global_position
	var clear := 0.35 + AshfordLife.BODY_R + 0.04   # (the player's capsule, a dancer's body, a little)
	for i in DANCERS.size():
		var b := Cine.body(w, String(DANCERS[i][0]))
		if b == null or absf(b.global_position.y - pp.y) > 1.5:
			continue
		for k in 3:
			var q := _dance_at(i, t + ahead * (k + 1) / 3.0)
			if Vector2(q.x - pp.x, q.z - pp.z).length() < clear:
				return true
	return false


static func _dance(w: World) -> void:
	var t := 0.0
	var pace := 1.0
	var started := false
	var v := village(w)
	while is_instance_valid(w) and w.is_inside_tree() and w.has_meta("p1_crowd"):
		var dt := w.get_process_delta_time()
		var want := 0.0 if dance_gives_way and _dance_blocked(w, t, DANCE_LOOK) else 1.0
		pace = lerpf(pace, want, 1.0 - exp(-dt * DANCE_EASE))
		if want == 0.0 and pace < 0.02:
			pace = 0.0
		# (all four hold their places while any one's doing something else: they
		# went on round the circle as they cheered, feet together, 28 December)
		for d: Array in DANCERS:
			var df = Cine.fig(w, String(d[0]))
			if started and df is Figure3D and not (df as Figure3D)._action in ["dance", ""]:
				pace = move_toward(pace, 0.0, dt * 6.0)
				want = 0.0
		var step := dt * pace
		# (never a step into them, whatever the easing has left)
		if dance_gives_way and step > 0.0 and _dance_blocked(w, t, step):
			step = 0.0
			pace = 0.0
		t += step
		w.set_meta("dance_pace", pace)
		for i in DANCERS.size():
			var id := String(DANCERS[i][0])
			var b := Cine.body(w, id)
			var f = Cine.fig(w, id)
			if b == null or f == null:
				continue
			var c := _dance_mid(i, t)
			var p := _dance_at(i, t)
			if v != null:
				p.y = v.height(p.x, p.z)
			b.global_position = p
			f.walking = false
			f.face(c - p, w.cam)
			if not started and f is Figure3D:
				var fg := f as Figure3D
				fg.hold("dance", 1.0, 0.3)
				if fg.anim != null and fg.anim.current_animation_length > 0.1:
					fg.anim.seek(fmod(i * 1.37, fg.anim.current_animation_length), true)
			elif f is Figure3D and (f as Figure3D)._action == "" and pace > 0.05:
				# (back to it: once one had said a line or cheered, they went
				# round the green stood still for the rest of the day. The
				# bot's glitch watch, 28 December)
				(f as Figure3D).hold("dance", 1.0, 0.3)
		started = true
		await w.get_tree().process_frame


## Where Corin's mam stands: the bakery's door (the cottage nearest Corin,
## north-west of the green), and the way it faces.
static func mam_spot(v: AshfordVillage) -> Dictionary:
	var best: Dictionary = {}
	var bd := INF
	for h in v.houses:
		if h.get("inn", false):
			continue
		var r: Node3D = h.root
		var d := r.global_position.distance_to(Vector3(-12.0, 0, -12.0))
		if d < bd:
			bd = d
			best = h
	if best.is_empty():
		return {"at": Vector3(-12.6, 0, -13.4), "out": Vector3(0.6, 0, 0.8).normalized()}
	var root: Node3D = best.root
	var out := root.global_transform.basis.z
	out.y = 0.0
	out = out.normalized()
	var at: Vector3 = root.global_position + out * (float(best.D) * 0.5 + 0.9)
	at.y = v.height(at.x, at.z)
	return {"at": at, "out": out}


## Midnight: the extras go and everyone's hands are emptied, so the film
## starts clean. (The stool, bench, drum and the lanterns on the hooks stay.)
static func undress(w: World) -> void:
	if w.has_meta("p1_crowd"):
		w.remove_meta("p1_crowd")
	w.remove_meta("life_through_cine")
	w.remove_meta("corin_coming")
	w.remove_meta("kids_play")
	for k in KIDS:
		Cine.despawn(w, String(k[0]))
	for d in DANCERS:
		Cine.despawn(w, String(d[0]))
	Cine.despawn(w, "corin_mam")
	for who in ["player", "bram", "corin", "tam", "tilly", "nell"]:
		var f = Cine.fig(w, who)
		if f is Figure3D:
			for ba in (f as Figure3D).find_children("P1_*", "BoneAttachment3D", true, false):
				ba.queue_free()
			for c in (f as Figure3D).get_node("Pivot").get_children():
				if c == meta(village(w), "p1_drum"):
					# the drum goes down where they stand (it's carried home later)
					var at: Vector3 = (c as Node3D).global_position
					c.reparent(village(w).get_meta("p1_root"))
					(c as Node3D).global_position = Vector3(at.x, village(w).height(at.x, at.z) + 0.31, at.z)
				elif c.has_meta("p1_prop"):
					c.queue_free()
			(f as Figure3D).let_go(0.0)
			(f as Figure3D).stand(0.0)
			(f as Figure3D).release(0.0)
			(f as Figure3D).hand_light(null)
		var b := Cine.body(w, who)
		if b != null and Cine._on_terrain(w, b):
			b.global_position.y = Cine.ground(w, b.global_position)
	_solid(w, true)
	w.set_meta("bram_seated", false)


# ============================================================== villagers ===

## Everyone where the script has them before the player gets there: Bram on
## his stool by the Lantern, Nell on her bench, Tam's letter in his shirt
## pocket, Corin's card boxes and his letter. Called on every arrival in
## Ashford before midnight (again is harmless).
static func pose(w: World) -> void:
	var v := village(w)
	if v == null or Game.flag("ash_lantern_duel"):
		return
	dress(w)
	crowd(w)
	if not w.has_meta("p1_posed"):
		w.set_meta("p1_posed", true)
		var tam = Cine.fig(w, "tam")
		if tam is Figure3D:
			var tl := letter(v)
			tl.scale = Vector3.ONE * (0.45 if Game.flag("tam_told") else 1.0)
			attach(tam, "Spine2", tl, POCKET, POCKET_ROT)
			w.set_meta("tam_letter", tl)
		var corin = Cine.fig(w, "corin")
		if corin is Figure3D:
			# his card boxes on their strap at his back, and the clerkship
			# letter in his vest pocket ("What's that letter tucked into
			# your coat?"): until 25 October both sat on his hand bones and
			# stuck out of his arms (Gary)
			attach(corin, "Hips", card_boxes(v), HIP_BOXES, HIP_BOXES_ROT)
			var cl := letter(v)
			cl.scale = Vector3.ONE * COAT_LETTER_SCALE
			attach(corin, COAT_LETTER_BONE, cl, COAT_LETTER, COAT_LETTER_ROT)
			w.set_meta("corin_letter", cl)
	nell_sit(w)
	if Game.flag("ash_started") and not w.get_meta("bram_seated", false) and not w.has_meta("bram_stop") and not w.has_meta("bram_to_stool"):
		bram_sit(w)

## Where a letter sits in a shirt pocket, in the chest bone's own space.
const POCKET := Vector3(0.09, 0.07, 0.13)
## (on its end, its top edge to his right, where his right hand comes to it)
const POCKET_ROT := Vector3(-0.2, 0.0, -1.45)
## Where Corin's strapped card boxes hang on his belt, in the Hips bone's own
## space (x to his left, y up, z ahead): in the small of his back. (28
## December: they were on his left hip, where his arm hangs. Stood still, his
## forearm went right through them all day; round to the back of the hip, his
## hand swung through them as he walked. Here neither arm comes within 10 cm.)
## (30 December: the same place on his Smart Mesh body, whose hips' joint is 3.7 cm lower)
const HIP_BOXES := Vector3(0.0, 0.087, -0.162)
const HIP_BOXES_ROT := Vector3(0.0, PI, 0.0)
## Where his clerkship letter is, folded small, in the upper patch pocket on
## the right of his vest, in the Spine1 bone's own space (x to his left, y
## up, z ahead): stood on end, its top edge two centimetres out of the
## pocket and leant a little out from him, the rest of it down in the
## pocket. (8 November, Gary: "Corin's letter has moved from his pocket to
## his chest": since 25 October it stood inside the vest's neck, a big
## white sheet up by his collar. The pocket's top edge is at y 0.018, where
## the patch stands proud of the vest; tests/corin_letter_probe.tscn finds
## the pocket in his picture and measures the letter through his clips.)
## (30 December: his Smart Mesh body. The upper of his vest's two patches runs from the
## chest bone's height to 5.8 cm over it, 6.5 to 11.2 cm to his right, 6 mm proud of the vest,
## and his chest turns away there 28 degrees; read off his skin laid front on. The patch is tied
## to this bone, tools/pocket_weights.py, so the letter's in it whatever he does.)
const COAT_LETTER := Vector3(-0.0885, 0.044, 0.1205)
const COAT_LETTER_ROT := Vector3(0.15, -0.45, PI * 0.5)
const COAT_LETTER_BONE := "Spine1"
const COAT_LETTER_SCALE := 0.45


## Bram on his stool by the Lantern, facing the green's south side.
const BRAM_FACES := Vector3(-0.33, 0.0, 0.944)


static func bram_sit(w: World) -> void:
	if Cine.body(w, "bram") == null:
		return
	var at := STOOL
	at.y = village(w).height(at.x, at.z)
	sit_down(w, "bram", at, BRAM_FACES, STOOL_H, 0.0)
	w.set_meta("bram_seated", true)


## Bram up off his stool (before he walks anywhere).
static func bram_stand(w: World) -> void:
	if not w.get_meta("bram_seated", false):
		return
	w.set_meta("bram_seated", false)
	await stand_up(w, "bram", 0.35)


## Where Nell sits on her bench (its west half), or the player beside her
## (the east half): the ground under the middle of that half of the seat.
static func bench_seat(w: World, east := false) -> Vector3:
	var bn: Node3D = meta(village(w), "p1_bench")
	if bn == null:
		return BENCH
	return bn.to_global(Vector3(0.4 if east else -0.4, 0.0, BENCH_SIT_FWD))


static func bench_facing(w: World) -> Vector3:
	var bn: Node3D = meta(village(w), "p1_bench")
	if bn == null:
		return Vector3.FORWARD
	var f := bn.global_transform.basis.z
	f.y = 0.0
	return f.normalized()


static func nell_sit(w: World) -> void:
	var f = Cine.fig(w, "nell")
	if f is Figure3D:
		sit_down(w, "nell", bench_seat(w), bench_facing(w), BENCH_H, 0.0)
		# her stick stood on the ground by her right knee, clear of the seat
		var fwd := bench_facing(w)
		var foot := bench_seat(w) + fwd * NELL_STICK.y + fwd.cross(Vector3.UP).normalized() * NELL_STICK.x
		foot.y = Cine.ground(w, foot)
		(f as Figure3D).plant_stick(foot, 0.0)
		# her free hand flat on the bench beside her, not hanging down
		# through the seat
		lap_hands(w, "nell", ["left"], 0.0, "at", nell_rest(w))
	else:
		# a cut-out can't sit: she stands at the bench's end
		var bn: Node3D = meta(village(w), "p1_bench")
		if bn != null:
			Cine.place(w, "nell", bn.to_global(Vector3(-1.3, 0, 0.15)), bn.to_global(Vector3(-0.6, 0, 2.5)))


## Where Nell's stick stands while she sits (m from the middle of her half
## of the seat): to her right, and ahead of the seat's front edge.
const NELL_STICK := Vector2(0.22, 0.3)
## How far forward of the seat's middle line people sit on the bench (m):
## a little forward, so Nell's shawl hangs clear of the backrest (it showed
## through its boards from behind).
const BENCH_SIT_FWD := 0.06


## The tops of Bram's stool and Nell's bench (m).
const STOOL_H := 0.46
const BENCH_H := 0.475


## Sits someone on a seat `height` m up (Figure3D.sit()), their hips over
## `at` (the ground under the middle of the seat), facing `fwd`. While the
## player sits they don't collide (the bench is solid, and Nell is beside
## them). A cut-out can't sit: it stands beside the seat.
## `lap`: their hands come to rest on their thighs as they sit (lap_hands:
## a bench, a wall, where hanging arms would go into the seat).
static func sit_down(w: World, who: String, at: Vector3, fwd: Vector3, height: float, blend := 0.45, lap := false) -> void:
	var b := Cine.body(w, who)
	var f = Cine.fig(w, who)
	if b == null:
		return
	if not (f is Figure3D):
		var by := at + fwd * 0.45 + fwd.cross(Vector3.UP) * 0.35
		by.y = Cine.ground(w, by)
		Cine.place(w, who, by, by + fwd)
		return
	if who == "player":
		_solid(w, false)
	var fig := f as Figure3D
	if blend > 0.0:
		# the way anyone sits: standing where the feet will be once they're
		# sat (a shin's length in front of the seat, Figure3D.seat_feet_ahead),
		# the hips go back and down onto the seat as the knees bend, the feet
		# staying put (5 November, Gary: "When you go to sit next to old Nell
		# your legs go through the bench": until then anyone more than a step
		# off glided standing to the seat's middle, straight legs through the
		# boards, and sat there). A longer way to the feet's spot is walked;
		# a short one stepped; then the sit and the shift back are one move
		# (the spot taken for the seat moves with them: `_seat_at`).
		var feet := at + fwd * fig.seat_feet_ahead()
		feet.y = b.global_position.y
		var off := b.global_position.distance_to(feet)
		if off > 0.3:
			await Cine.path(w, who, [feet], 1.1)
		elif off > 0.03:
			var step := w.create_tween()
			step.tween_property(b, "global_position", feet, 0.3).set_trans(Tween.TRANS_SINE)
			await step.finished
		if not is_instance_valid(w) or not is_instance_valid(b):
			return
		Cine.look(w, who, b.global_position + fwd)
		await Cine.wait(w, 0.3)
		var from := b.global_position
		var to := at
		to.y = from.y
		fig.sit(height, blend)
		if lap:
			lap_hands(w, who, ["left", "right"], blend)
		var tw := w.create_tween()
		tw.tween_method(func(k: float) -> void:
			if is_instance_valid(b) and is_instance_valid(fig):
				b.global_position = from.lerp(to, k)
				fig._seat_at = fig.global_position, 0.0, 1.0, blend).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await tw.finished
		return
	Cine.place(w, who, at, at + fwd)
	b.global_position = at
	fig.snap_face(fwd)
	fig.sit(height, 0.0)
	if lap:
		lap_hands(w, who, ["left", "right"], 0.0)


## Up off a seat, onto their feet where their feet are: in front of it, the
## body coming forward over them as they rise (29 October, Gary: "after
## duel with Nell your legs go through the bench as you get up": they stood
## up where they sat, hips over the seat, so the legs straightened up
## through it). (The player stays unbumpable until they've stepped clear
## of it: see nell_stand.)
static func stand_up(w: World, who: String, blend := 0.4) -> void:
	var f = Cine.fig(w, who)
	var b := Cine.body(w, who)
	if f is Figure3D:
		var fig := f as Figure3D
		var ahead := fig.seat_feet_ahead() if fig.seat >= 0.0 else 0.0
		var from := b.global_position if b != null else Vector3.ZERO
		var fwd := fig.facing()
		fig.stand(blend)
		if ahead > 0.0 and b != null:
			var to := from + fwd * ahead
			# (on the village's ground; in a room built under it, its floor:
			# Bram got up off his stool in the attic onto the green 40 m
			# overhead, and walked about up there out of every shot)
			to.y = Cine.ground(w, to) if Cine._on_terrain(w, b) else from.y
			var tw := w.create_tween()
			tw.tween_property(b, "global_position", to, blend).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await Cine.wait(w, blend)


## The player's body solid (bumping into things) or not.
static func _solid(w: World, on: bool) -> void:
	for c in w.player.get_children():
		if c is CollisionShape3D:
			(c as CollisionShape3D).set_deferred("disabled", not on)


## The controls back on screen; the zoom buttons only where the game's own
## camera is following the player (not in the attic or the taproom, nor in
## a scene, where the shot is set).
static func controls_on(w: World) -> void:
	w.hud.set_controls_visible(true)
	if w.cine:
		for b in [w.hud._zoom_in, w.hud._zoom_out]:
			if b != null:
				(b as Control).visible = false
	# (2 December: found by the mischief pass, tests/p1_v7_test "mischief".
	# Sitting the player down makes their body pass through things, so they
	# can get onto a bench or the mill-race wall, and only Nell's bench put it
	# back (nell_stand). After Corin on the mill-race wall at night, the walk
	# back to Bram for midnight went straight through the houses, the crates
	# and the posts on the green.) Whenever the walk is handed back to them,
	# their body is solid again, unless they're still sitting.
	var pf = w.player_doll
	if not (pf is Figure3D and (pf as Figure3D).seat >= 0.0):
		_solid(w, true)


## Holds the NPCs back while a lesson step waits ("Find Tam"): none of them
## shows the Talk button or answers a tap except those in `allowed`. []
## lets them all go.
static func mute_all_but(w: World, allowed: Array, everyone := false) -> void:
	for n in w.npcs:
		n.def["muted"] = everyone or (not allowed.is_empty() and not allowed.has(String(n.def.id)))
	w._near = null
	w.hud.set_talk_target("", false)
	w._refresh_markers()


# ================================================================ gating ===

## Waits until the player uses something: a tap on it where it shows on the
## screen, or E / Space / Enter / a pad's A. With `reach` > 0 they have to
## walk up to it first (standing within `reach` of `stand`; a tap on it from
## further off walks them there and uses it when they arrive); with 0 it's
## right in front of them in a conversation and only it can be tapped. A
## wrong tap flares its glow. Shows the objective `key` while it waits.
static func use(w: World, target: Node3D, key: String, reach := 0.0, stand := Vector3.INF, glow_size := 0.45, hold := 0.0) -> void:
	# (the critic's 17: a note held through the scene is said before the
	# player's hands are needed)
	await w.notes_now()
	var v := village(w)
	var glow := light_up(v, target, Vector3.ZERO, glow_size)
	var u := Use.new()
	u.w = w
	u.target = target
	u.reach = reach
	u.stand = stand
	u.glow = glow
	u.hold = hold
	w.add_child(u)
	var was_cine := w.cine
	if reach <= 0.0:
		w.busy = true
	else:
		w.busy = false
		w.cine = false
	w.hud.dialogue.close()
	controls_on(w)
	# (a press the scene waits on: the day's pointer to somewhere else, which
	# the controls bring back with them, would point away from it)
	if reach <= 0.0:
		w.hud.way.shown = false
	coach(w).objective(key)
	await u.used
	u.queue_free()
	if is_instance_valid(glow):
		glow.queue_free()
	coach(w).objective("")
	w.busy = true
	w.cine = was_cine if reach <= 0.0 else true
	w._move_target = null
	w.hud.set_controls_visible(false)


## Watches for the player using one thing (see use()).
class Use:
	extends Node
	signal used
	var w: World
	var target: Node3D
	var reach := 0.0
	var stand := Vector3.INF
	var glow: Node3D
	## (17 December) A thing left about for the player to find while he's
	## free to walk (Bram's riddle, the names on the stake): it takes no
	## press while a scene or a talk has him.
	var only_free := false
	## (17 December) Used by pressing and holding it this long (s), as the
	## Last Page was signed (Tilly's moth, a name cut, a barrel shifted). The
	## glow's ring closes as it's held and springs back if it's let go.
	var hold := 0.0
	## How much further out than a thumb's width a tap still counts (a door).
	var wide := 1.0
	var _held := 0.0
	var _holding := false
	var _pending := false
	var _done := false
	var _armed := 0

	func _ready() -> void:
		_armed = Time.get_ticks_msec()
		w.hud.tapped.connect(_on_tap)

	func _exit_tree() -> void:
		if w.hud.tapped.is_connected(_on_tap):
			w.hud.tapped.disconnect(_on_tap)

	func _where() -> Vector3:
		return stand if stand != Vector3.INF else target.global_position

	func near() -> bool:
		if reach <= 0.0:
			return true
		var d := w.player.global_position - _where()
		d.y = 0.0
		return d.length() <= reach

	## A tap: on the thing (within a thumb's width of where it shows), or not.
	func hits(pos: Vector2) -> bool:
		var p := target.global_position
		if w.cam.is_position_behind(p):
			return false
		var sp := w.cam.unproject_position(p)
		return sp.distance_to(pos) <= maxf(80.0, get_viewport().get_visible_rect().size.y * 0.1) * wide

	## Not now: a scene or a talk has the player (only_free).
	func _busy() -> bool:
		return only_free and (w.busy or w.cine or w._talk_target != null or w.hud.dialogue.visible)

	func _on_tap(pos: Vector2) -> void:
		if _done or Time.get_ticks_msec() - _armed < 300 or w.hud.menu_open() or not is_instance_valid(target) or _busy():
			return
		if hits(pos):
			if near():
				if hold <= 0.0:
					_use()
			else:
				# walk them up to it, and use it when they get there
				_pending = true
				w._move_target = _where()
				w._talk_target = null
		elif reach <= 0.0:
			AshfordP1.flare(glow)
		else:
			_pending = false

	func _unhandled_input(e: InputEvent) -> void:
		if _done or w.hud.menu_open() or _busy():
			return
		if hold > 0.0:
			if e.is_action_pressed("interact") and near():
				get_viewport().set_input_as_handled()
				_holding = true
			elif e.is_action_released("interact"):
				_holding = false
			return
		if e.is_action_pressed("interact") and near():
			get_viewport().set_input_as_handled()
			_use()

	## A finger or the mouse held on it (hold).
	func _input(e: InputEvent) -> void:
		if hold <= 0.0 or _done or w.hud.menu_open() or _busy() or not is_instance_valid(target):
			return
		if e is InputEventScreenTouch or (e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
			if e.is_pressed():
				if Time.get_ticks_msec() - _armed >= 300 and near() and hits(e.position):
					_holding = true
			else:
				_holding = false

	func _process(d: float) -> void:
		if hold > 0.0 and not _done:
			_held = minf(hold, _held + d) if _holding and near() else maxf(0.0, _held - d * 2.0)
			var k := clampf(_held / hold, 0.0, 1.0)
			if glow != null and is_instance_valid(glow):
				glow.scale = Vector3.ONE * lerpf(1.0, 0.35, k)
			if _held >= hold:
				_use()
			return
		if _pending and not _done and near():
			_use()

	func _use() -> void:
		if _done:
			return
		_done = true
		used.emit()


## Lets the player walk a room built below the village (the taproom) the way
## they walk outside: drag, the keys, a stick, or a tap on the floor, the
## camera watching from `cam_at`, until `done.call(position)` says stop.
## `follower` (an NPC's id) walks after them. The room gives "walk" (the
## floor's free rectangle, in its own x/z) and "blocks" ([centre, radius]).
## `stray` is called with a zone's name when the player walks into one of
## the room's stray zones (see below), if it takes an argument; a `stray`
## that takes none is called for the stairs alone (as before 2 November).
## How soon the same stray zone speaks again once they've left it (s).
const STRAY_AGAIN := 3.0
## A room's camera looks at whoever walks it a metre up from their feet: their
## middle, which is right from across a room. (16 December, Gary: "When player
## is standing at window you can't see his head". Since 2 December the attic's
## walk is handed over at the window, by the west gable, where the camera
## that comes along behind him has no room to: it stands in the corner a
## metre from him, at head height, looking down at his belt, and everything
## above his chest was off the top of the picture until he'd walked a metre
## and a half away.) Near the camera it looks higher now, at their shoulders
## (NEAR_LOOK_UP m from their feet within NEAR_LOOK_FROM m of the lens, easing
## back to the room's own by NEAR_LOOK_TO), so their head is always in the
## picture. `near_look` false: as it was (the tests' before).
static var near_look := true
const NEAR_LOOK_UP := 1.5
const NEAR_LOOK_FROM := 1.1
const NEAR_LOOK_TO := 2.6

static func walk_room(w: World, room: Dictionary, cam_at: Vector3, done: Callable, follower := "", stray := Callable()) -> void:
	var root: Node3D = room.root
	var floor_y := float(room.floor_y)
	var target = [null]
	# "stairs_zone": a patch of floor (the foot of the stairs) where `stray` is
	# called when the player walks into it, once, and again if they come back;
	# they're stopped and turned back a step while whoever it is says so.
	# "stray_zones" (2 November: the taproom's two open doorways, Gary: "if
	# player tries to walk through either of the open doors have a message
	# pop up"): more of the same, each {"name", "rect", "back"}, `back` the
	# way (in the room's x/z) they're turned back a step, named to `stray`
	var zones: Array = []
	if room.has("stairs_zone"):
		var sz: Rect2 = room.stairs_zone
		zones.append({"name": "stairs", "rect": sz, "back": Vector2(0, -1)})
	for z in room.get("stray_zones", []):
		zones.append(z)
	var in_zone := ""
	# when each zone last spoke (by name): a zone speaks again once its
	# STRAY_AGAIN has passed, and another zone speaks whenever it's entered
	# (5 November, Gary: "Bram doesn't try and stop you when you approach
	# the second door to the right of the fireplace": one clock served every
	# zone, so going from the kitchen's doorway to the passage's within six
	# seconds, a two-second walk, met silence at the second)
	var strayed_at := {}
	var held_until := 0.0   # (no walking while they're being turned back)
	var way: Array = []     # a tap's walk round the furniture, and which tap it's for
	var way_to = null
	# the walk's own clock, in game time (frames' deltas), not the wall clock:
	# the same to a player, but a test run at --fixed-fps in keys mode gets
	# through 3 s of game in well under 1.6 s of real time, and its tap on
	# the door after Bram's "Wrong way" fell inside the hold and was dropped
	# (23 October: "timed out waiting for the door" on a quiet machine)
	var clock := 0.0
	# (the follower is theirs to move only until a staged walk takes them)
	var fb0 := Cine.body(w, follower) if follower != "" else null
	var follow_token := int(fb0.get_meta("cine_path", 0)) if fb0 != null else 0
	var on_tap := func(pos: Vector2) -> void:
		if w.hud.menu_open():
			return
		var from := w.cam.project_ray_origin(pos)
		var dir := w.cam.project_ray_normal(pos)
		if absf(dir.y) < 0.001:
			return
		var t := (floor_y - from.y) / dir.y
		if t > 0.0:
			target[0] = from + dir * t
			w._spawn_tap_ring(target[0])
	w.hud.tapped.connect(on_tap)
	w.busy = true
	w.cine = true
	var pf = w.player_doll
	# (the room's "look_off": where the camera looks, from their feet; 1 m up
	# unless the room says: the look back's, past his head down the hill)
	var look_off: Vector3 = room.get("look_off", Vector3(0, 1.0, 0))
	var look := w.player.global_position + look_off
	while is_instance_valid(w) and w.is_inside_tree():
		var dt := w.get_process_delta_time()
		clock += dt
		var p := w.player.global_position
		if done.call(p):
			break
		var move := Vector3.ZERO
		# (a thing in the room tapped from further off, a Use with reach: it
		# asks the world to walk the player there, and in here that's ours)
		if w._move_target != null:
			target[0] = w._move_target
			w._move_target = null
		if clock < held_until:
			target[0] = null
		elif not w.hud.menu_open() and not (w.hud.dialogue.visible and not w.hud.dialogue.barking()):
			var iv: Vector2 = w.hud.pad.vector
			var k := Input.get_vector("move_left", "move_right", "move_up", "move_down")
			if k.length() > iv.length():
				iv = k
			if iv.length() > 0.15:
				target[0] = null
				# up the screen is away from the camera
				var fwd := -w.cam.global_transform.basis.z
				fwd.y = 0.0
				fwd = fwd.normalized()
				var right := fwd.cross(Vector3.UP)
				move = right * iv.x - fwd * iv.y
				if move.length() > 1.0:
					move = move.normalized()
			elif target[0] != null:
				var to: Vector3 = target[0] - p
				to.y = 0.0
				if to.length() < 0.12:
					target[0] = null
				else:
					move = to.normalized()
					# (29 December, tests/taproom_walk_test.gd: a tap straight across
					# the table walked him into its edge and left him there. He goes
					# round what's in the way: room_way)
					if way_to != target[0]:
						way_to = target[0]
						way = room_way(room, p, target[0], zones)
					while not way.is_empty() and Vector2(way[0].x - p.x, way[0].z - p.z).length() < 0.14:
						way.pop_front()
					if not way.is_empty():
						var step: Vector3 = way[0] - p
						step.y = 0.0
						move = step.normalized()
		var np := p + move * 2.3 * dt
		# stay on the floor, out of the furniture
		np = room_clamp(room, np)
		var moved := (np - p).length() / maxf(dt, 0.0001)
		w.player.global_position = np
		pf.walking = moved > 0.3
		if pf is Figure3D:
			(pf as Figure3D).gait = "walk"
			(pf as Figure3D).pace = moved if moved > 0.3 else 0.0
		if move.length() > 0.1:
			pf.face(move, w.cam)
		if follower != "":
			_follow_step(w, follower, 1.6, dt, 2.0, room, follow_token)
		if not zones.is_empty() and stray.is_valid():
			var lp := root.to_local(np)
			var here := ""
			var hit: Dictionary = {}
			for z in zones:
				if (z.rect as Rect2).has_point(Vector2(lp.x, lp.z)):
					here = String(z.name)
					hit = z
					break
			if here != "" and here != in_zone and clock - float(strayed_at.get(here, -100.0)) > STRAY_AGAIN:
				strayed_at[here] = clock
				target[0] = null   # (they stop: the way's wrong)
				held_until = clock + 1.6
				if stray.get_argument_count() > 0:
					stray.call(here)
				elif here == "stairs":
					stray.call()
				# a step back out of it, facing the room again
				var rect: Rect2 = hit.rect
				var dir: Vector2 = (hit.back as Vector2).normalized()
				var edge := Vector2(rect.get_center().x if dir.x == 0.0 else (rect.position.x if dir.x < 0.0 else rect.end.x),
					rect.get_center().y if dir.y == 0.0 else (rect.position.y if dir.y < 0.0 else rect.end.y))
				var back2 := edge + dir * 0.45
				var out_at := root.to_global(Vector3(back2.x, 0.0, back2.y))
				out_at.y = floor_y
				var tb := w.create_tween()
				tb.tween_property(w.player, "global_position", out_at, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				pf.face(out_at - np, w.cam)
			in_zone = here
		# the camera stays up in its corner and turns to keep them in view
		# (or, with "cam_follow", comes along behind them: the tunnel)
		# (16 December, Gary: "When player is standing at window you can't see
		# his head": near_look)
		var off := look_off
		if near_look:
			var away := Vector2(w.cam.global_position.x - np.x, w.cam.global_position.z - np.z).length()
			off.y = lerpf(maxf(look_off.y, NEAR_LOOK_UP), look_off.y, smoothstep(NEAR_LOOK_FROM, NEAR_LOOK_TO, away))
		look = look.lerp(np + off, minf(1.0, dt * 4.0))
		var cam_want: Vector3 = (room.cam_follow as Callable).call(np) if room.has("cam_follow") else cam_at
		w.cam.global_position = w.cam.global_position.lerp(cam_want, minf(1.0, dt * 3.0))
		w.cam.look_at(look, Vector3.UP)
		await w.get_tree().process_frame
	if not is_instance_valid(w):
		return
	if w.hud.tapped.is_connected(on_tap):
		w.hud.tapped.disconnect(on_tap)
	pf.walking = false
	if pf is Figure3D:
		(pf as Figure3D).pace = 0.0
	if follower != "":
		var ff = Cine.fig(w, follower)
		var fb := Cine.body(w, follower)
		if ff != null and fb != null and int(fb.get_meta("cine_path", 0)) == follow_token:
			ff.walking = false


## The way from `a` to `b` in a room (walk_room's), round its furniture and clear
## of the patches of floor he'd be turned back from: the corners to walk by, `b`
## last. Straight there, if nothing's between. (A grid a hand's length across,
## the shortest way through it, and then every corner taken out that can be seen
## past.)
const WAY_CELL := 0.18
static func room_way(room: Dictionary, a: Vector3, b: Vector3, zones: Array = []) -> Array:
	var root: Node3D = room.root
	var rect: Rect2 = room.walk
	var free := func(p: Vector2) -> bool:
		if not rect.grow(0.01).has_point(p):
			return false
		for c in room.blocks:
			if p.distance_to(c[0]) < float(c[1]) + 0.01:
				return false
		for k: Rect2 in room.get("keep_out", []):
			if k.has_point(p):
				return false
		for z in zones:
			if (z.rect as Rect2).has_point(p):
				return false
		return true
	var clear := func(p: Vector2, q: Vector2) -> bool:
		var n := maxi(1, ceili(p.distance_to(q) / 0.07))
		for i in n + 1:
			if not free.call(p.lerp(q, float(i) / n)):
				return false
		return true
	var la := root.to_local(a)
	var lb := root.to_local(b)
	var from := Vector2(la.x, la.z)
	var to := Vector2(clampf(lb.x, rect.position.x, rect.end.x), clampf(lb.z, rect.position.y, rect.end.y))
	if clear.call(from, to):
		return [b]
	var nx := ceili(rect.size.x / WAY_CELL)
	var nz := ceili(rect.size.y / WAY_CELL)
	var g := AStarGrid2D.new()
	g.region = Rect2i(0, 0, nx + 1, nz + 1)
	g.cell_size = Vector2.ONE * WAY_CELL
	g.offset = rect.position
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.update()
	var near := func(p: Vector2) -> Vector2i:
		var best := Vector2i(-1, -1)
		var d := INF
		for x in nx + 1:
			for z in nz + 1:
				if not g.is_point_solid(Vector2i(x, z)):
					var e := g.get_point_position(Vector2i(x, z)).distance_squared_to(p)
					if e < d:
						d = e
						best = Vector2i(x, z)
		return best
	for x in nx + 1:
		for z in nz + 1:
			if not free.call(rect.position + Vector2(x, z) * WAY_CELL):
				g.set_point_solid(Vector2i(x, z), true)
	var s: Vector2i = near.call(from)
	var e: Vector2i = near.call(to)
	if s.x < 0 or e.x < 0:
		return [b]
	var pts := Array(g.get_point_path(s, e))
	if pts.is_empty():
		return [b]
	# (as few corners as will do)
	var out: Array = []
	var at := from
	var i := 0
	while i < pts.size():
		var far := i
		for j in range(pts.size() - 1, i, -1):
			if clear.call(at, pts[j]):
				far = j
				break
		at = pts[far]
		var w3 := root.to_global(Vector3(at.x, la.y, at.y))
		out.append(w3)
		i = far + 1
	if clear.call(at, to):
		out.append(b)
	return out


## A spot in a room (walk_room's) kept on its floor and out of its
## furniture: inside "walk", out of the round "blocks" and the square
## "keep_out" patches (the stairs), in the room's own x/z.
static func room_clamp(room: Dictionary, np: Vector3) -> Vector3:
	var root: Node3D = room.root
	var rect: Rect2 = room.walk
	var lp := root.to_local(np)
	lp.x = clampf(lp.x, rect.position.x, rect.end.x)
	lp.z = clampf(lp.z, rect.position.y, rect.end.y)
	for b in room.blocks:
		var c: Vector2 = b[0]
		var off := Vector2(lp.x, lp.z) - c
		var r: float = b[1]
		if off.length() < r:
			off = off.normalized() * r if off.length() > 0.001 else Vector2(0, r)
			lp.x = c.x + off.x
			lp.z = c.y + off.y
	for k: Rect2 in room.get("keep_out", []):
		if k.has_point(Vector2(lp.x, lp.z)):
			# out by the nearest side
			var dl := lp.x - k.position.x
			var dr := k.end.x - lp.x
			var dt := lp.z - k.position.y
			var db := k.end.y - lp.z
			var m := minf(minf(dl, dr), minf(dt, db))
			if m == dl:
				lp.x = k.position.x
			elif m == dr:
				lp.x = k.end.x
			elif m == dt:
				lp.z = k.position.y
			else:
				lp.z = k.end.y
	np = root.to_global(lp)
	# a room's floor is flat; a hillside ("ground") follows the land
	np.y = (room.ground as Callable).call(np) if room.has("ground") else float(room.floor_y)
	return np


## One frame of someone walking after the player, staying `keep` metres
## behind (at up to `speed` m/s), looking at them when they stop. In a
## room (walk_room's), they keep out of its furniture too.
## How close the player can come to someone following them before that
## someone steps back (their personal space, m).
const FOLLOW_SPACE := 0.6


static func _follow_step(w: World, who: String, keep: float, dt: float, speed: float, room := {}, token := -1) -> void:
	var b := Cine.body(w, who)
	var f = Cine.fig(w, who)
	if b == null or f == null:
		return
	if token >= 0 and int(b.get_meta("cine_path", 0)) != token:
		return   # a staged walk (Cine.path) has taken them over: theirs now
	var p := w.player.global_position
	var d := p - b.global_position
	d.y = 0.0
	var dist := d.length()
	if dist < FOLLOW_SPACE and dist > 0.001:
		# the player has walked into them: a step back out of their way,
		# rather than standing to be walked through
		var np := b.global_position - d.normalized() * minf(speed * dt, FOLLOW_SPACE - dist)
		if Cine._on_terrain(w, b):
			np = _round_props(w, np)
			np.y = Cine.ground(w, np)
		elif not room.is_empty():
			np = room_clamp(room, np)
		b.global_position = np
		f.walking = true
		if f is Figure3D:
			(f as Figure3D).gait = "walk"
			(f as Figure3D).pace = 0.6
		f.look_toward(p, w.cam)
	elif dist > keep + 0.25:
		var step := minf(speed * dt, dist - keep)
		var np := b.global_position + d.normalized() * step
		if Cine._on_terrain(w, b):
			np = _round_props(w, np)
			np.y = Cine.ground(w, np)
		elif not room.is_empty():
			np = room_clamp(room, np)
		b.global_position = np
		f.walking = true
		if f is Figure3D:
			(f as Figure3D).gait = "walk" if speed < 3.0 else "run"
			(f as Figure3D).pace = step / maxf(dt, 0.0001)
		f.face(d, w.cam)
	else:
		f.walking = false
		if f is Figure3D:
			(f as Figure3D).pace = 0.0
		f.look_toward(p, w.cam)


## A step that would take someone into a pile of Gary's sacks or a stack of
## his crates, or into anything solid and small (Nell's bench, the well, a
## stool: Cine.blockers), slides round it instead.
static func _round_props(w: World, at: Vector3) -> Vector3:
	var v := village(w)
	if v == null:
		return at
	for pr in v.props_placed + Cine.blockers_at(w, at.y):
		var c: Vector2 = pr[0]
		var r := float(pr[1]) + 0.35
		var off := Vector2(at.x, at.z) - c
		if off.length() < r:
			off = off.normalized() * r if off.length() > 0.001 else Vector2(r, 0)
			at.x = c.x + off.x
			at.z = c.y + off.y
	return at


## Someone (Bram, out of the inn) walks after the player until `on[0]` is
## false, or until a staged walk (Cine.path) takes them over. It runs a frame
## behind whoever turns it off, so its clean-up never touches a walk that
## isn't its own: until 22 October it switched Bram's walking off a frame
## after the green scene had started him towards the Lantern, and he glided
## there in his idle ("Bram floats").
static func follow(w: World, who: String, keep: float, on: Array) -> void:
	var body := Cine.body(w, who)
	var token := int(body.get_meta("cine_path", 0)) if body != null else 0
	while on[0] and is_instance_valid(w) and w.is_inside_tree():
		var dt := w.get_process_delta_time()
		var sp := 2.0
		var b := Cine.body(w, who)
		if b == null or int(b.get_meta("cine_path", 0)) != token:
			return   # staged off somewhere: not ours to stop
		if b.global_position.distance_to(w.player.global_position) > keep + 3.0:
			sp = 3.8   # fallen behind: he hurries
		_follow_step(w, who, keep, dt, sp, {}, token)
		await w.get_tree().process_frame
	if not is_instance_valid(w):
		return
	var b2 := Cine.body(w, who)
	if b2 == null or int(b2.get_meta("cine_path", 0)) != token:
		return
	var f = Cine.fig(w, who)
	if f != null:
		f.walking = false
		if f is Figure3D:
			(f as Figure3D).pace = 0.0
			(f as Figure3D).gait = "walk"


# ============================================================ the opening ===
# Master Script v3, P1 · The attic and the taproom. The lines, word for word.

## Morrowen's line, spoken over the dream of the white sky (28 October, Gary:
## "the speech at the beginning of the game happen while we see the sky and
## it turning white"; until then it was spoken once he'd got out of bed).
## His recording, morrowen_attic (v7's one new line for her).
const ATTIC := [
	{"who": "morrowen", "say": "Every soul in my book starts with a debt. Most spend a lifetime paying interest on a life they never asked for, trying to balance an account that was written before they were born.", "vo": "morrowen_attic"},
]
## At the glass, once the name's written in the frost (v7, Q0; Gary, 24
## October: written, not remembered, so it doesn't sound like amnesia).
const NAMED := [
	{"who": "player", "say": "[i]{name}. Same as every winter. Bram still calls me Sprout.[/i]", "feel": "fond"},
]
## The first thing at the glass, with the mark in it (16 December, the story
## critic's 8, Gary's "fix": the film had just shown the mark white on his
## neck and him bolt upright, and thirty seconds later at the glass he
## thought about collars. "The one alarming thing that has happened to him
## today ... is dropped by the man it happened to." And it never
## has before: Gary's answer the same evening.)
const MARK_BURNED := [
	{"who": "player", "say": "[i]Cold as ever, now. A minute ago it had me out of bed like a brand.[/i]", "feel": "worried"},
	# (Gary, 16 December, asked whether it had ever burned before: "no it hasn't")
	# (17 December, yesterday evening's 11a: "Twenty years" three times in six
	# boxes; 21 December, the critic's 7, Gary's yes: no "once", as Attic-2's
	# "He's never once told me..." comes four boxes later in the same voice.
	# Its recording is his 17-13 take with "once" cut out until he re-takes it)
	{"who": "player", "say": "[i]All my life, and it's never done that.[/i]", "feel": "worried"},
]
## The reflection hub (v7): both questions can be asked; stepping away moves on.
const REFLECTION := [
	# (16 December, the critic's 16: the two were questions he asked himself,
	# "How long have I lived under Bram's roof?", there for the player. Now
	# they're things he does; every answer is as it was.)
	{"ask": ["Do up my collar over the mark.", "Look round the attic."], "leave": "Step away from the glass.", "then": [
		# (28 November, Gary's "8": "we can't have player as only one or he
		# would of known he was always unique which doesn't really work". It
		# was "Because you are unbound. The gods hold no mortgage on your
		# soul..." and "...a person who owes nothing is a rarity... and a
		# threat to Aurex Morne's bank.": the hero explaining the world to
		# himself, and knowing what only the Herald tells him at dawn. Now he
		# knows only that Bram makes him hide it and never says why. His
		# thoughts are "I" throughout, as the name in the frost was.)
		[
			{"set": "collar_done"},
			# (26 December, Gary: "When player is looking in mirror and talking
			# about collar he should actually do up his collar": his hands up
			# his shirt's front, a button at a time, the collar stood round
			# his neck over the mark, his right hand smoothing it there for
			# the first thought, and down for the second: collar_up, collar_settle)
			{"scene": "attic_collar_up"},
			# (17 December, the critic's Prologue 13: the choice is an action now, so
			# no "Because")
			{"who": "player", "say": "[i]Every morning since I could manage the buttons, Bram's had me do this. \"Folk ask questions about marks,\" he says.[/i]", "feel": "thinks"},
			{"scene": "attic_collar_settle"},
			{"who": "player", "say": "[i]He's never once told me what the answer is. I stopped asking about the time I stopped growing.[/i]", "feel": "hurt"},
		],
		# (12 November, Gary: "The mirror's crater answer should add something
		# new, since the player has just lived it." It used to tell the crater
		# again: "Ever since an old man walked out of a crater in the Shardlands
		# carrying a baby tucked inside his heavy coat." Now it's what he's been
		# told, and what Bram won't say: the player knows what else was there.)
		[
			# (22 December, Gary: "Look around attic - he doesn't look". The
			# choice was a thing he does since 16 December, and all that
			# happened was three thoughts over his face in the glass. Now he
			# turns from the glass and looks: the room in the picture, his
			# eyes going over it, and the picture with them; the thoughts
			# over that, the last of them on the bed; then back to the glass
			# for whatever's left to ask: look_round, look_back)
			{"scene": "attic_look_round"},
			{"who": "player", "say": "[i]Twenty years. Bram tells it in one breath: he found me in the snow, out in the Shardlands, and carried me home inside his coat.[/i]", "feel": "thinks"},
			{"who": "player", "say": "[i]Ask what he was doing out there, or what else was there that night, and he finds a barrel that needs moving.[/i]", "feel": "sly"},
			{"scene": "attic_look_bed"},
			# (28 November, Gary's recording, 0021: "unexplained gold")
			{"who": "player", "say": "[i]He bought this inn with unexplained gold, gave me a bed, and taught me to keep my head down.[/i]", "feel": "thinks"},
			{"scene": "attic_look_back"},
		],
	]},
]
const BRAM_CALLS := [
	{"who": "bram", "say": "You coming down, Sprout? The draught blew out the lamp, the porridge is getting cold, and Ironvault's bailiffs don't wait for the sun to clear the pass.", "feel": "loud"},
]
## The taproom (v7): Bram behind the counter with a rag; his hub; the crate
## from the corner. Corin's duel comes first (Gary, 24 October), so Tam is
## for afterwards.
const TAPROOM := [
	# (2 November, Gary: say who left it: it's the player he's telling off)
	# (17 December, the night review's 20: or he latched it, and Bram has
	# noticed before he's off the last stair)
	{"if": "p1_shutter", "then": [
		# (17 December, the critic's Prologue 14: dry, and he's noticed the boy
		# is different today; "The mark woke me." answers it)
		{"who": "bram", "say": "Shutter's latched. First time this winter.", "feel": "thinks"},
		# (17 December, the build check's 3: the question waits for the
		# player's answer, "The mark woke me. It was burning.")
		{"who": "bram", "say": "You sickening for something?", "feel": "worried"},
	], "else": [
		{"who": "bram", "say": "You left the shutter unlatched again, Sprout. Cold air costs firewood, wood costs coin, and coin is the one thing nobody in Ashford has enough of today.", "feel": "hard"},
		{"who": "bram", "say": "Eat something first. I'm not having you walking down to the green on an empty stomach.", "feel": "warm"},
	]},
	# (16 December, the critic's 8, Gary's "fix": a first thing to say that's
	# the hero's own. He tells Bram the mark burned; the rag stops; two
	# words; and then there's a barrel wants moving, as the mirror said
	# there would be: "Ask what he was doing out there ... and he finds a
	# barrel that needs moving." No thought of the hero's after it: the
	# player gets there first.)
	# (2 January 2027, Gary's "yes for 1-7": the bailiffs and Sterne are asked
	# about at his stool in the evening now, Ashford._bram_hub. Four boxes off
	# the longest road to the first duel.)
	{"ask": ["The mark woke me. It was burning.", "Is Tam going to lose the mill tonight?"],
		"leave": "I'll get the lanterns down to the green.", "then": [
		[
			{"scene": "rag_stops"},
			{"who": "bram", "say": "Was it.", "feel": "hard"},
			{"scene": "rag_goes_on"},
			# (17 December, yesterday evening's 11b: to a player who did it up at
			# the glass a minute ago, "Do your collar up." was wrong)
			{"if": "collar_done", "then": [
				{"who": "bram", "say": "Keep your collar up. And when the lanterns are hung, there's a barrel in the cellar wants moving.", "feel": "hard"},
			], "else": [
				{"who": "bram", "say": "Do your collar up. And when the lanterns are hung, there's a barrel in the cellar wants moving.", "feel": "hard"},
				# (26 December: told to, he does: the same hands, at the bar)
				{"scene": "bar_collar_up"},
			]},
		],
		[
			{"who": "bram", "say": "Tam's down there right now counting flour sacks he hasn't even ground yet.", "feel": "worried"},
			{"who": "bram", "say": "Poor bastard can't read the letter in his own pocket, and he's too proud to ask Nell.", "feel": "sad"},
			# (16 December, the critic's 18: why Bram, his friend of twenty
			# years, hasn't read it for him)
			{"who": "bram", "say": "He'd not show it to me: I'm the one man here who owes them nothing.", "feel": "thinks"},
			{"who": "bram", "say": "Look in on him once Corin's had his duel. He won't ask, so you'll have to.", "feel": "worried"},
		],
		# (19: the inn's roof is asked about at his stool in the evening now,
		# Ashford._bram_evening)
	]},
	{"who": "bram", "say": "Finish your porridge. Then the lantern crate, from the corner: take it down to the green."},   # (17d: porridge has no crumbs)
]
## Once the menu's been opened and shut (menu_lesson, 29 December). It was
## "(Tap the three lines ...) (It stops the game, and saves it.)" in passing
## at the door.
const MENU_DONE := [{"say": "[i](The menu stops the game and saves it, whenever you like. The gods are in there now; the people you meet, your cards and How to Duel fill up as you go.)[/i]"}]
## The two things to find in the taproom before the crate (2 January 2027; here,
## with the room's other words, so the voice sheet has them where they're heard:
## _box_hands and _fire_eye play them).
## (That day's review, G1: the box's thought was "It's never down off its
## shelf.", three minutes before Bram's "You've sat at my elbow through more
## duels than Corin's had hot dinners." and the duel's "a hundred evenings at the
## taproom table". It's down most nights. What's odd is the hour.)
const BOX_THOUGHT := [{"who": "player", "say": "[i](Bram's card box, down off its shelf at breakfast. It never comes down before dark.)[/i]", "feel": "thinks"}]
const BOX_HANDS := [{"who": "bram", "say": "Hands.", "feel": "hard"}]
const FIRE_THOUGHT := [{"who": "player", "say": "[i](Something in the coals opened one eye at me, and shut it. Bram would say it's the draught.)[/i]", "feel": "shock"}]
## If the player dawdles on the way (said in passing; they keep walking).
const DAWDLE := "The green. Big pole, middle of it. You've walked there every day of your life."
## If they head back up the stairs with the crate (Gary, 19 October).
const WRONG_WAY := "Wrong way, Sprout. The green's out the door, not up the stairs."
## If they head through the kitchen's or the back passage's doorway (2
## November, Gary): with the crate, their own thought; before it, Bram.
const DOORS_LATER := "[i]I need to get these lanterns to the green first.[/i]"
const DOORS_FIRST := "Not through there, Sprout. The crate. Corner by the door."
## If they head off down the lane to Tam's mill with the crate still in their
## arms (1 November, Gary: "the game glitches: make it so Bram stops you and
## reminds you where to go"). Bram calls them back, they turn round, and he
## says where the crate goes.
const LANE_TOO_SOON := [
	{"who": "bram", "say": "Oi! Not that way, Sprout. Tam's mill can wait.", "feel": "loud"},
	{"who": "bram", "say": "Lanterns first. The green: the big pole in the middle of it. Then you can go where you like."},
]
## (29 December, Gary: "always has been needs to be changed as things first time
## in 2000 years they have done this": it's the Great Lantern's own pole, and
## the Great Lantern is only for the end of an Age.)
const AT_GREEN := [{"who": "bram", "say": "Top hook's yours, Sprout. No one's hung a light up there in two thousand years.", "feel": "warm"}]
## At sundown, by the line (17 December, the night review's 21).
const LIGHT_THEM := [{"who": "bram", "say": "You hung them. You light them.", "feel": "warm"}]
## (2 January 2027, that day's review, G7: HUNG is gone. Nothing had played it
## since the lanterns were hung by hand, and its lines, which sent the player to
## Tam before Corin, were still on the voice sheet to be recorded: 0039 to 0041.)

## How long the dream of the white sky plays before the player wakes (s),
## with nothing spoken over it: about 2 s of the night sky through the attic
## window, an even fade to white over about 2.5 s, and a beat of white
## (CineOverlay.dream_sky); 0 goes straight from the caption to the attic.
## Since 28 October Morrowen speaks over it (_dream), and it lasts as long
## as her line: the sky a moment on its own (DREAM_LEAD), her words over
## the stars, the white coming over it through her last few words
## (DREAM_WHITE) so it's full as she finishes, then the beat of white
## (DREAM_HOLD) and black on the drum.
const DREAM_SECS := 5.2
## The Night of the White Sky (WhiteSky, 3 November) in place of the dream;
## false puts the five seconds of stars back.
const MEMORY := true
const DREAM_LEAD := 1.2
const DREAM_WHITE := 2.6
const DREAM_HOLD := 0.8
## How near the Great Lantern counts as "at the green" (m).
const GREEN_R := 6.5
## Where the player puts the crate down: the Lantern's south side, clear of
## the well, the bench and the stalls, a couple of steps from the hoist.
const GREEN_SPOT := Vector3(0.9, 0.0, 2.5)
## Seconds without getting nearer the green before Bram says where it is.
const DAWDLE_SECS := 14.0


## The opening, from wherever a game closed part-way left it (p1_stage) to
## "Find Tam at the hay cart". New Game runs it from the attic (World calls
## the area's intro()); a game closed during it runs it again from the start
## of the part it was in (resume()).
static func opening(w: World) -> void:
	var v := village(w)
	# a frosty morning (v7): the village by day, before the attic's window
	# view of it is taken
	v.set_daylight(1.0)
	pose(w)
	w.busy = true
	w.hud.set_controls_visible(false)
	mute_all_but(w, [], true)
	# Bram teaches walking and talking himself, with the Objective line
	# naming the buttons: the world's old standing hints never show
	Game.settings["first_steps"] = 2
	Game.save_settings()
	w.hud.show_hint("")
	var stage := String(Game.flag("p1_stage", "attic"))
	var i := maxi(0, STAGES.find(stage))
	if i <= 1:
		# the views out of the attic window and the taproom door are taken
		# before the rooms' own lighting goes in
		Cine.overlay(w).black(true)
		InnRooms.attic(v)
		InnRooms.eve(v)
		for k in 3:
			await w.get_tree().process_frame
	for k in range(i, STAGES.size()):
		Game.set_flag("p1_stage", STAGES[k])
		Game.save_game()
		PerfLog.at("ashford morning: the " + String(STAGES[k]))   # (the speed log's)
		match STAGES[k]:
			"attic":
				await _attic(w)
			"taproom":
				await _taproom(w)
			"street":
				await _street(w)
			"green":
				await _green(w)
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
	Game.set_flag("p1_stage", "done")
	Game.set_flag("ash_started")
	Game.save_game()
	# (the green as the opening left it: Ashford.resume, which World calls
	# straight after intro() on a New Game, mustn't stage it again)
	w.set_meta("p1_opened", true)
	mute_all_but(w, ["corin"])
	w.end_cine()
	controls_on(w)
	w.busy = false


## P1 · the attic: black, the drum, the caption; the player asleep on the
## straw bed wakes, gets up and goes to the cracked mirror; the narration;
## "Choose your look."
static func _attic(w: World) -> void:
	var v := village(w)
	var a := InnRooms.attic(v)
	go_inside(v)
	var ov := Cine.overlay(w)
	ov.black(true)
	w.cine = true
	var pf = w.player_doll
	# (26 December: the morning begun again, a game closed in the attic and
	# continued: his collar as he slept in it, open, and not yet done up)
	Game.set_flag(CollarUp.FLAG, false)
	Game.set_flag("collar_done", false)
	if pf is Figure3D:
		CollarUp.dress(pf as Figure3D)
	asleep(w)
	# (2 December, night, Gary: "Players eyes are already open when he is in
	# bed": asleep, they're shut, until he wakes)
	if pf is Figure3D and eyes_shut_asleep:
		(pf as Figure3D).eyes_shut(1.0)
	# (3 December, night, Gary's "3": the nightmare on him, his face and neck
	# wet with it as he lies there; soaked as he starts up, drying as he gets
	# his breath back: _jolt_awake, and gone once he's walking)
	if pf is Figure3D and sweats and jolt_wake:
		(pf as Figure3D).sweat(SWEAT_ASLEEP)
	var root: Node3D = a.root
	Cine.shot(w, root.to_global(Vector3(2.45, 1.6, 1.3)), a.bed + Vector3(0.2, 0.15, 0.0), 46.0)
	if MEMORY and _memory_wanted(w) and test_no_snow:
		# (tests only: the memory's end as it leaves it, the child's mark held
		# up on the black, without playing the memory: tests/attic_peek.gd
		# "woken")
		SealMark.hold(w, WhiteSky.MARK_AT, WhiteSky.MARK_SIZE)
		await Cine.caption(w, "Ashford", "The last day of the Age.", 2.4)
	elif MEMORY and _memory_wanted(w) and from_waking():
		# (26 December, Gary: "a mac version that starts from waking in bed as
		# im happy with the shard lands bit": New Game from the waking, the
		# tester's start, Game.new_game_at_waking.) The memory isn't played,
		# or made. What it leaves is put up as it leaves it, so the waking is
		# the game's own: the child's mark lit on the black, the title's theme
		# playing under it (the title screen leaves it playing for this start,
		# as the memory's last moments bring it up), a breath on the mark
		# alone, the caption, and the theme out as he wakes under the mark.
		if w.has_meta("white_sky"):
			# (one made ahead under the title isn't wanted)
			var unwanted = w.get_meta("white_sky")
			w.remove_meta("white_sky")
			if is_instance_valid(unwanted) and unwanted is Node:
				(unwanted as Node).queue_free()
		woke_without_snow += 1
		PlayRecord.note("skipped", "", "New Game from the waking: the Night of the White Sky left out (the tester's start)")
		var seal := SealMark.hold(w, WhiteSky.MARK_AT, WhiteSky.MARK_SIZE)
		seal.glow_to(1.0, WAKING_MARK_IN)
		await Cine.wait(w, WAKING_MARK_IN + WAKING_MARK_ALONE)
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
		await Cine.caption(w, "Ashford", "The last day of the Age.", 2.4)
		Music.stop(1.6)
	elif MEMORY and _memory_wanted(w):
		# The Night of the White Sky (3 November, Gary): twenty years ago in
		# the Shardlands, Bram finds the child and duels the faceless hunter
		# for it; Morrowen's line is spoken over its sky. It ends on black.
		# (9 December: made ahead under the title screen with this Ashford,
		# prepare_memory, so the snow comes up at once; made here only if it
		# wasn't)
		var m: WhiteSky = null
		if w.has_meta("white_sky"):
			var ahead = w.get_meta("white_sky")
			w.remove_meta("white_sky")
			if is_instance_valid(ahead) and ahead is WhiteSky:
				m = ahead as WhiteSky
		if m != null and m.is_inside_tree():
			while not m.made and is_instance_valid(m):
				await w.get_tree().process_frame
			m.release()
		else:
			m = WhiteSky.new()
			m.w = w
			w.add_child(m)
		# the village isn't drawn under it (the memory has a 3D view of its
		# own, and a phone shouldn't draw both)
		var vp := w.get_viewport()
		vp.disable_3d = true
		await m.play()
		ov.black(true)
		vp.disable_3d = false
		m.queue_free()
		PerfLog.at("ashford morning: the attic")   # (the memory named its own parts: the attic's again)
		# (28 November, Gary's "9 fix all that": it was "The last night of the
		# Age." over a morning; the night is still to come)
		await Cine.caption(w, "Ashford", "The last day of the Age.", 2.4)
		if SealMark.held(w.get_tree()) != null:
			# (15 November: the memory left the child's mark up on the black,
			# and the title's theme playing. The theme goes out here; the
			# village's music comes in as he wakes under the mark,
			# _wake_on_the_mark, after the child's tune)
			Music.stop(1.6)
		elif not w.music.is_empty():
			Music.play(w.music, 4.0, true)
	else:
		await Cine.caption(w, "Ashford", "The last day of the Age.", 2.4)
	var memory := MEMORY and _memory_wanted(w)
	# the dream they're about to tell Bram about: the night sky from the
	# bed, Morrowen's words over it, and the white light that takes it; cut
	# to black on the drum (until 3 November: the memory takes its place)
	if not memory and DREAM_SECS > 0.0:
		await _dream(w, ov)
		# Morrowen speaks alone over the sky; the village's music comes in
		# softly as he wakes (Ashford.quiet_start held it back till now)
		if not w.music.is_empty():
			Music.play(w.music, 4.0, true)
	# (25 October, Gary: getting out of bed "a little bit faster": the whole
	# rise, from the fade-up to standing, is about seven seconds now where
	# it was twelve; each movement is the same, just brisker. 8 November,
	# Gary: "Bed scene looks much better, can we now make it slightly faster":
	# a quarter off again, RISE_STIR to STRETCH_SECS, every movement the same)
	await Cine.wait(w, 0.2)
	var held: SealMark.Held = SealMark.held(w.get_tree()) if memory else null
	if held != null and SealMark.on_hero(w) != null:
		# (15 November, Gary's yes to "the mark links the two times") the
		# attic's first picture is his own mark, under the child's
		await _wake_on_the_mark(w, a, root, held)
	else:
		if held != null:
			held.let_go(0.8)
		if memory:
			# the mark under his collar still glowing from the dream, fading as
			# he comes round (it was the mark that showed him the night)
			SealMark.blaze(w, 0.45, 0.01)
			w.get_tree().create_timer(0.9, false).timeout.connect(func() -> void:
				if is_instance_valid(w):
					SealMark.blaze(w, 0.0, 2.2))
			w.get_tree().create_timer(3.4, false).timeout.connect(func() -> void:
				if is_instance_valid(w):
					SealMark.show_on(w, false))
		Cine.fade(w, 0.0, 1.0)
	# (2 December, night: woken on the mark, he starts up out of sleep,
	# _jolt_awake: the blanket flung off, sat bolt upright with his hand on his
	# burning neck, and up out of bed from there)
	var jolt: bool = jolt_wake and not whole_shot.is_empty() and pf is Figure3D and (pf as Figure3D).anim != null \
		and (pf as Figure3D)._ensure("get_out_of_bed") and (a.blanket is MeshInstance3D) and (a.blanket as MeshInstance3D).has_meta("rows")
	var side: Vector3 = a.bed_side
	if jolt:
		await _jolt_awake(w, pf as Figure3D, a, root)
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
		# (2 December, night, Gary's "3 yes") over to the window, the picture
		# going with him in one move: _to_the_window
		if to_window:
			await _to_the_window(w, a, root)
		else:
			# a step on from the bed, to where he turns to the window
			var step0 := w.player.global_position.lerp(side, 0.5)
			step0.y = (a.bed_side as Vector3).y
			await Cine.path(w, "player", [step0], RISE_STEP)
	elif not whole_shot.is_empty():
		# (woken on the mark: the first thing he does is put his hand to his
		# neck, where it was, _hand_to_neck; then from the whole of him the
		# camera glides round to the bed's own shot as he stirs, its eyes on
		# him; it went there through the dark until 15 November)
		if pf is Figure3D:
			(pf as Figure3D).eyes_shut(0.0, 0.25)
			await _hand_to_neck(w, pf as Figure3D)
		Cine.move(w, root.to_global(Vector3(2.15, 1.5, 1.1)), a.bed + Vector3(0.3, 0.2, 0.2), RISE_STIR + 1.5, 46.0)
		whole_shot = []
	else:
		if pf is Figure3D:
			(pf as Figure3D).eyes_shut(0.0, 0.25)
		Cine.drift(w, root.to_global(Vector3(2.45, 1.6, 1.3)), root.to_global(Vector3(2.15, 1.5, 1.1)),
			a.bed + Vector3(0.2, 0.15, 0.0), a.bed + Vector3(0.3, 0.2, 0.2), 2.4, 46.0)
	if not jolt:
		await Cine.wait(w, RISE_STIR)
	# wakes to the drum: sits up, throws the blanket back, swings his legs
	# over the side of the bed, sits there a breath, then stands up off it
	if pf is Figure3D and not jolt:
		var fig := pf as Figure3D
		var rise_clip := fig.anim != null and fig._ensure("get_out_of_bed")   # (borrowed from Player A by the other looks)
		# his right hand finds the blanket's hem beside him and throws it
		# back across him to the wall, the cloth following the hand
		# (BlanketThrow); then the hand goes down on the mattress and he
		# pushes himself up on it
		var hand := Node3D.new()
		hand.name = "BedHand"
		w.add_child(hand)
		var bl: Node3D = a.blanket
		var on_mattress := (a.lie_at as Vector3) + Vector3(-0.28, a.bed_top + 0.02, 0.34)
		if bl is MeshInstance3D and bl.has_meta("rows"):
			# (2 November, Gary: the arms "deform in unnatural way": the hand
			# was sent to the hem's corner and then to the corner's place in
			# the heap by the wall, up and over on a high arc, and where that
			# was beyond the arm the arm stood straight up like a pole; the
			# hand now goes only as far as the arm reaches from the shoulder
			# he's lying on, low across his chest, and the cloth follows the
			# hand as far as it goes and settles the rest of the way itself)
			await throw_blanket(w, fig, a, hand, BLANKET_SECS)
			if not rise_clip:
				var down := w.create_tween()
				down.tween_property(hand, "global_position", on_mattress, 0.25).set_trans(Tween.TRANS_SINE)
				await down.finished
		elif not rise_clip:
			hand.global_position = on_mattress
			fig.reach(null, hand, 0.3)
			await Cine.wait(w, 0.2)
		if rise_clip:
			await _rise_from_bed(w, fig, a)
			if is_instance_valid(hand):
				hand.queue_free()
			# a step on from the bed, to where he turns to the window
			var step := w.player.global_position.lerp(side, 0.5)
			step.y = (a.bed_side as Vector3).y
			await Cine.path(w, "player", [step], RISE_STEP)
		if not rise_clip:
			await _rise_by_poses(w, fig, a, side)
		if is_instance_valid(hand):
			hand.queue_free()
	elif not jolt:
		var tw := w.create_tween()
		tw.tween_property(w.player, "global_position", Vector3(side.x, side.y, side.z), 0.7).set_trans(Tween.TRANS_SINE)
		await tw.finished
	Cine.look(w, "player", a.window)
	# (1 November, Gary: the getting up "looking a lot better ... can we
	# improve it any more so it looks more real and natural"): on his feet,
	# a slow stretch, both arms up over his head and back down, as anyone
	# does first thing (2 November: the arms turned at the shoulders by a
	# clip of their own, Figure3D.stretch, not reached up after targets)
	# (2 December, night, Gary's "1 yes": woken with a start by his neck
	# burning, a lazy stretch read wrong. Now he rubs the side of his neck
	# where it burned, looking to the window's light: _rub_neck)
	if pf is Figure3D and jolt:
		await _rub_neck(w, pf as Figure3D, a.window)
	elif pf is Figure3D:
		await (pf as Figure3D).stretch(STRETCH_SECS)
	await Cine.wait(w, 0.2)
	# (the last of the sweat drying off him as he walks about)
	if pf is Figure3D and sweats and jolt:
		(pf as Figure3D).sweat(0.0, SWEAT_GONE)
	# the first lesson: walking, to the washbasin, on their own feet
	controls_on(w)
	w.hud._menu_btn.visible = false   # (the pause square is taught at the door)
	if bars_till_walk and w.has_meta("cine_overlay"):
		Cine.overlay(w).bars(false, 0.8)
	coach(w).objective("basin")
	var stand: Vector3 = a.mirror_stand
	# the camera comes along behind them, under the collar beams (4 November,
	# Gary: "when you walk towards mirror it cuts player out due to stairs
	# leading up, character should stay in view": from its corner up by the
	# roof, the beams stepping away across the room came between it and
	# him as he crossed to the glass)
	a["cam_follow"] = func(p: Vector3) -> Vector3:
		var lp := root.to_local(p)
		return root.to_global(Vector3(clampf(lp.x - 2.4, -2.55, 0.3), 1.62, clampf(lp.z + 1.0, 0.6, 1.35)))
	await walk_room(w, a, root.to_global(Vector3(-2.35, 1.62, 1.35)), func(p: Vector3) -> bool:
		return Vector2(p.x - stand.x, p.z - stand.z).length() < 0.8)
	a.erase("cam_follow")
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	coach(w).objective("")
	w.hud.set_controls_visible(false)
	Cine.shot(w, root.to_global(Vector3(0.9, 1.7, 1.45)), a.mirror + Vector3(0, -0.1, 0), 42.0)
	await Cine.path(w, "player", [stand], 1.0)
	Cine.look(w, "player", a.mirror)
	await Cine.wait(w, 0.3)
	# the second: using a thing (E / X / a tap on the mirror)
	await use(w, a.mirror_node, "mirror", 0.0, Vector3.INF, 0.42)
	await _at_the_glass(w, a)


## The sleeper's right hand takes the blanket's hem by them and throws it
## back across them to the wall, the cloth following the hand (BlanketThrow),
## the hand kept within the arm's reach. `hand` is the hand's target, left
## where the throw ends and still reached for (let_go() to give the arm
## back). Used by the morning's rise and by the wake after the white light
## (6 November, Gary: "When you wake up in bed after the white card you're
## not under the covers, your body is half way through them": there he sat
## up and swung his legs out through a blanket that never moved).
static func throw_blanket(w: World, fig: Figure3D, a: Dictionary, hand: Node3D, secs := 0.8, grab := 0.3, grab_wait := 0.2, sweep := 1.0) -> void:
	var bl: Node3D = a.blanket
	if not (bl is MeshInstance3D and bl.has_meta("rows")):
		return
	var corner := _hand_can(fig, "right", BlanketThrow.corner_of(bl))
	hand.global_position = corner
	# (8 November: the hand finds the hem a little quicker, morning and
	# midnight both; the throw's own `secs` is each scene's)
	# (2 December, night: flung off as he wakes with a start, the hand finds it
	# at once: `grab`, `grab_wait`; its right hand only, the left left alone)
	fig._reach("right", hand, grab)
	await Cine.wait(w, grab_wait)
	var bt := BlanketThrow.start(bl, a.blanket_off, hand, secs)
	var to := _hand_can(fig, "right", BlanketThrow.corner_in_heap(bl, a.blanket_off))
	# (`sweep` short of 1: the hand flings it part of the way and lets go, and
	# the cloth goes on into the heap by itself: 2 December, night, waking
	# with a start, sat up, the hand sent all the way to the wall turned his
	# shoulder round)
	var tw2 := w.create_tween()
	tw2.tween_method(func(u: float) -> void:
		var k := u * sweep
		hand.global_position = _hand_can(fig, "right", corner.lerp(to, k) + Vector3(0, sin(k * PI) * 0.1, 0)), 0.0, 1.0, secs * sweep).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT if sweep >= 1.0 else Tween.EASE_IN)
	await tw2.finished
	bt.let_go()


## `to` pulled back towards a hand's own shoulder (the upper arm bone, wherever
## the body is: lying, sitting or standing) until the arm can get there with
## the elbow still a little bent, so a hand sent after something never
## straightens the arm out at it. (_in_reach does the same from a standing
## figure's frame; this reads the shoulder itself, so it holds lying down.)
static func _hand_can(f: Figure3D, side: String, to: Vector3) -> Vector3:
	var sh := f.bone_pos(("Left" if side == "left" else "Right") + "Arm")
	var d := to - sh
	var most := f.arm_reach() * 0.9
	if d.length() > most:
		return sh + d.normalized() * most
	return to


## Up out of the attic bed the way it was done before 27 October, built
## from poses (sat up, slid to the edge, sat on it, stood): for a model
## without the get_out_of_bed clip.
## The dream with Morrowen speaking over it: the night sky through the attic
## window comes up, she speaks (her recording, her words as a subtitle over
## the stars), and the white starts coming over the sky DREAM_WHITE seconds
## before she finishes, so it's full white as her last words end; a beat of
## white, then black. A tap skips her line as any voiced line, and the white
## comes at once. Without her recording (on the web, before the voices pack
## is in) the line waits for a tap like any other, the sky holding under it.
## The memory plays in the game, and in a test only when the test asks for it
## (test_memory: tests/ashford_test.gd plays it; the attic's own stills and
## checks start from the attic as they always have).
static var test_memory := false
## (tests: the memory's end without the memory, _attic)
static var test_no_snow := false
## New Game from the waking (26 December, Gary: "can you give me a mac version
## that starts from waking in bed as im happy with the shard lands bit so dont
## need to check that anymore for errors or improvments"): the Night of the
## White Sky left out of this game, kept in its save (Main sets it on New
## Game, when Game.new_game_at_waking says so and "New Game from the snow"
## wasn't the button), so a game closed in the attic and continued wakes the
## same way. _attic puts up what the memory leaves and goes on as ever. How
## long the child's mark takes to come up on the black, and is left alone
## there before the caption; and how many times it's been done (the tests).
const FROM_WAKING := "p1_from_waking"
const WAKING_MARK_IN := 1.2
const WAKING_MARK_ALONE := 1.0
static var woke_without_snow := 0

static func from_waking() -> bool:
	return bool(Game.flag(FROM_WAKING, false))


## The attic's first picture when the memory has just been played (15
## November, Gary's yes to "the mark links the two times": "The last picture
## of the memory is the child's mark glowing. The first picture of the attic
## is the same mark on the grown hero, in the same place on screen."). The
## memory left the child's mark up on the black (SealMark.Held: `held`). The
## camera is set square on the hero's own mark where he lies asleep, at the
## held mark's place on the screen and its size (SealMark.frame), his mark
## lit as the child's was; the attic comes up out of the black round it, the
## picture of the mark gives way to his own, and the child's tune is heard
## again (Sfx "child_tune").
##
## (15 November, evening, Gary: "When we first see player lying in bed have
## camera draw back to show all of him also the glowing mark is meant to be
## on his neck not chest". It drew a little way back and then went through
## the dark to the bed's own shot, and he was never seen whole.) Then the
## camera draws back from the mark in one move, out and up over the bed on
## the room's side of it, his mark going out and the village's music coming
## in, until all of him lies in the picture, head to foot (_whole_shot); it
## holds there a moment, and as he stirs glides on round to the bed's own
## shot, where he gets up as before (_attic). The way back is away from him
## first, then round: out from his neck and up before it turns towards the
## room, so it never passes close over him (two earlier tries at one move
## to the bed's shot passed low over his hands and waistcoat). How many times
## it has been played (the tests), and the whole-of-him shot it drew back to.
const MARK_WAKE_LENS := 30.0
const MARK_WAKE_HOLD := 1.9
const MARK_WAKE_BACK := 3.4
const MARK_WAKE_WHOLE_HOLD := 0.9
## (2 December, evening, Gary: "When we see the mark on players neck in bed it
## still moves to a different spot".) The mark is lit through his collar and
## the pillow on the close shot (SealMark.through: drawn over whatever lies
## on it), and it went out over the first 1.5 s of the camera's way back to
## the whole of him. On that way the camera swings off the mark's face, up
## and round over the room's side of the bed, and from there what's between
## it and his neck is his jaw, his cheek and his collar: drawn over them all,
## the fading mark slid across his jaw as the camera went, as if it had moved
## off his neck onto his face (the same as 29 November's "the mark is on his
## cheek", seen then on the old model). Now it goes out while the picture
## is still square on to it: begun MARK_OUT_LEAD before the camera moves,
## gone in MARK_OUT_SECS, and drawn behind things again (its depth test
## back) by MARK_DEPTH_AT of the way. `mark_out_first` false: as it was (the
## tests' before).
static var mark_out_first := true
## (6 December, the critic's sign-off review, 11: in the memory, the film's
## bars mean "watch" and none mean "your move"; in the attic they came off
## three seconds in, with the walk not his for another fourteen.) Kept on
## through the waking, and lifted as "Walk to the washbasin." comes up.
## false: off a third of the way through the draw back, as before.
static var bars_till_walk := true
## (`settle_mark` false: framed before it's on him, as it was: the tests' before)
static var settle_mark := true
const MARK_OUT_LEAD := 0.3
const MARK_OUT_SECS := 0.55
const MARK_DEPTH_AT := 0.08
## The whole of him: the lens, how much of the picture's width he fills
## head to foot, and how high over him the camera looks down (degrees).
const WHOLE_LENS := 44.0
const WHOLE_FILL := 0.7
const WHOLE_TILT := 36.0
static var mark_wakes := 0
static var whole_shot: Array = []

static func _wake_on_the_mark(w: World, a: Dictionary, root: Node3D, held: SealMark.Held) -> void:
	var mi := SealMark.on_hero(w)
	# (2 December, evening, Gary: "When we see the mark on players neck in bed
	# it still moves to a different spot". The mark is made the first time
	# it's asked for, here, on a bone attachment, and an attachment isn't
	# where its bone is until the skeleton's next pass: the picture was
	# framed on where his neck would be stood up, and a frame later the mark
	# was 2.2 cm away on his neck as he lies, 7% of the screen off the
	# child's mark it was put under, and seen to jump there as that one let
	# go. Now, still under the black, two frames for it to settle on him.)
	if settle_mark:
		await w.get_tree().process_frame
		await w.get_tree().process_frame
		if not is_instance_valid(w) or not w.is_inside_tree() or mi == null or not is_instance_valid(mi):
			return
	mark_wakes += 1
	# (what lies over it where he sleeps, the pillow or his collar: its light
	# is seen through)
	SealMark.through(w, true)
	SealMark.blaze(w, 0.55, 0.01)
	var view := w.get_viewport().get_visible_rect().size
	var aspect := view.x / maxf(view.y, 1.0)
	var mark := Transform3D(mi.global_transform.basis.orthonormalized(), mi.global_position)
	var close := SealMark.frame(mark, SealMark.SIZE, MARK_WAKE_LENS, held.at, held.size, aspect)
	var whole := _whole_shot(w, a, root, aspect)
	whole_shot = whole
	w.cine = true
	var token := Cine.take_camera(w)
	w.cam.global_transform = close
	w.cam.fov = MARK_WAKE_LENS
	Cine.light_shot(w, mi.global_position)
	Sfx.shared().play("child_tune", 1.0, -3.0)
	# (a film's bars on the close shot: under the lower one, anything of his
	# clothes that comes through the blanket at the foot of so close a picture)
	var ov := Cine.overlay(w)
	ov.bars(true, 0.01)
	Cine.fade(w, 0.0, 1.4)
	await Cine.wait(w, 0.8)
	if is_instance_valid(held):
		held.let_go(1.2)
	if mark_out_first:
		# (2 December, evening) out while the picture is still square on to it
		await Cine.wait(w, MARK_WAKE_HOLD - 0.8 - MARK_OUT_LEAD)
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
		SealMark.go_out(w, MARK_OUT_SECS)
		await Cine.wait(w, MARK_OUT_LEAD)
	else:
		await Cine.wait(w, MARK_WAKE_HOLD - 0.8)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	if not mark_out_first:
		SealMark.go_out(w, MARK_WAKE_BACK * 0.45)
	if not w.music.is_empty():
		Music.play(w.music, 5.0, true)
	# drawn back to the whole of him: straight back from the mark first, then
	# out over the room's side of the bed and up, its eyes going from the mark
	# to the middle of him, the picture turning upright as it goes
	var n := mark.basis.z.normalized()
	var p0 := close.origin
	var p1 := p0 + n * 0.55 + Vector3(0, 0.25, 0)
	var p3: Vector3 = whole[0]
	var p2 := p3 + (p1 - p3) * 0.25 + Vector3(0, 0.1, 0)
	var look0 := mark.origin
	var look1: Vector3 = whole[1]
	var up0 := close.basis.y.normalized()
	var bars_off := [false]
	w.create_tween().tween_method(func(u: float) -> void:
		if not Cine.has_camera(w, token):
			return
		var v := 1.0 - u
		var pos := p0 * v * v * v + p1 * 3.0 * v * v * u + p2 * 3.0 * v * u * u + p3 * u * u * u
		var look := look0.lerp(look1, smoothstep(0.05, 0.85, u))
		var up := up0.lerp(Vector3.UP, smoothstep(0.0, 0.55, u)).normalized()
		var fwd := (look - pos).normalized()
		if absf(fwd.dot(up)) > 0.98:
			up = Vector3.UP if absf(fwd.y) < 0.9 else Vector3.FORWARD
		w.cam.global_transform = Transform3D(Basis.looking_at(fwd, up), pos)
		w.cam.fov = lerpf(MARK_WAKE_LENS, float(whole[2]), smoothstep(0.0, 1.0, u))
		Cine.light_shot(w, look)
		if mark_out_first and u > MARK_DEPTH_AT:
			# (and whatever's left of it seen only where it isn't behind
			# something: his jaw, his collar, the pillow)
			SealMark.through(w, false)
		if u > 0.3 and not bars_off[0] and not bars_till_walk:
			bars_off[0] = true
			ov.bars(false, 0.8), 0.0, 1.0, MARK_WAKE_BACK).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await w.get_tree().create_timer(MARK_WAKE_BACK + MARK_WAKE_WHOLE_HOLD, false).timeout
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	if not bars_off[0] and not bars_till_walk:
		ov.bars(false, 0.01)


## (15 November, evening, Gary: "31 yes": "When he wakes, his hand goes to
## his neck where the mark was"). The first thing he does, lying there as the
## camera has drawn back to the whole of him: his left hand comes up across
## his chest to the right side of his neck, to the place the mark was
## glowing, and rests there a moment, the back of his hand to us; then it
## goes back down and he gets up as before. (His right hand, on the same
## side, was tried first: lying on his back the place is a hand's width from
## that shoulder, and the arm couldn't fold that tight; it stood up off the
## bed instead. Across with the other hand is how anyone lying down does it.)
## The elbow rests low on his chest, towards his feet (NECK_HAND_ELBOW: m
## down his body from the left shoulder, up off it); the palm a little off
## the skin (NECK_HAND_OUT). The camera eases in a little towards his head
## while it does. How long the hand takes up, rests, and takes down; and that
## it did (the tests read it).
const NECK_HAND_UP := 0.7
const NECK_HAND_HOLD := 1.2
const NECK_HAND_DOWN := 0.6
const NECK_HAND_OUT := 0.035
const NECK_HAND_ELBOW := Vector2(0.24, 0.1)
## How much higher than the mark the hand rests (m, straight up).
const NECK_HAND_UP_BY := 0.04
static var hand_to_neck := 0
## (2 December, Gary's "4 yes") Bram's five notes from the Night of the White
## Sky (WhiteSky.MOTIF, the same notes that played as his mark answered the
## child's), very faint over the attic's music as the hero's hand comes to
## his neck where the mark was: the night and the morning twenty years on
## joined. Begun as the hand gets there (NECK_MOTIF_AT of its way up), the
## child's tune at the waking all but over by then; Music.faint lays it
## under the music and dips the music a little for its 7.4 s. How many
## times it was begun (the tests read it).
const NECK_MOTIF_AT := 0.8
static var neck_motif := 0
## (false: the blanket left lying as it was, as before 16 November; the tests' before)
static var lift_blanket := true

static func _hand_to_neck(w: World, fig: Figure3D) -> void:
	var mi := SealMark.on_hero(w)
	if mi == null:
		return
	var n := mi.global_transform.basis.z.normalized()
	var head := fig.bone_pos("Head")
	var to_feet := fig.bone_pos("Hips") - head
	to_feet = to_feet.normalized() if to_feet.length() > 0.01 else Vector3.DOWN
	var t := Node3D.new()
	t.name = "NeckHand"
	w.add_child(t)
	# (16 November, Gary: "When player puts hand to neck in bed his hand goes
	# through the bed": its palm was on the side of his neck at the mark, its
	# fingers down the side of it into the pillow under his head. The hand
	# rests NECK_HAND_UP_BY higher on his neck now, towards his throat, the
	# palm over the place the mark was and the fingertips clear of the pillow;
	# up along the skin, as much as the mark faces sideways (Player D's, at
	# the front of his throat, faces up: his hand isn't lifted off it)
	var up_skin := Vector3.UP - n * Vector3.UP.dot(n)
	t.global_position = mi.global_position + n * NECK_HAND_OUT + up_skin * NECK_HAND_UP_BY
	# (the elbow low on his chest, towards his feet: off his left shoulder,
	# down his body and a little up off it, the way his chest faces)
	var chest_up := fig.bone_pos("Spine2") - fig.bone_pos("Hips")
	chest_up = (chest_up - to_feet * chest_up.dot(to_feet))
	var up_off: Vector3 = (n - to_feet * n.dot(to_feet)).normalized() if chest_up.length() < 0.01 else Vector3.UP
	fig.elbow_to("left", fig.bone_pos("LeftArm") + to_feet * NECK_HAND_ELBOW.x + up_off * NECK_HAND_ELBOW.y)
	hand_to_neck += 1
	var secs := NECK_HAND_UP + NECK_HAND_HOLD + NECK_HAND_DOWN
	if not whole_shot.is_empty():
		var cam_at: Vector3 = whole_shot[0]
		var mid: Vector3 = whole_shot[1]
		Cine.move(w, cam_at.lerp(head, 0.22), mid.lerp(head, 0.35), secs + 0.3, float(whole_shot[2]) - 4.0)
	# (and the blanket lifted over his arm wherever it's under it, so the
	# hand slides up under it and out over its hem, never through it:
	# BlanketTent, until the blanket's thrown back as he gets up,
	# throw_blanket)
	var bl = InnRooms.attic(village(w)).get("blanket", null)
	if lift_blanket and bl is MeshInstance3D and (bl as MeshInstance3D).has_meta("rows") and BlanketTent.on(bl) == null:
		BlanketTent.start(bl, fig, "left")
	fig.reach(t, null, NECK_HAND_UP)
	w.get_tree().create_timer(NECK_HAND_UP * NECK_MOTIF_AT, false).timeout.connect(func() -> void:
		if is_instance_valid(w) and w.is_inside_tree() and Music.faint(WhiteSky.MOTIF):
			neck_motif += 1)
	await Cine.wait(w, NECK_HAND_UP + NECK_HAND_HOLD)
	fig.reach(null, null, NECK_HAND_DOWN)
	await Cine.wait(w, NECK_HAND_DOWN)
	fig.elbow("left", Vector3.INF, 0.01)
	if is_instance_valid(t):
		t.queue_free()


## (2 December, night, Gary: "Players eyes are already open when he is in bed
## - what if instead of sitting up slowly he jumps up in bed with his neck
## burning".) He lay there with his eyes open (the model's are painted open:
## they're shut now, drawn lids, Figure3D.eyes_shut, from the moment he's
## laid in the bed), his hand went slowly to his neck, and he got up as anyone
## gets up. Now he wakes with a start. The picture has drawn back from the
## mark to the whole of him asleep (_wake_on_the_mark); a breath on him lying
## still (JOLT_LIE); then the mark burns on his neck (a flare of its white
## fire and a hiss: SealMark.blaze, status_burn, mark_wake low), and in the
## same instant his eyes snap open (JOLT_EYES), his right hand flings the
## blanket off (throw_blanket, quick: JOLT_THROW), he comes bolt upright (the
## get_out_of_bed clip's sitting up at JOLT_PACE: a quarter of a second, begun
## where it starts up, JOLT_FROM) and his left hand claps to the burning
## place on his neck (JOLT_HAND_UP), the picture pushed in on him with the
## start of it. He sits there, legs still out along the bed, his hand on his
## neck, as its fire dies under his palm and Bram's five notes come faintly
## (as they came under the slow hand: NECK_MOTIF), JOLT_HOLD; his hand comes
## down, the picture eases round to the bed's own shot, and he swings his legs
## out, sits a breath on the edge and stands, as before. `jolt_wake` false:
## eyes open, the slow hand and the slow rise, as they were (the tests'
## before). `jolted` (how many times), `jolt_sat` (held sat upright): the
## tests'.
## (false: his eyes left open in bed, as before: the tests' before)
static var eyes_shut_asleep := true
const JOLT_LIE := 0.7
const JOLT_EYES := 0.09
const JOLT_THROW := 0.32
const JOLT_GRAB := 0.06
## (how far of the way to the heap by the wall his hand flings it before it
## lets go: the cloth goes the rest of the way by itself)
const JOLT_SWEEP := 1.0
const JOLT_TORSO_AT := 0.28
## (the clip's lying still is left out: its head lies 16 cm lower than the
## pillow holds his, and for a tenth of a second it sank into it. By here it's
## come up as high as it lay. 28 December)
const JOLT_FROM := 0.69
const JOLT_GASP := "hero_gasp"
const JOLT_GASP_AT := 0.12
const JOLT_GASP_DB := -3.0
static var gasped := 0
const JOLT_KNEES := 0.04
## His breathing as he sits there (Figure3D.pant): hard at first, JOLT_PANT_RATE
## breaths a second, slowing to JOLT_PANT_SLOW and easing to JOLT_PANT_END of
## hard over the hold, gone over JOLT_PANT_OUT as he gets up.
const JOLT_PANT_RATE := 1.25
const JOLT_PANT_SLOW := 0.6
const JOLT_PANT_END := 0.4
const JOLT_PANT_OUT := 1.6
const JOLT_SAT := 1.42
const JOLT_PACE := 3.6
const JOLT_BLEND := 0.0
const JOLT_HAND_AT := 0.16
const JOLT_HAND_UP := 0.2
const JOLT_HOLD := 1.6
const JOLT_HAND_DOWN := 0.5
const JOLT_BURN := 0.8
static var jolt_wake := true
## Sweat on his face and neck (3 December, night, Gary's "3", Figure3D.sweat):
## SWEAT_ASLEEP as he lies there, SWEAT_WOKE over SWEAT_UP s as he starts up,
## drying to SWEAT_LEFT over SWEAT_DRY s from when he gets up (over the window
## and the rub), and gone over SWEAT_GONE s once he's walking. (false: dry,
## as before; the tests' before)
static var sweats := true
const SWEAT_ASLEEP := 0.5
const SWEAT_WOKE := 0.9
const SWEAT_UP := 0.4
const SWEAT_LEFT := 0.3
const SWEAT_DRY := 9.0
const SWEAT_GONE := 20.0
## A drop of sweat down the side of his face as he sits holding his neck (3
## December, night, Gary's "2 yes", Figure3D.drip): over DRIP_SECS, the
## camera coming in to DRIP_CLOSE m off his head to see it. (false: none, the
## picture held wide; the tests' before)
static var drips := true
const DRIP_SECS := 2.4
const DRIP_CLOSE := 0.95
static var dripped := 0
static var jolted := 0
static var jolt_sat := false

static func _jolt_awake(w: World, fig: Figure3D, a: Dictionary, root: Node3D) -> void:
	jolted += 1
	jolt_sat = false
	await Cine.wait(w, JOLT_LIE)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	var mi := SealMark.on_hero(w)
	# the mark burns: its white fire, a hiss, a low ring
	# (drawn as it is, not through his collar: from the room's side, seen
	# through things it slid onto his jaw, as it did on 2 December, evening)
	if mi != null:
		SealMark.blaze(w, JOLT_BURN, 0.06)
	Sfx.shared().play("status_burn", 0.85, -2.0)
	Sfx.shared().play("mark_wake", 0.8, -6.0)
	# (2 December, night, Gary's "2 yes": a sharp breath as he starts up, his
	# own from ElevenLabs, `hero_gasp`; nothing until it's saved: JOLT_GASP_AT
	# after the burn, as he comes up)
	w.get_tree().create_timer(JOLT_GASP_AT, false).timeout.connect(func() -> void:
		if is_instance_valid(w) and Sfx.has_file(JOLT_GASP):
			Sfx.shared().play(JOLT_GASP, 1.0, JOLT_GASP_DB)
			gasped += 1)
	Haptics.kind(Haptics.TAP)
	# and he's awake: eyes open, the blanket flung off, up with a start
	fig.eyes_shut(0.0, JOLT_EYES)
	if sweats:
		fig.sweat(SWEAT_WOKE, SWEAT_UP)
	var bhand := Node3D.new()
	bhand.name = "BedHand"
	w.add_child(bhand)
	var thrown := [false]
	var throw := func() -> void:
		await throw_blanket(w, fig, a, bhand, JOLT_THROW, JOLT_GRAB, JOLT_GRAB * 0.5, JOLT_SWEEP)
		# (and the hand let go of it at once: held out towards the wall as he
		# sat there, his shoulder was turned right round)
		fig._reach("right", null, 0.25)
		thrown[0] = true
	throw.call()
	await Cine.wait(w, JOLT_TORSO_AT)
	var hold := [true]
	var rose := [false]
	var rise := func() -> void:
		await _rise_from_bed(w, fig, a, true, hold)
		rose[0] = true
	rise.call()
	# the picture pushed in on him with the start of it
	if not whole_shot.is_empty():
		var cam_at: Vector3 = whole_shot[0]
		var mid: Vector3 = whole_shot[1]
		var head_up := mid + Vector3(0, 0.45, 0)
		Cine.move(w, cam_at.lerp(head_up, 0.16), mid.lerp(head_up, 0.6), 0.5, float(whole_shot[2]) - 3.0)
	# his left hand to the burning place
	await Cine.wait(w, JOLT_HAND_AT)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	var t := Node3D.new()
	t.name = "NeckHand"
	if mi != null and is_instance_valid(mi):
		# (on the mark's own bone, so the hand goes where his neck is going,
		# not where it was as he came up)
		var n := mi.global_transform.basis.z.normalized()
		var up_skin := Vector3.UP - n * Vector3.UP.dot(n)
		var at := mi.global_position + n * NECK_HAND_OUT + up_skin * NECK_HAND_UP_BY
		mi.get_parent().add_child(t)
		t.global_position = at
	else:
		w.add_child(t)
	var elbow_now := func() -> void:
		# (the elbow down in front of his chest, as he sits: off his left
		# shoulder, down and forward, the way he faces as he sits up)
		var fwd := fig.facing()
		fwd.y = 0.0
		fwd = fwd.normalized() if fwd.length() > 0.01 else Vector3.FORWARD
		fig.elbow_to("left", fig.bone_pos("LeftArm") + Vector3.DOWN * 0.2 + fwd * 0.16)
	if mi != null and is_instance_valid(mi):
		elbow_now.call()
		fig._reach("left", t, JOLT_HAND_UP)
		hand_to_neck += 1
		w.get_tree().create_timer(JOLT_HAND_UP * NECK_MOTIF_AT, false).timeout.connect(func() -> void:
			if is_instance_valid(w) and w.is_inside_tree() and Music.faint(WhiteSky.MOTIF):
				neck_motif += 1)
		# its fire dies under his hand
		w.get_tree().create_timer(JOLT_HAND_UP + 0.25, false).timeout.connect(func() -> void:
			if is_instance_valid(w) and w.is_inside_tree():
				SealMark.go_out(w, 1.1))
	# sat there, his hand on his neck, a while (the elbow put again once he's
	# sat up: it was put as he came up)
	var sat_wait := 0.0
	while not jolt_sat and sat_wait < 0.6 and is_instance_valid(w) and w.is_inside_tree():
		await w.get_tree().process_frame
		sat_wait += w.get_process_delta_time()
	if mi != null and is_instance_valid(mi):
		elbow_now.call()
	# (2 December, night, Gary's "1 yes") breathing hard as he sits there, his
	# chest heaving, the breaths slowing and easing as he comes to himself
	fig.pant(1.0, JOLT_PANT_RATE, 0.15)
	w.get_tree().create_timer(0.3, false).timeout.connect(func() -> void:
		if is_instance_valid(fig):
			fig.pant(JOLT_PANT_END, JOLT_PANT_SLOW, JOLT_HOLD))
	# (3 December, night, Gary's "2 yes": a drop of sweat running down the side
	# of his face as he sits there; the picture coming in slowly on his face
	# from where it is, DRIP_CLOSE m off it, to see it, the drop on the side
	# it sees: Figure3D.drip)
	if sweats and drips:
		var cam := w.get_viewport().get_camera_3d()
		if cam != null:
			var head := fig.bone_pos("Head")
			var close := head + (cam.global_position - head).normalized() * DRIP_CLOSE
			Cine.move(w, close, head + Vector3(0, -0.05, 0), maxf(0.6, JOLT_HAND_UP + JOLT_HOLD - sat_wait), cam.fov)
			fig.drip(fig.face_side_to(close), DRIP_SECS)
			dripped += 1
	await Cine.wait(w, maxf(0.0, JOLT_HAND_UP + JOLT_HOLD - sat_wait))
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	# (the throw long since done, its hand let go)
	while not thrown[0] and is_instance_valid(w) and w.is_inside_tree():
		await w.get_tree().process_frame
	if is_instance_valid(bhand):
		bhand.queue_free()
	# his hand comes down, and he gets up: the picture round to the bed's own shot
	fig._reach("left", null, JOLT_HAND_DOWN)
	Cine.move(w, root.to_global(Vector3(2.15, 1.5, 1.1)), a.bed + Vector3(0.3, 0.35, 0.2), 1.6, 46.0)
	await Cine.wait(w, JOLT_HAND_DOWN * 0.6)
	fig.elbow("left", Vector3.INF, 0.3)
	if is_instance_valid(t):
		t.queue_free()
	hold[0] = false
	# (his breath settling as he gets up, and the sweat drying on him)
	fig.pant(0.0, 0.5, JOLT_PANT_OUT)
	if sweats:
		fig.sweat(SWEAT_LEFT, SWEAT_DRY)
	while not rose[0] and is_instance_valid(w) and w.is_inside_tree():
		await w.get_tree().process_frame
	whole_shot = []


## Up out of bed, over to the window (2 December, night, Gary's "3 yes" to
## "when he gets up from the bed, the camera could follow him to the window in
## one smooth move instead of holding on the bed shot"). He took a step from
## the bed and turned to the window where he stood, the picture held on the
## bed. Now he walks the two metres to the window, where he stands beside
## Bram at midnight (WIN_SPOT, the room's own), and the camera goes with him
## in one unbroken move from the bed's shot, eased out and in, its eyes on
## him all the way and settling over his right shoulder on the window and
## the morning through it (WIN_CAM, WIN_LOOK, WIN_LENS); there he rubs his
## neck (_rub_neck) and the walk to the washbasin is handed over from there.
## `to_window` false: the step by the bed, as it was (the tests' before).
## `at_window`: that he got there (the tests').
const WIN_SPOT := Vector3(-2.15, 0.0, 0.3)
const WIN_CAM := Vector3(-1.2, 1.64, -0.32)
const WIN_LOOK := Vector3(-2.75, 1.42, 0.12)
const WIN_LENS := 44.0
const WIN_PACE := 1.05
static var to_window := true
static var at_window := 0
static func _to_the_window(w: World, a: Dictionary, root: Node3D) -> void:
	var spot := root.to_global(WIN_SPOT)
	spot.y = (a.bed_side as Vector3).y
	var from: Vector3 = w.player.global_position
	var dist := Vector2(spot.x - from.x, spot.z - from.z).length()
	var secs := dist / WIN_PACE + 0.5
	var token := Cine.take_camera(w)
	var c0 := w.cam.global_position
	var l0 := c0 + (-w.cam.global_transform.basis.z) * 2.0
	var f0 := w.cam.fov
	var c1 := root.to_global(WIN_CAM)
	var l1 := root.to_global(WIN_LOOK)
	# (a little out over the room on the way, so it never passes close by him)
	var mid := (c0 + c1) * 0.5 + root.global_basis * Vector3(0.0, 0.05, 0.35)
	w.create_tween().tween_method(func(u: float) -> void:
		if not Cine.has_camera(w, token) or not is_instance_valid(w.player):
			return
		var v := 1.0 - u
		var pos := c0 * v * v + mid * 2.0 * v * u + c1 * u * u
		# its eyes on his head as he goes, coming round to the window as he gets there
		var head := Cine.head(w, "player") + Vector3(0, -0.1, 0)
		var look := l0.lerp(head, smoothstep(0.0, 0.25, u)).lerp(l1, smoothstep(0.55, 1.0, u))
		var fwd := (look - pos).normalized()
		w.cam.global_transform = Transform3D(Basis.looking_at(fwd, Vector3.UP), pos)
		w.cam.fov = lerpf(f0, WIN_LENS, u)
		Cine.light_shot(w, look), 0.0, 1.0, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await Cine.path(w, "player", [spot], WIN_PACE)
	Cine.look(w, "player", a.window)
	at_window += 1
	await Cine.wait(w, maxf(0.0, secs - dist / WIN_PACE))


## Stood by the bed after waking with a start (2 December, night, Gary's "1
## yes" to "drop the lazy stretch: he rubs his neck and looks to the window
## instead"): his right hand up to the right side of his neck where the mark
## burned (RUB_UP), rubbing it, a small round and round with his fingers on
## the skin (RUB_TURNS in RUB_SECS, RUB_R across), his eyes on the window's
## light; and down again (RUB_DOWN). The hand is put on the mark's own bone,
## so it stays on his neck however his head turns; his elbow out and a little
## forward, as anyone's is with a hand at their neck. `rubbed` (how many
## times): the tests'.
const RUB_UP := 0.35
const RUB_SECS := 1.15
const RUB_TURNS := 2.0
const RUB_R := 0.012
## (how far below the mark the palm sits: on it, his fingers went up to his ear)
const RUB_DOWN_BY := 0.018
const RUB_DOWN := 0.4
static var rubbed := 0

## His right hand on the side of his neck, over the mark (27 December, the bot's
## new watch on hands: the reach had put his palm at the mark and left the rest
## of the hand to his clip, so his fingers went 4 cm into his neck, on waking
## and at the glass). Looked for, his own build, by the skin and by what an arm
## does easily (tests/arm_limits.gd): his elbow in front of him, his palm in to
## his neck, his fingers lying up over the side of it towards the nape, and the
## tips of them on the mark. In the mark's own frame: out from the skin, up it,
## and across it.
const NECK_HAND := Vector3(0.051, -0.069, 0.0214)
const NECK_PALM := Vector2(-0.311, -0.118)      # (up the skin, across it)
const NECK_FINGERS := Vector2(0.831, 0.821)     # (radians: up, and in from straight back)
const NECK_CURL := 0.5
const NECK_WAY_OUT := 0.36      # on its way up and down: by this far in front of his shoulder,
const NECK_WAY_LOW := 0.04      # and this far under it (m)
const NECK_FLAT := 0.38
const NECK_ELBOW := Vector3(0.0475, -0.2, 0.197)   # from the shoulder: right, up, forward
## false: the reach alone, as it was (the tests' before)
static var neck_posed := true


## The mark's frame and where his hand goes over it: {n, up, across, fwd, right, at}.
static func _neck_at(fig: Figure3D, mi: Node3D) -> Dictionary:
	var n := mi.global_transform.basis.z.normalized()
	var up_skin := (Vector3.UP - n * Vector3.UP.dot(n)).normalized()
	var across := up_skin.cross(n).normalized()
	var fwd := fig.facing()
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length() > 0.01 else Vector3.FORWARD
	var right := fwd.cross(Vector3.UP).normalized()
	var at := mi.global_position + n * NECK_HAND_OUT - up_skin * RUB_DOWN_BY
	if neck_posed:
		at = mi.global_position + n * NECK_HAND.x + up_skin * NECK_HAND.y + across * NECK_HAND.z
	return {"n": n, "up": up_skin, "across": across, "fwd": fwd, "right": right, "at": at}


## His hand turned to lie on his neck over `secs` as it comes up to it, and
## (`on` false) let go of again as it goes down.
static func _neck_hand(fig: Figure3D, k: Dictionary, secs: float, on := true) -> void:
	if not neck_posed:
		if on:
			fig.elbow_to("right", fig.bone_pos("RightArm") + Vector3.DOWN * 0.24 + k.right * 0.14 + k.fwd * 0.06)
		return
	if not on:
		fig.palm("right", Vector3.ZERO, secs)
		fig.curl("right", 0.0, secs)
		return
	fig.elbow_to("right", fig.bone_pos("RightArm") + k.right * NECK_ELBOW.x + Vector3.UP * NECK_ELBOW.y + k.fwd * NECK_ELBOW.z)
	var pd: Vector3 = (-k.n + k.up * NECK_PALM.x + k.across * NECK_PALM.y).normalized()
	var fd: Vector3 = ((-k.fwd * cos(NECK_FINGERS.y) - k.right * sin(NECK_FINGERS.y)) * cos(NECK_FINGERS.x) + Vector3.UP * sin(NECK_FINGERS.x)).normalized()
	fig.palm("right", pd, secs, NECK_FLAT, false, fd)
	fig.curl("right", NECK_CURL, secs)


static func _rub_neck(w: World, fig: Figure3D, window: Vector3) -> void:
	var mi := SealMark.on_hero(w)
	fig.eyes_on(window + Vector3(0, 0.2, 0))
	if mi == null or not is_instance_valid(mi):
		await Cine.wait(w, RUB_UP + RUB_SECS + RUB_DOWN)
		fig.eyes_on(null)
		return
	rubbed += 1
	var k := _neck_at(fig, mi)
	var t := Node3D.new()
	t.name = "RubHand"
	mi.get_parent().add_child(t)
	var pb := (mi.get_parent() as Node3D).global_transform.affine_inverse()
	t.global_position = k.at
	var base_local := t.position
	var across_local: Vector3 = pb.basis * (k.across as Vector3)
	var up_local: Vector3 = pb.basis * (k.up as Vector3)
	var fwd: Vector3 = k.fwd
	var right: Vector3 = k.right
	_neck_hand(fig, k, RUB_UP)
	# the hand taken up by the way a hand goes, up his right side from where
	# it hangs and in to his neck (the reach's own blend turns the arm's bones
	# half way, and half way the hand went across in front of his mouth)
	var from_local := pb * (fig.bone_pos("RightHand") + Vector3.UP * 0.04)
	var by_local := pb * (fig.bone_pos("RightArm") + right * 0.1 + fwd * NECK_WAY_OUT + Vector3.DOWN * NECK_WAY_LOW)
	t.position = from_local
	fig._reach("right", t, 0.08)
	var up_tw := w.create_tween()
	up_tw.tween_method(func(u: float) -> void:
		if is_instance_valid(t):
			var q := 1.0 - u
			t.position = from_local * q * q + by_local * 2.0 * q * u + base_local * u * u, 0.0, 1.0, RUB_UP).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await up_tw.finished
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	var tw := w.create_tween()
	tw.tween_method(func(u: float) -> void:
		if not is_instance_valid(t):
			return
		var a := u * TAU * RUB_TURNS
		t.position = base_local + (across_local * cos(a) + up_local * sin(a) * 0.7) * RUB_R * sin(u * PI), 0.0, 1.0, RUB_SECS)
	await tw.finished
	# and down the way it came, let go of as it nears his side
	var down_tw := w.create_tween()
	down_tw.tween_method(func(u: float) -> void:
		if is_instance_valid(t):
			var q := 1.0 - u
			t.position = base_local * q * q + by_local * 2.0 * q * u + from_local * u * u, 0.0, 1.0, RUB_DOWN).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	w.get_tree().create_timer(RUB_DOWN * 0.6, false).timeout.connect(func() -> void:
		if is_instance_valid(fig):
			fig._reach("right", null, RUB_DOWN * 0.5)
			_neck_hand(fig, k, RUB_DOWN * 0.5, false))
	await Cine.wait(w, RUB_DOWN)
	fig.elbow("right", Vector3.INF, 0.3)
	fig.eyes_on(null)
	if is_instance_valid(t):
		t.queue_free()


## At the glass, before his first thought about it (22 December, Gary: "When
## player says cold as ever he should be touching his neck or feel the mark
## first"). The picture in the glass showed the mark on his neck, held, and
## the words came up over a man stood with his arms at his sides: he said it
## was cold without having touched it. Now his right hand comes up his side
## and in to it (FEEL_UP, the way _rub_neck takes it: the same place on his
## neck, the same elbow), his fingers go over it once, slowly, feeling for
## the heat that woke him (FEEL_SECS, FEEL_R across), and rest there, and
## the thought comes with his hand still on it; it comes down again
## (FEEL_DOWN) before the second, so the mark is seen bare for "All my life,
## and it's never done that." `feel_mark` false: as it was (the tests'
## before); `felt_mark`: how many times he has (the tests').
const FEEL_UP := 0.6
const FEEL_SECS := 1.0
const FEEL_R := 0.009
const FEEL_REST := 0.25
const FEEL_DOWN := 0.5
static var feel_mark := true
static var felt_mark := 0
## (the tests) the furthest his palm was from the mark while it rested there (m)
static var felt_gap := -1.0


## His hand up to the mark and over it, left resting on it. Hands back what
## _hand_off_mark needs to take it down again ({} if he has no mark to feel).
static func _hand_on_mark(w: World, fig: Figure3D) -> Dictionary:
	var mi := SealMark.on_hero(w)
	if not feel_mark or mi == null or not is_instance_valid(mi):
		return {}
	felt_mark += 1
	var k := _neck_at(fig, mi)
	var t := Node3D.new()
	t.name = "FeelHand"
	mi.get_parent().add_child(t)
	var pb := (mi.get_parent() as Node3D).global_transform.affine_inverse()
	t.global_position = k.at
	var base_local := t.position
	var across_local: Vector3 = pb.basis * (k.across as Vector3)
	var up_local: Vector3 = pb.basis * (k.up as Vector3)
	var fwd: Vector3 = k.fwd
	var right: Vector3 = k.right
	_neck_hand(fig, k, FEEL_UP)
	var from_local := pb * (fig.bone_pos("RightHand") + Vector3.UP * 0.04)
	var by_local := pb * (fig.bone_pos("RightArm") + right * 0.1 + fwd * NECK_WAY_OUT + Vector3.DOWN * NECK_WAY_LOW)
	t.position = from_local
	fig._reach("right", t, 0.08)
	var up_tw := w.create_tween()
	up_tw.tween_method(func(u: float) -> void:
		if is_instance_valid(t):
			var q := 1.0 - u
			t.position = from_local * q * q + by_local * 2.0 * q * u + base_local * u * u, 0.0, 1.0, FEEL_UP).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await up_tw.finished
	if not is_instance_valid(w) or not w.is_inside_tree() or not is_instance_valid(t):
		return {}
	# over it once, slowly: down the skin and back up it, a little across
	var tw := w.create_tween()
	tw.tween_method(func(u: float) -> void:
		if not is_instance_valid(t):
			return
		var a := u * TAU
		t.position = base_local + (across_local * sin(a) * 0.5 - up_local * (1.0 - cos(a)) * 0.5) * FEEL_R * 2.0, 0.0, 1.0, FEEL_SECS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	if is_instance_valid(t):
		t.position = base_local
	await Cine.wait(w, FEEL_REST)
	if is_instance_valid(fig) and is_instance_valid(mi):
		felt_gap = fig.palm_frame("right").origin.distance_to(mi.global_position)
	return {"k": k, "t": t, "base": base_local, "by": by_local, "from": from_local}


## And down again the way it came, let go of as it nears his side.
static func _hand_off_mark(w: World, fig: Figure3D, st: Dictionary, wait := true) -> void:
	if st.is_empty() or not is_instance_valid(fig):
		return
	var t: Node3D = st.t
	var base_local: Vector3 = st.base
	var by_local: Vector3 = st.by
	var from_local: Vector3 = st.from
	var down_tw := w.create_tween()
	down_tw.tween_method(func(u: float) -> void:
		if is_instance_valid(t):
			var q := 1.0 - u
			t.position = base_local * q * q + by_local * 2.0 * q * u + from_local * u * u, 0.0, 1.0, FEEL_DOWN).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	w.get_tree().create_timer(FEEL_DOWN * 0.6, false).timeout.connect(func() -> void:
		if is_instance_valid(fig):
			fig._reach("right", null, FEEL_DOWN * 0.5)
			_neck_hand(fig, st.k, FEEL_DOWN * 0.5, false))
	w.get_tree().create_timer(FEEL_DOWN + 0.05, false).timeout.connect(func() -> void:
		if is_instance_valid(fig):
			fig.elbow("right", Vector3.INF, 0.3)
		if is_instance_valid(t):
			t.queue_free())
	if wait:
		await Cine.wait(w, FEEL_DOWN)


## Doing his collar up (26 December, Gary: "When player is looking in mirror
## and talking about collar he should actually do up his collar"). The choice
## at the glass has been a thing he does since 16 December ("Do up my collar
## over the mark."), and all that happened was the two thoughts over his face,
## his arms at his sides and his shirt as open as before: "Every morning
## since I could manage the buttons, Bram's had me do this", said by a man
## doing nothing, the mark bare beside his jaw to the end of the scene.
##
## Now he does it. Both hands come up to his shirt's front (COLLAR_UP s), take
## its two edges at the lowest of the three buttons and go up it a button at
## a time (COLLAR_MOVE s to each, COLLAR_BUTTON s working it through, his
## hands coming together on it), the cloth drawn across behind them
## (CollarUp: the shirt closed from his chest to his throat, the collar stood
## round his neck to the jaw); the mark is under it before the last button
## (SealMark goes away as the cloth covers it). Then, at the glass, his left
## hand comes away and his right goes to the collar over the mark and
## smooths it down (COLLAR_PRESS s), and the first thought comes with his
## fingers still on it; it comes down before the second (collar_settle), as
## his hand on the mark does for "Cold as ever." The picture in the glass
## tips down a little to his hands while he does it (COLLAR_TIP m) and back.
## At the bar (`press` false: Bram's "Do your collar up.") both hands come
## down when the last button's through.
##
## From then the collar is worn (CollarUp.FLAG in the save) until the mark
## next shows itself. A look with no cloth cut for it (CollarUp.has_cloth)
## does nothing, as before. `collar` false: as it was (the tests' before);
## `collar_did`: how many times he has; `collar_covers`: how far across the
## cloth was when the mark went under it (the tests').
const COLLAR_UP := 0.55
const COLLAR_MOVE := 0.22
const COLLAR_BUTTON := 0.26
const COLLAR_PRESS := 0.75
const COLLAR_TIP := 0.075
## (how long it is from his hands starting up to the last button through)
const COLLAR_SECS := COLLAR_UP + 3.0 * (COLLAR_MOVE + COLLAR_BUTTON)
## Where a wrist is from the point of the placket its fingertips are on
## (his model's own space, m: his right hand's; his left's is the other way
## in x): out to its own side, below, and off his chest. And how far to
## their own sides of the line the two hands' fingertips are, and off the
## cloth; and how far each comes in to the button as it works it.
const COLLAR_WRIST := Vector3(-0.056, -0.066, 0.066)
const COLLAR_TIP_ASIDE := 0.017
const COLLAR_TIP_OUT := 0.012
const COLLAR_PINCH := 0.007
## His elbows while he does it (his own frame: x to his left, y up, z ahead; his right's).
const COLLAR_ELBOW := Vector3(-0.31, 1.06, 0.04)
## (how loud the cloth is, dB on the sound's own level)
const COLLAR_HEARD := 2.0
static var collar := true
static var collar_did := 0
static var collar_covers := -1.0


## His collar done up, his hands doing it. Hands back what collar_settle
## needs to take his right hand down again ({} if there's nothing to take
## down: the bar's, a look with no cloth, the tests' before).
static func collar_up(w: World, press := true) -> Dictionary:
	var pf = w.player_doll
	if not collar or not (pf is Figure3D) or not CollarUp.has_cloth(pf as Figure3D):
		return {}
	var fig := pf as Figure3D
	var sk := fig.model.find_child("Skeleton3D", true, false) as Skeleton3D
	var chest := sk.find_bone("Spine2") if sk != null else -1
	if chest < 0:
		return {}
	collar_did += 1
	collar_covers = -1.0
	Game.set_flag(CollarUp.FLAG)
	var st := fig.stature()
	# what his hands are sent to, carried on his chest (it rises and falls
	# as he breathes, and the cloth with it)
	var ba := BoneAttachment3D.new()
	ba.name = "CollarHands"
	ba.bone_name = "Spine2"
	sk.add_child(ba)
	var to_bone := sk.get_bone_global_rest(chest).affine_inverse()
	var targets := {}
	var from := {}
	for side: String in ["left", "right"]:
		var t := Node3D.new()
		t.name = "Collar" + side.capitalize()
		ba.add_child(t)
		t.global_position = fig.bone_pos(("Left" if side == "left" else "Right") + "Hand")
		targets[side] = t
		from[side] = t.position
	# a wrist's place (the chest bone's frame) for fingertips at `y` up the
	# placket, `inward` of the way in to the button
	var wrist := func(side: String, y: float, inward: float) -> Vector3:
		var sx := 1.0 if side == "left" else -1.0
		var tip := CollarUp.front_at(fig, y, sx * (COLLAR_TIP_ASIDE - COLLAR_PINCH * inward), COLLAR_TIP_OUT)
		return to_bone * (tip + Vector3(-sx * COLLAR_WRIST.x, COLLAR_WRIST.y, COLLAR_WRIST.z))
	var btns := CollarUp.buttons(fig)     # [height, amount], the collar's first
	var low: float = btns[btns.size() - 1][0]
	# up his front to the lowest button: out round his sides and in, his
	# palms turning in to his chest, his fingers closing to take the cloth
	for side: String in ["left", "right"]:
		var sx := 1.0 if side == "left" else -1.0
		fig.elbow(side, Vector3(-sx * COLLAR_ELBOW.x, COLLAR_ELBOW.y, COLLAR_ELBOW.z) * st, COLLAR_UP)
		fig.palm(side, Vector3(-sx * 0.2, -0.15, -1.0), COLLAR_UP * 0.8, 0.0, true, Vector3(-sx * 0.82, 0.5, -0.28))
		# (his fingers by their joints alone: close_hand's closing is done by
		# the skin's shader on whatever of his body is within the hand's
		# reach, and at his chest that's his shirt, drawn out in strings
		# to his fingers)
		fig.curl(side, 1.15, COLLAR_UP)
		fig._reach(side, targets[side], 0.1)
		var t: Node3D = targets[side]
		var a0: Vector3 = from[side]
		var a2: Vector3 = wrist.call(side, low, 0.0)
		# (by a point out in front of his ribs on its own side, so the hand
		# comes up round his front and not through his waistcoat)
		var a1 := to_bone * (CollarUp.front_at(fig, low - 0.16, sx * 0.2, 0.2))
		w.create_tween().tween_method(func(u: float) -> void:
			if is_instance_valid(t):
				var q := 1.0 - u
				t.position = a0 * q * q + a1 * 2.0 * q * u + a2 * u * u, 0.0, 1.0, COLLAR_UP).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# the glass's picture tips down to his hands (not at the bar)
	var tipped := []
	if press and w.has_meta("mirror_mask"):
		tipped = _glass_tip(w, COLLAR_TIP, COLLAR_UP + 0.2)
	# the mark goes under it: SealMark away as the cloth covers it
	var mark_at := CollarUp.mark_under(fig)
	var watch := w.create_tween()
	watch.tween_method(func(_u: float) -> void:
		if collar_covers < 0.0 and is_instance_valid(fig) and CollarUp.amount(fig) >= mark_at:
			collar_covers = CollarUp.amount(fig)
			SealMark.show_on(w, false), 0.0, 1.0, COLLAR_SECS + 1.0)
	await Cine.wait(w, COLLAR_UP)
	if not is_instance_valid(w) or not w.is_inside_tree() or not is_instance_valid(fig):
		return {}
	# (27 December, Gary's yes: the cloth heard as he does it: the edges
	# drawn together, each button through its hole, his hand smoothing it.
	# tools/make_cloth.py)
	Sfx.prop("cloth_pull", COLLAR_HEARD)
	# a button at a time, from the lowest up: to it, and it worked through
	# (his hands in together on it and a little down, and back), the cloth
	# drawn across to it as they come
	var y_now := low
	for i in range(btns.size() - 1, -1, -1):
		var y: float = btns[i][0]
		var across: float = btns[i][1]
		CollarUp.do_up(fig, COLLAR_MOVE + COLLAR_BUTTON * 0.5, across)
		for side: String in ["left", "right"]:
			var t: Node3D = targets[side]
			var y0 := y_now
			var tw := w.create_tween()
			tw.tween_method(func(u: float) -> void:
				if is_instance_valid(t):
					t.position = wrist.call(side, lerpf(y0, y, u), 0.0), 0.0, 1.0, COLLAR_MOVE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			tw.tween_method(func(u: float) -> void:
				if is_instance_valid(t):
					var k := sin(u * PI)
					t.position = wrist.call(side, y - 0.004 * k, k), 0.0, 1.0, COLLAR_BUTTON).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		w.get_tree().create_timer(COLLAR_MOVE + COLLAR_BUTTON * 0.2, false).timeout.connect(func() -> void:
			Sfx.prop("cloth_button", COLLAR_HEARD))
		y_now = y
		await Cine.wait(w, COLLAR_MOVE + COLLAR_BUTTON)
		if not is_instance_valid(w) or not w.is_inside_tree() or not is_instance_valid(fig):
			return {}
	# all of it across: the collar's own edge round to his jaw
	CollarUp.do_up(fig, 0.3, 1.0)
	var done := func(side: String, secs: float) -> void:
		fig._reach(side, null, secs)
		fig.palm(side, Vector3.ZERO, secs)
		fig.curl(side, 0.0, secs)
		fig.elbow(side, Vector3.INF, secs)
	var clear := func() -> void:
		if is_instance_valid(ba):
			ba.queue_free()
	if not press:
		done.call("left", 0.45)
		done.call("right", 0.45)
		w.get_tree().create_timer(0.6, false).timeout.connect(clear)
		await Cine.wait(w, 0.45)
		return {}
	# at the glass: his left hand away, his right to the collar over the
	# mark, smoothing it down on his neck (the hand's own turn given back as
	# it goes: on his neck it lies as his hand on the mark lay)
	done.call("left", 0.5)
	if not neck_posed:
		fig.palm("right", Vector3.ZERO, 0.3)
		fig.curl("right", 0.0, 0.3)
	var held := await _hand_on_collar(w, fig, targets["right"])
	w.get_tree().create_timer(0.1, false).timeout.connect(clear)
	if not tipped.is_empty():
		held["tipped"] = tipped
	return held


## His right hand from his shirt's front to the collar over the mark, and
## down it once, smoothing it; left resting there. What collar_settle needs.
static func _hand_on_collar(w: World, fig: Figure3D, was: Node3D) -> Dictionary:
	var mi := SealMark.on_hero(w)
	if mi == null or not is_instance_valid(mi):
		fig._reach("right", null, 0.4)
		fig.elbow("right", Vector3.INF, 0.4)
		return {}
	var k := _neck_at(fig, mi)
	var t := Node3D.new()
	t.name = "CollarPress"
	mi.get_parent().add_child(t)
	var pb := (mi.get_parent() as Node3D).global_transform.affine_inverse()
	# (the cloth's thickness further off his neck than his hand on the mark
	# was, and lower: his fingers on the collar, not behind his jaw)
	t.global_position = k.at + k.n * 0.009 - k.up * 0.024
	var base_local := t.position
	var up_local: Vector3 = pb.basis * (k.up as Vector3)
	var fwd: Vector3 = k.fwd
	var right: Vector3 = k.right
	_neck_hand(fig, k, COLLAR_PRESS * 0.55)
	var from_local := pb * (was.global_position if is_instance_valid(was) else fig.bone_pos("RightHand"))
	# (out round the front of his shoulder, not across his chin)
	var by_local := pb * (fig.bone_pos("RightArm") + right * 0.06 + fwd * (0.17 if not neck_posed else 0.3) + Vector3.UP * 0.03)
	t.position = from_local
	fig._reach("right", t, 0.05)
	var go := w.create_tween()
	go.tween_method(func(u: float) -> void:
		if is_instance_valid(t):
			var q := 1.0 - u
			t.position = from_local * q * q + by_local * 2.0 * q * u + (base_local + up_local * 0.012) * u * u, 0.0, 1.0, COLLAR_PRESS * 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# and down the collar, a finger's width: smoothing it over the mark
	go.tween_callback(func() -> void: Sfx.prop("cloth_smooth", COLLAR_HEARD))
	go.tween_method(func(u: float) -> void:
		if is_instance_valid(t):
			t.position = base_local + up_local * 0.012 * (1.0 - u), 0.0, 1.0, COLLAR_PRESS * 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await go.finished
	if not is_instance_valid(w) or not w.is_inside_tree() or not is_instance_valid(t):
		return {}
	# (down again the way his hand on the mark comes down: out by his side)
	var side_by := pb * (fig.bone_pos("RightArm") + right * 0.1 + fwd * NECK_WAY_OUT + Vector3.DOWN * NECK_WAY_LOW)
	var side_from := pb * (fig.to_world(Vector3(-0.27, 0.93, 0.03) * fig.stature()))
	return {"k": k, "t": t, "base": base_local, "by": side_by, "from": side_from}


## His right hand down from his collar (before his second thought), and the
## glass's picture back up to his face.
static func collar_settle(w: World, st: Dictionary) -> void:
	if st.is_empty():
		return
	var pf = w.player_doll
	if st.has("tipped"):
		_glass_tip_back(w, st.tipped, FEEL_DOWN + 0.2)
	if pf is Figure3D and st.has("t"):
		await _hand_off_mark(w, pf as Figure3D, st)
	await Cine.wait(w, 0.2)


## The glass's picture tipped down `by` m at his face over `secs` (the
## camera where it is, in the glass; what it looks at lower). Hands back
## what _glass_tip_back needs.
static func _glass_tip(w: World, by: float, secs: float) -> Array:
	var cam := w.cam
	var fwd := -cam.global_transform.basis.z
	var face := Cine.head(w, "player") - Vector3(0, 0.08, 0)
	var dist := maxf(0.3, (face - cam.global_position).dot(fwd))
	var look0 := cam.global_position + fwd * dist
	var token := Cine.take_camera(w)
	w.create_tween().tween_method(func(u: float) -> void:
		if Cine.has_camera(w, token):
			var at := look0 + Vector3(0, -by * u, 0)
			w.cam.look_at(at, Vector3.UP)
			Cine.light_shot(w, at), 0.0, 1.0, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return [look0, by, token]


static func _glass_tip_back(w: World, tipped: Array, secs: float) -> void:
	var look0: Vector3 = tipped[0]
	var by: float = tipped[1]
	var token: int = tipped[2]
	w.create_tween().tween_method(func(u: float) -> void:
		if Cine.has_camera(w, token):
			var at := look0 + Vector3(0, -by * (1.0 - u), 0)
			w.cam.look_at(at, Vector3.UP)
			Cine.light_shot(w, at), 0.0, 1.0, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)




## The shot of the whole of him asleep, head to foot: [camera, looking at,
## lens]. From the room's side of the bed (it stands against the north wall),
## square on to the line of him, high enough to look down over the blanket
## (WHOLE_TILT), back far enough for him to fill WHOLE_FILL of the picture's
## width; kept under the collar beams and inside the room.
static func _whole_shot(w: World, a: Dictionary, root: Node3D, aspect: float) -> Array:
	var pf = w.player_doll
	var head: Vector3 = a.bed_head
	var feet: Vector3 = (a.bed as Vector3) + ((a.bed as Vector3) - head)
	if pf is Figure3D:
		var fig := pf as Figure3D
		head = fig.bone_pos("Head")
		var lf := fig.bone_pos("LeftFoot")
		var rf := fig.bone_pos("RightFoot")
		if lf != Vector3.ZERO and rf != Vector3.ZERO:
			feet = (lf + rf) * 0.5
	var along := feet - head
	along.y = 0.0
	var length := along.length() + 0.45
	along = along.normalized() if along.length() > 0.01 else Vector3.RIGHT
	var mid := (head + feet) * 0.5 + Vector3(0, 0.08, 0)
	var side := along.cross(Vector3.UP).normalized()
	var room := root.global_position - mid
	room.y = 0.0
	if side.dot(room) < 0.0:
		side = -side
	var half_w := atan(tan(deg_to_rad(WHOLE_LENS) * 0.5) * aspect)
	var d := (length / WHOLE_FILL) * 0.5 / tan(half_w)
	var tilt := deg_to_rad(WHOLE_TILT)
	var pos := mid + side * d * cos(tilt) + Vector3.UP * d * sin(tilt)
	# (under the collar beams: their undersides stand at 1.93 m)
	var lp := root.to_local(pos)
	lp.y = minf(lp.y, 1.82)
	lp.z = clampf(lp.z, -1.2, 1.6)
	pos = root.to_global(lp)
	return [pos, mid, WHOLE_LENS]


## The Night of the White Sky made ahead for a New Game's Ashford, under the
## title screen (Main, after World.prepare): built, its duel built under it,
## all of it drawn once and put away, waiting for _attic to let it go
## (WhiteSky.prepare; 9 December, Gary: "it took ages to load the shard
## lands at the beginning").
static func prepare_memory(w: World) -> void:
	if not MEMORY or test_no_snow or not w.held or not _memory_wanted(w):
		return
	if String(Game.flag("p1_stage", "attic")) != "attic" or w.has_meta("white_sky"):
		return
	var m := WhiteSky.new()
	m.w = w
	w.add_child(m)
	w.set_meta("white_sky", m)
	await m.prepare()


static func _memory_wanted(w: World) -> bool:
	var sc := w.get_tree().current_scene
	if sc != null and String(sc.scene_file_path).begins_with("res://tests/"):
		return test_memory
	return true


static func _dream(w: World, ov: CineOverlay) -> void:
	ov.dream_begin()
	await Cine.wait(w, DREAM_LEAD)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	var line: Dictionary = ATTIC[0]
	# (1 January 2027, the critic's G5: in the bot's reading copy of the day
	# this looked like her line said twice. It's what plays when the snow
	# doesn't: in a test, that is)
	PlayRecord.note("stand-in", "", "The next line stands in for the Night of the White Sky, which this run doesn't play. In the game the snow is played here and the line is said over it, not over the attic.")
	var secs := VoiceLines.play(w, String(line.who), String(line.say), String(line.get("vo", "")))
	if secs > 0.0:
		Music.under_voice(secs)
		var start := maxf(secs - VoiceLines.TAIL - DREAM_WHITE, 0.5)
		w.get_tree().create_timer(start, false).timeout.connect(func() -> void:
			if is_instance_valid(ov):
				ov.dream_whiten(DREAM_WHITE, DREAM_HOLD))
	await ov.say(w._speaker(String(line.who)), w._fmt(String(line.say)), secs, secs > 0.0, true, -1, CineOverlay.read_secs(String(line.say)) if secs > 0.0 else 0.0)
	if secs > 0.0:
		VoiceLines.stop(w)
	await ov.dream_whiten(DREAM_WHITE if secs <= 0.0 else 1.4, DREAM_HOLD)


static func _rise_by_poses(w: World, fig: Figure3D, a: Dictionary, side: Vector3) -> void:
	fig.sit_long(a.lie_top, 0.8)
	await Cine.wait(w, 0.85)
	# sat up: a breath, then he slides to the edge and turns to face it,
	# his legs still out along the mattress (they swing down only once
	# they're over the edge: nothing goes through the bed), the hand
	# coming off the mattress as he does
	await Cine.wait(w, 0.15)
	await fig.shift_seat(a.edge_at, Vector3.BACK, 0.65, 0.05)
	fig.sit(a.edge_top, 0.5)
	fig.let_go(0.5)
	await Cine.wait(w, 0.4)
	# a moment on the edge, then up and away from it
	await Cine.wait(w, 0.1)
	fig.stand(0.6)
	var tw := w.create_tween()
	tw.tween_property(w.player, "global_position", Vector3(side.x, side.y, side.z), 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished


## Up out of the attic bed with the model's own get_out_of_bed (Hob's, the
## Tripo3D library's: lying on his back, he sits up, swings his legs over
## the side, sits a breath on the edge and stands up off it), mirrored so
## it's the open side of the bed, not the wall's (27 October, Gary: getting
## out of bed looked weird when it was built from poses). The clip was made
## on a lower bed with the sleeper nearer its edge, so he's lifted onto this
## mattress while he lies and sits up, slid to its edge as his legs come
## round, and set down on the floor as he stands.
static func _rise_from_bed(w: World, fig: Figure3D, a: Dictionary, jolt := false, hold: Array = []) -> void:
	var clip: Animation = fig.anim.get_animation("get_out_of_bed")
	var hips_track := -1
	for t in clip.get_track_count():
		if clip.track_get_type(t) == Animation.TYPE_POSITION_3D and String(clip.track_get_path(t).get_concatenated_subnames()) == "Hips":
			hips_track = t
	var pad := Figure3D.SEAT_PAD * fig.stature()
	var lie_off := 0.0
	var edge_off := 0.0
	if hips_track >= 0:
		lie_off = (float(a.lie_top) + pad) - clip.position_track_interpolate(hips_track, 0.0).y
		edge_off = (float(a.edge_top) + pad) - clip.position_track_interpolate(hips_track, 2.8).y
	if not jolt:
		fig.let_go(0.3)   # (the hand that threw the blanket back)
	var from: Vector3 = w.player.global_position
	var to_edge: Vector3 = (a.edge_at as Vector3) - from
	to_edge.y = 0.0
	# (2 November, Gary: he "goes through objects more": the feet swung round
	# over the side through the bed's rail and the straw, the clip's legs
	# being made for a lower bed; and the body jumped up a hand's breadth on
	# the first frame, the lift onto the mattress coming all at once) the
	# lift comes in over the clip's blend-in, and the seat rises a little
	# as the legs come round, so the feet clear the rail, and settles again
	# as they come down
	var blend := 0.35
	var extra := func(t: float) -> Vector3:
		var slide := smoothstep(1.3, 2.5, t)
		# (the lift over LIFT_IN seconds of the world's time: `t` is the
		# clip's own seconds, so it's scaled to the clip's pace there; a shade
		# under the blend-in, so the hips never dip as the lying pose gives
		# way to the clip's lower one)
		# (woken with a start, _jolt_awake: the lift over the clip's own
		# blend-in, which is over by JOLT_BLEND of its time whatever its pace;
		# all at once, the body leapt up a third of a metre for a frame as the
		# lying pose it came from, already on the mattress, was lifted too.
		# And his knees kept clear of the straw while he sits up and sits
		# there, JOLT_KNEES: the clip's legs lie lower than his hips, made on
		# a lower bed, and went 4 cm into the mattress, the body check found)
		var lift_k := (smoothstep(0.0, JOLT_BLEND, t) if JOLT_BLEND > 0.0 else 1.0) if jolt else smoothstep(0.0, LIFT_IN * RISE_SPEED * rise_pace(0.0), t)
		var y := lerpf(lie_off * lift_k, edge_off, slide)
		if jolt:
			y += JOLT_KNEES * smoothstep(0.45, 0.85, t) * (1.0 - smoothstep(1.5, 2.3, t))
		y += SWING_LIFT * sin(PI * clampf((t - 1.45) / 1.05, 0.0, 1.0))
		y = lerpf(y, 0.0, smoothstep(3.1, 4.0, t))
		return to_edge * slide + Vector3(0, y, 0)
	# (19 November, Gary: "With player getting out of bed can you find a video
	# online you can model it on so it looks more natural". One speed for the
	# whole clip, 1.6 times its own, had him up off the edge of the bed in
	# 0.8 s and sat on it for a quarter of a second: quicker than anyone gets
	# up. Now each part goes at a person's own pace (rise_pace): the
	# lying still before it hurried past, the sitting up and the legs coming
	# round at the clip's own speed (about two seconds, as people take), a
	# real pause on the edge (feet down, hands on the mattress, a breath:
	# about a second and a half), and the stand a touch slower than the clip
	# (about a second and a half, the young adults' natural sit to stand).)
	var warp := func() -> void:
		var nm := "rooted_get_out_of_bed_m"
		while is_instance_valid(fig) and fig.anim != null:
			await w.get_tree().process_frame
			if not is_instance_valid(fig) or fig.anim == null or fig.anim.current_animation != nm:
				break
			var cp := fig.anim.current_animation_position
			if rise_arms_down and cp >= RISE_ARMS_AT:
				# (19 November, Gary's "3 yes if it looks better": the clip
				# stands him with his arms held out from his sides; the idle
				# takes him over as he straightens, so they come down to
				# hang as he comes up)
				fig.anim.speed_scale = 1.0
				fig.release(RISE_ARMS_SECS)
				break
			if jolt and cp < JOLT_SAT - 0.002:
				# (2 December, night) up with a start: the sitting up at
				# JOLT_PACE, a quarter of a second
				# (28 December: and to there, no further. On a slow frame he went a
				# third of a second past it, and was held lurched 16 cm forward)
				fig.anim.speed_scale = minf(JOLT_PACE, (JOLT_SAT - cp) / maxf(w.get_process_delta_time(), 0.001))
			elif jolt and not hold.is_empty() and bool(hold[0]):
				# sat bolt upright, his legs still out along the bed: held
				# there while his hand's at his neck
				fig.anim.speed_scale = 0.0
				jolt_sat = true
			else:
				fig.anim.speed_scale = RISE_SPEED * rise_pace(cp)
	warp.call()
	await fig.play_rooted("get_out_of_bed", true, JOLT_PACE if jolt else RISE_SPEED * rise_pace(0.0), extra, (JOLT_BLEND if jolt else blend), JOLT_FROM if jolt else 0.0)
	if is_instance_valid(fig) and fig.anim != null:
		fig.anim.speed_scale = 1.0
	if fig._action != "":
		fig.release(RISE_LET_GO)


## The get_out_of_bed clip's pace at `t` (its own seconds), as a share of its
## own speed (19 November). The clip: lying still to 1.0 s; sits up, turns
## and swings the legs over the side to 2.8 s; sits on the edge to 3.2 s;
## stands to 4.5 s; settles to 5.0 s. Eased from one pace to the next over
## RISE_PACE_EASE of the clip, so there's no jolt between them.
## How slowly the clip's sitting on the edge goes (0.4 s of clip: seen for
## about 1.4 s), and how much of the clip each change of pace is eased over.
## (2 December, Gary: "Getting out of bed takes a while make it quicker".
## Every movement of 19 November's is kept, in the same order, and none is
## hurried past what a person does; what's gone is the waiting between them.
## He sits up and brings his legs round in about a second and a half (it was
## two), sits on the edge for a breath, two thirds of a second (it was a
## second and a half), and stands in under a second: the clip is 3.2 s, was
## 4.7. With RISE_STIR, BLANKET_SECS, the step on from the bed and
## STRETCH_SECS below, the getting up is about 7 s where it was 10, and the
## walk is the player's 15.8 s after the attic's first picture, was 18.8
## (tests/mark_wake_test prints both; the first 8.7 s of that are his waking
## on the mark and his hand going to his neck, not touched). The paces were
## [[0.0, 2.4], [1.0, 0.9], [2.8, 0.28], [3.2, 0.85], [4.4, 1.5]], the arms'
## coming down 0.75 s.)
const RISE_EDGE_PACE := 0.6
const RISE_PACE_EASE := 0.18
## (the clip's last half second, him stood with his arms held out from his
## sides, goes by a little quicker, and the idle takes him over more softly:
## RISE_LET_GO)
const RISE_PACES := [[0.0, 3.0], [1.0, 1.25], [2.8, RISE_EDGE_PACE], [3.2, 1.15], [4.4, 1.6]]
const RISE_LET_GO := 0.5
## (19 November, Gary's "3 yes if it looks better") Where in the clip the idle
## takes him over as he straightens (its own seconds: his legs nearly
## straight, his arms going out from his sides), and over how long then, so
## the arms come down to hang as he comes up. `rise_arms_down` false: the
## clip to its end, as it was (the tests' before).
const RISE_ARMS_AT := 4.15
const RISE_ARMS_SECS := 0.6
static var rise_arms_down := true

static func rise_pace(t: float) -> float:
	var v: float = RISE_PACES[0][1]
	for i in range(1, RISE_PACES.size()):
		var at: float = RISE_PACES[i][0]
		var k := smoothstep(at - RISE_PACE_EASE, at + RISE_PACE_EASE, t)
		v = lerpf(v, float(RISE_PACES[i][1]), k)
	return v


## How far the seat rises as the legs swing round over the bed's side (m):
## enough for the feet to clear the rail and the straw at the mattress's
## edge, most as they cross it.
const SWING_LIFT := 0.13
## The rise's pace (8 November, Gary: "Bed scene looks much better, can we
## now make it slightly faster"): a quarter off the whole, from the fade-up
## to the controls coming on (tests/bed_probe.gd times it: 9.8 s before,
## 7.3 after), each movement kept and only brisker. From the fade-up to his
## hand going to the blanket's hem (s; was 1.4); the blanket's throw (s; was
## 0.8: the midnight waking's is its own, AshfordNight.awakening); the
## get_out_of_bed clip's speed (was 1.15); the stretch on his feet (s; was
## 2.8).
## (19 November, Gary: getting out of bed should look more natural, from a
## real person's: back towards a person's own pace. RISE_STIR 1.2 (was 0.9),
## the blanket's throw 0.75 (was 0.6), the clip at its own speed with each
## part at its own pace (RISE_SPEED 1.0, was 1.6: rise_pace), the stretch 2.5
## (was 2.0). tests/bed_probe.gd times it.)
## (2 December, quicker: RISE_STIR 0.7 (was 1.2), the blanket's throw 0.6
## (was 0.75), the stretch 1.7 (was 2.5), and his pace on the step from the
## bed RISE_STEP, 1.1 m/s (was 0.8); the clip's own paces above.)
const RISE_STIR := 0.7
const BLANKET_SECS := 0.6
const RISE_SPEED := 1.0
const STRETCH_SECS := 1.7
const RISE_STEP := 1.1
## How long the lift onto the mattress takes as the clip comes in (s).
const LIFT_IN := 0.28
## Master Script v7 (with Gary's 24 October change to Q0): at the washbasin
## he wipes the frost off the oval glass with his palm and sees the ash-grey
## mark on his neck (on his collarbone until 15 November); the frost creeps back and he writes his name in it
## (the name screen: "Write your name in the frost"); then the reflection hub
## (the mark, twenty years under Bram's roof, step away), and Bram calling up
## through the floorboards.
static func _at_the_glass(w: World, a: Dictionary) -> void:
	var root: Node3D = a.root
	var pf = w.player_doll
	var fog_mat: StandardMaterial3D = a.fog_mat
	var writing: Label3D = a.writing
	var glass_at: Vector3 = a.mirror
	# the glass holds the room the other way round from here on (until 27
	# October it was a grey disc: wiped, it showed nothing of him)
	var reflection: MirrorGlass = null
	if a.get("mirror_node") is Node3D:
		reflection = MirrorGlass.start(w, a.mirror_node, Vector3(-0.036, 0, 0), 0.27, 0.27 * 1.32)
	# over his shoulder, the fogged oval in front of him: far enough back that
	# the camera's near edge doesn't cut into his head (Gary, 27 October: "an
	# outline of the body" when he wiped the glass: the camera was half in his
	# hair), and off to the side so the glass isn't behind him
	var away_from := w.player.global_position - glass_at
	away_from.y = 0.0
	away_from = away_from.normalized()
	var aside := Vector3.UP.cross(away_from).normalized()
	var over := w.player.global_position + away_from * 0.7 + aside * 0.55 + Vector3(0, 1.8, 0)
	Cine.move(w, over, glass_at + Vector3(0, -0.02, 0), 0.7, 40.0)
	await Cine.wait(w, 0.6)
	# a bare palm across the glass, side to side, and the grey clears behind it
	var hand := Node3D.new()
	hand.name = "WipeHand"
	w.add_child(hand)
	var toward := (w.player.global_position - glass_at)
	toward.y = 0.0
	toward = toward.normalized() * 0.07
	hand.global_position = glass_at + toward + Vector3(0, 0.12, -0.12)
	if pf is Figure3D:
		(pf as Figure3D).reach(null, hand, 0.4)
	await Cine.wait(w, 0.4)
	var wipe := w.create_tween()
	wipe.tween_method(func(u: float) -> void:
		hand.global_position = glass_at + toward + Vector3(0, 0.12 - u * 0.24, sin(u * PI * 3.0) * 0.14)
		fog_mat.albedo_color.a = lerpf(0.78, 0.12, u), 0.0, 1.0, 1.4).set_trans(Tween.TRANS_SINE)
	await wipe.finished
	if pf is Figure3D:
		(pf as Figure3D).let_go(0.4)
	# the camera in the glass, looking back at him through the mirror's
	# oval: the face, and on his neck the mark like a broken seal. A cut
	# (until 25 October the camera glided there through his head and came
	# out as a wide shot up his chin: Gary, "the camera angle goes weird");
	# the picture is masked to the oval, so it reads as his reflection.
	var face := Cine.head(w, "player") - Vector3(0, 0.08, 0)
	mirror_mask(w, true)
	_glass_shot(w, glass_at, face)
	SealMark.show_on(w, true)
	await Cine.wait(w, 1.6)
	# (16 December: and the one thought it asks for, MARK_BURNED)
	# (22 December, Gary: "When player says cold as ever he should be touching
	# his neck or feel the mark first": his hand to it and over it, the first
	# thought with his fingers on it, the second with it bare again)
	var feel := {}
	if pf is Figure3D:
		feel = await _hand_on_mark(w, pf as Figure3D)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	if feel.is_empty():
		await w.run_steps(MARK_BURNED, null)
	else:
		await w.run_steps([MARK_BURNED[0]], null)
		w.hud.dialogue.close()
		await _hand_off_mark(w, pf as Figure3D, feel)
		await Cine.wait(w, 0.25)
		await w.run_steps(MARK_BURNED.slice(1), null)
	w.hud.dialogue.close()
	# the frost already creeping back; without thinking he writes his name in it
	var back := w.create_tween()
	back.tween_method(func(k: float) -> void: fog_mat.albedo_color.a = k, 0.12, 0.6, 1.6)
	mirror_mask(w, false)
	_glass_shot_done(w)
	Cine.shot(w, over, glass_at + Vector3(0, -0.02, 0), 40.0)
	await Cine.wait(w, 0.9)
	# a fingertip to the frost, where the name will start
	_finger_to_frost(w, a, hand, -0.06, 0.35)
	var nm := await Cine.overlay(w).ask_name("Write your name in the frost.", "Ash")
	Game.player_name = nm
	await _write_in_frost(w, a, hand, nm)
	hand.queue_free()
	Game.set_flag("named")
	Game.save_game()
	await w.run_steps(NAMED, null)
	# the questions he asks the glass (his reflection, in the oval again);
	# stepping away moves on
	var head := Cine.head(w, "player") - Vector3(0, 0.08, 0)
	mirror_mask(w, true)
	_glass_shot(w, glass_at, head)
	await w.run_steps(REFLECTION, null)
	w.hud.dialogue.close()
	SealMark.show_on(w, false)
	mirror_mask(w, false)
	_glass_shot_done(w)
	# a step back from the glass, and Bram's voice up through the floorboards
	var away := w.player.global_position + (w.player.global_position - glass_at).normalized() * 0.5
	away.y = w.player.global_position.y
	Cine.shot(w, root.to_global(Vector3(-1.6, 1.75, 1.4)), w.player.global_position + Vector3(0, 1.3, 0), 44.0)
	Cine.path(w, "player", [away], 0.8)
	await Cine.wait(w, 0.6)
	Cine.look(w, "player", a.hatch)
	await w.run_steps(BRAM_CALLS, null)
	if reflection != null and is_instance_valid(reflection):
		reflection.stop()
	w.hud.dialogue.close()
	await Cine.wait(w, 0.3)
	# (17 December: on his own feet to the stairs, the shutter to latch on
	# the way if he likes: Bram has just said what the draught did)
	await _leave_attic(w, a)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	# (22 December: and down them, the first of the flight, as the picture goes)
	await _to_stairs_head(w, a)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	_down_the_stairs(w, a)
	await Cine.wait(w, DOWN_BEFORE_FADE)
	await Cine.fade(w, 1.0, 0.7)
	w.set_meta("attic_going_down", 0)


## "Look round the attic." (22 December, Gary: "Look around attic - he
## doesn't look"). Out of the glass's oval: the room from beside the mirror,
## him in the near side of the picture turning from the glass to it
## (LOOK_TURN s), his eyes going to the window he woke at, over his desk
## under it and along to the bed (LOOK_EYES, the attic's own places), and the
## picture going slowly the same way with them (LOOK_DRIFT s, on under his
## thoughts); for the last thought, of the bed Bram gave him, the picture
## comes down onto the bed (look_bed); then he turns back and the glass has
## him again (look_back). All in the attic's own frame: LOOK_CAM, where the
## walk's own camera stands at the mirror's end of the room (_attic_follow_
## east), so it's a place the room has been drawn from. `looked_round`: how
## many times (the tests'); `look_round_on` false: none of it, as it was.
const LOOK_CAM := [Vector3(2.8, 1.64, -0.1), Vector3(2.7, 1.62, -0.45)]
const LOOK_AT := [Vector3(-3.0, 1.3, 1.4), Vector3(-2.4, 1.0, -1.2)]
const LOOK_LENS := 52.0
const LOOK_TURN := 1.1
const LOOK_DRIFT := 9.0
const LOOK_BEFORE_WORDS := 1.7
## (what he looks at, in the room's own frame, and when, s from the turn's
## start: his desk under the window, the window, the rafters over the bed,
## the bed)
const LOOK_EYES := [[0.0, Vector3(-2.7, 0.85, 1.0)], [2.0, Vector3(-3.1, 1.5, 0.0)], [3.9, Vector3(-1.4, 1.7, -1.4)], [5.6, Vector3(-1.2, 0.6, -1.9)]]
## The bed, for the last thought: [camera, looking at], the lens, how long the move takes.
const LOOK_BED := [Vector3(1.55, 1.5, -0.35), Vector3(-0.9, 0.55, -1.9)]
const LOOK_BED_LENS := 40.0
const LOOK_BED_SECS := 1.4
static var look_round_on := true
static var looked_round := 0
## (the tests) how far he'd turned from the glass when his thoughts began (degrees)
static var looked_turn := 0.0


static func look_round(w: World) -> void:
	if not look_round_on:
		return
	var a := InnRooms.attic(village(w))
	var root: Node3D = a.root
	var pf = w.player_doll
	looked_round += 1
	mirror_mask(w, false)
	_glass_shot_done(w)
	Cine.shot(w, root.to_global(LOOK_CAM[0]), root.to_global(LOOK_AT[0]), LOOK_LENS)
	# (its own move, eased in and out; the next shot, look_bed's, takes the
	# camera and this lets go of it)
	var cam_token := Cine.take_camera(w)
	w.create_tween().tween_method(func(u: float) -> void:
		if not Cine.has_camera(w, cam_token) or not is_instance_valid(root):
			return
		var at := root.to_global(LOOK_AT[0].lerp(LOOK_AT[1], u))
		w.cam.global_position = root.to_global(LOOK_CAM[0].lerp(LOOK_CAM[1], u))
		w.cam.look_at(at, Vector3.UP)
		Cine.light_shot(w, at), 0.0, 1.0, LOOK_DRIFT).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if pf is Figure3D:
		var fig := pf as Figure3D
		var yaw0 := fig._yaw
		# round from the glass to the room, the short way, which is past the
		# camera beside the mirror: his face is seen coming round, then his
		# shoulder, the room past it
		var to_room := root.to_global(Vector3(-1.2, 0.0, 0.1)) - fig.global_position
		fig.turn_slow(to_room, LOOK_TURN)
		var token := Time.get_ticks_usec()
		w.set_meta("attic_looking", token)
		var eyes := func() -> void:
			var t := 0.0
			var k := 0
			while is_instance_valid(w) and w.is_inside_tree() and is_instance_valid(fig) and int(w.get_meta("attic_looking", 0)) == token:
				while k < LOOK_EYES.size() and t >= float(LOOK_EYES[k][0]):
					fig.eyes_on(root.to_global(LOOK_EYES[k][1]))
					k += 1
				if k >= LOOK_EYES.size():
					return
				await w.get_tree().process_frame
				t += w.get_process_delta_time()
		eyes.call()
		await Cine.wait(w, LOOK_BEFORE_WORDS)
		if is_instance_valid(fig):
			looked_turn = absf(rad_to_deg(wrapf(fig._yaw - yaw0, -PI, PI)))
	else:
		await Cine.wait(w, LOOK_BEFORE_WORDS)


## The picture down onto his bed, for the thought that has it in.
static func look_bed(w: World) -> void:
	if not look_round_on:
		return
	var a := InnRooms.attic(village(w))
	var root: Node3D = a.root
	var pf = w.player_doll
	w.set_meta("attic_looking", 0)
	if pf is Figure3D:
		(pf as Figure3D).eyes_on(root.to_global(LOOK_BED[1]))
	await Cine.move(w, root.to_global(LOOK_BED[0]), root.to_global(LOOK_BED[1]), LOOK_BED_SECS, LOOK_BED_LENS)


## Back to the glass: he turns to it, and the picture is his reflection again.
static func look_back(w: World) -> void:
	if not look_round_on:
		return
	var a := InnRooms.attic(village(w))
	var glass_at: Vector3 = a.mirror
	var pf = w.player_doll
	w.set_meta("attic_looking", 0)
	if pf is Figure3D:
		(pf as Figure3D).eyes_on(null)
		(pf as Figure3D).turn_slow(glass_at - (pf as Figure3D).global_position, 0.7)
	await Cine.wait(w, 0.75)
	mirror_mask(w, true)
	_glass_shot(w, glass_at, Cine.head(w, "player") - Vector3(0, 0.08, 0))


## Down the attic's stairs (22 December, Gary: "Stairs down from attic don't
## look right"; InnRooms._attic_stairs). The press at the top of them was the
## end of it: the picture went black with him stood on the boards beside a
## dark square. Now he walks to the head of the flight (_to_stairs_head: the
## picture cut to across the well from the room's north side, low, its near
## rail and the edge of the boards between the lens and his legs, DOWN_CAM,
## DOWN_LOOK, DOWN_LENS, the attic's own frame: from behind him, looking
## down the flight, a man going down it only got smaller, the stills) and
## goes down it, a step and a half a second
## (DOWN_PACE m/s along it), sinking into the floor by the flight's own slope
## (InnRooms.stair_drop), and the picture goes as his hips reach the
## boards (DOWN_BEFORE_FADE s after he starts down: the well is 1.3 m long, and
## his head would meet the boards before his shoulders reached them). `went_down`: how far
## down he'd got when it was black (m; the tests').
const DOWN_CAM := Vector3(0.2, 1.3, -1.1)
const DOWN_LOOK := Vector3(1.9, 0.7, 1.33)
const DOWN_LENS := 52.0
const DOWN_PACE := 0.85
const DOWN_BEFORE_FADE := 0.55
static var went_down := 0.0
## (the tests) how far from the foot of the taproom's stairs he stood as the
## taproom came up (m), and how many of the game's seconds his walk from
## there to the bar took (26 December: 28 m, and twenty seconds)
static var arrived_off := -1.0
static var arrive_secs := -1.0
## His pace from the foot of the stairs to the bar (m/s).
const ARRIVE_PACE := 1.3


static func _to_stairs_head(w: World, a: Dictionary) -> void:
	if InnRooms.stairs_old or not a.has("stairs_head"):
		return
	var root: Node3D = a.root
	var head: Vector3 = a.stairs_head
	head.y = w.player.global_position.y
	Cine.shot(w, root.to_global(DOWN_CAM), root.to_global(DOWN_LOOK), DOWN_LENS)
	if w.player.global_position.distance_to(head) > 0.08:
		await Cine.path(w, "player", [head], 1.3)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	Cine.look(w, "player", head + root.global_basis.x * 2.0)
	await Cine.wait(w, 0.12)


## The walk down it (not waited on: it goes on under the fade, and stops
## when the world's "attic_going_down" is taken back or the flight's walked).
static func _down_the_stairs(w: World, a: Dictionary) -> void:
	if InnRooms.stairs_old or not a.has("stairs_head"):
		return
	var root: Node3D = a.root
	var pf = w.player_doll
	var east := root.global_basis.x.normalized()
	var from: Vector3 = w.player.global_position
	# (how far short of the hole's edge he starts)
	var lead := maxf(0.0, InnRooms.STAIR_HOLE.position.x - root.to_local(from).x)
	var total := lead + InnRooms.STAIR_RUN * InnRooms.STAIR_WALKED
	var token := Time.get_ticks_usec()
	w.set_meta("attic_going_down", token)
	went_down = 0.0
	if pf is Figure3D:
		(pf as Figure3D).gait = "walk"
		(pf as Figure3D).pace = DOWN_PACE
	if pf != null:
		pf.walking = true
		pf.face(east, w.cam)
	var gone := 0.0
	while is_instance_valid(w) and w.is_inside_tree() and int(w.get_meta("attic_going_down", 0)) == token and gone < total:
		await w.get_tree().process_frame
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
		# (26 December, Gary: "When player goes down stairs it took ages then
		# he walks out from between the counter and he's tiny". The walk was
		# stopped by taking the token back, and that was only looked at
		# before the wait for a frame, not after it: the black came, the
		# taproom stood him at the foot of its stairs, and a frame later this
		# put him back on the attic's, 28 m west of the bar and 0.72 m under
		# the floor. Bram's room came up without him, and he walked the 28 m
		# at a stroll, twenty seconds of it, in through the west wall and
		# the counter, sunk to his thighs. Since 22 December, when the walk
		# down was made; tests/p1_v7_test watches where he is now.)
		if int(w.get_meta("attic_going_down", 0)) != token:
			break
		gone = minf(total, gone + DOWN_PACE * w.get_process_delta_time())
		var p := from + east * gone
		went_down = InnRooms.stair_drop(gone - lead)
		p.y = from.y - went_down
		w.player.global_position = p
	if is_instance_valid(w) and pf != null and is_instance_valid(pf):
		pf.walking = false
		if pf is Figure3D:
			(pf as Figure3D).pace = 0.0


## The attic's camera coming along behind the player as he walks it, under
## the collar beams (see the walk to the washbasin).
static func _attic_follow(root: Node3D) -> Callable:
	return func(p: Vector3) -> Vector3:
		var lp := root.to_local(p)
		return root.to_global(Vector3(clampf(lp.x - 2.4, -2.55, 0.3), 1.62, clampf(lp.z + 1.0, 0.6, 1.35)))


## The same, from the mirror's end of the attic, looking down its length to
## the window: for the walk after the mirror, where the shutter is the thing
## to see (the camera that comes along behind him stands at the window's end
## and has it at its back).
static func _attic_follow_east(root: Node3D) -> Callable:
	return func(p: Vector3) -> Vector3:
		var lp := root.to_local(p)
		return root.to_global(Vector3(clampf(lp.x + 2.6, -0.3, 2.72), 1.66, clampf(lp.z - 0.9, -1.25, -0.5)))


## The player walks to the top of the stairs after Bram's call; the shutter
## glows, and can be pushed to and latched on the way (the critic's night
## review, 20: one press, and Bram notices in the first minute. The game
## opens on a boy told off for leaving it unlatched "again": now it's his to
## leave or not). Both lessons, walking and using a thing, are behind him.
static func _leave_attic(w: World, a: Dictionary) -> void:
	var v := village(w)
	var root: Node3D = a.root
	var hatch: Vector3 = a.hatch
	controls_on(w)
	w.hud._menu_btn.visible = false
	var latch := [false]
	var down := [false]
	var su: Use = null
	var glow: Node3D = null
	var sh: Node3D = a.get("shutter")
	if sh != null and not Game.flag("p1_shutter"):
		glow = light_up(v, sh, Vector3(0.04, 0.0, 0.19), 0.34)
		su = Use.new()
		su.w = w
		su.target = glow
		su.reach = 1.25
		su.stand = a.shutter_stand
		su.glow = glow
		w.add_child(su)
		su.used.connect(func() -> void: latch[0] = true)
	# (the glass is beside the top of the stairs: he's standing at them, so
	# going down is a press on them, not a walk that would end where it began)
	var top := Node3D.new()
	top.name = "StairsTop"
	root.add_child(top)
	top.global_position = hatch + Vector3(0, 0.25, 0)
	var top_glow := light_up(v, top, Vector3.ZERO, 0.5)
	var du := Use.new()
	du.name = "GoDown"
	du.w = w
	du.target = top
	du.reach = 1.45
	du.glow = top_glow
	w.add_child(du)
	du.used.connect(func() -> void: down[0] = true)
	coach(w).objective("down_or_shutter" if su != null else "go_down")
	a["cam_follow"] = _attic_follow_east(root)
	while true:
		await walk_room(w, a, root.to_global(Vector3(2.72, 1.66, -0.5)), func(_p: Vector3) -> bool:
			return latch[0] or down[0])
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
		if down[0] or not latch[0]:
			break
		latch[0] = false
		if is_instance_valid(su):
			su.queue_free()
		if is_instance_valid(glow):
			glow.queue_free()
		a.erase("cam_follow")
		await _latch_shutter(w, a)
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
		a["cam_follow"] = _attic_follow_east(root)
		controls_on(w)
		w.hud._menu_btn.visible = false
		coach(w).objective("go_down")
	a.erase("cam_follow")
	for n in [su, glow, du, top]:
		if n != null and is_instance_valid(n):
			n.queue_free()
	coach(w).objective("")
	w.hud.set_controls_visible(false)
	w.busy = true
	w._move_target = null


## He steps to the window, pushes the shutter to and drops its latch.
static func _latch_shutter(w: World, a: Dictionary) -> void:
	var root: Node3D = a.root
	var sh: Node3D = a.shutter
	var pf = w.player_doll
	w.hud.set_controls_visible(false)
	coach(w).objective("")
	w.busy = true
	w._move_target = null
	Cine.shot(w, root.to_global(Vector3(-0.9, 1.75, 1.25)), a.window + Vector3(0.25, -0.15, 0), 36.0)
	await Cine.path(w, "player", [a.shutter_stand], 1.0)
	Cine.look(w, "player", a.window)
	await Cine.wait(w, 0.25)
	var grip := Node3D.new()
	sh.add_child(grip)
	grip.position = a.shutter_edge
	if pf is Figure3D:
		(pf as Figure3D).reach(null, grip, 0.4)
	await Cine.wait(w, 0.45)
	var t := w.create_tween()
	t.tween_method(func(ang: float) -> void: InnRooms.shutter_to(sh, ang), InnRooms.SHUTTER_AJAR, 0.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await t.finished
	Sfx.prop("door_latch")
	Game.set_flag("p1_shutter")
	await Cine.wait(w, 0.35)
	if pf is Figure3D:
		(pf as Figure3D).let_go(0.3)
	grip.queue_free()
	await Cine.wait(w, 0.3)
	w.busy = false


## Writing in the frost (5 November, Gary: "When you write player's name on
## mirror can we make that look better, at the moment it looks like they
## just wave their hand in front"): the hand had slid once across the glass
## while the whole name faded up at once. Now the hand is turned so its
## fingers point at the glass and the palm faces in and down, the
## fingertips on the frost (the palm a finger's length short of it,
## WRITE_FINGER); each letter comes up in turn under the fingertip as it
## travels along the line, the finger rising and dipping over each the way
## a hand writing does, from the left of the name to its right; a letter is
## the frost cleared dark, the glass showing through it, with a bright rim
## of pushed frost round it (one Label3D a letter, left-aligned where that
## letter falls in the name; the name's own label takes over once it's
## written); and a faint squeak of skin on cold glass with each letter
## (Sfx "frost_write").
## A letter of average width takes this long (s); the fingertip's rise and
## dip over a letter (m); how far the palm's middle stands short of the glass
## (m: the fingers' length, straight).
const WRITE_LETTER_SECS := 0.28
const WRITE_WIGGLE := 0.022
const WRITE_FINGER := 0.095
## The letters: the frost cleared to the dark glass, and the frost's rim.
const WRITE_INK := Color(0.1, 0.12, 0.17)
const WRITE_RIM := Color(0.93, 0.96, 1.0)
const WRITE_RIM_SIZE := 7


## The hand as a writing hand, its fingertip on the frost `along` the name's
## line (m from the glass's middle, + to the viewer's right), eased in over
## `secs`. `hand` is the palm's mark (reached for by the right hand).
static func _finger_to_frost(w: World, a: Dictionary, hand: Node3D, along: float, secs: float) -> void:
	var pf = w.player_doll
	var oval: Node3D = a.mirror_node
	var writing: Label3D = a.writing
	var glass_at: Vector3 = a.mirror
	var to_player := w.player.global_position - glass_at
	to_player.y = 0.0
	to_player = to_player.normalized()
	hand.global_position = _frost_tip(oval, writing, along, 0.0) + to_player * WRITE_FINGER
	if pf is Figure3D:
		var fig := pf as Figure3D
		# the palm in towards the body and down, the fingers at the glass
		var left := Vector3.UP.cross(-to_player).normalized()
		fig.palm("right", (Vector3.DOWN * 0.75 + left * 0.65).normalized(), secs, 1.0, false, -to_player)
		fig.reach(null, hand, secs)


## A point on the frost on the name's line: `along` m from the glass's
## middle (+ to the viewer's right, the way the name reads), `rise` m up.
## (The hand's mark sits WRITE_HAND_UP over the line: Player A's hand is a
## loose fist, its fingers kept as he modelled them, and it's the knuckles
## that touch the glass, a little under the mark.)
const WRITE_HAND_UP := 0.02

static func _frost_tip(oval: Node3D, writing: Label3D, along: float, rise: float) -> Vector3:
	# (the name's label runs along the oval's own z; its y is scaled)
	return oval.to_global(writing.position + Vector3(0.0, 0.0, along)) + Vector3(0, rise + WRITE_HAND_UP, 0)


static func _write_in_frost(w: World, a: Dictionary, hand: Node3D, nm: String) -> void:
	var pf = w.player_doll
	var oval: Node3D = a.mirror_node
	var writing: Label3D = a.writing
	var glass_at: Vector3 = a.mirror
	var to_player := w.player.global_position - glass_at
	to_player.y = 0.0
	to_player = to_player.normalized()
	var font: Font = writing.font if writing.font != null else ThemeDB.fallback_font
	var fs := writing.font_size
	var px := writing.pixel_size
	# where each letter falls along the line, from the name's middle
	var total := font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * px
	var edges: Array = []   # [left, width] a letter
	for i in nm.length():
		var l := font.get_string_size(nm.substr(0, i), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * px
		var r := font.get_string_size(nm.substr(0, i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * px
		edges.append([l - total * 0.5, maxf(0.002, r - l)])
	var avg := total / maxf(1.0, float(nm.length()))
	var letters: Array = []
	for i in nm.length():
		var lb := Label3D.new()
		lb.text = nm[i]
		lb.font = writing.font
		lb.font_size = fs
		lb.pixel_size = px
		# (a Label3D's line is centred on its origin whatever its alignment:
		# each letter is put at its own middle)
		lb.modulate = Color(WRITE_INK, 0.0)
		lb.outline_modulate = Color(WRITE_RIM, 0.0)
		lb.outline_size = WRITE_RIM_SIZE
		lb.double_sided = false
		lb.shaded = false
		oval.add_child(lb)
		lb.position = writing.position + Vector3(0.0, 0.0, float(edges[i][0]) + float(edges[i][1]) * 0.5)
		lb.rotation = writing.rotation
		lb.scale = writing.scale
		letters.append(lb)
	var sfx := Sfx.new()
	w.add_child(sfx)
	# to the start of the name
	var start := _frost_tip(oval, writing, float(edges[0][0]), 0.0) + to_player * WRITE_FINGER
	var go := w.create_tween()
	go.tween_property(hand, "global_position", start, 0.25).set_trans(Tween.TRANS_SINE)
	await go.finished
	var rng := RandomNumberGenerator.new()
	rng.seed = nm.hash()
	for i in nm.length():
		if not is_instance_valid(w) or not is_instance_valid(hand):
			break
		var left := float(edges[i][0])
		var wd := float(edges[i][1])
		var lb: Label3D = letters[i]
		var is_space := nm[i] == " "
		var secs := WRITE_LETTER_SECS * clampf(0.55 + 0.6 * wd / maxf(avg, 0.001), 0.5, 1.6)
		if is_space:
			secs *= 0.5
		else:
			sfx.play("frost_write", rng.randf_range(0.9, 1.15))
		# the stroke: along the letter, up and down over it (a letter has its
		# own number of ups and downs, two or three)
		var waves := 2.0 + float(rng.randi_range(0, 1))
		var phase := rng.randf_range(0.0, TAU)
		var tw := w.create_tween()
		tw.tween_method(func(u: float) -> void:
			if not is_instance_valid(hand) or not is_instance_valid(oval):
				return
			var rise := 0.0 if is_space else sin(u * PI * waves + phase) * WRITE_WIGGLE
			# (off the glass a little between letters)
			var off := (1.0 - sin(u * PI)) * 0.012
			hand.global_position = _frost_tip(oval, writing, left + wd * u, rise) + to_player * (WRITE_FINGER + off)
			if is_instance_valid(lb):
				var k := clampf(u * 1.5, 0.0, 1.0)
				lb.modulate.a = 0.94 * k
				lb.outline_modulate.a = 0.9 * k, 0.0, 1.0, secs)
		await tw.finished
	# the name's own label takes over from the letters, the hand comes away
	writing.text = nm
	writing.modulate = Color(WRITE_INK, 0.94)
	writing.outline_modulate = Color(WRITE_RIM, 0.9)
	writing.outline_size = WRITE_RIM_SIZE
	for lb in letters:
		if is_instance_valid(lb):
			(lb as Node).queue_free()
	if is_instance_valid(sfx):
		sfx.queue_free()
	if pf is Figure3D and is_instance_valid(hand):
		var fig := pf as Figure3D
		var away := w.create_tween()
		away.tween_property(hand, "global_position", hand.global_position + to_player * 0.12 - Vector3(0, 0.08, 0), 0.35).set_trans(Tween.TRANS_SINE)
		await away.finished
		fig.let_go(0.4)
		fig.palm("right", Vector3.ZERO, 0.4)


## His face as the glass shows it, framed by the oval mask: the camera on
## the far side of the glass, about a metre from him with a long lens, its
## near edge just past the glass and the wall behind it (27 October, Gary:
## the face looked deformed; the camera was a hand's width from his face
## with a wide lens, his nose cut off by its near edge, and lit from below).
static func _glass_shot(w: World, glass_at: Vector3, face: Vector3) -> void:
	var to_glass := glass_at - face
	to_glass.y = 0.0
	var dist := to_glass.length()
	var dir := to_glass.normalized()
	var at := face + dir * 1.15 + Vector3(0, 0.03, 0)
	Cine.shot(w, at, face, 27.0)
	w.cam.near = maxf(0.05, 1.15 - dist + 0.06)


## The camera's near edge back where the world keeps it.
static func _glass_shot_done(w: World) -> void:
	w.cam.near = 0.3


## The mirror's oval over the picture: dark wood outside a soft-edged oval
## the shape of the glass (taller than wide, as the oval is), its rim a
## thin ring, so a shot taken from the glass reads as the reflection in it.
## Drawn under the dialogue box (layer 9), so the questions sit over it.
static func mirror_mask(w: World, on: bool) -> void:
	var layer: CanvasLayer = w.get_meta("mirror_mask") if w.has_meta("mirror_mask") else null
	if not on:
		if layer != null and is_instance_valid(layer):
			# the picture the right way round again at once (the cut back to
			# the room comes with this), the frame fading off it
			var flip: Node = layer.get_node_or_null("Flip")
			if flip != null:
				flip.queue_free()
			var r: ColorRect = layer.get_node("Frame")
			var tw := w.create_tween()
			tw.tween_property(r, "modulate:a", 0.0, 0.3)
			tw.tween_callback(layer.queue_free)
		w.remove_meta("mirror_mask")
		return
	if layer != null and is_instance_valid(layer):
		return
	layer = CanvasLayer.new()
	layer.name = "MirrorMask"
	layer.layer = 9
	w.add_child(layer)
	var aspect := maxf(0.5, float(w.get_viewport().get_visible_rect().size.x) / maxf(1.0, w.get_viewport().get_visible_rect().size.y))
	# the picture turned left for right, as a reflection is (27 October: the
	# glass itself shows the room mirrored now, so its close-up must too)
	var flip := ColorRect.new()
	flip.name = "Flip"
	flip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fs := Shader.new()
	fs.code = """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
void fragment() {
	COLOR = vec4(texture(screen_tex, vec2(1.0 - SCREEN_UV.x, SCREEN_UV.y)).rgb, 1.0);
}
"""
	var fm := ShaderMaterial.new()
	fm.shader = fs
	flip.material = fm
	layer.add_child(flip)
	var r := ColorRect.new()
	r.name = "Frame"
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
uniform float aspect = 1.78;
void fragment() {
	// the oval: centred, 1.32 times taller than wide, nearly the screen's height
	vec2 p = (UV - 0.5) * vec2(aspect, 1.0);
	float d = length(p * vec2(1.32, 1.0)) / 0.47;
	float wood = smoothstep(0.97, 1.03, d);
	float rim = smoothstep(0.985, 1.0, d) * (1.0 - smoothstep(1.03, 1.07, d));
	vec3 col = mix(vec3(0.07, 0.045, 0.03), vec3(0.2, 0.13, 0.07), rim);
	// the glass itself a touch cold and dim towards its edge, like old silvering
	float edge = smoothstep(0.55, 0.97, d) * 0.35;
	COLOR = vec4(mix(vec3(0.05, 0.07, 0.1), col, wood), max(wood, edge));
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("aspect", aspect)
	r.material = m
	layer.add_child(r)
	r.modulate.a = 0.0
	var tw := w.create_tween()
	tw.tween_property(r, "modulate:a", 1.0, 0.25)
	w.set_meta("mirror_mask", layer)


## Under the title screen (World.prepare): the attic and the taproom built,
## their window views taken, and the attic's first shot put to the camera
## with the player asleep in it, so what the opening draws first has been
## drawn already.
static func warm(w: World) -> void:
	var v := village(w)
	pose(w)
	# the frosty morning, before the attic's window and the taproom's doorway
	# take their pictures of the village (4 November, Gary: "when door opens
	# in tavern before you walk out with crate it shows it as night outside
	# but then you walk out into day": the village is built as the festival
	# night, opening() turns the day on, and under the title screen the two
	# views were taken here, first, by night)
	v.set_daylight(1.0)
	var a := InnRooms.attic(v)
	InnRooms.eve(v)
	for k in 3:
		await w.get_tree().process_frame   # (the views out of the window and the door)
	if not w.held or not w.is_inside_tree():
		return
	go_inside(v)
	w.cine = true
	asleep(w)
	Cine.shot(w, (a.root as Node3D).to_global(Vector3(2.45, 1.6, 1.3)), a.bed + Vector3(0.2, 0.15, 0.0), 46.0)
	# (9 December, Gary from his iPhone: "it froze when trying to move player"
	# in the attic, 6.6 s as the walk was handed to him and 2.5 s more by the
	# glass. Only this first shot had been drawn here: the rest of the attic,
	# the taproom and the village outside were built by the phone as each
	# came into view, and the mirror's reflection, a second picture of the
	# room drawn a different way, the first time it was wiped.) Now all of
	# Ashford is drawn for a few frames whatever the camera sees, and the
	# mirror's reflection with it, before it's put away.
	# (26 December: and his collar's cloth, done up for these frames and away
	# again, so its shader is built here and not as his hands go to it)
	var cf = w.player_doll
	var collar_drawn: bool = cf is Figure3D and CollarUp.has_cloth(cf as Figure3D) and not CollarUp.worn()
	if collar_drawn:
		CollarUp.put(cf as Figure3D, 1.0)
	var all := Gfx.draw_all(w)
	var glass: MirrorGlass = null
	if a.get("mirror_node") is Node3D:
		glass = MirrorGlass.start(w, a.mirror_node, Vector3(-0.036, 0, 0), 0.27, 0.27 * 1.32)
	for k in 4:
		await w.get_tree().process_frame
	if is_instance_valid(glass):
		glass.stop()
	Gfx.draw_all_end(all)
	if collar_drawn and is_instance_valid(cf):
		CollarUp.put(cf as Figure3D, 0.0)


## The player asleep in the attic bed: on his back on the mattress, head
## to the west on the bolster, the blanket over him from the chest down.
## (The attic's first shot, and World.prepare's warm-up of it.)
static func asleep(w: World) -> void:
	var a := InnRooms.attic(village(w))
	var pf = w.player_doll
	var at: Vector3 = a.lie_at
	Cine.place(w, "player", at, at + Vector3.RIGHT)
	if pf is Figure3D:
		var fig := pf as Figure3D
		fig.snap_face(Vector3.RIGHT)
		fig.lie_on(a.lie_top, 0.0)
	var bl: Node3D = a.blanket
	if bl != null and is_instance_valid(bl) and not bl.has_meta("on"):
		bl.set_meta("on", bl.transform)
	elif bl != null and is_instance_valid(bl):
		bl.transform = bl.get_meta("on")
	if bl is MeshInstance3D and bl.has_meta("rows"):
		BlanketThrow.reset(bl)
		# (18 November, Gary's yes to "a soft blanket that folds over him":
		# laid over him as he lies, once he's lying still)
		if pf is Figure3D:
			BlanketDrape.lay(bl, pf as Figure3D)


## P1 · the taproom (Master Script v7): morning; Bram behind the counter
## rubbing a rag over oak that doesn't need cleaning, a bowl of porridge
## waiting on the bar, the lantern crate packed in the corner by the door.
## His hub; then the player takes the crate from the corner themselves and
## carries it to the door (walking, and using a thing, again), where the
## game says, in brackets, how to open the menu as the pause square glows.
static func _taproom(w: World) -> void:
	var v := village(w)
	var e := InnRooms.eve(v)
	go_inside(v)
	Cine.overlay(w).black(true)
	w.cine = true
	var root: Node3D = e.root
	# the crate packed and waiting in the corner by the door
	var cr: Node3D = e.get("crate", null)
	if cr == null or not is_instance_valid(cr):
		cr = crate(v)
		root.add_child(cr)
		e["crate"] = cr
	var corner := root.to_global(Vector3(3.55, 0, -2.85))
	# (on a side table, not the floor: from the floor the hands couldn't get
	# down to its sides without a squat the lift doesn't have, and the arms
	# stretched; Gary, 1 November: "when the player picks up the lantern it
	# looks weird")
	if not e.has("crate_stand"):
		e["crate_stand"] = _crate_stand(v, root, root.to_local(corner), 0.25)
		var lc := root.to_local(corner)
		(e.blocks as Array).append([Vector2(lc.x, lc.z), 0.48])
	cr.global_position = corner + Vector3(0, CRATE_STAND_H, 0)
	cr.rotation = Vector3(0, 0.25, 0)
	# breakfast on the bar
	if not e.has("porridge"):
		var bowl := Node3D.new()
		bowl.name = "Porridge"
		root.add_child(bowl)
		# (near the counter's front edge, where a hand reaches it from the
		# room: 2 November, it's eaten; 9 November, its rim a hand's width
		# in from the edge, BOWL_IN: 22 cm in, it was out of Player A's reach
		# and his arm went out straight to it)
		bowl.position = Vector3(InnRooms.BAR_X + 0.425 - BOWL_IN, 1.13, 0.55)
		v.cyl(bowl, 0.09, 0.06, 0.06, Vector3(0, 0.03, 0), v.mats.wood_h, 14)
		var oats := StandardMaterial3D.new()
		oats.albedo_color = Color(0.86, 0.8, 0.66)
		oats.roughness = 0.9
		v.cyl(bowl, 0.08, 0.08, 0.005, Vector3(0, 0.058, 0), oats, 14).name = "Oats"
		bowl.add_child(porridge_steam())
		var sp := v.box(bowl, Vector3(0.015, 0.008, SPOON_LEN), Vector3(0.05, 0.065, 0.02), v.mats.wood, Vector3(0, 0.4, 0.15))
		sp.name = "Spoon"
		# its bowl: a flat oval at the +z end, the end that goes to the mouth
		# (8 November: a bare stick read as nothing in the hand)
		var sb := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.017
		sm.height = 0.011
		sm.radial_segments = 12
		sm.rings = 6
		sb.mesh = sm
		sb.material_override = v.mats.wood
		sb.position = Vector3(0, 0.002, SPOON_LEN * 0.5 - 0.014)
		sb.scale = Vector3(1.0, 1.0, 1.35)
		sp.add_child(sb)
		_spoon_stands(sp)
		e["porridge"] = bowl
	# (2 January 2027, Gary's "yes for 1-7".) What's asleep in the fire, twenty
	# years before Bram says so (HearthEye); and his card box, down off its
	# shelf and on the counter by his elbow, the morning he means to give it
	var fire: HearthEye = e.get("hearth_eye", null)
	if fire == null or not is_instance_valid(fire):
		fire = HearthEye.make(v)
		root.add_child(fire)
		e["hearth_eye"] = fire
		for b in HearthEye.BLOCKS:
			(e.blocks as Array).append(b)
	var bar_box: Node3D = e.get("bar_box", null)
	if bar_box == null or not is_instance_valid(bar_box):
		# (the box he holds out on the green, made by the green's own script:
		# it has no class name, and this file's loaded by it, so by its path)
		var green = load("res://scripts/world/areas/ashford.gd")
		bar_box = green._card_box()
		bar_box.name = "BarBox"
		root.add_child(bar_box)
		e["bar_box"] = bar_box
		var box_high: Vector3 = green.box_size(bar_box)
		bar_box.position = BAR_BOX_AT + Vector3(0, box_high.y * 0.5, 0)
		bar_box.rotation = Vector3(0, BAR_BOX_YAW, 0)
	# Bram in the walkway behind the counter, the player a step off its front
	# (25 October: he stood inside the counter, his back in the shelves)
	var bram_at: Vector3 = e.bar_behind
	var me_at := root.to_global(Vector3(InnRooms.BAR_X + 0.85, 0, 0.35))
	Cine.place(w, "bram", bram_at, me_at)
	# (26 December: the walk down the attic's stairs is over before he's
	# stood here, whoever's still running it: _down_the_stairs)
	w.set_meta("attic_going_down", 0)
	Cine.place(w, "player", e.stairs_foot, me_at)
	var bf = Cine.fig(w, "bram")
	if bf is Figure3D:
		(bf as Figure3D).release(0.0)
	var wiping := [true]
	_wipe(w, root, wiping)
	var cam := root.to_global(Vector3(-0.4, 1.7, 2.1))
	Cine.shot(w, cam, (bram_at + me_at) * 0.5 + Vector3(0, 1.2, 0), 42.0)
	await Cine.fade(w, 0.0, 0.8)
	# (the tests: where he is as the room comes up)
	arrived_off = w.player.global_position.distance_to(e.stairs_foot)
	# (3 December, the critic's 4: the inn's name, the first time the player
	# steps into the taproom, so the wagon named after it in Chapter 1 lands)
	await Cine.caption(w, "The Crooked Lantern", "Bram's inn", 2.4)
	# down the last stair and up to the bar
	arrive_secs = Vector2(w.player.global_position.x - me_at.x, w.player.global_position.z - me_at.z).length() / ARRIVE_PACE
	await Cine.path(w, "player", [me_at], ARRIVE_PACE)
	Cine.look(w, "player", bram_at)
	await Cine.wait(w, 0.3)
	Cine.shot(w, root.to_global(Vector3(-1.55, 1.6, 1.7)), (bram_at + me_at) * 0.5 + Vector3(0, 1.3, 0), 36.0)
	await w.run_steps(TAPROOM, null)
	w.hud.dialogue.close()
	wiping[0] = false
	if bf is Figure3D:
		(bf as Figure3D).look_toward(w.player.global_position, w.cam)
		_back_off_bar(w, bf as Figure3D, "left", (e.bar_top as Vector3).y if e.has("bar_top") else root.global_position.y + 1.13)
	# (2 January 2027, Gary's "yes for 1-7"; the critic's 8: "as he goes for
	# the crate, the coals in the taproom hearth shift by themselves". From
	# the counter the hearth's off the side of the room's picture, and they'd
	# shift for nobody: so the picture goes to it for the moment they do,
	# before the room's his)
	if not Game.flag("p1_fire_eye") and is_instance_valid(fire) and finds_on:
		await _fire_stirs(w, e, fire)
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
	# the crate from the corner: walk to it and take it; or the porridge
	# first, from the bar (2 November, Gary: "should have option to eat the
	# porridge on the side and have character eat if they want"): the bowl
	# glows too, and a tap on it (walking up to the bar) eats it
	controls_on(w)
	w.hud._menu_btn.visible = false
	coach(w).objective("take_crate" if Game.flag("p1_ate") else "crate_or_eat")
	# the wrong way: up the stairs, or through the kitchen's or the back
	# passage's doorway (2 November, Gary: "if player tries to walk through
	# either of the open doors have a message pop up (I need to get these
	# lanterns to the green first)"): with the crate in their arms it's their
	# own thought; before that, Bram
	var stray := func(zone: String) -> void:
		if zone == "stairs":
			Cine.look(w, "bram", w.player.global_position)
			w.hud.dialogue.bark(w._speaker("bram"), w._portrait("bram"), WRONG_WAY)
		elif w.has_meta("p1_crate"):
			w.hud.dialogue.bark(w._speaker("player"), w._portrait("player"), DOORS_LATER)
		else:
			Cine.look(w, "bram", w.player.global_position)
			w.hud.dialogue.bark(w._speaker("bram"), w._portrait("bram"), DOORS_FIRST)
	var eat := [false]
	var bowl_use: Use = null
	var bowl_glow: Node3D = null
	# (2 January 2027) the two things to find on the way to it: the card box on
	# the counter, and the fire, whose coals have just shifted by themselves
	# (_fire_stirs, below)
	var found := [""]
	var finds := {}     # name -> [its Use, its glow]
	if not Game.flag("p1_box_hands") and finds_on:
		var bg := light_up(v, bar_box, Vector3(0, 0.02, 0), 0.26)
		var bu := Use.new()
		bu.name = "BarBoxUse"
		bu.w = w
		bu.target = bar_box
		bu.reach = 1.0
		bu.stand = root.to_global(BAR_BOX_STAND)
		bu.glow = bg
		w.add_child(bu)
		bu.used.connect(func() -> void: found[0] = "box")
		finds["box"] = [bu, bg]
	if not Game.flag("p1_fire_eye") and is_instance_valid(fire) and finds_on:
		var fm := Node3D.new()
		fm.name = "FireMark"
		fire.add_child(fm)
		fm.position = HearthEye.BED[0] + Vector3(-0.08, 0.18, 0.0)
		var fg := light_up(v, fm, Vector3.ZERO, 0.42)
		var fu := Use.new()
		fu.name = "FireUse"
		fu.w = w
		fu.target = fm
		fu.reach = HearthEye.REACH
		fu.stand = root.to_global(HearthEye.STAND)
		fu.glow = fg
		w.add_child(fu)
		fu.used.connect(func() -> void: found[0] = "fire")
		finds["fire"] = [fu, fg, fm]
	var drop := func(which: String) -> void:
		for n in finds.get(which, []):
			if is_instance_valid(n):
				(n as Node).queue_free()
		finds.erase(which)
	if not Game.flag("p1_ate"):
		var bowl: Node3D = e.porridge
		bowl_glow = light_up(v, bowl, Vector3(0, 0.05, 0), 0.3)
		bowl_use = Use.new()
		bowl_use.w = w
		bowl_use.target = bowl
		bowl_use.reach = 1.1
		bowl_use.stand = root.to_global(Vector3(InnRooms.BAR_X + 0.75, 0, 0.55))
		bowl_use.glow = bowl_glow
		w.add_child(bowl_use)
		bowl_use.used.connect(func() -> void: eat[0] = true)
	while true:
		await walk_room(w, e, root.to_global(Vector3(0.2, 2.6, 2.6)), func(p: Vector3) -> bool:
			return eat[0] or found[0] != "" or Vector2(p.x - corner.x, p.z - corner.z).length() < 1.15, "", stray)
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
		if found[0] != "":
			var which: String = found[0]
			found[0] = ""
			drop.call(which)
			if which == "box":
				await _box_hands(w, e, bar_box)
			else:
				await _fire_eye(w, e, fire)
			if not is_instance_valid(w) or not w.is_inside_tree():
				return
			controls_on(w)
			w.hud._menu_btn.visible = false
			coach(w).objective("take_crate" if Game.flag("p1_ate") else "crate_or_eat")
			continue
		if not eat[0]:
			break
		eat[0] = false
		if is_instance_valid(bowl_use):
			bowl_use.queue_free()
		if is_instance_valid(bowl_glow):
			bowl_glow.queue_free()
		await _eat(w, e)
		controls_on(w)
		w.hud._menu_btn.visible = false
		coach(w).objective("take_crate")
	if is_instance_valid(bowl_use):
		bowl_use.queue_free()
	if is_instance_valid(bowl_glow):
		bowl_glow.queue_free()
	# (the crate's in his arms from here: the box and the fire are for a boy
	# with his hands free)
	for which: String in finds.keys():
		drop.call(which)
	await use(w, cr, "take_crate", 0.0, Vector3.INF, 0.55)
	await _take_crate(w, cr, e)
	# (29 December, Gary: "Before leaving the inn it gives no indication you
	# need to click on the door and no mention about the pause/menu button".
	# The menu was a sentence in passing once he'd got to the door, and the
	# door itself was never named. Now the menu first, and nothing else until
	# it's been opened and shut (menu_lesson); then the door, by name, lit up,
	# and a tap on it from anywhere walks him to it.)
	await menu_lesson(w)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	# to the door with it
	controls_on(w)
	coach(w).objective("inn_door")
	var door_in: Vector3 = e.door_in
	var door_glow := light_up(v, e.door as Node3D, DOOR_GLOW, 0.42)
	var door_mark := Node3D.new()
	(e.door as Node3D).add_child(door_mark)
	door_mark.position = DOOR_GLOW
	var door_use := Use.new()
	door_use.name = "InnDoor"
	door_use.w = w
	door_use.target = door_mark
	door_use.wide = 1.0
	door_use.reach = 0.6
	door_use.stand = e.door_stand
	door_use.glow = door_glow
	w.add_child(door_use)
	var at_the_door := [false]
	door_use.used.connect(func() -> void: at_the_door[0] = true)
	# (8 November, Gary: "Door passes through player when it opens before
	# leaving inn": the walk ended anywhere within a stride of the door, and
	# the leaf, hung on the east jamb and opening into the room, swung
	# through them and the crate. The walk ends within a stride of the door
	# or at the stand's circle; they're walked the last step to door_stand,
	# back out of the leaf's swing, and only step off once the leaf is past
	# square to the wall)
	var door_stand: Vector3 = e.door_stand
	await walk_room(w, e, root.to_global(Vector3(-0.6, 2.7, 2.6)), func(p: Vector3) -> bool:
		# (within a stride of the door as before, or near the stand: coming
		# up the room they reach the stand's circle first and walk the last
		# half step on to it. Both are small: the crate's corner is a stride
		# east of the door, and a patch across the door's front ended the
		# walk as they set off from it towards the stairs)
		return at_the_door[0] or Vector2(p.x - door_in.x, p.z - door_in.z).length() < 0.85 \
			or Vector2(p.x - door_stand.x, p.z - door_stand.z).length() < 0.45, "", stray)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	door_use.queue_free()
	for n: Node3D in [door_glow, door_mark]:
		if is_instance_valid(n):
			n.queue_free()
	coach(w).objective("green_crate")
	# at the door: the camera comes round to the door's side of the room as
	# they take the last step to the stand
	w.hud.set_controls_visible(false)
	Cine.move(w, root.to_global(DOOR_CAM), door_stand + Vector3(0, 1.25, 0), 0.8, 44.0)
	if Vector2(w.player.global_position.x - door_stand.x, w.player.global_position.z - door_stand.z).length() > 0.08:
		await Cine.path(w, "player", [door_stand], 1.2)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	Cine.look(w, "player", door_in + Vector3(0, 0, -1.0))
	# out into the morning: the leaf swings open (DOOR_SWING), and they step
	# off once it's past square to the wall (DOOR_STEP_OFF), so they're
	# through the doorway with it open
	var door: Node3D = e.door
	var sw := w.create_tween()
	sw.tween_property(door, "rotation:y", deg_to_rad(100.0), DOOR_SWING).set_trans(Tween.TRANS_SINE)
	Sfx.prop("door_open", -2.0)   # (its latch and hinges: 25 November)
	await Cine.wait(w, DOOR_STEP_OFF)
	Cine.path(w, "player", [e.door_out], 1.4)
	await Cine.wait(w, 0.9)
	await Cine.fade(w, 1.0, 0.7)
	Sfx.prop("door_close", -3.0)   # (shut behind you, in the black: it's shut when the street comes up; 26 November)
	door.rotation.y = 0.0
	# (and the card box off the counter: it's in his apron pocket on the green)
	if is_instance_valid(bar_box):
		bar_box.queue_free()
	e.erase("bar_box")


## Bram's card box on the counter (2 January 2027, Gary's "yes for 1-7"; the
## critic's 7): where its foot is in the room (the counter's top is at 1.13:
## by Bram's elbow, north of where he wipes, his side of the middle) and how
## it's turned; where the player stands to it, and how far his hand gets.
const BAR_BOX_AT := Vector3(InnRooms.BAR_X - 0.06, 1.13, -0.78)
const BAR_BOX_YAW := 0.35
const BAR_BOX_STAND := Vector3(InnRooms.BAR_X + 0.425 + 0.24, 0, -0.78)
## The fire (the critic's 8): where the picture looks at it from as its coals
## shift (the room's own frame).
const FIRE_GLANCE_FROM := Vector3(1.5, 1.35, 1.7)
## (the tests') How often the fire's stirred, the box been reached for and the
## eye been seen, this run; and how far his hand got towards the box (m).
static var fire_stirs := 0
static var box_reaches := 0
static var eyes_seen := 0
## false: neither's there to be found, and the coals don't shift (the tests'
## before).
static var finds_on := true


## The coals shift by themselves, and the picture's on the hearth as they do:
## a settle, a flare, a few sparks, and it's the room again. He looks round at it.
static func _fire_stirs(w: World, e: Dictionary, fire: HearthEye) -> void:
	var root: Node3D = e.root
	var at := fire.to_global(HearthEye.BED[0] + Vector3(0, 0.12, 0))
	# (a cut, as the room's own picture has always cut in here. Glided round to
	# it, the picture stayed on Bram for the moment his hand leaves the rag,
	# which isn't a thing to watch: the bot's day at sixty frames a second)
	Cine.shot(w, root.to_global(FIRE_GLANCE_FROM), at, 40.0)
	await Cine.wait(w, 0.45)
	if not is_instance_valid(w) or not w.is_inside_tree() or not is_instance_valid(fire):
		return
	fire.stir()
	fire_stirs += 1
	PlayRecord.note("seen", "", "The picture goes to the taproom's hearth: the coals shift by themselves, a flare, a few sparks. (Then the fire is lit to tap.)")
	Cine.look(w, "player", at)
	await Cine.wait(w, 1.25)


## He reaches for the box; one word from Bram, and his hand comes back. The
## word's said again on the green, when the box is held out to him
## (Ashford._corin_morning, "p1_box_hands").
static func _box_hands(w: World, e: Dictionary, box: Node3D) -> void:
	var root: Node3D = e.root
	var pf = w.player_doll
	w.busy = true
	w.cine = true
	w.hud.set_controls_visible(false)
	coach(w).objective("")
	var stand := root.to_global(BAR_BOX_STAND)
	# (Bram's eye on him from the moment he heads for it, and only his eye: his
	# head turns, not the rest of him. Turned round behind the counter, a hand of
	# his swung through it for a moment: the bot's body watch, 2 January)
	var bf = Cine.fig(w, "bram")
	if bf is Figure3D:
		(bf as Figure3D).eyes_on(stand + Vector3(0, 1.55, 0))
	if Vector2(w.player.global_position.x - stand.x, w.player.global_position.z - stand.z).length() > 0.1:
		await Cine.path(w, "player", [stand], 1.0)
	if not is_instance_valid(w) or not w.is_inside_tree() or not is_instance_valid(box):
		return
	var at_box: Vector3 = box.global_position
	Cine.look(w, "player", at_box)
	# from the room's south side: his back and shoulder near, the box on the
	# oak beyond his hand, Bram behind it
	Cine.move(w, root.to_global(Vector3(InnRooms.BAR_X + 1.75, 1.55, 0.55)), root.to_global(Vector3(InnRooms.BAR_X + 0.05, 1.2, -0.6)), 0.8, 38.0)
	await Cine.wait(w, 0.5)
	await w.run_steps(BOX_THOUGHT, null)
	w.hud.dialogue.close()
	# his hand up by his ribs, and out over the counter's edge towards it (up
	# first: straight from his side it'd come up through the oak, as it did to
	# the spoon, 28 December); it never gets there
	var mark: Node3D = null
	if pf is Figure3D and e.has("bar_top"):
		var me := pf as Figure3D
		var high := me.to_own(Vector3(0, (e.bar_top as Vector3).y + 0.14, 0)).y
		mark = me.carry(Node3D.new(), Vector3(-0.25, high, 0.08))
		me._reach("right", mark, 0.35)
		await Cine.wait(w, 0.38)
		var out := w.create_tween()
		out.tween_property(mark, "position", Vector3(-0.17, high, 0.36), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await Cine.wait(w, 0.42)
	else:
		await Cine.wait(w, 0.6)
	box_reaches += 1
	PlayRecord.note("seen", "", "His hand goes out over the counter towards Bram's card box.")
	await w.run_steps(BOX_HANDS, null)
	w.hud.dialogue.close()
	# ... and back, a deal quicker than it went out
	if mark != null and is_instance_valid(mark) and pf is Figure3D:
		var me2 := pf as Figure3D
		var back := w.create_tween()
		# (quick, but a hand that starts from still: set off at full speed it was
		# a jerk at sixty frames a second, the bot's day_60)
		back.tween_property(mark, "position", Vector3(-0.25, mark.position.y, 0.08), 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await back.finished
		if is_instance_valid(me2):
			me2._reach("right", null, 0.35)
		await Cine.wait(w, 0.4)
		if is_instance_valid(mark):
			mark.queue_free()
	Game.set_flag("p1_box_hands")
	PlayRecord.note("seen", "", "His hand comes back.")
	if bf is Figure3D and is_instance_valid(bf):
		(bf as Figure3D).eyes_on(null)
	Cine.move(w, root.to_global(Vector3(0.2, 2.6, 2.6)), w.player.global_position + Vector3(0, 1.0, 0), 0.7, 50.0)


## He goes and looks in the fire, and something in it looks back: one eye in
## the coals opens, finds him, and shuts. Nobody says what it is until Bram
## gives it him after the duel ("twenty years asleep in my fire";
## Ashford._after_the_duel, "p1_fire_eye").
static func _fire_eye(w: World, e: Dictionary, fire: HearthEye) -> void:
	var root: Node3D = e.root
	w.busy = true
	w.cine = true
	w.hud.set_controls_visible(false)
	coach(w).objective("")
	var stand := root.to_global(HearthEye.STAND)
	if Vector2(w.player.global_position.x - stand.x, w.player.global_position.z - stand.z).length() > 0.1:
		await Cine.path(w, "player", [stand], 1.0)
	if not is_instance_valid(w) or not w.is_inside_tree() or not is_instance_valid(fire):
		return
	Cine.look(w, "player", fire.head())
	await Cine.wait(w, 0.3)
	# down in the coals with it, from the room's side
	Cine.move(w, root.to_global(HearthEye.SHOT_FROM), fire.head(), 1.0, HearthEye.SHOT_FOV)
	await Cine.wait(w, 1.7)
	await fire.open(w.player.global_position + Vector3(0, 1.5, 0))
	eyes_seen += 1
	PlayRecord.note("seen", "", "He's gone to the fire and looked in. Close on the coals: something dark lying in them, and one gold eye opens, finds him, and shuts.")
	await Cine.wait(w, 1.15)
	await fire.shut()
	await Cine.wait(w, 0.7)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	Game.set_flag("p1_fire_eye")
	Cine.move(w, root.to_global(Vector3(1.3, 1.75, 2.3)), w.player.global_position + Vector3(0.4, 1.15, -0.1), 0.7, 44.0)
	await Cine.wait(w, 0.55)
	await w.run_steps(FIRE_THOUGHT, null)
	w.hud.dialogue.close()
	Cine.move(w, root.to_global(Vector3(0.2, 2.6, 2.6)), w.player.global_position + Vector3(0, 1.0, 0), 0.7, 50.0)


## The menu, taught by using it (29 December, Gary: "no mention about the
## pause/menu button"; and his rule for every lesson: done before the next
## appears, and nothing else can be done meanwhile). The button at the top
## right is lit, the objective says how to press it on this device, and it
## waits until the menu's been opened and shut again; then what it's for, once.
## `menu_lessons`: how many have been finished (the tests').
static var menu_lessons := 0
static func menu_lesson(w: World) -> void:
	if Game.flag("p1_menu_shown"):
		return
	await w.notes_now()
	w.busy = true
	w.cine = true      # (his, but not to walk with yet)
	w.hud.dialogue.close()
	controls_on(w)
	w.hud._menu_btn.visible = true
	w.hud.way.shown = false
	coach(w).objective("open_menu")
	coach(w).light("menu")
	while is_instance_valid(w) and w.is_inside_tree() and not w.hud.menu_open():
		await w.get_tree().process_frame
	while is_instance_valid(w) and w.is_inside_tree() and w.hud.menu_open():
		await w.get_tree().process_frame
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	coach(w).light("")
	coach(w).objective("")
	Game.set_flag("p1_menu_shown")
	menu_lessons += 1
	await w.run_steps(MENU_DONE, null)
	w.hud.dialogue.close()


## Where the door's glow sits on its leaf (the hinge's own space): the latch.
const DOOR_GLOW := Vector3(-0.62, 1.05, 0.06)
## The camera for the menu at the door and the way out (the room's frame):
## on the door's side of the table, the player at the stand and the door
## beyond them, the leaf swinging in towards it.
const DOOR_CAM := Vector3(0.1, 1.72, 0.25)
## The front door's swing (s), and how long after it starts they step off
## for the doorway (the leaf is square to the wall at 0.5 and clear of
## their way; they reach the doorway over a second later).
const DOOR_SWING := 0.7
const DOOR_STEP_OFF := 0.55


## Breakfast at the bar (2 November, Gary: "have character eat if they
## want"): the player walks up to the bar in front of the bowl, takes the
## spoon in their right hand, and eats, the spoon going from the bowl to
## their mouth and back a few times; the bowl's empty after ("Eat every
## crumb"), and Bram says so. The camera watches from along the bar.
## A turn from one way to another by way of a third.
static func _two_turns(a: Vector3, m: Vector3, b: Vector3, k: float) -> Vector3:
	return a.slerp(m, k).slerp(m.slerp(b, k), k)


static func _eat(w: World, e: Dictionary) -> void:
	var root: Node3D = e.root
	var bowl: Node3D = e.porridge
	var pf = w.player_doll
	w.busy = true
	w.cine = true
	w.hud.set_controls_visible(false)
	coach(w).objective("")
	# (up to the counter's edge, the bowl within the arm's reach: EAT_STAND
	# from it, 9 November; a step further off, 0.24, his arm was straight
	# reaching for it)
	var stand := root.to_global(Vector3(InnRooms.BAR_X + 0.425 + EAT_STAND, 0, 0.55))
	if w.player.global_position.distance_to(stand) > 0.1:
		await Cine.path(w, "player", [stand], 1.0)
	var at_bowl: Vector3 = bowl.global_position
	Cine.look(w, "player", at_bowl)
	# from over the counter's north end, his face and the spoon coming up
	# to it in three-quarter, the bowl below (8 November: from the room's
	# north side the shot had his back and the hand at the back of his head,
	# so the eating couldn't be seen; the raised flap at the counter's south
	# end fills a shot from the south)
	Cine.move(w, root.to_global(Vector3(InnRooms.BAR_X - 0.3, 1.52, -0.75)), root.to_global(Vector3(InnRooms.BAR_X + 0.6, 1.4, 0.55)), 0.8, 36.0)
	if pf is Figure3D and e.has("bar_top"):
		# (his hand up by his ribs first, then out to the spoon: straight from his
		# side it came up through the counter's edge. 28 December)
		var up_f := pf as Figure3D
		var up_pt := up_f.carry(Node3D.new(), Vector3(-0.27, up_f.to_own(Vector3(0, (e.bar_top as Vector3).y + 0.12, 0)).y, 0.06))
		up_f._reach("right", up_pt, 0.38)
		w.get_tree().create_timer(3.0, false).timeout.connect(up_pt.queue_free)
	await Cine.wait(w, 0.45)
	if pf is Figure3D:
		var me := pf as Figure3D
		# (4 November, Gary: "when the player eats the porridge his arm goes
		# through himself": the palm was sent to the mouth itself, with the
		# spoon hanging off it, and the elbow's usual hint, out and back,
		# folded the arm back past the shoulder so the forearm came forward
		# through the chest: the elbow is kept down in front of the ribs, and
		# the targets are in his own frame, so they go with him.
		# 8 November, Gary: "When eating the porridge the spoon doesn't go
		# all the way to the mouth": the spoon is held by its handle's end in
		# the fist (SpoonHold, in the skeleton's own pass) and points from
		# there at where its bowl end is wanted, the lips read off the model
		# each frame (mouth_of); the fist as drawn is read back and the arm's
		# target corrected by what it fell short.
		# 9 November, Gary: "When eating porridge hand moves in an unnatural
		# way": the spoon came up from under the chin standing almost upright
		# (SPOON_UP 118 degrees: the fist under the chin, the bowl end poked up
		# at the lips like a lolly stick), in 0.42 s; the palm was turned from
		# down to in-and-up whatever the forearm was doing, so the wrist bent
		# back and twisted; and the correction for the fist's shortfall was
		# learnt only at the two ends, 60% a frame, so the hand lurched at the
		# top of each rise as it caught up. Now it goes as a spoonful does:
		# the spoon dips into the oats and drags a little through them
		# (SPOON_SCOOP), lifts straight up off the bowl, and comes up in an
		# arc to the mouth, carried near level and coming in at the lips from
		# in front and to his right (SPOON_DIR_MOUTH: the fist out at the side
		# of the chin, the elbow lifting out, SPOON_ELBOW_*), the lips take it
		# (in a little, the bowl end tipping up, SPOON_TAKE), and it goes
		# back down the way it came; over 2.3 s a mouthful (SPOON_SECS). The
		# fist is always turned square to the forearm round the handle (the
		# hammer grip a hand modelled as a loose fist has: a straight wrist,
		# the spoon out past the thumb), and the shortfall is corrected every
		# frame against what was asked the frame before, a third of it a
		# frame, so the hand never jumps. tests/eat_probe.gd measures the
		# wrist and the elbow and the hand's speed frame to frame.
		# (27 December: in his fingers and thumb, the way a spoon's held, all the
		# way: Figure3D.pinch, SPOON_HELD. It had hung behind the back of an
		# open hand; the bot's watch on things found his thumb in the porridge.
		# The spoon goes where it's going, and his hand goes with it.)
		var spoon: Node3D = bowl.get_node_or_null("Spoon")
		var in_bowl := me.to_own(at_bowl + Vector3(0, SPOON_IN_BOWL, 0))
		var over_bowl := in_bowl + Vector3(0, SPOON_OVER_BOWL, 0)
		var dir_bowl := SPOON_DIR_BOWL.normalized()
		var dir_mouth := SPOON_DIR_MOUTH.normalized()
		# where the spoon is wanted (his own frame): its bowl end, which way
		# it points (from the handle to the bowl), how far up the arm is (0 at
		# the bowl, 1 at the mouth: the elbow)
		var st := {"end": over_bowl, "dir": dir_bowl, "k": 0.0, "up": Vector3.UP}
		# first to the spoon where it lies on the bowl's rim, its handle's end
		# lifted in the fist and its bowl end left where it is
		var rest_end := Vector3.ZERO
		var rest_dir := Vector3.ZERO
		if spoon != null:
			var s_bowl := me.to_own(spoon.to_global(Vector3(0, 0, SPOON_LEN * 0.5)))
			var s_handle := me.to_own(spoon.to_global(Vector3(0, 0, -SPOON_LEN * 0.5)))
			rest_end = s_bowl
			rest_dir = (s_bowl - s_handle).normalized()
			st.end = s_bowl
			st.dir = rest_dir
			st.up = me.to_own(spoon.to_global(Vector3.UP)) - me.to_own(spoon.global_position)
			var sp := float(SPOON_HELD[0])
			var face := Vector3(-sin(sp), cos(sp), 0.0)
			var over := Vector3(0, 0, 1).cross(face) * cos(SPOON_HELD[1]) + Vector3(0, 0, 1) * sin(SPOON_HELD[1])
			me.pinch("right", spoon, Vector3(0, 0, -SPOON_LEN * 0.5 + float(SPOON_HELD[3])), over, face, 0.8 * eat_pace(), SPOON_HELD[2], 0.009)
		me.elbow("right", SPOON_ELBOW_BOWL + Vector3(0, me._shoulder, 0), 0.7)
		# (his lips, as they're drawn: last in the skeleton's list)
		var hold := SpoonHold.new()
		hold.name = "SpoonHold"
		hold.fig = me
		me._skel.add_child(hold)
		me._skel.move_child(hold, -1)
		# his eyes on the bowl: the head dips to it (Figure3D.eyes_on, as far
		# as a head dips), and so meets the spoon as it comes up
		me.eyes_on(at_bowl)
		var feeding := [true]
		var held := [false]
		# (18 November, Gary: "Can we make the players mouth move when they are
		# eating the porridge". His mouth opens for the spoon as it comes up
		# (from JAW_OPEN_FROM of the way), closes on it at the lips
		# (JAW_ON_SPOON), and chews, shut and a little open and shut
		# (JAW_CHEW, JAW_CHEW_HZ a second), while the spoon goes down for the
		# next; after the last, a few more and a swallow. Figure3D.jaw: the
		# hero's own skin has a jaw to move; `mouthfuls` and `jaw_most` are
		# the tests'.)
		var mouth := {"mode": "shut", "t": 0.0}
		me.jaw(0.0, MOUTH.get(me._model_name, MOUTH_DEFAULT))
		var apply := func() -> void:
			if not is_instance_valid(spoon):
				return
			var o := me.to_world(Vector3.ZERO)
			var d := (me.to_world((st.dir as Vector3).normalized()) - o).normalized()
			var up := me.to_world(st.up) - o
			up = (up - d * up.dot(d)).normalized()
			spoon.global_transform = Transform3D(Basis(up.cross(d), up, d).orthonormalized(), me.to_world(st.end) - d * SPOON_LEN * 0.5)
			hold.tip = me.to_world(st.end)
			var pole := me._pivot.get_node_or_null("RightElbow") as Node3D
			if pole != null and held[0]:
				pole.position = SPOON_ELBOW_BOWL.lerp(SPOON_ELBOW_MOUTH, float(st.k)) + Vector3(0, me._shoulder, 0)
		# (as each frame starts, before his arm's worked out for it)
		var drive := func() -> void:
			while feeding[0] and is_instance_valid(me) and is_instance_valid(w):
				await w.get_tree().process_frame
				if not feeding[0] or not is_instance_valid(hold):
					break
				if held[0]:
					apply.call()
		# (the chewing: its own, so it goes on after the spoon's put down)
		var chew := func() -> void:
			while is_instance_valid(me) and is_instance_valid(w) and String(mouth.mode) != "done":
				await w.get_tree().process_frame
				if String(mouth.mode) == "chew" and is_instance_valid(me):
					mouth.t = float(mouth.t) + w.get_process_delta_time()
					me.jaw(JAW_CHEW * (0.5 - 0.5 * cos(float(mouth.t) * TAU * JAW_CHEW_HZ)))
		chew.call()
		drive.call()
		await Cine.wait(w, 0.82 * eat_pace())
		held[0] = true
		# the bowl end over the bowl, the spoon turned down into it
		var up0: Vector3 = st.up
		var to_bowl := func(from_end: Vector3, from_dir: Vector3, secs: float) -> void:
			var tw := w.create_tween()
			tw.tween_method(func(u: float) -> void:
				var ez := smoothstep(0.0, 1.0, u)
				st.end = from_end.lerp(over_bowl, ez) + Vector3(0, sin(ez * PI) * 0.04, 0)
				st.dir = from_dir.slerp(dir_bowl, ez)
				st.up = up0.lerp(Vector3.UP, ez)
				st.k = 0.0, 0.0, 1.0, secs)
			await tw.finished
		await to_bowl.call(st.end, st.dir, 0.45 * eat_pace())
		for mouthful in 3:
			# into the oats and through them towards him, and up off the bowl
			var sc := w.create_tween()
			var dip := in_bowl + Vector3(0, -SPOON_SCOOP.y, SPOON_SCOOP.z * 0.3)
			var drag := in_bowl + Vector3(0, 0.004, -SPOON_SCOOP.z)
			var clear := drag + Vector3(0, SPOON_OVER_BOWL, 0)
			sc.tween_method(func(u: float) -> void:
				st.end = over_bowl.lerp(dip, smoothstep(0.0, 1.0, u)), 0.0, 1.0, SPOON_SECS[0] * 0.35)
			sc.tween_method(func(u: float) -> void:
				st.end = dip.lerp(drag, smoothstep(0.0, 1.0, u)), 0.0, 1.0, SPOON_SECS[0] * 0.35)
			sc.tween_method(func(u: float) -> void:
				st.end = drag.lerp(clear, smoothstep(0.0, 1.0, u)), 0.0, 1.0, SPOON_SECS[0] * 0.3)
			await sc.finished
			# up in an arc to the lips: straight up off the bowl first, coming
			# in to the mouth from in front and to his right, carried level
			var up := w.create_tween()
			up.tween_method(func(u: float) -> void:
				var ez := smoothstep(0.0, 1.0, u)
				var m: Vector3 = mouth_end(me, hold)
				st.end = _bezier(clear, clear + SPOON_ARC_UP, m + SPOON_ARC_IN, m, ez)
				st.dir = _two_turns(dir_bowl, SPOON_DIR_WAY.normalized(), dir_mouth, smoothstep(SPOON_TURNS.x, SPOON_TURNS.y, u))
				st.k = ez
				# (his mouth opens for it as it comes)
				if u >= JAW_OPEN_FROM:
					mouth.mode = "open"
					me.jaw(smoothstep(JAW_OPEN_FROM, 0.95, u))
					jaw_most = maxf(jaw_most, me.jaw_now()), 0.0, 1.0, SPOON_SECS[1])
			await up.finished
			# the lips take it: in a little, the bowl end tipping up, and out
			var take := w.create_tween()
			take.tween_method(func(u: float) -> void:
				var m: Vector3 = mouth_end(me, hold)
				var a := sin(u * PI)
				st.end = m + dir_mouth * SPOON_TAKE.x * a - dir_mouth * SPOON_TAKE.y * smoothstep(0.55, 1.0, u)
				st.dir = dir_mouth.rotated(dir_mouth.cross(Vector3.UP).normalized(), deg_to_rad(SPOON_TAKE.z) * smoothstep(0.2, 0.7, u))
				st.k = 1.0
				# (and closes on the spoon)
				me.jaw(lerpf(1.0, JAW_ON_SPOON, smoothstep(0.1, 0.5, u))), 0.0, 1.0, SPOON_SECS[2])
			await take.finished
			# (chewing, from shut, while the spoon goes down for the next)
			mouthfuls += 1
			var shut := w.create_tween()
			shut.tween_method(func(v: float) -> void: me.jaw(v), JAW_ON_SPOON, 0.0, 0.12)
			shut.tween_callback(func() -> void:
				mouth.t = 0.0
				mouth.mode = "chew")
			# and back down the way it came, to over the bowl
			var from_end: Vector3 = st.end
			var from_dir: Vector3 = st.dir
			var down := w.create_tween()
			down.tween_method(func(u: float) -> void:
				var ez := smoothstep(0.0, 1.0, u)
				st.end = _bezier(from_end, from_end + SPOON_ARC_IN, over_bowl + SPOON_ARC_UP, over_bowl, ez)
				st.dir = _two_turns(from_dir, SPOON_DIR_WAY.normalized(), dir_bowl, 1.0 - smoothstep(SPOON_TURNS.x, SPOON_TURNS.y, 1.0 - u))
				st.k = 1.0 - ez, 0.0, 1.0, SPOON_SECS[3])
			await down.finished
			await Cine.wait(w, SPOON_SECS[4])
		# the spoon back on the bowl's rim where it was, and let go
		if spoon != null:
			var from_end: Vector3 = st.end
			var from_dir: Vector3 = st.dir
			var back := w.create_tween()
			back.tween_method(func(u: float) -> void:
				var ez := smoothstep(0.0, 1.0, u)
				st.end = from_end.lerp(rest_end, ez) + Vector3(0, sin(ez * PI) * 0.03, 0)
				st.up = Vector3.UP.lerp(up0, ez)
				st.dir = from_dir.slerp(rest_dir, ez), 0.0, 1.0, 0.5 * eat_pace())
			await back.finished
			await Cine.wait(w, 0.1)
		feeding[0] = false
		hold.queue_free()
		var oats: Node3D = bowl.get_node_or_null("Oats")
		if oats != null:
			oats.visible = false
		# (and nothing left to steam)
		var steam := bowl.get_node_or_null("Steam") as GPUParticles3D
		if steam != null:
			steam.emitting = false
		if spoon != null:
			_spoon_stands(spoon)
		me.eyes_on(null)
		me.unpinch("right", 0.5)
		me.elbow("right", Vector3.INF, 0.5)
		await Cine.wait(w, 0.4)
		# (the last of it chewed as his hand comes away, and swallowed)
		if me.jaw_now() > 0.0 or String(mouth.mode) == "chew":
			await Cine.wait(w, maxf(0.0, JAW_LAST_CHEWS - 0.4))
			mouth.mode = "shut"
			var swallow := w.create_tween()
			swallow.tween_method(func(v: float) -> void: me.jaw(v), me.jaw_now(), 0.0, 0.15)
			await swallow.finished
		mouth.mode = "done"
		me.jaw(0.0)
	else:
		await Cine.wait(w, 1.5)
	Game.set_flag("p1_ate")
	Cine.look(w, "bram", w.player.global_position)
	await w.run_steps(ATE, null)
	w.hud.dialogue.close()
	Cine.move(w, root.to_global(Vector3(0.2, 2.6, 2.6)), w.player.global_position + Vector3(0, 1.0, 0), 0.7, 50.0)


## Where the bowl sits, from the counter's front edge to its middle (m), and
## where the player stands to eat, from the edge to their middle.
const BOWL_IN := 0.15
const EAT_STAND := 0.16
## Bram, once the bowl's empty.
const ATE := [{"who": "bram", "say": "That's more like it. Now the crate.", "feel": "warm"}]
## The spoon: a stick of a spoon SPOON_LEN long, held near its handle's end
## between his thumb and his first fingers, one hold from the bowl to his lips
## (Figure3D.pinch): how far round the handle the thumb is from its top and how
## far along it the fingers slant (radians), the hand's lean, and how far up from
## the handle's end (m). Searched for at the bowl, half way and at the lips: his
## wrist, his forearm and his elbow easy at all three, his fingers on it.
const SPOON_HELD := [-1.796, 0.793, 0.856, 0.07]
const SPOON_LEN := 0.16
## Stood in the porridge, leant over the rim to his right and back to him, its
## handle up where a hand can have it (27 December: it lay flat across the bowl,
## and to pick it up his fingers went through the oats). The bowl's own frame:
## the way it points down into it.
const SPOON_STANDS := Vector3(-0.36, -0.83, 0.42)


static func _spoon_stands(spoon: Node3D) -> void:
	var d := SPOON_STANDS.normalized()
	var up := (Vector3.UP - d * d.y).normalized()
	spoon.transform = Transform3D(Basis(up.cross(d), up, d).orthonormalized(), Vector3(0, 0.05, 0) - d * SPOON_LEN * 0.5)


## The spoon's bowl end in the porridge: this far up from the bowl's base at
## its middle (the oats' top is 0.06 up); over the bowl between mouthfuls,
## this much higher.
const SPOON_IN_BOWL := 0.055
const SPOON_OVER_BOWL := 0.035
## Which way the spoon points (handle to bowl end; his own frame: x to his
## left, y up, z ahead): in the bowl, down into it from the fist over it on
## his right; at the lips, near level, coming in from in front and to his
## right (9 November: it was near upright, the fist under the chin).
const SPOON_DIR_BOWL := Vector3(0.18, -0.85, 0.45)
const SPOON_DIR_MOUTH := Vector3(0.55, 0.12, -0.83)
## The scoop: how deep the bowl end goes into the oats (y) and how far it's
## drawn through them towards him (z), m.
const SPOON_SCOOP := Vector3(0.0, 0.012, 0.035)
## The way up: straight up off the bowl this far before it turns towards the
## mouth, and coming in to the lips from this far in front, to his right and
## below (his own frame); the same arc back down.
const SPOON_ARC_UP := Vector3(0.0, 0.092, -0.157)
const SPOON_ARC_IN := Vector3(0.006, -0.007, 0.048)
## ... and turned by way of level across him, over this much of the way. (27
## December: up and then in, turning end over end, his arm went out straight in
## front of him half way with his hand bent back on it. In towards him as it
## rises, his elbow's never less than 80 degrees bent: tests/eat_probe.gd.)
const SPOON_DIR_WAY := Vector3(0.855, -0.071, 0.5)
const SPOON_TURNS := Vector2(0.05, 1.0)
## At the lips: in this far along the spoon (x), back out this far as they
## let it go (y), the bowl end tipping up this many degrees (z).
const SPOON_TAKE := Vector3(0.012, 0.03, 11.0)
## A mouthful's parts (s): the scoop, the way up, at the lips, the way down,
## the pause over the bowl.
## (22 December, Gary: "Eating porridge make it a little bit faster". A
## mouthful was 2.68 s, [0.5, 0.8, 0.55, 0.65, 0.18], and the three of them
## with the spoon taken up and put down just under eleven seconds. A fifth
## quicker now, every part alike so it's the same movement: 2.14 s a
## mouthful. `eat_slow` true: as it was, the tests' before.)
const SPOON_SECS_WAS := [0.5, 0.8, 0.55, 0.65, 0.18]
const EAT_QUICKER := 0.8
static var eat_slow := false
static var SPOON_SECS: Array:
	get:
		if eat_slow:
			return SPOON_SECS_WAS
		return SPOON_SECS_WAS.map(func(x: float) -> float: return x * EAT_QUICKER)
## His mouth through a mouthful (18 November; Figure3D.jaw, 0 shut to 1 open):
## it opens from this share of the spoon's way up, is this far open closed on
## the spoon, chews this far open this many times a second, and for this
## long after the spoon's back on the bowl's rim (s).
const JAW_OPEN_FROM := 0.5
const JAW_ON_SPOON := 0.22
const JAW_CHEW := 0.5
const JAW_CHEW_HZ := 2.3
const JAW_LAST_CHEWS := 0.85
## How long the eating's own moves take, of what they did (the spoon taken
## up, turned to the bowl and put back on its rim go at the mouthfuls' pace).
static func eat_pace() -> float:
	return 1.0 if eat_slow else EAT_QUICKER


## What the tests read: how many mouthfuls his lips closed on, and the
## widest his mouth opened (0..1).
static var mouthfuls := 0
static var jaw_most := 0.0
## Where the right elbow bends towards (his own frame, from the shoulders'
## height): out at his side over the bowl, down as the spoon comes up.
const SPOON_ELBOW_BOWL := Vector3(-0.479, -0.236, 0.113)
const SPOON_ELBOW_MOUTH := Vector3(-0.306, -0.497, 0.019)


## Where the spoon's bowl end is wanted at the mouth (his own frame): the lips
## as drawn (read in the hold's pass, after the head's own turn and dip) and
## SPOON_AT_MOUTH off them.
static func mouth_end(me: Figure3D, hold: SpoonHold) -> Vector3:
	return me.to_own(hold.mouth if hold != null and hold.mouth != Vector3.INF else mouth_of(me)) + SPOON_AT_MOUTH
## Where the spoon's bowl end stops at each mouthful, from the lips (his own
## frame: a little to his right, just under and in front of them).
const SPOON_AT_MOUTH := Vector3(-0.01, -0.012, 0.02)


## A cubic Bezier from a to d, by b and c, at t.
static func _bezier(a: Vector3, b: Vector3, c: Vector3, d: Vector3, t: float) -> Vector3:
	var u := 1.0 - t
	return a * (u * u * u) + b * (3.0 * u * u * t) + c * (3.0 * u * t * t) + d * (t * t * t)


## His lips as they're drawn this frame, for the spoon to go to (a modifier at
## the end of the skeleton's list, after the head's own turn and dip); `tip` is
## where the spoon's bowl end was put, for the tests.
class SpoonHold:
	extends SkeletonModifier3D
	var fig: Figure3D
	var tip := Vector3.INF
	var mouth := Vector3.INF

	func _process_modification_with_delta(_delta: float) -> void:
		if is_instance_valid(fig) and fig._skel != null:
			mouth = AshfordP1.mouth_of(fig)
## Where the lips are on each model, from the Head bone in the bone's own
## frame (m): tests/mouth_find.gd profiles the face off the mesh (Player A's:
## the chin's front 0 to 3 cm over the bone, the lips at 4 to 5, the nose's
## tip at 6 to 7, 19 cm ahead; checked against a still of his face with
## the point marked). The default is Player A's, which every look plays in
## the game (DollArt.player_look).
## (26 November: Player A's Smart Mesh head has its Head bone 6.6 cm higher,
## at the base of the skull: his lips meet 3.4 cm under it, 12 cm ahead.)
const MOUTH := {"player_a": Vector3(0.0, -0.026, 0.121)}
const MOUTH_DEFAULT := Vector3(0.0, -0.026, 0.121)


## The mouth, in the world, on the pose as it stands now: the Head bone's
## pose (as drawn, read inside the skeleton's pass; the clip's, read from a
## scene) and the model's MOUTH offset.
static func mouth_of(f: Figure3D) -> Vector3:
	var sk: Skeleton3D = f._skel
	var hb := sk.find_bone("Head") if sk != null else -1
	if hb < 0:
		return f.global_position + Vector3(0, f._top + 0.05, 0)
	var off: Vector3 = MOUTH.get(f._model_name, MOUTH_DEFAULT)
	return sk.global_transform * (sk.get_bone_global_pose(hb) * off)


## Bram's rag going over the counter until `state[0]` goes false (v7:
## "rubbing a rag over an oak surface that doesn't need cleaning"). His
## right hand, in front of his right shoulder on the near part of the
## counter top (WIPE_AT, in his own frame: x to his left, y up, z ahead):
## until 28 October it worked half a metre ahead of him and well to his
## left, out of the right arm's reach, so the arm ran across his chest,
## twisted, and the hand fell short through the counter's edge (Gary:
## "Bram's arm twists in a weird way and still passes through his body and
## his hand passed through the bar"). Since 29 October (Gary: "Bram isn't
## rubbing the counter he is waving his hand above it his hand needs to be
## a bit lower and he needs a cloth in his hand") the hand is down on a rag
## that lies on the counter and goes where the hand goes (_rag: a striped
## linen cloth wadded up under the palm, its ends out flat on the oak), in
## long strokes from side to side rather than little circles; the counter is solid to his hands
## (Figure3D.hands_off, InnRooms.eve's hand_solids), so the other hand,
## talking, stops on it too. WIPE_AT's height is the palm's on the rag's
## wad (the counter's top is at 1.13, the wad RAG_WAD over it), the fingers
## curled round it as a hand gripping a cloth.
const WIPE_AT := Vector3(-0.2, 1.195, 0.3)
## How high the rag's wad stands in the middle, under the palm (m).
const RAG_WAD := 0.04
## How high the middle of his palm is held over the oak (m): down in the
## wad, the cloth gathered up into his hand.
const RAG_PALM := 0.034
## The stroke: how far to each side of WIPE_AT and how far in and out (m),
## and how fast (radians a second).
const WIPE_SWEEP := Vector2(0.1, 0.035)
const WIPE_RATE := 2.0
## The rag held where it is, his hand on it (16 December: "Was it.", and the
## rag stops; the scenes "rag_stops" and "rag_goes_on").
static var rag_still := false
## (22 December) false: the wiping as it was (the tests' before).
static var wipe_fixed := true


static func _wipe(w: World, root: Node3D, state: Array) -> void:
	var f = Cine.fig(w, "bram")
	if not (f is Figure3D):
		return
	await wipe(w, f as Figure3D, InnRooms.eve(village(w)), root, state)


## A hand that's out over the bar drawn back off it before it drops to his side
## (28 December: left to the clip it went down through the wood).
static func _back_off_bar(w: World, f: Figure3D, side: String, top: float) -> void:
	var hand := f.bone_pos(side.capitalize() + "Hand")
	if hand.y < top - 0.02:
		return
	var m := f.carry(Node3D.new(), f.to_own(hand))
	f._reach(side, m, 0.05)
	var back := Vector3(0.3 if side == "left" else -0.3, f.to_own(Vector3(hand.x, top + 0.07, hand.z)).y, 0.0)
	var tw := w.create_tween()
	tw.tween_property(m, "position", back, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	if is_instance_valid(f):
		f._reach(side, null, 0.35)
	await w.get_tree().create_timer(0.4, false).timeout
	if is_instance_valid(m):
		m.queue_free()


## The wiping itself, for `fig` behind the taproom's counter (`e`: the
## room, InnRooms.eve; `host`: whatever its tweens and clock are taken from,
## the world in the game), until state[0] is false. (22 December: apart from
## _wipe so a test can have him wipe the counter with no village round it,
## tests/wipe_probe.)
static func wipe(w: Node, fig: Figure3D, e: Dictionary, root: Node3D, state: Array) -> void:
	fig.hands_off(e.get("hand_solids", []))
	var top: float = (e.bar_top as Vector3).y if e.has("bar_top") else root.global_position.y + 1.13
	var rag: Node3D = e.get("rag", null)
	if rag == null or not is_instance_valid(rag):
		rag = _rag()
		root.add_child(rag)
		e["rag"] = rag
	var hand := Node3D.new()
	hand.name = "RagHand"
	w.add_child(hand)
	var place := func(t: float) -> void:
		var off := Vector3(WIPE_SWEEP.x * sin(t * WIPE_RATE), 0.0, WIPE_SWEEP.y * sin(t * WIPE_RATE * 2.0) + 0.01 * sin(t * 0.6))
		var at := fig.to_world(WIPE_AT + off)
		hand.global_position = at
		# the rag's wad under the palm where it was last drawn (the reach
		# and the press put it near `at`, not on it), turned the way the
		# hand points, from the shoulder
		var pal: Vector3 = fig.palm_seen.get("right", at)
		if pal.distance_to(at) > 0.25:
			pal = at   # (not drawn there yet)
		var sh := fig.to_world(Vector3(-0.18, 0.0, -0.05))
		var way := Vector3(pal.x - sh.x, 0.0, pal.z - sh.z)
		way = way.normalized() if way.length() > 0.01 else fig.facing()
		rag.global_position = Vector3(pal.x, top + 0.001, pal.z) + way * 0.015
		rag.rotation = Vector3(0.0, atan2(way.x, way.z) + 0.12 * sin(t * WIPE_RATE), 0.0)
	place.call(0.0)
	# (22 December, Gary: "Bram's arm changes as he's wiping counter in the
	# inn": every time he spoke, his talking clip took that arm up to gesture
	# under the reach, and his forearm went half a turn round and back; the
	# arm on the rag is kept out of his clips while it's there, Figure3D.steady)
	if wipe_fixed:
		fig.steady("right")
	fig.reach(null, hand, 0.5)
	fig.palm("right", Vector3.DOWN, 0.5, 0.55)   # (palm down on the wad, the fingers half curled round it)
	# the palm pressed onto the wad, eased down as the arm comes to it
	var pressing := w.create_tween()
	pressing.tween_method(func(k: float) -> void:
		if is_instance_valid(fig):
			fig.press("right", lerpf(fig.palm_seen.get("right", Vector3(0, top + 0.3, 0)).y, top + RAG_PALM, k)), 0.0, 1.0, 0.5)
	var t := 0.0
	rag_still = false
	while state[0] and is_instance_valid(w) and is_instance_valid(hand) and is_instance_valid(fig):
		if not rag_still:
			t += w.get_process_delta_time()
		place.call(t)
		await w.get_tree().process_frame
	# the rag stays on the counter where he leaves it
	if is_instance_valid(fig):
		fig.press("right", NAN)
		fig._reach("right", null, 0.4)   # (that hand: his other's being drawn back off the bar, _back_off_bar)
		fig.palm("right", Vector3.ZERO, 0.4)
		# (his arm his clip's again once it's come off the rag)
		if wipe_fixed and fig.is_inside_tree():
			fig.get_tree().create_timer(0.45, false).timeout.connect(func() -> void:
				if is_instance_valid(fig):
					fig.steady("right", false))
	if is_instance_valid(hand):
		hand.queue_free()


## A bar rag: a cloth of worn linen with faded red stripes at its ends, a
## tea towel's look so it reads as cloth at a glance (flat and pale it read as
## a sheet of paper), about 34 by 26 cm: wadded up into a crumpled mound in
## the middle where the hand grips it (4.5 cm), its ends lying out flat on
## the counter in creases that run out from the mound.
static func _rag() -> Node3D:
	var n := Node3D.new()
	n.name = "Rag"
	n.set_meta("cloth", true)   # (tests/things_watch.gd: a hand in it is only a hand on it)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 26
	var nz := 20
	var sx := 0.34
	var sz := 0.26
	var hgt := func(u: float, v: float) -> float:
		var x := (u - 0.5) * sx
		var z := (v - 0.5) * sz
		var r2 := pow(x / 0.085, 2.0) + pow(z / 0.07, 2.0)
		var r := sqrt(r2)
		# gathered up under the hand: a lumpy, rounded wad, not a peak
		var mound := RAG_WAD * (1.0 - smoothstep(0.35, 1.15, r)) * (0.85 + 0.15 * sin(x * 60.0 - z * 35.0))
		# crumpled: the mound lumpy, creases running out from it
		var ang := atan2(z, x)
		var crease := 0.006 * maxf(0.0, sin(ang * 7.0 + 1.3)) * exp(-r2 * 0.25) * clampf(r2, 0.0, 1.0)
		var lumps := 0.008 * sin(x * 90.0 + z * 40.0) * sin(z * 75.0 - x * 20.0) * exp(-r2 * 0.6)
		var edge := minf(minf(u, 1.0 - u), minf(v, 1.0 - v))
		var ripple := 0.0025 * sin(x * 52.0 + z * 17.0) * clampf(edge * 8.0, 0.0, 1.0)
		return 0.0015 + mound + crease + lumps + ripple
	var pt := func(i: int, j: int) -> Vector3:
		var u := float(i) / nx
		var v := float(j) / nz
		# drawn in towards the mound a little (the cloth is gathered into
		# the hand), the ends ragged
		var x := (u - 0.5) * sx
		var z := (v - 0.5) * sz
		var pull := 1.0 - 0.18 * exp(-(pow(x / 0.12, 2.0) + pow(z / 0.1, 2.0)))
		var wob := 0.007 * sin(float(i) * 0.9 + float(j) * 1.3) * (1.0 if (i == 0 or i == nx or j == 0 or j == nz) else 0.0)
		return Vector3(x * pull + wob, float(hgt.call(u, v)), z * pull + wob * 0.6)
	for i in nx:
		for j in nz:
			var a: Vector3 = pt.call(i, j)
			var b: Vector3 = pt.call(i + 1, j)
			var c: Vector3 = pt.call(i + 1, j + 1)
			var d: Vector3 = pt.call(i, j + 1)
			var ua := Vector2(float(i) / nx, float(j) / nz)
			var ub := Vector2(float(i + 1) / nx, float(j) / nz)
			var uc := Vector2(float(i + 1) / nx, float(j + 1) / nz)
			var ud := Vector2(float(i) / nx, float(j + 1) / nz)
			for tri in [[a, ua, c, uc, b, ub], [a, ua, d, ud, c, uc]]:
				st.set_uv(tri[1]); st.add_vertex(tri[0])
				st.set_uv(tri[3]); st.add_vertex(tri[2])
				st.set_uv(tri[5]); st.add_vertex(tri[4])
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var img := Image.create(64, 64, false, Image.FORMAT_RGB8)
	for yy in 64:
		for xx in 64:
			var u := xx / 63.0
			# two faded red stripes towards each end, a coarse weave
			var stripe := 1.0 if (absf(u - 0.12) < 0.035 or absf(u - 0.2) < 0.015 or absf(u - 0.88) < 0.035 or absf(u - 0.8) < 0.015) else 0.0
			var weave := 0.94 + 0.06 * float((xx + yy) % 2) - 0.04 * float(xx % 3 == 0)
			var base := Color(0.86, 0.82, 0.74) * weave
			img.set_pixel(xx, yy, base.lerp(Color(0.62, 0.2, 0.16), stripe * 0.85))
	img.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mi.material_override = m
	n.add_child(mi)
	return n


## The side table the crate waits on in the taproom's corner: a thick board
## on four stout legs, a table's height.
const CRATE_STAND_H := 0.72
static func _crate_stand(v: AshfordVillage, root: Node3D, at: Vector3, yaw: float) -> Node3D:
	var n := Node3D.new()
	n.name = "CrateStand"
	root.add_child(n)
	n.position = at
	n.rotation.y = yaw
	var top := Vector3(0.72, 0.05, 0.6)
	v.box(n, top, Vector3(0, CRATE_STAND_H - top.y * 0.5, 0), v.mats.wood_h)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			v.box(n, Vector3(0.06, CRATE_STAND_H - top.y, 0.06), Vector3(sx * 0.29, (CRATE_STAND_H - top.y) * 0.5, sz * 0.23), v.mats.wood)
		# a stretcher between each pair of legs
		v.box(n, Vector3(0.04, 0.04, 0.42), Vector3(sx * 0.29, 0.14, 0), v.mats.wood)
	# and an apron under the top, front and back
	for sz in [-1.0, 1.0]:
		v.box(n, Vector3(0.6, 0.08, 0.025), Vector3(0, CRATE_STAND_H - top.y - 0.04, sz * 0.23), v.mats.wood)
	return n


## The player lifts the crate off its stand in the corner into both arms:
## knees bent, hands to its sides, and up with it as they straighten, the
## crate coming in to their middle. (It went up on its own while they
## stayed bent, then they stood under it, arms out straight.)
## (18 November, the body sweep: "player's left hand is 6.5 cm inside
## Crate/crate/Wooden_Crate". The hands' marks are in the middle of the
## crate's two ends (L and R). He stepped up to it along the line he'd come
## by, so coming at one of its ends the marks were its near end and its far
## one: one hand went to the end in front of him and the other reached over
## the lanterns for the far one, 46 cm short, and when the crate turned to
## face him as it came up it turned through that hand. Now he steps to one
## of its long sides, the one he's nearer, or the other if that one's spot
## is off the room's free floor (`room`: it stands in a corner): its ends
## are then at his left and right hands whichever way he came.)
static func _take_crate(w: World, cr: Node3D, room: Dictionary = {}) -> void:
	w.busy = true
	w.cine = true
	var pf = w.player_doll
	Cine.look(w, "player", cr.global_position)
	if pf is Figure3D:
		var me := pf as Figure3D
		# up to it, close enough to get both hands to its sides (they could
		# press "use" from a stride and more away)
		var c := cr.global_position
		var from := w.player.global_position
		var dir := Vector3(from.x - c.x, 0.0, from.z - c.z)
		dir = dir.normalized() if dir.length() > 0.01 else Vector3.BACK
		var long := cr.global_basis.z
		long.y = 0.0
		if long.length() > 0.5:
			long = long.normalized()
			var pick := long if dir.dot(long) >= 0.0 else -long
			var here := Vector3(c.x, from.y, c.z)
			if not _on_free_floor(room, here + pick * CRATE_STAND_OFF) and _on_free_floor(room, here - pick * CRATE_STAND_OFF):
				pick = -pick
			took_crate_from = rad_to_deg(dir.angle_to(pick))
			dir = pick
		var spot := Vector3(c.x, from.y, c.z) + dir * CRATE_STAND_OFF
		# each hand to the side nearer it (they may come at it from the back)
		var left_dir := Vector3.UP.cross(-dir)
		var on_l := left_dir.dot(cr.global_basis.x) >= 0.0
		var lh: Node3D = cr.get_node("L" if on_l else "R")
		var rh: Node3D = cr.get_node("R" if on_l else "L")
		# (24 November, Gary: "Player arm goes through crate before he picks it
		# up". He walked right up to it, his front a hand's width from its
		# side, with his arms swinging as a walk's do: on the last step the
		# hand swinging forward went into the crate, and from his sides his
		# hands then went straight to its ends, through its near corners. Now
		# his hands come up as he takes the last steps, out wide of its two
		# ends and above them (_crate_ready: CRATE_READY_OUT, _UP, _BACK), so
		# no arm is swinging when he gets there, and from there they come in
		# onto its ends from outside. `crate_ready` false: as it was.)
		var pre_l: Node3D = _crate_ready(cr, lh, dir) if crate_ready else null
		var pre_r: Node3D = _crate_ready(cr, rh, dir) if crate_ready else null
		var readied := [false]
		if from.distance_to(spot) > 0.06:
			if crate_ready:
				_ready_hands_on_the_way(w, me, spot, pre_l, pre_r, readied)
			await Cine.path(w, "player", [spot], 1.0)
		if crate_ready and not readied[0]:
			readied[0] = true
			me.reach(pre_l, pre_r, CRATE_READY_SECS)
			await Cine.wait(w, CRATE_READY_SECS * 0.7)
		Cine.look(w, "player", c)
		await Cine.wait(w, 0.3)
		me.pose("lift", CRATE_BEND, 0.45)
		# (bent over it from the hips, so his hands get to its ends: Figure3D.bend_over)
		me.bend_over(CRATE_OVER, 0.45)
		me.reach(lh, rh, 0.45)
		await Cine.wait(w, 0.6)
		for pre in [pre_l, pre_r]:
			if pre != null and is_instance_valid(pre):
				(pre as Node3D).queue_free()
		# a little up off the stand first, as the weight is taken
		var y0 := cr.global_position.y
		var take := w.create_tween()
		Sfx.prop("crate_lift")   # (wood on wood as it leaves the bar: 25 November)
		take.tween_property(cr, "global_position:y", y0 + 0.05, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		await take.finished
		# then up and in, as they straighten
		me.release(0.6)
		me.bend_over(0.0, 0.6)
		var held_at := me.to_world(CRATE_HOLD)
		var lift := w.create_tween().set_parallel(true)
		lift.tween_property(cr, "global_position", held_at, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		var face := me.global_rotation.y + me._yaw + (0.0 if on_l else PI)
		lift.tween_property(cr, "global_rotation:y", _yaw_toward(cr.global_rotation.y, face), 0.6)
		await lift.finished
		me.carry(cr, CRATE_HOLD)
		cr.rotation = Vector3(0, 0.0 if on_l else PI, 0)
		me.reach(lh, rh, 0.0)
	else:
		cr.reparent(w.player)
		cr.position = CRATE_HOLD
	cr.set_meta("p1_prop", true)
	w.set_meta("p1_crate", cr)
	await Cine.wait(w, 0.3)


## Where a hand waits by the crate before it takes it (_take_crate): out
## past the end its handle's on, above it, and back towards him (m); how
## near the spot he's walking to his hands start up (m), and over how long.
## (first tried 13, 10 and 17 cm: seen from in front his arms went out like a
## scarecrow's. Just clear of its ends now, and barely over them.)
const CRATE_READY_OUT := 0.05
const CRATE_READY_UP := 0.03
const CRATE_READY_BACK := 0.13
const CRATE_READY_AT := 0.24
const CRATE_READY_SECS := 0.3
static var crate_ready := true

## A mark by the crate for a hand to come to first: out past `hand`'s end
## of it, above it and back towards whoever is taking it (`dir`: the way
## from the crate to them). The crate's child, so it goes where the crate does.
static func _crate_ready(cr: Node3D, hand: Node3D, dir: Vector3) -> Node3D:
	var n := Node3D.new()
	n.name = "Ready" + String(hand.name)
	cr.add_child(n)
	var out := hand.global_position - cr.global_position
	out.y = 0.0
	out = out.normalized() if out.length() > 0.01 else Vector3.ZERO
	n.global_position = hand.global_position + out * CRATE_READY_OUT + dir * CRATE_READY_BACK + Vector3(0, CRATE_READY_UP, 0)
	return n


## On the walk up to the crate: once they're within CRATE_READY_AT of where
## they'll stand, their hands start up to its ready marks (`readied`: done).
static func _ready_hands_on_the_way(w: World, me: Figure3D, spot: Vector3, pre_l: Node3D, pre_r: Node3D, readied: Array) -> void:
	while is_instance_valid(w) and w.is_inside_tree() and not readied[0]:
		await w.get_tree().process_frame
		if not is_instance_valid(me) or not is_instance_valid(pre_l) or not is_instance_valid(pre_r):
			return
		var d := w.player.global_position - spot
		d.y = 0.0
		if d.length() < CRATE_READY_AT:
			readied[0] = true
			me.reach(pre_l, pre_r, CRATE_READY_SECS)


## (18 November, Gary's yes: "steam on the porridge".) A few thin wisps off
## the oats while there's any left: rising a hand's height, drifting and
## spreading as they go, and gone; faint, so it reads as warmth, not smoke.
static func porridge_steam() -> GPUParticles3D:
	var sp := GPUParticles3D.new()
	sp.name = "Steam"
	sp.amount = 9
	sp.lifetime = 2.6
	sp.preprocess = 2.6
	sp.randomness = 0.6
	sp.position = Vector3(0, 0.07, 0)
	sp.visibility_aabb = AABB(Vector3(-0.3, -0.1, -0.3), Vector3(0.6, 0.7, 0.6))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.045
	pm.direction = Vector3.UP
	pm.spread = 14.0
	pm.initial_velocity_min = 0.07
	pm.initial_velocity_max = 0.12
	pm.gravity = Vector3(0.012, 0.0, 0.006)
	pm.damping_min = 0.02
	pm.damping_max = 0.04
	pm.scale_min = 0.5
	pm.scale_max = 1.0
	var grow := Curve.new()
	grow.add_point(Vector2(0.0, 0.35))
	grow.add_point(Vector2(1.0, 1.0))
	var gt := CurveTexture.new()
	gt.curve = grow
	pm.scale_curve = gt
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0.0))
	fade.set_color(1, Color(1, 1, 1, 0.0))
	fade.add_point(0.25, Color(1, 1, 1, STEAM_THICK))
	fade.add_point(0.6, Color(1, 1, 1, STEAM_THICK * 0.6))
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	pm.color_ramp = ramp
	sp.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.11, 0.16)
	var qm := StandardMaterial3D.new()
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	qm.albedo_texture = SealMark._soft()
	qm.albedo_color = Color(0.97, 0.96, 0.93)
	qm.vertex_color_use_as_albedo = true
	qm.disable_receive_shadows = true
	q.material = qm
	sp.draw_pass_1 = q
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return sp

## How thick a wisp is at its thickest (its alpha).
const STEAM_THICK := 0.2


## How far round the crate he stepped to get to its long side (degrees; the
## tests read it).
static var took_crate_from := 0.0
## How far into the "lift" clip he bends to it (a test tries others).
static var CRATE_BEND := 0.42
## How far he bends his back over it (of Figure3D.BEND's 40 degrees).
static var CRATE_OVER := 0.8
## How far from its middle he stands to take it (m; 0.5 until 18 November:
## its near side is 0.26 out, the stand's edge 0.3).
static var CRATE_STAND_OFF := 0.44

## Is a spot on a room's free floor (its "walk" rectangle, in its root's own
## x and z)? True where there's no room to ask.
static func _on_free_floor(room: Dictionary, p: Vector3) -> bool:
	if not room.has("walk") or not room.has("root") or not is_instance_valid(room.root):
		return true
	var l: Vector3 = (room.root as Node3D).to_local(p)
	return (room.walk as Rect2).has_point(Vector2(l.x, l.z))


## Bram packing the last lanterns from the pile into the crate, one at a
## time: his hand to a lantern, over the crate and down into it. Stops when
## state[0] goes false; waits while state[1] is true.
static func _stack(w: World, cr: Node3D, pile: Array, state: Array) -> void:
	var f = Cine.fig(w, "bram")
	if not (f is Figure3D):
		state[2] = true
		return
	var fig := f as Figure3D
	var hand := Node3D.new()
	hand.name = "StackHand"
	w.add_child(hand)
	await Cine.wait(w, 0.4)
	while state[0] and not pile.is_empty() and is_instance_valid(cr):
		while state[1] and state[0]:
			await w.get_tree().process_frame
		if not state[0]:
			break
		var l: Node3D = pile.pop_back()
		hand.global_position = l.global_position + Vector3(0, 0.05, 0)
		fig.reach(null, hand, 0.4)
		await Cine.wait(w, 0.45)
		l.reparent(hand)
		var over: Vector3 = cr.global_position + Vector3(0.0, 0.85, 0.0)
		var into: Vector3 = cr.global_position + Vector3(v_rand(w) * 0.12, 0.42, 0.0)
		var tw := w.create_tween()
		tw.tween_property(hand, "global_position", over, 0.7).set_trans(Tween.TRANS_SINE)
		tw.tween_property(hand, "global_position", into, 0.45).set_trans(Tween.TRANS_SINE)
		await tw.finished
		l.reparent(cr)
		fig.let_go(0.35)
		await Cine.wait(w, 1.6)
	if is_instance_valid(hand):
		hand.queue_free()
	fig.let_go(0.3)
	state[2] = true


## `to` turned to the nearest equal angle to `from` (so a turn goes the short way).
static func _yaw_toward(from: float, to: float) -> float:
	return from + wrapf(to - from, -PI, PI)


static func v_rand(w: World) -> float:
	return village(w).rng.randf_range(-1.0, 1.0)


## Bram lifts the crate off the table and hands it over; the player carries
## it in both arms from here to the green.
static func _crate_to_player(w: World, cr: Node3D) -> void:
	var bf = Cine.fig(w, "bram")
	var pf = w.player_doll
	if not (bf is Figure3D and pf is Figure3D):
		cr.reparent(w.player)
		cr.position = CRATE_HOLD
		return
	var bram := bf as Figure3D
	var me := pf as Figure3D
	bram.look_toward(cr.global_position, w.cam)
	bram.reach(cr.get_node("L"), cr.get_node("R"), 0.4)
	await Cine.wait(w, 0.5)
	# up off the table, into his arms, and he turns to hand it over
	var hold := Node3D.new()
	hold.name = "CrateHold"
	var held_at := bram.to_world(CRATE_HOLD + Vector3(0, 0.08, 0.1))
	var lift := w.create_tween()
	lift.tween_property(cr, "global_position", held_at, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await lift.finished
	bram.carry(cr, CRATE_HOLD + Vector3(0, 0.08, 0.1))
	cr.rotation = Vector3.ZERO
	bram.look_toward(w.player.global_position, w.cam)
	await Cine.wait(w, 0.5)
	# into the player's arms
	me.look_toward(Cine.body(w, "bram").global_position, w.cam)
	var mid := (bram.global_position + me.global_position) * 0.5
	var give := w.create_tween()
	give.tween_property(cr, "global_position", Vector3(mid.x, cr.global_position.y, mid.z), 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# (facing him, their left hand takes the side on his right)
	me.reach(cr.get_node("R"), cr.get_node("L"), 0.45)
	await give.finished
	bram.let_go(0.3)
	me.carry(cr, CRATE_HOLD)
	cr.rotation = Vector3.ZERO
	cr.set_meta("p1_prop", true)
	me.reach(cr.get_node("L"), cr.get_node("R"), 0.2)
	w.set_meta("p1_crate", cr)
	await Cine.wait(w, 0.35)


## The crate in the player's arms (made again if the game was closed with it
## on the way).
static func _crate_in_arms(w: World) -> Node3D:
	var cr = meta(w, "p1_crate")
	if cr != null and is_instance_valid(cr):
		return cr
	var c := crate(village(w))
	var pf = w.player_doll
	if pf is Figure3D:
		(pf as Figure3D).carry(c, CRATE_HOLD)
		(pf as Figure3D).reach(c.get_node("L"), c.get_node("R"), 0.0)
	else:
		w.player.add_child(c)
		c.position = Vector3(0.0, 0.85, 0.35)
	c.set_meta("p1_prop", true)
	w.set_meta("p1_crate", c)
	return c


## P1 · out of the inn: Bram follows the player out into the festival street,
## the green beyond. The player walks there themselves (Bram says where it
## is if they dawdle); the pause square works from here on.
static func _street(w: World) -> void:
	var v := village(w)
	InnRooms.outside(v)
	Cine.overlay(w).black(true)
	w.cine = true
	_crate_in_arms(w)
	var front := InnRooms.inn_front(v)
	var door: Vector3 = front.door
	var out: Vector3 = front.out
	var side := out.cross(Vector3.UP).normalized()
	put(w, "player", door + out * 0.5, door + out * 3.0)
	put(w, "bram", door - out * 0.2, door + out * 3.0)
	var bf = Cine.fig(w, "bram")
	if bf is Figure3D:
		(bf as Figure3D).release(0.0)
	# the green's people are already at their morning as the door opens, and
	# go on with it through the opening's own shots, which never have them in
	# (AshfordLife; 2 November, Gary: Corin and the kids stood "solid" until
	# the crate was down; 5 November: they "take a while to come to life")
	w.set_meta("life_through_cine", true)
	AshfordLife.start(w)
	# the street opens up: thatched cottages and bunting, and the green beyond
	Cine.shot(w, door + out * 3.6 + side * 2.2 + Vector3(0, 1.5, 0), door + Vector3(0, 1.4, 0), 40.0)
	Cine.fade(w, 0.0, 0.8)
	Cine.path(w, "player", [door + out * 2.4], 1.4)
	await Cine.wait(w, 0.5)
	Cine.path(w, "bram", [door + out * 1.0], 1.4)
	await Cine.wait(w, 0.4)
	await Cine.move(w, door + out * 1.2 - side * 0.8 + Vector3(0, 4.2, 0), Vector3(0.0, 3.0, 0.0), 3.2, 46.0)
	await Cine.wait(w, 0.6)
	# a few steps on down the street, Bram behind, to where the game's camera
	# can follow them (it keeps to the village, and the inn's at its edge)
	var from := door + out * 2.4
	var lim := float(w.area.CAMERA_X_LIMIT) - 0.5
	if absf(from.x) > lim:
		var on := from.lerp(Vector3(0.0, from.y, 0.0), 1.0 - lim / absf(from.x))
		on.y = v.height(on.x, on.z)
		var behind := [true]
		follow(w, "bram", 1.8, behind)
		await Cine.path(w, "player", [on], 1.5)
		behind[0] = false
	await home(w, 1.2)
	AshfordLife.start(w)   # (already running from the door; harmless)
	# their own feet now, Bram behind
	mute_all_but(w, [], true)
	coach(w).objective("green_crate")
	controls_on(w)
	w.busy = false
	var following := [true]
	follow(w, "bram", 1.8, following)
	var best := Vector2(w.player.global_position.x, w.player.global_position.z).length()
	var since := 0.0
	var told := false
	while is_instance_valid(w) and w.is_inside_tree():
		await w.get_tree().process_frame
		if not is_instance_valid(w):
			return   # (quit to the title on the way)
		var d := Vector2(w.player.global_position.x, w.player.global_position.z).length()
		if d < GREEN_R:
			break
		if w.hud.menu_open():
			continue
		if _toward_lane(w.player.global_position):
			await _lane_turned_back(w)
			if not is_instance_valid(w):
				return
			best = Vector2(w.player.global_position.x, w.player.global_position.z).length()
			since = 0.0
			continue
		# (2 January 2027, Gary's "yes for 1-7": the children's game. As he comes
		# on to the green one of them runs over with a question)
		if d < GREEN_R + KIDS_ASK_OUT and not Game.flag("p1_kids_asked") and kids_ask:
			await _kids_card(w)
			if not is_instance_valid(w):
				return
			best = Vector2(w.player.global_position.x, w.player.global_position.z).length()
			since = 0.0
			continue
		since += w.get_process_delta_time()
		if d < best - 1.0:
			best = d
			since = 0.0
		if since > DAWDLE_SECS and not told:
			told = true
			w.hud.dialogue.bark(w._speaker("bram"), w._portrait("bram"), DAWDLE)
	following[0] = false
	if not is_instance_valid(w):
		return
	w.busy = true
	w._move_target = null
	w.hud.set_controls_visible(false)


## The children's game (2 January 2027, Gary's "yes for 1-7"; the critic's 9):
## the only card anyone's asked to choose before the Lantern Duel, in a village
## where everybody plays and the one boy with no deck is the one they ask. As he
## crosses on to the green with the crate, one of the children round Corin runs
## over: the other boy's Cinderpup is out, and she has two cards. He taps the one
## she should play. Water, and it's what Corin grumbles at and Bram points out in
## the duel ("Water puts fire out."); moss, and it's remembered in the afternoon
## ("He told me to play the moss.", Ashford.OVERHEARD). Text only, as the
## children are. How far out from the green's edge he's asked (m), who asks and
## who's playing her, the two cards, and the words.
const KIDS_ASK_OUT := 3.6
const KIDS_ASKER := "p1_kid_b"
const KIDS_OTHER := "p1_kid_a"
const KIDS_CARDS := ["brookfin", "mossling"]
const KIDS_ASK := "Sprout! His Cinderpup's out. Which one?"
const KIDS_ASK_TITLE := "\"His Cinderpup's out. Which one?\""
const KIDS_ASK_HOW := "(Tap the card she should play.)"
const KIDS_RIGHT := [["Another child", "That's cheating. He's Bram's."], ["A child", "Water puts fire out. I knew that."]]
const KIDS_WRONG := [["Another child", "Ha! Moss burns."], ["A child", "You're meant to be good at this."]]
## false: nobody asks (the tests' before). And what's been asked and picked
## this run (the tests').
static var kids_ask := true
static var kids_asked := 0
static var kids_picked := ""
static var kids_called_from_afar := 0


## A child's run from `from` to `to`, over open ground all the way: straight if
## it can be, else round whatever's between by the shortest way through one
## turning place (a stall and the well stand between where they play and the
## street: the first of these runs went straight through them), and round the
## Great Lantern's foot on any leg that would cross it. [] if no way's clear.
## How far apart the turning places tried are, and how far out past the two
## ends they're looked for (m).
const KIDS_TURN_GRID := 1.2
const KIDS_TURN_OUT := 4.0
static func _kids_way(w: World, from: Vector3, to: Vector3) -> Array:
	var along := to - from
	along.y = 0.0
	if along.length() < 0.3:
		return [to]
	var straight := _kids_legs(w, from, [to])
	if not straight.is_empty():
		return straight
	var best: Array = []
	var best_len := INF
	var x := minf(from.x, to.x) - KIDS_TURN_OUT
	while x <= maxf(from.x, to.x) + KIDS_TURN_OUT:
		var z := minf(from.z, to.z) - KIDS_TURN_OUT
		while z <= maxf(from.z, to.z) + KIDS_TURN_OUT:
			var via := Vector3(x, 0.0, z)
			var far := Vector2(via.x - from.x, via.z - from.z).length() + Vector2(to.x - via.x, to.z - via.z).length()
			# (not worth trying if it's no shorter than the best found; nor one
			# that's on something, or at the Lantern's foot)
			if far < best_len and Vector2(x, z).length() > AshfordLife.LANTERN_FOOT + 0.4 \
					and Cine.off_blockers(w, via, 0.5).distance_to(via) < 0.05:
				via.y = Cine.ground(w, via)
				var way := _kids_legs(w, from, [via, to])
				if not way.is_empty():
					best = way
					best_len = far
			z += KIDS_TURN_GRID
		x += KIDS_TURN_GRID
	return best


## The stretches of a run from `from` through `stops`, each taken round the
## Lantern's foot if it has to be; [] if anything solid stands in any of them.
static func _kids_legs(w: World, from: Vector3, stops: Array) -> Array:
	var way: Array = []
	var at := from
	for stop: Vector3 in stops:
		var leg: Array = round_lantern(w, at, stop)
		if leg.is_empty():
			leg = [stop]
		for p: Vector3 in leg:
			if not AshfordLife._clear_run(w, at, p, AshfordLife.KID_BODY_R + 0.12):
				return []
			way.append(p)
			at = p
	return way


static func _kids_card(w: World) -> void:
	Game.set_flag("p1_kids_asked")   # (once, whatever comes of it)
	var gb := Cine.body(w, KIDS_ASKER)
	var ob := Cine.body(w, KIDS_OTHER)
	if gb == null or ob == null or not gb.is_visible_in_tree():
		return
	var v := village(w)
	w.busy = true
	w._move_target = null
	w.hud.set_controls_visible(false)
	var homes := {KIDS_ASKER: gb.global_position, KIDS_OTHER: ob.global_position}
	# (theirs to move for now, not the green's: AshfordLife._free)
	w.set_meta("kids_asking", true)
	var p := w.player.global_position
	var from := gb.global_position - p
	from.y = 0.0
	var dir := from.normalized() if from.length() > 0.5 else Vector3(-1, 0, 0)
	var side := dir.cross(Vector3.UP).normalized()
	# she pulls up a couple of strides short of him and his crate, the other
	# one a stride behind her and to one side
	var stop := Cine.off_blockers(w, p + dir * 1.9, 0.35)
	stop.y = v.height(stop.x, stop.z)
	var stop2 := Cine.off_blockers(w, p + dir * 2.9 + side * 1.0, 0.35)
	stop2.y = v.height(stop2.x, stop2.z)
	Cine.look(w, "player", gb.global_position)
	# her question's called as she comes
	var gf = Cine.fig(w, KIDS_ASKER)
	if gf is Figure3D:
		(gf as Figure3D).talk_mouth(true, clampf(KIDS_ASK.length() / 15.0, 0.7, 4.0))
	w.hud.dialogue.bark("A child", null, KIDS_ASK)
	kids_asked += 1
	# (round the Lantern's foot if it's in the way; and only over open ground:
	# if a stall or a cart stands between, they call it from where they are)
	var way := _kids_way(w, gb.global_position, stop)
	var way2 := _kids_way(w, ob.global_position, stop2)
	var run := [way.is_empty()]
	if not way2.is_empty() and not way.is_empty():
		Cine.path(w, KIDS_OTHER, way2, 3.0, "run")
	var runs := func() -> void:
		await Cine.path(w, KIDS_ASKER, way, 3.4, "run")
		run[0] = true
	if not way.is_empty():
		runs.call()
	else:
		kids_called_from_afar += 1
		Cine.hop(w, KIDS_ASKER, 0.2)
	var t := 0.0
	while is_instance_valid(w) and w.is_inside_tree() and not run[0] and t < 6.0:
		await w.get_tree().process_frame
		t += w.get_process_delta_time()
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	Cine.look(w, KIDS_ASKER, w.player.global_position)
	Cine.look(w, "player", gb.global_position)
	Cine.look(w, KIDS_OTHER, gb.global_position)
	# (the question's had time to be read, however short her run was)
	await Cine.wait(w, maxf(0.3, 1.7 - t))
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	PlayRecord.note("choice", Game.player_name, "", {"options": KIDS_CARDS.map(func(c): return (String(DuelCards.CARDS[c].name) if DuelCards.CARDS.has(c) else String(c)) + " (its card, held up)"),
		"asked": KIDS_ASK_TITLE + " " + KIDS_ASK_HOW})
	var card: String = await Cine.pick_card(w, KIDS_CARDS, KIDS_ASK_TITLE, KIDS_ASK_HOW)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	kids_picked = card
	var right := card == String(KIDS_CARDS[0])
	if not right:
		Game.set_flag("kids_moss")
	PlayRecord.note("picked", "", String(DuelCards.CARDS[card].name) if DuelCards.CARDS.has(card) else card)
	if right:
		Cine.act(w, KIDS_ASKER, "cheer")
	else:
		Cine.hop(w, KIDS_ASKER, 0.2)
	# it's his feet again at once: what they say to it is said as he walks on,
	# and they're off back to their game
	var said := func() -> void:
		var lines: Array = KIDS_RIGHT if right else KIDS_WRONG
		for k in lines.size():
			if not is_instance_valid(w) or not w.is_inside_tree():
				return
			var who: String = KIDS_OTHER if k == 0 else KIDS_ASKER
			var f = Cine.fig(w, who)
			if f is Figure3D:
				(f as Figure3D).talk_mouth(true, clampf(String(lines[k][1]).length() / 15.0, 0.7, 4.0))
			await w.hud.dialogue.bark(String(lines[k][0]), null, String(lines[k][1]))
			if k == 0 and is_instance_valid(w) and w.is_inside_tree():
				for id: String in homes:
					var kb := Cine.body(w, id)
					var back := _kids_way(w, kb.global_position, homes[id]) if kb != null else []
					if not back.is_empty():
						Cine.path(w, id, back, 3.0, "run")
		await w.get_tree().create_timer(2.5, false).timeout
		if is_instance_valid(w):
			w.remove_meta("kids_asking")
	said.call()
	Cine.look(w, "player", Vector3(0.0, w.player.global_position.y, 0.0))
	controls_on(w)
	w.busy = false


## Off the green's east side into the lane to Tam's mill (AshfordDay.LANE_MOUTH
## on to the gate), or out past the ring road there.
static func _toward_lane(p: Vector3) -> bool:
	var a := Vector2(AshfordDay.LANE_MOUTH.x, AshfordDay.LANE_MOUTH.z)
	var b := Vector2(AshfordDay.LANE.x, AshfordDay.LANE.z) + Vector2(AshfordDay.LANE_DIR.x, AshfordDay.LANE_DIR.z) * 6.0
	var q := Vector2(p.x, p.z)
	var ab := b - a
	var t := clampf((q - a).dot(ab) / ab.length_squared(), -0.15, 1.0)
	if q.distance_to(a + ab * t) < 2.6:
		return true
	return p.x > 13.6 and p.z < -7.5


## Bram calls them back from the lane: the walk stops, they turn and come back
## a few steps towards the green, he says where the crate goes, and it's their
## feet again.
static func _lane_turned_back(w: World) -> void:
	w.busy = true
	w._move_target = null
	w.hud.set_controls_visible(false)
	var p := w.player.global_position
	var back := p.lerp(Vector3(0.0, p.y, 0.0), 0.0)
	var toward := Vector3(-p.x, 0.0, -p.z).normalized()
	back = p + toward * 2.6
	back.y = village(w).height(back.x, back.z)
	Cine.look(w, "bram", p)
	w.staged_walk = true   # (his legs are the walk's: World.staged_walk, 1 January 2027)
	await Cine.path(w, "player", [back], 1.4)
	if not is_instance_valid(w):
		return
	w.staged_walk = false
	var bb := Cine.body(w, "bram")
	if bb != null:
		Cine.look(w, "player", bb.global_position)
	await w.run_steps(LANE_TOO_SOON, null)
	if not is_instance_valid(w):
		return
	w.hud.dialogue.close()
	Cine.look(w, "player", Vector3(0.0, back.y, 0.0))
	controls_on(w)
	w.busy = false


## P1 · at the green (Master Script v7): the player carries the crate round
## to the Great Lantern's south side, Bram coming up beside them, and sets it
## down on the grass; Bram goes back to his stool. Then Corin calls them over
## (AshfordDay.watch, the moment the opening's done).
static func _green(w: World) -> void:
	var v := village(w)
	var base := Vector3(0, v.height(0, 0), 0)
	w.busy = true
	w.cine = true
	w.hud.set_controls_visible(false)
	var cr := _crate_in_arms(w)
	var pf = w.player_doll
	var bf = Cine.fig(w, "bram")
	if bf is Figure3D:
		(bf as Figure3D).release(0.0)
	var p := w.player.global_position
	if Vector2(p.x, p.z).length() > GREEN_R + 1.0:
		# (picked up here after a closed game: on the green's edge)
		p = Vector3(-4.6, 0, 4.4)
		put(w, "player", p, base)
		put(w, "bram", p + Vector3(-1.6, 0, 0.6), base)
		p = w.player.global_position
	# on round to the Lantern's south side, clear of the well and the stalls,
	# Bram coming up beside them
	var spot := GREEN_SPOT
	spot.y = v.height(spot.x, spot.z)
	var to_c := (base - spot)
	to_c.y = 0.0
	to_c = to_c.normalized()
	var side := to_c.cross(Vector3.UP).normalized()
	var bram_to := spot + side * 1.3 - to_c * 0.3
	bram_to.y = v.height(bram_to.x, bram_to.z)
	var wide := spot - to_c * 6.5 + side * 1.5 + Vector3(0, 3.2, 0)
	Cine.shot(w, clear_cam(w, [wide, spot - to_c * 6.5 - side * 1.5 + Vector3(0, 3.6, 0), spot - to_c * 4.0 + Vector3(0, 5.0, 0)],
		spot + Vector3(0, 1.2, 0)), spot + to_c * 1.5 + Vector3(0, 1.6, 0), 44.0)
	# (a game picked up here starts on black, Ashford.starts_black, and the
	# street's fade in, which brings the picture up, isn't played: up it comes)
	if Cine.overlay(w)._black.modulate.a > 0.5:
		Cine.fade(w, 0.0, 0.8)
	# Bram sets off a beat after them and swings wide on his own side on
	# the way, so his line never crosses theirs (Gary, 23 October)
	Cine.path(w, "player", round_lantern(w, p, spot), GREEN_WALK)
	await Cine.wait(w, 0.45 * 1.4 / GREEN_WALK)
	var bp := Cine.body(w, "bram").global_position
	var wide_way := (bp + bram_to) * 0.5 + side * 1.5
	wide_way.y = v.height(wide_way.x, wide_way.z)
	var bram_there := [false]
	var bram_walk := func() -> void:
		await Cine.path(w, "bram", round_lantern(w, bp, wide_way) + round_lantern(w, wide_way, bram_to), GREEN_WALK_BRAM)
		bram_there[0] = true
	bram_walk.call()
	var t := 0.0
	while t < 8.0 and Vector2(w.player.global_position.x - spot.x, w.player.global_position.z - spot.z).length() > 0.15:
		await w.get_tree().process_frame
		t += w.get_process_delta_time()
	p = w.player.global_position
	# Corin sets off across the green to them the moment they're at the
	# Lantern with the crate, in the wide shot, so he's there as it's set
	# down (5 November, Gary: "Can Corin start walking over as we're putting
	# planters down so we're not waiting so long for him to get to player";
	# 8 November: "Corin is back to taking ages to walk over to you instead
	# of as soon as you put crates down": he set off as the crate started
	# down, after the wait for Bram to come up, and was still four seconds
	# off when it was on the grass)
	# (17 December: he sets off as the third lantern is hauled up, _hang_three)
	# Bram up beside them
	t = 0.0
	while t < 8.0 and not bram_there[0]:
		await w.get_tree().process_frame
		t += w.get_process_delta_time()
	Cine.look(w, "bram", p)
	# the crate down on the grass a stride in front of them, from low to the
	# side so the crate and their feet clear of it are both seen (Gary, 22
	# October: from behind them their legs hid it)
	var crate_at := p + to_c * CRATE_DOWN
	crate_at.y = v.height(crate_at.x, crate_at.z)
	var between := (p + crate_at) * 0.5 + Vector3(0, 0.42, 0)
	Cine.move(w, clear_cam(w, [between + side * 2.7 - to_c * 0.2 + Vector3(0, 1.1, 0), between - side * 2.7 - to_c * 0.2 + Vector3(0, 1.1, 0),
		crate_at - to_c * 3.2 + side * 1.9 + Vector3(0, 1.4, 0), crate_at - to_c * 3.2 - side * 1.9 + Vector3(0, 1.4, 0)], between), between, 0.9, 40.0)
	Cine.look(w, "player", crate_at)
	# down into a crouch with it, knees bent and back over it, and it set on
	# the grass; the hands come off its sides in the last of the way down,
	# where arms would have to stretch to stay on them (it went down a stride
	# ahead with them standing over it, their arms pulled long after it)
	if pf is Figure3D:
		(pf as Figure3D).pose("sit", CROUCH, 0.55)
	await Cine.wait(w, 0.2)
	cr.reparent(village(w).get_meta("p1_root"))
	var down := w.create_tween()
	down.tween_property(cr, "global_position", crate_at + Vector3(0, 0.14, 0), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await down.finished
	if pf is Figure3D:
		(pf as Figure3D).let_go(0.2)
	var settle := w.create_tween()
	settle.tween_property(cr, "global_position", crate_at, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await settle.finished
	Sfx.prop("crate_set")   # (a wooden thump as it meets the ground: 25 November)
	village(w).dust_puff(crate_at)
	w.remove_meta("p1_crate")
	await Cine.wait(w, 0.25)
	Game.set_flag("p1_crate_down")
	# (17 December, Gary's "do all the suggestions": the morning review's 13
	# and the night review's 12. He hangs three lanterns from the crate on
	# the Great Lantern's line and hauls them to the top hook: three presses,
	# the last after Bram's "Top hook's yours, Sprout.", which
	# had been written and never said. Preparing the festival is something
	# he does; at sundown he lights them, and at midnight the Great one.)
	# (not twice: a game shut after they were up and before the morning was
	# saved as done comes back here with them already on the top hook)
	if not Game.flag("p1_hung"):
		await _hang_three(w, crate_at, cr)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	# Bram back to his stool by the Lantern while the camera comes up behind
	# the player, who straightens and looks up to Corin coming across the
	# green (8 November, Gary: "Corin is back to taking ages to walk over to
	# you instead of as soon as you put crates down": the low shot of the
	# crate was held for the three and a half seconds Bram took to walk off
	# and sit, with Corin behind the player and the Lantern's foot the whole
	# time, so his walk wasn't seen until the camera came home with him
	# nearly there; now his walk is in view from the moment the crate's down,
	# and the talk starts two seconds sooner)
	bram_to_stool(w)
	var cb := Cine.body(w, "corin")
	if cb != null and (w.has_meta("corin_coming") or Vector2(cb.global_position.x - p.x, cb.global_position.z - p.z).length() < CORIN_MEET + 1.0):
		Cine.look(w, "player", cb.global_position)
	await Cine.wait(w, 0.3)
	await home(w, 0.9)


## The walk round to the Lantern with the crate, Bram coming up beside them
## (m/s: 22 December, Gary: "Make walk to lantern with Bram a little bit
## quicker". They went at 1.4 and 1.6, a slow walk for a man with a crate he
## wants to put down, and the game waited the six or seven seconds it took;
## a brisk walk now, both alike, so Bram still comes up beside them as they
## stop. `green_walk_slow` true: as it was, the tests' before.)
static var green_walk_slow := false
static var GREEN_WALK: float:
	get: return 1.4 if green_walk_slow else 1.8
static var GREEN_WALK_BRAM: float:
	get: return 1.6 if green_walk_slow else 2.05


## How far one of the player's lanterns hangs under the last, on the line.
const HANG_GAP := 0.4
## (22 December) Hanging one on the yoke: how long his hand takes to carry
## it to its hook (s), how far over the hook it's lifted on the way (m), and
## how long it's left swinging before the next press is asked for (s); and
## where the picture looks while he works there (from the line's low ring)
## and through what lens. `hung_on_yoke`: how many have been (the tests').
const HANG_LIFT := 0.55
const HANG_OVER := 0.09
const HANG_SETTLE := 0.55
const HOOK_CAM_FROM := Vector3(-0.3, 0.05, -2.1)
const HOOK_WORK_LOOK := Vector3(0.0, -0.3, 0.0)
const HOOK_WORK_LENS := 36.0
static var hung_on_yoke := 0
## How long the full haul to the top hook takes (s).
const HAUL_SECS := 3.4


## One of the player's own three: a paper lantern that stays dark until he
## lights it (light_own): the village's dusk doesn't light it for him.
static func own_lantern(v: AshfordVillage) -> Node3D:
	var l := paper_lantern(v)
	var by: Array = v.lit_by_night.pop_back()
	(by[0] as ShaderMaterial).set_shader_parameter("energy", 0.0)
	l.set_meta("lit_by", by)
	l.name = "OwnLantern"
	return l


## Lights one of them: its paper glows up over `secs`, and from then on it's
## the village's to keep lit by night like the rest.
static func light_own(v: AshfordVillage, l: Node3D, secs := 0.6) -> void:
	if not l.has_meta("lit_by"):
		return
	var by: Array = l.get_meta("lit_by")
	l.remove_meta("lit_by")
	var m := by[0] as ShaderMaterial
	var full: float = float(by[1]) * maxf(v.night_lamps(), 0.6)
	if secs <= 0.0:
		m.set_shader_parameter("energy", full)
	else:
		var t := l.create_tween()
		t.tween_method(func(e: float) -> void: m.set_shader_parameter("energy", e), 0.0, full * 1.5, secs * 0.5)
		t.tween_method(func(e: float) -> void: m.set_shader_parameter("energy", e), full * 1.5, full, secs * 0.5)
	v.lit_by_night.append(by)
	v.glow_sprite(l, Vector3(0, -0.2, 0), Color(1.0, 0.62, 0.25), 0.9, 0.6)


## Where the hoist's hook is, `u` of the way from hand height to the top hook.
static func _hook_at(u: float) -> Vector3:
	return LOW_HOOK.lerp(TOP_HOOK + Vector3(0, -0.08, 0), u)


## How far up the line one lantern's length is.
static func _hang_notch() -> float:
	return HANG_GAP / (TOP_HOOK.y - 0.08 - LOW_HOOK.y)


## Where the camera stands for the work at the line's hook: north-east of it,
## so the hook and the lanterns are in front, the player's face and hands
## behind them and Bram beyond (from the south, behind the two of them, it
## was their backs, and Bram's filled a third of the picture: the stills of
## 17 December); east or south-east if something stands there.
static func _hook_cam(w: World) -> Vector3:
	var v := village(w)
	var base := Vector3(0, v.height(0, 0), 0)
	var look := base + LOW_HOOK
	if hoist_old:
		return clear_cam(w, [look + Vector3(2.1, 0.15, -2.0), look + Vector3(3.0, 0.15, 0.5), base + HOOK_STAND + Vector3(2.6, 1.5, 2.6)], look)
	# (22 December: nearer, and more nearly square on to the yoke's bar, which
	# lies east and west: the three hooks side by side across the picture,
	# his hands coming to them from behind)
	# (from the Lantern's side of north first: from the stake's side the
	# hauling end, coming down to its cleat, crossed his face: the stills)
	return clear_cam(w, [look + HOOK_CAM_FROM, look + Vector3(1.05, 0.0, -2.0), look + Vector3(1.6, 0.05, -1.75), look + Vector3(2.1, 0.15, -2.0),
		look + Vector3(3.0, 0.15, 0.5), base + HOOK_STAND + Vector3(2.6, 1.5, 2.6)], look)


## Where he stands to haul: the hauling end a forearm in front of him, over
## the stake (from by the hook it was out of his reach, and his hands went up
## and down in the air beside it: 27 December).
const HAUL_STAND := Vector3(2.548, 0.0, 0.737)
## How each hand has the rope (Figure3D.grasp), at the top of its pull and at
## the bottom (m over the ground): the hand's turn about it, how far aslant it
## lies across it, and the elbow (as _fingers').
const HAUL_FROM := 1.55
const HAUL_TO := 1.24
const ROPE_HELD := {
	"right": [[-1.014, 0.6, Vector3(0.381, -0.235, -0.128)], [-0.905, 0.094, Vector3(0.479, -0.323, -0.043)]],
	"left": [[0.953, 0.574, Vector3(0.433, -0.575, -0.209)], [1.0, 0.283, Vector3(0.061, -0.414, -0.061)]]}
## One pull (s), and how far back off the rope an open hand comes on its way up
## for the next (m).
const HAUL_PULL := 0.56
const HAUL_CLEAR := 0.05


## The two hands at `c` of the way through a turn of hand over hand: one
## closed on the rope and coming down with it, the other open and going back up,
## then the other way about. (Paying out it's run backwards.)
static func _haul_hands(fig: Figure3D, grips: Dictionary, c: float, secs := 0.0) -> void:
	var dir := (fall_at(0.0) - fall_at(1.0)).normalized()
	var facing := fig.global_rotation.y + fig._yaw
	for side: String in grips:
		var p := fposmod(c + (0.0 if side == "right" else 0.5), 1.0)
		var down := p / 0.5
		var shut := 1.0
		var back := 0.0
		if p >= 0.5:
			var q := (p - 0.5) / 0.5
			down = 1.0 - smoothstep(0.1, 0.9, q)
			shut = 1.0 - smoothstep(0.0, 0.22, q) + smoothstep(0.78, 1.0, q)
			back = sin(PI * q) * HAUL_CLEAR
		var g: Node3D = grips[side]
		var top: Array = ROPE_HELD[side][0]
		var low: Array = ROPE_HELD[side][1]
		var foot := fall_at(1.0)
		var y := lerpf(HAUL_FROM, HAUL_TO, down)
		g.transform = Transform3D(Basis(Quaternion(Vector3.UP, dir)) * Basis(Vector3.UP, facing + lerpf(top[0], low[0], down)),
			foot + dir * ((y - foot.y) / dir.y) + Basis(Vector3.UP, facing) * Vector3(0, 0, -back))
		var ang := lerpf(top[1], low[1], down)
		var sx := 1.0 if side == "left" else -1.0
		var el := (top[2] as Vector3).lerp(low[2], down)
		var into := Vector3(-sx * cos(ang), sin(ang), 0.0)
		var bend := Vector3(el.x * sx, fig._shoulder + el.y * fig.stature(), el.z)
		if secs > 0.0:
			fig.elbow(side, bend, secs)
			fig.grasp(side, g, Vector3.ZERO, into, Vector3(0, 0, -1), ROPE_R * 2.0, secs)
		else:
			fig.elbow_to(side, fig._pivot.global_transform * bend)
			fig.pinch_now(side, Vector3.ZERO, into, 0.0, shut)


## The step to where he hauls from, facing the rope.
static func _to_the_rope(w: World, base: Vector3) -> void:
	await Cine.path(w, "player", [base + HAUL_STAND], 1.3)
	Cine.look(w, "player", base + HAUL_STAND + Vector3.FORWARD)
	await Cine.wait(w, 0.25)


## The line hauled (or paid out) from `u0` to `u1` of the way up, the
## player's hands going hand over hand on the hauling end.
static func _haul(w: World, u0: float, u1: float, secs: float) -> void:
	var v := village(w)
	var hoist: Node3D = v.get_meta("p1_hoist")
	var fig := w.player_doll as Figure3D if w.player_doll is Figure3D else null
	var grips := {}
	if fig != null:
		for side: String in ["right", "left"]:
			var g := Node3D.new()
			g.name = "RopeHold"
			hoist.add_child(g)
			grips[side] = g
		_haul_hands(fig, grips, 0.0, 0.7)
		await Cine.wait(w, 0.74)
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
	var turns := roundf(secs / HAUL_PULL) * 0.5 * signf(u1 - u0)
	# (22 December: what's on the yoke swings a little as the line takes up, and again as it stops)
	var hk: Node3D = hoist.get_node("Hook")
	for l in hk.get_meta("own", []):
		if is_instance_valid(l):
			_swing((l as Node3D).get_parent() as Node3D, 0.1, minf(secs, 2.0))
	var haul := w.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	haul.tween_method(func(k0: float) -> void:
		_set_hook(v, _hook_at(lerpf(u0, u1, k0)))
		if is_instance_valid(fig):
			_haul_hands(fig, grips, turns * k0), 0.0, 1.0, secs).set_trans(Tween.TRANS_SINE)
	await haul.finished
	for l in hk.get_meta("own", []):
		if is_instance_valid(l):
			_swing((l as Node3D).get_parent() as Node3D, 0.07, 1.4)
	if is_instance_valid(fig):
		for side: String in grips:
			_sheet_off(fig, side, 0.4)
	for side: String in grips:
		var g: Node3D = grips[side]
		w.get_tree().create_timer(0.6, false).timeout.connect(func() -> void:
			if is_instance_valid(g):
				g.queue_free())


## Which hook on the yoke each goes to (YOKE_HOOKS), in the order he hangs them.
const HANG_ON := [1, 0, 2]
## Where he stands for it: near enough for the hook to be a hand's reach.
const HOOK_NEAR := Vector3(2.12, 0.0, 0.96)
## A lantern by its ring, his hand over it, fingers behind the ring's top and
## thumb in front (_fingers); and where each hand has one as he walks (arms ahead
## and below the shoulder, m to his left, turn).
const RING_HELD := {"right": [Vector2(0.0063, 0.0168), -1.497, 0.936, Vector3(0.481, -0.298, -0.094)],
	"left": [Vector2(-0.0037, 0.0193), -1.716, 0.905, Vector3(0.268, -0.432, 0.125)]}
const RING_AT := {"right": [0.696, 0.594, -0.226, -0.034], "left": [0.75, 0.6, 0.229, 0.253]}
## How far he kneels over to the crate, and where in it they are: each side of
## him, how far this side of its middle, and the rings' height (m).
const CRATE_KNEEL := 0.6
const CRATE_RINGS := Vector3(0.15, 0.5, -0.12)


## The lantern in the crate (its node, off the top layer) that's nearest to
## `at`; null when it's not Gary's packed crate.
static func _packed_by(cr: Node3D, at: Vector3) -> Node3D:
	var best: Node3D = null
	if cr == null or not is_instance_valid(cr):
		return best
	var top := -INF
	for l: Node in cr.get_children():
		if l.has_meta("packed") and (l as Node3D).visible:
			top = maxf(top, (l as Node3D).global_position.y)
	for l: Node in cr.get_children():
		if l.has_meta("packed") and (l as Node3D).visible and (l as Node3D).global_position.y > top - 0.08:
			if best == null or (l as Node3D).global_position.distance_to(at) < best.global_position.distance_to(at):
				best = l
	return best


## Down to the crate for `what` ({hand: lantern}), and up with it: each is one
## of those packed in the top of it, by its ring.
static func _from_crate(w: World, fig: Figure3D, hoist: Node3D, crate_at: Vector3, cr: Node3D, what: Dictionary) -> void:
	if fig == null:
		for hand: String in what:
			hoist.add_child(what[hand])
			(what[hand] as Node3D).position = HOOK_STAND + Vector3(0.15 if hand == "right" else -0.15, 1.2, 0)
		await Cine.wait(w, 0.45)
		return
	Cine.look(w, "player", crate_at)
	fig.kneel(0.55, CRATE_KNEEL, false, true)
	await Cine.wait(w, 0.5)
	var to_c := crate_at - w.player.global_position
	to_c.y = 0.0
	to_c = to_c.normalized()
	var left := Vector3.UP.cross(to_c)
	for hand: String in what:
		var l: Node3D = what[hand]
		w.add_child(l)
		var out := 1.0 if hand == "left" else -1.0
		var from := crate_at + left * CRATE_RINGS.x * out + Vector3(0, CRATE_RINGS.y, 0) + to_c * CRATE_RINGS.z
		var small := 1.0
		var packed := _packed_by(cr, from)
		if packed != null:
			from = packed.global_position
			small = CRATE_PACKED / 0.62     # (they're packed a size down, to go in: it's its own as it's lifted clear)
			packed.visible = false
		l.global_transform = Transform3D(Basis(Vector3.UP, fig.global_rotation.y + fig._yaw) * Basis.from_scale(Vector3.ONE * small), from)
		_fingers(fig, l, hand, RING_HELD[hand], 0.45, false, false, 0.014)
	await Cine.wait(w, 0.47)
	if not is_instance_valid(fig) or not is_instance_valid(w):
		return
	Sfx.prop("crate_lift")
	fig.rise(0.85)
	for hand: String in what:
		var r: Array = RING_AT[hand]
		_sheet_to(w, fig, what[hand], Transform3D(Basis(Vector3.UP, r[3]), fig.hold_point(r[0], r[1]) + Vector3(float(r[2]) * fig.stature(), 0, 0)), 0.95)
	await Cine.wait(w, 0.96)


## The player's three lanterns out of the crate and onto the Great Lantern's
## line, one press each; after the third, Bram's line, and all three hauled
## to the top hook.
static func _hang_three(w: World, crate_at := Vector3.INF, cr: Node3D = null) -> void:
	var v := village(w)
	var base := Vector3(0, v.height(0, 0), 0)
	var hoist: Node3D = v.get_meta("p1_hoist")
	var hook: Node3D = hoist.get_node("Hook")
	var pf = w.player_doll
	var fig := pf as Figure3D if pf is Figure3D else null
	var stand := base + HOOK_NEAR
	# (27 December, the bot's watch on things: three of them had hung in a row
	# in front of him with his two hands in the middle one. Now he's down to the
	# crate for two, a hand each by their rings, hangs them on the two ends, and
	# goes back for the last)
	var pick := w.player.global_position
	if crate_at == Vector3.INF:
		crate_at = pick + (base - pick).normalized() * CRATE_DOWN
		crate_at.y = pick.y
	var mine: Array = [own_lantern(v), own_lantern(v), own_lantern(v)]
	await _from_crate(w, fig, hoist, crate_at, cr, {"right": mine[0], "left": mine[1]})
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	# to the line's hook, the camera on him and the hook
	# (22 December: on the yoke and what hangs under it, a little longer a lens)
	var work_look := base + LOW_HOOK + (Vector3(0, 0.25, 0) if hoist_old else HOOK_WORK_LOOK)
	Cine.move(w, _hook_cam(w), work_look, 1.2, 40.0 if hoist_old else HOOK_WORK_LENS)
	await Cine.path(w, "player", [stand], 1.3)
	Cine.look(w, "player", stand + Vector3.FORWARD)
	await Cine.wait(w, 0.3)
	for k in 3:
		if k == 2:
			# back for the last; and Bram, beside him, before it goes up
			await Cine.path(w, "player", [pick], 1.5)
			await _from_crate(w, fig, hoist, crate_at, cr, {"right": mine[2]})
			await Cine.path(w, "player", [stand], 1.5)
			if not is_instance_valid(w) or not w.is_inside_tree():
				return
			Cine.look(w, "player", stand + Vector3.FORWARD)
			Cine.look(w, "bram", w.player.global_position)
			await w.run_steps(AT_GREEN, null)
			if not is_instance_valid(w) or not w.is_inside_tree():
				return
		# (17 December, the critic's 1: counted, as the satchel is: the same
		# sentence three times read as the game not having heard the press)
		await use(w, hook, ("hang_lanterns|%d/3" % (k + 1)) if k < 2 else "hang_last|3/3", 0.0, Vector3.INF, 0.4)
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
		var l: Node3D = mine[k]
		# (22 December) his hand carries it by its ring up and over to its hook
		# on the yoke (HANG_LIFT s: up past the hook's tip, HANG_OVER, and down
		# onto it); it drops the last of the way onto its cord and swings there.
		# One hook each: the end on his right with his right hand, the other with
		# his left, then, after Bram's line, the middle one, lowest.
		var at: int = HANG_ON[k]
		var hand: String = "left" if k == 1 else "right"
		var ring_at := hang_point(at)
		if l.has_meta("sheet_tween"):
			(l.get_meta("sheet_tween") as Tween).kill()
		l.reparent(hook)
		var from: Vector3 = l.position
		var rot0 := l.rotation
		var lift := hand_tween(l)
		lift.tween_method(func(u: float) -> void:
			var ez := smoothstep(0.0, 1.0, u)
			l.position = from.lerp(ring_at, ez) + Vector3(0, sin(ez * PI) * HANG_OVER, 0.05 * sin(ez * PI))
			l.rotation = rot0 * (1.0 - ez), 0.0, 1.0, HANG_LIFT).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await lift.finished
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
		# (his fingers off it as it drops onto its cord, not taken down with it)
		if fig != null:
			_sheet_off(fig, hand, 0.45)
		var drop := _hang_on(v, hook, l, at)
		hung_on_yoke += 1
		Sfx.prop("box_latch")
		if fig != null:
			await Cine.wait(w, 0.18)
		_swing(drop)
		await Cine.wait(w, HANG_SETTLE)
	# (in their places' order, whatever order they went up in: light_three)
	hook.set_meta("own", [mine[1], mine[0], mine[2]])
	# Corin sets off across the green as they go up, to where the player will
	# be when they're up: back by the crate, where the day has always met him
	var spot := GREEN_SPOT
	spot.y = v.height(spot.x, spot.z)
	corin_sets_off(w, spot)
	# (a step round to the stake, to haul)
	await _to_the_rope(w, base)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	var hc := _hook_cam(w)
	if hoist_old:
		Cine.drift(w, hc, hc + (hc - base - LOW_HOOK).normalized() * 2.2 + Vector3(0, -0.4, 0), base + LOW_HOOK + Vector3(0, 0.25, 0), base + TOP_HOOK, HAUL_SECS, 42.0)
		await _haul(w, 2.0 * _hang_notch(), 1.0, HAUL_SECS)
	else:
		# (the picture goes back and up with them, the three under the bar
		# all the way to the top hook)
		Cine.drift(w, hc, hc + (hc - base - LOW_HOOK).normalized() * 2.4 + Vector3(0, -0.5, 0), base + LOW_HOOK + HOOK_WORK_LOOK,
			base + TOP_HOOK + Vector3(0, -0.45, 0), HAUL_SECS, 42.0)
		await _haul(w, 0.0, 1.0, HAUL_SECS)
	await Cine.wait(w, 0.4 if hoist_old else 0.7)
	Game.set_flag("p1_hung")
	await Cine.path(w, "player", [spot], 1.3)


## The player lights his three at sundown (the night review's 21): the line
## paid out until they're in reach, one press each from the lowest up, and
## hauled back to the top hook, lit. Bram: "You hung them. You light them."
static func light_three(w: World) -> void:
	var v := village(w)
	if not Game.flag("p1_hung") or Game.flag("p1_lit"):
		return
	var hoist: Node3D = meta(v, "p1_hoist")
	if hoist == null:
		return
	var hook: Node3D = hoist.get_node("Hook")
	var mine: Array = []
	if hoist_old:
		for c in hook.get_children():
			if c.name.begins_with("OwnLantern") or c.has_meta("lit_by"):
				mine.append(c)
	else:
		# (22 December: on the yoke, lit across it: the west end's, the
		# middle one, the east end's; hung, they're the ends then the middle)
		var own: Array = hook.get_meta("own", [])
		if own.size() >= 3:
			mine = [own[0], own[2], own[1]]
	if mine.size() < 3:
		return
	if hoist_old:
		mine.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.position.y < b.position.y)   # lowest first
	var base := Vector3(0, v.height(0, 0), 0)
	var pf = w.player_doll
	var fig := pf as Figure3D if pf is Figure3D else null
	var stand := base + HOOK_STAND
	var notch := _hang_notch()
	put(w, "player", base + HAUL_STAND, base + HAUL_STAND + Vector3.FORWARD)
	# Bram where he stood that morning as they went up: beside the player
	# and a step behind, in the picture past his shoulder (a first try had
	# him east of the hook, off the picture's edge as he spoke)
	var spot := GREEN_SPOT
	var to_c := Vector3(-spot.x, 0, -spot.z).normalized()
	var bram_at := spot + to_c.cross(Vector3.UP).normalized() * 1.3 - to_c * 0.3
	bram_at.y = v.height(bram_at.x, bram_at.z)
	put(w, "bram", bram_at, stand)
	# (17 December, the afternoon review's 4: Corin at the edge of the light
	# by the carts, watching; he goes off towards the mill as the third
	# catches, so Bram's "Watched you light all three and went off without a
	# word" tells the player what he half-saw)
	_corin_watches(w, base)
	Cine.shot(w, _hook_cam(w), base + LOW_HOOK + (Vector3(0, 0.6, 0) if hoist_old else Vector3(0, 0.3, 0)), 42.0)
	await Cine.fade(w, 0.0, 0.6)
	await w.run_steps(LIGHT_THEM, null)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	w.hud.dialogue.close()
	# paid out until the lowest is in reach
	var hc := _hook_cam(w)
	var far := hc + (hc - base - LOW_HOOK).normalized() * 2.2 + Vector3(0, -0.4, 0)
	if hoist_old:
		Cine.drift(w, far, hc, base + TOP_HOOK, base + LOW_HOOK + Vector3(0, 0.6, 0), 2.6, 42.0)
		await _haul(w, 1.0, 2.0 * notch, 2.6)
	else:
		Cine.drift(w, far, hc, base + TOP_HOOK + Vector3(0, -0.45, 0), base + LOW_HOOK + HOOK_WORK_LOOK, 2.6, 42.0)
		await _haul(w, 1.0, 0.0, 2.6)
	# (his hands off the rope before he turns from it: he'd spun round with one
	# still on it, his arm right round behind him, 28 December)
	await Cine.wait(w, 0.42)
	await Cine.path(w, "player", [stand], 1.3)
	Cine.look(w, "player", base + LOW_HOOK)
	# a taper in his right hand
	var taper := Node3D.new()
	v.cyl(taper, 0.008, 0.008, 0.26, Vector3(0, 0.13, 0), v.mats.wood, 6)
	v.glow_sprite(taper, Vector3(0, 0.29, 0), Color(1.0, 0.7, 0.3), 0.16, 0.95)
	var tl := OmniLight3D.new()
	tl.light_color = Color(1.0, 0.68, 0.34)
	tl.light_energy = 0.9
	tl.omni_range = 2.4
	tl.position = Vector3(0, 0.3, 0)
	taper.add_child(tl)
	if fig != null:
		fig.in_palm(taper, "right", 0.01, 0.0)
	else:
		hoist.add_child(taper)
		taper.position = HOOK_STAND + Vector3(0, 1.3, 0)
	for k in 3:
		var l: Node3D = mine[k]
		await use(w, l, "light_lanterns|%d/3" % (k + 1), 0.0, Vector3.INF, 0.4)
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
		var to := Node3D.new()
		l.add_child(to)
		to.position = Vector3(0, -0.3, 0.1)
		if fig != null:
			fig.reach(null, to, 0.4)
		await Cine.wait(w, 0.5)
		light_own(v, l, 0.7)
		Sfx.prop("fire_flare", -12.0, 1.35)
		# (the critic's 7: and the green with it, a part at each: the stalls'
		# and the green's lanterns, then the bunting, then the windows)
		var grp: String = ["lantern", "bulb", "window"][k]
		if float(v.lamp_hold.get(grp, 1.0)) < 1.0:
			var up := w.create_tween()
			up.tween_method(func(x: float) -> void:
				if is_instance_valid(v):
					v.set_lamp_hold(grp, x), float(v.lamp_hold[grp]), 1.0, 1.1).set_trans(Tween.TRANS_SINE)
		await Cine.wait(w, 0.5)
		if fig != null:
			fig.let_go(0.25)
		to.queue_free()
		if k == 2:
			await _corin_goes(w, base)
		if k < 2 and hoist_old:
			var dn := w.create_tween()
			dn.tween_method(func(u: float) -> void: _set_hook(v, _hook_at(u)), (2 - k) * notch, (1 - k) * notch, 0.5).set_trans(Tween.TRANS_SINE)
			await dn.finished
	if fig != null:
		fig.hand_light(null)
	elif is_instance_valid(taper):
		taper.queue_free()
	Game.set_flag("p1_lit")
	var lit_look := base + LOW_HOOK + (Vector3(0, 0.6, 0) if hoist_old else HOOK_WORK_LOOK)
	Cine.shot(w, hc, lit_look, 42.0)
	await _to_the_rope(w, base)
	Cine.drift(w, hc, far, lit_look, base + TOP_HOOK + (Vector3.ZERO if hoist_old else Vector3(0, -0.45, 0)), HAUL_SECS, 42.0)
	await _haul(w, 0.0, 1.0, HAUL_SECS)
	await Cine.wait(w, 0.8)
	# Corin back on the race wall, where he's sat when the player gets there
	_corin_back(w)
	# (17 December, the critic's Prologue 7 and the build check's 4: Mr Hendry,
	# who stayed for the lighting (Gary's "2 b"), passing on the ring road with
	# his chair once the player has the green again, in the passing box; the
	# camera stays)
	AshfordDay.hendry_goes(w)


## Corin through the lighting (the afternoon review's 4): at the edge of the
## light by the carts, his face to the pole; as the third lantern catches,
## a short shot of him turning away towards the lane to the mill; after it,
## back on the race wall (AshfordDay._sit_corin), where the evening has him.
const CORIN_WATCHES := Vector3(-6.4, 0, -6.6)
const CORIN_GOES := Vector3(-3.6, 0, -8.6)


static func _corin_watches(w: World, base: Vector3) -> void:
	var cf = Cine.fig(w, "corin")
	if Cine.body(w, "corin") == null:
		return
	var v := village(w)
	if cf is Figure3D:
		(cf as Figure3D).stand(0.0)
		(cf as Figure3D).release(0.0)
	var at := CORIN_WATCHES
	at.y = v.height(at.x, at.z)
	put(w, "corin", at, base)
	Cine.body(w, "corin").set_meta("life_busy", true)


static func _corin_goes(w: World, base: Vector3) -> void:
	var cb := Cine.body(w, "corin")
	if cb == null:
		return
	var v := village(w)
	var at: Vector3 = cb.global_position
	var to := CORIN_GOES
	to.y = v.height(to.x, to.z)
	# the green from behind the lit lanterns, Corin small at its edge
	var from := base + Vector3(-1.6, 2.1, 1.6)
	Cine.shot(w, from, at + Vector3(0, 1.2, 0), 30.0)
	await Cine.wait(w, 0.7)
	Cine.path(w, "corin", [to], 1.2)
	await Cine.wait(w, 1.3)


static func _corin_back(w: World) -> void:
	var cb := Cine.body(w, "corin")
	if cb == null:
		return
	cb.remove_meta("life_busy")
	Cine.place(w, "corin", MillSet.spot(MillSet.CORIN), MillSet.spot(MillSet.CORIN) + Vector3.LEFT)
	AshfordDay._sit_corin(w)


## Bram goes back to his stool by the Lantern and sits.
static func bram_to_stool(w: World) -> void:
	var v := village(w)
	var seat := STOOL
	seat.y = v.height(seat.x, seat.z)
	var b := Cine.body(w, "bram")
	if b == null:
		return
	var bf = Cine.fig(w, "bram")
	# to where his feet will be once sat (he settles back onto it as he sits)
	var at := seat + BRAM_FACES * ((bf as Figure3D).seat_feet_ahead() if bf is Figure3D else 0.4)
	at.y = v.height(at.x, at.z)
	w.set_meta("bram_to_stool", true)
	await Cine.path(w, "bram", round_lantern(w, b.global_position, at), 1.5)
	if not is_instance_valid(w) or not is_instance_valid(b):
		return
	w.remove_meta("bram_to_stool")
	# (8 November: not waited for from the green any more, so a scene may
	# have taken his walk over before he got there, Ashford._bram_sets_off:
	# then he isn't sat down onto the stool from wherever he is)
	if Vector2(b.global_position.x - at.x, b.global_position.z - at.z).length() > 0.3:
		return
	await sit_down(w, "bram", seat, BRAM_FACES, STOOL_H, 0.5)
	w.set_meta("bram_seated", true)


## Into the inn's rooms: the moon and sky shut out (once: going from the
## attic to the taproom doesn't count twice, or outside() would restore the
## inside).
static func go_inside(v: AshfordVillage) -> void:
	if not v.has_meta("outside_env"):
		InnRooms.inside(v)


## The way across the green round the Great Lantern (ashford.gd's).
static func round_lantern(w: World, from: Vector3, to: Vector3) -> Array:
	return w.area.call("_round_lantern", w, from, to)


## The first of `cands` (camera spots) with nothing solid between it and
## `look`, and not inside anything (the people in the shot don't count), or
## the first if none is clear.
static func clear_cam(w: World, cands: Array, look: Vector3, people := ["player", "bram"]) -> Vector3:
	var space := w.get_world_3d().direct_space_state
	var skip: Array[RID] = []
	for who in people:
		var b := Cine.body(w, who)
		if b is CollisionObject3D:
			skip.append((b as CollisionObject3D).get_rid())
	# anyone else standing within a shoulder's width of the line of sight is
	# in the way (the extras have no bodies for the ray to hit, and a
	# villager just under the line still fills the bottom of the shot)
	var extras: Array = []
	var ex: Dictionary = w.get_meta("extras", {})
	for id in ex:
		var eb = ex[id].get("body", null)
		if eb != null and is_instance_valid(eb) and (eb as Node3D).is_visible_in_tree():
			extras.append((eb as Node3D).global_position)
	for n in w.npcs:
		if not (String(n.def.id) in people) and (n.body as Node3D).is_visible_in_tree():
			extras.append((n.body as Node3D).global_position)
	for c: Vector3 in cands:
		if c.y < Cine.ground(w, c) + 0.6:
			continue
		var q := PhysicsRayQueryParameters3D.create(c, look)
		q.exclude = skip
		q.hit_from_inside = true
		if not space.intersect_ray(q).is_empty():
			continue
		var a2 := Vector2(c.x, c.z)
		var b2 := Vector2(look.x, look.z)
		var blocked := false
		for e: Vector3 in extras:
			var e2 := Vector2(e.x, e.z)
			if e2.distance_to(Geometry2D.get_closest_point_to_segment(e2, a2, b2)) < 0.45 and e2.distance_to(b2) > 0.8:
				blocked = true
				break
		if not blocked:
			return c
	return cands[0]


## When the talk that took the camera is over (and any game in it), the
## camera goes back behind the player, if nothing else has taken it home.
static func _home_after_talk(w: World) -> void:
	await w.get_tree().process_frame
	while is_instance_valid(w) and w.is_inside_tree() and w.busy:
		await w.get_tree().process_frame
	if is_instance_valid(w) and w.is_inside_tree() and w.cine and not w.busy:
		await home(w, 0.8)


## Cine.two_shot from whichever side of the pair has nothing solid in the way.
static func two_shot(w: World, a_who: String, b_who: String, dist: float, height: float, fov: float) -> void:
	var cam := two_shot_cam(w, Cine.body(w, a_who).global_position, Cine.body(w, b_who).global_position, dist, height, [a_who, b_who])
	Cine.shot(w, cam[0], cam[1], fov)


## The two-shot's camera for two people standing at `a` and `b`: [where it
## stands, what it looks at], from whichever side of the pair has nothing
## solid in the way (a glide can be aimed at it before the second of them
## has got there: corin_calls).
static func two_shot_cam(w: World, a: Vector3, b: Vector3, dist: float, height: float, people: Array) -> Array:
	var mid := (a + b) * 0.5
	var d := b - a
	d.y = 0.0
	var perp := d.normalized().cross(Vector3.UP).normalized()
	var look := mid + Vector3(0, 1.3, 0)
	var at := clear_cam(w, [mid + perp * dist + Vector3(0, height, 0), mid - perp * dist + Vector3(0, height, 0),
		mid + perp * dist * 0.8 + Vector3(0, height + 0.8, 0), mid - perp * dist * 0.8 + Vector3(0, height + 0.8, 0)],
		look, people)
	return [at, look]


## Puts someone on a spot, on the ground there (out of a room below the
## village, too), facing `face_to`.
static func put(w: World, who: String, at: Vector3, face_to = null) -> void:
	var b := Cine.body(w, who)
	if b == null:
		return
	if at.y > -20.0:
		at.y = village(w).height(at.x, at.z)
	b.global_position = at
	Cine.place(w, who, at, face_to)


## The camera back behind the player, its lens back to the game's.
static func home(w: World, secs := 0.9) -> void:
	var tw := w.create_tween()
	tw.tween_property(w.cam, "fov", World.CAM_FOV, secs)
	await w.cine_home(secs)


# ============================================================== on the green ===

## The scenes ashford.gd's talk trees call for ({"scene": name}). True if
## the name was one of these.
static func scene(name: String, w: World) -> bool:
	match name:
		"p1_unmute":
			mute_all_but(w, [])
			coach(w).light("")
			Game.set_flag("objective_key", "")
		"attic_look_round":
			await look_round(w)
		"attic_look_bed":
			await look_bed(w)
		"attic_look_back":
			await look_back(w)
		"attic_collar_up":
			w.hud.dialogue.close()
			w.set_meta("p1_collar", await collar_up(w, true))
		"attic_collar_settle":
			w.hud.dialogue.close()
			await collar_settle(w, w.get_meta("p1_collar", {}))
			w.remove_meta("p1_collar")
		"bar_collar_up":
			w.hud.dialogue.close()
			await collar_up(w, false)
		"rag_stops":
			# his hand stops on the rag and he looks at the boy, a beat
			# before he says anything
			rag_still = true
			Cine.look(w, "bram", w.player.global_position)
			await Cine.wait(w, 0.9)
		"rag_goes_on":
			# and back to the oak, not looking up
			await Cine.wait(w, 0.5)
			rag_still = false
			await Cine.wait(w, 0.4)
		"bram_stops":
			var st: Array = w.get_meta("p1_stacking", [false, false])
			st[1] = true
			Cine.look(w, "bram", w.player.global_position)
			await Cine.wait(w, 0.7)
		"bram_next_lantern":
			# the player says nothing; he picks up the next lantern
			await Cine.wait(w, 1.6)
			var st2: Array = w.get_meta("p1_stacking", [false, false])
			st2[1] = false
			await Cine.wait(w, 0.9)
		"bram_stars":
			var bf = Cine.fig(w, "bram")
			if bf is Figure3D:
				(bf as Figure3D).hold("look_up", 0.8, 0.4)
				await Cine.wait(w, 3.2)
				(bf as Figure3D).release(0.5)
		"tam_lift":
			await tam_lift(w)
		"tam_carry":
			await use(w, _stall_mark(w), "barrel", 0.0, Vector3.INF, 0.7)
			await tam_carry(w)
		"tam_letter_out":
			await tam_letter_out(w)
		"tam_letter_read":
			await tam_letter_read(w)
		"letter_back":
			await letter_back(w)
		"tam_folds":
			await tam_pockets(w, true)
		"tam_pockets":
			await tam_pockets(w, false)
		"nell_face":
			nell_sit(w)
			# the two of them, framed (the game's own camera stayed up over
			# the green, Nell small behind the bunting)
			two_shot(w, "player", "nell", 2.7, 1.1, 38.0)
			_home_after_talk(w)
		"nell_pats":
			await nell_pats(w)
		"nell_sit":
			await sit_with_nell(w)
		"nell_watches":
			await nell_watches(w)
		"nell_stand":
			await nell_stand(w)
		"tilly_up":
			await tilly_up(w)
		"moth_wake":
			await moth_wake(w)
		"tilly_leans":
			await tilly_leans(w)
		"corin_calls":
			await corin_calls(w)
		"corin_letter_out":
			await corin_letter_out(w)
		"corin_letter_looks":
			await corin_letter_looks(w)
		"corin_letter_read":
			await corin_letter_read(w)
		"corin_letter_back":
			await corin_letter_back(w)
		"corin_letter_two_goes":
			await corin_letter_two_goes(w)
		"corin_letter_away":
			await corin_letter_away(w)
		"corin_glances":
			await corin_glances(w)
		"beat":
			await beat(w, "corin")
		"corin_grin":
			await corin_grin(w)
		"drum_to_player":
			await drum_to(w, true)
		"drum_to_corin":
			await drum_to(w, false)
		_:
			return false
	return true


## A marker over the stall where the barrel goes (what lights up to tap).
static func _stall_mark(w: World) -> Node3D:
	var v := village(w)
	var m: Node3D = meta(v, "p1_stall_mark")
	if m == null:
		m = Node3D.new()
		m.name = "StallMark"
		v.get_meta("p1_root").add_child(m)
		v.set_meta("p1_stall_mark", m)
	m.global_position = v.barrel_spot + Vector3(0, 0.9, 0)
	return m


# ------------------------------------------------------------- Tam's barrel ---

## Tam and the player take an end of the last cider barrel each and lift it
## between them (they carry it once the player taps the stall: tam_carry).
static func tam_lift(w: World) -> void:
	var v := village(w)
	var tam = w._npc_by_id("tam")
	var b: Node3D = v.tam_barrel
	if b == null or tam == null:
		return
	var start := b.global_position - Vector3(0, AshfordVillage.BARREL_HALF, 0)
	var spot := v.barrel_spot
	var dir := spot - start
	dir.y = 0.0
	dir = dir.normalized()
	var side := dir.cross(Vector3.UP).normalized()
	if side.dot(w.cam.global_transform.basis.x) < 0.0:
		side = -side   # the player takes the end nearer the camera's right
	var end := spot - dir * 0.75
	var held := 0.7
	w.cine = true
	# from the side, the barrel and the stall both in the shot (the stall is
	# what the player taps), with nothing solid in the way
	var half := start.lerp(spot, 0.42)
	var back := maxf(5.5, start.distance_to(spot) * 1.1)
	var cam_at := clear_cam(w, [half + side * back + Vector3(0, 2.0, 0), half - side * back + Vector3(0, 2.0, 0),
		half + side * back * 0.8 - dir * 1.5 + Vector3(0, 3.2, 0), half - side * back * 0.8 - dir * 1.5 + Vector3(0, 3.2, 0)],
		half + Vector3(0, 0.9, 0), ["player", "tam"])
	Cine.move(w, cam_at, half + Vector3(0, 0.9, 0), 1.0, 50.0)
	var mine := start + side * held
	var his := start - side * held
	Cine.path(w, "player", [mine], maxf(0.6, w.player.global_position.distance_to(mine) / 0.8))
	await Cine.path(w, "tam", [his], maxf(0.6, tam.body.global_position.distance_to(his) / 0.8))
	w.player_doll.look_toward(start, w.cam)
	tam.doll.look_toward(start, w.cam)
	await Cine.wait(w, 0.25)
	var b0 := b.basis
	var lifted := Basis(dir, PI * 0.5)
	var holds := []
	for who in [[w.player_doll, 1.0], [tam.doll, -1.0]]:
		var f = who[0]
		if f is Figure3D:
			var e: Vector3 = side * float(who[1])
			var grips := []
			for fwd in [1.0, -1.0]:
				var g := Node3D.new()
				g.name = "BarrelGrip"
				b.add_child(g)
				g.position = lifted.inverse() * (e * (AshfordVillage.BARREL_HALF - 0.05) + dir * 0.17 * fwd - Vector3(0, 0.07, 0))
				grips.append(g)
			var left_fwd: bool = (-e).cross(Vector3.UP).dot(dir) < 0.0
			(f as Figure3D).pose("lift", 0.45, 0.35)
			(f as Figure3D).reach(grips[0] if left_fwd else grips[1], grips[1] if left_fwd else grips[0], 0.45)
			holds.append_array(grips)
	if not holds.is_empty():
		await Cine.wait(w, 0.3)
	var tw := w.create_tween().set_parallel(true)
	tw.tween_property(b, "global_position", start + Vector3(0, 0.95, 0), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_method(func(u: float) -> void: b.basis = Basis(b0.get_rotation_quaternion().slerp(lifted.get_rotation_quaternion(), u)), 0.0, 1.0, 0.5)
	await tw.finished
	for f in [w.player_doll, tam.doll]:
		if f is Figure3D:
			(f as Figure3D).release(0.25)
	w.set_meta("p1_barrel", {"start": start, "end": end, "dir": dir, "side": side, "held": held, "lifted": lifted,
		"holds": holds, "cam_at": cam_at})


## They carry it over to the stall, side by side, and set it down. Tam
## doesn't let go of it straight away.
static func tam_carry(w: World) -> void:
	var v := village(w)
	var tam = w._npc_by_id("tam")
	var b: Node3D = v.tam_barrel
	var s: Dictionary = w.get_meta("p1_barrel", {})
	if b == null or tam == null or s.is_empty():
		return
	w.busy = true
	w.cine = true
	var start: Vector3 = s.start
	var end: Vector3 = s.end
	var dir: Vector3 = s.dir
	var side: Vector3 = s.side
	var held: float = s.held
	var lifted: Basis = s.lifted
	var cam_at: Vector3 = s.cam_at
	var spot := v.barrel_spot
	var secs := maxf(2.2, start.distance_to(end) / 1.7)
	var pace := start.distance_to(end) / secs
	for f in [w.player_doll, tam.doll]:
		if f is Figure3D:
			(f as Figure3D).pace = pace
	w.player_doll.walking = true
	tam.doll.walking = true
	w.player_doll.face(dir, w.cam)
	tam.doll.face(dir, w.cam)
	var pb: Node3D = w.player
	var tb: Node3D = tam.body
	var carry := w.create_tween()
	carry.tween_method(func(u: float) -> void:
		var c := start.lerp(end, u)
		var bob := absf(sin(u * secs * 5.2)) * 0.035
		b.global_position = c + Vector3(0, 0.95 + bob, 0)
		pb.global_position = c + side * held
		tb.global_position = c - side * held, 0.0, 1.0, secs)
	var half := start.lerp(spot, 0.42)
	Cine.drift(w, cam_at, cam_at + dir * 0.6, half + Vector3(0, 0.9, 0), end + Vector3(0, 0.85, 0), secs)
	await carry.finished
	w.player_doll.walking = false
	tam.doll.walking = false
	for f in [w.player_doll, tam.doll]:
		if f is Figure3D:
			(f as Figure3D).pace = 0.0
	# down on its end beside the others; the player lets go as it lands, Tam not yet
	if w.player_doll is Figure3D:
		(w.player_doll as Figure3D).let_go(0.3)
	var up_basis := Basis(Vector3.UP, 0.4)
	var down := w.create_tween().set_parallel(true)
	down.tween_property(b, "global_position", spot + Vector3(0, AshfordVillage.BARREL_HALF + 0.25, 0), 0.35).set_trans(Tween.TRANS_SINE)
	down.tween_method(func(u: float) -> void: b.basis = Basis(lifted.get_rotation_quaternion().slerp(up_basis.get_rotation_quaternion(), u)), 0.0, 1.0, 0.35)
	await down.finished
	var thud := w.create_tween()
	thud.tween_property(b, "global_position", spot + Vector3(0, AshfordVillage.BARREL_HALF, 0), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await thud.finished
	v.dust_puff(spot)
	w.shake(0.12)
	w.player_doll.look_toward(tb.global_position, w.cam)
	# Tam's hands stay on the barrel a moment, the camera on him
	var tam_at := tb.global_position + Vector3(0, 1.1, 0)
	Cine.move(w, clear_cam(w, [spot + side * 2.6 + dir * 1.8 + Vector3(0, 1.6, 0), spot + side * 2.6 - dir * 1.8 + Vector3(0, 1.6, 0),
		spot - side * 2.6 - dir * 1.8 + Vector3(0, 1.6, 0), spot - side * 2.6 + dir * 1.8 + Vector3(0, 1.6, 0)], tam_at, ["player", "tam"]),
		tam_at, 0.9, 36.0)
	await Cine.wait(w, 1.6)
	if tam.doll is Figure3D:
		(tam.doll as Figure3D).let_go(0.4)
	for g in s.holds:
		(g as Node).queue_free()
	w.remove_meta("p1_barrel")
	tam.doll.look_toward(pb.global_position, w.cam)
	await Cine.wait(w, 0.4)
	two_shot(w, "player", "tam", 3.4, 1.5, 36.0)


# -------------------------------------------------------------- Tam's letter ---

## How somebody has a letter (27 December, Gary: "holding tams letter hand goes
## through"). Every letter was held between two flat palms laid to its sides,
## the fingers then curled, through the paper; and it went from one to the
## other by being taken off the one and put down in front of the other, 30 cm
## through the air. Now it's in fingers and thumbs all the way
## (Figure3D.pinch): out of the pocket, held out in one hand, the other's hand
## on it before the first lets go.
##
## Each: where it's held in their own frame (how far ahead and how far below the
## shoulder, in arms; Figure3D.hold_point) and its turn, for a camera on their
## right (turned about for one on their left); and each hand on it: where its
## fingertips press, the way they point (radians up from straight across), the
## hand's lean, and the elbow (out, up from the shoulder, ahead; m). Searched
## for: nothing through the paper (tests/things_watch.gd) and every joint of
## the arm where an arm goes (tests/arm_limits.gd).
const SHEETS := {
	# reading it, opened out: turned enough for the camera to have its face
	"read": {"at": [0.379, 0.2], "turn": Vector3(-0.35, -0.65, 0.0), "size": 1.5,
		"left": [Vector2(0.0422, -0.0070), 0.483, 1.05, Vector3(0.256, -0.234, 0.169)],
		"right": [Vector2(-0.0555, -0.0331), 0.2, 0.944, Vector3(0.249, -0.439, 0.127)]},
	# held up in front of him, his elbows under it: Tam's, and Corin's
	"tam": {"at": [0.422, 0.201], "turn": Vector3(-0.35, -0.6, 0.0), "size": 1.0,
		"left": [Vector2(0.0373, -0.0271), 0.538, 0.482, Vector3(0.209, -0.321, 0.033)],
		"right": [Vector2(-0.0480, -0.0114), 1.4, 0.238, Vector3(0.1, -0.324, 0.210)]},
	# (1 January: his left elbow was in by his side and behind him, and since his new
	# body of 30 December that's 4.8 cm of his forearm inside his ribs as he holds it.
	# Out and down, clear of him, and his wrist no longer 8 degrees further back than
	# a wrist goes: tests/pocket_reach_peek.tscn `search_hold`.)
	"corin": {"at": [0.426, 0.18], "turn": Vector3(-0.35, -0.6, 0.0), "size": 1.0,
		"left": [Vector2(0.0350, -0.0311), 0.750, 0.832, Vector3(0.4, -0.4, 0.05)],
		"right": [Vector2(-0.0403, -0.0246), 0.298, 0.473, Vector3(0.410, -0.550, -0.192)]},
}
## Held out by the one and taken by the other, each with their right hand:
## (m ahead of the player and up, the letter's turn in the player's own frame),
## and the two hands.
const SHEET_GIVEN := [0.341, 1.179, Vector3(0.25, -0.45, 0.0)]
const SHEET_GIVE_ME := [Vector2(-0.0354, -0.0328), 0.300, 0.817, Vector3(0.150, -0.451, 0.031)]
const SHEET_GIVE_TAM := [Vector2(-0.0392, -0.0239), 0.222, 0.990, Vector3(0.363, -0.347, -0.154)]
## (Corin's: as he holds it to read from, SHEETS, reaching out with it. With Tam's,
## which is found for a hand of a middle finger and a thumb, his ring finger went
## through the paper going over and coming back. 29 December, the bot's)
const SHEET_GIVE_CORIN := [Vector2(-0.0403, -0.0246), 0.298, 0.473, Vector3(0.363, -0.347, -0.154)]


## Tilly's card, a small one, its face up to whoever she shows it to: in both of
## hers, held out in the one, taken from her, and kept (_fingers).
const CARD_SHOWN := {"left": [Vector2(0.0289, 0.0050), -1.366, 0.260, Vector3(0.1, -0.141, -0.130)],
	"right": [Vector2(-0.0126, -0.0183), -1.381, 0.322, Vector3(0.129, -0.196, -0.132)]}
## (29 December: her elbow under it. Up and out, her upper arm was turned right
## round in its socket, and nobody'd been near enough to see: talks are filmed
## from closer now)
const CARD_OUT := {"right": [Vector2(0.006, -0.022), -1.4, 0.6, Vector3(0.15, -0.35, -0.1)]}
const CARD_TAKE := [Vector2(-0.0101, 0.0114), 0.707, 1.025, Vector3(0.266, -0.464, -0.121)]
const CARD_KEEP := [Vector2(-0.0018, -0.0152), 0.431, 0.912, Vector3(0.060, -0.264, -0.209)]
const CARD_KEEP_AT := [0.51, 0.283, -0.0557, Vector3(-0.2, -0.5, 0.0)]


## Her card in Tilly's hands, shown or held out.
static func card_in_hers(f: Figure3D, holder: Node3D, how: Dictionary, secs: float) -> void:
	var c := holder.get_node("Card") as Node3D
	for hand: String in ["left", "right"]:
		if how.has(hand):
			_fingers(f, c, hand, how[hand], secs, false, true, 0.003)
		else:
			_sheet_off(f, hand, secs)


## ... and out of them into the player's: his fingers on it, hers off, and up
## to him to be looked at.
static func card_over(w: World, holder: Node3D, hers: Figure3D, me: Figure3D) -> void:
	var c := holder.get_node("Card") as Node3D
	_fingers(me, c, "right", CARD_TAKE, 0.5, true, false, 0.003)
	await Cine.wait(w, 0.54)
	if not is_instance_valid(holder) or not is_instance_valid(hers) or not is_instance_valid(me):
		return
	_sheet_off(hers, "left", 0.45)
	_sheet_off(hers, "right", 0.45)
	await Cine.wait(w, 0.24)
	if not is_instance_valid(holder):
		return
	var b := Basis.from_euler(CARD_KEEP_AT[3]) * Basis(Vector3.UP, PI) * c.basis.orthonormalized().inverse()
	var to := Transform3D(b.scaled_local(holder.scale), me.hold_point(CARD_KEEP_AT[0], CARD_KEEP_AT[1]) + Vector3(float(CARD_KEEP_AT[2]) * me.stature(), 0, 0))
	_fingers(me, c, "right", CARD_KEEP, 0.7, true, false, 0.003)
	await _sheet_to(w, me, holder, to, 0.8).finished


## Which side of somebody the camera is: 1 their left, -1 their right.
static func _cam_side(w: World, f: Figure3D) -> float:
	return -1.0 if f.to_own(w.cam.global_position).x < 0.0 else 1.0


## One of somebody's hands on a sheet as a hold has it. `side`: the camera's
## (_cam_side). `other`: they've its other face to them (it's the player's, given
## him by Tam: its seal's to him till it's opened).
static func _sheet_hand(f: Figure3D, l: Node3D, how, side: float, hand: String, secs: float, other := false) -> void:
	if how is Array:
		_fingers(f, l, hand, how, secs, other, false)
	elif side < 0.0:
		_fingers(f, l, hand, SHEETS[how][hand], secs, other, false)
	else:
		var h: Array = SHEETS[how]["right" if hand == "left" else "left"]
		_fingers(f, l, hand, [Vector2(-(h[0] as Vector2).x, (h[0] as Vector2).y), h[1], h[2], h[3]], secs, other, false)


## Somebody's fingers and thumb on a sheet, `h`: [where the fingertips press on
## it (x to their left, y up it), the way they point in from their own side
## (radians up from straight across), the hand's lean, the elbow (out, up from
## the shoulder, ahead; m)], all as they see it. `other`: it's its back they have
## to them, its x the other way. `under`: their thumb's on the side away from
## them (a card held out on the fingers, its face up: Tilly's).
static func _fingers(f: Figure3D, l: Node3D, hand: String, h: Array, secs: float, other := false, under := false, thick := 0.006) -> void:
	var sx := 1.0 if hand == "left" else -1.0
	var at: Vector2 = h[0]
	var ang: float = h[1]
	var turned := -1.0 if other else 1.0
	f.pinch(hand, l, Vector3(at.x * turned, at.y, 0.0), Vector3(-sx * cos(ang) * turned, sin(ang), 0.0),
		Vector3(0, 0, -turned * (-1.0 if under else 1.0)), secs, h[2], thick)
	var el: Vector3 = h[3]
	f.elbow(hand, Vector3(el.x * sx, f._shoulder + el.y * f.stature(), el.z), secs)


## A hand to a letter in the pocket across their chest from it (and taking it
## back there): its own hold, POCKETS, found with the letter in the pocket (where
## the fingertips press as the hold has them; the way they point, the hand's lean
## and the elbow its own). (1 January 2027, Gary: "Corins arm distorts when he
## takes letter out of his pocket". It had the hold he reads it in, whose elbow
## for Corin's left is in by his side and behind him: right for a letter held out
## in front of him, and with his hand on his own chest the only place that left
## his elbow was inside it. Measured: his elbow 12 cm behind the middle of his
## chest, the middle of his forearm 2 cm from it, his sleeve drawn through his
## ribs after it, and his forearm rolled 13 degrees further than an arm turns.
## Now his elbow's out ahead of his ribs on its own side, 29 cm from the middle of
## him, his forearm across his front, no joint past where an arm goes.
## tests/pocket_reach_peek.tscn: `search` found it, `old` is how it was.)
const POCKETS := {
	"corin": {"left": [Vector2(0.0350, -0.0311), 1.35, 0.3, Vector3(0.2, -0.1, 0.2)]},
}


## How long a letter takes going back to a pocket across their chest, and a hand
## coming off it there (s).
const POCKET_BACK := 0.9
const POCKET_OFF := 0.7


static func _pocket_hand(f: Figure3D, l: Node3D, how: String, hand: String, secs: float, h = null) -> void:
	if h == null:
		h = (POCKETS.get(how, {}) as Dictionary).get(hand)
	if h == null:
		_sheet_hand(f, l, how, POCKET_SIDE, hand, secs)
	else:
		_fingers(f, l, hand, h as Array, secs, false, false)


## A sheet to where a hold has it, in their own frame.
static func _sheet_at(f: Figure3D, how: String, side: float, other := false) -> Transform3D:
	var s: Dictionary = SHEETS[how]
	var t: Vector3 = s.turn
	var b := Basis.from_euler(Vector3(t.x, absf(t.y) * side, t.z))
	if other:
		b = b * Basis(Vector3.UP, PI)
	return Transform3D(b.scaled_local(Vector3.ONE * float(s.size)), f.hold_point(s.at[0], s.at[1]))


## ... and moved there over `secs`, in whoever's hands it is (their hands stay
## on it: Figure3D.pinch). `to` is in `f`'s own frame.
static func _sheet_to(w: World, f: Figure3D, l: Node3D, to: Transform3D, secs: float) -> Tween:
	_sheet_free(l)
	if l.get_parent() == null:
		f._pivot.add_child(l)
	else:
		l.reparent(f._pivot, true)
	var from := l.transform
	var q0 := from.basis.orthonormalized().get_rotation_quaternion()
	var q1 := to.basis.orthonormalized().get_rotation_quaternion()
	var s0 := from.basis.get_scale()
	var s1 := to.basis.get_scale()
	if l.has_meta("sheet_tween") and l.get_meta("sheet_tween") is Tween and (l.get_meta("sheet_tween") as Tween).is_valid():
		(l.get_meta("sheet_tween") as Tween).kill()
	var tw := hand_tween(l)
	tw.tween_method(func(k: float) -> void:
		l.transform = Transform3D(Basis(q0.slerp(q1, k)).scaled_local(s0.lerp(s1, k)), from.origin.lerp(to.origin, k)), 0.0, 1.0, maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	l.set_meta("sheet_tween", tw)
	return tw


## A tween for something in somebody's fingers: worked before the frame's bodies
## are, so their hands go with it and not a frame behind (a thumb a centimetre
## into the paper all the way up; tests/things_watch.gd).
static func hand_tween(l: Node3D) -> Tween:
	return l.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)


## Off whatever bone it's fixed to, where it is.
static func _sheet_free(l: Node3D) -> void:
	var ba := l.get_parent()
	if ba is BoneAttachment3D:
		l.reparent(ba.get_parent().get_parent(), true)
		(ba as Node).queue_free()


## Which side of it the seal's on: folded, the outside; opened out, the back.
static func _sheet_seal(l: Node3D, front: bool, secs: float) -> void:
	var wax := l.get_node_or_null("Seal") as Node3D
	if wax == null:
		return
	var z := absf(wax.position.z) * (1.0 if front else -1.0)
	var tw := l.create_tween()
	tw.tween_property(wax, "scale", Vector3.ONE * 0.02, secs * 0.5)
	tw.tween_callback(func() -> void: wax.position.z = z)
	tw.tween_property(wax, "scale", Vector3.ONE, secs * 0.5)


## Where a letter changes hands: between them, in the world.
static func _sheet_between(w: World, me: Figure3D) -> Transform3D:
	var t: Vector3 = SHEET_GIVEN[2]
	var b := Basis.from_euler(Vector3(t.x, t.y if _cam_side(w, me) < 0.0 else 0.0, t.z))
	var own := Transform3D(b * Basis(Vector3.UP, PI), Vector3(0.0, SHEET_GIVEN[1], SHEET_GIVEN[0]))
	return me._pivot.global_transform * own


## A hand off a letter, the arm its own again.
static func _sheet_off(f: Figure3D, hand: String, secs: float) -> void:
	f.unpinch(hand, secs)
	f.elbow(hand, Vector3.INF, secs)


## A hand off the top of what it's set down in somebody else's: open, up off it
## and back towards themselves, and only then down to their side (straight down,
## it went through the hand that had it).
static func hand_up_off(w: World, f: Figure3D, hand: String, secs := 0.4) -> void:
	var l := f.pinching(hand)
	if l == null:
		return
	var ghost := Node3D.new()
	w.add_child(ghost)
	ghost.global_transform = l.global_transform
	var e: Dictionary = f._pinches[hand]
	e["node"] = ghost
	var from := ghost.global_position
	var to := from + Vector3(0, 0.1, 0) * f.stature() - f.facing() * 0.13 * f.stature()
	var tw := hand_tween(ghost)
	tw.tween_method(func(u: float) -> void:
		ghost.global_position = from.lerp(to, smoothstep(0.25, 1.0, u)) + Vector3(0, 0.03 * sin(PI * u), 0)
		if is_instance_valid(f):
			f.pinch_now(hand, e.at, e.into, e.lean, 1.0 - smoothstep(0.0, 0.35, u)), 0.0, 1.0, secs)
	await tw.finished
	if is_instance_valid(f):
		_sheet_off(f, hand, 0.45)
	_free_after(ghost, 0.8)


## He takes the letter out of his shirt pocket and holds it up in front of him:
## his right hand to the pocket, the letter out in it, his left on its other
## edge.
static func tam_letter_out(w: World) -> void:
	var v := village(w)
	var tf = Cine.fig(w, "tam")
	var l = meta(w, "tam_letter")
	if l == null or not is_instance_valid(l):
		l = letter(v)
		w.set_meta("tam_letter", l)
		if tf is Figure3D:
			attach(tf, "Spine2", l, POCKET, POCKET_ROT)
	if tf is Figure3D:
		var f := tf as Figure3D
		f.look_toward(w.player.global_position, w.cam)
		f.hand_light(null)
		f.release(0.35)
		# (his arm down out of what he was saying, and then to the pocket: sent
		# there straight from a gesture, it went 40 cm in a picture. 29 December)
		await Cine.wait(w, 0.4)
		if not is_instance_valid(f) or not is_instance_valid(l):
			return
		await _letter_out_of(w, f, l as Node3D, "right", 0.8)
		return
	var tb := Cine.body(w, "tam")
	if (l as Node3D).get_parent() != null:
		(l as Node3D).get_parent().remove_child(l)
	tb.add_child(l)
	(l as Node3D).position = Vector3(0.3, 1.1, 0.35)
	await Cine.wait(w, 0.6)


## A letter out of a pocket with `hand`, and up in front of them in both, `secs` to
## get to it.
## (29 December, tests/pose_watch.gd: at the pocket the hold's the hand's own,
## whichever side the camera's on. Mirrored for a camera on the other side, Tam's
## right hand went in through his collar, at ten metres a second.)
const POCKET_SIDE := -1.0
static func _letter_out_of(w: World, f: Figure3D, l: Node3D, hand: String, secs := 0.45) -> void:
	var side := _cam_side(w, f)
	_pocket_hand(f, l, f._model_name, hand, secs)
	await Cine.wait(w, secs + 0.01)
	if not is_instance_valid(f) or not is_instance_valid(l):
		return
	_sheet_hand(f, l, f._model_name, side, hand, 0.45)
	_sheet_to(w, f, l, _sheet_at(f, f._model_name, side), 0.5)
	await Cine.wait(w, 0.3)
	if is_instance_valid(f) and is_instance_valid(l):
		_sheet_hand(f, l, f._model_name, side, "left" if hand == "right" else "right", 0.4)
	await Cine.wait(w, 0.42)


## ... and back into it: the other hand off, the letter down to the pocket
## (`at`, in the bone's own space) at `size`, and `hand` off it.
static func _letter_into(w: World, f: Figure3D, l: Node3D, hand: String, bone: String, at: Vector3, rot: Vector3, size: float) -> void:
	_sheet_off(f, "left" if hand == "right" else "right", 0.3)
	var b := f._skel.find_bone(bone)
	if b >= 0:
		var own := f._pivot.global_transform.affine_inverse() * f._skel.global_transform * f._skel.get_bone_global_pose(b)
		var to := own * Transform3D(Basis.from_euler(rot).scaled_local(Vector3.ONE * size), at)
		# (1 January: across his chest to it, his elbow comes further than it did
		# when it was tucked in by his side. In half a second it was moving at
		# 1.7 m/s, and a frame's hitch in it showed: the bot's "from 1.7 m/s to a
		# dead stop in one frame". Unhurried, as anyone pockets a letter they've
		# been asked to leave be.)
		var go := POCKET_BACK if (POCKETS.get(f._model_name, {}) as Dictionary).has(hand) else 0.5
		_pocket_hand(f, l, f._model_name, hand, go - 0.05)
		await _sheet_to(w, f, l, to, go).finished
		if not is_instance_valid(f) or not is_instance_valid(l):
			return
	# (his fingers off it, then it's the pocket's: the other way round they went
	# with it for a frame as it changed hands, 4 cm. 29 December)
	_sheet_off(f, hand, 0.7)
	await Cine.wait(w, 0.75)
	if not is_instance_valid(f) or not is_instance_valid(l):
		return
	attach(f, bone, l, at, rot)
	l.scale = Vector3.ONE * size
	await Cine.wait(w, 0.2)


# ------------------------------------------------------------ Corin's letter ---
## (22 December, Gary: "Think there should be more dialogue over corins
## letter".) Asked what's tucked in his coat, Corin named it and went
## straight on to "I put your name down": the letter itself stayed in his
## pocket, and the thing he's proudest of and most afraid of took two boxes.
## Now it comes out (corin_letter_out: out of his coat's pocket into both
## hands, held up between them, as Tam holds his); he can be asked about it
## while it's out; asked to let it be read he hands it over (corin_letter_read,
## since 29 December), and it goes back where it lives before the talk moves on
## (corin_letter_away).
## `letter_out`: how many times it's come out (the tests').
static var letter_out := 0


static func corin_letter_out(w: World) -> void:
	var cf = Cine.fig(w, "corin")
	var l = meta(w, "corin_letter")
	if not (cf is Figure3D) or l == null or not is_instance_valid(l):
		await Cine.wait(w, 0.5)
		return
	var f := cf as Figure3D
	f.look_toward(w.player.global_position, w.cam)
	letter_out += 1
	# (it's in the pocket on his right: his left hand's across him to it)
	await _letter_out_of(w, f, l as Node3D, "left")


## "Go on, then. Mind the seal.": into the player's hands, and up on the screen
## to be read, a whole page of it, for as long as he likes. (29 December, Gary:
## "when you ask to read the letter he never gives you the letter and you never
## read anything". From 22 December he'd held it out and kept hold of it, his
## thumb over the foot of the page.) `corin_read`: how many times (the tests').
static var corin_read := 0
static func corin_letter_read(w: World) -> void:
	var cf = Cine.fig(w, "corin")
	var l = meta(w, "corin_letter")
	w.hud.dialogue.close()
	if cf is Figure3D and l != null and is_instance_valid(l) and (cf as Figure3D).pinching("left") == l:
		two_shot(w, "player", "corin", 2.4, 1.35, 34.0)
		await letter_over(w, "corin", l as Node3D)
		(cf as Figure3D).eyes_on(w.player.global_position + Vector3(0, 1.45, 0))
	await Cine.wait(w, 0.3)
	await LetterView.read(w.hud._root, LetterView.CORIN)
	corin_read += 1


## ... and back into Corin's.
static func corin_letter_back(w: World) -> void:
	var cf = Cine.fig(w, "corin")
	if cf is Figure3D:
		(cf as Figure3D).eyes_on(null)
		await letter_back(w, "corin")


## He looks down at it instead of at him: his eyes and his head, not the rest.
static func corin_letter_looks(w: World) -> void:
	var cf = Cine.fig(w, "corin")
	var l = meta(w, "corin_letter")
	if cf is Figure3D and l != null and is_instance_valid(l):
		(cf as Figure3D).eyes_on((l as Node3D).global_position)
		await Cine.wait(w, 1.1)
		if is_instance_valid(cf):
			(cf as Figure3D).eyes_on(null)
		await Cine.wait(w, 0.25)
		return
	await Cine.wait(w, 0.9)


## He folds it, and it takes him two goes: over, slipping open, and over again;
## then away into his coat.
static func corin_letter_two_goes(w: World) -> void:
	var cf = Cine.fig(w, "corin")
	var l = meta(w, "corin_letter")
	if not (cf is Figure3D) or l == null or not is_instance_valid(l) or (cf as Figure3D).pinching("left") != l:
		await Cine.wait(w, 1.0)
		return
	var f := cf as Figure3D
	var h := l as Node3D
	f.eyes_on(h.global_position)
	var flat := h.transform
	for tall: Array in [[0.74, 0.5], [0.95, 0.28], [0.62, 0.6]]:
		var tw := hand_tween(h)
		tw.tween_property(h, "transform", Transform3D(flat.basis.scaled_local(Vector3(1.0, float(tall[0]), 1.0)), flat.origin), float(tall[1])).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await tw.finished
		await Cine.wait(w, 0.12)
		if not is_instance_valid(h) or not is_instance_valid(f):
			return
	f.eyes_on(null)
	await corin_letter_away(w)


## Folded away into his coat again.
static func corin_letter_away(w: World) -> void:
	var cf = Cine.fig(w, "corin")
	var l = meta(w, "corin_letter")
	if not (cf is Figure3D) or l == null or not is_instance_valid(l) or (cf as Figure3D).pinching("left") != l:
		return
	await _letter_into(w, cf as Figure3D, l as Node3D, "left", COAT_LETTER_BONE, COAT_LETTER, COAT_LETTER_ROT, COAT_LETTER_SCALE)
	await Cine.wait(w, 0.7)   # (his arm down again before he talks with it)


## How far apart Tam and the player stand when the letter changes hands
## (m, between their middles): held out, it's within the other's reach.
const LETTER_GAP := 0.78
## (16 December, Gary: "Player takes letter off tam but there's nothing in
## their hands", and "After you read letter there's ... opening your hands
## but hands are a bit deformed". The letter was there: a folded note 14 cm
## across and 6 mm thick, held square to the player's own face, and the
## scene is seen from the side, so the camera had only its edge, a hair of a
## line between two stiff flat hands held up at nothing
## (tests/tam_letter_peek.tscn: 0.05 of its face to the camera). Now, taken,
## it's opened out and turned towards whichever side the camera is on, its
## seal to it, the way anyone tilts a page to the light. Folded small again as
## it goes back to Tam. `letter_shows`: the tests'.)
static var letter_shows := 0


## "Read Tam's letter. (Tap it.)": the player takes it and it's held up to
## the screen; a tap puts it down (still in their hands).
static func tam_letter_read(w: World) -> void:
	var l: Node3D = meta(w, "tam_letter")
	if l == null:
		return
	var tp := Cine.body(w, "tam").global_position
	# from the side, so the letter he holds out is in plain sight
	two_shot(w, "player", "tam", 2.6, 1.35, 34.0)
	await use(w, l, "letter", 0.0, Vector3.INF, 0.28)
	await letter_over(w, "tam", l)
	Cine.look(w, "player", tp)
	await Cine.wait(w, 0.3)
	await LetterView.read(w.hud._root, LetterView.TAM)


## A letter from somebody's hands into the player's, opened out and up where he
## can read it (Tam's, and since 29 December Corin's).
static func letter_over(w: World, who: String, l: Node3D) -> void:
	var tp := Cine.body(w, who).global_position
	var pf = w.player_doll
	var tf = Cine.fig(w, who)
	if pf is Figure3D:
		var me := pf as Figure3D
		# a step in to him first, so it's within reach (2 November: the arm
		# went out straight across the gap to it)
		await _letter_step_in(w, tp)
		var side := _cam_side(w, me)
		if tf is Figure3D and (tf as Figure3D).pinching("right") == l:
			# held out to him in the one hand; his on its other edge; and then
			# the giver's fingers off it
			var them := tf as Figure3D
			_sheet_off(them, "left", 0.3)
			_sheet_hand(them, l, SHEET_GIVE_CORIN if who == "corin" else SHEET_GIVE_TAM, side, "right", 0.4)
			_sheet_to(w, them, l, them._pivot.global_transform.affine_inverse() * _sheet_between(w, me), 0.45)
			await Cine.wait(w, 0.15)
			_sheet_hand(me, l, SHEET_GIVE_ME, side, "right", 0.5, true)
			await Cine.wait(w, 0.52)
			_sheet_off(them, "right", 0.5)
			await Cine.wait(w, 0.26)
		else:
			if l.get_parent() != null:
				l.get_parent().remove_child(l)
			me.carry(l, Vector3.ZERO)
			l.transform = _sheet_at(me, "read", side, true)
		# opened out, up to where he can read it, his other hand on it
		letter_shows += 1
		_sheet_seal(l, false, 0.4)
		_sheet_hand(me, l, "read", side, "right", 0.5, true)
		_sheet_to(w, me, l, _sheet_at(me, "read", side, true), 0.55)
		await Cine.wait(w, 0.25)
		_sheet_hand(me, l, "read", side, "left", 0.4, true)
		await Cine.wait(w, 0.2)


## The player a step nearer Tam, if he's more than an arm and a bit away.
static func _letter_step_in(w: World, tp: Vector3) -> void:
	var mp := w.player.global_position
	var gap := Vector2(tp.x - mp.x, tp.z - mp.z).length()
	if gap > LETTER_GAP + 0.05:
		var near := mp + Vector3(tp.x - mp.x, 0.0, tp.z - mp.z).normalized() * (gap - LETTER_GAP)
		await Cine.path(w, "player", [near], 0.8)
	Cine.look(w, "player", tp)


## The player hands the letter back to Tam: folded, held out in one hand, and
## his hand's on it before the player's is off.
static func letter_back(w: World, who := "tam") -> void:
	var l: Node3D = meta(w, who + "_letter")
	var tf = Cine.fig(w, who)
	var pf = w.player_doll
	if l == null or not (tf is Figure3D):
		return
	var tam := tf as Figure3D
	if pf is Figure3D and (pf as Figure3D).pinching("right") == l:
		var me := pf as Figure3D
		await _letter_step_in(w, Cine.body(w, who).global_position)
		var side := _cam_side(w, me)
		_sheet_off(me, "left", 0.35)
		_sheet_seal(l, true, 0.4)
		_sheet_hand(me, l, SHEET_GIVE_ME, side, "right", 0.45, true)
		_sheet_to(w, me, l, me._pivot.global_transform.affine_inverse() * _sheet_between(w, me), 0.5)
		await Cine.wait(w, 0.25)
		_sheet_hand(tam, l, SHEET_GIVE_CORIN if who == "corin" else SHEET_GIVE_TAM, side, "right", 0.5)
		await Cine.wait(w, 0.52)
		_sheet_off(me, "right", 0.5)
		await Cine.wait(w, 0.26)
	elif tam.pinching("right") != l:
		_sheet_hand(tam, l, who, _cam_side(w, tam), "right", 0.3)
	var ts := _cam_side(w, tam)
	_sheet_hand(tam, l, who, ts, "right", 0.45)
	_sheet_to(w, tam, l, _sheet_at(tam, who, ts), 0.5)
	await Cine.wait(w, 0.25)
	_sheet_hand(tam, l, who, ts, "left", 0.4)
	await Cine.wait(w, 0.42)


## He puts it back in his shirt pocket: folded very small first, if the
## player told him what it says.
static func tam_pockets(w: World, folded: bool) -> void:
	var l: Node3D = meta(w, "tam_letter")
	var tf = Cine.fig(w, "tam")
	if l == null or not (tf is Figure3D):
		return
	var f := tf as Figure3D
	if f.pinching("right") != l:
		await letter_back(w)
	if folded:
		# (folded over and over in his fingers: the one hand's on it for the last)
		var small := l.transform
		var tw := hand_tween(l)
		tw.tween_property(l, "transform", Transform3D(small.basis.orthonormalized().scaled_local(Vector3(0.8, 0.62, 1.0)), small.origin), 0.5)
		await tw.finished
		_sheet_off(f, "left", 0.3)
		await Cine.wait(w, 0.15)
		tw = hand_tween(l)
		tw.tween_property(l, "transform", Transform3D(small.basis.orthonormalized().scaled_local(Vector3.ONE * 0.45), small.origin), 0.45)
		await tw.finished
		await Cine.wait(w, 0.3)
	await _letter_into(w, f, l, "right", "Spine2", POCKET, POCKET_ROT, 0.45 if folded else 1.0)
	f.release(0.4)
	await Cine.wait(w, 0.4)


# -------------------------------------------------------------- Nell's bench ---

## Hands at rest on the thighs, sat on Nell's bench (8 November, Gary: "Hand
## goes through bench when you sit down with Nell"). A sat figure's arms
## are its standing clip's, hanging at its sides, and on the bench that's
## down through the seat beside the hips (and Nell's free hand, after her
## pat, the same). Now the hands come to rest on the tops of the thighs, a
## little over half way to the knee, palm down, fingers on towards the
## knee: each hand's mark rides its own thigh, read off the thigh's bones as
## they're posed each frame (LapMarks, a skeleton modifier before the
## reaches), so as someone sits down their hands go onto their thighs as the
## thighs come forward, and stay there through the talk. When they stand up
## the hands stay on the thighs a moment as the legs straighten, pushing
## off, then go back to the clip (LapMarks lets them go by itself, however
## they're stood up: nell_stand, the dance, midnight). `lap_rest = false`
## turns it off.
static var lap_rest := true
const LAP_ALONG := 0.6       # of the way from the hip joint to the knee
const LAP_UP := 0.095        # over the thigh's bone (a grown-up's m): its top, and the palm's depth
const LAP_OUT := 0.012       # out from the thigh's middle line, to their side
## How a hand lies on that leg, by whose it is (27 December, the hands going
## through each other on the mill-race wall: tests/touch_check.gd, which reads
## the skin itself, found the hero's hand 4 to 6 cm down in his own thigh, and
## Corin's 2): [how far up over the bone, how far along, the way the palm faces
## and the way the fingers point (their own frame, x out to that side), how flat
## the fingers are]. Searched for by it, so the hand's skin lies on the leg's.
## Whoever isn't here goes by LAP_UP and LAP_ALONG, the palm level.
static var lap_fit := {
	"player_a": {
		"right": [0.096, 0.58, Vector3(-0.08, -0.99, -0.14), Vector3(-0.11, 0, 0.99), 0.8],
		"left": [0.085, 0.58, Vector3(0.04, -1.0, -0.04), Vector3(-0.33, 0, 0.95), 0.41]},
	"corin": {
		"right": [0.134, 0.58, Vector3(-0.11, -0.98, 0.14), Vector3(-0.15, 0, 0.99), 0.56],
		"left": [0.081, 0.58, Vector3(-0.19, -0.92, 0.34), Vector3(-0.14, 0, 0.99), 0.64]},
	# (Mr Hendry's breeches stand well off his legs)
	"merchant": {
		"right": [0.165, 0.7, Vector3(-0.1, -0.98, 0.1), Vector3(-0.15, 0, 0.99), 0.5],
		"left": [0.165, 0.7, Vector3(-0.1, -0.98, 0.1), Vector3(-0.15, 0, 0.99), 0.5]},
}
const LAP_LET_GO := Vector2(0.3, 0.35)   # stood up: how long the hands stay, and how long they take to go (s)
const STICK_REST := 0.065    # a hand on the stick hand: over its middle (a grown-up's m)
## Nell's pat on the seat: where the hand's middle rests over the seat's top
## (the palm's skin under it) and how high it lifts between pats (m).
const PAT_REST := 0.03
const PAT_LIFT := 0.04


## `on`: "thigh" (the hand on its own thigh), "stick" (on the back of the
## other hand where it holds a walking stick), or "at" (flat on whatever's
## at `at`, a point in the world: Nell's free hand on the bench beside her,
## where her pat leaves it; her skirt stands well off her thighs, so a hand
## "on the thigh" was inside the cloth and down on the seat, and her stick's
## out by her other knee, past her reach).
## `fingers`: the way they point, in their own frame (ahead, unless it's said:
## with the elbow out to the side, ahead bends the wrist); given, the hand goes
## there and turns there over `secs` from wherever it's reaching now.
static func lap_hands(w: World, who: String, sides: Array, secs := 0.5, on := "thigh", at := Vector3.INF, fingers := Vector3.ZERO) -> void:
	var f = Cine.fig(w, who)
	if not lap_rest or not (f is Figure3D):
		return
	var fig := f as Figure3D
	if fig._skel == null:
		return
	var lm := fig._skel.get_node_or_null("LapMarks") as LapMarks
	if lm == null:
		lm = LapMarks.new()
		lm.name = "LapMarks"
		lm.fig = fig
		fig._skel.add_child(lm)
		fig._skel.skeleton_updated.connect(lm._drawn)
	lm.up_for = 0.0
	for side in sides:
		lm.on[side] = on
		lm.turned.erase(side)
		var mk: Node3D = lm.marks.get(side, null)
		lm.come.erase(side)
		var was := fig._reach_target(String(side))
		if fingers != Vector3.ZERO and secs > 0.05 and was != null and was != mk:
			lm.come[side] = [was.global_position, secs, 0.0]
		if mk == null or not is_instance_valid(mk):
			mk = Node3D.new()
			mk.name = "Lap_" + String(side)
			fig.add_child(mk)
			lm.marks[side] = mk
		if on == "at":
			lm.fixed[side] = at
			mk.global_position = at
		fig._reach(String(side), mk, secs)
		var fit: Array = (lap_fit.get(fig._model_name, {}) as Dictionary).get(String(side), [])
		var sx := Vector3(1.0 if String(side) == "left" else -1.0, 1, 1)
		if on == "at":
			# (flat, the fingers on along the forearm, as her pat lays it)
			fig.palm(String(side), Vector3.DOWN, secs, 0.5)
		elif not fit.is_empty() and on == "thigh":
			if lm.come.has(side):
				fig.palm_round(String(side), (fit[2] as Vector3) * sx, secs, fit[4], true, (fit[3] as Vector3) * sx)
			else:
				fig.palm(String(side), (fit[2] as Vector3) * sx, secs, fit[4], true, (fit[3] as Vector3) * sx)
		elif fingers != Vector3.ZERO:
			fig.palm_round(String(side), Vector3.DOWN, secs, 0.0, true, fingers)
		else:
			fig.palm(String(side), Vector3.DOWN, secs, 0.0, true, Vector3(0, 0, 1))
	# (before the reaches, which read the marks; after Posture, which the
	# thighs hang from)
	fig._skel.move_child(lm, 0)
	if fig._skel.has_node("Posture"):
		fig._skel.move_child(fig._skel.get_node("Posture"), 0)
	fig.settle_first()


class LapMarks:
	extends SkeletonModifier3D
	var fig: Figure3D
	var marks := {}        # side -> Node3D (the reach's target)
	var on := {}           # side -> "thigh", "stick" or "at"
	var fixed := {}        # side -> the world point an "at" hand rests on
	const LAP_OVER := 0.075
	const LAP_OFF := Vector2(0.07, 0.07)   # getting up: how far off his thighs, and out from them, the hands go (m)
	const LAP_LATEST := 1.4
	var stood := 0.0       # how far his legs are down, getting up (0 to 1)
	var turned := {}       # side -> its hand's turn given back, getting up
	var come := {}         # side -> [where the hand's coming from, over how long, how long it's been]
	var up_for := 0.0      # how long they've been stood up (s)
	var lift := 0.0        # (this much further off their legs: on the bed's edge they're spread by it)
	## Where each hand's middle was as last drawn, every modifier done (the
	## stick hand is put on its stick last of all, after these marks are read).
	var seen := {}

	func _drawn() -> void:
		var sk := get_skeleton()
		if sk == null:
			return
		for pre in ["Left", "Right"]:
			var h := sk.find_bone(pre + "Hand")
			var m := sk.find_bone(pre + "HandMiddle1")
			if h < 0:
				continue
			var wr := sk.global_transform * sk.get_bone_global_pose(h).origin
			seen[pre] = (wr + sk.global_transform * sk.get_bone_global_pose(m).origin) * 0.5 if m >= 0 else wr

	func _process_modification_with_delta(delta: float) -> void:
		if not is_instance_valid(fig) or marks.is_empty():
			return
		var sk := get_skeleton()
		if sk == null:
			return
		if fig.seat < 0.0:
			up_for += delta
			# (by how far his legs have come down, not by the clock: he comes up out
			# of a seat slower than he did, and they went through his thighs on the
			# way. 29 December)
			if (up_for >= AshfordP1.LAP_LET_GO.x and stood > 0.75) or up_for > LAP_LATEST:
				_let_go()
				return
		else:
			up_for = 0.0
			stood = 0.0
		var xf := sk.global_transform
		var s := fig.stature()
		var o := fig.to_world(Vector3.ZERO)
		var fwd := (fig.to_world(Vector3(0, 0, 1)) - o).normalized()
		var left := (fig.to_world(Vector3(1, 0, 0)) - o).normalized()
		for side in marks:
			var mk = marks[side]
			if not is_instance_valid(mk):
				continue
			var pre := "Left" if side == "left" else "Right"
			if String(on.get(side, "thigh")) == "at":
				# (where it rests in the world, whichever way they've turned:
				# the mark is in their node)
				(mk as Node3D).global_position = fixed.get(side, (mk as Node3D).global_position)
				continue
			if String(on.get(side, "thigh")) == "stick":
				# on the back of the other hand, which holds the stick
				var other := "Right" if pre == "Left" else "Left"
				if seen.has(other):
					(mk as Node3D).global_position = (seen[other] as Vector3) + Vector3.UP * AshfordP1.STICK_REST * s
				elif sk.find_bone(pre + "Hand") >= 0:
					# (its first frame: where the hand is now)
					(mk as Node3D).global_position = xf * sk.get_bone_global_pose(sk.find_bone(pre + "Hand")).origin
				continue
			var up := sk.find_bone(pre + "UpLeg")
			var kn := sk.find_bone(pre + "Leg")
			if up < 0 or kn < 0:
				continue
			var a := xf * sk.get_bone_global_pose(up).origin
			var b := xf * sk.get_bone_global_pose(kn).origin
			var t := (b - a).normalized()
			# the thigh's top: up from it, or (stood, the thigh upright) its front
			var v := Vector3.UP + fwd * 0.25
			var n := (v - t * v.dot(t)).normalized()
			var out := left if side == "left" else -left
			var fit: Array = (AshfordP1.lap_fit.get(fig._model_name, {}) as Dictionary).get(String(side), [AshfordP1.LAP_UP, AshfordP1.LAP_ALONG])
			var rest := a.lerp(b, float(fit[1])) + n * (float(fit[0]) + lift) * s + out * AshfordP1.LAP_OUT * s
			# (getting up, the hands come off as the legs go down from under them,
			# ahead and out to the sides, where they'll hang: kept on, they were 7 cm
			# in his thighs as he stood up from Nell's bench. 29 December, the bot's)
			if fig.seat < 0.0:
				var down := smoothstep(0.3, 0.85, -t.y)
				stood = down
				rest += (n * LAP_OFF.x + out * LAP_OFF.y) * down * s
				if down > 0.15 and not turned.has(side):
					turned[side] = true
					fig.call_deferred("palm", String(side), Vector3.ZERO, 0.45)
			if come.has(side):
				var c: Array = come[side]
				c[2] = float(c[2]) + delta
				var k := clampf(float(c[2]) / float(c[1]), 0.0, 1.0)
				# (over, not straight across: the leg's between)
				rest = (c[0] as Vector3).lerp(rest, k * k * (3.0 - 2.0 * k)) + Vector3.UP * LAP_OVER * sin(k * PI)
				if k >= 1.0:
					come.erase(side)
			(mk as Node3D).global_position = rest

	## The hands back to the clip (only those still on their marks: a scene
	## may have reached them for something else since).
	func _let_go() -> void:
		var secs: float = AshfordP1.LAP_LET_GO.y
		for side in marks:
			var mk = marks[side]
			var ik = fig._ik.get(side)
			if ik != null and is_instance_valid(ik) and ik.has_meta("target") and ik.get_meta("target") == mk:
				fig.call_deferred("_reach", String(side), null, secs)
				fig.call_deferred("palm", String(side), Vector3.ZERO, secs)
			if is_instance_valid(mk):
				# (kept where it was till the hand has let go of it)
				AshfordP1._free_after.call_deferred(mk, secs + 0.1)
		marks.clear()


static func _free_after(n: Node, secs: float) -> void:
	if not is_instance_valid(n) or not n.is_inside_tree():
		return
	await n.get_tree().create_timer(secs, false).timeout
	if is_instance_valid(n):
		n.queue_free()


## Where Nell's free hand rests flat on the bench beside her (her left, on
## the side of the seat the player sits on): its middle, over the boards.
const NELL_REST := 0.24     # m from the middle of her half of the seat, towards the other half

static func nell_rest(w: World) -> Vector3:
	var p := bench_seat(w).lerp(bench_seat(w, true), NELL_REST / 0.8)
	return p + Vector3(0, BENCH_H + PAT_REST, 0) + bench_facing(w) * 0.02


## She pats the bench beside her (a 3D Nell's hand on the seat, twice): her
## left hand, across her lap to the near half of the free seat, since her
## right holds her stick (rigid in her hand since 23 October: a right-hand
## pat would push it through the bench and the ground).
static func nell_pats(w: World) -> void:
	var nf = Cine.fig(w, "nell")
	if not (nf is Figure3D):
		return
	var f := nf as Figure3D
	var pat := Node3D.new()
	w.add_child(pat)
	var seat := bench_seat(w, true).lerp(bench_seat(w), 0.3)
	# (8 November: palm down on the boards, its skin coming to the seat's
	# top and no further: the mark was the hand's middle 2.5 cm over the
	# seat and the pat took it 1.5 cm under, the palm's skin lower still)
	f.palm("left", Vector3.DOWN, 0.3, 0.5)
	for k in 2:
		pat.global_position = seat + Vector3(0, BENCH_H + PAT_REST + PAT_LIFT, 0) + bench_facing(w) * 0.05
		f._reach("left", pat, 0.3)
		await Cine.wait(w, 0.35)
		var tw := w.create_tween()
		tw.tween_property(pat, "global_position:y", pat.global_position.y - PAT_LIFT, 0.12)
		await tw.finished
	# and it stays on the bench, nearer her
	lap_hands(w, "nell", ["left"], 0.4, "at", nell_rest(w))
	await Cine.wait(w, 0.4)
	pat.queue_free()


## "Sit with Nell. (Tap the bench.)": the seat beside her lights up; the
## player sits down on it.
static func sit_with_nell(w: World) -> void:
	var seat := bench_seat(w, true)
	var fwd := bench_facing(w)
	var mark := Node3D.new()
	village(w).get_meta("p1_root").add_child(mark)
	mark.global_position = seat + Vector3(0, 0.55, 0)
	var side := fwd.cross(Vector3.UP).normalized()
	Cine.shot(w, seat + fwd * 3.4 + side * 1.3 + Vector3(0, 1.3, 0), seat + Vector3(0, 0.7, 0) - side * 0.4, 38.0)
	await use(w, mark, "bench", 0.0, Vector3.INF, 0.6)
	mark.queue_free()
	# to where the feet will be once sat, then down onto the seat (sit_down)
	var pf = w.player_doll
	var ahead := (pf as Figure3D).seat_feet_ahead() if pf is Figure3D else 0.6
	await Cine.path(w, "player", [seat + fwd * ahead], 1.3)
	await sit_down(w, "player", seat, fwd, BENCH_H, 0.6, true)
	await Cine.wait(w, 0.5)
	# side by side, from in front of the bench
	Cine.shot(w, (seat + bench_seat(w)) * 0.5 + fwd * 2.9 + Vector3(0, 1.05, 0), (seat + bench_seat(w)) * 0.5 + Vector3(0, 0.85, 0), 36.0)


## (She watches the dancers for a while.)
static func nell_watches(w: World) -> void:
	var nb := Cine.body(w, "nell")
	if nb == null:
		return
	Cine.shot(w, nb.global_position + bench_facing(w) * 1.9 + bench_facing(w).cross(Vector3.UP) * -0.6 + Vector3(0, 1.05, 0),
		Cine.head(w, "nell") - Vector3(0, 0.06, 0), 32.0)
	await Cine.wait(w, 2.6)
	var seat := bench_seat(w, true)
	var mid := (seat + bench_seat(w)) * 0.5
	Cine.shot(w, mid + bench_facing(w) * 2.9 + Vector3(0, 1.05, 0), mid + Vector3(0, 0.85, 0), 36.0)


## The player gets up off the bench.
static func nell_stand(w: World) -> void:
	var fwd := bench_facing(w)
	await stand_up(w, "player", 0.6)
	# (a step off from it: he was slid there, stood still. 28 December)
	var off := bench_seat(w, true) + fwd * 0.85
	off.y = Cine.ground(w, off)
	await Cine.path(w, "player", [off], 1.0)
	_solid(w, true)
	await home(w, 0.8)


# ------------------------------------------------------------ Tilly's moth ---

## Tilly, seven, runs up holding her card in both hands.
static func tilly_up(w: World) -> void:
	var v := village(w)
	var tb := Cine.body(w, "tilly")
	var tf = Cine.fig(w, "tilly")
	if tb == null:
		return
	var card: Node3D = meta(w, "tilly_card_node")
	if card == null or not is_instance_valid(card):
		card = w.area.call("_moth_card", v)
		card.set_meta("p1_prop", true)
		w.set_meta("tilly_card_node", card)
		if tf is Figure3D:
			(tf as Figure3D).carry(card, TILLY_HOLD)
			card_in_hers(tf as Figure3D, card, CARD_SHOWN, 0.25)
			# (27 December: talking, her clip's gestures rolled her forearm
			# round under the card, 36 degrees further than one goes)
			(tf as Figure3D).steady("left", true, true)
			(tf as Figure3D).steady("right", true, true)
		else:
			tb.add_child(card)
			card.position = Vector3(0.0, 0.85, 0.25)
		v.glow_sprite(card, Vector3.ZERO, Color(1.0, 0.72, 0.32), 0.3, 0.55).name = "CardGlow"
	var p := w.player.global_position
	var d := tb.global_position - p
	d.y = 0.0
	if d.length() > 1.7:
		w.cine = true
		var dn := d.normalized()
		var sd := dn.cross(Vector3.UP)
		var look := (p + tb.global_position) * 0.5 + Vector3(0, 1.0, 0)
		Cine.move(w, clear_cam(w, [p - dn * 2.6 + sd * 2.4 + Vector3(0, 1.7, 0), p - dn * 2.6 - sd * 2.4 + Vector3(0, 1.7, 0),
			p - dn * 3.2 + Vector3(0, 2.8, 0), p + sd * 3.6 + Vector3(0, 2.0, 0), p - sd * 3.6 + Vector3(0, 2.0, 0)], look, ["player", "tilly"]),
			look, 0.8, 38.0)
		await Cine.path(w, "tilly", [p + d.normalized() * 1.1], 3.2, "run")
	Cine.look(w, "tilly", p)
	Cine.look(w, "player", tb.global_position)
	two_shot(w, "player", "tilly", 3.0, 1.2, 38.0)
## Where a 3D Tilly holds her card, in her own frame (y up, z ahead).
const TILLY_HOLD := Vector3(0.0, 0.766, 0.269)


## "Wake the Lantern Moth. (Tap the card.)" A moth made of lamplight unfolds
## out of the card. It does not go to Tilly: it circles the player, twice,
## and settles on the back of their hand, and only goes back into the card
## when they hand it back to her.
static func moth_wake(w: World) -> void:
	var v := village(w)
	var card: Node3D = meta(w, "tilly_card_node")
	if card == null:
		await tilly_up(w)
		card = w.get_meta("tilly_card_node")
	await use(w, card, "moth", 0.0, Vector3.INF, 0.32)
	w.busy = true
	w.cine = true
	var pf = w.player_doll
	var tb := Cine.body(w, "tilly")
	var p := w.player.global_position
	var to_t := tb.global_position - p
	to_t.y = 0.0
	to_t = to_t.normalized()
	var perp := to_t.cross(Vector3.UP).normalized()
	if perp.dot(w.cam.global_position - p) < 0.0:
		perp = -perp
	var moth_look := p + to_t * 0.5 + Vector3(0, 1.25, 0)
	Cine.move(w, clear_cam(w, [p + to_t * 0.6 + perp * 4.0 + Vector3(0, 1.6, 0), p + to_t * 0.6 - perp * 4.0 + Vector3(0, 1.6, 0),
		p + to_t * 0.6 + perp * 3.2 + Vector3(0, 2.6, 0), p + to_t * 0.6 - perp * 3.2 + Vector3(0, 2.6, 0)], moth_look, ["player", "tilly"]),
		moth_look, 0.8, 40.0)
	# the card glows; the moth unfolds out of it
	var cg := card.get_node_or_null("CardGlow") as Node3D
	if cg != null:
		var gt := w.create_tween()
		gt.tween_property(cg, "scale", cg.scale * 2.0, 0.5).set_trans(Tween.TRANS_SINE)
		await gt.finished
	var cls = w.area.get_script_constant_map().get("LanternMothFlight")
	var moth: Node3D = cls.new()
	w.add_child(moth)
	var from := card.global_position
	moth.global_position = from
	moth.scale = Vector3.ONE * 0.05
	var grow := w.create_tween()
	grow.tween_property(moth, "scale", Vector3.ONE * 1.8, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# twice round the player's head, not hers
	var head := Cine.head(w, "player") + Vector3(0, 0.05, 0)
	var r := 0.75
	var a0 := atan2(to_t.z, to_t.x)
	# their hand comes up, back of it uppermost, for it to land on
	var perch := Node3D.new()
	perch.name = "Perch"
	var me: Figure3D = pf if pf is Figure3D else null
	if me != null:
		me.carry(perch, Vector3(-0.12, 1.12, 0.36))
	else:
		w.player.add_child(perch)
		perch.position = Vector3(0.2, 1.1, 0.35)
	var flight := w.create_tween()
	flight.tween_method(func(u: float) -> void:
		var pos: Vector3
		var ring := head + Vector3(cos(a0) * r, 0.0, sin(a0) * r)
		if u < 0.14:
			var k := u / 0.14
			pos = from.lerp(ring, k * k * (3.0 - 2.0 * k)) + Vector3(0, sin(k * PI) * 0.3, 0)
		elif u < 0.84:
			var k2 := (u - 0.14) / 0.7
			var a := a0 + k2 * TAU * 2.0
			pos = head + Vector3(cos(a) * r, sin(k2 * TAU * 3.0) * 0.12, sin(a) * r)
		else:
			var k3 := (u - 0.84) / 0.16
			var ring2 := head + Vector3(cos(a0) * r, 0.0, sin(a0) * r)
			pos = ring2.lerp(perch.global_position + Vector3(0, 0.06, 0), k3 * k3 * (3.0 - 2.0 * k3))
		moth.fly_to(pos), 0.0, 1.0, 6.5)
	await Cine.wait(w, 4.6)
	if me != null:
		me.reach(null, perch, 0.5)
	await flight.finished
	# it settles; it sits on the back of their hand
	moth.reparent(perch)
	var settle := w.create_tween()
	settle.tween_property(moth, "position", Vector3(0, 0.05, 0), 0.3)
	settle.parallel().tween_property(moth, "scale", Vector3.ONE * 1.4, 0.3)
	Cine.move(w, perch.global_position + perp * 1.3 + to_t * -0.4 + Vector3(0, 0.25, 0), perch.global_position, 0.8, 34.0)
	await Cine.wait(w, 1.8)
	# handed back: their hand over her card, and it goes back in.
	# (1 November, Gary: "arms deform when you go to touch Tilly's card": her
	# card was held at her waist a metre off, past the end of his arm, and
	# the arm stretched out after it. Now he steps in, she lifts it to him,
	# and the hand goes no further than his arm reaches.)
	var pair := (p + tb.global_position) * 0.5 + Vector3(0, 1.0, 0)
	Cine.move(w, clear_cam(w, [p + to_t * 0.55 + perp * 3.2 + Vector3(0, 1.3, 0), p + to_t * 0.55 - perp * 3.2 + Vector3(0, 1.3, 0),
		p + to_t * 0.55 + perp * 2.6 + Vector3(0, 2.3, 0)], pair, ["player", "tilly"]), pair, 0.8, 38.0)
	var gap := 0.74
	var tp := tb.global_position
	var now := w.player.global_position
	var flat := Vector2(tp.x - now.x, tp.z - now.z).length()
	if flat > gap + 0.05:
		var step := tp - to_t * gap
		step.y = now.y
		Cine.path(w, "player", [step], 0.9)
	if card.get_parent() != null and card.get_parent() != w:
		var lift := hand_tween(card)
		lift.tween_property(card, "position", TILLY_HOLD + Vector3(0, 0.14, 0.08), 0.6).set_trans(Tween.TRANS_SINE)
	await Cine.wait(w, 0.65)
	Cine.look(w, "player", tb.global_position)
	var hand_to := card.global_position + Vector3(0, 0.11, 0) - to_t * 0.04
	if me != null:
		hand_to = _in_reach(me, hand_to, "right")
	var over := w.create_tween()
	over.tween_property(perch, "global_position", hand_to, 0.8).set_trans(Tween.TRANS_SINE)
	await over.finished
	moth.reparent(w)
	var back := w.create_tween().set_parallel(true)
	back.tween_property(moth, "global_position", card.global_position, 0.4)
	back.tween_property(moth, "scale", Vector3.ONE * 0.05, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await back.finished
	moth.queue_free()
	if me != null:
		me.let_go(0.4)
	perch.queue_free()
	if cg != null:
		var gt2 := w.create_tween()
		gt2.tween_property(cg, "scale", cg.scale * 0.7, 0.6)
	two_shot(w, "player", "tilly", 3.0, 1.2, 38.0)
	await Cine.wait(w, 0.5)


## `to` pulled back towards a figure's shoulder until a hand can get there
## with the elbow still a little bent (its arm's length, Figure3D.arm_reach,
## less a few percent), so an arm never stretches out after something
## beyond it.
static func _in_reach(f: Figure3D, to: Vector3, side := "right") -> Vector3:
	var sh := f.to_world(Vector3(0.17 * f.stature() * (1.0 if side == "left" else -1.0), f.hold_point(0.0, 0.0).y, 0.02))
	var d := to - sh
	var most := f.arm_reach() * 0.93
	if d.length() > most:
		return sh + d.normalized() * most
	return to


## The card brightens as the player leans in.
static func tilly_leans(w: World) -> void:
	var card: Node3D = meta(w, "tilly_card_node")
	var tb := Cine.body(w, "tilly")
	if card == null or tb == null:
		return
	var p := w.player.global_position
	var d := tb.global_position - p
	d.y = 0.0
	var lean := w.create_tween()
	lean.tween_property(w.player, "global_position", p + d.normalized() * 0.3, 0.6).set_trans(Tween.TRANS_SINE)
	var cg := card.get_node_or_null("CardGlow") as Node3D
	if cg != null:
		var gt := w.create_tween()
		gt.tween_property(cg, "scale", cg.scale * 1.9, 1.2).set_trans(Tween.TRANS_SINE)
	Cine.move(w, card.global_position + d.normalized().cross(Vector3.UP) * 1.4 + Vector3(0, 0.35, 0), card.global_position, 1.0, 34.0)
	await Cine.wait(w, 1.4)


## Her card goes back in her pocket (before she comes running with it after
## the Lantern Duel: ashford.gd's _tilly_gift makes its own).
static func tilly_card_away(w: World) -> void:
	var card = meta(w, "tilly_card_node")
	if card != null and is_instance_valid(card):
		(card as Node).queue_free()
	w.remove_meta("tilly_card_node")
	var tf = Cine.fig(w, "tilly")
	if tf is Figure3D:
		for hand: String in ["left", "right"]:
			_sheet_off(tf as Figure3D, hand, 0.02)


# ----------------------------------------------------------------- Corin ---

## How far short of the player Corin stops to talk (m), and how fast he
## comes over: a brisk walk (his own walk goes at 1.7; 8 November, Gary:
## "Corin is back to taking ages to walk over to you": ten metres across the
## green at a stroll was six seconds).
const CORIN_MEET := 1.7
const CORIN_WALK := 2.0


## Corin sets off across the green towards the player, not waited for (from
## _green, the moment they're at the Lantern with the crate: 5 November,
## Gary; since 8 November before Bram's come up, not as the crate starts
## down), so that corin_calls finds him there or nearly. AshfordLife leaves
## him be on the way (`corin_coming`, `life_busy`), and his spot to shift
## about round becomes where he stops. The walk is his one walk over (6
## November, Gary: "Corin starts walking up when you put down lanterns but
## then it cuts to him back where he was and walks up again"): corin_calls
## lets it run on from wherever he's got to, and only walks him the rest of
## the way if it's been cut short; where he's coming to is kept
## (`corin_meet`).
## (`player_at`: where the player will be standing when he gets there, if not
## where they are now: 17 December, he sets off while they're still at the
## hoist's line on the Lantern's far side, and a meeting place worked out from
## there fell inside the Lantern's foot.)
static func corin_sets_off(w: World, player_at := Vector3.INF) -> void:
	var cb := Cine.body(w, "corin")
	if cb == null or Game.flag("corin_met") or w.has_meta("corin_coming"):
		return
	var c := cb.global_position
	var pp: Vector3 = player_at if player_at != Vector3.INF else w.player.global_position
	var dn := pp - c
	dn.y = 0.0
	if dn.length() < CORIN_MEET + 0.3:
		return
	dn = dn.normalized()
	var meet := pp - dn * CORIN_MEET
	meet.y = village(w).height(meet.x, meet.z)
	w.set_meta("corin_coming", true)
	w.set_meta("corin_meet", meet)
	cb.set_meta("life_busy", true)
	# (whatever he was doing for the children stops: a show-off clip played
	# on under the walk, and he slid across the grass in his fight stance)
	var cf = Cine.fig(w, "corin")
	if cf is Figure3D and (cf as Figure3D)._action != "":
		(cf as Figure3D).release(0.2)
	_corin_comes(w, cb, c, meet)


static func _corin_comes(w: World, cb: Node3D, from: Vector3, meet: Vector3) -> void:
	await Cine.path(w, "corin", round_lantern(w, from, meet), CORIN_WALK)
	if not is_instance_valid(w) or not is_instance_valid(cb):
		return
	w.remove_meta("corin_coming")
	if cb.get_meta("corin_called", false):
		return   # (corin_calls has him from here)
	# (there before them: he stands waiting, eyes on them, until his talk
	# begins and corin_calls lets the green's life have him back; left to
	# it he showed off or shifted a step off his mark while they set the
	# crate down, 8 November)
	cb.set_meta("life_home", cb.global_position)
	if Cine.body(w, "corin") != null:
		Cine.look(w, "corin", w.player.global_position)


## Corin calls out and comes over to the player at the Lantern (the
## children he was holding court to go off to play): the two of them face to face, from
## the side. If he's already on his way (corin_sets_off) that walk carries
## on from wherever he's got to: no second walk, and the camera glides round
## to the two of them rather than cutting, so it's one walk seen through.
static func corin_calls(w: World) -> void:
	var cb := Cine.body(w, "corin")
	if cb == null:
		return
	w.cine = true
	# (the green's people keep still for the scene from here: AshfordLife)
	w.remove_meta("life_through_cine")
	cb.set_meta("corin_called", true)
	var coming := w.has_meta("corin_coming")
	var c := cb.global_position
	var p := w.player.global_position
	# where he'll stand: where he's coming to, or where he is
	var stand := c
	var d := p - c
	d.y = 0.0
	if coming:
		stand = w.get_meta("corin_meet", p - d.normalized() * CORIN_MEET)
	elif d.length() > CORIN_MEET + 0.2:
		stand = p - d.normalized() * CORIN_MEET
		stand.y = village(w).height(stand.x, stand.z)
	var dn := p - stand
	dn.y = 0.0
	dn = dn.normalized() if dn.length() > 0.01 else Vector3.BACK
	var to := stand + dn * 1.6
	to.y = village(w).height(to.x, to.z)
	# (1 January, Gary: "You have the kids standing around watching Corin and the
	# player while they talk they should be doing there own thing and paying no
	# attention". They lined up behind him here and stood looking at the two of
	# them till the duel. Now he leaves them and they go off to a game of their
	# own, and keep at it through the talk: AshfordLife.playing)
	w.set_meta("kids_play", true)
	var far := Vector2(stand.x - c.x, stand.z - c.z).length() > 0.25
	if far:
		# v7: he comes over to them at the Lantern, twirling his card, and
		# they turn to watch him come; the camera glides from behind them to
		# the side of the two of them as he comes: straight to the talk's own
		# framing (two_shot_cam, for where he'll stop), so when he stops
		# there's no cut (8 November; until then it glided to a shot of its
		# own and cut to the two-shot as he arrived)
		Cine.look(w, "player", c)
		var cam := two_shot_cam(w, p, stand, 3.6, 1.5, ["player", "corin"])
		Cine.move(w, cam[0], cam[1], 1.1, 36.0)
		if coming:
			# (his walk from the crate carries on: wait for it)
			var t := 0.0
			while w.has_meta("corin_coming") and t < 12.0:
				await w.get_tree().process_frame
				t += w.get_process_delta_time()
				Cine.look(w, "player", cb.global_position)
		# the rest of the way, only if he isn't there (cut short, or none yet)
		var left := cb.global_position - stand
		left.y = 0.0
		if left.length() > 0.3:
			await Cine.path(w, "corin", round_lantern(w, cb.global_position, stand), 2.1)
	cb.remove_meta("corin_called")
	cb.remove_meta("life_busy")
	w.remove_meta("corin_meet")
	cb.set_meta("life_home", cb.global_position)
	Cine.look(w, "corin", w.player.global_position)
	Cine.look(w, "player", Cine.body(w, "corin").global_position)
	if not far:
		# (he was there already, waiting for them to look up: the camera
		# glides round from behind them to the talk's shot)
		var cam := two_shot_cam(w, w.player.global_position, cb.global_position, 3.6, 1.5, ["player", "corin"])
		await Cine.move(w, cam[0], cam[1], 0.8, 36.0)


## Someone walks to `at` and then turns to look at `look` (not waited for).
static func _walk_then_look(w: World, who: String, at: Vector3, look: Vector3) -> void:
	await Cine.path(w, who, [at], 1.6)
	Cine.look(w, who, look)


## He glances at the bakery door, where his mam is watching, and lowers his voice.
static func corin_glances(w: World) -> void:
	var mam := Cine.body(w, "corin_mam")
	# (29 December, tests/pose_watch.gd: with his eyes and his head, as beat()
	# does. The whole of him was spun a third of the way round and back again)
	var f = Cine.fig(w, "corin")
	if mam != null and f is Figure3D:
		var me := Cine.body(w, "corin").global_position
		var at_you := w.player.global_position - me
		var at_mam := mam.global_position - me
		at_you.y = 0.0
		at_mam.y = 0.0
		var off := clampf(at_you.signed_angle_to(at_mam, Vector3.UP), -0.95, 0.95)
		(f as Figure3D).eyes_on(me + at_you.normalized().rotated(Vector3.UP, off) * 2.5 + Vector3(0, 1.5, 0))
		await Cine.wait(w, 1.0)
		if is_instance_valid(f):
			(f as Figure3D).eyes_on(null)
		await Cine.wait(w, 0.35)
		return
	await Cine.wait(w, 1.0)


## A beat: they look away, and back.
static func beat(w: World, who: String) -> void:
	var b := Cine.body(w, who)
	if b == null:
		await Cine.wait(w, 0.7)
		return
	var p := w.player.global_position
	var away := b.global_position + (b.global_position - p).normalized().rotated(Vector3.UP, 1.1) * 2.0
	# (29 December: with his eyes and his head. He'd turned the whole of
	# himself sixty degrees off and back again, whatever was in his hands)
	var f = Cine.fig(w, who)
	if f is Figure3D:
		var to := b.global_position + (p - b.global_position).normalized().rotated(Vector3.UP, 0.8) * 2.0
		(f as Figure3D).eyes_on(to + Vector3(0, 0.75, 0))
		await Cine.wait(w, 0.85)
		if is_instance_valid(f):
			(f as Figure3D).eyes_on(null)
		await Cine.wait(w, 0.25)
		return
	Cine.look(w, who, away)
	await Cine.wait(w, 0.8)
	Cine.look(w, who, p)
	await Cine.wait(w, 0.2)


## (He looks at the crowd, then at you, and the grin comes back a beat late.)
static func corin_grin(w: World) -> void:
	var kid := Cine.body(w, "p1_kid_a")
	if kid != null:
		Cine.look(w, "corin", kid.global_position)
	await Cine.wait(w, 1.0)
	Cine.look(w, "corin", w.player.global_position)
	await Cine.wait(w, 0.9)


## The festival drum after the rematch: Corin picks it up and hands it to the
## player ("Evens!"), or picks it up himself ("Two.").
static func drum_to(w: World, player: bool) -> void:
	var v := village(w)
	var dr: Node3D = meta(v, "p1_drum")
	var cf = Cine.fig(w, "corin")
	var cb := Cine.body(w, "corin")
	if dr == null or cb == null:
		return
	w.cine = true
	var back := cb.global_position
	var to_drum := dr.global_position - back
	to_drum.y = 0.0
	Cine.move(w, (back + dr.global_position) * 0.5 + to_drum.normalized().cross(Vector3.UP) * 3.6 + Vector3(0, 1.6, 0),
		(back + dr.global_position) * 0.5 + Vector3(0, 0.9, 0), 0.8, 40.0)
	await Cine.path(w, "corin", [dr.global_position - to_drum.normalized() * 0.55], 1.6)
	if cf is Figure3D:
		(cf as Figure3D).pose("lift", 0.42, 0.3)
		await Cine.wait(w, 0.35)
		(cf as Figure3D).carry(dr, Vector3(0.0, 0.95, 0.38))
		dr.rotation = Vector3(0, PI * 0.5, 0)
		(cf as Figure3D).reach(dr.get_node("L"), dr.get_node("R"), 0.3)
		(cf as Figure3D).release(0.3)
	else:
		dr.reparent(cb)
		dr.position = Vector3(0, 0.95, 0.35)
	dr.set_meta("p1_prop", true)
	await Cine.wait(w, 0.4)
	var p := w.player.global_position
	if not player:
		await Cine.path(w, "corin", [back], 1.5)
		Cine.look(w, "corin", p)
		two_shot(w, "player", "corin", 3.8, 1.5, 36.0)
		return
	# grinning, he brings it over and hands it to them
	var d := p - cb.global_position
	d.y = 0.0
	await Cine.path(w, "corin", [p - d.normalized() * 1.0], 1.5)
	Cine.look(w, "corin", p)
	Cine.look(w, "player", cb.global_position)
	two_shot(w, "player", "corin", 3.4, 1.4, 36.0)
	var pf = w.player_doll
	if pf is Figure3D and cf is Figure3D:
		(pf as Figure3D).reach(dr.get_node("R"), dr.get_node("L"), 0.4)
		await Cine.wait(w, 0.45)
		(cf as Figure3D).let_go(0.3)
		(pf as Figure3D).carry(dr, Vector3(0.0, 0.95, 0.38))
		dr.rotation = Vector3(0, PI * 0.5, 0)
		(pf as Figure3D).reach(dr.get_node("L"), dr.get_node("R"), 0.2)
	await Cine.wait(w, 0.6)
	w.set_meta("p1_drum_held", true)


## The drum goes down by the player's feet (before Tilly comes running).
static func drum_down(w: World) -> void:
	if not w.get_meta("p1_drum_held", false):
		return
	w.set_meta("p1_drum_held", false)
	var v := village(w)
	var dr: Node3D = meta(v, "p1_drum")
	var pf = w.player_doll
	if dr == null:
		return
	var ahead: Vector3 = (pf as Figure3D).facing() if pf is Figure3D else Vector3.BACK
	var at: Vector3 = w.player.global_position + ahead.rotated(Vector3.UP, 1.2) * 0.7
	at.y = v.height(at.x, at.z) + 0.31
	if pf is Figure3D:
		(pf as Figure3D).pose("lift", 0.42, 0.3)
	var tw := w.create_tween()
	tw.tween_property(dr, "global_position", at, 0.4).set_trans(Tween.TRANS_SINE)
	await tw.finished
	dr.reparent(v.get_meta("p1_root"))
	if pf is Figure3D:
		(pf as Figure3D).let_go(0.2)
		(pf as Figure3D).release(0.3)


# ================================================================ watching ===

## While the player is free in Ashford before midnight (Master Script v7:
## AshfordDay.watch, which has Corin call them over, the lane to the mill,
## the sunset and Tilly's run).
static func watch(w: World) -> void:
	AshfordDay.watch(w)

class_name DuelField3D
extends SubViewportContainer
## The duel field in 3D: the arena painting laid flat as a playmat, each
## Totem's card lying in its slot with the creature standing on it, real
## lights and shadows, a camera that moves with the action, and the light
## effects that happen on the field. The 2D screen keeps the HUD and reads
## positions back through foot_stage() / body_stage().

const MY_Z := 2.0
const RIVAL_Z := -2.6
const MY_X := [-3.3, 0.0, 3.3]
const RIVAL_X := [-3.1, 0.0, 3.1]
const MAT := 16.2
const CARD := Vector2(1.5, 2.1)
const SIDE_LIFE_Z := [6.2, -7.0]      # where a hit on Life lands, per side (set by set_rows)

var stage: Control                    # the 2D stage, for coordinate conversion
var arena_name := "solhaven"
var vp: SubViewport
var world: Node3D
var cam: Camera3D
var sun: DirectionalLight3D
var slots := {}                       # [side][slot] -> Slot
var me := 0
var _t := 0.0

# camera
var cam_pos := Vector3(0, 9.6, 11.4)
var cam_look := Vector3(0, 0.8, 1.3)
var cam_fov := 33.0
var _home_pos := Vector3(0, 9.6, 11.4)
var _home_look := Vector3(0, 0.8, 1.3)
var _home_fov := 33.0        # the lens at home (set_home keeps the one a film chose)
var _shake := 0.0
var _punch := 0.0
var _cam_tw: Tween
var cam_moves := 0           # counts every camera move, so the screen can tell if one came after its own
var _view_k := 1.0        # how much taller the view is than the stage (fit_to_stage)
## The player's zoom on the field (Game.settings.duel_view, from a pinch or the
## mouse wheel): the lens times this, under 1 is closer. Kept within limits
## that leave every slot clear of the hand and the side columns.
const VIEW_MIN := 0.88
const VIEW_MAX := 1.2
var _view := 1.0          # eases to the setting


class Slot:
	extends Node3D
	var side := 0
	var index := 0
	var mine := true
	var ring: MeshInstance3D
	var ring_mat: StandardMaterial3D
	var mark: MeshInstance3D
	var mark_mat: StandardMaterial3D
	var floor_glow: MeshInstance3D
	var glow_mat: StandardMaterial3D
	var card: MeshInstance3D
	var card_vp: SubViewport
	var card_face: Control
	var sprite: Sprite3D
	var model: Node3D = null        # a real 3D model, when one exists (assets/models/...)
	var anim: AnimationPlayer = null
	var model_h := 1.0              # the model's natural size, for scaling
	var model_floor := 0.0          # the model's lowest point (its feet)
	var model_tall := 1.0           # how tall it stands, as a share of model_h (long or wide ones are under 1)
	var lamp: OmniLight3D
	var shadow: MeshInstance3D
	var card_id := ""
	var creature_h := 2.0
	var fly := false
	var spin := 0.0
	var yaw := 0.0                 # the model's current turn
	var yaw_target := 0.0
	var yaw_until := 0.0           # when a temporary turn (facing a target) ends
	var stance := "strike"         # its Totem's stance (Phase A): a held pose when the model has no clip for it
	var pose := Vector3(1, 1, 0)   # the pose it's at: width, height, lean
	var stance_clip := false       # the model plays a guard / rest clip of its own
	# its knockout (29 October): turning to crystal, cracking, shattered (crystal_death)
	var dying := false
	var shattered := false
	var crystal := 0.0             # 0-1: how far the glass has climbed it
	var crack := 0.0               # 0-1: the cracks, and the light inside
	var crystal_tint := Color(0.8, 0.93, 1.0)
	var crystal_mat: ShaderMaterial = null
	var trail: CPUParticles3D = null   # its element trailing off it as it lunges
	# (24 November) a blow struck in the field's own space (DuelField3D.lunge):
	# how far it is from its place (m, the field's own x/y/z), its squash and
	# stretch as it gathers and springs (width, height), and the tween moving it
	var lunge := Vector3.ZERO
	var lunge_pose := Vector2.ONE
	var lunge_tw: Tween = null
	var glow_boost := 0.0          # 0-1: its glow map turned up as it strikes (FLARE)
	var rim_mat: ShaderMaterial    # its outline lit in its GLOW_TINT colour (made when first needed)
	var glow_tw: Tween = null
	var glyphs: MeshInstance3D = null   # its ring of glyphs on the ground (FLARE)
	var glyph_mat: StandardMaterial3D = null
	var marks_root: Node3D = null  # what it carries, shown while it lasts (DuelStatusMarks)
	var marks := {}                # effect id -> its mark
	var fx_tint := Color.WHITE     # its colours drawn towards an effect's (Petrified, Frozen...)
	var fx_tint_k := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	stretch = true
	process_priority = -10        # move the camera before the screen reads positions
	vp = SubViewport.new()
	vp.own_world_3d = true
	vp.handle_input_locally = false
	vp.transparent_bg = false
	vp.msaa_3d = Viewport.MSAA_2X
	vp.positional_shadow_atlas_size = 2048
	# (after its own settings: a Mac's "Best picture" raises them from what
	# they are here, Gfx.Best)
	Gfx.apply(vp)   # a phone draws it smaller and upscales it
	add_child(vp)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view = view_setting()
	_build()


## Fills the whole screen, never black bars: a wide phone, a 4:3 iPad and the
## margins kept for a phone's Dynamic Island and home bar all just see more
## arena. The view is centred on the stage's 16:9 rectangle (so it may run a
## little past one edge of the screen) and widened by _view_k, so that
## rectangle shows exactly the field it always did and the 2D cards and
## Totem plates stay on their slots.
func fit_to_stage(stage_pos: Vector2, stage_scale: float, screen: Vector2) -> void:
	var st := Vector2(1920.0, 1080.0) * stage_scale
	var c := stage_pos + st * 0.5
	var half := Vector2(maxf(c.x, screen.x - c.x), maxf(c.y, screen.y - c.y))
	var pos := (c - half).floor()
	var sz := (c + half).ceil() - pos
	_view_k = sz.y / maxf(st.y, 1.0)
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	set_deferred("position", pos)
	set_deferred("size", sz)
	_place_camera()


# ================================================================== build ===

func _build() -> void:
	world = Node3D.new()
	vp.add_child(world)
	# (22 December: every kind of material drawn on this field, in its
	# warm-up pits or in play, keeps its shader once it's built: ShaderKeep)
	ShaderKeep.scope(world)
	var env := Environment.new()
	_glow_base = GLOW_BASE
	_sat_base = SAT_BASE
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.03, 0.03, 0.06)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.6, 0.78)
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 1.5
	env.glow_enabled = true
	env.glow_intensity = GLOW_BASE
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.0
	env.glow_hdr_scale = 2.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.fog_enabled = true
	env.fog_light_color = Color(0.1, 0.09, 0.18)
	env.fog_density = 0.018
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = SAT_BASE
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, 30, 0)
	sun.light_color = Color(0.85, 0.85, 1.0)
	sun.light_energy = 0.8
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 40.0
	world.add_child(sun)
	var hall := OmniLight3D.new()
	_hall = hall
	_env = env
	hall.position = Vector3(0, 6, 0)
	hall.light_color = Color(1.0, 0.85, 0.6)
	hall.light_energy = 0.9
	hall.omni_range = 16.0
	world.add_child(hall)
	# ground beyond the mat
	var ground := MeshInstance3D.new()
	var gp := PlaneMesh.new()
	gp.size = Vector2(120, 120)
	ground.mesh = gp
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.051, 0.051, 0.086)
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ground.material_override = gm
	_ground_beyond = gm
	ground.position.y = -0.03
	world.add_child(ground)
	_mat = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(MAT, MAT)
	_mat.mesh = pm
	_mat_material = StandardMaterial3D.new()
	_mat_material.roughness = 0.8
	_mat_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mat.material_override = _mat_material
	world.add_child(_mat)
	# (1 January 2027) a round wall, where it was a flat one behind the rival: a
	# shot to the side saw it stop, and one from the rival's side had nothing
	_back = MeshInstance3D.new()
	_back.mesh = _round_wall()
	_back_material = StandardMaterial3D.new()
	_back_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_back_material.albedo_color = Color(0.8, 0.8, 0.9)
	_back.material_override = _back_material
	_back.position = Vector3(0, 5.6, BACK_Z)
	world.add_child(_back)
	for side in 2:
		slots[side] = {}
		for i in 3:
			var s := _make_slot(side, i)
			slots[side][i] = s
			world.add_child(s)
	world.add_child(_motes())
	cam = Camera3D.new()
	cam.fov = cam_fov
	cam.near = 0.1
	cam.far = 120.0
	world.add_child(cam)
	cam.current = true
	_dof_setup()
	dress_stage()
	look_on()   # (18 November: the look pass, below)
	_place_camera()


## The country round the arena: a round wall 13.5 m high, its far side where the
## flat one stood (16 m behind the middle), its near side behind the player's
## camera at its furthest back; the painting once round it, its middle at the far side.
const BACK_R := 17.25
const BACK_Z := 1.25
const BACK_H := 13.5
const BACK_MIDDLE := 0.5675      # (round_backdrop.py: where the strip's middle fell)
static func _round_wall() -> ArrayMesh:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	var segs := 96
	for i in segs + 1:
		var k := float(i) / segs - 0.5      # -0.5 and 0.5 behind the player, 0 behind the rival
		var d := Vector3(sin(k * TAU), 0.0, -cos(k * TAU))
		for top in 2:
			v.append(d * BACK_R + Vector3(0, BACK_H * (0.5 if top == 1 else -0.5), 0))
			n.append(-d)
			uv.append(Vector2(BACK_MIDDLE + k, 0.0 if top == 1 else 1.0))
		if i < segs:
			var a := i * 2
			ix.append_array([a, a + 1, a + 2, a + 2, a + 1, a + 3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


var _mat: MeshInstance3D
var _mat_material: StandardMaterial3D
var _back: MeshInstance3D
var _back_material: StandardMaterial3D
var _hall: OmniLight3D
var _env: Environment
var _ground_beyond: StandardMaterial3D

## Each arena's light: the motes, and the tint a Terrain Rite gives the hall
## light and the haze while its ground holds (Phase D).
const ARENA_LIGHT := {"emberforge": Color(1.0, 0.6, 0.3), "tidegrove": Color(0.6, 0.95, 0.9), "veilwild": Color(0.7, 0.55, 1.0),
	"ironstone": Color(1.0, 0.8, 0.5), "solhaven": Color(1.0, 0.92, 0.62), "ashford": Color(0.75, 1.0, 0.6)}
const HALL_COL := Color(1.0, 0.85, 0.6)
const FOG_COL := Color(0.1, 0.09, 0.18)


## By day (29 December: the Lantern Duel, Tam's and Nell's games and Bram's first
## riddle are all played before sunset, and were played under the stars). Kit's
## painting of the green at a frosty midday, cut as the night's was
## (tools/make_day_arena.py): its floor, its sky, and the light to match. Set
## before setup(); an arena with no day of its own is as it always is.
var day := false
const DAY_GROUND := Color(0.6, 0.66, 0.6)       # the lawn past the painting: make_day_arena's FROST
const DAY_SKY := Color(0.62, 0.74, 0.88)
const DAY_FOG := Color(0.66, 0.74, 0.82)
const DAY_AMBIENT := Color(0.78, 0.86, 1.0)
const DAY_AMBIENT_ENERGY := 0.42
const DAY_SUN := Color(1.0, 0.95, 0.85)
const DAY_SUN_ENERGY := 0.62
const DAY_SUN_AT := Vector3(-42, 38, 0)
const DAY_FLOOR := Color(0.74, 0.76, 0.74)       # the frost, kept under white with the light on it
var _day_on := false


## The name an arena's pictures go by, at this time of day.
func skin_of(p_arena: String) -> String:
	return p_arena + "_day" if day and DuelArt.mat(p_arena + "_day") != null else p_arena


func _daylight(on: bool) -> void:
	if on == _day_on or _env == null:
		return
	_day_on = on
	_env.background_color = DAY_SKY if on else Color(0.03, 0.03, 0.06)
	_env.ambient_light_color = DAY_AMBIENT if on else Color(0.6, 0.6, 0.78)
	_env.ambient_light_energy = DAY_AMBIENT_ENERGY if on else (AMBIENT_ENERGY if _dressed else 0.8)
	_env.fog_light_color = DAY_FOG if on else FOG_COL
	_env.fog_density = 0.009 if on else 0.018
	sun.light_color = DAY_SUN if on else Color(0.85, 0.85, 1.0)
	sun.light_energy = DAY_SUN_ENERGY if on else 0.8
	sun.rotation_degrees = DAY_SUN_AT if on else Vector3(-55, 30, 0)
	_hall.light_energy = 0.25 if on else (HALL_ENERGY if _dressed else 0.9)
	_back_material.albedo_color = Color(0.95, 0.95, 0.95) if on else (Color(BACKDROP_DIM, BACKDROP_DIM, BACKDROP_DIM * 1.1) if _dressed else Color(0.8, 0.8, 0.9))
	_ground_beyond.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL if on else BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_material.albedo_color = DAY_FLOOR if on else Color.WHITE
	if _rim != null:
		_rim.light_energy = RIM_ENERGY * (0.35 if on else 1.0)
	_ground_beyond.albedo_color = DAY_GROUND * DAY_FLOOR if on else Color(0.051, 0.051, 0.086)
	_ground_beyond.roughness = 0.9
	for sh in _shafts:
		(sh as Node3D).visible = not on


func setup(p_arena: String) -> void:
	arena_name = p_arena
	var skin := skin_of(arena_name)
	_daylight(skin != arena_name)
	var mt := DuelArt.mat(skin)
	if mt != null:
		_mat_material.albedo_texture = mt
	else:
		_mat_material.albedo_color = Color(0.2, 0.2, 0.28)
	var bk := DuelArt.backdrop(skin)
	_back.visible = bk != null
	if bk != null:
		_back_material.albedo_texture = bk
	var light_col: Color = {"emberforge": Color(1.0, 0.6, 0.3), "tidegrove": Color(0.6, 0.95, 0.9), "veilwild": Color(0.7, 0.55, 1.0),
		"ironstone": Color(1.0, 0.8, 0.5)}.get(arena_name, Color(1.0, 0.9, 0.7))
	_mote_col = light_col
	_look_arena()   # (18 November: its floor's maps, its grade, its reflection)
	_arena_pieces()   # (21 December: Ashford's lantern posts, fences and flower carts)


## A Terrain Rite turns the ground (Phase D): the new arena's floor and the
## scenery beyond fade in over the old, a wave of its colour runs out across
## the Circle, and while the Rite holds (`held`) the hall light and the haze
## take its tint; when it fades they go back.
func change_arena(p_arena: String, held: bool, dur: float = 1.3) -> void:
	if p_arena == "" or world == null:
		return
	var col: Color = ARENA_LIGHT.get(p_arena, Color(1.0, 0.9, 0.7))
	floor_wave(Vector3(0, 0.05, 0), col, 9.0, dur * 0.8)
	flash_light(Vector3(0, 3.0, 0), col, 5.0, dur * 0.7, 14.0)
	var tw := create_tween().set_parallel(true)
	var temp := []
	if p_arena != arena_name:
		_pieces_turn(p_arena, tw, dur)
		var mt := DuelArt.mat(skin_of(p_arena))
		if mt != null:
			var top := MeshInstance3D.new()
			top.mesh = _mat.mesh
			var m2 := StandardMaterial3D.new()
			m2.roughness = 0.8
			m2.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			m2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m2.albedo_texture = mt
			m2.albedo_color = Color(1, 1, 1, 0)
			if _look_on:
				_floor_maps(m2, p_arena)   # (18 November)
			top.material_override = m2
			top.position.y = 0.006
			world.add_child(top)
			tw.tween_property(m2, "albedo_color:a", 1.0, dur)
			temp.append(top)
		var bk := DuelArt.backdrop(skin_of(p_arena))
		if bk != null and _back.visible:
			var front := MeshInstance3D.new()
			front.mesh = _back.mesh
			var b2 := StandardMaterial3D.new()
			b2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			b2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			b2.albedo_texture = bk
			b2.albedo_color = Color(0.8, 0.8, 0.9, 0)
			front.material_override = b2
			front.position = _back.position
			front.scale = Vector3(0.997, 1.0, 0.997)   # (just inside it, all round)
			world.add_child(front)
			tw.tween_property(b2, "albedo_color:a", 1.0, dur)
			temp.append(front)
	if p_arena != arena_name and _look_on:
		_blend_grade(p_arena, dur)   # (18 November: the new ground's grade, eased over)
	var hall_to: Color = HALL_COL.lerp(col, 0.5) if held else HALL_COL
	var fog_home := DAY_FOG if skin_of(p_arena) != p_arena else FOG_COL
	var fog_to: Color = fog_home.lerp(col * 0.35, 0.6) if held else fog_home
	if _hall != null:
		tw.tween_property(_hall, "light_color", hall_to, dur)
	if _env != null:
		tw.tween_property(_env, "fog_light_color", fog_to, dur)
	await get_tree().create_timer(dur + 0.05).timeout
	if not is_instance_valid(self) or world == null:
		return
	setup(p_arena)   # the new ground goes under the faded-in copy, which then goes
	for n in temp:
		(n as Node).queue_free()


## Which side is the player's: their row is the near one.
func set_rows(p_me: int) -> void:
	me = p_me
	for side in 2:
		for i in 3:
			var s: Slot = slots[side][i]
			s.mine = side == me
			var z: float = MY_Z if s.mine else RIVAL_Z
			var x: float = MY_X[i] if s.mine else RIVAL_X[i]
			s.position = Vector3(x, 0, z)
			s.card.rotation_degrees = Vector3(-90, 0 if s.mine else 180, 0)


func _make_slot(side: int, i: int) -> Slot:
	var s := Slot.new()
	s.side = side
	s.index = i
	# rune circle
	s.ring = MeshInstance3D.new()
	var rq := QuadMesh.new()
	rq.size = Vector2(3.1, 3.1)
	s.ring.mesh = rq
	s.ring.rotation_degrees.x = -90
	s.ring.position.y = 0.02
	s.ring_mat = _additive(load("res://assets/art/fx/rune_ring.png"))
	s.ring_mat.albedo_color = Color(0.5, 0.6, 1.0, 0.5)
	s.ring.material_override = s.ring_mat
	s.add_child(s.ring)
	# the target / selection marker: a second brighter ring
	s.mark = MeshInstance3D.new()
	var mq := QuadMesh.new()
	mq.size = Vector2(3.5, 3.5)
	s.mark.mesh = mq
	s.mark.rotation_degrees.x = -90
	s.mark.position.y = 0.03
	s.mark_mat = _additive(load("res://assets/art/fx/ring.png"))
	s.mark_mat.albedo_color = Color(1, 0.85, 0.4, 0.0)
	s.mark.material_override = s.mark_mat
	s.mark.visible = false
	s.add_child(s.mark)
	# soft coloured glow on the floor
	s.floor_glow = MeshInstance3D.new()
	var fq := QuadMesh.new()
	fq.size = Vector2(3.4, 3.4)
	s.floor_glow.mesh = fq
	s.floor_glow.rotation_degrees.x = -90
	s.floor_glow.position.y = 0.015
	s.glow_mat = _additive(load("res://assets/art/fx/glow.png"))
	s.glow_mat.albedo_color = Color(0.5, 0.6, 1.0, 0.0)
	s.floor_glow.material_override = s.glow_mat
	s.add_child(s.floor_glow)
	# (12 November) the ring of glyphs a glowing Totem stands in (FLARE), hidden
	# until one does
	s.glyphs = MeshInstance3D.new()
	var gq := QuadMesh.new()
	gq.size = Vector2(GLYPH_RING, GLYPH_RING)
	s.glyphs.mesh = gq
	s.glyphs.rotation_degrees.x = -90
	s.glyphs.position.y = 0.028
	s.glyph_mat = _additive(load("res://assets/art/fx/glyph_ring.png"))
	s.glyph_mat.albedo_color = Color(1, 1, 1, 0)
	s.glyphs.material_override = s.glyph_mat
	s.glyphs.visible = false
	s.add_child(s.glyphs)
	# (12 November) the marks of what it carries ride on this, at its feet
	s.marks_root = Node3D.new()
	s.marks_root.name = "Marks"
	s.add_child(s.marks_root)
	# the card lying in the slot
	s.card_vp = SubViewport.new()
	s.card_vp.size = Vector2i(400, 560)
	s.card_vp.transparent_bg = true
	s.card_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	s.card_face = CardFaceDraw.new()
	s.card_face.size = Vector2(400, 560)
	s.card_vp.add_child(s.card_face)
	s.add_child(s.card_vp)
	s.card = MeshInstance3D.new()
	var cq := QuadMesh.new()
	cq.size = CARD
	s.card.mesh = cq
	s.card.rotation_degrees = Vector3(-90, 0, 0)
	s.card.position.y = 0.05
	var cm := StandardMaterial3D.new()
	cm.albedo_texture = s.card_vp.get_texture()
	cm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	cm.roughness = 0.45
	cm.metallic = 0.1
	s.card.material_override = cm
	s.card.visible = false
	s.add_child(s.card)
	# contact shadow under the creature
	s.shadow = MeshInstance3D.new()
	var sq := QuadMesh.new()
	sq.size = Vector2(1.6, 0.8)
	s.shadow.mesh = sq
	s.shadow.rotation_degrees.x = -90
	s.shadow.position.y = 0.06
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = load("res://assets/art/fx/glow.png")
	sm.albedo_color = Color(0, 0, 0, 0.6)
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.shadow.material_override = sm
	s.shadow.visible = false
	s.add_child(s.shadow)
	# the creature
	s.sprite = Sprite3D.new()
	s.sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	s.sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.sprite.shaded = false
	s.sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	s.sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.sprite.position.y = 0.06
	s.sprite.visible = false
	s.add_child(s.sprite)
	s.lamp = OmniLight3D.new()
	s.lamp.light_energy = 0.0
	s.lamp.visible = false
	s.lamp.omni_range = 3.2
	s.lamp.omni_attenuation = 1.6
	s.lamp.position = Vector3(0, 1.2, 0.6)
	s.add_child(s.lamp)
	return s


class CardFaceDraw:
	extends Control
	var card_id := ""
	var opts := {}
	var veiled := false   # a veiled Totem's card, face down (Phase C)

	func _draw() -> void:
		if veiled:
			DuelCardFace.draw_back(self, Rect2(Vector2.ZERO, size))
			return
		if card_id == "":
			return
		var o := opts.duplicate()
		o["compact"] = false
		DuelCardFace.draw_card(self, Rect2(Vector2.ZERO, size), card_id, o)


static func _additive(tex: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


var _mote_col := Color(1.0, 0.9, 0.7)
var _motes_node: CPUParticles3D


func _motes() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = maxi(12, int(MOTES * fx_scale()))   # (5 November: fewer on a phone's Smooth and the phone link)
	p.lifetime = 7.0
	p.preprocess = 7.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(9, 0.3, 8)
	p.direction = Vector3.UP
	p.spread = 25
	p.initial_velocity_min = 0.12
	p.initial_velocity_max = 0.4
	p.gravity = Vector3.ZERO
	var q := QuadMesh.new()
	q.size = Vector2(0.08, 0.08)
	var qm := _additive(DuelFX.dot_tex())
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	qm.albedo_color = Color(1.0, 0.9, 0.7, 0.9)
	q.material = qm
	p.mesh = q
	_motes_node = p
	return p


# =============================================================== each frame ===

func _process(delta: float) -> void:
	_t += delta
	if _motes_node != null and _motes_node.mesh != null:
		(_motes_node.mesh as QuadMesh).material.albedo_color = Color(_mote_col, 0.9)
	if _embers != null and _embers.mesh != null:
		(_embers.mesh as QuadMesh).material.albedo_color = Color(_mote_col.lightened(0.2), 1.0)
	_piece_flicker()
	# (5 November) the shafts of light sway, slowly, each at its own pace
	for i in _shafts.size():
		var sh: Node3D = _shafts[i]
		sh.rotation.z = deg_to_rad(SHAFT_LEAN) * (1.0 if i % 2 == 0 else -0.6) + sin(_t * (0.21 + 0.07 * i) + i * 2.0) * SHAFT_SWAY
	# the camera: its target, a slow idle drift, shake, punch and kick
	_shake = move_toward(_shake, 0.0, delta * 1.2)
	_punch = move_toward(_punch, 0.0, delta * 0.12)
	_kick = _kick.lerp(Vector3.ZERO, minf(1.0, delta * KICK_SPRING))
	_view = lerpf(_view, view_setting(), minf(1.0, delta * 8.0))
	_roam_step(delta)
	_place_camera()


func _place_camera() -> void:
	if cam == null:
		return
	var drift := Vector3(sin(_t * 0.23) * 0.08, sin(_t * 0.31) * 0.05, cos(_t * 0.19) * 0.06)
	var jolt := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _shake
	cam.position = cam_pos + drift + jolt + _kick
	if _follow_k > 0.0:
		# (8 November) the moving camera keeps clear of the Totems' bodies
		# and above the mat; nothing of this when it's locked
		cam.position += _clearance(cam.position) * _follow_k
	cam.look_at(cam_look + jolt * 0.3 + _kick * 0.35, Vector3.UP)
	# This container is centred on the stage's rectangle and _view_k times its
	# height (see fit_to_stage): the lens is widened to match, so the stage
	# sees the same field on any screen shape and the rest is extra arena.
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	var half := deg_to_rad(cam_fov * (1.0 - _punch)) * 0.5
	cam.fov = rad_to_deg(2.0 * atan(tan(half) * _view_k * _view))


## The zoom the player has chosen for the field (1 is the usual view).
static func view_setting() -> float:
	return clampf(float(Game.settings.get("duel_view", 1.0)), VIEW_MIN, VIEW_MAX)


## Zooms the field by `factor` (under 1 comes closer), within the limits.
func zoom_by(factor: float) -> void:
	Game.settings["duel_view"] = clampf(view_setting() * factor, VIEW_MIN, VIEW_MAX)


# ============================================================ coordinates ===

func foot_world(side: int, slot: int) -> Vector3:
	var s: Slot = slots[side][slot]
	return s.global_position + s.sprite.position * Vector3(1, 0, 1)


func body_world(side: int, slot: int) -> Vector3:
	var s: Slot = slots[side][slot]
	var h: float = s.creature_h if s.card_id != "" else 1.2
	return foot_world(side, slot) + Vector3(0, h * 0.5, 0)


## Where a hit on a duellist's Life lands: beyond their row of slots.
## (7 December: a film can stand a duellist somewhere and have their Life's
## blows land on them there, `life_at`: Bram in the Night of the White Sky.)
var life_at := {}

func life_world(side: int) -> Vector3:
	if life_at.has(side):
		return life_at[side]
	return Vector3(0, 0.9, 5.4 if side == me else -6.2)


func _to_stage(world_pos: Vector3) -> Vector2:
	var px := cam.unproject_position(world_pos) + position
	if stage == null:
		return px
	return (px - stage.position) / stage.scale.x


func foot_stage(side: int, slot: int) -> Vector2:
	return _to_stage(foot_world(side, slot))


func body_stage(side: int, slot: int) -> Vector2:
	return _to_stage(body_world(side, slot))


func world_to_stage(p: Vector3) -> Vector2:
	return _to_stage(p)


## Stage pixels per world unit at a slot (for converting 2D nudges). (4
## November: measured along the camera's own right, and never negative; from
## behind a Totem, with the camera turned about, a metre to +x went left on
## the screen and came out as 1 px, so a 28 px nudge threw the model 28 m.)
func px_per_unit(side: int, slot: int) -> float:
	var f := foot_world(side, slot)
	var right := _cam_right()
	return maxf(1.0, absf(_to_stage(f + right).x - _to_stage(f).x))


## The camera's right and its forward, laid flat on the floor: what a nudge
## across or up the screen is on the field.
func _cam_right() -> Vector3:
	if cam == null:
		return Vector3(1, 0, 0)
	var r: Vector3 = cam.global_transform.basis.x * Vector3(1, 0, 1)
	return r.normalized() if r.length() > 0.01 else Vector3(1, 0, 0)


func _cam_forward() -> Vector3:
	if cam == null:
		return Vector3(0, 0, -1)
	var f: Vector3 = -cam.global_transform.basis.z * Vector3(1, 0, 1)
	return f.normalized() if f.length() > 0.01 else Vector3(0, 0, -1)


# ================================================================= sync ===

## Mirrors a 2D TotemView's state (totem, pop, fade, flash, offset, highlight)
## onto its slot in the field, once a frame.
func sync(v) -> void:
	var s: Slot = slots[v.side][v.slot]
	var t = v.totem
	var id: String = "" if t == null else t.id()
	if t != null and t.face_down and not s.mine:
		# a veiled Totem of the rival's (Phase C): its card lies face down, nothing stands on it
		if s.card_id != "__veiled__":
			s.card_id = "__veiled__"
			if s.model != null:
				s.model.queue_free()
				s.model = null
				s.anim = null
			s.card.visible = true
			s.card_face.card_id = ""
			s.card_face.veiled = true
			s.card_face.queue_redraw()
			s.card_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
			s.sprite.visible = false
			s.shadow.visible = false
			s.lamp.light_energy = 0.0
			s.lamp.visible = false
		_clear_marks(s)
		DuelCracks.sync(self, s, null, Color.WHITE, 0.0, get_process_delta_time())
		_ring_state(s, v.highlight, Color(0.7, 0.6, 1.0), 0.35 * v.fade)
		return
	if id != s.card_id:
		s.card_id = id
		if s.model != null:
			s.model.queue_free()
			s.model = null
			s.anim = null
		_reset_death(s)
		_clear_marks(s)
		if id == "":
			s.card.visible = false
			s.sprite.visible = false
			s.shadow.visible = false
			s.lamp.light_energy = 0.0
			s.lamp.visible = false
		else:
			s.card_face.veiled = false
			s.card_face.card_id = id
			s.card_face.queue_redraw()
			s.card_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
			# (3 December: none in a film, _in_film. In the Night of the White
			# Sky each Totem's card lay face up on the snow under it, its
			# name, cost and numbers seen from the low shots, a dark slab at
			# the Loomwarden's foot and under the Hour as it was called)
			s.card.visible = not _in_film
			var tex := DuelArt.creature_or_stand_in(id)
			s.sprite.texture = tex
			s.sprite.modulate = DuelArt.stand_in_tint(id)
			s.sprite.visible = tex != null
			s.shadow.visible = tex != null
			var tier := int(DuelCards.CARDS[id].tier)
			var stg := int(DuelCards.CARDS[id].get("stage", 0))
			s.creature_h = 2.6 if (tier >= 3 or stg >= 2) else (2.25 if (tier == 2 or stg == 1) else 1.9)
			if tex != null:
				s.sprite.pixel_size = s.creature_h / float(tex.get_height())
				s.sprite.offset = Vector2(0, tex.get_height() * 0.5)
			s.fly = DuelArt.FLYERS.has(id)
			s.lamp.light_color = DuelFX.light(t.element())
			_load_model(s, id)
	if t == null:
		DuelCracks.sync(self, s, null, Color.WHITE, 0.0, get_process_delta_time())
		_ring_state(s, v.highlight, Color(0.55, 0.65, 1.0), 0.35 * v.fade)
		return
	var el: String = t.element()
	var col := DuelFX.light(el)
	# (12 November) the stone under it cracking as it's hurt (DuelCracks)
	DuelCracks.sync(self, s, t, col, v.fade, get_process_delta_time())
	# (13 November, Gary's yes) badly hurt: under a third of its Health it
	# sits lower and leans, breathes slower and heavier, its idle slowed
	var hurt: bool = not s.dying and t.max_hp() > 0 and float(t.hp_left()) < float(t.max_hp()) * WOUNDED
	# the creature: breathing, flipped for the rival, nudged by the 2D offset
	var breathe := sin(_t * (WOUNDED_BREATH if hurt else 2.1) + v.slot * 1.7)
	var sx := 1.0 - 0.006 * breathe
	var sy := 1.0 + (0.022 if hurt else 0.014) * breathe
	if hurt:
		sy *= WOUNDED_SQUASH
	if t.asleep:
		sy = 1.0 + 0.02 * sin(_t * 1.1)
	if s.dying:
		sx = 1.0   # (stopped still as the crystal takes it)
		sy = 1.0
	s.sprite.scale = Vector3(sx * v.pop, sy * v.pop, 1.0)
	s.sprite.flip_h = not s.mine
	var pxu := px_per_unit(v.side, v.slot)
	# (the 2D nudge, across and up the screen, as the camera sees the floor now)
	var off: Vector3 = (_cam_right() * v.offset.x - _cam_forward() * v.offset.y) / pxu
	# (24 November: and where its own lunge has it, in the field's space: lunge)
	off += Vector3(s.lunge.x, 0.0, s.lunge.z)
	if s.dying and s.crack > 0.0 and not s.shattered:
		# (it shudders as it cracks)
		off += Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * 0.035 * s.crack
	var hover := 0.0
	if s.fly:
		hover = 0.35 + (sin(_t * 1.8 + v.slot) * 0.08 if not s.dying else 0.0)
	hover += s.lunge.y   # (its leap's height)
	s.sprite.position = Vector3(off.x, 0.06 + hover, off.z)
	s.shadow.position = Vector3(off.x, 0.06, off.z)
	s.shadow.scale = Vector3(s.creature_h * 0.55, s.creature_h * 0.55, 1.0) * v.pop
	if s.trail != null and is_instance_valid(s.trail):
		s.trail.position = Vector3(off.x, 0.06 + hover + s.creature_h * 0.45, off.z)
	_sync_marks(s, t, v, Vector3(off.x, hover, off.z))
	if s.marks.has("terrified") and not s.dying:
		# (it trembles while it's Terrified)
		off += Vector3(sin(_t * 47.0), 0, cos(_t * 39.0)) * 0.018
	var m := Color(1, 1, 1, v.fade)
	if v.highlight == "dim":
		m = Color(0.55, 0.55, 0.6, v.fade)
	if v.flash > 0.0:
		var fc: Color = v.flash_color
		m = m.lerp(Color(fc.r * 2.5, fc.g * 2.5, fc.b * 2.5, v.fade), clampf(v.flash * 0.75, 0.0, 1.0))
	if s.crystal_mat != null:
		m = Color(1, 1, 1, 1)   # (the glass is drawn by its own shader now)
	s.sprite.modulate = m
	if s.dying:
		s.sprite.visible = s.sprite.texture != null and s.model == null and not s.shattered
		s.shadow.visible = not s.shattered
	if s.model != null:
		var k: float = s.creature_h * 1.05 / maxf(0.01, s.model_h) * v.pop
		# the stance pose: braced lower and leaning for Guard, settled down for Rest
		var want := Vector3(1, 1, 0)
		if not s.stance_clip:
			match s.stance:
				"guard":
					want = Vector3(1.06, 0.88, 0.14 * (1.0 if s.mine else -1.0))
				"rest":
					want = Vector3(1.04, 0.74, 0.0)
		if hurt:
			# lower, a little wider, leaning to one side as if it favours it
			want = Vector3(want.x * 1.03, want.y * WOUNDED_SQUASH, want.z + WOUNDED_LEAN * (1.0 if s.index % 2 == 0 else -1.0))
		s.pose = s.pose.lerp(want, clampf(get_process_delta_time() * (2.0 if hurt else 6.0), 0.0, 1.0))
		_wounded_idle(s, hurt)
		s.model.scale = Vector3(k * s.pose.x * s.lunge_pose.x, k * s.pose.y * s.lunge_pose.y, k * s.pose.x * s.lunge_pose.x)
		s.model.rotation.z = s.pose.z
		# models face +Z: at rest they stand three-quarters to the camera so their
		# faces show; during a strike they turn to face their target (face_at)
		if s.yaw_until > 0.0 and _t > s.yaw_until:
			s.yaw_until = 0.0
			s.yaw_target = home_yaw(s)
		s.yaw = lerp_angle(s.yaw, s.yaw_target, 1.0 - pow(0.001, get_process_delta_time()))
		s.model.rotation.y = s.yaw
		s.model.position = Vector3(off.x, 0.06 + hover - s.model_floor * k, off.z)
		s.model.visible = v.fade > 0.02 and not s.shattered
		_tint_model(s, m)
		_drive_anim(s, v)
	s.lamp.light_energy = (0.55 + 0.1 * sin(_t * 3.0 + v.slot)) * v.fade + v.flash * 3.0
	if s.dying:
		# a cold light in it as it turns to glass, brighter as it cracks; out when it bursts
		s.lamp.light_energy = 0.0 if s.shattered else 0.6 + s.crystal * 0.6 + s.crack * 1.6
		s.lamp.light_color = s.crystal_tint
		s.lamp.visible = s.lamp.light_energy > 0.01
		s.glow_mat.albedo_color = Color(s.crystal_tint, 0.2 * (1.0 - float(s.shattered)))
		_glyph_ring(s, 0.0)
		_ring_state(s, v.highlight, s.crystal_tint, 0.85 * v.fade)
		return
	# (an empty slot's lamp off altogether: every light on the Circle costs
	# the phone another pass over the floor, lit or not; 27 October)
	s.lamp.visible = s.lamp.light_energy > 0.01
	s.lamp.light_color = col if v.flash <= 0.0 else col.lerp(v.flash_color, v.flash)
	# (5 November: the glow on the floor pulses with its lamp, so nothing on
	# the field is dead still)
	var pulse := 1.0 - GLOW_PULSE * 0.5 + GLOW_PULSE * 0.5 * sin(_t * 3.0 + v.slot)
	s.glow_mat.albedo_color = Color(col, 0.16 * v.fade * (pulse if _dressed else 1.0) + v.flash * 0.25)
	_glyph_ring(s, v.fade)
	_ring_state(s, v.highlight, col, 0.85 * v.fade)


## Models face +Z (the camera) as exported. The rival's face the player, the
## player's are turned to face across the board at the rival, each with a
## little angle so they aren't dead square to the camera.
static func home_yaw(s: Slot) -> float:
	return PI * 0.95 if s.mine else -PI * 0.05


## Turns a slot's model to face a point on the field for `hold` seconds
## (then it settles back to its resting pose).
func face_at(side: int, slot: int, target: Vector3, hold: float = 1.5) -> void:
	var s: Slot = slots[side][slot]
	var d := target - s.position
	if d.length_squared() < 0.01:
		return
	s.yaw_target = atan2(d.x, d.z)
	s.yaw_until = _t + hold


## The model file for a card, if there is one (assets/models/creatures/ or summons/).
static func model_path(id: String) -> String:
	for sub in ["creatures", "summons"]:
		var p := "res://assets/models/%s/%s.glb" % [sub, id]
		if ResourceLoader.exists(p):
			return p
	# a card with no model yet stands in as its stand-in (Phase C: the
	# second-stage Ascensions, shown bigger as the line's first stage)
	if DuelCards.CARDS.has(id) and DuelCards.CARDS[id].has("stand_in"):
		return model_path(String(DuelCards.CARDS[id].stand_in))
	return ""


var _warming := {}   # model path -> true while its background load is on
var _warmed := {}    # model path -> true once it has been drawn here


## Loads the models a duel may call (both decks' Totems and Summons) ahead
## of their summons, in the background, and draws each one once under the
## floor of the Circle so its shaders are compiled before it's wanted. Until
## 23 October a creature's model was read from disk, built and its shaders
## compiled at the moment it was called, and the duel hitched as it came
## (Gary: "the battle's a bit glitchy when you load a Totem"). A few models
## are built a frame, so the opening banners don't stutter either.
## (22 December, Gary, from his Mac: "Brams battle still running slow and
## glitches"; its speed log had 2.3 s stopped as Orlanthe was called, and
## 4.5 s as the duel came up. Each model was drawn here only as its knockout
## leaves it, glowing, the crystal sheen over it: never as it stands, so its
## own material's shader was first built the moment it was called. Now each
## is drawn first as it will stand (`warm_as_stood`): dressed as _load_model
## dresses it, the Unspent Hour in its glass with its sand, bulb and the
## close-up's pass, a Totem of the spectral side (`spectral_ids`) in its
## smoke; and the frame after, as it flashes and as it falls: its glowing
## copy, the rim of light round it if its card has one, the crystal sheen.
## And nothing built here is let go again: ShaderKeep.)
## `warm_as_stood` false: as it was (the tests' before); `warm_stood`: how
## many were drawn as they stand (the tests').
static var warm_as_stood := true
var warm_stood := 0

## `hold_ids`: cards certain to be called (a set board's standing Totems, a
## staged duel's Summon): their model files are kept loaded once read here,
## until the field goes, so calling them doesn't read the file again.
var _held_scenes := {}   # model path -> PackedScene

func warm_models(ids: Array, spectral_ids: Array = [], hold_ids: Array = []) -> void:
	var paths: Array = []
	var card_of := {}      # model path -> the card that asked for it (its rim's colour, the Hour's glass)
	var smoke := {}        # model path -> true: called on the spectral side
	var keep := {}         # model path -> true: its file kept loaded (hold_ids)
	for id in ids:
		var p := model_path(String(id))
		# (a card with a rim of light, if any of them has: a stand-in's model
		# is shared by cards with and without)
		if p != "" and (not card_of.has(p) or (has_rim(String(id)) and not has_rim(String(card_of[p])))):
			card_of[p] = String(id)
		if p != "" and spectral_ids.has(id):
			smoke[p] = true
		if p != "" and hold_ids.has(id):
			keep[p] = true
		if p != "" and not _warmed.has(p) and not _warming.has(p) and not paths.has(p):
			paths.append(p)
	if paths.is_empty():
		return
	var pit := Node3D.new()
	pit.name = "Warm"
	pit.position = Vector3(0, -3.0, 0)   # under the mat, in the camera's view, unseen
	world.add_child(pit)
	var left: Array = paths.duplicate()
	var to_ask: Array = paths.duplicate()
	var fresh: Array = []   # [model, its card]: drawn as they stand this frame, as they flash and fall the next
	while not left.is_empty() and is_inside_tree():
		await get_tree().process_frame
		for e in fresh:
			if is_instance_valid(e[0]):
				_warm_struck(e[0], String(e[1]))
		fresh.clear()
		if not to_ask.is_empty():
			# one request a frame: on the phone link (no threads) a request
			# loads there and then, so they're spread rather than one stall
			var p0: String = to_ask.pop_front()
			_warming[p0] = true
			ResourceLoader.load_threaded_request(p0)
		var batch := 0
		for p in left.duplicate():
			if _warmed.has(p):
				left.erase(p)   # (a summon took it first: already drawn in its slot)
				continue
			if not _warming.has(p):
				continue   # (not asked for yet)
			if ResourceLoader.load_threaded_get_status(p) != ResourceLoader.THREAD_LOAD_LOADED:
				if ResourceLoader.load_threaded_get_status(p) == ResourceLoader.THREAD_LOAD_FAILED:
					left.erase(p)
					_warming.erase(p)
				continue
			var scene := ResourceLoader.load_threaded_get(p) as PackedScene
			left.erase(p)
			_warming.erase(p)
			_warmed[p] = true
			if scene == null:
				continue
			if keep.has(p):
				_held_scenes[p] = scene
			var inst := scene.instantiate()
			if inst is Node3D and warm_as_stood:
				# small, so a big one (Pyraxis) doesn't stand up through the
				# mat while it's warmed: the shaders and skinning are the same
				(inst as Node3D).scale = Vector3.ONE * 0.05
				pit.add_child(inst)
				var id0 := String(card_of.get(p, ""))
				# as it will stand (_load_model's own order)
				if id0 == "unspent_hour" and hour_sand:
					_hour_glass(inst, spectral_side >= 0)
					_hour_sand(inst)
				_dress_model(inst)
				if _look_on:
					_lit(inst)
				if smoke.has(p):
					spectral(inst)
				var anim0 := _find_anim(inst)
				if anim0 != null and anim0.has_animation(_clip_in(anim0, "idle")):
					anim0.play(_clip_in(anim0, "idle"))   # (the skinning runs once too)
				fresh.append([inst, id0])
				warm_stood += 1
			elif inst is Node3D:
				_dress_model(inst)
				# (29 October) its crystal sheen and glossy glass drawn once
				# too, so its knockout doesn't stop to compile them
				_warm_crystal(inst)
				# small, so a big one (Pyraxis) doesn't stand up through the
				# mat while it's warmed: the shaders and skinning are the same
				(inst as Node3D).scale = Vector3.ONE * 0.05
				pit.add_child(inst)
				var anim := _find_anim(inst)
				if anim != null and anim.has_animation(_clip_in(anim, "idle")):
					anim.play(_clip_in(anim, "idle"))   # (the skinning runs once too)
			else:
				inst.queue_free()
			batch += 1
			if batch >= 2:
				break   # (the rest next frame)
	# (the last of them as they stand for a frame, then as they flash and fall)
	if not fresh.is_empty():
		await get_tree().process_frame
		for e in fresh:
			if is_instance_valid(e[0]):
				_warm_struck(e[0], String(e[1]))
		fresh.clear()
	# two drawn frames for the last of them, then they go
	for i in 2:
		await get_tree().process_frame
	if is_instance_valid(pit):
		pit.queue_free()


## The Totems already standing (a set board's), drawn once under the mat as
## a blow lights them (_warm_struck): a copy of each, its meshes and
## materials the standing one's own. They're put on the field without the
## pit (warm_models leaves out what's standing), so the glowing copy and the
## rim of light were first built as the duel's first blow landed: part of
## the 4.5 s Bram's duel took to come up on Gary's Mac (22 December).
func warm_standing() -> void:
	if world == null or not warm_as_stood:
		return
	var pit := Node3D.new()
	pit.name = "WarmStood"
	pit.position = Vector3(0.4, -3.0, 0.0)
	world.add_child(pit)
	for side in slots:
		for k in slots[side].size():
			var s = slots[side][k]
			if s == null or s.model == null or not is_instance_valid(s.model):
				continue
			var d := (s.model as Node3D).duplicate() as Node3D
			if d == null:
				continue
			d.scale = Vector3.ONE * 0.05
			d.position = Vector3(0.1 * pit.get_child_count(), 0.0, 0.0)
			d.visible = true
			pit.add_child(d)
			_warm_struck(d, String(s.card_id))
	for i in 3:
		if not is_inside_tree():
			break
		await get_tree().process_frame
	if is_instance_valid(pit):
		pit.queue_free()


## A model being warmed, the frame after it was drawn as it stands: as a
## blow lights it and as its knockout leaves it. Its glowing copy on every
## surface with the crystal sheen after it (_warm_crystal), the rim of light
## after that if its card has one (_tint_model's), and the Unspent Hour's
## close-up pass over its glass in the snow (hour_face_clean's).
func _warm_struck(inst: Node3D, id: String) -> void:
	_warm_crystal(inst)
	var rim: ShaderMaterial = null
	if id != "" and has_rim(id):
		rim = ShaderMaterial.new()
		rim.shader = _rim_shader()
		rim.set_shader_parameter("col", rim_col(id))
		rim.set_shader_parameter("k", 0.2)
	var snowy := id == "unspent_hour" and hour_sand and spectral_side >= 0
	if snowy and _hour_depth == null:
		_hour_depth = _hour_depth_material()
	for mi in inst.find_children("*", "MeshInstance3D", true, false):
		var mesh := mi as MeshInstance3D
		if mesh.mesh == null:
			continue
		if rim != null:
			for i in mesh.mesh.get_surface_count():
				var ov := mesh.get_surface_override_material(i)
				# (after the sheen: the same shader on the same mesh, which is
				# what's built)
				if ov != null and ov.next_pass != null and ov.next_pass.next_pass == null:
					ov.next_pass.next_pass = rim
		if snowy:
			mesh.material_overlay = _hour_depth


static func _hour_depth_material() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = HOUR_DEPTH
	var m := ShaderMaterial.new()
	m.shader = sh
	m.render_priority = -1
	return m


## A loaded model, from its background load when one was asked for, else
## from disk now.
func _model_scene(path: String) -> PackedScene:
	if _held_scenes.get(path) is PackedScene:
		return _held_scenes[path]
	if _warming.has(path):
		var sc := ResourceLoader.load_threaded_get(path) as PackedScene   # (waits for it)
		_warming.erase(path)
		_warmed[path] = true
		return sc
	PerfLog.busy("duel: loading %s" % path.get_file().get_basename())
	var loaded := load(path) as PackedScene
	PerfLog.busy("")
	return loaded


## Mesh shadows, and push emissive parts (fire, eyes) so they glow through
## the bloom: the same dressing for a Totem in its slot and for a model
## drawn once to warm its shaders, so the shaders are the same ones.
static func _dress_model(inst: Node3D) -> void:
	for mi in inst.find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var mesh := mi as MeshInstance3D
		if mesh.mesh == null:
			continue
		for i in mesh.mesh.get_surface_count():
			var mat := mesh.get_active_material(i)
			if mat is BaseMaterial3D:
				var m2: BaseMaterial3D = (mat as BaseMaterial3D).duplicate()
				_dress_material(m2)
				mesh.mesh.surface_set_material(i, m2)   # becomes the model's own material
				mesh.set_meta("_base_%d" % i, m2)
	_skin(inst, inst.scene_file_path)   # (18 November: its normal map, on those materials)


## (3 December, Gary's yes to the story critic's 11: "the Unspent Hour
## doesn't look like its card". His card is a clear glass hourglass with
## silver wings and starlit sand running through it; the model came out of
## Tripo violet, and close and dark it read as a plum. Its colour picture
## and its glow are silvered now (tools/silver_texture.py: the violet taken
## down to a fifth, a cool silver left), and starlit sand runs up through its
## neck, the wrong way, as its card's story has it: specks of gold-white
## light rising from the glass's waist into its upper bulb, held on its
## body's bone so they go where it goes, and drawn a glass's breadth nearer
## the camera than where they are, so the model's own glass doesn't hide
## them (SAND_SHADER). `hour_sand` false: none.)
static var hour_sand := true
## (3 December, night: Gary's new model, made as clear glass from his own
## pictures, a 62-joint rig. The waist is held by bone_4, the trunk up into
## the upper bulb; the old model's was bone_5.)
const HOUR_NECK_BONE := "bone_4"
## the neck from that bone, and the glass's half-width there (model's units)
const HOUR_NECK := Vector3(0.011, 0.022, 0.027)
const HOUR_NECK_R := 0.045
const SAND_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, skip_vertex_transform;
uniform vec4 col : source_color = vec4(1.0, 0.9, 0.66, 1.0);
uniform float push = 0.1;
void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz;
	float s = length(MODEL_MATRIX[0].xyz);
	vec3 to_cam = normalize(CAMERA_POSITION_WORLD - c);
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to_cam) + vec3(0.0001, 0.0, 0.0));
	vec3 up = cross(to_cam, right);
	// (push is in the model's units: s carries the model's scale)
	vec3 w = c + to_cam * push * s + (right * VERTEX.x + up * VERTEX.y) * s;
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
}
void fragment() {
	vec2 d = UV * 2.0 - 1.0;
	float a = exp(-dot(d, d) * 5.0);
	ALBEDO = col.rgb * COLOR.rgb * 2.2;
	ALPHA = a * col.a * COLOR.a;
}
"""

## Its glass as its card has it (with the silvered picture): no metal and
## smooth, and lit faintly from within in its own pale colours, so out of the
## light it's still clear glass and not a dark steel bulb (3 December:
## silvered alone, close and in the night's light it read as gunmetal). The
## light from within is its glow map's (the sand's sparkle, and now its whole
## glass at half: tools/silver_texture.py's notes), at GLOW_E0 rather than
## the others' 0.35. On the model's own material (_dress_model's, which every
## Hour shares), as _tint_model takes that as its base each frame.
## (3 December, night) Gary's new model is clear glass in his pictures, the
## sky seen through it; Tripo's file says so (KHR_materials_volume), which
## Godot doesn't read, so it came in as white porcelain. Now it's drawn
## see-through (HOUR_ALPHA; a depth pre-pass so its own far side doesn't
## show through its near side), glossy, and still lit faintly from within.
const HOUR_ROUGH := 0.08
## (4 December, the critic's fourth review, 4) Its wings' see-through, and
## its body's as a share of it: the model marks its wings in its vertex
## colour's alpha (tools/glb_wing_mask.py: 1 on the wings, 0.6 elsewhere),
## which the material multiplies in, so the body stays at 0.3 as it was and
## the wings are a little less see-through.
const HOUR_ALPHA := 0.5
const HOUR_ALPHA_DAY := 0.3
const HOUR_SPECULAR := 0.85
const GLOW_E0 := {"unspent_hour": 0.6}
## (4 December, the critic's fourth review, 4: on the White Sky's snow it went
## a dull grey bottle, its wings all but gone; "keep the daylight look as it
## is") In the snow only: a cool-white light round its edge, so its outline
## reads against white; its wings' veins drawn pale blue-white from its glow
## map; a small warm light in its lower bulb, the sand's starlight, so it
## glows from within; and a soft shadow under it.
const HOUR_SHEEN := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec4 edge_col : source_color = vec4(0.78, 0.88, 1.0, 1.0);
uniform float edge_k = 0.0;
uniform vec4 wing_col : source_color = vec4(0.7, 0.84, 1.0, 1.0);
uniform float wing_k = 0.0;
uniform sampler2D veins : source_color, filter_linear_mipmap;
// (6 December, the critic's 28: once this pass was drawn at all, its cold
// edge light washed the warm sand out of the lower bulb, seen from above an
// empty snow globe. In the lower bulb its edge is the sand's colour, and
// fainter: low_y, the waist's height in the model's own units, the change
// made over low_band)
uniform vec4 sand_col : source_color = vec4(1.0, 0.82, 0.52, 1.0);
uniform float low_y = 0.36;
uniform float low_band = 0.08;
uniform float low_k = 0.4;
varying float wing;
varying float low;
void vertex() {
	// (the model's alpha: 0.6 on the body, 1.0 on the wings)
	wing = clamp((COLOR.a - 0.6) / 0.4, 0.0, 1.0);
	low = 1.0 - smoothstep(low_y - low_band, low_y + low_band, VERTEX.y);
}
void fragment() {
	float f = 1.0 - abs(dot(NORMAL, VIEW));
	float edge = pow(f, 3.0) * edge_k * (1.0 - wing * 0.6) * mix(1.0, low_k, low * (1.0 - wing));
	float v = dot(texture(veins, UV).rgb, vec3(0.333));
	float w = wing * wing_k * (0.12 + 0.9 * smoothstep(0.4, 0.85, v));
	ALBEDO = mix(edge_col.rgb, sand_col.rgb, low * (1.0 - wing)) * edge + wing_col.rgb * w;
}
"""
const HOUR_EDGE_SNOW := 0.9
const HOUR_WING_SNOW := 0.55
## The sand's light in its lower bulb: where (the model's own units, in its
## own space: below the waist, in the bulb's middle), its colour, how bright
## and how far (m, at the slot's scale), and its glow seen through the glass.
const HOUR_BULB := Vector3(0.0, 0.2, 0.137)
const HOUR_BULB_COL := Color(1.0, 0.86, 0.6)
const HOUR_BULB_E := 0.7
const HOUR_BULB_RANGE := 0.9
const HOUR_BULB_GLOW := 0.32
static var _hour_sheen: ShaderMaterial
static var _sand_sh: Shader

func _hour_glass(inst: Node3D, snow := false) -> void:
	if _hour_sheen == null:
		var sh := Shader.new()
		sh.code = HOUR_SHEEN
		_hour_sheen = ShaderMaterial.new()
		_hour_sheen.shader = sh
	_hour_sheen.set_shader_parameter("edge_k", HOUR_EDGE_SNOW if snow else 0.0)
	_hour_sheen.set_shader_parameter("wing_k", HOUR_WING_SNOW if snow else 0.0)
	for node in inst.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in mi.mesh.get_surface_count():
			var mat = mi.get_meta("_base_%d" % i) if mi.has_meta("_base_%d" % i) else mi.mesh.surface_get_material(i)
			if not mat is BaseMaterial3D:
				continue
			var m2 := mat as BaseMaterial3D
			m2.metallic = 0.0
			m2.metallic_texture = null
			m2.roughness = HOUR_ROUGH
			m2.roughness_texture = null
			m2.metallic_specular = HOUR_SPECULAR
			m2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
			# (the wings' mark: alpha only; the colour is white. In the snow
			# only: by day it's as it was, wings and body alike)
			m2.albedo_color.a = HOUR_ALPHA if snow else HOUR_ALPHA_DAY
			m2.vertex_color_use_as_albedo = snow
			m2.rim_enabled = true
			m2.rim = 0.6
			m2.rim_tint = 0.3
			# (its wings are single sheets: from in front they were only their
			# edges and veins, their faces turned away and not drawn)
			m2.cull_mode = BaseMaterial3D.CULL_DISABLED
			# (the critic's fifth review, 1: close to, the shadow map's steps
			# showed on the glass as a dark ladder by the face's mouth; clear
			# glass takes no shadow of its own)
			m2.disable_receive_shadows = true
			if m2.emission_texture != null:
				_hour_sheen.set_shader_parameter("veins", m2.emission_texture)
			m2.next_pass = _hour_sheen
			m2.set_meta("_hour_snow", snow)
	if snow:
		_hour_bulb(inst)


## (6 December, looking into the critic's sign-off review's 18, the ladder by
## the Hour's mouth) The snow's sheen (HOUR_SHEEN: the edge light on the
## glass and the wings' veins, review 4's 4, Gary's yes on 4 December) was
## never drawn while the Hour stood on the Circle: the tint's own copy of its
## material (_tint_model, every frame, the Hour always glowing) had its next
## pass set to the rim of light, in place of the sheen. In the snow the copy's
## next pass is a copy of the sheen now, and the rim after that.
## (Drawing the glass far sides first was tried for the ladder the same
## morning: it made no difference to it, and was taken out.)
## `hour_sheen_kept` false: as it was (the tests' before).
static var hour_sheen_kept := true

func _hour_sheen_on(ov: BaseMaterial3D) -> void:
	var sheen: ShaderMaterial = ov.get_meta("_hour_sheen") if ov.has_meta("_hour_sheen") else null
	var rim: Material = ov.next_pass if ov.next_pass != sheen and ov.next_pass != _hour_sheen else null
	if sheen == null:
		sheen = _hour_sheen.duplicate() as ShaderMaterial
		ov.set_meta("_hour_sheen", sheen)
	sheen.next_pass = rim
	ov.next_pass = sheen


## (6 December, Gary's "18 yes": the critic's sign-off review, the ladder of
## pale diamonds by the mouth in the face's close-up, "Buy me some time.")
## Found with tests/hour_face_peek: the face is the upper bulb's own front,
## and drawn solid it's clean. The ladder, and the strand that seemed to
## cross the mouth, were the inside of the glass seen through it: the bulb's
## far wall and the hollow behind the mouth, through a see-through surface
## that writes no depth (its alpha never reaches the 0.99 its pre-pass
## needs), so every layer behind the face was drawn over it. Switching off
## its sheen, its glow map, its normal map, its colour map or its wing mask
## changed nothing; drawing it in order (far sides first) changed nothing.
## For the close-up (WhiteSky._hour_face calls hour_face_clean) the upper
## bulb's front first writes its depth and nothing else (HOUR_DEPTH, a pass
## laid over the model at render_priority -1, below the waist and on the
## wings nothing), so what lies behind the face isn't drawn over it: the
## face reads as the glass's own face, still see-through. The sand in the
## lower bulb and the wings are left as they are. Off again after the shot.
const HOUR_DEPTH := """
shader_type spatial;
render_mode unshaded, cull_back, depth_draw_always, blend_mix, shadows_disabled, fog_disabled;
uniform float waist_y = 0.42;
varying float my;
varying float wing;
void vertex() {
	my = VERTEX.y;
	wing = clamp((COLOR.a - 0.6) / 0.4, 0.0, 1.0);
}
void fragment() {
	if (my < waist_y || wing > 0.5) {
		discard;
	}
	ALBEDO = vec3(0.0);
	ALPHA = 0.0;
}
"""
static var _hour_depth: ShaderMaterial
## (the tests: it's on)
var hour_face_cleaned := false

func hour_face_clean(on: bool) -> void:
	if on and _hour_depth == null:
		_hour_depth = _hour_depth_material()
	hour_face_cleaned = false
	for side in slots:
		for k in slots[side].size():
			var s = slots[side][k]
			if s == null or String(s.card_id) != "unspent_hour" or s.model == null or not is_instance_valid(s.model):
				continue
			for mi in (s.model as Node).find_children("*", "MeshInstance3D", true, false):
				var m := mi as MeshInstance3D
				var snowy := false
				for i in m.mesh.get_surface_count() if m.mesh != null else 0:
					var b = m.get_meta("_base_%d" % i) if m.has_meta("_base_%d" % i) else m.mesh.surface_get_material(i)
					if b is Material and (b as Material).get_meta("_hour_snow", false):
						snowy = true
				if not snowy:
					continue
				m.material_overlay = _hour_depth if on else null
				hour_face_cleaned = hour_face_cleaned or on


## The sand's light in the lower bulb, and its soft shadow (in the snow).
func _hour_bulb(inst: Node3D) -> void:
	var sks := inst.find_children("*", "Skeleton3D", true, false)
	if sks.is_empty():
		return
	var sk := sks[0] as Skeleton3D
	var bi := sk.find_bone(HOUR_NECK_BONE)
	if bi < 0:
		return
	var at := BoneAttachment3D.new()
	at.name = "BulbAt"
	at.bone_name = HOUR_NECK_BONE
	sk.add_child(at)
	var holder := Node3D.new()
	holder.name = "Bulb"
	holder.position = sk.get_bone_global_rest(bi).affine_inverse() * HOUR_BULB
	at.add_child(holder)
	var l := OmniLight3D.new()
	l.name = "BulbLight"
	l.light_color = HOUR_BULB_COL
	l.light_energy = HOUR_BULB_E
	l.shadow_enabled = false
	l.omni_range = HOUR_BULB_RANGE
	holder.add_child(l)
	var g := Sprite3D.new()
	g.name = "BulbGlow"
	g.texture = DuelFX.glow_tex()
	g.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	g.shaded = false
	g.transparent = true
	g.no_depth_test = false
	g.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	g.modulate = Color(HOUR_BULB_COL.r, HOUR_BULB_COL.g, HOUR_BULB_COL.b, HOUR_BULB_GLOW)
	g.pixel_size = 0.0022
	holder.add_child(g)
	inst.set_meta("hour_bulb", true)


func _hour_sand(inst: Node3D) -> void:
	var sks := inst.find_children("*", "Skeleton3D", true, false)
	if sks.is_empty():
		return
	var sk := sks[0] as Skeleton3D
	if sk.find_bone(HOUR_NECK_BONE) < 0:
		return
	var at := BoneAttachment3D.new()
	at.name = "SandAt"
	at.bone_name = HOUR_NECK_BONE
	sk.add_child(at)
	var p := GPUParticles3D.new()
	p.name = "Sand"
	p.amount = 54
	p.lifetime = 1.6
	p.preprocess = 1.6
	p.local_coords = true
	p.position = HOUR_NECK
	p.visibility_aabb = AABB(Vector3(-0.3, -0.3, -0.3), Vector3(0.6, 0.6, 0.6))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = HOUR_NECK_R * 0.25
	pm.direction = Vector3.UP
	pm.spread = 28.0
	pm.initial_velocity_min = 0.05
	pm.initial_velocity_max = 0.11
	pm.gravity = Vector3.ZERO
	pm.damping_min = 0.02
	pm.damping_max = 0.05
	pm.scale_min = 0.5
	pm.scale_max = 1.3
	var cr := Curve.new()
	cr.add_point(Vector2(0.0, 0.0))
	cr.add_point(Vector2(0.15, 1.0))
	cr.add_point(Vector2(0.6, 0.7))
	cr.add_point(Vector2(1.0, 0.0))
	var ct := CurveTexture.new()
	ct.curve = cr
	pm.alpha_curve = ct
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.02, 0.02)
	# (22 December: one shader for every Hour's sand, not a new one each)
	if _sand_sh == null:
		_sand_sh = Shader.new()
		_sand_sh.code = SAND_SHADER
	var m := ShaderMaterial.new()
	m.shader = _sand_sh
	# (pushed a glass's breadth to the camera: the waist's half-width)
	m.set_shader_parameter("push", HOUR_NECK_R)
	q.material = m
	p.draw_pass_1 = q
	at.add_child(p)


## Loads assets/models/creatures/<id>.glb (or summons/) when it exists and
## hides the cut-out behind it.
func _load_model(s: Slot, id: String) -> void:
	var path := model_path(id)
	if path == "":
		return
	var scene: PackedScene = _model_scene(path)
	if scene == null:
		return
	var inst := scene.instantiate()
	if not inst is Node3D:
		inst.queue_free()
		return
	s.model = inst
	s.add_child(inst)
	if id == "unspent_hour" and hour_sand:
		_hour_glass(inst, spectral_side >= 0)
		_hour_sand(inst)
	s.yaw = home_yaw(s)
	s.yaw_target = s.yaw
	s.yaw_until = 0.0
	# measure its height so it can be scaled to the slot
	var aabb := _merged_aabb(inst)
	# Models are scaled so their body (the bigger of height and length) fills
	# the slot; a raised tail shouldn't shrink the creature, but a wide
	# wingspan (a moth) counts, or it would dwarf its neighbours.
	s.model_h = maxf(0.01, maxf(aabb.size.y, maxf(aabb.size.z, aabb.size.x) * 0.8))
	s.model_floor = aabb.position.y
	s.model_tall = aabb.size.y / s.model_h
	s.anim = _find_anim(inst)
	if s.anim != null:
		s.anim.playback_default_blend_time = 0.15
		for nm in ["idle", "run", "victory"]:
			var real := _clip_name(s, nm)
			if real != "":
				s.anim.get_animation(real).loop_mode = Animation.LOOP_LINEAR
		# when a one-shot clip ends, settle back into idle
		s.anim.animation_finished.connect(func(_done: StringName) -> void:
			var idle := _clip_name(s, "idle")
			if idle != "" and s.anim.current_animation != idle:
				s.anim.play(idle, 0.25))
		play_clip(s.side, s.index, "idle")
	else:
		WingFlap.attach(inst)   # a model without clips still beats its wings (the Lantern Moth)
	_dress_model(inst)
	if _look_on:
		_lit(inst)   # (18 November: on the stage, not in a film, which keeps its own light)
	# a new Totem with no model of its own yet (Phase E) wears its stand-in's
	# shape in its own colour, plain, so it reads as a placeholder
	var d: Dictionary = DuelCards.CARDS.get(id, {})
	if d.has("stand_in_tint") and not path.ends_with("/%s.glb" % id):
		inst.set_meta("stand_in_tint", Color(String(d.stand_in_tint)))
	s.sprite.visible = false
	s.shadow.visible = true
	if s.side == spectral_side:
		spectral(inst)


## A Totem bursting in the White Sky's snow (_knockout, film mode): powder
## thrown out and settling, and fine slivers of light.
func _snow_burst(centre: Vector3, half: Vector3, tint: Color, spd: float) -> void:
	var r := maxf(half.x, maxf(half.y, half.z))
	var k := DuelField3D.fx_scale()
	DuelStrikeFX.emit(self, centre, {"amount": int(70 * k), "life": 1.6 / maxf(0.5, spd), "explode": 0.9, "speed": [1.0, 3.2],
		"shape": "sphere", "radius": r, "dir": Vector3.UP, "spread": 80.0, "gravity": Vector3(0, -1.4, 0), "damp": [1.2, 2.0],
		"tex": "glow", "blend": "mix", "size": 0.5, "grow": "swell", "cols": [Color(0.92, 0.95, 1.0, 0.55), Color(0.85, 0.9, 1.0, 0.0)]})
	DuelStrikeFX.emit(self, centre, {"amount": int(36 * k), "life": 0.9 / maxf(0.5, spd), "explode": 0.95, "speed": [3.0, 7.0],
		"shape": "sphere", "radius": r * 0.6, "dir": Vector3.UP, "spread": 90.0, "gravity": Vector3(0, -3.0, 0),
		"mode": "streak", "quad": Vector2(0.03, 0.45), "cols": [Color(1, 1, 1, 0.9), Color(tint, 0.3)]})
	DuelStrikeFX.emit(self, centre, {"amount": int(40 * k), "life": 1.3, "explode": 0.6, "speed": [0.2, 0.8], "shape": "sphere",
		"radius": r, "dir": Vector3.UP, "spread": 60.0, "gravity": Vector3(0, 0.4, 0), "tex": "star", "size": 0.14,
		"cols": [Color.WHITE, tint]})


# ============================================================ film mode ===
# The Night of the White Sky (3 November, Gary): Bram's duel twenty years
# ago, played by the real duel on this field and filmed (WhiteSky): no HUD,
# the field out in the snow of the Shardlands under the torn sky, the
# faceless hunter's Totems made of pale Sigil light ("hounds of white smoke").

## The side whose Totems are drawn as pale Sigil light (-1: none).
var spectral_side := -1
var _snow: GPUParticles3D
static var _spectral_mat: ShaderMaterial

const SPECTRAL := """
shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_opaque, unshaded;
// Over a Totem's own materials (material_overlay): pale smoke and Sigil
// light, brightest at the edges, drifting, the creature's shape kept.
uniform float t_off = 0.0;
float h(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
float n3(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h(i), h(i + vec3(1,0,0)), f.x), mix(h(i + vec3(0,1,0)), h(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(h(i + vec3(0,0,1)), h(i + vec3(1,0,1)), f.x), mix(h(i + vec3(0,1,1)), h(i + vec3(1,1,1)), f.x), f.y), f.z);
}
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	float flow = n3(wp * 2.2 + vec3(0.0, TIME * 0.9 + t_off, TIME * 0.3));
	flow = flow * 0.6 + n3(wp * 5.0 - vec3(TIME * 0.6, 0.0, 0.0)) * 0.4;
	// (29 November, Gary: the start of Bram's battle "doesn't look very good":
	// pale through and through, the pack burned to flat white blobs against
	// the snow. Now a core of cold smoke, the light at its edges and running
	// through it in threads of Sigil light, so each hound has a shape.)
	vec3 smoke = mix(vec3(0.3, 0.36, 0.5), vec3(0.62, 0.7, 0.86), flow);
	float thread = pow(1.0 - abs(2.0 * n3(wp * 3.1 + vec3(TIME * 0.5 + t_off, -TIME * 0.7, 0.0)) - 1.0), 14.0);
	vec3 sigil = vec3(0.78, 0.9, 1.0);
	ALBEDO = smoke * (0.7 + fres * 0.5) + sigil * (fres * 1.25 + thread * 0.85);
	ALPHA = clamp(0.8 + fres * 0.18 - (1.0 - flow) * 0.12, 0.0, 0.98);
}
"""


## A model drawn as pale Sigil light over its own shape (the hunter's hounds).
static func spectral(inst: Node3D) -> void:
	if _spectral_mat == null:
		var sh := Shader.new()
		sh.code = SPECTRAL
		_spectral_mat = ShaderMaterial.new()
		_spectral_mat.shader = sh
	for mi: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
		_drop_see_through(mi)
		mi.material_overlay = _spectral_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## A spectral model's see-through parts taken out of its mesh (8 November:
## the Blazehound's flames and the foxes' glows are flat cards with a
## picture cut out of them, and the smoke laid over the whole mesh stood
## off the hounds as white rectangles; a creature of smoke has no flames).
## The rest of the mesh is copied as it is, skin weights and all.
static func _drop_see_through(mi: MeshInstance3D) -> void:
	var src := mi.mesh as ArrayMesh
	if src == null:
		return
	var keep: Array = []
	for i in src.get_surface_count():
		var m := mi.get_active_material(i)
		if not (m is BaseMaterial3D and (m as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED):
			keep.append(i)
	if keep.is_empty() or keep.size() == src.get_surface_count():
		return
	var out := ArrayMesh.new()
	out.blend_shape_mode = src.blend_shape_mode
	for k in src.get_blend_shape_count():
		out.add_blend_shape(src.get_blend_shape_name(k))
	for i in keep:
		var flags := src.surface_get_format(i) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		out.add_surface_from_arrays(src.surface_get_primitive_type(i), src.surface_get_arrays(i),
			src.surface_get_blend_shape_arrays(i), {}, flags)
		out.surface_set_material(out.get_surface_count() - 1, mi.get_active_material(i))
	for i in src.get_surface_count():
		mi.set_surface_override_material(i, null)
	mi.mesh = out


## The field as a film of a duel in a snowstorm under the torn sky: the
## arena's painting and backdrop gone for trampled snow, the sky's shader
## (the village's, the Sigilfall's tear open across it), cold moonlight,
## driven snow and a heavier haze.
## (14 November: the Night of the White Sky dresses its own set over this
## one, the walk's Shardlands: WhiteSky._dress_duel. What's here is what any
## other film would stand on.)
## (3 December, Gary's yes to the story critic's 9: in the Night of the White
## Sky a purple badge, the Doomed eye, floated over the Veilfox in the
## climax's wide, where nothing should be on the screen but the duel.) A film
## shows no badges over its creatures (their marks on them stay), and no card
## lying on the floor under them (sync).
var _in_film := false

func film_mode(quality := 2) -> void:
	if world == null:
		return
	_in_film = true
	if _pieces != null:   # (21 December: a film's snow has no arena pieces standing in it)
		_pieces.queue_free()
		_pieces = null
	for side in slots:
		for i in slots[side]:
			var sl = slots[side][i]
			if sl != null:
				(sl as Slot).card.visible = false
	_undress()   # (5 November: the stage's rim light, shafts and embers are not the snowfield's)
	look_off()   # (18 November: nor the arena's look; the Totems keep their skin)
	_back.visible = false
	var snow := StandardMaterial3D.new()
	var nt := NoiseTexture2D.new()
	nt.width = 512
	nt.height = 512
	nt.seamless = true
	var fn := FastNoiseLite.new()
	fn.frequency = 0.012
	fn.fractal_octaves = 4
	nt.noise = fn
	var g := Gradient.new()
	g.set_color(0, Color(0.3, 0.34, 0.44))
	g.set_color(1, Color(0.62, 0.67, 0.78))
	nt.color_ramp = g
	snow.albedo_texture = nt
	snow.uv1_scale = Vector3(7, 7, 7)
	snow.roughness = 0.92
	snow.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mat.material_override = snow
	_mat_material = snow
	var ground := StandardMaterial3D.new()
	ground.albedo_texture = nt
	ground.uv1_scale = Vector3(46, 46, 46)
	ground.roughness = 0.95
	for c in world.get_children():
		if c is MeshInstance3D and c != _mat and (c as MeshInstance3D).mesh is PlaneMesh and absf(c.position.y + 0.03) < 0.001:
			(c as MeshInstance3D).material_override = ground
	var sky := Sky.new()
	var sm := ShaderMaterial.new()
	sm.shader = load("res://assets/shaders/village/sky.gdshader")
	sm.set_shader_parameter("zenith", Color(0.006, 0.009, 0.022))
	sm.set_shader_parameter("horizon", Color(0.05, 0.06, 0.1))
	sm.set_shader_parameter("tear_open", 1.2)
	sm.set_shader_parameter("sky_dim", 0.55)
	sky.sky_material = sm
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.36, 0.42, 0.62)
	_env.ambient_light_energy = 0.38
	_env.fog_light_color = Color(0.1, 0.12, 0.18)
	_env.fog_density = 0.04
	_env.glow_intensity = 0.8
	_glow_base = 0.8   # (the impact spikes come back to this)
	if cam != null:
		cam.attributes = null   # (a film keeps its own directed look: no far blur)
		_dof = null
	sun.light_color = Color(0.68, 0.76, 1.0)
	sun.light_energy = 0.55
	sun.rotation_degrees = Vector3(-38, -25, 0)
	if _hall != null:
		_hall.light_color = Color(0.8, 0.86, 1.0)
		_hall.light_energy = 0.7
	_mote_col = Color(0.85, 0.9, 1.0)
	_snow = snow_particles([700, 1500, 2600][clampi(quality, 0, 2)], Vector3(22, 9, 22), Vector3(-2.6, -2.2, 0.8))
	_snow.position = Vector3(0, 7, 0)
	world.add_child(_snow)


## Driven snow: soft flakes falling through a box `extents` about the node,
## blown by `wind` (m/s). Shared with the memory's walk (WhiteSky).
static func snow_particles(amount: int, extents: Vector3, wind: Vector3, flake := 0.06) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = amount
	p.lifetime = 6.0
	p.preprocess = 6.0
	p.visibility_aabb = AABB(-extents * 2.0 - Vector3(0, 12, 0), extents * 4.0 + Vector3(0, 12, 0))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = extents
	pm.direction = wind.normalized()
	pm.spread = 12.0
	pm.initial_velocity_min = wind.length() * 0.7
	pm.initial_velocity_max = wind.length() * 1.2
	pm.gravity = Vector3(0, -0.6, 0)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 1.4
	pm.turbulence_noise_scale = 3.0
	pm.scale_min = 0.5
	pm.scale_max = 1.3
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(flake, flake)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = DuelFX.dot_tex()
	m.albedo_color = Color(0.92, 0.95, 1.0, 0.85)
	m.vertex_color_use_as_albedo = true
	q.material = m
	p.draw_pass_1 = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p


## The model packs name their magic surfaces: fire, flame, mist, veil, water,
## fin and glow. Fire and mist are light, not paint, so they're drawn
## additively and unlit (the Blazehound's flame ribbons, say, which are
## alpha-blended, double-sided and emissive in the file); everything else
## keeps the artist's materials with a gentle emission.
static func _dress_material(m: BaseMaterial3D) -> void:
	var nm := m.resource_name.to_lower()
	var blended := m.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA
	if (nm.contains("fire") or nm.contains("flame") or nm.contains("ember")) and blended:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.emission_energy_multiplier = 0.9
		m.albedo_color = Color(0.9, 0.9, 0.9)
	elif (nm.contains("mist") or nm.contains("veil")) and blended:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.emission_energy_multiplier = 0.6
		m.albedo_color = Color(0.7, 0.7, 0.7)
	elif m.emission_enabled:
		m.emission_energy_multiplier = maxf(m.emission_energy_multiplier, 1.0) * 0.8


static func _merged_aabb(n: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var b: AABB = (mi as MeshInstance3D).get_aabb()
		b = (mi as Node3D).transform * b
		var p := mi.get_parent()
		while p != null and p != n and p is Node3D:
			b = (p as Node3D).transform * b
			p = p.get_parent()
		if first:
			out = b
			first = false
		else:
			out = out.merge(b)
	return out


static func _find_anim(n: Node) -> AnimationPlayer:
	var found := n.find_children("*", "AnimationPlayer", true, false)
	return found[0] if not found.is_empty() else null


## `tint_copy_kept` false: a new copy each time, as until 22 December (the
## tests' before); how many were made and used again (the tests').
static var tint_copy_kept := true
static var tint_copies_made := 0
static var tint_copies_reused := 0


## What of `base` a kept copy has to match to stand for it still: which
## material it is, and the switches the Hour's dressing sets on it after
## it's first tinted (_hour_glass).
static func _tint_stamp(base: BaseMaterial3D) -> int:
	return hash([base.get_instance_id(), base.transparency, base.cull_mode, base.rim_enabled, base.vertex_color_use_as_albedo,
		base.disable_receive_shadows, base.emission_enabled, base.normal_enabled, base.shading_mode, base.blend_mode])


func _tint_model(s: Slot, m: Color) -> void:
	# Only flashes and dimming change the model's look: a white flash lifts
	# the emission, dimming darkens the albedo. Otherwise the model's own
	# materials are left alone.
	var flash := maxf(0.0, maxf(m.r, maxf(m.g, m.b)) - 1.0)
	var dim := minf(1.0, minf(m.r, minf(m.g, m.b)))
	var tinted: bool = s.model.has_meta("stand_in_tint")
	var tint: Color = s.model.get_meta("stand_in_tint", Color.WHITE)
	var cr := s.crystal if s.crystal_mat != null else 0.0
	# (12 November) a glowing Totem's light: a slow breath at rest, the flare on a strike
	var glow := 0.0
	var gk := glow_of(s.card_id)
	if gk > 0.0 and not s.dying:
		glow = (0.08 + 0.08 * sin(_t * 1.7 + s.index * 2.1) + s.glow_boost) * gk
	for mi in s.model.find_children("*", "MeshInstance3D", true, false):
		var mesh := mi as MeshInstance3D
		for i in mesh.mesh.get_surface_count() if mesh.mesh != null else 0:
			var src := mesh.get_active_material(i)
			if not src is BaseMaterial3D:
				continue
			var key := "_base_%d" % i
			if not mesh.has_meta(key):
				mesh.set_meta(key, src)
			var base: BaseMaterial3D = mesh.get_meta(key)
			if s.crystal_mat != null:
				# turning to crystal (29 October): its own colours paling to
				# glass as the sheen climbs, glossy, lit from inside as it
				# cracks; the sheen itself is a second pass (DuelCrystal)
				var cov: BaseMaterial3D = mesh.get_surface_override_material(i)
				if cov == null or cov == base:
					cov = base.duplicate()
					mesh.set_surface_override_material(i, cov)
				var glass := s.crystal_tint
				var bc := base.albedo_color * (DuelArt.soft_tint(tint) if tinted else Color.WHITE)
				cov.albedo_color = bc.lerp(Color(glass.r * 0.8, glass.g * 0.8, glass.b * 0.8, bc.a), cr * 0.7)
				cov.metallic = lerpf(base.metallic, 0.5, cr)
				cov.roughness = lerpf(base.roughness, 0.1, cr)
				cov.emission_enabled = true
				cov.emission = (base.emission if base.emission_enabled else Color.BLACK).lerp(glass, cr * 0.6)
				cov.emission_energy_multiplier = (base.emission_energy_multiplier if base.emission_enabled else 0.0) + cr * 0.4 + s.crack * 0.7
				cov.next_pass = s.crystal_mat
				continue
			if flash <= 0.001 and dim >= 0.999 and not tinted and glow <= 0.001 and s.fx_tint_k <= 0.001:
				if mesh.get_surface_override_material(i) != null:
					mesh.set_surface_override_material(i, null)
				continue
			var ov: BaseMaterial3D = mesh.get_surface_override_material(i)
			# (22 December: its tinted copy is kept on the mesh and used
			# again. A glowing Totem's light breathes, and at the bottom of
			# each breath, every 3.7 s, the copy was dropped for a fifth of
			# a second and a new one made: a new material, its shader and
			# all its pipelines built again each time, for as long as the
			# Unspent Hour stood in Bram's duel; and the same at every flash
			# on any Totem. tests/shader_watch.gd.)
			if tint_copy_kept and (ov == null or ov == base):
				var was = mesh.get_meta("_tint_%d" % i) if mesh.has_meta("_tint_%d" % i) else null
				if was is BaseMaterial3D and int(mesh.get_meta("_tint_of_%d" % i, 0)) == _tint_stamp(base):
					ov = was
					mesh.set_surface_override_material(i, ov)
					tint_copies_reused += 1
			# (a stand-in keeps its own painted look, washed a little towards
			# its Totem's colour: until 27 October its solid surfaces went
			# plain in that colour, and Tam's River Hound, a Shieldhound in
			# blue, stood on the field as a glowing blue lump; Gary: "blue
			# for some reason")
			if ov == null or ov == base:
				ov = base.duplicate()
				# (what it's a copy of, noted on the mesh: a number noted on the
				# material itself would make it a kind of its own to the census)
				mesh.set_meta("_tint_of_%d" % i, _tint_stamp(base))
				mesh.set_meta("_tint_%d" % i, ov)
				mesh.set_surface_override_material(i, ov)
				tint_copies_made += 1
			var col := base.albedo_color
			if tinted:
				col = base.albedo_color * DuelArt.soft_tint(tint)
			if s.fx_tint_k > 0.001:
				# (12 November) an effect's colour over its own, its light and
				# shade kept: stone, ice, rage, possession
				var lum := col.r * 0.3 + col.g * 0.59 + col.b * 0.11
				var to := Color(s.fx_tint.r * (0.35 + lum), s.fx_tint.g * (0.35 + lum), s.fx_tint.b * (0.35 + lum), col.a)
				col = col.lerp(to, clampf(s.fx_tint_k, 0.0, 1.0))
			ov.albedo_color = col * Color(dim, dim, dim, 1.0)
			ov.emission_enabled = true
			ov.emission = Color(m.r, m.g, m.b).lerp(base.emission if base.emission_enabled else Color.BLACK, 0.0) * 0.5 if flash > 0.001 else (base.emission if base.emission_enabled else Color.BLACK)
			var e0 := base.emission_energy_multiplier if base.emission_enabled else 0.0
			if GLOW_TINT.has(s.card_id) and base.emission_enabled and flash <= 0.001:
				# (their glow in a colour of its own: the pale threads and robes
				# lit in their own colours only went whiter, and hardly showed)
				ov.emission = GLOW_TINT[s.card_id]
				e0 = float(GLOW_E0.get(s.card_id, 0.35))
			ov.emission_energy_multiplier = e0 + flash * 2.0 + (glow if base.emission_enabled else 0.0)
			if has_rim(s.card_id) and not s.dying:
				# (and its outline lit in that colour, faint at rest and blazing
				# as it strikes: a glow map on a pale body can only go whiter,
				# but a rim of coloured light reads on anything)
				if s.rim_mat == null:
					s.rim_mat = ShaderMaterial.new()
					s.rim_mat.shader = _rim_shader()
				# (25 November: its own colour every time. The colour was set once,
				# when the slot's first glowing Totem made the material, so whatever
				# stood there after it had that one's rim: an Ashen Drake called
				# where an Elderbark fell gathered its fire in a pale green light)
				s.rim_mat.set_shader_parameter("col", rim_col(s.card_id))
				s.rim_mat.set_shader_parameter("k", 0.18 + 0.08 * sin(_t * 1.7 + s.index * 2.1) + 1.5 * s.glow_boost)
				ov.next_pass = s.rim_mat
			elif ov.next_pass != null and ov.next_pass == s.rim_mat:
				ov.next_pass = null
			if hour_sheen_kept and base.get_meta("_hour_snow", false):
				_hour_sheen_on(ov)


static var _rim_sh: Shader


## The rim of light round a glowing Totem (GLOW_TINT): added over it,
## strongest where its surface turns away from the camera.
static func _rim_shader() -> Shader:
	if _rim_sh == null:
		_rim_sh = Shader.new()
		_rim_sh.code = """shader_type spatial;
render_mode blend_add, unshaded, cull_back, depth_draw_never;
uniform vec4 col : source_color = vec4(1.0);
uniform float k = 0.2;
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	ALBEDO = col.rgb * (0.6 + 1.4 * f);
	ALPHA = clamp(k * (0.05 + f), 0.0, 1.0);
}
"""
	return _rim_sh


## Totems whose glow map (<id>_glow.png, tools/split_creature.py --glow)
## flares as they strike, by how much its light rises at the height of it,
## and breathes a little at rest (12 November, Gary: the Glyph Warden "barely
## moves", a stone slab, so its purple and gold markings glow and blaze up
## on Rune Strike and Binding Glyph).
const FLARE := {"glyph_warden": 2.0, "scrivener": 2.0, "loomwarden": 2.6, "unspent_hour": 2.0, "weft_serpent": 2.2,
	# (28 November, Gary's yes: the Veilfox's four veils glow, as on its card;
	# tools/add_glow.py veil)
	"veilfox": 1.8,
	# (30 November, Gary's yes: the Dreamfox, the Veilfox's young form, a
	# fainter glow on the lilac tips of its two tails: add_glow.py veil at
	# 0.3 where the Veilfox's is 0.5, and no lit outline)
	"dreamfox": 1.0,
	# (28 November, night, Gary's yes: the Blazehound's mane, tail and cracks,
	# its glow map from split_creature.py --glow, flare as it lunges; then the
	# Infernal Warg's white-hot mane and tail and the Cinderpup's flames, so the
	# fire line and the hunter's pair all match)
	"blazehound": 1.5, "infernal_warg": 1.6, "cinderpup": 1.3}
## The colour the glow is lit in, for the ones whose glow map is pale (the
## Glyph Warden's is its own violet and gold): the Scrivener's quill and ink
## blue, the Loomwarden's threads gold, the Unspent Hour's sand violet, the
## Weft Serpent's threads a cold blue.
## (12 November, evening, Gary: yes to the outline glow for the ones that
## barely move, from the other gods.) Measured from their attack clips
## (tests/motion_probe.gd: how far the bones move over the clip against the
## creature's size; the Glyph Warden's is 0.05, most are 0.1 to 0.4): every
## model under 0.1, and the Lantern Moth, which has no clip at all. Keyed by
## model, so a card standing in on one of them glows too; lit in its card's
## element's colour (DuelFX.light), its outline only (no glow map).
const RIM_GLOW := {"hearth_salamander": 1.0, "river_hound": 1.0, "veilfox": 1.0, "elderbark": 1.0,
	"ashen_drake": 1.0, "quarry_golem": 1.0, "somnowl": 1.0, "emberwisp": 1.0, "lantern_moth": 1.0}


## How strongly a card's Totem glows and flares (0: it doesn't): FLARE for
## the ones with glow maps, RIM_GLOW by the model it stands as.
static func glow_of(card_id: String) -> float:
	if FLARE.has(card_id):
		return float(FLARE[card_id])
	return float(RIM_GLOW.get(model_key(card_id), 0.0))


## Whether its outline is lit (GLOW_TINT, or RIM_GLOW), and in what colour.
static func has_rim(card_id: String) -> bool:
	return GLOW_TINT.has(card_id) or (not FLARE.has(card_id) and glow_of(card_id) > 0.0)


static func rim_col(card_id: String) -> Color:
	if GLOW_TINT.has(card_id):
		return GLOW_TINT[card_id]
	return DuelFX.light(String(DuelCards.CARDS.get(card_id, {}).get("element", "")))


## The model a card stands as: its own, or the one it borrows (stand_in).
static func model_key(card_id: String) -> String:
	var d: Dictionary = DuelCards.CARDS.get(card_id, {})
	return String(d.get("stand_in", card_id))


const GLOW_TINT := {"scrivener": Color(0.5, 0.72, 1.0), "loomwarden": Color(1.0, 0.76, 0.32),
	"unspent_hour": Color(0.86, 0.9, 1.0), "weft_serpent": Color(0.55, 0.78, 1.0), "veilfox": Color(0.84, 0.56, 1.0)}
## (12 November, Gary: yes to the glow on Bram's god's other creatures too:
## tools/add_glow.py gave the Scrivener its quill and ink, the Loomwarden its
## gold and the threads catching the light, the Unspent Hour the sand
## sparkling in its glass, the Weft Serpent its brightest threads.) The
## sparks each throws up as it strikes, in its own light:
const FLARE_SPARKS := {"glyph_warden": Color(0.62, 0.45, 1.0), "scrivener": Color(0.6, 0.78, 1.0),
	"loomwarden": Color(0.95, 0.88, 0.62), "unspent_hour": Color(1.0, 0.94, 0.8), "weft_serpent": Color(0.72, 0.84, 1.0),
	"veilfox": Color(0.92, 0.72, 1.0), "dreamfox": Color(0.97, 0.78, 1.0), "blazehound": Color(1.0, 0.58, 0.18),
	"infernal_warg": Color(1.0, 0.82, 0.52), "cinderpup": Color(1.0, 0.62, 0.22)}
## Those that stand in a ring of their own glyphs (the Warden's markings are
## on its front only).
const GLYPH_RINGS := ["glyph_warden"]


## The ring of glyphs on the ground under a glowing Totem (12 November,
## Gary: yes to it, so the Glyph Warden's glow shows from behind as well,
## where it has no markings): its own marks, violet diamonds and gold
## (assets/art/fx/glyph_ring.png, tools/make_glyph_ring.py), turning slowly
## against the rune circle, breathing with the markings, and blazing up and
## out a little as it strikes. Out as it turns to glass.
const GLYPH_RING := 2.5
const GLYPH_VIOLET := Color(0.62, 0.45, 1.0)


func _glyph_ring(s: Slot, fade: float) -> void:
	var on := fade > 0.02 and GLYPH_RINGS.has(s.card_id) and not s.dying
	s.glyphs.visible = on
	if not on:
		return
	var a := (0.42 + 0.1 * sin(_t * 1.7 + s.index * 2.1) + 0.58 * s.glow_boost) * fade
	s.glyph_mat.albedo_color = Color(1, 1, 1, clampf(a, 0.0, 1.0))
	var k := 1.0 + 0.1 * s.glow_boost
	s.glyphs.scale = Vector3(k, k, k)
	s.glyphs.rotation_degrees = Vector3(-90, 0, -rad_to_deg(s.spin) * 0.6 + _t * 4.0)


## What a Totem carries, shown on it while it lasts (12 November, Gary:
## "every effect shows on the person affected somehow"; DuelStatusMarks):
## a mark per effect, made when it comes and freed when it goes, at its feet
## (`at`, slot space), moved each frame; out while it turns to glass or the
## slot is faded out. The creature's colours drawn towards Petrified's stone,
## Frozen's ice, Enraged's red or Possessed's violet.
func _sync_marks(s: Slot, t, v, at: Vector3) -> void:
	var fx: Array = DuelStatusMarks.effects_of(t)
	var h := s.creature_h
	for id in s.marks.keys():
		if not fx.has(id):
			(s.marks[id] as Node3D).queue_free()
			s.marks.erase(id)
	var by := String(t.get_meta("silence_by", "")) if t.has_meta("silence_by") else ""
	if s.marks.has("silenced") and String((s.marks["silenced"] as Node3D).get_meta("by", "")) != by:
		# (who bound it is known a moment after the Silence is: made again in its colours)
		(s.marks["silenced"] as Node3D).queue_free()
		s.marks.erase("silenced")
	for id in fx:
		if not s.marks.has(id):
			var mk := DuelStatusMarks.build(self, String(id), h, {"silence_by": by})
			mk.set_meta("by", by)
			s.marks_root.add_child(mk)
			s.marks[id] = mk
	if s.marks.has("silenced"):
		# (hidden while the Warden's ring is still on its way over)
		(s.marks["silenced"] as Node3D).visible = not t.has_meta("silence_hold")
		if t.has_meta("silence_hold"):
			(s.marks["silenced"] as Node3D).set_meta("born", _t)   # (its badge pops in as the ring lands)
	s.marks_root.position = at
	# (3 December: none in a film, _in_film: the Confused question marks over
	# the Loomwarden and the Doomed eye over the Veilfox in the Night of the
	# White Sky, where nothing is on the screen but the duel)
	s.marks_root.visible = v.fade > 0.02 and not s.dying and not s.shattered and not _in_film
	var info2 := {}
	# (the badges over its head, in a row across the camera's view)
	var row: Array = []
	var rise := false
	for id in fx:
		if DuelStatusMarks.BADGES.has(id):
			row.append(id)
		if DuelStatusMarks.RISERS.has(id):
			rise = true
	if _in_film:
		info2["no_badges"] = true
	if not row.is_empty():
		info2["badges"] = row
		info2["row_y"] = h + (1.05 if rise else 0.55)
		var right := Vector3.RIGHT
		if cam != null:
			right = s.marks_root.global_transform.basis.inverse() * cam.global_transform.basis.x
			right.y = 0.0
			right = right.normalized() if right.length() > 0.01 else Vector3.RIGHT
		info2["right"] = right
	if fx.has("doomed"):
		info2["doom_left"] = 3 - int(t.cond("soul").get("dawns", 0))
	# (the ones you can cure, their badges glowing gold: DuelScreen._cures)
	var cd: Dictionary = cures.get(t.uid, {})
	if not cd.is_empty():
		var lv := {}
		for id in cd:
			lv[id] = int((cd[id] as Dictionary).get("level", 0))
		info2["cure"] = lv
	# (the turns each has left, for the dots under its badge)
	var left := {}
	for id in fx:
		if DuelConditions.is_condition(id):
			var c: Dictionary = t.cond(DuelConditions.kind_of(id))
			left[id] = 3 - int(c.get("dawns", 0)) if id == "doomed" else int(c.get("left", 0))
		elif t.boons.has(id):
			left[id] = int((t.boons[id] as Dictionary).get("left", 0))
	info2["left"] = left
	if fx.has("shielded"):
		info2["shield_k"] = float(t.shield) / maxf(1.0, float(t.max_hp()) * 0.5)
	var i := 0
	for id in fx:
		DuelStatusMarks.tick(s.marks[id], _t, h, i, info2)
		i += 1
	var tn: Array = DuelStatusMarks.tint(fx, _t)
	s.fx_tint = tn[0]
	s.fx_tint_k = 0.0 if s.dying else float(tn[1])
	if s.model == null and s.sprite.visible:
		s.sprite.modulate = DuelArt.stand_in_tint(s.card_id) * Color.WHITE.lerp(s.fx_tint, s.fx_tint_k)


## What can cure the conditions on the player's own Totems, from the screen
## (DuelScreen._cures): their badges glow gold.
var cures := {}


## The effect badge (DuelStatusMarks) under a point on the screen, in this
## field's parent's coordinates: {side, slot, id, at}, or {} when none is
## there. A finger's width of slack round each; the nearest wins.
func badge_at(pt: Vector2) -> Dictionary:
	if cam == null:
		return {}
	var best := {}
	var best_d := INF
	var right := _cam_right()
	for side in slots.keys():
		for slot in (slots[side] as Dictionary).keys():
			var s: Slot = slots[side][slot]
			if s == null or s.marks_root == null or not s.marks_root.is_visible_in_tree():
				continue
			for id in s.marks.keys():
				var mk := s.marks[id] as Node3D
				var bd := mk.get_node_or_null("badge") as Node3D
				if bd == null or not mk.visible or bd.scale.x < 0.5:
					continue
				var w := bd.global_position
				if cam.is_position_behind(w):
					continue
				var c := cam.unproject_position(w) + position
				var r := c.distance_to(cam.unproject_position(w + right * DuelStatusMarks.BADGE * 0.5) + position)
				var d := c.distance_to(pt)
				if d <= maxf(r * 1.2, r + 14.0) and d < best_d:
					best_d = d
					best = {"side": side, "slot": slot, "id": String(id), "at": c}
	return best


func _clear_marks(s: Slot) -> void:
	for id in s.marks.keys():
		(s.marks[id] as Node3D).queue_free()
	s.marks.clear()
	s.fx_tint_k = 0.0


## The Glyph Warden's ring leaping onto the Totem it silences (12 November,
## Gary: "Show the silence"): a ring of its glyphs lifts from under the
## Warden, arcs over and settles round the other's feet, where it stays while
## the Silence lasts (DuelStatusMarks, "silenced"). From anything else the
## same leap in silver.
func glyph_leap(a: Vector3, b: Vector3, col: Color, dur := 0.9) -> float:
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(GLYPH_RING, GLYPH_RING)
	q.mesh = qm
	var mat := _additive(load("res://assets/art/fx/glyph_ring.png"))
	# (bright, and drawn over what it passes: it has to read in flight over
	# the lit floors as well as the dark sky)
	mat.albedo_color = Color(col.r * 2.0, col.g * 2.0, col.b * 2.0, 1.0)
	mat.no_depth_test = true
	q.material_override = mat
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fx_parent().add_child(q)
	# a trail of its light left behind it in the air
	DuelStrikeFX.emit(self, Vector3.ZERO, {"parent": q, "local": false, "emit_for": dur, "explode": 0.0,
		"amount": 70, "life": 0.55, "shape": "ring", "radius": GLYPH_RING * 0.42, "speed": [0.0, 0.25],
		"gravity": Vector3(0, -0.5, 0), "tex": "dot", "size": 0.16, "bright": 2.4,
		"cols": [col.lightened(0.4), Color(col, 0.0)]})
	q.position = a + Vector3(0, 0.05, 0)
	q.rotation_degrees.x = -90
	var tw := q.create_tween()
	tw.tween_method(func(u: float) -> void:
		if not is_instance_valid(q):
			return
		q.position = a.lerp(b, u) + Vector3(0, 0.05 + sin(u * PI) * 2.2, 0)
		q.rotation_degrees = Vector3(-90 + 30.0 * sin(u * PI), 0, u * 540.0)
		var k := 1.0 - 0.45 * sin(u * PI)
		q.scale = Vector3(k, k, k), 0.0, 1.0, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(rise.bind(b + Vector3(0, 0.05, 0), col, 20, 0.8, 1.6))
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.3)
	tw.tween_callback(q.queue_free)
	return dur


## Its markings blaze up over a strike `secs` long and settle again; the
## glyphs on the ground throw up a few violet sparks with it.
## The Totems whose flare is heard too: [its sound, its pitch]. (29 November,
## Gary's yes to "a short fire whoosh under the flare when a fire creature
## strikes": the burst of flame, fire_flare, tools/make_fire_flare.py's
## stand-in until Gary makes his own, pitched by size, the Cinderpup's
## highest; then his yes to "a soft shimmer sound when the Veilfox's veils
## flare as it casts": veil_shimmer, tools/make_veil_shimmer.py's.) Each a
## little under the blow (FLARE_SOUND_DB).
const FLARE_SOUND := {"blazehound": ["fire_flare", 1.0], "infernal_warg": ["fire_flare", 0.84],
	"cinderpup": ["fire_flare", 1.16], "veilfox": ["veil_shimmer", 1.0]}
const FLARE_SOUND_DB := {"fire_flare": -4.0, "veil_shimmer": -5.0}

func _flare(s: Slot, secs: float) -> void:
	if FLARE_SOUND.has(s.card_id):
		var snd: String = FLARE_SOUND[s.card_id][0]
		Sfx.shared().play(snd, float(FLARE_SOUND[s.card_id][1]) * randf_range(0.97, 1.03), float(FLARE_SOUND_DB.get(snd, -4.0)))
	rise(foot_world(s.side, s.index) + Vector3(0, 0.05, 0), FLARE_SPARKS.get(s.card_id, rim_col(s.card_id) if has_rim(s.card_id) else GLYPH_VIOLET), 26, 0.9, 1.6)
	if s.glow_tw != null and s.glow_tw.is_valid():
		s.glow_tw.kill()
	var up := clampf(secs * 0.22, 0.12, 0.35)
	s.glow_tw = create_tween()
	s.glow_tw.tween_property(s, "glow_boost", 1.0, up).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	s.glow_tw.tween_interval(maxf(0.1, secs * 0.35))
	s.glow_tw.tween_property(s, "glow_boost", 0.0, maxf(0.3, secs * 0.45)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)


## Clip names the game asks for, and what a model may call them instead.
const CLIP_ALIASES := {
	"idle": ["idle", "breathe", "breathing"],
	"attack": ["attack", "bite", "pounce", "strike", "lunge"],
	"hit": ["hit", "hit_react", "hurt", "damage", "recoil", "stagger"],
	"ko": ["ko", "defeat", "death", "die", "collapse", "faint"],
	"summon": ["summon", "spawn", "appear", "rise", "enter"],
	"victory": ["victory", "win", "cheer", "celebrate"],
	"run": ["run", "charge", "walk", "dash"],
	"guard": ["guard", "block", "defend", "brace"],
	"rest": ["rest", "sleep", "sit", "lie", "crouch"],
}


static func _clip_name(s: Slot, want: String) -> String:
	return _clip_in(s.anim, want)


static func _clip_in(anim: AnimationPlayer, want: String) -> String:
	if anim == null:
		return ""
	for nm in CLIP_ALIASES.get(want, [want]):
		if anim.has_animation(nm):
			return nm
		for existing in anim.get_animation_list():
			if String(existing).to_lower() == nm:
				return String(existing)
	return ""


## Whether a Summon has a 3D model to descend with.
static func has_summon_model(id: String) -> bool:
	return ResourceLoader.exists("res://assets/models/summons/%s.glb" % id)


## The Demigod comes down onto the middle of the field, lands with a shock,
## roars its attack, then lifts away. Awaitable; `on_land` is called at the
## moment it touches down so the screen can fire its own effects.
## (15 November: `stay`, a film's: it doesn't go back up the beam; it's left
## standing where it landed, summon_standing, part way through its roar, for
## the blow to land with it there. The Night of the White Sky's Last Page.)
## (28 November, Gary: "i want when you do a summon in the battle as well as
## playing the movie that the summoned deity actually does something")
## `keep`: it lands, roars, and stays standing on the field for its own blow
## (SummonBlow): summon_now holds what the blow needs of it, and summon_away
## takes it back up the beam once the blow has landed.
var summon_standing: Node3D
var summon_now := {}

func summon_descend(id: String, col: Color, speed: float = 1.0, on_land: Callable = Callable(), stay := false, keep := false) -> void:
	var scene: PackedScene = _model_scene("res://assets/models/summons/%s.glb" % id)
	if scene == null:
		return
	var god := scene.instantiate() as Node3D
	if god == null:
		return
	var holder := Node3D.new()
	var at := Vector3(0, 0, -0.8)
	holder.position = at
	_fx_parent().add_child(holder)
	holder.add_child(god)
	var aabb := _merged_aabb(god)
	var h := maxf(0.01, aabb.size.y)
	var want_h := SUMMON_H
	var k := want_h / h
	if aabb.size.x * k > 9.0:
		k = 9.0 / aabb.size.x
	god.scale = Vector3(k, k, k)
	god.rotation.y = 0.12
	god.position = Vector3(0, -aabb.position.y * k, 0)
	var anim := _find_anim(god)
	for mi in god.find_children("*", "MeshInstance3D", true, false):
		var mesh := mi as MeshInstance3D
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if mesh.mesh == null:
			continue
		for i in mesh.mesh.get_surface_count():
			var mat := mesh.get_active_material(i)
			if mat is BaseMaterial3D:
				var m2: BaseMaterial3D = (mat as BaseMaterial3D).duplicate()
				_dress_material(m2)
				mesh.mesh.surface_set_material(i, m2)
	_skin(god, "res://assets/models/summons/%s.glb" % id)   # (18 November: its normal map)
	if _look_on:
		_lit(god)
	# a light of its element at its heart
	var lamp := OmniLight3D.new()
	lamp.light_color = col
	lamp.light_energy = 0.0
	lamp.omni_range = 11.0
	lamp.light_volumetric_fog_energy = HAZE_FLASH
	lamp.position = Vector3(0, want_h * 0.45, 0.5)
	holder.add_child(lamp)
	# down the beam
	var drop := 1.1 / speed
	holder.position.y = 9.0
	pillar(at, col, 14.0, 3.2, drop + 0.4)
	rise(at, col, 60, drop + 0.6, 4.0)
	if anim != null:
		var sp := _clip_in(anim, "summon")
		if sp != "":
			anim.play(sp)
			anim.speed_scale = maxf(0.6, anim.get_animation(sp).length / drop)
	# the camera lifts its gaze to take the Demigod in
	_cam_to(_home_pos + Vector3(0, 0.4, 0.6), Vector3(at.x, want_h * 0.42, at.z), drop)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(holder, "position:y", 0.0, drop).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(lamp, "light_energy", 2.6, drop)
	await tw.finished
	if on_land.is_valid():
		on_land.call()
	cam_shake(16.0)
	cam_punch(0.06)
	summon_now = {"id": id, "holder": holder, "god": god, "anim": anim, "k": k, "h": want_h, "lamp": lamp, "col": col}
	var sks := god.find_children("*", "Skeleton3D", true, false)
	if not sks.is_empty():
		var sk: Skeleton3D = sks[0]
		summon_now["skel"] = sk
		summon_now["head"] = maxi(sk.find_bone("Head"), sk.find_bone("mixamorig:Head"))
	# the roar (kept for its blow: its victory, the attack is the blow's)
	var hold := 1.4 / speed
	if anim != null:
		var atk := _clip_in(anim, "victory" if keep else "attack")
		if atk == "":
			atk = _clip_in(anim, "attack")
		if atk != "":
			anim.speed_scale = 1.0 * speed
			anim.play(atk, 0.1)
			hold = anim.get_animation(atk).length / speed + 0.3 / speed
	if stay:
		summon_standing = holder
		summon_now = {}
		await get_tree().create_timer(hold * 0.5).timeout
		return
	if keep:
		await get_tree().create_timer(minf(hold, SUMMON_ROAR_KEPT / speed)).timeout
		summon_clip("idle", 1.0, 0.4)
		return
	await get_tree().create_timer(hold).timeout
	await summon_away(speed)


const SUMMON_H := 4.8   # how tall a Summon stands (m)
## How long a kept Summon roars on landing before its blow (s, at Normal).
const SUMMON_ROAR_KEPT := 1.3

## Is a Summon standing on the field for its blow?
func summon_kept() -> bool:
	return not summon_now.is_empty() and is_instance_valid(summon_now.get("holder"))


## A point on the standing Summon: `up` of the way up it, `fwd` m out in
## front of it the way it faces.
func summon_point(up: float = 0.55, fwd: float = 0.6) -> Vector3:
	if not summon_kept():
		return Vector3(0, 2.4, -0.8)
	var holder: Node3D = summon_now.holder
	var yaw := holder.rotation.y + 0.12
	return holder.position + Vector3(0, float(summon_now.h) * up, 0) + Vector3(sin(yaw), 0, cos(yaw)) * fwd


## Where it stands, on the floor beneath it.
func summon_feet() -> Vector3:
	if not summon_kept():
		return Vector3(0, 0, -0.8)
	var p: Vector3 = (summon_now.holder as Node3D).position
	return Vector3(p.x, 0.0, p.z)


## Plays one of its clips (its nearest name: _clip_in); the clip's length
## at that speed, 0 if it has none.
func summon_clip(want: String, speed: float = 1.0, blend: float = 0.15) -> float:
	if not summon_kept() or summon_now.anim == null:
		return 0.0
	var anim: AnimationPlayer = summon_now.anim
	var nm := _clip_in(anim, want)
	if nm == "":
		return 0.0
	anim.speed_scale = speed
	anim.play(nm, blend)
	return anim.get_animation(nm).length / maxf(0.05, speed)


## Turns it to face `p` over `dur`.
func summon_face(p: Vector3, dur: float) -> void:
	if not summon_kept():
		return
	var holder: Node3D = summon_now.holder
	var d := Vector3(p.x - holder.position.x, 0, p.z - holder.position.z)
	if d.length() < 0.1:
		return
	var cur := holder.rotation.y
	var yaw := cur + wrapf(atan2(d.x, d.z) - 0.12 - cur, -PI, PI)   # (the model turned 0.12 in its holder)
	create_tween().tween_property(holder, "rotation:y", yaw, dur).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)


## Moves it to stand over `p` (its x and z), `lift` m up off the floor.
func summon_move(p: Vector3, lift: float, dur: float) -> void:
	if not summon_kept():
		return
	var holder: Node3D = summon_now.holder
	create_tween().tween_property(holder, "position", Vector3(p.x, lift, p.z), dur).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)


## The shot that holds everything in `points` (the Summon where it will stand,
## top and bottom, and its blow's targets): from the home view's side, as
## far back as it takes.
func summon_frame(points: Array, dur: float, cut := false) -> void:
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	var all := points.duplicate()
	for p: Vector3 in all:
		lo = lo.min(p)
		hi = hi.max(p)
	if all.is_empty():
		return
	var c := (lo + hi) * 0.5
	var dir := (_home_pos - _home_look).normalized()
	var r := (hi - lo).length() * 0.5
	var dist := maxf(r / tan(deg_to_rad(_home_fov * 0.5)) * SUMMON_FRAME_ROOM, _home_pos.distance_to(_home_look) * 0.85)
	var look := c - Vector3(0, SUMMON_FRAME_DROP, 0)
	if cut:
		cam_shot(look + dir * dist, look, 0.0, -1.0, true)
	else:
		_cam_to(look + dir * dist, look, dur)


## (29 November, Gary's yes) In close on the standing Summon as its power
## gathers: its head and shoulders, from in front of it and round a little
## towards your side, a touch below its eyes, so it looms. Framed on its own
## head (its Head bone, where it has one; Gary's next yes: each to its own
## shape, Somnyx sat low with a guess at where heads are), `out` its heights
## off and looking `below` of its height under the head (-1: the defaults).
func summon_closeup(dur: float, out := -1.0, below := -1.0, low := -1.0) -> void:
	if not summon_kept():
		return
	var holder: Node3D = summon_now.holder
	var yaw := holder.rotation.y + 0.12
	var fwd := Vector3(sin(yaw), 0, cos(yaw))
	var home := Vector3(_home_pos.x - holder.position.x, 0, _home_pos.z - holder.position.z).normalized()
	var h := float(summon_now.h)
	var head := summon_head()
	var under := below if below >= 0.0 else SUMMON_CLOSE_BELOW
	# (29 November, Gary's yes: clear of the Totems. Round from its front
	# towards your side by the first of SUMMON_CLOSE_ROUNDS, low enough that it
	# looms; or, if a Totem would stand in the shot from there, the next way
	# round, then the same from nearer or higher up (SUMMON_CLOSE_WAYS), the
	# first with none, the fewest if none is clear. Never
	# further round than towards its side: its face, not its back)
	var best_pos := Vector3.ZERO
	var best := INF
	var look := head
	var best_look := head
	for way: Vector2 in SUMMON_CLOSE_WAYS:
		var rise := way.x
		# (nearer, it looks at the head itself, with room over it for the
		# wind-up's rearing and raised arms; at its furthest, a little below)
		var k := clampf((way.y - SUMMON_CLOSE_NEAR) / (1.0 - SUMMON_CLOSE_NEAR), 0.0, 1.0)
		look = head - Vector3(0, h * lerpf(-SUMMON_CLOSE_OVER, under, k), 0)
		for r: float in SUMMON_CLOSE_ROUNDS:
			var d := (fwd * (1.0 - r) + home * r).normalized()
			var pos := look + d * (h * (out if out > 0.0 else SUMMON_CLOSE_OUT) * way.y) - Vector3(0, h * ((low if low >= 0.0 else SUMMON_CLOSE_LOW) - rise), 0)
			pos.y = maxf(pos.y, SUMMON_CLOSE_FLOOR)
			var n := in_shot(pos, look)
			if n < best - 0.001:
				best = n
				best_pos = pos
				best_look = look
			if n <= 0.0:
				break
		if best <= 0.0:
			break
	_cam_to(best_pos, best_look, dur)


## How much of the Totems stands in the shot from `pos` looking at `look`,
## between the camera and there (in frame at the home lens, between the black
## bars the Summon has up, with a little room): 0 for none, and for each one in it, up to 1 a Totem just inside
## an edge to 2 one well in.
func in_shot(pos: Vector3, look: Vector3) -> float:
	var ahead := (look - pos)
	var reach := ahead.length()
	if reach < 0.01:
		return 0.0
	ahead /= reach
	var right := ahead.cross(Vector3.UP).normalized()
	var up := right.cross(ahead)
	var tv := tan(deg_to_rad(_home_fov * 0.5)) * (1.0 - 2.0 * DuelScreen.LETTERBOX)   # (what shows between a film's black bars)
	var th := tan(deg_to_rad(_home_fov * 0.5)) * SHOT_ASPECT
	var n := 0.0
	for side in slots:
		for i in slots[side]:
			var sl = slots[side][i]
			if sl == null or String(sl.card_id) == "":
				continue
			# (as a column from its feet to a little over its height, for
			# ears, horns and flames: the most of it in the shot)
			var ch := maxf(0.4, float(sl.creature_h))
			var r := ch * SHOT_ROOM
			var most := 0.0
			for up_k: float in SHOT_UP:
				var v := foot_world(int(side), int(i)) + Vector3(0, ch * up_k, 0) - pos
				var along := v.dot(ahead)
				if along <= 0.05 or along > reach * 0.92:
					continue
				var kx := (along * th + r - absf(v.dot(right))) / r
				var ky := (along * tv + r - absf(v.dot(up))) / r
				if kx > 0.0 and ky > 0.0:
					most = maxf(most, clampf(minf(kx, ky), 0.0, 2.0))
			n += most
	return n


const SHOT_ASPECT := 16.0 / 9.0   # the widest a screen is, for what's in a shot
const SHOT_ROOM := 0.3   # how much of its height round each point up a Totem counts as it...
const SHOT_UP := [0.25, 0.65, 1.1]   # ...the points, up it (its height 1; over it, for ears, horns and flames)
## The ways round from in front of it (0) towards your side (1) the close-up
## tries, in order (in_shot).
const SUMMON_CLOSE_ROUNDS := [0.4, 0.2, 0.6, 0.0, -0.25, -0.5]   # (below 0: round the other way, away from your side)
## ...and from how much higher (its height 1) and how much nearer (1: as
## far as SUMMON_CLOSE_OUT), in order: nearer first (a Totem in front of it
## is then behind the camera), then higher (a Totem below the shot).
const SUMMON_CLOSE_NEAR := 0.6    # the nearest of SUMMON_CLOSE_WAYS...
const SUMMON_CLOSE_OVER := 0.05   # ...where it looks this far over its head (its height 1)
const SUMMON_CLOSE_WAYS := [Vector2(0.0, 1.0), Vector2(0.0, 0.78), Vector2(0.0, 0.6), Vector2(0.15, 0.78), Vector2(0.15, 0.6),
	Vector2(0.3, 0.78), Vector2(0.3, 0.6), Vector2(0.5, 0.6)]


## Where the standing Summon's head is now: its Head bone, or a guess.
func summon_head() -> Vector3:
	if not summon_kept():
		return Vector3(0, 3.6, -0.8)
	var holder: Node3D = summon_now.holder
	var sk = summon_now.get("skel")
	var bi := int(summon_now.get("head", -1))
	if sk is Skeleton3D and is_instance_valid(sk) and bi >= 0 and holder.get_parent() is Node3D:
		var g: Vector3 = (sk as Skeleton3D).global_transform * (sk as Skeleton3D).get_bone_global_pose(bi).origin
		return (holder.get_parent() as Node3D).to_local(g)
	return summon_point(SUMMON_HEAD_GUESS, 0.0)


const SUMMON_CLOSE_BELOW := 0.14  # what it looks at: this far below its head (its height 1)...
const SUMMON_CLOSE_OUT := 1.7     # ...from this far off (its height 1)...
const SUMMON_CLOSE_LOW := 0.04    # ...this far below that (its height 1)
const SUMMON_CLOSE_FLOOR := 2.4   # never lower than this (m): over every Totem's head
const SUMMON_HEAD_GUESS := 0.85   # where its head is, up it, if it has no Head bone


const SUMMON_FRAME_ROOM := 1.35   # how much room round them in the shot (1: their whole sphere)
const SUMMON_FRAME_DROP := 0.3    # m the shot looks below their middle (the bars and the HUD along the top; the hand is away)


## And away, back up the beam: the standing Summon, or a kept one.
func summon_away(speed: float = 1.0) -> void:
	if not summon_kept():
		summon_now = {}
		return
	var holder: Node3D = summon_now.holder
	var god: Node3D = summon_now.god
	var lamp: OmniLight3D = summon_now.lamp
	var col: Color = summon_now.col
	summon_now = {}
	var at := Vector3(holder.position.x, 0.0, holder.position.z)
	var lift := 0.9 / speed
	pillar(at, col, 14.0, 2.4, lift + 0.3)
	flash_light(at + Vector3(0, 3, 0), col, 10.0, lift, 14.0)
	cam_home(lift)
	var tw2 := create_tween().set_parallel(true)
	tw2.tween_property(holder, "position:y", holder.position.y + 11.0, lift).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	tw2.tween_property(god, "scale", god.scale * 0.4, lift).set_ease(Tween.EASE_IN)
	tw2.tween_property(lamp, "light_energy", 0.0, lift)
	await tw2.finished
	holder.queue_free()


## A move with a clip of its own on its Totem's model, by card and move name
## (30 November, Gary's yes: the Dreamfox made every move with the same
## spring; now it nips with its bite for Psy Nip, the head drawn back and
## snapped forward, and holds its sleep spell for Hypnotic Gaze, its tails
## raised and swaying, both from his own clips). The rest play `attack`.
## (27 December, Gary's yes: the Blazehound paws the ground before his
## Inferno Rush, and gallops it: LEAP_CLIPS.)
## (31 December: the 27 new creatures. The move not named here is its `attack`.)
const MOVE_CLIPS := {"dreamfox": {"Psy Nip": "bite", "Hypnotic Gaze": "sleep_spell"},
	"blazehound": {"Inferno Rush": "scratch_ground"},
	"ashen_drake": {"Scorch Breath": "breath", "Cinder Storm": "wing_storm"},
	"bloomsprite": {"Petal Mend": "cast", "Pollen Burst": "burst"},
	"boulderox": {"Landslide": "slam"},
	"brassback": {"Clank": "slam"},
	"burrowmole": {"Tunnel Ambush": "paw_ground"},
	"deepmaw": {"Crushing Tide": "tail_lash", "Maelstrom": "surge"},
	"elderbark": {"Ancient Grasp": "grasp"},
	"emberwisp": {"Spark": "cast", "Kindle": "burst"},
	"gilded_sentinel": {"Judgement": "judgement"},
	"hearth_salamander": {"Fire Spit": "roar"},
	"ironhide": {"Steel Wall": "fortress"},
	"lantern_moth": {"Glimmer": "cast", "Dazzle": "burst"},
	"mirewidow": {"Web Snare": "web_cast"},
	"mossling": {"Vine Snare": "slam"},
	"pebblit": {"Pebble Toss": "rock_toss"},
	"plague_asp": {"Venom Surge": "surge"},
	"quarry_golem": {"Slam": "slam", "Rockfall": "stomp"},
	"riptide_serpent": {"Water Lash": "tail_lash", "Riptide": "surge"},
	"shieldhound": {"Shield Bash": "slam"},
	"somnowl": {"Night Screech": "roar"},
	"sparkkit": {"Crackle": "shake"},
	"stormcaller": {"Thunderhead": "lightning"},
	"thornwarden": {"Wild Growth": "wild_growth"},
	"thought_eater": {"Devour Thought": "mind_drain"},
	"thunder_ram": {"Thunder Charge": "paw_ground"},
	"voltlynx": {"Chain Lightning": "roar"}}


## A Totem with a cry of its own for a duel won: the clip, and its sound
## [file, pitch, dB, seconds into the clip] (27 December, Gary's yes: the
## Blazehound throws his head back and howls: DuelScreen._winner_howls). The
## howl is the real one from the Night of the White Sky, a little higher: the
## hunter's pack is his kind. (A quiet file, hence the dB.) A recording saved as cry_blazehound_win plays
## in its place.
const WIN_CLIPS := {"blazehound": "howl"}
const WIN_SOUND := {"blazehound": ["hunter_howl", 1.12, 2.0, 0.55]}


## A Totem's fire flaring outside a strike, for `secs` (its own flare and
## sound, FLARE), with embers going up round it.
func blaze(side: int, slot: int, secs: float) -> void:
	var s: Slot = slots[side][slot]
	if s == null or s.card_id == "":
		return
	if glow_of(s.card_id) > 0.0:
		_flare(s, secs)
	var at := foot_world(side, slot)
	var col: Color = FLARE_SPARKS.get(s.card_id, rim_col(s.card_id))
	floor_wave(at, col, 3.4, 0.7)
	flash_light(at + Vector3(0, s.creature_h * 0.8, 0), col, 5.0, secs * 0.8, 7.0)


static func move_clip(card_id: String, move_name: String) -> String:
	return String((MOVE_CLIPS.get(card_id, {}) as Dictionary).get(move_name, ""))


## Plays a clip on a slot's model (no-op without a model). Returns the clip's
## length in seconds, or 0. `own`: a clip of the model's own to play instead
## when it has it (MOVE_CLIPS), as the `want` it stands for (an attack's
## flare goes with it).
func play_clip(side: int, slot: int, want: String, speed_scale: float = 1.0, own: String = "") -> float:
	var s: Slot = slots[side][slot]
	if s.anim == null:
		if want == "attack" and glow_of(s.card_id) > 0.0 and s.model != null:
			_flare(s, 1.0)   # (the Lantern Moth has no rig to strike with: it still lights up)
		return 0.0
	var nm := _clip_name(s, want)
	if own != "" and s.anim.has_animation(own):
		nm = own
	if nm == "":
		if want == "attack" and glow_of(s.card_id) > 0.0 and s.model != null:
			_flare(s, 1.0)   # (no clip to strike with: it still lights up)
		return 0.0
	s.anim.speed_scale = speed_scale
	s.anim.play(nm, 0.12 if want != "idle" else 0.25)
	var secs := s.anim.get_animation(nm).length / maxf(0.01, speed_scale)
	if want == "attack" and glow_of(s.card_id) > 0.0:
		_flare(s, secs)
	return secs


func _drive_anim(_s: Slot, _v) -> void:
	pass   # clips are driven explicitly by the screen's effects (play_clip)


## A Totem badly hurt (13 November, Gary's yes: "below a third of their
## health they move slower and hunch lower"): under WOUNDED of its Health its
## model sits WOUNDED_SQUASH as tall and leans WOUNDED_LEAN to a side, its
## breathing slower and deeper (WOUNDED_BREATH), its idle clip played at
## WOUNDED_IDLE; healed above it, it straightens and its idle comes back to
## speed. Only the idle is slowed (an attack, a hit, a guard play as they
## were), and none of it while it turns to glass.
const WOUNDED := 1.0 / 3.0
const WOUNDED_SQUASH := 0.9
const WOUNDED_LEAN := 0.07
const WOUNDED_BREATH := 1.3
const WOUNDED_IDLE := 0.7


func _wounded_idle(s: Slot, hurt: bool) -> void:
	if s.anim == null or s.dying:
		return
	var idle := _clip_name(s, "idle")
	if idle == "" or s.anim.current_animation != idle:
		return
	var to := WOUNDED_IDLE if hurt else 1.0
	if absf(s.anim.speed_scale - to) > 0.001 and (s.anim.speed_scale >= WOUNDED_IDLE - 0.001 and s.anim.speed_scale <= 1.001):
		s.anim.speed_scale = move_toward(s.anim.speed_scale, to, get_process_delta_time() * 0.6)


## Is the Totem in this slot badly hurt (WOUNDED)? For the tests.
func wounded(side: int, slot: int) -> bool:
	var s: Slot = slots[side][slot]
	return s.model != null and s.pose.y < 0.95 and s.stance == "strike"


## A Totem's stance on its model (Phase A): a guard or rest clip when the
## model has one; otherwise a held pose (sync: braced lower and leaning for
## Guard, settled down for Rest, back up for Strike).
func set_stance(side: int, slot: int, stance: String) -> void:
	var s: Slot = slots[side][slot]
	s.stance = stance
	s.stance_clip = false
	if s.model == null:
		return
	if stance == "strike":
		play_clip(side, slot, "idle")
	elif play_clip(side, slot, stance) > 0.0:
		s.stance_clip = true


func _ring_state(s: Slot, h: String, base: Color, a: float) -> void:
	var col := base
	var spin_speed := 0.25
	match h:
		"target":
			col = Color(1.0, 0.85, 0.4)
			a = 1.0
			spin_speed = 0.9
		"selected":
			col = Color(0.65, 0.9, 1.0)
			a = 1.0
			spin_speed = 0.6
		"ready":
			col = base.lerp(Color(0.6, 0.85, 1.0), 0.4)
			a = 0.75 + 0.25 * sin(_t * 2.6)
		_:
			if _dressed:
				# (5 November: the sigils breathe, each at its own moment)
				a *= 1.0 - RING_BREATHE * 0.5 + RING_BREATHE * 0.5 * sin(_t * 1.7 + s.index * 1.3 + s.side * 2.1)
	s.ring_mat.albedo_color = Color(col, a * 0.8)
	s.spin += spin_speed * (1.0 if s.side == 0 else -1.0) * get_process_delta_time()
	s.ring.rotation_degrees = Vector3(-90, 0, rad_to_deg(s.spin))
	var show := h == "target" or h == "selected"
	s.mark.visible = show
	if show:
		var pulse := 0.5 + 0.5 * sin(_t * 6.0)
		s.mark_mat.albedo_color = Color(col, 0.4 + 0.35 * pulse)
		s.mark.scale = Vector3.ONE * (1.0 + 0.08 * pulse)
		s.mark.rotation_degrees = Vector3(-90, 0, -rad_to_deg(s.spin) * 1.5)


# =============================================================== camera ===
# The camera's moves. Until 4 November it only leaned (cam_focus: a touch
# closer and lower, never turning); now it can be put anywhere and look
# anywhere (cam_shot), with the idle drift, the shake and the fov punch
# still laid over it, and the screen uses that for the attack shots, the
# knockout close-up and the hero shot of a big call (DuelScreen, "4
# November"). Every move counts in cam_moves, so a return home planned
# after a hit can tell if a later move has taken over.

## The lens for a shot (degrees, vertical; the home view is 33).
const SHOT_FOV_BEHIND := 40.0    # pushed in behind an attacker, looking across at its target
const SHOT_FOV_CLOSE := 37.0     # close on where a blow lands
const SHOT_FOV_HERO := 44.0      # the low hero shot of a big call, rising up it
const SHOT_FOV_KO := 38.0        # the knockout close-up
## Where the attack shots stand (metres).
const BEHIND_BACK := 5.4         # behind the attacker, back from its body...
const BEHIND_SIDE := 2.5         # ...off to one side (towards the middle of the field)...
const BEHIND_UP := 1.7           # ...and this much above its body's centre
const BEHIND_AIM := 0.6          # how far along from attacker to target the camera looks (0 attacker, 1 target)
const CLOSE_BACK := 5.2          # short of where the blow lands, on the attacker's side
const CLOSE_SIDE := 1.9
const CLOSE_UP := 2.5
const LIFE_BACK := 8.4           # a blow on Life lands beyond the row: the camera stays back so the row is in the frame...
const LIFE_SIDE := 2.4
const LIFE_UP := 3.8             # ...and higher
const HERO_OUT := 3.3            # in front of a called Totem (towards its enemies)
const HERO_SIDE := 1.3
const HERO_LOW := 0.45           # the hero shot starts this high off the floor...
const HERO_RISE := 0.95          # ...and rises to this share of the Totem's height above the floor
const KO_OUT := 3.4              # in front of a Totem knocked out (short of the row across)
const KO_SIDE := 1.5
const KO_UP := 1.0               # share of its height the camera stands at
## The far blur (CameraAttributesPractical, only at Gfx.level() 2: a Mac or
## a phone set to Full): what's this far past the shot's subject softens.
const DOF_MARGIN := 2.6          # the blur starts this far beyond the subject
const DOF_TRANSITION := 7.0      # and comes in over this distance
const DOF_AMOUNT := 0.055        # how soft (Godot's dof_blur_amount; 0.1 is a strong blur)
## The grade: the glow spikes on a big impact, the colour drains in slow motion.
const GLOW_BASE := 0.55          # the Environment's glow at rest
const GLOW_SPIKE := 1.65         # times the base, at the top of an impact's spike (0.55 to 0.9)
const GLOW_SPIKE_SECS := 0.4     # the whole spike, up and back
const SAT_BASE := 1.12           # the Environment's saturation at rest
const SAT_SLOW := 0.72           # the saturation while time is slowed

var _glow_base := GLOW_BASE
var _sat_base := SAT_BASE
var _dof: CameraAttributesPractical = null
var _glow_tw: Tween
var _sat_tw: Tween
var _dof_tw: Tween


func set_home(pos: Vector3, look: Vector3) -> void:
	_home_pos = pos
	_home_look = look
	_home_fov = cam_fov
	cam_pos = pos
	cam_look = look


func cam_home(dur: float = 0.6) -> void:
	if roam_on:
		# (8 November) home is wherever the moving camera is on its way round
		# (or the true home while the player is choosing): it flows out of
		# the shot onto that path, from where it is
		_roam_from_here(dur)
		dof_off(dur)
		return
	_cam_to(_home_pos, _home_look, dur, _home_fov)
	dof_off(dur)


## Leans towards a point on the field: a touch closer and lower, so both
## rows stay on screen under the HUD. (With the far blur on, what lies well
## beyond the point softens.)
## (22 December) A film holding its own shot through something the screen
## leans the camera towards (WhiteSky: the shot over Bram's shoulder held
## while the Totem he calls throws the Warg back): no lean is taken while
## true. Set before the thing is staged: the film hears of a call after the
## screen has already begun to lean (WhiteSky sets it at the player's tap).
var focus_held := false

func cam_focus(target: Vector3, amount: float = 0.35, dur: float = 0.35) -> void:
	if focus_held:
		return
	if roam_on:
		# (the moving camera leans in from its own path, not from home)
		roam_lean(target, amount, dur)
		return
	var lean := Vector3(target.x * 0.25, -1.2, (target.z - _home_look.z) * 0.25 - 0.9) * amount
	var to_pos := _home_pos + lean
	var to_look := _home_look + Vector3(target.x * 0.3, 0.0, (target.z - _home_look.z) * 0.3) * amount
	_cam_to(to_pos, to_look, dur)
	if amount >= 0.3:
		dof_far(to_pos.distance_to(target), dur)


## Called as the camera cuts (cam_shot with `cut`), before the new shot is
## drawn: a film moves what mustn't be seen moving on a cut (WhiteSky's
## hooded figure, back to its place).
var on_cut := Callable()

## Puts the camera at `pos` looking at `look` over `dur` seconds, with the
## lens at `fov` degrees (under 0: unchanged). The drift, shake and punch
## still apply. `cut` true jumps there at once and then holds (a cut).
func cam_shot(pos: Vector3, look: Vector3, dur: float, fov: float = -1.0, cut: bool = false) -> void:
	if cut:
		if _cam_tw != null and _cam_tw.is_valid():
			_cam_tw.kill()
		_following = false
		_r_view = {}
		cam_pos = pos
		cam_look = look
		if fov > 0.0:
			cam_fov = fov
		cam_moves += 1
		if on_cut.is_valid():
			on_cut.call()
	else:
		_cam_to(pos, look, dur, fov)
	dof_far(pos.distance_to(look), maxf(0.05, dur))


## The shot from low behind a Totem about to strike, looking across at
## what it's striking: [pos, look]. The camera stands off to the side the
## middle of the field is on, so the attacker is at the edge of the frame
## and its target in the middle.
func shot_behind(body: Vector3, aim: Vector3, side: int) -> Array:
	var d := _flat_dir(body, aim, side)
	if Vector3(aim.x - body.x, 0, aim.z - body.z).length() < 0.2:
		aim = body + d * (MY_Z - RIVAL_Z)   # (a blow on every Totem across: look at the row across)
	var right := d.cross(Vector3.UP).normalized()
	var toward_mid := -signf(body.x) if absf(body.x) > 0.5 else 1.0
	var pos := body - d * BEHIND_BACK + right * (BEHIND_SIDE * toward_mid) + Vector3(0, BEHIND_UP, 0)
	var look := body.lerp(aim, BEHIND_AIM)
	look.y = minf(body.y, aim.y) * 0.75
	return [pos, look]


## The shot close on where a blow lands, from the attacker's side: [pos,
## look]. `on_life` for a blow on a duellist's Life, which lands beyond
## their row: further back and higher, so the row is in the frame.
func shot_close(land: Vector3, from: Vector3, side: int, on_life: bool = false) -> Array:
	var d := _flat_dir(from, land, side)
	var right := d.cross(Vector3.UP).normalized()
	var toward_mid := -signf(land.x) if absf(land.x) > 0.5 else 1.0
	var back := LIFE_BACK if on_life else CLOSE_BACK
	var side_off := LIFE_SIDE if on_life else CLOSE_SIDE
	var up := LIFE_UP if on_life else CLOSE_UP
	var pos := land - d * back + right * (side_off * toward_mid) + Vector3(0, up, 0)
	var look := Vector3(land.x, land.y * 0.7, land.z)
	return [pos, look]


## How high the top of a Totem is over its place, as it stands (m).
func top_of(s: Slot) -> float:
	if s == null or s.card_id == "":
		return 2.0
	return s.creature_h * (1.05 * s.model_tall if s.model != null else 1.0) + (0.35 if s.fly else 0.0)


## (31 December: the 27 new creatures stand their full height where the old
## ones were long and low, and most of them lost the top of their heads in the
## close shot of an attack, behind the rival's hand of cards.) A shot [camera,
## looking at, lens] made to have `top` in the picture, clear of that hand:
## tilted up first, by no more than `tilt` degrees (what that loses is under
## your own hand of cards), then its lens widened, by no more than HEAD_WIDEN.
## A shot that has it in already is left as it is.
const HEAD_ROOM := 0.8        # of the half-picture above the middle: the hand hangs over the rest
const HEAD_WIDEN := 16.0
func with_head_in(c: Array, top: Vector3, tilt := 0.0) -> Array:
	if c.size() < 3:
		return c
	var way := (c[1] as Vector3) - (c[0] as Vector3)
	var ahead := way.normalized()
	var right := ahead.cross(Vector3.UP).normalized()
	var to: Vector3 = top - (c[0] as Vector3)
	if to.dot(ahead) < 0.4:
		return c
	var over := atan2(to.dot(right.cross(ahead)), to.dot(ahead)) - atan(HEAD_ROOM * tan(deg_to_rad(float(c[2])) * 0.5))
	if over <= 0.0:
		return c
	ahead = ahead.rotated(right, minf(over, deg_to_rad(tilt)))
	var need := rad_to_deg(atan(to.dot(right.cross(ahead)) / to.dot(ahead) / HEAD_ROOM)) * 2.0
	return [c[0], (c[0] as Vector3) + ahead * way.length(), clampf(need, float(c[2]), float(c[2]) + HEAD_WIDEN)]


## The low hero shot of a Totem just called: from in front of it (its
## enemies' side), looking up; `k` 0 is the start down by the floor, 1 the
## top of its rise. [pos, look]
## `out_k` stands the camera further off (an Ascension's pillar of light
## would fill the lens from HERO_OUT).
func shot_hero(side: int, slot: int, k: float, out_k: float = 1.0) -> Array:
	var s: Slot = slots[side][slot]
	var foot := foot_world(side, slot)
	var h: float = s.creature_h if s.card_id != "" else 2.0
	# (31 December: a long, low one, a Blightrat or a Salamander, was at the
	# bottom of its own picture, under the hand of cards)
	h = minf(h, top_of(s) / 0.9)
	var d := ahead_of(side)
	var right := d.cross(Vector3.UP).normalized()
	var toward_mid := -signf(foot.x) if absf(foot.x) > 0.5 else 1.0
	var pos := foot + d * (HERO_OUT * out_k) + right * (HERO_SIDE * toward_mid)
	pos.y = foot.y + lerpf(HERO_LOW, h * HERO_RISE, k)
	var look := foot + Vector3(0, h * lerpf(0.58, 0.5, k), 0)
	return [pos, look]


## The close-up of a Totem being knocked out: [pos, look].
func shot_ko(side: int, slot: int) -> Array:
	var s: Slot = slots[side][slot]
	var foot := foot_world(side, slot)
	var h: float = s.creature_h if s.card_id != "" else 2.0
	var d := ahead_of(side)
	var right := d.cross(Vector3.UP).normalized()
	var toward_mid := -signf(foot.x) if absf(foot.x) > 0.5 else 1.0
	var pos := foot + d * KO_OUT + right * (KO_SIDE * toward_mid) + Vector3(0, h * KO_UP, 0)
	var look := foot + Vector3(0, h * 0.5, 0)
	return [pos, look]


## (25 November, Gary's yes to an attack staged in three shots "in every duel,
## not just Bram's": these two came from WhiteSky, which made them for the
## film's.) The two of them in one picture, for a blow's crossing: from
## beside and a little behind `near` (`hand`: 1 its right, -1 its left, as it
## faces `far`; `back` and `aside` m), low, looking across at `far`. `near`
## stands in the near side of the picture and `far` across the Circle in the
## other, so what crosses between them crosses the picture. `h`: how tall
## `near` stands. `drop` lowers what the camera looks at, which lifts the two
## of them up the picture (a played duel's hand of cards lies over the bottom
## of it). [camera, looking at, lens]
func two_shot(near: Vector3, far: Vector3, hand: float, h: float, back := 1.0, aside := 3.6, lens := 44.0, drop := 0.0) -> Array:
	var d := Vector3(far.x - near.x, 0.0, far.z - near.z)
	if d.length() < 0.6:
		return []
	d = d.normalized()
	var right := d.cross(Vector3.UP).normalized()
	var pos := near - d * back + right * hand * aside
	pos.y = clampf(h * 0.45, 0.8, 1.5)
	var look := near.lerp(far, 0.44)
	look.y = maxf(0.55, minf(near.y, far.y) * 0.9) - drop
	return [pos, look, lens]


## Is another Totem standing between a camera at `pos` and `at`? (`but`: the
## slots of the Totems being looked at, left out.)
func blocked(pos: Vector3, at: Vector3, but: Array = []) -> bool:
	var seg := at - pos
	var len2 := seg.length_squared()
	if len2 < 0.01:
		return false
	for side in slots:
		for i in slots[side]:
			var sl = slots[side][i]
			if sl == null or String(sl.card_id) == "" or but.has(sl):
				continue
			var c := body_world(int(side), int(i))
			var k := clampf((c - pos).dot(seg) / len2, 0.0, 1.0)
			if k > 0.97:
				continue
			if (pos + seg * k).distance_to(c) < float(sl.creature_h) * 0.4:
				return true
	return false


## Is one of the arena's standing pieces (a lantern post, a cart) in front of
## `at` in a picture taken from `pos`? One nearer than him counts anywhere in
## the frame (`wide` degrees either side), as it stands large and dark there.
## (27 December: the howl's side view had a post down the middle of it.)
func piece_between(pos: Vector3, at: Vector3, clear := 0.75, wide := 32.0) -> bool:
	if _pieces == null:
		return false
	var a := Vector2(pos.x, pos.z)
	var b := Vector2(at.x, at.z)
	for n in _pieces.get_children():
		if n.name.begins_with("Ground") or not n is Node3D:
			continue
		var c := Vector2((n as Node3D).position.x, (n as Node3D).position.z)
		if Geometry2D.get_closest_point_to_segment(c, a, b).distance_to(c) < clear:
			return true
		if a.distance_to(c) < a.distance_to(b) and absf(rad_to_deg((b - a).angle_to(c - a))) < wide:
			return true
	return false


## The slot of the Totem standing at `p` (within a stride of it), or null.
func slot_at(p: Vector3):
	for side in slots:
		for i in slots[side]:
			var sl = slots[side][i]
			if sl == null or String(sl.card_id) == "":
				continue
			var c := foot_world(int(side), int(i))
			if Vector2(c.x - p.x, c.z - p.z).length() < 0.9:
				return sl
	return null


## How a camera at `pos` looking at `look` through `lens` sees the point `p`:
## where it is in the stage's picture (x to the right and y up, in the
## picture's half-heights from its middle, so the picture is 16/9 either way
## by 1 up and down) and how far ahead of the lens (z; under 0 is behind it).
func seen_from(pos: Vector3, look: Vector3, lens: float, p: Vector3) -> Vector3:
	var f := (look - pos).normalized()
	var r := f.cross(Vector3.UP)
	if r.length() < 0.001:
		return Vector3(0, 0, -1)
	r = r.normalized()
	var u := r.cross(f)
	var v := p - pos
	var depth := v.dot(f)
	if depth < 0.05:
		return Vector3(0, 0, depth)
	var t := tan(deg_to_rad(lens) * 0.5) * maxf(0.2, _view)
	return Vector3(v.dot(r) / (depth * t), v.dot(u) / (depth * t), depth)


## The crossing's shot for a blow between `near` (on the camera's half of
## the Circle: your Totem, or where a blow on your Life lands) and `far`
## (the one across): the two of them in one picture, so what crosses between
## them crosses the picture. [camera, looking at, lens]
## (25 November, a played duel's: three Totems a side stand in each other's
## way, and the first clear place of four, which was enough for the film's
## two or three, left a neighbour's back filling a third of the picture or
## standing between the two.) Every place it could be filmed from is tried
## and marked (_cross_marks), and the best taken: from beside and behind
## `near` over its shoulder (two_shot, CROSS_PLACES, either hand), and from
## out to the side of the two, three quarters on (CROSS_SIDE), each low, and
## higher (CROSS_HEIGHTS) where the low ones are crowded: the lower and the
## nearer the better, but never with a Totem standing over either of the two,
## a neighbour's back across the foreground, one of the two under the hand of
## cards or out at the picture's edge, or the lens inside anything.
## `drop` lowers what the low shots look at, which lifts the two of them up
## the picture clear of the hand. `ok` (a Callable taking the shot, optional)
## can turn a place down.
const CROSS_PLACES := [[1.4, 4.2], [0.4, 4.6], [2.6, 3.4], [3.4, 2.4]]
const CROSS_HEIGHTS := [0.0, 1.9, 2.9, 4.2]   # 0: low, by `near`'s own height
const CROSS_HEIGHT_COST := [0.0, 0.35, 1.0, 1.9]   # what each height costs a place's mark: the lower the better, other things equal
const CROSS_SIDE := 1.0                  # the side shot stands where the two are this share of the half-picture apart...
const CROSS_SIDE_BACK := 0.32            # ...and this share of its distance round towards `near`'s end (so it looks up the Circle, at the arena's painting)
const CROSS_BODY := 0.36                 # a Totem's body, as a ball this share of its height across
## What crossing_shot last chose, for the tests: [which place, its mark].
var cross_pick: Array = []

func crossing_shot(near: Vector3, far: Vector3, lens := 44.0, drop := 0.0, ok := Callable()) -> Array:
	var near_slot = slot_at(near)
	var far_slot = slot_at(far)
	if far_slot == near_slot:
		far_slot = null
	var h := float(near_slot.creature_h) if near_slot != null else 2.0
	var way := Vector3(far.x - near.x, 0.0, far.z - near.z)
	var span := way.length()
	if span < 0.6:
		return []
	var d := way / span
	var right := d.cross(Vector3.UP).normalized()
	var outer := signf(near.x) if absf(near.x) > 0.5 else (signf(near.x - far.x) if absf(near.x - far.x) > 0.5 else 1.0)
	var hand := 1.0 if right.x * outer >= 0.0 else -1.0
	var t := tan(deg_to_rad(lens) * 0.5)
	var best: Array = []
	var best_mark := INF
	var n := 0
	for hi in CROSS_HEIGHTS.size():
		var up := float(CROSS_HEIGHTS[hi])
		# over `near`'s shoulder
		for pi in CROSS_PLACES.size():
			for hd in [hand, -hand]:
				var c: Array = two_shot(near, far, float(hd), h, float(CROSS_PLACES[pi][0]), float(CROSS_PLACES[pi][1]), lens, drop if hi == 0 else 0.0)
				if not c.is_empty() and hi > 0:
					c[0] = Vector3((c[0] as Vector3).x, up, (c[0] as Vector3).z)
					c[1] = Vector3((c[1] as Vector3).x, 0.35, (c[1] as Vector3).z)
				n += 1
				var m: float = _cross_mark(c, near, far, near_slot, far_slot, ok) + float(CROSS_HEIGHT_COST[hi]) + pi * 0.1 + (0.0 if float(hd) == hand else 0.06)
				if m < best_mark:
					best_mark = m
					best = c
					cross_pick = ["shoulder %d, hand %d, height %d" % [pi, int(hd), hi], m]
		# from out to the side of the two, three quarters on
		var dist := clampf(span * 0.5 / (CROSS_SIDE * t), 5.0, 12.0)
		for hd in [hand, -hand]:
			var mid := near.lerp(far, 0.5)
			var pos: Vector3 = mid + right * float(hd) * dist - d * dist * CROSS_SIDE_BACK
			pos.y = clampf(h * 0.5, 0.9, 1.5) if hi == 0 else up
			var look := Vector3(mid.x, (0.6 - drop * 0.6) if hi == 0 else 0.35, mid.z)
			var c2: Array = [pos, look, lens]
			n += 1
			var m2: float = _cross_mark(c2, near, far, near_slot, far_slot, ok) + float(CROSS_HEIGHT_COST[hi]) + 0.25 + (0.0 if float(hd) == hand else 0.06)
			if m2 < best_mark:
				best_mark = m2
				best = c2
				cross_pick = ["side, hand %d, height %d" % [int(hd), hi], m2]
	return best


## A crossing shot's mark (the lower the better; 0 is a clean picture of the
## two). What costs it: one of the two behind the lens (not a shot at all),
## out at the picture's edge, under the hand of cards, too small to make out
## or cropped; one standing over the other, or the two too close together
## across the picture for anything to be seen to cross; another Totem
## standing over either of them, or across the foreground, or the lens in it;
## and the lens off the mat's side of things or looking back at the player.
func _cross_mark(c: Array, near: Vector3, far: Vector3, near_slot, far_slot, ok: Callable) -> float:
	if c.is_empty() or (ok.is_valid() and not bool(ok.call(c))):
		return INF
	var pos: Vector3 = c[0]
	var look: Vector3 = c[1]
	var lens := float(c[2])
	var t := tan(deg_to_rad(lens) * 0.5) * maxf(0.2, _view)
	var mark := 0.0
	if absf(pos.x) > 12.5 or absf(pos.z) > 12.5:
		return INF
	var seen: Array = []   # [where in the picture, how big]
	for pair in [[near, near_slot], [far, far_slot]]:
		var sl = pair[1]
		var s := seen_from(pos, look, lens, pair[0])
		if s.z < 0.6:
			return INF
		var r := (float(sl.creature_h) * CROSS_BODY if sl != null else 0.45) / (s.z * t)
		seen.append([s, r])
		if absf(s.x) > 1.2:
			mark += 1.5 + (absf(s.x) - 1.2) * 5.0
		if s.y - r * 0.5 < -0.42:
			mark += 1.0 + (-0.42 - (s.y - r * 0.5)) * 5.0   # (under the hand of cards)
		if s.y > 0.7:
			mark += 1.5
		if sl != null:
			if r < 0.1:
				mark += (0.1 - r) * 40.0
			if r > 0.7:
				mark += (r - 0.7) * 5.0
	var a: Vector3 = seen[0][0]
	var b: Vector3 = seen[1][0]
	var gap := Vector2(a.x - b.x, a.y - b.y).length()
	var need := float(seen[0][1]) + float(seen[1][1])
	if gap < need:
		mark += 5.0 * (need - gap) / need
	var apart := absf(a.x - b.x)
	if apart < 0.8:
		mark += (0.8 - apart) * 3.0
	for side in slots:
		for i in slots[side]:
			var sl = slots[side][i]
			if sl == null or String(sl.card_id) == "" or sl == near_slot or sl == far_slot:
				continue
			var body := body_world(int(side), int(i))
			var size := float(sl.creature_h) * CROSS_BODY
			if body.distance_to(pos) < size + 1.0:
				mark += 8.0
			var o := seen_from(pos, look, lens, body)
			if o.z < 0.3:
				continue
			var ro := size / (o.z * t)
			if absf(o.x) > 16.0 / 9.0 + ro or absf(o.y) > 1.0 + ro:
				continue
			for sb in seen:
				var ss: Vector3 = sb[0]
				if o.z < ss.z:
					var g := Vector2(o.x - ss.x, o.y - ss.y).length()
					var nd := ro + float(sb[1])
					if g < nd:
						mark += 6.0 * (nd - g) / nd
			if o.z < minf(a.z, b.z) and ro > 0.28:
				mark += (ro - 0.28) * 6.0   # (a neighbour's back across the foreground)
			# standing where the blow crosses, nearer the lens than its way
			var lo := minf(a.x, b.x)
			var hi := maxf(a.x, b.x)
			if o.x > lo + 0.1 and o.x < hi - 0.1 and o.z < maxf(a.z, b.z) and absf(o.y - lerpf(a.y, b.y, (o.x - lo) / maxf(0.01, hi - lo))) < ro:
				mark += 1.2
	var f := (look - pos).normalized()
	if f.z > 0.25:
		mark += 0.6 + f.z   # (looking back down the Circle: nothing painted behind them there)
	elif f.z > -0.2:
		mark += 0.3
	return mark


## A cut to the home view (25 November: the blow that ends a duel leans in
## from home; from an attack's first shot, in front of the striker, the lean
## was a long pull back over its own row in slow motion).
func cam_cut_home() -> void:
	cam_shot(_home_pos, _home_look, 0.0, _home_fov, true)
	_place_camera()


## The camera put where cam_pos says now (after a cut: the screen reads where
## things are on the stage straight after it, before _process has run).
func snap_camera() -> void:
	_place_camera()


## The way across the floor from a to b (a side's way forward when they're
## the same point: a blow on every Totem across).
func _flat_dir(a: Vector3, b: Vector3, side: int) -> Vector3:
	var d := Vector3(b.x - a.x, 0, b.z - a.z)
	if d.length() < 0.2:
		return ahead_of(side)
	return d.normalized()


func _cam_to(pos: Vector3, look: Vector3, dur: float, fov: float = -1.0) -> void:
	cam_moves += 1
	_following = false   # (a shot takes the camera off the moving path until cam_home...)
	_r_view = {}         # (...and ends any Totem being watched from the path)
	if _cam_tw != null and _cam_tw.is_valid():
		_cam_tw.kill()
	_cam_tw = create_tween().set_parallel(true)
	_cam_tw.tween_property(self, "cam_pos", pos, dur).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	_cam_tw.tween_property(self, "cam_look", look, dur).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	if fov > 0.0 and absf(fov - cam_fov) > 0.01:
		_cam_tw.tween_property(self, "cam_fov", fov, dur).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)


# --- the moving camera (8 November) ------------------------------------------
# Gary (8 November): "During battle can we have the camera pan around the
# playing board so we can watch whats happening from all angles and have a
# button at the top if players would rather have it locked like it is now".
# With roam_on (DuelScreen sets it from Game.settings.duel_camera: "moving",
# the default, or "locked"; never in a film) home stops being one place and
# becomes a path: the camera travels slowly round the Circle, high enough
# to see both rows, rising and falling and coming in and out a little as it
# goes. What the duel does still takes it where things happen: the attack
# shots, the knockout close-up, the hero shot of a big call and a Summon's
# descent as before, and now a Totem called is watched from round in front
# of it as it arrives (roam_view) and a lean (cam_focus) leans in from the
# path rather than from home. Whenever the player has a choice to make on
# the field (roam_hold, set by the screen every frame) the path is the true
# home view, so every slot and every tap sits where it always has; it moves
# on again once the action plays out, and on the rival's turn.
# Nothing here is a tween: the camera's turn round the middle, its height,
# its distance, what it looks at and its lens each follow their goal with
# a critically damped spring (_smooth), so it eases off and eases in and
# never jerks, and when a shot ends it flows on from wherever the shot left
# it (_roam_from_here). Moving, it keeps its lens clear of every Totem's
# body and above the mat (_clearance). Locked (roam_on false) is exactly
# the camera as it was.

const ROAM_MID := Vector3(0.0, 0.7, -0.3)   # what it travels round: the middle of the Circle, between the rows
const ROAM_SPEED := 4.5          # degrees a second round the Circle (80 s a lap)...
const ROAM_SPEED_SWAY := 0.45    # ...quicker and slower by this share as it goes, so it lingers now and then
const ROAM_PITCH := 34.0         # degrees it looks down at the Circle from...
const ROAM_PITCH_SWAY := 6.0     # ...rising and falling this much
const ROAM_DIST := 13.4          # metres from what it looks at (home's is 13.4)...
const ROAM_DIST_SWAY := 1.2      # ...in and out this much
const ROAM_FOV := 34.0           # its lens (home's is 33)
const ROAM_NEAR := 2.0           # it looks this far on from the middle towards itself, so the Circle sits up clear of the hand
const ROAM_SMOOTH := 1.5         # the springs' time (s): how unhurried it is
const ROAM_HOLD_SMOOTH := 0.42   # ...going home for the player to choose
const ROAM_RELAX := 0.5          # how quickly a shot's quicker spring relaxes back to ROAM_SMOOTH (s a second)
const ROAM_QUICKEST := 0.3       # the quickest its springs are, out of a shot (s): gentler than the locked camera's own way home
const ROAM_PITCH_MIN := 20.0     # never lower over the mat than this on the path (a shot's own angle aside)
const ROAM_PITCH_MAX := 60.0
const VIEW_SECS := 2.6           # a Totem called is watched from in front of it this long...
const VIEW_HELD := 1.1           # ...and at least this long before the camera goes home for the player
const VIEW_DIST := 8.6           # roam_view: this far from the Totem...
const VIEW_PITCH := 21.0         # ...this far above it...
const VIEW_ROUND := 70.0         # ...as near the way it's facing as this (degrees either side), from the side the camera's on...
const VIEW_SWING := 60.0         # ...but never turning more than this from where the camera is
const VIEW_IN := 2.0             # the swing's ease (as a shot's length: its springs start at 0.42 of it)
const LEAN_DIST := 3.0           # a lean (cam_focus) of 1 comes this much closer...
const LEAN_PITCH := 7.0          # ...this much lower (degrees)...
const LEAN_LOOK := 0.85          # ...and looks this share of the way to the point
const CLEAR_R := 0.9             # the lens is kept off a Totem's body: this far out from its feet (plus a quarter of its height)...
const CLEAR_SOFT := 1.5          # ...easing in over this much more...
const CLEAR_ABOVE := 0.8         # ...by lifting it this far over its head
const MAT_CLEAR := 0.55          # and never lower than this over the mat
const FOLLOW_IN := 2.5           # how quickly the keeping-clear comes in as the path takes the camera over (a second)
## The player's own choosing (11 November, Gary: "I like [it] turning during
## battle but don't like it keeps getting pulled back all the time": every
## time they had something to choose the camera went home and stopped, so in
## their own turn it was pulled back after every card and every attack). Now
## it never goes home by itself: while they choose it keeps to their side of
## the Circle (within NEAR_ARC of home, so their row is the near one and the
## hand sits under it) and goes on turning there, slowly, to and fro; from
## further round it carries on round to that side at NEAR_CATCH times the
## path's pace, no quicker. Only a lesson from Bram's memory (which points at
## things on the screen) still holds it exactly home (roam_hold).
const NEAR_ARC := 62.0           # degrees either side of home it keeps to while the player chooses
const NEAR_SPEED := 3.4          # degrees a second at the middle of its swing there (slower towards each end)
const NEAR_CATCH := 3.0          # coming round to that side from further off: this many times ROAM_SPEED
const NEAR_STILL := 0.3          # the share of that pace while a slot is being picked or a card dragged

var roam_on := false             # the moving camera (DuelScreen: Game.settings.duel_camera)
var roam_hold := false           # a lesson is up: the path is the true home, exactly
var roam_near := false           # the player is choosing: it keeps to their side, still turning
var roam_still := false          # ...and a slot is being picked: slower still
var _near_mid := 0.0             # the middle of that side (home's turn, unwrapped to the way it's coming)
var _near_phase := INF           # where it is in its swing there (INF: still coming round)
var _near_k := 1.0               # its pace there, eased (NEAR_STILL when a slot is being picked)
var pace := 1.0                  # the duel's speed (Fast and Fastest move it quicker)
var _following := false          # the camera is on the path (not in a shot)
var _follow_k := 0.0             # 0..1: how much the path's keeping-clear applies
var _r_yaw := 0.0                # the camera's turn round what it looks at (0: home's side, behind your row); unwrapped
var _r_pitch := 0.0              # how far it looks down (radians)
var _r_dist := 0.0
var _r_look := Vector3.ZERO
var _r_fov := 33.0
var _v_yaw := 0.0
var _v_pitch := 0.0
var _v_dist := 0.0
var _v_look := Vector3.ZERO
var _v_fov := 0.0
var _goal_yaw := 0.0
var _goal_mode := ""             # "hold", "view" or "path": the yaw goal starts again from the camera when it changes
var _roam_t := 0.0
var _smooth_now := ROAM_SMOOTH
var _lean := {}                  # a lean in from the path: {target, amount}
var _r_view := {}                # a Totem watched from in front: {look, yaw, until, from}
var _at_home := false            # held and settled exactly home


## The moving camera on or off (the screen's button). Off goes home as the
## camera always did; on flows onto the path from where it is.
func set_roam(on: bool) -> void:
	if on == roam_on:
		return
	roam_on = on
	if on:
		_following = false
		_roam_from_here(0.8)
	else:
		_following = false
		_lean = {}
		_r_view = {}
		_cam_to(_home_pos, _home_look, 0.8, _home_fov)


## The setting: "moving" (the default) or "locked".
static func camera_moving() -> bool:
	return String(Game.settings.get("duel_camera", "moving")) != "locked"


## [yaw, pitch, dist] of an offset from what the camera looks at.
static func _sph(off: Vector3) -> Array:
	var d := maxf(0.01, off.length())
	return [atan2(off.x, off.z), asin(clampf(off.y / d, -1.0, 1.0)), d]


static func _off(yaw: float, pitch: float, dist: float) -> Vector3:
	return Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * dist


## `a` turned to the equivalent angle nearest `near`.
static func _nearest(near: float, a: float) -> float:
	return near + wrapf(a - near, -PI, PI)


## A critically damped spring towards `goal` (Game Programming Gems 4's
## SmoothDamp): [value, velocity].
static func _smooth(cur: float, goal: float, vel: float, smooth_t: float, dt: float) -> Array:
	var w := 2.0 / maxf(0.01, smooth_t)
	var x := w * dt
	var e := 1.0 / (1.0 + x + 0.48 * x * x + 0.235 * x * x * x)
	var ch := cur - goal
	var tmp := (vel + w * ch) * dt
	return [goal + (ch + tmp) * e, (vel - w * tmp) * e]


static func _smooth3(cur: Vector3, goal: Vector3, vel: Vector3, smooth_t: float, dt: float) -> Array:
	var w := 2.0 / maxf(0.01, smooth_t)
	var x := w * dt
	var e := 1.0 / (1.0 + x + 0.48 * x * x + 0.235 * x * x * x)
	var ch := cur - goal
	var tmp := (vel + w * ch) * dt
	return [goal + (ch + tmp) * e, (vel - w * tmp) * e]


## The path takes the camera over from wherever it is now (a shot's end, the
## button), its springs quick to begin with (`dur`, as a shot's way home
## was) and relaxing to their unhurried pace.
func _roam_from_here(dur: float) -> void:
	cam_moves += 1
	if _cam_tw != null and _cam_tw.is_valid():
		_cam_tw.kill()
	_lean = {}
	_at_home = false
	if _following:
		return   # (already on it: it carries on as it was moving, at the pace it was)
	_smooth_now = clampf(dur * 0.42, ROAM_QUICKEST, ROAM_SMOOTH)
	var s := _sph(cam_pos - cam_look)
	_r_yaw = _nearest(_r_yaw, float(s[0]))
	_r_pitch = float(s[1])
	_r_dist = float(s[2])
	_r_look = cam_look
	_r_fov = cam_fov
	_v_yaw = 0.0
	_v_pitch = 0.0
	_v_dist = 0.0
	_v_look = Vector3.ZERO
	_v_fov = 0.0
	_goal_mode = ""   # (the path's turn goes on from here)
	_following = true


## Leans in from the path towards `target` (a lean of 0.3 is a touch, 1 all
## the way): what cam_focus does while the camera moves. Held until the next
## cam_home, as a lean always was.
func roam_lean(target: Vector3, amount: float, dur: float) -> void:
	_roam_from_here(dur)
	_lean = {"target": target, "amount": clampf(amount, 0.0, 1.0)}


## A Totem just called, watched from round in front of it as it arrives: the
## camera swings as far round towards the way it faces as it can from where
## it is (VIEW_ROUND), comes in and down to it, and holds there VIEW_SECS
## (a shot or the player's choosing take over sooner; a cam_home doesn't).
func roam_view(side: int, slot: int) -> void:
	if not roam_on:
		return
	var s: Slot = slots[side][slot]
	var foot := foot_world(side, slot)
	var h: float = s.creature_h if s.card_id != "" else 2.0
	var look := foot + Vector3(0, h * 0.45, 0)
	var front := ahead_of(side)
	var face_yaw := atan2(front.x, front.z)
	# from the camera's side of it: the nearest turn within VIEW_ROUND of its front
	var now_yaw := float(_sph(cam_pos - look)[0])
	var off := wrapf(now_yaw - face_yaw, -PI, PI)
	var lim := deg_to_rad(VIEW_ROUND)
	var yaw := face_yaw + clampf(off, -lim, lim)
	if absf(off) < deg_to_rad(12.0):
		# (straight in front already: a little round towards the middle of the field, for its shape)
		yaw = face_yaw + deg_to_rad(24.0) * (-signf(foot.x) if absf(foot.x) > 0.5 else 1.0) * (1.0 if side == me else -1.0)
	# (never more of a swing than VIEW_SWING from where it is: a turn to see
	# it, not a whip round the field)
	var sw := deg_to_rad(VIEW_SWING)
	yaw = now_yaw + clampf(wrapf(yaw - now_yaw, -PI, PI), -sw, sw)
	_roam_from_here(VIEW_IN)
	_smooth_now = VIEW_IN * 0.42   # (the swing's own ease, whether or not it was on the path already)
	_r_view = {"look": look, "yaw": yaw, "dist": VIEW_DIST + h * 0.6, "from": _roam_t, "until": _roam_t + VIEW_SECS / maxf(1.0, pace)}


## Whether the moving camera is settled exactly at home for the player.
func roam_home() -> bool:
	return not roam_on or _at_home


func _roam_step(delta: float) -> void:
	if not roam_on or not _following:
		_follow_k = move_toward(_follow_k, 0.0, delta * FOLLOW_IN)
		return
	_roam_t += delta
	_follow_k = move_toward(_follow_k, 1.0, delta * FOLLOW_IN)
	var view_on := not _r_view.is_empty() and _roam_t < float(_r_view.until)
	if not _r_view.is_empty() and not view_on:
		_r_view = {}
	var hold := roam_hold and not (view_on and _roam_t - float(_r_view.from) < VIEW_HELD / maxf(1.0, pace))
	var goal := "hold" if hold else ("view" if view_on else ("near" if roam_near else "path"))
	var pitch: float
	var dist: float
	var look: Vector3
	var fov: float
	if goal == "hold":
		var hs := _sph(_home_pos - _home_look)
		_goal_yaw = _nearest(_r_yaw, float(hs[0]))
		pitch = float(hs[1])
		dist = float(hs[2])
		look = _home_look
		fov = _home_fov
	elif goal == "view":
		_goal_yaw = _nearest(_r_yaw, float(_r_view.yaw))
		pitch = deg_to_rad(VIEW_PITCH)
		dist = float(_r_view.dist)
		look = _r_view.look
		fov = ROAM_FOV
	elif goal == "near":
		# the player's side of the Circle, still turning (see NEAR_ARC)
		var arc := deg_to_rad(NEAR_ARC)
		if _goal_mode != "near":
			_goal_yaw = _r_yaw
			_near_phase = INF
			var home_yaw := _nearest(_r_yaw, float(_sph(_home_pos - _home_look)[0]))
			_near_mid = home_yaw
			var off0 := _r_yaw - home_yaw
			if absf(off0) > arc:
				# round to their side by the shorter way, unless it's already
				# going the longer way and that isn't much further (no turning
				# back on itself for the sake of a few degrees)
				var back := absf(off0) - arc
				var on := TAU - absf(off0) - arc
				if signf(_v_yaw) == signf(off0) and absf(_v_yaw) > deg_to_rad(1.0) and on < back * 1.6:
					_near_mid = home_yaw + TAU * signf(off0)
		var off := _goal_yaw - _near_mid
		_near_k = move_toward(_near_k, NEAR_STILL if roam_still else 1.0, delta * 1.5)
		if is_inf(_near_phase) and absf(off) > arc:
			var edge := _near_mid + signf(off) * arc
			_goal_yaw = move_toward(_goal_yaw, edge, deg_to_rad(ROAM_SPEED * NEAR_CATCH) * delta * sqrt(maxf(1.0, pace)))
			if is_equal_approx(_goal_yaw, edge):
				_near_phase = PI * 0.5 * signf(off)   # (at the end of its swing, about to come back in)
		else:
			if is_inf(_near_phase):
				# picked up where it is, going the way it's going
				var x := asin(clampf(off / arc, -1.0, 1.0))
				_near_phase = x if _v_yaw >= 0.0 else PI - x
			_near_phase += deg_to_rad(NEAR_SPEED) / arc * _near_k * delta * sqrt(maxf(1.0, pace))
			_goal_yaw = _near_mid + arc * sin(_near_phase)
		pitch = deg_to_rad(ROAM_PITCH + ROAM_PITCH_SWAY * sin(_roam_t * 0.13 + 1.0))
		dist = ROAM_DIST + ROAM_DIST_SWAY * sin(_roam_t * 0.093)
		look = ROAM_MID + Vector3(sin(_r_yaw), 0, cos(_r_yaw)) * ROAM_NEAR
		fov = ROAM_FOV
	else:
		if _goal_mode != "path":
			_goal_yaw = _r_yaw   # (on round the Circle from where it is)
		var k := 1.0 + ROAM_SPEED_SWAY * sin(_roam_t * 0.071 + 0.6)
		_goal_yaw += deg_to_rad(ROAM_SPEED) * k * delta * sqrt(maxf(1.0, pace))
		pitch = deg_to_rad(ROAM_PITCH + ROAM_PITCH_SWAY * sin(_roam_t * 0.13 + 1.0))
		dist = ROAM_DIST + ROAM_DIST_SWAY * sin(_roam_t * 0.093)
		look = ROAM_MID + Vector3(sin(_r_yaw), 0, cos(_r_yaw)) * ROAM_NEAR
		fov = ROAM_FOV
	_goal_mode = goal
	if not _lean.is_empty():
		var a := float(_lean.amount)
		var tg: Vector3 = _lean.target
		look = look.lerp(Vector3(tg.x, minf(tg.y, look.y + 0.5), tg.z), LEAN_LOOK * a * 0.5)
		dist -= LEAN_DIST * a
		pitch -= deg_to_rad(LEAN_PITCH) * a
	if goal != "hold" and _lean.is_empty():
		pitch = clampf(pitch, deg_to_rad(ROAM_PITCH_MIN), deg_to_rad(ROAM_PITCH_MAX))
	var sm := _smooth_now / sqrt(maxf(1.0, pace))
	_smooth_now = move_toward(_smooth_now, ROAM_HOLD_SMOOTH if goal == "hold" else ROAM_SMOOTH, delta * ROAM_RELAX)
	var r := _smooth(_r_yaw, _goal_yaw, _v_yaw, sm, delta)
	_r_yaw = r[0]
	_v_yaw = r[1]
	r = _smooth(_r_pitch, pitch, _v_pitch, sm * 0.8, delta)   # (height a little ahead of the turn: it rises out of a low shot first)
	_r_pitch = r[0]
	_v_pitch = r[1]
	r = _smooth(_r_dist, dist, _v_dist, sm, delta)
	_r_dist = r[0]
	_v_dist = r[1]
	var r3 := _smooth3(_r_look, look, _v_look, sm, delta)
	_r_look = r3[0]
	_v_look = r3[1]
	r = _smooth(_r_fov, fov, _v_fov, sm, delta)
	_r_fov = r[0]
	_v_fov = r[1]
	_at_home = false
	if goal == "hold" and _lean.is_empty() and absf(_r_yaw - _goal_yaw) < 0.002 and absf(_r_pitch - pitch) < 0.002 \
			and absf(_r_dist - dist) < 0.01 and _r_look.distance_to(look) < 0.01 and absf(_r_fov - fov) < 0.05:
		# settled: exactly home, so every slot is where it always is
		_r_yaw = _goal_yaw
		_r_pitch = pitch
		_r_dist = dist
		_r_look = look
		_r_fov = fov
		_v_yaw = 0.0
		_v_pitch = 0.0
		_v_dist = 0.0
		_v_look = Vector3.ZERO
		_v_fov = 0.0
		_at_home = true
	cam_look = _r_look
	cam_pos = _home_pos if _at_home else _r_look + _off(_r_yaw, _r_pitch, _r_dist)
	cam_fov = _r_fov


## How far the moving camera's lens must lift to keep clear of every
## Totem's body and stay above the mat: eased, so it never jumps.
func _clearance(p: Vector3) -> Vector3:
	var up := 0.0
	for side in slots:
		for s in (slots[side] as Dictionary).values():
			var sl: Slot = s
			if sl.card_id == "" or sl.shattered:
				continue
			var foot := sl.global_position + sl.sprite.position * Vector3(1, 0, 1)
			var h := sl.creature_h
			var r := CLEAR_R + h * 0.25
			var hd := Vector2(p.x - foot.x, p.z - foot.z).length()
			var k := 1.0 - smoothstep(r, r + CLEAR_SOFT, hd)
			if k <= 0.0:
				continue
			up = maxf(up, (foot.y + h + CLEAR_ABOVE - p.y) * k)
	up = maxf(up, MAT_CLEAR - p.y)
	return Vector3(0, maxf(0.0, up), 0)


## How much bigger or smaller a slot looks now than from home (for its 2D
## plate, which is drawn at a set size per row): 1 locked, at home, or in a
## shot (the plates keep their sizes there, as before).
func depth_k(side: int, slot: int) -> float:
	if _follow_k <= 0.0 or cam == null or _at_home:
		return 1.0
	var f := foot_world(side, slot)
	var now := maxf(0.5, (f - cam.global_position).dot(-cam.global_transform.basis.z))
	var home := maxf(0.5, (f - _home_pos).dot((_home_look - _home_pos).normalized()))
	var lens := tan(deg_to_rad(_home_fov) * 0.5) / maxf(0.01, tan(deg_to_rad(cam_fov) * 0.5))
	return lerpf(1.0, clampf(home / now * lens, 0.72, 1.25), _follow_k)


# --- the far blur, and the grade --------------------------------------------

## The camera's far blur, only where the device has the power for it
## (Gfx.level() 2: Forward+ on a Mac, or a phone set to Full) and the
## cinematic touches are on. Off until a shot asks for it.
func _dof_setup() -> void:
	if cam == null or Gfx.level() < 2 or not DuelRules.cinematic:
		return
	_dof = CameraAttributesPractical.new()
	_dof.dof_blur_far_enabled = false
	_dof.dof_blur_near_enabled = false
	_dof.dof_blur_amount = 0.0
	_dof.dof_blur_far_transition = DOF_TRANSITION
	_dof.auto_exposure_enabled = false
	cam.attributes = _dof


## Softens what lies more than `dist` (the shot's subject's distance from
## the camera) plus a margin away.
func dof_far(dist: float, dur: float) -> void:
	if _dof == null:
		return
	if _dof_tw != null and _dof_tw.is_valid():
		_dof_tw.kill()
	_dof.dof_blur_far_enabled = true
	_dof_tw = create_tween().set_parallel(true)
	_dof_tw.tween_property(_dof, "dof_blur_far_distance", dist + DOF_MARGIN, dur)
	_dof_tw.tween_property(_dof, "dof_blur_amount", DOF_AMOUNT, dur)


## The far blur eased off (the camera going home).
func dof_off(dur: float) -> void:
	if _dof == null or not _dof.dof_blur_far_enabled:
		return
	if _dof_tw != null and _dof_tw.is_valid():
		_dof_tw.kill()
	_dof_tw = create_tween()
	_dof_tw.tween_property(_dof, "dof_blur_amount", 0.0, dur)
	_dof_tw.tween_callback(func() -> void:
		if _dof != null:
			_dof.dof_blur_far_enabled = false)


## The glow spiking on an impact and settling back (`k` scales the spike).
func impact_glow(k: float = 1.0) -> void:
	if _env == null:
		return
	if _glow_tw != null and _glow_tw.is_valid():
		_glow_tw.kill()
	var top := _glow_base * lerpf(1.0, GLOW_SPIKE, clampf(k, 0.0, 1.5))
	_glow_tw = create_tween()
	_glow_tw.tween_property(_env, "glow_intensity", top, GLOW_SPIKE_SECS * 0.25).set_ease(Tween.EASE_OUT)
	_glow_tw.tween_property(_env, "glow_intensity", _glow_base, GLOW_SPIKE_SECS * 0.75).set_ease(Tween.EASE_IN_OUT)


## The colour draining while time is slowed (`on`), and coming back. Runs in
## real time, since it plays while the clock is slow.
func slow_grade(on: bool, secs: float = 0.3) -> void:
	if _env == null:
		return
	if _sat_tw != null and _sat_tw.is_valid():
		_sat_tw.kill()
	_sat_tw = create_tween().set_ignore_time_scale(true)
	_sat_tw.tween_property(_env, "adjustment_saturation", SAT_SLOW if on else _sat_base, secs).set_ease(Tween.EASE_OUT)


func cam_shake(amount: float) -> void:
	_shake = maxf(_shake, amount * 0.012)


func cam_punch(amount: float) -> void:
	_punch = maxf(_punch, amount)


# ========================================================= the stage (5 November) ===
# Gary (5 November, having played the 4 November build): "Make the battle
# look better. At the moment it looks boring. I want it more dramatic." The
# camera and the clock were done the day before; this dresses the arena as a
# stage and gives a blow somewhere to land. The surround darker and the
# Circle the lit thing in it (a stronger warm key light over it, the
# scenery painting dimmer), a cool rim light from the far side that edges
# every Totem, shafts of light hanging over the Circle and swaying, embers of
# the arena's colour whirling up through the motes, the sigils breathing and
# the floor glow under a Totem pulsing with its lamp. A blow kicks the camera
# back (cam_kick) and punches the picture (impact_punch: a radial smear and a
# chromatic split from where it landed, assets/shaders/duel/impact_punch.gdshader,
# this container's own material, only at Gfx.level() 2), and a Totem that
# acts gets a flare of its sigil (act_pulse). All of it with
# DuelRules.cinematic on, nothing without; a film (film_mode) clears the
# dressing for its snow and keeps its own light.

const AMBIENT_ENERGY := 0.6       # the Environment's ambient light (was 0.8: the dark beyond the Circle reads darker)
const CONTRAST := 1.14            # the grade's contrast (was 1.08)
const HALL_ENERGY := 1.2          # the warm key light over the Circle (was 0.9)
const BACKDROP_DIM := 0.68        # the scenery painting's brightness (was 0.8: the Circle is the lit thing)
const RIM_COL := Color(0.55, 0.72, 1.0)   # the cool rim light from the far side...
const RIM_ENERGY := 0.6           # ...its strength (no shadows: an edge of light on each Totem)...
const RIM_PITCH := -30.0          # ...pitched down this much (degrees), shining towards the camera
const SHAFTS := 3                 # shafts of light hanging over the Circle (Gfx.level() 1 and up)
const SHAFT_ALPHA := 0.28         # how bright each is
const SHAFT_W := 3.4              # across (m)...
const SHAFT_H := 12.0             # ...and tall, from this high
const SHAFT_X := [-5.0, 0.8, 5.6]   # where each hangs, across the field...
const SHAFT_Z := [-4.2, -1.6, -3.4]   # ...and along it (the far half, over the rival's row)
const SHAFT_LEAN := 14.0          # leaning this many degrees off upright (every other one the other way)
const SHAFT_SWAY := 0.05          # the slow sway of each (radians)
const EMBERS := 50                # embers of the arena's colour whirling up (at fx_scale 1)
const MOTES := 80                 # the drifting motes (at fx_scale 1; they were 80 on every device)
const RING_BREATHE := 0.14        # the sigils breathe this much of their brightness
const GLOW_PULSE := 0.3           # the floor glow under a Totem pulses this much of its brightness
const KICK_SPRING := 11.0         # how fast a camera kick springs back (per second)
const KICK_MAX := 0.6             # the furthest a kick moves the camera (m)
const PUNCH_SECS := 0.24          # the impact punch, from its hardest to nothing
const ACT_PULSE_SECS := 0.5       # the flare of a sigil under a Totem that acts
const SIGIL_LIFT := 0.075         # a rune circle drawn under a Totem sits this high, over the card lying in its slot (0.05)

## The quality level the stage is dressed for: the device's own
## (Gfx.level()), or `preview_level` when a test forces one (software GL here
## is Compatibility, level 0; the tests set 2 to see the punch).
static var preview_level := -1

var _dressed := false
var _rim: DirectionalLight3D = null
var _pieces: Node3D = null          # the arena's standing pieces (ARENA_PIECES), if it has any
var _pieces_of := ""                # ...and whose they are
var _shafts: Array = []            # [Node3D]: each shaft's holder (two crossed quads)
var _embers: CPUParticles3D = null
var _kick := Vector3.ZERO
var _punch_mat: ShaderMaterial = null
var _punch_tw: Tween


static func drama_level() -> int:
	return preview_level if preview_level >= 0 else Gfx.level()


## How many particles the device gets of what an effect asks for: all at
## level 2, 0.7 of them on a phone's Smooth, under half on the phone link.
static func fx_scale() -> float:
	return [0.45, 0.7, 1.0][clampi(drama_level(), 0, 2)]


## Dresses the arena as a stage (above). Called as the field is built; a
## film undresses it again.
func dress_stage() -> void:
	if world == null or _dressed or not DuelRules.cinematic:
		return
	_dressed = true
	var lvl := drama_level()
	_env.ambient_light_energy = AMBIENT_ENERGY
	_env.adjustment_contrast = CONTRAST
	_hall.light_energy = HALL_ENERGY
	_back_material.albedo_color = Color(BACKDROP_DIM, BACKDROP_DIM, BACKDROP_DIM * 1.1)
	if lvl >= 1:
		_rim = DirectionalLight3D.new()
		_rim.rotation_degrees = Vector3(RIM_PITCH, 180.0, 0)   # (from the far side, towards the camera and down)
		_rim.light_color = RIM_COL
		_rim.light_energy = RIM_ENERGY
		_rim.shadow_enabled = false
		world.add_child(_rim)
		for i in SHAFTS:
			var holder := Node3D.new()
			holder.position = Vector3(SHAFT_X[i], SHAFT_H, SHAFT_Z[i])
			for k in 2:
				var m := MeshInstance3D.new()
				var q := QuadMesh.new()
				q.size = Vector2(SHAFT_W, SHAFT_H)
				q.center_offset = Vector3(0, -SHAFT_H * 0.5, 0)   # (hangs from the holder)
				m.mesh = q
				var mat := DuelStrikeFX.light_mat(Color(1.0, 0.95, 0.8), "shaft", 1.0)
				mat.albedo_color.a = SHAFT_ALPHA
				m.material_override = mat
				m.rotation_degrees.y = 90.0 * k
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				holder.add_child(m)
			world.add_child(holder)
			_shafts.append(holder)
	_embers = CPUParticles3D.new()
	_embers.amount = maxi(8, int(EMBERS * fx_scale()))
	_embers.lifetime = 5.0
	_embers.preprocess = 5.0
	_embers.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_embers.emission_box_extents = Vector3(8, 0.2, 7)
	_embers.direction = Vector3.UP
	_embers.spread = 40
	_embers.initial_velocity_min = 0.4
	_embers.initial_velocity_max = 1.1
	_embers.gravity = Vector3.ZERO
	_embers.tangential_accel_min = -0.8
	_embers.tangential_accel_max = 0.8
	_embers.damping_min = 0.1
	_embers.damping_max = 0.3
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.0))
	curve.add_point(Vector2(0.15, 1.0))
	curve.add_point(Vector2(1, 0.0))
	_embers.scale_amount_curve = curve
	_embers.scale_amount_min = 0.5
	_embers.scale_amount_max = 1.0
	var q2 := QuadMesh.new()
	q2.size = Vector2(0.06, 0.06)
	var qm := _additive(DuelStrikeFX.tex("star"))
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	qm.albedo_color = Color(_mote_col.lightened(0.2), 1.0)
	q2.material = qm
	_embers.mesh = q2
	world.add_child(_embers)
	if lvl >= 2:
		_punch_mat = ShaderMaterial.new()
		_punch_mat.shader = load("res://assets/shaders/duel/impact_punch.gdshader")
		_punch_mat.set_shader_parameter("strength", 0.0)
		material = _punch_mat


## The dressing taken off again (a film's snow has its own light): the
## lights and the grade as the field builds them, the rest gone.
func _undress() -> void:
	if not _dressed:
		return
	_dressed = false
	_env.ambient_light_energy = 0.8
	_env.adjustment_contrast = 1.08
	_hall.light_energy = 0.9
	_back_material.albedo_color = Color(0.8, 0.8, 0.9)
	if _rim != null:
		_rim.queue_free()
		_rim = null
	for sh in _shafts:
		(sh as Node).queue_free()
	_shafts = []
	if _embers != null:
		_embers.queue_free()
		_embers = null
	material = null
	_punch_mat = null


# ================================================ the arena's pieces (21 December) ===
# Gary's three Ashford pieces (20 December, Tripo Smart Mesh with its PBR
# maps: lantern_post, fence_flowers and flower_cart; Still to Make's "Arena
# pieces for Ashford"): copies stood in a ring round the Circle, each turned
# and sized a little differently, so the camera sees real posts, fences and
# carts at the Circle's edge and not only the painting laid flat under them
# (the painting stays as the far distance, and the ground beyond the ring).
# The tall posts keep to the far side and the flanks; on the camera's side
# only the low fences, further out, so nothing stands between the camera and
# the player's row. Each post's paper lantern glows through its own paint
# (_piece_mat), and from the stage's first level up throws a warm light. A piece the camera comes within
# PIECE_FADE of dissolves (dithered), so a moving camera never sees the
# inside of one. Built for the arena the duel is in (setup) and gone for
# another (a Terrain Rite's new ground).

## Each arena's pieces: [model, where round the Circle (degrees: 0 the far
## side, 90 the right as the player sees it), how far out (m), a turn off
## facing the middle (degrees), a size off its own (x), and optionally true:
## a patch of the painting's ground under it (PIECE_GROUND)].
## (21 December, the critic's 3, Gary's yes) The posts stand on the feet of
## the posts in the painting, measured on the floor cut from it (the bottom
## of each painted post: 5.5 to 5.75 m out at about ±15-20, ±47 and ±78
## degrees), so the painted lantern light on the floor comes from a lantern
## that's there and the painted post is under the real one. They were at 6.5
## to 6.7 m, at 0, ±42 and ±90, past the painted ground. Six now, as the
## painting has on the far side and the flanks (its two by the camera's
## corners are left to the paint: nothing tall between the camera and the
## player's row). The fences and carts stay on the painted fence line; the
## camera's side as it was.
## (the critic's 4) Those past the painting's lit edge, the camera's side and
## the low flanks, have a patch of its ground under them, so in the low
## attack shots they stand in Ashford and not on the dark.
const ARENA_PIECES := {"ashford": [
	["lantern_post", -19.6, 5.74, 8.0, 1.0],
	["lantern_post", 14.2, 5.66, -6.0, 0.98],
	["fence_flowers", -21.0, 6.8, -6.0, 1.0],
	["fence_flowers", 21.0, 6.8, 5.0, 0.95],
	["lantern_post", -47.2, 5.71, -14.0, 0.96],
	["lantern_post", 46.5, 5.63, 12.0, 1.03],
	["flower_cart", -64.0, 6.9, 78.0, 1.0],
	["fence_flowers", 63.0, 6.8, -4.0, 1.05],
	["lantern_post", -78.1, 5.53, 10.0, 1.0],
	["lantern_post", 79.3, 5.52, -10.0, 0.98],
	["fence_flowers", -114.0, 6.9, 6.0, 0.97, true],
	["flower_cart", 114.0, 7.0, -72.0, 0.94, true],
	["fence_flowers", -142.0, 7.4, -3.0, 1.0, true],
	["fence_flowers", 142.0, 7.4, 4.0, 0.98, true],
	["fence_flowers", -166.0, 7.6, 2.0, 0.95, true],
	["fence_flowers", 166.0, 7.6, -5.0, 1.02, true],
],
## (1 January 2027) The other five: three each, drawn by Kit from four sides
## and made in Tripo. The tall ones (arches, trees, spires, pillars) on the far
## side and the flanks, past the painting's own walls; on the camera's side only
## what's lower than a Totem's knee from there, as Ashford's.
"emberforge": [
	["emberforge_rune_monolith", -15.0, 7.3, 4.0, 1.0, true],
	["emberforge_rune_monolith", 16.5, 7.25, -5.0, 0.96, true],
	["emberforge_rock_spire", -33.0, 8.7, 10.0, 1.0, true],
	["emberforge_rock_spire", 35.0, 8.6, -14.0, 1.08, true],
	["emberforge_rock_spire", 2.0, 9.6, 6.0, 1.15, true],
	["emberforge_brazier", -44.0, 6.75, 0.0, 1.0],
	["emberforge_brazier", 45.0, 6.7, 30.0, 1.03],
	["emberforge_rune_monolith", -63.0, 7.5, 6.0, 0.92, true],
	["emberforge_rune_monolith", 64.0, 7.5, -4.0, 0.95, true],
	["emberforge_rock_spire", -84.0, 8.3, 24.0, 0.86, true],
	["emberforge_rock_spire", 86.0, 8.3, -20.0, 0.9, true],
	["emberforge_brazier", -129.0, 6.9, 60.0, 0.86],
	["emberforge_brazier", 129.7, 6.7, -40.0, 0.86],
	# behind the player's camera (13 m out, under it and at its back): the
	# rival's side looks at these, and nothing of them is ever in the player's way
	["emberforge_rune_monolith", -170.0, 12.9, 0.0, 1.05, true],
	["emberforge_rune_monolith", 171.0, 12.9, 0.0, 1.0, true],
	["emberforge_rock_spire", -157.0, 13.6, 20.0, 1.05, true],
	["emberforge_rock_spire", 155.0, 13.5, -10.0, 1.0, true],
],
"tidegrove": [
	["tidegrove_root_arch", 0.0, 7.9, 0.0, 1.0, true],
	["tidegrove_ancient_tree", -33.0, 8.5, 20.0, 1.0, true],
	["tidegrove_ancient_tree", 34.0, 8.4, -75.0, 0.94, true],
	["tidegrove_mossy_rock", -52.0, 7.1, 40.0, 1.0, true],
	["tidegrove_mossy_rock", 55.0, 7.0, -110.0, 0.86, true],
	["tidegrove_ancient_tree", -78.0, 8.9, 140.0, 0.86, true],
	["tidegrove_ancient_tree", 79.0, 8.9, 60.0, 0.9, true],
	["tidegrove_mossy_rock", -108.0, 7.3, 170.0, 0.72, true],
	["tidegrove_mossy_rock", 110.0, 7.4, 15.0, 0.78, true],
	["tidegrove_mossy_rock", -146.0, 7.7, 80.0, 0.62, true],
	["tidegrove_mossy_rock", 148.0, 7.7, -60.0, 0.58, true],
	["tidegrove_root_arch", 180.0, 13.2, 0.0, 1.0, true],
	["tidegrove_ancient_tree", -157.0, 13.6, 110.0, 1.05, true],
	["tidegrove_ancient_tree", 156.0, 13.5, -30.0, 1.0, true],
],
"veilwild": [
	["veilwild_ruined_arch", 0.0, 8.0, 0.0, 1.0, true],
	["veilwild_broken_pillar", -24.0, 7.2, 8.0, 1.0, true],
	["veilwild_broken_pillar", 27.0, 7.3, -12.0, 0.94, true],
	["veilwild_dead_tree", -41.0, 8.7, 6.0, 1.0, true],
	["veilwild_dead_tree", 44.0, 8.6, -170.0, 0.93, true],
	["veilwild_glowing_mushrooms", -60.0, 7.0, 12.0, 1.0, true],
	["veilwild_glowing_mushrooms", 62.0, 6.95, -100.0, 0.88, true],
	["veilwild_broken_pillar", -80.0, 7.5, 5.0, 0.95, true],
	["veilwild_dead_tree", 84.0, 8.8, 30.0, 0.88, true],
	["veilwild_glowing_mushrooms", -116.0, 7.2, 160.0, 0.7, true],
	["veilwild_glowing_mushrooms", 113.0, 7.3, 50.0, 0.76, true],
	["veilwild_glowing_mushrooms", -150.0, 7.7, -40.0, 0.56, true],
	["veilwild_glowing_mushrooms", 152.0, 7.7, 100.0, 0.6, true],
	["veilwild_ruined_arch", 180.0, 13.2, 0.0, 1.0, true],
	["veilwild_broken_pillar", 168.0, 12.9, 0.0, 1.0, true],
	["veilwild_dead_tree", -159.0, 13.5, 0.0, 1.05, true],
	["veilwild_dead_tree", 155.0, 13.7, 175.0, 1.0, true],
],
"ironstone": [
	["ironstone_carved_pillar", -13.0, 7.3, 0.0, 1.0, true],
	["ironstone_carved_pillar", 13.0, 7.3, 0.0, 1.0, true],
	["ironstone_mine_scaffold", -31.0, 8.7, 6.0, 1.0, true],
	["ironstone_mine_scaffold", 34.0, 8.8, -14.0, 0.95, true],
	["ironstone_fire_bowl", -45.0, 6.8, 0.0, 1.0],
	["ironstone_fire_bowl", 46.0, 6.8, 45.0, 1.0],
	["ironstone_carved_pillar", -63.0, 7.5, 0.0, 0.96, true],
	["ironstone_carved_pillar", 63.0, 7.5, 0.0, 0.96, true],
	["ironstone_mine_scaffold", -86.0, 8.9, -10.0, 0.9, true],
	["ironstone_mine_scaffold", 88.0, 8.9, 12.0, 0.88, true],
	["ironstone_fire_bowl", -126.0, 7.0, 20.0, 0.8, true],
	["ironstone_fire_bowl", 128.0, 7.0, -30.0, 0.8, true],
	["ironstone_carved_pillar", -171.0, 12.9, 0.0, 1.0, true],
	["ironstone_carved_pillar", 171.0, 12.9, 0.0, 1.0, true],
	["ironstone_mine_scaffold", -158.0, 13.7, 10.0, 1.0, true],
	["ironstone_mine_scaffold", 156.0, 13.6, -12.0, 0.96, true],
],
"solhaven": [
	["solhaven_marble_arch", 0.0, 8.0, 0.0, 1.0, true],
	["solhaven_banner_pillar", -22.5, 7.2, 0.0, 1.0, true],
	["solhaven_banner_pillar", 22.5, 7.2, 0.0, 1.0, true],
	["solhaven_sun_spire", -35.0, 8.5, 0.0, 1.0, true],
	["solhaven_sun_spire", 35.0, 8.5, 0.0, 1.0, true],
	["solhaven_banner_pillar", -50.0, 7.3, 0.0, 0.97, true],
	["solhaven_banner_pillar", 50.0, 7.3, 0.0, 0.97, true],
	["solhaven_sun_spire", -66.0, 8.4, 0.0, 0.92, true],
	["solhaven_sun_spire", 66.0, 8.4, 0.0, 0.92, true],
	["solhaven_banner_pillar", -83.0, 7.6, 0.0, 0.93, true],
	["solhaven_banner_pillar", 83.0, 7.6, 0.0, 0.93, true],
	["solhaven_marble_arch", 180.0, 13.3, 0.0, 1.0, true],
	["solhaven_banner_pillar", -167.0, 12.9, 0.0, 1.0, true],
	["solhaven_banner_pillar", 167.0, 12.9, 0.0, 1.0, true],
	["solhaven_sun_spire", -156.0, 13.7, 0.0, 1.0, true],
	["solhaven_sun_spire", 156.0, 13.7, 0.0, 1.0, true],
]}
## The ground under a piece past the painting's edge: a piece of its lawn,
## darkened to the night at the Circle's edge, round and ragged at its edge
## (made from mat_ashford.jpg), and how wide (m) under each kind.
const PIECE_GROUND := {"ashford": "res://assets/art/mats/ground_ashford_patch.png", "ashford_day": "res://assets/art/mats/ground_ashford_day_patch.png",
	"emberforge": "res://assets/art/mats/ground_emberforge_patch.png", "tidegrove": "res://assets/art/mats/ground_tidegrove_patch.png",
	"veilwild": "res://assets/art/mats/ground_veilwild_patch.png", "ironstone": "res://assets/art/mats/ground_ironstone_patch.png",
	"solhaven": "res://assets/art/mats/ground_solhaven_patch.png"}
const PIECE_GROUND_SIZE := {"fence_flowers": 2.7, "flower_cart": 2.5, "emberforge_rune_monolith": 2.6, "emberforge_rock_spire": 4.4,
	"tidegrove_ancient_tree": 5.6, "tidegrove_mossy_rock": 2.9, "tidegrove_root_arch": 6.2, "veilwild_ruined_arch": 5.4,
	"veilwild_glowing_mushrooms": 2.5, "veilwild_broken_pillar": 2.5, "veilwild_dead_tree": 4.6, "ironstone_mine_scaffold": 4.4,
	"ironstone_carved_pillar": 2.4, "ironstone_fire_bowl": 2.2, "solhaven_banner_pillar": 2.4, "solhaven_sun_spire": 2.8, "solhaven_marble_arch": 5.4}
## Where the models are: an arena's own first, then the village's.
const PIECE_DIRS := ["res://assets/models/arenas/", "res://assets/models/ashford/"]
## Metres to one of the model's units (each was made about a unit across or
## high): a post 2.5 m high, a fence 1.75 m long and 1.1 high, a cart 1.5 m
## long and a metre high.
## (1 January: the rest are a unit high, but the root arch, a unit wide)
const PIECE_SCALE := {"lantern_post": 2.5, "fence_flowers": 1.75, "flower_cart": 1.5,
	"emberforge_rune_monolith": 3.2, "emberforge_brazier": 1.55, "emberforge_rock_spire": 4.0,
	"tidegrove_ancient_tree": 3.5, "tidegrove_mossy_rock": 1.7, "tidegrove_root_arch": 4.6,
	"veilwild_ruined_arch": 4.0, "veilwild_glowing_mushrooms": 1.5, "veilwild_broken_pillar": 2.9, "veilwild_dead_tree": 3.9,
	"ironstone_mine_scaffold": 4.6, "ironstone_carved_pillar": 3.0, "ironstone_fire_bowl": 1.45,
	"solhaven_banner_pillar": 3.2, "solhaven_sun_spire": 4.4, "solhaven_marble_arch": 4.0}
## What shines on a piece (its <piece>_glow.png, tools/arena_glow.py): how
## bright, over the bloom's threshold for fire, well under it for a glow.
const PIECE_SHINE := {"emberforge_rune_monolith": 2.2, "emberforge_brazier": 2.6, "emberforge_rock_spire": 1.6,
	"ironstone_fire_bowl": 2.6, "veilwild_glowing_mushrooms": 0.9, "veilwild_broken_pillar": 2.6}
## The light a piece throws: [where on the model (its units), its colour, how
## bright, how far (m), and true if it flickers].
const PIECE_LIGHT := {"lantern_post": [PIECE_LAMP, PIECE_LAMP_COL, PIECE_LAMP_ENERGY, PIECE_LAMP_RANGE, false],
	"emberforge_brazier": [Vector3(0, 1.12, 0), Color(1.0, 0.5, 0.18), 2.0, 4.6, true],
	"ironstone_fire_bowl": [Vector3(0, 1.14, 0), Color(1.0, 0.58, 0.24), 1.9, 4.6, true],
	"veilwild_glowing_mushrooms": [Vector3(0, 0.62, 0.3), Color(0.72, 0.45, 1.0), 1.1, 3.2, false],
	"veilwild_broken_pillar": [Vector3(0.155, 0.66, 0.0), Color(1.0, 0.76, 0.42), 1.2, 3.8, false]}
## The post's paper lantern, in the model's units (found by its red paint).
const PIECE_LAMP := Vector3(-0.24, 0.66, 0.01)
const PIECE_LAMP_COL := Color(1.0, 0.6, 0.3)
## How bright a post's paper lantern glows (its emission, over the bloom's
## threshold so it haloes).
const PIECE_GLOW := 3.0
const PIECE_LAMP_ENERGY := 1.5
const PIECE_LAMP_RANGE := 4.2
## Nearer the camera than PIECE_FADE.y a piece starts to dissolve; nearer than .x it's gone.
const PIECE_FADE := Vector2(1.0, 2.6)
static var _piece_mats := {}        # a model's own material -> its copy that dissolves near the camera


## A patch of the arena's ground under a piece (PIECE_GROUND): flat on the
## floor just over the painting, lit as the floor is, shared material.
static var _ground_mat: StandardMaterial3D = null
func _piece_ground(at: Vector3, turn: float, size: float) -> MeshInstance3D:
	var under: String = PIECE_GROUND[skin_of(arena_name)]
	if _ground_mat == null or _ground_mat.albedo_texture == null or _ground_mat.albedo_texture.resource_path != under:
		_ground_mat = StandardMaterial3D.new()
		_ground_mat.albedo_texture = load(under)
		_ground_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_ground_mat.roughness = 0.9
		_ground_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var g := MeshInstance3D.new()
	g.name = "Ground"
	var pm := PlaneMesh.new()
	pm.size = Vector2(size, size)
	g.mesh = pm
	g.material_override = _ground_mat
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.position = at + Vector3(0, 0.004, 0)
	g.rotation.y = turn
	return g


func _arena_pieces() -> void:
	if world == null or _in_film:
		return
	if _pieces_of == arena_name and _pieces != null:
		return
	if _pieces != null:
		_pieces.queue_free()
		_pieces = null
	_piece_fires = []
	if _pieces_of != arena_name:
		_piece_mats.clear()   # (1 January: an arena left behind gives its pictures' memory back)
	_pieces_of = arena_name
	var list: Array = ARENA_PIECES.get(arena_name, [])
	if list.is_empty():
		return
	_pieces = Node3D.new()
	_pieces.name = "ArenaPieces"
	world.add_child(_pieces)
	var rise := _pieces_rise and is_inside_tree()
	_pieces_rise = false
	var sunny := skin_of(arena_name) != arena_name      # (the posts' lanterns are lit at sundown)
	var lit := drama_level() >= 1 and not sunny
	for e in list:
		var kind := String(e[0])
		var path := _piece_path(kind, ".glb")
		if path == "":
			continue
		var inst: Node3D = (load(path) as PackedScene).instantiate()
		var a := deg_to_rad(float(e[1]))
		var r := float(e[2])
		var at := Vector3(r * sin(a), 0.0, -r * cos(a))
		var holder := Node3D.new()
		holder.name = kind
		holder.position = at
		# its front (+Z) to the middle of the Circle, turned off it a little
		holder.rotation.y = atan2(-at.x, -at.z) + deg_to_rad(float(e[3]))
		holder.scale = Vector3.ONE * float(PIECE_SCALE.get(kind, 1.0)) * float(e[4])
		holder.add_child(inst)
		_pieces.add_child(holder)
		if rise:   # up out of the new ground, the far ones first
			holder.position.y = -PIECE_RISE
			create_tween().tween_property(holder, "position:y", 0.0, 0.9).set_delay(0.25 * absf(wrapf(a, -PI, PI)) / PI).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if e.size() > 5 and bool(e[5]) and PIECE_GROUND.has(arena_name) and ResourceLoader.exists(PIECE_GROUND[arena_name]):
			_pieces.add_child(_piece_ground(at, holder.rotation.y, float(PIECE_GROUND_SIZE.get(kind, 2.5)) * float(e[4])))
		for mi: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			for si in mi.mesh.get_surface_count():
				var m := mi.get_active_material(si)
				if m is StandardMaterial3D:
					mi.set_surface_override_material(si, _piece_mat(m as StandardMaterial3D, "" if sunny else kind, lit))
		if PIECE_LIGHT.has(kind) and lit:
			var pl: Array = PIECE_LIGHT[kind]
			var lamp := OmniLight3D.new()
			lamp.light_color = pl[1]
			lamp.light_energy = float(pl[2])
			lamp.omni_range = float(pl[3])
			lamp.omni_attenuation = 1.6
			lamp.shadow_enabled = false
			lamp.light_volumetric_fog_energy = 0.4
			_pieces.add_child(lamp)
			lamp.position = at + holder.basis * (pl[0] as Vector3)
			if bool(pl[4]):
				_piece_fires.append([lamp, float(pl[2]), at.x * 1.7 + at.z * 0.9])


## A Terrain Rite's turn (1 January): the old ground's pieces sink as it goes,
## the new one's are read in off the disc meanwhile (in the background: three
## models at once would hold the picture still), and setup() raises them.
const PIECE_RISE := 5.0      # (m: the tallest's height and a little)
var _pieces_rise := false
func _pieces_turn(to: String, tw: Tween, dur: float) -> void:
	_pieces_rise = true
	var asked := {}
	for e: Array in ARENA_PIECES.get(to, []):
		if not asked.has(e[0]):
			asked[e[0]] = true
			var path := _piece_path(String(e[0]), ".glb")
			if path != "" and not ResourceLoader.has_cached(path):
				ResourceLoader.load_threaded_request(path)
	if _pieces == null:
		return
	for n in _pieces.get_children():
		if n is OmniLight3D:
			_piece_fires = []
			tw.tween_property(n, "light_energy", 0.0, dur * 0.6)
		elif String(n.name).begins_with("Ground"):
			(n as Node3D).visible = false
		else:
			tw.tween_property(n, "position:y", -PIECE_RISE, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


## A piece's file, in whichever folder has it ("" if neither).
static func _piece_path(kind: String, ext: String) -> String:
	for d: String in PIECE_DIRS:
		if ResourceLoader.exists(d + kind + ext):
			return d + kind + ext
	return ""


## The braziers' and fire bowls' light breathes as coals do (1 January): two
## slow waves and a quick small one, each fire on its own count.
var _piece_fires := []      # [light, its own brightness, where in the count it is]
func _piece_flicker() -> void:
	for f: Array in _piece_fires:
		var k: float = float(f[2])
		(f[0] as OmniLight3D).light_energy = float(f[1]) * (1.0 + 0.12 * sin(_t * 2.3 + k) + 0.08 * sin(_t * 5.1 + k * 2.0) + 0.05 * sin(_t * 13.7 + k * 3.0))


## A piece's material as made, dissolving as the camera comes near
## (PIECE_FADE); a post's paper lantern glowing through its own paint
## (<piece>_glow.png, a mask of the lantern's red paper made from its atlas,
## as the cottages' windows have: the critic's G5 of 21 December, the
## posts dark poles at the Circle's edge with a bead of light hidden inside
## the paper).
static func _piece_mat(src: StandardMaterial3D, kind := "", lit := true) -> StandardMaterial3D:
	var key := "%d_%s_%s" % [src.get_instance_id(), lit, kind]
	if _piece_mats.has(key):
		return _piece_mats[key]
	var m := src.duplicate() as StandardMaterial3D
	m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
	m.distance_fade_min_distance = PIECE_FADE.x
	m.distance_fade_max_distance = PIECE_FADE.y
	var gp := _piece_path(kind, "_glow.png") if kind != "" else ""
	if gp != "":
		m.emission_enabled = true
		m.emission = Color.WHITE if PIECE_SHINE.has(kind) else PIECE_LAMP_COL   # (the new ones' glow is in its own colours)
		m.emission_texture = load(gp)
		m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		m.emission_energy_multiplier = float(PIECE_SHINE.get(kind, PIECE_GLOW)) * (1.0 if lit else 0.6)
	_piece_mats[key] = m
	return m


# ======================================================= the look (18 November) ===
# Gary (18 November): "how could I get my game to look like the quality of
# other games you see on Steam, like the most recent Final Fantasys", then
# yes to a look pass on the duel's arena, and a standing rule that every
# update does all of it: the lighting, the materials, the animation, the
# camera, the effects, a grade for each place, and everything looking like
# the same game (README). What the arena had: a flat fill light, a painted
# floor as smooth as glass to the light, Totems with their colour and
# nothing else, metal reflecting the black beyond the Circle, and no grade
# but contrast and saturation (the village has had all of these since
# 5 November). What it has now, each part on a switch in LOOK:
#   ao      the small shadows where things meet (SSAO): a Totem's feet on
#           the stone, under its belly, in the folds of a wing (level 1 up)
#   bounce  light bouncing off what it lands on (SSIL): a fire Totem's glow
#           warming the stone round it, the gold rings lighting a flank
#           (level 2)
#   haze    a haze in the air over the Circle lit only by the lamps in it
#           (volumetric fog): each Totem's lamp, every flash and blow lights
#           the air round it, the key light hangs over the middle; the sun
#           and the rim light leave it alone, so it's never a grey veil
#           (level 2)
#   floor   the floor's own normal and roughness maps (tools/derive_maps.py
#           on its painting): the cracks, the slabs and the inlaid gold
#           catch the moving lights (level 1 up)
#   skin    each Totem's and Summon's normal map from its own atlas
#           (tools/derive_creature_maps.py): fur, scale, bark and plate
#           catch the light (level 1 up; not eyes, mouths, fire or mist)
#   lit     the bodies that glowed with their own colour lit by the stage
#           instead: fourteen Totems' coats (coat_emission, cream_emission,
#           gold_emission: the Ironhide, the Brassback, the Elderbark, the
#           Gilded Sentinel...) shone their own paint back at 0.8, so no
#           light, shadow, normal map or reflection could shape them and they
#           read as painted toys; now a little inner warmth (LIT_GLOW) and
#           the stage's light does the rest (level 1 up, on the stage only:
#           a film keeps its own light; glow maps, eyes, fire, magma and the
#           phoenix keep their glow)
#   probe   the arena reflected (a ReflectionProbe drawn once for each
#           arena): brass, gold and steel Totems shine with the floor's
#           gold rings and the scenery, not black (level 1 up)
#   grade   one colour grade for each arena, as Ashford has one for each
#           place and time: Emberforge's ember gold, the Tidegrove's teal
#           shadows, the Veilwild's violet, Ironstone's warm stone and cool
#           shade, Solhaven's white gold, Ashford's lantern-lit green
#           (every renderer: one lookup a pixel)
# A film (film_mode: the Night of the White Sky) keeps its own light: all of
# it but the skin comes off there.

## The parts of the look (above), each true for on: a test turns them off
## for a before and after (tests/duel_look_shot).
static var LOOK := {"ao": true, "bounce": true, "haze": true, "floor": true, "skin": true, "lit": true, "probe": true, "grade": true}

const AO_RADIUS := 1.1            # how far the small shadows reach (m)...
const AO_INTENSITY := 2.4         # ...how dark they are...
const AO_POWER := 1.6
const AO_DIRECT := 0.3            # ...and how much they darken what the key light lights directly (0: only the fill)
const BOUNCE_RADIUS := 3.0        # how far bounced light reaches (m)...
const BOUNCE_INTENSITY := 1.2     # ...and how strong
const HAZE_DENSITY := 0.012       # the haze: how thick (thin: it mustn't dim the Circle, only hold the light)...
const HAZE_ALBEDO := Color(0.95, 0.9, 0.84)   # ...its colour as it's lit (a warm white: the lights tint it)...
const HAZE_ANISOTROPY := 0.5      # ...how much brighter it is looking towards a light through it...
const HAZE_LENGTH := 36.0         # ...and how far from the camera it's worked out (m)
const HAZE_HALL := 0.6            # how much the key light over the Circle lights it...
const HAZE_LAMP := 1.6            # ...and each Totem's own lamp...
## ...and a blow's, a flash's, a missile's or a Summon's light, only a little:
## they're bright and big (a flash 5 to 6 over 7 to 14 m), and at the full
## 1 a blow landing lit the haze into a white fog over the whole Circle and
## its target was lost in it (seen in duel_cine_shot through Forward+).
## No effect without the haze.
const HAZE_FLASH := 0.12
const FLOOR_NORMAL := 0.7         # how strongly the floor's normal map shapes the light
const SKIN_NORMAL := 0.55         # ...and a Totem's (the paint already holds the light and dark of it)
const LIT_GLOW := 0.22            # the inner warmth a self-lit coat keeps (it shone at 0.8)
const LIT_NAMES := ["coat_emission", "cream_emission", "gold_emission"]
const PROBE_SIZE := Vector3(26.0, 14.0, 26.0)   # the box the arena's reflection serves (the Circle, the Totems, a Summon)
const PROBE_AT := Vector3(0.0, 2.2, 0.6)        # where it's seen from
## One grade for each arena: what a dark (0.08), the middle (0.45), a
## highlight (0.9) and white come out as (AshfordVillage.GRADE_AT). Gentle:
## a cinematographer's grade, never a tint over Gary's colours.
const ARENA_GRADES := {
	"emberforge": [Color(0.088, 0.074, 0.068), Color(0.472, 0.446, 0.418), Color(0.932, 0.886, 0.82), Color(1.0, 0.975, 0.92)],
	"tidegrove": [Color(0.064, 0.082, 0.088), Color(0.438, 0.456, 0.454), Color(0.894, 0.916, 0.906), Color(0.985, 1.0, 0.995)],
	"veilwild": [Color(0.078, 0.068, 0.102), Color(0.448, 0.438, 0.47), Color(0.902, 0.894, 0.93), Color(1.0, 0.99, 1.0)],
	"ironstone": [Color(0.068, 0.076, 0.086), Color(0.456, 0.45, 0.438), Color(0.922, 0.9, 0.858), Color(1.0, 0.985, 0.95)],
	"solhaven": [Color(0.08, 0.08, 0.08), Color(0.456, 0.45, 0.44), Color(0.925, 0.91, 0.866), Color(1.0, 0.99, 0.95)],
	"ashford": [Color(0.072, 0.078, 0.092), Color(0.462, 0.454, 0.424), Color(0.926, 0.9, 0.842), Color(1.0, 0.98, 0.93)],
	"ashford_day": [Color(0.06, 0.068, 0.082), Color(0.43, 0.434, 0.43), Color(0.9, 0.9, 0.88), Color(1.0, 0.995, 0.975)],
}
const NEUTRAL_GRADE := [Color(0.08, 0.08, 0.08), Color(0.45, 0.45, 0.45), Color(0.9, 0.9, 0.9), Color(1.0, 1.0, 1.0)]

var _grade_tex: GradientTexture1D = null
var _grade_now: Array = []
var _grade_tw: Tween
var _probe: ReflectionProbe = null
var _look_on := false
static var _skin_maps := {}       # model path -> its normal map (null: none), loaded once


## The level the look is built for (as the stage's drama: the device's own,
## or the one a test previews).
static func look_level() -> int:
	return drama_level()


## The whole-picture parts of the look, on the field as it's built.
func look_on() -> void:
	if world == null or _env == null:
		return
	_look_on = true
	var lvl := look_level()
	if LOOK.ao and lvl >= 1:
		_env.ssao_enabled = true
		_env.ssao_radius = AO_RADIUS
		_env.ssao_intensity = AO_INTENSITY
		_env.ssao_power = AO_POWER
		_env.ssao_light_affect = AO_DIRECT
	if LOOK.bounce and lvl >= 2:
		_env.ssil_enabled = true
		_env.ssil_radius = BOUNCE_RADIUS
		_env.ssil_intensity = BOUNCE_INTENSITY
	if LOOK.haze and lvl >= 2:
		_env.volumetric_fog_enabled = true
		_env.volumetric_fog_density = HAZE_DENSITY
		_env.volumetric_fog_albedo = HAZE_ALBEDO
		_env.volumetric_fog_anisotropy = HAZE_ANISOTROPY
		_env.volumetric_fog_length = HAZE_LENGTH
		_env.volumetric_fog_ambient_inject = 0.0   # (lit by the lamps alone: no flat grey veil)
		# (the black beyond the scenery painting takes the haze as the painting
		# does: with none on it, the painting's top edge was a hard line)
		_env.volumetric_fog_sky_affect = 1.0
		_env.volumetric_fog_gi_inject = 0.0
		_env.volumetric_fog_temporal_reprojection_enabled = true
		# the sun and the rim light shine everywhere at once: in the haze
		# they'd be a veil over the whole picture, so only the lamps light it
		sun.light_volumetric_fog_energy = 0.0
		if _rim != null:
			_rim.light_volumetric_fog_energy = 0.0
		if _hall != null:
			_hall.light_volumetric_fog_energy = HAZE_HALL
		for side in slots:
			for i in slots[side]:
				var sl: Slot = slots[side][i]
				if sl.lamp != null:
					sl.lamp.light_volumetric_fog_energy = HAZE_LAMP
	if LOOK.grade:
		_grade_tex = GradientTexture1D.new()
		_grade_tex.width = 256
		_grade_tex.gradient = Gradient.new()
		_env.adjustment_enabled = true
		_env.adjustment_color_correction = _grade_tex
		_set_grade(ARENA_GRADES.get(arena_name, NEUTRAL_GRADE))


## The look's parts that belong to the arena: its floor's maps, its grade
## and its reflection (setup, and a Terrain Rite's new ground).
func _look_arena() -> void:
	if not _look_on:
		return
	_floor_maps(_mat_material, arena_name)
	if _grade_tex != null:
		_set_grade(ARENA_GRADES.get(skin_of(arena_name), NEUTRAL_GRADE))
	_make_probe()


## An arena floor's normal and roughness maps on a floor material (`m`).
static func _floor_maps(m: StandardMaterial3D, arena: String) -> void:
	if m == null or not LOOK.floor or look_level() < 1:
		return
	var np := "res://assets/art/mats/mat_%s_normal.png" % arena
	var mp := "res://assets/art/mats/mat_%s_mr.png" % arena
	if not ResourceLoader.exists(np):
		m.normal_enabled = false
		m.roughness_texture = null
		return
	m.normal_enabled = true
	m.normal_texture = load(np)
	m.normal_scale = FLOOR_NORMAL
	if ResourceLoader.exists(mp):
		m.roughness_texture = load(mp)
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN


## The arena's reflection, drawn once now (again for a Terrain Rite's new
## ground): what the shiny Totems shine with.
func _make_probe() -> void:
	if _probe != null:
		_probe.queue_free()
		_probe = null
	if not LOOK.probe or look_level() < 1 or world == null:
		return
	_probe = ReflectionProbe.new()
	_probe.name = "ArenaProbe"
	_probe.size = PROBE_SIZE
	_probe.position = PROBE_AT
	_probe.max_distance = 60.0     # (the scenery painting, 16 m off, is in it)
	_probe.box_projection = false
	_probe.interior = false
	_probe.ambient_mode = ReflectionProbe.AMBIENT_DISABLED   # (the fill light stays the stage's)
	_probe.update_mode = ReflectionProbe.UPDATE_ONCE
	world.add_child(_probe)


## The grade set to `cols` (four colours, as ARENA_GRADES').
func _set_grade(cols: Array) -> void:
	if _grade_tex == null or cols == _grade_now:
		return
	_grade_now = cols.duplicate()
	var offs := PackedFloat32Array([0.0])
	var c := PackedColorArray([Color.BLACK])
	for i in AshfordVillage.GRADE_AT.size():
		offs.append(AshfordVillage.GRADE_AT[i])
		c.append(cols[i])
	_grade_tex.gradient.offsets = offs
	_grade_tex.gradient.colors = c


## The grade eased from the one it's at to `to_arena`'s over `dur`.
func _blend_grade(to_arena: String, dur: float) -> void:
	if _grade_tex == null:
		return
	var a: Array = _grade_now.duplicate() if not _grade_now.is_empty() else NEUTRAL_GRADE
	var b: Array = ARENA_GRADES.get(skin_of(to_arena), NEUTRAL_GRADE)
	if _grade_tw != null and _grade_tw.is_valid():
		_grade_tw.kill()
	_grade_tw = create_tween()
	_grade_tw.tween_method(func(t: float) -> void:
		var cols: Array = []
		for i in a.size():
			cols.append((a[i] as Color).lerp(b[i], t))
		_set_grade(cols), 0.0, 1.0, dur)


## The look taken off for a film (it keeps its own light): the Totems keep
## their skin.
func look_off() -> void:
	_look_on = false
	if _env != null:
		_env.ssao_enabled = false
		_env.ssil_enabled = false
		_env.volumetric_fog_enabled = false
		_env.adjustment_color_correction = null
	_grade_tex = null
	_grade_now = []
	if _probe != null:
		_probe.queue_free()
		_probe = null


## A Totem's or Summon's normal map, on the materials of its model `inst`
## loaded from `path` (_dress_model): not on its eyes, mouth or tongue (the
## glossy ones), nor on anything see-through (fire, mist, wings of light).
static func _skin(inst: Node3D, path: String) -> void:
	if not LOOK.skin or look_level() < 1 or path == "":
		return
	if not _skin_maps.has(path):
		var np := path.get_basename() + "_normal.png"
		_skin_maps[path] = load(np) if ResourceLoader.exists(np) else null
	var nrm: Texture2D = _skin_maps[path]
	if nrm == null:
		return
	for mi in inst.find_children("*", "MeshInstance3D", true, false):
		var mesh := mi as MeshInstance3D
		if mesh.mesh == null:
			continue
		for i in mesh.mesh.get_surface_count():
			var m := mesh.mesh.surface_get_material(i) as BaseMaterial3D
			if m == null or m.albedo_texture == null or m.normal_enabled:
				continue
			var nm := m.resource_name.to_lower()
			if m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or m.blend_mode != BaseMaterial3D.BLEND_MODE_MIX \
					or m.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED or m.roughness < 0.3 \
					or nm.contains("eye") or nm.contains("iris") or nm.contains("pupil") or nm.contains("mouth") or nm.contains("tongue"):
				continue
			m.normal_enabled = true
			m.normal_texture = nrm
			m.normal_scale = SKIN_NORMAL


## A coat that glowed with its own paint lit by the stage instead (LIT_NAMES:
## its glow map is its own colour), keeping a little warmth (LIT_GLOW).
static func _lit(inst: Node3D) -> void:
	if not LOOK.lit or look_level() < 1:
		return
	for mi in inst.find_children("*", "MeshInstance3D", true, false):
		var mesh := mi as MeshInstance3D
		if mesh.mesh == null:
			continue
		for i in mesh.mesh.get_surface_count():
			var m := mesh.mesh.surface_get_material(i) as BaseMaterial3D
			if m == null or not m.emission_enabled or not LIT_NAMES.has(m.resource_name.to_lower()):
				continue
			if m.emission_texture != null and m.emission_texture != m.albedo_texture:
				continue   # (a glow map of its own: it glows where it was painted to)
			m.emission_energy_multiplier = minf(m.emission_energy_multiplier, LIT_GLOW)


## The camera kicked back from a blow at `from`, by `amount` metres, and
## springing back.
func cam_kick(from: Vector3, amount: float) -> void:
	if not _dressed:
		return
	var d := cam.global_position - from
	d.y *= 0.4   # (mostly back, a little up)
	if d.length() < 0.01:
		return
	_kick += d.normalized() * amount
	if _kick.length() > KICK_MAX:
		_kick = _kick.normalized() * KICK_MAX


## The picture punched from where a blow landed (`at`): a radial smear and
## a chromatic split at strength `k` (0-1), gone over PUNCH_SECS. Only where
## the stage was dressed at level 2 (the shader is the container's material).
func impact_punch(at: Vector3, k: float) -> void:
	if _punch_mat == null or cam == null:
		return
	var px := cam.unproject_position(at)
	var sz := Vector2(vp.size)
	_punch_mat.set_shader_parameter("centre", Vector2(px.x / maxf(1.0, sz.x), px.y / maxf(1.0, sz.y)))
	var now := float(_punch_mat.get_shader_parameter("strength"))
	_punch_mat.set_shader_parameter("strength", maxf(now, clampf(k, 0.0, 1.0)))
	if _punch_tw != null and _punch_tw.is_valid():
		_punch_tw.kill()
	_punch_tw = create_tween().set_ignore_time_scale(true)   # (plays through a hit-stop)
	_punch_tw.tween_method(func(v: float) -> void:
		if _punch_mat != null:
			_punch_mat.set_shader_parameter("strength", v), maxf(now, k), 0.0, PUNCH_SECS).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)


## A Totem acts: its sigil flares under it, in its colour, and a ring runs
## out from its feet.
func act_pulse(foot: Vector3, col: Color) -> void:
	if not _dressed:
		return
	var disc := DuelStrikeFX.floor_disc(self, foot, col, "rune", 3.1)
	disc.position.y = foot.y + SIGIL_LIFT   # (over the card lying in the slot)
	disc.scale = Vector3.ONE * 1.05
	var dm := disc.material_override as StandardMaterial3D
	dm.albedo_color.a = 0.9
	var tw := disc.create_tween().set_parallel(true)
	tw.tween_property(disc, "scale", Vector3.ONE * 1.35, ACT_PULSE_SECS).set_ease(Tween.EASE_OUT)
	tw.tween_property(dm, "albedo_color:a", 0.0, ACT_PULSE_SECS).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(disc.queue_free)
	floor_wave(foot, col, 2.6, ACT_PULSE_SECS)


# ================================================================ effects ===

func _fx_parent() -> Node3D:
	return world


## A pillar of light rising from the floor.
func pillar(at: Vector3, col: Color, height: float = 5.0, width: float = 1.6, dur: float = 0.8, light: float = 6.0) -> void:
	for k in 2:
		var m := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(width, height)
		q.center_offset = Vector3(0, height * 0.5, 0)
		m.mesh = q
		var mat := _additive(load("res://assets/art/fx/pillar.png"))
		mat.albedo_color = Color(col.r * 1.6, col.g * 1.6, col.b * 1.6, 0.9)
		m.material_override = mat
		m.position = at
		m.rotation_degrees.y = 90.0 * k
		m.scale = Vector3(0.3, 0.05, 1)
		_fx_parent().add_child(m)
		var tw := m.create_tween()
		tw.tween_property(m, "scale", Vector3(1, 1, 1), dur * 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tw.tween_property(mat, "albedo_color:a", 0.0, dur * 0.75)
		tw.tween_callback(m.queue_free)
	if light > 0.0:
		flash_light(at + Vector3(0, 1, 0), col, light, dur)


## A ring of light spreading across the floor.
func floor_wave(at: Vector3, col: Color, radius: float = 3.5, dur: float = 0.5) -> void:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	m.mesh = q
	m.rotation_degrees.x = -90
	var mat := _additive(load("res://assets/art/fx/ring.png"))
	mat.albedo_color = Color(col.r * 1.8, col.g * 1.8, col.b * 1.8, 1.0)
	m.material_override = mat
	m.position = at + Vector3(0, 0.04, 0)
	m.scale = Vector3(0.2, 0.2, 0.2)
	_fx_parent().add_child(m)
	var tw := m.create_tween().set_parallel(true)
	tw.tween_property(m, "scale", Vector3(radius, radius, radius), dur).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(mat, "albedo_color:a", 0.0, dur).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(m.queue_free)


## A critical hit landing (13 November, Gary's yes: "a gold ring that bursts
## across the floor under the Totem, to go with the slow-motion"): two gold
## rings racing out across the floor from under it, one on the other's heels,
## a gold flash of real light, and a spray of gold sparks round its feet.
## (The screen's slow-motion that follows slows them with everything else.)
const CRIT_RING_GOLD := Color(1.0, 0.8, 0.3)
const CRIT_RING_R := 5.5

func crit_ring(foot: Vector3) -> void:
	floor_wave(foot, CRIT_RING_GOLD, CRIT_RING_R, 0.75)
	flash_light(foot + Vector3(0, 0.8, 0), CRIT_RING_GOLD, 6.0, 0.6, 8.0)
	DuelStrikeFX.emit(self, foot + Vector3(0, 0.1, 0), {"amount": 36, "life": 0.9, "shape": "ring", "radius": 1.0,
		"speed": [1.5, 3.5], "dir": Vector3.UP, "spread": 60.0, "gravity": Vector3(0, -4.0, 0), "tex": "star", "size": 0.16,
		"cols": [Color.WHITE, CRIT_RING_GOLD]})
	get_tree().create_timer(0.12, false).timeout.connect(func() -> void:
		if is_instance_valid(self):
			floor_wave(foot, CRIT_RING_GOLD.lightened(0.3), CRIT_RING_R * 0.7, 0.6))


## How bright a flash is drawn (flash_light, flash_sprite): 1 on an arena's
## dark floor; a film out on white snow sets it lower (14 November: on the
## Night of the White Sky's snow every call and knockout burned the whole
## picture white).
var flash_k := 1.0

## A quick flash of real light.
func flash_light(at: Vector3, col: Color, energy: float = 6.0, dur: float = 0.4, range_m: float = 7.0) -> void:
	var l := OmniLight3D.new()
	l.position = at
	l.light_color = col
	l.light_energy = energy * flash_k
	l.omni_range = range_m
	l.shadow_enabled = false
	l.light_volumetric_fog_energy = HAZE_FLASH
	_fx_parent().add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", 0.0, dur).set_ease(Tween.EASE_OUT)
	tw.tween_callback(l.queue_free)


## A light held on something for `hold` s and faded out over `fade` (25
## November: the key light of an attack's first shot, from beside the lens;
## flash_light starts fading at once).
func key_light(at: Vector3, col: Color, energy: float, hold: float, fade: float, range_m: float = 8.0) -> void:
	var l := OmniLight3D.new()
	l.position = at
	l.light_color = col
	l.light_energy = 0.0
	l.omni_range = range_m
	l.shadow_enabled = false
	_fx_parent().add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", energy, 0.12)
	tw.tween_interval(maxf(0.0, hold - 0.12))
	tw.tween_property(l, "light_energy", 0.0, fade).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(l.queue_free)


## A glowing billboard that blooms and fades (impact flash).
func flash_sprite(at: Vector3, col: Color, size: float = 2.5, dur: float = 0.35) -> void:
	var sp := Sprite3D.new()
	sp.texture = DuelFX.glow_tex()
	sp.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sp.shaded = false
	sp.transparent = true
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	sp.modulate = Color(col.r * 2.0 * flash_k, col.g * 2.0 * flash_k, col.b * 2.0 * flash_k, 1.0)
	sp.pixel_size = size / 128.0
	sp.position = at
	sp.scale = Vector3.ONE * 0.4
	sp.no_depth_test = true
	_fx_parent().add_child(sp)
	var tw := sp.create_tween().set_parallel(true)
	tw.tween_property(sp, "scale", Vector3.ONE, dur * 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(sp, "modulate:a", 0.0, dur).set_delay(dur * 0.2)
	tw.chain().tween_callback(sp.queue_free)


## Sparks flying out of a point.
func burst(at: Vector3, col: Color, amount: int = 40, speed: float = 7.0, life: float = 0.7, size: float = 0.12, up_bias: float = 1.0) -> void:
	var p := CPUParticles3D.new()
	p.position = at
	p.one_shot = true
	p.explosiveness = 0.92
	p.amount = amount
	p.lifetime = life
	p.direction = Vector3.UP
	p.spread = 180.0 if up_bias <= 0.0 else 70.0
	p.initial_velocity_min = speed * 0.35
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, -9.0, 0)
	p.damping_min = 2.0
	p.damping_max = 5.0
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.0
	var sc := Curve.new()
	sc.add_point(Vector2(0, 1))
	sc.add_point(Vector2(1, 0))
	p.scale_amount_curve = sc
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
	g.colors = PackedColorArray([Color(col.lightened(0.5), 1), Color(col, 0.9), Color(col, 0)])
	p.color_ramp = g
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	var qm := _additive(DuelFX.dot_tex())
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	qm.vertex_color_use_as_albedo = true
	q.material = qm
	p.mesh = q
	p.emitting = true
	_fx_parent().add_child(p)
	get_tree().create_timer(life + 0.4).timeout.connect(p.queue_free)


## Sparkles drifting upward (healing, a KO's spirit, status effects).
func rise(at: Vector3, col: Color, amount: int = 30, life: float = 1.2, width: float = 1.2) -> void:
	var p := CPUParticles3D.new()
	p.position = at
	p.one_shot = true
	p.explosiveness = 0.5
	p.amount = amount
	p.lifetime = life
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(width * 0.5, 0.1, width * 0.3)
	p.direction = Vector3.UP
	p.spread = 15.0
	p.initial_velocity_min = 1.2
	p.initial_velocity_max = 2.6
	p.gravity = Vector3.ZERO
	var sc := Curve.new()
	sc.add_point(Vector2(0, 1))
	sc.add_point(Vector2(1, 0))
	p.scale_amount_curve = sc
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 1.0])
	g.colors = PackedColorArray([Color(col.lightened(0.3), 1), Color(col, 0)])
	p.color_ramp = g
	var q := QuadMesh.new()
	q.size = Vector2(0.11, 0.11)
	var qm := _additive(DuelFX.dot_tex())
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	qm.vertex_color_use_as_albedo = true
	q.material = qm
	p.mesh = q
	p.emitting = true
	_fx_parent().add_child(p)
	get_tree().create_timer(life + 0.4).timeout.connect(p.queue_free)


## A glowing orb that flies from a to b along an arc, trailing sparks.
## Await its `arrived`.
func bolt(a: Vector3, b: Vector3, col: Color, dur: float = 0.35, size: float = 0.9, arc: float = 1.4) -> Bolt3D:
	var n := Bolt3D.new()
	n.a = a
	n.b = b
	n.arc = arc
	n.col = col
	n.size = size
	_fx_parent().add_child(n)
	var tw := n.create_tween()
	tw.tween_property(n, "t", 1.0, dur).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(n._arrive)
	return n


class Bolt3D:
	extends Node3D
	signal arrived
	var a := Vector3.ZERO
	var b := Vector3.ZERO
	var arc := 1.4
	var col := Color.WHITE
	var size := 0.9
	var sp: Sprite3D
	var core: Sprite3D
	var trail: CPUParticles3D
	var lamp: OmniLight3D
	var t := 0.0:
		set(v):
			t = v
			var mid := (a + b) * 0.5 + Vector3(0, arc, 0)
			position = a.lerp(mid, t).lerp(mid.lerp(b, t), t)

	func _ready() -> void:
		sp = Sprite3D.new()
		sp.texture = DuelFX.glow_tex()
		sp.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sp.shaded = false
		sp.transparent = true
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		sp.no_depth_test = true
		sp.modulate = Color(col.r * 1.6, col.g * 1.6, col.b * 1.6, 0.8)
		sp.pixel_size = size / 128.0
		add_child(sp)
		core = Sprite3D.new()
		core.texture = DuelFX.glow_tex()
		core.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		core.shaded = false
		core.transparent = true
		core.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		core.no_depth_test = true
		core.modulate = Color(3, 3, 3, 1)
		core.pixel_size = size * 0.4 / 128.0
		add_child(core)
		lamp = OmniLight3D.new()
		lamp.light_color = col
		lamp.light_energy = 3.0
		lamp.omni_range = 4.0
		lamp.light_volumetric_fog_energy = DuelField3D.HAZE_FLASH
		add_child(lamp)
		trail = CPUParticles3D.new()
		trail.amount = 50
		trail.lifetime = 0.4
		trail.local_coords = false
		trail.direction = Vector3.UP
		trail.spread = 180
		trail.initial_velocity_min = 0.2
		trail.initial_velocity_max = 1.0
		trail.gravity = Vector3.ZERO
		var sc := Curve.new()
		sc.add_point(Vector2(0, 1))
		sc.add_point(Vector2(1, 0))
		trail.scale_amount_curve = sc
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 1.0])
		g.colors = PackedColorArray([Color(col, 1), Color(col, 0)])
		trail.color_ramp = g
		var q := QuadMesh.new()
		q.size = Vector2(size * 0.3, size * 0.3)
		var qm := DuelField3D._additive(DuelFX.dot_tex())
		qm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		qm.vertex_color_use_as_albedo = true
		q.material = qm
		trail.mesh = q
		add_child(trail)
		t = 0.0

	func _arrive() -> void:
		arrived.emit()
		trail.emitting = false
		sp.visible = false
		core.visible = false
		var tw := create_tween()
		tw.tween_property(lamp, "light_energy", 0.0, 0.2)
		tw.tween_interval(0.5)
		tw.tween_callback(queue_free)


## A crackling bolt of lightning between two points.
func lightning(a: Vector3, b: Vector3, col: Color, dur: float = 0.32, width: float = 0.16, lit: bool = true) -> void:
	var n := Lightning3D.new()
	n.a = a
	n.b = b
	n.col = col
	n.width = width
	n.cam = cam
	_fx_parent().add_child(n)
	var tw := n.create_tween()
	tw.tween_property(n, "t", 1.0, dur)
	tw.tween_callback(n.queue_free)
	if lit:   # (29 October: the small arcs of a blow's burst bring no light of their own; each is another pass on the phone)
		flash_light(b, col, 8.0, dur)
		flash_light(a, col, 3.0, dur * 0.5)


class Lightning3D:
	extends MeshInstance3D
	var a := Vector3.ZERO
	var b := Vector3.ZERO
	var col := Color.WHITE
	var width := 0.16
	var cam: Camera3D
	var _k := -1.0
	var _pts: Array = []
	var t := 0.0:
		set(v):
			t = v
			if v - _k > 0.1:
				_k = v
				_pts = _jag()
			_rebuild()

	func _ready() -> void:
		mesh = ImmediateMesh.new()
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.vertex_color_use_as_albedo = true
		m.no_depth_test = true
		material_override = m

	func _jag() -> Array:
		var pts := [a]
		var d := b - a
		var n := 12
		# the two ways the bolt can wander, both across its line (a bolt
		# straight down from the sky has no "side" against UP: 25 October)
		var side := d.cross(Vector3.UP)
		if side.length() < 0.01:
			side = d.cross(Vector3.RIGHT)
		side = side.normalized()
		var up := side.cross(d).normalized()
		for i in range(1, n):
			var k := float(i) / n
			var amp := 0.45 * sin(k * PI)
			pts.append(a + d * k + side * randf_range(-amp, amp) + up * randf_range(-amp, amp))
		pts.append(b)
		return pts

	func _rebuild() -> void:
		var im := mesh as ImmediateMesh
		im.clear_surfaces()
		if _pts.size() < 2 or cam == null:
			return
		var al := 1.0 - t * t
		for layer in [[width * 3.0, Color(col, 0.35 * al)], [width, Color(col, 0.9 * al)], [width * 0.35, Color(1, 1, 1, al)]]:
			var w: float = layer[0]
			var c: Color = layer[1]
			im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
			for i in _pts.size():
				var p: Vector3 = _pts[i]
				var dir: Vector3 = (_pts[mini(i + 1, _pts.size() - 1)] - _pts[maxi(i - 1, 0)]).normalized()
				var to_cam := (cam.global_position - p).normalized()
				var side := dir.cross(to_cam).normalized() * w * 0.5
				im.surface_set_color(c)
				im.surface_add_vertex(p + side)
				im.surface_set_color(c)
				im.surface_add_vertex(p - side)
			im.surface_end()


# ========================================================== Rite motifs ===
## Every Rite has an effect of its own on the field (25 October, Gary: "when
## you use the Bulwark card have it actually animate putting a wall around
## the Totem, then fades; same for others"). The motif is picked from what
## the card does (its effects' ops and its damage) and its element, so each
## card gets a picture that fits what it is: a stone wall for a shield, a
## block of ice for Frostbind, roots for Strangling Roots, rain for Drowning
## Rain, cards fanning up for a draw, and so on. `at` is where it lands (a
## Totem's body, or the duellist's plate for a Rite on nobody); `ahead` is
## the way towards that Totem's enemy (a wall stands on that side). Returns
## how long it plays (s), for the screen to wait.
##
## 29 October (Gary: "animations added to each card"): the motif comes from
## DuelFXStyle.rite_motif (a table of what the card does, with a few cards
## of their own), so the Rites that had only a pillar of light (the boons,
## the revivals, the standing Rites, Terrain, Unbind, the searches...) have
## pictures too, and a card added later finds one by itself. `from` is the
## caster's side (for a drain, the light comes back there).
func rite_motif(card: DuelCard, at: Vector3, ahead: Vector3, col: Color, from: Vector3 = Vector3.ZERO) -> float:
	var d: Dictionary = card.def
	var el := String(d.get("element", "any"))
	var effects: Array = d.get("effects", [])
	var foot := Vector3(at.x, 0.0, at.z)
	var status := ""
	var boon := ""
	for e in effects:
		if String((e as Dictionary).get("op", "")) == "status" and status == "":
			status = String((e as Dictionary).get("status", ""))
		if String((e as Dictionary).get("op", "")) == "boon" and boon == "":
			boon = String((e as Dictionary).get("boon", ""))
	match DuelFXStyle.rite_motif(d, card.id):
		"wall":
			return wall_ring(foot, ahead, el)
		"mend":
			return mend(foot, col)
		"aura":
			return aura(foot, col)
		"howl_aura":
			DuelStrikeFX.howl(self, foot + Vector3(0, 0.8, 0), foot + Vector3(0, 0.8, 0) - ahead * 3.0, col, col.lightened(0.4), 1.2, 1.0)
			return aura(foot, col)
		"cards":
			return cards_fan(foot, col)
		"essence":
			return essence_motes(foot, col)
		"wave":
			return wave(foot, ahead, col)
		"drain":
			return DuelStrikeFX.drain(self, at, from if from != Vector3.ZERO else foot - ahead * 4.0, col)
		"status":
			return status_motif(foot, status, el, col)
		"strike":
			return strike_motif(foot, el, col, ahead)
		"revival":
			return DuelStrikeFX.revival(self, foot, col)
		"blessing":
			return DuelStrikeFX.blessing(self, foot, col)
		"veil":
			return DuelStrikeFX.veil(self, foot, DuelFXStyle.col("umbral") if el in ["any", "psychic", "venom"] else col)
		"haste":
			return DuelStrikeFX.haste(self, foot, col)
		"banner":
			return DuelStrikeFX.banner(self, foot, el, col)
		"terrain":
			floor_wave(foot, col, 7.0, 1.0)
			DuelStrikeFX.cast_sigil(self, foot, col, 5.0, 1.2)
			DuelStrikeFX.flourish(self, foot + Vector3(0, 0.5, 0), el, 1.4)
			return 0.9
		"unbind", "reveal":
			return DuelStrikeFX.rune_seal(self, foot + Vector3(0, 1.0, 0), col)
		"stoke":
			return flames(foot, col)
		"ash_storm":
			return DuelStrikeFX.ash_storm(self, foot, col)
		"dice":
			return DuelStrikeFX.dice(self, foot, col)
		"relic":
			return DuelStrikeFX.relic(self, foot, col)
	# a Rite on nobody in particular: the god's light at the plate
	DuelStrikeFX.cast_sigil(self, foot, col, 2.6, 1.0)
	pillar(foot, col, 4.0, 1.4, 0.8)
	rise(foot, col, 18, 0.9, 1.0)
	return 0.6


## Where a Rite on nobody in particular plays: on the ground in front of
## that side's row, in view (the plates themselves sit past the camera's
## edge, under the hand). (29 October: on the open ground between the rows,
## on that side; just behind each row, where it was, it lay under the hand
## of cards at the bottom, or the rival's fanned hand at the top.)
func plate_world(side: int) -> Vector3:
	return Vector3(0, 0, MY_Z - 1.45) if side == me else Vector3(0, 0, RIVAL_Z + 1.35)


## The way from a slot towards the row across from it.
func ahead_of(side: int) -> Vector3:
	return Vector3(0, 0, -1) if side == me else Vector3(0, 0, 1)


## A blow by element: fire flares, storm strikes down, tide sweeps over (in
## from the caster's side, so against `ahead`), frost spikes up, metal
## flies, venom rolls low, verdant grasps, wind whirls, earth falls, and the
## gods' elements come down as light.
func strike_motif(foot: Vector3, el: String, col: Color, ahead: Vector3) -> float:
	match el:
		"fire":
			return flames(foot, col)
		"storm":
			lightning(foot + Vector3(0.3, 4.6, 0), foot + Vector3(0, 0.8, 0), col, 0.4, 0.3)
			get_tree().create_timer(0.12).timeout.connect(func() -> void:
				lightning(foot + Vector3(-0.5, 4.6, 0.3), foot + Vector3(0.1, 0.9, 0), col, 0.3, 0.2))
			flash_sprite(foot + Vector3(0, 1.0, 0), Color(1, 1, 1), 2.6, 0.3)
			flash_light(foot + Vector3(0, 1.5, 0), col, 9.0, 0.4)
			burst(foot + Vector3(0, 0.6, 0), col, 30, 5.5, 0.5, 0.12, 1.0)
			return 0.55
		"tide":
			return wave(foot, -ahead, col)
		"frost":
			return spikes(foot, Color(0.78, 0.92, 1.0), 9, 1.4, 0.5, 0.12)
		"metal":
			burst(foot + Vector3(0, 1.0, 0), col.lightened(0.3), 34, 7.5, 0.5, 0.14, 0.4)
			flash_sprite(foot + Vector3(0, 1.0, 0), Color(1, 1, 1), 1.8, 0.25)
			return 0.45
		"venom":
			return cloud(foot, col, 1.1)
		"verdant":
			return spikes(foot, Color(0.3, 0.55, 0.22), 8, 1.3, 0.6, 0.1)
		"wind":
			return swirl(foot, col, 0.9, 2.2)
		"earth":
			return rockfall(foot, col)
		"any":
			pillar(foot, col, 4.5, 1.6, 0.7)
			swirl(foot, col, 0.7, 1.2)
			return 0.6
		_:
			# (29 October) the gods' elements, and psychic and mystic: their
			# own impacts, as their Totems' blows land
			pillar(foot, col, 3.5, 1.3, 0.6)
			DuelStrikeFX.impact(self, DuelFXStyle.attack_style("", el, {}, 0), foot + Vector3(0, 1.0, 0), true)
			return 0.6


## A condition settling on a Totem, each in its own way.
func status_motif(foot: Vector3, status: String, el: String, col: Color) -> float:
	var sc := Color(String(DuelConditions.DEFS.get(status, {}).get("color", "ffffff")))
	match status:
		"frozen":
			return ice_block(foot, sc)
		"burn":
			return flames(foot, Color(1.0, 0.55, 0.2))
		"poison", "corroded":
			return cloud(foot, sc, 1.1)
		"soaked":
			return rain_sheet(foot, sc, 0.8)
		"rooted":
			return spikes(foot, Color(0.3, 0.55, 0.22), 8, 1.2, 0.7, 0.1)
		"petrified":
			rockfall(foot, Color(0.72, 0.66, 0.54))
			return 0.9
		"shocked", "stun":
			lightning(foot + Vector3(-0.3, 4.2, 0), foot + Vector3(0, 0.9, 0), sc, 0.35, 0.26)
			flash_sprite(foot + Vector3(0, 1.0, 0), Color(1, 1, 0.9), 2.2, 0.3)
			flash_light(foot + Vector3(0, 1.5, 0), sc, 7.0, 0.3)
			return 0.45
		"blinded":
			flash_sprite(foot + Vector3(0, 1.1, 0), Color(1, 1, 0.9), 3.6, 0.45)
			flash_light(foot + Vector3(0, 1.2, 0), Color(1, 1, 0.85), 9.0, 0.4)
			return 0.45
		"bleed":
			burst(foot + Vector3(0, 1.0, 0), sc, 24, 4.0, 0.5, 0.12, 0.2)
			return 0.4
		"staggered":
			return swirl(foot, sc, 0.7, 2.0)
		"sleep":
			return swirl(foot, sc, 1.1, 0.6)
		_:
			# the mind and the soul: a slow ring of light climbing the body
			return swirl(foot, sc, 0.9, 1.0)


# ---------------------------------------------------------------- pieces ---

func _solid(col: Color, rough: float = 0.9, emit: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = emit
	return m


## A half-ring of stone slabs rising out of the ground round the Totem, on
## the side its enemies are, dust at their feet; they stand a moment, then
## sink and fade (Bulwark). Another element's shield is the same wall in its
## own light.
func wall_ring(foot: Vector3, ahead: Vector3, el: String) -> float:
	var stone := Color(0.46, 0.42, 0.36)
	var glow := 0.0
	if el != "earth" and el != "any":
		stone = DuelFX.light(el).darkened(0.35)
		glow = 0.6
	var n := 7
	var r := 1.45
	var h := 1.55
	var base := atan2(ahead.x, ahead.z)
	var slabs: Array = []
	for i in n:
		var a := base + (float(i) / (n - 1) - 0.5) * PI * 1.05
		var m := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.62, h, 0.24)
		m.mesh = bm
		m.material_override = _solid(stone.lightened(randf_range(-0.08, 0.08)), 0.95, glow)
		m.position = foot + Vector3(sin(a) * r, -h * 0.5 - 0.05, cos(a) * r)
		m.rotation.y = a
		m.rotation.z = randf_range(-0.06, 0.06)
		_fx_parent().add_child(m)
		slabs.append(m)
		var delay := 0.05 * absf(float(i) - (n - 1) * 0.5)
		var tw := m.create_tween()
		tw.tween_interval(delay)
		tw.tween_property(m, "position:y", foot.y + h * 0.5 - 0.02, 0.28).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		tw.tween_interval(1.0 - delay)
		tw.tween_property(m, "position:y", foot.y - h * 0.5 - 0.05, 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tw.parallel().tween_property(m.material_override, "albedo_color:a", 0.0, 0.5)
		tw.tween_callback(m.queue_free)
		# (a tween on the field, not a timer, so it dies with the duel: see
		# DuelStrikeFX.fissure)
		create_tween().tween_callback(func() -> void:
			if is_instance_valid(m):
				burst(Vector3(m.position.x, foot.y + 0.05, m.position.z), Color(0.6, 0.52, 0.4), 10, 2.2, 0.5, 0.1, 1.0)).set_delay(delay + 0.05)
	cam_shake(0.12)
	flash_light(foot + Vector3(0, 1.2, 0), DuelFX.light(el) if el != "any" else Color(0.9, 0.8, 0.6), 3.0, 0.6)
	return 1.4


## Thin spikes thrusting up out of the ground round the feet and sinking
## again: roots (green), ice (pale blue), shards of stone.
func spikes(foot: Vector3, col: Color, count: int, h: float, hold: float, width: float) -> float:
	for i in count:
		var a := randf() * TAU
		var r := randf_range(0.35, 1.0)
		var m := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0
		cm.bottom_radius = width
		cm.height = h * randf_range(0.7, 1.1)
		cm.radial_segments = 6
		m.mesh = cm
		m.material_override = _solid(col.lightened(randf_range(-0.1, 0.1)), 0.7, 0.25)
		var p := foot + Vector3(sin(a) * r, 0, cos(a) * r)
		m.position = p + Vector3(0, -cm.height * 0.5, 0)
		m.rotation = Vector3(randf_range(-0.25, 0.25), 0, randf_range(-0.25, 0.25))
		_fx_parent().add_child(m)
		var tw := m.create_tween()
		tw.tween_interval(randf_range(0.0, 0.12))
		tw.tween_property(m, "position:y", p.y + cm.height * 0.5 - 0.05, 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tw.tween_interval(hold)
		tw.tween_property(m, "position:y", p.y - cm.height * 0.5, 0.35).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(m.material_override, "albedo_color:a", 0.0, 0.35)
		tw.tween_callback(m.queue_free)
	burst(foot + Vector3(0, 0.2, 0), col, 14, 2.5, 0.5, 0.1, 1.0)
	return 0.35 + hold + 0.2


## A block of ice closing round the Totem, held a breath, then shattered.
func ice_block(foot: Vector3, col: Color) -> float:
	var m := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.7, 2.1, 1.5)
	m.mesh = bm
	var mat := _solid(Color(col.r, col.g, col.b, 0.55), 0.1, 0.35)
	mat.metallic = 0.3
	m.material_override = mat
	m.position = foot + Vector3(0, 1.05, 0)
	m.scale = Vector3(0.05, 0.05, 0.05)
	_fx_parent().add_child(m)
	var tw := m.create_tween()
	tw.tween_property(m, "scale", Vector3.ONE, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_interval(0.7)
	tw.tween_callback(func() -> void:
		burst(foot + Vector3(0, 1.0, 0), col.lightened(0.3), 40, 6.0, 0.7, 0.16, 0.5)
		flash_sprite(foot + Vector3(0, 1.0, 0), col, 2.6, 0.3))
	tw.tween_property(m, "scale", Vector3(0.02, 0.02, 0.02), 0.12)
	tw.tween_callback(m.queue_free)
	flash_light(foot + Vector3(0, 1.4, 0), col, 4.0, 0.6)
	return 1.25


## Flames licking up round the Totem: a flickering column, sparks, light.
func flames(foot: Vector3, col: Color) -> float:
	pillar(foot, col, 3.2, 1.9, 0.7)
	get_tree().create_timer(0.18).timeout.connect(func() -> void:
		pillar(foot + Vector3(0.3, 0, 0.2), col.lightened(0.2), 2.4, 1.3, 0.6))
	burst(foot + Vector3(0, 0.5, 0), col, 36, 4.5, 0.8, 0.13, 1.0)
	rise(foot, Color(1.0, 0.7, 0.3), 20, 0.9, 1.4)
	flash_light(foot + Vector3(0, 1.2, 0), col, 7.0, 0.7)
	return 0.8


## A wave sweeping over the Totem and on past it: a body of translucent
## water with a rolling white crest (solid geometry, which reads on the
## bright floor where a glow would not), then spray as it passes.
func wave(foot: Vector3, dir: Vector3, col: Color) -> float:
	# (29 October: rebuilt as moving water. The first wave was a box of
	# translucent water under a white roller, and on Ashford's bright lawn
	# it read as a pale slab: now a curling crest of foam over a body of
	# water thrown up and falling behind it as it passes)
	var holder := Node3D.new()
	var flat := Vector3(dir.x, 0, dir.z).normalized()
	var from := foot - flat * 2.2
	var to := foot + flat * 2.2
	holder.position = from
	_fx_parent().add_child(holder)
	holder.look_at(from + flat, Vector3.UP)
	var deep := Color(col.r * 0.45, col.g * 0.7, col.b * 0.95, 0.8)
	# the body: water heaped up along the front, falling away behind it
	DuelStrikeFX.emit(self, Vector3(0, 0.45, 0), {"parent": holder, "emit_for": 0.55, "amount": 120, "life": 0.55,
		"shape": "box", "box": Vector3(1.6, 0.35, 0.15), "dir": Vector3(0, 1, 0.4), "spread": 25.0, "speed": [1.5, 3.2],
		"gravity": Vector3(0, -7.0, 0), "tex": "glow", "blend": "mix", "size": 1.0, "scale": [0.7, 1.0], "grow": "flat",
		"cols": [Color(deep, 0.0), deep, Color(col.r * 0.7, col.g * 0.85, col.b, 0.5)], "explode": 0.0})
	# its crest: white foam curling over the top
	DuelStrikeFX.emit(self, Vector3(0, 1.2, -0.15), {"parent": holder, "emit_for": 0.55, "amount": 60, "life": 0.4,
		"shape": "box", "box": Vector3(1.5, 0.1, 0.1), "dir": Vector3(0, 0.6, -1), "spread": 30.0, "speed": [1.0, 2.6],
		"gravity": Vector3(0, -6.0, 0), "tex": "glow", "blend": "mix", "size": 0.32, "grow": "shrink",
		"cols": [Color(0.95, 0.98, 1.0, 0.95), Color(0.8, 0.92, 1.0, 0.6)], "explode": 0.0})
	# and light on the water
	DuelStrikeFX.emit(self, Vector3(0, 0.9, 0), {"parent": holder, "emit_for": 0.55, "amount": 30, "life": 0.35,
		"shape": "box", "box": Vector3(1.5, 0.4, 0.1), "speed": [0.2, 0.8], "gravity": Vector3.ZERO, "tex": "star",
		"size": 0.16, "cols": [Color.WHITE, col], "explode": 0.0})
	var tw := holder.create_tween()
	tw.tween_property(holder, "position", to, 0.6).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tw.tween_interval(0.7)
	tw.tween_callback(holder.queue_free)
	floor_wave(foot, col, 3.0, 0.5)
	# spray thrown up as it breaks over the Totem
	get_tree().create_timer(0.24).timeout.connect(func() -> void:
		DuelStrikeFX.emit(self, foot + Vector3(0, 0.8, 0), {"amount": 40, "life": 0.8, "dir": Vector3.UP, "spread": 45.0, "speed": [3.0, 5.5],
			"gravity": Vector3(0, -12.0, 0), "blend": "mix", "size": 0.14, "cols": [Color(0.92, 0.98, 1.0, 0.95), Color(col.r * 0.6, col.g * 0.85, col.b, 0.85)]}))
	flash_light(foot + Vector3(0, 1.0, 0), col, 4.0, 0.6)
	return 0.7


## Rain pouring down on the Totem.
func rain_sheet(foot: Vector3, col: Color, secs: float) -> float:
	var p := CPUParticles3D.new()
	p.position = foot + Vector3(0, 3.4, 0)
	p.amount = 90
	p.lifetime = 0.45
	p.one_shot = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(1.1, 0.1, 0.9)
	p.direction = Vector3.DOWN
	p.spread = 3.0
	p.initial_velocity_min = 7.0
	p.initial_velocity_max = 8.5
	p.gravity = Vector3.ZERO
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 1.0])
	g.colors = PackedColorArray([Color(col.lightened(0.4), 0.9), Color(col, 0.5)])
	p.color_ramp = g
	var q := QuadMesh.new()
	q.size = Vector2(0.035, 0.4)
	var qm := _additive(DuelFX.dot_tex())
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	qm.vertex_color_use_as_albedo = true
	q.material = qm
	p.mesh = q
	p.emitting = true
	_fx_parent().add_child(p)
	create_tween().tween_callback(func() -> void:   # (dies with the duel: see DuelStrikeFX.fissure)
		if is_instance_valid(p):
			p.emitting = false).set_delay(secs)
	get_tree().create_timer(secs + 0.6).timeout.connect(p.queue_free)
	floor_wave(foot, col, 2.4, secs)
	return secs + 0.2


## A low cloud rolling round the feet (venom, poison).
func cloud(foot: Vector3, col: Color, secs: float) -> float:
	var p := CPUParticles3D.new()
	p.position = foot + Vector3(0, 0.25, 0)
	p.amount = 64
	p.lifetime = secs
	p.one_shot = true
	p.explosiveness = 0.8
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.6
	p.direction = Vector3(1, 0.1, 0)
	p.spread = 180.0
	p.initial_velocity_min = 0.6
	p.initial_velocity_max = 1.6
	p.gravity = Vector3(0, 0.15, 0)
	p.damping_min = 1.0
	p.damping_max = 2.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	var sc := Curve.new()
	sc.add_point(Vector2(0, 0.4))
	sc.add_point(Vector2(0.3, 1))
	sc.add_point(Vector2(1, 0))
	p.scale_amount_curve = sc
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	var bright := Color(col.r * 2.4, col.g * 2.4, col.b * 2.4)
	g.colors = PackedColorArray([Color(bright, 0.0), Color(bright, 1.0), Color(bright, 0)])
	p.color_ramp = g
	var q := QuadMesh.new()
	q.size = Vector2(0.7, 0.7)
	var qm := _additive(DuelFX.glow_tex())
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	qm.vertex_color_use_as_albedo = true
	q.material = qm
	p.mesh = q
	p.emitting = true
	_fx_parent().add_child(p)
	get_tree().create_timer(secs + 0.4).timeout.connect(p.queue_free)
	floor_wave(foot, col, 2.6, secs * 0.8)
	flash_light(foot + Vector3(0, 0.6, 0), col, 4.0, secs)
	return secs * 0.7


## Lights whirling round the body and climbing it.
func swirl(foot: Vector3, col: Color, secs: float, speed: float) -> float:
	var p := CPUParticles3D.new()
	p.position = foot + Vector3(0, 0.3, 0)
	p.amount = 48
	p.lifetime = secs
	p.one_shot = true
	p.explosiveness = 0.7
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_radius = 0.9
	p.emission_ring_inner_radius = 0.8
	p.emission_ring_height = 0.2
	p.emission_ring_axis = Vector3.UP
	p.direction = Vector3.UP
	p.spread = 5.0
	p.initial_velocity_min = 1.2
	p.initial_velocity_max = 1.8
	p.gravity = Vector3.ZERO
	p.tangential_accel_min = 4.0 * speed
	p.tangential_accel_max = 6.0 * speed
	p.radial_accel_min = -1.5
	p.radial_accel_max = -0.5
	var sc := Curve.new()
	sc.add_point(Vector2(0, 0.6))
	sc.add_point(Vector2(0.5, 1))
	sc.add_point(Vector2(1, 0))
	p.scale_amount_curve = sc
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.7, 1.0])
	g.colors = PackedColorArray([Color(col.lightened(0.4), 1), Color(col, 0.9), Color(col, 0)])
	p.color_ramp = g
	var q := QuadMesh.new()
	q.size = Vector2(0.14, 0.14)
	var qm := _additive(DuelFX.dot_tex())
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	qm.vertex_color_use_as_albedo = true
	q.material = qm
	p.mesh = q
	p.emitting = true
	_fx_parent().add_child(p)
	get_tree().create_timer(secs + 0.4).timeout.connect(p.queue_free)
	flash_light(foot + Vector3(0, 1.2, 0), col, 3.5, secs)
	return secs * 0.8


## Rocks tumbling down on the Totem, dust where they land, gone again.
func rockfall(foot: Vector3, col: Color) -> float:
	var stone := Color(0.5, 0.45, 0.38)
	for i in 5:
		var m := MeshInstance3D.new()
		var bm := BoxMesh.new()
		var sz := randf_range(0.28, 0.5)
		bm.size = Vector3(sz, sz * 0.8, sz * 0.9)
		m.mesh = bm
		m.material_override = _solid(stone.lightened(randf_range(-0.1, 0.1)), 0.95, 0.0)
		var land := foot + Vector3(randf_range(-0.8, 0.8), sz * 0.4, randf_range(-0.7, 0.7))
		m.position = land + Vector3(0, 3.8, 0)
		m.rotation = Vector3(randf() * TAU, randf() * TAU, 0)
		_fx_parent().add_child(m)
		var tw := m.create_tween()
		tw.tween_interval(0.08 * i)
		tw.tween_property(m, "position", land, 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tw.tween_callback(func() -> void:
			burst(Vector3(land.x, foot.y + 0.05, land.z), Color(0.6, 0.52, 0.4), 10, 2.2, 0.45, 0.1, 1.0)
			cam_punch(0.06))
		tw.tween_interval(0.6)
		tw.tween_property(m.material_override, "albedo_color:a", 0.0, 0.4)
		tw.parallel().tween_property(m, "position:y", foot.y - sz, 0.4).set_ease(Tween.EASE_IN)
		tw.tween_callback(m.queue_free)
	flash_light(foot + Vector3(0, 1.2, 0), col, 2.5, 0.6)
	return 1.1


## Mending: a warm ring on the ground and motes climbing the body.
func mend(foot: Vector3, col: Color) -> float:
	floor_wave(foot, col, 2.8, 0.6)
	pillar(foot, col, 2.6, 1.5, 1.0)
	rise(foot, col, 44, 1.3, 1.4)
	flash_sprite(foot + Vector3(0, 1.0, 0), col, 2.4, 0.6)
	flash_light(foot + Vector3(0, 1.2, 0), col, 4.0, 0.9)
	return 0.8


## A buff: a ring of the element's light climbing the body and tightening on it.
func aura(foot: Vector3, col: Color) -> float:
	var m := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 1.05
	tm.outer_radius = 1.2
	tm.rings = 24
	tm.ring_segments = 8
	m.mesh = tm
	var mat := _additive(DuelFX.glow_tex())
	mat.albedo_color = Color(col.r * 1.6, col.g * 1.6, col.b * 1.6, 0.9)
	m.material_override = mat
	m.position = foot + Vector3(0, 0.1, 0)
	_fx_parent().add_child(m)
	var tw := m.create_tween()
	tw.tween_property(m, "position:y", foot.y + 1.9, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(m, "scale", Vector3(0.45, 1, 0.45), 0.6).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.6).set_delay(0.25)
	tw.tween_callback(m.queue_free)
	burst(foot + Vector3(0, 0.3, 0), col, 20, 3.0, 0.6, 0.1, 1.0)
	flash_light(foot + Vector3(0, 1.2, 0), col, 4.0, 0.6)
	return 0.7


## Cards rising from the duellist's plate and fanning out as they fade (a draw, a search).
func cards_fan(at: Vector3, col: Color) -> float:
	for i in 3:
		var m := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.34, 0.48)
		m.mesh = q
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.92, 0.88, 0.78, 1.0)
		mat.emission_enabled = true
		mat.emission = col
		mat.emission_energy_multiplier = 0.6
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.material_override = mat
		m.position = at + Vector3(0, 0.6, 0)
		m.rotation = Vector3(-0.3, (i - 1) * 0.35, 0)
		_fx_parent().add_child(m)
		var tw := m.create_tween()
		tw.tween_interval(0.07 * i)
		tw.tween_property(m, "position", at + Vector3((i - 1) * 0.55, 2.2, 0), 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tw.parallel().tween_property(m, "rotation:z", (i - 1) * 0.3, 0.5)
		tw.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.5).set_delay(0.25)
		tw.tween_callback(m.queue_free)
	rise(at + Vector3(0, 0.5, 0), col, 16, 0.9, 0.9)
	flash_light(at + Vector3(0, 1.4, 0), col, 3.0, 0.6)
	return 0.7


## Essence drawn in: motes gathering to the plate out of the air.
func essence_motes(at: Vector3, col: Color) -> float:
	var p := CPUParticles3D.new()
	p.position = at + Vector3(0, 1.4, 0)
	p.amount = 48
	p.lifetime = 0.7
	p.one_shot = true
	p.explosiveness = 0.9
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 1.8
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 0.0
	p.initial_velocity_max = 0.3
	p.gravity = Vector3.ZERO
	p.radial_accel_min = -12.0
	p.radial_accel_max = -9.0
	var sc := Curve.new()
	sc.add_point(Vector2(0, 0.5))
	sc.add_point(Vector2(1, 1))
	p.scale_amount_curve = sc
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 1.0])
	g.colors = PackedColorArray([Color(col, 0.2), Color(col.lightened(0.5), 1)])
	p.color_ramp = g
	var q := QuadMesh.new()
	q.size = Vector2(0.18, 0.18)
	var qm := _additive(DuelFX.dot_tex())
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	qm.vertex_color_use_as_albedo = true
	q.material = qm
	p.mesh = q
	p.emitting = true
	_fx_parent().add_child(p)
	get_tree().create_timer(1.2).timeout.connect(p.queue_free)
	get_tree().create_timer(0.65).timeout.connect(func() -> void:
		flash_sprite(at + Vector3(0, 1.4, 0), col, 2.4, 0.4)
		flash_light(at + Vector3(0, 1.4, 0), col, 6.0, 0.4))
	return 0.9


# ================================ every blow and card its own picture ===
# 29 October (Gary: "In the card battle I want animations added to each card
# or attacks effect"): the pieces are DuelStrikeFX's, the choice of them
# DuelFXStyle's; these are what the screen calls.

## A blow crossing from `a` to `b`, in its element's way (st from
## DuelFXStyle.attack_style). Returns as it lands.
func strike_travel(st: Dictionary, a: Vector3, b: Vector3, spd: float = 1.0, k: float = 1.0) -> void:
	await DuelStrikeFX.travel(self, st, a, b, k, maxf(0.1, spd))


## A blow landing on a Totem (or a duellist's side): its element's impact,
## and with `drama` (5 November, the cinematic touches on) what a heavy blow
## throws out on top of it and the mark it leaves (DuelStrikeFX.heavy).
func strike_impact(st: Dictionary, body: Vector3, big: bool, k: float = 1.0, drama: bool = false) -> void:
	DuelStrikeFX.impact(self, st, body, big, k)
	if drama:
		DuelStrikeFX.heavy(self, st, body, big, k)


## A melee blow's lunge: the striker's element trailing off it for `dur`.
func lunge_trail(side: int, slot: int, st: Dictionary, dur: float) -> void:
	var s: Slot = slots[side][slot]
	if s.trail != null and is_instance_valid(s.trail):
		s.trail.queue_free()
	s.trail = DuelStrikeFX.lunge_trail(self, st, s, Vector3(0, s.creature_h * 0.45, 0), dur)


## (24 November, Gary: "can we actually see the totems attacking better so
## it's clearer what is going on") A blow struck in the field's own space.
## Until now a melee blow was a nudge of the striker's picture across the
## screen (DuelScreen._deliver3: 0.12 s out, four fifths of the way to its
## target as the screen showed it): from the wide home view that reads as a
## dart across the Circle, but from a film's low shot behind the striker,
## where its target is only a hand's width up the screen, it came to a jab of
## a metre, over in a twentieth of a second at the film's speed, and nothing
## was seen to cross the Circle at all.
## Here the striker goes back on its haunches (LUNGE_PULL, squashed), springs
## and crosses the Circle to what it's going for, stopping LUNGE_SHORT and its
## own half-width from it, a low leap (LUNGE_HOP) stretched along its way, in
## `out_secs` of the game's clock; then, once LUNGE_STAY has passed, back to
## its place over `back_secs`. Returns as it arrives (the blow lands then);
## the way back is its own. `reach` under 1 takes it only that share of the
## way (a caster's lean into its blow). It's turned to its target throughout.
const LUNGE_PULL := 0.5
const LUNGE_SHORT := 0.9
const LUNGE_HOP := 0.55
const LUNGE_STAY := 0.16
## How long it's in the air to the blow, of `out_secs` (the rest is the gather).
const LUNGE_FLIGHT := 0.55
## The least share of the way that's a crossing, with a leap of its own to it.
const LEAP_REACH := 0.5
## A Totem with a leap of its own for the crossing: the clip, and the part of
## it (seconds) that's in the air (27 December, the new Blazehound: its strike
## is over by the time it springs, and it stands square, so it crossed the
## Circle stiff-legged like a toy being moved. Kit's pounce: the paws come up
## as it leaves the ground and reach for the landing as the blow lands, and
## the rest of the clip is its landing). The others cross as they did.
## By move, "" for the rest of its moves. `hop`: how much of the game's own hop
## is left under it (both together put its head out of the picture). `run`
## (Gary's yes, the same day: Inferno Rush to look different from Flame Fang):
## no leap at all, one full stride of its gallop, flat out along the ground,
## fire left burning behind its feet (_rush_fire), and `land`, the clip and
## the second it's played from as it arrives. (Kit's `dash` was tried: it's
## the pounce again, shorter.)
## The new creatures' own leap (31 December): made with its time in the air in
## the same place as the Blazehound's, so one line serves them all. No hop of
## the game's own under it: their leaps are high enough to need none.
const NEW_LEAP := {"": {"clip": "pounce", "from": 0.36, "to": 0.86, "hop": 0.0}}
const LEAP_CLIPS := {"blazehound": {
	"": {"clip": "pounce", "from": 0.36, "to": 0.86, "hop": 0.3},
	"Inferno Rush": {"clip": "run", "from": 0.0, "to": 0.56, "hop": 0.0, "run": true, "land": ["attack", 0.34]}},
	"ashen_drake": NEW_LEAP, "blightrat": NEW_LEAP, "bloomsprite": NEW_LEAP, "boulderox": NEW_LEAP,
	"brassback": NEW_LEAP, "burrowmole": NEW_LEAP, "deepmaw": NEW_LEAP, "elderbark": NEW_LEAP,
	"emberwisp": NEW_LEAP, "gilded_sentinel": NEW_LEAP, "hearth_salamander": NEW_LEAP, "ironhide": NEW_LEAP,
	"lantern_moth": NEW_LEAP, "mirewidow": NEW_LEAP, "mossling": NEW_LEAP, "pebblit": NEW_LEAP,
	"plague_asp": NEW_LEAP, "quarry_golem": NEW_LEAP, "riptide_serpent": NEW_LEAP, "shieldhound": NEW_LEAP,
	"somnowl": NEW_LEAP, "sparkkit": NEW_LEAP, "stormcaller": NEW_LEAP, "thornwarden": NEW_LEAP,
	"thought_eater": NEW_LEAP, "thunder_ram": NEW_LEAP, "voltlynx": NEW_LEAP}
## True while any Totem is away from its place on a lunge (the tests').
var lunging := 0

## The leap's own clip, from where its feet leave the ground, timed so they're
## about to land as the crossing ends.
func _leap_clip(s: Slot, leap: Dictionary, flight: float) -> void:
	if not is_instance_valid(s) or s.anim == null or leap.is_empty():
		return
	var pace := (float(leap.to) - float(leap.from)) / maxf(0.05, flight) / maxf(0.01, s.anim.speed_scale)
	s.anim.play(String(leap.clip), 0.08, pace)
	s.anim.seek(float(leap.from))


## The way a Totem crosses for this move ({} if it has none of its own).
static func leap_of(s: Slot, move: String) -> Dictionary:
	if s == null or s.anim == null or not LEAP_CLIPS.has(s.card_id):
		return {}
	var by: Dictionary = LEAP_CLIPS[s.card_id]
	var leap: Dictionary = by.get(move, by.get("", {}))
	return leap if not leap.is_empty() and s.anim.has_animation(String(leap.clip)) else {}


## Fire left where a rushing Totem's feet have been: tongues of flame up off
## the stone, mixed rather than added so they read on Ashford's bright green
## (DuelStrikeFX.flame_trail's reason), sparks in them, a scorch under them,
## and a light with every third (one with each washed the whole floor out).
const RUSH_FIRE_EVERY := 0.3   # metres
func _rush_fire(at: Vector3, col: Color, n: int) -> void:
	DuelStrikeFX.emit(self, at + Vector3(0, 0.1, 0), {"amount": 10, "life": 0.85, "speed": [0.3, 1.2], "dir": Vector3.UP, "spread": 20.0,
		"gravity": Vector3(0, 1.7, 0), "tex": "glow", "blend": "mix", "size": 0.62, "scale": [0.5, 1.0], "grow": "shrink",
		"cols": [Color(1.0, 0.66, 0.16, 1.0), Color(1.0, 0.3, 0.04, 0.95), Color(0.5, 0.06, 0.02, 0.6)], "explode": 0.8,
		"shape": "box", "box": Vector3(0.2, 0.04, 0.2)})
	DuelStrikeFX.emit(self, at + Vector3(0, 0.12, 0), {"amount": 4, "life": 0.5, "speed": [0.3, 0.9], "dir": Vector3.UP, "spread": 12.0,
		"gravity": Vector3(0, 1.2, 0), "tex": "glow", "size": 0.34, "bright": 1.5, "cols": [Color(1.0, 0.9, 0.5), col], "explode": 0.9,
		"shape": "sphere", "radius": 0.1})
	DuelStrikeFX.emit(self, at + Vector3(0, 0.25, 0), {"amount": 5, "life": 0.9, "speed": [0.8, 2.4], "dir": Vector3.UP, "spread": 40.0,
		"gravity": Vector3(0, 0.4, 0), "size": 0.07, "cols": [Color(1.0, 0.9, 0.55), col], "shape": "sphere", "radius": 0.2})
	DuelStrikeFX.floor_mark(self, at, col, 1.0, 1.8, true)
	if n % 3 == 0:
		flash_light(at + Vector3(0, 0.5, 0), col, 1.3, 0.7, 2.6)


func lunge(side: int, slot: int, to: Vector3, out_secs: float, back_secs: float, reach := 1.0, move := "") -> void:
	var s: Slot = slots[side][slot]
	var from := s.global_position
	var way := Vector3(to.x - from.x, 0.0, to.z - from.z)
	var dist := way.length()
	if dist < 0.6 or not is_inside_tree():
		return
	var dir := way / dist
	var go := maxf(0.3, dist - LUNGE_SHORT - s.creature_h * 0.28) * clampf(reach, 0.05, 1.0)
	var hop := LUNGE_HOP * clampf(go / 3.0, 0.25, 1.0) * (0.4 if s.fly else 1.0)
	# (31 December: only for a blow that crosses. A caster's lean into its blow
	# keeps the clip it's casting with: a leap here cut the Drake's breath off.)
	var leap := leap_of(s, move) if reach >= LEAP_REACH else {}
	hop *= float(leap.get("hop", 1.0))
	var rush := bool(leap.get("run", false))
	var pull := LUNGE_PULL * clampf(reach * 1.4, 0.4, 1.0)
	var fire_at := [-pull]   # (how far along the way it last left fire)
	if s.lunge_tw != null and s.lunge_tw.is_valid():
		s.lunge_tw.kill()
	else:
		lunging += 1
	# turned to it for the whole of it, and a moment after it's back
	face_at(side, slot, to, out_secs + LUNGE_STAY + back_secs + 0.3)
	var gather := out_secs * (1.0 - LUNGE_FLIGHT)
	var flight := out_secs * LUNGE_FLIGHT
	var tw := create_tween()
	s.lunge_tw = tw
	# back and down, gathering itself (25 November: from wherever it is, which
	# is its place unless the blow before this one still has it on its way
	# back: the second blow of a flurry, a blow on each Totem across in turn)
	var was := Vector3(s.lunge.x, 0.0, s.lunge.z)
	tw.tween_method(func(k: float) -> void:
		s.lunge = was.lerp(-dir * pull, k)
		s.lunge_pose = Vector2(1.0 + 0.1 * k, 1.0 - 0.16 * k), 0.0, 1.0, gather).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	# (in its own leap, if it has one: LEAP_CLIPS)
	tw.tween_callback(_leap_clip.bind(s, leap, flight))
	# and across, quickening, stretched along its leap
	tw.tween_method(func(k: float) -> void:
		s.lunge = (-dir * pull).lerp(dir * go, k) + Vector3(0.0, sin(k * PI) * hop, 0.0)
		var st := sin(k * PI)
		if rush:
			# (low and long along the ground, never up)
			s.lunge_pose = Vector2(1.0 + 0.1 * (1.0 - k), 1.0 - 0.16 * (1.0 - k) - 0.05 * st)
			var along := lerpf(-pull, go, k)
			while along - float(fire_at[0]) >= RUSH_FIRE_EVERY:
				fire_at[0] = float(fire_at[0]) + RUSH_FIRE_EVERY
				_rush_fire(from + dir * float(fire_at[0]), FLARE_SPARKS.get(s.card_id, rim_col(s.card_id)), roundi((float(fire_at[0]) + pull) / RUSH_FIRE_EVERY))
			return
		s.lunge_pose = Vector2(1.0 + 0.1 * (1.0 - k) - 0.08 * st, 1.0 - 0.16 * (1.0 - k) + 0.12 * st), 0.0, 1.0, flight).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	if not is_instance_valid(s):
		return
	if rush and s.anim != null and leap.has("land"):
		# (out of its stride and into the bite as it arrives, not still running)
		s.anim.play(String(leap.land[0]), 0.06)
		s.anim.seek(float(leap.land[1]))
	s.lunge = dir * go
	# it lands on the blow: squashed into it for a moment, then back
	var back := create_tween()
	s.lunge_tw = back
	back.tween_method(func(k: float) -> void:
		s.lunge_pose = Vector2(1.0 + 0.09 * sin(k * PI), 1.0 - 0.1 * sin(k * PI)), 0.0, 1.0, LUNGE_STAY)
	back.tween_method(func(k: float) -> void:
		s.lunge = (dir * go).lerp(Vector3.ZERO, k) + Vector3(0.0, sin(k * PI) * hop * 0.7, 0.0), 0.0, 1.0, back_secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	back.tween_callback(func() -> void:
		s.lunge = Vector3.ZERO
		s.lunge_pose = Vector2.ONE
		lunging = maxi(0, lunging - 1))


## Where a Totem is now on a lunge, from its place (m; zero at home).
func lunge_of(side: int, slot: int) -> Vector3:
	return (slots[side][slot] as Slot).lunge


## A condition or boon settling on a Totem (29 October: "buffs/debuffs: an
## aura ring"): a ring of its colour climbing the body for a boon, coming
## down round it and tightening for a condition.
func status_ring(foot: Vector3, col: Color, boon: bool) -> void:
	var r := DuelStrikeFX.ring_mesh(col, 1.0, 0.05)
	_fx_parent().add_child(r)
	var h := 2.0
	r.position = foot + Vector3(0, 0.15 if boon else h, 0)
	r.scale = Vector3.ONE * (1.1 if boon else 1.35)
	var mat := r.material_override as StandardMaterial3D
	var tw := r.create_tween()
	tw.tween_property(r, "position:y", foot.y + (h if boon else 0.2), 0.55).set_ease(Tween.EASE_OUT if boon else Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(r, "scale", Vector3.ONE * (0.55 if boon else 0.8), 0.55)
	tw.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.35).set_delay(0.3)
	tw.tween_callback(r.queue_free)
	DuelStrikeFX.emit(self, foot + Vector3(0, 0.6 if boon else 1.4, 0), {"amount": 18, "life": 0.8, "shape": "ring", "radius": 0.8,
		"speed": [0.4, 1.0], "dir": Vector3.UP if boon else Vector3.DOWN, "spread": 15.0, "gravity": Vector3.ZERO,
		"tex": "star", "size": 0.14, "cols": [Color.WHITE, col]})


# ====================================================== the crystal death ===

## A Totem knocked out turns to crystal and shatters (29 October, Gary: "When
## a card dies can we have the creature turn to dust or diamonds rather then
## just fall over"): it stops still; glass climbs it from its feet to its
## head; it cracks, the light inside showing; it bursts into diamonds that
## tumble and fade into drifting sparkling dust (DuelCrystal), and its card
## goes to light. Returns when the slot can be cleared (the dust drifts on a
## moment after). `cue` is told "crack" and "burst", for the screen's sounds
## and words. Works for a model and for a painted cut-out alike.
func crystal_death(side: int, slot: int, el: String, spd: float = 1.0, cue := Callable()) -> void:
	var s: Slot = slots[side][slot]
	if s.card_id == "" or s.card_id == "__veiled__":
		return
	spd = maxf(0.1, spd)
	var gem := DuelFXStyle.gem(el)
	var tint := Color(0.8, 0.93, 1.0).lerp(gem, 0.3)
	var foot := foot_world(side, slot)
	var hover := 0.35 if s.fly else 0.0
	var y0 := foot.y + 0.06 + hover
	var y1 := y0 + s.creature_h * 1.08
	s.dying = true
	s.crystal_tint = tint
	if s.anim != null:
		s.anim.pause()   # (caught as it was struck)
	var mat: ShaderMaterial = null
	if s.model != null:
		mat = DuelCrystal.overlay_material(tint, y0, y1)
	elif s.sprite.texture != null:
		mat = DuelCrystal.sprite_material(s.sprite.texture, tint, y0, y1)
		s.sprite.material_override = mat
	s.crystal_mat = mat
	# 1. the glass climbs it, frost spreading at its feet
	flash_light(foot + Vector3(0, 1.0, 0), tint, 3.0, 0.6 / spd, 5.0)
	DuelStrikeFX.emit(self, foot + Vector3(0, 0.08, 0), {"amount": 26, "life": 0.7 / spd, "shape": "ring", "radius": 0.7,
		"speed": [0.2, 0.6], "dir": Vector3.UP, "spread": 20.0, "gravity": Vector3.ZERO, "tex": "star", "size": 0.14,
		"cols": [Color.WHITE, tint]})
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void:
		s.crystal = v
		if mat != null:
			mat.set_shader_parameter("progress", v), 0.0, 1.0, 0.5 / spd).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	await tw.finished
	if not is_instance_valid(self):
		return
	# 2. it cracks, light showing through
	if cue.is_valid():
		cue.call("crack")
	var tw2 := create_tween()
	tw2.tween_method(func(v: float) -> void:
		s.crack = v
		if mat != null:
			mat.set_shader_parameter("crack", v), 0.0, 1.0, 0.3 / spd).set_ease(Tween.EASE_IN)
	DuelStrikeFX.emit(self, foot + Vector3(0, hover + s.creature_h * 0.5, 0), {"amount": 8, "life": 0.5, "speed": [0.3, 1.0],
		"shape": "sphere", "radius": s.creature_h * 0.3, "gravity": Vector3(0, -6.0, 0), "tex": "star", "size": 0.1, "cols": [Color.WHITE, tint]})
	await tw2.finished
	if not is_instance_valid(self):
		return
	# 3. it bursts into diamonds, and the stone under it splits (DuelCracks)
	s.shattered = true
	DuelCracks.split(s, DuelFX.light(el), spd)
	var centre := foot + Vector3(0, hover + s.creature_h * 0.48, 0)
	var half := Vector3(s.creature_h * 0.3, s.creature_h * 0.36, s.creature_h * 0.26)
	if spectral_side >= 0:
		# (4 December, the critic's fourth review, 3: in the White Sky's film
		# the knockout's white diamonds read as placeholder solids flying past
		# the lens. Out in the snow a Totem bursts as snow and thin light: a
		# soft cloud of powder and a scatter of fine slivers of light)
		_snow_burst(centre, half, tint, spd)
	else:
		DuelCrystal.shatter(self, centre, half, tint, gem, spd)
	flash_sprite(centre, tint, 2.4, 0.35)
	flash_light(centre, tint, 7.0, 0.5 / spd, 7.0)
	floor_wave(foot, tint, 3.6, 0.6)
	DuelStrikeFX.emit(self, centre, {"amount": 40, "life": 0.9, "speed": [2.0, 5.0], "gravity": Vector3(0, -2.0, 0), "damp": [1.5, 3.0],
		"tex": "star", "size": 0.2, "cols": [Color.WHITE, tint, gem]})
	cam_shake(10.0)
	if cue.is_valid():
		cue.call("burst")
	# 4. its card goes to light: up a little, turning, and gone into a spark
	if s.card.visible:
		var ct := s.card.create_tween().set_parallel(true)
		ct.tween_property(s.card, "position:y", 0.45, 0.45 / spd).set_delay(0.25 / spd).set_ease(Tween.EASE_OUT)
		ct.tween_property(s.card, "scale", Vector3.ONE * 0.04, 0.45 / spd).set_delay(0.3 / spd).set_ease(Tween.EASE_IN)
		ct.chain().tween_callback(func() -> void:
			if is_instance_valid(s):
				flash_sprite(s.global_position + Vector3(0, 0.45, 0), tint.lightened(0.5), 1.6, 0.3))
	await get_tree().create_timer(0.8 / spd).timeout


## A slot made ready for a new Totem after a knockout.
func _reset_death(s: Slot) -> void:
	s.dying = false
	s.shattered = false
	s.crystal = 0.0
	s.crack = 0.0
	s.crystal_mat = null
	s.sprite.material_override = null
	s.card.scale = Vector3.ONE
	s.card.position.y = 0.05
	if s.trail != null and is_instance_valid(s.trail):
		s.trail.queue_free()
	s.trail = null


## Draws, once, under the floor and out of sight, the shaders and particle
## materials the duel's new effects use (the crystal, the diamonds, shields,
## the particle looks), so the first knockout or blow of a kind doesn't stop
## to compile them; the models get their crystal sheen drawn once in
## warm_models. 29 October.
func warm_fx() -> void:
	if world == null:
		return
	var pit := Node3D.new()
	pit.name = "WarmFX"
	pit.position = Vector3(0, -3.0, 0)
	world.add_child(pit)
	var ball := SphereMesh.new()
	ball.radius = 0.05
	ball.height = 0.1
	for mat in [DuelCrystal.overlay_material(Color.WHITE, 0.0, 1.0), DuelCrystal.sprite_material(DuelFX.glow_tex(), Color.WHITE, 0.0, 1.0)]:
		var mi := MeshInstance3D.new()
		mi.mesh = ball
		mi.material_override = mat
		pit.add_child(mi)
	var dome := MeshInstance3D.new()
	dome.mesh = ball
	var sm := ShaderMaterial.new()
	sm.shader = DuelCrystal.shield_shader()
	dome.material_override = sm
	pit.add_child(dome)
	var sh := DuelCrystal.Shards3D.new()
	sh.setup(2, Vector3.ZERO, Vector3.ONE * 0.01, Color.WHITE, Color.WHITE, 0.0)
	sh.set_process(false)
	pit.add_child(sh)
	var quad := QuadMesh.new()
	quad.size = Vector2(0.05, 0.05)
	for tname in ["dot", "glow", "star", "leaf", "shard"]:
		for blend in ["add", "mix"]:
			for mode in ["face", "streak", "spin"]:
				var mi2 := MeshInstance3D.new()
				mi2.mesh = quad
				mi2.material_override = DuelStrikeFX.pmat(tname, blend, mode)
				pit.add_child(mi2)
	# (5 November) the drama's own: a scorch on the floor, a ring of light
	# standing up at an impact
	DuelStrikeFX.floor_mark(self, pit.position + Vector3(0, -0.5, 0), Color.WHITE, 0.05, 0.3, true)
	var ring := DuelStrikeFX.glow(pit, Color.WHITE, 0.05, 1.0, "ring")
	ring.position = Vector3(0, -0.5, 0)
	# (9 December) a hurt Totem's cracks in the stone and the chips of a
	# shattering (DuelCracks): neither was here, and on Gary's iPhone Bram's
	# duel caught at its first blows
	var crack_at := Node3D.new()
	crack_at.position = Vector3(0.3, -0.5, 0)
	pit.add_child(crack_at)
	DuelCracks.split(crack_at, Color.WHITE)
	# (22 December) a blow's flash, the one sprite drawn over everything:
	# its kind of sprite was first made at the first blow
	flash_sprite(pit.position + Vector3(-0.3, -0.5, 0), Color.WHITE, 0.05, 0.25)
	for i in 3:
		await get_tree().process_frame
	if is_instance_valid(pit):
		pit.queue_free()


## A model being warmed wears what its knockout will give it: each surface
## glossy and glowing, with the crystal sheen as a second pass.
static func _warm_crystal(inst: Node3D) -> void:
	var sheen := DuelCrystal.overlay_material(Color.WHITE, 0.0, 1.0)
	for mi in inst.find_children("*", "MeshInstance3D", true, false):
		var mesh := mi as MeshInstance3D
		if mesh.mesh == null:
			continue
		for i in mesh.mesh.get_surface_count():
			var src := mesh.get_active_material(i)
			if src is BaseMaterial3D:
				var ov: BaseMaterial3D = (src as BaseMaterial3D).duplicate()
				ov.emission_enabled = true
				ov.next_pass = sheen
				mesh.set_surface_override_material(i, ov)

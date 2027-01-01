class_name Figure3D
extends PaperDoll
## A character played by their 3D model (assets/models/characters/<model>.glb)
## instead of the painted cut-out. It answers the same calls as PaperDoll
## (walking, face, look_toward, set_marker), so the world and the cutscenes
## don't care which they've got, and adds the model's own clips:
##
##   fig.gait = "run"                 walking now runs
##   fig.talking = true               talks (hand gestures) while standing
##   await fig.act("lift")            plays a clip once, then back to standing
##   fig.hold("look_up")              plays a clip and stays in its last pose
##   fig.lie_down() / fig.get_up()    flat on the ground (under a cart, struck down)
##   fig.reach(l, r) / fig.let_go()   hands on things (a barrel, a card, a hand)
##   fig.sit(0.45) / fig.stand()      sat on a bench that high (talking, acting, all sitting)
##
## The models share one skeleton's bone names, every bone's rest square to
## the world, so a clip one of them lacks is borrowed from another. A
## borrowed clip is fitted to whoever borrows it: its hip height is scaled
## to theirs (Tilly is a child, so Bram's hips would lift her off the
## ground) and the tracks for bones they haven't got (Bram's apron, fingers
## Tam's and Nell's hands don't have: theirs are a thumb and the fingers as
## one) are dropped.
##
## The player (player_a, Gary's young man, since 17 October) carries his own
## motion-captured clips (idle, walk, run, sneak, cheer, wave, jump, sit,
## fight_stance, punch, punch_combo, kick, roundhouse, flying_kick,
## sword_swing, kata, hit_react, death, dance, roll, strafe_left) and the
## game's (talk, duel_idle, play_card, victory, defeat, fall, look_up, lift)
## fitted to his body by tools/rig_character.py. Corin, Tam, Tilly and Old
## Nell (since 18 October) are built the same way by tools/rig_villager.sh,
## each with their own clips and the game's. The game's clips are the first
## player model's, kept in clips/shared.glb, and Bram's lift.

const DIR := "res://assets/models/characters/"
## Model files that aren't named after who they play (Ned the fiddler's is
## Solhaven's gate warden wears the Sun Guard's; Ned, the fiddler, has his own
## since 26 October, ned.glb). The player's is player_<look>.glb for the look chosen
## in the mirror (model_file()). Everyone else's model is characters/<their
## id or look>.glb (hob, krell, dask, hunter), picked up the moment it exists.
## (The third child look, "child", the blonde cut-out that was Tilly's and
## Pip's and the third child's on the green, plays Gary's boy, child_b, so no
## cartoon child stands among the 3D ones: Tilly has her own model, and Pip
## will when his comes, pip.glb.)
const MODELS := {"player": "player_a", "gate_warden": "sun_guard", "child": "child_b",
	# Master Script v7 (24 October): the hero is Player A in every scene and
	# film, and Gary's other three looks play people instead: Player B is
	# Dask, Player C is Wren, Player D is Ironvault's hunters and enforcers
	# (until their own models come). Tilly is the brown-skinned girl he made
	# (child_c); her first, blonde model is a girl in the crowd ("girl").
	"dask": "player_b", "wren": "player_c", "hunter": "player_d",
	# Gary's second Ironvault enforcer (2 November), the woman in Ironvault
	# grey: one of the bailiffs at the Reckoning (h2) and one of the grey
	# coats pacing the green in the look back (g2); the rest are Player D
	"enforcer": "enforcer", "h2": "enforcer", "g2": "enforcer",
	"tilly": "child_c", "girl": "tilly"}
## Clips that repeat until something else is asked for.
const LOOPS := ["idle", "walk", "run", "sneak", "talk", "duel_idle", "cheer", "fight_stance", "dance"]
## Where to borrow a clip from when a model doesn't have it: the shared
## clips first (the first player model's), then Bram's, Corin's, and last
## the player's motion-captured ones (a punch, a roll...).
const DONORS := ["clips/shared", "bram", "corin", "player_a"]
## How fast each gait carries a grown-up, for matching the feet to the
## ground (m/s); shorter legs (Tilly's) take quicker steps.
const GAIT_SPEED := {"walk": 1.45, "run": 4.2}
## Models whose own walking clips go at their own pace (m/s, as
## tools/rig_character.py measured them), not GAIT_SPEED's. (Corin's own
## walk and run since 20 October, from his single-clip files; Hob's since 19
## October; looks B, C and D, Gary's Player B, C and D models, since 20
## October, built by tools/rig_player.sh.)
const OWN_GAIT := {
	# (26 November: his Smart Mesh body plays the same clips on hips 1.4 %
	# lower, so each stride is that much shorter)
	"player_a": {"walk": 1.69, "run": 4.27, "sneak": 0.86},
	"player_b": {"walk": 1.66, "run": 4.22, "sneak": 0.85},
	"player_c": {"walk": 1.62, "run": 4.10, "sneak": 0.83},
	"player_d": {"walk": 1.75, "run": 4.44, "sneak": 0.90},
	"corin": {"walk": 1.70, "run": 4.32},
	# (21 December: his Smart Mesh body's hips 0.9 % higher, its stride as much longer)
	"bram": {"walk": 1.70, "run": 4.34},
	"hob": {"walk": 1.85, "run": 4.70, "sneak": 0.95},
	# Ned walks and runs on the player's clips, fitted to his height
	"ned": {"walk": 1.67, "run": 4.23, "sneak": 0.85},
	"tam": {"walk": 1.63, "run": 4.12},
	# Kaethis, the Hand Before (8 November, Gary's Tripo3D model of Bram's god,
	# rigged like Warden Hale; 2.30 m tall, so its long strides)
	"kaethis": {"walk": 2.42, "run": 6.14, "sneak": 1.24},
	"tilly": {"walk": 1.00, "run": 2.54},
	"nell": {"walk": 1.11, "run": 2.81},
	# the crowd's looks (22 October: the farmer and the trader on Player B's
	# clips, the merchant on Tam's 34-joint library)
	"farmer": {"walk": 1.70, "run": 4.30, "sneak": 0.87},
	"merchant": {"walk": 1.43, "run": 3.63, "sneak": 0.92},
	"trader": {"walk": 1.77, "run": 4.48, "sneak": 0.90},
	# the elder and the two children (23 October, Gary's New Characters 04,
	# 05 and 06 on the player's clips; the children's short legs take the
	# same steps at a child's pace)
	"elder": {"walk": 1.66, "run": 4.20},
	"child_b": {"walk": 1.15, "run": 2.90},
	"child_c": {"walk": 0.70, "run": 1.77},
	# Gary's 27 October three: Corin's mam, Huntmaster Krell and the refugee
	# woman (the travel-worn woman), each on her own 21 clips
	"corin_mam": {"walk": 1.70, "run": 4.30},
	"krell": {"walk": 1.56, "run": 3.95},
	"refugee": {"walk": 1.58, "run": 4.00},
	# Gary's 2 November three: Warden Hale, the Sun Guard and Ironvault's
	# second enforcer (her clips Hale's, fitted to her)
	"hale": {"walk": 2.12, "run": 5.37, "sneak": 1.08},
	# (30 December: his Smart Mesh body's legs are 6 % longer, his stride as much)
	"sun_guard": {"walk": 2.04, "run": 5.17, "sneak": 1.07},
	"enforcer": {"walk": 1.96, "run": 4.98},
	# The Night of the White Sky (4 November): Bram in his heavy coat,
	# twenty years ago, and the faceless hunter (WhiteSky.Hunter plays its
	# idle itself; the gait is for completeness), Gary's Tripo3D models on
	# the 22 library clips, cut as Hale's were
	# (his walk is the taproom Bram's since 6 November, OWN_CLIPS: 1.69 m/s
	# on Bram, scaled to the coat model's longer legs)
	"bram_coat": {"walk": 1.76, "run": 4.10, "sneak": 0.83},
	"shard_hunter": {"walk": 2.41, "run": 6.10, "sneak": 1.23},
	# Tobin, Ysa's son at the Golden Gate (5 November), a boy of nine on his
	# own 22 library clips
	"tobin": {"walk": 1.28, "run": 3.24, "sneak": 0.65},
	# Ysa, his mother (12 November), Gary's Tripo3D model on its 22 library
	# clips, rigged as Hale's (tools/rig_villager.sh ysa)
	"ysa": {"walk": 1.65, "run": 4.18, "sneak": 0.84},
}
## Clips a model takes from another in place of its own (6 November, Gary:
## "Bram still walks very weird at start of game": the coat model's library
## walk put each foot down on the line of the other, the left arm swinging
## wide, and its feet slid a third of the pace; the taproom Bram's own walk,
## the same man, fits it: tests/gait_probe.gd).
const OWN_CLIPS := {"bram_coat": {"walk": "bram"}}
## A grown-up's hip height (m), the measure for the above.
const ADULT_HIPS := 0.884
const TURN_RATE := 9.0
## How long a turn takes to settle (s), and off for the tests' before.
const TURN_SECS := 0.17
static var ease_turns := true
var _yaw_v := 0.0
var _yaw_was := 0.0
const MAX_TURN := 10.0     # rad/s at most (a half turn in a third of a second)
const MAX_TURN_SAT := 5.0   # (and sat down, half as quick: Bram spun on his stool. 28 December)
## Clips that can't be done sitting down: asking for one stands them up.
const STANDING_ONLY := ["walk", "run", "sneak", "strafe_left", "jump", "sit", "fall", "death", "roll", "flying_kick", "lift"]
## The bones sitting takes over from a clip (the rest go on as the clip has them).
const SIT_BONES := ["Hips", "LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase"]
## How far a grown-up's hip joints sit above the seat (m).
const SEAT_PAD := 0.1
## Astride a horse (ride()): which way each thigh and shin goes from the hip
## and the knee, on their left side (x out to that side, y down, z ahead;
## the right side mirrors it): thighs out over a broad back and forward,
## shins down its flanks, a little back.
const ASTRIDE_THIGH := Vector3(0.46, 0.7, 0.55)
const ASTRIDE_SHIN := Vector3(0.14, 0.97, -0.1)
## Lying on a bed (lie_on): how far the body tips up from flat at the head
## end, onto the pillow, and how far the feet drop from standing square.
const LIE_HEAD_UP := deg_to_rad(13.0)
const LIE_FOOT_DROP := deg_to_rad(55.0)
## Sat up in bed with the legs out (sit_long): how far up the thighs slope to
## the knees (the shins come back down a touch more, the heels on the
## mattress), and how far the feet loll from square to the shins. (12
## November: the knees were 0.1 up and sank 3 cm into the mattress, which is
## higher towards the foot than in the dip the hips sit in.)
const LONG_KNEE := 0.24
const LONG_FOOT_DROP := deg_to_rad(22.0)

var model: Node3D
var anim: AnimationPlayer
var _model_name := ""     # the file it's played by (player_a for the player)
var gait := "walk"
var talking := false
## Metres a second the character is being moved at (cutscenes set it so the
## walk cycle keeps pace; 0 = the clip's own pace).
var pace := 0.0
## The height of the seat they're sitting on (m), -1 standing: sit(), stand().
var seat := -1.0
var _seat_at := Vector3.ZERO   # where they sat down
var _seat_settle := 0
## How they sit: "" on a seat's edge with the feet down (a bench), "long"
## with the legs out along it (sat up in bed), "lying" flat on their back,
## "astride" on a horse (ride()).
var _seat_pose := ""
## Footsteps (12 November, Gary: "Do the footsteps"). A figure walking,
## running or sneaking is heard each time a foot comes down: the feet's own
## bones are watched (_footfalls), so the sound lands with the picture
## whatever the model, the clip or the pace. What the ground is made of comes
## from `step_on` when it's set ("snow" for Bram in his memory; "none" for a
## figure never to be heard), else from the world it stands in (the nearest
## node above it with a surface_at(): World). Sfx.step plays it, quieter the
## further off it is, and quieter for anyone but the player (STEP_OTHERS_DB).
signal footfall(side: String, surface: String)
const GROUP := "figures"
var step_on := ""
const STEP_OTHERS_DB := -5.0
const STEP_GAITS := ["walk", "run", "sneak"]
const STEP_LIFT := 0.06    # a foot this far (m, on a grown-up) above where it rests is up...
const STEP_DOWN := 0.025   # ...and within this of it again is down: a footfall
const STEP_GAP := 0.13     # no two footfalls of one figure closer than this (s)
const STEP_EASE := 0.03    # where a foot rests is found afresh this fast (m/s), for a new clip or a slope
var _step_bones: Array = []      # [left, right] bones; [-2, -2] for a model with no feet to follow
var _step_up := [false, false]
var _step_rest := [INF, INF]     # each foot's lowest height in the walk (m above the figure's ground)
var _step_wait := 0.0
var _clip := ""          # what's playing
var _action := ""        # a one-shot or held clip, over the walk/idle choice
var _held := false
var _yaw := 0.0
var _want_yaw := 0.0
var _turned := false
var _lying := 0.0        # 0 standing .. 1 flat on the ground
var _lie_target := 0.0
var _lie_yaw := 0.0
var _pivot: Node3D
var _hand_glow: Node3D
var _skel: Skeleton3D
var _hips := ADULT_HIPS  # their hip height standing (m)
var _top := 1.6          # their head bone standing (m), for the marker over it
var _shoulder := 1.4     # their shoulder joints' height standing (m)
var _arm := 0.5          # shoulder to wrist, the arm straight (m)
var _ik := {}            # "left"/"right": the TwoBoneIK3D holding that hand
var _pose_n := 0
var _look_at: Figure3D = null   # who they're turning their head to (look_round())
var _look_point := Vector3.ZERO
var _look_w := 0.0               # how far into the turn (0..1, eased)
var _look_scan := 0.0
var _look_on := false            # there's something to look at now
var _look_keep := 0.0            # how much longer it rests on _look_at with nobody talking (s)
var _glance_t := 0.0             # till their next glance about, standing idle (s)
var _look_talk := false          # _look_at is someone in their talk (not the hero passing)
var _body_turn := 0.0            # how far their body is turned to whoever they're talking with (rad)
var _body_turn_v := 0.0
var _glance_left := 0.0          # how much longer this one holds (s)
var _glance_point = null         # where it goes: a Vector3, or a Figure3D's face
var _head_yaw := 0.0             # the head's turn as drawn (eased: LOOK_SMOOTH)
var _head_pitch := 0.0
var _head_yaw_v := 0.0
var _head_pitch_v := 0.0
## A point a scene has them look at with the head alone (eyes_on()), or null.
var _eyes_on = null

static var _donor_cache := {}

## Whether the characters who have a model use it. Bram, Corin and the
## player became 3D on 15 October, Tam and Tilly on 16 October, Old Nell on
## 18 October (when Corin, Tam and Tilly got Gary's new models too); the
## rest (Hob, Ned, the crowd, Krell and her hunters) stay cut-outs until
## their models exist. false puts everyone back to cut-outs.
const USE_MODELS := true


## The figure for a look: its 3D model when there is one, the cut-out otherwise.
static func make(look: String, id := "") -> PaperDoll:
	var k := model_key(look, id) if USE_MODELS else ""
	# (18 December, the evening review's 8, Gary's "4 yes": from That Day's
	# cellar on, Bram wears the coat he came down off the Shards in, the
	# crowns memory's, his apron left on the peg)
	if k == "bram" and bram_in_coat() and has_model("bram_coat"):
		var b := Figure3D.new().setup("bram_coat")
		b.set_meta("is_bram", true)
		# (18 December, Gary's "make the coat without the snow": the White
		# Sky's snow is painted on its shoulders; from That Day on, dry)
		b.set_meta("dry_coat", true)
		return b
	if k != "":
		return Figure3D.new().setup(k)
	return PaperDoll.new().setup(look)


## True once Bram has put his old coat on (That Day, the cellar), and in any
## scene after the Prologue's night started on its own (a test, a part).
static func bram_in_coat() -> bool:
	if Game.flag("bram_in_coat") or Game.flag("pro_tunnel_done"):
		return true
	if String(Game.flag("pro_part", "")) in ["reckoning", "look_back"] and Game.flag("ash_marked"):
		return true
	return Game.area != "" and Game.area != "ashford" and Game.flag("ash_marked")


## A model with its own normal map beside it (<model>_normal.png: the fine
## shape Gary's model was made with, its nostrils, eyelids and folds) wears
## it through assets/shaders/character_nm.gdshader in place of the model's
## StandardMaterial3D (its colour and metal-roughness textures kept). The
## shader works out the normal map's frame per pixel: on the Compatibility
## renderer (the phone link) a rigged model's tangents come out of Godot's
## skinning mangled, and StandardMaterial3D's normal map lit him in patches
## (29 October: Player A's head as Gary made it).
static var _nm_mats := {}


## Bram's coat without the White Sky's snow on its shoulders (Gary, 18
## December: "make the coat without the snow"): a copy of its atlas with the
## flecks on the coat's own patches filled from the fabric round them, its
## hair and beard left as they are (tools/coat_dry.py). Read straight from
## the file until the editor's imported it.
## (19 December, the night check's G4: its roughness and normal maps dried
## too, DRY_COAT_MR and DRY_COAT_NORMAL: with the colour alone dry, the
## shoulders still shone and stood up in lumps where the snow had been.)
const DRY_COAT := DIR + "bram_coat_atlas_dry.png"
const DRY_COAT_MR := DIR + "bram_coat_mr_dry.png"
const DRY_COAT_NORMAL := DIR + "bram_coat_normal_dry.png"
static var _dry_texs := {}
static var _dry_mats := {}

static func dry_coat_tex(path := DRY_COAT) -> Texture2D:
	if _dry_texs.has(path):
		return _dry_texs[path]
	var t: Texture2D = null
	if ResourceLoader.exists(path):
		t = load(path) as Texture2D
	elif FileAccess.file_exists(path):
		var img := Image.load_from_file(path)
		if img != null:
			img.generate_mipmaps()
			t = ImageTexture.create_from_image(img)
	_dry_texs[path] = t
	return t


func _dry_coat() -> void:
	var tex := dry_coat_tex()
	if tex == null:
		return
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for si in mi.mesh.get_surface_count():
			var src := mi.get_active_material(si)
			var key := src.get_instance_id() if src != null else 0
			if not _dry_mats.has(key):
				var m: Material = null
				if src is StandardMaterial3D:
					var alb := (src as StandardMaterial3D).albedo_texture
					if alb != null and alb.resource_path.get_file() == "bram_coat_atlas.png":
						m = src.duplicate()
						(m as StandardMaterial3D).albedo_texture = tex
						var smr := dry_coat_tex(DRY_COAT_MR)
						if smr != null and (m as StandardMaterial3D).roughness_texture != null:
							(m as StandardMaterial3D).roughness_texture = smr
				elif src is ShaderMaterial:
					var at = (src as ShaderMaterial).get_shader_parameter("albedo_tex")
					if at is Texture2D and (at as Texture2D).resource_path.get_file() == "bram_coat_atlas.png":
						m = src.duplicate()
						(m as ShaderMaterial).set_shader_parameter("albedo_tex", tex)
						var mr := dry_coat_tex(DRY_COAT_MR)
						if mr != null and (m as ShaderMaterial).get_shader_parameter("mr_tex") != null:
							(m as ShaderMaterial).set_shader_parameter("mr_tex", mr)
						var nm := dry_coat_tex(DRY_COAT_NORMAL)
						if nm != null and (m as ShaderMaterial).get_shader_parameter("normal_tex") != null:
							(m as ShaderMaterial).set_shader_parameter("normal_tex", nm)
				_dry_mats[key] = m
			if _dry_mats[key] != null:
				mi.set_surface_override_material(si, _dry_mats[key])


static func dress_normal_map(m: Node3D, model_name: String) -> void:
	var npath := DIR + model_name + "_normal.png"
	if not ResourceLoader.exists(npath):
		return
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		for si in mi.mesh.get_surface_count():
			var src := mi.get_active_material(si)
			if not (src is StandardMaterial3D):
				continue
			# (18 November: only what's painted from the model's own atlas, as
			# its normal map is laid out; Corin's mended patch has a picture
			# of its own)
			var alb := (src as StandardMaterial3D).albedo_texture
			if alb != null and alb.resource_path.get_file().begins_with(model_name + "_") \
					and not alb.resource_path.get_file().begins_with(model_name + "_atlas"):
				continue
			var key := "%s:%d" % [model_name, src.get_instance_id()]
			if not _nm_mats.has(key):
				var std := src as StandardMaterial3D
				var sm := ShaderMaterial.new()
				sm.shader = load("res://assets/shaders/character_nm.gdshader")
				sm.set_shader_parameter("albedo_tex", std.albedo_texture)
				sm.set_shader_parameter("mr_tex", std.roughness_texture if std.roughness_texture != null else std.metallic_texture)
				sm.set_shader_parameter("normal_tex", load(npath))
				sm.set_shader_parameter("metallic_k", std.metallic)
				sm.set_shader_parameter("roughness_k", std.roughness)
				_nm_mats[key] = sm
			mi.set_surface_override_material(si, _nm_mats[key])


## The model file (without .glb) that plays a look or id. The player's is
## Player A (Master Script v7: one hero, so the films can be made round him;
## DollArt.player_look() says "a" whatever an older save's "look" flag holds).
static func model_file(look: String) -> String:
	if look == "player":
		var l := "player_" + DollArt.player_look()
		if ResourceLoader.exists(DIR + l + ".glb"):
			return l
		return "player_a"
	return String(MODELS.get(look, look))


## True when this look has a 3D model to play it.
static func has_model(look: String) -> bool:
	return ResourceLoader.exists(DIR + model_file(look) + ".glb")


## Which model plays someone: their own (by id: "tam", "krell", "dask"), else
## their look's ("hunter"), else "" for the cut-out.
static func model_key(look: String, id := "") -> String:
	for k in [id, look]:
		if String(k) != "" and has_model(String(k)):
			return String(k)
	return ""


## Where on the back of his hand Bram's mark is: this far on from its middle
## towards his fingers (m on a grown man: less than nothing, towards his wrist).
const BRAM_MARK_ALONG := -0.03

func _ready() -> void:
	add_to_group(GROUP)   # (found by what goes round every figure in a place: Breath)
	_pivot = Node3D.new()
	_pivot.name = "Pivot"
	add_child(_pivot)
	_model_name = model_file(char_id)
	var path := DIR + _model_name + ".glb"
	model = (load(path) as PackedScene).instantiate()
	dress_normal_map(model, _model_name)
	if has_meta("dry_coat"):
		_dry_coat()
	_pivot.add_child(model)
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		# skinned meshes move a long way from their rest bounds when they lie down
		mi.extra_cull_margin = 2.0
	# how tall they stand: the walk's pace, the marker over their head and
	# their shadow go by it (Tilly is a head shorter than anyone)
	_skel = model.find_child("Skeleton3D", true, false) as Skeleton3D
	if _skel != null:
		var hb := _skel.find_bone("Hips")
		if hb >= 0:
			_hips = _skel.get_bone_rest(hb).origin.y
		var hd := _skel.find_bone("Head")
		if hd >= 0:
			_top = _skel.get_bone_global_rest(hd).origin.y
		var sa := _skel.find_bone("LeftArm")
		var fa := _skel.find_bone("LeftForeArm")
		var ha := _skel.find_bone("LeftHand")
		if sa >= 0 and fa >= 0 and ha >= 0:
			var a := _skel.get_bone_global_rest(sa).origin
			var e := _skel.get_bone_global_rest(fa).origin
			_shoulder = a.y
			_arm = a.distance_to(e) + e.distance_to(_skel.get_bone_global_rest(ha).origin)
	anim = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim != null:
		# bones a clip doesn't move go back to standing: without this, a
		# borrowed clip that moves a bone the model's own clips never do
		# (the fall's drop to the ground) leaves it there for good
		anim.deterministic = true
		for c: String in OWN_CLIPS.get(_model_name, {}):
			var d := _donor_clip(String(OWN_CLIPS[_model_name][c]), c)
			if not d.is_empty() and anim.has_animation_library(""):
				var a := (d.clip as Animation).duplicate(true)
				_fit(a, float(d.hips))
				var lib := anim.get_animation_library("")
				if lib.has_animation(c):
					lib.remove_animation(c)
				lib.add_animation(c, a)
		for c in LOOPS:
			if anim.has_animation(c):
				anim.get_animation(c).loop_mode = Animation.LOOP_LINEAR
		_play("idle", 0.0)
		anim.seek(randf() * 1.5, true)   # nobody breathes in step
	_add_posture()
	_add_hand_ease()
	_add_shift()
	_add_head_turn()
	# a soft round shadow, as the cut-outs have, to sit them on the grass
	_shadow = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.9, 0.9) * clampf(_hips / ADULT_HIPS, 0.6, 1.2)
	_shadow.mesh = q
	_shadow.rotation_degrees.x = -90
	_shadow.position.y = 0.03
	_shadow.material_override = _get_shadow_mat()
	_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_shadow)
	_marker = Sprite3D.new()
	_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_marker.shaded = false
	_marker.no_depth_test = true
	_marker.render_priority = 10
	_marker.pixel_size = 0.0045
	_marker.position.y = _marker_y()
	_marker.visible = false
	add_child(_marker)
	# (30 November: the mark where Bram's name was taken on the Night of the
	# White Sky, on the back of his right hand ever since: NameSign. His
	# sleeves are rolled to the elbow, so it's there to be seen by anyone who
	# looks at his hands.)
	if _model_name == "bram":
		NameSign.mark(self, "right", 0.0, BRAM_MARK_ALONG)
	elif has_meta("is_bram"):
		NameSign.mark(self, "right")   # (in his old coat: as the crowns memory marks it)
	# (21 December) the player's card case, once Bram has given them cards
	if char_id == "player" and wears_case():
		wear_case()
	# (26 December) and his collar, if he's done it up that morning
	if char_id == "player":
		CollarUp.dress(self)


## Where the marker floats: a hand's breadth over their head.
func _marker_y() -> float:
	var y := _top + 0.55
	if seat >= 0.0:
		y -= maxf(0.0, _hips - seat - SEAT_PAD * stature())
	return y


func _apply_texture() -> void:
	pass


## Turns (smoothly) to face along a world direction. The camera doesn't
## matter for a model, but the call matches the cut-out's.
func face(dir: Vector3, _cam: Camera3D) -> void:
	dir.y = 0.0
	if dir.length() < 0.01:
		return
	_want_yaw = atan2(dir.x, dir.z)
	if not _turned:
		_turned = true
		_yaw = _want_yaw


func look_toward(point: Vector3, cam: Camera3D) -> void:
	face(point - global_position, cam)


## Faces a direction at once, with no turn.
func snap_face(dir: Vector3) -> void:
	face(dir, null)
	_yaw = _want_yaw
	_pivot.rotation.y = _yaw


## The way the character is facing, flat on the ground.
func facing() -> Vector3:
	return Vector3(sin(_yaw), 0.0, cos(_yaw))


## Plays `clip` once and waits for it, then goes back to standing (or walking).
## `from`/`to` play part of it (fractions of its length).
func act(clip: String, speed := 1.0, blend := 0.2) -> void:
	if not _ensure(clip):
		return
	clip = _sat(clip)
	_action = clip
	_held = false
	_play(clip, blend, speed)
	var a := anim.get_animation(clip)
	await get_tree().create_timer(maxf(0.05, a.length / maxf(speed, 0.01) - blend * 0.5), false).timeout
	if _action == clip and not _held:
		_action = ""


## Plays `clip` and stays in its final pose until release().
func hold(clip: String, speed := 1.0, blend := 0.25) -> void:
	if not _ensure(clip):
		return
	clip = _sat(clip)
	_action = clip
	_held = true
	_play(clip, blend, speed)


## Holds a clip at one moment (fraction 0..1 of its length), easing into it
## over `blend` seconds. (It plays up to that moment and stops there: a
## paused player never finishes blending, so the old pose would stay.)
func pose(clip: String, at: float, blend := 0.2) -> void:
	if not _ensure(clip):
		return
	clip = _sat(clip)
	_action = clip
	_held = true
	_pose_n += 1
	var n := _pose_n
	var t := anim.get_animation(clip).length * clampf(at, 0.0, 1.0)
	_play(clip, blend)
	if settle and blend > 0.0 and _skel != null:
		# (29 December: straight to it and stopped there, the body let into it by
		# Settle. Played up to it, he came to a dead stop as it was reached: the
		# crate set down, 3.4 m/s at the head and then nothing)
		anim.seek(t, true)
		anim.pause()
		await get_tree().create_timer(blend, false).timeout
		return
	anim.seek(maxf(0.0, t - blend), true)
	await get_tree().create_timer(blend, false).timeout
	if n == _pose_n and _action == clip and anim.current_animation == clip:
		anim.pause()
		anim.seek(t, true)


## Carries on with a clip held by pose() from `from` (a fraction of its
## length) to its end, then back to standing; returns when it's done (a fall
## held down while someone's pinned, then its own getting up).
func resume(from := -1.0, speed := 1.0) -> void:
	if anim == null or _action == "" or not anim.has_animation(_action):
		return
	var clip := _action
	_pose_n += 1   # (a pose() still easing in mustn't pause it again)
	var a := anim.get_animation(clip)
	anim.speed_scale = speed
	anim.play(clip)
	if from >= 0.0:
		anim.seek(a.length * clampf(from, 0.0, 1.0), true)
	var left := (a.length - anim.current_animation_position) / maxf(speed, 0.01)
	await get_tree().create_timer(maxf(0.05, left - 0.25), false).timeout
	if _action == clip:
		release(0.3)


## Plays `clip` once through to its end and holds its last pose, with its
## root motion taken off the body and given to them as a whole: the Hips'
## travel along the ground moves the node they stand in, and the way the
## Hips turn about the upright turns them, so when the clip lets go they're
## standing where and the way it ended instead of snapping back to the spot.
## `mirror` plays it left for right (getting out of a bed on the other side).
## `extra` (seconds into the clip -> a world offset) moves them besides: up
## onto a bed higher than the one the clip was made on, along it to the edge.
## Made for Hob's get_out_of_bed on Player A (27 October, Gary: getting out
## of bed looked weird, with the pose-built rise).
func play_rooted(clip: String, mirror := false, speed := 1.0, extra := Callable(), blend := 0.3, from := 0.0) -> void:
	if not _ensure(clip):
		return
	var nm := "rooted_%s%s" % [clip, "_m" if mirror else ""]
	if not anim.has_animation(nm):
		var a := (anim.get_animation(clip) as Animation).duplicate(true) as Animation
		a.loop_mode = Animation.LOOP_NONE
		if mirror:
			for t in a.get_track_count():
				var p := a.track_get_path(t)
				var bone := String(p.get_concatenated_subnames())
				if bone == "":
					continue
				var other := bone
				if bone.begins_with("Left"):
					other = "Right" + bone.trim_prefix("Left")
				elif bone.begins_with("Right"):
					other = "Left" + bone.trim_prefix("Right")
				a.track_set_path(t, NodePath(String(p.get_concatenated_names()) + ":" + other))
				for k in a.track_get_key_count(t):
					match a.track_get_type(t):
						Animation.TYPE_ROTATION_3D:
							var q: Quaternion = a.track_get_key_value(t, k)
							a.track_set_key_value(t, k, Quaternion(q.x, -q.y, -q.z, q.w))
						Animation.TYPE_POSITION_3D:
							var v: Vector3 = a.track_get_key_value(t, k)
							a.track_set_key_value(t, k, Vector3(-v.x, v.y, v.z))
		# the Hips' ground travel and turn, into lists, and out of the clip
		var rt := PackedFloat32Array()
		var rd := PackedVector3Array()
		var yt := PackedFloat32Array()
		var yv := PackedFloat32Array()
		for t in a.get_track_count():
			if String(a.track_get_path(t).get_concatenated_subnames()) != "Hips":
				continue
			match a.track_get_type(t):
				Animation.TYPE_POSITION_3D:
					var v0: Vector3 = a.track_get_key_value(t, 0)
					for k in a.track_get_key_count(t):
						var v: Vector3 = a.track_get_key_value(t, k)
						rt.append(a.track_get_key_time(t, k))
						rd.append(Vector3(v.x - v0.x, 0.0, v.z - v0.z))
						a.track_set_key_value(t, k, Vector3(v0.x, v.y, v0.z))
				Animation.TYPE_ROTATION_3D:
					var last := 0.0
					for k in a.track_get_key_count(t):
						var q: Quaternion = a.track_get_key_value(t, k)
						# the turn about the upright, read off the line across the
						# hips (level whether they lie, sit or stand)
						var side := q * Vector3.RIGHT
						var th := atan2(-side.z, side.x)
						th = last + wrapf(th - last, -PI, PI)   # (no jumps of a whole turn)
						last = th
						yt.append(a.track_get_key_time(t, k))
						yv.append(th)
						a.track_set_key_value(t, k, Quaternion(Vector3.UP, -th) * q)
		a.set_meta("root_t", rt)
		a.set_meta("root_d", rd)
		a.set_meta("yaw_t", yt)
		a.set_meta("yaw_v", yv)
		if not anim.has_animation_library(""):
			anim.add_animation_library("", AnimationLibrary.new())
		anim.get_animation_library("").add_animation(nm, a)
	seat = -1.0
	_seat_pose = ""
	_action = nm
	_held = true
	var an := anim.get_animation(nm)
	var mover: Node3D = get_parent() as Node3D if get_parent() is Node3D else self
	var start := mover.global_position
	var yaw0 := _yaw
	var rt: PackedFloat32Array = an.get_meta("root_t")
	var rd: PackedVector3Array = an.get_meta("root_d")
	var yt: PackedFloat32Array = an.get_meta("yaw_t")
	var yv: PackedFloat32Array = an.get_meta("yaw_v")
	var at := func(t: float) -> void:
		var d := Vector3.ZERO
		if rt.size() > 0:
			var i := clampi(rt.bsearch(t), 1, maxi(1, rt.size() - 1))
			var u := clampf((t - rt[i - 1]) / maxf(rt[i] - rt[i - 1], 0.0001), 0.0, 1.0) if rt.size() > 1 else 0.0
			d = rd[i - 1].lerp(rd[mini(i, rd.size() - 1)], u)
		var th := 0.0
		if yt.size() > 0:
			var j := clampi(yt.bsearch(t), 1, maxi(1, yt.size() - 1))
			var w := clampf((t - yt[j - 1]) / maxf(yt[j] - yt[j - 1], 0.0001), 0.0, 1.0) if yt.size() > 1 else 0.0
			th = lerpf(yv[j - 1], yv[mini(j, yv.size() - 1)], w)
		_yaw = yaw0 + th
		_want_yaw = _yaw
		var off := Basis(Vector3.UP, yaw0) * d
		if extra.is_valid():
			off += extra.call(t)
		mover.global_position = start + off
	_play(nm, blend, speed)
	if from > 0.0:
		anim.seek(from)
	# (drawn from this frame, not the next: for one he was stood bolt upright
	# through his bed. The bot's glitch watch, 28 December)
	anim.advance(0.0)
	var t := from
	while _action == nm and anim.current_animation == nm and t < an.length - 0.001:
		at.call(t)
		await get_tree().process_frame
		if anim.current_animation == nm:
			t = anim.current_animation_position
	if _action == nm:
		at.call(an.length)


## How a model carries itself, put right over every clip (degrees about each
## bone's own axes, before the hands are placed: Posture, a modifier first in
## the skeleton's list). (1 November, Gary: "Player A looks a bit hunched
## over, though the face looks much better": the clips were made for the
## AssetFurnace bodies and round his back, his chest sunk and his head
## pushed forward; his upper back straightens, the shoulders go back and the
## neck comes up a little, the face kept level, head_level's -11 still in
## the clips.)
## (5 November, Gary, of the Night of the White Sky: "Bram looks hunched
## over. Have him stand up straight": Bram in his coat walked with his back
## rounded from the hips up, the chest sunk and the head carried a hand's
## width ahead of his body. His back is drawn up straight through the three
## spine bones, the neck comes up and back, the face kept level, the
## shoulders back; tests/stance_peek.gd shows a model against a plumb line.)
## (6 November, Gary: "Bram still walks very weird": that went too far: his
## back leant 7 degrees behind upright as he walked and his face was turned
## 14 degrees up at the sky. Now the lower back comes a little forward over
## the hips, as a man walks into the wind, the upper back upright, the head
## drawn back over the shoulders with the face level, and the arms (the
## coat model holds them out from his sides, the left most) brought in to
## hang: walking he leans 3 degrees forward, the face 5 down, the arms 17 to
## 19 degrees out as the taproom Bram's are. tests/gait_probe.gd measures it.)
## (27 November: his Smart Mesh body, Tripo's own rig. The back and head
## stand as they were, upright over his feet (tests/stance_peek.gd); the
## arms are his own: the idle's hung his right hand 7 degrees off his side,
## into the flare of his coat at the hip, so it went in through the wool.
## Both now hang 16 degrees out standing, 15 and 21 walking, and come a
## little forward.)
## (29 November, Gary: "Player a seems to have a humped back". His Smart Mesh
## body of 26 November kept the 1 November turns, made for the AssetFurnace
## body, and nothing was looked at again: the game's idle, carried across to
## the new rig, rolls his upper back 17 degrees forward (Spine2), his
## shoulders 25 (his shoulder blades swung out behind him) and leans the
## lower back 5 and 7 back, so he stood belly out with a hump between his
## shoulders, the walk the same (13 and 24). Measured off the clips against
## his rest pose; now his upper back is drawn up nearly straight, the lower
## back over his hips, the shoulders rolled back 16 (and the arms turned
## forward by as much at the shoulder, so they hang where they did), the
## face kept level: tests/stance_peek.gd -- <dir> player_a.)
## (Until 29 November: Spine2 -2, Neck -7, Head 6, the shoulders (0, +-6, +-5).)
const POSTURE := {"player_a": {"Spine": Vector3(3, 0, 0), "Spine1": Vector3(4, 0, 0), "Spine2": Vector3(-13, 0, 0),
	"Neck": Vector3(-2, 0, 0), "Head": Vector3(8, 0, 0),
	"LeftShoulder": Vector3(-16, 0, 0), "RightShoulder": Vector3(-16, 0, 0), "LeftArm": Vector3(16, 0, 0), "RightArm": Vector3(16, 0, 0)},
	"bram_coat": {"Spine": Vector3(6, 0, 0), "Spine1": Vector3(2, 0, 0), "Neck": Vector3(-8, 0, 0), "Head": Vector3(10, 0, 0),
		"LeftArm": Vector3(-10, 0, -12), "RightArm": Vector3(-12, 0, -4)}}

## Bones kept at rest whatever a clip does to them (4 November, Gary:
## "Players right hand the baby finger looks deformed"): Player A's finger
## joints, as his Tripo3D rig placed them, all lie within a centimetre or
## two of the knuckles, jumbled, with nothing of them along the fingers
## themselves, so the idle's curl of the fingers turned the skin about the
## wrong pivots and pulled the hands out of shape (the right hand's little
## finger worst, the left hand with its wristband too). At rest the hands
## are as he modelled them; so his fingers stay as modelled, straight and
## still, and the hands move whole from the wrist.
## (26 November: Player A is off this list. His Smart Mesh body's rig is
## Tripo's own and fits him: each finger's three joints lie along the finger,
## 3.5, 2.5 and 2.3 cm apart, and the skin follows them, so his fingers curl
## and open with the clips like anyone's, tests/hand_freeze_peek.gd. Until
## then every finger bone of his was held at rest here.)
const FROZEN := {
	# (11 November, Gary: "In the opening bit of the game brams left hand is
	# deformed" and the hunter "before brams battle has deformed right hand".
	# The same fault on two more rigs: Bram in his coat and the Shard hunter
	# have hands that are right as modelled (tests/hand_freeze_peek.gd, "rest"),
	# but their clips turn each finger's first joint 30 to 68 degrees and
	# their skin doesn't follow those joints cleanly: Bram's thumb stood out
	# as a stub with the fingers fused and bent beside it, the hunter's long
	# fingers pulled into splinters. "*fingers" keeps every bone below both
	# hands as the model has it, whatever the bones are called.)
	# (27 November: Bram in his coat is off it. His Smart Mesh body's rig is
	# Tripo's own, its finger joints along the fingers, and the hands curl
	# and open with the clips cleanly: tests/hand_freeze_peek.gd)
	# (28 November: the hunter is off it too, Gary's yes; its Smart Mesh
	# remake's hands bend cleanly with its moves)
	}


## How a hand modelled closed opens when a flat hand is asked for
## (palm(..., flat): a box on the open hand), by model: the fingers turned
## at their roots about the knuckle line (degrees, out of the curl), and the
## thumb at its root about the fingers' line (degrees, down along the side
## of the hand). Player A's hands as he modelled them are loose fists, the
## fingers standing up off the palm and the thumb with them (8 November,
## Gary: "Left hand still goes through box as you're holding it when you
## open it to reveal cards": with the fingers kept as modelled, FROZEN, a box
## on his palm had them up through its front half and the thumb through its
## side whatever was done with it; tests/box_hold_probe.gd -- <dir> a
## open=<deg> thumb=<deg> tries other angles). The whole finger turns as
## one about its root, so the rig's jumbled joints don't pull the skin.
## Bram's (8 November, his hand on the player's shoulder and flat on the
## cellar's timber): his fingers lie well enough, but his thumb rests folded
## in under the palm, its tip 7 cm below it, so a palm laid on anything had
## the thumb in that thing (3 cm into the shoulder); turned 60 degrees about
## the fingers' line it lies along the hand's side.
## Player A's is gone (9 November, Gary: "Players hand distort really bad when
## Bram hands you box"): his rig can't open his hands cleanly (his finger
## joints sit 3 to 4 cm back in the palm from the knuckles, his palm is
## weighted to the thumb's bones and his thumb to the fingers'), and opened
## 70 and -60 degrees the skin stretched to 3.7 times its length, the palm
## twisted and the wristband's charm tore. His hands stay as he modelled
## them; the card box sits on his right hand, which is near flat
## (Ashford.BOX_FIT `carry`), and tools/hand_weights.py has what was tried.
## And back (26 November): his Smart Mesh hands hang in a loose curl, the
## fingertips 3.5 cm up off the palm, and his rig opens them cleanly, each
## finger about its own knuckle. 15 degrees brings the fingers up to the card
## box's bottom as the heel of the thumb does, the thumb turned 30 down
## beside them; opened 25 and 40 degrees the box floated over them
## (tests/box_hold_probe.gd -- <dir> a open=<deg> thumb=<deg>; "BOX HOLD: ok"
## at 15 and -30 with Ashford.BOX_FIT's bottom 0.023).
## Bram's is gone (21 December): his Smart Mesh hands were made open and
## flat, five fingers apart, the thumb at the hand's side, so his rest is
## already flat; his old body's 60 degrees on the thumb would turn this one's
## out past the side of his hand.
const OPEN_FLAT := {"player_a": {"fingers": 15.0, "thumb": -30.0}}


class Posture:
	extends SkeletonModifier3D
	var turns: Array = []   # [bone index, Quaternion]
	var frozen: Array = []  # [bone index, its rest turn]

	func _process_modification_with_delta(_delta: float) -> void:
		var sk := get_skeleton()
		if sk == null:
			return
		for t in turns:
			var b: int = t[0]
			sk.set_bone_pose_rotation(b, (t[1] as Quaternion) * sk.get_bone_pose_rotation(b))
		for f in frozen:
			sk.set_bone_pose_rotation(int(f[0]), f[1] as Quaternion)


## Every bone below either hand of a skeleton, with its rest turn: [bone,
## Quaternion] pairs for Posture.frozen (FROZEN's "*fingers").
static func finger_rests(sk: Skeleton3D) -> Array:
	var out: Array = []
	for side in ["LeftHand", "RightHand"]:
		var hb := sk.find_bone(side)
		if hb < 0:
			continue
		for b in sk.get_bone_count():
			var p := sk.get_bone_parent(b)
			while p >= 0 and p != hb:
				p = sk.get_bone_parent(p)
			if p == hb:
				out.append([b, sk.get_bone_rest(b).basis.get_rotation_quaternion()])
	return out


## Keeps a model's fingers as modelled when it isn't a Figure3D (the Night of
## the White Sky's hunter plays his own file's clips): the same Posture, with
## only the fingers in it.
static func keep_fingers(sk: Skeleton3D) -> void:
	if sk == null or sk.has_node("Posture"):
		return
	var pm := Posture.new()
	pm.name = "Posture"
	pm.frozen = finger_rests(sk)
	sk.add_child(pm)
	sk.move_child(pm, 0)


func _add_posture() -> void:
	if _skel == null or (not POSTURE.has(_model_name) and not FROZEN.has(_model_name)) or _skel.has_node("Posture"):
		return
	var pm := Posture.new()
	pm.name = "Posture"
	for bone: String in POSTURE.get(_model_name, {}):
		var i := _skel.find_bone(bone)
		if i < 0:
			continue
		var e: Vector3 = POSTURE[_model_name][bone]
		pm.turns.append([i, Quaternion.from_euler(Vector3(deg_to_rad(e.x), deg_to_rad(e.y), deg_to_rad(e.z)))])
	for bone: String in FROZEN.get(_model_name, []):
		if bone == "*fingers":
			pm.frozen.append_array(finger_rests(_skel))
			continue
		var i := _skel.find_bone(bone)
		if i >= 0:
			pm.frozen.append([i, _skel.get_bone_rest(i).basis.get_rotation_quaternion()])
	_skel.add_child(pm)
	_skel.move_child(pm, 0)


## The back tipped forward from the hips by `amount` of BEND (Bend, below):
## laid over whatever clip is playing, after their posture and before their
## arms reach, so hands reaching for something low and in front get to it.
class Bend:
	extends SkeletonModifier3D
	var turns: Array = []   # [bone index, Quaternion at full]
	var amount := 0.0

	func _process_modification_with_delta(_delta: float) -> void:
		var sk := get_skeleton()
		if sk == null or amount <= 0.001:
			return
		for t in turns:
			var b: int = t[0]
			sk.set_bone_pose_rotation(b, Quaternion.IDENTITY.slerp(t[1] as Quaternion, amount) * sk.get_bone_pose_rotation(b))


## Breathing hard (2 December, night, Gary's "1 yes": woken with a start in
## the attic, sat bolt upright with his hand on his burning neck, he was held
## stock still for a second and a half). Each breath in lifts the chest and
## draws the upper back up (HEAVE, degrees about each bone's own x at a full
## breath: the other way from BEND), the neck easing forward so the face
## stays where it was; out, back down. `amount` 0 (none) to 1 (hard), `rate`
## breaths a second; its own clock, so a held clip still breathes. After the
## posture, before the arms reach (a hand on the neck stays on it).
class Heave:
	extends SkeletonModifier3D
	var turns: Array = []   # [bone index, Quaternion at a full breath in]
	var amount := 0.0
	var rate := 1.0
	var phase := 0.0

	func _process_modification_with_delta(delta: float) -> void:
		var sk := get_skeleton()
		phase += delta * rate * TAU
		if sk == null or amount <= 0.001:
			return
		# in quicker than out, as a hard breath is: a sine pushed towards its top
		var s := 0.5 - 0.5 * cos(phase)
		var k := pow(s, 0.7) * amount
		for t in turns:
			var b: int = t[0]
			sk.set_bone_pose_rotation(b, Quaternion.IDENTITY.slerp(t[1] as Quaternion, k) * sk.get_bone_pose_rotation(b))


## (the shoulders up a little with it: about each one's own z, its arm lifting
## 1.3 cm; read off his rig's rest, where +z on the left and -z on the right
## lift the arm)
const HEAVE := {"Spine1": Vector3(-3.0, 0, 0), "Spine2": Vector3(-5.5, 0, 0), "Neck": Vector3(3.5, 0, 0),
	"LeftShoulder": Vector3(0, 0, 6.0), "RightShoulder": Vector3(0, 0, -6.0)}

## Breathing `amount` hard at `rate` breaths a second, eased there over
## `secs` (amount 0: breathing as the clip has it again).
func pant(amount: float, rate := 1.0, secs := 0.4) -> void:
	if _skel == null:
		return
	var hm := _skel.get_node_or_null("Heave") as Heave
	if hm == null:
		if amount <= 0.0:
			return
		hm = Heave.new()
		hm.name = "Heave"
		for bone: String in HEAVE:
			var i := _skel.find_bone(bone)
			if i >= 0:
				var e: Vector3 = HEAVE[bone]
				hm.turns.append([i, Quaternion.from_euler(Vector3(deg_to_rad(e.x), deg_to_rad(e.y), deg_to_rad(e.z)))])
		_skel.add_child(hm)
		var at := hm.get_index()
		for c in _skel.get_children():
			if c is TwoBoneIK3D or c.name == "HandTurn" or c.name == "HandsOff" or c.name == "Carry" or c.name == "KeepTargets":
				at = mini(at, c.get_index())
		_skel.move_child(hm, at)
		if _skel.has_node("Posture"):
			_skel.move_child(_skel.get_node("Posture"), 0)
		settle_first()
	if hm.has_meta("tween"):
		var old = hm.get_meta("tween")
		if old is Tween and (old as Tween).is_valid():
			(old as Tween).kill()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(hm, "amount", clampf(amount, 0.0, 1.0), maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE)
	if amount > 0.0:
		tw.tween_property(hm, "rate", maxf(rate, 0.05), maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE)
	hm.set_meta("tween", tw)


## How hard they're breathing now (0..1).
func pant_now() -> float:
	var hm := _skel.get_node_or_null("Heave") as Heave if _skel != null else null
	return hm.amount if hm != null else 0.0


## Up on the toes (18 November, Gary's yes: Tilly "up on her toes" as the
## moth comes out of her card): the hips lifted `lift` (m, in the
## skeleton's own space) times `amount`, and each foot pitched down at the
## ankle so its ball comes back down by as much (the heels up), the toes
## flat on the ground again. After their posture, before their arms reach.
class Tiptoe:
	extends SkeletonModifier3D
	var amount := 0.0
	var lift := 0.045
	var hips := -1
	var feet: Array = []   # [foot bone, toe bone, length ankle to ball, the turn's sign]

	func _process_modification_with_delta(_delta: float) -> void:
		var sk := get_skeleton()
		if sk == null or amount <= 0.001 or hips < 0:
			return
		var h := lift * amount
		sk.set_bone_pose_position(hips, sk.get_bone_pose_position(hips) + Vector3(0, h, 0))
		for f in feet:
			var a := asin(clampf(h / float(f[2]), 0.0, 0.9)) * float(f[3])
			sk.set_bone_pose_rotation(int(f[0]), Quaternion(Vector3.RIGHT, a) * sk.get_bone_pose_rotation(int(f[0])))
			if int(f[1]) >= 0:
				sk.set_bone_pose_rotation(int(f[1]), Quaternion(Vector3.RIGHT, -a) * sk.get_bone_pose_rotation(int(f[1])))


## How far up on her toes a grown-up's height goes (m; a child's is less,
## with her size).
const TIPTOE := 0.045

## Up onto their toes (`amount` 0..1 of TIPTOE) over `secs`; 0 puts the
## heels down again.
func tiptoe(amount: float, secs := 0.25) -> void:
	if _skel == null:
		return
	var tm := _skel.get_node_or_null("Tiptoe") as Tiptoe
	if tm == null:
		if amount <= 0.0:
			return
		tm = Tiptoe.new()
		tm.name = "Tiptoe"
		tm.hips = _skel.find_bone("Hips")
		# (in the skeleton's own units: its bones' rest lengths are its own)
		var sc := _skel.global_transform.basis.get_scale().y
		tm.lift = TIPTOE * stature() / maxf(sc, 0.0001)
		for side in ["Left", "Right"]:
			var fb := _skel.find_bone(side + "Foot")
			var tb := _skel.find_bone(side + "ToeBase")
			if fb < 0 or tb < 0:
				continue
			var r := _skel.get_bone_global_rest(tb).origin - _skel.get_bone_global_rest(fb).origin
			# which way about x brings the ball of the foot down
			var sgn := 1.0 if (Basis(Vector3.RIGHT, 0.2) * r).y < r.y else -1.0
			tm.feet.append([fb, tb, maxf(r.length(), 0.01), sgn])
		_skel.add_child(tm)
		var at := tm.get_index()
		for c in _skel.get_children():
			if c is TwoBoneIK3D or c.name in ["HandTurn", "HandsOff", "Carry", "KeepTargets", "Bend"]:
				at = mini(at, c.get_index())
		_skel.move_child(tm, at)
		if _skel.has_node("Posture"):
			_skel.move_child(_skel.get_node("Posture"), 0)
		settle_first()
	if tm.has_meta("tween"):
		var old = tm.get_meta("tween")
		if old is Tween and (old as Tween).is_valid():
			(old as Tween).kill()
	var tw := create_tween()
	tw.tween_property(tm, "amount", maxf(amount, 0.0), maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE)
	tm.set_meta("tween", tw)


## How up on their toes they are now (0..1).
func tiptoe_now() -> float:
	var tm := _skel.get_node_or_null("Tiptoe") as Tiptoe if _skel != null else null
	return tm.amount if tm != null else 0.0


## How a back bends over at full (degrees about each bone's own x, forward):
## 40 in all, most of it low, the head let back up a little to look ahead.
const BEND := {"Spine": Vector3(20, 0, 0), "Spine1": Vector3(12, 0, 0), "Spine2": Vector3(8, 0, 0), "Neck": Vector3(-6, 0, 0)}

## Bends them forward from the hips, `amount` of BEND (0: stood straight
## again), over `secs`. (18 November: the player taking the lantern crate
## off its stand. The "lift" clip crouches a little and keeps the back
## upright, so the shoulders stayed over the feet and the crate's ends were
## 10 cm beyond his hands as it left the stand; it rose with his hands
## beside it and they met it half way up.)
func bend_over(amount: float, secs := 0.4) -> void:
	if _skel == null:
		return
	var bm := _skel.get_node_or_null("Bend") as Bend
	if bm == null:
		if amount <= 0.0:
			return
		bm = Bend.new()
		bm.name = "Bend"
		for bone: String in BEND:
			var i := _skel.find_bone(bone)
			if i >= 0:
				var e: Vector3 = BEND[bone]
				bm.turns.append([i, Quaternion.from_euler(Vector3(deg_to_rad(e.x), deg_to_rad(e.y), deg_to_rad(e.z)))])
		_skel.add_child(bm)
		var at := bm.get_index()
		for c in _skel.get_children():
			if c is TwoBoneIK3D or c.name == "HandTurn" or c.name == "HandsOff" or c.name == "Carry" or c.name == "KeepTargets":
				at = mini(at, c.get_index())
		_skel.move_child(bm, at)
		if _skel.has_node("Posture"):
			_skel.move_child(_skel.get_node("Posture"), 0)
		settle_first()
	if bm.has_meta("tween"):
		var old = bm.get_meta("tween")
		if old is Tween and (old as Tween).is_valid():
			(old as Tween).kill()
	var tw := create_tween()
	tw.tween_property(bm, "amount", clampf(amount, 0.0, 1.0), maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE)
	bm.set_meta("tween", tw)


## Turned at the waist towards someone sat or stood beside them (27 December,
## Gary, of Corin's arm on the wall: "Arm is still distorted": sat square, with
## the hero at his shoulder, his elbow had to come round onto his own breastbone
## to reach him): the back turned `deg` degrees in all towards a point in the
## world, a share of it at each joint of the spine, the hips and legs left where
## they are (on a wall, they're against it). Eased over `secs`; 0 gives it back.
## Under the arms' reaching and the head's turning, which go on from it: a head
## turns as far again as its body has, so look_turn wants taking down with it.
const TURN_IN := {"Spine": 0.36, "Spine1": 0.34, "Spine2": 0.30}
var _turn_in_to := Vector3.ZERO
var _turn_in_now := 0.0


class TurnIn:
	extends SkeletonModifier3D
	var fig: Figure3D

	func _process_modification_with_delta(_delta: float) -> void:
		if is_instance_valid(fig):
			fig._lay_turn_in()


func turn_in(to: Vector3, deg: float, secs := 0.6) -> void:
	if _skel == null:
		return
	if to != Vector3.INF:
		_turn_in_to = to
	if not _skel.has_node("TurnIn"):
		if deg == 0.0:
			return
		var tm := TurnIn.new()
		tm.name = "TurnIn"
		tm.fig = self
		_skel.add_child(tm)
		var at := tm.get_index()
		for c in _skel.get_children():
			if c is TwoBoneIK3D or c.name in ["HandTurn", "HandsOff", "Carry", "KeepTargets", "HeadTurn", "HandEase"]:
				at = mini(at, c.get_index())
		_skel.move_child(tm, at)
		if _skel.has_node("Posture"):
			_skel.move_child(_skel.get_node("Posture"), 0)
		settle_first()
	if has_meta("turn_in_tween"):
		var old = get_meta("turn_in_tween")
		if old is Tween and (old as Tween).is_valid():
			(old as Tween).kill()
	var tw := create_tween()
	tw.tween_property(self, "_turn_in_now", deg, maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	set_meta("turn_in_tween", tw)


func _lay_turn_in() -> void:
	if absf(_turn_in_now) < 0.02:
		return
	var dir := _turn_in_to - global_position
	dir.y = 0.0
	if dir.length() < 0.01:
		return
	var up := (_skel.global_transform.basis.orthonormalized().inverse() * Vector3.UP).normalized()
	var round_to := signf(facing().signed_angle_to(dir.normalized(), Vector3.UP))
	for bone: String in TURN_IN:
		var b := _skel.find_bone(bone)
		if b >= 0:
			_turn_bone_about(b, up, deg_to_rad(_turn_in_now) * float(TURN_IN[bone]) * round_to)


## Beaten: the head drops, the back rounds and the shoulders fall forward,
## eased into over `blend` seconds and held (over their idle, so they still
## breathe) until release(). `amount` 1 is a hard loss. For Corin after the
## Lantern Duel (27 October, Gary: with the recoil and the near-standing
## `defeat` clip he looked "more scared than defeated").
const SLUMP := {"Spine": Vector3(4, 0, 0), "Spine1": Vector3(6, 0, 0), "Spine2": Vector3(7, 0, 0),
	"Neck": Vector3(9, 0, 0), "Head": Vector3(19, 0, 0),
	"LeftShoulder": Vector3(0, -7, -6), "RightShoulder": Vector3(0, 7, 6)}

func slump(amount := 1.0, blend := 1.0) -> void:
	if anim == null or not anim.has_animation("idle"):
		return
	var nm := "slump_%d" % roundi(amount * 100.0)
	if not anim.has_animation(nm):
		var a := (anim.get_animation("idle") as Animation).duplicate(true) as Animation
		var prefix := ""
		var done := {}
		for t in a.get_track_count():
			var bone := String(a.track_get_path(t).get_concatenated_subnames())
			if bone == "":
				continue
			prefix = String(a.track_get_path(t).get_concatenated_names())
			if a.track_get_type(t) != Animation.TYPE_ROTATION_3D or not SLUMP.has(bone):
				continue
			var e: Vector3 = SLUMP[bone] * amount
			var extra := Quaternion.from_euler(Vector3(deg_to_rad(e.x), deg_to_rad(e.y), deg_to_rad(e.z)))
			for k in a.track_get_key_count(t):
				a.track_set_key_value(t, k, extra * (a.track_get_key_value(t, k) as Quaternion))
			done[bone] = true
		# a bone the idle doesn't move: a track of its own, at rest plus the slump
		for bone: String in SLUMP:
			if done.has(bone) or _skel == null or _skel.find_bone(bone) < 0 or prefix == "":
				continue
			var e: Vector3 = SLUMP[bone] * amount
			var t := a.add_track(Animation.TYPE_ROTATION_3D)
			a.track_set_path(t, NodePath(prefix + ":" + bone))
			var q := Quaternion.from_euler(Vector3(deg_to_rad(e.x), deg_to_rad(e.y), deg_to_rad(e.z))) * _skel.get_bone_rest(_skel.find_bone(bone)).basis.get_rotation_quaternion()
			a.rotation_track_insert_key(t, 0.0, q)
			a.rotation_track_insert_key(t, a.length, q)
		a.loop_mode = Animation.LOOP_LINEAR
		if not anim.has_animation_library(""):
			anim.add_animation_library("", AnimationLibrary.new())
		anim.get_animation_library("").add_animation(nm, a)
	_action = nm
	_held = true
	_play(nm, blend)


## A morning stretch, standing: both arms up over the head and a little
## back, the elbows easing out, the back arching and the face coming up,
## held a breath and let down again (2 November, Gary: the attic's stretch
## "arms deform in unnatural way": it was two hand targets over the head
## and the arm IK, which straightened one arm up like a pole and threw the
## other out sideways on its way). A clip built from their idle (as slump
## is), so the arms turn at the shoulders and elbows as arms do, over
## `secs`: up over the first 0.4 of it, held, and down over the last 0.35.
## Degrees about each bone's own axes at the full stretch; waited for.
## (12 November, Gary's yes to a gentler one: the arms went 165 degrees up,
## dead straight over the head, and the body check measured the shoulders
## twisted 150 to 175 degrees on all four looks, past any body's 110, the
## elbows a little backwards on some. Now the arms go up 135 degrees and out
## a little, the elbows bent and the hands coming in over the head, the back
## arching and the face lifting a little more: clean on all four,
## tests/stretch_probe.gd, which tries other shapes too.)
const STRETCH := {"LeftArm": Vector3(-135, 0, 22), "RightArm": Vector3(-135, 0, -22),
	"LeftForeArm": Vector3(-25, 0, 0), "RightForeArm": Vector3(-25, 0, 0),
	"Spine1": Vector3(-8, 0, 0), "Spine2": Vector3(-8, 0, 0), "Head": Vector3(-14, 0, 0)}

func stretch(secs := 2.8, shape: Dictionary = STRETCH, nm := "") -> void:
	if anim == null or not anim.has_animation("idle") or _skel == null:
		return
	if nm == "":
		nm = "stretch_%d" % roundi(secs * 10.0)
	if not anim.has_animation(nm):
		var a := (anim.get_animation("idle") as Animation).duplicate(true) as Animation
		a.loop_mode = Animation.LOOP_NONE
		a.length = secs
		var prefix := ""
		var done := {}
		var amount := func(t: float) -> float:
			var k := t / secs
			return smoothstep(0.0, 0.4, k) * (1.0 - smoothstep(0.65, 1.0, k))
		var step := 1.0 / 30.0
		for t in a.get_track_count():
			var bone := String(a.track_get_path(t).get_concatenated_subnames())
			if bone == "":
				continue
			prefix = String(a.track_get_path(t).get_concatenated_names())
			if a.track_get_type(t) != Animation.TYPE_ROTATION_3D or not shape.has(bone):
				continue
			var e: Vector3 = shape[bone]
			var full := Quaternion.from_euler(Vector3(deg_to_rad(e.x), deg_to_rad(e.y), deg_to_rad(e.z)))
			# the idle's own turn at each moment, with the stretch eased over it
			var samples: Array = []
			var tt := 0.0
			while tt <= secs + 0.0001:
				samples.append([tt, Quaternion.IDENTITY.slerp(full, amount.call(tt)) * a.rotation_track_interpolate(t, tt)])
				tt += step
			while a.track_get_key_count(t) > 0:
				a.track_remove_key(t, 0)
			for s in samples:
				a.rotation_track_insert_key(t, float(s[0]), s[1])
			done[bone] = true
		# a bone the idle doesn't move: a track of its own, at rest plus the stretch
		for bone: String in shape:
			if done.has(bone) or _skel.find_bone(bone) < 0 or prefix == "":
				continue
			var e: Vector3 = shape[bone]
			var full := Quaternion.from_euler(Vector3(deg_to_rad(e.x), deg_to_rad(e.y), deg_to_rad(e.z)))
			var rest := _skel.get_bone_rest(_skel.find_bone(bone)).basis.get_rotation_quaternion()
			var t := a.add_track(Animation.TYPE_ROTATION_3D)
			a.track_set_path(t, NodePath(prefix + ":" + bone))
			var tt := 0.0
			while tt <= secs + 0.0001:
				a.rotation_track_insert_key(t, tt, Quaternion.IDENTITY.slerp(full, amount.call(tt)) * rest)
				tt += step
		if not anim.has_animation_library(""):
			anim.add_animation_library("", AnimationLibrary.new())
		anim.get_animation_library("").add_animation(nm, a)
	await act(nm, 1.0, 0.3)


## Down on one knee (4 November, Gary: in the Night of the White Sky "he
## doesn't pick up the baby, it's just in his hands": Bram's lift clip bends
## a hand's breadth at the knees, made for a crate at waist height, and the
## child lay in the snow): the right knee to the ground with the shin along
## it behind, the left foot planted ahead, the hips down to a knee's height,
## the back and head bent over whatever lies in front of them, eased into
## over `blend` seconds and held (a clip built from their idle, as the
## seated ones are, so they still breathe) until rise(). The hands are put
## on the thing with reach(); `lean` (0..1) is how far the back comes down
## over it. The directions are of the thighs and shins, as _seated_pose
## gives them (the bones rest square to the world). `both` (8 November):
## both knees down, the shins back along the ground, nothing planted ahead
## (Bram on his knees at the cellar's timber, pressing the marks: a foot
## planted ahead went into it). `upright` (8 November, the dawn's village on
## its knees): the one-knee kneel at its right height, the hips the thigh's
## length and the knee's depth over the ground, the planted shin down to a
## foot flat on the ground (counted with the Hips bone's offset the wrong
## way the hips sat 12 cm low, the kneeling knee's joint 2 to 5 cm under
## the ground and the planted foot's ankle 6 to 16 cm under it, its toes,
## pointing on down, 15 to 30 cm). Without it the kneel is as it was,
## which the White Sky's lift of the child has his stoop and hands tuned
## to: to be moved over with that scene re-tuned.
const KNEEL_PAD := 0.07   # the knee's own depth, off the ground (m)
const KNEEL_TOES := deg_to_rad(165.0)   # the kneeling foot's turn from straight ahead to back along the ground (toes down to it)

## (28 December, the body check on Tilly before the Herald: "left thigh skin
## pulled out of shape". On one knee her skirt was torn open round the leg she had
## up. Anyone in a skirt or a long apron goes down on both.)
const SKIRTED := ["tilly", "child_c", "girl", "nell", "elder", "corin_mam", "refugee", "ysa", "tam"]

func kneel(blend := 0.9, lean := 1.0, both := false, upright := false) -> void:
	if _skel == null or anim == null or not anim.has_animation("idle"):
		return
	if SKIRTED.has(_model_name):
		both = true
		upright = false
	seat = -1.0
	var nm := "%s_%d" % ["kneel2" if both else ("kneel1" if upright else "kneel"), roundi(lean * 100.0)]
	if not anim.has_animation(nm):
		var a := (anim.get_animation("idle") as Animation).duplicate(true) as Animation
		var prefix := ""
		var pose := _kneel_pose(lean, both, upright)
		var bent: Dictionary = pose.bend
		var done := {}
		for t in range(a.get_track_count() - 1, -1, -1):
			var p := a.track_get_path(t)
			var bone := String(p.get_concatenated_subnames())
			if bone == "":
				continue
			prefix = String(p.get_concatenated_names())
			if bone in SIT_BONES:
				a.remove_track(t)
			elif a.track_get_type(t) == Animation.TYPE_ROTATION_3D and bent.has(bone):
				var extra: Quaternion = bent[bone]
				for k in a.track_get_key_count(t):
					a.track_set_key_value(t, k, extra * (a.track_get_key_value(t, k) as Quaternion))
				done[bone] = true
		for bone: String in bent:
			if done.has(bone) or _skel.find_bone(bone) < 0 or prefix == "":
				continue
			var t := a.add_track(Animation.TYPE_ROTATION_3D)
			a.track_set_path(t, NodePath(prefix + ":" + bone))
			var q: Quaternion = (bent[bone] as Quaternion) * _skel.get_bone_rest(_skel.find_bone(bone)).basis.get_rotation_quaternion()
			a.rotation_track_insert_key(t, 0.0, q)
			a.rotation_track_insert_key(t, a.length, q)
		for kind in ["pos", "rot"]:
			for bone: String in pose[kind]:
				var t := a.add_track(Animation.TYPE_POSITION_3D if kind == "pos" else Animation.TYPE_ROTATION_3D)
				a.track_set_path(t, NodePath(prefix + ":" + bone))
				for at in [0.0, a.length]:
					if kind == "pos":
						a.position_track_insert_key(t, at, pose.pos[bone])
					else:
						a.rotation_track_insert_key(t, at, pose.rot[bone])
		a.loop_mode = Animation.LOOP_LINEAR
		if not anim.has_animation_library(""):
			anim.add_animation_library("", AnimationLibrary.new())
		anim.get_animation_library("").add_animation(nm, a)
	_action = nm
	_held = true
	_play(nm, blend)


## Up off the knee, back to standing (or walking).
func rise(blend := 0.8) -> void:
	release(blend)


## The hips and legs down on the right knee (or both, `both`; `upright`, the
## one-knee kneel at its right height): {"pos", "rot"} as _seated_pose gives
## them, and "bend": the turns put over the idle's own for the back, neck
## and head, bent forward over what's in front of them.
func _kneel_pose(lean: float, both := false, upright := false) -> Dictionary:
	var rot := {}
	var pos := {}
	var hb := _skel.find_bone("Hips")
	var rest := _skel.get_bone_rest(hb).origin
	var hips_g := _skel.get_bone_global_rest(hb).origin
	var tilt := deg_to_rad(14.0)   # the kneeling thigh, back off straight down
	var hip_joint := 0.0
	for side in ["Left", "Right"]:
		var up := _skel.find_bone(side + "UpLeg")
		var kn := _skel.find_bone(side + "Leg")
		var ft := _skel.find_bone(side + "Foot")
		if up < 0 or kn < 0 or ft < 0:
			continue
		var pu := _skel.get_bone_global_rest(up).origin
		var pk := _skel.get_bone_global_rest(kn).origin
		var pf := _skel.get_bone_global_rest(ft).origin
		var thigh := pk - pu
		var shin := pf - pk
		var lt := thigh.length()
		var ls := shin.length()
		var side_x := thigh.x / lt * 0.6
		var t_dir: Vector3
		var s_dir: Vector3
		if side == "Right" or both:
			# the knee on the ground a little behind, the shin flat along it
			t_dir = Vector3(side_x, -cos(tilt), -sin(tilt))
			s_dir = Vector3(side_x * 0.5, -0.06, -1.0)
			# (8 November, measured at the cellar's timber: the foot turned 28
			# degrees from its rest, which points forward and down, pointed
			# down into the floor, the toes 26 cm under it; now it lies on back
			# along the ground from the ankle, the toes just touching it,
			# KNEEL_TOES, from wherever the foot rests. And counted with the
			# Hips bone's offset the wrong way, the hips sat 12 cm low, the knee
			# joint 5 cm under the floor: on both knees they're the thigh's
			# length and the knee's depth over the ground from the hip joint.
			# The one-knee kneel's height is left as it was, the knee joint 2
			# to 5 cm under the ground and the planted foot's ankle 6 to 16 cm
			# under it: the White Sky's lift of the child has his stoop and his
			# hands tuned to it, and must be re-tuned with it.)
			var tb := _skel.find_bone(side + "ToeBase")
			hip_joint = lt * cos(tilt) + KNEEL_PAD * stature() + ((hips_g.y - pu.y) if (both or upright) else (pu.y - hips_g.y))
			if tb >= 0:
				var fd := _skel.get_bone_global_rest(tb).origin - pf
				rot[side + "Foot"] = Quaternion(Vector3.RIGHT, atan2(fd.y, fd.z) + KNEEL_TOES)
			else:
				rot[side + "Foot"] = Quaternion(Vector3.RIGHT, deg_to_rad(28.0))   # toes back
		elif upright:
			# the foot planted ahead, flat on the ground, the shin down to it
			# and the thigh out to the knee, a little below level (the knee
			# about as high as the shin is long)
			var tb := _skel.find_bone(side + "ToeBase")
			t_dir = Vector3(side_x, -0.1, 0.99)
			# (the shin's drop from the knee to a heel on the ground, from this
			# figure's own lengths: one slope for all left the shorter ones'
			# toes 3 cm under the grass)
			var knee_h := lt * cos(tilt) + KNEEL_PAD * stature() - 0.1 * lt
			var drop := clampf((knee_h - 0.05 * stature()) / maxf(ls, 0.01), 0.6, 0.98)
			s_dir = Vector3(0.0, -drop, sqrt(1.0 - drop * drop))
			rot[side + "Foot"] = Quaternion.IDENTITY
			if tb >= 0:
				var fd := _skel.get_bone_global_rest(tb).origin - pf
				rot[side + "Foot"] = Quaternion(Vector3.RIGHT, atan2(fd.y, fd.z) - atan2(-0.05, 1.0))
		else:
			# the foot planted ahead, the thigh out level and the shin down
			t_dir = Vector3(side_x, -0.26, 0.97)
			s_dir = Vector3(0.0, -0.96, 0.28)
			rot[side + "Foot"] = Quaternion.IDENTITY
		t_dir = t_dir.normalized()
		s_dir = s_dir.normalized()
		var gu := Quaternion(thigh / lt, t_dir)
		var gk := Quaternion(shin / ls, s_dir)
		rot[side + "UpLeg"] = gu
		rot[side + "Leg"] = gu.inverse() * gk
		rot[side + "Foot"] = gk.inverse() * rot[side + "Foot"]
		rot[side + "ToeBase"] = Quaternion.IDENTITY
	# the hips over the kneeling knee's spot, a little back of where they stand
	var hips_y := hip_joint - (hips_g.y - rest.y)
	pos["Hips"] = Vector3(rest.x, hips_y, rest.z - 0.08 * stature())
	rot["Hips"] = Quaternion(Vector3.RIGHT, deg_to_rad(9.0 * lean))
	var bend := {}
	for b in [["Spine", 20.0], ["Spine1", 18.0], ["Spine2", 15.0], ["Neck", 6.0], ["Head", 10.0]]:
		if _skel.find_bone(String(b[0])) >= 0:
			bend[String(b[0])] = Quaternion(Vector3.RIGHT, deg_to_rad(float(b[1]) * lean))
	return {"pos": pos, "rot": rot, "bend": bend}


## Back to standing, walking or talking.
func release(blend := 0.3) -> void:
	_action = ""
	_held = false
	_play(_base(), blend)


## Up off their back (held down in the fall clip): sat up on the ground, then
## up through a crouch, onto their feet. (27 December: the fall clip's own
## getting up is its fall run backwards: they rose stiff as a plank, hips in
## the air. This is the sit clip, whose first half is the way down, played
## back up.)
func up_off_back(speed := 1.5) -> void:
	if anim == null or not _ensure("sit"):
		release(0.4)
		return
	await pose("sit", 0.52, 0.55)
	var clip := _action
	if not is_inside_tree() or clip != "sit":
		return
	_pose_n += 1
	var a := anim.get_animation(clip)
	anim.speed_scale = 1.0
	anim.play(clip, 0.0, -speed)
	anim.seek(a.length * 0.52, true)
	await get_tree().create_timer(a.length * 0.42 / maxf(speed, 0.01), false).timeout
	if _action == clip:
		release(0.3)


## Lies flat (face down by default) over `secs`: struck down, pinned.
func lie_down(secs := 0.4, face_up := false) -> void:
	_lie_target = 1.0
	_lie_yaw = PI if face_up else 0.0
	var tw := create_tween()
	tw.tween_property(self, "_lying", 1.0, secs).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished


func get_up(secs := 0.7) -> void:
	_lie_target = 0.0
	var tw := create_tween()
	tw.tween_property(self, "_lying", 0.0, secs).set_trans(Tween.TRANS_SINE)
	await tw.finished


## Sits them on a seat `height` m off the ground (Nell's bench, a stool), the
## way they face: their hips go over the spot they stand on, thighs along the
## seat and shins over its edge, feet on the ground if they reach it (Tilly's
## swing). Everything they do sitting (idle, talking, act, hold, pose) keeps
## them sitting, with the clip's body, head and arms, until stand(); walking,
## or being moved off the spot (staged somewhere else), stands them up.
func sit(height := 0.45, blend := 0.8) -> void:
	_seat_pose = ""
	_sit_as(height, blend)


## Sat astride a horse (5 November: Krell on her warhorse at the Reckoning):
## the hips on the saddle, which is where their body is (whoever carries
## them puts it on the saddle every frame, so being moved doesn't stand them
## up as being moved off a bench does), the legs down either side of it
## (ASTRIDE_THIGH, ASTRIDE_SHIN), the feet level as in stirrups; their soft
## ground shadow is put away (it would lie on the horse's back). Everything
## they do up there (idle, talking, act, hold, pose) keeps them mounted, the
## clip's body, head and arms over the legs, until stand().
func ride(blend := 0.5) -> void:
	_seat_pose = "astride"
	if _shadow != null:
		_shadow.visible = false
	_sit_as(0.0, blend)


## Sat up on a bed `height` m off the ground with the legs out along it,
## the way they face: hips over the spot, feet a leg's length ahead.
func sit_long(height := 0.5, blend := 0.8) -> void:
	_seat_pose = "long"
	_sit_as(height, blend)


## Flat on their back on a bed `height` m off the ground: hips over the
## spot, head behind it (the way they face is the way their feet point).
## Blends from, and into, sit_long() and sit(): lie_on then sit_long is
## sitting up in bed; sit() facing the bed's side swings the legs over it.
func lie_on(height := 0.5, blend := 0.8) -> void:
	_seat_pose = "lying"
	_sit_as(height, blend)


func _sit_as(height: float, blend: float) -> void:
	seat = maxf(height, 0.0)
	_seat_at = global_position
	_seat_settle = 2
	_action = ""
	_held = false
	_play(_base(), blend)


## Moves them while they sit (swinging round to the bed's edge): the seat
## comes with them, so it's not taken for walking off. `face_dir` is the
## way to end up facing (a world direction), turned to over the move. What
## moves is their body (the node they stand in), as walking moves it.
## `lift` raises the hips on the way (m, most at the middle), clear of
## what they slide over.
func shift_seat(to: Vector3, face_dir: Vector3, secs := 0.9, lift := 0.0) -> void:
	var mover: Node3D = get_parent() as Node3D if get_parent() is Node3D else self
	var from := mover.global_position
	var y0 := _yaw
	face_dir.y = 0.0
	var y1 := y0
	if face_dir.length() > 0.001:
		y1 = y0 + wrapf(atan2(face_dir.x, face_dir.z) - y0, -PI, PI)
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void:
		mover.global_position = from.lerp(to, k) + Vector3(0, sin(k * PI) * lift, 0)
		_seat_at = global_position
		_yaw = lerpf(y0, y1, k)
		_want_yaw = _yaw, 0.0, 1.0, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished


## Turns to face `dir` over `secs`, eased, where they stand (a slower turn
## than a look's; 19 December, Bram turning to his coat).
func turn_slow(dir: Vector3, secs := 0.8) -> void:
	dir.y = 0.0
	if dir.length() < 0.001:
		return
	var y0 := _yaw
	var y1 := y0 + wrapf(atan2(dir.x, dir.z) - y0, -PI, PI)
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void:
		_yaw = lerpf(y0, y1, k)
		_want_yaw = _yaw, 0.0, 1.0, maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func stand(blend := 0.6) -> void:
	seat = -1.0
	if _seat_pose == "astride" and _shadow != null:
		_shadow.visible = true
	_seat_pose = ""
	_action = ""
	_held = false
	if not _stick.is_empty():
		plant_stick(Vector3.INF, blend)
	_play(_base(), blend)


## The sitting version of a clip (built the first time it's asked for, for
## this seat), or the clip itself when they're standing or it can't be sat.
func _sat(clip: String) -> String:
	if seat >= 0.0 and clip in STANDING_ONLY:
		seat = -1.0   # (it stands them up)
	if seat < 0.0 or clip.begins_with("sat_") or _skel == null or anim == null or not anim.has_animation(clip):
		return clip
	var nm := "sat_%s_%d%s" % [clip, roundi(seat * 100.0), "" if _seat_pose == "" else "_" + _seat_pose]
	if anim.has_animation(nm):
		return nm
	var a := (anim.get_animation(clip) as Animation).duplicate(true) as Animation
	var prefix := ""
	for t in range(a.get_track_count() - 1, -1, -1):
		var p := a.track_get_path(t)
		var bone := String(p.get_concatenated_subnames())
		if bone == "":
			continue
		prefix = String(p.get_concatenated_names())
		if bone in SIT_BONES:
			a.remove_track(t)
	var pose := _seated_pose()
	for kind in ["pos", "rot"]:
		for bone: String in pose[kind]:
			var t := a.add_track(Animation.TYPE_POSITION_3D if kind == "pos" else Animation.TYPE_ROTATION_3D)
			a.track_set_path(t, NodePath(prefix + ":" + bone))
			for at in [0.0, a.length]:
				if kind == "pos":
					a.position_track_insert_key(t, at, pose.pos[bone])
				else:
					a.rotation_track_insert_key(t, at, pose.rot[bone])
	if not anim.has_animation_library(""):
		anim.add_animation_library("", AnimationLibrary.new())
	anim.get_animation_library("").add_animation(nm, a)
	return nm


## The hips and legs sitting on the seat: {"pos": {bone: position},
## "rot": {bone: turn}} (the models' bones all rest square to the world, so
## a turn here is the bone's turn from standing straight).
func _seated_pose() -> Dictionary:
	var rot := {}
	var hb := _skel.find_bone("Hips")
	var rest := _skel.get_bone_rest(hb).origin
	var hips_y := seat + SEAT_PAD * stature()
	var pos := {"Hips": Vector3(rest.x, hips_y - (_skel.get_bone_global_rest(hb).origin.y - rest.y), rest.z)}
	rot["Hips"] = Quaternion.IDENTITY
	if _seat_pose == "lying":
		# on their back: the body tipped back about the hips, not quite flat
		# (the head and shoulders up on the pillow, LIE_HEAD_UP), the legs
		# straight and flat along the bed, the feet lolling the way they do
		# when someone's asleep rather than standing up off the mattress
		rot["Hips"] = Quaternion(Vector3.RIGHT, -PI * 0.5 + LIE_HEAD_UP)
		for side in ["Left", "Right"]:
			for b in ["UpLeg", "Leg", "Foot", "ToeBase"]:
				if _skel.find_bone(side + b) >= 0:
					rot[side + b] = Quaternion.IDENTITY
			if _skel.find_bone(side + "UpLeg") >= 0:
				rot[side + "UpLeg"] = Quaternion(Vector3.RIGHT, -LIE_HEAD_UP)
			if _skel.find_bone(side + "Foot") >= 0:
				rot[side + "Foot"] = Quaternion(Vector3.RIGHT, LIE_FOOT_DROP)
		return {"pos": pos, "rot": rot}
	if _seat_pose == "astride":
		# astride (ride()): each thigh out to its side and forward over the
		# horse's back, the shin down its flank, the foot level
		for side in ["Left", "Right"]:
			var up := _skel.find_bone(side + "UpLeg")
			var kn := _skel.find_bone(side + "Leg")
			var ft := _skel.find_bone(side + "Foot")
			if up < 0 or kn < 0 or ft < 0:
				continue
			var thigh := _skel.get_bone_global_rest(kn).origin - _skel.get_bone_global_rest(up).origin
			var shin := _skel.get_bone_global_rest(ft).origin - _skel.get_bone_global_rest(kn).origin
			var out := 1.0 if side == "Left" else -1.0   # (their left is +x)
			var gu := Quaternion(thigh.normalized(), Vector3(out * ASTRIDE_THIGH.x, -ASTRIDE_THIGH.y, ASTRIDE_THIGH.z).normalized())
			var gk := Quaternion(shin.normalized(), Vector3(out * ASTRIDE_SHIN.x, -ASTRIDE_SHIN.y, ASTRIDE_SHIN.z).normalized())
			rot[side + "UpLeg"] = gu
			rot[side + "Leg"] = gu.inverse() * gk
			rot[side + "Foot"] = gk.inverse()   # level
			rot[side + "ToeBase"] = Quaternion.IDENTITY
		return {"pos": pos, "rot": rot}
	for side in ["Left", "Right"]:
		var up := _skel.find_bone(side + "UpLeg")
		var kn := _skel.find_bone(side + "Leg")
		var ft := _skel.find_bone(side + "Foot")
		if up < 0 or kn < 0 or ft < 0:
			continue
		var pu := _skel.get_bone_global_rest(up).origin
		var pk := _skel.get_bone_global_rest(kn).origin
		var pf := _skel.get_bone_global_rest(ft).origin
		var thigh := pk - pu
		var shin := pf - pk
		var lt := thigh.length()
		var ls := shin.length()
		var tilt := deg_to_rad(8.0)   # shins a little forward of the knees
		var hip_joint := hips_y + (pu.y - _skel.get_bone_global_rest(hb).origin.y)
		# the thighs slope down (or up) just enough to put the feet on the
		# ground; if that would be too steep (a child on a grown-up's bench)
		# they stay level and the feet swing
		var drop := maxf((hip_joint - ls * cos(tilt) - pf.y) / lt, -0.6)
		if drop > 0.6:
			drop = 0.1
		var side_x := thigh.x / lt * 0.6
		var t_dir := Vector3(side_x, -drop, sqrt(maxf(0.0, 1.0 - drop * drop - side_x * side_x)))
		var s_dir := Vector3(0.0, -cos(tilt), sin(tilt))
		if _seat_pose == "long":
			# legs out along the bed, the knees up a little (LONG_KNEE), the
			# heels back down on it
			t_dir = Vector3(side_x, LONG_KNEE, sqrt(1.0 - LONG_KNEE * LONG_KNEE - side_x * side_x))
			s_dir = Vector3(0.0, -LONG_KNEE * 1.1, sqrt(1.0 - LONG_KNEE * LONG_KNEE * 1.21))
		var gu := Quaternion(thigh / lt, t_dir)
		var gk := Quaternion(shin / ls, s_dir)
		rot[side + "UpLeg"] = gu
		rot[side + "Leg"] = gu.inverse() * gk
		rot[side + "Foot"] = gk.inverse()   # flat
		if _seat_pose == "long":
			# (12 November, Gary's yes: the foot kept square to the shin as it
			# stands, the toes up, lolling a little, LONG_FOOT_DROP. Laid "flat"
			# as on a bench, a foot at the end of a level shin pointed straight
			# out along the bed, the ankle bent 84 to 85 degrees, past a body's
			# 70: the body check, in the attic after the white light.)
			rot[side + "Foot"] = Quaternion(Vector3.RIGHT, LONG_FOOT_DROP)
		rot[side + "ToeBase"] = Quaternion.IDENTITY
	return {"pos": pos, "rot": rot}


## A walking stick that's part of a model, bound to the right hand alone
## (tools/stick_weights.py): where its foot is in that hand bone's own frame
## (from the model's bind pose: Nell's carved stick). stick_foot() gives it
## where it is now.
const STICKS := {"nell": Vector3(-0.0625, -0.8806, -0.0928)}


## Their walking stick stood upright with its foot on `foot` (world), the
## hand on its top (29 October, Gary: "Nells stick goes through the bench
## before you sit with her": sat, her arm lay as her rest pose has it and
## the stick, rigid in her hand, ran down through the seat). Each frame,
## after the clip, the hand is turned so the stick hangs straight down from
## it and the arm bends to put its foot there, eased in over `secs`.
## Vector3.INF lets it go. (Standing up lets it go.)
func plant_stick(foot: Vector3, secs := 0.4) -> void:
	if foot == Vector3.INF:
		if _stick.is_empty():
			return
		var tw0 := create_tween()
		var from: float = _stick.k
		tw0.tween_method(func(k: float) -> void:
			if not _stick.is_empty():
				_stick.k = k, from, 0.0, maxf(secs, 0.01))
		tw0.tween_callback(func() -> void: _stick = {})
		return
	if not STICKS.has(_model_name):
		return
	_stick = {"foot": foot, "k": 0.0 if _stick.is_empty() else float(_stick.k)}
	if _skel != null and not _skel.has_node("HandsOff"):
		hands_off(_solids)
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void:
		if not _stick.is_empty():
			_stick.k = k, float(_stick.k), 1.0, maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE)


var _stick := {}


func _plant_stick() -> void:
	if _stick.is_empty() or float(_stick.k) <= 0.001:
		return
	var h := _skel.find_bone("RightHand")
	var local: Vector3 = STICKS.get(_model_name, Vector3.ZERO)
	if h < 0 or local == Vector3.ZERO:
		return
	var k: float = _stick.k
	var xb := _skel.global_transform.basis.orthonormalized()
	var gp := _skel.get_bone_global_pose(h)
	var hand_w := xb * gp.basis.orthonormalized()
	var now := (hand_w * local).normalized()
	var q := Quaternion.IDENTITY.slerp(Quaternion(now, Vector3.DOWN), k)
	var want_w := Basis(q) * hand_w
	var par := _skel.get_bone_parent(h)
	var pb := _skel.get_bone_global_pose(par).basis.orthonormalized() if par >= 0 else Basis()
	_skel.set_bone_pose_rotation(h, (pb.inverse() * (xb.inverse() * want_w)).orthonormalized().get_rotation_quaternion())
	var foot_now := _skel.global_transform * (_skel.get_bone_global_pose(h) * local)
	_move_wrist("Right", ((_stick.foot as Vector3) - foot_now) * k)


## Where the foot of their walking stick is now (world), or their right
## hand's place if they have none.
func stick_foot() -> Vector3:
	var h := _skel.find_bone("RightHand") if _skel != null else -1
	if h < 0:
		return global_position
	var gp := _skel.global_transform * _skel.get_bone_global_pose(h)
	return gp * STICKS.get(_model_name, Vector3.ZERO)


## How far in front of the seat their feet are, sitting on its edge (m):
## the thigh along the seat, the shins down from the knees, a little
## forward. Standing up, that's where they stand.
func seat_feet_ahead() -> float:
	if _skel == null:
		return 0.42 * stature()
	var up := _skel.find_bone("LeftUpLeg")
	var kn := _skel.find_bone("LeftLeg")
	var ft := _skel.find_bone("LeftFoot")
	if up < 0 or kn < 0 or ft < 0:
		return 0.42 * stature()
	var thigh := _skel.get_bone_global_rest(up).origin.distance_to(_skel.get_bone_global_rest(kn).origin)
	var shin := _skel.get_bone_global_rest(kn).origin.distance_to(_skel.get_bone_global_rest(ft).origin)
	return (thigh * 0.95 + shin * sin(deg_to_rad(8.0))) * _skel.global_transform.basis.get_scale().y


## A light in the character's hand (the blank card, a taper, the mark).
## Pass null to take it away. Returns the node so it can be animated.
func hand_light(node: Node3D, right := true) -> Node3D:
	if _hand_glow != null:
		_hand_glow.queue_free()
		_hand_glow = null
	if node == null:
		return null
	var sk := model.find_child("Skeleton3D", true, false) as Skeleton3D
	if sk == null:
		add_child(node)
		node.position = Vector3(0.25, 1.0, 0.25)
		_hand_glow = node
		return node
	var ba := BoneAttachment3D.new()
	ba.bone_name = "RightHand" if right else "LeftHand"
	sk.add_child(ba)
	ba.add_child(node)
	_hand_glow = ba
	return node


## Player A's card case on his right hip (21 December, Gary's model of 20
## December, card_case.glb: a hard leather belt case for a deck, brass
## corners and clasp, two belt loops at its back; Still to Make's "Player A's
## card case"): worn from the moment Bram hands him his first cards (the
## Spark deck, flag first_deck; the box goes into it as the Lantern Duel
## starts) and on through the rest of the game. Hung from the Hips bone so it
## goes with his pelvis, 10 cm high, its top at his belt, on the front of his
## right hip where it curves round (CASE_AT, in his model's own frame,
## measured off his Smart Mesh body's skin: 16 cm from his middle there),
## facing out that way (CASE_TURN). Not at the side: his right hand hangs
## there in the idle, its wrist 3 cm behind where the case's back was, and
## swung through it as he walked (tests/shield_peek.gd prints the hand
## against the case). Player A only: looks B, C and D wait for later (Gary,
## 25 November).
const CARD_CASE := DIR + "card_case.glb"
const CASE_HIGH := 0.10
## The middle of its back, in Player A's model frame (his right is -X, his front +Z).
const CASE_AT := {"player_a": Vector3(-0.132, 0.97, 0.092)}
## How far round from his front it faces (degrees about his up, towards his right).
const CASE_TURN := 55.0


## True once the player has their cards and wears the case for them.
static func wears_case() -> bool:
	return bool(Game.flag("first_deck")) or bool(Game.flag("bram_deck")) or (Game.area != "" and Game.area != "ashford")


## The card case put on (or taken off) Player A's hip.
func wear_case(on := true) -> void:
	var sk := model.find_child("Skeleton3D", true, false) as Skeleton3D if model != null else null
	var had := sk.get_node_or_null("CardCase") if sk != null else null
	if not on:
		if had != null:
			had.queue_free()
		return
	if had != null or sk == null or not CASE_AT.has(_model_name) or not ResourceLoader.exists(CARD_CASE):
		return
	var hb := sk.find_bone("Hips")
	if hb < 0:
		return
	var ba := BoneAttachment3D.new()
	ba.name = "CardCase"
	ba.bone_name = "Hips"
	sk.add_child(ba)
	var m: Node3D = (load(CARD_CASE) as PackedScene).instantiate()
	m.name = "Case"
	# its back (-Z as made, 0.331 deep in its units, the loops) against his
	# hip, its front out to his right; its base half its height under CASE_AT
	var at: Vector3 = CASE_AT[_model_name]
	var turn := Basis(Vector3.UP, -deg_to_rad(CASE_TURN))   # (its front, +Z as made, out to his front-right)
	var back := turn * Vector3(0, 0, -0.331 * 0.5 * CASE_HIGH)
	var want := Transform3D(turn * Basis.from_scale(Vector3.ONE * CASE_HIGH), at - back - Vector3(0, 0.5 * CASE_HIGH, 0))
	m.transform = sk.get_bone_global_rest(hb).affine_inverse() * want
	ba.add_child(m)
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


## Something small put in a hand to stay there as it moves (hand_light), its
## middle on the palm, not on the wrist's joint (18 November, Gary's yes:
## Tam's bread "sits round your wrist like a bracelet": a hand bone's own
## place is the wrist). `lift` m out of the palm (half its thickness, so it
## rests on the skin), `along` m on towards the fingers from the palm's
## middle; its up the way the palm faces, its front along the fingers.
## `turn`: the thing's own turn on the palm (its up, as it's made, the way
## the palm faces when IDENTITY).
func in_palm(node: Node3D, side := "right", lift := 0.0, along := 0.0, turn := Basis.IDENTITY) -> Node3D:
	hand_light(node, side == "right")
	node.transform = palm_local(side) * Transform3D(turn, Vector3(0.0, lift, along))
	return node


## The palm's frame (palm_frame()) in its hand bone's own frame: where on
## the hand bone the palm is, which stays the same however the hand moves.
func palm_local(side: String) -> Transform3D:
	if _skel == null:
		return Transform3D.IDENTITY
	var h := _skel.find_bone(("Left" if side == "left" else "Right") + "Hand")
	if h < 0:
		return Transform3D.IDENTITY
	var bone := _skel.global_transform * _skel.get_bone_global_pose(h)
	var t := bone.affine_inverse() * palm_frame(side)
	return Transform3D(t.basis.orthonormalized(), t.origin)


## The world position of a bone (head, hands), for aiming cameras and lights.
## Where this figure's mouth is, and the way it faces: [point, direction],
## for breath that shows in the cold (Breath). The head's own way, so a
## bowed head breathes down at the ground; the body's if the model's head
## bone points some other way.
const MOUTH_OUT := 0.1    # forward of the head's joint (m, on a grown-up)
const MOUTH_UP := 0.03

func mouth() -> Array:
	var size := _hips / ADULT_HIPS
	var flat := facing()
	if _skel == null:
		return [global_position + Vector3(0, 1.55 * size, 0) + flat * MOUTH_OUT, flat]
	var i := _skel.find_bone("Head")
	if i < 0:
		return [global_position + Vector3(0, 1.55 * size, 0) + flat * MOUTH_OUT, flat]
	var xf := _skel.global_transform * _skel.get_bone_global_pose(i)
	var out := xf.basis.z.normalized()
	if out.dot(flat) < 0.15:
		out = flat
	return [xf.origin + out * MOUTH_OUT * size + xf.basis.y.normalized() * MOUTH_UP * size, out]


## Their mouth, opened (18 November, Gary: "Can we make the players mouth
## move when they are eating the porridge"): `open` 0 (shut, the face as
## modelled) to 1. The models have no jaw bone and no face shapes, so the
## skin itself is moved, in the game's own character shader
## (assets/shaders/character_nm.gdshader: jaw_open and the rest). `lips`:
## where the lips meet, in the Head bone's own frame (m), told once; left
## out, the model's own (MOUTHS). The shader is told where the mouth is
## every frame it's open, as the head is drawn (after its own turn and dip:
## _set_jaw, in the skeleton's pass).
##
## (18 November, later; Gary's yes to "Mouths: moving when anyone talks".)
## That morning only a model with a normal map wore the shader (the hero
## and Tobin), so only they had a mouth to move. Every character model's
## material is the same plain one (its colour, its metal-roughness picture,
## nothing else: tests/face_sheet.gd lists them), which the shader lights
## the same, so the first time a figure's mouth is to move its skin is
## given the shader (_own_skin), in a material of its own: two farmers from
## one model don't share a mouth. A model whose lips aren't in MOUTHS has no
## mouth to move, and nothing changes on it.
var _jaw := 0.0
var _jaw_lips := Vector3(0.0, 0.045, 0.17)
var _jaw_mats: Array = []   # [MeshInstance3D, ShaderMaterial] each
var _jaw_looked := false
var _smile := 0.0

## Where each model's lips meet, from the Head bone in the bone's own frame
## (m: x across the face, y up it, z out of it), and how far a corner of the
## mouth is from its middle. Read off each face square on and from the side,
## ruled in centimetres from the bone (tests/face_sheet.gd,
## tools/face_grid.py), and checked on a still of the mouth opened.
## And how big the face is against the hero's (a child's is four fifths of
## his): the shader's distances are his.
const MOUTHS := {
	# (26 November: his Smart Mesh head. Tripo's rig has the Head bone at the
	# base of the skull, 6.6 cm higher in him than the AssetFurnace-fitted one
	# it replaced, so his lips are under it now, as Hale's are: off his skin's
	# profile, the nose's tip level with the bone 13.8 cm ahead, the lips
	# meeting 3.4 cm under it, the chin's front 5.8 under. His face is
	# shorter than the one the shader's distances were measured on, 4.1 cm
	# from the lips to under the chin where that was 4.9: at 1.0 the jaw's
	# drop reached the skin under his chin and drew it down through the front
	# of his neck, a grey scribble under the jaw as he spoke; at 0.75 the
	# neck is still, open and wide: tests/face_sheet.tscn -- <dir> open player_a)
	"player_a": [Vector3(0.0, -0.034, 0.121), 0.025, 0.75],
	# (21 December: his Smart Mesh head, on Tripo's own rig, the Head bone at
	# the base of the skull as the coat Bram's is: his lips 2.1 cm over it and
	# 14.3 cm ahead, under his moustache, the nose's tip 5.8 cm over it and
	# 17.3 ahead; measured off his mesh and a still of his face)
	"bram": [Vector3(0.0, 0.021, 0.143), 0.022, 1.0],
	# (Bram in his coat, the snow. 27 November: his Smart Mesh head, on
	# Tripo's own rig, the Head bone at the base of the skull as Player A's
	# is. His moustache and beard stand out past his lips, so the profile
	# can't find them: they're found by their paint, the red of the lower
	# lip and the dark line over it, 2 cm over the bone and 12.6 cm ahead of
	# it, the nose's tip 5.6 cm over it; and his face is 1.1 cm to his right
	# of the bone's line, so the mouth is too. tests/face_sheet.tscn open)
	"bram_coat": [Vector3(-0.011, 0.020, 0.126), 0.026, 1.0],
	# (30 December: his Smart Mesh head, on Tripo's own rig, the Head bone at the base of the
	# skull: off his paint laid front on and his profile, ruled in centimetres from the bone, his
	# lips meet 0.75 cm over it and 11.9 ahead, half a centimetre to his right of its line, the
	# nose's tip 3.8 over and 14 ahead. The same for Krell and the Sun Guard below)
	"corin": [Vector3(-0.005, 0.0075, 0.119), 0.029, 0.95],
	"tilly": [Vector3(0.0, -0.003, 0.13), 0.019, 0.8],
	"nell": [Vector3(0.0, -0.02, 0.157), 0.024, 0.95],
	"tam": [Vector3(0.0, 0.064, 0.171), 0.024, 1.0],
	"ned": [Vector3(0.0, 0.066, 0.193), 0.028, 1.0],
	"hob": [Vector3(0.0, 0.035, 0.17), 0.026, 1.0],
	"corin_mam": [Vector3(0.0, 0.024, 0.156), 0.023, 0.95],
	"merchant": [Vector3(0.0, 0.035, 0.185), 0.024, 1.0],
	"trader": [Vector3(0.0, 0.034, 0.17), 0.024, 1.0],
	"farmer": [Vector3(0.0, 0.046, 0.156), 0.024, 1.0],
	"elder": [Vector3(0.0, 0.028, 0.152), 0.023, 0.95],
	"child_b": [Vector3(0.0, 0.045, 0.149), 0.02, 0.85],
	"child_c": [Vector3(0.0, -0.003, 0.13), 0.019, 0.8],
	"tobin": [Vector3(0.0, 0.031, 0.127), 0.017, 0.8],
	"hale": [Vector3(0.0, -0.028, 0.139), 0.024, 1.0],
	"ysa": [Vector3(0.0, 0.021, 0.129), 0.022, 0.95],
	"krell": [Vector3(0.0, -0.0070, 0.095), 0.024, 0.87],
	"enforcer": [Vector3(0.0, 0.0, 0.139), 0.023, 0.95],
	"sun_guard": [Vector3(-0.0065, -0.0087, 0.109), 0.023, 0.9],
	"refugee": [Vector3(0.0, 0.004, 0.16), 0.023, 0.95],
}


## Each hand of a model whose fingers the shader can close (18 November,
## Gary's yes: "let the hero's fingers bend"; jaw.gdshaderinc's hand_curl):
## in its Hand bone's own frame, the middle of its knuckle line, the way the
## fingers go, the way the palm faces, the fingers' length and the hand's
## half width (m). Read off his skin (his finger bones are in a heap at the
## knuckles: no use): the far end of the hand from the wrist, the knuckles
## 53 hundredths of the way there, the fingers' spread across, the palm's
## side as palm_frame() has it.
const HANDS := {
	"player_a": {
		# (26 November, his Smart Mesh hands, whose finger bones lie along the
		# fingers: the middle of the four knuckle joints, the way the first two
		# finger bones run, the palm's side as palm_frame() has it, and the
		# fingers' length and spread off the skin those bones hold)
		"left": [Vector3(0.0169, -0.0881, 0.0172), Vector3(-0.397, -0.918, -0.020), Vector3(-0.904, 0.394, -0.167), 0.090, 0.055],
		"right": [Vector3(-0.0181, -0.0990, 0.0301), Vector3(0.280, -0.960, -0.002), Vector3(0.929, 0.272, -0.251), 0.089, 0.054],
	},
}
var _hand_close := {"left": 0.0, "right": 0.0}
## (closed further than this, his fingertips fold into his palm: the
## fingers are bent as one, his model has no joints in them to bend at)
const HAND_MOST := 0.8
var _hands_were := false

## Closes a hand (0 open, as modelled; 1 a fist) over `secs`: the fingers
## curl round towards the palm (on what's in it). Nothing on a model whose
## hands aren't in HANDS.
func close_hand(side: String, amount: float, secs := 0.3) -> void:
	if not HANDS.has(_model_name):
		return
	_own_skin()
	var key := "hand_tween_" + side
	if has_meta(key):
		var old = get_meta(key)
		if old is Tween and (old as Tween).is_valid():
			(old as Tween).kill()
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void: _hand_close[side] = k, float(_hand_close[side]), clampf(amount, 0.0, HAND_MOST), maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE)
	set_meta(key, tw)


## How closed a hand is now (0..1).
func hand_closed(side: String) -> float:
	return float(_hand_close.get(side, 0.0))


func _set_hands() -> void:
	var any := float(_hand_close.left) > 0.0 or float(_hand_close.right) > 0.0
	if not any and not _hands_were:
		return
	_hands_were = any
	var spec: Dictionary = HANDS.get(_model_name, {})
	for side in ["left", "right"]:
		var g := float(_hand_close[side])
		var suf := "_l" if side == "left" else "_r"
		var e = spec.get(side)
		var hb := _skel.find_bone(("Left" if side == "left" else "Right") + "Hand") if _skel != null else -1
		if e == null or hb < 0:
			continue
		var bone := _skel.global_transform * _skel.get_bone_global_pose(hb)
		var f: Vector3 = (bone.basis * (e[1] as Vector3)).normalized()
		var n: Vector3 = (bone.basis * (e[2] as Vector3))
		n = (n - f * n.dot(f)).normalized()
		var at := Transform3D(Basis(f.cross(n), f, n), bone * (e[0] as Vector3))
		for pair: Array in _jaw_mats:
			var mi := pair[0] as MeshInstance3D
			if not is_instance_valid(mi):
				continue
			var m := pair[1] as ShaderMaterial
			var fr := at.affine_inverse() * mi.global_transform
			m.set_shader_parameter("grip" + suf, g)
			m.set_shader_parameter("hand_frame" + suf, fr)
			m.set_shader_parameter("hand_back" + suf, fr.affine_inverse())
			m.set_shader_parameter("hand_size" + suf, Vector2(float(e[3]), float(e[4])))


## Has this model a mouth that can be moved?
func has_mouth() -> bool:
	return MOUTHS.has(_model_name)


func jaw(open: float, lips := Vector3.INF) -> void:
	if lips != Vector3.INF:
		_jaw_lips = lips
	elif not _jaw_looked and MOUTHS.has(_model_name):
		_jaw_lips = (MOUTHS[_model_name] as Array)[0]
	_own_skin()
	_jaw = clampf(open, 0.0, 1.0)
	if _jaw <= 0.0:
		for pair: Array in _jaw_mats:
			(pair[1] as ShaderMaterial).set_shader_parameter("jaw_open", 0.0)


## A smile, 0 (the face as modelled) to 1: the corners of the mouth up and
## out, the cheeks lifted (the shader's `smile`). Below 0, to -3: the smile a
## face was made with going off it (Corin's, on the wall: AshfordDay.corin_hold).
func smile(k: float) -> void:
	if not has_mouth():
		return
	if not _jaw_looked:
		_jaw_lips = (MOUTHS[_model_name] as Array)[0]
	_own_skin()
	_smile = clampf(k, -3.0, 1.0)
	if is_zero_approx(_smile):
		for pair: Array in _jaw_mats:
			(pair[1] as ShaderMaterial).set_shader_parameter("smile", 0.0)


func smile_now() -> float:
	return _smile if not _jaw_mats.is_empty() else 0.0


## Where each eye is, and how big its opening (2 December, night, Gary:
## "Players eyes are already open when he is in bed"): [one eye's middle, the
## other's, half the opening's width and height], metres in the Head bone's
## frame (x across, y up, z out of the face), as MOUTHS' lips are. Read off
## Player A's own skin (his face's paint laid front on from the Head bone) and
## then put right on his face as it's drawn (tests/face_sheet.tscn -- <dir>
## lids player_a, with the almonds outlined: they came out 3 mm low): the
## openings' middles 28.3 mm to his right and 32.8 to his left (his face sits
## a little to his left of the bone's line), 31.9 and 31.1 mm over it, 10.2 cm
## ahead of it; 21 mm corner to corner, 9 lid to lid. The almond drawn is a
## little bigger, so the corners are covered.
const EYES := {
	"player_a": [Vector3(-0.0283, 0.0319, 0.102), Vector3(0.0328, 0.0311, 0.101), Vector2(0.0113, 0.0052)],
	# (29 December: the rest of the cast, off tests/face_eyes.tscn's stills ruled
	# in centimetres from the lips; then how far over the eyes the brows are (m),
	# and the skin's own colour round them, for the lids)
	"bram": [Vector3(-0.0370, 0.0885, 0.119), Vector3(0.0270, 0.0875, 0.119), Vector2(0.0135, 0.0050), 0.017, Color(0.50, 0.32, 0.22)],
	"bram_coat": [Vector3(-0.0520, 0.0690, 0.102), Vector3(0.0120, 0.0675, 0.102), Vector2(0.0140, 0.0055), 0.015, Color(0.42, 0.25, 0.17)],
	# (30 December: his, Krell's and the Sun Guard's Smart Mesh faces, measured as their lips are)
	"corin": [Vector3(-0.0388, 0.0694, 0.111), Vector3(0.0295, 0.0698, 0.111), Vector2(0.0120, 0.0050), 0.017, Color(0.58, 0.35, 0.28)],
	"krell": [Vector3(-0.0367, 0.0582, 0.080), Vector3(0.0329, 0.0575, 0.080), Vector2(0.0125, 0.0055), 0.016, Color(0.48, 0.33, 0.28)],
	"sun_guard": [Vector3(-0.0385, 0.0585, 0.099), Vector3(0.0275, 0.0585, 0.099), Vector2(0.0120, 0.0045), 0.014, Color(0.42, 0.28, 0.22)],
	"tilly": [Vector3(-0.0360, 0.0515, 0.106), Vector3(0.0280, 0.0520, 0.106), Vector2(0.0140, 0.0078), 0.018, Color(0.62, 0.41, 0.30)],
	"nell": [Vector3(-0.0350, 0.0470, 0.133), Vector3(0.0310, 0.0465, 0.133), Vector2(0.0130, 0.0055), 0.019, Color(0.42, 0.25, 0.17)],
	"tam": [Vector3(-0.0420, 0.1305, 0.147), Vector3(0.0320, 0.1305, 0.147), Vector2(0.0140, 0.0050), 0.020, Color(0.70, 0.46, 0.36)],
	"ned": [Vector3(-0.0220, 0.1430, 0.169), Vector3(0.0500, 0.1330, 0.169), Vector2(0.0135, 0.0060), 0.019, Color(0.49, 0.30, 0.24)],
	"hob": [Vector3(-0.0430, 0.1050, 0.146), Vector3(0.0360, 0.1050, 0.146), Vector2(0.0140, 0.0050), 0.019, Color(0.38, 0.24, 0.17)],
	"corin_mam": [Vector3(-0.0370, 0.0890, 0.132), Vector3(0.0300, 0.0885, 0.132), Vector2(0.0120, 0.0050), 0.017, Color(0.34, 0.24, 0.21)],
	"merchant": [Vector3(-0.0430, 0.0975, 0.161), Vector3(0.0280, 0.0985, 0.161), Vector2(0.0135, 0.0055), 0.017, Color(0.38, 0.22, 0.12)],
	"trader": [Vector3(-0.0350, 0.1075, 0.146), Vector3(0.0290, 0.1080, 0.146), Vector2(0.0130, 0.0050), 0.012, Color(0.58, 0.40, 0.30)],
	"farmer": [Vector3(-0.0340, 0.1075, 0.132), Vector3(0.0290, 0.1080, 0.132), Vector2(0.0130, 0.0055), 0.014, Color(0.58, 0.38, 0.30)],
	"elder": [Vector3(-0.0370, 0.0865, 0.128), Vector3(0.0300, 0.0865, 0.128), Vector2(0.0120, 0.0050), 0.017, Color(0.35, 0.25, 0.23)],
	"child_b": [Vector3(-0.0320, 0.0960, 0.125), Vector3(0.0300, 0.0960, 0.125), Vector2(0.0145, 0.0070), 0.020, Color(0.67, 0.46, 0.37)],
	"child_c": [Vector3(-0.0360, 0.0515, 0.106), Vector3(0.0280, 0.0520, 0.106), Vector2(0.0140, 0.0078), 0.018, Color(0.62, 0.41, 0.30)],
	"tobin": [Vector3(-0.0320, 0.0895, 0.103), Vector3(0.0330, 0.0900, 0.103), Vector2(0.0125, 0.0080), 0.017, Color(0.38, 0.21, 0.15)],
	"hale": [Vector3(-0.0360, 0.0355, 0.115), Vector3(0.0260, 0.0350, 0.115), Vector2(0.0130, 0.0050), 0.013, Color(0.52, 0.33, 0.27)],
	"ysa": [Vector3(-0.0340, 0.0830, 0.105), Vector3(0.0280, 0.0835, 0.105), Vector2(0.0130, 0.0075), 0.016, Color(0.50, 0.31, 0.21)],
}
var _lids := 0.0
var _lids_tw: Tween


func has_lids() -> bool:
	return EYES.has(_model_name) and has_mouth()


# ---------------------------------------------------------- the living face ---

## (29 December, Gary: "Especially with our models so they actually look and act
## more real especially with the dioloige bits". Seen close, as a talk's filmed
## now (TalkCam), the faces were painted dolls': nobody had blinked since the
## game began, and nothing over the mouth ever moved.) Everyone whose eyes are
## known (EYES) blinks, every few seconds and rather more as they talk, now and
## then twice; their brows move with what they say; their head goes a little with
## the words; and a line can say how it's felt ({"say": ..., "feel": "hurt"},
## World.run_steps). Not while a scene has their eyes shut or their face set by
## hand. `face_life` false: the before.
static var face_life := true


## A hand sent from one thing to the next, or turned from one way to the next, goes
## there (_reach, palm); false: it was there in the next picture.
static var go_over := true
## An elbow kept to one side of its arm, a forearm turned the way one goes, an arm let
## down gently (29 December: _aim_elbow, _roll_way); false: as they were.
static var arms_steady := true


## Everybody as they were before 29 December, while `on`: nobody blinks, frowns or
## nods, no light gets into their skin, and they turn round the old way. The Night
## of the White Sky keeps them so (Gary signed it off as it was). Its arms aren't
## kept: on 30 December he said yes to `arms_steady` there, and then to one pose
## going into the next as it does everywhere else (`settle`, `go_over`): Bram's arms
## started sharply 64 times in it, and do 8 now, five of them blows landing on him.
static func as_signed_off(on: bool) -> void:
	face_life = not on
	ease_turns = not on
	clear_down_in = 0.07 if on else 0.05
	RenderingServer.global_shader_parameter_set("skin_through", 0.0 if on else 0.6)
const BLINK_EVERY := Vector2(2.4, 6.0)
const BLINK_TALKING := Vector2(1.5, 3.8)
const BLINK_DOWN := 0.07
const BLINK_SHUT := 0.035
const BLINK_UP := 0.13
const FACE_NEAR := 16.0      # nobody further from the camera than this has their face moved (m)
## How a line's felt: [brows up, brows in (over 0 worried, under 0 cross), smile, eyes narrowed,
## the chin down (degrees; under 0, up), the head tipped to one side (degrees), the jaw let drop].
## (1 January 2027, Gary: "Try and show emotion on all characters faces". The brows and the
## corners of a mouth move four or five millimetres, and across a green that's nothing: what's
## read from there is how a head's held. So every feeling has the head's part in it as well:
## down for grief and for a glare, back for a shock, cocked for a question.)
const FEELS := {
	"warm": [0.3, 0.15, 0.6, 0.04, 1.0, 3.5, 0.0],
	"glad": [0.55, 0.0, 0.9, 0.06, -2.5, 2.0, 0.0],
	"sly": [0.35, -0.3, 0.6, 0.2, 2.0, -5.0, 0.0],
	"cocky": [0.55, -0.15, 0.75, 0.08, -4.0, 3.0, 0.0],
	"hurt": [0.15, 1.0, -0.7, 0.08, 4.5, 2.5, 0.0],
	"sad": [-0.05, 0.85, -0.85, 0.14, 7.0, 1.5, 0.0],
	"worried": [0.35, 1.0, -0.45, 0.0, 2.0, 4.0, 0.0],
	"cross": [-0.4, -1.0, -0.55, 0.16, 3.5, 0.0, 0.0],
	"hard": [-0.3, -0.6, -0.4, 0.18, 2.5, 0.0, 0.0],
	"shock": [1.0, 0.4, -0.3, 0.0, -4.5, 0.0, 0.22],
	"asks": [0.65, 0.2, 0.0, 0.0, 0.5, 5.0, 0.0],
	"loud": [0.55, -0.1, 0.2, 0.0, -3.0, 0.0, 0.0],
	# (listening, and turning it over)
	"thinks": [-0.1, 0.35, -0.15, 0.1, 3.0, -3.0, 0.0],
	# (fond, and not saying so: Corin and the hero, all day)
	"fond": [0.2, 0.45, 0.4, 0.06, 2.0, 4.5, 0.0],
	"plain": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
}
## What's seen on someone listening, for what's said to them with that feeling (theirs to
## answer it with, milder: HEARD_K): `hears()`. A line can say otherwise: {"hears": "hurt"}.
const HEARS := {"warm": "warm", "glad": "warm", "sly": "asks", "cocky": "warm", "hurt": "worried", "sad": "sad",
	"worried": "worried", "cross": "worried", "hard": "thinks", "shock": "shock", "asks": "thinks", "loud": "asks",
	"thinks": "thinks", "fond": "fond", "plain": "plain", "": "plain"}
const HEARD_K := 0.75
## A face with few points in it moves less of itself for the same pull: how many times
## harder its brows and the corners of its mouth are drawn (the hero's has a third of the
## points Corin's has, 2,031 against 5,881, and three quarters of the size: at 1.0 not one
## of his looks could be told from another. tests/hero_look_peek.tscn)
const FACE_PULL := {"player_a": [2.1, 1.7]}
## Faces made smiling: how many times harder a look has to pull to take it off (Corin's,
## on the wall, takes 2.6: AshfordDay.corin_hold. 29 December, the critic's 8: he smiled
## all through "Tonight. Ask me tonight.". 30 December: his Smart Mesh face was made with half
## that smile: at 4.0 "You needn't say it like it's a smell" turned his mouth right down at the
## corners)
const MADE_SMILING := {"corin": 1.6}
const FEEL_KEPT := 7.0       # a look's kept this long after its line began, or till the next (s)
var _blink_t := -1.0         # how far into a blink (s); under 0, none
var _blink_wait := 1.0
var _blink_twice := false
var blinks := 0
var _brow := Vector2.ZERO    # up, in: as drawn
var _brow_to := Vector2.ZERO
var _brow_v := Vector2.ZERO
var _brow_by_hand := false
var _feel: Array = FEELS.plain
var _feel_k := 0.0           # how much of it's come up
var _feel_gain := 1.0        # how strongly it's worn (their own: 1; something heard: HEARD_K)
var _feel_pitch := 0.0       # the head's part of it, as it is now (degrees: chin down, and tipped)
var _feel_tilt := 0.0
var _feel_jaw := 0.0
var feels := 0               # how many looks they've been given (the tests')
var feel_now := ""           # the last one
var _feel_smile := 0.0       # what of the smile is its
var _narrow := 0.0
var _beat := 0.0             # the words' weight, smoothed (the brows' and the head's)
var _beat_v := 0.0
var _speech_pitch := 0.0


## The brows set by hand (a scene's), or given back to their own life (secs < 0).
func brows(up: float, worry: float, _secs := 0.3) -> void:
	_brow_by_hand = _secs >= 0.0
	_brow_to = Vector2(up, worry)
	if _secs <= 0.0:
		_brow = _brow_to
	_own_skin()
	_brow_push()


## How they feel what they're saying now ("" or "plain": nothing). `gain`: how strongly.
func feel(how: String, gain := 1.0) -> void:
	var to: Array = FEELS.get(how, FEELS.plain)
	if to != _feel and to != FEELS.plain:
		_feel_k = minf(_feel_k, 0.35)   # (from one look to the next, by way of neither)
	if to != FEELS.plain:
		_feel = to
		_feel_gain = gain
		feels += 1
		feel_now = how
	_feel_left = FEEL_KEPT if to != FEELS.plain else 0.0


## What shows on them as they hear a line felt that way (`heard`, or the look itself if
## the line names one for them: `as_is`).
func hears(heard: String, as_is := false) -> void:
	var how := heard if as_is else String(HEARS.get(heard, "plain"))
	if how == "plain" or how == "":
		return
	feel(how, HEARD_K)

var _feel_left := 0.0


func _brow_push() -> void:
	var y := 0.106
	if EYES.has(_model_name):
		var e: Array = EYES[_model_name]
		y = (((e[0] as Vector3).y + (e[1] as Vector3).y) * 0.5 - (MOUTHS[_model_name] as Array)[0].y) / _mouth_size() + (float(e[3]) if e.size() > 3 else 0.0158) / _mouth_size()
	var pull := float((FACE_PULL.get(_model_name, [1.0, 1.0]) as Array)[0])
	for pair: Array in _jaw_mats:
		var m := pair[1] as ShaderMaterial
		m.set_shader_parameter("brow_up", _brow.x * pull)
		m.set_shader_parameter("brow_in", _brow.y * pull)
		m.set_shader_parameter("brow_y", y)


## Which side their head tips to (each of them their own, always the same).
func _tilt_side() -> float:
	return -1.0 if (_model_name.hash() & 1) == 1 else 1.0


## Near enough for their eyes to be seen (m, of the camera): wet, with the light
## caught in them (jaw.gdshaderinc's eye_here).
const EYE_NEAR := 5.0
var _eye_live := false


func _eye_wet(on: bool) -> void:
	if on == _eye_live:
		return
	_eye_live = on
	if on:
		_eyes_placed()
	for pair: Array in _jaw_mats:
		(pair[1] as ShaderMaterial).set_shader_parameter("eye_k", 1.0 if on else 0.0)


func _face_near() -> bool:
	var v := get_viewport()
	var c := v.get_camera_3d() if v != null else null
	return c != null and is_visible_in_tree() and c.global_position.distance_squared_to(global_position) < FACE_NEAR * FACE_NEAR


func _face_step(delta: float) -> void:
	if not face_life or not has_lids() or delta <= 0.0:
		return
	if not _face_near():
		if _eye_live:
			_eye_wet(false)
		# (too far off for a face: the head's part of a look eases away with it)
		_feel_pitch = move_toward(_feel_pitch, 0.0, delta * 12.0)
		_feel_tilt = move_toward(_feel_tilt, 0.0, delta * 12.0)
		_feel_jaw = 0.0
		return
	_eye_wet(get_viewport().get_camera_3d().global_position.distance_squared_to(bone_pos("Head")) < EYE_NEAR * EYE_NEAR)
	delta = minf(delta, 0.05)
	# ---- the feeling, and the weight of the words
	var on := _talk_on or talking
	_feel_left -= delta
	_feel_k = move_toward(_feel_k, 1.0 if _feel_left > 0.0 else 0.0, delta * (3.5 if _feel_left > 0.0 else 1.6))
	var b := _spring(_beat, _talk_k, _beat_v, 0.16, delta)
	_beat = b[0]
	_beat_v = b[1]
	_speech_pitch = _beat * SPEECH_NOD if on or _beat > 0.01 else 0.0
	var fk := _feel_k * _feel_gain
	# (the head's part: eased, slower than the brows, as a head is)
	var ease_h := 1.0 - exp(-delta * 5.0)
	_feel_pitch = lerpf(_feel_pitch, (float(_feel[4]) if _feel.size() > 4 else 0.0) * fk, ease_h)
	_feel_tilt = lerpf(_feel_tilt, (float(_feel[5]) if _feel.size() > 5 else 0.0) * fk * _tilt_side(), ease_h)
	_feel_jaw = move_toward(_feel_jaw, (float(_feel[6]) if _feel.size() > 6 else 0.0) * fk, delta * 1.6)
	if not _brow_by_hand:
		_brow_to = Vector2(float(_feel[0]) * fk + _beat * 0.7, float(_feel[1]) * fk)
	var bx := _spring(_brow.x, _brow_to.x, _brow_v.x, 0.12, delta)
	var by := _spring(_brow.y, _brow_to.y, _brow_v.y, 0.2, delta)
	var was := _brow
	_brow = Vector2(bx[0], by[0])
	_brow_v = Vector2(bx[1], by[1])
	if _brow.length() < 0.004 and _brow_to == Vector2.ZERO:
		_brow = Vector2.ZERO
	if not _brow.is_equal_approx(was) or (_brow != Vector2.ZERO and _jaw_mats.is_empty()):
		_own_skin()
		_brow_push()
	# (their smile's a scene's to set: this has it only when nobody else does)
	var sm := float(_feel[2]) * fk
	if sm < 0.0:
		sm *= float(MADE_SMILING.get(_model_name, 1.0))
	if is_equal_approx(_smile, _feel_smile) and not is_equal_approx(sm, _feel_smile):
		smile(sm)
		_feel_smile = _smile
	# ---- the lids
	_narrow = move_toward(_narrow, float(_feel[3]) * fk, delta * 1.2)
	if (_lids_tw != null and _lids_tw.is_valid() and _lids_tw.is_running()) or _lids_held:
		_blink_t = -1.0
		return
	if _blink_t < 0.0:
		_blink_wait -= delta
		if _blink_wait <= 0.0:
			_blink_t = 0.0
			blinks += 1
			_eyes_placed()
			_blink_twice = not _blink_twice and randf() < 0.16
			var ev := BLINK_TALKING if on else BLINK_EVERY
			_blink_wait = 0.09 if _blink_twice else randf_range(ev.x, ev.y)
	else:
		_blink_t += delta
	var k := 0.0
	if _blink_t >= 0.0:
		if _blink_t < BLINK_DOWN:
			k = smoothstep(0.0, 1.0, _blink_t / BLINK_DOWN)
		elif _blink_t < BLINK_DOWN + BLINK_SHUT:
			k = 1.0
		else:
			k = 1.0 - smoothstep(0.0, 1.0, (_blink_t - BLINK_DOWN - BLINK_SHUT) / BLINK_UP)
			if _blink_t >= BLINK_DOWN + BLINK_SHUT + BLINK_UP:
				_blink_t = -1.0
				k = 0.0
	k = maxf(k, _narrow)
	if not is_equal_approx(k, _lids):
		_eyes_placed()
		_set_lids(k)

## How far the head dips on the loudest word (degrees).
const SPEECH_NOD := 2.6
var _lids_held := false      # a scene has their eyes shut (eyes_shut)


## Their eyes shut (1) or open (0), over `secs` (0: at once): drawn lids
## (jaw.gdshaderinc's lid_shade), on a face EYES knows. Nothing elsewhere.
func eyes_shut(k: float, secs := 0.0) -> void:
	if not has_lids():
		return
	_eyes_placed(true)
	if _lids_tw != null and _lids_tw.is_valid():
		_lids_tw.kill()
	k = clampf(k, 0.0, 1.0)
	if _lids_held and k <= 0.0:
		_blink_wait = maxf(_blink_wait, secs + 2.2)      # (opened: they look before they blink)
	_lids_held = k > 0.0
	if secs <= 0.0:
		_set_lids(k)
		return
	_lids_tw = create_tween()
	_lids_tw.tween_method(_set_lids, _lids, k, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT if k < _lids else Tween.EASE_IN_OUT)


## Where their eyes are, told to the skin (once, unless `again`). It leaves the
## lids as a scene has them: (29 December, the bot: the first look at a sleeping
## face had opened his eyes in bed.)
var _eyes_told := false
func _eyes_placed(again := false) -> void:
	if _eyes_told and not again and not _jaw_mats.is_empty():
		return
	_eyes_told = true
	if not _jaw_looked:
		_jaw_lips = (MOUTHS[_model_name] as Array)[0]
	_own_skin()
	var e: Array = EYES[_model_name]
	var size := _mouth_size()
	for pair: Array in _jaw_mats:
		var m := pair[1] as ShaderMaterial
		m.set_shader_parameter("lid_a", ((e[0] as Vector3) - _jaw_lips) / size)
		m.set_shader_parameter("lid_b", ((e[1] as Vector3) - _jaw_lips) / size)
		m.set_shader_parameter("lid_half", (e[2] as Vector2) / size)
		if e.size() > 4:
			m.set_shader_parameter("lid_col", e[4])


func _set_lids(k: float) -> void:
	_lids = k
	for pair: Array in _jaw_mats:
		(pair[1] as ShaderMaterial).set_shader_parameter("lids", k)
	if k > 0.0:
		_set_jaw()


func lids_now() -> float:
	return _lids if not _jaw_mats.is_empty() else 0.0


## Sweat on their face and neck (3 December, night, Gary's "3": the hero
## waking from the nightmare in the attic): 0 dry to 1 soaked, over `secs`
## (0: at once). The skin's shine and beads standing on it, drawn by
## jaw.gdshaderinc's sweat_here and sweat_bead in the mouth's frame, so on a
## face MOUTHS knows; nothing elsewhere.
var _sweat := 0.0
var _sweat_tw: Tween


func sweat(k: float, secs := 0.0) -> void:
	if not has_mouth():
		return
	if not _jaw_looked:
		_jaw_lips = (MOUTHS[_model_name] as Array)[0]
	_own_skin()
	_wet_hair_on()
	if _sweat_tw != null and _sweat_tw.is_valid():
		_sweat_tw.kill()
	k = clampf(k, 0.0, 1.0)
	if secs <= 0.0:
		_set_sweat(k)
		return
	_sweat_tw = create_tween()
	_sweat_tw.tween_method(_set_sweat, _sweat, k, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _set_sweat(k: float) -> void:
	_sweat = k
	for pair: Array in _jaw_mats:
		(pair[1] as ShaderMaterial).set_shader_parameter("sweat", k)
	if k > 0.0:
		_set_jaw()


func sweat_now() -> float:
	return _sweat if not _jaw_mats.is_empty() else 0.0


## The front of the hair wet with it, stuck down to the forehead (3 December,
## night, Gary's "3 yes"): on the model WetHair was measured off (the hero),
## its texture handed to the shader once (jaw.gdshaderinc's wet_hair), as wet
## as the sweat says. Nothing on any other model.
const WetHair = preload("res://scripts/world/wet_hair.gd")
var _hair_wet_set := false


func _wet_hair_on() -> void:
	if _hair_wet_set or _model_name != WetHair.MODEL:
		return
	_hair_wet_set = true
	var tex := WetHair.texture()
	for pair: Array in _jaw_mats:
		var m := pair[1] as ShaderMaterial
		m.set_shader_parameter("wet_hair_tex", tex)
		m.set_shader_parameter("wet_hair_row", WetHair.ROW)


## A drop of sweat running down the side of their face (3 December, night,
## Gary's "2 yes"), from under the hair at the temple to the jaw (WetHair's
## DRIP_PLUS or DRIP_MINUS: `side` +1 or -1 of the mouth's frame, the face's
## x; face_side_to says which faces a place), over `secs`, in fits and starts
## as a drop does (DRIP_FITS stops on the way); then off the jaw, and the wet
## line it leaves dries over DRIP_DRY. The hero only.
const DRIP_FITS := 3.0
const DRIP_DRY := 5.0
var _drip := -1.0
var _drip_tw: Tween


func drip(side: int, secs := 2.8) -> void:
	if not has_mouth() or _model_name != WetHair.MODEL:
		return
	if not _jaw_looked:
		_jaw_lips = (MOUTHS[_model_name] as Array)[0]
	_own_skin()
	var pts: Array = WetHair.DRIP_PLUS if side >= 0 else WetHair.DRIP_MINUS
	var nrm: Array = WetHair.DRIP_PLUS_N if side >= 0 else WetHair.DRIP_MINUS_N
	for pair: Array in _jaw_mats:
		var m := pair[1] as ShaderMaterial
		m.set_shader_parameter("drip_p", PackedVector3Array(pts))
		m.set_shader_parameter("drip_n", PackedVector3Array(nrm))
		m.set_shader_parameter("drip_left", 1.0)
	if _drip_tw != null and _drip_tw.is_valid():
		_drip_tw.kill()
	_set_drip(0.0)
	_drip_tw = create_tween()
	# (its speed rising and falling: near stopping DRIP_FITS times on the way,
	# never going back)
	_drip_tw.tween_method(func(u: float) -> void:
		_set_drip(clampf(u - sin(u * TAU * DRIP_FITS) / (TAU * DRIP_FITS) * 0.9, 0.0, 1.0)), 0.0, 1.0, secs)
	_drip_tw.tween_method(func(k: float) -> void:
		for pair: Array in _jaw_mats:
			(pair[1] as ShaderMaterial).set_shader_parameter("drip_left", k), 1.0, 0.0, DRIP_DRY).set_trans(Tween.TRANS_SINE)
	_drip_tw.tween_callback(_set_drip.bind(-1.0))


func _set_drip(k: float) -> void:
	_drip = k
	for pair: Array in _jaw_mats:
		(pair[1] as ShaderMaterial).set_shader_parameter("drip", k)
	if k >= 0.0:
		_set_jaw()


## How far down its path the drop is (0..1; -1: none).
func drip_now() -> float:
	return _drip if not _jaw_mats.is_empty() else -1.0


## Which side of their face (the mouth frame's x, +1 or -1, as drip takes it)
## faces the place `p` (a camera's, say).
func face_side_to(p: Vector3) -> int:
	if _skel == null or _skel.find_bone("Head") < 0:
		return 1
	var head := _skel.global_transform * _skel.get_bone_global_pose(_skel.find_bone("Head"))
	var across := head.basis.orthonormalized().x
	return 1 if (p - head.origin).dot(across) >= 0.0 else -1


## The character shader on this figure's skin, in materials of its own
## (once: the first time its mouth is to move).
func _own_skin() -> void:
	if _jaw_looked or model == null:
		return
	_jaw_looked = true
	var sh: Shader = load("res://assets/shaders/character_nm.gdshader")
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or mi.skin == null:
			continue
		for si in mi.mesh.get_surface_count():
			var m := mi.get_active_material(si)
			var own: ShaderMaterial = null
			if m is ShaderMaterial and (m as ShaderMaterial).shader == sh:
				own = (m as ShaderMaterial).duplicate() as ShaderMaterial
			elif m is ShaderMaterial and _has_jaw((m as ShaderMaterial).shader):
				# (a shader of its own that moves the jaw too: Bram's coat in
				# the snow, ShardSet.weather, made for him alone; worn as it is)
				own = m as ShaderMaterial
			elif m is StandardMaterial3D and has_mouth() and plain_skin(m as StandardMaterial3D):
				var std := m as StandardMaterial3D
				own = ShaderMaterial.new()
				own.shader = sh
				own.set_shader_parameter("albedo_tex", std.albedo_texture)
				own.set_shader_parameter("mr_tex", std.roughness_texture if std.roughness_texture != null else std.metallic_texture)
				if std.normal_enabled and std.normal_texture != null:
					own.set_shader_parameter("normal_tex", std.normal_texture)
					own.set_shader_parameter("normal_strength", std.normal_scale)
				own.set_shader_parameter("metallic_k", std.metallic)
				own.set_shader_parameter("roughness_k", std.roughness)
			if own != null:
				if MOUTHS.has(_model_name):
					own.set_shader_parameter("mouth_half", float((MOUTHS[_model_name] as Array)[1]) / _mouth_size())
				for k in MOUTH_LOOK.get(_model_name, {}):
					own.set_shader_parameter(k, MOUTH_LOOK[_model_name][k])
				own.set_shader_parameter("mouth_size", _mouth_size())
				mi.set_surface_override_material(si, own)
				_jaw_mats.append([mi, own])
	if not _jaw_mats.is_empty() and _skel != null and not _skel.skeleton_updated.is_connected(_set_jaw):
		_skel.skeleton_updated.connect(_set_jaw)


## Does a shader move a jaw (it has jaw.gdshaderinc's uniforms)?
static func _has_jaw(sh: Shader) -> bool:
	if sh == null:
		return false
	for u: Dictionary in sh.get_shader_uniform_list():
		if String(u.get("name", "")) == "jaw_open":
			return true
	return false


## Is a model's material one the character shader draws the same? (Its
## colour picture and its metal-roughness one, solid, nothing lit of its
## own, its back faces not drawn.)
static func plain_skin(std: StandardMaterial3D) -> bool:
	return std.albedo_texture != null and std.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not std.emission_enabled \
		and std.cull_mode == BaseMaterial3D.CULL_BACK and not std.ao_enabled and std.albedo_color.is_equal_approx(Color.WHITE) \
		and not std.rim_enabled and not std.clearcoat_enabled and not std.backlight_enabled and not std.subsurf_scatter_enabled


## A mouth's inside drawn darker or lighter than the shader's own, by model
## (jaw.gdshaderinc: mouth_k, how dark; teeth_k, how much upper teeth).
## (21 December, the critic's G6: Bram's Smart Mesh mouth opened from the
## front as a flat pale bar, his white moustache drawn out between the lips
## with the teeth over it and too little dark: darker inside now, the teeth a
## thin line under his upper lip. His jaw's reach is 0.022 in MOUTHS (was
## 0.025). A thin pale fleck stays at his mouth's left corner, wide open: one
## strand of his moustache painted over the corner of his lower lip, drawn
## down with it; narrower or moved over (0.021, 3 mm to his right) it stays,
## so it's his paint, not the jaw's reach. Small at any distance the game
## shows him from.)
const MOUTH_LOOK := {"bram": {"mouth_k": 1.45, "teeth_k": 0.35}}


## How big their face is against the hero's (MOUTHS).
func _mouth_size() -> float:
	if MOUTHS.has(_model_name) and (MOUTHS[_model_name] as Array).size() > 2:
		return clampf(float((MOUTHS[_model_name] as Array)[2]), 0.6, 1.4)
	return 1.0


## How far open it is, 0..1 (0 on a model with no jaw to move).
func jaw_now() -> float:
	return _jaw if not _jaw_mats.is_empty() else 0.0


func _set_jaw() -> void:
	_set_hands()
	if (_jaw <= 0.0 and _feel_jaw <= 0.0 and is_zero_approx(_smile) and _lids <= 0.0 and _sweat <= 0.0 and _drip < 0.0 and _brow == Vector2.ZERO and not _eye_live) or _skel == null:
		return
	var hb := _skel.find_bone("Head")
	if hb < 0:
		return
	# the mouth's own frame, in the world (m): between the lips, x across
	# the face, y up it, z out of it
	var head := _skel.global_transform * _skel.get_bone_global_pose(hb)
	var at := Transform3D(head.basis.orthonormalized(), head * _jaw_lips)
	# (down the face and a little back, as a jaw swings about its hinge)
	var way := at.basis * Vector3(0.0, -1.0, -0.25).normalized()
	# (a smaller face brought up to the hero's size, whose distances the
	# shader's are)
	var grow := Transform3D(Basis().scaled(Vector3.ONE / _mouth_size()), Vector3.ZERO)
	for pair: Array in _jaw_mats:
		var mi := pair[0] as MeshInstance3D
		if not is_instance_valid(mi):
			continue
		var m := pair[1] as ShaderMaterial
		m.set_shader_parameter("jaw_frame", grow * at.affine_inverse() * mi.global_transform)
		m.set_shader_parameter("jaw_way", mi.global_transform.basis.inverse() * way)
		m.set_shader_parameter("jaw_open", maxf(_jaw, _feel_jaw))
		m.set_shader_parameter("smile", _smile * float((FACE_PULL.get(_model_name, [1.0, 1.0]) as Array)[1]))


## Their mouth moving as they talk (Gary's yes, 18 November): opening and
## closing in the run of speech, a syllable five times a second or so, some
## wider than others and a short stop now and then, while `on`; shut again
## when it's told off or after `secs` (a line's length), whichever is first.
## Nothing on a model with no mouth to move, or while it's being opened by
## hand (eating: jaw()).
var _talk_on := false
var _talk_t := 0.0
var _talk_left := 0.0
var _talk_k := 0.0
var _talk_phase := 0.0
const TALK_OPEN := 0.65

## `voice` (18 November, Gary's yes: "mouths open in time with the actual
## voice lines, wider on louder words"): the recording playing for the line
## (VoiceLines.now); the jaw then follows how loud it is moment by moment,
## shut between words, and shuts when it's over. Without one (a line with
## no recording), the made-up pace of speech, for the line's reading time.
func talk_mouth(on: bool, secs := 6.0, voice := {}) -> void:
	if on and not has_mouth():
		return
	_talk_on = on
	_talk_left = secs if on else 0.0
	_voice = voice if on else {}
	if on:
		_talk_phase = randf() * TAU

var _voice := {}
## How wide the jaw opens on the loudest syllables of a recording.
const TALK_OPEN_VOICE := 0.85
## (for the tests: how much the jaw followed a voice, the last line)
var voiced_open := 0.0
var voiced_shut := 0


func _mouth_step(delta: float) -> void:
	if not _talk_on and _talk_k <= 0.0:
		return
	if _talk_on:
		_talk_left -= delta
		if _talk_left <= 0.0:
			_talk_on = false
	var want := 0.0
	var rate := 9.0
	if _talk_on and not _voice.is_empty():
		var lv := VoiceLines.level_of(_voice)
		if lv < 0.0:
			_voice = {}
			_talk_on = false
		else:
			want = TALK_OPEN_VOICE * lv
			rate = 16.0
			voiced_open = maxf(voiced_open, want)
			if lv < 0.05 and _talk_k > 0.2:
				voiced_shut += 1
	elif _talk_on:
		_talk_t += delta
		# syllables, uneven: two beats that drift against each other, and a
		# slower one that shuts the mouth for a moment between words
		var syl := maxf(0.0, sin(_talk_t * 30.0 + _talk_phase)) * (0.62 + 0.38 * sin(_talk_t * 11.3 + _talk_phase * 2.0))
		var word := smoothstep(-0.55, -0.15, sin(_talk_t * 3.7 + _talk_phase * 0.7))
		want = (0.14 + 0.86 * syl) * word * TALK_OPEN
	_talk_k = move_toward(_talk_k, want, delta * rate)
	jaw(_talk_k)


func bone_pos(bone: String) -> Vector3:
	var sk := model.find_child("Skeleton3D", true, false) as Skeleton3D
	if sk == null:
		return global_position + Vector3(0, 1.5, 0)
	var i := sk.find_bone(bone)
	if i < 0:
		return global_position + Vector3(0, 1.5, 0)
	return sk.global_transform * sk.get_bone_global_pose(i).origin


func _process(delta: float) -> void:
	_t += delta
	_mouth_step(delta)
	_face_step(delta)
	# turn towards where we're facing (easing in, but never faster than a
	# person turns: a half turn takes a third of a second, not a frame or two)
	_body_turn_step(delta)
	_life_tick(delta)
	var d := wrapf(_want_yaw + _body_turn - _yaw, -PI, PI)
	var fastest := MAX_TURN_SAT if seat >= 0.0 else MAX_TURN
	if ease_turns:
		# (29 December, Gary: "Corin glitches when he goes to take the letter
		# out of his pocket": he turned at full speed from the first frame, 1.9
		# m/s at the letter he was holding, and stopped as short. A turn
		# gathers and settles now: tests/pose_watch.gd)
		if absf(_yaw - _yaw_was) > 0.0001:
			_yaw_v = 0.0   # (put there by a scene since the last frame)
		var tr := _spring(_yaw, _yaw + d, _yaw_v, TURN_SECS, clampf(delta, 0.0, 0.1))
		_yaw_v = clampf(tr[1], -fastest, fastest)
		_yaw += clampf(float(tr[0]) - _yaw, -fastest * delta, fastest * delta)
		_yaw_was = _yaw
	else:
		_yaw += clampf(d * minf(1.0, delta * TURN_RATE), -fastest * delta, fastest * delta)
	_pivot.rotation = Vector3.ZERO
	_pivot.position = Vector3.ZERO
	if _lying > 0.001:
		# tip over forwards (or backwards) about the feet, flat on the ground
		var tip := _lying * PI * 0.5
		var b := Basis(Vector3.UP, _yaw) * Basis(Vector3.RIGHT, tip if _lie_yaw == 0.0 else -tip)
		_pivot.basis = b
		_pivot.position = Vector3(0, 0.12 * _lying, 0)
	else:
		_pivot.rotation.y = _yaw
	if anim == null:
		return
	if seat >= 0.0 and _seat_settle > 0:
		_seat_settle -= 1   # (placed on the seat just after sitting: that's the seat)
		_seat_at = global_position
	elif seat >= 0.0 and _seat_pose != "astride" and (walking or global_position.distance_to(_seat_at) > 0.3):
		stand(0.0 if not walking else 0.3)   # walked off, or put somewhere else
	if _action == "":
		var want := _base()
		if want != _clip:
			_play(want, 0.25)
		var natural := _gait_pace(_clip)
		if natural > 0.0:
			anim.speed_scale = clampf(pace / natural, 0.5, 1.8) if pace > 0.0 else 1.0
	if _marker != null and _marker.visible:
		_marker.position.y = _marker_y() + sin(_t * 3.0) * 0.06
	if walking or _step_wait > 0.0:
		_footfalls(delta)
	_look_round(delta)


## Watches the two feet while the figure walks and plays a step each time
## one comes down (see `footfall`).
func _footfalls(delta: float) -> void:
	_step_wait = maxf(0.0, _step_wait - delta)
	if not walking or _action != "" or _skel == null or step_on == "none" or not STEP_GAITS.has(_clip):
		_step_up[0] = false
		_step_up[1] = false
		return
	if _step_bones.is_empty():
		_step_bones = [_skel.find_bone("LeftFoot"), _skel.find_bone("RightFoot")]
		if int(_step_bones[0]) < 0 or int(_step_bones[1]) < 0:
			_step_bones = [-2, -2]
	if int(_step_bones[0]) < 0:
		return
	var size := _hips / ADULT_HIPS
	var base := global_position.y
	var xf := _skel.global_transform
	for i in 2:
		var y := (xf * _skel.get_bone_global_pose(int(_step_bones[i])).origin).y - base
		# (where this foot rests: its lowest, let rise slowly so a new clip
		# or a slope finds it again)
		_step_rest[i] = minf(float(_step_rest[i]) + STEP_EASE * delta, y)
		var over: float = y - float(_step_rest[i])
		if over > STEP_LIFT * size:
			_step_up[i] = true
		elif _step_up[i] and over < STEP_DOWN * size:
			_step_up[i] = false
			_step(i)


func _step(i: int) -> void:
	if _step_wait > 0.0:
		return
	var surface := step_on
	# (where this foot is: over the ground the figure stands on)
	var foot := global_position
	if _skel != null and _step_bones.size() > i and int(_step_bones[i]) >= 0:
		foot = _skel.global_transform * _skel.get_bone_global_pose(int(_step_bones[i])).origin
	var at := Vector3(foot.x, global_position.y, foot.z)
	var ground: Node = null
	if surface == "":
		# (asked of the world it's in, each time: there can be two worlds at
		# once, the one behind the title screen and the one being got ready)
		ground = get_parent()
		while ground != null and not ground.has_method("surface_at"):
			ground = ground.get_parent()
		if ground != null:
			surface = String(ground.call("surface_at", at))
	if surface == "" or surface == "none":
		return
	_step_wait = STEP_GAP
	footfall.emit("Left" if i == 0 else "Right", surface)
	# (the world may answer a step with something to see: a puddle's splash)
	if ground != null and ground.has_method("stepped_at"):
		ground.call("stepped_at", at, surface)
	var lead := step_on != "" or _model_name.begins_with("player_")
	Sfx.step(surface, self, _clip == "run", 0.0 if lead else STEP_OTHERS_DB)


## The ground (m/s) a walking clip covers at its own speed on this body; 0
## for a clip that isn't a gait.
## A hand's target is found by its path from the hand: when the thing held is
## handed on (re-parented: the drum from Corin to you, the crate put down),
## the old path finds nothing and the arm would drop to the clip in one frame.
## The path follows the node instead, wherever it now is: checked by
## KeepTargets just before the hands are solved each frame.
class KeepTargets:
	extends SkeletonModifier3D
	var fig: Figure3D

	func _process_modification_with_delta(_delta: float) -> void:
		if is_instance_valid(fig):
			fig._keep_targets()


## An arm kept out of whatever clip is playing while it reaches for
## something (steady(); 22 December, Gary: "Bram's arm changes as he's
## wiping counter in the inn"). A reach puts the hand where it's wanted, but
## the arm is solved from how the clip has it that frame, and how far the
## forearm is rolled comes from the clip: wiping in his standing clip Bram's
## forearm sat 46 to 59 degrees round; the moment he spoke, his talking clip
## turned that arm palm up to gesture, and the same reach and the same
## palm-down hand were made from there by a roll the other way round, close
## to half a turn, which is where "which way round" flips: 110 degrees in one
## frame, and back, as the gesture went (tests/wipe_probe). A steadied arm's
## three bones are put as his standing clip has them before the reach is
## solved each frame, whatever's playing: the rest of him still talks.
class SteadyArm:
	extends SkeletonModifier3D
	var fig: Figure3D

	func _process_modification_with_delta(_delta: float) -> void:
		if is_instance_valid(fig):
			fig._steady_arms()


var _steady := {}   # "left"/"right": {bone index: its rotation in the standing clip}


## Keeps `side`'s arm (upper arm, forearm, hand) as the standing clip has it
## under whatever reach is on it, until steady(side, false); `while_reaching`:
## or until that reach is let go of.
var _steady_reach := {}
func steady(side: String, on := true, while_reaching := false) -> void:
	if _skel == null:
		return
	_steady_reach.erase(side)
	if on and while_reaching:
		_steady_reach[side] = true
	if not on:
		_steady.erase(side)
		return
	var pre := "Left" if side == "left" else "Right"
	var keep := {}
	for bn: String in [pre + "Arm", pre + "ForeArm", pre + "Hand"]:
		var b := _skel.find_bone(bn)
		if b < 0:
			continue
		var q = _clip_rotation("idle", bn)
		keep[b] = q if q is Quaternion else _skel.get_bone_pose_rotation(b)
	_steady[side] = keep
	if not _skel.has_node("SteadyArm"):
		var sa := SteadyArm.new()
		sa.name = "SteadyArm"
		sa.fig = self
		_skel.add_child(sa)
	# (before the hands are solved: modifiers run in order)
	_skel.move_child(_skel.get_node("SteadyArm"), 0)
	for first in ["KeepTargets", "Posture"]:
		if _skel.has_node(first):
			_skel.move_child(_skel.get_node(first), 0)
	settle_first()


func _steady_arms() -> void:
	for side in _steady.keys():
		if _steady_reach.has(side) and not reaching(side):
			_steady.erase(side)
			_steady_reach.erase(side)
			continue
		for b: int in _steady[side]:
			_skel.set_bone_pose_rotation(b, _steady[side][b])


## A bone's rotation at the start of one of their clips (null if the clip
## has none for it).
func _clip_rotation(clip: String, bone: String):
	if anim == null or not anim.has_animation(clip):
		return null
	var a := anim.get_animation(clip)
	for i in a.get_track_count():
		if a.track_get_type(i) != Animation.TYPE_ROTATION_3D:
			continue
		var path := a.track_get_path(i)
		if path.get_subname_count() > 0 and String(path.get_subname(path.get_subname_count() - 1)) == bone:
			return a.rotation_track_interpolate(i, 0.0)
	return null


## A hand turned to face its palm one way (palm()), after the arms are
## solved: the IK puts the hand where it's wanted but leaves it turned as
## the clip has it, so Bram's rag hand on the counter was palm up from his
## talking clip. Runs after every reach (the hands' IK is moved before it).
class HandTurn:
	extends SkeletonModifier3D
	var fig: Figure3D

	func _process_modification_with_delta(_delta: float) -> void:
		if is_instance_valid(fig):
			fig._turn_hands()


var _palms := {}   # "left"/"right": [palm direction (world), influence]
var _palm_tw := {}   # ... and what's easing each in or out


## Turns a hand so its palm faces `dir` (a world direction: Vector3.DOWN for
## a hand flat on a counter), the fingers pointing on the way the forearm
## goes, blended in over `secs`; Vector3.ZERO gives the hand back to the clip.
## `own_frame`: `dir` is in their own frame (x to their left, y up, z ahead)
## and turns as they turn (a palm facing in to hold a box from its side).
## `flat` (0..1) straightens the fingers too (towards their rest, which is straight), so a
## hand laid on a counter lies flat on it instead of curling over its edge
## (29 October, Gary: Bram "isn't rubbing the counter, he is waving his hand
## above it"). `fingers` (2 November) says which way the fingers point (in
## the same frame as `dir`; Vector3.ZERO leaves them on along the forearm):
## a hand on the side of a box, palm in, fingers forward. Without it, a palm
## turned to face the way the forearm already points (the hands on a box's
## sides, the elbows out) had no way left for the fingers and folded back
## at the wrist (Gary: the player's "hands go all deformed when it takes the
## box then holding the box").
func palm(side: String, dir: Vector3, secs := 0.3, flat := 0.0, own_frame := false, fingers := Vector3.ZERO) -> void:
	if _skel == null:
		return
	if not _skel.has_node("HandTurn"):
		var ht := HandTurn.new()
		ht.name = "HandTurn"
		ht.fig = self
		_skel.add_child(ht)
	_pinch_order()   # (solids come last)
	# (29 December: turned already, it goes round to the new way and isn't there in
	# one picture, whoever asks: Tilly's, 96 degrees and then 132)
	if go_over and secs > 0.05 and dir != Vector3.ZERO and fingers != Vector3.ZERO:
		_palm_over(side, secs, flat)
	var cur: Array = _palms.get(side, [dir, 0.0, flat, own_frame, fingers])
	while cur.size() < 5:
		cur.append(0.0 if cur.size() == 2 else (false if cur.size() == 3 else Vector3.ZERO))
	if dir != Vector3.ZERO:
		cur[0] = dir.normalized()
		cur[2] = flat
		cur[3] = own_frame
		cur[4] = fingers.normalized() if fingers != Vector3.ZERO else Vector3.ZERO
	_palms[side] = cur
	_palm_going[side] = dir == Vector3.ZERO   # (on its way back to the clip's: free again, _hand_free)
	# (one at a time: a hand let go of and turned somewhere else straight after
	# had the letting go end later and wipe the new turn out. 28 December: Corin's
	# spare hand lay palm up over his knee)
	var was_tw = _palm_tw.get(side)
	if was_tw is Tween and (was_tw as Tween).is_valid():
		(was_tw as Tween).kill()
	var tw := create_tween()
	_palm_tw[side] = tw
	tw.tween_method(func(k: float) -> void:
		if _palms.has(side):
			_palms[side][1] = k, float(cur[1]), 1.0 if dir != Vector3.ZERO else 0.0, maxf(secs, 0.01))
	if dir == Vector3.ZERO:
		tw.tween_callback(func() -> void: _palms.erase(side))


## The same, for a hand that's turned already: it's turned round from how it is
## to the new way over `secs`, by the shorter way. palm() eases a hand from the
## clip's turn to the one asked for, but from one asked for to the next it goes
## in a single frame (27 December: Corin's hand lay in his lap already turned
## for the collar it was about to reach for). `fingers` is wanted.
func palm_round(side: String, dir: Vector3, secs: float, flat: float, own_frame: bool, fingers: Vector3) -> void:
	_palm_from.erase(side)
	_palm_over(side, secs, flat)
	var it = _palm_from.get(side)
	palm(side, dir, secs, flat, own_frame, fingers)
	if it == null:
		_palm_from.erase(side)
	elif _palm_from.get(side) != it:
		_palm_from[side] = it


func _palm_over(side: String, secs: float, flat: float) -> void:
	var was: Array = _palms.get(side, [])
	var from = _palm_drawn.get(side)
	if was.size() < 2 or float(was[1]) <= 0.5 or not (from is Quaternion) or secs <= 0.05:
		_palm_from.erase(side)
		return
	var it := {"from": from, "k": 0.0, "flat": float(was[2]) if was.size() > 2 else flat}
	_palm_from[side] = it
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void: it["k"] = k, 0.0, 1.0, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func() -> void:
		if _palm_from.get(side) == it:
			_palm_from.erase(side))

var _palm_going := {}
var _palm_drawn := {}   # "left"/"right": the palm's frame as last asked for (world)
var _palm_from := {}    # ... and the one it's being turned round from


## A palm's way and its fingers' as one turn (x the fingers, y the palm).
static func _palm_turn(pd: Vector3, fd: Vector3) -> Quaternion:
	var f := (fd - pd * fd.dot(pd)).normalized()
	return Basis(f, pd, f.cross(pd)).orthonormalized().get_rotation_quaternion()


## A turned hand's fingers let fall into the loose curl of a hand at rest (2
## December, Gary, of Bram looking at the mark on his hand: "it's deformed":
## his fingers stood out stiff and spread like a glove on a stick, as his
## standing clip has them). `amount` 1 is a hand hanging easy: each finger
## bent at its three joints by CURL's degrees (the little finger most, the
## first finger least), and the fingers drawn in beside the middle one by
## CURL_TOGETHER of the way; 0 gives them back to the clip. Only while the
## hand is turned (palm()): it goes with that turn's own easing too.
const CURL := {"Index": [16.0, 26.0, 12.0], "Middle": [22.0, 32.0, 14.0], "Ring": [27.0, 36.0, 16.0], "Pinky": [31.0, 40.0, 18.0]}
const CURL_TOGETHER := 0.5
var _curls := {}

func curl(side: String, amount: float, secs := 0.3) -> void:
	var key := "curl_tween_" + side
	if has_meta(key):
		var old = get_meta(key)
		if old is Tween and (old as Tween).is_valid():
			(old as Tween).kill()
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void: _curls[side] = k, float(_curls.get(side, 0.0)), clampf(amount, 0.0, 1.5), maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	set_meta(key, tw)


## A hand already turned (palm()) turned on to a new way at once: for a
## hand that follows something frame by frame (palm() eases a turn in; called
## every frame it would start the ease again each time). World directions.
func palm_to(side: String, dir: Vector3, fingers := Vector3.ZERO) -> void:
	if not _palms.has(side) or dir == Vector3.ZERO:
		return
	var cur: Array = _palms[side]
	while cur.size() < 5:
		cur.append(0.0 if cur.size() == 2 else (false if cur.size() == 3 else Vector3.ZERO))
	cur[0] = dir.normalized()
	cur[3] = false
	cur[4] = fingers.normalized() if fingers != Vector3.ZERO else Vector3.ZERO


func _turn_hands() -> void:
	for side in _palms:
		var pd: Vector3 = _palms[side][0]
		var k: float = _palms[side][1]
		var fd: Vector3 = _palms[side][4] if (_palms[side] as Array).size() > 4 else Vector3.ZERO
		if (_palms[side] as Array).size() > 3 and bool(_palms[side][3]):
			pd = (global_transform.basis * (Basis(Vector3.UP, _yaw) * pd)).normalized()
			if fd != Vector3.ZERO:
				fd = (global_transform.basis * (Basis(Vector3.UP, _yaw) * fd)).normalized()
		if k <= 0.001:
			continue
		var laid := float(_palms[side][2]) if (_palms[side] as Array).size() > 2 else 0.0
		if fd != Vector3.ZERO and absf(fd.dot(pd)) < 0.97:
			var asked := _palm_turn(pd, fd)
			if _palm_from.has(side):
				var it: Dictionary = _palm_from[side]
				asked = (it["from"] as Quaternion).slerp(asked, float(it["k"]))
				laid = lerpf(float(it["flat"]), laid, float(it["k"]))
				fd = asked * Vector3.RIGHT
				pd = asked * Vector3.UP
			_palm_drawn[side] = asked
		else:
			_palm_drawn.erase(side)
		var pre := "Left" if side == "left" else "Right"
		var h := _skel.find_bone(pre + "Hand")
		var i := _skel.find_bone(pre + "HandIndex1")
		var p := _skel.find_bone(pre + "HandPinky1")
		if p < 0:
			p = _skel.find_bone(pre + "HandRing1")
		if h < 0 or i < 0 or p < 0 or _knuckle_rest(pre) == Vector3.INF:
			continue
		# the hand's own frame as it was made (every rest is square to the
		# world): the fingers' way, and the palm's (index to pinky across)
		var r0 := _skel.get_bone_global_rest(h).origin
		var f_b := (_knuckle_rest(pre) - r0).normalized()
		var across := _skel.get_bone_global_rest(i).origin - _skel.get_bone_global_rest(p).origin
		var p_b := across.cross(f_b) if side == "right" else f_b.cross(across)
		p_b = (p_b - f_b * p_b.dot(f_b)).normalized()
		var gp := _skel.get_bone_global_pose(h)
		var f_now := (gp.basis * f_b).normalized()
		# wanted, in the skeleton's frame: the palm as asked, the fingers on
		# along the forearm, laid flat across the palm's way
		var to_sk := _skel.global_transform.basis.inverse()
		var p_t := (to_sk * pd).normalized()
		var f_t := f_now - p_t * f_now.dot(p_t)
		if fd != Vector3.ZERO:
			var f_ask := (to_sk * fd).normalized()
			f_ask = f_ask - p_t * f_ask.dot(p_t)
			if f_ask.length() > 0.05:
				f_t = f_ask
		if f_t.length() < 0.05:
			continue
		f_t = f_t.normalized()
		var mb := Basis(f_b, p_b, f_b.cross(p_b)).orthonormalized()
		var mt := Basis(f_t, p_t, f_t.cross(p_t)).orthonormalized()
		var want := (mt * mb.transposed()).orthonormalized()
		var q_was := gp.basis.orthonormalized().get_rotation_quaternion()
		var q := q_was.slerp(want.get_rotation_quaternion(), clampf(k, 0.0, 1.0))
		var par := _skel.get_bone_parent(h)
		if wrist_natural and par >= 0:
			q = _natural_wrist(h, par, gp, q_was, q, f_b)
		var pb := _skel.get_bone_global_pose(par).basis.orthonormalized() if par >= 0 else Basis()
		_skel.set_bone_pose_rotation(h, (pb.inverse() * Basis(q)).get_rotation_quaternion())
		# a flat hand: the fingers back to their rest, straight (the thumb too,
		# a little, so it lies along the side of the hand)
		var flat := laid
		if flat > 0.0:
			for fn in ["Index", "Middle", "Ring", "Pinky", "Thumb"]:
				for j in [1, 2, 3]:
					var fb := _skel.find_bone(pre + "Hand" + fn + str(j))
					if fb < 0:
						continue
					var rr := _skel.get_bone_rest(fb).basis.get_rotation_quaternion()
					var cr := _skel.get_bone_pose_rotation(fb)
					_skel.set_bone_pose_rotation(fb, cr.slerp(rr, clampf(k * flat * (0.6 if fn == "Thumb" else 1.0), 0.0, 1.0)))
			# (a hand modelled closed opens from its rest: OPEN_FLAT)
			var op: Dictionary = OPEN_FLAT.get(_model_name, {})
			if not op.is_empty():
				var kk := clampf(k * flat, 0.0, 1.0)
				var rest_b := _skel.get_bone_global_rest(h).basis.orthonormalized()
				# (the hand as just turned: the knuckle line goes with it)
				var turn := _skel.get_bone_global_pose(h).basis.orthonormalized() * rest_b.inverse()
				var a_b := (turn * p_b.cross(f_b).normalized()).normalized()
				var fz := (turn * f_b).normalized()
				var fa := deg_to_rad(float(op.get("fingers", 0.0))) * kk
				var ta := deg_to_rad(float(op.get("thumb", 0.0))) * kk * (1.0 if side == "left" else -1.0)
				for fn in ["Index", "Middle", "Ring", "Pinky"]:
					var fb := _skel.find_bone(pre + "Hand" + fn + "1")
					if fb >= 0 and fa != 0.0:
						_turn_bone_about(fb, a_b, fa)
				var tb := _skel.find_bone(pre + "HandThumb1")
				if tb >= 0 and ta != 0.0:
					_turn_bone_about(tb, fz, ta)
		# the fingers at rest (curl()): drawn in beside the middle one, then
		# each bent at its joints about the knuckles' line
		_curl_fingers(pre, h, p_b, f_b, float(_curls.get(side, 0.0)) * clampf(k, 0.0, 1.0))


## A hand's fingers drawn in beside the middle one and bent at their joints
## (curl(), CURL): `ck` how much, `h` its hand bone, `p_b` and `f_b` the way
## its palm faces and its fingers point at rest (the skeleton's frame).
func _curl_fingers(pre: String, h: int, p_b: Vector3, f_b: Vector3, ck: float) -> void:
	if ck <= 0.001:
		return
	var hand_turn := _skel.get_bone_global_pose(h).basis.orthonormalized() * _skel.get_bone_global_rest(h).basis.orthonormalized().inverse()
	var pn := (hand_turn * p_b).normalized()
	var fz2 := (hand_turn * f_b).normalized()
	var kn := pn.cross(fz2).normalized()
	var m1 := _skel.find_bone(pre + "HandMiddle1")
	var m2 := _skel.find_bone(pre + "HandMiddle2")
	if m1 >= 0 and m2 >= 0:
		var dm := _skel.get_bone_global_pose(m2).origin - _skel.get_bone_global_pose(m1).origin
		dm = dm - pn * dm.dot(pn)
		for fn in ["Index", "Ring", "Pinky"]:
			var b1 := _skel.find_bone(pre + "Hand" + fn + "1")
			var b2 := _skel.find_bone(pre + "Hand" + fn + "2")
			if b1 < 0 or b2 < 0 or dm.length() < 0.001:
				continue
			var df := _skel.get_bone_global_pose(b2).origin - _skel.get_bone_global_pose(b1).origin
			df = df - pn * df.dot(pn)
			if df.length() < 0.001:
				continue
			_turn_bone_about(b1, pn, df.normalized().signed_angle_to(dm.normalized(), pn) * CURL_TOGETHER * minf(ck, 1.0))
	for fn: String in CURL:
		for j in 3:
			var fb := _skel.find_bone(pre + "Hand" + fn + str(j + 1))
			if fb >= 0:
				_turn_bone_about(fb, kn, -deg_to_rad(float(CURL[fn][j])) * ck)


## Hands that hang easy as they walk (2 December, Gary: "The way old Bram
## walks is really weird with his hands swinging as his hands are in a weird
## position"). Looked at in stills of his walk (tests/bram_walk_peek.gd):
## his walking clip swings his forearms out from his sides, and on the end
## of each his hand is cocked out again at the wrist, its palm to the back
## and its fingers spread and half hooked, so two stiff open hands swing
## about beside him. Stood still he's right: it's the walk's arms the hands
## don't suit. So while a model named here walks, each hand that's doing
## nothing else is laid along its forearm's own line (EASE_STRAIGHT of the
## way), its palm turned in to his leg and a little back (EASE_BACK) as a
## hand hangs, the turn shared with the forearm as any turn of a hand is
## (_natural_wrist), and its fingers let fall into a loose curl (EASE_CURL
## of curl()'s). Eased in and out over EASE_SECS as he sets off and stops.
## Not a hand that's reaching, turned (palm()), holding or gripping
## something, or with a thing fixed to it; not sitting, lying or in a clip
## of his own. HAND_EASE: how much, by model. `hand_ease` false: the walk as
## the clip has it (the tests' before).
## (2 December, night, Gary's "2 yes": the cast's stiff, flat hands as they
## walk, as Bram's and Hob's were: every model whose arms are drawn in,
## ARM_EASE, has its hands eased too, HAND_ALL.)
const HAND_EASE := {"bram": 1.0, "bram_coat": 1.0, "hob": 1.0}
const HAND_ALL := 1.0
const EASE_STRAIGHT := 0.85
const EASE_BACK := 0.35
const EASE_CURL := 0.55
const EASE_SECS := 0.3
static var hand_ease := true

## Arms that hang by his sides as he walks (2 December, evening, Gary: "Bram
## still walks with his hands out rather then by his side"). The morning's
## mending (HandEase) laid his hands right on the end of his forearms, but
## his walking clip itself carries his arms out from him: measured off it
## (tests/bram_walk_peek.tscn), his upper arms stand out from his sides
## through the whole stride and his forearms swing out again from the
## elbow, so his hands go by a hand's breadth and more outside his
## shoulders, held out like a man carrying two buckets. So while a model
## named here walks (as for its hands, _ease_wanted), each arm that's doing
## nothing else is drawn in: the upper arm brought in to stand no more than
## ARM_OUT_MAX out from his side (its swing forward and back kept, only the
## outward part taken off), and the forearm turned in with it, about the
## upper arm's own line as a shoulder turns (not bent sideways at the
## elbow, which an elbow can't do), until it stands no more than
## FORE_OUT_MAX out, so the hand swings by his thigh. Eased in and out with
## the hands (EASE_SECS). ARM_EASE: how much, by model. `arm_ease` false:
## his arms as the clip has them (the tests' before).
## (and, by model, the most an upper arm may stand out from the side, in
## degrees: a heavier body needs its arms a little further out to clear it)
## (2 December, night, Gary's "3 yes": Hob, and the rest of the cast looked at
## for it. Measured walking, tests/bram_walk_peek.tscn: nearly everyone's
## walking clip carries the upper arms 15 to 25 degrees out from the side
## (Tobin's 34), Player A's least (9). Each drawn in to what their build
## allows: slim folk and children 9 to 10, broader 11, armour and heavy
## coats 13 to 14. Player A's own looks B, C and D are left as they are, by
## Gary's rule of 25 November, and Dask with them, who wears Player B's body.)
const ARM_EASE := {"bram": 8.0, "bram_coat": 8.0, "hob": 10.0,
	"player_a": 9.0, "corin": 9.0, "ned": 9.0, "corin_mam": 10.0, "tam": 10.0, "elder": 10.0, "ysa": 10.0,
	"refugee": 10.0, "tilly": 10.0, "child_b": 10.0, "child_c": 10.0, "farmer": 11.0, "merchant": 11.0,
	"trader": 11.0, "nell": 11.0, "krell": 12.0, "sun_guard": 13.0, "enforcer": 14.0, "hale": 14.0, "tobin": 14.0}
## (2 December, night, Gary's "4 yes": "Bram stood still holds his arms 15
## degrees out (his standing clip): drawn in a little when he stands, as when
## he walks".) Models whose arms are drawn in when they stand still too: in
## their standing clip ("idle"; not talking, where the hands move with the
## words), doing nothing with their hands, not sitting or lying. Eased in and
## out as the walk's are, so stopping and setting off don't jerk.
## (Later the same night, Gary's "1 yes": every model on ARM_EASE stands so,
## not just Bram.)
const ARM_STAND := {"bram": true, "bram_coat": true}
const ARM_OUT_MAX := 8.0
const FORE_OUT_MAX := 3.0
## (and no further in across him than this: drawn in from the shoulder, a
## forearm swinging forward came across in front of his thigh and his belt's
## pouch)
const FORE_IN_MAX := 4.0
const ARM_TURN_MAX := 45.0
static var arm_ease := true

class HandEase:
	extends SkeletonModifier3D
	var fig: Figure3D
	var k := {"left": 0.0, "right": 0.0}
	var ka := {"left": 0.0, "right": 0.0}
	var kw := {"left": 0.0, "right": 0.0}
	var ws := {"left": STAND_WRIST, "right": STAND_WRIST}
	var wm := {"left": STAND_WRIST, "right": STAND_WRIST}   # (the first of ws's two easings)
	# (the standing wrist's room, sought again every WRIST_EVERY frames:
	# standing, they hardly move, and the search is the dearest part)
	var room := {"left": STAND_WRIST, "right": STAND_WRIST}
	var room_age := {"left": 999, "right": 999}
	var kt := {"left": 0.0, "right": 0.0}   # (talking, hands kept clear)
	var kr := {"left": 0.0, "right": 0.0}   # (sitting, hands resting)
	var lap := {"left": 99.0, "right": 99.0}   # (how long since the lap was let go of, s)
	var snap := {"left": null, "right": null}  # (the arm as it was when it set off for the lap)
	var reach_was := {"left": 0.0, "right": 0.0}

	## How far a sat hand's on its way to the lap, or from it (`kr`): true while
	## the lap's where it belongs. The sat clips' own arms hang straight down
	## through the thighs, so nothing goes by way of them: to the lap from how the
	## arm was (`snap`), and off it only once whatever's taking it has hold.
	func _lap(side: String, delta: float) -> bool:
		var ik = fig._ik.get(side)
		var held := float(ik.influence) if is_instance_valid(ik) and ik.active else 0.0
		var letting := held > 0.0 and held < float(reach_was[side]) - 0.0001
		reach_was[side] = held
		if not fig._lap_there(side):
			# (getting up: they push up off their knees, and let go as the legs straighten)
			if fig.seat < 0.0 and float(kr[side]) > 0.001 and fig._action == "" and float(lap[side]) < LAP_UP:
				lap[side] = float(lap[side]) + delta
				return false
			lap[side] = 99.0
			kr[side] = move_toward(float(kr[side]), 0.0, delta / LAP_GO)
			return false
		var idle := fig._clip.begins_with("sat_idle") or fig._other_hand(side)
		if idle and (fig._rest_wanted(side) or letting):
			lap[side] = 0.0
			if held > 0.3 and float(kr[side]) < 0.5:
				snap[side] = null   # (still in the reach's hold: it doesn't show)
				kr[side] = 1.0
			kr[side] = move_toward(float(kr[side]), 1.0, delta / REST_SECS)
			return true
		if idle and held > 0.0 and held < 0.97:
			# (a reach taking hold of it)
			if float(kr[side]) < 0.999:
				kr[side] = move_toward(float(kr[side]), 1.0, delta / LAP_GO)
			lap[side] = 0.0
			return true
		lap[side] = float(lap[side]) + delta
		if float(lap[side]) > LAP_HOLD:
			kr[side] = move_toward(float(kr[side]), 0.0, delta / LAP_GO)
		return false
	# (27 December: how much a hand's kept clear, in sooner than the arm's
	# drawn in: his arm was down at his side before it had a third of it)
	var kc := {"left": 0.0, "right": 0.0}
	var kp := {"left": 0.0, "right": 0.0}
	var ku := {"left": 0.0, "right": 0.0}   # (... on its way down to the lap)
	var ks := {"left": 0.0, "right": 0.0}   # (how far it's still as it was before the lap)

	func _process_modification_with_delta(delta: float) -> void:
		if not is_instance_valid(fig):
			return
		for side: String in ["left", "right"]:
			k[side] = move_toward(float(k[side]), 1.0 if fig._hand_wanted(side) else 0.0, delta / EASE_SECS)
			kw[side] = move_toward(float(kw[side]), 1.0 if fig._ease_wanted(side) else 0.0, delta / EASE_SECS)
			ka[side] = move_toward(float(ka[side]), 1.0 if fig._arm_wanted(side) else 0.0, delta / EASE_SECS)
			var arm_on := float(ka[side]) > 0.001 and Figure3D.arm_ease and ARM_EASE.has(fig._model_name)
			var near_side: bool = fig._arm_wanted(side) or fig._held_clear_wanted(side)
			kc[side] = move_toward(float(kc[side]), 1.0 if near_side else 0.0, delta / (EASE_SECS * (0.3 if near_side and Figure3D.clear_down_quick else 1.0)))
			var clear := (arm_on or float(kc[side]) > 0.001) and Figure3D.arm_ease and Figure3D.hand_clear and BodyClear.MAPS.has(fig._model_name)
			if arm_on:
				fig._ease_arm(side, smoothstep(0.0, 1.0, float(ka[side])), delta)
			else:
				fig._fore_prev[side] = 0.0
			if float(k[side]) > 0.001:
				var hm := float(HAND_EASE.get(fig._model_name, HAND_ALL if ARM_EASE.has(fig._model_name) else 0.0))
				var walk_w := smoothstep(0.0, 1.0, minf(float(kw[side]), float(k[side])))
				var stand_w := STAND_WRIST if Figure3D.stand_wrist else 0.0
				var wrist := lerpf(stand_w, 1.0, walk_w) * smoothstep(0.0, 1.0, float(k[side])) * hm
				if clear and not fig.walking and wrist > 0.001:
					# (standing: the wrist turned in no further than keeps the
					# hand off their clothes; let in again gently, taken back at once)
					room_age[side] = int(room_age[side]) + 1
					if int(room_age[side]) >= WRIST_EVERY:
						room[side] = fig._wrist_room(side, wrist)
						room_age[side] = 0
					var most := minf(wrist, float(room[side]))
					if Figure3D.wrist_back_eased:
						# (7 December: taken back quickly, not at once, both
						# ways in two easings: WRIST_BACK)
						var secs := EASE_SECS if most > float(ws[side]) else WRIST_BACK
						var kk := 1.0 - exp(-delta / (secs * 0.5))
						wm[side] = lerpf(float(wm[side]), most, kk)
						ws[side] = lerpf(float(ws[side]), float(wm[side]), kk)
					else:
						ws[side] = minf(most, move_toward(float(ws[side]), most, delta / EASE_SECS))
					wrist = minf(wrist, float(ws[side]))
				else:
					if Figure3D.wrist_back_eased and delta > 0.0:
						# (setting off: from the standing wrist to the walk's
						# over EASE_SECS, not in a frame)
						var kk2 := 1.0 - exp(-delta / (EASE_SECS * 0.5))
						wm[side] = lerpf(float(wm[side]), wrist, kk2)
						ws[side] = lerpf(float(ws[side]), float(wm[side]), kk2)
						wrist = float(ws[side])
					else:
						ws[side] = wrist
						wm[side] = wrist
					room_age[side] = 999
				fig._ease_hand(side, smoothstep(0.0, 1.0, float(k[side])) * hm, wrist)
			var mapped := Figure3D.hand_clear and BodyClear.MAPS.has(fig._model_name)
			kt[side] = move_toward(float(kt[side]), 1.0 if mapped and fig._talk_clear_wanted(side) else 0.0, delta / EASE_SECS)
			var lapped := mapped and _lap(side, delta)
			if float(kr[side]) > 0.001:
				# (29 December, tests/pose_watch.gd: gone from in a frame once a
				# reach had them, the forearm turned 16 degrees over as the player
				# sat down)
				ks[side] = 1.0 if lapped else 0.0 if not Figure3D.arms_steady else move_toward(float(ks[side]), 0.0, delta / LAP_GO)
				if snap[side] != null and float(ks[side]) > 0.001:
					fig._put_arm(side, snap[side], smoothstep(0.0, 1.0, float(ks[side])))
				fig._rest_hand(side, smoothstep(0.0, 1.0, float(kr[side])))
			elif mapped:
				snap[side] = fig._arm_now(side)
			var talk_w := smoothstep(0.0, 1.0, float(kt[side]))
			# (28 December: and the other arm while a card's held up, Wren's rolled
			# 60 degrees past where a forearm stops; and a cheer's, the trader's
			# wrist pinched to nothing at the top of it)
			kp[side] = move_toward(float(kp[side]), 1.0 if mapped and fig._action in ["play_card", "cheer"] and fig._hand_free(side) else 0.0, delta / EASE_SECS)
			var limit_w := maxf(talk_w, smoothstep(0.0, 1.0, float(kp[side])))
			if limit_w > 0.001:
				fig._limit_roll(side, limit_w)
				fig._limit_wrist(side, limit_w)
			# kept off their own body, once and last (28 December: each of these
			# did it for itself, one after another, and the last to start again
			# from nothing wiped out what the first had been holding: Bram's arm
			# went 6 cm into his coat as he stopped speaking, the hero's hands
			# through his thighs as they left his lap).
			var up_w := 0.0
			if mapped and Figure3D.clear_down_quick and float(kr[side]) > 0.001 and float(kr[side]) < 0.98:
				up_w = 1.0
			# (29 December, tests/pose_watch.gd: let go of all at once as the hand
			# came to the knee, the arm turned over by 25 degrees in a frame)
			ku[side] = 1.0 if up_w > 0.0 else move_toward(float(ku[side]), 0.0, delta / EASE_SECS)
			if fig.seat >= 0.0 and Figure3D.arms_steady:
				up_w = smoothstep(0.0, 1.0, float(ku[side]))
			var near_w := smoothstep(0.0, 1.0, float(kc[side])) if clear else 0.0
			if maxf(talk_w, up_w) > near_w or (up_w > 0.0 and fig.seat < 0.0):
				fig._keep_clear(side, maxf(talk_w, up_w))
			elif clear:
				# (7 December: standing, the push eased and held, _keep_clear's `still`)
				fig._keep_clear(side, near_w, delta, not fig.walking and Figure3D.clear_still)
			elif Figure3D.clear_fades:
				# (8 December: the arm let go of: nothing held over for when
				# it's next drawn in)
				fig._keep_clear(side, 0.0)

		if float(fig._cold_k.hug) > 0.002:
			fig._lay_hug(clampf(float(fig._cold_k.hug), 0.0, 1.0))

## (2 December, evening) An arm drawn in to his side, `w` of the way (see
## ARM_EASE). The skeleton's own frame throughout.
func _ease_arm(side: String, w: float, delta := 1.0 / 60.0) -> void:
	if w <= 0.001:
		_fore_prev[side] = 0.0
		return
	var pre := "Left" if side == "left" else "Right"
	var ua := _skel.find_bone(pre + "Arm")
	var fa := _skel.find_bone(pre + "ForeArm")
	var h := _skel.find_bone(pre + "Hand")
	if ua < 0 or fa < 0 or h < 0:
		return
	# out to this side of him, in the skeleton's frame (his own: x to his left)
	var own := (_skel.global_transform.basis.inverse() * (global_transform.basis * Basis(Vector3.UP, _yaw))).orthonormalized()
	var outw := (own * Vector3(-1.0 if side == "right" else 1.0, 0.0, 0.0)).normalized()
	# the upper arm in to his side: only its outward part taken off
	var sh := _skel.get_bone_global_pose(ua)
	var el := _skel.get_bone_global_pose(fa).origin
	var d := el - sh.origin
	if d.length() < 0.02:
		return
	d = d.normalized()
	var a := asin(clampf(d.dot(outw), -1.0, 1.0))
	var lim := deg_to_rad(float(ARM_EASE.get(_model_name, ARM_OUT_MAX)))
	if a > lim:
		var sag := d - outw * d.dot(outw)
		if sag.length() > 0.01:
			var a2 := lerpf(a, lim, clampf(w, 0.0, 1.0))
			var d2 := (sag.normalized() * cos(a2) + outw * sin(a2)).normalized()
			_turn_global(ua, Quaternion(d, d2))
	# the forearm turned in with it, about the upper arm's own line
	sh = _skel.get_bone_global_pose(ua)
	var el2 := _skel.get_bone_global_pose(fa).origin
	var axis := el2 - sh.origin
	var e := _skel.get_bone_global_pose(h).origin - el2
	if axis.length() < 0.02 or e.length() < 0.02:
		return
	axis = axis.normalized()
	e = e.normalized()
	var out_now := e.dot(outw)
	var want := sin(deg_to_rad(FORE_OUT_MAX))
	var least := -sin(deg_to_rad(FORE_IN_MAX))
	var in_range := out_now <= want and out_now >= least
	if in_range and (not arm_turn_exact or absf(float(_fore_prev.get(side, 0.0))) < 0.0001):
		_fore_prev[side] = 0.0
		return
	# (the turn about the upper arm that brings the forearm between `least`
	# and `want` out, the least turn that does it; no more than ARM_TURN_MAX)
	var best := 0.0
	if arm_turn_exact and in_range:
		# (in range again: last frame's turn let go of, at FORE_RATE)
		var prev0 := float(_fore_prev.get(side, 0.0))
		var step0 := deg_to_rad(FORE_RATE) * maxf(delta, 1.0 / 120.0)
		best = prev0 - clampf(prev0, -step0, step0)
		_fore_prev[side] = best
	elif arm_turn_exact:
		var prev := float(_fore_prev.get(side, 0.0))
		best = _fore_turn(axis, e, outw, want, least, prev)
		# (and never more than FORE_RATE a second from last frame's: a
		# change of side is a roll of the arm, not a jump)
		var step := deg_to_rad(FORE_RATE) * maxf(delta, 1.0 / 120.0)
		best = prev + clampf(best - prev, -step, step)
		_fore_prev[side] = best
		if clear_log:
			print("ease_arm %s out %.3f want %.3f least %.3f best %.1f deg" % [side, out_now, want, least, rad_to_deg(best)])
	else:
		var best_err := maxf(0.0, out_now - want) + maxf(0.0, least - out_now)
		var steps := 18
		for i in range(-steps, steps + 1):
			var th := deg_to_rad(ARM_TURN_MAX) * float(i) / float(steps)
			var o := (Basis(axis, th) * e).dot(outw)
			var err := maxf(0.0, o - want) + maxf(0.0, least - o) + absf(th) * 0.02
			if err < best_err - 0.0001:
				best_err = err
				best = th
	if absf(best) > 0.0001:
		_turn_global(ua, Quaternion(axis, best * clampf(w, 0.0, 1.0)))


## (7 December, Gary: "Players hand also shakes when not moving"; Bram stood
## by the child.) The forearm's turn in was the best of 37 tries 2.5 degrees
## apart, so as a standing figure's breath took its forearm over the line
## the turn jumped from nothing to 2.5 or 5 degrees in a frame, and back: the
## whole arm flicked. Now the turn is worked out exactly (the forearm's way
## out, turned about the upper arm by th, is A cos th + B sin th + C out),
## the least turn that brings it to `to`, or as near as it can come; no
## more than ARM_TURN_MAX. `arm_turn_exact` false: the 37 tries (the before).
static var arm_turn_exact := true
## (and stopping: Bram's walking clip carries his right forearm so far out
## that no turn reaches the line; turned 45 degrees either way did about as
## well, and as he stopped the choice went from one to the other, his arm
## rolling ninety degrees in a frame. Of the turns that do about as well, the
## one nearest last frame's is kept: FORE_STAY, the cost of a degree's change
## against a degree's worth of the forearm brought in.)
const FORE_STAY := 0.15
## (degrees a second: walking, the turn changes by up to about 300 a second
## with the swing, so this holds back only a jump)
const FORE_RATE := 400.0
var _fore_prev := {}

func _fore_turn(axis: Vector3, e: Vector3, outw: Vector3, want: float, least: float, prev := 0.0) -> float:
	var par := axis * e.dot(axis)
	var perp := e - par
	var a := perp.dot(outw)
	var b := axis.cross(perp).dot(outw)
	var c := par.dot(outw)
	var r := sqrt(a * a + b * b)
	var most := deg_to_rad(ARM_TURN_MAX)
	if r < 1e-5:
		return 0.0
	var phi := atan2(b, a)
	var o0 := a + c
	var to := want if o0 > want else least
	var k := (to - c) / r
	var cands: Array = [0.0, most, -most, prev]
	if k >= 1.0:
		cands.append(wrapf(phi, -PI, PI))
	elif k <= -1.0:
		cands.append(wrapf(phi + PI, -PI, PI))
	else:
		var s := acos(k)
		cands.append(wrapf(phi + s, -PI, PI))
		cands.append(wrapf(phi - s, -PI, PI))
	var best := 0.0
	var best_cost := INF
	for t: float in cands:
		var th := clampf(t, -most, most)
		var o := a * cos(th) + b * sin(th) + c
		var cost := maxf(0.0, o - want) + maxf(0.0, least - o) + absf(th) * 0.02 + absf(th - prev) * FORE_STAY * 0.02
		if cost < best_cost - 1e-6:
			best_cost = cost
			best = th
	return best


## (2 December, late night, Gary's "1 yes 2 yes 3 yes": hands brushing into
## Tam's apron, the merchant's pouch and Ned's hip as they walked, Krell's
## hand on her whip and Bram's hands into his coat as they stood.) A hand
## kept HAND_GAP outside its owner's body and clothes, as tools/body_clear.gd
## measured them (BodyClear): its body about the hips, its thigh about that
## thigh's top (so it moves with the leg). Wherever the arms are drawn in.
## Standing, the wrist is turned in STAND_WRIST of the way the walk's is, or
## as far short of that as keeps the hand clear; walking, or if the wrist
## alone can't, the whole arm goes out from the shoulder, no more than
## HAND_PUSH_MAX.
const BodyClear := preload("res://scripts/world/body_clear.gd")
const HAND_GAP := 0.02
const CLEAR_DEPTH := 0.02
## (more for a coat whose skirt hangs from hips and legs both and swings out
## further than either: a map stands still. 27 December)
const GAP_MORE := {"bram_coat": 0.045, "bram": 0.012, "corin": 0.012, "player_c": 0.022}
const HAND_PUSH_MAX := 10.0
const HAND_PUSH_BENT := 18.0   # (bent over, sat, or getting up from either: the thighs are up by the hands)
const STAND_WRIST := 0.6
const WRIST_EVERY := 6
## (7 December, Gary: "Players hand also shakes when not moving".) Standing,
## the wrist was let in gently and taken back at once: as they breathed the
## room for it came and went (all of it, then none), and every time it went
## the hand turned seven degrees in a frame. It's taken back over WRIST_BACK
## now (s; let in over EASE_SECS as before), each way in two easings so it
## sets off and settles smoothly; the hand may touch the cloth for a few
## frames as it goes. `wrist_back_eased` false: the before.
const WRIST_BACK := 0.14
static var wrist_back_eased := true
## (false: the before)
static var hand_clear := true
static var clear_log := false
static var stand_wrist := true


## How far (m) the hand is inside its owner's body or clothes (HAND_GAP to
## the side, CLEAR_DEPTH forward and back) at its worst place, that place
## and the way it must go to be clear (the skeleton's frame): [0.0, ...] if
## it's clear. A place is inside where, at its height and as far out as it
## is, the body or its clothes cover its depth; it goes out to the side,
## forward or back, whichever is least (in front of an apron, or past a
## jerkin's front as the hand swings, it goes forward; behind an apron's
## edge, out).
## (`not_way`, 27 December: a way in the world it mustn't take, back into the
## counter it's just been moved out of, _off_self)
func _clear_need(side: String, not_way := Vector3.ZERO) -> Array:
	var maps := _clear_map(_model_name)
	if maps.size() < 4:
		return [0.0, Vector3.ZERO, Vector3.ZERO]
	var pre := "Left" if side == "left" else "Right"
	var pts := PackedVector3Array()
	for b in ["Hand", "HandMiddle1", "HandIndex1", "HandPinky1"]:
		var i := _skel.find_bone(pre + b)
		if i >= 0:
			pts.append(_skel.get_bone_global_pose(i).origin)
	# (the middle finger's tip: as far again past its last joint)
	var m2 := _skel.find_bone(pre + "HandMiddle2")
	var m3 := _skel.find_bone(pre + "HandMiddle3")
	if m2 >= 0 and m3 >= 0:
		var a := _skel.get_bone_global_pose(m2).origin
		var c := _skel.get_bone_global_pose(m3).origin
		pts.append(c + (c - a))
	var sgn := float(BodyClear.LEFT_SIGN.get(_model_name, 1.0)) * (1.0 if side == "left" else -1.0)
	var frames := [[_skel.find_bone("Hips"), maps[0] if side == "left" else maps[1]],
		[_skel.find_bone(pre + "UpLeg"), maps[2] if side == "left" else maps[3]]]
	var worst := 0.0
	var at := Vector3.ZERO
	var way := Vector3.ZERO
	var went := -1
	var gz := CLEAR_DEPTH * 100.0
	var gap := HAND_GAP + float(GAP_MORE.get(_model_name, 0.0))
	var xn := BodyClear.X_N
	for f: Array in frames:
		var b: int = f[0]
		if b < 0:
			continue
		var tab: PackedByteArray = f[1]
		var pose := _skel.get_bone_global_pose(b)
		var inv := pose.affine_inverse()
		var rb := _skel.get_bone_global_rest(b).basis
		# (its out, forward and back, in the skeleton's frame now)
		var to_skel := pose.basis * rb.inverse()
		for p in pts:
			var r := rb * (inv * p)
			var yi := floori((r.y - BodyClear.Y0) / BodyClear.Y_STEP)
			if yi < 0 or yi >= BodyClear.Y_N:
				continue
			var lat := r.x * sgn
			var zc := r.z * 100.0 + 100.0
			var x_in := maxi(0, floori((lat - gap - BodyClear.X0) / BodyClear.X_STEP))
			var x_at := floori((lat - BodyClear.X0) / BodyClear.X_STEP)
			if x_at < 0 or x_in >= xn:
				continue
			# inside: its own place (and HAND_GAP in toward the body) covered
			var front := -1.0
			var back := 999.0
			for xi in range(x_in, mini(x_at, xn - 1) + 1):
				var k := (yi * xn + xi) * 2
				var lo := float(tab[k])
				var hi := float(tab[k + 1])
				if hi >= lo and zc >= lo - gz and zc <= hi + gz:
					front = maxf(front, hi)
					back = minf(back, lo)
			if front < 0.0:
				continue
			# out: past every place further out that covers its depth, in a run
			var reach := lat
			for xi in range(maxi(x_at, 0), xn):
				var k := (yi * xn + xi) * 2
				var lo := float(tab[k])
				var hi := float(tab[k + 1])
				if hi >= lo and zc >= lo - gz and zc <= hi + gz:
					reach = BodyClear.X0 + float(xi + 1) * BodyClear.X_STEP
				elif xi > x_at:
					break
			var ways := [[reach + gap - lat, Vector3(sgn, 0.0, 0.0)],
				[(front + gz - zc) * 0.01, Vector3(0.0, 0.0, 1.0)],
				[(zc - (back - gz)) * 0.01, Vector3(0.0, 0.0, -1.0)]]
			var best: Array = ways[0]
			if not_way != Vector3.ZERO:
				var b_w := _skel.global_transform.basis * to_skel
				ways = ways.filter(func(w: Array) -> bool: return (b_w * (w[1] as Vector3)).normalized().dot(not_way) < 0.5)
				if ways.is_empty():
					continue
				best = ways[0]
				# (out to the side if it can: the one way, held to. Whichever was
				# shortest changed from look to look, side then front, and the
				# hand went through him between them)
				if absf((best[1] as Vector3).x) > 0.5:
					ways = [best]
			# (27 December: the way it went last kept to, unless another's
			# shorter by CLEAR_KEEP: out to the side in one look and forward in
			# the next, the arm was pushed half of each and stayed in his thigh)
			# (and held to hard while it's being pushed: bending down, out to the
			# side and then forward took Bram's hand 8 cm through his own leg from
			# the one to the other. 28 December)
			var keep := CLEAR_KEEP
			if _action == "lift" and float(_clear_held[side]) > CLEAR_HELD:
				keep = CLEAR_KEEP_HELD
			var kept := float(best[0]) - (keep if _way_id(best) == int(_clear_way[side]) else 0.0)
			for w: Array in ways:
				var cost := float(w[0]) - (keep if _way_id(w) == int(_clear_way[side]) else 0.0)
				if cost < kept:
					kept = cost
					best = w
			var need: float = best[0]
			if clear_log and need > 0.0:
				print("  clear %s %s pt %d: out %.1f z %.1f y %.2f; out %.1f, fwd %.1f, back %.1f cm" % [side, _skel.get_bone_name(b), pts.find(p), lat * 100.0, zc - 100.0, r.y, float(ways[0][0]) * 100.0, float(ways[1][0]) * 100.0, float(ways[2][0]) * 100.0])
			if need > worst:
				worst = minf(need, 0.15)
				went = _way_id(best)
				at = p
				way = (to_skel * (best[1] as Vector3)).normalized()
	return [worst, at, way, went]


const CLEAR_KEEP := 0.008
const CLEAR_KEEP_HELD := 0.07
const CLEAR_HELD := 0.035    # (radians)
static var clear_way_kept := true
## (which way each hand was last moved out: 0 to the side, 1 forward, 2 back, -1 none of late)
var _clear_way := {"left": -1, "right": -1}

static func _way_id(w: Array) -> int:
	var v: Vector3 = w[1]
	return 0 if absf(v.x) > 0.5 else (1 if v.z > 0.0 else 2)


static var _clear_maps := {}


## A model's map (BodyClear.MAPS), unpacked the first time it's asked for.
static func _clear_map(m: String) -> Array:
	if not _clear_maps.has(m):
		var dec := []
		for s: String in BodyClear.MAPS.get(m, []):
			dec.append(Marshalls.base64_to_raw(s))
		_clear_maps[m] = dec
	return _clear_maps[m]


## The arm turned at the shoulder, `w` of what keeps the hand clear, the
## way _clear_need says (twice, as each turn is reckoned for the worst place
## alone), no more than HAND_PUSH_MAX in all.
## (7 December, Gary: "Players hand also shakes when not moving", and Bram
## stood by the child before he lifts it.) Standing still, a hand that hangs
## at its clothes' edge breathes in and out across it: the need came and went
## from one frame to the next (nothing, then HAND_GAP and more), and the whole
## arm flicked out five degrees for a frame and back, a dozen times in two
## seconds. With `still`, the push is held: the most it's needed over the
## last CLEAR_HOLD s, come in over CLEAR_IN s and let go over CLEAR_OUT s
## once it's needed no more, the way it goes kept from when it was last
## needed (_keep_clear_still). Walking (or talking: hands that move quickly) it's as before, at
## once, so a swinging hand never goes into the clothes. `clear_still`
## false: the before (tests/still_shake_probe).
const CLEAR_HOLD := 0.7
const CLEAR_IN := 0.22
const CLEAR_OUT := 0.6
static var clear_still := true
## (the same night: walking, the push came and went as the swinging hand met
## its clothes, the arm flicking twelve to twenty-eight degrees in a frame;
## the cast's hands as they walked. Walking it's eased too now, quickly:
## in over CLEAR_IN_WALK, out over CLEAR_OUT_WALK, held CLEAR_HOLD_WALK, so
## the hand may brush its clothes for a frame or two at the swing's end.
## `clear_walk_eased` false: at once, as before.)
const CLEAR_IN_WALK := 0.06
const CLEAR_OUT_WALK := 0.2
const CLEAR_HOLD_WALK := 0.12
static var clear_walk_eased := true
var _clear_held := {"left": 0.0, "right": 0.0}    # the turn as drawn (radians; the tests read it)
var _clear_age := {"left": 99.0, "right": 99.0}   # since it was last needed (s)

func _keep_clear(side: String, w: float, delta := 0.0, still := false) -> void:
	var pre := "Left" if side == "left" else "Right"
	var ua := _skel.find_bone(pre + "Arm")
	if w <= 0.001 or ua < 0:
		_clear_q[side] = Quaternion.IDENTITY
		_clear_mid[side] = Quaternion.IDENTITY
		_clear_want[side] = Quaternion.IDENTITY
		return
	if still:
		_keep_clear_still(side, w, delta, ua)
		return
	if clear_walk_eased and walking and delta > 0.0:
		_keep_clear_still(side, w, delta, ua, CLEAR_IN_WALK, CLEAR_OUT_WALK, CLEAR_HOLD_WALK)
		# (stopping, his arm's still on its way down: _clear_down)
		_clear_down[side] = 0.0
		return
	var g0 := _skel.get_bone_global_pose(ua).basis.orthonormalized()
	_clear_passes(side, w, ua)
	# (what it was turned, kept: as they stop, the standing push takes over
	# from it rather than from nothing, so the arm doesn't drop in a frame)
	var q := (_skel.get_bone_global_pose(ua).basis.orthonormalized() * g0.inverse()).get_rotation_quaternion().normalized()
	_clear_q[side] = q
	_clear_mid[side] = q
	_clear_want[side] = q
	_clear_age[side] = 0.0 if q.get_angle() > 0.0001 else 99.0


## The two passes of _keep_clear, the arm turned as they go.
func _clear_passes(side: String, w: float, ua: int) -> void:
	var turned := 0.0
	var most := deg_to_rad(HAND_PUSH_BENT if _action == "lift" or seat >= 0.0 or (not walking and float(_clear_down[side]) < CLEAR_DOWN) else HAND_PUSH_MAX)
	for pass_i in 2:
		var nd := _clear_need(side)
		var need: float = nd[0]
		if need <= 0.001:
			return
		if clear_way_kept:
			_clear_way[side] = nd[3]
		var way: Vector3 = nd[2]
		var d: Vector3 = (nd[1] as Vector3) - _skel.get_bone_global_pose(ua).origin
		var perp := d - way * d.dot(way)
		var axis := d.cross(way)
		if perp.length() < 0.1 or axis.length() < 0.001:
			return
		var th := minf(asin(clampf(need / perp.length(), 0.0, 1.0)), most - turned)
		if clear_log:
			print("keep_clear %s pass %d: need %.1f cm, turn %.1f deg" % [side, pass_i, need * 100.0, rad_to_deg(th)])
		if th <= 0.0001:
			return
		turned += th
		_turn_global(ua, Quaternion(axis.normalized(), th * clampf(w, 0.0, 1.0)))


## Standing still (_keep_clear's `still`): the push held and eased. The turn
## that keeps the hand clear is worked out as ever (both passes) and then
## not drawn as it is: the arm is turned from where it was drawn last frame
## towards it, CLEAR_IN s to come in and CLEAR_OUT to go, and when it's
## needed no more, it's kept for CLEAR_HOLD s first. (Which way is shortest
## out of the clothes, out to the side or forward, and which point of the
## hand is worst, can change from one frame to the next as they breathe: it
## turned the arm one way, then another, eleven degrees apart.)
var _clear_q := {"left": Quaternion.IDENTITY, "right": Quaternion.IDENTITY}    # the turn as drawn
var _clear_want := {"left": Quaternion.IDENTITY, "right": Quaternion.IDENTITY} # the turn wanted of late
var _clear_mid := {"left": Quaternion.IDENTITY, "right": Quaternion.IDENTITY}  # (the first of the two easings)

## (8 December, Gary: "Brams arms shake when player not moving". Stood in the
## snow with the walk his and nothing pressed, he looks up as the sky tears:
## a gesture, so his arms are let go of (HandEase's `ka`, to nothing over
## EASE_SECS). The held turn was drawn whole until that moment and then not
## at all: his hand jumped three to four centimetres in a frame as the look
## up began, and again as it ended, when the turn held from before it was
## laid back on whole. Now the turn is reckoned and held at its full size,
## whatever `w`, and drawn `w` of the way: it goes and comes with the arm's
## own easing. `clear_fades` false: the before (tests/white_sky_idle_probe).)
static var clear_fades := true
## (how long an arm that's come down to his side is still settling there, s)
const CLEAR_DOWN := 0.5
static var clear_down_quick := true
## (s: at 0.03 it kicked, Tam's hand 7 cm in a frame as he stopped; at 0.16 it was
## late, and the hand was in his leg a fifth of a second)
static var clear_down_in := 0.05
var _clear_down := {"left": 99.0, "right": 99.0}
var _clear_clip := {}

func _keep_clear_still(side: String, w: float, delta: float, ua: int, t_in := CLEAR_IN, t_out := CLEAR_OUT, hold := CLEAR_HOLD) -> void:
	var was := _skel.get_bone_pose_rotation(ua)
	var g0 := _skel.get_bone_global_pose(ua).basis.orthonormalized()
	_clear_passes(side, 1.0 if clear_fades else w, ua)
	# (the whole turn the two passes made, in the skeleton's frame)
	var g1 := _skel.get_bone_global_pose(ua).basis.orthonormalized()
	var q_now := (g1 * g0.inverse()).get_rotation_quaternion().normalized()
	var needed := q_now.get_angle() > 0.0001
	_skel.set_bone_pose_rotation(ua, was)
	if needed:
		_clear_want[side] = q_now
		_clear_age[side] = 0.0
	else:
		_clear_age[side] = float(_clear_age[side]) + delta
		if float(_clear_age[side]) > hold:
			_clear_want[side] = Quaternion.IDENTITY
			_clear_way[side] = -1
	var want: Quaternion = _clear_want[side]
	var held: Quaternion = _clear_q[side]
	var mid: Quaternion = _clear_mid[side]
	# (27 December, the bot's watch on hands: an arm let down from whatever it
	# was doing got to his side before the push did, and the hand went 4 to 6
	# cm into his hip or thigh and out again. While the arm's still coming down
	# the push comes in as quickly as it does walking.)
	# (and going from one clip to another, up from bending or a knee, though it
	# was kept clear in that one too. 28 December)
	# (or still going over from the last: Settle takes longer than the blend did.
	# 29 December)
	if _clear_clip.get(side, "") != _clip or (settle and _still_settling()):
		_clear_clip[side] = _clip
		_clear_down[side] = 0.0
	_clear_down[side] = 0.0 if w < 0.999 else float(_clear_down[side]) + delta
	if clear_down_quick and float(_clear_down[side]) < CLEAR_DOWN:
		t_in = minf(t_in, clear_down_in)
	# (27 December: pushed the same way but less, it's let go gently; pushed
	# another way it's as urgent as being pushed more. Told by the size of the
	# turn alone, an arm stopping from a walk kept the walk's push, forward,
	# for half a second while its hand was in his hip and wanted to go out)
	var more := want.get_angle() > held.get_angle() + 0.0001
	if clear_down_quick and not more and want.get_angle() > 0.0001:
		more = want.angle_to(held) > held.get_angle() - want.get_angle() + 0.01
	var secs := t_in if more else t_out
	# (two easings one after the other, each half as long: the arm's speed
	# changes smoothly as well as its place, so a change of what's wanted
	# isn't a kick)
	var k := 1.0 - exp(-maxf(delta, 0.0) / (secs * 0.5))
	mid = mid.slerp(want, k).normalized()
	held = held.slerp(mid, k).normalized()
	_clear_mid[side] = mid
	_clear_q[side] = held
	var drawn := Quaternion.IDENTITY.slerp(held, clampf(w, 0.0, 1.0)).normalized() if clear_fades else held
	_clear_held[side] = drawn.get_angle()
	if drawn.get_angle() > 0.0001:
		_turn_global(ua, drawn)


## (3 December, Gary's "1 yes": the cast's hands went through their clothes
## as they talked, the talk clip's gestures laid on their own bodies.)
## Talking, standing or sitting, with nothing in that hand: it's kept clear
## as when they walk (_keep_clear), the gestures otherwise as the clip has
## them.
func _talk_clear_wanted(side: String) -> bool:
	if not (_clip == "talk" or _clip.begins_with("sat_talk")) or _action != "" or _lying > 0.001:
		return false
	return _hand_free(side)


## (27 December, the bot measuring everybody's arms: a gesture of Bram's as he
## began to talk bent his wrist 72 degrees to his little finger's side, where a
## wrist goes about 30.) The talk clips' wrists, sideways, no further than a
## wrist goes: past WRIST_SIDE the hand's turned back about its own palm, the
## arm and the gesture otherwise the clip's.
const WRIST_SIDE := Vector2(-34.0, 24.0)    # (degrees: to the little finger, to the thumb)
static var wrist_limited := true


## The same for how far the forearm's rolled over (Corin's mam, all the while she
## talks: her palm turned up and on round, 34 degrees past where a forearm stops).
## Reckoned as tests/arm_limits.gd does: 0 is the palm right up, 180 right over.
const ROLL_SIDE := Vector2(-5.0, 180.0)

var _roll_past := {}   # which stop each forearm's past now (1 over, -1 up)
func _limit_roll(side: String, w: float) -> void:
	if not wrist_limited or w <= 0.001:
		return
	var pre := "Left" if side == "left" else "Right"
	var ua := _skel.find_bone(pre + "Arm")
	var fa := _skel.find_bone(pre + "ForeArm")
	var h := _skel.find_bone(pre + "Hand")
	var i1 := _skel.find_bone(pre + "HandIndex1")
	var p1 := _skel.find_bone(pre + "HandPinky1")
	if p1 < 0:
		p1 = _skel.find_bone(pre + "HandRing1")
	if ua < 0 or fa < 0 or h < 0 or i1 < 0 or p1 < 0:
		return
	var e := _skel.get_bone_global_pose(fa).origin
	var u := (e - _skel.get_bone_global_pose(ua).origin).normalized()
	var f := (_skel.get_bone_global_pose(h).origin - e).normalized()
	# (an arm all but straight has no hinge to say which way is up: eased in with the bend)
	var bend := rad_to_deg(u.angle_to(f))
	w *= smoothstep(15.0, 35.0, bend)
	if w <= 0.001:
		return
	var axis := u.cross(f).normalized()
	var up_arm := (-u - f * (-u).dot(f)).normalized()
	var medial := axis if side == "left" else -axis
	var th := _skel.get_bone_global_pose(i1).origin - _skel.get_bone_global_pose(p1).origin
	th = th - f * th.dot(f)
	if th.length() < 0.001:
		return
	th = th.normalized()
	var roll := rad_to_deg(atan2(th.dot(up_arm), -th.dot(medial)))
	if roll <= -90.0:
		roll += 360.0
	# (29 December, tests/pose_watch.gd: halfway round what a forearm can't do,
	# the nearer stop is the other one, and Corin's hand went over by 111 degrees
	# in a frame and back again, every three seconds all evening. It's brought
	# back to the stop it went past, and to no other faster than a hand turns)
	var past: float = _roll_past.get(side, 0.0) if arms_steady else 0.0
	if past > 0.0 and roll < ROLL_SIDE.x:
		roll += 360.0
	elif past < 0.0 and roll > ROLL_SIDE.y:
		roll -= 360.0
	var over := roll - clampf(roll, ROLL_SIDE.x, ROLL_SIDE.y)
	_roll_past[side] = signf(over) if absf(over) >= 0.1 else 0.0
	if absf(over) < 0.1:
		return
	# (which way about the forearm brings it back)
	var a := deg_to_rad(over) * clampf(w, 0.0, 1.0)
	var t1 := th.rotated(f, a)
	var r1 := rad_to_deg(atan2(t1.dot(up_arm), -t1.dot(medial)))
	if r1 <= -90.0:
		r1 += 360.0
	if absf(r1 - roll + rad_to_deg(a)) > 1.0:
		a = -a
	_turn_global(fa, Quaternion(f, a))


## (`give`: that much further each way, degrees)
func _limit_wrist(side: String, w: float, give := 0.0) -> void:
	if not wrist_limited or w <= 0.001:
		return
	var pre := "Left" if side == "left" else "Right"
	var h := _skel.find_bone(pre + "Hand")
	var fa := _skel.find_bone(pre + "ForeArm")
	var i1 := _skel.find_bone(pre + "HandIndex1")
	var p1 := _skel.find_bone(pre + "HandPinky1")
	if p1 < 0:
		p1 = _skel.find_bone(pre + "HandRing1")
	var pr := _palm_rest(pre)
	if h < 0 or fa < 0 or i1 < 0 or p1 < 0 or pr.is_empty():
		return
	var gh := _skel.get_bone_global_pose(h)
	var fore := (gh.origin - _skel.get_bone_global_pose(fa).origin).normalized()
	var fingers := (gh.basis * (pr[0] as Vector3)).normalized()
	var palm := (gh.basis * (pr[1] as Vector3)).normalized()
	var thumb := _skel.get_bone_global_pose(i1).origin - _skel.get_bone_global_pose(p1).origin
	thumb = thumb - fingers * thumb.dot(fingers) - palm * thumb.dot(palm)
	if thumb.length() < 0.001:
		return
	thumb = thumb.normalized()
	# (the forearm's way as the hand has it: how far off its fingers' line, sideways)
	var dev := rad_to_deg(atan2(-fore.dot(thumb), fore.dot(fingers)))
	var over := dev - clampf(dev, WRIST_SIDE.x - give, WRIST_SIDE.y + give)
	if absf(over) < 0.1 or absf(dev) > 150.0:
		return
	# (turned so the fingers go away from the side they're bent to)
	var ax := thumb.cross(fingers).normalized()
	_turn_global(h, Quaternion(ax, deg_to_rad(over) * clampf(w, 0.0, 1.0)))


## (3 December, Gary's "2 yes": sitting, the cast kept their standing clip's
## arms, hanging straight down past the seat: on a bench, into it.) Sitting
## still on an ordinary seat with nothing in a hand, it rests on the thigh,
## palm down, REST_ALONG of the way from hip to knee, on top of their clothes
## as BodyClear has them (REST_LIFT the palm's bone line over them), the
## fingers turned REST_TURN in from straight down the thigh and loosely
## curled; the elbow out and back. Eased in over REST_SECS as they settle,
## and out as they stand or talk (talking, the clip's hands move with the
## words, kept clear of their clothes).
const REST_ALONG := 0.55
const REST_OUT := 0.01
const REST_TURN := 22.0
const REST_LIFT := 0.024
## How far out and back the elbows go as they rest there, by model: Bram's a
## broad man in a thick coat, and his forearms went 2 to 4 cm into its front as
## he sat back. And how far back the hands come then.
const REST_ELBOW := {"bram": Vector2(1.4, -0.3), "bram_coat": Vector2(1.4, -0.3)}
const REST_LEANT := {"bram": 0.52, "bram_coat": 0.52}
const REST_PALM := 0.055
const REST_SECS := 0.6
## Leaving the lap to talk, or to reach for something, they stay on it for
## LAP_HOLD s while the clip goes over or the reach takes hold: the sat clip's
## own arms hang straight down through his thighs, and let go at once both
## hands went 7 or 8 cm into them on the way up (28 December, the Thornwood's
## camp). Then let go over LAP_GO.
const LAP_HOLD := 0.3
const LAP_GO := 0.35
const LAP_UP := 0.2
const REST_ALONG_LEANT := 0.42
## (rubbing their hands: RUB_ALONG of the way from the hips to the knees,
## RUB_UP over their clothes, each palm RUB_GAP out of the middle, sliding
## RUB_SLIDE either way RUB_HZ times a second)
const RUB_ALONG := 0.5
const RUB_UP := 0.035
const RUB_GAP := 0.016
const RUB_SLIDE := 0.022
const RUB_HZ := 1.6
## (1 January 2027, Gary: "When you click on the barrel beams arms go into his
## body". The riddle's picture is the first close one of him sat on his stool,
## and a third of the time he was rubbing his hands: half way down the lap of a
## broad man with a belly is hard up against it, so his forearms had nowhere to
## go but through his sides. By his skin, 8 to 11 cm of each forearm inside
## him, where his hands at rest on his thighs brush him by 2. Held out in front
## of him where they clear him (tests/sit_rub_peek.tscn `search`), his wrists
## can't bring his palms together: he looked to be warming them at a fire that
## wasn't there. And it wasn't only him: the move was made on 3 December for
## the bodies of the day, and of the 23 who can sit now it put 5 cm and more of
## a forearm through nine others, the hero and Corin among them, 6.9 and 10.1.)
## So these don't rub their hands: sat, they lean back and cross their ankles,
## their hands on their thighs. The rest do it within 2.2 cm of themselves.
## `tests/sit_rub_peek.tscn -- <dir> all` measures everyone and says who's to
## be added here, or can come off: run it when somebody has a new body.
const NO_RUB := ["bram", "bram_coat", "corin", "enforcer", "hale", "hob", "krell", "player_a", "sun_guard", "trader", "ysa"]
## (the tests': [how far down the lap, how far up over it, the elbows out, and back], or empty)
static var rub_try: Array = []
## (false: the before)
static var sit_rest := true


## An arm as it's been put, and put so again (its own three bones).
func _arm_now(side: String) -> Array:
	var out := []
	for b: String in ["Arm", "ForeArm", "Hand"]:
		var i := _skel.find_bone(("Left" if side == "left" else "Right") + b)
		out.append([i, _skel.get_bone_pose_rotation(i) if i >= 0 else Quaternion.IDENTITY])
	return out


func _put_arm(_side: String, arm: Array, w := 1.0) -> void:
	for row: Array in arm:
		if int(row[0]) >= 0:
			_skel.set_bone_pose_rotation(int(row[0]), _skel.get_bone_pose_rotation(int(row[0])).slerp(row[1], w))


## Sat, as they'd have to be for a hand to be kept on the lap a moment longer.
func _lap_there(side := "") -> bool:
	return sit_rest and seat >= 0.0 and _seat_pose == "" and not walking and (_clip.begins_with("sat_") or _other_hand(side)) \
		and (_action == "" or _other_hand(side)) and _lying <= 0.001


## The hand a one-handed move sat down doesn't use: it stays in the lap (Bram held a
## card up to the light with his right, and for four seconds his left hung through his
## thigh. 29 December, the bot's).
func _other_hand(side: String) -> bool:
	return side == "left" and _action.begins_with("sat_play_card")


func _rest_wanted(side: String) -> bool:
	if not sit_rest or seat < 0.0 or _seat_pose != "" or walking or not (_clip.begins_with("sat_idle") or _other_hand(side)) \
			or (_action != "" and not _other_hand(side)) or _lying > 0.001:
		return false
	return _hand_free(side)


func _rest_hand(side: String, w: float) -> void:
	if w <= 0.001:
		return
	var pre := "Left" if side == "left" else "Right"
	var ul := _skel.find_bone(pre + "UpLeg")
	var lg := _skel.find_bone(pre + "Leg")
	var ua := _skel.find_bone(pre + "Arm")
	var fa := _skel.find_bone(pre + "ForeArm")
	var h := _skel.find_bone(pre + "Hand")
	var pr := _palm_rest(pre)
	if ul < 0 or lg < 0 or ua < 0 or fa < 0 or h < 0 or pr.is_empty():
		return
	var sgn := float(BodyClear.LEFT_SIGN.get(_model_name, 1.0)) * (1.0 if side == "left" else -1.0)
	var pose := _skel.get_bone_global_pose(ul)
	var rb := _skel.get_bone_global_rest(ul).basis
	var to_skel := pose.basis * rb.inverse()
	var thigh_len := _skel.get_bone_global_rest(ul).origin.distance_to(_skel.get_bone_global_rest(lg).origin)
	# the top of their clothes there (the thigh's map: its forward at rest is
	# up now, the thigh raised)
	# (leaning back, the hands come back up the thighs with them)
	var ry := -lerpf(REST_ALONG, float(REST_LEANT.get(_model_name, REST_ALONG_LEANT)), clampf(float(_sit_k.lean), 0.0, 1.0)) * thigh_len
	var top := 0.07
	var maps := _clear_map(_model_name)
	if maps.size() >= 4:
		var tab: PackedByteArray = maps[2] if side == "left" else maps[3]
		var yi := floori((ry - BodyClear.Y0) / BodyClear.Y_STEP)
		var xi := floori((REST_OUT - BodyClear.X0) / BodyClear.X_STEP)
		if yi >= 0 and yi < BodyClear.Y_N:
			var hi_most := -1.0
			for x in range(xi - 1, xi + 2):
				if x < 0 or x >= BodyClear.X_N:
					continue
				var k := (yi * BodyClear.X_N + x) * 2
				if tab[k + 1] >= tab[k]:
					hi_most = maxf(hi_most, float(tab[k + 1]))
			if hi_most > 0.0:
				top = hi_most * 0.01 - 1.0
	var up_t := (to_skel * Vector3(0.0, 0.0, 1.0)).normalized()
	var out_t := (to_skel * Vector3(sgn, 0.0, 0.0)).normalized()
	var palm := pose * (rb.inverse() * Vector3(REST_OUT * sgn, ry, top + REST_LIFT))
	var down_thigh := (_skel.get_bone_global_pose(lg).origin - pose.origin).normalized()
	var t := deg_to_rad(REST_TURN)
	var f_t := (down_thigh * cos(t) - out_t * sin(t)).normalized()
	var p_t := -up_t
	p_t = (p_t - f_t * p_t.dot(f_t)).normalized()
	# rubbing them together: both palms to the middle of the lap, a little
	# up, facing each other, the fingers forward and up, each sliding along
	# the other
	var rub := clampf(float(_sit_k.rub), 0.0, 1.0)
	if rub > 0.002:
		var oul := _skel.find_bone(("Right" if side == "left" else "Left") + "UpLeg")
		var olg := _skel.find_bone(("Right" if side == "left" else "Left") + "Leg")
		if oul >= 0 and olg >= 0:
			var hip_mid := (pose.origin + _skel.get_bone_global_pose(oul).origin) * 0.5
			var knee_mid := (_skel.get_bone_global_pose(lg).origin + _skel.get_bone_global_pose(olg).origin) * 0.5
			var fwd_lap := (knee_mid - hip_mid).normalized()
			var rb_own: Array = rub_try if rub_try.size() >= 2 else [RUB_ALONG, RUB_UP]
			var mid := hip_mid.lerp(knee_mid, float(rb_own[0])) + up_t * (top + float(rb_own[1]))
			var f_r := (fwd_lap + up_t * 0.3).normalized()
			var slide := sin(_t * RUB_HZ * TAU + (0.0 if side == "left" else PI)) * RUB_SLIDE
			var at := mid + out_t * RUB_GAP * stature() / 1.75 + f_r * slide
			palm = palm.lerp(at, rub)
			f_t = f_t.slerp(f_r, rub).normalized()
			var p_r := -out_t
			p_r = (p_r - f_t * p_r.dot(f_t)).normalized()
			p_t = p_t.slerp(p_r, rub)
			p_t = (p_t - f_t * p_t.dot(f_t)).normalized()
	# the arm brought there, the elbow out and back
	var own := (_skel.global_transform.basis.inverse() * (global_transform.basis * Basis(Vector3.UP, _yaw))).orthonormalized()
	var eb: Vector2 = REST_ELBOW.get(_model_name, Vector2(0.7, -0.7))
	if rub > 0.002 and rub_try.size() >= 4:
		eb = eb.lerp(Vector2(float(rub_try[2]), float(rub_try[3])), rub)
	var hint := own * Vector3(eb.x if side == "left" else -eb.x, -0.2, eb.y)
	var wrist := palm - f_t * REST_PALM * stature() / 1.75
	var w_now := _skel.get_bone_global_pose(h).origin
	_two_bone(ua, fa, h, w_now.lerp(wrist, clampf(w, 0.0, 1.0)), hint)
	# the hand palm down along the thigh
	var f_b: Vector3 = pr[0]
	var p_b: Vector3 = pr[1]
	var mb := Basis(f_b, p_b, f_b.cross(p_b)).orthonormalized()
	var mt := Basis(f_t, p_t, f_t.cross(p_t)).orthonormalized()
	var gp := _skel.get_bone_global_pose(h)
	var q_was := gp.basis.orthonormalized().get_rotation_quaternion()
	var q := q_was.slerp((mt * mb.transposed()).orthonormalized().get_rotation_quaternion(), clampf(w, 0.0, 1.0))
	var pb := _skel.get_bone_global_pose(fa).basis.orthonormalized()
	_skel.set_bone_pose_rotation(h, (pb.inverse() * Basis(q)).get_rotation_quaternion())
	_curl_fingers(pre, h, p_b, f_b, EASE_CURL * 0.6 * (1.0 - 0.7 * rub) * clampf(w, 0.0, 1.0))


## Standing: the most of `wrist` (the wrist's turn toward the walk's) that
## leaves the hand clear of their clothes, the fingers as yet uncurled. The
## hand's own turn is put back as it was.
## (7 December, Gary: "Players hand also shakes when not moving".) Each try
## of the search turned the hand (put back after it) and rolled the forearm
## with it (_natural_wrist shares a hand's turn with the forearm), and the
## forearm wasn't put back: on every WRIST_EVERY-th frame the forearm had
## been rolled by up to six tries over before the hand was eased for real,
## so the forearm and hand jumped and came back ten times a second, a shake.
## Both are put back after each try now. `wrist_room_keeps_fore` false: the
## forearm left as the tries left it (tests/still_shake_probe's before).
static var wrist_room_keeps_fore := true

func _wrist_room(side: String, wrist: float) -> float:
	var pre := "Left" if side == "left" else "Right"
	var h := _skel.find_bone(pre + "Hand")
	if h < 0:
		return wrist
	var fa := _skel.find_bone(pre + "ForeArm")
	var was := _skel.get_bone_pose_rotation(h)
	var fa_was := _skel.get_bone_pose_rotation(fa) if fa >= 0 else Quaternion.IDENTITY
	var put_back := func() -> void:
		_skel.set_bone_pose_rotation(h, was)
		if fa >= 0 and wrist_room_keeps_fore:
			_skel.set_bone_pose_rotation(fa, fa_was)
	_ease_hand(side, 0.0, wrist)
	var ok: bool = float(_clear_need(side)[0]) <= 0.001
	put_back.call()
	if ok:
		return wrist
	var lo := 0.0
	var hi := wrist
	for i in 5:
		var mid := (lo + hi) * 0.5
		_ease_hand(side, 0.0, mid)
		if float(_clear_need(side)[0]) <= 0.001:
			lo = mid
		else:
			hi = mid
		put_back.call()
	return lo


## A bone turned by `q` in the skeleton's own frame (about its own place),
## its children with it.
func _turn_global(b: int, q: Quaternion) -> void:
	var g := _skel.get_bone_global_pose(b)
	var nb := Basis(q) * g.basis
	var par := _skel.get_bone_parent(b)
	var pb := _skel.get_bone_global_pose(par).basis if par >= 0 else Basis.IDENTITY
	_skel.set_bone_pose_rotation(b, (pb.orthonormalized().inverse() * nb.orthonormalized()).get_rotation_quaternion())


func _add_hand_ease() -> void:
	if _skel == null or not (HAND_EASE.has(_model_name) or ARM_EASE.has(_model_name) or BodyClear.MAPS.has(_model_name)) or _skel.has_node("HandEase"):
		return
	var he := HandEase.new()
	he.name = "HandEase"
	he.fig = self
	_skel.add_child(he)
	# (after their posture, before any reach or turn of a hand)
	_skel.move_child(he, 1 if _skel.has_node("Posture") else 0)
	settle_first()


## (2 December, night) An arm to be drawn in: walking as for its hand, or, for
## a model on ARM_STAND, standing still in its standing clip with that hand
## doing nothing.
func _arm_wanted(side: String) -> bool:
	if _ease_wanted(side):
		return true
	if not arm_stand or not (ARM_STAND.has(_model_name) or ARM_EASE.has(_model_name)) or walking or _clip != "idle" or _action != "" or seat >= 0.0 or _lying > 0.001:
		return false
	return _hand_free(side)

## (`arm_stand` false: their arms as the standing clip has them, the before)
static var arm_stand := true


## (27 December, the bot's watch on hands: the hero's thumb 2 cm in his thigh
## while he stood with a light in that hand.) Standing with something fixed to a
## hand, the arm's left as the clip has it, but the hand's kept off his clothes.
func _held_clear_wanted(side: String) -> bool:
	if not arm_stand or not (ARM_EASE.has(_model_name) or BodyClear.MAPS.has(_model_name)) or walking or seat >= 0.0 or _lying > 0.001:
		return false
	# (down on a knee as well: his arms are the clip's, and hung 4 to 5 cm into
	# his thighs all through the cellar and the Pale Herald)
	# (and bent to pick something up: Bram's was 7 cm into his coat. 28 December)
	if not (_clip == "idle" and _action == "") and not _action.begins_with("kneel") and _action != "lift":
		return false
	return _hand_free(side, true)


## (Gary's "2 yes") A hand eased: walking, as ever, and standing too wherever
## the arm is drawn in standing, so the flat, spread fingers of the standing
## clips hang loose as well.
func _hand_wanted(side: String) -> bool:
	if _ease_wanted(side):
		return true
	return hand_stand and hand_ease and _arm_wanted(side)

## (`hand_stand` false: hands eased only walking, the before)
static var hand_stand := true


func _ease_wanted(side: String) -> bool:
	if not hand_ease or not walking or _clip != "walk" or _action != "" or seat >= 0.0 or _lying > 0.001:
		return false
	return _hand_free(side)


## A hand that's doing nothing else: not reaching, turned, holding or
## gripping, with nothing fixed to it.
## (`or_held`: or with only something fixed to it)
func _hand_free(side: String, or_held := false) -> bool:
	# (27 December: a thing held in one hand is that hand's; the other hangs
	# free, and is kept off its owner's clothes as ever)
	if (_palms.has(side) and not bool(_palm_going.get(side, false))) or reaching(side) or not _grip.is_empty():
		return false
	if not _in_hands.is_empty() and (String(_in_hands.mode) == "between" or String(_in_hands.side) == side):
		return false
	# (a walking stick planted, or the hand that carries one: Nell's right, her
	# stick part of her model; drawn in, the stick ran into her skirt)
	if not _stick.is_empty() or (side == "right" and STICKS.has(_model_name)):
		return false
	if or_held:
		return true
	# (nothing fixed to that hand: a lantern's pole, a letter)
	var pre := "Left" if side == "left" else "Right"
	for c in _skel.get_children():
		if c is BoneAttachment3D and String((c as BoneAttachment3D).bone_name).begins_with(pre + "Hand") and c.name != "NameMark":
			for held in c.get_children():
				if held is Node3D and (held as Node3D).visible:
					return false
	return true


func _ease_hand(side: String, w: float, wrist := -1.0) -> void:
	var pre := "Left" if side == "left" else "Right"
	var h := _skel.find_bone(pre + "Hand")
	var fa := _skel.find_bone(pre + "ForeArm")
	if wrist < 0.0:
		wrist = w
	var pr := _palm_rest(pre)
	if maxf(w, wrist) <= 0.001 or h < 0 or fa < 0 or pr.is_empty():
		return
	var f_b: Vector3 = pr[0]
	var p_b: Vector3 = pr[1]
	# (the wrist: walking only; standing, the fingers alone, as the
	# wrist turned along the forearm put the hand into a long coat or apron)
	if wrist > 0.001:
		var gp := _skel.get_bone_global_pose(h)
		var fore := gp.origin - _skel.get_bone_global_pose(fa).origin
		if fore.length() < 0.02:
			return
		fore = fore.normalized()
		# its fingers on along the forearm; its palm in to the leg and a little
		# back (their own frame: x to their left), square to the fingers' line
		var f_t := (gp.basis * f_b).normalized().slerp(fore, EASE_STRAIGHT).normalized()
		var inw := Vector3(1.0 if side == "right" else -1.0, 0.0, -EASE_BACK).normalized()
		var p_t := (_skel.global_transform.basis.inverse() * (global_transform.basis * (Basis(Vector3.UP, _yaw) * inw))).normalized()
		p_t = p_t - f_t * p_t.dot(f_t)
		if p_t.length() < 0.05:
			return
		p_t = p_t.normalized()
		var mb := Basis(f_b, p_b, f_b.cross(p_b)).orthonormalized()
		var mt := Basis(f_t, p_t, f_t.cross(p_t)).orthonormalized()
		var q_was := gp.basis.orthonormalized().get_rotation_quaternion()
		var q := q_was.slerp((mt * mb.transposed()).orthonormalized().get_rotation_quaternion(), clampf(wrist, 0.0, 1.0))
		if wrist_natural:
			q = _natural_wrist(h, fa, gp, q_was, q, f_b)
		var pb := _skel.get_bone_global_pose(fa).basis.orthonormalized()
		_skel.set_bone_pose_rotation(h, (pb.inverse() * Basis(q)).get_rotation_quaternion())
	_curl_fingers(pre, h, p_b, f_b, EASE_CURL * clampf(w, 0.0, 1.0))


## Turns a bone's pose about `axis` (the skeleton's frame) by `ang`, its
## children with it (OPEN_FLAT).
## A wrist that turns the way a wrist does (11 November, Gary: eating the
## porridge the "players arm twists in an unnatural way"; opening Bram's box
## "his hand is twisted in an unnatural way"; Corin giving the coin, "arms
## are distorted in weird ways"; Bram at the timber, "his arms distort in
## weird ways"). Until now a hand asked to face somewhere (palm()) was
## turned there at the wrist alone, however far that was from where the
## forearm had it: palm up from a forearm that had it palm down was half a
## turn at one joint, and the skin between the forearm and the hand wrung
## like a cloth; a palm asked to lie on a lid swinging up past upright bent
## the hand back past a right angle. A real forearm does the rolling (its
## two bones cross along its whole length) and a real wrist only bends, and
## not far. So:
##   the roll: of the turn asked for about the forearm's own length, the
##     forearm takes FORE_SHARE (rolling about its length moves nothing: the
##     wrist stays where the reach put it); the wrist keeps the rest, up to
##     WRIST_ROLL_MOST, and what's over that's the forearm's too.
##   the bend: the hand's own length never more than WRIST_BEND_MOST off the
##     forearm's; asked for more, it stops there.
## `q_was` is the hand as the clip and the reach left it, `q` as asked;
## returns the hand as it'll be drawn. Figure3D.wrist_natural = false gives
## the old wrist (the tests' before).
const FORE_SHARE := 0.7
const FORE_ROLL_WAS := deg_to_rad(125.0)   # (the most the forearm took till 29 December: `arms_steady`)
const WRIST_ROLL_MOST := deg_to_rad(50.0)
const WRIST_BEND_MOST := deg_to_rad(72.0)
static var wrist_natural := true
## (for the tests) The most any wrist was asked to bend and to roll past
## what it does, since this was last emptied: {"bend": degrees, "roll":
## degrees, "bend_who": ..., "roll_who": ...}.
static var wrist_over := {}

func _natural_wrist(h: int, fore: int, gp: Transform3D, q_was: Quaternion, q: Quaternion, f_b: Vector3) -> Quaternion:
	var fa_g := _skel.get_bone_global_pose(fore)
	var ax := gp.origin - fa_g.origin
	if ax.length() < 0.02:
		return q
	ax = ax.normalized()
	# the roll asked for about the forearm, from where the hand is
	var d := (q * q_was.inverse()).normalized()
	var tw := _twist_about(d, ax)
	# (29 December, tests/pose_watch.gd: asked to turn right over, the short way
	# round is one way in one frame and the other in the next, and the forearm
	# went over by 111 degrees and back: Corin's, resting in his lap, every three
	# seconds of the evening. It goes the way a forearm can)
	if arms_steady and absf(tw) > deg_to_rad(110.0):
		var can := _roll_way(h, fore, ax, q_was, q)
		if can != 0.0 and signf(can) != signf(tw):
			tw += signf(can) * TAU
	var roll := tw - signf(tw) * minf(absf(tw) * (1.0 - FORE_SHARE), WRIST_ROLL_MOST)
	if not arms_steady:
		roll = clampf(tw * FORE_SHARE, -FORE_ROLL_WAS, FORE_ROLL_WAS)
	if absf(roll) > 0.005:
		_turn_bone_about(fore, ax, roll)
	var left := tw - roll
	if absf(left) > WRIST_ROLL_MOST:
		if rad_to_deg(absf(left) - WRIST_ROLL_MOST) > float(wrist_over.get("roll", 0.0)):
			wrist_over["roll"] = rad_to_deg(absf(left) - WRIST_ROLL_MOST)
			wrist_over["roll_who"] = "%s %s" % [_model_name, _skel.get_bone_name(h)]
		q = (Quaternion(ax, -(left - signf(left) * WRIST_ROLL_MOST)) * q).normalized()
	# the bend: the hand's length against the forearm's
	var hl := (Basis(q) * f_b).normalized()
	var bend := ax.angle_to(hl)
	if bend > WRIST_BEND_MOST:
		if rad_to_deg(bend - WRIST_BEND_MOST) > float(wrist_over.get("bend", 0.0)):
			wrist_over["bend"] = rad_to_deg(bend - WRIST_BEND_MOST)
			wrist_over["bend_who"] = "%s %s" % [_model_name, _skel.get_bone_name(h)]
		var bax := ax.cross(hl)
		if bax.length() > 0.001:
			q = (Quaternion(bax.normalized(), -(bend - WRIST_BEND_MOST)) * q).normalized()
	return q


## Which way about the forearm a hand gets from one turn to another without
## going round behind: from its palm up to its palm down there's one way (0: the
## arm's too straight to say, or it's no distance). Reckoned as _limit_roll does.
func _roll_way(h: int, fore: int, f: Vector3, from: Quaternion, to: Quaternion) -> float:
	var name := _skel.get_bone_name(h)
	var pre := name.trim_suffix("Hand")
	var ua := _skel.find_bone(pre + "Arm")
	var i1 := _skel.find_bone(pre + "HandIndex1")
	var p1 := _skel.find_bone(pre + "HandPinky1")
	if p1 < 0:
		p1 = _skel.find_bone(pre + "HandRing1")
	if ua < 0 or i1 < 0 or p1 < 0:
		return 0.0
	var u := (_skel.get_bone_global_pose(fore).origin - _skel.get_bone_global_pose(ua).origin).normalized()
	if rad_to_deg(u.angle_to(f)) < 20.0:
		return 0.0
	var medial := u.cross(f).normalized() * (1.0 if pre == "Left" else -1.0)
	var up_arm := (-u - f * (-u).dot(f)).normalized()
	var gh := _skel.get_bone_global_pose(h)
	var own := gh.basis.orthonormalized().inverse() * (_skel.get_bone_global_pose(i1).origin - _skel.get_bone_global_pose(p1).origin)
	var rolls: Array = []
	for q: Quaternion in [from, to]:
		var th := Basis(q) * own
		th -= f * th.dot(f)
		if th.length() < 0.001:
			return 0.0
		var r := rad_to_deg(atan2(th.dot(up_arm), -th.dot(medial)))
		rolls.append(r + 360.0 if r <= -90.0 else r)
	return (float(rolls[1]) - float(rolls[0])) * signf((-medial).cross(up_arm).dot(f))


## How far a turn goes round `axis` (radians, signed): the twist of its
## swing-and-twist about that axis.
static func _twist_about(q: Quaternion, axis: Vector3) -> float:
	var v := Vector3(q.x, q.y, q.z)
	var along := v.dot(axis)
	var w := q.w
	if absf(along) < 1e-6 and absf(w) < 1e-6:
		return 0.0
	var ang := 2.0 * atan2(along, w)
	return wrapf(ang, -PI, PI)


func _turn_bone_about(b: int, axis: Vector3, ang: float) -> void:
	var g := _skel.get_bone_global_pose(b)
	var par := _skel.get_bone_parent(b)
	var pg := _skel.get_bone_global_pose(par).basis.orthonormalized() if par >= 0 else Basis()
	var ng := Basis(axis, ang) * g.basis.orthonormalized()
	_skel.set_bone_pose_rotation(b, (pg.inverse() * ng).orthonormalized().get_rotation_quaternion())


## Things their hands can't go into (29 October, Gary: when Bram talks
## behind the bar "his hands are still going onto the wood of the bar, need
## to make that a solid object"): boxes in the world (AABBs, square to the
## world). Each frame, after the clip, the hands' reaches and their turning,
## a hand (the wrist, the middle of the hand and the fingertips) found inside
## one is moved out of it the shortest way (up onto its top, or back out of
## a side), the arm bending to put it there and the hand keeping its turn,
## so a gesture that would have gone into the counter stops on it. Eased in
## and out over a few frames, so nothing jumps. [] takes them away.
func hands_off(boxes: Array) -> void:
	if _solids.is_empty() and not boxes.is_empty():
		_solids_new = 0.0
	_solids = boxes.duplicate()
	if _skel == null:
		return
	if not _skel.has_node("HandsOff"):
		var ho := HandsOff.new()
		ho.name = "HandsOff"
		ho.fig = self
		_skel.add_child(ho)
	_skel.move_child(_skel.get_node("HandsOff"), -1)
	soften_last()


var _solids: Array = []
var _push := {"left": Vector3.ZERO, "right": Vector3.ZERO}
## How far a hand's skin stands off its bones (m): what's kept clear of a solid.
const SKIN := 0.025


class HandsOff:
	extends SkeletonModifier3D
	var fig: Figure3D

	func _process_modification_with_delta(delta: float) -> void:
		if is_instance_valid(fig):
			fig._hands_off(delta)


## A palm held down at a height (world y): the wrist is moved, after
## everything else, so the middle of the palm is there (Bram's on the rag's
## wad: the reach alone left it a hand's depth over it once the hand was
## turned palm down). NAN lets it go.
func press(side: String, y: float) -> void:
	if is_nan(y):
		_press.erase(side)
	else:
		_press[side] = y
	if not is_nan(y) and _skel != null and not _skel.has_node("HandsOff"):
		hands_off(_solids)


var _press := {}
## Where the middle of each palm was, as last drawn (world).
var palm_seen := {}


func _palm_point(pre: String) -> Vector3:
	var xf := _skel.global_transform
	var h := _skel.find_bone(pre + "Hand")
	var w := xf * _skel.get_bone_global_pose(h).origin
	var m := _skel.find_bone(pre + "HandMiddle1")
	if m < 0:
		return w
	return (w + xf * _skel.get_bone_global_pose(m).origin) * 0.5


func _hands_off(delta: float) -> void:
	for side in _press:
		var pre := "Left" if side == "left" else "Right"
		if _skel.find_bone(pre + "Hand") < 0:
			continue
		var dy: float = float(_press[side]) - _palm_point(pre).y
		if absf(dy) > 0.002:
			_move_wrist(pre, Vector3(0, dy, 0))
	for side in ["left", "right"]:
		var pre := "Left" if side == "left" else "Right"
		if _skel.find_bone(pre + "Hand") >= 0:
			palm_seen[side] = _palm_point(pre)
	if _solids.is_empty():
		_push = {"left": Vector3.ZERO, "right": Vector3.ZERO}
	else:
		_keep_out_of_solids(delta)
	_plant_stick()
	_apply_grip()
	_place_held()


## How long since there was first something for their hands to be kept out of (s): a
## hand that's in it already comes out of it over SOLIDS_IN, and isn't out of it in
## one picture (29 December: 19 cm, both of his, as he turned to sit on the wall).
const SOLIDS_IN := 0.35
var _solids_new := 99.0

func _keep_out_of_solids(delta: float) -> void:
	_solids_new += delta
	var gently := go_over and _solids_new < SOLIDS_IN
	var xf := _skel.global_transform
	for side in ["left", "right"]:
		var pre := "Left" if side == "left" else "Right"
		var h := _skel.find_bone(pre + "Hand")
		var fa := _skel.find_bone(pre + "ForeArm")
		if h < 0 or fa < 0:
			continue
		var w := xf * _skel.get_bone_global_pose(h).origin
		var e := xf * _skel.get_bone_global_pose(fa).origin
		var pts := [w]
		var tip := -1
		for fn in ["HandMiddle3", "HandMiddle2", "HandMiddle1", "HandIndex3", "HandIndex1"]:
			tip = _skel.find_bone(pre + fn)
			if tip >= 0:
				break
		if tip >= 0:
			var tp := xf * _skel.get_bone_global_pose(tip).origin
			var par := _skel.get_bone_parent(tip)
			var pp := xf * _skel.get_bone_global_pose(par).origin
			tp += (tp - pp).normalized() * 0.02 * stature()   # (past the last joint: the fingertip)
			pts.append(tp)
			pts.append((w + tp) * 0.5)
			# and every knuckle (a curled hand's lowest point is one of them)
			for fn in ["HandIndex1", "HandIndex2", "HandMiddle1", "HandMiddle2", "HandMiddle3", "HandRing1", "HandPinky1", "HandPinky2", "HandThumb2", "HandThumb3"]:
				var fb := _skel.find_bone(pre + fn)
				if fb >= 0:
					pts.append(xf * _skel.get_bone_global_pose(fb).origin)
		else:
			var hd := (w - e).normalized()
			pts.append(w + hd * 0.16 * stature())
			pts.append(w + hd * 0.08 * stature())
		if _press.has(side):
			# a palm held down on something (a rag on the counter): only its
			# wrist and palm are kept out, a little closer; its curled
			# fingers are round what it holds
			pts = [w, _palm_point(pre)]
		var need := Vector3.ZERO
		for b in _solids:
			var box: AABB = (b as AABB).grow(SKIN * (0.6 if _press.has(side) else 1.0))
			var inside := false
			for p in pts:
				if box.has_point(p):
					inside = true
					break
			if not inside:
				continue
			# the way out: up onto the top when the wrist is up at its top (a
			# hand coming down on the counter stops on it), else out of the
			# nearest side (a hand hanging beside it); one way for all three
			# points, so it never ends up between two ways and still in it
			var ways := [Vector3.UP] if w.y > box.end.y - 0.12 else [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]
			var best := Vector3.ZERO
			var best_len := INF
			for d in ways:
				var face: float = (box.end if (d.x + d.y + d.z) > 0.0 else box.position).dot(d.abs()) * (d.x + d.y + d.z)
				var push := 0.0
				for p in pts:
					if box.has_point(p):
						push = maxf(push, face - (p as Vector3).dot(d))
				if push < best_len:
					best_len = push
					best = d * push
			if best.length() > need.length():
				need = best
		var cur: Vector3 = _push[side]
		# in quickly (a frame or two), out more gently; a new way out at once
		if not gently and need.length() > 0.001 and cur.length() > 0.001 and need.normalized().dot(cur.normalized()) < 0.9:
			cur = need
		var rate := (12.0 if gently else 30.0) if need.length() > cur.length() else 8.0
		cur = cur.lerp(need, 1.0 - exp(-delta * rate)) if delta > 0.0 else need
		if not gently and need.length() - cur.length() > 0.012:
			cur = need   # (never left more than a finger's width in it)
		_push[side] = cur
		if cur.length() > 0.001:
			_move_wrist(pre, cur, off_self and not _press.has(side) and _hand_free(side) and _clip == "idle")
			_off_self(side, pre, cur, delta)
			# (lifted off the counter with its turn kept, Bram's hand was
			# left bent 72 degrees off the end of his forearm: it comes round
			# with it past what a wrist gives)
			if _hand_free(side):
				_limit_wrist(side, 1.0, 14.0)
			palm_seen[side] = _palm_point(pre)
		else:
			_slid[side] = Vector3.ZERO


## (27 December, found by the bot's new watch on hands, tests/hands_watch.gd:
## Bram's hanging hand was up to 6 cm inside his own hip all through the talk
## over the counter.) Moved out of the counter the shortest way, a hand hanging
## between it and him went into him: he's the other side of it. So a hand
## that's doing nothing, once it's out of the solid, slides along it until it's
## out of its owner too (never back the way it came).
var _slid := {"left": Vector3.ZERO, "right": Vector3.ZERO}
## (false: the before)
static var off_self := true


func _off_self(side: String, pre: String, push: Vector3, delta: float) -> void:
	if not off_self or _press.has(side) or not BodyClear.MAPS.has(_model_name) or not _hand_free(side):
		_slid[side] = Vector3.ZERO
		return
	var nd := _clear_need(side, -push.normalized())
	var want := Vector3.ZERO
	if float(nd[0]) > 0.001:
		want = (_skel.global_transform.basis * (nd[2] as Vector3)).normalized() * float(nd[0])
		want -= push.normalized() * minf(0.0, want.dot(push.normalized()))
	# (as the push is: in quickly, out gently)
	var cur: Vector3 = _slid[side]
	cur = cur.lerp(want, 1.0 - exp(-delta * (30.0 if want.length() > cur.length() else 8.0))) if delta > 0.0 else want
	if want.length() - cur.length() > 0.012:
		cur = want   # (never left more than a finger's width in him)
	_slid[side] = cur
	if cur.length() > 0.001:
		_move_wrist(pre, cur, _clip == "idle")


# ------------------------------------------------------------- held things ---

## Something held for real (29 October, Gary: Bram's card box "is still not
## in brams hand is floating between them can't you add mechanics so it
## actually fixes it"): every frame, once the hands are where they end up
## (the clip, the reaches, the turns, the solids), the thing is put where
## the hands are, so it can't be anywhere but in them:
##   "palm":    resting on one hand's palm (`side`), its up the way the palm
##              faces, `lift` over the palm's skin (half its height), its
##              front the way they face, turned `turn` about its up, and
##              `ahead` m along the way they face from the palm's middle
##              (negative: set back towards the wrist. 5 November, Gary:
##              "Players fingers still go through box": Player A's fingers
##              are kept as he modelled them, in a relaxed curl, so a box
##              centred on his palm had its front half under the curl and
##              the fingers came up through it; set back a little the box
##              rests from the heel of the palm to the finger roots and the
##              fingers curl up in front of it, a cupped hold);
##   "between": between the two palms, its x from the right palm to the
##              left, its up the world's, `lift` up from their middle.
## Until 29 October a held thing was put at a point in front of them and
## the hands reached for it, and where an arm fell short of the point it
## hung in the air. detach() lets it go where it is.
## `gap` (between): how far apart the palms are kept, its width (the arms
## are bent to put each palm on its side, whatever the reach left them).
## `aside` (palm): m across to their left from the palm's middle (negative:
## to their right; 6 November: a box held on two hands sits off the left
## palm towards the right, so the left thumb is clear of it).
## `tilt` (palm, radians, 9 November): pitched about its own across axis, its
## front down, off the palm's way (a box kept level on a hand tipped back so
## it rests on the palm's middle and not on the curled fingertips).
func attach(node: Node3D, mode := "palm", side := "right", lift := 0.0, turn := 0.0, gap := 0.0, ahead := 0.0, aside := 0.0, tilt := 0.0) -> void:
	_in_hands = {"node": node, "mode": mode, "side": side, "lift": lift, "turn": turn, "gap": gap, "ahead": ahead, "aside": aside, "tilt": tilt}
	if _skel != null and not _skel.has_node("HandsOff"):
		hands_off(_solids)


## What's on their palm moved along it, towards the fingers (m).
func held_along(along: float) -> void:
	_in_hands["along"] = along


## Something in another's hand that's in this one's too now, theirs laid on it:
## it's this one's from here, from exactly where it is, and settles to its place
## on the palm over `secs`, under the other's hand (27 December, Gary: "button
## jumps from one hand to the other").
func take_from_under(node: Node3D, other: Figure3D, side: String, lift := 0.0, secs := 0.25, along := 0.0) -> void:
	if other != null:
		other.detach(node)
	attach(node, "palm", side, lift)
	var mine := _in_hands
	mine["along"] = along
	mine["was"] = node.global_transform
	mine["k"] = 0.0
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void: mine["k"] = k, 0.0, 1.0, maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE)


## What's in a hand turned over in it, to where `to` has it against the palm
## (palm_frame()'s own frame: its y out of the palm, its z on along the fingers),
## over `secs`; a little off the skin on the way (`off`, m), so no corner of it
## goes through the hand.
func roll_in_hand(node: Node3D, side: String, to: Transform3D, secs := 0.5, off := 0.015) -> void:
	_in_hands = {"node": node, "mode": "rolled", "side": side, "lift": 0.0, "to": to, "off": off, "k": 0.0}
	var mine := _in_hands
	if _skel != null and not _skel.has_node("HandsOff"):
		hands_off(_solids)
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void: mine["k"] = k, 0.0, 1.0, maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func detach(node: Node3D = null) -> void:
	if node == null or (_in_hands.has("node") and _in_hands.node == node):
		_in_hands = {}


## What they hold for real (attach()), or null.
func holding() -> Node3D:
	if _in_hands.has("node") and is_instance_valid(_in_hands.node):
		return _in_hands.node
	return null


var _in_hands := {}
## Hands on the two sides of something they don't hold yet (grip()).
var _grip := {}


## Puts their palms on the two sides of `node` (its x axis, `gap` apart),
## without moving it, eased in over `secs`: taking a box someone else still
## holds, the hands land on it rather than about it. null lets go.
func grip(node: Node3D, gap := 0.0, secs := 0.3) -> void:
	if node == null:
		_grip = {}
		return
	_grip = {"node": node, "gap": gap, "k": 0.0}
	if _skel != null and not _skel.has_node("HandsOff"):
		hands_off(_solids)
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void:
		if not _grip.is_empty():
			_grip.k = k, 0.0, 1.0, maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE)


func _apply_grip() -> void:
	if _grip.is_empty():
		return
	var n = _grip.node
	if not is_instance_valid(n) or not (n as Node3D).is_inside_tree():
		_grip = {}
		return
	var xf := (n as Node3D).global_transform
	var half: float = float(_grip.gap) * 0.5
	var k: float = _grip.k
	# (their left hand to the side on their left)
	var a := xf * Vector3(half, 0, 0)
	var b := xf * Vector3(-half, 0, 0)
	var l := palm_frame("left").origin
	if l.distance_to(a) > l.distance_to(b):
		var t := a
		a = b
		b = t
	_move_wrist("Left", (a - l) * k)
	_move_wrist("Right", (b - palm_frame("right").origin) * k)
# ===================================================== a sheet in the fingers ===
## A letter or a card held the way anyone holds one: the fingers behind it, the
## thumb in front, near its edge (27 December, Gary: "holding tams letter hand
## goes through". Every sheet in the game had been "held" by putting a palm to
## each of its sides and curling the fingers, which put them through it; there
## was no other hold to give it.)
##
## The hand goes to the sheet, wherever it is, and stays on it as it's moved.
## `at` is where the fingertips press, in the node's own frame (its scale and
## all), `into` the way the fingers point across it from the edge they came in
## over, `face` the side the thumb's on. `lean`: how far the back of the hand
## stands off the sheet behind the knuckles (radians), as a hand reaching out to
## something does. `thick`: the sheet's (m, before its scale).
##
## It comes on over `secs` as a hand does: open, in over the edge, then closed;
## unpinch() is the same the other way about, so a letter can go from one's
## fingers to another's and never be in nobody's.
## A finger's flesh, its bone to its pad, at its end and its joints, and the
## thumb's (m, off each one's own skin; "" everybody else's); and how far past
## the last joint the end of it is, of the bone before.
const PINCH_FLESH := {
	"": [0.0098, 0.0075, 0.0125, 0.75],
	"corin": [0.0098, 0.0075, 0.0135, 0.75],
	"tam": [0.0215, 0.024, 0.020, 0.9],
	"hob": [0.018, 0.024, 0.020, 0.9],
	"tilly": [0.0085, 0.0065, 0.0105, 1.1],
}
const PINCH_OPEN := 0.022     # how far open the fingers and thumb come on (m each side)
const REGRIP := 0.4           # how far open they come as a hold's shifted on it (of PINCH_OPEN)
const PINCH_SLIDE := 0.075    # ... and from how far off the edge
const PINCH_BEND := [12.0, 6.0]        # the fingers' two far joints (degrees)
const PINCH_SLOPE := 0.22              # the thumb's end down onto it (radians)
var _pinches := {}
## What the last one drawn came to, by side (the tests').
var pinch_seen := {}


class PinchStep:
	extends SkeletonModifier3D
	var fig: Figure3D

	func _process_modification_with_delta(_delta: float) -> void:
		if is_instance_valid(fig):
			fig._do_pinches()


func pinch(side: String, node: Node3D, at: Vector3, into: Vector3, face: Vector3, secs := 0.35, lean := 0.6, thick := 0.006) -> void:
	if _skel == null or node == null or not is_inside_tree():
		return
	var on: Dictionary = _pinches.get(side, {})
	if not on.is_empty() and on.node == node and not on.has("going"):
		var a0: Array = [on.at, on.into, on.lean]
		var shift := create_tween()
		shift.tween_method(func(k: float) -> void:
			on.at = (a0[0] as Vector3).lerp(at, k)
			on.into = (a0[1] as Vector3).slerp(into.normalized(), k)
			on.lean = lerpf(a0[2], lean, k)
			# (loosened as it shifts, as a hand does: shut on the sheet the whole way
			# round, the ring finger came through it. 29 December, the bot's)
			on["ease"] = REGRIP * sin(PI * k) if go_over else 0.0, 0.0, 1.0, maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE)
		return
	var mark := Node3D.new()
	mark.name = "PinchMark"
	mark.top_level = true
	add_child(mark)
	var from := Vector3.INF
	var ik = _ik.get(side)
	if ik != null and is_instance_valid(ik) and (ik as TwoBoneIK3D).active and (ik as TwoBoneIK3D).influence > 0.5:
		var t := _reach_target(side)
		if t != null:
			from = t.global_position
	var was: Dictionary = _pinches.get(side, {})
	var e := {"node": node, "at": at, "into": into.normalized(), "face": face.normalized(), "lean": lean, "thick": thick,
		"mark": mark, "k": 0.0, "from": from, "off": was.get("off", Vector3.INF)}
	if not was.is_empty() and is_instance_valid(was.get("mark")):
		(was.mark as Node).queue_free()
	_pinches[side] = e
	if not _skel.has_node("PinchStep"):
		var ps := PinchStep.new()
		ps.name = "PinchStep"
		ps.fig = self
		_skel.add_child(ps)
	var fr := _pinch_frame(e)
	palm(side, fr[1], maxf(secs * 0.6, 0.01), 0.0, false, fr[0])
	_reach(side, mark, maxf(secs * 0.6, 0.01))
	_pinch_order()
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void: e["k"] = k, 0.0, 1.0, maxf(secs, 0.01))
	e["tween"] = tw
	_aim_pinches()


## A hand closed round something round: a rope, a pole, a rail. The same way on
## and off as pinch(), but it lies in the crook of the hand, across the palm
## where the fingers begin, with the fingers bent round it joint by joint and
## the thumb round the other way above them. (27 December: a rope held by the
## fingertips as a letter is looks like a finger put to it.) `at` is a point on
## its middle, `into` the way the fingers go across it before they close (a
## little aslant is how most hands take a thing), `face` the way the palm faces,
## square to that and to it; `thick`: how thick it is (m); `along`: which way it
## runs (all of them in the node's own frame).
func grasp(side: String, node: Node3D, at: Vector3, into: Vector3, face: Vector3, thick: float, secs := 0.35, along := Vector3.UP) -> void:
	var fresh := pinching(side) != node
	pinch(side, node, at, into, face, secs, 0.0, thick)
	if fresh and _pinches.has(side):
		_pinches[side]["rod"] = along.normalized()
		_aim_pinches()


## A hold already taken, moved on it this instant, and how far it's closed on
## it: 1 as it is, 0 open beside it (hand over hand on a rope, a frame at a
## time). The hand stays by what it's holding: unpinch() lets go of it.
func pinch_now(side: String, at: Vector3, into: Vector3, lean: float, shut := 1.0) -> void:
	var e: Dictionary = _pinches.get(side, {})
	if e.is_empty() or e.has("going"):
		return
	if e.has("tween") and is_instance_valid(e.tween) and (e.tween as Tween).is_valid():
		(e.tween as Tween).kill()
	e["at"] = at
	e["into"] = into.normalized()
	e["lean"] = lean
	e["k"] = lerpf(PINCH_ON, 1.0, clampf(shut, 0.0, 1.0))


## The hand off the sheet: opened, back over the edge, and the clip's again.
func unpinch(side: String, secs := 0.35) -> void:
	if not _pinches.has(side):
		return
	var e: Dictionary = _pinches[side]
	if e.has("tween") and is_instance_valid(e.tween) and (e.tween as Tween).is_valid():
		(e.tween as Tween).kill()
	e["going"] = true
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void: e["k"] = k, float(e.k), PINCH_ON, maxf(secs * 0.45, 0.01))
	tw.tween_callback(func() -> void:
		if _pinches.get(side) == e:
			e["letting"] = true
			_reach(side, null, maxf(secs * 0.55, 0.01))
			palm(side, Vector3.ZERO, maxf(secs * 0.55, 0.01)))
	tw.tween_method(func(k: float) -> void: e["k"] = k, PINCH_ON, 0.0, maxf(secs * 0.55, 0.01))
	tw.tween_callback(func() -> void:
		if _pinches.get(side) == e:
			_pinches.erase(side)
		if is_instance_valid(e.mark):
			(e.mark as Node).queue_free())
	e["tween"] = tw


## A hand sent somewhere else with a sheet in it: its fingers are off it by the
## time it's on its way, and the arm and the hand's turn are whoever's sent it.
func _pinch_mark(n: Node3D) -> bool:
	for side in _pinches:
		if _pinches[side].get("mark") == n:
			return true
	return false


func _drop_pinch(side: String, secs: float) -> void:
	var e: Dictionary = _pinches[side]
	if e.has("tween") and is_instance_valid(e.tween) and (e.tween as Tween).is_valid():
		(e.tween as Tween).kill()
	e["going"] = true
	e["letting"] = true
	var tw := create_tween()
	# (from as closed as it is: from half open, it was 6 cm off the sheet in one
	# picture. 29 December)
	tw.tween_method(func(k: float) -> void: e["k"] = k, float(e.k) if go_over else minf(float(e.k), PINCH_ON), 0.0, maxf(secs * (0.8 if go_over else 0.6), 0.01))
	tw.tween_callback(func() -> void:
		if _pinches.get(side) == e:
			_pinches.erase(side)
		if is_instance_valid(e.mark):
			(e.mark as Node).queue_free())
	e["tween"] = tw


## ... and off it there and then, behind a cut of the picture, before what it
## held is put somewhere else: a hand still letting go went after it.
func pinch_off(side: String) -> void:
	if not _pinches.has(side):
		return
	var e: Dictionary = _pinches[side]
	if e.has("tween") and is_instance_valid(e.tween) and (e.tween as Tween).is_valid():
		(e.tween as Tween).kill()
	_pinches.erase(side)
	if is_instance_valid(e.mark):
		(e.mark as Node).queue_free()
	_reach(side, null, 0.0)
	palm(side, Vector3.ZERO, 0.0)


func pinching(side: String) -> Node3D:
	var e: Dictionary = _pinches.get(side, {})
	return e.node if not e.is_empty() and is_instance_valid(e.node) and not e.has("going") else null

## Of the whole way in: till here the hand's coming, open; after it, it's going
## on over the edge and closing.
const PINCH_ON := 0.45


## (the order they're worked out in: the arms, the hands' turn, the pinch, solids)
func _pinch_order() -> void:
	for nm in ["HandTurn", "PinchStep", "HandsOff", "Soften"]:
		if _skel.has_node(nm):
			_skel.move_child(_skel.get_node(nm), -1)


## [the way the hand's fingers point, the way its palm faces, the sheet's own
## way in, its face], world.
func _pinch_frame(e: Dictionary) -> Array:
	var b := (e.node as Node3D).global_transform.basis
	var n: Vector3 = (b * (e.face as Vector3)).normalized()
	var f: Vector3 = b * (e.into as Vector3)
	f = (f - n * f.dot(n)).normalized()
	var l: float = e.lean
	return [f * cos(l) - n * sin(l), n * cos(l) + f * sin(l), f, n]


## Before the arms are worked out: where the wrist wants to be, and the hand's
## turn, for wherever the sheet is this frame.
func _aim_pinches() -> void:
	for side: String in _pinches.keys():
		var e: Dictionary = _pinches[side]
		if not is_instance_valid(e.node) or not (e.node as Node3D).is_inside_tree() or not is_instance_valid(e.mark):
			_pinches.erase(side)
			if is_instance_valid(e.mark):
				(e.mark as Node).queue_free()
			if not e.has("letting"):
				_reach(side, null, 0.2)
				palm(side, Vector3.ZERO, 0.2)
			continue
		var fr := _pinch_frame(e)
		if not (e.has("going") and float(e.k) < PINCH_ON):
			palm_to(side, fr[1], fr[0])
		var st := stature()
		var off: Vector3 = e.off   # the pads from the wrist: along the fingers, off the palm, across
		if off == Vector3.INF:
			off = (Vector3(0.085, 0.035, 0.0) if e.has("rod") else Vector3(0.155, 0.05, 0.0)) * st
		var c := smoothstep(PINCH_ON, 1.0, float(e.k))
		var pads: Vector3 = (e.node as Node3D).global_transform * (e.at as Vector3) - _pinch_way(e, fr) * st * (1.0 - c)
		var x: Vector3 = (fr[1] as Vector3).cross(fr[0])
		var wrist: Vector3 = pads - (fr[0] as Vector3) * off.x - (fr[1] as Vector3) * off.y - x * off.z
		var fore := _aim_elbow(side, wrist, fr[0]) if arms_steady else (e.get("fore", fr[0]) as Vector3)
		var want := wrist + fore * 0.075 * st
		if e.from != Vector3.INF:
			want = (e.from as Vector3).lerp(want, smoothstep(0.0, PINCH_ON, float(e.k)) if not e.has("going") else 1.0)
		(e.mark as Node3D).global_position = want


## Where a reaching arm's elbow goes, this frame, for a hand on its way to
## `at` (world): the hint elbow() has set, kept off the line of the arm. Returns
## the way the forearm will lie with the wrist there.
## (29 December, tests/pose_watch.gd, Gary: "Corin glitches when he goes to take the
## letter out of his pocket and then glitches again when options come up for
## talking". Reaching across himself, the usual hint (up and out behind the
## shoulder) is all but in line with the arm, so a millimetre of breath put the
## elbow on one side of it or the other; and the arm was aimed by how the
## forearm had come out the frame before, so each frame threw the next one back.
## His elbow went to and fro by 15 cm sixty times a second for as long as he
## had the letter out, and nobody was watching elbows. Now a hint too near the
## line gives way to where an elbow hangs, one that's crossed it is swung round
## to and not jumped to, and the forearm's worked out from the shoulder.)
const ELBOW_CLEAR := Vector2(0.03, 0.1)   # the hint this far off the arm's line (m, an adult's): no use; all of it
const ELBOW_JUMP := deg_to_rad(12.0)      # more than this round in a frame's a swing ...
const ELBOW_SWING := 0.2                  # ... that takes about this long (s)
func _aim_elbow(side: String, at: Vector3, otherwise: Vector3 = Vector3.ZERO) -> Vector3:
	var pre := "Left" if side == "left" else "Right"
	var ua := _skel.find_bone(pre + "Arm")
	var fa := _skel.find_bone(pre + "ForeArm")
	var h := _skel.find_bone(pre + "Hand")
	var ik = _ik.get(side)
	var hint := _pivot.get_node_or_null(pre + "Elbow") as Node3D
	var pole := _pivot.get_node_or_null(pre + "ElbowLies") as Node3D
	if ua < 0 or fa < 0 or h < 0 or not (ik is TwoBoneIK3D) or not is_instance_valid(ik) or hint == null or pole == null:
		return otherwise
	var xf := _skel.global_transform
	var s := xf * _skel.get_bone_global_pose(ua).origin
	var e := xf * _skel.get_bone_global_pose(fa).origin
	var a := s.distance_to(e)
	var b := e.distance_to(xf * _skel.get_bone_global_pose(h).origin)
	var d := s.distance_to(at)
	if d < 0.001 or a < 0.001 or b < 0.001:
		pole.global_position = hint.global_position
		return otherwise
	var way := (at - s) / d
	var piv := _pivot.global_transform.basis.orthonormalized()
	var out := hint.global_position - s
	out -= way * out.dot(way)
	var clear := smoothstep(ELBOW_CLEAR.x, ELBOW_CLEAR.y, out.length() / stature())
	var hang := piv * Vector3(0.5 if side == "left" else -0.5, -1.0, -0.3)
	hang = (hang - way * hang.dot(way)).normalized()
	var to := (out.normalized() * clear + hang * (1.0 - clear)) if clear < 1.0 else out
	to = (to - way * to.dot(way)).normalized()
	if to.length() < 0.5:
		to = hang
	var n := to
	var was: Vector3 = ik.get_meta("elbow_n", Vector3.ZERO)
	if was != Vector3.ZERO and (ik as TwoBoneIK3D).influence > 0.05 and not ik.has_meta("elbow_snap"):
		was = piv * was
		was -= way * was.dot(way)
		if was.length() > 0.05:
			was = was.normalized()
			var round := was.signed_angle_to(to, way)
			var v: float = ik.get_meta("elbow_v", 0.0)
			if absf(round) > ELBOW_JUMP or v != 0.0:
				if absf(round) > 2.4 and absf(v) < 0.01:
					# (by whichever way an elbow hangs, not up past the face)
					if was.rotated(way, round * 0.5).dot(hang) < 0.0:
						round -= signf(round) * TAU
				elif absf(round) > 2.4 and signf(v) != signf(round):
					round -= signf(round) * TAU
				var dt := get_process_delta_time()
				var om := 2.0 / ELBOW_SWING
				var x := om * dt
				var damp := 1.0 / (1.0 + x + 0.48 * x * x + 0.235 * x * x * x)
				var tmp := (v - om * round) * dt
				var turn := round + (tmp - round) * damp
				v = (v - om * tmp) * damp
				n = was.rotated(way, turn).normalized()
				ik.set_meta("elbow_v", 0.0 if absf(round - turn) < 0.02 else v)
	if n == to:
		ik.set_meta("elbow_v", 0.0)
	ik.remove_meta("elbow_snap")
	ik.set_meta("elbow_n", piv.inverse() * n)
	pole.global_position = s + way * minf(d, a) + n * 0.7 * stature()
	var r := clampf(d, absf(a - b) + 0.001, a + b - 0.001)
	var along := (a * a - b * b + r * r) / (2.0 * r)
	var el := s + way * along + n * sqrt(maxf(0.0, a * a - along * along))
	return (s + way * r - el).normalized()


## Which way a hand comes on to what it's to hold, and from how far: in over a
## sheet's edge; up to something round with its palm.
func _pinch_way(e: Dictionary, fr: Array) -> Vector3:
	return (fr[3] as Vector3) * GRASP_FROM if e.has("rod") else (fr[2] as Vector3) * PINCH_SLIDE


func _do_pinches() -> void:
	for side: String in _pinches:
		_do_pinch(side, _pinches[side])


func _do_pinch(side: String, e: Dictionary) -> void:
	if not is_instance_valid(e.node) or not (e.node as Node3D).is_inside_tree():
		return
	var k: float = e.k
	var b := smoothstep(0.0, PINCH_ON * 0.9, k)      # how far the hand's the sheet's and not the clip's
	var c := smoothstep(PINCH_ON, 1.0, k)            # how far on and closed
	var pre := "Left" if side == "left" else "Right"
	var h := _skel.find_bone(pre + "Hand")
	var pr := _palm_rest(pre)
	if h < 0 or pr.is_empty() or b <= 0.001:
		return
	var st := stature()
	var to_sk := _skel.global_transform.affine_inverse()
	var turn_sk := to_sk.basis.orthonormalized()
	var fr := _pinch_frame(e)
	var nw: Vector3 = fr[3]
	var n := (turn_sk * nw).normalized()             # (the skeleton's frame from here)
	var into := (turn_sk * (fr[2] as Vector3)).normalized()
	var scale_n := ((e.node as Node3D).global_transform.basis * (e.face as Vector3)).length()
	var half := float(e.thick) * 0.5 * scale_n
	var mid := to_sk * ((e.node as Node3D).global_transform * (e.at as Vector3)) - turn_sk * _pinch_way(e, fr) * st * (1.0 - c)
	var open := PINCH_OPEN * st * maxf(1.0 - c, float(e.get("ease", 0.0)))
	if not _turns_hands(pre):
		# (Tam's: a middle finger and a thumb. palm() leaves such a hand alone)
		var g0 := _skel.get_bone_global_pose(h)
		var f_t := (turn_sk * (fr[0] as Vector3)).normalized()
		var p_t := (turn_sk * (fr[1] as Vector3)).normalized()
		var f_b: Vector3 = pr[0]
		var p_b: Vector3 = pr[1]
		var mb := Basis(f_b, p_b, f_b.cross(p_b)).orthonormalized()
		var want := (Basis(f_t, p_t, f_t.cross(p_t)).orthonormalized() * mb.transposed() * _skel.get_bone_global_rest(h).basis.orthonormalized()).orthonormalized()
		var q_was := g0.basis.orthonormalized().get_rotation_quaternion()
		var q := q_was.slerp(want.get_rotation_quaternion(), b)
		var par := _skel.get_bone_parent(h)
		if wrist_natural and par >= 0:
			q = _natural_wrist(h, par, g0, q_was, q, f_b)
		_skel.set_bone_pose_rotation(h, (_skel.get_bone_global_pose(par).basis.orthonormalized().inverse() * Basis(q)).get_rotation_quaternion())
	# the fingers from how they're made, a little bent at their far joints, and
	# the knuckles by the hand's lean: where that has the two first fingers' pads
	var flesh: Array = PINCH_FLESH.get(_model_name, PINCH_FLESH[""])
	var fingers: Array = []
	for fn: String in ["Index", "Middle", "Ring", "Pinky"]:
		var bones: Array = []
		for j in [1, 2, 3, 4]:
			var i := _skel.find_bone(pre + "Hand" + fn + str(j))
			if i >= 0:
				bones.append(i)
		if bones.size() >= 3:
			fingers.append([fn, bones])
	if fingers.is_empty():
		return
	var was := {}
	for row: Array in fingers:
		for i: int in row[1]:
			was[i] = _skel.get_bone_pose_rotation(i)
			_skel.set_bone_pose_rotation(i, _skel.get_bone_rest(i).basis.get_rotation_quaternion())
	var hand_turn := _skel.get_bone_global_pose(h).basis.orthonormalized() * _skel.get_bone_global_rest(h).basis.orthonormalized().inverse()
	var kn := ((hand_turn * (pr[1] as Vector3)).cross(hand_turn * (pr[0] as Vector3))).normalized()
	var rod: bool = e.has("rod")
	var pads := Vector3.ZERO
	var cnt := 0
	if rod:
		# (where it lies: across the palm, just behind the knuckles)
		for row: Array in fingers.slice(0, 3):
			pads += _skel.get_bone_global_pose(row[1][0]).origin
			cnt += 1
		pads = pads / cnt - (hand_turn * (pr[0] as Vector3)) * GRASP_BACK * st + (hand_turn * (pr[1] as Vector3)) * (half + float(flesh[1]) * GRASP_PALM)
	else:
		for row: Array in fingers:
			_pinch_bend(row[1], kn, float(e.lean))
		for row: Array in fingers.slice(0, 2):
			pads += _bone_tip(row[1])
			cnt += 1
		pads /= cnt
	# the wrist so those pads are where they should be on the sheet's back
	var pads_to := mid if rod else mid - n * (half + float(flesh[0]) + open)
	var by := (pads_to - pads) * b
	_move_wrist(pre, _skel.global_transform.basis * by)
	var ho := _skel.get_bone_global_pose(h)
	hand_turn = ho.basis.orthonormalized() * _skel.get_bone_global_rest(h).basis.orthonormalized().inverse()
	var hf := (hand_turn * (pr[0] as Vector3)).normalized()
	var hp := (hand_turn * (pr[1] as Vector3)).normalized()
	if b > 0.99:
		var o := pads + by - ho.origin
		var xx := hp.cross(hf)
		# (come round to: the arm was sent 5 cm off in the one frame it was known)
		var off_now := Vector3(o.dot(hf), o.dot(hp), o.dot(xx))
		var off_was: Vector3 = e.off if e.off != Vector3.INF else (Vector3(0.085, 0.035, 0.0) if rod else Vector3(0.155, 0.05, 0.0)) * st
		e.off = off_was.lerp(off_now, 1.0 - exp(-14.0 * get_process_delta_time())) if arms_steady else off_now
	if not arms_steady:
		e["fore"] = (_skel.global_transform.basis.orthonormalized() * (ho.origin - _skel.get_bone_global_pose(_skel.find_bone(pre + "ForeArm")).origin)).normalized()
	kn = hp.cross(hf).normalized()
	# round it, each part of a finger lying along it: the bends that has
	var runs := kn
	if rod:
		var axis := pads + by
		runs = (turn_sk * ((e.node as Node3D).global_transform.basis * (e.rod as Vector3))).normalized()
		if absf(runs.dot(kn)) < 0.5:
			runs = kn
		for row: Array in fingers:
			var root := _skel.get_bone_global_pose(row[1][0]).origin
			_wrap_finger(row[1], kn, axis + runs * ((root - axis).dot(kn) / runs.dot(kn)), half + float(flesh[1]), lerpf(GRASP_OPEN, 1.0, c))
	# each finger bent at its knuckle till some of it's on the sheet's back
	var back := mid - n * (half + open)
	for row: Array in ([] if rod else fingers):
		var bones: Array = row[1]
		var lo := -0.6
		var hi := 1.6
		for it in 14:
			var a := (lo + hi) * 0.5
			for i: int in bones:
				_skel.set_bone_pose_rotation(i, _skel.get_bone_rest(i).basis.get_rotation_quaternion())
			_pinch_bend(bones, kn, a)
			if _pinch_gap(bones, back, n, flesh) > 0.0:
				lo = a
			else:
				hi = a
	# the thumb round to the front, its pad down on it over the fingers'
	var tb: Array = []
	for j in [1, 2, 3, 4]:
		var i := _skel.find_bone(pre + "HandThumb" + str(j))
		if i >= 0:
			tb.append(i)
	if tb.size() >= 3:
		for i: int in tb:
			was[i] = _skel.get_bone_pose_rotation(i)
			_skel.set_bone_pose_rotation(i, _skel.get_bone_rest(i).basis.get_rotation_quaternion())
		# (its middle joint out over the sheet and its end down on it: pointed
		# there joint by joint it went under the edge and came up through)
		var at0 := _skel.get_bone_global_pose(tb[0]).origin
		var l1 := at0.distance_to(_skel.get_bone_global_pose(tb[1]).origin)
		var l2 := _skel.get_bone_global_pose(tb[1]).origin.distance_to(_skel.get_bone_global_pose(tb[2]).origin)
		var l3 := _skel.get_bone_global_pose(tb[2]).origin.distance_to(_bone_tip(tb))
		var spot := mid + n * (half + float(flesh[2]) + open)
		if rod:
			# (above the first finger, across the front of it and a little down)
			var x1 := (_skel.get_bone_global_pose(fingers[0][1][0]).origin - (pads + by)).dot(kn)
			spot = pads + by + runs * ((x1 + signf(x1) * GRASP_THUMB * st) / runs.dot(kn)) + n * (half + float(flesh[2]) + open * 1.5) + hf * GRASP_THUMB_ON * st
		var way := spot - at0
		way = (way - n * way.dot(n)).normalized()
		var slope := way * cos(PINCH_SLOPE) - n * sin(PINCH_SLOPE)
		# (no further in than it reaches, a little bent)
		var last := spot - slope * l3
		var over := (last - at0).dot(n)
		var can := sqrt(maxf(0.0, pow((l1 + l2) * 0.97, 2.0) - over * over))
		var gone := (last - at0).dot(way)
		if gone > can:
			spot -= way * (gone - can)
			last = spot - slope * l3
		_two_bone(tb[0], tb[1], tb[2], last, n)
		var g3 := _skel.get_bone_global_pose(tb[2]).origin
		_turn_global(tb[2], Quaternion((_bone_tip(tb) - g3).normalized(), (spot - g3).normalized()))
		if OS.has_environment("PINCHDEBUG") and (c >= 1.0 or OS.get_environment("PINCHDEBUG") == "all"):
			var ln := ""
			for i: int in tb:
				var o := _skel.get_bone_global_pose(i).origin - mid
				ln += " (%.0f over, %.0f in)" % [o.dot(n) * 1000.0, o.dot(into) * 1000.0]
			print("  thumb %s %s k %.2f%s to %.0f over %.0f in; half %.1f" % [_model_name, side, k, ln, (spot - mid).dot(n) * 1000.0, (spot - mid).dot(into) * 1000.0, half * 1000.0])
		pinch_seen[side] = {"thumb": _bone_tip(tb).distance_to(spot), "k": k, "wrist": by.length()}
	if b < 0.999:
		for i: int in was:
			_skel.set_bone_pose_rotation(i, (was[i] as Quaternion).slerp(_skel.get_bone_pose_rotation(i), b))


## Has a hand what palm() needs to turn it?
func _turns_hands(pre: String) -> bool:
	return _skel.find_bone(pre + "HandIndex1") >= 0 and (_skel.find_bone(pre + "HandPinky1") >= 0 or _skel.find_bone(pre + "HandRing1") >= 0) and _knuckle_rest(pre) != Vector3.INF


## A finger bent at its knuckle by `a` (radians, to the palm) and its far joints
## by PINCH_BEND; `kn` the knuckles' line (the skeleton's frame).
func _pinch_bend(bones: Array, kn: Vector3, a: float) -> void:
	_turn_bone_about(bones[0], kn, -a)
	_turn_bone_about(bones[1], kn, -deg_to_rad(PINCH_BEND[0]))
	_turn_bone_about(bones[2], kn, -deg_to_rad(PINCH_BEND[1]))


## Of something round in a hand: how far behind the knuckles it lies (m), how
## much thicker the palm is there than a finger's joint, how far a hand comes
## on to it from (m), and of the whole bend how much an open one has.
const GRASP_BACK := 0.006
const GRASP_PALM := 1.9
const GRASP_FROM := 0.055
const GRASP_OPEN := 0.3
const GRASP_THUMB := 0.021       # the thumb's end, along it above the first finger (m)
const GRASP_THUMB_ON := 0.008    # ... and on past its middle

## A finger bent round something round (`axis` a point on its middle, `kn` along
## it, `r` from there to the finger's bones): each bone in turn swung to where
## it just touches it, and `much` of that.
func _wrap_finger(bones: Array, kn: Vector3, axis: Vector3, r: float, much: float) -> void:
	for j in 3:
		var from := _skel.get_bone_global_pose(bones[j]).origin
		var to := _skel.get_bone_global_pose(bones[j + 1]).origin if j < 2 else _bone_tip(bones)
		var d := axis - from
		d -= kn * d.dot(kn)
		var v := to - from
		v -= kn * v.dot(kn)
		if d.length() < 0.001 or v.length() < 0.001:
			continue
		# (the bone's line a tangent: that much off the way to its middle)
		var off := asin(clampf(r / d.length(), -1.0, 1.0))
		var now := v.signed_angle_to(d, -kn)      # (how far round, the way a finger closes, its middle is)
		var a := now - off
		if j < 2:
			a = minf(a, deg_to_rad(105.0))
		_turn_bone_about(bones[j], kn, -maxf(a, -0.2) * much)


## How far the nearest of a finger is from the plane it's to lie on (m; below 0
## it's through): `back` a point on it, `n` out of it on the other side.
func _pinch_gap(bones: Array, back: Vector3, n: Vector3, flesh: Array) -> float:
	var g := -(_bone_tip(bones) - back).dot(n) - float(flesh[0])
	for j in [1, 2]:
		g = minf(g, -(_skel.get_bone_global_pose(bones[j]).origin - back).dot(n) - float(flesh[1]))
	return g


## The end of a finger (its fourth bone, or on past its third the way it was
## made to go, however that's turned), the skeleton's frame.
func _bone_tip(bones: Array) -> Vector3:
	var g := _skel.get_bone_global_pose(bones[-1])
	if bones.size() >= 4:
		return g.origin
	var r := _skel.get_bone_global_rest(bones[-1])
	var on := (r.origin - _skel.get_bone_global_rest(bones[-2]).origin) * float((PINCH_FLESH.get(_model_name, PINCH_FLESH[""]) as Array)[3])
	return g * (r.basis.inverse() * on)


## How the held thing was last put (the tests read it: the skeleton's poses
## are put back once it's drawn, so the hands can't be read afterwards).
var last_hold := {}


func _place_held() -> void:
	if _in_hands.is_empty():
		return
	var n = _in_hands.node
	if not is_instance_valid(n) or not (n as Node3D).is_inside_tree():
		_in_hands = {}
		return
	var node := n as Node3D
	var lift: float = _in_hands.lift
	if String(_in_hands.mode) == "rolled":
		var pf := palm_frame(String(_in_hands.side))
		if not _in_hands.has("from"):
			_in_hands["from"] = pf.affine_inverse() * node.global_transform
		var u: float = _in_hands.k
		var rel := (_in_hands.from as Transform3D).interpolate_with(_in_hands.to, u)
		rel.origin.y += float(_in_hands.off) * sin(u * PI)
		node.global_transform = pf * rel
		last_hold = {"palm": pf.origin, "up": pf.basis.y}
		return
	if String(_in_hands.mode) == "between":
		var l := palm_frame("left")
		var r := palm_frame("right")
		var x := l.origin - r.origin
		if x.length() < 0.01:
			return
		var gap: float = float(_in_hands.get("gap", 0.0))
		if gap > 0.0:
			# each palm onto its side of it: the arms bend to put them there
			var mid := (l.origin + r.origin) * 0.5
			var xn := x.normalized()
			_move_wrist("Left", mid + xn * gap * 0.5 - l.origin)
			_move_wrist("Right", mid - xn * gap * 0.5 - r.origin)
			l = palm_frame("left")
			r = palm_frame("right")
			x = l.origin - r.origin
		last_hold = {"apart": x.length(), "left": l.origin, "right": r.origin}
		x = x.normalized()
		var up := (Vector3.UP - x * Vector3.UP.dot(x)).normalized()
		node.global_transform = Transform3D(Basis(x, up, x.cross(up)).orthonormalized(), (l.origin + r.origin) * 0.5 + up * lift)
	else:
		# on the palm, its up the palm's way out, its front the way they
		# face (not the fingers': they point in across the body), turned
		var f := palm_frame(String(_in_hands.side))
		var up := f.basis.y
		var ahead := global_transform.basis * (Basis(Vector3.UP, _yaw) * Vector3.BACK)
		var z := ahead - up * ahead.dot(up)
		if z.length() < 0.05:
			z = f.basis.z
		z = z.normalized()
		var b := Basis(up.cross(z), up, z) * Basis(Vector3.UP, float(_in_hands.turn)) * Basis(Vector3.RIGHT, float(_in_hands.get("tilt", 0.0)))
		var there := Transform3D(b.orthonormalized(), f.origin + up * lift + z * float(_in_hands.get("ahead", 0.0)) + up.cross(z) * float(_in_hands.get("aside", 0.0)) + f.basis.z * float(_in_hands.get("along", 0.0)))
		if _in_hands.has("was"):   # (take_from_under(): from where it was, as this hand has it)
			if not _in_hands.has("off"):
				_in_hands["off"] = there.affine_inverse() * (_in_hands.was as Transform3D).orthonormalized()
			var kk: float = _in_hands.k
			there = there * (_in_hands.off as Transform3D).interpolate_with(Transform3D.IDENTITY, kk)
			if kk >= 1.0:
				_in_hands.erase("was")
		node.global_transform = there
		last_hold = {"palm": f.origin, "up": up}


## A hand at rest (the skeleton's frame): [the way its fingers point, the
## way its palm faces], or [] if it can't be told. The palm's way from the
## index and little (or ring) finger's roots; a hand rigged with only a
## middle finger and a thumb (Tam's, the merchant's, the Sun Guard's) or
## none at all (Nell's) is taken as every rig here rests, arms hanging with
## the palm in and the thumb forward. (3 December: until then those hands
## were never eased, walking, standing or sitting: the easing wanted an
## index and a little finger.)
func _palm_rest(pre: String) -> Array:
	var h := _skel.find_bone(pre + "Hand")
	if h < 0:
		return []
	var r0 := _skel.get_bone_global_rest(h).origin
	var kn := _knuckle_rest(pre)
	var f_b: Vector3
	if kn != Vector3.INF:
		f_b = (kn - r0).normalized()
	else:
		var fa := _skel.find_bone(pre + "ForeArm")
		if fa < 0:
			return []
		f_b = (r0 - _skel.get_bone_global_rest(fa).origin).normalized()
	var i := _skel.find_bone(pre + "HandIndex1")
	var p := _skel.find_bone(pre + "HandPinky1")
	if p < 0:
		p = _skel.find_bone(pre + "HandRing1")
	var across := Vector3.BACK   # (their forward: the thumb's side, as they rest)
	if i >= 0 and p >= 0:
		across = _skel.get_bone_global_rest(i).origin - _skel.get_bone_global_rest(p).origin
	across = across - f_b * across.dot(f_b)
	if across.length() < 0.0001:
		return []
	var p_b := across.cross(f_b) if pre == "Right" else f_b.cross(across)
	p_b = (p_b - f_b * p_b.dot(f_b)).normalized()
	return [f_b, p_b]


## The middle finger's root at rest (the skeleton's frame), the way the hand
## points; a hand rigged without a middle finger (Player C's: index, ring and
## thumb) takes the middle of the index's and the ring's. INF: neither.
## (6 November: without it Player C's hands were never turned, and a box
## "on the palm" stood on its end against his bracer.)
func _knuckle_rest(pre: String) -> Vector3:
	var m := _skel.find_bone(pre + "HandMiddle1")
	if m >= 0:
		return _skel.get_bone_global_rest(m).origin
	var i := _skel.find_bone(pre + "HandIndex1")
	var r := _skel.find_bone(pre + "HandRing1")
	if i >= 0 and r >= 0:
		return (_skel.get_bone_global_rest(i).origin + _skel.get_bone_global_rest(r).origin) * 0.5
	return Vector3.INF


## A palm, as drawn this frame (world): its origin on the palm's skin at its
## middle, its y the way the palm faces, its z the way the fingers point,
## its x across the hand. A hand without finger bones gives the hand bone's
## own turn, from a little past the wrist.
func palm_frame(side: String) -> Transform3D:
	var pre := "Left" if side == "left" else "Right"
	var xf := _skel.global_transform
	var h := _skel.find_bone(pre + "Hand")
	if h < 0:
		return Transform3D(global_transform.basis, global_position + Vector3(0, 1.0, 0))
	var gp := _skel.get_bone_global_pose(h)
	var i := _skel.find_bone(pre + "HandIndex1")
	var p := _skel.find_bone(pre + "HandPinky1")
	if p < 0:
		p = _skel.find_bone(pre + "HandRing1")
	if i < 0 or p < 0 or _knuckle_rest(pre) == Vector3.INF:
		var fb := (gp.basis * Vector3.DOWN)
		var o := xf * (gp.origin + fb * 0.06 * stature())
		return Transform3D((xf.basis * gp.basis).orthonormalized(), o)
	var r0 := _skel.get_bone_global_rest(h).origin
	var f_b := _knuckle_rest(pre) - r0
	var plen := f_b.length()
	f_b = f_b.normalized()
	var across := _skel.get_bone_global_rest(i).origin - _skel.get_bone_global_rest(p).origin
	var p_b := across.cross(f_b) if side == "right" else f_b.cross(across)
	p_b = (p_b - f_b * p_b.dot(f_b)).normalized()
	var fw := (xf.basis * (gp.basis * f_b)).normalized()
	var nw := (xf.basis * (gp.basis * p_b)).normalized()
	nw = (nw - fw * nw.dot(fw)).normalized()
	var o := xf * (gp.origin + gp.basis * (f_b * plen * 0.6)) + nw * SKIN * 0.6 * stature()
	return Transform3D(Basis(nw.cross(fw), nw, fw).orthonormalized(), o)


## Moves a hand by `by` (world) with its arm: the upper arm and forearm turn
## (two-bone, the elbow kept bending the way it was), the hand keeps its turn.
## `swing`: the whole arm from the shoulder, as it is.
func _move_wrist(pre: String, by: Vector3, swing := false) -> void:
	var a := _skel.find_bone(pre + "Arm")
	var f := _skel.find_bone(pre + "ForeArm")
	var h := _skel.find_bone(pre + "Hand")
	if a < 0 or f < 0 or h < 0:
		return
	var to := _skel.get_bone_global_pose(h).origin + _skel.global_transform.basis.inverse() * by
	if swing:
		# (27 December: bent out of the counter's way, 10 cm one way and then 8
		# another, Bram's elbow was folded round backwards, 88 degrees past
		# where one goes. An arm that's only hanging goes from the shoulder, all
		# of a piece, as anyone's does)
		var s0 := _skel.get_bone_global_pose(a).origin
		var w0 := (_skel.get_bone_global_pose(h).origin - s0).normalized()
		var w1 := (to - s0).normalized()
		if w0.dot(w1) < 0.99999:
			_turn_global(a, Quaternion(w0, w1))
		return
	# (an arm that's reaching keeps its elbow where _aim_elbow has it: "the way it
	# was" is anybody's guess when the arm's all but straight. 29 December)
	var side := pre.to_lower()
	var ik = _ik.get(side)
	if arms_steady and ik != null and is_instance_valid(ik) and (ik as TwoBoneIK3D).active and ik.has_meta("elbow_n"):
		var n := _skel.global_transform.basis.orthonormalized().inverse() * (_pivot.global_transform.basis.orthonormalized() * (ik.get_meta("elbow_n") as Vector3))
		_two_bone(a, f, h, to, n, (ik as TwoBoneIK3D).influence)
		return
	_two_bone(a, f, h, to)


## A limb's two bones (`a` and `f`, an upper arm and forearm or a thigh and
## shin) turned so the third's joint (`h`'s place) comes to `target` (the
## skeleton's frame), the middle joint bending the way it was; `h` keeps its
## own turn in the skeleton's frame.
func _two_bone(a: int, f: int, h: int, target: Vector3, hint := Vector3.ZERO, sure := -1.0) -> void:
	var ga := _skel.get_bone_global_pose(a)
	var gf := _skel.get_bone_global_pose(f)
	var gh := _skel.get_bone_global_pose(h)
	var S := ga.origin
	var E := gf.origin
	var W := gh.origin
	var l1 := S.distance_to(E)
	var l2 := E.distance_to(W)
	var T := target
	var st := T - S
	if st.length() < 0.001 or l1 < 0.001 or l2 < 0.001:
		return
	var dist := clampf(st.length(), absf(l1 - l2) + 0.001, l1 + l2 - 0.001)
	var dir := st.normalized()
	var bend := (E - S) - dir * (E - S).dot(dir)
	# (`hint`: the way the middle joint is to bend, where the limb starts too
	# straight to say: a hanging arm brought to a lap; `sure`, 0 to 1: how much
	# of it's the hint's)
	if hint != Vector3.ZERO:
		var hb := hint - dir * hint.dot(dir)
		if hb.length() > 0.0001:
			if bend.length() < 0.0001:
				bend = hb
			elif sure >= 0.0:
				bend = bend.normalized() * (1.0 - sure) + hb.normalized() * sure
			else:
				bend = bend.normalized() * 0.3 + hb.normalized()
	if bend.length() < 0.0001:
		bend = Vector3.DOWN - dir * Vector3.DOWN.dot(dir)
	bend = bend.normalized()
	var x := (l1 * l1 - l2 * l2 + dist * dist) / (2.0 * dist)
	var E2 := S + dir * x + bend * sqrt(maxf(0.0, l1 * l1 - x * x))
	var q1 := Quaternion((E - S).normalized(), (E2 - S).normalized())
	var W1 := S + q1 * (W - S)
	var q2 := Quaternion((W1 - E2).normalized(), (S + dir * dist - E2).normalized())
	var ba := Basis(q1) * ga.basis.orthonormalized()
	var bf := Basis(q2) * Basis(q1) * gf.basis.orthonormalized()
	var pa := _skel.get_bone_parent(a)
	var bp := _skel.get_bone_global_pose(pa).basis.orthonormalized() if pa >= 0 else Basis()
	_skel.set_bone_pose_rotation(a, (bp.inverse() * ba).orthonormalized().get_rotation_quaternion())
	_skel.set_bone_pose_rotation(f, (ba.inverse() * bf).orthonormalized().get_rotation_quaternion())
	_skel.set_bone_pose_rotation(h, (bf.inverse() * gh.basis.orthonormalized()).orthonormalized().get_rotation_quaternion())


## How many times a hand was left reaching for something that had gone
## (the tests read it).
static var reach_ghosts := 0
## (false: as it was before 18 November, for the test's comparison)
static var keep_gone := true

func _keep_targets() -> void:
	_aim_pinches()
	for side in _ik:
		var ik = _ik[side]
		if ik == null or not is_instance_valid(ik) or not (ik as TwoBoneIK3D).active or not ik.has_meta("target"):
			continue
		var t = ik.get_meta("target")
		if is_instance_valid(t) and t is Node3D and (t as Node3D).is_inside_tree() and not (t as Node).is_queued_for_deletion():
			var own := _pivot.global_transform.affine_inverse() * (t as Node3D).global_transform
			var on := t as Node3D
			if ik.has_meta("glide"):
				# (going over to it from what it was on: _reach)
				var gl: Dictionary = ik.get_meta("glide")
				if is_instance_valid(gl.node) and float(gl.k) < 1.0:
					own.origin = (gl.from as Vector3).lerp(own.origin, float(gl.k))
					on = gl.node
					on.position = own.origin
				else:
					if is_instance_valid(gl.node):
						(gl.node as Node).queue_free()
					ik.remove_meta("glide")
			var p: NodePath = (ik as TwoBoneIK3D).get_path_to(on)
			if p != (ik as TwoBoneIK3D).get_target_node(0):
				(ik as TwoBoneIK3D).set_target_node(0, p)
			ik.set_meta("last", own)
			var hint := _pivot.get_node_or_null(("Left" if side == "left" else "Right") + "Elbow") as Node3D
			var lies := _pivot.get_node_or_null(("Left" if side == "left" else "Right") + "ElbowLies") as Node3D
			if not arms_steady and hint != null and lies != null:
				lies.position = hint.position
				ik.remove_meta("elbow_n")
			elif not _pinches.has(side) or _pinches[side].mark != t:
				_aim_elbow(side, _pivot.global_transform * own.origin)
		elif keep_gone and ik.has_meta("last") and is_instance_valid(_pivot):
			# (18 November, the body sweep: "corin's left shoulder twisted 165
			# deg" for a frame after his shout. What the hand was on has gone
			# while the arm was still coming off it: a mark freed in the same
			# breath as let_go(), whose 0.3 s hadn't run. With nothing to reach
			# for the arm was solved towards nowhere. The hand stays where it
			# was against their body until the arm has come away.)
			var ghost := Node3D.new()
			ghost.name = "ReachGhost"
			_pivot.add_child(ghost)
			ghost.transform = ik.get_meta("last")
			(ik as TwoBoneIK3D).set_target_node(0, (ik as TwoBoneIK3D).get_path_to(ghost))
			ik.set_meta("target", ghost)
			reach_ghosts += 1
			get_tree().create_timer(2.0, false).timeout.connect(func() -> void:
				if is_instance_valid(ghost):
					ghost.queue_free())


func _gait_pace(clip: String) -> float:
	var own: Dictionary = OWN_GAIT.get(_model_name, {})
	if own.has(clip):
		return float(own[clip])
	return float(GAIT_SPEED.get(clip, 0.0)) * _hips / ADULT_HIPS


func _base() -> String:
	if walking:
		return gait if anim != null and anim.has_animation(gait) else "walk"
	if talking and anim != null and anim.has_animation("talk"):
		return _sat("talk")
	return _sat("idle")


## (`false`: as it was before 27 December, the tests' before; _play)
static var sat_whole := true


func _play(clip: String, blend := 0.2, speed := 1.0) -> void:
	if anim == null or not anim.has_animation(clip):
		return
	# (27 December: sat, nobody hops as they start to talk or stop. For as long
	# as one clip goes over into the next, Godot's "deterministic" blend comes
	# to a frame's worth less than the whole (1/60 s of a 0.25 s blend: 7%
	# less; at 20 frames a second a fifth), and what's missing is made up with
	# the bones at rest, stood up: the hips of anyone sat went up 2.5 cm, or
	# 7.5, and down again, at both ends of every line they said. From one sat
	# clip to another, which move the same bones, the blend is made whole
	# instead. tests/sat_talk_test.tscn)
	# (and up off a seat or out of bed in a clip of the model's own: he was
	# stood upright through his bed for a tenth of a second. 28 December)
	var eased := settle and blend > 0.0 and speed > 0.0 and _skel != null \
		and not _clip.begins_with("rooted_") and not clip.begins_with("rooted_")
	anim.deterministic = eased or not (sat_whole and _clip.begins_with("sat_") and (clip.begins_with("sat_") or clip.begins_with("rooted_")))
	if eased:
		_settle(blend)
	_clip = clip
	anim.speed_scale = speed if speed > 0.0 else 1.0
	anim.play(clip, 0.0 if eased else blend)
	if speed == 0.0:
		anim.pause()


## One clip going over into the next as a body does it, not as a slide between
## two pictures.
## (29 December, Gary: "then glitches again when options come up for talking".
## A clip was blended into the next in a straight line over a quarter of a
## second, so every hand set off at full speed in one frame and stopped dead in
## another: Corin's at 1.2 m/s, at both ends of every line he said, and the last
## of them just as the answers came up. Now the new clip plays whole from its
## first frame, and how far the body was from it then is let go of over SETTLE
## times as long, gathering and settling. So a pose never has a corner in it,
## whichever clips they are, and wherever a hand's being held it's still held:
## this comes before the reaches. `settle` false: as it was, the tests'
## before; `settles`: how many there have been.)
static var settle := true
static var settles := 0
const SETTLE := 1.9
const SETTLE_LEAST := 0.4
const SETTLE_MOST := 1.3


func _settle(blend: float) -> void:
	var st := _skel.get_node_or_null("Settle") as Settle
	if st == null:
		st = Settle.new()
		st.name = "Settle"
		_skel.add_child(st)
		anim.mixer_applied.connect(func() -> void: st.applied = true)
		var so := Soften.new()
		so.name = "Soften"
		so.fig = self
		_skel.add_child(so)
	_skel.move_child(st, 0)   # (first: the clip itself, before anything's laid over it)
	st.begin(clampf(blend * SETTLE, SETTLE_LEAST, SETTLE_MOST))
	settles += 1


## The settling before everything else there is (it's the clip; what's laid over
## the clip comes after): whoever puts something first in the line calls this.
## (29 December: a hand sent somewhere as they sat put how they carry themselves
## before it, and it was gone from under them in one picture: 19 cm at the hands.)
func settle_first() -> void:
	var st := _skel.get_node_or_null("Settle") if _skel != null else null
	if st != null and st.get_index() != 0:
		_skel.move_child(st, 0)


## And the corners taken off after everything else there is, for the same reason:
## one picture with it in the middle of the line rolled Corin's arm 49 degrees too
## far as he took hold of a collar.
func soften_last() -> void:
	var so := _skel.get_node_or_null("Soften") if _skel != null else null
	if so != null and so.get_index() != _skel.get_child_count() - 1:
		_skel.move_child(so, -1)


func _still_settling() -> bool:
	var st = _skel.get_node_or_null("Settle") if _skel != null else null
	return st != null and not (st.layers as Array).is_empty()


class Settle:
	extends SkeletonModifier3D
	## One for each change still being let go of, oldest first: {"off": each
	## bone's turn from the new clip to the last (null: none), "hips": the
	## same for where the hips are, "t", "secs"}. A change part-way through
	## another is laid on top of it, so the one before goes on settling as it
	## was and the body never checks.
	var layers: Array = []
	var from: Array = []         # each bone's turn as the last clip left it
	var hips := -1
	var hips_from := Vector3.ZERO
	var applied := false         # the new clip's on the bones (the player's mixer_applied)
	var _fresh := false
	var _over := 0.0

	## Called as the new clip starts: the bones are still the last one's.
	func begin(over: float) -> void:
		var sk := get_parent() as Skeleton3D
		_over = over
		if not _fresh:   # (two clips started in one frame: from the first one's start)
			if hips < 0:
				hips = sk.find_bone("Hips")
			from.resize(sk.get_bone_count())
			for b in from.size():
				from[b] = sk.get_bone_pose_rotation(b)
			if hips >= 0:
				hips_from = sk.get_bone_pose_position(hips)
		_fresh = true
		applied = false
		active = true

	## How much of a change is still there: all of it, then none, with no
	## corner at either end.
	static func left(l: Dictionary) -> float:
		var u := clampf(float(l.t) / maxf(float(l.secs), 0.001), 0.0, 1.0)
		return 1.0 - u * u * u * (10.0 - 15.0 * u + 6.0 * u * u)

	func _process_modification_with_delta(delta: float) -> void:
		var sk := get_skeleton()
		if sk == null:
			return
		var held := _fresh and not applied
		if held:
			# (the new clip hasn't moved the bones yet, and a skeleton can be
			# worked out more than once a frame: as they were)
			for b in from.size():
				sk.set_bone_pose_rotation(b, from[b])
			if hips >= 0:
				sk.set_bone_pose_position(hips, hips_from)
		for l in layers:
			l.t += delta
		layers = layers.filter(func(l: Dictionary) -> bool: return float(l.t) < float(l.secs))
		if _fresh and not held:
			_fresh = false
			var off: Array = []
			off.resize(from.size())
			for b in from.size():
				var d := ((from[b] as Quaternion) * sk.get_bone_pose_rotation(b).inverse()).normalized()
				off[b] = d if d.get_angle() > 0.002 and TAU - d.get_angle() > 0.002 else null
			layers.append({"off": off, "hips": (hips_from - sk.get_bone_pose_position(hips)) if hips >= 0 else Vector3.ZERO, "t": 0.0, "secs": _over})
		if layers.is_empty():
			if not _fresh:
				active = false
			return
		var ks: Array = layers.map(func(l: Dictionary) -> float: return left(l))
		for b in from.size():
			var q := sk.get_bone_pose_rotation(b)
			var moved := false
			for i in range(layers.size() - 1, -1, -1):
				var o = layers[i].off[b]
				if o != null:
					q = Quaternion.IDENTITY.slerp(o, ks[i]) * q
					moved = true
			if moved:
				sk.set_bone_pose_rotation(b, q)
		if hips >= 0:
			var up := Vector3.ZERO
			for i in layers.size():
				up += (layers[i].hips as Vector3) * float(ks[i])
			if up.length_squared() > 0.0000001:
				sk.set_bone_pose_position(hips, sk.get_bone_pose_position(hips) + up)


## The last word on the arms: whatever's been laid over the clip by then (drawn
## in to their sides, kept off their clothes, taken to a lap) can change its
## mind from one frame to the next, and the hand went with it, a step of 3 cm
## in the middle of a line. An arm nobody's holding to anything follows where
## it's put through three short easings (SOFT_SECS each), so it sets off and
## stops like an arm; one that's holding something, or being held, is exactly
## where it's put, by as much as it's held. (29 December; tests/settle_test.tscn)
class Soften:
	extends SkeletonModifier3D
	const SOFT_SECS := 0.034   # (three of these take as long as two of 0.05 did, and set off gently: Bram's hand, over the bar's edge as he spoke, was off at 2 m/s in a frame)
	const SAT_SECS := 0.02
	const SAT_KEEP := 1.4
	const SLOW := 0.04
	const JOINTS := ["Arm", "ForeArm", "Hand"]
	var fig: Figure3D
	var sat := 0.0
	var bones := {}
	var a := {}
	var b := {}
	var c := {}

	func _process_modification_with_delta(delta: float) -> void:
		var sk := get_skeleton()
		if sk == null or not is_instance_valid(fig):
			return
		if get_index() != sk.get_child_count() - 1 and range(get_index() + 1, sk.get_child_count()).any(func(i: int) -> bool: return sk.get_child(i) is SkeletonModifier3D):
			# (something's been put after it since: not in the middle of the line, not
			# even for one picture)
			fig.soften_last.call_deferred()
			return
		if bones.is_empty():
			for side: String in ["left", "right"]:
				for j: String in JOINTS:
					bones[side + j] = sk.find_bone(("Left" if side == "left" else "Right") + j)
		# (sat, and getting up, a hand leaves the lap for the clip and comes back
		# to it, over the thigh: quicker, or it's still on its way as the leg gets
		# there, and in it. It was a jump of 20 cm in one picture)
		sat = SAT_KEEP if fig.seat >= 0.0 else maxf(0.0, sat - delta)
		var secs := lerpf(SOFT_SECS, SAT_SECS, smoothstep(0.0, 0.4, sat))
		var k := 1.0 - exp(-clampf(delta, 0.0, 0.1) / secs)
		if delta > SLOW:
			k = 1.0      # (too few pictures for a corner to show, and each joint a picture or two behind lands a hand in a thigh)
		for side: String in ["left", "right"]:
			var ik = fig._ik.get(side)
			var held := float(ik.influence) if is_instance_valid(ik) and ik.active else 0.0
			for j: String in JOINTS:
				var i: int = bones[side + j]
				if i < 0:
					continue
				var q := sk.get_bone_pose_rotation(i)
				var key := side + j
				if not Figure3D.settle or not a.has(key):
					a[key] = q
					b[key] = q
					c[key] = q
					continue
				a[key] = (a[key] as Quaternion).slerp(q, k)
				b[key] = (b[key] as Quaternion).slerp(a[key], k)
				c[key] = (c[key] as Quaternion).slerp(b[key], k)
				# (a hand lying on his own thigh is held there by the wrist: how it's
				# turned can still ease, and doesn't tick round as he starts to talk)
				var by := 0.0 if j == "Hand" and fig.seat >= 0.0 and not fig._pinches.has(side) and fig._in_hands.is_empty() else held
				if by < 0.999:
					sk.set_bone_pose_rotation(i, (c[key] as Quaternion).slerp(q, smoothstep(0.0, 1.0, by)))


## Makes sure the model has `clip`, borrowing it from another model if needed.
func _ensure(clip: String) -> bool:
	if anim == null:
		return false
	if anim.has_animation(clip):
		return true
	for donor in DONORS:
		var d := _donor_clip(donor, clip)
		if not d.is_empty():
			var a := (d.clip as Animation).duplicate(true)
			_fit(a, float(d.hips))
			if not anim.has_animation_library(""):
				anim.add_animation_library("", AnimationLibrary.new())
			anim.get_animation_library("").add_animation(clip, a)
			return true
	return false


## Fits a borrowed clip to this body: bone positions (the hips' height, a
## fall's drop) scale with how tall they stand, and tracks for bones this
## model hasn't got are dropped. Turns carry over as they are, so a child
## bends like a grown-up, only smaller.
func _fit(a: Animation, donor_hips: float) -> void:
	if _skel == null:
		return
	var k := _hips / maxf(donor_hips, 0.01)
	for t in range(a.get_track_count() - 1, -1, -1):
		var bone := String(a.track_get_path(t).get_concatenated_subnames())
		if bone != "" and _skel.find_bone(bone) < 0:
			a.remove_track(t)
			continue
		if a.track_get_type(t) == Animation.TYPE_POSITION_3D and absf(k - 1.0) > 0.005:
			for i in a.track_get_key_count(t):
				a.track_set_key_value(t, i, (a.track_get_key_value(t, i) as Vector3) * k)


## A donor's clip and its hip height ({} when it hasn't that clip).
static func _donor_clip(donor: String, clip: String) -> Dictionary:
	var key := donor + ":" + clip
	if _donor_cache.has(key):
		return _donor_cache[key]
	var path := DIR + donor + ".glb"
	var out := {}
	if ResourceLoader.exists(path):
		var inst: Node = (load(path) as PackedScene).instantiate()
		var ap := inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
		var sk := inst.find_child("Skeleton3D", true, false) as Skeleton3D
		if ap != null and ap.has_animation(clip):
			var hips := ADULT_HIPS
			if sk != null and sk.find_bone("Hips") >= 0:
				hips = sk.get_bone_rest(sk.find_bone("Hips")).origin.y
			out = {"clip": ap.get_animation(clip).duplicate(true), "hips": hips}
		inst.free()
	_donor_cache[key] = out
	return out


# ------------------------------------------------------------------ hands ---

## Where a reaching arm's elbow is drawn towards, in their own frame (x to
## their left, y up, z ahead): out to the side, down and a little back, as
## an arm hangs. A hand brought in close to the body (a spoon to the mouth,
## a box held against the chest) bends its elbow back past the shoulder
## towards this, and the forearm comes forward through the chest to the
## hand (4 November, Gary: eating the porridge "his arm goes through
## himself"; taking the box "arms go into body"): elbow() puts the hint
## where that arm's elbow should be instead.
var _elbow_want := {}   # "left"/"right": Vector3 in their own frame


func _elbow_default(side: String) -> Vector3:
	var s := _hips / ADULT_HIPS
	return Vector3((0.55 if side == "left" else -0.55) * s, 0.75 * s, -0.55 * s)


## Puts the hint a reaching arm's elbow bends towards at `at` (their own
## frame: x to their left, y up, z ahead; scaled to their size by the
## caller), eased there over `secs`: down and out in front of the ribs for
## a hand at the mouth, out to the side and forward for a box held against
## the chest. Vector3.INF gives the arm its usual hint back.
func elbow(side: String, at: Vector3, secs := 0.3) -> void:
	var want := _elbow_default(side) if at == Vector3.INF else at
	if at == Vector3.INF:
		_elbow_want.erase(side)
	else:
		_elbow_want[side] = want
	var pre := "Left" if side == "left" else "Right"
	var pole := _pivot.get_node_or_null(pre + "Elbow") as Node3D
	if pole == null:
		return
	if secs < 0.03 and _ik.has(side) and is_instance_valid(_ik[side]):
		_ik[side].set_meta("elbow_snap", true)
	var tw := create_tween()
	tw.tween_property(pole, "position", want, maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE)


## The same hint put at a point in the world, at once (an arm worked out
## frame by frame, the elbow where the working has it: Bram's hand to the
## Ward marks, AshfordNight._aim_hand). elbow(side, Vector3.INF) gives the arm
## its usual hint back.
func elbow_to(side: String, at_world: Vector3) -> void:
	if _pivot == null:
		return
	var at := _pivot.global_transform.affine_inverse() * at_world
	_elbow_want[side] = at
	var pole := _pivot.get_node_or_null(("Left" if side == "left" else "Right") + "Elbow") as Node3D
	if pole != null:
		pole.position = at
	if _ik.has(side) and is_instance_valid(_ik[side]):
		_ik[side].set_meta("elbow_snap", true)


## Puts their hands on things: each hand goes to its target (a Node3D, and
## follows it if it moves; null leaves that hand to the clip), blending in
## over `secs`, elbows out and down. Holding a barrel by its rims, a card
## held out in both hands, a hand held. let_go() gives the arms back.
func reach(left: Node3D, right: Node3D, secs := 0.3) -> void:
	_reach("left", left, secs)
	_reach("right", right, secs)


func let_go(secs := 0.3) -> void:
	_reach("left", null, secs)
	_reach("right", null, secs)


## Something held in front of them that turns as they turn (a card held out
## in both hands, a pitchfork levelled, a hand to hold): `at` is in their
## own frame, x to their left, y up, z ahead. reach() puts the hands on it.
func carry(node: Node3D, at: Vector3) -> Node3D:
	if node.get_parent() != null:
		node.reparent(_pivot, false)
	else:
		_pivot.add_child(node)
	node.position = at
	return node


## Where something small is held in both hands in front of them (a card
## box, a card), in their own frame: a little under the shoulders and a
## forearm's length ahead, so the elbows stay bent whoever holds it. Fixed
## heights from the feet don't do: Bram's arms are short for his height, and
## the box held at a grown-up's waist hung a hand's length beyond his
## reach (Gary, 28 October: "Bram's card box is just floating, it's not in
## his hands"). `ahead` and `below` are fractions of the arm's length.
func hold_point(ahead := 0.45, below := 0.55) -> Vector3:
	return Vector3(0.0, _shoulder - _arm * below, _arm * ahead)


## How far their hands reach from the shoulder (m), the arm straight.
func arm_reach() -> float:
	return _arm


## Their own frame turned into the world: a point `at` (x to their left, y
## up, z ahead) where it is now.
func to_world(at: Vector3) -> Vector3:
	return global_transform * (Basis(Vector3.UP, _yaw) * at)


## A world point in their own frame (the inverse of to_world).
func to_own(world: Vector3) -> Vector3:
	return Basis(Vector3.UP, -_yaw) * (global_transform.affine_inverse() * world)


## How tall they stand, as a fraction of a grown-up (Tilly about 0.7).
func stature() -> float:
	return _hips / ADULT_HIPS


## Is a hand reaching for something?
func reaching(side := "") -> bool:
	for s in (["left", "right"] if side == "" else [side]):
		var ik = _ik.get(s)
		if ik != null and is_instance_valid(ik) and (ik as TwoBoneIK3D).active:
			return true
	return false


## The IK turns the back of the elbow to the elbow's hint (pole_hinge), so
## a reaching arm bends at its hinge (12 November, Gary's yes to "switch on
## the natural elbow for every reach": the body check had found Bram's elbow
## bent the wrong way as his hand went onto the player's shoulder at dawn).
## false: the old way, the forearm bent towards the hint however the upper
## arm was rolled (tests/elbow_probe.gd shows the two; the shot tests take
## "nohinge" for the before).
static var pole_hinge := true


## Which way the back of the elbow faces in the forearm's own frame: away
## from the way the forearm folds in the model's own clips (sampled where
## the elbow is well bent: the hinge as the clips have it), or, when they
## hardly bend it, behind them as the model stands (its toes, both feet
## together, point ahead).
func _elbow_back(pre: String) -> Vector3:
	var fa := _skel.find_bone(pre + "ForeArm")
	var hb := _skel.find_bone(pre + "Hand")
	if fa < 0:
		return Vector3(0, 0, -1)
	var rb := _skel.get_bone_global_rest(fa).basis.orthonormalized()
	var fold := Vector3.ZERO
	var k := 0
	if hb >= 0 and anim != null:
		var c := (_skel.get_bone_rest(hb).origin).normalized()   # the forearm's length, its own frame
		var rr := _skel.get_bone_rest(fa).basis.get_rotation_quaternion()
		var a_dir := (Basis(rr) * c).normalized()                  # ...at rest, in the upper arm's
		for clip in ["talk", "play_card", "idle", "lift", "wave", "cheer", "duel_idle", "sit"]:
			if not anim.has_animation(clip):
				continue
			var an := anim.get_animation(clip)
			for t in an.get_track_count():
				if an.track_get_type(t) != Animation.TYPE_ROTATION_3D or String(an.track_get_path(t).get_concatenated_subnames()) != pre + "ForeArm":
					continue
				for i in 8:
					var q := an.rotation_track_interpolate(t, an.length * (float(i) + 0.5) / 8.0)
					var dv := (Basis(q) * c).normalized()
					var perp := dv - a_dir * a_dir.dot(dv)
					if a_dir.angle_to(dv) > deg_to_rad(25.0) and perp.length() > 0.05:
						fold += perp.normalized()
						k += 1
	if k >= 6 and fold.length() > 0.5 * k:
		# (in the upper arm's frame; the forearm's at rest is the same turned by its rest)
		return -(Basis(_skel.get_bone_rest(fa).basis.get_rotation_quaternion()).inverse() * fold.normalized()).normalized()
	var fwd := Vector3.ZERO
	for sd in ["Left", "Right"]:
		var ft := _skel.find_bone(sd + "Foot")
		var to := _skel.find_bone(sd + "ToeBase")
		if ft >= 0 and to >= 0:
			var v := _skel.get_bone_global_rest(to).origin - _skel.get_bone_global_rest(ft).origin
			v.y = 0.0
			fwd += v.normalized() if v.length() > 0.01 else Vector3.ZERO
	if fwd.length() < 0.1:
		fwd = Vector3(0, 0, 1)
	return (rb.inverse() * -fwd.normalized()).normalized()


## What a hand is reaching for now (null: nothing; the clip has it).
func _reach_target(side: String) -> Node3D:
	var ik: TwoBoneIK3D = _ik.get(side)
	if ik == null or not is_instance_valid(ik) or not ik.active or ik.influence <= 0.001 or not ik.has_meta("target"):
		return null
	var t = ik.get_meta("target")
	return t if t is Node3D and is_instance_valid(t) else null


func _reach(side: String, target: Node3D, secs: float) -> void:
	if _skel == null or not is_inside_tree():
		return
	if _pinches.has(side) and _pinches[side].mark != target and not _pinches[side].has("letting"):
		_drop_pinch(side, secs)
		if target == null:   # (let go of altogether: the hand's turn is the clip's again too)
			palm(side, Vector3.ZERO, secs)
	var ik: TwoBoneIK3D = _ik.get(side)
	if ik != null and not is_instance_valid(ik):
		ik = null
	if ik != null and ik.has_meta("tween"):
		var old = ik.get_meta("tween")
		if old is Tween and (old as Tween).is_valid():
			(old as Tween).kill()
	if target == null:
		if ik != null and ik.active:
			# (eased: let go at one speed all the way, every arm in the game set off
			# from still at a metre and a half a second. 29 December, the bot's, as
			# Corin's hand comes out of his coat)
			var off := create_tween()
			var down := off.tween_property(ik, "influence", 0.0, maxf(secs, 0.01))
			if arms_steady:
				down.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			off.tween_callback(func() -> void: ik.active = false)
			ik.set_meta("tween", off)
		return
	var pre := "Left" if side == "left" else "Right"
	if ik == null:
		if not _skel.has_node("KeepTargets"):
			var kt := KeepTargets.new()
			kt.name = "KeepTargets"
			kt.fig = self
			_skel.add_child(kt)
			_skel.move_child(kt, 0)   # (before the hands: modifiers run in order)
			if _skel.has_node("Posture"):
				_skel.move_child(_skel.get_node("Posture"), 0)
			settle_first()
		ik = TwoBoneIK3D.new()
		ik.name = pre + "Reach"
		ik.setting_count = 1
		ik.set_root_bone_name(0, pre + "Arm")
		ik.set_middle_bone_name(0, pre + "ForeArm")
		ik.set_end_bone_name(0, pre + "Hand")
		# reach with the palm, not the wrist
		ik.set_extend_end_bone(0, true)
		ik.set_end_bone_direction(0, SkeletonModifier3D.BONE_DIRECTION_FROM_PARENT)
		ik.set_end_bone_length(0, 0.075 * _hips / ADULT_HIPS)
		ik.influence = 0.0
		_skel.add_child(ik)
		_pinch_order()   # (the hands' turn after the hands, and solids after that)
		# the elbow bends towards this: out to their side, down and back
		# (or where elbow() has put it)
		var pole := Node3D.new()
		pole.name = pre + "Elbow"
		pole.position = _elbow_default(side)
		if _elbow_want.has(side):
			pole.position = _elbow_want[side]
		_pivot.add_child(pole)
		var lies := Node3D.new()   # (where it's kept to: _aim_elbow)
		lies.name = pre + "ElbowLies"
		lies.position = pole.position
		_pivot.add_child(lies)
		ik.set_pole_node(0, ik.get_path_to(lies))
		if pole_hinge:
			# the back of the elbow is what turns to the hint, so the arm
			# bends at its hinge (12 November: left free, the IK bent the
			# forearm whichever way the upper arm happened to be rolled, out of
			# the elbow's hinge, and the skin of the elbow twisted with it)
			ik.set_pole_direction(0, SkeletonModifier3D.SECONDARY_DIRECTION_CUSTOM)
			ik.set_pole_direction_vector(0, _elbow_back(pre))
		_ik[side] = ik
	# (29 December, tests/pose_watch.gd: a hand that's on one thing and sent to
	# another goes over to it. It was there in the next picture: Tilly's, from her
	# card to her mouth, 8 cm. A pinch sees to its own.)
	var had = ik.get_meta("target") if ik.has_meta("target") else null
	if ik.has_meta("glide"):
		var g0: Dictionary = ik.get_meta("glide")
		if is_instance_valid(g0.node):
			(g0.node as Node).queue_free()
		ik.remove_meta("glide")
	if go_over and ik.active and ik.influence > 0.25 and ik.has_meta("last") and not (had is Node and is_instance_valid(had) and had == target) \
			and not _pinch_mark(target) and secs > 0.02:
		var gn := Node3D.new()
		gn.name = "ReachGlide"
		_pivot.add_child(gn)
		gn.position = (ik.get_meta("last") as Transform3D).origin
		var gl := {"node": gn, "from": gn.position, "k": 0.0}
		ik.set_meta("glide", gl)
		create_tween().tween_method(func(k: float) -> void: gl["k"] = k, 0.0, 1.0, secs).set_trans(Tween.TRANS_SINE)
		ik.set_target_node(0, ik.get_path_to(gn))
	else:
		ik.set_target_node(0, ik.get_path_to(target))
	ik.set_meta("target", target)   # (followed if it's moved elsewhere: _keep_targets)
	ik.active = true
	var on := create_tween()
	on.tween_property(ik, "influence", 1.0, maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE)
	ik.set_meta("tween", on)


# ============================================================== looking ===

## Whoever's talking draws the eyes (5 November, the look pass: "idle life"):
## someone standing near a person who's talking turns their head to them,
## and the one talking to whoever's nearest in front of them; a little (the
## neck taking some of the turn and the head the rest), eased in and out
## over a third of a second, never further round than LOOK_YAW, and up or
## down to a taller or a shorter face (Bram looking down at Tilly). Laid
## over the clip, so they still breathe and talk with their hands. Only
## over their standing, walking, talking or sitting: never in a clip a
## scene has asked for (act, hold, pose: a look up at the sky stays where
## the scene put it), lying down or sat up in bed. `Figure3D.looking = false`
## turns it off.
static var looking := true
const LOOK_RANGE := 4.5                  # metres: further off isn't part of the talk
const LOOK_FIELD := deg_to_rad(100.0)    # someone further round than this isn't looked at
const LOOK_YAW := deg_to_rad(50.0)       # the most the head turns aside
const LOOK_PITCH := deg_to_rad(16.0)     # ...and up or down
const LOOK_NECK := 0.4                   # the neck's share of the turn
const LOOK_EASE := 3.0                   # how fast it comes in and goes (a third of a second)
## (11 November, Gary: "When talking with Corin in the evening his head
## movements are glitchy". Two things. The head followed its point exactly:
## when what it looked at changed (eyes_on from the player to the meadow and
## back in Corin's beat, or from a scene's point to whoever was talking) it
## snapped there in one frame; only its coming in and going out were eased.
## And a listener's head went to the speaker only while a line was up, so
## between every two lines of a talk it eased back to the front and round
## again. Now the turn itself is eased: the head's angles follow where it's
## asked to look on a spring (LOOK_SMOOTH), whatever changes; and it stays
## on whoever it was looking at for LOOK_LINGER after they stop talking, so
## through a conversation it rests on them.)
const LOOK_SMOOTH := 0.3                 # the spring's time (s): a head takes about half a second to come round
const LOOK_LINGER := 1.6                 # how long it rests on someone after they stop talking (s)
static var _figures: Array = []          # every figure standing in a scene
## How much of that turn this one takes (1 all of it, 0 none): a scene can
## keep a face to its camera (6 November: Bram sat on the attic bed beside
## the player turned his head half round to them, and his painted eyes,
## seen from the side, looked "weird" to Gary).
var look_turn := 1.0


func _add_head_turn() -> void:
	if char_id == "player":
		_hero = self
	_figures.append(self)
	tree_exiting.connect(func() -> void: _figures.erase(self))
	tree_entered.connect(func() -> void:   # (moved from one place to another)
		if not _figures.has(self):
			_figures.append(self))
	if _skel == null or _skel.find_bone("Head") < 0 or _skel.has_node("HeadTurn"):
		return
	var ht := HeadTurn.new()
	ht.name = "HeadTurn"
	ht.fig = self
	ht.neck = _skel.find_bone("Neck")
	ht.head = _skel.find_bone("Head")
	_skel.add_child(ht)
	soften_last()


## Turns the head (the neck and head, as far as LOOK_YAW) to `point` and keeps
## it there, the body left as it is; null gives the head back to whoever's
## talking. For someone sat where a turn of the whole body would swing their
## legs into what they sit on (6 November, Gary: Corin on the race wall, "his
## legs also go through the wall when he turns to you").
func eyes_on(point) -> void:
	_eyes_on = point if point is Vector3 else null


## Free to turn their head of their own accord: nothing a scene asked for is
## playing, and they aren't lying down.
func _free_to_look() -> bool:
	return anim != null and _action == "" and _lying < 0.01 and _seat_pose != "lying" \
		and _seat_pose != "long" and is_visible_in_tree()


## Who to look at now: the nearest one talking within reach and in front
## (or, talking themselves, the nearest anyone), else nobody.
func _who_to_look_at() -> Figure3D:
	if not looking or not _free_to_look():
		return null
	var fwd := facing()
	var best: Figure3D = null
	var best_d := LOOK_RANGE
	for f in _figures:
		if f == self or not is_instance_valid(f) or not (f as Figure3D).is_visible_in_tree():
			continue
		if not talking and not (f as Figure3D).talking:
			continue
		var to: Vector3 = (f as Figure3D).global_position - global_position
		to.y = 0.0
		var d := to.length()
		if d < 0.3 or d > best_d or absf(fwd.signed_angle_to(to / d, Vector3.UP)) > LOOK_FIELD:
			continue
		best = f
		best_d = d
	return best


func _look_round(delta: float) -> void:
	_look_scan -= delta
	_look_keep -= delta
	if _look_scan <= 0.0:
		_look_scan = 0.2 + randf() * 0.15   # (nobody turns in step)
		var who := _who_to_look_at()
		var hero := _hero_passing() if who == null else null
		var passer := _passer() if who == null and hero == null else null
		var come := _hero_before_me() if who == null and hero == null and passer == null else null
		if who != null:
			_look_at = who
			_look_keep = LOOK_LINGER
			_look_talk = true
		elif hero != null:
			_look_at = hero
			_look_keep = HERO_LINGER
			_look_talk = false
			if (hero.global_position - global_position).length() < PASS_NOD_NEAR:
				_nod_to(hero)
		elif passer != null:
			_look_at = passer
			_look_keep = PASS_LINGER
			_look_talk = false
			if (passer.global_position - global_position).length() < PASS_NOD_NEAR:
				_nod_to(passer)
		elif come != null:
			_look_at = come
			_look_keep = GREET_LINGER
			_look_talk = false
			_nod_to(come)
		elif _look_keep <= 0.0 or not is_instance_valid(_look_at) or not _still_there(_look_at):
			# (2 December: valid first: someone gone from the scene can't be
			# handed to _still_there, which takes a Figure3D; the side
			# stories' play-through showed the error)
			_look_at = null
	var on := _look_at != null and is_instance_valid(_look_at) and _free_to_look()
	if on:
		_look_point = _look_at.bone_pos("Head") + Vector3(0, 0.06, 0)
	if _eyes_on is Vector3 and _free_to_look():
		on = true
		_look_point = _eyes_on
	# (3 December) a glance about, standing or sitting idle with nobody to
	# look at
	if not on and _glance_ok():
		if _glance_left > 0.0:
			_glance_left -= delta
			var gp = _glance_point
			# (3 December: the Vector3 and the freed first: `is` on someone
			# gone from the scene (despawned while glanced at) is an error; the
			# playtest bot found it on Lantern Night)
			if gp is Vector3:
				on = true
				_look_point = gp
			elif gp != null and is_instance_valid(gp) and gp is Figure3D and (gp as Figure3D).is_visible_in_tree():
				on = true
				_look_point = (gp as Figure3D).bone_pos("Head") + Vector3(0, 0.06, 0)
			else:
				_glance_left = 0.0   # (they've gone: the glance ends)
		else:
			_glance_t -= delta
			if _glance_t <= 0.0:
				var ge: Vector2 = GLANCE_EVERY_CHILD if _is_child() else (GLANCE_EVERY_ELDER if _is_elder() else GLANCE_EVERY)
				var gh: Vector2 = GLANCE_HOLD_CHILD if _is_child() else (GLANCE_HOLD_ELDER if _is_elder() else GLANCE_HOLD)
				_glance_t = randf_range(ge.x, ge.y)
				_glance_left = randf_range(gh.x, gh.y)
				_glance_point = _pick_glance()
				glances += 1
	else:
		_glance_left = 0.0
	_look_on = on
	_look_w = move_toward(_look_w, 1.0 if on else 0.0, delta * LOOK_EASE)


## A critically damped spring towards `goal` over about `smooth_t` seconds:
## [value, velocity] (the same easing the moving duel camera uses).
static func _spring(cur: float, goal: float, vel: float, smooth_t: float, dt: float) -> Array:
	var om := 2.0 / maxf(0.01, smooth_t)
	var x := om * dt
	var e := 1.0 / (1.0 + x + 0.48 * x * x + 0.235 * x * x * x)
	var ch := cur - goal
	var tmp := (vel + om * ch) * dt
	return [goal + (ch + tmp) * e, (vel - om * tmp) * e]


## Whoever the head rests on between their lines is still someone to look
## at: there, seen, near, and not round behind.
func _still_there(f: Figure3D) -> bool:
	if f == null or not is_instance_valid(f) or not f.is_visible_in_tree() or not looking or not _free_to_look():
		return false
	var to := f.global_position - global_position
	to.y = 0.0
	var d := to.length()
	return d >= 0.3 and d <= LOOK_RANGE * 1.2 and absf(facing().signed_angle_to(to / d, Vector3.UP)) <= LOOK_FIELD


## The turn itself, after the clip (and the posture) each frame: the neck
## and then the head turned towards the face looked at, about the upright
## and their own left-right, by their share of it. The angles are eased
## (LOOK_SMOOTH), so the head never snaps when what it looks at changes.
func _turn_head(sk: Skeleton3D, neck: int, head: int, delta := 0.016) -> void:
	if head < 0:
		return
	var sx := sk.global_transform
	var fwd := facing()
	var yaw_t := 0.0
	var pitch_t := 0.0
	if _look_on:
		var hp := sx * sk.get_bone_global_pose(head).origin
		var to := _look_point - hp
		var flat := Vector3(to.x, 0.0, to.z)
		if flat.length() >= 0.05:
			yaw_t = clampf(fwd.signed_angle_to(flat.normalized(), Vector3.UP), -LOOK_YAW, LOOK_YAW) * look_turn
			pitch_t = clampf(atan2(to.y, flat.length()), -LOOK_PITCH, LOOK_PITCH) * look_turn
	var ls := LOOK_SMOOTH * (ELDER_SLOW if _is_elder() else 1.0)
	var r := _spring(_head_yaw, yaw_t, _head_yaw_v, ls, clampf(delta, 0.0, 0.1))
	_head_yaw = r[0]
	_head_yaw_v = r[1]
	r = _spring(_head_pitch, pitch_t, _head_pitch_v, ls, clampf(delta, 0.0, 0.1))
	_head_pitch = r[0]
	_head_pitch_v = r[1]
	var nod_p := _nod_pitch(clampf(delta, 0.0, 0.1)) + deg_to_rad(_speech_pitch + _feel_pitch)
	var tip := deg_to_rad(_feel_tilt)
	if absf(_head_yaw) < 0.0005 and absf(_head_pitch) < 0.0005 and nod_p == 0.0 and absf(tip) < 0.0005:
		return
	var side := Vector3.UP.cross(fwd).normalized()   # their left (a turn about it by -pitch lifts the face)
	var b := sx.basis.orthonormalized()
	var bi := b.inverse()
	for part in [[neck, LOOK_NECK], [head, 1.0 - LOOK_NECK]]:
		var i: int = part[0]
		if i < 0:
			continue
		var k: float = part[1] if neck >= 0 else 1.0
		var turn := Basis(Vector3.UP, _head_yaw * k) * Basis(side, -(_head_pitch - nod_p) * k)
		if absf(tip) >= 0.0005:
			turn = turn * Basis(fwd, tip * k)   # (tipped to one side, with how it's felt)
		var g := sk.get_bone_global_pose(i)
		sk.set_bone_global_pose(i, Transform3D(bi * turn * b * g.basis, g.origin))


# ============================================================ idle life ===

## (3 December, Gary's "3 yes": the cast stood very still apart from
## breathing, so a crowd looked frozen.) Standing still in their standing
## clip, every GLANCE_EVERY seconds or so they glance about for
## GLANCE_HOLD: at someone near, or off to one side and a little up or down
## (standing or sitting, never while someone near is talking, which draws
## their eyes, nor when a scene has put their eyes somewhere). And now and
## then they shift their weight onto one leg (Shift, below). Only the cast
## whose arms are drawn in (ARM_EASE: not Player looks B, C and D).
const GLANCE_EVERY := Vector2(5.0, 12.0)
const GLANCE_HOLD := Vector2(1.0, 2.4)
const GLANCE_YAW := Vector2(14.0, 40.0)   # degrees to one side
## (false: the before)
static var idle_glance := true


func _glance_ok() -> bool:
	return idle_glance and looking and ARM_EASE.has(_model_name) and not walking and look_turn > 0.0 \
		and (_clip == "idle" or _clip.begins_with("sat_idle")) and _free_to_look()


## Someone near and in front, half the time, else a point off to one side.
func _pick_glance():
	if randf() < 0.5:
		var fwd := facing()
		var best: Figure3D = null
		var best_d := LOOK_RANGE
		for f in _figures:
			if f == self or not is_instance_valid(f) or not (f as Figure3D).is_visible_in_tree():
				continue
			var to: Vector3 = (f as Figure3D).global_position - global_position
			to.y = 0.0
			var d := to.length()
			if d < 0.5 or d > best_d or absf(fwd.signed_angle_to(to / d, Vector3.UP)) > LOOK_FIELD * 0.7:
				continue
			best = f
			best_d = d
		if best != null:
			return best
	var gy: Vector2 = GLANCE_YAW_CHILD if _is_child() else (GLANCE_YAW_ELDER if _is_elder() else GLANCE_YAW)
	var yaw := deg_to_rad(randf_range(gy.x, gy.y)) * (1.0 if randf() < 0.5 else -1.0)
	var dir := facing().rotated(Vector3.UP, yaw)
	return bone_pos("Head") + dir * 4.0 + Vector3(0.0, randf_range(-0.5, 0.35), 0.0)


## The weight shifted, standing still (see GLANCE_EVERY): the hips over one
## leg SHIFT_SIDE, a little down, the other hip dropped SHIFT_ROLL and the
## back tipped back the other way a little past it, the feet kept where the
## clip has them (each leg turned to its foot) and as they were turned. On a
## spring of SHIFT_SECS; held SHIFT_HOLD, square again for SHIFT_REST, and
## now and then straight over onto the other leg.
const SHIFT_SIDE := 0.025
const SHIFT_DROP := 0.01
const SHIFT_ROLL := 3.0
const SHIFT_SECS := 0.7
const SHIFT_HOLD := Vector2(3.0, 7.0)
const SHIFT_REST := Vector2(5.0, 11.0)
## (false: the before)
static var idle_shift := true
## (3 December, later, Gary's "2 yes": the children fidget more than the
## grown-ups.) A child (CHILDREN) glances about twice as often, further and
## more briefly, shifts its weight sooner and quicker, and now and then
## rocks on its heels a while (ROCK_*: the hips forward and back over its
## planted feet).
const CHILDREN := {"tilly": true, "child_b": true, "child_c": true, "tobin": true}
const GLANCE_EVERY_CHILD := Vector2(2.5, 6.0)
const GLANCE_HOLD_CHILD := Vector2(0.7, 1.6)
const GLANCE_YAW_CHILD := Vector2(20.0, 55.0)
const SHIFT_HOLD_CHILD := Vector2(1.5, 3.5)
const SHIFT_REST_CHILD := Vector2(1.5, 4.5)
const ROCK_CHANCE := 0.45
const ROCK_BOUT := Vector2(2.0, 4.5)
const ROCK_AMP := 0.03
const ROCK_HZ := 1.1
const ROCK_RISE := 0.0   # (standing near straight, a lift took the feet off the ground)


func _is_child() -> bool:
	return CHILDREN.has(_model_name)


## (3 December, Gary's "2 yes": the older folk move more slowly and settle
## longer.) Nell, the elder and Corin's mam (ELDERS) glance about half as
## often, less far and for longer, turn their heads, nod, turn to whoever
## they're talking with and shift their weight ELDER_SLOW slower, shift
## less often and hold it longer, and do something sitting less often and
## for longer.
const ELDERS := {"nell": true, "elder": true, "corin_mam": true}
const ELDER_SLOW := 1.6
const GLANCE_EVERY_ELDER := Vector2(9.0, 17.0)
const GLANCE_HOLD_ELDER := Vector2(1.8, 3.2)
const GLANCE_YAW_ELDER := Vector2(10.0, 28.0)
const SHIFT_HOLD_ELDER := Vector2(6.0, 11.0)
const SHIFT_REST_ELDER := Vector2(9.0, 18.0)
const SIT_HOLD_ELDER := Vector2(6.0, 11.0)
const SIT_REST_ELDER := Vector2(10.0, 20.0)


func _is_elder() -> bool:
	return ELDERS.has(_model_name)
var _shift := 0.0
var _shift_v := 0.0
var _shift_goal := 0.0
var _shift_t := 0.0
var _rock := 0.0
var _rock_v := 0.0
var _rock_left := 0.0


class Shift:
	extends SkeletonModifier3D
	var fig: Figure3D

	func _process_modification_with_delta(delta: float) -> void:
		if is_instance_valid(fig):
			fig._shift_step(delta)


func _add_shift() -> void:
	if _skel == null or not ARM_EASE.has(_model_name) or _skel.has_node("Shift") or _skel.find_bone("Hips") < 0:
		return
	var sh := Shift.new()
	sh.name = "Shift"
	sh.fig = self
	_skel.add_child(sh)
	# (before the arms and hands are eased, which go by the hips and thighs)
	var at := _skel.get_node("HandEase").get_index() if _skel.has_node("HandEase") else (1 if _skel.has_node("Posture") else 0)
	_skel.move_child(sh, at)
	_shift_t = randf_range(1.0, SHIFT_REST.y)
	_glance_t = randf_range(1.0, GLANCE_EVERY.y)


func _shift_wanted() -> bool:
	return idle_shift and not walking and _clip == "idle" and _action == "" and seat < 0.0 and _lying <= 0.001 \
		and _stick.is_empty() and is_visible_in_tree()


func _shift_step(delta: float) -> void:
	var dt := clampf(delta, 0.0, 0.1)
	_sit_life_step(dt)
	_cold_step(dt)
	var want := _shift_wanted()
	var child := _is_child()
	var elder := _is_elder()
	var hold: Vector2 = SHIFT_HOLD_CHILD if child else (SHIFT_HOLD_ELDER if elder else SHIFT_HOLD)
	var rest: Vector2 = SHIFT_REST_CHILD if child else (SHIFT_REST_ELDER if elder else SHIFT_REST)
	if want:
		_shift_t -= dt
		_rock_left -= dt
		if _shift_t <= 0.0:
			if child and _shift_goal == 0.0 and randf() < ROCK_CHANCE:
				# (a child rocking on its heels a while, square)
				_rock_left = randf_range(ROCK_BOUT.x, ROCK_BOUT.y)
				_shift_t = _rock_left + randf_range(rest.x, rest.y) * 0.5
			elif _shift_goal == 0.0:
				_shift_goal = 1.0 if randf() < 0.5 else -1.0
				_shift_t = randf_range(hold.x, hold.y)
			elif randf() < 0.3:
				_shift_goal = -_shift_goal
				_shift_t = randf_range(hold.x, hold.y)
			else:
				_shift_goal = 0.0
				_shift_t = randf_range(rest.x, rest.y)
	else:
		_shift_goal = 0.0
		_shift_t = maxf(_shift_t, 2.0)
		_rock_left = 0.0
	var r := _spring(_shift, _shift_goal, _shift_v, (SHIFT_SECS * (0.7 if child else (ELDER_SLOW if elder else 1.0))) if want else 0.2, dt)
	_shift = r[0]
	_shift_v = r[1]
	var rr := _spring(_rock, 1.0 if want and _rock_left > 0.0 else 0.0, _rock_v, 0.35, dt)
	_rock = rr[0]
	_rock_v = rr[1]
	var fwd_off := ROCK_AMP * _rock * sin(_t * ROCK_HZ * TAU)
	if absf(_shift) > 0.002 or absf(fwd_off) > 0.0005:
		_lay_shift(_shift, fwd_off)


func _lay_shift(v: float, fwd_off := 0.0) -> void:
	var hb := _skel.find_bone("Hips")
	var legs := []
	for pre in ["Left", "Right"]:
		var ul := _skel.find_bone(pre + "UpLeg")
		var lg := _skel.find_bone(pre + "Leg")
		var ft := _skel.find_bone(pre + "Foot")
		if ul < 0 or lg < 0 or ft < 0:
			return
		legs.append([ul, lg, ft, _skel.get_bone_global_pose(ft)])
	var own := (_skel.global_transform.basis.inverse() * (global_transform.basis * Basis(Vector3.UP, _yaw))).orthonormalized()
	var left := own * Vector3.RIGHT
	var up := own * Vector3.UP
	var fwd := own * Vector3.BACK
	var sc := stature() / 1.75
	# (a turn about their forward by +roll lifts their left side and drops
	# their right: weight on the left, the right hip drops)
	var roll := deg_to_rad(SHIFT_ROLL) * v
	var tilt_was := (_skel.get_bone_global_pose(int(legs[0][0])).origin - _skel.get_bone_global_pose(int(legs[1][0])).origin).dot(up)
	var g := _skel.get_bone_global_pose(hb)
	# (rocking: forward onto the toes lifts them a little, back onto the heels)
	g.origin += left * SHIFT_SIDE * sc * v - up * SHIFT_DROP * sc * absf(v) + fwd * fwd_off * sc + up * ROCK_RISE * maxf(0.0, fwd_off) * sc
	g.basis = Basis(fwd, roll) * g.basis
	_skel.set_bone_global_pose(hb, g)
	var sp := _skel.find_bone("Spine")
	if sp >= 0:
		var gs := _skel.get_bone_global_pose(sp)
		gs.basis = Basis(fwd, -roll * 1.3) * gs.basis
		_skel.set_bone_global_pose(sp, gs)
	for l: Array in legs:
		var was: Transform3D = l[3]
		_two_bone(l[0], l[1], l[2], was.origin)
		var pl := _skel.get_bone_global_pose(int(l[1])).basis.orthonormalized()
		_skel.set_bone_pose_rotation(int(l[2]), (pl.inverse() * was.basis.orthonormalized()).get_rotation_quaternion())
		shift_foot_err = maxf(shift_foot_err, _skel.get_bone_global_pose(int(l[2])).origin.distance_to(was.origin))
	shift_most = maxf(shift_most, absf(v))
	# (the hip over the leg the weight's on is lifted against the other)
	if absf(v) > 0.5:
		var tilt := (_skel.get_bone_global_pose(int(legs[0][0])).origin - _skel.get_bone_global_pose(int(legs[1][0])).origin).dot(up)
		if signf(tilt - tilt_was) != signf(v):
			shift_roll_wrong += 1
		shift_checked += 1


## (3 December, Gary's "1 yes": seated, the cast sat stock still apart from
## their breath.) Sitting still on an ordinary seat (as for the hands' rest:
## _rest_wanted), every SIT_REST or so they do something for SIT_HOLD, eased
## in and out on a spring of SIT_SECS: lean back (the back tipped back
## LEAN_BACK in all, the neck and head tipping forward to keep the eyes
## level; the hands on their thighs come back a little with it), cross their
## ankles (one foot lifted over the other at the ankle, the other drawn in a
## little to it), or, with both hands free, rub their hands together in
## their lap (_rest_hand, RUB_*).
const SIT_REST := Vector2(6.0, 13.0)
const SIT_HOLD := Vector2(4.0, 8.0)
const SIT_SECS := 0.45
const LEAN_BACK := [["Spine", 6.0], ["Spine1", 4.5], ["Spine2", 3.0], ["Neck", -3.0], ["Head", -4.0]]
const ANKLE_OVER := 0.035   # past the other ankle (m, a grown man's)
const ANKLE_UP := 0.075
const ANKLE_IN := 0.03      # the other ankle drawn in to it
## (false: the before)
static var sit_life := true
var _sit_move := ""
var _sit_t := 0.0
var _sit_k := {"lean": 0.0, "ankles": 0.0, "rub": 0.0}
var _sit_v := {"lean": 0.0, "ankles": 0.0, "rub": 0.0}
var _ankle_side := "Left"


func _sit_life_wanted() -> bool:
	return sit_life and ARM_EASE.has(_model_name) and seat >= 0.0 and _seat_pose == "" and not walking \
		and _clip.begins_with("sat_idle") and _action == "" and _lying <= 0.001 and _stick.is_empty() \
		and is_visible_in_tree()


func _sit_life_step(dt: float) -> void:
	var want := _sit_life_wanted()
	if want:
		_sit_t -= dt
		if _sit_t <= 0.0:
			if _sit_move == "":
				var moves := ["lean", "ankles"]
				if _rest_wanted("left") and _rest_wanted("right") and not NO_RUB.has(_model_name):
					moves.append("rub")
				_sit_move = moves[randi() % moves.size()]
				_ankle_side = "Left" if randf() < 0.5 else "Right"
				var sh: Vector2 = SIT_HOLD_ELDER if _is_elder() else SIT_HOLD
				_sit_t = randf_range(sh.x, sh.y)
			else:
				_sit_move = ""
				var sr: Vector2 = SIT_REST_ELDER if _is_elder() else SIT_REST
				_sit_t = randf_range(sr.x, sr.y)
		# (a hand taken up for something else ends the rubbing)
		if _sit_move == "rub" and not (_rest_wanted("left") and _rest_wanted("right")):
			_sit_move = ""
	else:
		_sit_move = ""
		_sit_t = maxf(_sit_t, 3.0)
	for m: String in _sit_k:
		var r := _spring(float(_sit_k[m]), 1.0 if want and _sit_move == m else 0.0, float(_sit_v[m]), SIT_SECS * (ELDER_SLOW if _is_elder() else 1.0), dt)
		_sit_k[m] = r[0]
		_sit_v[m] = r[1]
	if float(_sit_k.lean) > 0.002:
		_lay_lean(float(_sit_k.lean))
	if float(_sit_k.ankles) > 0.002:
		_lay_ankles(clampf(float(_sit_k.ankles), 0.0, 1.0))


func _lay_lean(k: float) -> void:
	var own := (_skel.global_transform.basis.inverse() * (global_transform.basis * Basis(Vector3.UP, _yaw))).orthonormalized()
	var left := own * Vector3.RIGHT
	# (a turn about their left by +a tips them forward)
	for bd: Array in LEAN_BACK:
		var b := _skel.find_bone(String(bd[0]))
		if b < 0:
			continue
		var g := _skel.get_bone_global_pose(b)
		g.basis = Basis(left, -deg_to_rad(float(bd[1])) * k) * g.basis
		_skel.set_bone_global_pose(b, g)


func _lay_ankles(k: float) -> void:
	var over := _ankle_side
	var under := "Right" if over == "Left" else "Left"
	var ul := _skel.find_bone(over + "UpLeg")
	var lg := _skel.find_bone(over + "Leg")
	var ft := _skel.find_bone(over + "Foot")
	var oul := _skel.find_bone(under + "UpLeg")
	var olg := _skel.find_bone(under + "Leg")
	var oft := _skel.find_bone(under + "Foot")
	if ul < 0 or lg < 0 or ft < 0 or oul < 0 or olg < 0 or oft < 0:
		return
	var own := (_skel.global_transform.basis.inverse() * (global_transform.basis * Basis(Vector3.UP, _yaw))).orthonormalized()
	var up := own * Vector3.UP
	var fwd := own * Vector3.BACK
	var sc := stature() / 1.75
	var a := _skel.get_bone_global_pose(ft).origin
	var o := _skel.get_bone_global_pose(oft).origin
	var across := (o - a) - up * (o - a).dot(up) - fwd * (o - a).dot(fwd)
	if across.length() < 0.01:
		return
	across = across.normalized()
	# the other ankle in a little, then this one over it
	_two_bone(oul, olg, oft, o.lerp(o - across * ANKLE_IN * sc, k), fwd + up * 0.3)
	var o2 := _skel.get_bone_global_pose(oft).origin
	var over_at := o2 + across * ANKLE_OVER * sc + up * ANKLE_UP * sc + fwd * 0.02 * sc
	_two_bone(ul, lg, ft, a.lerp(over_at, k), fwd + up * 0.3)


## (for the tests: the furthest a foot was left from where the clip had it,
## the most any weight was shifted, how many glances were begun)
static var shift_foot_err := 0.0
static var shift_most := 0.0
static var shift_roll_wrong := 0
static var shift_checked := 0
static var glances := 0


## (3 December, Gary's "2 yes") The hero walking close past draws the
## cast's eyes: anyone standing or sitting about with nobody near talking
## turns their head to him while he's within HERO_WATCH and in front of
## them, and stays on him HERO_LINGER after (through the head turn, so as far
## round as LOOK_YAW). Not while they walk themselves.
const HERO_WATCH := 3.5
const HERO_LINGER := 1.0
## (false: the before)
static var hero_watch := true
static var _hero: Figure3D = null


func _hero_passing() -> Figure3D:
	if not hero_watch or not looking or char_id == "player" or walking or not ARM_EASE.has(_model_name) or not _free_to_look():
		return null
	var h := _hero
	if h == null or not is_instance_valid(h) or not h.is_inside_tree() or not h.is_visible_in_tree() or not h.walking:
		return null
	var to := h.global_position - global_position
	to.y = 0.0
	var d := to.length()
	if d < 0.4 or d > HERO_WATCH or absf(facing().signed_angle_to(to / d, Vector3.UP)) > LOOK_FIELD:
		return null
	return h


## (3 December, later, Gary's "1 yes" and "3 yes") A small nod: the head
## dips NOD_DEG and comes back over NOD_SECS, laid on the head turn (the neck
## and head sharing it as they share a look). Two of the cast walking past
## each other close (PASS_*) look at each other and, within PASS_NOD_NEAR,
## nod; so do any of the cast the hero walks close past; and anyone the hero
## stops in front of, near enough to talk (GREET_NEAR) and facing them, looks
## at him and greets him with one, before he's said a word. A talk begun with
## no nod yet opens with one (World._talk, greet()); the first line isn't
## held for it (held half a second, starting a talk felt slow, and the
## controls test failed on it). Each nods to the same one once in NOD_AGAIN.
const NOD_DEG := 12.0
const NOD_SECS := 0.7
const NOD_AGAIN := 20.0
const PASS_RANGE := 4.0
const PASS_FIELD := deg_to_rad(55.0)
const PASS_NOD_NEAR := 2.6
const PASS_LINGER := 1.2
const GREET_NEAR := 2.4
const GREET_FACING := deg_to_rad(40.0)
const GREET_LINGER := 2.5
## (a talk begun this soon after a nod to him opens without another)
const GREET_FRESH := 6.0
## (false: the before)
static var nods := true
var _nod_t := -1.0
var _nodded := {}   # instance id: when (their _t)


func nod() -> void:
	if not nods or not ARM_EASE.has(_model_name):
		return
	if _nod_t < 0.0 or _nod_t > NOD_SECS * 0.7:
		_nod_t = 0.0
		nods_given += 1


## Greets whoever's come to talk (the hero) with a nod, if they're one of
## the cast and free to and haven't nodded to them in GREET_FRESH; true if
## they nodded.
func greet(who: Node3D = null) -> bool:
	if not nods or not ARM_EASE.has(_model_name) or not _free_to_look() or _skel == null or _skel.find_bone("Head") < 0:
		return false
	if who is Figure3D:
		var id := (who as Figure3D).get_instance_id()
		if _nodded.has(id) and _t - float(_nodded[id]) < GREET_FRESH:
			return false
		_nodded[id] = _t
	_nod_t = -1.0
	nod()
	if who == _hero:
		(who as Figure3D)._nod_back(self)
	return true


## The hero stood still in front of them, near enough to talk, facing them.
func _hero_before_me() -> Figure3D:
	if not nods or not looking or char_id == "player" or walking or not ARM_EASE.has(_model_name) or not _free_to_look():
		return null
	var h := _hero
	if h == null or not is_instance_valid(h) or not h.is_inside_tree() or not h.is_visible_in_tree() or h.walking:
		return null
	var to := h.global_position - global_position
	to.y = 0.0
	var d := to.length()
	if d < 0.4 or d > GREET_NEAR or absf(facing().signed_angle_to(to / d, Vector3.UP)) > LOOK_FIELD * 0.6:
		return null
	if absf(h.facing().signed_angle_to(-to / d, Vector3.UP)) > GREET_FACING:
		return null
	return h


func _nod_to(f: Figure3D) -> void:
	var id := f.get_instance_id()
	if _nodded.has(id) and _t - float(_nodded[id]) < NOD_AGAIN:
		return
	_nodded[id] = _t
	nod()
	if f == _hero:
		f._nod_back(self)


## (3 December, Gary's "1 yes") Nodded to, the hero nods back a moment later
## (NOD_BACK_AFTER), looking at them as he does.
const NOD_BACK_AFTER := 0.35
const NOD_BACK_LOOK := 1.4
var _nod_back_in := -1.0
var _nod_back_who: Figure3D = null


func _nod_back(who: Figure3D) -> void:
	if not nods or not ARM_EASE.has(_model_name):
		return
	_nod_back_in = NOD_BACK_AFTER * (ELDER_SLOW if who._is_elder() else 1.0)
	_nod_back_who = who


## What's kept up every frame for the cast's life: the hero's nod back, the
## cold's hold on them (cold_left, which Breath tops up).
func _life_tick(delta: float) -> void:
	if cold_left > 0.0:
		cold_left -= delta
	if _nod_back_in >= 0.0:
		_nod_back_in -= delta
		if _nod_back_in < 0.0:
			if is_instance_valid(_nod_back_who) and _free_to_look():
				_look_at = _nod_back_who
				_look_keep = NOD_BACK_LOOK
				_look_talk = false
			nod()
			nods_back += 1
			_nod_back_who = null


func _nod_pitch(delta: float) -> float:
	if _nod_t < 0.0:
		return 0.0
	_nod_t += delta
	var ns := NOD_SECS * (ELDER_SLOW if _is_elder() else 1.0)
	if _nod_t >= ns:
		_nod_t = -1.0
		return 0.0
	# (down a little quicker than it comes back)
	return deg_to_rad(NOD_DEG) * sin(PI * pow(_nod_t / ns, 0.75))


## Someone of the cast walking towards them close, while they walk too:
## in front of each other and coming on.
func _passer() -> Figure3D:
	if not nods or not looking or not walking or not ARM_EASE.has(_model_name) or not _free_to_look():
		return null
	var fwd := facing()
	var best: Figure3D = null
	var best_d := PASS_RANGE
	for f in _figures:
		if f == self or not is_instance_valid(f) or not (f as Figure3D).is_visible_in_tree():
			continue
		var o := f as Figure3D
		if not o.walking or o.char_id == "player" or not ARM_EASE.has(o._model_name):
			continue
		var to := o.global_position - global_position
		to.y = 0.0
		var d := to.length()
		if d < 0.4 or d > best_d:
			continue
		if absf(fwd.signed_angle_to(to / d, Vector3.UP)) > PASS_FIELD or absf(o.facing().signed_angle_to(-to / d, Vector3.UP)) > PASS_FIELD * 1.4:
			continue
		best = o
		best_d = d
	return best


## (3 December, Gary's "3 yes": the cast against the cold.) Wherever it's
## cold enough for their breath to show for everyone (Breath with `under`:
## the misty mornings in Ashford; it tops up cold_left), the cast standing or
## sitting about now and then (COLD_EVERY) hunch against it for COLD_HOLD,
## the shoulders up and forward and the head down a little, or, standing
## with both hands free, hug themselves and rub their arms (each hand round
## the other upper arm, HUG_ALONG of the way down it, rubbing up and down
## HUG_RUB of it HUG_HZ times a second, the right forearm over the left).
## Not Bram in his memory of the snow, where his breath is his alone and
## every moment is staged.
const COLD_EVERY := Vector2(4.0, 10.0)
const COLD_HOLD := Vector2(3.0, 6.5)
const COLD_SECS := 0.4
const HUNCH_UP := 9.0
const HUNCH_IN := 7.0
const HUNCH_HEAD := 7.0
const HUG_ALONG := 0.55
const HUG_RUB := 0.12
const HUG_HZ := 1.7
const HUG_OUT := 0.02
const HUG_FWD := 0.14
## (false: the before)
static var cold_life := true
## (27 December, the bot's watch on hands: the hug is OFF until it's made again.
## The first frame of it turned both elbows right round backwards, as _two_bone's
## `hint` was the whole of the way they bent however little of the hug there was;
## the hands then went to the other arm in a straight line, up to 13 cm through
## the hips, and ended 5 to 7 cm inside it. At random, on every cold morning
## since 3 December. They hunch against it, which is sound. To put it back: a
## pose for each build looked for by the skin (tests/touch_check.gd), the hands
## brought round in front, and the elbows' way eased in with the rest.)
static var cold_hug := false
var cold_left := 0.0
var _cold_move := ""
var _cold_t := 0.0
var _cold_k := {"hunch": 0.0, "hug": 0.0}
var _cold_v := {"hunch": 0.0, "hug": 0.0}


func _cold_wanted() -> bool:
	return cold_life and cold_left > 0.0 and ARM_EASE.has(_model_name) and not walking and _action == "" \
		and _lying <= 0.001 and (_clip == "idle" or _clip.begins_with("sat_idle")) and is_visible_in_tree()


func _cold_step(dt: float) -> void:
	var want := _cold_wanted()
	var can_hug := cold_hug and want and _clip == "idle" and _hand_free("left") and _hand_free("right")
	if want:
		_cold_t -= dt
		if _cold_t <= 0.0:
			if _cold_move == "":
				_cold_move = "hug" if can_hug and randf() < 0.55 else "hunch"
				_cold_t = randf_range(COLD_HOLD.x, COLD_HOLD.y)
			else:
				_cold_move = ""
				_cold_t = randf_range(COLD_EVERY.x, COLD_EVERY.y)
		if _cold_move == "hug" and not can_hug:
			_cold_move = ""
	else:
		_cold_move = ""
		_cold_t = maxf(_cold_t, randf_range(1.0, COLD_EVERY.x))
	for m: String in _cold_k:
		var r := _spring(float(_cold_k[m]), 1.0 if want and _cold_move == m else 0.0, float(_cold_v[m]), COLD_SECS * (ELDER_SLOW if _is_elder() else 1.0), dt)
		_cold_k[m] = r[0]
		_cold_v[m] = r[1]
	if float(_cold_k.hunch) > 0.002:
		_lay_hunch(clampf(float(_cold_k.hunch), 0.0, 1.0))


func _lay_hunch(k: float) -> void:
	var own := (_skel.global_transform.basis.inverse() * (global_transform.basis * Basis(Vector3.UP, _yaw))).orthonormalized()
	var left := own * Vector3.RIGHT
	var up := own * Vector3.UP
	var fwd := own * Vector3.BACK
	# (about their forward by +a lifts their left; about up by -a brings their
	# left forward: the right the other way)
	for sd: Array in [["Left", 1.0], ["Right", -1.0]]:
		var b := _skel.find_bone(String(sd[0]) + "Shoulder")
		if b < 0:
			continue
		var sg: float = sd[1]
		var g := _skel.get_bone_global_pose(b)
		g.basis = Basis(fwd, deg_to_rad(HUNCH_UP) * k * sg) * Basis(up, -deg_to_rad(HUNCH_IN) * k * sg) * g.basis
		_skel.set_bone_global_pose(b, g)
	var nk := _skel.find_bone("Neck")
	if nk >= 0:
		var gn := _skel.get_bone_global_pose(nk)
		gn.basis = Basis(left, deg_to_rad(HUNCH_HEAD) * k) * gn.basis
		_skel.set_bone_global_pose(nk, gn)


func _lay_hug(k: float) -> void:
	var own := (_skel.global_transform.basis.inverse() * (global_transform.basis * Basis(Vector3.UP, _yaw))).orthonormalized()
	var left := own * Vector3.RIGHT
	var up := own * Vector3.UP
	var fwd := own * Vector3.BACK
	var sc := stature() / 1.75
	for pass_i in 2:
		for side in ["left", "right"]:
			var pre := "Left" if side == "left" else "Right"
			var opp := "Right" if side == "left" else "Left"
			var ua := _skel.find_bone(pre + "Arm")
			var fa := _skel.find_bone(pre + "ForeArm")
			var h := _skel.find_bone(pre + "Hand")
			var oua := _skel.find_bone(opp + "Arm")
			var ofa := _skel.find_bone(opp + "ForeArm")
			var pr := _palm_rest(pre)
			if ua < 0 or fa < 0 or h < 0 or oua < 0 or ofa < 0 or pr.is_empty():
				return
			var out_o := -left if opp == "Right" else left
			var along := HUG_ALONG + HUG_RUB * sin(_t * HUG_HZ * TAU + (0.0 if side == "left" else PI))
			var on_arm := _skel.get_bone_global_pose(oua).origin.lerp(_skel.get_bone_global_pose(ofa).origin, along)
			# (the right forearm over the left)
			# (on the front and outside of the other arm, the forearms across the
			# chest in front of it, the right over the left)
			var palm := on_arm + out_o * HUG_OUT * sc + fwd * (HUG_FWD + (0.025 if side == "right" else 0.0)) * sc
			var f_t := (-fwd * 0.7 + up * 0.15 + out_o * 0.35).normalized()
			var p_t := (-out_o * 0.6 - fwd * 0.6).normalized()
			p_t = (p_t - f_t * p_t.dot(f_t)).normalized()
			var wrist := palm - f_t * REST_PALM * sc
			var w_now := _skel.get_bone_global_pose(h).origin
			var own_out := left if side == "left" else -left
			_two_bone(ua, fa, h, w_now.lerp(wrist, k), fwd - up * 0.8 + own_out * 0.3)
			if pass_i == 1:
				var f_b: Vector3 = pr[0]
				var p_b: Vector3 = pr[1]
				var mb := Basis(f_b, p_b, f_b.cross(p_b)).orthonormalized()
				var mt := Basis(f_t, p_t, f_t.cross(p_t)).orthonormalized()
				var q_was := _skel.get_bone_global_pose(h).basis.orthonormalized().get_rotation_quaternion()
				var q := q_was.slerp((mt * mb.transposed()).orthonormalized().get_rotation_quaternion(), k)
				var pb := _skel.get_bone_global_pose(fa).basis.orthonormalized()
				_skel.set_bone_pose_rotation(h, (pb.inverse() * Basis(q)).get_rotation_quaternion())
				_curl_fingers(pre, h, p_b, f_b, EASE_CURL * 0.5 * k)
	cold_hugs_frames += 1


## (for the tests: how many nods were begun, how many the hero gave back,
## how many frames someone was hugging themselves in the cold)
static var nods_given := 0
static var nods_back := 0
static var cold_hugs_frames := 0


## (3 December, Gary's "3 yes") Two of the cast talking turn their bodies a
## little to each other, not just their heads: standing, not walking, with
## nothing in their hands and their eyes not put anywhere by the scene, a
## body turns BODY_TURN_SHARE of the way to whoever it's looking at in the
## talk, no more than BODY_TURN_MAX, on a spring of BODY_TURN_SECS; the head
## takes the rest as ever. The facing itself turns (facing(), and with it
## everything that goes by it), on top of the way the scene faced them, and
## comes back when the talk ends or anything else is asked of them. A scene
## keeping a face to its camera (look_turn) keeps the body as much.
const BODY_TURN_SHARE := 0.45
const BODY_TURN_MAX := 22.0
const BODY_TURN_SECS := 0.5
## (false: the before)
static var talk_turn := true


func _body_turn_step(delta: float) -> void:
	var goal := 0.0
	if talk_turn and _look_talk and _look_on and ARM_EASE.has(_model_name) and is_instance_valid(_look_at) \
			and not walking and seat < 0.0 and _action == "" and _lying <= 0.001 and _eyes_on == null \
			and _skel != null and _hand_free("left") and _hand_free("right"):
		var to := _look_at.global_position - global_position
		to.y = 0.0
		if to.length() > 0.3:
			var base := Vector3(sin(_want_yaw), 0.0, cos(_want_yaw))
			var ang := base.signed_angle_to(to.normalized(), Vector3.UP)
			goal = clampf(ang * BODY_TURN_SHARE, -deg_to_rad(BODY_TURN_MAX), deg_to_rad(BODY_TURN_MAX)) * clampf(look_turn, 0.0, 1.0)
	var r := _spring(_body_turn, goal, _body_turn_v, BODY_TURN_SECS * (ELDER_SLOW if _is_elder() else 1.0), clampf(delta, 0.0, 0.1))
	_body_turn = r[0]
	_body_turn_v = r[1]
	if absf(_body_turn) < 0.0005 and goal == 0.0:
		_body_turn = 0.0
		_body_turn_v = 0.0


class HeadTurn:
	extends SkeletonModifier3D
	var fig: Figure3D
	var neck := -1
	var head := -1

	func _process_modification_with_delta(delta: float) -> void:
		if is_instance_valid(fig):
			fig._turn_head(get_skeleton(), neck, head, delta)

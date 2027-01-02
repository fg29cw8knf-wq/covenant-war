class_name World
extends Node3D
## The walkable world: builds an area, puts the player and NPCs in it, and
## runs movement, the camera, talking and duels.
##
## Duels are handed to `duel_handler` (a Callable taking the duel spec and
## returning true if the player won). Main sets it; without it (in tests) the
## duel is decided by a quick AI-vs-AI simulation.

signal exit_to_title
## The area's story has moved on to something outside the walkable world.
signal story_next(what: String)
## A world built ahead of time (prepare()) has been let go: its story starts.
signal released

## Loaded when the area is entered: on the web Solhaven's script comes in its own
## pack (Packs.need("solhaven") first).
const AREAS := {
	"solhaven": "res://scripts/world/areas/solhaven.gd",
	"ashford": "res://scripts/world/areas/ashford.gd",
	"thornwood": "res://scripts/world/areas/thornwood.gd",
}

const SPEED := 5.4
const TALK_RANGE := 2.4
const CAM_OFFSET := Vector3(0, 8.2, 11.5)
const CAM_FOV := 32.0
## The camera looks at this point above the ground under the player.
const CAM_LOOK := Vector3(0, 1.1, 0)
## Camera zoom (Game.settings.cam_zoom): 1 is the usual view and higher comes
## closer, along the same line, so the angle never changes. Pinch, the mouse
## wheel, a trackpad, the + and - keys and buttons, and a pad's right stick
## change it; the Options page has a slider and a reset.
const ZOOM_MIN := 0.7      # furthest out
const ZOOM_MAX := 1.8      # closest in
## Holding a zoom key or the stick: the distance changes by e^this a second.
const ZOOM_RATE := 0.9
## How far the camera keeps from walls, roofs and trees (metres).
const CAM_CLEARANCE := 0.45

var duel_handler: Callable
var attract := false       # title-screen mode: no player control, a slow camera drift
var _attract_t := 0.0
var area_id := "solhaven"
var area: GDScript
var hud: WorldHUD
var cam: Camera3D
var player: CharacterBody3D
var player_doll: PaperDoll
var npcs: Array = []       # {def, body, doll}
var busy := false:         # talking, in a menu or a cutscene
	set(v):
		var was := busy
		busy = v
		if was and not v and is_inside_tree():
			_refresh_markers.call_deferred()   # (hidden while busy: back now)
var _move_target = null    # Vector3 or null
var _follows_ground := false   # (the area's FOLLOW_GROUND: the player walks on its height(), not a collider)
## The player's speed, as a part of SPEED: walking at Bram's side on the thorn
## road, not jogging (18 December, the evening review's 11).
var pace := 1.0
var _talk_target = null    # npc dict to talk to on arrival
## The npc (its dict) he's talking with now, or null (1 January: the green's
## children are at their own game for as long as he is: AshfordLife.playing)
var talking_with = null
## A walk the story gives him with the camera still his own (Cine.path outside a
## scene): his legs are the walk's for as long as it lasts. (1 January 2027, the
## bot's "player moves without walking": turned back at the mill lane he slid
## his three paces stood still, _move having put his legs down every frame.
## AshfordDay._corin_first, and AshfordP1._lane_turned_back, whose slide was as
## old as it is and had never been walked into by the bot.)
var staged_walk := false
var _near = null           # npc dict in range
var _focus := Vector3.ZERO
var _stuck_time := 0.0
var cine := false:         # a cutscene is driving the camera
	set(v):
		var was := cine
		cine = v
		# (27 December, found by the bot's new watch on hands: tapped while the
		# player was still jogging up to him, Mr Hendry talked his whole scene to
		# a man running on the spot. _move leaves his legs alone in a scene, and
		# so left them going. Whatever takes him in hand finds him stood; a
		# scene that walks him sets him walking itself.)
		if v and not was and _jogging:
			_jogging = false
			if is_instance_valid(player_doll):
				player_doll.walking = false
		if was != v:
			PlayRecord.note("cutscene" if v else "cutscene ends")
		if was and not v and is_inside_tree():
			_refresh_markers.call_deferred()
			if not held_notes.is_empty():
				_held_notes_out.call_deferred()
## (3 December, the critic's 17) The game's bracketed notes that came in a
## scene, held until it ends and the player can move again (Cine.note), so
## none lands over the scene's own moment ("The white card is in your Items"
## between "Hide it. Now." and the faint).
static var held_notes: Array = []   # (static: a note held at the end of one area shows in the next)
var _shake := 0.0
var _shake_goal := 0.0
var music: Array = []      # the area's tracks (set by its build()), resumed after a duel
## A film's camera for a conversation (1 November): called with the speaker
## before each line ("?" before a choice or a question), so a scene can cut
## to whoever's talking (AshfordDay's evening with Corin).
var director := Callable()
## Built ahead of time, under the title screen or the opening movie, so New
## Game's attic comes up the moment the movie ends (or is skipped): add it to
## the tree with `ahead = true`, `await prepare()` builds it a piece a frame,
## then it waits, hidden and still, until release() starts its story.
var ahead := false
var held := false
var prepared := false   # prepare() has finished building it
var _held_layers: Array = []
var _zoom := 1.0           # the zoom the camera is at now (it eases to the setting)
var _cam_clear := 1.0      # how much of the way out the camera can go without entering a wall (eased)
var _was_cine := false     # a film had the camera last frame (_process)
## Where a tap-walk heads for now, given where the player is and where he's
## going (Vector3s): a place's way round, while it's set (Thornwood's road).
var move_guide := Callable()
var _zoom_hold := 0.0      # a quick press of a zoom key or the stick zooms for at least this long
var _zoom_dir := 0.0
var _zoom_save := 0.0      # the setting is saved once the zoom has stopped changing for this long


## Brings the area's music back after a duel or a scene took it over; it
## carries on from where it left off (Music remembers), never from the top.
func resume_music() -> void:
	if not music.is_empty():
		Music.play(music, 1.5, true)


func setup(p_area: String, spawn: String) -> World:
	area_id = p_area if AREAS.has(p_area) else "solhaven"
	area = load(AREAS[area_id])
	_follows_ground = bool(area.get_script_constant_map().get("FOLLOW_GROUND", false))
	Game.area = area_id
	Game.spawn = spawn
	return self


## What the ground is made of at a place, for footsteps (12 November: asked
## by each Figure3D in this world as a foot comes down): "grass", "dirt",
## "wood", "stone", "stairs", "water", or "" for
## no sound. The area says if it knows better (a static surface_at(w, at));
## otherwise the rooms, which all sit far below the ground (INDOORS_BELOW),
## are boards, a village's or a wood's paths are dirt and the rest grass, and
## anywhere else (Solhaven's streets) is stone. Nothing is heard from a world
## that is waiting under the title screen or drifting behind it.
const INDOORS_BELOW := -20.0
const INDOOR_FLOOR := -40.0   # every room's floor (InnRooms.*_AT, ThornwoodShelter.ROOM_AT)
const STAIR_RISE := 0.15      # this far above a room's floor is on its stairs
const PATH_FROM := 0.3

func surface_at(at: Vector3) -> String:
	if attract or held or not visible:
		return ""
	# (the inn's stairs, wherever they are: nothing else indoors is walked on above the floor)
	if at.y < INDOORS_BELOW and at.y > INDOOR_FLOOR + STAIR_RISE:
		return "stairs"
	if area != null and area.has_method("surface_at"):
		var own := String(area.call("surface_at", self, at))
		if own != "":
			return own
	if at.y < INDOORS_BELOW:
		return "wood"
	var v = get_meta("village") if has_meta("village") else null
	if v is AshfordVillage:
		return "dirt" if (v as AshfordVillage).path_at(at.x, at.z) > PATH_FROM else "grass"
	return "stone"


## A foot has come down at `at` on `surface` (Figure3D, after its sound):
## the area may answer with something to see (Ashford: a puddle's splash).
func stepped_at(at: Vector3, surface: String) -> void:
	if area != null and area.has_method("stepped_at"):
		area.call("stepped_at", self, at, surface)


## What this place sounds like now, under its music (12 November: Ambience
## asks, a few times a second): a bed's name (assets/sfx/amb_<name>), or ""
## for silence. The area decides (a static ambience_at(w, at), `at` the spot
## of ground the camera is looking at); a world that isn't showing, is
## behind the title screen, or is under a black screen, is silent.
func ambience() -> String:
	if attract or held or cam == null or not is_inside_tree() or not is_visible_in_tree() or process_mode == Node.PROCESS_MODE_DISABLED:
		return ""
	# (nor while the screen is black: a place comes in with its picture, and
	# goes with it, at a scene's first frame as at a fade)
	if has_meta("cine_overlay") and is_instance_valid(get_meta("cine_overlay")) and (get_meta("cine_overlay") as CineOverlay).is_black():
		return ""
	if area != null and area.has_method("ambience_at"):
		return String(area.call("ambience_at", self, cam_ground()))
	return ""


## The spot of ground the camera is looking at: the place on screen, whoever
## is standing where (a film's camera can be a street away from the player).
func cam_ground() -> Vector3:
	var from := cam.global_position
	var fwd := -cam.global_basis.z
	var floor_y := INDOOR_FLOOR if from.y < INDOORS_BELOW else (player.global_position.y if player != null else 0.0)
	if fwd.y < -0.05:
		var t := (floor_y - from.y) / fwd.y
		if t > 0.0 and t < 200.0:
			return from + fwd * t
	return from


func _ready() -> void:
	add_to_group(Ambience.GROUP)
	VoiceLines.warm()
	if area == null:
		setup(Game.area, Game.spawn)
	if ahead:
		return   # prepare() builds it, a piece a frame
	_build(false)


## Builds the area a piece a frame, under whatever is showing, and holds its
## story until release(). The HUD and the overlays stay hidden meanwhile (they
## sit above the title screen), and once its shaders have had a few frames to
## compile it stops drawing and processing altogether.
func prepare() -> void:
	held = true
	busy = true
	Cine.overlay(self)   # (made now, so a fade before release() finds it black)
	# (16 December: what's being made named in the speed log's catches)
	var what := "making " + area_id
	PerfLog.busy(what + ": building")
	await _build(true)
	prepared = true
	for i in 2:
		await get_tree().process_frame
	if held and area.has_method("warm"):
		PerfLog.busy(what + ": drawn once")
		await area.warm(self)   # the area's own first scene, shown to the camera
	for i in 3:
		await get_tree().process_frame
	PerfLog.busy("")
	if not held:
		return
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED


## Lets a prepared world go: it draws, runs, plays its music and starts.
func release() -> void:
	if not held:
		return
	held = false
	visible = true
	process_mode = Node.PROCESS_MODE_INHERIT
	for l in _held_layers:
		if is_instance_valid(l):
			(l as CanvasLayer).visible = true
	_held_layers.clear()
	# (an area can start in silence: Ashford's opening dream has Morrowen's
	# voice alone over it, and the music comes in after)
	if not (area.has_method("quiet_start") and area.quiet_start()):
		resume_music()
	released.emit()


func _build(spread: bool) -> void:
	_build_environment()
	if spread:
		await get_tree().process_frame
		await area.build(self)
	else:
		area.build(self)
	_grade_place()
	_spawn_player(area.SPAWNS.get(Game.spawn, area.SPAWNS.values()[0]))
	for def in area.npcs():
		if spread:
			await get_tree().process_frame
			PerfLog.busy("making %s: %s" % [area_id, String(def.get("id", "someone"))])
		_spawn_npc(def)
	SigilShards.place(self)   # Sigilfall shards to pick up (after the Prologue)
	_build_camera()
	# a story film picking up where it was starts on black, not on the world
	if not attract and area.get_script_constant_map().has("RESUMES") and area.starts_black():
		Cine.overlay(self).black(true)
	if attract:
		var ca := cam.attributes as CameraAttributesPractical
		ca.dof_blur_far_distance = 52.0
		ca.dof_blur_far_transition = 30.0
		ca.dof_blur_near_enabled = false
		player.visible = false
		player.process_mode = Node.PROCESS_MODE_DISABLED
		return
	hud = WorldHUD.new()
	add_child(hud)
	hud.dialogue.spoken.connect(_on_spoken)
	hud.tapped.connect(_on_tap)
	hud.zoom_by.connect(zoom_by)
	hud.talk_pressed.connect(func() -> void:
		if _near != null and not busy:
			_talk(_near))
	hud.menu_action.connect(_on_menu)
	# (3 December) the Prologue's cutscenes in the 3D can be held to skip
	# once the Prologue's been finished once (scripts/world/cine_skip.gd)
	if area_id in ["ashford", "thornwood"]:
		var cs = load("res://scripts/world/cine_skip.gd").new()
		cs.name = "CineSkip"
		add_child(cs.setup(self))
	# (28 December: whoever the story has here stands where it has them before the
	# picture comes up. A saved game picked up in Solhaven's square faded in on
	# Aldric, Hale and the gate warden, chapters early, and they were gone in a blink)
	if area.get_script_method_list().any(func(m: Dictionary) -> bool: return m.name == "people"):
		area.people(self)
	if not attract and area.get_script_method_list().any(func(m: Dictionary) -> bool: return m.name == "before_seen"):
		area.before_seen(self)
	_refresh_markers()
	if spread:
		# nothing of it shows over the title screen or the movie until it's let go
		for c in get_children():
			if c is CanvasLayer and (c as CanvasLayer).visible:
				(c as CanvasLayer).visible = false
				_held_layers.append(c)
		_arrive()
	else:
		_arrive.call_deferred()


func _arrive() -> void:
	if held:
		await released
		if not is_inside_tree():
			return
	var key := "arrived_" + area_id
	if not Game.flag(key) and area.get_script_constant_map().has("INTRO"):
		area.intro_frame(self)   # start the camera on the intro's first shot before the fade
	if not Game.flag(key):
		# the arrival film has the player from the first frame: no walking
		# off (or buttons) while it fades in
		busy = true
		hud.set_controls_visible(false)
	await hud.fade(0.0, 0.6)
	# no place-name card over a story film picking up part-way
	if not (area.get_script_constant_map().has("RESUMES") and area.starts_black()):
		hud.show_area_title(area.NAME, area.subtitle() if area.get_script_method_list().any(func(m: Dictionary) -> bool: return m.name == "subtitle") else area.SUBTITLE)
	if not Game.flag(key):
		Game.set_flag(key)
		busy = true
		hud.set_controls_visible(false)
		if area.get_script_constant_map().has("INTRO"):
			await area.intro(self)   # the area's own opening shot (Ashford's flight over the festival)
		else:
			await get_tree().create_timer(1.2, false).timeout
		await run_steps(area.arrival(), null)
		hud.dialogue.close()
		hud.set_controls_visible(true)
		busy = false
	if area.get_script_constant_map().has("RESUMES"):
		await area.resume(self)   # a story film the game was closed in the middle of
		if not is_inside_tree():
			return
	hud.set_objective(_fmt(String(Game.flag("objective", ""))))
	_show_first_steps()


## Bram teaches walking and talking in his own words (Spoken Script, P1). These
## two standing hints are only a fallback: they appear if a new player has done
## nothing for a while after his lesson, and go once each step is done.
func _show_first_steps() -> void:
	if attract or Game.settings.get("first_steps", 0) >= 2:
		return
	var step := int(Game.settings.get("first_steps", 0))
	await get_tree().create_timer(9.0, false).timeout
	if not is_inside_tree() or int(Game.settings.get("first_steps", 0)) != step:
		return
	if step == 0:
		hud.show_hint("Tap the ground where you want to walk.")
	else:
		hud.show_hint("Walk up to someone and tap the Talk button to speak to them.")


func _first_step_done(step: int) -> void:
	if int(Game.settings.get("first_steps", 0)) != step:
		return
	Game.settings["first_steps"] = step + 1
	Game.save_settings()
	hud.show_hint("")
	if step == 0:
		await get_tree().create_timer(2.5, false).timeout
		while busy and is_inside_tree():   # mid-conversation: wait for it to end
			await get_tree().create_timer(0.5, false).timeout
		if is_inside_tree():
			_show_first_steps()


# ============================================================ building ===

func _build_environment() -> void:
	# Gary's models' normal and roughness maps, on before anything is built
	# from them (only the few Solhaven sets out, there)
	LevelKit.dress_models(LevelKit.MAPPED_SOLHAVEN if area_id == "solhaven" else LevelKit.MAPPED)
	if area.get_script_constant_map().has("CUSTOM_ENV"):
		return
	var e: Dictionary = area.ENV
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(e.sky_top)
	sm.sky_horizon_color = Color(e.sky_horizon)
	sm.ground_horizon_color = Color(e.ground_horizon)
	sm.ground_bottom_color = Color(e.ground_horizon).darkened(0.4)
	sm.sky_curve = 0.12
	sm.sun_angle_max = 20.0
	sm.sky_energy_multiplier = 1.1
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = float(e.ambient)
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.0
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.06
	env.glow_hdr_threshold = 1.1
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.ssao_enabled = true
	env.ssao_radius = 1.2
	env.ssao_intensity = 1.6
	env.fog_enabled = true
	env.fog_light_color = Color(e.fog)
	env.fog_density = float(e.fog_density)
	env.fog_aerial_perspective = 0.35
	env.fog_sky_affect = 0.25
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.18
	env.adjustment_contrast = 1.08
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = e.sun_angle
	sun.light_color = Color(e.sun_color)
	sun.light_energy = float(e.sun_energy)
	sun.shadow_enabled = true
	sun.shadow_blur = 1.5
	sun.light_angular_distance = 0.8
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 55.0
	add_child(sun)


## Solhaven's colour grade (white-gold, AshfordVillage.GRADES): its set
## builds its own light, so the grade is laid on it here, after it's built.
## Ashford and the Thornwood grade themselves by the time of day.
func _grade_place() -> void:
	if area_id != "solhaven" or not AshfordVillage.grading:
		return
	for we: WorldEnvironment in find_children("*", "WorldEnvironment", true, false):
		var e := we.environment
		if e != null and e.adjustment_color_correction == null:
			e.adjustment_enabled = true
			e.adjustment_color_correction = AshfordVillage.grade_texture("solhaven")


func _spawn_player(pos: Vector3) -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.6
	cs.shape = cap
	cs.position.y = 0.8
	player.add_child(cs)
	player.position = pos
	add_child(player)
	player_doll = Figure3D.make("player")
	player.add_child(player_doll)
	player_doll.facing_back = true


func _spawn_npc(def: Dictionary) -> void:
	var body := StaticBody3D.new()
	body.name = "NPC_" + def.id
	body.set_meta("npc", def.id)
	var cs := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.45
	cyl.height = 1.9
	cs.shape = cyl
	cs.position.y = 0.95
	body.add_child(cs)
	body.position = def.pos
	add_child(body)
	var doll := Figure3D.make(def.look, String(def.get("id", "")))
	body.add_child(doll)
	npcs.append({"def": def, "body": body, "doll": doll})


func _build_camera() -> void:
	cam = Camera3D.new()
	cam.fov = CAM_FOV
	cam.near = 0.3
	cam.far = 220.0
	var attrs := CameraAttributesPractical.new()
	attrs.dof_blur_far_enabled = true
	attrs.dof_blur_far_distance = CAM_OFFSET.length() + 9.0
	attrs.dof_blur_far_transition = 16.0
	attrs.dof_blur_near_enabled = true
	attrs.dof_blur_near_distance = CAM_OFFSET.length() - 8.0
	attrs.dof_blur_near_transition = 5.0
	attrs.dof_blur_amount = 0.06
	if Gfx.level() < 2:
		# depth-of-field blur is one of the dearest effects on a phone
		attrs.dof_blur_far_enabled = false
		attrs.dof_blur_near_enabled = false
	cam.attributes = attrs
	add_child(cam)
	_focus = _cam_focus_target()
	_zoom = zoom_setting()
	_place_camera()
	cam.make_current()


func _cam_focus_target() -> Vector3:
	var p := player.global_position
	var b: Rect2 = area.BOUNDS
	var lim: float = area.CAMERA_X_LIMIT
	# an area can let the camera follow further in places (Ashford's lane to
	# the mill, 29 October: the camera stopped at the green's edge and the
	# player walked off the screen and behind a cottage going up it)
	if area.get_script_constant_map().has("CAMERA_REACH"):
		for r in area.CAMERA_REACH:
			var rect: Rect2 = r.rect
			if rect.has_point(Vector2(p.x, p.z)):
				lim = maxf(lim, absf(p.x))
				b = b.merge(Rect2(rect.position - Vector2(0, 5.0), rect.size + Vector2(0, 9.0)))
	# (18 December: where the player walks on the area's height() the camera
	# looks at him there, not at nought: up the Thornwood's thorn road, four
	# metres up the rise, the low camera stood under the ground)
	return Vector3(clampf(p.x, -lim, lim), p.y if _follows_ground else 0.0,
		clampf(p.z, b.position.y + 5.0, b.end.y - 4.0))


## The camera's place behind the player at the zoom the player chose, before
## anything in the way is allowed for (turned by _cam_yaw).
func _cam_offset(z: float = -1.0) -> Vector3:
	return CAM_LOOK + Basis(Vector3.UP, _cam_yaw) * ((_cam_off - CAM_LOOK) / (z if z > 0.0 else zoom_setting()))


## How far the follow camera is turned from looking north (radians), eased
## towards what the area wants where the player is (CAMERA_REACH's `yaw`: up
## Ashford's lane to the mill it turns to look along the lane, between the
## cottages, rather than across their roofs). Walking with the pad or the
## keys turns with it, so up is always into the screen.
var _cam_yaw := 0.0
## Where the follow camera stands from the player before its turn and the
## zoom, eased towards what the area wants where the player is (CAMERA_REACH's
## `offset`: up the Thornwood's thorn road it comes down under the boughs,
## behind them; from the usual eight metres up the picture was leaves).
var _cam_off := CAM_OFFSET


## The area's CAMERA_REACH entry the player is in, or {}.
func _cam_reach_here() -> Dictionary:
	if area == null or player == null or not area.get_script_constant_map().has("CAMERA_REACH"):
		return {}
	var p := player.global_position
	for r in area.CAMERA_REACH:
		if (r.rect as Rect2).has_point(Vector2(p.x, p.z)):
			return r
	return {}


func _cam_yaw_target() -> float:
	return float(_cam_reach_here().get("yaw", 0.0))


func _cam_off_target() -> Vector3:
	return _cam_reach_here().get("offset", CAM_OFFSET)


## Puts the camera behind the player, at the zoom eased so far, and in front of
## any wall, roof or tree it would otherwise end up inside. `delta` < 0 snaps.
func _place_camera(delta: float = -1.0) -> void:
	var look := _focus + CAM_LOOK
	var want := _focus + _cam_offset(_zoom)
	var clear := _clear_way(look, want)
	if delta < 0.0 or clear < _cam_clear:
		_cam_clear = clear   # in front of a wall at once...
	else:
		_cam_clear = lerpf(_cam_clear, clear, minf(1.0, delta * 2.5))   # ...and out again gently
	cam.global_position = look.lerp(want, _cam_clear)
	cam.look_at(look, Vector3.UP)
	var ca := cam.attributes as CameraAttributesPractical
	if ca != null and ca.dof_blur_far_enabled:
		var d := cam.global_position.distance_to(look)
		ca.dof_blur_far_distance = d + 9.0
		ca.dof_blur_near_distance = maxf(0.5, d - 8.0)


## Houses that go thin when they're between the camera and the player (group
## "see_past": see_past_house). The camera looks down from the south, so walking
## behind the cottages on the green's south side, or the one by the mill lane, he
## couldn't be seen at all. (28 December, the bot's "hidden" check.)
## They're thinned by a dither in their own material and not by `transparency`,
## which the Compatibility renderer hasn't got (it's what the tests draw with,
## and the web would); on from the start, so nothing's compiled as he walks.
const PAST_LEFT := 0.3       # how much of a house in the way is still drawn
const PAST_EASE := 4.0       # a second
# (his head, either side of his chest, his knees: straight down the middle alone, the
# line went through the crack between the Golden Gate's shut doors)
const SEEN_BY: Array[Vector2] = [Vector2(0, 1.55), Vector2(-0.18, 1.1), Vector2(0.18, 1.1), Vector2(0, 0.4)]
static var PAST_TWINS := {}   # a house's own material -> the one drawn in its place (AshfordVillage takes its own out)
static var _past_tris := {}  # a mesh -> its triangles (11 ms each, once: as the place is made)
var _past_wait := 0.0


## `root` (all of it together: its windows and door don't hang there without it)
## is to go thin when the player's behind it.
static func see_past_house(root: Node) -> void:
	for n in [root] + root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi == null or mi.mesh == null or mi.is_in_group("see_past"):
			continue
		var mats: Array = []
		var over := mi.material_override   # (one paint over the lot, which beats a surface's own)
		for k in (1 if over != null else mi.mesh.get_surface_count()):
			var was := over if over != null else mi.get_active_material(k)
			if was is BaseMaterial3D:
				var m := was.duplicate() as BaseMaterial3D
				m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_OBJECT_DITHER
				m.distance_fade_min_distance = -2.0
				m.distance_fade_max_distance = -1.0
				if over != null:
					mi.material_override = m
				else:
					mi.set_surface_override_material(k, m)
				mats.append(m)
				# (29 December: whoever keeps hold of the one it was made from,
				# to dim a cottage's windows by day, is told this one's drawn now.
				# Since the 28th they'd stood lit all day)
				PAST_TWINS[was] = m
		mi.set_meta("past_mats", mats)
		mi.set_meta("past_whole", root.get_instance_id())
		mi.set_meta("past_left", 1.0)
		mi.add_to_group("see_past")
		if not _past_tris.has(mi.mesh) and mi.get_aabb().get_longest_axis_size() >= 0.5:
			_past_tris[mi.mesh] = mi.mesh.generate_triangle_mesh()


func _see_past(delta: float) -> void:
	var houses := get_tree().get_nodes_in_group("see_past")
	if houses.is_empty():
		return
	var solid := cine or attract   # (a scene's cut: solid at once)
	_past_wait -= delta
	if _past_wait <= 0.0 and not solid:
		_past_wait = 0.12
		var from := cam.global_position
		var foot := player.global_position
		var across := cam.global_basis.x
		var whole := {}
		for h in houses:
			var mi := h as MeshInstance3D
			var id: int = mi.get_meta("past_whole", 0)
			if whole.has(id) or not _past_tris.has(mi.mesh):
				continue
			if mi.global_position.distance_squared_to(foot) < 900.0 and mi.is_visible_in_tree():
				var inv := mi.global_transform.affine_inverse()
				var a := inv * from
				for at: Vector2 in SEEN_BY:
					var b := inv * (foot + Vector3(0, at.y, 0) + across * at.x)
					if mi.get_aabb().intersects_segment(a, b) != null and not (_past_tris[mi.mesh] as TriangleMesh).intersect_segment(a, b).is_empty():
						whole[id] = true
						break
		for h in houses:
			(h as Node).set_meta("past", whole.has((h as Node).get_meta("past_whole", 0)))
	for h in houses:
		var mi := h as MeshInstance3D
		if solid:
			mi.set_meta("past", false)
		var want := PAST_LEFT if mi.get_meta("past", false) else 1.0
		var left: float = mi.get_meta("past_left", 1.0)
		if left == 1.0 and want == 1.0:
			continue
		left = 1.0 if solid else move_toward(left, want, delta * PAST_EASE * (1.0 - PAST_LEFT))
		mi.set_meta("past_left", left)
		# (the material fades by how far off the house is: so its near and far
		# ends are put either side of where it is now, `left` of the way along)
		var lo := -2.0
		if left < 1.0:
			var t := 0.5 - sin(asin(1.0 - 2.0 * left) / 3.0)   # smoothstep, turned round
			lo = cam.global_position.distance_to(mi.global_position) - t * 100.0
		for m: BaseMaterial3D in mi.get_meta("past_mats", []):
			m.distance_fade_min_distance = lo
			m.distance_fade_max_distance = lo + (100.0 if left < 1.0 else 1.0)


# ================================================================ zoom ===

## The zoom the player has chosen (1 is the usual view, higher is closer).
static func zoom_setting() -> float:
	return clampf(float(Game.settings.get("cam_zoom", 1.0)), ZOOM_MIN, ZOOM_MAX)


## Moves the camera's distance by `factor` (under 1 comes closer), within the
## limits. Not while a film has the camera, or the player isn't free to walk.
func zoom_by(factor: float) -> void:
	if attract or cine or busy or factor <= 0.0 or (hud != null and hud.menu_open()):
		return
	var z := clampf(zoom_setting() / factor, ZOOM_MIN, ZOOM_MAX)
	if absf(z - zoom_setting()) < 0.0001:
		return
	Game.settings["cam_zoom"] = z
	_zoom_save = 0.8


## The + / - keys and the right stick: a press zooms a little, holding keeps going.
func _zoom_input(delta: float) -> void:
	if _zoom_save > 0.0:
		_zoom_save -= delta
		if _zoom_save <= 0.0:
			Game.save_settings()
	if cine or busy or hud.menu_open():
		_zoom_hold = 0.0
		return
	var v := Input.get_axis("zoom_in", "zoom_out")
	if absf(v) < 0.2 and _zoom_hold > 0.0:
		v = _zoom_dir
	_zoom_hold = maxf(0.0, _zoom_hold - delta)
	if absf(v) >= 0.2:
		zoom_by(exp(v * ZOOM_RATE * delta))


## How far along the line from `look` out to `want` (0 to 1) the camera can
## sit without being inside a building, a roof or a tree, judged by the boxes
## round their meshes. Only the camera's own spot has to be clear: the view
## past a roof to the player is as it always was.
func _clear_way(look: Vector3, want: Vector3) -> float:
	var seg := want - look
	var length := seg.length()
	if length < 0.01:
		return 1.0
	var boxes := []   # [inverse transform, grown local box]
	for id in RenderingServer.instances_cull_ray(look, want, get_world_3d().scenario):
		var mi := instance_from_id(id) as MeshInstance3D
		if mi == null or not _blocks_camera(mi):
			continue
		var inv := mi.global_transform.affine_inverse()
		var sc := mi.global_transform.basis.get_scale()
		var g := Vector3(CAM_CLEARANCE / maxf(sc.x, 0.001), CAM_CLEARANCE / maxf(sc.y, 0.001), CAM_CLEARANCE / maxf(sc.z, 0.001))
		var box := mi.get_aabb()
		box = AABB(box.position - g, box.size + g * 2.0)
		if box.has_point(inv * look):
			continue   # standing under its eaves or its branches: it can't be helped
		boxes.append([inv, box])
	var k := 1.0
	for i in 4:   # move in front of the box the camera is in, then check again
		var p := look + seg * k
		var moved := false
		for b in boxes:
			var inv: Transform3D = b[0]
			var box: AABB = b[1]
			if not box.has_point(inv * p):
				continue
			var hit = box.intersects_segment(inv * look, inv * p)
			var t := 0.0
			if hit is Vector3:
				t = (inv.affine_inverse() * (hit as Vector3)).distance_to(look) / length
			k = minf(k, maxf(0.0, t - 0.02))
			moved = true
		if not moved:
			break
	return k


## Something the camera mustn't end up inside: a big, solid, shadow-casting
## mesh that isn't a person.
func _blocks_camera(mi: MeshInstance3D) -> bool:
	if not mi.is_visible_in_tree() or mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
		return false
	var ab := mi.global_transform * mi.get_aabb()
	if ab.size.y < 1.0 or ab.end.y < 1.5 or ab.size.x > 80.0 or ab.size.z > 80.0:
		return false   # the ground, paths, low props, the sky
	var n: Node = mi.get_parent()
	for i in 10:
		if n == null or n == self:
			break
		if n is PaperDoll or n is CharacterBody3D:
			return false   # the player, the villagers and anyone a film brings on
		n = n.get_parent()
	return true


# ============================================================ movement ===

## Whether his legs are going because the player's driving him (`cine`).
var _jogging := false


## Moves the player once a frame, in step with the camera. (It used to run at
## the physics rate, 60 a second, while the camera ran every frame: on a phone
## drawing 120 frames a second, or dropping frames, the player hopped while the
## camera glided, which looked like the game straining to catch up.)
func _move(delta: float) -> void:
	var dir := Vector3.ZERO
	if not busy and not hud.menu_open():
		var v := hud.pad.vector
		var k := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		if k.length() > v.length():
			v = k
		if v.length() > 0.15:
			_move_target = null
			_talk_target = null
			dir = Basis(Vector3.UP, _cam_yaw) * Vector3(v.x, 0, v.y)
			if dir.length() > 1.0:
				dir = dir.normalized()
		elif _move_target != null:
			var to: Vector3 = _move_target - player.global_position
			to.y = 0
			var stop := 1.6 if _talk_target != null else 0.12
			if to.length() <= stop:
				_move_target = null
				if _talk_target != null:
					var t = _talk_target
					_talk_target = null
					_talk(t)
			else:
				dir = to.normalized()
				# (18 December) a way the place wants walked to it (the
				# Thornwood's morning: by the bank and the road's foot, not
				# straight through the wood): where to head for now
				if move_guide.is_valid() and _talk_target == null:
					var step: Vector3 = move_guide.call(player.global_position, _move_target as Vector3) - player.global_position
					step.y = 0.0
					if step.length() > 0.05:
						dir = step.normalized()
	var target_vel := dir * SPEED * pace
	player.velocity.x = lerpf(player.velocity.x, target_vel.x, minf(1.0, delta * 14.0))
	player.velocity.z = lerpf(player.velocity.z, target_vel.z, minf(1.0, delta * 14.0))
	player.velocity.y = 0.0
	# (27 December: on a slow frame he stepped right over the place he was sent
	# to, turned round, stepped over it again, and spun there. The last step is
	# only as long as what's left.)
	if _move_target != null and dir.length() > 0.1 and _talk_target == null and not move_guide.is_valid():
		var left := Vector2(_move_target.x - player.global_position.x, _move_target.z - player.global_position.z)
		var step_v := Vector2(player.velocity.x, player.velocity.z)
		if delta > 0.0 and step_v.length() * delta > left.length():
			player.velocity.x = left.x / delta
			player.velocity.z = left.y / delta
	# the body moves itself only while the player is driving it: when the
	# story has them (busy: a staged walk, or a room walk that sets the body's
	# position straight, AshfordP1.walk_room), move_and_slide would only push
	# the body out of whatever it overlaps, and a companion's standing body
	# (Bram's, following a step behind in the taproom) dragged the player
	# back a step every frame at the table, so the crate never reached the
	# door (23 October)
	var was := player.global_position
	if not busy:
		player.move_and_slide()
		_keep_in(was)
		# (17 December, the evening review's G2: the Thornwood's ground has no
		# collider, and the player walking the thorn road himself kept the
		# height he started at: 0.85 m into the rise by the prints. A set that
		# says so keeps the player's feet on its ground, as Cine.path does)
		if _follows_ground:
			var g := Cine.ground(self, player.global_position)
			if absf(player.global_position.y - g) < 3.0:
				player.global_position.y = g
	var covering := Vector2(player.velocity.x, player.velocity.z).length()
	var moving := covering > 0.4
	# (someone walking into him moves him on a little, and he slid there stood
	# still: his feet go with him. 28 December)
	if not busy and delta > 0.0 and covering < 0.12:
		covering = minf(Vector2(player.global_position.x - was.x, player.global_position.z - was.z).length() / delta, 1.4)
	if not cine and not staged_walk:   # a cutscene walks the player itself, and so does a staged walk
		# (his legs go for as long as he does: held up along a wall he went on at
		# a third of a metre a second stood still, sliding. 28 December)
		var stepping := covering > (0.12 if dir.length() > 0.1 else 0.4)
		player_doll.walking = stepping
		_jogging = stepping
		if player_doll is Figure3D:
			# the player covers ground at a jog: match the feet to it (at a
			# walk where the place asks for one: `pace`, or where he can't)
			(player_doll as Figure3D).gait = "run" if pace > 0.6 and covering > 1.4 else "walk"
			(player_doll as Figure3D).pace = covering
	if dir.length() > 0.1:
		player_doll.face(dir, cam)
	# give up on a tap target we can't reach
	if _move_target != null and not moving:
		_stuck_time += delta
		if _stuck_time > 0.6:
			_move_target = null
			# (18 December: someone across a counter, Tam behind his stall, is
			# talked to from as near as the player can get, within TALK_RANGE)
			var t = _talk_target
			_talk_target = null
			if t != null and (t.body as Node3D).global_position.distance_to(player.global_position) <= TALK_RANGE:
				_talk(t)
	else:
		_stuck_time = 0.0
	_update_near()


## The furthest up a bank the player can go where the set's ground rises (m).
const BANK := 0.3


## Holds the player to the place he can walk in (the area's BOUNDS: only a tap
## was held to it), and off the banks round it, which nothing else can stop him
## at: the playtest bot walked him forty metres east of Ashford's green, through
## the hill (28 December). Where the ground starts to rise his feet are on it.
## Anywhere the story has put him outside it he's left alone.
func _keep_in(was: Vector3) -> void:
	var p := player.global_position
	if absf(was.y) > 3.0 and not Cine._on_terrain(self, player):
		return   # (in a room under the set)
	var b: Rect2 = area.BOUNDS
	if b.has_point(Vector2(was.x, was.z)):
		p.x = clampf(p.x, b.position.x, b.end.x - 0.01)
		p.z = clampf(p.z, b.position.y, b.end.y - 0.01)
	if not _follows_ground and Cine._on_terrain(self, player):
		var up := Cine.ground(self, p)
		if up > BANK and up > Cine.ground(self, was):
			# along the bank, not up it
			var e := Vector3(Cine.ground(self, was + Vector3(0.1, 0, 0)) - Cine.ground(self, was - Vector3(0.1, 0, 0)), 0,
				Cine.ground(self, was + Vector3(0, 0, 0.1)) - Cine.ground(self, was - Vector3(0, 0, 0.1))).normalized()
			p -= e * maxf(0.0, (p - was).dot(e))
			up = Cine.ground(self, p)
		if up > 0.005 and up <= BANK * 2.0:
			p.y = up
	if p != player.global_position:
		if absf(p.x - player.global_position.x) > 0.0001:
			player.velocity.x = 0.0
		if absf(p.z - player.global_position.z) > 0.0001:
			player.velocity.z = 0.0
		player.global_position = p


func _process(delta: float) -> void:
	if cam == null:
		return
	_see_past(delta)
	if attract:
		_attract_t += delta
		var a := -0.35 + sin(_attract_t * 0.06) * 0.5
		var target := Vector3(0, 3.0, -12.0)
		cam.global_position = target + Vector3(sin(a) * 30.0, 9.0 + sin(_attract_t * 0.11) * 1.5, cos(a) * 30.0)
		cam.look_at(target + Vector3(0, 2.5, 0), Vector3.UP)
		return
	if _shake_goal > 0.0:
		# a shake comes in over a few frames rather than all in the frame it's
		# asked for (with a strike's burst and flash in the same frame it read
		# as a hitch on a phone), then dies away
		_shake = move_toward(_shake, _shake_goal, delta * 6.0)
		if _shake >= _shake_goal - 0.001:
			_shake_goal = 0.0
	elif _shake > 0.0:
		_shake = maxf(0.0, _shake - delta)
	if _shake > 0.0 or cam.h_offset != 0.0 or cam.v_offset != 0.0:
		cam.h_offset = randf_range(-1, 1) * _shake * 0.25
		cam.v_offset = randf_range(-1, 1) * _shake * 0.25
	_move(delta)   # (the title screen's drifting camera returned above)
	_zoom_input(delta)
	if cine:
		_was_cine = true
		_back_secs = 0.0
		return   # a film has the camera; the player's zoom waits for it to end
	if _was_cine:
		# (18 December: a film that lets go without gliding home, AshfordP1.use's
		# walks, left the camera's turn and its focus where they were before
		# the film, and it swung round to the player over two seconds: on the
		# Thornwood's bank, half the way round from the river side. Now a
		# clean cut to behind the player.)
		_was_cine = false
		_cam_yaw = _cam_yaw_target()
		_cam_off = _cam_off_target()
		_focus = _cam_focus_target()
		_place_camera()
		_glide_back(delta)
		return
	_focus = _focus.lerp(_cam_focus_target(), minf(1.0, delta * 5.0))
	_zoom = lerpf(_zoom, zoom_setting(), minf(1.0, delta * 8.0))
	_cam_yaw = lerp_angle(_cam_yaw, _cam_yaw_target(), minf(1.0, delta * 1.6))
	_cam_off = _cam_off.lerp(_cam_off_target(), minf(1.0, delta * 2.6))   # (down under the boughs before the thorns close in)
	_place_camera(delta)
	_glide_back(delta)


func _on_tap(pos: Vector2) -> void:
	if busy:
		return
	var from := cam.project_ray_origin(pos)
	var dir := cam.project_ray_normal(pos)
	var q := PhysicsRayQueryParameters3D.create(from, from + dir * 200.0)
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty() and hit.collider is Node and (hit.collider as Node).has_meta("npc"):
		var n = _npc_by_id((hit.collider as Node).get_meta("npc"))
		if n != null and not n.def.get("muted", false):
			if player.global_position.distance_to(n.body.global_position) <= TALK_RANGE:
				_talk(n)
			else:
				_move_target = n.body.global_position
				_talk_target = n
			return
	# otherwise walk to where the ray meets the ground
	if absf(dir.y) > 0.001:
		var t := -from.y / dir.y
		if t > 0:
			var p := from + dir * t
			var b: Rect2 = area.BOUNDS
			p.x = clampf(p.x, b.position.x + 0.4, b.end.x - 0.4)
			p.z = clampf(p.z, b.position.y + 0.4, b.end.y - 0.4)
			_move_target = p
			_talk_target = null
			_spawn_tap_ring(p)
			_first_step_done(0)


func _spawn_tap_ring(p: Vector3) -> void:
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.28
	tm.outer_radius = 0.36
	ring.mesh = tm
	ring.material_override = LevelKit.mat("ring_glow")
	ring.position = p + Vector3(0, 0.05, 0)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ring)
	var tw := create_tween()
	tw.tween_property(ring, "scale", Vector3(1.8, 1.0, 1.8), 0.45)
	tw.parallel().tween_property(ring, "transparency", 1.0, 0.45)
	tw.tween_callback(ring.queue_free)


func _update_near() -> void:
	var best = null
	var best_d := TALK_RANGE
	if not busy:
		for n in npcs:
			if n.def.get("muted", false):
				continue   # held back while a lesson step waits (Ashford's first steps)
			var d := player.global_position.distance_to(n.body.global_position)
			if d < best_d:
				best_d = d
				best = n
	if best != _near:
		_near = best
		if _near != null:
			hud.set_talk_target(_near.def.name, _wants_duel(_near.def))
		else:
			hud.set_talk_target("", false)
		_refresh_markers()


func _npc_by_id(id: String):
	for n in npcs:
		if n.def.id == id:
			return n
	return null


func _wants_duel(def: Dictionary) -> bool:
	var f: String = def.get("duel_flag", "")
	if f == "" or Game.flag(f):
		return false
	var need: String = def.get("duel_needs", "")
	return need == "" or bool(Game.flag(need))


## The badges over people's heads (a duel, someone to talk to). None while
## the world is busy (a conversation, a scene, a film): a nested part of a
## talk ending, or the player moved by a scene, used to put them back up in
## the middle of it (Corin's duel badge over him as he talked).
func _refresh_markers() -> void:
	var hide := busy or cine
	for n in npcs:
		var kind := ""
		if hide:
			pass
		elif _wants_duel(n.def):
			kind = "duel"
		elif n == _near:
			kind = "talk"
		n.doll.set_marker(kind)


# ========================================================== keys and pads ===

## E, Space, Enter or a pad's A talks to whoever the round button is showing,
## like tapping it. Only a fresh press counts (holding a key doesn't repeat),
## and the press that closes the last line of a talk never gets here: the
## dialogue box takes it first. Nothing happens while busy, in a cutscene or
## with the pause menu open.
func _unhandled_input(event: InputEvent) -> void:
	if attract or hud == null or busy or cine or hud.menu_open():
		return
	if event.is_action_pressed("interact") and _near != null and hud.talk_showing():
		get_viewport().set_input_as_handled()
		_talk(_near)
	for a in ["zoom_in", "zoom_out"]:
		if event.is_action_pressed(a):
			_zoom_hold = 0.2
			_zoom_dir = -1.0 if a == "zoom_in" else 1.0
			get_viewport().set_input_as_handled()


# =============================================================== talking ===

func _talk(n: Dictionary) -> void:
	if busy:
		return
	busy = true
	_first_step_done(1)
	_move_target = null
	hud.set_controls_visible(false)
	player_doll.walking = false
	n.doll.look_toward(player.global_position, cam)
	player_doll.look_toward(n.body.global_position, cam)
	n.doll.set_marker("")
	# (3 December: they greet him with a nod, if they haven't as he came up
	# to them; the first line isn't held for it, so the talk opens at once)
	if n.doll is Figure3D:
		(n.doll as Figure3D).greet(player_doll)
	if String(n.def.get("id", "")) != "":
		Game.flags["met_" + String(n.def.id)] = true
	if PlayRecord.on():
		PlayRecord.note("talk", str(n.def.get("name", n.def.get("id", ""))))
	# (29 December: filmed as a scene is, over their shoulders and close: TalkCam)
	var filmed := TalkCam.begin(self, n)
	talking_with = n
	hud.talk_begins()
	await run_steps(n.def.talk, n)
	if is_instance_valid(hud):
		hud.talk_ends()
	talking_with = null
	if filmed != null:
		filmed.end()
	# (the critic's 17: a note given during the talk, {"note": ...}, said now
	# it's over, before the player walks on)
	await notes_now()
	hud.dialogue.close()
	hud.set_controls_visible(true)
	busy = false
	_near = null
	_update_near()
	_refresh_markers()


func run_steps(steps: Array, npc) -> void:
	for st in steps:
		if not is_inside_tree():
			return
		if st.has("note"):
			# the game's own bracketed note, held till the talk or scene ends
			held_notes.append(_fmt(String(st.note)))
		elif st.has("say"):
			var who: String = st.get("who", "narrator")
			var line := _fmt(st.say)
			set_meta("line_now", line)
			if director.is_valid():
				director.call(who)
			var talker = _figure_of(who)
			# (a thought, or a word in brackets, isn't said: no talking
			# hands for it, as there's no mouth, DialogueBox.is_said)
			var said := DialogueBox.is_said(line)
			# (29 December: how it's felt, {"say": ..., "feel": "hurt"}: Figure3D.FEELS)
			var how := String(st.get("feel", TalkCam.sense(line)))
			if talker is Figure3D and said:
				(talker as Figure3D).talking = true
				(talker as Figure3D).feel(how)
			elif talker is Figure3D and how != "":
				# (1 January, Gary: "players face doesn't really seem to show emotion":
				# nearly all the hero has is thoughts, and a thought left his face as it
				# was. It's felt, if it isn't said: his face, not his mouth.)
				(talker as Figure3D).feel(how)
			# ... and whoever it's said to hears it: it shows on them too
			# ({"hears": "hurt"}: the look itself, where it isn't the usual answer)
			if said:
				_heard(who, how, st, npc)
			if st.has("during"):
				_during(String(st.during), DialogueBox.reach_secs(line, String(st.get("at", ""))))
			# a recording of the line (VoiceLines) plays with it and moves it on
			var secs := VoiceLines.play(self, who, String(st.say), String(st.get("vo", "")))
			if secs > 0.0:
				Music.under_voice(secs)   # (1 January: the music gives way to a voice)
			await hud.dialogue.say(_speaker(who), _portrait(who), line, secs)
			if secs > 0.0:
				VoiceLines.stop(self)
			if talker is Figure3D:
				(talker as Figure3D).talking = false
		elif st.has("if"):
			var ok := _check(st["if"])
			await run_steps(st.get("then", []) if ok else st.get("else", []), npc)
		elif st.has("choice"):
			# one answer to what someone's just said or asked (two ways, usually)
			if director.is_valid():
				director.call("?")
			_plate_for(npc)
			var i := await hud.dialogue.choose(st.choice)
			if i >= 0 and i < (st.choice as Array).size():
				await _player_says(_fmt(String(st.choice[i])), npc)
			var branches: Array = st.get("then", [])
			if i < branches.size():
				await run_steps(branches[i], npc)
		elif st.has("ask"):
			if director.is_valid():
				director.call("?")
			_plate_for(npc)
			await _ask(st, npc)
		elif st.has("set"):
			Game.set_flag(st.set)
		elif st.has("theme"):
			# {"theme": ["corin_evening", "river_farewell"]}: a person's own music
			# while you talk (the first track that's in the game; nothing changes
			# if none is); {"theme": "back"} brings the area's music back.
			if typeof(st.theme) == TYPE_STRING and String(st.theme) == "back":
				resume_music()
			else:
				Music.play(Array(st.theme), 2.0, true)
		elif st.has("standing"):
			# {"standing": {"tilly": 1, "solmaris": -1}, "why": "..."}
			for who in st.standing:
				Game.shift_standing(String(who), int(st.standing[who]), String(st.get("why", "")))
		elif st.has("item"):
			Game.give_item(String(st.item))
			hud.toast("Got: %s" % Items.ITEMS.get(String(st.item), {}).get("name", st.item))
		elif st.has("objective"):
			Game.set_flag("objective", String(st.objective))
			hud.set_objective(_fmt(String(st.objective)))
		elif st.has("give"):
			hud.dialogue.close()
			Game.add_card(st.give)
			await hud.show_card_reward(st.give)
		elif st.has("save"):
			Game.save_game()
		elif st.has("goto_duel"):
			await run_steps(area.call(st.goto_duel), npc)
		elif st.has("duel"):
			hud.dialogue.close()
			var won := await _duel(st.duel)
			await run_steps(st.get("win", []) if won else st.get("lose", []), npc)
		elif st.has("end_slice"):
			await _end_of_slice()
		elif st.has("scene"):
			hud.dialogue.close()
			await area.scene(st.scene, self)
		elif st.has("call"):
			# code that plays a stretch of story: {"call": callable}, called with
			# (world, npc) and awaited (Solhaven's side stories)
			await (st.call as Callable).call(self, npc)
	_refresh_markers()


## Questions or a choice with no line of theirs over them (a hub a talk
## opens with, on a second visit): the box shows who's being talked to.
func _plate_for(npc) -> void:
	if npc == null or not (npc is Dictionary) or hud == null:
		return
	var id := String((npc as Dictionary).def.get("id", ""))
	if id != "":
		hud.dialogue.plate(_speaker(id), _portrait(id))


## Things the player can ask (Gary, 20 October: one question needn't cost the
## others): {"ask": ["Why now?", "Mine? To keep?"], "then": [[...], [...]],
## "leave": "That's all."}. After each answer the questions not yet asked
## come back, with the leave line last when there is one, until the leave
## line is picked or nothing's left to ask; a single question left is offered
## on its own. A plain answer to what someone's just said or asked stays a
## "choice": picked once, and the talk moves on.
##
## A follow-up question (Master Script v7's "sub-nodes") joins the list once
## the question it follows has been asked: "follow": {0: ["Is Morne really
## as dangerous as people say?", [...steps]]} (keyed by the question's index,
## as a number or a string). It can be left unasked like any other.
## "ends": [i, ...] are questions that end the talk once answered (a second
## way on besides the leave line: Bram's "It's nearly midnight.").
## What a line does to the face of whoever it's said to: the hero's, when it's
## said to him; theirs, when he says it (Figure3D.hears).
func _heard(who: String, how: String, st: Dictionary, npc) -> void:
	var to = null
	if who == "player":
		to = npc.doll if npc is Dictionary and (npc as Dictionary).has("doll") else null
	elif who != "narrator" and who != "":
		to = player_doll
	if not (to is Figure3D) or to == _figure_of(who):
		return
	if st.has("hears"):
		(to as Figure3D).hears(String(st.hears), true)
	else:
		(to as Figure3D).hears(how)


## The hero asks, or answers: the words he's picked, said (his mouth, and how
## it's felt), for a moment before they're answered. Nothing for a choice that
## isn't speech ("(Say nothing.)").
const ASK_BEAT := 0.4
func _player_says(text: String, npc) -> void:
	if not (player_doll is Figure3D) or not DialogueBox.is_said(text) or not is_inside_tree():
		return
	var pf := player_doll as Figure3D
	var how := TalkCam.sense(text)
	pf.feel(how if how != "" else "plain")
	_heard("player", how, {}, npc)
	# (his mouth, for about as long as the words take; it runs on into the start of
	# the answer, as a question's end does)
	pf.talk_mouth(true, clampf(text.length() * 0.03, 0.45, 1.1))
	await get_tree().create_timer(ASK_BEAT, false).timeout


func _ask(st: Dictionary, npc) -> void:
	var qs: Array = (st.ask as Array).duplicate()
	var branches: Array = (st.get("then", []) as Array).duplicate()
	var follow: Dictionary = st.get("follow", {})
	var leave := String(st.get("leave", ""))
	# ("leave_until": [flag, other words]: until the flag's set, the way out is
	# the other words, not said aloud, the critic's third review, 10)
	var until: Array = st.get("leave_until", [])
	var ends: Array = st.get("ends", [])
	var left: Array = range(qs.size())   # which questions are still to ask
	while not left.is_empty() and is_inside_tree():
		var options: Array = []
		for i in left:
			options.append(_fmt(String(qs[i])))
		var lv := leave
		if until.size() == 2 and not _check(String(until[0])):
			lv = String(until[1])
		if lv != "":
			options.append(_fmt(lv))
		var k := await hud.dialogue.choose(options)
		if k >= left.size():
			return   # the leave line
		var q: int = left[k]
		await _player_says(String(options[k]), npc)
		left.remove_at(k)
		if q < branches.size():
			await run_steps(branches[q], npc)
		if q in ends:
			return   # a question that moves things on (v7's "Progress" options)
		var f = follow.get(q, follow.get(str(q), null))
		if f is Array and (f as Array).size() >= 2:
			qs.append(f[0])
			branches.append(f[1])
			# ("follow_in_place", 2 January 2027: the question an answer opens
			# takes the place in the list of the one that opened it. Added at the
			# end, at Bram's stool it sat under "It's nearly midnight.", the one
			# that ends the evening.)
			if bool(st.get("follow_in_place", false)):
				left.insert(mini(k, left.size()), qs.size() - 1)
			else:
				left.append(qs.size() - 1)
	# (3 December, the critic's 12: when the questions run out, a leave line
	# that's a promise ("say_leave") is still said: Tam's thanks lean on it)
	if leave != "" and bool(st.get("say_leave", false)) and is_inside_tree() \
			and (until.size() != 2 or _check(String(until[0]))):
		await run_steps([{"who": "player", "say": leave}], npc)


## The player's figure made again for the look chosen in the attic mirror:
## the world (and the figure in the bed) was built under the title screen,
## before there was a choice. Called behind the fade after the mirror; from
## then on every World.new() builds the chosen look by itself.
func swap_player_look() -> void:
	var want := Figure3D.model_file("player")
	if player_doll is Figure3D and (player_doll as Figure3D)._model_name == want:
		return
	var old := player_doll
	var nd := Figure3D.make("player")
	player.add_child(nd)
	nd.facing_back = old.facing_back
	if old is Figure3D and nd is Figure3D:
		(nd as Figure3D).snap_face((old as Figure3D).facing())
	old.queue_free()
	player_doll = nd


## Someone's figure made again from their look as it is now (Bram into his
## old coat, That Day: Figure3D.make), where the old one stood and facing as
## it did.
func swap_npc_look(id: String, ready_made: PaperDoll = null) -> void:
	for n in npcs:
		if String(n.def.get("id", "")) != id:
			continue
		var old = n.doll
		# (one made ahead, behind a black, and waiting hidden on their body)
		var nd: PaperDoll = ready_made if ready_made != null else Figure3D.make(String(n.def.look), id)
		if nd.get_parent() != n.body:
			if nd.get_parent() != null:
				nd.get_parent().remove_child(nd)
			(n.body as Node3D).add_child(nd)
		nd.visible = true
		if old is PaperDoll:
			nd.facing_back = (old as PaperDoll).facing_back
		if old is Figure3D and nd is Figure3D:
			(nd as Figure3D).snap_face((old as Figure3D).facing())
		if old != null and is_instance_valid(old):
			(old as Node).queue_free()
		n.doll = nd
		return


## A scene that plays while a line is up, not waited for: {"say": ...,
## "during": "<scene>", "at": "<words>"} starts it as the line types out as
## far as those words (Bram setting off while Corin talks, Tilly's card
## passing over on "You keep it").
func _during(scene_name: String, delay: float) -> void:
	if delay > 0.0:
		await get_tree().create_timer(delay, false).timeout
	if is_inside_tree():
		await area.scene(scene_name, self)


func _check(cond: String) -> bool:
	if cond.begins_with("standing:"):
		return Standing.check(cond)
	if cond.begins_with("learned:"):
		return Game.learned(cond.trim_prefix("learned:"))   # (a duel lesson, DuelTutor.lesson)
	if cond.begins_with("!"):
		return not bool(Game.flag(cond.substr(1)))
	return bool(Game.flag(cond))


## The figure of whoever is speaking, if they're standing in the world.
func _figure_of(who: String):
	if who == "player":
		return player_doll
	var n = _npc_by_id(who)
	return n.doll if n != null else null


## (18 November, Gary's yes: "Mouths: moving when anyone talks".) A line in
## the dialogue box has begun, or ended (`secs` 0): whoever's name is on it,
## if they're stood in this place, moves their mouth for as long as its
## words take to come up (Figure3D.talk_mouth), and shuts it. The name is
## the box's own ("Corin", "Corin (shouting)", the player's).
func _on_spoken(speaker: String, secs: float) -> void:
	var nm := speaker.get_slice(" (", 0).strip_edges()
	var f = null
	if nm == Game.player_name:
		f = player_doll
	else:
		for n in npcs:
			if String(n.def.get("name", "")) == nm:
				f = n.doll
				break
	if f is Figure3D and is_instance_valid(f):
		# (a line with its recording playing: the mouth by the recording,
		# VoiceLines.now; it began a moment ago, as the line came up)
		# (16 December: `secs` is the recording's length for a line with one,
		# DialogueBox.say; it was the time its words take to come up, and the
		# mouth shut that soon with most of the line still to be heard)
		var v := VoiceLines.now
		var voiced := not v.is_empty() and Time.get_ticks_msec() - int(v.get("t0", 0)) < 1500
		(f as Figure3D).talk_mouth(secs > 0.0, secs, v if voiced else {})
		spoke_last = nm


## Whose mouth was last told to move (the tests read it).
var spoke_last := ""


func _speaker(who: String) -> String:
	match who:
		"narrator":
			return ""
		"player":
			return Game.player_name
	var n = _npc_by_id(who)
	if n != null:
		return n.def.name
	# (17 December: an extra with a name of its own, Cine.spawn's: "Mr Hendry")
	if has_meta("extra_names") and (get_meta("extra_names") as Dictionary).has(who):
		return String(get_meta("extra_names")[who])
	return who.capitalize()


func _portrait(who: String) -> Texture2D:
	match who:
		"narrator":
			return null
		"player":
			return DollArt.portrait("player")
	var n = _npc_by_id(who)
	if n != null:
		# their own face when it's been rendered from their 3D model (Tam,
		# Tilly), else the face that goes with their costume
		var id := String(n.def.get("id", ""))
		if id != "" and DollArt.has_portrait(id):
			return DollArt.portrait(id)
		return DollArt.portrait(n.def.look)
	if DollArt.LOOKS.has(who):
		return DollArt.portrait(who)
	return null


func _fmt(s: String) -> String:
	s = s.replace("{name}", Game.player_name)
	if "{menu}" in s and hud != null:   # how to open the pause menu, for this device
		s = s.replace("{menu}", WorldCoach.of(hud).menu_hint())
	return s


# ================================================================= duels ===

func _duel(spec: Dictionary) -> bool:
	if spec.get("v1", false) and area.get_script_constant_map().has("PLAYER_DECK"):
		spec = area.duel_spec(spec)
	await hud.fade(1.0, 0.5)
	# (what the area would build behind the black: Ashford's mill, 17
	# December, the evening review's G3)
	if area.get_script_method_list().any(func(m: Dictionary) -> bool: return m.name == "behind_duel"):
		area.behind_duel(self)
	var won := false
	var foe := ""
	if PlayRecord.on():
		var names = spec.get("names", [])
		if names is Array and (names as Array).size() > 1:
			foe = str(names[1])
		var rule = spec.get("rule", spec.get("law", ""))
		var rs := str(rule.get("name", rule.get("id", ""))) if rule is Dictionary else str(rule)
		# (the DUEL! banner's own line, a friendly game's Life: the afternoon review's 16b)
		if String(spec.get("start_line", "")) != "":
			rs = (rs + "; " if rs != "" else "") + "DUEL! banner: " + String(spec.start_line)
		PlayRecord.note("duel", foe, str(spec.get("name", spec.get("id", ""))), {"rule": rs})
	var t0: float = PlayRecord.now()
	# (a duel is the player's: a Prologue scene being skipped stops here)
	var cs = get_node_or_null("CineSkip")
	if cs != null:
		cs.stop_for_player()
	if duel_handler.is_valid():
		won = await duel_handler.call(spec)
	else:
		won = await _simulate_duel(spec)
	PlayRecord.note("duel ends", foe, "won" if won else "lost", {"secs": snappedf(PlayRecord.now() - t0, 0.1)})
	Game.save_game()
	await hud.fade(0.0, 0.5)
	return won


func _simulate_duel(spec: Dictionary) -> bool:
	if spec.has("decks"):
		var g := DuelGame.new()
		g.setup(spec.decks, spec.names, [DuelAI.new(), DuelAI.new()], spec.get("profiles", []))
		g.start_life = int(spec.get("life", 0))
		await g.run()
		return g.winner == 0
	var game := BattleGame.new()
	var opp_profile := Game.npc_profile(spec.name, spec.get("patron", ""), spec.get("attrs", {}))
	game.setup([Game.deck, spec.deck], [Game.player_name, spec.name],
		[AIController.new(), AIController.new()], [Game.profile, opp_profile])
	await game.run()
	return game.winner == 0


func _end_of_slice() -> void:
	hud.dialogue.close()
	await hud.fade(0.85, 1.0)
	await hud.dialogue.say("", null, "[center][b]End of Chapter One: The Sun's Court.[/b][/center]\n[center]The Unsworn is tested and found worthy. Six kingdoms wait, and the Turning has a year to run.[/center]")
	await hud.dialogue.say("", null, "[center]Thank you for playing this early slice of The Covenant War.\nYou can keep exploring Solhaven and duelling.[/center]")
	hud.dialogue.close()
	await hud.fade(0.0, 1.0)


func _on_menu(action: String) -> void:
	match action:
		"save":
			if Game.save_game():
				hud.toast("Game saved")
			hud.close_menu()
		"title":
			hud.close_menu()
			Game.save_game()
			exit_to_title.emit()


# ============================================================== cutscenes ===

## Glides the camera to `pos`, looking at `look`, over `secs` seconds.
func cine_to(pos: Vector3, look: Vector3, secs: float) -> void:
	cine = true
	var token := Cine.take_camera(self)   # (a film's glide still running stops)
	var from_pos := cam.global_position
	var from_look := from_pos + (-cam.global_transform.basis.z) * 10.0
	var tw := create_tween()
	tw.tween_method(func(u: float) -> void:
		if not Cine.has_camera(self, token):
			return
		var e := u * u * (3.0 - 2.0 * u)
		cam.global_position = from_pos.lerp(pos, e)
		cam.look_at(from_look.lerp(look, e), Vector3.UP), 0.0, 1.0, maxf(secs, 0.01))
	await tw.finished


## Hands the camera back to the player.
func end_cine() -> void:
	Cine.take_camera(self)   # (no glide left over from the film fights the player's camera)
	Cine.end_light(self)
	cine = false


## Glides the camera back behind the player, at the zoom they chose, then
## hands it back.
func cine_home(secs: float = 1.0) -> void:
	_cam_yaw = _cam_yaw_target()   # (home is behind the player as the place wants it: CAMERA_REACH)
	_cam_off = _cam_off_target()
	var f := _cam_focus_target()
	var look := f + CAM_LOOK
	_zoom = zoom_setting()
	var want := f + _cam_offset(_zoom)
	_cam_clear = _clear_way(look, want)
	await cine_to(look.lerp(want, _cam_clear), look, secs)
	_focus = f
	Cine.end_light(self)
	cine = false


## The camera handed back to the player from a scene's own picture, and the walk
## his from that moment: it eases to its place behind him as he goes. (cine_home
## holds him still till it's there. 29 December, tests/controls_test: after every
## talk he couldn't walk, or speak to the next one, for most of a second.)
var _back_from := Transform3D.IDENTITY
var _back_fov := CAM_FOV
var _back_t := 0.0
var _back_secs := 0.0


func cine_hand_back(secs := 0.7) -> void:
	Cine.take_camera(self)      # (whatever was moving it stops)
	_back_from = cam.global_transform
	_back_fov = cam.fov
	_back_t = 0.0
	Cine.end_light(self)
	cine = false
	_was_cine = true
	_back_secs = secs


func _glide_back(delta: float) -> void:
	if _back_secs <= 0.0:
		return
	_back_t += delta
	var k := clampf(_back_t / _back_secs, 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)
	cam.global_transform = _back_from.interpolate_with(cam.global_transform, k)
	cam.fov = lerpf(_back_fov, CAM_FOV, k)
	if _back_t >= _back_secs:
		_back_secs = 0.0


func shake(amount: float) -> void:
	_shake_goal = maxf(_shake_goal, amount)


## A full-screen flash of `col`: in over `t_in`, out over `t_out`.
func flash(col: Color, t_in: float, t_out: float) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 15
	var r := ColorRect.new()
	r.color = Color(col, 0.0)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(r)
	add_child(layer)
	var tw := create_tween()
	tw.tween_property(r, "color:a", 0.95, t_in)
	tw.tween_property(r, "color:a", 0.0, t_out)
	await tw.finished
	layer.queue_free()


## The held notes, now the scene's over (one at a time, each waiting for a tap).
func _held_notes_out() -> void:
	if cine or held_notes.is_empty() or not is_inside_tree():
		return
	await notes_now()


## The held notes said now, whatever's running: the player's hands are about
## to be needed (a thing to tap in a scene: AshfordP1.use).
func notes_now() -> void:
	if held_notes.is_empty() or not is_inside_tree():
		return
	var notes := held_notes.duplicate()
	held_notes.clear()
	# (28 December: out in the square the player could walk off from under a note and
	# have the shop open below it. He's held while it's up; a tap puts it away.)
	var mine := not busy and not cine
	if mine:
		busy = true
	for t in notes:
		await Cine.say(self, "", String(t))
	if mine:
		busy = false

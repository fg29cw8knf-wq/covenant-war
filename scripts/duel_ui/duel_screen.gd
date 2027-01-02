class_name DuelScreen
extends Control
## The duel, v1 rules: three Totem slots a side, Life, Essence, Fate dice and
## Wards. Draws the Circle, takes the player's taps and animates everything
## the rules engine (DuelGame) reports.
##
## configure(spec) with:
##   decks: [deck id | Array of card ids] x2     names: [String] x2
##   profiles: [Lore.new_profile(...)] x2        ai: [bool, bool] (who the computer plays)
##   difficulty: 0..1                            seed: int (-1 = random)
##   speed: 1.0, 2.0, 4.0
## Emits finished("won" | "lost" | "draw" | "again" | "quit").

signal finished(result: String)
## spec.hold (6 November, the Night of the White Sky): the screen, its field
## and its models are built and warmed, and the duel waits for go() to begin
## (WhiteSky builds it behind the memory, so the cut to it is quick).
signal _go
var _held_start := false

const DESIGN := Vector2(1920, 1080)
const SLOT_SIZE := Vector2(340, 330)
const FIELD_CX := 1000.0
## Where a rule's note or a god's word floats up from: above the field,
## under the rival's hand (the effects layer's units)
const NOTE_ABOVE_Y := 205.0
## Slot centres. The rival's row is further away: closer together and smaller.
const MY_X := [610.0, 1000.0, 1390.0]
const RIVAL_X := [672.0, 1000.0, 1328.0]
const MY_PLAT_Y := 652.0
const RIVAL_PLAT_Y := 300.0
const RIVAL_DEPTH := 0.8
const HAND_Y := 812.0
const HAND_CARD := Vector2(176, 246)
const DETAIL_POS := Vector2(1598, 96)
const DETAIL_SIZE := Vector2(298, 418)
## Where Cancel and notes sit while you pick a target.
const DOCK_POS := Vector2(1560, 536)
const LOG_MAX := 200
## The colour of the drifting light in each arena.
const ARENA_MOTES := {
	"solhaven": Color(1.0, 0.9, 0.6), "emberforge": Color(1.0, 0.55, 0.25), "tidegrove": Color(0.6, 1.0, 0.85),
	"ironstone": Color(1.0, 0.8, 0.45), "veilwild": Color(0.75, 0.55, 1.0),
}

var spec: Dictionary = {}
## Tutorial coaching: spec.coach = [{"at": "start"|"call"|"essence"|"attack", "who": "Bram", "say": "..."}].
## Each line shows once, when the duel reaches that step, and stays until the next.
var _coach_box: PanelContainer
var _coach_label: Label
var _coach_who: Label
var _coached: Dictionary = {}
var _my_turns := 0
## The gated tutorial (spec.tutorial), or null. See DuelTutor. A duel with
## spec.lessons = true (Bram is about) gets one with no script, so the first
## condition, Ward or Ascension can be explained once, the same gated way.
var tutor: DuelTutor = null
var _rolloff: DuelViews.RolloffView = null   # the dice for who goes first, while they're up
var _dice_view: DuelViews.DiceView = null    # a Fate roll, while it's up
var game: DuelGame
var human: DuelHuman
var me := 0
var rival := 1
var speed := 1.0
## A Summon's video is playing over the duel now, and how many have (a film
## that directs the duel waits on it: WhiteSky).
var summon_clip_on := false
var summon_clips := 0
var sfx: Sfx

var stage: Control
var fx_layer: Control
var overlay: Control
var views := [[], []]          # [side][slot] -> TotemView
var panels := []               # [side] -> PlayerPanel
var hand_views: Array = []
var detail: DetailCard
var actions: VBoxContainer
var hint: DuelViews.HintView
var turn_label: Label
var end_btn: DuelViews.EmblemButton
var gift_btn: DuelViews.GiftButton
var ward_zones := []           # [side] -> WardZone
var phase_band: DuelViews.PhaseBand   # the turn's phases, under the rival's plate (Phase A; only built with DuelRules.phases on, else null)
var rival_hand: DuelViews.HandBacks
var _menu_anchor := Vector2(-1, -1)
var _menu_beside := 0            # 0: above the anchor; -1 / 1: to that side of it (3D field)
var _place_queued := false
var _stage_base := Vector2.ZERO
var _shake := 0.0
var _base_k := 1.0
var _zoom := 0.0
var _won_resonance := 0
var _won_shards := 0      # the Shards that win spilled (the advert doubles them too)
var _zoom_at := Vector2(1000, 476)
var _started := false
var _arena_name := "solhaven"
var arena_label: Label        # the Circle's rule, under the turn count (Phase D)
var _pinch := false
var field: DuelField3D = null    # the 3D field, when the 3D setting is on
var _herald: PaleHerald = null   # a Pale Herald watching at the Circle's edge (spec.herald_at)
var _herald2d: Sprite2D = null    # the same on the flat (2D) field
## On screens wider than 16:9 the side columns move out to the screen's edges.
var _edge := 0.0
var _left_nodes := []          # [Control, design position]
var _right_nodes := []
var _arena: Arena
var _strike := {}              # the attack in flight: {attacker, melee, to3}
var _last_hit_pos := Vector2.ZERO
var _impact3 := Vector3.ZERO     # where the last hit landed in the 3D field
var log_panel: PanelContainer
var log_text: RichTextLabel
var lab_panel: PanelContainer

var mode := "idle"             # idle, main, pick_slot, respond, busy, over
var sel_card: DuelCard = null
var sel_totem: DuelTotem = null
var sel_move := -1
var sel_tributes: Array = []   # the Totems given up for the call being placed (Phase B)
var sel_veiled := false        # the call being placed goes face down (Phase C)
var pending := ""              # call, ascend, rite, summon, move, shift, gift
var targets: Array = []        # DuelTotem | "life" | int (slot index, on pick_side)
var pick_side := 0
var reveal_rival := false
var _log_lines: Array = []
var _result := ""


func configure(p_spec: Dictionary) -> DuelScreen:
	spec = p_spec
	return self


# ================================================================== build ===

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UITheme.make()
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	speed = rate(float(spec.get("speed", Game.settings.get("duel_speed", 1.0))))
	sfx = Sfx.new()
	add_child(sfx)
	sfx.volume_db = linear_to_db(maxf(0.001, float(Game.settings.get("sfx", 0.9)))) - 8.0
	var arena_name: String = spec.get("arena", "")
	if arena_name == "":
		var decks: Array = spec.get("decks", ["emberstorm", "tidegrove"])
		arena_name = DuelArt.arena_for_deck(decks[1] if decks.size() > 1 else "")
	_arena_name = arena_name
	var use3d: bool = spec.get("field3d", Game.settings.get("duel_3d", true))
	if use3d:
		field = DuelField3D.new()
		add_child(field)
		field.day = bool(spec.get("day", false))
		field.setup(arena_name)
		if bool(spec.get("film", false)):
			# a duel filmed, not played (the Night of the White Sky, WhiteSky):
			# out in the snow under the torn sky; spec.spectral_side's Totems
			# are pale Sigil light
			field.film_mode(Gfx.level())
			field.spectral_side = int(spec.get("spectral_side", -1))
			if spec.has("film_home"):
				var fh: Array = spec.film_home
				field.cam_fov = float(fh[2]) if fh.size() > 2 else field.cam_fov
				field.set_home(fh[0], fh[1])
				field.cam_pos = fh[0]
				field.cam_look = fh[1]
		if spec.has("herald_at"):
			# the story's Pale Herald, at the Circle's edge, watching
			_herald = PaleHerald.new()
			_herald.form = "shroud"   # (v7's Herald, as everywhere in the story)
			field.world.add_child(_herald)
			_herald.position = spec.herald_at
			_herald.scale = Vector3.ONE * float(spec.get("herald_scale", 1.0))
			_herald.snap_dir(Vector3(-_herald.position.x, 0, 0.35 - _herald.position.z))
	var bg := Arena.new()
	_arena = bg
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.overlay_only = use3d
	bg.tex = null if use3d else _painting(arena_name)
	bg.mote_col = ARENA_MOTES.get(arena_name, bg.mote_col)
	add_child(bg)
	if use3d and DuelRules.cinematic and not bool(spec.get("film", false)):
		# (5 November) the stage's shade: the screen's edges darkened over the
		# field and under the HUD, so the lit Circle is the thing in the dark
		var shade := ColorRect.new()
		shade.color = Color(0, 0, 0, STAGE_SHADE)
		shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shade.material = _vignette_material()
		bg.add_child(shade)
	stage = Control.new()
	stage.size = DESIGN
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	bg.stage = stage
	if field != null:
		field.stage = stage
	_build()
	if field == null and spec.has("herald_at"):
		# (the flat field: the Herald as a pale figure at the Circle's far edge)
		var tex := DollArt.texture("herald", "front")
		_herald2d = Sprite2D.new()
		_herald2d.texture = tex
		_herald2d.centered = true
		var k := 250.0 / float(maxi(1, tex.get_height()))
		_herald2d.scale = Vector2(k, k)
		_herald2d.position = Vector2(1770, 330)
		_herald2d.modulate = Color(0.85, 0.88, 0.95, 0.5)
		stage.add_child(_herald2d)
		stage.move_child(_herald2d, 0)
	fx_layer = Control.new()
	fx_layer.size = DESIGN
	fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_layer.z_index = 50          # above the fanned hand (which uses z_index for its order)
	stage.add_child(fx_layer)
	overlay = Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.z_index = 100
	add_child(overlay)
	resized.connect(_fit)
	SafeArea.watch(self, _fit)
	if bool(spec.get("film", false)):
		# no HUD in a filmed duel: the hand, the Life, the buttons, the
		# banners and the numbers are all on the stage and the overlay
		stage.visible = false
		overlay.visible = false
		bg.visible = false
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	_start.call_deferred()


## The stage (cards, hand, Life, buttons) fits the screen's safe area, clear
## of a phone's Dynamic Island and home bar; on screens wider than 16:9 its
## side columns move out towards the edges. The arena and the 3D field fill
## the whole screen around it.
func _fit() -> void:
	var s := _safe_rect()
	var k := minf(s.size.x / DESIGN.x, s.size.y / DESIGN.y)
	_base_k = k
	stage.scale = Vector2(k, k)
	_stage_base = (s.position + (s.size - DESIGN * k) * 0.5).floor()
	stage.position = _stage_base
	_edge = maxf(0.0, (s.size.x / k - DESIGN.x) * 0.5) * 0.85
	_apply_edges()
	if field != null:
		field.fit_to_stage(_stage_base, k, size)


## The safe area in this screen's own coordinates.
func _safe_rect() -> Rect2:
	var m := SafeArea.insets()
	return Rect2(Vector2(m.x, m.y), size - Vector2(m.x + m.z, m.y + m.w))


## Pins a control to the left (or right) column so it hugs the screen edge.
func _pin(n: Control, pos: Vector2, right: bool) -> void:
	(_right_nodes if right else _left_nodes).append([n, pos])
	n.position = pos + Vector2(_edge if right else -_edge, 0)


func _apply_edges() -> void:
	for e in _left_nodes:
		e[0].position = e[1] - Vector2(_edge, 0)
	for e in _right_nodes:
		e[0].position = e[1] + Vector2(_edge, 0)
	if _arena != null:
		_arena.edge = _edge


func _detail_pos() -> Vector2:
	return DETAIL_POS + Vector2(_edge, 0)


func _process(delta: float) -> void:
	if stage == null:
		return
	if _view_save > 0.0:
		_view_save -= delta
		if _view_save <= 0.0:
			Game.save_settings()
	if field != null:
		_sync_field()
		for side in 2:
			for v in views[side]:
				v.queue_redraw()
	if _shake <= 0.0 and _zoom <= 0.0:
		if stage.position != _stage_base:
			stage.position = _stage_base
			stage.scale = Vector2(_base_k, _base_k)
		return
	_shake = move_toward(_shake, 0.0, delta * 60.0)
	_zoom = move_toward(_zoom, 0.0, delta * 0.1)
	var k := _base_k * (1.0 + _zoom)
	stage.scale = Vector2(k, k)
	var jolt := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake * _base_k
	stage.position = _stage_base - _zoom_at * _base_k * _zoom + jolt


## A quick push of the camera towards a big moment.
func punch(at: Vector2, amount: float = 0.03) -> void:
	if field != null:
		field.cam_punch(amount * 1.6)
		return
	if amount > _zoom:
		_zoom = amount
		_zoom_at = at


## Shakes the whole field (big hits, knockouts).
func shake(amount: float) -> void:
	if field != null:
		field.cam_shake(amount)
		return
	_shake = maxf(_shake, amount)


## Keeps each 2D slot view sitting on its 3D slot, and the 3D slot showing
## what the view knows (the Totem, highlights, nudges, flashes).
func _sync_field() -> void:
	if game == null:
		return
	# (8 November) the moving camera, at the duel's own pace. (11 November,
	# Gary: "don't like it keeps getting pulled back all the time": it went
	# home and stopped whenever the player had something to choose. Now it
	# keeps to their side of the Circle and goes on turning there; only a
	# lesson, which points at things on the screen, still holds it home.)
	field.roam_hold = _lesson_up()
	field.roam_near = _choosing()
	# (slower still while something is picked up and a place on the field is to be tapped)
	field.roam_still = mode == "pick_slot" or mode == "respond" or (mode == "main" and (pending != "" or sel_card != null or sel_totem != null))
	field.pace = speed
	for side in 2:
		for v in views[side]:
			field.sync(v)
			# (the plates keep the size their slot looks from where the moving camera is)
			v.depth = (1.0 if side == me else RIVAL_DEPTH) * field.depth_k(side, v.slot)
			var foot: Vector2 = field.foot_stage(side, v.slot)
			v.position = foot - Vector2(v.size.x * 0.5, v.size.y * 0.6)
			v.body_rect_3d = _body_rect(side, v.slot) if v.totem != null else Rect2()


## Where a Totem's creature is on the screen, in the stage's own pixels: from
## its feet to the top of it as the camera sees it now, as wide as most
## creatures stand, and never smaller than BODY_LEAST round its middle.
## (16 December, Gary: "Sometimes when you click on enemy to attack it goes
## back to chose move". It was a box of one size round every creature's
## middle, 180 by 220: a tall creature, or any creature with the camera
## closer in, stood a head and shoulders out of it, and a click up there
## was a click on the bare board, which changes your mind: _gui_input.)
const BODY_LEAST := Vector2(180, 220)
const BODY_WIDE := 0.8    # how wide a creature is taken to be, of its height
const BODY_OVER := 1.08   # over its head: ears, horns and flames
## (`body_clicks` false: the one box, and a click on a creature off its plate
## the bare board's, as it was: the tests' before)
static var body_clicks := true

func _body_rect(side: int, slot: int) -> Rect2:
	var mid: Vector2 = field.body_stage(side, slot)
	var least := Rect2(mid - BODY_LEAST * 0.5, BODY_LEAST)
	if not body_clicks:
		return least
	var sl = field.slots[side][slot]
	var h: float = sl.creature_h if sl.card_id != "" else 1.2
	var foot3: Vector3 = field.foot_world(side, slot)
	var foot: Vector2 = field.world_to_stage(foot3)
	var top: Vector2 = field.world_to_stage(foot3 + Vector3(0, h * BODY_OVER, 0))
	var tall := absf(foot.y - top.y)
	if tall < 1.0 or tall > 2000.0:
		return least   # (behind the camera in a close shot: the old box)
	var wide := maxf(BODY_LEAST.x, tall * BODY_WIDE)
	return least.merge(Rect2(minf(foot.x, top.x) - wide * 0.5 + absf(foot.x - top.x) * 0.5, minf(foot.y, top.y), wide, tall))


## The Totem whose creature is under a point of the stage, or null: the one
## whose middle is nearest when two stand over each other on the screen, and
## while something is being aimed, one it can be aimed at before one it can't
## (a tall creature of yours stands up the screen in front of theirs).
func _body_under(p: Vector2):
	var best = null
	var best_d := INF
	var best_aim := false
	for side in 2:
		for v in views[side]:
			if v.totem == null or v.body_rect_3d.size == Vector2.ZERO or not v.body_rect_3d.has_point(p):
				continue
			var aim: bool = pending != "" and targets.has(v.totem)
			var d: float = v.body_rect_3d.get_center().distance_to(p)
			if (aim and not best_aim) or (aim == best_aim and d < best_d):
				best_d = d
				best = v
				best_aim = aim
	return best


## "Wren's", or "Your" for a duellist called You.
func _whose(player_name: String) -> String:
	return "Your" if player_name == "You" else "%s's" % player_name


## Where a slot's view goes on the stage.
func _slot_pos(side: int, slot: int) -> Vector2:
	if side == me:
		return Vector2(MY_X[slot] - SLOT_SIZE.x * 0.5, MY_PLAT_Y - SLOT_SIZE.y * 0.6)
	return Vector2(RIVAL_X[slot] - SLOT_SIZE.x * 0.5, RIVAL_PLAT_Y - SLOT_SIZE.y * 0.6)


func _build() -> void:
	# the rival's hand, face down along the top
	rival_hand = DuelViews.HandBacks.new()
	rival_hand.position = Vector2(FIELD_CX - 300, 0)
	rival_hand.size = Vector2(600, 90)
	stage.add_child(rival_hand)
	# the Circle's slots
	for side in 2:
		views[side] = []
		for s in DuelRules.SLOTS:
			var v := DuelViews.TotemView.new()
			v.side = side
			v.slot = s
			v.size = SLOT_SIZE
			v.field3d = field != null
			v.tapped.connect(_on_slot_tapped)
			stage.add_child(v)
			views[side].append(v)
	# Ward zones and Life plates down the left
	for side in 2:
		var wz := DuelViews.WardZone.new()
		wz.size = Vector2(418, 140)
		wz.standing_tapped.connect(func(c: DuelCard) -> void:
			sfx.play("ui_select")
			_show_detail(c.id))
		stage.add_child(wz)
		ward_zones.append(wz)
	for side in 2:
		var p := DuelViews.PlayerPanel.new()
		p.size = Vector2(412, 250)
		p.tapped.connect(_on_panel_tapped)
		p.discard_tapped.connect(_on_discard_tapped)
		p.skill_tapped.connect(_on_skill_tapped)
		stage.add_child(p)
		panels.append(p)
	if DuelRules.phases:
		# (the band only exists when the turn has phases; with them off there
		# are no stages to show, and nothing below may assume it's there)
		phase_band = DuelViews.PhaseBand.new()
		phase_band.size = Vector2(400, 42)
		stage.add_child(phase_band)
	# aiming arrows while a target is being picked
	var arrows := TargetArrows.new()
	arrows.screen = self
	arrows.size = DESIGN
	stage.add_child(arrows)
	var chips := PreviewChips.new()
	chips.screen = self
	chips.size = DESIGN
	stage.add_child(chips)
	# guidance across the middle, and the turn count on the left
	hint = DuelViews.HintView.new()
	hint.position = Vector2(440, 450)
	hint.size = Vector2(1120, 54)
	stage.add_child(hint)
	turn_label = UITheme.label("", 24, UITheme.TEXT_DIM, "bold", 5)
	_pin(turn_label, Vector2(26, 456), false)
	turn_label.size = Vector2(390, 44)
	stage.add_child(turn_label)
	arena_label = UITheme.label("", 19, UITheme.TEXT_DIM, "body", 4)
	_pin(arena_label, Vector2(26, 500), false)
	arena_label.size = Vector2(390, 120)
	arena_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stage.add_child(arena_label)
	# the card being looked at (shown when something is tapped)
	detail = DetailCard.new()
	detail.position = _detail_pos()
	detail.size = DETAIL_SIZE
	detail.visible = false
	detail.tapped.connect(open_zoom)   # (29 October: tap it to read it bigger)
	stage.add_child(detail)
	# moves and card actions pop up beside what was tapped
	actions = VBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	actions.position = DOCK_POS
	stage.add_child(actions)
	# patron medallion and End Turn, bottom right
	gift_btn = DuelViews.GiftButton.new()
	_pin(gift_btn, Vector2(1546, 842), true)
	gift_btn.size = Vector2(150, 196)
	gift_btn.pressed.connect(_on_gift)
	stage.add_child(gift_btn)
	end_btn = DuelViews.EmblemButton.new()
	_pin(end_btn, Vector2(1690, 836), true)
	end_btn.size = Vector2(228, 228)
	end_btn.pressed.connect(_on_end_turn)
	stage.add_child(end_btn)
	# the battle's speed, one tap away (27 October): 1x, 2x, 4x
	speed_btn = UITheme.button(_speed_text(), false, 0)
	speed_btn.custom_minimum_size = Vector2(250, 74)
	speed_btn.size = Vector2(250, 74)
	speed_btn.add_theme_font_size_override("font_size", 24)
	_pin(speed_btn, Vector2(1578, 10), true)
	speed_btn.pressed.connect(func() -> void:
		sfx.play("ui_tap")
		var steps := [1.0, 2.0, 4.0]
		var i := 0
		for k in steps.size():
			if is_equal_approx(speed, rate(float(steps[k]))):
				i = k
		_set_speed(float(steps[(i + 1) % steps.size()])))
	stage.add_child(speed_btn)
	# the camera (8 November, Gary: "have the camera pan around the playing
	# board ... and have a button at the top if players would rather have it
	# locked like it is now"): Moving or Locked, kept in Game.settings
	if field != null and not _filmed():
		cam_btn = UITheme.button(_cam_text(), false, 0)
		cam_btn.custom_minimum_size = Vector2(250, 74)
		cam_btn.size = Vector2(250, 74)
		cam_btn.add_theme_font_size_override("font_size", 24)
		_pin(cam_btn, Vector2(1318, 10), true)
		cam_btn.pressed.connect(func() -> void:
			sfx.play("ui_tap")
			_set_camera(not DuelField3D.camera_moving()))
		stage.add_child(cam_btn)
	var menu := DuelViews.IconButton.new()
	_pin(menu, Vector2(1838, 10), true)
	menu.size = Vector2(74, 74)
	menu.pressed.connect(func() -> void:
		sfx.play("ui_menu")
		lab_panel.visible = not lab_panel.visible
		if lab_panel.visible:
			_fit_lab()
		if not lab_panel.visible:
			log_panel.visible = false)
	stage.add_child(menu)
	_build_log()
	_build_lab()


var speed_btn: Button
var cam_btn: Button


func _cam_text() -> String:
	return "Camera: Moving" if DuelField3D.camera_moving() else "Camera: Locked"


## The camera moving round the board, or locked where it always was; saved.
func _set_camera(moving: bool) -> void:
	Game.settings["duel_camera"] = "moving" if moving else "locked"
	Game.save_settings()
	if field != null and not _filmed() and game != null:
		field.set_roam(moving)
	if cam_btn != null:
		cam_btn.text = _cam_text()


## Whether the player has a choice to make on the field now (the moving
## camera keeps to their side of the Circle for it, their row the near one):
## their own turn's choosing, a slot to pick, an answer to give, or a lesson
## up.
func _choosing() -> bool:
	if _watching():
		return false
	if _lesson_up():
		return true
	return mode == "main" or mode == "pick_slot" or mode == "respond"


## A lesson from Bram's memory is on the screen (it rings and points at
## things where they stand, so the moving camera is held exactly home).
func _lesson_up() -> bool:
	return not _watching() and tutor != null and tutor.box != null and tutor.box.visible

## How fast Normal plays (2 November, Gary: "make normal mode in the card
## battle slightly faster"): the setting's 1x is this much faster than the
## duel's own time; Fast (2x) and Fastest (4x) are as they were. A test's
## autoplay (20x) passes straight through.
const NORMAL_RATE := 1.2


## The duel's rate for a Battle speed setting (1, 2 or 4).
static func rate(setting: float) -> float:
	return NORMAL_RATE if setting <= 1.0 else setting


func _speed_text() -> String:
	# (in words: the display font's 1 reads as an I)
	if speed <= NORMAL_RATE:
		return "Speed: Normal"
	if speed <= 2.0:
		return "Speed: Fast"
	return "Speed: Fastest"


func _set_speed(v: float) -> void:
	speed = rate(v)
	Game.settings["duel_speed"] = v
	Game.save_settings()
	if speed_btn != null:
		speed_btn.text = _speed_text()


func _small_button(t: String) -> Button:
	var b := UITheme.button(t, false, 170)
	b.custom_minimum_size = Vector2(172, 72)
	b.add_theme_font_size_override("font_size", 26)
	return b


func _build_log() -> void:
	log_panel = PanelContainer.new()
	log_panel.add_theme_stylebox_override("panel", UITheme.sb(Color(0.03, 0.04, 0.07, 0.96), UITheme.GOLD_DIM, 18, 2, 18))
	log_panel.position = Vector2(440, 96)
	log_panel.size = Vector2(860, 700)
	log_panel.visible = false
	stage.add_child(log_panel)
	log_text = RichTextLabel.new()
	log_text.bbcode_enabled = true
	log_text.scroll_following = true
	log_text.add_theme_font_override("normal_font", CardFace.font("body"))
	log_text.add_theme_font_size_override("normal_font_size", 24)
	log_panel.add_child(log_text)


func _build_lab() -> void:
	lab_panel = PanelContainer.new()
	lab_panel.add_theme_stylebox_override("panel", UITheme.sb(Color(0.03, 0.04, 0.07, 0.97), UITheme.GOLD_DIM, 18, 2, 24))
	_pin(lab_panel, Vector2(1330, 96), true)
	lab_panel.size = Vector2(570, 640)
	lab_panel.visible = false
	lab_panel.z_index = 45   # (25 November: drawn over the hand, whose cards are 0 to 40; under the effects, 50)
	stage.add_child(lab_panel)
	# (25 November: the Menu scrolls if it's taller than the stage, _fit_lab.
	# It had grown to some 1,150 px from 96 down an 1,080 px stage: "Restart
	# this duel" and "Leave the duel", its last two rows, were below the
	# bottom of the screen, and a story duel's rule and Law put them lower.)
	var lab_scroll := ScrollContainer.new()
	lab_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lab_panel.add_child(lab_scroll)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)   # (14 until 25 November: with this and the rows paired, an ordinary duel's Menu fits without scrolling)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lab_scroll.add_child(box)
	_lab_box = box
	box.add_child(UITheme.label("Menu", 30, UITheme.GOLD, "display_bold"))
	# the duel's own rule, and the Law it's under, to read again any time
	var rule: Array = spec.get("rule", [])
	if rule.size() >= 2:
		var rl := UITheme.label("%s: %s" % [String(rule[0]), String(rule[1])], 24, UITheme.TEXT)
		rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rl.custom_minimum_size = Vector2(500, 0)
		box.add_child(rl)
	var law := String(spec.get("law", ""))
	if law != "":
		var ll := UITheme.label("%s: %s" % [DuelLaws.law_name(law), DuelLaws.describe(law)], 24, UITheme.TEXT)
		ll.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ll.custom_minimum_size = Vector2(500, 0)
		box.add_child(ll)
	# (25 November: these two side by side, and the last two, so the Menu fits)
	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 10)
	box.add_child(top_row)
	var lg := UITheme.button("Duel log", false, 245)
	lg.add_theme_font_size_override("font_size", 26)
	lg.pressed.connect(func() -> void: log_panel.visible = not log_panel.visible)
	top_row.add_child(lg)
	var oath_b := UITheme.button("Swear an Oath", false, 245)
	oath_b.add_theme_font_size_override("font_size", 26)
	oath_b.pressed.connect(func() -> void:
		lab_panel.visible = false
		log_panel.visible = false
		if mode != "main":
			_toast("Oaths are sworn on your turn.")
		elif not _oath_available():
			_toast("No Oath can be sworn now." if _oaths_open() else "Not in this duel.")
		else:
			_offer_oaths())
	top_row.add_child(oath_b)
	box.add_child(UITheme.label("Animation speed", 24, UITheme.TEXT_DIM))
	var sp := HBoxContainer.new()
	sp.add_theme_constant_override("separation", 10)
	box.add_child(sp)
	for v in [1.0, 2.0, 4.0]:
		var b := _small_button("%dx" % int(v))
		b.custom_minimum_size = Vector2(160, 72)
		b.pressed.connect(func() -> void: _set_speed(v))
		sp.add_child(b)
	# how long the words stay up (29 October, Gary: "The text in the battles
	# goes by very quickly"): Normal (the new, longer default) or Slow
	box.add_child(UITheme.label("Reading time", 24, UITheme.TEXT_DIM))
	var rd := HBoxContainer.new()
	rd.add_theme_constant_override("separation", 10)
	box.add_child(rd)
	var rd_btns := []
	for k in DuelReading.ORDER:
		var rb := _small_button(String(DuelReading.LEVELS[k].name))
		rb.toggle_mode = true
		rb.button_pressed = DuelReading.key() == k
		rb.custom_minimum_size = Vector2(160, 72)
		rb.pressed.connect(func() -> void:
			DuelReading.set_level(String(k))
			for o in rd_btns:
				o.button_pressed = o == rb)
		rd_btns.append(rb)
		rd.add_child(rb)
	# Gary's Summon clips (SummonVideo): the whole film every time, the
	# three-second cut every time, the whole film once then the cut, or none
	box.add_child(UITheme.label("Summon videos", 24, UITheme.TEXT_DIM))
	var svb := HFlowContainer.new()
	svb.add_theme_constant_override("h_separation", 10)
	svb.add_theme_constant_override("v_separation", 8)
	box.add_child(svb)
	var sv_btns := []
	for m in SummonVideo.MODES:
		var sb := _small_button(String(SummonVideo.MODE_NAMES[m]))
		sb.toggle_mode = true
		sb.button_pressed = SummonVideo.mode() == m
		sb.custom_minimum_size = Vector2(160, 72)
		sb.pressed.connect(func() -> void:
			SummonVideo.set_mode(String(m))
			for o in sv_btns:
				o.button_pressed = o == sb)
		sv_btns.append(sb)
		svb.add_child(sb)
	# (25 November) the camera cutting in for attacks, or staying where it is
	var ash := CheckButton.new()
	ash.text = "Attack shots (the camera cuts in)"
	ash.button_pressed = attack_shots()
	ash.add_theme_font_size_override("font_size", 24)
	ash.toggled.connect(func(on: bool) -> void: set_attack_shots(on))
	box.add_child(ash)
	_shots_check = ash
	var d3 := CheckButton.new()
	d3.text = "3D field (restart the duel to apply)"
	d3.button_pressed = Game.settings.get("duel_3d", true)
	d3.add_theme_font_size_override("font_size", 24)
	d3.toggled.connect(func(on: bool) -> void:
		Game.settings["duel_3d"] = on
		Game.save_settings())
	box.add_child(d3)
	var rv := CheckButton.new()
	rv.text = "Show the rival's hand and Wards"
	rv.add_theme_font_size_override("font_size", 24)
	rv.toggled.connect(func(on: bool) -> void:
		reveal_rival = on
		panels[rival].reveal_wards = on
		ward_zones[rival].reveal = on
		_refresh())
	box.add_child(rv)
	var end_row := HBoxContainer.new()
	end_row.add_theme_constant_override("separation", 10)
	box.add_child(end_row)
	var again := UITheme.button("Restart duel", false, 245)
	again.add_theme_font_size_override("font_size", 26)
	again.pressed.connect(func() -> void: _leave("again"))
	end_row.add_child(again)
	var quit := UITheme.button("Leave duel", false, 245)
	quit.add_theme_font_size_override("font_size", 26)
	quit.pressed.connect(func() -> void: _leave("quit"))
	end_row.add_child(quit)
	_fit_lab.call_deferred()


## The Menu as tall as what's in it, or as the stage has room for below its
## top (it scrolls then); and its switches showing what the settings are now
## (the Options in the pack change them too). Called as it opens.
const LAB_PAD := 52.0
var _lab_box: VBoxContainer
var _shots_check: CheckButton

func _fit_lab() -> void:
	if lab_panel == null or _lab_box == null:
		return
	if _shots_check != null:
		_shots_check.set_pressed_no_signal(attack_shots())
	lab_panel.move_to_front()   # (over the hand of cards, whose last card lay across its bottom rows)
	_size_lab()
	# (and once it has been laid out: a row that wraps only knows its height then)
	await get_tree().process_frame
	if is_instance_valid(lab_panel):
		_size_lab()


func _size_lab() -> void:
	var want := _lab_box.get_combined_minimum_size().y + LAB_PAD
	var room := stage.size.y - 96.0 - 12.0
	lab_panel.size = Vector2(570, minf(want, room))


func _leave(result: String) -> void:
	if mode == "over":
		return
	mode = "over"
	if game != null and not game.over:
		game._finish(2, "The duel was abandoned.")
	finished.emit(result)


# ================================================================== start ===

func _start() -> void:
	if Game.settings.get("debug_autoplay", false) and spec.get("story", false):
		spec["ai"] = [true, true]   # automated tests: the computer plays the player's side too
		# (4 December: a test can have it played at a player's own pace,
		# debug_autoplay_speed 1 for Normal, to see the field as they do)
		var sp := float(Game.settings.get("debug_autoplay_speed", 20.0))
		spec["speed"] = sp
		speed = rate(sp)
	var ai_flags: Array = spec.get("ai", [false, true])
	me = 0
	rival = 1
	human = DuelHuman.new()
	human.screen = self
	var controllers := []
	var lesson: Dictionary = spec.get("tutorial", {})
	# (12 November: a duel whose sides are played by something of the scene's
	# own, spec.controllers: Bram's duel in the snow, WhiteSkyDuel.Staged)
	var given: Array = spec.get("controllers", [])
	for i in 2:
		if i < given.size() and given[i] != null:
			if "screen" in given[i]:
				given[i].screen = self
			controllers.append(given[i])
		elif ai_flags[i]:
			var a: DuelHuman.Paced
			if i == 1 and not lesson.is_empty() and spec.has("rival_script"):
				a = DuelHuman.Scripted.new(spec.rival_script, float(spec.get("difficulty", 1.0)))
			else:
				a = DuelHuman.Paced.new(float(spec.get("difficulty", 1.0)))
			a.screen = self
			controllers.append(a)
		else:
			controllers.append(human)
	game = DuelGame.new()
	game.stacked = spec.get("stacked", [false, false])
	game.setup(spec.get("decks", ["emberstorm", "tidegrove"]), spec.get("names", ["You", "Rival"]),
		controllers, spec.get("profiles", []), int(spec.get("seed", -1)))
	if not ai_flags[me]:
		# the player's Tempering marks (Phase C), on a copy of their duel profile
		var prof: Dictionary = game.players[me].profile.duplicate()
		prof["temper"] = Game.temper_marks()
		game.players[me].profile = prof
	game.start_life = int(spec.get("life", 0))
	game.start_lives = spec.get("lives", [])
	game.first_forced = int(spec.get("first", -1))
	game.life_floor = spec.get("life_floor", [0, 0])
	game.totem_floor = spec.get("totem_floor", [0, 0])
	# (2 November: every story duel teaches each new thing once, as a memory
	# of Bram, DuelTutor; the friendly games used to teach only their own
	# things in Tam's or Nell's words, spec.teach)
	# (16 December, late: the story duels test turns the memories on with the
	# computer in the player's seat, debug_autoplay_memories, so the record
	# shows which a first-time player is given in each free duel)
	if (not lesson.is_empty() or spec.get("lessons", false)) and (not ai_flags[me] or Game.settings.get("debug_autoplay_memories", false)):
		tutor = DuelTutor.new().setup(self, lesson, String(spec.get("lesson_group", "The Lantern Duel")))
	game.law = String(spec.get("law", ""))
	game.story_rules = spec.get("story_rules", {})
	game.friendly = bool(spec.get("friendly", false))
	game.gentle_deck = bool(spec.get("gentle_deck", false))
	game.veils = not bool(spec.get("no_veils", false))
	game.echoes = not bool(spec.get("no_echo", false))
	game.gifts_from(spec, me, bool(Game.flag("named_unsworn")) or Game.area != "ashford")
	# the Circle's own rule (Phase D); a story duel's own rule stands in its place
	game.arena = "" if (spec.has("rule") or not game.story_rules.is_empty()) else _arena_name
	game.ai_oaths = not bool(spec.get("story", false))   # (story rivals don't swear)
	game.life_scale = float(spec.get("life_scale", 1.0))
	game.life_scales = spec.get("life_scales", [])
	game.kept_back = (spec.get("kept_back", [[], []]) as Array).duplicate(true)
	game.holds = (spec.get("holds", [{}, {}]) as Array).duplicate(true)
	game.skill_for = (spec.get("skill_for", [{}, {}]) as Array).duplicate(true)
	game.hp_mods = (spec.get("hp_mods", [{}, {}]) as Array).duplicate(true)
	game.puzzle = spec.get("puzzle", {})
	# 27 October (Gary: "add all the go battles"): each side's duel skill
	# (spec.skills for both, else the player's chosen one and spec.rival_skill),
	# the comeback card and the Circle's events. None of them in a lesson, on
	# a set board (a puzzle, the Trial) or where the spec says no.
	# (a friendly game keeps its skills while it teaches: spec.skills_on)
	var plain := (tutor != null and not bool(spec.get("skills_on", false))) or spec.has("tutorial") or not game.puzzle.is_empty() or bool(spec.get("trial", false))
	var sk: Array = ["", ""]
	if spec.has("skills"):
		sk = (spec.skills as Array).duplicate()
	else:
		if not ai_flags[me]:
			sk[me] = DuelSkills.chosen()
		sk[rival] = String(spec.get("rival_skill", ""))
	game.skills = ["", ""] if plain or bool(spec.get("no_skills", false)) else sk
	if plain or bool(spec.get("no_comeback", false)):
		game.comeback = false
	if plain or bool(spec.get("no_arena_events", false)):
		game.arena_events = false
	# 28 October (Gary: "add synergy... lets add it all"; "all cards linked to
	# a god"): the ways cards work together. None in the Lantern lesson; only
	# the ones a spec names (spec.synergy); a set board says for itself
	# (puzzle.synergy). The ground's god, and how the gods feel about the player.
	if spec.has("synergy"):
		for k in game.synergy:
			game.synergy[k] = (spec.synergy as Array).has(k)
	elif spec.has("tutorial"):
		for k in game.synergy:
			game.synergy[k] = false
	game.place_god = String(spec.get("place_god", DuelSynergy.place_god(game.law, _arena_name)))
	if bool(spec.get("film", false)):
		# a filmed duel is the plain duel its probe found the seed for
		# (tests/white_sky_probe.gd): no Circle rule, skills, comeback card,
		# Circle events, Oaths or ground god
		game.arena = ""
		game.skills = ["", ""]
		game.comeback = false
		game.arena_events = false
		game.ai_oaths = false
		game.place_god = ""
	if not ai_flags[me] or bool(spec.get("story", false)):
		game.god_standing[me] = _player_standing()
	if spec.has("rival_standing"):
		game.god_standing[rival] = (spec.rival_standing as Dictionary).duplicate()
	game.presenter = self
	if field != null:
		# every model this duel could call, loaded and drawn once now, so
		# no summon has to wait for it (DuelField3D.warm_models)
		var ids := {}
		for p in game.players:
			for c in p.deck:
				ids[c.id] = true
			# (a set board: what's standing and in hand too)
			for c in p.hand:
				ids[c.id] = true
			for t in p.totems():
				ids[t.id()] = true
		for side in game.kept_back:
			for kid in side:
				ids[String(kid)] = true
		# (22 December: and which of them stand as smoke, the spectral side's,
		# so they're drawn that way too)
		var smoke: Array = []
		if field.spectral_side >= 0 and field.spectral_side < game.players.size():
			var sp = game.players[field.spectral_side]
			for c in sp.deck:
				smoke.append(c.id)
			for c in sp.hand:
				smoke.append(c.id)
			for t in sp.totems():
				smoke.append(t.id())
		field.warm_models(ids.keys(), smoke)
		field.warm_fx()   # (29 October: the new effects' shaders, drawn once now)
		Sfx.warm_cries(ids.keys())   # (12 November: and their voices)
	if bool(spec.get("hold", false)):
		_held_start = true
		await _go
		_held_start = false
	sfx.play("shuffle")
	# a story duel can name its own music (spec.music: tracks to try first)
	Music.play((spec.get("music", ["arena_" + _arena_name]) as Array) + Music.duel_theme())
	game.logged.connect(_on_log)
	game.state_changed.connect(_refresh)
	for side in 2:
		for v in views[side]:
			v.mine = side == me
			v.depth = 1.0 if side == me else RIVAL_DEPTH
			v.position = _slot_pos(side, v.slot)
	if field != null:
		field.set_rows(me)
		# (8 November) the camera travels round the board unless the player
		# has locked it (the Camera button at the top, Options); never in a film
		if not _filmed():
			field.set_roam(DuelField3D.camera_moving())
	_pin(panels[rival], Vector2(6, 6), false)
	_pin(panels[me], Vector2(6, 822), false)
	if phase_band != null:
		_pin(phase_band, Vector2(20, 258), false)
	_pin(ward_zones[rival], Vector2(20, 306), false)
	_pin(ward_zones[me], Vector2(20, 690), false)
	for side in 2:
		panels[side].player = game.players[side]
		panels[side].mine = side == me
		panels[side].sub = _plate_line(side)
		ward_zones[side].player = game.players[side]
		ward_zones[side].mine = side == me
		ward_zones[side].face_up = game.face_up   # Wards that lie face up (Fen's Patter, the Unveiling)
	BlankCardSlot.attach(self)   # the blank card, from the night of the Sigilfall on
	_refresh()
	await game.run()
	if mode == "over":
		return
	mode = "over"
	_refresh()
	var r := "draw"
	if game.winner == me:
		r = "won"
	elif game.winner == rival:
		r = "lost"
	# (18 December, the evening review's 7: whether the game was settled by the
	# empty decks' clock, the loser's last blow; Tam's line after it says so)
	if game.winner == me or game.winner == rival:
		var loser: int = rival if game.winner == me else me
		Game.set_flag("duel_end_clock", String(game.last_life_source[loser]) == "fatigue")
	var choice: String = await _show_result(r)
	finished.emit(choice if choice != "" else r)


## Begins a duel built with spec.hold (at once if it isn't waiting yet).
func go() -> void:
	spec["hold"] = false
	if _held_start:
		_go.emit()


func pause(sec: float) -> void:
	await get_tree().create_timer(maxf(0.01, sec / speed)).timeout


## A creature's own voice (12 November: Sfx.cry, its recording or its kind's
## stand-in): as it's called, as it attacks, under a heavy blow, as it
## falls. `wait` in the duel's time, so the cry comes with the picture.
func _cry(t, when: String, wait: float = 0.0) -> void:
	var id: String = t.id() if t is DuelTotem else String(t)
	if wait <= 0.0:
		sfx.cry(id, when)
	else:
		get_tree().create_timer(maxf(0.01, wait / speed)).timeout.connect(func() -> void: sfx.cry(id, when))


## How long timed words stay up, in the duel's own time (what pause() and
## the "/ speed" tweens take): the old hold made longer, and never less than
## a reader needs for the words (DuelReading: 29 October, Gary: "The text in
## the battles goes by very quickly"). A faster battle shortens the words by
## less than it shortens the animation; the tests' autoplay (over 4x) keeps
## the old holds, as nobody reads at 20x.
func _read(hold: float, text: String) -> float:
	if speed > 4.0:
		return hold
	return maxf(hold * DuelReading.mult(), DuelReading.floor_secs(text) * sqrt(maxf(1.0, speed)))


## A card held up in the middle of the Circle: long enough to read its
## words when it's the rival's (or a Ward springing); your own Rite, which
## you know, only a little longer than before.
func _read_card(hold: float, id: String, mine: bool) -> float:
	if mine or not DuelCards.CARDS.has(id):
		return _read(hold, "")
	return _read(hold, String(DuelCards.CARDS[id].name) + " " + DuelCards.card_text(id))


# ------------------------------------------------ the pace, and the show ---
# Gary (4 November): "Battle needs to go a little faster and can we make it
# more cinematic and dramatic." The pure waits of a turn, trimmed (in the
# duel's own seconds, which pause() divides by the battle speed; the words'
# reading times, DuelReading, are untouched: nothing is on screen for less
# than it was), and the cinematic touches: the camera's attack shots, the
# freeze on a big blow, the knockout's slow motion and close-up, the hero
# shot of a big call, the black bars of a Summon and the finishing blow, the
# glow and colour spikes, the far blur. DuelRules.cinematic turns the
# touches off (for a phone that struggles); the trims stay.

const BANNER_IN := 0.14          # a banner's words sliding in (its in and out were each 16% of its whole time, about 0.3 s)
const BANNER_OUT := 0.14         # ...and slipping away
const BANNER_TAIL := 0.06        # the duel moves on this long after a banner's words begin to leave (it waited 0.45 past its hold)
const AI_PREVIEW := 0.2          # the rival's card or target shown before its play (was 0.35)
const CALL_WAIT_MIN := 0.4       # a called Totem's arrival is watched at least this long... (was 0.5)
const CALL_WAIT_MAX := 0.6       # ...and at most this, its spawn clip playing on under the duel (was uncapped: Cinderpup's is 2 s)
const HIT_PAUSE := 0.25          # the beat after a blow lands on a Totem (was 0.08 + 0.36)
const LIFE_HIT_PAUSE := 0.3      # the beat after a blow lands on Life (was 0.5)
const ROLLOFF_PAUSE := 0.6       # the roll-off dice held after they land (was 1.1)
const DRAW_PAUSE := 0.15         # the card drawn flying into the hand (was 0.3)
const WINDUP_PAUSE := 0.15       # an attacker gathering itself before the blow (was 0.26)
const KO_TAIL := 0.08            # after the crystal has burst, before the slot is cleared (was 0.12)
const CAM_HOME_AFTER := 0.4      # the camera goes home this long after the last blow of an attack lands (it went home after every blow)
const CAM_HOME_FALLBACK := 3.5   # ...and anyway this long after an attack that never lands (cancelled, answered away)
# the cinematic touches (DuelRules.cinematic)
const SHOT_IN := 0.3             # the push in behind an attacker (3D field, not in a film)
const SHOT_WHIP := 0.26          # the whip to where the blow lands, about a blow's flight...
const SHOT_WHIP_MELEE := 0.14    # ...or a lunge's
const SHOT_OUT := 0.6            # the camera's way home after a shot
const HIT_STOP_SCALE := 0.08     # time all but stops on a big blow (Engine.time_scale)...
const HIT_STOP_MS := 85          # ...for this long, real time...
const HIT_STOP_RAMP_MS := 130    # ...then runs back up to speed over this
const HIT_STOP_DAMAGE := 50      # a blow this big stops time (so does one on a weakness, or a natural 20)
const KO_SLOW := 0.4             # the knockout's burst in slow motion (Engine.time_scale)...
const KO_SLOW_MS := 400          # ...for this long, real time...
const KO_SLOW_RAMP_MS := 250     # ...then back up to speed over this
const SUMMON_KO_SLOW := 0.2      # a Summon's blow that knocks a Totem out: time slowed as it lands (Engine.time_scale)...
const SUMMON_KO_MS := 600        # ...for this long, real time...
const SUMMON_KO_RAMP_MS := 350   # ...then back up to speed over this
const CRY_AFTER_CALL := 0.22     # a called Totem's voice comes this long after its card lands (12 November)
## (22 December, Gary's yes to the story critic's "let the Serpent answer its
## name") more seconds on a called Totem's cry, by card id, for a film whose
## spoken call has a beat in it to fill: the White Sky's Weft Serpent, whose
## cry falls in the gap after Bram's "Serpent," (WhiteSky.SERPENT_CRY_LATE).
## Real seconds: the spoken line doesn't run at the duel's speed.
var call_cry_late := {}
const CRY_AFTER_LANDING := 0.18  # ...a Summon's this long after its landing's boom
const CRY_AFTER_CHARGE := 0.1    # ...an attacker's this long into its wind-up
const CRY_HURT_DAMAGE := 40      # ...and a Totem cries out under a blow this big that it lives through
const HERO_TIER := 3             # a called Totem of this tier and up gets the low hero shot (so does every Ascension)
const LETTERBOX := 0.08          # the black bars of a Summon and the finishing blow: each this share of the screen's height
const LETTERBOX_SECS := 0.3      # eased in and out over this (real time)
# the drama (5 November, Gary: "Make the battle look better. At the moment it
# looks boring. I want it more dramatic."): the spectacle on the 3D field,
# with the touches on (DuelRules.cinematic; DuelStrikeFX "the drama" and
# DuelField3D "the stage" draw it; nothing of this in a film)
const CHARGE_SECS := 0.5         # an attacker gathers its power over this (under the windup wait and the Fate roll; the blow ends it early)
const WASH_BIG := 0.5            # the screen's edges flare in the blow's colour on a big hit (0-1)...
const WASH_SMALL := 0.2          # ...this much on a small one...
const WASH_KO := 0.45            # ...this much in the glass's colour as a knockout bursts...
const WASH_LIFE := 0.35          # ...and this much in the blow's colour on the rival's Life (yours stays the red it was, full)
const WASH_SECS := 0.5           # ...fading over this
const PUNCH_BIG := 0.9           # the picture's radial punch on a big hit (0-1, the shader's strength)...
const PUNCH_SMALL := 0.4         # ...and on a small one
const KICK_BIG := 0.45           # the camera kicked back from a big hit (m)...
const KICK_SMALL := 0.18         # ...and a small one
const KNOCKBACK_PX := 22.0       # a struck Totem thrown back this far on the stage (px)...
const KNOCKBACK_PER_DAMAGE := 0.3   # ...plus this much for every point of damage...
const KNOCKBACK_MAX := 58.0      # ...up to this
const HIT_FLASH_COL := Color(1.0, 0.8, 0.72)   # a struck Totem flares this (was a red; white-hot first, the number carries the red)
const CHARGE_SWELL := 1.07       # an attacker swells to this much of its size as it gathers its power, and snaps back as the blow goes
const HIT_SQUASH := 0.9          # a struck Totem squashes to this much of its size and springs back
const STAGE_SHADE := 0.5         # the screen's edges darkened over the 3D field, under the HUD (the finishing blow's vignette shader, held)

var _time_gen := 0        # bumped whenever the clock must be left alone from now on (the duel over, the screen leaving)
var _time_busy := false   # a hit-stop or a slow motion is running
var _letterbox: Letterbox = null


## A duel filmed, not played (the Night of the White Sky): its camera is
## directed by the film, and the attack shots keep off it.
func _filmed() -> bool:
	return bool(spec.get("film", false))


## (24 November, Gary, of Bram's duel in the snow: "can we actually see the
## totems attacking better so it's clearer what is going on. Add dramatic
## cinematic to make it look really good battle") A film's blows staged to be
## seen (spec.film_strikes; WhiteSky asks for it). A film ran every blow at
## the film's speed (2.2 times) with the touches off: no gathering of power,
## a melee blow a twentieth of a second's nudge of the striker's picture, a
## cast blow across the Circle in a seventh of a second, and the film cut to
## what was struck as the blow set off, so nothing was seen to cross.
## With it on, whatever the film's speed (these are the game's own seconds):
##   - the striker gathers its power for FILM_GATHER (the charge's motes and
##     glow, its sigil flaring under it, as a played duel's has);
##   - a melee blow is the striker itself crossing the Circle (DuelField3D.
##     lunge: FILM_LUNGE out, FILM_LUNGE_BACK back), a cast blow leaves it as
##     it leans in and takes FILM_FLIGHT_K times its usual flight;
##   - `strike_lands` is sent as the blow arrives, so the film can hold its
##     shot on the two of them until then and cut to the blow as it lands.
const FILM_GATHER := 0.85
const FILM_LUNGE := 0.7
const FILM_LUNGE_BACK := 0.6
const FILM_FLIGHT_K := 1.9
## Sent as an attack's blow arrives on a Totem (after its flight or its
## lunge, before its impact is drawn): the Totem struck, and by how much.
signal strike_lands(t: DuelTotem, amount: int)
## And as it sets off across the Circle (its gathering over): the striker.
signal strike_goes(att: DuelTotem, to3: Vector3, melee: bool)

func _film_strikes() -> bool:
	return field != null and _filmed() and bool(spec.get("film_strikes", false))


## (25 November, Gary's yes to "Stage attacks this three-shot way in every
## duel, not just Bram's.") A played duel's attack was two moves of one
## camera: a push in behind the striker, its back to the lens and what it was
## going for hidden beyond it, then a whip to where the blow landed, arriving
## with it; and a melee blow was a nudge of the striker's picture, over in a
## tenth of a second. So the striker was never seen to cross the Circle, and
## whose blow it was had to be read from the words. Now, on the 3D field with
## the touches on, at Normal and Fast (STAGE_MAX_SPEED: Fastest keeps the
## quick way), every attack on the other side is three shots, each a cut:
##   1. it gathers its power: close on it from its front quarter, low,
##      looking up at it, a slow push in, held STAGE_GATHER (and through its
##      Fate roll, if it has one);
##   2. it crosses: the two of them in one picture from beside the Circle
##      (DuelField3D.crossing_shot, from your half of it, so your Totems are
##      always the near ones and the rival's the far), and a melee striker
##      really goes: back on its haunches, a leap across to what it's going
##      for (DuelField3D.lunge, STAGE_LUNGE), a cast blow leaving it as it
##      leans in and taking STAGE_FLIGHT_K times as long to cross;
##   3. it lands: the cut to where it lands comes as it arrives (it was
##      whipped to while the blow was still on its way).
## The crossing of a blow that matters (HIT_STOP_DAMAGE or more, a weakness
## struck, a critical, one that breaks its Totem) is slowed for a moment
## (CROSS_SLOW), back to speed before it lands so the freeze on the blow
## still comes. A blow on every Totem across is seen from behind the striker,
## all of them in the picture, and isn't cut to one by one; the second blow
## of a flurry keeps the shot the first left. `staged_strikes` false is the
## attack as it was (the tests' before).
static var staged_strikes := true
const STAGE_MAX_SPEED := 2.0     # the battle speeds it's staged at (Normal 1.2 and Fast 2; not Fastest, 4)
const STAGE_GATHER := 0.55       # shot one's hold, in the duel's seconds (the charge runs under it)
const STAGE_LUNGE := 0.58        # a melee striker's way across: its gather on its haunches and its leap...
const STAGE_LUNGE_BACK := 0.5    # ...and its way home, which nothing waits for
const STAGE_LUNGE_AGAIN := 0.36  # ...and the later blows of a flurry, or of a blow on each Totem across
const STAGE_FLIGHT_K := 1.6      # a cast blow takes this many times its usual flight
const STAGE_PUSH := 0.14         # each shot creeps in this share of the way to what it looks at
const STAGE_DROP := 0.5          # the crossing looks this far (m) under the two of them, so they stand clear of the hand
const CROSS_SLOW := 0.5          # the crossing of a blow that matters (Engine.time_scale)...
const CROSS_SLOW_MS := 170       # ...for this long, real time, at Normal...
const CROSS_RAMP_MS := 150       # ...then back up to speed over this
## (25 November, Gary's yes to "Show small hits in two shots and keep the
## close-up for big ones.") Shot one, the close-up of the striker gathering,
## is kept for an attack that could matter (_big_coming). A small hit is two
## shots: the two of them, cut to as it begins, the striker gathering in the
## picture with what it's going for (STAGE_SMALL_GATHER, shorter than the
## close-up's hold) and leaping across it; then the cut to where it lands.
## One cut fewer, and about a fifth of a second sooner. `small_two_shots`
## false gives every staged attack its close-up, as it was (the tests' before).
static var small_two_shots := true
const STAGE_SMALL_GATHER := 0.3  # a small hit's gather in the two-shot, in the duel's seconds
## How many attacks were staged, how many of them had the close-up, and how
## many blows were seen to cross (the tests').
var staged_attacks := 0
var staged_closeups := 0
var staged_crossings := 0
var _stage_n := 0
var _cross_id := 0
var _cross_slowing := false


## Whether attacks are staged here (the striker's gather and its leap or its
## blow's slower flight; and, unless the player has turned them off,
## attack_shots, the three shots): the touches on, a 3D field, not a film
## (which stages its own, _film_strikes), a speed a person watches at.
func _staged() -> bool:
	return staged_strikes and _cine() and speed <= STAGE_MAX_SPEED


## (25 November, Gary's yes to "A switch in the duel's options to turn the
## attack shots off.") Whether the camera cuts in for attacks: "Attack shots"
## in the Options and in the duel's own Menu, kept in Game.settings
## ("duel_attack_shots": "on", the default, or "off"). Off, the camera stays
## where it is through an attack, at any battle speed (no three shots, and
## none of the older push in and whip either); the striker still gathers and
## leaps across, which from the usual view is all there is to see of whose
## blow it is, and a Totem breaking, a call and a Summon keep their own shots.
static func attack_shots() -> bool:
	return String(Game.settings.get("duel_attack_shots", "on")) != "off"


static func set_attack_shots(on: bool) -> void:
	Game.settings["duel_attack_shots"] = "on" if on else "off"
	Game.save_settings()


## Shot one: close on a Totem gathering its power, from its front quarter,
## low, looking up at it (further off, through a wider lens, the bigger it
## stands); from its other front quarter, or from out to its side, if another
## Totem stands in the way or the lens would be in one. Every other attack
## starts from the other quarter, so the same picture doesn't come up blow
## after blow. [camera, looking at, lens]
const GATHER_OUT := 0.85         # of the hero shot's distance, for a Totem GATHER_H tall...
const GATHER_H := 1.9
const CROSS_TILT := 4.0           # degrees the shot of a crossing may look up to keep a striker's head in
const CROSS_REAR := 1.25         # ...and at the top of its leap
const GATHER_REAR := 1.22        # how high its head goes as it gathers, of its height standing
const GATHER_TILT := 6.0          # degrees its close shot may look up to keep it in
const GATHER_LENS := 36.0        # ...through this lens, 2 degrees wider for each step bigger
const GATHER_KEY := 2.4          # the key light on it from beside the lens (a light's energy)

func _gather_shot(t: DuelTotem) -> Array:
	var f := field
	var sl = f.slots[t.owner][t.slot]
	var foot := f.foot_world(t.owner, t.slot)
	var h: float = float(sl.creature_h) if String(sl.card_id) != "" else 2.0
	var big := clampf(h / GATHER_H, 1.0, 1.45)
	var lens := GATHER_LENS + (big - 1.0) * 12.0
	var a: Array = f.shot_hero(t.owner, t.slot, 0.3, GATHER_OUT * big)
	var one: Array = [a[0], a[1], lens]
	var other_pos: Vector3 = a[0]
	other_pos.x = foot.x - (other_pos.x - foot.x)
	var two: Array = [other_pos, a[1], lens]
	var out := Vector3(signf(foot.x) if absf(foot.x) > 0.5 else 1.0, 0, 0)
	var side_on: Array = [foot + out * 5.0 * big + f.ahead_of(t.owner) * 1.2 + Vector3(0, lerpf(0.6, h * 0.8, 0.45), 0),
		foot + Vector3(0, h * 0.55, 0), 30.0]
	var cands: Array = [one, two, side_on] if _stage_n % 2 == 0 else [two, one, side_on]
	# (31 December: each with all of its head in, rearing up included)
	var top := foot + Vector3(0, f.top_of(sl) * GATHER_REAR, 0)
	cands = cands.map(func(c: Array) -> Array: return f.with_head_in(c, top, GATHER_TILT))
	for c in cands:
		if not f.blocked(c[0], c[1], [sl]) and not _lens_in_a_totem(c[0], sl):
			return c
	return cands[0]


## Would a lens at `pos` be inside a Totem, or all but? (`but`: its own.)
func _lens_in_a_totem(pos: Vector3, but) -> bool:
	for side in field.slots:
		for i in field.slots[side]:
			var sl = field.slots[side][i]
			if sl == null or sl == but or String(sl.card_id) == "":
				continue
			if field.body_world(int(side), int(i)).distance_to(pos) < float(sl.creature_h) * DuelField3D.CROSS_BODY + 0.8:
				return true
	return false


## The crossing of a blow that matters, slowed: CROSS_SLOW for CROSS_SLOW_MS
## of real time and back up over CROSS_RAMP_MS (both shorter at Fast, as the
## crossing is), the colour draining with it. It ends by itself, or at once
## as the blow lands (_cross_slow_end), so the freeze on a big blow, which
## wants the clock to itself, still comes.
func _cross_slow() -> void:
	if not _may_slow():
		return
	_cross_id += 1
	var mine := _cross_id
	var gen := _time_gen
	_time_busy = true
	_cross_slowing = true
	if field != null:
		field.slow_grade(true, 0.08)
	Engine.time_scale = CROSS_SLOW
	var hold := CROSS_SLOW_MS * NORMAL_RATE / speed
	var ramp := CROSS_RAMP_MS * NORMAL_RATE / speed
	var t0 := Time.get_ticks_msec()
	while mine == _cross_id and gen == _time_gen and is_inside_tree():
		var el := float(Time.get_ticks_msec() - t0)
		if el >= hold + ramp:
			break
		if el > hold:
			var k := (el - hold) / maxf(1.0, ramp)
			Engine.time_scale = lerpf(CROSS_SLOW, 1.0, k * k)
		await get_tree().process_frame
	if mine != _cross_id or gen != _time_gen or not is_inside_tree():
		return   # (ended as the blow landed, or the duel is over: the clock is theirs)
	_cross_slow_end()


func _cross_slow_end() -> void:
	if not _cross_slowing:
		return
	_cross_id += 1
	_cross_slowing = false
	_time_busy = false
	if mode != "over" and not _finished_slow:
		Engine.time_scale = 1.0
	if field != null and is_inside_tree() and not _finished_slow:
		field.slow_grade(false, 0.2)


## Where a melee striker's leap at a duellist's Life ends: at their row's
## line, a stride beyond it if nothing of theirs stands in its way.
func _lunge_end(att: DuelTotem, to3: Vector3) -> Vector3:
	var from := _body3(att)
	var row_z: float = DuelField3D.RIVAL_Z if att.owner == field.me else DuelField3D.MY_Z
	var span := to3.z - from.z
	if absf(span) < 0.5:
		return to3
	var k := clampf((row_z - from.z) / span, 0.0, 1.0)
	var at_row := from.lerp(to3, k)
	var clear := true
	for i in 3:
		var sl = field.slots[1 - att.owner][i]
		if String(sl.card_id) != "" and absf(field.foot_world(1 - att.owner, i).x - at_row.x) < 1.7:
			clear = false
	var dir := Vector3(to3.x - from.x, 0.0, to3.z - from.z).normalized()
	return at_row + dir * (2.4 if clear else 0.2)


## Shot three: close on where the blow lands, from the striker's side
## (DuelField3D.shot_close), from whichever side of its way there is clear:
## the usual one towards the middle of the Circle, or the other if another
## Totem stands between the lens and the blow, or right in front of it.
## A melee striker has really crossed and stands at what it struck, so from
## behind it on its way its back hid the blow: its blow is seen from out to
## the side of the two of them (LAND_MELEE_*), the striker one side of the
## picture and what it struck the other.
const LAND_MELEE_BACK := 3.0     # short of where the blow lands, on the striker's side (shot_close stands 5.2 back)...
const LAND_MELEE_SIDE := 4.4     # ...and this far out to the side (1.9)...
const LAND_MELEE_UP := 2.2       # ...this high (2.5)
const LAND_MELEE_LOOK := 0.7     # it looks this far back from the blow towards the striker, so both are in the picture

func _land_shot(b3: Vector3, a3: Vector3, att: DuelTotem, on_life: bool, melee := false) -> Array:
	var sh: Array = field.shot_close(b3, a3, att.owner, on_life)
	var d: Vector3 = field._flat_dir(a3, b3, att.owner)
	var back := DuelField3D.LIFE_BACK if on_life else DuelField3D.CLOSE_BACK
	if melee and not on_life:
		var right := d.cross(Vector3.UP).normalized()
		var toward_mid := -signf(b3.x) if absf(b3.x) > 0.5 else 1.0
		back = LAND_MELEE_BACK
		var look := b3 - d * LAND_MELEE_LOOK
		look.y = b3.y * 0.7
		sh = [b3 - d * back + right * (LAND_MELEE_SIDE * toward_mid) + Vector3(0, LAND_MELEE_UP, 0), look]
	var mid_line := b3 - d * back
	var other: Vector3 = sh[0]
	other.x = 2.0 * mid_line.x - other.x
	other.z = 2.0 * mid_line.z - other.z
	var own: Array = [field.slots[att.owner][att.slot], field.slot_at(b3)]
	for pos in [sh[0], other]:
		if not field.blocked(pos, sh[1], own) and not _crowds_the_lens(pos, sh[1], own):
			return [pos, sh[1]]
	return sh


## Is a Totem (not one of `but`) standing right in front of a lens at `pos`
## looking at `look`: within a couple of strides, and in the picture?
func _crowds_the_lens(pos: Vector3, look: Vector3, but: Array) -> bool:
	var f := (look - pos).normalized()
	for side in field.slots:
		for i in field.slots[side]:
			var sl = field.slots[side][i]
			if sl == null or String(sl.card_id) == "" or but.has(sl):
				continue
			var v: Vector3 = field.body_world(int(side), int(i)) - pos
			var size := float(sl.creature_h) * DuelField3D.CROSS_BODY
			if v.length() < size + 0.8:
				return true
			if v.length() < size + 2.6 and v.normalized().dot(f) > 0.72:
				return true
	return false


## Whether an attack about to begin could be a blow that matters, which is
## what earns the close-up of its striker gathering: it rolls the die (the
## roll is watched under the close-up, and a natural 20 could come), it
## strikes a weakness, it could do HIT_STOP_DAMAGE or more, it could break
## its Totem or end the duel (DuelGame.preview_attack: what it does if
## nothing answers it), or it falls on every Totem across. What the blow
## turns out to be is only known as it lands (fx_totem_hit, "big"); this is
## the same test, asked beforehand.
func _big_coming(t: DuelTotem, i: int, target) -> bool:
	if bool(_strike.get("all", false)) or game == null:
		return true
	if t.move(i).has("fate"):
		return true
	if target is DuelTotem and (target as DuelTotem).weak_to(t.element()):
		return true
	var pv: Dictionary = game.preview_attack(t.owner, t, i, target)
	return int(pv.get("hi", 0)) >= HIT_STOP_DAMAGE or float(pv.get("ko_chance", 0.0)) > 0.0 \
		or float(pv.get("lethal_chance", 0.0)) > 0.0


## Where the camera stands for the two of them, the blow about to cross
## between them (shot two of three; shot one of a small hit's two):
## [camera, looking at, lens], or empty if no place for it was found.
## `end3`: where the striker's leap ends.
func _cross_place(att: DuelTotem, a3: Vector3, end3: Vector3, all: bool) -> Array:
	if all:
		var sh: Array = field.shot_behind(a3, a3, att.owner)
		return [sh[0], sh[1], DuelField3D.SHOT_FOV_BEHIND]
	var c: Array = field.crossing_shot(a3, end3, 44.0, STAGE_DROP) if att.owner == me else field.crossing_shot(end3, a3, 44.0, STAGE_DROP)
	# (31 December: with the striker's head in, where it stands and where it's
	# struck from)
	var tall := field.top_of(field.slots[att.owner][att.slot])
	c = field.with_head_in(c, Vector3(a3.x, tall * GATHER_REAR, a3.z), CROSS_TILT)
	return field.with_head_in(c, Vector3(lerpf(a3.x, end3.x, 0.5), tall * CROSS_REAR, lerpf(a3.z, end3.z, 0.5)), CROSS_TILT)


## The slow push in on that shot as the blow crosses, its eyes brought round
## towards where the blow will land (`b3`).
func _cross_push(c: Array, b3: Vector3, all: bool, matters: bool) -> void:
	var land := Vector3(b3.x, (c[1] as Vector3).y, b3.z)
	var cp: Vector3 = (c[0] as Vector3).lerp(c[1] as Vector3, STAGE_PUSH)
	var cl: Vector3 = (c[1] as Vector3).lerp(land, 0.0 if all else 0.3)
	field.cam_shot(cp, cl, (STAGE_LUNGE + 0.3) / speed / (CROSS_SLOW if matters else 1.0), float(c[2]) - (0.0 if all else 2.0))


## The cut to the two of them, and the push in after it. False if no place
## for the camera was found.
func _cross_cut(att: DuelTotem, a3: Vector3, end3: Vector3, b3: Vector3, all: bool, matters: bool) -> bool:
	var c := _cross_place(att, a3, end3, all)
	if c.is_empty():
		return false
	field.cam_shot(c[0], c[1], 0.0, float(c[2]), true)
	_cross_push(c, b3, all, matters)
	staged_crossings += 1
	return true


## An attack's blow sent across the Circle in its second and third shots
## (_staged; fx_attack took the first). Returns as it lands, the camera cut
## to where.
func _deliver_staged(att: DuelTotem) -> void:
	var a3 := _body3(att)
	var b3: Vector3 = _strike.get("to3", a3)
	var n := int(_strike.get("blows", 0))
	_strike["blows"] = n + 1
	var all: bool = _strike.get("all", false)
	var melee: bool = _strike.get("melee", false)
	var tg = _strike.get("target")
	var on_life: bool = tg is String and tg == DuelGame.LIFE
	var col := DuelFX.light(att.element())
	var st: Dictionary = _strike.get("style", {})
	if st.is_empty():
		st = DuelFXStyle.attack_style(att.id(), att.element(), {}, 0)
	var matters: bool = _strike.get("big", false) and not all
	var first := n == 0
	var free := not _finished_slow   # (the blow that ends the duel has the camera and the clock already, _finishing_start)
	var shots: bool = free and bool(_strike.get("shots", true))   # ("Attack shots" off: no cuts, the leap alone)
	# (a melee blow on Life: its leap ends at their row's line, _lunge_end)
	var end3: Vector3 = _lunge_end(att, b3) if (on_life and melee) else b3
	_end_charge()
	if not first:
		field.cam_moves += 1   # (the shot is kept for this blow too: the way home planned after the last one waits)
	if first and shots:
		# shot two: the two of them, and the blow crossing between them. A
		# small hit's was cut to as it began (fx_attack) and is kept, unless
		# the blow goes somewhere it wasn't aimed (a Guardian stepped in) or
		# something has had the camera since (an answer's own shot)
		var kept := false
		if _strike.has("crossed3"):
			kept = (_strike.crossed3 as Vector3).distance_to(end3) < 0.6 and field.cam_moves == int(_strike.get("cross_moves", -1))
			_strike.erase("crossed3")
		if kept:
			_cross_push(_strike.cross_c, b3, all, matters)   # (the push in and the look round come with the leap, as in three shots)
		else:
			_cross_cut(att, a3, end3, b3, all, matters)
	if melee:
		var out_s := (STAGE_LUNGE if first else STAGE_LUNGE_AGAIN) / speed
		var to3 := end3
		field.lunge_trail(att.owner, att.slot, st, out_s + 0.25 / speed)
		var spring := out_s * (1.0 - DuelField3D.LUNGE_FLIGHT)
		# (the whoosh as it springs, not as it gathers; and the leap of a blow
		# that matters slowed, its gather on its haunches at the clock's pace)
		get_tree().create_timer(maxf(0.01, spring), false).timeout.connect(func() -> void:
			sfx.play("melee_whoosh")
			if matters and first and free:
				_cross_slow())
		await field.lunge(att.owner, att.slot, to3, out_s, STAGE_LUNGE_BACK / speed, 1.0, String(_strike.get("move", "")))
	else:
		field.lunge(att.owner, att.slot, b3, 0.3 / speed, 0.45 / speed, 0.14)
		var el := att.element()
		sfx.play("cast_" + el)  # (28 November: Spirit has its own, Gary's cast_spirit)
		if matters and first and free:
			_cross_slow()
		await field.strike_travel(st, a3, b3, speed / (STAGE_FLIGHT_K if first else 1.0), float(_strike.get("k", 1.0)))
	_cross_slow_end()
	if not is_inside_tree():
		return
	if first and shots and not all:
		# shot three: the blow, as it lands
		var sh2: Array = _land_shot(b3, a3, att, on_life, melee)
		field.cam_shot(sh2[0], sh2[1], 0.0, DuelField3D.SHOT_FOV_CLOSE, true)
		field.cam_shot((sh2[0] as Vector3).lerp(sh2[1] as Vector3, STAGE_PUSH * 0.6), sh2[1], 0.5 / speed, DuelField3D.SHOT_FOV_CLOSE - 1.5)
		field.snap_camera()   # (what follows is put where the blow is on the screen now)
	if melee:
		sfx.play("slash")
		var at2 := field.world_to_stage(b3)
		var ang := randf_range(-0.9, -0.4)
		if at2.x < field.world_to_stage(a3).x:
			ang = PI - ang
		DuelFX.slash(fx_layer, at2, col, 160.0, ang, 0.28 / speed)
		DuelFX.slash(fx_layer, at2 + Vector2(10, 14), (st.hot as Color).lerp(Color.WHITE, 0.5), 128.0, ang + 0.25, 0.24 / speed)


## The phone shaking in the hand (Haptics; 14 November, Gary's yes to "the
## phone shake in every duel, not just the opening"): a big blow on a Totem
## (one that stops time: HIT_STOP_DAMAGE or more, a weakness struck, a
## critical) and on a duellist, harder as a Totem breaks, and a long one on
## the blow that ends the duel. Not in a film (the Night of the White Sky
## shakes it at its own moments, WhiteSky), nor in a duel nobody is watching
## (the simulator's, a watched duel run at speed).
func _buzz(kind: Array) -> void:
	if _filmed() or speed > 4.0 or not is_inside_tree():
		return
	Haptics.kind(kind)


## Whether the camera may take the cinematic shots: the touches on, a 3D
## field, and not a film.
func _cine() -> bool:
	return DuelRules.cinematic and field != null and not _filmed()


## Whether time may be slowed now: the touches on, a speed a person watches
## at (never the tests' autoplay, nor above Fastest), and nothing already
## slowing it (the finishing blow, another freeze).
func _may_slow() -> bool:
	return DuelRules.cinematic and speed <= 4.0 and not _time_busy and not _finished_slow \
		and mode != "over" and Engine.time_scale > 0.99 and is_inside_tree() and not _filmed() and not _summon_hurried


## Waits `ms` of real time (frames keep coming however slow the clock is).
func _real_wait(ms: int) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		if not is_inside_tree():
			return
		await get_tree().process_frame


## Runs the clock from `from` back up to full speed over `ms` of real time:
## the finishing blow's way back, shared by the hit-stop and the knockout.
## Leaves the clock alone if the duel has ended or been left meanwhile
## (fx_game_over and _exit_tree set it straight themselves).
func _time_ramp(from: float, ms: int) -> void:
	var gen := _time_gen
	var t0 := Time.get_ticks_msec()
	while true:
		if gen != _time_gen or not is_inside_tree():
			return
		var k := clampf((Time.get_ticks_msec() - t0) / float(maxi(1, ms)), 0.0, 1.0)
		Engine.time_scale = lerpf(from, 1.0, k * k)
		if k >= 1.0:
			break
		await get_tree().process_frame
	Engine.time_scale = 1.0


## Time slowed to `scale` for `hold_ms` of real time, then run back up over
## `ramp_ms`, the colour draining meanwhile: the freeze on a big blow (a
## blink) and the knockout's slow motion.
func _slow_time(scale: float, hold_ms: int, ramp_ms: int) -> void:
	if not _may_slow():
		return
	_time_busy = true
	var gen := _time_gen
	if field != null:
		field.slow_grade(true, 0.08 if hold_ms < 200 else 0.2)
	Engine.time_scale = scale
	await _real_wait(hold_ms)
	if gen == _time_gen and is_inside_tree():
		await _time_ramp(scale, ramp_ms)
	if field != null and is_inside_tree():
		field.slow_grade(false, 0.3)
	_time_busy = false


## The black bars at the top and bottom of the screen, eased in (`on`) or
## out: a Summon's, and the finishing blow's.
func _bars(on: bool) -> void:
	if overlay == null or not DuelRules.cinematic or _filmed():
		return
	if _letterbox == null:
		if not on:
			return
		_letterbox = Letterbox.new()
		_letterbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		overlay.add_child(_letterbox)
	overlay.move_child(_letterbox, overlay.get_child_count() - 1)   # (over whatever else is up)
	_letterbox.show_bars(on)


## The camera back home `delay` seconds after now, unless another move has
## taken it somewhere since (the next blow of a multi-hit attack, a Rite's
## picture, the next turn): so it stops bouncing home after every hit.
func _cam_home_soon(delay: float, dur: float = SHOT_OUT) -> void:
	if field == null:
		return
	var moves: int = field.cam_moves
	await pause(delay)
	if field != null and is_inside_tree() and field.cam_moves == moves:
		field.cam_home(dur / speed)


## The low hero shot of a Totem arriving (a call of tier HERO_TIER and up,
## an Ascension): a cut to the floor in front of it, looking up, then a
## rise to its eye line over `secs` with the lens punched; the caller sends
## the camera home after. 3D field, cinematic on, not in a film.
func _hero_shot(side: int, slot: int, secs: float, out_k: float = 1.0) -> void:
	if not _cine():
		return
	var start: Array = field.shot_hero(side, slot, 0.0, out_k)
	var top: Array = field.shot_hero(side, slot, 1.0, out_k)
	field.cam_shot(start[0], start[1], 0.0, DuelField3D.SHOT_FOV_HERO, true)
	field.cam_shot(top[0], top[1], secs / speed, DuelField3D.SHOT_FOV_HERO - 4.0)
	field.cam_punch(0.05)


# ================================================================ refresh ===

func _refresh() -> void:
	if game == null:
		return
	for side in 2:
		var p: DuelPlayer = game.players[side]
		for v in views[side]:
			v.set_totem(p.slots[v.slot])
			v.tags = _synergy_tags(v.totem)
		panels[side].active = game.current == side and not game.over
		panels[side].skill = DuelSkills.skill_name(game.skill_of(side))
		panels[side].skill_used = game.skill_used(side)
	_layout_hand()
	_update_highlights()
	cure_info = _cures()
	if field != null:
		field.cures = cure_info
	rival_hand.count = game.players[rival].hand.size()
	rival_hand.queue_redraw()
	if not _pinch and not game.over and game.turn > 0:
		for pl in game.players:
			if pl.life > 0 and pl.life <= pl.max_life * 0.3 and Music.has("duel_pinch"):
				_pinch = true
				Music.play(["duel_pinch"], 0.6)
				break
	var cur: DuelPlayer = game.players[game.current]
	var whose := "Your turn" if game.current == me and not _watching() else "%s turn" % _whose(cur.player_name)
	if game.turn > 0:
		turn_label.text = "TURN %d  ·  %s" % [game.turn, whose]
		# the chain (28 October): how many cards this turn, and the cheaper third
		if game.synergy.chain and cur.cards_played > 0:
			turn_label.text += "  ·  CHAIN %d" % cur.cards_played
			if cur.cards_played == DuelSynergy.CHAIN_AT - 1:
				turn_label.text += ": NEXT CARD -%d" % DuelSynergy.CHAIN_DISCOUNT
	arena_label.text = _arena_line()
	if speed_btn != null:
		speed_btn.text = _speed_text()
	var my_turn := mode == "main"
	if game.over:
		end_btn.state = "off"
	elif my_turn:
		end_btn.state = "glow" if not game.can_do_anything_but_end(me) and pending == "" else "on"
		end_btn.label = _end_label()
	else:
		end_btn.state = "wait"
	end_btn.wait_label = "WATCHING" if _watching() else ("%s TURN" % _whose(cur.player_name)).to_upper()
	if game.current == me and not _watching():
		end_btn.wait_label = "PLEASE WAIT"
	var mp: DuelPlayer = game.players[me]
	# (no Gift in this duel: no button, unless a Summon can be called from it)
	gift_btn.visible = not game.no_gift[me] or game.demigod_problem(me) == ""
	gift_btn.god = mp.patron()
	gift_btn.gift_name = Lore.GIFTS[mp.gift()].name
	gift_btn.used = mp.gift_used and not mp.favour_ready
	gift_btn.enabled = my_turn and (game.gift_problem(me) == "" or game.demigod_problem(me) == "")
	gift_btn.favour = clampf(mp.favour() / maxf(1.0, DuelRules.favour_max), 0.0, 1.0)
	gift_btn.favour_ready = mp.favour_ready
	gift_btn.favour_col = DuelFX.light(Lore.GODS[mp.patron()].element) if mp.patron() != "" and Lore.GODS.has(mp.patron()) else UITheme.GOLD


## What can cure the conditions on your own Totems (12 November, night,
## Gary: yes to "when you hold a card that would cure an effect, that badge
## could glow gold"): {totem uid: {condition id: {"level": 2 if you can do
## it now, 1 if you hold it but can't yet, "by": [names]}}}. Cures are the
## cards in your hand (a Rite that clears conditions, Healing Draught,
## Clarity Tonic, Cleansing Bell; an Ascension, which clears them all) and
## your Divine Gift while it's there to use (Dawn's Mercy, Regrowth's Body
## conditions). Never the rival's: their hand is hidden.
var cure_info := {}


func _cures() -> Dictionary:
	var out := {}
	if game == null or game.over or _watching():
		return out
	var p: DuelPlayer = game.players[me]
	var my_turn := mode == "main"
	for t in p.totems():
		var d := {}
		for id in DuelStatusMarks.effects_of(t):
			if not DuelConditions.is_condition(String(id)):
				continue
			var kind := DuelConditions.kind_of(String(id))
			var level := 0
			var by: Array = []
			for c in p.hand:
				var covers := false
				if c.is_rite():
					for e in c.def.get("effects", []):
						if e.op == "cure" and (String(e.get("kind", "all")) in ["all", kind]):
							covers = true
				elif c.is_ascension() and t.id() == String(c.def.get("ascends_from", "")):
					covers = true
				if not covers:
					continue
				var now := my_turn and game.phase_problem(_play_kind(c)) == "" \
					and (game.rite_problem(me, c, t) == "" if c.is_rite() else game.ascend_problem(me, c, t) == "")
				level = maxi(level, 2 if now else 1)
				if not by.has(c.card_name()):
					by.append(c.card_name())
			var g := p.gift()
			var gift_there := (not p.gift_used or p.favour_ready) and game.law != "ironvault"
			if gift_there and (g == "dawns_mercy" or (g == "regrowth" and kind == "body")):
				var gnow := my_turn and game.gift_problem(me, t if g == "dawns_mercy" else null) == ""
				level = maxi(level, 2 if gnow else 1)
				by.append(Lore.GIFTS[g].name)
			if level > 0:
				d[id] = {"level": level, "by": by}
		if not d.is_empty():
			out[t.uid] = d
	return out


func _watching() -> bool:
	var ai_flags: Array = spec.get("ai", [false, true])
	return ai_flags[me]


## What the big button does now: END TURN all turn long with phases off; with
## them on, on to the Clash, on to the second Main, or end the turn (Phase A).
## A tutorial step that says "end" ends it.
func _end_label() -> String:
	if not DuelRules.phases or _tutor_wants_end():
		return "END TURN"
	match game.next_phase(me):
		"clash":
			return "TO CLASH"
		"main2":
			return "MAIN II"
	return "END TURN"


func _tutor_wants_end() -> bool:
	if tutor == null or not tutor.gating():
		return false
	var step: Dictionary = tutor._current_do()
	return not step.is_empty() and String(step.get("do", "")) == "end"


## The line under a duellist's name on their plate: spec.plates (or the
## profile's "plate") when the story gives one (Corin is "Ashford"), else
## "Sworn to <god>", else "Unsworn" for the player only. "The Unsworn" is
## the player's name in the story, so a rival with no god (Bram, Dask) shows
## nothing there.
func _plate_line(side: int) -> String:
	var plates: Array = spec.get("plates", [])
	if side < plates.size():
		return String(plates[side])
	var p: DuelPlayer = game.players[side]
	if p.profile.has("plate"):
		return String(p.profile.plate)
	if p.patron() != "":
		return "Sworn to %s" % Lore.GODS[p.patron()].name
	var ai_flags: Array = spec.get("ai", [false, true])
	return "Unsworn" if side < ai_flags.size() and not ai_flags[side] else ""


## (29 November, Gary's yes) Your hand of cards down out of the way, below
## the screen's edge, while a Summon throws its blow (fx_summon, _summon_done).
var _hand_aside := false
const HAND_ASIDE := 330.0    # how far down it slides (design pixels)
const HAND_ASIDE_SECS := 0.4

func _layout_hand() -> void:
	var p: DuelPlayer = game.players[me]
	var keep := {}
	for hv in hand_views:
		keep[hv.card] = hv
	var fresh := []
	for c in p.hand:
		var hv: DuelViews.HandCard = keep.get(c)
		if hv == null:
			hv = DuelViews.HandCard.new(c)
			hv.size = HAND_CARD
			hv.pivot_offset = Vector2(HAND_CARD.x * 0.5, HAND_CARD.y)
			hv.tapped.connect(_on_hand_tapped)
			stage.add_child(hv)
			hv.position = Vector2(1500, 1120)
			hv.rotation = 0.5
		keep.erase(c)
		fresh.append(hv)
	for c in keep:
		keep[c].queue_free()
	hand_views = fresh
	# fan the cards in an arc
	var n := hand_views.size()
	var step := minf(HAND_CARD.x * 0.86, 820.0 / maxf(1.0, n - 1))
	var tilt := minf(3.2, 26.0 / maxf(1.0, n - 1))
	for i in n:
		var hv: DuelViews.HandCard = hand_views[i]
		var off := i - (n - 1) * 0.5
		var target := Vector2(FIELD_CX + off * step - HAND_CARD.x * 0.5, HAND_Y + off * off * 2.4)
		var rot := deg_to_rad(off * tilt)
		var sc := 1.0
		hv.z_index = i
		if hv.card == sel_card:
			target.y -= 74
			rot = 0.0
			sc = 1.1
			hv.z_index = 40
		var secs := 0.24
		if _hand_aside:
			target.y += HAND_ASIDE + absf(off) * 6.0   # (the ends of the fan a little further, so none peeps up)
			secs = HAND_ASIDE_SECS
		elif hv.position.y > HAND_Y + HAND_ASIDE * 0.5:
			secs = HAND_ASIDE_SECS   # (coming back up)
		if hv.position.distance_to(target) > 2 or absf(hv.rotation - rot) > 0.01 or absf(hv.scale.x - sc) > 0.01:
			var tw := hv.create_tween().set_parallel(true)
			tw.tween_property(hv, "position", target, secs / speed).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			tw.tween_property(hv, "rotation", rot, secs / speed).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			tw.tween_property(hv, "scale", Vector2(sc, sc), secs / speed).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		hv.attrs = p.attributes()
		hv.cost_shown = _card_cost(hv.card)
		hv.grace = game.grace_of(me, hv.card.id)
		hv.state = _hand_state(hv.card)
		if _watching():
			hv.state = "normal"


## The top centre of a hand card once it has risen out of the fan.
func _hand_anchor(hv) -> Vector2:
	var i := hand_views.find(hv)
	var n := hand_views.size()
	var step := minf(HAND_CARD.x * 0.86, 820.0 / maxf(1.0, n - 1))
	var off := i - (n - 1) * 0.5
	return Vector2(FIELD_CX + off * step, HAND_Y - 74 - 32)


## Where something the tutorial points at sits on the stage (design pixels).
## f: hand, card:<id>, slot:<n>, totem:<id>, foe:<id>, target:<id|life>,
## shield:<id> (what's left of a Totem's shield, on its plate),
## life, essence, end, move:<n>, detail (the card panel), die (the dice up
## now); anything else gives an empty rect.
func tutor_rect(f: String) -> Rect2:
	var kind := f.get_slice(":", 0)
	var arg := f.get_slice(":", 1) if f.contains(":") else ""
	match kind:
		"detail":
			if detail.visible:
				return Rect2(detail.position, detail.size)
		"die":
			if _rolloff != null:
				return Rect2(_rolloff.position, _rolloff.size)
			if _dice_view != null:
				var dc := _dice_view.position + _dice_view.die_center()
				return Rect2(dc - Vector2(150, 150), Vector2(300, 300))
		"hand":
			var r := Rect2()
			for hv in hand_views:
				var hr := Rect2(hv.position, hv.size * hv.scale)
				r = hr if r.size == Vector2.ZERO else r.merge(hr)
			return r
		"card":
			for hv in hand_views:
				if hv.card.id == arg:
					return Rect2(hv.position, hv.size * hv.scale)
		"slot":
			var v: DuelViews.TotemView = views[me][clampi(int(arg), 0, DuelRules.SLOTS - 1)]
			var foot := _foot(v)
			return Rect2(foot - Vector2(130, 150), Vector2(260, 200))
		"totem", "foe", "target":
			if kind == "target" and arg == "life":
				return tutor_rect("life")
			var sides := [me] if kind == "totem" else ([rival] if kind == "foe" else [rival, me])
			for side in sides:
				for v in views[side]:
					if v.totem != null and v.totem.id() == arg:
						if field != null and v.body_rect_3d.size != Vector2.ZERO:
							return v.body_rect_3d.grow(14)
						return Rect2(v.position, v.size)
		"shield":
			# (29 December, Gary: "When Bram says about the wall up in the battle
			# he could highlight where is shows how much of your shield can be
			# seen": the SHIELD number over its plate and the pale band on its bar)
			for side in [me, rival]:
				for v in views[side]:
					if v.totem != null and v.totem.id() == arg and v.totem.shield > 0 and v.shield_box.size != Vector2.ZERO:
						return (v.get_transform() * v.shield_box).grow(7)
			return tutor_rect("totem:" + arg)
		"life":
			var p: DuelViews.PlayerPanel = panels[rival]
			return Rect2(p.position + p.life_rect().position, p.life_rect().size).grow(8)
		"essence":
			var p2: DuelViews.PlayerPanel = panels[me]
			return Rect2(p2.position, p2.size)
		"ward":
			var wz: DuelViews.WardZone = ward_zones[rival if arg == "rival" else me]
			var n := maxi(1, game.players[rival if arg == "rival" else me].wards.size())
			return Rect2(wz.position + wz.card_rect(0).position, Vector2(94 * n, 109)).grow(6)
		"end":
			return Rect2(end_btn.position, end_btn.size)
		"band":
			if phase_band != null:
				return Rect2(phase_band.position, phase_band.size)
		"move":
			for b in actions.get_children():
				if b is ActionButton and String(b.get_meta("key", "")) == "move:" + arg:
					return Rect2(actions.position + b.position, b.size)
			if arg == "any":
				var r2 := Rect2()
				for b in actions.get_children():
					if b is ActionButton and String(b.get_meta("key", "")).begins_with("move:"):
						var br := Rect2(actions.position + b.position, b.size)
						r2 = br if r2.size == Vector2.ZERO else r2.merge(br)
				return r2
	return Rect2()


func _card_cost(c: DuelCard) -> int:
	if c.is_basic_totem():
		return game.call_cost(me, c)
	if c.is_summon():
		return game.summon_cost(me, c)
	# (28 October) what it costs now: a Law, the gods' grace, the chain
	if c.is_rite():
		return game.rite_cost(me, c)
	return game.card_cost(me, c)


func _hand_state(c: DuelCard) -> String:
	if c == sel_card:
		return "selected"
	var p: DuelPlayer = game.players[me]
	if _card_cost(c) > p.essence:
		return "unaffordable"
	if mode != "main":
		return "normal"
	if game.phase_problem(_play_kind(c)) != "":
		return "normal"   # not in this phase of the turn
	var ok := false
	match c.kind():
		"totem":
			ok = game.call_problem(me, c) == "" if c.is_basic_totem() else game.ascend_problem(me, c) == ""
		"rite":
			ok = game.rite_problem(me, c) == ""
		"ward":
			ok = game.ward_problem(me, c) == ""
		"summon":
			ok = game.summon_problem(me, c) == ""
		"relic":
			ok = game.relic_problem(me, c) == ""
	return "playable" if ok else "normal"


## The kind of action playing this card is, for the phase rules.
func _play_kind(c: DuelCard) -> String:
	if c.kind() == "totem":
		return "call" if c.is_basic_totem() else "ascend"
	return c.kind()


func _update_highlights() -> void:
	for side in 2:
		for v in views[side]:
			var h := ""
			if pending != "" or mode == "pick_slot":
				if v.totem != null and targets.has(v.totem):
					h = "target"
				elif v.totem == null and side == pick_side and targets.has(v.slot) and (pending == "call" or pending == "shift" or mode == "pick_slot"):
					h = "target"
				elif pending == "shift" and side == me and targets.has(v.slot) and v.totem != sel_totem:
					h = "target"
				elif pending == "call" and side == me and v.totem != null and sel_tributes.has(v.totem):
					h = "target"   # (a tribute's slot is free for the Totem it's given up for)
			if v.totem != null and v.totem == sel_totem:
				h = "selected"
			if h == "" and mode == "main" and side == me and v.totem != null and _has_usable_move(v.totem) and game.phase_problem("attack") == "":
				h = "ready"
			v.highlight = h
	panels[rival].targetable = targets.has(DuelGame.LIFE)
	panels[me].targetable = false


func _has_usable_move(t: DuelTotem) -> bool:
	for i in t.moves().size():
		if game.move_problem(me, t, i) == "":
			return true
	return false


# ============================================================== main mode ===

func begin_main() -> void:
	mode = "main"
	_clear_selection()
	_hide_detail()
	_refresh()
	_show_actions_default()
	_my_turns += 1
	if _my_turns == 1:
		_coach("call")
	elif _my_turns == 2:
		_coach("attack")
	_bark_if_lethal()


func _clear_selection() -> void:
	_previews.clear()
	sel_card = null
	sel_totem = null
	sel_move = -1
	sel_tributes = []
	sel_veiled = false
	pending = ""
	targets = []


func _respond(value) -> void:
	mode = "busy"
	_clear_selection()
	_set_hint("")
	_clear_actions()
	_hide_detail()
	_refresh()
	human.responded.emit(value)


func _set_hint(t: String) -> void:
	hint.text = t


## Keyboard and mouse on a computer: Esc or right-click cancels what's
## selected (or opens the duel menu), Space ends the turn.
func _unhandled_input(e: InputEvent) -> void:
	if mode == "over" or not is_visible_in_tree() or _held_start:
		return
	if banner_waiting:
		# the Law or the rule is up to be read: the interact key moves it on
		if e.is_action_pressed("interact") and not e.is_echo():
			tap_banner()
			get_viewport().set_input_as_handled()
		return
	if tutor != null and tutor.blocking:
		# an explanation is up: E, Space, Enter or a pad's A carries on, like a tap
		if e.is_action_pressed("interact"):
			tutor.tap()
			get_viewport().set_input_as_handled()
		return
	var cancel: bool = e.is_action_pressed("menu") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT)
	if cancel and tutor != null and tutor.gating() and mode == "main":
		tutor.nudge()   # no backing out of a lesson step
		get_viewport().set_input_as_handled()
		return
	if cancel:
		if mode == "main" and (pending != "" or sel_card != null or sel_totem != null):
			_back_out()
		elif e.is_action_pressed("menu"):
			lab_panel.visible = not lab_panel.visible
			if not lab_panel.visible:
				log_panel.visible = false
		get_viewport().set_input_as_handled()
	elif e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_SPACE:
		if mode == "main" and pending == "" and sel_card == null and sel_totem == null:
			_on_end_turn()
			get_viewport().set_input_as_handled()


## A right-click cancels wherever the pointer is. The cards and Totems keep
## clicks for themselves, so it's caught here, before they see it. So is the
## zoom (the cards and Totems would keep the wheel too).
func _input(e: InputEvent) -> void:
	# (16 December: every press counted, for the lesson's "nothing tapped
	# for six seconds" hint, DuelTutor._idle_hint)
	if (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed) or (e is InputEventKey and e.pressed and not e.echo) \
			or (e is InputEventJoypadButton and e.pressed):
		touches += 1
	if _summon_hurry_ok and not _summon_hurried and ((e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) \
			or (e is InputEventScreenTouch and e.pressed)):
		_summon_hurry()
		get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
		_unhandled_input(e)
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and badge_tap(e.position):
		get_viewport().set_input_as_handled()
		return
	_zoom_input(e)


## What a Totem's effects do, opened by tapping a badge over its head
## (DuelEffectTip; 12 November, evening, Gary: yes). Not while a target is
## being picked (that tap is for the Totem), nor over a panel, a card opened
## out, a line of a lesson or the Law's banner.
var tip: DuelEffectTip = null


func badge_tap(vp_pos: Vector2) -> bool:
	if field == null or game == null or mode == "over" or not is_visible_in_tree() or _held_start or banner_waiting:
		return false
	if pending != "" or (zoom != null and is_instance_valid(zoom)) or (tip != null and is_instance_valid(tip)):
		return false
	if (tutor != null and tutor.blocking) or _over_panel(vp_pos):
		return false
	var hit: Dictionary = field.badge_at(get_global_transform_with_canvas().affine_inverse() * vp_pos)
	if hit.is_empty():
		return false
	var slots_of: Array = game.players[int(hit.side)].slots
	var tt: DuelTotem = slots_of[int(hit.slot)] if int(hit.slot) < slots_of.size() else null
	if tt == null:
		return false
	sfx.play("card_flip")
	tip = DuelEffectTip.new()
	tip.screen = self
	tip.totem = tt
	tip.focus = String(hit.id)
	tip.mine = tt.owner == me
	tip.cures = cure_info.get(tt.uid, {})
	tip.anchor = hit.at
	tip.closed.connect(func() -> void: tip = null)
	add_child(tip)
	return true


var _touches := {}       # finger index -> where it is
var _spread := 0.0       # how far apart two fingers were (0: not pinching)
var _view_save := 0.0    # the zoom is saved once it has stopped changing for this long


## A little zoom on the 3D field (DuelField3D.zoom_by): the mouse wheel, a
## trackpad, or two fingers pinching. Not over the duel log or menu (they
## scroll), nor while a question or a card picker is up.
func _zoom_input(e: InputEvent) -> void:
	if field == null or not is_visible_in_tree() or _held_start:
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			_touches[e.index] = e.position
		else:
			_touches.erase(e.index)
		_spread = _touch_spread()
		return
	if e is InputEventScreenDrag:
		if _touches.has(e.index):
			_touches[e.index] = e.position
		var d := _touch_spread()
		if _spread > 0.0 and d > 8.0 and not _over_panel(e.position):
			_zoom_field(_spread / d)   # fingers apart: closer
		_spread = d
		return
	var factor := 0.0
	if e is InputEventMouseButton and e.pressed and (e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN):
		var notches: float = e.factor if e.factor > 0.0 else 1.0
		factor = pow(0.95, notches if e.button_index == MOUSE_BUTTON_WHEEL_UP else -notches)
	elif e is InputEventMagnifyGesture and e.factor > 0.0:
		factor = 1.0 / e.factor
	elif e is InputEventPanGesture:
		factor = exp(clampf(e.delta.y, -4.0, 4.0) * 0.04)
	if factor <= 0.0 or _over_panel(e.position):
		return
	_zoom_field(factor)
	get_viewport().set_input_as_handled()


func _touch_spread() -> float:
	var ps: Array = _touches.values()
	return (ps[0] as Vector2).distance_to(ps[1]) if ps.size() >= 2 else 0.0


func _over_panel(p: Vector2) -> bool:
	if mode == "over":
		return true
	for panel in [log_panel, lab_panel]:
		if panel != null and panel.is_visible_in_tree() and panel.get_global_rect().has_point(p):
			return true
	for c in overlay.get_children():
		if c is DuelViews.CardPicker or c is DuelViews.Dialog:
			return true
	if zoom != null and is_instance_valid(zoom):
		return true   # (the card opened out to read: no zooming the field under it)
	if tip != null and is_instance_valid(tip):
		return true   # (nor under an effect's words)
	return false


func _zoom_field(factor: float) -> void:
	field.zoom_by(factor)
	_view_save = 0.8


## (for the tests: clicks on a creature, off its plate, taken as its Totem's)
## How many times the player has pressed anything (mouse, finger, key, pad).
var touches := 0
var body_taps := 0
## (and: taps on something that can't be the target, told why and kept aiming)
var miss_told := 0

## A tap on the bare board changes your mind, like Cancel. Only a tap well
## clear of every slot, creature and the card panel counts, so a tap that
## just misses a target doesn't throw the choice away.
func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		return
	accept_event()
	var p: Vector2 = stage.get_global_transform_with_canvas().affine_inverse() * (get_global_transform_with_canvas() * e.position)
	# (16 December) a click on a creature is a click on its Totem, wherever
	# on it: its plate takes the clicks round its feet, and the rest of it
	# stands up out of the plate, onto what was the bare board
	if body_clicks and field != null and (mode == "main" or mode == "pick_slot") and not (detail.visible and Rect2(detail.position, detail.size).has_point(p)):
		var on = _body_under(p)
		if on != null:
			# (aiming, a click up one of your own creatures that isn't what's
			# being aimed at is left alone: only its plate picks it instead)
			if pending != "" and on.side == me and not targets.has(on.totem):
				return
			body_taps += 1
			_on_slot_tapped(on)
			return
	if mode != "main" or (pending == "" and sel_card == null and sel_totem == null):
		return
	if detail.visible and Rect2(detail.position, detail.size).has_point(p):
		return
	for side in 2:
		for v in views[side]:
			if Rect2(v.position, v.size).grow(40).has_point(p) or v.body_rect_3d.grow(40).has_point(p):
				return
	if tutor != null and tutor.gating():
		tutor.nudge()   # no backing out of a lesson step
		return
	_back_out()


## One step back: from a target to the Totem's moves, or drop what's picked.
func _back_out() -> void:
	if pending != "":
		_cancel_pending()
	else:
		_clear_selection()
		_hide_detail()
		_clear_actions()
		_show_actions_default()
		_refresh()


func _on_end_turn() -> void:
	if mode == "main":
		if tutor != null and not tutor.allows("end"):
			# the lesson wants something else; with phases on, moving on to the
			# Clash for an attack it asks for is fine (its steps were written
			# before the phases); with them off the button is only END TURN
			var kind := DuelHuman.tutor_step_kind(game, me, tutor._current_do())
			if not (DuelRules.phases and kind != "" and game.phase_problem(kind) != "" and game.next_phase(me) != "end"):
				tutor.nudge()
				return
			sfx.play("end_turn")
			_respond({"type": "next"})
			return
		# (with phases off the button always ends the turn: next_phase is "end")
		var ends := not DuelRules.phases or game.next_phase(me) == "end" or _tutor_wants_end()
		if tutor != null:
			tutor.did("end")
		sfx.play("end_turn")
		_respond({"type": "end"} if ends else {"type": "next"})


func _on_gift() -> void:
	if mode != "main":
		return
	if tutor != null and tutor.gating():
		tutor.nudge()
		return
	var mp: DuelPlayer = game.players[me]
	if mp.favour_ready:
		# full Favour (Phase D): the Gift again, or the god's Demigod, free
		_clear_selection()
		_clear_actions()
		_hide_detail()
		_menu_anchor = Vector2(-1, -1)
		_menu_beside = 0
		_add_note("Your Favour is full: %s. Either one empties it." % game.favour_offer_text(me))
		var g0: String = mp.gift()
		var gp := game.gift_problem(me)
		var gsub := DuelCards.gift_text(g0)
		if g0 == "unbound" and mp.gift_used:
			gsub = "Draw 3 cards and gain 1 Essence."
		_add_action(("%s again" if mp.gift_used else "%s") % Lore.GIFTS[g0].name, gsub if gp == "" else gp, 0, gp == "", _begin_gift, "gift")
		var dg := game.demigod_of(me)
		if dg != "":
			var dp := game.demigod_problem(me)
			_add_action("%s, free" % DuelCards.CARDS[dg].name, DuelCards.card_text(dg).trim_prefix("Descends, then returns to the heavens. ") if dp == "" else dp, 0, dp == "", _begin_demigod, "demigod")
		_show_cancel()
		_set_hint("Full Favour: choose what it brings.")
		_refresh()
		return
	_begin_gift()


func _begin_gift() -> void:
	var prob := game.gift_problem(me)
	if prob != "":
		_toast(prob)
		return
	var ts := game.gift_targets(me)
	var g: String = game.players[me].gift()
	_clear_selection()
	_clear_actions()
	_hide_detail()
	_menu_anchor = Vector2(-1, -1)
	_menu_beside = 0
	_add_note("%s: %s Once per duel." % [Lore.GIFTS[g].name, DuelCards.gift_text(g)])
	if ts.is_empty():
		_add_action("Use %s" % Lore.GIFTS[g].name, DuelCards.gift_text(g), 0, true,
			func() -> void: _respond({"type": "gift"}))
		_show_cancel()
		_set_hint(DuelCards.gift_text(g))
		_refresh()
		return
	pending = "gift"
	targets = ts
	_set_hint("%s: choose one of your Totems." % Lore.GIFTS[g].name)
	_show_cancel()
	_refresh()


## Full Favour spent on the god's Demigod (Phase D).
func _begin_demigod() -> void:
	var prob := game.demigod_problem(me)
	if prob != "":
		_toast(prob)
		return
	var dc := DuelCard.new(-1, game.demigod_of(me), me)
	_clear_actions()
	if not game.summon_needs_target(dc):
		_respond({"type": "demigod"})
		return
	pending = "demigod"
	targets = game.targetable(game.players[rival].totems())
	_set_hint("%s: choose the enemy Totem it strikes." % dc.card_name())
	_show_cancel()
	_refresh()


## Oaths (Phase D): open at the start of the duel and once mid-duel, not in a
## lesson or on the mirrors' board.
func _oaths_open() -> bool:
	return game != null and tutor == null and game.puzzle.is_empty() and not bool(spec.get("no_oaths", false))


func _oath_available() -> bool:
	if not _oaths_open() or game.phase_problem("oath") != "":
		return false
	for id in DuelGame.OATHS:
		if game.oath_problem(me, id) == "":
			return true
	return false


## The three Oaths, as choices.
func _offer_oaths() -> void:
	if mode != "main" or not _oaths_open():
		return
	_clear_selection()
	_clear_actions()
	_hide_detail()
	_menu_anchor = Vector2(-1, -1)
	_menu_beside = 0
	_add_note("Swear an Oath. Keep it and your win is worth more Resonance; it fills %d Favour now. Break it and it costs %d Life." % [DuelRules.oath_favour, DuelRules.oath_life_cost])
	for id in DuelGame.OATHS:
		var prob := game.oath_problem(me, id)
		var oid: String = id
		_add_action(String(DuelGame.OATHS[id].name), game.oath_text(id, me) if prob == "" else prob, 0, prob == "",
			func() -> void: _respond({"type": "oath", "oath": oid}), "oath:" + id)
	_show_cancel()
	_set_hint("Choose an Oath, or cancel.")
	_refresh()


func _on_panel_tapped(panel) -> void:
	if mode == "main" and pending != "" and targets.has(DuelGame.LIFE) and panel == panels[rival]:
		if tutor != null and not tutor.allows("target", DuelGame.LIFE):
			tutor.nudge()
			return
		if tutor != null:
			tutor.did("target", DuelGame.LIFE)
		_resolve(DuelGame.LIFE)
	elif tutor != null and tutor.gating() and mode == "main":
		tutor.nudge()


func _on_hand_tapped(hv) -> void:
	var c: DuelCard = hv.card
	if tutor != null and tutor.gating() and mode == "main" and (sel_card == c or not tutor.allows("card", c)):
		tutor.nudge()
		return
	_show_detail(c.id, {"attrs": game.players[me].attributes(), "cost": _card_cost(c), "grace": game.grace_of(me, c.id)})
	if mode != "main":
		return
	if tutor != null:
		tutor.did("card", c)
	sfx.play("card_lift")
	if sel_card == c:
		_clear_selection()
		_hide_detail()
		_clear_actions()
		_show_actions_default()
		_refresh()
		return
	_clear_selection()
	sel_card = c
	var p: DuelPlayer = game.players[me]
	_clear_actions()
	_menu_anchor = _hand_anchor(hv)
	_menu_beside = 0
	var ph := game.phase_problem(_play_kind(c))
	if ph != "":
		_add_note(ph)
		_refresh()
		return
	match c.kind():
		"totem":
			if c.is_basic_totem():
				var prob := game.call_problem(me, c)
				var need := game.tributes_needed(c)
				if prob != "":
					_add_note(prob)
				elif need > 0:
					_add_action("Call it with a Tribute", "Give up %s of your Totems on the field for it, as well as its Essence." % ("one" if need == 1 else "two"),
						game.call_cost(me, c), true, func() -> void: _begin_tribute(c, need), "tribute")
					if tutor != null:
						tutor.lesson("tribute", "That %s is a Legend. The big ones don't come for Essence alone: one of your Totems has to step down for it, into the discard, and its light goes into the new one. Choose who you can spare." % c.card_name(), "Tributes", "card:" + c.id)
				else:
					pending = "call"
					pick_side = me
					targets = p.empty_slots()
					_set_hint("Tap an empty slot to call %s." % c.card_name())
					_show_cancel()
					# veiled (Phase C): face down, for one more Essence
					if game.veils and game.call_cost(me, c) + 1 <= p.essence:
						var reveal := c.def.has("reveal")
						_add_action("Call it veiled", ("Face down, +1 Essence. Its Reveal springs when it's turned up." if reveal else "Face down, +1 Essence: your rival won't know what it is until it fights."),
							game.call_cost(me, c) + 1, true, func() -> void:
								sel_veiled = not sel_veiled
								_set_hint(("Veiled: tap an empty slot to call %s face down." if sel_veiled else "Tap an empty slot to call %s.") % c.card_name())
								if tutor != null:
									tutor.lesson("veiled", "Face down. Your rival sees a card back and nothing else, until it fights, it's struck, or your next Dawn comes. Some have a trick for the moment they're turned up.", "Veiled calls", ""), "veil")
			else:
				var prob := game.ascend_problem(me, c)
				if prob != "":
					_add_note(prob)
				else:
					pending = "ascend"
					targets = game.ascend_targets(me, c)
					_set_hint("Tap %s to Ascend it." % DuelCards.CARDS[c.def.ascends_from].name)
					_show_cancel()
		"rite":
			var prob := game.rite_problem(me, c)
			if prob != "":
				_add_note(prob)
			elif game.rite_needs_target(c):
				pending = "rite"
				targets = game.rite_targets(me, c).filter(func(t): return game.rite_problem(me, c, t) == "")
				_set_hint("Choose a target for %s." % c.card_name())
				_show_cancel()
			else:
				_add_action("Cast %s" % c.card_name(), DuelCards.card_text(c.id), c.cost(), true,
					func() -> void: _respond({"type": "rite", "card": c}))
		"ward":
			var prob := game.ward_problem(me, c)
			if prob != "":
				_add_note(prob)
			else:
				_add_action("Set face down", DuelCards.TRIGGER_TEXT.get(c.def.trigger, "") + ".", c.cost(), true,
					func() -> void: _respond({"type": "ward", "card": c}))
		"relic":
			var prob := game.relic_problem(me, c)
			if prob != "":
				_add_note(prob)
			else:
				pending = "relic"
				targets = game.relic_targets(me)
				_set_hint("Tap the Totem to carry the %s." % c.card_name())
				_show_cancel()
				if tutor != null:
					tutor.lesson("relic", "A Relic. Hang it on one of yours and it stays, as long as the Totem does. Give it to one that'll last: when it falls, the Relic goes down with it.", "Relics", "card:" + c.id)
		"summon":
			var prob := game.summon_problem(me, c)
			if prob != "":
				_add_note(prob)
			elif game.summon_needs_target(c):
				pending = "summon"
				targets = game.players[rival].totems()
				_set_hint("Choose the enemy Totem %s will strike." % c.card_name())
				_show_cancel()
			else:
				_add_action("Call down %s" % c.def.name.get_slice(",", 0), DuelCards.card_text(c.id), game.summon_cost(me, c), true,
					func() -> void: _respond({"type": "summon", "card": c}))
	_refresh()


func _on_slot_tapped(v) -> void:
	if tutor != null and tutor.gating() and mode == "main":
		var ok := false
		if pending == "call" and v.side == me and v.totem == null and targets.has(v.slot):
			ok = tutor.allows("slot", v.slot)
			if ok:
				tutor.did("slot", v.slot)
		elif pending != "" and pending != "call" and pending != "shift" and v.totem != null and targets.has(v.totem):
			ok = tutor.allows("target", v.totem)
			if ok:
				tutor.did("target", v.totem)
		elif pending == "" and v.totem != null and v.side == me:
			ok = tutor.allows("totem", v.totem)
			if ok:
				tutor.did("totem", v.totem)
		if not ok:
			tutor.nudge()
			return
	if v.totem != null and not (pending != "" and targets.has(v.totem)):
		if v.totem.face_down and v.side != me:
			_toast("A veiled Totem: you'll know it when it fights")
		else:
			var opts := {"hp_left": v.totem.hp_left(), "attrs": v.totem.attrs}
			_show_detail(v.totem.id(), opts)
	if mode == "pick_slot":
		if v.side == pick_side and v.totem == null and targets.has(v.slot):
			var s: int = v.slot
			mode = "busy"
			targets = []
			_set_hint("")
			_refresh()
			human.responded.emit(s)
		return
	if mode != "main":
		return
	if pending != "":
		match pending:
			"call":
				if v.side == me and targets.has(v.slot) and (v.totem == null or sel_tributes.has(v.totem)):
					var act := {"type": "call", "card": sel_card, "slot": v.slot}
					if not sel_tributes.is_empty():
						act["tributes"] = sel_tributes.duplicate()
					if sel_veiled:
						act["veiled"] = true
					_respond(act)
					return
			"shift":
				if v.side == me and v.slot != sel_totem.slot:
					_respond({"type": "shift", "totem": sel_totem, "slot": v.slot})
					return
			_:
				if v.totem != null and targets.has(v.totem):
					_resolve(v.totem)
					return
	if v.totem != null and v.side == me:
		_select_totem(v.totem)
	elif body_clicks and pending == "move" and v.side != me and sel_totem != null:
		# (16 December, Gary: "Sometimes when you click on enemy to attack it
		# goes back to chose move": a tap on an enemy the move can't be aimed
		# at, or on an empty place across the Circle, was taken as a change of
		# mind. It's told why now, and the move is still being aimed.)
		miss_told += 1
		sfx.play("ui_back")
		_toast(_why_not_target(v))
	elif pending != "":
		_cancel_pending()


## Why the move being aimed can't be aimed at this place across the Circle.
func _why_not_target(v) -> String:
	var att: DuelTotem = sel_totem
	var rival_name: String = game.players[rival].player_name
	if att.move_target(sel_move) == "ally":
		return "That move is for one of your own Totems."
	if v.totem == null:
		if targets.has(DuelGame.LIFE):
			return "Nothing stands there. Tap %s's Life to strike at it." % rival_name
		return "Nothing stands there. Tap a glowing Totem."
	var tt: DuelTotem = v.totem
	if tt.boons.has("veiled"):
		return "%s is Veiled: nothing can single it out yet." % tt.card_name()
	if att.has_status("rooted"):
		return "%s is Rooted: it can only strike what's straight across from it." % att.card_name()
	if att.has_status("charmed"):
		return "%s is Charmed: it won't strike that side." % att.card_name()
	if att.has_status("terrified"):
		return "%s is Terrified of %s, and won't go near it." % [att.card_name(), tt.card_name()]
	if att.has_status("enraged"):
		return "%s is Enraged: it goes for the enemy with the most HP." % att.card_name()
	return "%s can't reach %s with that move. Tap a glowing Totem." % [att.card_name(), tt.card_name()]


## Choosing the Totems given up for a Tribute call (Phase B), then the slot.
func _begin_tribute(c: DuelCard, need: int) -> void:
	var p: DuelPlayer = game.players[me]
	mode = "busy"
	_clear_actions()
	var picker := DuelViews.CardPicker.new().setup("Give up %s for %s" % ["one Totem" if need == 1 else "two Totems", c.card_name()], p.totems(), need, need)
	picker.cancellable = true
	overlay.add_child(picker)
	var chosen: Array = await picker.done
	picker.queue_free()
	mode = "main"
	if chosen.size() != need:
		_clear_selection()
		_show_actions_default()
		_refresh()
		return
	sel_card = c
	sel_tributes = chosen
	pending = "call"
	pick_side = me
	targets = p.empty_slots()
	for t in chosen:
		targets.append((t as DuelTotem).slot)
	_set_hint("Tap the slot for %s: an empty one, or one you're giving up." % c.card_name())
	_show_cancel()
	_refresh()


## The discard pile, read (Phase B): every card in it, nothing to pick.
func _on_discard_tapped(panel) -> void:
	var p: DuelPlayer = panel.player
	if p == null or p.discard.is_empty() or mode == "busy" or mode == "respond" or mode == "pick_slot":
		return
	sfx.play("ui_select")
	var was := mode
	mode = "busy"
	var picker := DuelViews.CardPicker.new().setup("%s discard (%d)" % [_whose(p.player_name), p.discard.size()], p.discard.duplicate(), 0, 0)
	picker.look_only = true
	overlay.add_child(picker)
	await picker.done
	picker.queue_free()
	mode = was
	_refresh()


func _resolve(target) -> void:
	match pending:
		"ascend":
			_respond({"type": "ascend", "card": sel_card, "target": target})
		"rite":
			_respond({"type": "rite", "card": sel_card, "target": target})
		"summon":
			_respond({"type": "summon", "card": sel_card, "target": target})
		"move":
			_respond({"type": "attack", "attacker": sel_totem, "move": sel_move, "target": target})
		"gift":
			_respond({"type": "gift", "target": target})
		"demigod":
			_respond({"type": "demigod", "target": target})
		"relic":
			_respond({"type": "relic", "card": sel_card, "target": target})


func _cancel_pending() -> void:
	if tutor != null and tutor.gating():
		tutor.nudge()
		return
	sfx.play("ui_back")
	var t := sel_totem
	_clear_selection()
	if t != null:
		_select_totem(t)
		return
	_hide_detail()
	_clear_actions()
	_show_actions_default()
	_refresh()


func _select_totem(t: DuelTotem) -> void:
	sfx.play("ui_select")
	_clear_selection()
	sel_totem = t
	_show_detail(t.id(), {"hp_left": t.hp_left(), "attrs": t.attrs})
	_clear_actions()
	var tv: DuelViews.TotemView = views[me][t.slot]
	if field != null:
		_menu_anchor = _center(tv)
		_menu_beside = -1 if t.slot == 2 else 1
	else:
		_menu_anchor = _center(tv) - Vector2(0, 118)
	var ready := game.ready_problem(me, t)
	var ph := game.phase_problem("attack")
	if ready != "":
		_add_note(ready)
	elif ph != "":
		_add_note(ph)
	for i in t.moves().size():
		var mv := t.move(i)
		var prob := game.move_problem(me, t, i)
		if prob == "" and ph != "":
			prob = ph
		var sub := DuelCardFace.move_detail(mv)
		var dmg := int(mv.get("damage", 0))
		var title: String = mv.name
		if not mv.has("fate") and dmg > 0:
			title += "  —  %d" % (dmg + t.damage_bonus(i) + (DuelRules.wrath_bonus if game.players[me].wrath else 0))
		elif mv.has("fate"):
			title += "  —  d20"
		if mv.has("bond"):
			var pn: String = DuelCards.CARDS[mv.bond].name if DuelCards.CARDS.has(mv.bond) else String(mv.bond)
			sub = "Bond with %s. %s" % [pn, sub]
		elif mv.has("relic"):
			sub = "From the %s. %s" % [DuelCards.CARDS[mv.relic].name, sub]
		elif mv.get("tempered", false):
			sub = "Tempered. %s" % sub
		if ready == "" and prob != "":
			sub = prob
		var idx := i
		_add_action(title, sub, t.move_cost(i), prob == "", func() -> void: _choose_move(t, idx), "move:%d" % i)
	# its stance (Phase A): what a ready Totem does with its turn instead of striking
	if game.phase_problem("stance") == "":
		var offered := false
		for st in ["guard", "rest", "strike"]:
			if st == t.stance or game.stance_problem(me, t, st) != "":
				continue
			var stance := String(st)
			var title := ""
			var sub := ""
			match stance:
				"guard":
					title = "Guard"
					sub = "Turns half of every blow aside until your next turn. It makes no attack."
				"rest":
					title = "Rest"
					sub = "Mends %d now, and gives you %d Essence at your next turn. No attack or Shift this turn." % [DuelRules.rest_heal, DuelRules.rest_essence]
				_:
					continue   # (a stance holds for the turn: there's no going back to Strike)
			_add_action(title, sub, 0, true, func() -> void: _respond({"type": "stance", "totem": t, "stance": stance}), "stance:" + stance)
			offered = true
		if offered and tutor != null:
			# (16 December, the critic's table, i: how long a stance lasts and
			# how much Rest mends were missing)
			tutor.lesson("stance", ["Every Totem stands in a stance, and you set it, till your turn comes round again. Strike fights. Guard turns half of every blow aside, but doesn't attack.",
				"Rest mends it %s and pays you an Essence next turn. A choice is only a choice when it costs you something." % _in_words(DuelRules.rest_heal)], "Stances", "")
	if game.phase_problem("shift") == "" and game.shift_problem(me, t, (t.slot + 1) % DuelRules.SLOTS) == "":
		var sc := game.shift_cost(me)
		_add_action("Shift", "Move to another place (swaps if taken).", sc, true, func() -> void:
			_clear_selection()
			sel_totem = t
			pending = "shift"
			pick_side = me
			targets = range(DuelRules.SLOTS).filter(func(s): return s != t.slot)
			_set_hint("Tap the slot to shift %s to." % t.card_name())
			_clear_actions()
			_menu_anchor = Vector2(-1, -1)
			_menu_beside = 0
			_show_cancel()
			_refresh())
	_set_hint("%s: choose a move." % t.card_name())
	_refresh()


func _choose_move(t: DuelTotem, i: int) -> void:
	if tutor != null and tutor.gating():
		if not tutor.allows("move", i):
			tutor.nudge()
			return
		tutor.did("move", i)
	var ts := game.attack_targets(me, t, i)
	if ts.size() == 1 and ts[0] is String and ts[0] == DuelGame.NONE:
		_respond({"type": "attack", "attacker": t, "move": i, "target": DuelGame.NONE})
		return
	sfx.play("ui_tap")
	sel_totem = t
	sel_move = i
	pending = "move"
	targets = ts
	_preview_targets(t, i)
	var life := ts.has(DuelGame.LIFE)
	var tk := t.move_target(i)
	if tk == "ally":
		_set_hint("Choose one of your Totems.")
	elif life:
		_set_hint("Choose a target, or tap %s's Life." % game.players[rival].player_name)
	else:
		_set_hint("Choose an enemy Totem.")
	_clear_actions()
	_menu_anchor = Vector2(-1, -1)
	_menu_beside = 0
	_show_cancel()
	_refresh()


## The damage preview (27 October): over each target while a move is being
## aimed, what the hit would do if nothing answers it (DuelGame.preview_attack).
var _previews := {}


func _preview_targets(t: DuelTotem, i: int) -> void:
	_previews.clear()
	if game == null or t.move_target(i) == "ally":
		return
	for tg in targets:
		var is_life: bool = tg is String and tg == DuelGame.LIFE
		if not is_life and not (tg is DuelTotem and (tg as DuelTotem).owner != me):
			continue
		var pv := game.preview_attack(me, t, i, tg)
		if int(pv.hi) <= 0 and not bool(pv.fate):
			continue
		# (28 October) the reaction this blow would set off, named on the chip
		if tg is DuelTotem and game.synergy.react:
			var rx := DuelSynergy.reaction_for(tg, t.element())
			if not rx.is_empty():
				pv["reaction"] = String(rx.name)
		_previews["life" if is_life else tg] = pv


## The words on a preview chip, and their colour.
func preview_words(pv: Dictionary) -> Array:
	var dmg := ("-%d" % int(pv.hi)) if int(pv.lo) == int(pv.hi) else ("-%d to -%d" % [int(pv.lo), int(pv.hi)])
	if bool(spec.get("preview_plain", false)):
		return [dmg, Color.WHITE]   # (a riddle: working out what wins is the point)
	if pv.has("reaction"):
		dmg += "  ·  %s" % String(pv.reaction).to_upper()
	if bool(pv.lethal):
		return ["%s  ·  WINS" % dmg, Color("ffd36b")]
	if float(pv.lethal_chance) > 0.0:
		return ["%s  ·  %d%% TO WIN" % [dmg, int(round(float(pv.lethal_chance) * 100))], Color("ffd36b")]
	if bool(pv.ko):
		return ["%s  ·  KO" % dmg, Color("ff8a70")]
	if float(pv.ko_chance) > 0.0:
		return ["%s  ·  KO %d%%" % [dmg, int(round(float(pv.ko_chance) * 100))], Color("ffb08a")]
	return [dmg, Color.WHITE]


# ============================================================ action list ===

func _clear_actions() -> void:
	for c in actions.get_children():
		actions.remove_child(c)
		c.queue_free()
	actions.size = Vector2.ZERO


func _show_actions_default() -> void:
	_clear_actions()
	_menu_anchor = Vector2(-1, -1)
	_menu_beside = 0
	var p: DuelPlayer = game.players[me]
	var any := false
	for t in p.totems():
		if _has_usable_move(t):
			any = true
	if not DuelRules.phases:
		# one free Main: attack and play in any order (the words from before the phases)
		if any:
			_set_hint("Tap a glowing Totem to attack, or a glowing card to play it.")
		elif game.can_do_anything_but_end(me):
			_set_hint("Tap a glowing card in your hand to play it.")
		else:
			_set_hint("Nothing left to do: end your turn.")
	else:
		match game.phase:
			"clash":
				_set_hint("The Clash: tap a glowing Totem to attack." if any else "Nothing can attack: move on.")
			"main2":
				_set_hint("A last breath: a Rite or a Shift, or end your turn." if game.can_do_anything_but_end(me) else "Nothing left to do: end your turn.")
			_:
				if game.can_do_anything_but_end(me):
					_set_hint("Tap a glowing card to play it, or a Totem to set its stance." if any else "Tap a glowing card in your hand to play it.")
				elif any:
					_set_hint("Set your stances, or on to the Clash.")
				else:
					_set_hint("Nothing left to do: end your turn.")
	if not DuelRules.phases or game.phase == "main":
		# the Oath at the start of the duel (Phase D): offered on the first turn
		if game.own_turns(me) <= 1 and _oath_available():
			_add_action("Swear an Oath", "Now, and once more mid-duel.", 0, true, _offer_oaths, "oath")


func _show_cancel() -> void:
	_menu_anchor = Vector2(-1, -1)
	_menu_beside = 0
	var b := UITheme.button("Cancel", false, 300)
	b.custom_minimum_size = Vector2(340, 76)
	b.pressed.connect(_cancel_pending)
	actions.add_child(b)
	_queue_place()


func _add_note(t: String) -> void:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UITheme.sb(Color(0.03, 0.035, 0.07, 0.94), UITheme.GOLD_DIM, 14, 2, 14))
	var l := UITheme.label(t, 23, UITheme.TEXT)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(340, 0)
	pc.add_child(l)
	actions.add_child(pc)
	_queue_place()


func _add_action(title: String, sub: String, cost: int, enabled: bool, cb: Callable, key: String = "") -> void:
	var b := ActionButton.new()
	b.title = title
	b.sub = sub
	b.cost = cost
	b.enabled = enabled
	b.set_meta("key", key)
	b.custom_minimum_size = Vector2(384, 96)
	b.pressed.connect(func() -> void:
		if tutor != null and tutor.gating() and not tutor.allows("button", key):
			tutor.nudge()
			return
		if b.enabled:
			sfx.play("ui_tap")
			cb.call()
		else:
			sfx.play("ui_error"))
	actions.add_child(b)
	_queue_place()


func _queue_place() -> void:
	if not _place_queued:
		_place_queued = true
		_place_actions.call_deferred()


## Puts the command buttons above what was tapped (or docks them on the right
## while a target is being picked) and pops them in.
func _place_actions() -> void:
	_place_queued = false
	if actions.get_child_count() == 0:
		return
	actions.size = Vector2.ZERO
	var sz := actions.get_combined_minimum_size()
	actions.size = sz
	if _menu_anchor.x < 0.0:
		# (kept inside the screen's right edge, however wide the buttons are)
		# (and a tall stack rises so it ends above the Gift and the turn button)
		actions.position = Vector2(minf(DOCK_POS.x, DESIGN.x - sz.x - 12.0) + _edge, clampf(820.0 - sz.y, 92.0, DOCK_POS.y))
		actions.pivot_offset = Vector2(sz.x * 0.5, 0)
	elif _menu_beside != 0:
		var x := _menu_anchor.x + 150.0 if _menu_beside > 0 else _menu_anchor.x - 150.0 - sz.x
		x = clampf(x, 432.0, 1572.0 - sz.x)
		var y := clampf(_menu_anchor.y - sz.y * 0.5, 92.0, 770.0 - sz.y)
		actions.position = Vector2(x, y)
		actions.pivot_offset = Vector2(0.0 if _menu_beside > 0 else sz.x, sz.y * 0.5)
	else:
		var x := clampf(_menu_anchor.x - sz.x * 0.5, 432.0, 1572.0 - sz.x)
		var y := maxf(92.0, _menu_anchor.y - sz.y)
		actions.position = Vector2(x, y)
		actions.pivot_offset = Vector2(sz.x * 0.5, sz.y)
	actions.scale = Vector2(0.86, 0.86)
	actions.modulate.a = 0.0
	var tw := actions.create_tween().set_parallel(true)
	tw.tween_property(actions, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(actions, "modulate:a", 1.0, 0.12)


func _show_detail(id: String, opts: Dictionary = {}) -> void:
	var was := detail.visible
	detail.show_card(id, opts)
	detail.visible = true
	if not was:
		detail.position = _detail_pos() + Vector2(60, 0)
		detail.modulate.a = 0.0
		var tw := detail.create_tween().set_parallel(true)
		tw.tween_property(detail, "position", _detail_pos(), 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tw.tween_property(detail, "modulate:a", 1.0, 0.15)


func _hide_detail() -> void:
	detail.visible = false
	detail.card_id = ""


## The card panel opened out big, to read (29 October, Gary: "it makes it
## much bigger till you click off it so they can read it properly"; CardZoom).
var zoom: CardZoom = null


func open_zoom() -> void:
	if detail.card_id == "" or (zoom != null and is_instance_valid(zoom)) or mode == "over":
		return
	if tutor != null and tutor.blocking:
		return   # (a line of the lesson is up: it's read first)
	sfx.play("card_flip")
	zoom = CardZoom.new()
	zoom.screen = self
	zoom.card_id = detail.card_id
	zoom.opts = detail.opts.duplicate()
	zoom.from_rect = Rect2(stage.position + detail.position * stage.scale, detail.size * stage.scale)
	zoom.closed.connect(func() -> void: zoom = null)
	add_child(zoom)


func close_zoom() -> void:
	if zoom != null and is_instance_valid(zoom):
		zoom.close()


# =========================================================== human pickers ===

## The response window (Phase A): the rival's action is declared and hasn't
## landed; the answers in hand are offered, with a countdown and "Let it be".
## Options says when to ask: always (any answer held), only when one can be
## paid for, or never.
func begin_respond(event: Dictionary, cards: Array) -> void:
	var affordable := cards.filter(func(c): return game.answer_problem(me, c, event) == "")
	mode = "respond"
	_clear_selection()
	_clear_actions()
	_hide_detail()
	if tutor != null:
		await tutor.lesson("answer", "They've made their move, and it hasn't landed yet. That's your moment: an answer from your hand, a card played in the gap between the saying and the doing, or let it be. Six breaths, then it lands. Only some cards can be played as an answer; the ones that can say so.", "Answers", "")
	if field != null and _strike.get("shot", false):
		# (4 November) the camera comes off the attacker's shoulder while the
		# player chooses, so the whole board is there to read
		field.cam_focus(_strike.get("aim3", Vector3.ZERO), 0.3, 0.5 / speed)
	var strip := RespondStrip.new()
	strip.screen = self
	strip.setup(event, cards, affordable)
	overlay.add_child(strip)
	sfx.play("ui_select")
	var pick = await strip.done
	strip.queue_free()
	_respond(pick)


## Whether to ask the player at all (Options: always when an answer is held,
## only when one can be paid for, or never). Asked before the strip, so a
## "no" never has to be signalled to a controller that isn't listening yet.
func wants_respond(event: Dictionary, cards: Array) -> bool:
	if _watching():
		return false
	var setting := String(Game.settings.get("respond", "can"))
	if setting == "never":
		return false
	if setting == "can":
		return cards.any(func(c): return game.answer_problem(me, c, event) == "")
	return not cards.is_empty()


## "Corin's Cinderpup attacks your Brookfin": what's being answered.
func event_text(ev: Dictionary) -> String:
	var kind := String(ev.get("type", ""))
	var by := int(ev.get("by", rival))
	if kind == "attack" and ev.get("attacker") is DuelTotem:
		by = (ev.attacker as DuelTotem).owner
	var who: String = "You" if by == me else game.players[by].player_name
	var whose_: String = "your" if by == me else "%s's" % game.players[by].player_name
	match kind:
		"attack":
			var tg = ev.get("target")
			var at := "your Life" if by != me else "%s Life" % _whose(game.players[rival].player_name).to_lower()
			if tg is DuelTotem:
				at = ("your %s" if tg.owner == me else "%s %s" % [_whose(game.players[tg.owner].player_name).to_lower(), "%s"]) % tg.card_name() if tg.owner == me else "%s %s" % [_whose(game.players[tg.owner].player_name), tg.card_name()]
			return "%s %s attacks %s" % [whose_.capitalize() if by != me else "Your", (ev.attacker as DuelTotem).card_name(), at]
		"rite":
			var c: DuelCard = ev.get("card")
			if ev.get("answer", false):
				return "%s answer%s with %s" % [who, "" if by == me else "s", c.card_name()]
			return "%s call%s down %s" % [who, "" if by == me else "s", c.card_name()] if ev.get("summon", false) else "%s cast%s %s" % [who, "" if by == me else "s", c.card_name()]
		"call":
			return "%s call%s %s" % [who, "" if by == me else "s", (ev.called as DuelTotem).card_name()]
		"ward":
			return "%s set%s a Ward face down" % [who, "" if by == me else "s"]
		"ward_spring":
			return "%s Ward springs: %s" % [whose_.capitalize() if by != me else "Your", (ev.card as DuelCard).card_name()]
	return ""


func begin_pick_cards(prompt: String, items: Array, min_n: int, max_n: int, context: Dictionary) -> void:
	mode = "busy"
	var picker := DuelViews.CardPicker.new().setup(prompt, items, min_n, max_n, context.get("wards", []))
	overlay.add_child(picker)
	var chosen: Array = await picker.done
	picker.queue_free()
	human.responded.emit(chosen)


func begin_pick_slot(prompt: String, slots: Array, context: Dictionary) -> void:
	mode = "pick_slot"
	pick_side = rival if context.get("reason", "") == "move_foe" else me
	targets = slots
	_set_hint(prompt)
	_refresh()


func begin_reroll(info: Dictionary) -> void:
	mode = "busy"
	var b: Dictionary = info.bands[info.index]
	var res := DuelCards.outcome_text(int(b.get("damage", 0)), b.get("effects", []), "foe", b.get("text", "Miss"))
	var p: DuelPlayer = game.players[me]
	var d := DuelViews.Dialog.new().setup("You rolled %d: %s.\nSpend Fortune to re-roll? (%d left)" % [int(info.total), res, p.fortune_left],
		"Re-roll", "Keep it")
	overlay.add_child(d)
	var yes: bool = await d.answered
	d.queue_free()
	human.responded.emit(yes)


func begin_scry(card: DuelCard) -> void:
	mode = "busy"
	var d := DuelViews.Dialog.new().setup("Insight shows the top card of your deck.", "Keep it on top", "Send it to the bottom", card.id)
	overlay.add_child(d)
	var yes: bool = await d.answered
	d.queue_free()
	human.responded.emit(yes)


## Shows what the computer is about to do, so its turn can be followed.
func preview_ai_action(pi: int, a: Dictionary) -> void:
	match a.get("type", ""):
		"attack":
			var t: DuelTotem = a.attacker
			var v: DuelViews.TotemView = views[pi][t.slot]
			v.highlight = "selected"
			var tg = a.get("target")
			if tg is DuelTotem:
				views[tg.owner][tg.slot].highlight = "target"
			elif tg is String and tg == DuelGame.LIFE:
				panels[1 - pi].targetable = true
			await pause(AI_PREVIEW)
			panels[1 - pi].targetable = false
		"call", "rite", "summon", "ascend", "answer", "relic":
			if bool(a.get("veiled", false)):
				await pause(AI_PREVIEW)   # (a veiled call shows nothing)
				return
			var c: DuelCard = a.card
			_show_detail(c.id, {"cost": c.cost()})
			await pause(AI_PREVIEW)


# ================================================================ effects ===

func _view(t: DuelTotem) -> DuelViews.TotemView:
	return views[t.owner][t.slot]


func _center(v: Control) -> Vector2:
	if v is DuelViews.TotemView:
		if field != null:
			return field.body_stage(v.side, v.slot)
		return v.position + v.body_point()
	return v.position + v.size * Vector2(0.5, 0.36)


func _foot(v: DuelViews.TotemView) -> Vector2:
	if field != null:
		return field.foot_stage(v.side, v.slot)
	return v.position + v.foot_point()


## 3D positions for the field's effects (zero when the field is 2D).
func _body3(t: DuelTotem) -> Vector3:
	return field.body_world(t.owner, t.slot)


func _foot3(t: DuelTotem) -> Vector3:
	return field.foot_world(t.owner, t.slot)


## Plays a model clip on a Totem's slot (nothing happens for cut-outs).
func _clip(t: DuelTotem, want: String, speed_scale: float = 1.0, own: String = "") -> float:
	if field == null or t == null:
		return 0.0
	return field.play_clip(t.owner, t.slot, want, speed_scale, own)


## Where Life damage numbers pop: just right of the Life plate.
func _life_number_pos(pi: int) -> Vector2:
	var p: DuelViews.PlayerPanel = panels[pi]
	return p.position + Vector2(p.size.x + 120, 96)


func _life_center(pi: int) -> Vector2:
	var p: DuelViews.PlayerPanel = panels[pi]
	return p.position + p.life_rect().get_center()


func fx_start() -> void:
	if not _started and not game.puzzle.is_empty():
		# a set board (the Trial of Light) has no roll for the first turn
		_started = true
		await _opening_banners()
	await pause(0.1)


## "DUEL!", then the Law it's fought under and the story duel's own rule
## (spec.rule = [name, what it does]: Corin's Showboat in the Lantern Duel,
## Chapter 1's four). The Law and the rule are read at the player's own
## pace: each stays up until it's tapped (or E, Space, Enter, a pad's A),
## since a rule is a thing to know for the whole duel (Gary, 23 October:
## "when the battle starts and it shows Showboat you don't have long to read
## it"). Both are on the duel's Menu for the rest of the duel too.
func _opening_banners() -> void:
	sfx.play("duel_start")
	# (17 December, the afternoon review's 16b: a friendly game's rival who
	# starts on more Life says so on a line of its own, and the banner waits
	# to be read)
	var start_line := String(spec.get("start_line", ""))
	if start_line != "":
		await _banner("DUEL!", UITheme.GOLD, 2.2, 130, "", "Empty your rival's Life to win.\n" + start_line, true)
	else:
		await _banner("DUEL!", UITheme.GOLD, 0.9, 130, "", "Empty your rival's Life to win.")
	if game.law != "":
		var god: String = game.law if Lore.GODS.has(game.law) else ""
		await _banner(DuelLaws.law_name(game.law).to_upper(), UITheme.GOLD, 1.6, 72, god, DuelLaws.describe(game.law), true)
	var rule: Array = spec.get("rule", [])
	if rule.size() >= 2:
		await _banner(String(rule[0]).to_upper(), UITheme.GOLD, 2.2, 72, "", String(spec.get("rule_word", "Duel rule: ")) + String(rule[1]), true)


## A banner is up waiting for a tap (the Law or the duel's rule).
var banner_waiting := false
signal _banner_tapped


## Moves a waiting banner on (a tap on the screen, the interact key, or a
## test driving the duel).
func tap_banner() -> void:
	if banner_waiting:
		_banner_tapped.emit()


## Both duellists roll for the first turn, big in the middle of the Circle.
## In the Lantern Duel Bram's intro ends with "tap the die", and the roll
## waits for that tap.
func fx_rolloff(r0: int, r1: int) -> void:
	var names: Array = spec.get("names", ["You", "Rival"])
	var rv := DuelViews.RolloffView.new()
	rv.names = [names[me] if _watching() else "You", names[rival]]
	rv.position = Vector2(FIELD_CX - 560, 300)
	rv.size = Vector2(1120, 400)
	rv.die_tapped.connect(_on_die_tapped)
	fx_layer.add_child(rv)
	_rolloff = rv
	if not _started:
		_started = true
		# (a story duel's rule is read on its own, the dice out of the way)
		rv.visible = not spec.has("rule")
		await _opening_banners()
		rv.visible = true
		if tutor != null:
			rv.waiting = true
			await tutor.event("intro")   # ends with the player tapping their die
			rv.waiting = false
	var rattle := Sfx.has_file("dice_roll")
	if rattle:
		sfx.play("dice_roll")
	var steps := int(16 / maxf(1.0, speed * 0.7))
	for k in steps:
		rv.faces = [randi_range(1, 20), randi_range(1, 20)]
		rv.spin += 0.5
		if not rattle:
			sfx.play("click", 1.3 + randf() * 0.3)
		await pause(0.05)
	rv.faces = [r0 if me == 0 else r1, r1 if me == 0 else r0]
	rv.landed = true
	sfx.play("dice_land")
	for i in 2:
		var c := rv.position + rv.die_center(i)
		DuelFX.flash(fx_layer, c, Color(0.7, 0.6, 1.0), 200.0, 0.5 / speed)
		DuelFX.burst(fx_layer, c, Color(0.7, 0.6, 1.0), 14, 420.0, 12.0, 0.6, Vector2.ZERO, 180.0, Vector2.UP, speed)
	await pause(ROLLOFF_PAUSE)   # (the banner that follows says who goes first, and is read)
	_rolloff = null
	var tw := rv.create_tween()
	tw.tween_property(rv, "modulate:a", 0.0, 0.2 / speed)
	tw.tween_callback(rv.queue_free)
	if r0 == r1:
		await _banner("A TIE", UITheme.TEXT, 0.7, 72, "", "Both rolled %d. Roll again!" % r0)
		return
	var first: String = names[0] if r0 > r1 else names[1]
	var head := "YOU GO FIRST" if first == "You" else "%s GOES FIRST" % first.to_upper()
	await _banner(head, UITheme.GOLD, 1.0, 72, "", "Fate roll:  %s %d   ·   %s %d" % [names[0], r0, names[1], r1])


## The player tapped the roll-off dice (`on_die`: on their own die).
func _on_die_tapped(on_die: bool) -> void:
	if tutor == null or not tutor.gating():
		return
	if on_die and tutor.allows("die"):
		sfx.play("ui_select")
		tutor.did("die")
	else:
		tutor.nudge()


## Lessons for things on the table for the first time, before the player
## acts: an Ascension card they could play now.
func lessons_at_main() -> void:
	if tutor == null or game == null or game.over:
		return
	# the tiers, the first time a card above Spark is in the hand
	for c in game.players[me].hand:
		var card: DuelCard = c
		if card.tier() >= 2 and card.tier() < Lore.TIER_NAMES.size() and not Game.learned("tier"):
			# (3 December, the critic's 27: no word the player hasn't met ("Relic"),
			# fits a Rite as well as a Totem, and two boxes)
			await tutor.lesson("tier", ["That %s's a %s: %s of seven tiers, Spark up to Divine. Each tier costs more and does more, and a deck carries fewer of them." % [
				card.card_name(), Lore.TIER_NAMES[card.tier()], ["", "first", "second", "third", "fourth", "fifth", "sixth", "seventh"][card.tier()]],
				"The high ones aren't better. They're later."], "Tiers", "card:" + card.id)
			break
	for c in game.players[me].hand:
		var card: DuelCard = c
		if card.def.has("archetype") and not Game.learned("way"):
			# (Phase E: a way's card)
			await tutor.lesson("way", "That %s belongs to a way of playing: %s. It only works while %s of yours stands on the field. Every deck leans to a way; play to it and its cards play for you." % [
				card.card_name(), DuelArchetypes.arch_name(card.def.archetype), DuelArchetypes.need_text(card.def.archetype)], "Ways of playing", "card:" + card.id)
			break
	for c in game.players[me].hand:
		var card: DuelCard = c
		if card.is_summon():
			await tutor.lesson("summon", "That %s is a Summon. Not a Totem: a piece of something far bigger. It costs %d Essence, does one great thing, and goes back where it came from. Save it for when it counts." % [
				card.card_name(), game.summon_cost(me, card)], "Summons", "card:" + card.id)
			return
		if card.kind() == "totem" and not card.is_basic_totem() and game.ascend_problem(me, card) == "":
			var from_name: String = DuelCards.CARDS[card.def.ascends_from].name
			await tutor.lesson("ascend", "That %s is an Ascension: %s, grown up. Play it on your %s and it steps into the same slot, bigger, with everything it had. It costs Essence, so think about when." % [
				card.card_name(), from_name, from_name], "Ascension", "card:" + card.id)
			return


func fx_turn(pi: int) -> void:
	_hide_detail()
	_strike = {}
	if field != null:
		field.cam_home(0.8 / speed)
	_refresh()
	sfx.play("turn_mine" if pi == me else "turn_rival")
	var t := "YOUR TURN" if pi == me and not _watching() else ("%s turn" % _whose(game.players[pi].player_name)).to_upper()
	# (its TURN 5 is in the corner too: only YOUR TURN is counted for reading;
	# 4 November: a short sweep, the words up for their reading time and no
	# longer, the duel moving on as they slip away)
	await _banner(t, UITheme.MINE if pi == me else UITheme.THEIRS, 0.6, 96, "", "TURN %d" % game.turn, false, false)
	if pi == me:
		sfx.play("essence_gain")
		if tutor != null:
			tutor.begin_turn()
		if _my_turns == 0:
			_coach("start")
		await _ground_lesson()
		# (the story duels test, with the computer in the player's seat: a
		# memory that waited its turn comes now, as it does before a player acts)
		# (17 December: at his first play now, as a player's comes the first
		# time the table is his: _seat_acted)


## The story duels test, with the computer in the player's seat: he's about
## to play, so the table has been his (DuelTutor.acted: a memory that waited
## its turn comes the second time in a turn, as it does for a player).
func _seat_acted(pi: int) -> void:
	if pi == me and tutor != null and _watching():
		await tutor.acted()


## The turn moves into a phase (Phase A): the band, and a word for the player's own Clash.
func fx_phase(pi: int, p_phase: String) -> void:
	if phase_band != null:
		phase_band.set_phase(p_phase, pi == me)
	_refresh()
	if pi == me and not _watching():
		if p_phase == "clash" or p_phase == "main2":
			sfx.play("ui_select")
			_toast("THE CLASH" if p_phase == "clash" else "MAIN II")
		if p_phase == "main" and tutor != null and game.turn > 1:
			# (25 October, Gary: the one-line version "didn't make much
			# sense": four short lines now, the band lit while he says them)
			await tutor.lesson("phases", "See the little band under his plate? That's one turn, in six steps, left to right. The lit one is where you are now.", "The turn", "band")
			await tutor.lesson("phases_2", "The first two happen on their own: DAWN wakes anything that wakes at the start of a turn, then DRAW gives you a card.", "The turn", "band")
			await tutor.lesson("phases_3", "MAIN is yours: call Totems, set Wards, cast Rites. Then the CLASH: your Totems strike. MAIN II is a last chance for a Rite or a Shift if you've Essence left, and DUSK ends the turn.", "The turn", "band")
			await tutor.lesson("phases_4", "That's why a button goes dark sometimes. It isn't broken. It's just not the step of the turn for it.", "The turn", "band")


## A Totem takes a stance (Phase A): its badge, its pose on the field.
func fx_stance(t: DuelTotem) -> void:
	_refresh()
	var v := _view(t)
	v.flash = 0.5
	v.flash_color = Color("c7d2ff") if t.stance == "guard" else (Color("9fe8c0") if t.stance == "rest" else Color(1, 1, 1))
	# (29 October: the flash fades again; it used to stay, and a Totem set to
	# Guard or Rest stood washed pale until something else struck it)
	create_tween().tween_property(v, "flash", 0.0, 0.6 / speed)
	_strike = {}
	if field != null:
		field.set_stance(t.owner, t.slot, t.stance)
		# (29 October) Guard throws up a shield of light; Rest, a gentle mending
		if t.stance == "guard":
			DuelStrikeFX.shield(field, _foot3(t), Color("c7d2ff"), 1.2, 0.25 / speed)
		elif t.stance == "rest":
			field.status_ring(_foot3(t), Color("9fe8c0"), true)
	sfx.play("shift")
	await pause(0.25)


## An answer is played (Phase A): the card shown, a link of light from the
## answerer's plate to what it answers.
func fx_answer(pi: int, card: DuelCard, event: Dictionary, _depth: int) -> void:
	sfx.play("ward_spring")
	_refresh()
	_show_detail(card.id, {"cost": card.cost()})
	var who := "You answer" if pi == me else "%s answers" % game.players[pi].player_name
	var said := "%s with %s" % [who, card.card_name()]
	_toast(said)
	var from := _life_center(pi)
	var to := _event_point(event)
	DuelFX.lightning(fx_layer, from, to, DuelFX.light(card.element()), 0.55, 7.0)
	if field != null:
		_answer_motif(pi, card, event)
	if pi != me and tutor != null:
		await tutor.lesson("answered", "Answered. A card played against yours in the moment between the saying and the doing. You can do the same, when you hold one.", "Answers", "")
	await pause(_read(0.7, said))


## An answer on the 3D field (29 October): a circle of runes on its player's
## side, and what it does where it does it: a shield over what a blow was
## aimed at, ash to dull it, a wall, a rune seal on a Rite, a wave...
func _answer_motif(pi: int, card: DuelCard, event: Dictionary) -> void:
	var col := DuelFX.light(card.element())
	DuelStrikeFX.cast_sigil(field, field.plate_world(pi), col, 2.4, 0.8 / speed)
	var tg = event.get("target")
	var foot := field.plate_world(pi)
	if tg is DuelTotem and game.players[(tg as DuelTotem).owner].totems().has(tg):
		foot = _foot3(tg)
	elif event.get("attacker") is DuelTotem:
		foot = _foot3(event.attacker)
	match DuelFXStyle.answer_motif(card.def):
		"shield":
			DuelStrikeFX.shield(field, foot, col.lerp(Color("9fe8ff"), 0.5), 1.3, 0.3)
		"rune_seal":
			DuelStrikeFX.rune_seal(field, field.plate_world(1 - pi) + Vector3(0, 1.2, 0), col)
		"ash_veil":
			field.cloud(foot, Color(0.7, 0.66, 0.6), 0.9)
		"wall":
			field.wall_ring(foot, field.ahead_of(pi), card.element())
		"wave":
			field.wave(foot, field.ahead_of(pi), col)
		"haste":
			DuelStrikeFX.haste(field, foot, col)
		"essence":
			field.essence_motes(field.plate_world(pi), col)
		"cards":
			field.cards_fan(field.plate_world(pi), col)
		_:
			field.pillar(field.plate_world(pi), col, 3.5, 1.3, 0.7)


## A Relic hung on a Totem (Phase C).
func fx_relic(t: DuelTotem, card: DuelCard) -> void:
	var v := _view(t)
	_strike = {}
	sfx.play("ascend")
	DuelFX.flash(fx_layer, _center(v), DuelCardFace.RELIC_COL, 120.0, 0.4)
	DuelFX.rise(fx_layer, _foot(v), DuelCardFace.RELIC_COL, 120.0, 22)
	if field != null:
		# (29 October) the Relic glints down onto the Totem and its light rings it
		var rc := DuelFX.light(card.element()) if card.element() != "any" else DuelCardFace.RELIC_COL
		DuelStrikeFX.relic(field, _foot3(t), rc)
	_toast("%s carries the %s" % [t.card_name(), card.card_name()])
	_refresh()
	await pause(0.5)


## A veiled Totem turns face up (Phase C).
func fx_reveal(t: DuelTotem) -> void:
	_refresh()
	var v := _view(t)
	sfx.play("call_totem")
	DuelFX.shockwave(fx_layer, _foot(v), DuelFX.light(t.element()), 150.0, 0.45)
	_toast("Revealed: %s" % t.card_name())
	if tutor != null and t.owner != me:
		await tutor.lesson("revealed", "There. That's what was under the card. Something called face down shows itself when it fights, when it's struck, or at its owner's Dawn, and a few have a trick for that moment.", "Veiled calls", "")
	await pause(0.5)


## Two bonded Totems (Phase C): a thread of light between them.
func fx_bond(t: DuelTotem, partner: DuelTotem) -> void:
	var a := _center(_view(t))
	var b := _center(_view(partner))
	DuelFX.lightning(fx_layer, a, b, UITheme.GOLD, 0.5, 6.0)
	_toast("Bonded: %s" % String(t.bond.get("name", "")))
	if tutor != null and t.owner == me:
		tutor.lesson("bond", "Those two know each other. Some Totems fight better side by side: while both stand, they share a move, or something more. Keep the pair together.", "Bonds", "")
	_seen("bond", "Bonds", "Some Totems know each other: while both stand, they share a move, or something more.")


# ======================================================== synergy (28 October) ===
# DuelGame's hooks for the ways cards work together (DuelSynergy): each shows
# itself on the field, says what it did, and is taught the first time.

## The player's standing with every god (Standing: story choices, the patron).
func _player_standing() -> Dictionary:
	var out := {}
	for g in Lore.GODS.keys() + DuelSynergy.LESSER_GODS.keys():
		var v := Standing.value(String(g))
		if v != 0:
			out[g] = v
	return out


## Whose ground the duel is on (28 October): said once, the first time the
## player has a turn on a god's ground with someone there to say it.
func _ground_lesson() -> void:
	if game == null or not game.synergy.grace or _watching():
		return
	var gg := game.ground_god()
	if not DuelSynergy.is_god(gg):
		return
	var rv := DuelSynergy.rival_of(gg)
	var line := "This Circle is %s's ground. Every card answers to a god: its name's at the foot of the card. %s's cards are Graced here%s. A Graced Totem hits %d harder; any other Graced card costs %d less. The corner says whose ground it is." % [
		DuelSynergy.god_name(gg), DuelSynergy.god_name(gg),
		(", and %s's, her rival's, Shunned" % DuelSynergy.god_name(rv)).replace("her rival", "the rival") if rv != "" else "",
		DuelSynergy.GRACE_DAMAGE, DuelSynergy.GRACE_COST]
	_seen("ground", "The gods' grace", line)
	# (3 December, the critic's third review, 18: Bram's memory of the grounds
	# comes when it matters, the first time a card in the player's hand would
	# be Graced or Shunned here, in three boxes; the numbers stay on the How to
	# Duel page, above)
	if tutor != null and not Game.learned("ground") and _hand_feels_ground():
		var lines := [
			"Know whose ground you're standing on. Nobody told me that when I started, and it cost me a good few games.",
			"Every Circle stands on some god's ground; %s. A card on its own god's ground does better than it says. Graced, we call it." % _ground_short(gg),
			"On the ground of a god who quarrels with its own, it does less: Shunned. (A card's god is at its foot; the ground's is in the corner.)",
		]
		await tutor.lesson("ground", lines, "The gods' grace", "")


## Is a card in the player's hand Graced or Shunned on this ground?
func _hand_feels_ground() -> bool:
	for c in game.players[me].hand:
		if game.grace_of(me, (c as DuelCard).id) != 0:
			return true
	return false


## "this one's Solmaris's", for the grounds memory (Ashford's green: Ellowen's).
func _ground_short(gg: String) -> String:
	if _arena_name == "ashford":
		return "this one's Ellowen's, the Lantern Keeper's"
	return "this one's %s's" % DuelSynergy.god_name(gg)


## Whose ground this Circle is, for the ground lesson: Ashford's green is
## Ellowen's, the Lantern Keeper's; elsewhere, the god's name.
func _ground_whose(gg: String) -> String:
	if _arena_name == "ashford":
		return "Ashford's green is Ellowen's, the Lantern Keeper's: it's her festival the village keeps every new year"
	return "This one is %s's" % DuelSynergy.god_name(gg)


## Two or more of a family on one side, for the first time this duel.
func fx_kin(pi: int, family: String, totems: Array) -> void:
	var d: Dictionary = DuelSynergy.FAMILIES[family]
	var col := Color("ffd36b")
	for k in range(1, totems.size()):
		DuelFX.lightning(fx_layer, _center(_view(totems[k - 1])), _center(_view(totems[k])), col, 0.5, 5.0)
	_toast("%s together: %s" % [String(d.plural), String(d.trait)])
	story_bark("my_kin" if pi == me else "rival_kin")
	# (late, the follow-up's 4a: 46 words, "a Hound is a Hound" said over a
	# serpent and a salamander, and its "at your Dawn" put the Dawn memory in
	# front of it on the first turn of the first free duel)
	var line := _family_line(family)
	_seen("family", "Families", line)
	if tutor != null and pi == me:
		tutor.lesson("family", line, "Families", "")


## Bram's memory of a family, by its own name (the same words whether it
## comes as the two meet, fx_kin, or as the family's bonus first adds up).
func _family_line(family: String) -> String:
	var d: Dictionary = DuelSynergy.FAMILIES[family]
	return "%s together. A family looks out for its own: %s. Family runs across elements: fire or water, %s.\n(Tap a Totem to see its family.)" % [
		String(d.plural), String(d.get("plain", "%s, %s" % [String(d.trait), String(d.text)])), String(d.get("same", "a %s is a %s" % [String(d.name), String(d.name)]))]


## Two Totems of one element side by side, for the first time.
func fx_side(a: DuelTotem, b: DuelTotem) -> void:
	var col := DuelFX.light(a.element())
	DuelFX.lightning(fx_layer, _center(_view(a)), _center(_view(b)), col, 0.45, 5.0)
	_toast("Side by Side: +%d each" % DuelSynergy.SIDE_BONUS)
	var line := "Two %s Totems side by side. Same element, next to each other, and each hits %d harder. Where they stand matters: Shift them together if you can." % [
		Lore.element_name(a.element()), DuelSynergy.SIDE_BONUS]
	_seen("side", "Side by side", line)
	if tutor != null and a.owner == me:
		tutor.lesson("side", line, "Side by side", "")


## What added up on a blow (or a Dawn's healing), floated over who it helped.
func fx_synergy(att: DuelTotem, defn, parts: Array) -> void:
	var down := 0.0
	for part in parts:
		var amt := int(part.amount)
		var kind := String(part.kind)
		if kind == "reaction":
			continue   # (a reaction has its own banner, fx_reaction)
		# (Hardened and Shelter help the one being hit; the rest, the attacker)
		var helped: DuelTotem = defn if amt < 0 and kind in ["kin", "shelter"] and defn is DuelTotem else att
		var col := Color("9fe8c0") if kind in ["heal", "tend"] else (Color("ffd36b") if amt > 0 else Color("b9a4ff"))
		var word := ("+%d %s" % [amt, part.name]) if amt > 0 else ("%d %s" % [amt, part.name])
		if kind == "grace":
			col = Color("ffe9a8") if amt > 0 else Color("a87bd8")
		# over the Totem it helped, one under another (they drift up as they go)
		DuelViews.float_text(fx_layer, _center(_view(helped)) + Vector2(0, -80 + down), word, col, 26, DuelReading.secs(1.3, word))
		down += 30.0
		await _synergy_lesson(kind, String(part.name), att, defn, helped)
	await pause(0.25)


## The first time each kind of help is seen: Bram (or whoever teaches here) says what it is.
func _synergy_lesson(kind: String, what: String, att: DuelTotem, defn, helped: DuelTotem) -> void:
	var line := ""
	var id := ""
	match kind:
		"rally", "shelter", "tend":
			id = "beside"
			var helper := ""
			for o in game.neighbours(att if kind != "shelter" else defn):
				if o.has_keyword(kind):
					helper = o.card_name()
			# (late, the follow-up's 3: said of the rival's too: Nell's
			# Shellguard makes the Mossling beside it take ten less, and no
			# reason was given for the number)
			var does: String = {"shelter": "its neighbours take ten less from every blow", "rally": "its neighbours hit ten harder",
				"tend": "its neighbours mend ten at the start of its owner's turn"}[kind]
			line = "%s looks after whoever stands beside it: %s. Mind who stands next to what." % [helper if helper != "" else "That one", does]
			_seen("beside", "Side by side", "Shelter, Rally and Tend Totems help the Totems standing beside them.")
		"grace":
			var g := game.grace_of(att.owner, att.id())
			id = "graced" if g > 0 else "shunned"
			line = _grace_line(att.owner, att.id(), g)
			_seen(id, "The gods' grace", line)
		"kin", "heal":
			var fam := DuelSynergy.family_of(helped.id())
			if fam != "":
				id = "family"
				line = _family_line(fam)   # (late: it had its own older wording, "Shed Skin: that's Scaled Totems (Kinship)", met first by anyone who skipped the afternoon's games)
				_seen("family", "Families", line)
	if id == "" or tutor == null or helped == null or (helped.owner != me and id != "beside"):
		return
	await tutor.lesson(id, line, String({"beside": "Side by side", "graced": "The gods' grace", "shunned": "The gods' grace"}.get(id, "Families")), "")


## The words for a Graced or Shunned card.
func _grace_line(pi: int, id: String, g: int) -> String:
	var god := DuelSynergy.god_of(id)
	var why := game.grace_why(pi, id)
	var nm := String(DuelCards.CARDS[id].name)
	if g > 0:
		return "%s is Graced: %s. Every card answers to a god. Where that god rules, or when it's Pleased with you, its cards are stronger: a Totem hits %d harder, any other card costs %d less." % [
			nm, why if why != "" else DuelSynergy.god_name(god), DuelSynergy.GRACE_DAMAGE, DuelSynergy.GRACE_COST]
	return "%s is Shunned: %s. Where a card's god's rival rules, or when its god is Displeased with you, it's weaker: a Totem hits %d less, any other card costs %d more. Mind where you fight, and who you've crossed." % [
		nm, why if why != "" else DuelSynergy.god_name(god), DuelSynergy.GRACE_DAMAGE, DuelSynergy.GRACE_COST]


## A reaction: its name across the Circle in its colour, the hit Totem flaring.
func fx_reaction(t: DuelTotem, r: Dictionary) -> void:
	var col := Color(String(r.get("color", "ffd36b")))
	sfx.play("cast_mystic")
	var at := _center(_view(t))
	DuelFX.flash(fx_layer, at, col, 170.0, 0.4)
	DuelFX.burst(fx_layer, at, col, 30, 380.0)
	if field != null:
		field.flash_light(_body3(t) + Vector3(0, 1.2, 0), col, 5.0, 0.6, 6.0)
	var by := 1 - t.owner
	await _banner(String(r.name).to_upper() + "!", col, 0.55, 58, "", String(r.text))
	story_bark("my_reaction" if by == me else "rival_reaction")
	var line := "%s! %s Conditions aren't only harm: hit one with the right element and it turns into something else. How to Duel has every one." % [r.name, r.text]
	_seen("reaction", "Reactions", line)
	if tutor != null:
		await tutor.lesson("reaction", line, "Reactions", "")


## The chain: the cards a duellist has played this turn.
func fx_chain(pi: int, n: int) -> void:
	_refresh()
	if n == DuelSynergy.CHAIN_AT - 1:
		if pi == me and not _watching():
			_toast("Chain %d: your next card costs %d less" % [n, DuelSynergy.CHAIN_DISCOUNT])
		var line := "That's two cards this turn. The third card you play in a turn costs %d less Essence. Line them up: the cheap ones first, the dear one third." % DuelSynergy.CHAIN_DISCOUNT
		_seen("chain", "Chains and Combos", line)
		if tutor != null and pi == me:
			await tutor.lesson("chain", line, "Chains and Combos", "")
	elif n == DuelSynergy.CHAIN_AT:
		_toast("Chain %d!" % n)
		story_bark("my_chain" if pi == me else "rival_chain")


## A Combo card played third or later in a turn.
func fx_combo(pi: int, card: DuelCard) -> void:
	sfx.play("gift")
	_toast("Combo: %s" % card.card_name())
	# (16 December, the critic's 30: it said its rule twice: "Played as the
	# third card of your turn or later, it does more: played as the third
	# card or later this turn, it gives 20 more.")
	var does := DuelSynergy.combo_text(card.def).trim_prefix("Combo: ")
	var line := "%s is a Combo card. %s" % [card.card_name(), does.left(1).to_upper() + does.substr(1)]
	_seen("combo", "Chains and Combos", line)
	if tutor != null and pi == me:
		await tutor.lesson("combo", line, "Chains and Combos", "")


## A Graced or Shunned card is played (said once a duel for each card).
var _graced_said := {}

func fx_grace(pi: int, card: DuelCard, g: int) -> void:
	var key := "%d:%s" % [pi, card.id]
	if _graced_said.has(key):
		return
	_graced_said[key] = true
	var god := DuelSynergy.god_of(card.id)
	var what := ""
	if card.is_totem():
		what = "hits %d %s" % [DuelSynergy.GRACE_DAMAGE, "harder" if g > 0 else "less"]
	else:
		what = "cost %d %s" % [DuelSynergy.GRACE_COST, "less" if g > 0 else "more"]
	var gline := "%s by %s: %s" % ["Graced" if g > 0 else "Shunned", DuelSynergy.god_name(god), what]
	DuelViews.float_text(fx_layer, Vector2(FIELD_CX, NOTE_ABOVE_Y), gline, Color("ffe9a8") if g > 0 else Color("a87bd8"), 30, DuelReading.secs(1.6, gline))
	story_bark(("my_" if pi == me else "rival_") + ("graced" if g > 0 else "shunned"))
	var id := "graced" if g > 0 else "shunned"
	var line := _grace_line(pi, card.id, g)
	if pi == me:
		_seen(id, "The gods' grace", line)
		if tutor != null:
			await tutor.lesson(id, line, "The gods' grace", "")


## What a Totem has from the ways cards work together, for its plaque: its
## family's Kinship when it's live, SIDE with a neighbour of its element,
## GRACED or SHUNNED.
func _synergy_tags(t: DuelTotem) -> Array:
	var out := []
	if t == null or game == null or t.face_down:
		return out
	var fam := DuelSynergy.family_of(t.id())
	if fam != "" and game.kin_count(t) > 0:
		out.append([String(DuelSynergy.FAMILIES[fam].trait).to_upper(), Color("3a2a08"), Color("ffd36b")])
	if game.synergy.side:
		for o in game.neighbours(t):
			if o.element() == t.element():
				out.append(["SIDE", Color("10283a"), DuelFX.light(t.element())])
				break
	var g := game.grace_of(t.owner, t.id())
	if g != 0:
		out.append(["GRACED" if g > 0 else "SHUNNED", Color("2a2208") if g > 0 else Color("1e1230"), Color("ffe9a8") if g > 0 else Color("c9a6f0")])
	return out


## A Totem given up for a Tribute call: its light rises and goes.
## The ground's name and rule, under the turn count (Phase D).
func _arena_line() -> String:
	if game == null:
		return ""
	var a := game.arena_now()
	# (28 October) whose ground it is: that god's cards are Graced, its rival's Shunned
	var gg := game.ground_god() if game.synergy.grace else ""
	var ground := ("%s's ground" % DuelSynergy.god_name(gg)) if DuelSynergy.is_god(gg) else ""
	if a == "":
		return ground.to_upper()
	var nm := a.to_upper()
	if not game.terrain.is_empty():
		var left := int(game.terrain.left)
		nm += "  ·  %d TURN%s LEFT" % [left, "" if left == 1 else "S"]
	var line := "%s\n%s" % [nm, game.arena_rule_text()]
	if ground != "":
		line += "\n%s." % ground
	# the Circle's next event, counted down (27 October)
	var due := game.arena_event_in()
	if due > 0 and due <= 3 and game.turn > 0:
		line += "\n%s %s." % [game.arena_event_name(), "next turn" if due == 1 else "in %d turns" % due]
	return line


## The ground turns (Phase D): a Terrain Rite takes the Circle, or one fades.
func fx_terrain(a: String, why: String) -> void:
	var look := a if a != "" else _arena_name
	var col: Color = ARENA_MOTES.get(look, UITheme.GOLD)
	sfx.play("ascend")
	if field != null:
		field.change_arena(look, why != "fade")
	elif _arena != null:
		_arena.fade_to(_painting(look))
	if _arena != null:
		_arena.mote_col = col
	DuelFX.shockwave(fx_layer, Vector2(FIELD_CX, 476), col, 520.0, 0.8)
	if why == "fade":
		_toast("The ground fades: %s again" % look.capitalize())
	else:
		_toast("The ground turns: %s" % look.capitalize())
	_refresh()
	await pause(1.0)
	if tutor != null and why != "fade":
		await tutor.lesson("terrain", "The ground's changed under us. A Terrain Rite turns the Circle into another place for three turns, and that place's rule with it. Read the corner: it says what the ground does now.", "The Circle", "")


## The Circle's own rule acts (Phase D).
func fx_arena_rule(pi: int, rule: String, text: String) -> void:
	var col: Color = ARENA_MOTES.get(rule, UITheme.GOLD)
	if field != null:
		field.floor_wave(Vector3(0, 0.05, 0), col, 6.0, 0.6)
	# (4 December, the critic's fourth review, 18: across the field's middle it
	# ran over a Totem's name and number; above the field, under the rival's
	# hand, it's clear of them)
	DuelViews.float_text(fx_layer, Vector2(FIELD_CX, NOTE_ABOVE_Y), "%s: %s" % [rule.capitalize(), text], col, 28, DuelReading.secs(1.4, rule + " " + text))
	if tutor != null:
		await tutor.lesson("arena_rule", "Every Circle has a rule of its own, all duel long, for both of you. It's written in the corner under the turn. Ashford's green has none: that's why we learn there.", "The Circle", "")
	await pause(0.45)


## A duel skill works (27 October): its ribbon on the plate lights, and its
## name comes across the Circle with what it did.
func fx_skill(pi: int, id: String, line: String) -> void:
	_refresh()
	var pan: DuelViews.PlayerPanel = panels[pi]
	pan.skill_flash = 1.0
	var at := pan.position + pan.skill_rect.get_center()
	sfx.play("gift")
	DuelFX.flash(fx_layer, at, UITheme.GOLD, 110.0, 0.4)
	DuelFX.rise(fx_layer, at, UITheme.GOLD, 60.0, 14)
	var who := "YOUR SKILL" if pi == me and not _watching() else "%s SKILL" % _whose(String(game.players[pi].player_name)).to_upper()
	await _banner(DuelSkills.skill_name(id).to_upper(), UITheme.GOLD, 0.7, 56, "", "%s  ·  %s" % [who, line])
	story_bark("my_skill" if pi == me else "rival_skill")
	# (16 December, the critic's 6, k: it was a line in How to Duel that
	# nobody said. Where there's a teacher, Bram's memory of it.)
	if tutor != null and not _watching():
		await tutor.lesson("skills", "A skill's on the ribbon over each duellist's Life. It works once a duel, by itself. Beat someone and you learn theirs.\n(Tap a ribbon to read it.)", "Duel skills", "")
	else:
		_learn("skills", "Duel skills", "Every duellist has one skill, on their plate. It works once a duel, by itself.")


## Something the How to Duel manual covers has happened in a duel the player
## is in (not one they only watch): it can be read there from now on.
func _learn(id: String, group: String, text: String) -> void:
	if not _watching():
		Game.learn(id, group, "", text)


## Something the player has seen happen, for How to Duel's chapters (28
## October): kept under "seen:<id>", so the lesson of that id is still
## taught the first time a teacher is there to say it (DuelTutor.lesson).
func _seen(id: String, group: String, text: String) -> void:
	_learn("seen:" + id, group, text)


## Tapping a plate's skill ribbon: what the skill does.
func _on_skill_tapped(panel) -> void:
	var pi := panels.find(panel)
	if pi < 0 or game == null:
		return
	var id := game.skill_of(pi)
	if id == "":
		return
	sfx.play("ui_select")
	var used := game.skill_used(pi)
	var at := Vector2(panel.position.x + 24, panel.position.y + 196) if pi == rival else Vector2(panel.position.x + 24, panel.position.y - 196)
	_show_note("%s%s" % [DuelSkills.skill_name(id), "  (used)" if used else ""],
		"%s\n%s" % [DuelSkills.text(id), "Each skill works once a duel, by itself." if pi == me else "Their skill: it works once a duel, by itself."], at)


var _note: PanelContainer
var _note_tw: Tween


## A small note beside something tapped (a skill's words), gone after a few
## seconds or the next tap.
func _show_note(title: String, body: String, at: Vector2) -> void:
	if _note != null and is_instance_valid(_note):
		_note.queue_free()
	_note = PanelContainer.new()
	_note.add_theme_stylebox_override("panel", UITheme.sb(Color(0.03, 0.04, 0.08, 0.95), UITheme.GOLD_DIM, 16, 2, 18))
	_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	_note.add_child(v)
	v.add_child(UITheme.label(title.to_upper(), 22, UITheme.GOLD, "bold"))
	var b := UITheme.label(body, 24, UITheme.TEXT)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = Vector2(440, 0)
	v.add_child(b)
	stage.add_child(_note)
	_note.position = Vector2(clampf(at.x, 20.0, DESIGN.x - 520.0), clampf(at.y, 20.0, DESIGN.y - 200.0))
	_note.modulate.a = 0.0
	_note_tw = _note.create_tween()
	_note_tw.tween_property(_note, "modulate:a", 1.0, 0.2)
	_note_tw.tween_interval(DuelReading.secs(3.6, title + " " + body))
	_note_tw.tween_property(_note, "modulate:a", 0.0, 0.4)
	_note_tw.tween_callback(_note.queue_free)


## A duellist's Life has fallen to a quarter and their god sends them a card
## (27 October, Gary's "comeback card"): Rallying Light, once a duel.
func fx_comeback(pi: int, card: DuelCard) -> void:
	_refresh()
	var p: DuelPlayer = game.players[pi]
	var god := p.patron()
	var col: Color = DuelFX.light(Lore.GODS[god].element) if god != "" and Lore.GODS.has(god) else UITheme.GOLD
	var pan: DuelViews.PlayerPanel = panels[pi]
	var at := pan.position + pan.portrait_center()
	sfx.play("ascend")
	DuelFX.flash(fx_layer, at, col, 170.0, 0.5)
	DuelFX.shockwave(fx_layer, at, col, 260.0, 0.6)
	DuelFX.rise(fx_layer, at, col, 110.0, 26)
	if field != null:
		field.flash_light(field.life_world(pi), col, 7.0, 0.8)
	var giver := String(Lore.GODS[god].name) if god != "" and Lore.GODS.has(god) else "The Circle"
	var sub := "%s hears you. Its light heals and Empowers your Totems, and draws a card." % giver
	if pi != me or _watching():
		sub = "%s hears %s: a card for their hand." % [giver, p.player_name]
	await _banner("RALLYING LIGHT", col, 1.0, 64, "", sub)
	if pi == me:
		await fx_draw(pi, [card])
	story_bark("my_comeback" if pi == me else "rival_comeback")
	_learn("comeback", "Rallying Light", "When your Life first falls to a quarter, your god sends you Rallying Light, once a duel.")


## The Circle joins in (27 October): every few turns something happens to
## both sides (DuelGame.ARENA_EVENTS).
func fx_arena_event(_pi: int, a: String, ev_name: String, text: String) -> void:
	var col: Color = ARENA_MOTES.get(a, UITheme.GOLD)
	if a == "ashford":
		col = Color(1.0, 0.72, 0.35)   # the festival's lanterns
	sfx.play("ascend")
	if field != null:
		field.floor_wave(Vector3(0, 0.05, 0), col, 7.0, 0.9)
		field.flash_light(Vector3(0, 2.5, 0), col, 6.0, 1.0, 14.0)
	DuelFX.shockwave(fx_layer, Vector2(FIELD_CX, 476), col, 620.0, 0.9)
	await _banner(ev_name.to_upper(), col, 0.9, 60, "", text)
	story_bark("arena_event")
	# (16 December, the critic's 6, l: a banner, and then Bram only on
	# "Empowered". What the Circle did, said once.)
	if tutor != null and (not _watching() or Game.settings.get("debug_autoplay_memories", false)):
		var joins := "Every few turns the Circle itself joins in, by one rule for both sides. "
		if a == "ashford":
			joins += "On Ashford's green the festival lanterns flare: every Totem's next blow lands %s harder, and a fire Totem mends twenty." % _in_words(DuelRules.empowered_bonus)
			# (17 December, the critic's night review, 3: and then "Their
			# Pebblit's Empowered now. Its next attack deals 20 more." in a
			# box of its own, which this has just said. Empowered is known
			# from here, with its Codex entry, and isn't said again.)
			Game.meet_condition("empowered")
			Game.learn("status:empowered", "Boons", "Bram", "Empowered: its next blow lands %s harder. It stays until it's used up." % _in_words(DuelRules.empowered_bonus))
		else:
			joins += "Read the banner when it comes: every Circle does something of its own."
		await tutor.lesson("arena_event", joins, "The Circle", "")
	else:
		_learn("arena_event", "The Circle", "Every few turns the Circle itself joins in, for both sides alike.")
	_refresh()


## A Continuous Rite takes its place on its side, or leaves it (Phase D).
func fx_continuous(pi: int, card: DuelCard, gone: bool) -> void:
	_refresh()
	var wz: DuelViews.WardZone = ward_zones[pi]
	var j := maxi(0, game.players[pi].continuous.find(card))
	var at: Vector2 = wz.position + (wz.standing_rect(j).get_center() if not gone else wz.card_rect(0).get_center())
	var col := DuelViews.WardZone.CONT_COL
	sfx.play("ward_set" if not gone else "ward_spring")
	DuelFX.flash(fx_layer, at, col, 90.0, 0.35)
	if not gone:
		DuelFX.rise(fx_layer, at, col, 70.0, 16)
		_toast("%s stands" % card.card_name())
	else:
		_toast("%s is gone" % card.card_name())
	await pause(0.5)
	if tutor != null and not gone:
		await tutor.lesson("continuous", "That one doesn't go to the discard. A Continuous Rite stands beside the Wards and keeps working, two a side, till it's unbound or a third pushes the oldest out. (Tap it to read it.)", "Continuous Rites", "")


## Favour fills to the brim (Phase D).
func fx_favour(pi: int, full: bool) -> void:
	_refresh()
	if not full:
		return
	var p: DuelPlayer = game.players[pi]
	var pan: DuelViews.PlayerPanel = panels[pi]
	var at := pan.position + pan.portrait_center()
	var col: Color = DuelFX.light(Lore.GODS[p.patron()].element) if p.patron() != "" and Lore.GODS.has(p.patron()) else UITheme.GOLD
	sfx.play("gift")
	DuelFX.flash(fx_layer, at, col, 140.0, 0.45)
	DuelFX.shockwave(fx_layer, at, col, 170.0, 0.5)
	DuelFX.rise(fx_layer, at, col, 90.0, 20)
	_toast("%s Favour is full" % ("Your" if pi == me else _whose(p.player_name)))
	await pause(0.6)
	# (17 December, the afternoon review's 10: "your god" is never true of the
	# Unsworn: his own Favour filling is his thought, and the instruction in
	# brackets; Bram's memory stays for a player sworn to a god)
	if tutor != null and pi == me and p.patron() == "":
		await tutor.lesson("favour_own", "(The ring round my seal has filled. No god did that. Unbound Will again: three cards and an Essence.) (Tap the Gift.)", "Favour", "", "player")
	elif tutor != null and pi == me:
		await tutor.lesson("favour", "Feel that? Your god's noticed you. Favour fills as you play your god's element and follow its way; full, it opens your Gift again, or brings your god's Demigod down for nothing. (Tap the Gift.)", "Favour", "")
	elif tutor != null:
		await tutor.lesson("favour_rival", "Their god's noticed them: the ring round their seal is full. That's a second Gift coming, or worse. Be ready.", "Favour", "")


## An Oath is sworn, kept or broken (Phase D).
func fx_oath(pi: int, oath: String, state: String) -> void:
	_refresh()
	var p: DuelPlayer = game.players[pi]
	var pan: DuelViews.PlayerPanel = panels[pi]
	var at := pan.position + pan.portrait_center() + Vector2(0, 60)
	match state:
		"sworn":
			sfx.play("ascend")
			DuelFX.flash(fx_layer, at, UITheme.GOLD, 110.0, 0.4)
			_toast("%s swears the %s" % ["You" if pi == me else p.player_name, DuelGame.OATHS[oath].name])
			if pi == me:
				story_bark("my_oath")   # (a story rival's line for it, if the story gives one)
			await pause(0.7)
			if tutor != null:
				await tutor.lesson("oath", "An Oath. Words said in the Circle bind you: keep it and the win's worth more; break it and it takes Life from you.", "Oaths", "")
		"broken":
			sfx.play("life_hit")
			DuelFX.flash(fx_layer, at, Color("ff5050"), 110.0, 0.4)
			_toast("%s Oath is broken" % ("Your" if pi == me else _whose(p.player_name)))
			if pi == me:
				story_bark("my_oath_broken")
			elif pi == rival:
				story_bark("rival_oath_broken")
			await pause(0.6)


func fx_tribute(t: DuelTotem, card: DuelCard) -> void:
	var v := _view(t)
	var at := _center(v)
	sfx.play("ascend")
	DuelFX.rise(fx_layer, at, DuelFX.light(t.element()), 140.0, 34)
	DuelFX.flash(fx_layer, at, DuelFX.light(card.element()), 150.0, 0.4)
	if field != null:
		# (29 October) its light rises out of the slot and goes
		field.pillar(field.foot_world(t.owner, t.slot), DuelFX.light(t.element()), 5.0, 1.4, 0.9 / speed)
		field.rise(field.foot_world(t.owner, t.slot), DuelFX.light(t.element()), 40, 1.2, 1.2)
	_toast("%s steps down for %s" % [t.card_name(), card.card_name()])
	await pause(0.6)
	_refresh()


## An Echo answers from the discard.
func fx_echo(pi: int, card: DuelCard) -> void:
	sfx.play("ward_spring")
	_show_detail(card.id, {})
	var at: Vector2 = panels[pi].position + panels[pi].discard_rect.get_center()
	DuelFX.rise(fx_layer, at, DuelFX.light(card.element()), 90.0, 22)
	_toast("Echo: %s" % card.card_name())
	if tutor != null:
		await tutor.lesson("echo", "An Echo. A fallen Totem doesn't always go quiet: some answer once from the discard, when another of yours falls. Read what lies in the discard.\n(Tap the discard on the plate to read it.)", "Echoes", "")
	await pause(0.6)


## A search: the deck fans out, and the card is found.
func fx_search(pi: int, cards: Array) -> void:
	sfx.play("shuffle")
	var base: Vector2 = panels[pi].position + Vector2(220, 160)
	var n := mini(7, maxi(3, cards.size() + 2))
	var fan: Array = []
	for i in n:
		var back := Panel.new()
		back.add_theme_stylebox_override("panel", UITheme.sb(Color("1c2140"), UITheme.GOLD_DIM, 8, 2, 0))
		back.size = Vector2(70, 98)
		back.pivot_offset = Vector2(35, 98)
		back.position = base - back.pivot_offset
		back.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fx_layer.add_child(back)
		fan.append(back)
		var tw := back.create_tween().set_parallel(true).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		tw.tween_property(back, "rotation", lerpf(-0.6, 0.6, float(i) / maxf(1.0, n - 1.0)), 0.35 / speed)
		tw.tween_property(back, "position:y", back.position.y - 30.0, 0.35 / speed)
	await pause(0.7)
	for b in fan:
		var tw := (b as Panel).create_tween()
		tw.tween_property(b, "modulate:a", 0.0, 0.25 / speed)
		tw.tween_callback((b as Panel).queue_free)
	if tutor != null and pi == me:
		await tutor.lesson("search", "A search. A deck that can find its own pieces plays less by luck. Keep a few of those in, and the right card comes when you need it.", "Searches", "")


## A Totem card back from the discard (to the hand, or rising to the field).
func fx_revive(pi: int, card: DuelCard) -> void:
	sfx.play("call_totem")
	var at: Vector2 = panels[pi].position + panels[pi].discard_rect.get_center()
	DuelFX.rise(fx_layer, at, DuelFX.light(card.element()), 110.0, 26)
	_toast("%s returns" % card.card_name())
	if tutor != null and (card.def.get("keywords", []) as Array).has("rekindle"):
		# (17 December, the critic's 16c: said of whose it is and without
		# the word Dawn, which brought Dawn's own memory in with it)
		var rk := ("Your %s rekindles. Once a duel, at the start of your turn, it climbs back out of the discard at half strength. Put it down twice and it stays down." % card.card_name()) if pi == me \
			else "That one rekindles. Once a duel, at the start of their turn, it climbs back out of the discard at half strength. Put it down twice and it stays down."
		await tutor.lesson("rekindle", rk, "Echoes", "")
	await pause(0.4)


func fx_chain_done(_chain: Array, _res: Dictionary) -> void:
	_hide_detail()
	_refresh()


## Where on the screen an event is: the attacker, the caster's plate, a Ward zone.
func _event_point(ev: Dictionary) -> Vector2:
	match String(ev.get("type", "")):
		"attack":
			if ev.get("attacker") is DuelTotem:
				return _center(_view(ev.attacker))
		"call":
			if ev.get("called") is DuelTotem:
				return _center(_view(ev.called))
		"ward_spring":
			var by := int(ev.get("by", rival))
			var wz: DuelViews.WardZone = ward_zones[by]
			return wz.position + wz.size * 0.5
	return _life_center(int(ev.get("by", rival)))


func fx_draw(pi: int, cards: Array) -> void:
	_refresh()
	if pi == me:
		sfx.play("card_draw")
		for hv in hand_views:
			if cards.has(hv.card):
				hv.position = Vector2(1560 + _edge, 1100)
				hv.rotation = 0.6
		_layout_hand()
		await pause(DRAW_PAUSE)


func fx_call(t: DuelTotem) -> void:
	_hide_detail()
	await _seat_acted(t.owner)
	# (late, the follow-up's 2: Tam, of his Hound. Written for the leap; said
	# when she's called in the ordinary way too, which with his game as
	# measured is how she comes more often than not.)
	if t.owner == rival and t.has_keyword("loyal") and _bark_of("rival_loyal", t):
		story_bark("rival_loyal")
	if tutor != null and t.has_keyword("loyal") and game.current != t.owner:
		tutor.lesson("loyal", "Loyal. When one of its own falls, it comes out of the hand by itself, free, and takes the empty place. Hounds are like that.", "Echoes", "")
	if t.owner == me:
		_coach("essence")
		# (17 December, the critic's Prologue 12: a remark keyed to one of the
		# player's cards called, "my_calls:<card id>": Hob of Tilly's moth)
		story_bark("my_calls:" + t.id())
	var hidden: bool = t.face_down and t.owner != me   # a veiled call keeps its secret (Phase C)
	# (29 December, Gary: "When you select a card have the card in your deck
	# fizzle out then cut to the opening movie for that card then it's on the
	# playing field with yeh creature above it - might need some noise or
	# something". The film had cut in with the card still in the hand)
	if not _filmed():
		await _fizzle_card(t.id(), t.owner, hidden or (t.face_down and t.owner == me), t)
	if not hidden and not _filmed() and SummonVideo.pick(t.id()) != "":
		await SummonVideo.play(overlay, t.id())
	var v := _view(t)
	v.set_totem(t)
	v.fade = 0.0
	v.pop = 0.3
	var foot := _foot(v)
	var col := DuelFX.light(t.element())
	sfx.play("card_fly")
	_layout_hand()
	# (4 November) a big call gets the low hero shot: the camera cuts to the
	# floor in front of the Totem as its card lands, and rises up it as it
	# stands, the lens punched
	var hero := _cine() and not hidden and t.tier() >= HERO_TIER
	if field != null:
		field.cam_focus(_foot3(t), 0.3, 0.4 / speed)
	if _filmed():
		# (3 December, the playtest's stills of Bram's duel: a film's hand is
		# its own, paintings with no words or numbers (WhiteSky._show_hand), and
		# its card goes up off it; this one, the whole card face with its
		# numbers, flew down onto the snow under it, squashed flat and a
		# screen wide in the low shot. The beat kept, the card not.)
		await pause(0.3)
	else:
		# its card down on its place, in its light, and then the creature up off it
		_refresh()
		v.fade = 0.0
		sfx.play("card_flip")
		if field != null:
			field.floor_wave(_foot3(t), col, 2.4, 0.5 / speed)
			field.burst(_foot3(t) + Vector3(0, 0.15, 0), col, 18, 3.0, 0.6)
		await pause(CARD_DOWN)
	sfx.play("call_totem")
	if not hidden:
		_cry(t, "call", CRY_AFTER_CALL + float(call_cry_late.get(t.id(), 0.0)) * speed)   # (as it stands up out of the light; the extra in real seconds, as the voice it answers runs)
	if hero:
		_hero_shot(t.owner, t.slot, CALL_WAIT_MAX)
	elif field != null and field.roam_on and not hidden:
		# (8 November) the moving camera swings round in front of it to watch it arrive
		field.roam_view(t.owner, t.slot)
	if field != null:
		field.pillar(_foot3(t), col, 5.5, 1.8, 0.9 / speed)
		field.floor_wave(_foot3(t), col, 3.6, 0.6 / speed)
		field.burst(_foot3(t) + Vector3(0, 0.3, 0), col, 40, 7.0, 0.8)
		if not hidden:
			# (29 October) a touch of its element as it arrives: embers, a splash, leaves...
			DuelStrikeFX.flourish(field, _foot3(t) + Vector3(0, 0.6, 0), t.element(), 0.9)
		if _cine() and not hidden:
			# (5 November) its arrival: a rune circle spinning up under it, halos
			# rising up it, splinters of light; a big one punches the picture
			DuelStrikeFX.arrival(field, _foot3(t), col, field.slots[t.owner][t.slot].creature_h, 1.15 if hero else 1.0)
			if hero:
				field.impact_punch(_body3(t), PUNCH_SMALL)
				_vignette(col, WASH_SMALL)
		DuelFX.flash(fx_layer, foot, col, 200.0, 0.4 / speed)
	else:
		DuelFX.flash(fx_layer, foot, col, 260.0 * v.depth, 0.5 / speed)
		DuelFX.shockwave(fx_layer, foot, col, 240.0 * v.depth, 0.55 / speed, 0.3, 9.0)
		DuelFX.pillar(fx_layer, foot, col, 190.0 * v.depth, 560.0 * v.depth, 0.8 / speed)
		DuelFX.burst(fx_layer, foot - Vector2(0, 30), col, 40, 520.0, 15.0, 0.8, Vector2(0, 320), 70.0, Vector2.UP, speed)
	v.flash = 1.0
	v.flash_color = Color(1, 1, 0.9)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(v, "pop", 1.0, 0.45 / speed).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(v, "fade", 1.0, 0.18 / speed)
	tw.tween_property(v, "flash", 0.0, 0.7 / speed)
	if t.tier() >= 3 and not hidden:
		shake(9.0)
	var clip_len := _clip(t, "summon", speed)
	# (4 November: at most CALL_WAIT_MAX; a long spawn clip plays on under the duel)
	await pause(clampf(clip_len * 0.8, CALL_WAIT_MIN, CALL_WAIT_MAX))
	if field != null:
		field.cam_home(0.5 / speed)
	# (late, the follow-up's 3: the Salamander gives an Essence back as it's
	# called, the first thing the player does in his first free duel, and
	# the number just read one higher)
	# (the Fate bands, when a Totem of the player's own with a Fate move
	# comes out: the night review's 4)
	if tutor != null and t.owner == me and not hidden and not tutor.data.has("turns"):
		for mv in t.moves():
			if mv is Dictionary and (mv as Dictionary).has("fate"):
				await tutor.lesson("fate_bands", FATE_BANDS, "Fate", "totem:" + t.id())
				break
	if tutor != null and t.owner == me and t.has_keyword("channel") and not tutor.data.has("turns"):
		await tutor.lesson("channel", "That one Channels: the moment it's called, one Essence comes straight back to you. It's cheaper than its corner says.", "Essence", "essence")
	if t.owner == rival and not hidden and t.has_keyword("burrow"):
		story_bark("rival_burrow")   # (Hob says what his mole does before Bram does; said with or without the memory)
	if tutor != null and t.owner == rival and not hidden:
		await tutor.event("rival_call")
		# (16 December, the critic's 11: Swift has its own memory, the first
		# time one is called, and Bram's first-turn line doesn't name it)
		if t.has_keyword("swift"):
			await tutor.lesson("swift", "That one's Swift: its card says so. It needn't wait: it can strike on the turn it's called. Never on a duel's first turn, mind.", "Attacking", "foe:" + t.id())
		# (late, the follow-up's 3: Hob's mole strikes Life past a Totem, on
		# the day "straight across" was taught. He says it first, as Nell
		# does her Ward; then Bram.)
		if t.has_keyword("burrow"):
			await tutor.lesson("burrow", "A Burrower. It digs under whatever stands across from it and comes up at the duellist. Only a Guardian stops it. Without one, knock the mole out first.", "Attacking", "foe:" + t.id())
		if t.has_keyword("guardian"):
			# (16 December: it was "Everything goes through it first.", which
			# isn't the rule: the Totems beside it can still be struck. What
			# it stops is a blow at the duellist.)
			await tutor.lesson("guardian", "That's a Guardian. While it stands, nothing can be aimed at the duellist behind it. Break it, or go nowhere.", "Guardians", "foe:" + t.id())


func fx_ascend(t: DuelTotem) -> void:
	_hide_detail()
	_strike = {}
	if t.owner == me:
		story_bark("my_ascends")   # (Bram's second glimpse of his past, v7)
	var v := _view(t)
	v.set_totem(t)
	var foot := _foot(v)
	var c := _center(v)
	sfx.play("ascend")
	_layout_hand()
	if _cine():
		_hero_shot(t.owner, t.slot, 0.95, 1.7)   # (4 November: the low shot rising up it as it grows, back from its pillar)
	elif field != null:
		field.cam_focus(_foot3(t), 0.45, 0.5 / speed)
	if field != null:
		field.pillar(_foot3(t), UITheme.GOLD, 8.0, 2.4, 1.2 / speed)
		field.rise(_foot3(t), UITheme.GOLD, 70, 1.4, 1.6)
	else:
		DuelFX.pillar(fx_layer, foot, UITheme.GOLD, 240.0 * v.depth, 760.0 * v.depth, 1.0 / speed)
		DuelFX.rise(fx_layer, foot - Vector2(0, 20), UITheme.GOLD, 220.0 * v.depth, 60, 1.2, speed)
	await pause(0.25)
	DuelFX.flash(fx_layer, c, Color(1, 0.95, 0.8), 330.0 * v.depth, 0.6 / speed)
	if field != null:
		field.floor_wave(_foot3(t), UITheme.GOLD, 5.0, 0.7 / speed)
		field.burst(_body3(t), UITheme.GOLD, 60, 9.0, 1.0, 0.14, 0.0)
		field.flash_light(_body3(t), Color(1, 0.95, 0.8), 10.0, 0.6 / speed)
		if _cine():
			# (5 November) the gold arrival: the rune circle, the halos up its
			# body, the picture punched and the edges in gold
			DuelStrikeFX.arrival(field, _foot3(t), UITheme.GOLD, field.slots[t.owner][t.slot].creature_h, 1.3)
			_blow_lands(_body3(t), UITheme.GOLD, true)
	else:
		DuelFX.shockwave(fx_layer, foot, UITheme.GOLD, 300.0 * v.depth, 0.6 / speed, 0.32, 12.0)
		DuelFX.burst(fx_layer, c, UITheme.GOLD, 50, 700.0, 18.0, 0.9, Vector2(0, 200), 180.0, Vector2.UP, speed)
	shake(10.0)
	punch(c, 0.04)
	if field != null:
		field.impact_glow(1.0)
	v.flash = 1.0
	v.flash_color = UITheme.GOLD
	c = _center(v)   # (where it is now, under the hero shot)
	DuelFX.number(fx_layer, c + Vector2(0, -150 * v.depth), "ASCENDED!", UITheme.GOLD, 64, _read(1.3, "ASCENDED!") / speed)
	_cry(t, "call")   # (the new form's voice: lower than the one it grew from)
	_clip(t, "summon", speed)
	v.pop = 1.25
	var tw := create_tween().set_parallel(true)
	tw.tween_property(v, "pop", 1.0, 0.55 / speed).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(v, "flash", 0.0, 0.8 / speed)
	await pause(0.7)
	if field != null:
		field.cam_home(0.6 / speed)


func fx_rite(pi: int, card: DuelCard, target) -> void:
	_hide_detail()
	await _seat_acted(pi)
	_strike = {}
	sfx.play("card_fly")
	_layout_hand()
	var from := Vector2(FIELD_CX, HAND_Y + 80) if pi == me else Vector2(FIELD_CX, 30)
	# (29 October) up long enough to read: the rival's Rite by its words,
	# your own a little longer than before
	var c := await _show_card_big(card.id, "RITE", DuelCardFace.RITE_COL, _read_card(0.75 if pi != me else 0.45, card.id, pi == me), from)
	sfx.play("rite_cast")
	var col := DuelFX.light(card.element())
	var motif := DuelFXStyle.rite_motif(card.def, card.id)
	if field != null:
		# (29 October) every Rite is cast from a circle of runes on its caster's side
		DuelStrikeFX.cast_sigil(field, field.plate_world(pi), col, 2.4, 0.9 / speed)
	if field != null and motif in ["stoke", "unbind", "terrain"]:
		# the few that act somewhere of their own: on every Burned Totem
		# across, on the rival's standing Rites, across the whole Circle
		var hold2 := 0.6
		match motif:
			"stoke":
				var burned: Array = game.players[1 - pi].totems().filter(func(x): return (x as DuelTotem).has_status("burn"))
				if burned.is_empty():
					hold2 = field.rite_motif(card, field.plate_world(1 - pi), field.ahead_of(1 - pi), col)
				for b in burned:
					hold2 = maxf(hold2, field.rite_motif(card, _body3(b), field.ahead_of((b as DuelTotem).owner), col))
			"unbind":
				hold2 = field.rite_motif(card, field.plate_world(1 - pi) + Vector3(0, 0, 0), field.ahead_of(1 - pi), col)
			"terrain":
				hold2 = field.rite_motif(card, Vector3(0, 0, -0.3), field.ahead_of(pi), col)
		DuelFX.flash(fx_layer, c, col, 260.0, 0.45 / speed)
		await pause(maxf(0.1, minf(hold2, 1.6) / speed))
		if tutor != null:
			await tutor.lesson("rite", RITE_SHORT if tutor.data.has("turns") else RITE_LESSON, "Rites")
		if tutor != null and pi == rival:
			await tutor.event("rival_rite")
		return
	# the card's own picture on the field (DuelField3D.rite_motif: a wall for
	# Bulwark, ice for Frostbind, cards for a draw...), where it lands: the
	# Totem it's aimed at, every Totem across the Circle for an all_foes
	# Rite, or the caster's own plate for a Rite on nobody. The screen waits
	# for the longest of them (25 October, Gary).
	var hold := 0.0
	if target is DuelTotem:
		var to := _center(_view(target))
		var b := DuelFX.projectile(fx_layer, c, to, col, 0.3 / speed, 30.0, 60.0)
		await b.arrived
		DuelFX.flash(fx_layer, to, col, 180.0, 0.4 / speed)
		if field != null:
			field.burst(_body3(target), col, 30, 5.0, 0.6, 0.1, 0.0)
			field.flash_light(_body3(target), col, 6.0, 0.4 / speed)
			hold = field.rite_motif(card, _body3(target), field.ahead_of(target.owner), col, field.plate_world(pi))
		else:
			DuelFX.burst(fx_layer, to, col, 22, 420.0, 14.0, 0.6, Vector2(0, 200), 180.0, Vector2.UP, speed)
	elif field != null and String(card.def.get("target", "none")) == "all_foes":
		DuelFX.flash(fx_layer, c, col, 260.0, 0.45 / speed)
		var foes: Array = game.players[1 - pi].totems()
		if foes.is_empty():
			hold = field.rite_motif(card, field.plate_world(1 - pi), field.ahead_of(1 - pi), col)
		for f in foes:
			hold = maxf(hold, field.rite_motif(card, _body3(f), field.ahead_of(f.owner), col))
	else:
		DuelFX.flash(fx_layer, c, col, 260.0, 0.45 / speed)
		DuelFX.burst(fx_layer, c, col, 30, 520.0, 14.0, 0.7, Vector2(0, 200), 180.0, Vector2.UP, speed)
		if field != null:
			hold = field.rite_motif(card, field.plate_world(pi), field.ahead_of(pi), col)
	await pause(maxf(0.1, minf(hold, 1.6) / speed))
	if tutor != null:
		await tutor.lesson("rite", RITE_SHORT if tutor.data.has("turns") else RITE_LESSON, "Rites")
	if tutor != null and pi == rival:
		await tutor.event("rival_rite")


func fx_ward_set(pi: int, _card: DuelCard) -> void:
	await _seat_acted(pi)
	_coach("ward")
	_strike = {}
	sfx.play("card_fly")
	get_tree().create_timer(0.3 / speed).timeout.connect(func() -> void: sfx.play("ward_set"))
	_layout_hand()
	var wz: DuelViews.WardZone = ward_zones[pi]
	var wr: Rect2 = wz.card_rect(maxi(0, game.players[pi].wards.size() - 1))
	var to: Vector2 = wz.position + wr.get_center()
	var from := Vector2(FIELD_CX, HAND_Y + 80) if pi == me else Vector2(FIELD_CX, 30)
	if field != null:
		# (29 October) a circle of runes on its owner's side, sinking into the
		# ground: something's waiting there, face down
		var at := field.plate_world(pi)
		var disc := DuelStrikeFX.floor_disc(field, at, DuelCardFace.WARD_COL.lightened(0.3), "rune", 2.4)
		disc.scale = Vector3.ONE * 0.4
		var dm := disc.material_override as StandardMaterial3D
		var dtw := disc.create_tween()
		dtw.tween_property(disc, "scale", Vector3.ONE, 0.3 / speed).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		dtw.parallel().tween_property(disc, "rotation:y", 2.0, 0.9 / speed)
		dtw.tween_property(disc, "scale", Vector3.ONE * 0.2, 0.45 / speed).set_ease(Tween.EASE_IN)
		dtw.parallel().tween_property(dm, "albedo_color:a", 0.0, 0.45 / speed)
		dtw.tween_callback(disc.queue_free)
		DuelStrikeFX.emit(field, at + Vector3(0, 0.1, 0), {"amount": 18, "life": 0.7, "shape": "ring", "radius": 1.0, "speed": [0.3, 0.8],
			"radial": [-1.5, -1.0], "gravity": Vector3(0, -0.5, 0), "tex": "star", "size": 0.12, "cols": [Color.WHITE, Color("d9a6f0")]})
	await _fly_card("", from, to, 0.3 / speed, Vector2(0.44, 0.44))
	DuelFX.flash(fx_layer, to, DuelCardFace.WARD_COL, 140.0, 0.5 / speed)
	DuelFX.burst(fx_layer, to, Color("d9a6f0"), 16, 260.0, 10.0, 0.5, Vector2.ZERO, 180.0, Vector2.UP, speed)
	await pause(0.15)
	if tutor != null:
		if pi == rival:
			var ws := "A Ward. Face down, so you can't read it. It springs by itself when the right thing happens: a Totem called, a Rite cast, a hit coming in. Mind what you give it."
			await tutor.lesson("ward_set", ws, "Wards", "ward:rival")
		else:
			await tutor.lesson("ward_mine", "Yours is down. It'll spring on its own when its moment comes. Set them early, while they're cheap.", "Wards", "ward:mine")


func fx_ward_spring(pi: int, card: DuelCard, _ctx: Dictionary) -> void:
	sfx.play("ward_spring")
	var wz: DuelViews.WardZone = ward_zones[pi]
	var from: Vector2 = wz.position + wz.card_rect(0).get_center()
	var c := await _show_card_big(card.id, "WARD!", DuelCardFace.WARD_COL, _read_card(0.9, card.id, false), from)
	DuelFX.shockwave(fx_layer, c, Color("d9a6f0"), 380.0, 0.6 / speed, 1.0, 10.0)
	shake(6.0)
	if field != null:
		await _ward_motif(pi, card, _ctx)
	if pi == rival:
		story_bark("rival_ward_springs")
	if tutor != null and pi == rival:
		await tutor.lesson("ward_spring", "There it goes. It's spent now. Next time, think what it's waiting for, and don't give it that.", "Wards")


## A Ward springing on the 3D field (29 October): a flash of its violet on
## its owner's side, then what it does where it does it (DuelFXStyle.WARD_OPS):
## a shield round the Totem it guards, its condition or its blow on the
## attacker or the Totem just called, a wave to sweep that one away, a seal
## on a Rite it stops, Last Stand's light on its owner.
func _ward_motif(pi: int, card: DuelCard, ctx: Dictionary) -> void:
	var wcol := Color("d9a6f0")
	var col := DuelFX.light(card.element()) if card.element() != "any" else wcol
	DuelStrikeFX.cast_sigil(field, field.plate_world(pi), wcol, 2.6, 0.8 / speed)
	var where_what: Array = DuelFXStyle.ward_motif(card.def)
	var who = null
	match String(where_what[0]):
		"target":
			who = ctx.get("target")
		"attacker":
			who = ctx.get("attacker")
		"called":
			who = ctx.get("called")
	var foot := field.plate_world(pi)
	var body := foot + Vector3(0, 1.0, 0)
	if who is DuelTotem and game.players[(who as DuelTotem).owner].totems().has(who):
		foot = _foot3(who)
		body = _body3(who)
	elif String(where_what[0]) == "life" or (who is String and who == DuelGame.LIFE):
		foot = Vector3(field.life_world(pi).x, 0.0, field.life_world(pi).z)
		body = field.life_world(pi)
	var hold := 0.4
	match String(where_what[1]):
		"shield":
			hold = DuelStrikeFX.shield(field, foot, col.lerp(Color("9fe8ff"), 0.4), 1.3, 0.3)
		"status":
			var status := ""
			for e in card.def.get("effects", []):
				if (e as Dictionary).has("status"):
					status = String(e.status)
			hold = field.status_motif(foot, status, card.element(), col) if status != "" else 0.4
		"strike":
			field.strike_impact(DuelFXStyle.attack_style("", card.element(), {}, 0), body, false)
		"wave":
			hold = field.wave(foot, field.ahead_of(1 - pi), col)
		"rune_seal":
			hold = DuelStrikeFX.rune_seal(field, field.plate_world(1 - pi) + Vector3(0, 1.2, 0), col)
		"blessing":
			hold = DuelStrikeFX.blessing(field, foot, UITheme.GOLD)
	await pause(minf(hold, 0.7))


## Bram's memory of what a Shift is (and what's filed in How to Duel when
## his riddle by the stool is solved: AshfordDay._riddle).
const SHIFT_SAID := "A Shift moves a Totem to another place on your side, for one Essence. Use it to open a way to their Life, or to shut one to yours."


func fx_shift(_pi: int) -> void:
	await _seat_acted(_pi)
	sfx.play("shift")
	_strike = {}
	if tutor != null:
		await tutor.lesson("shift", SHIFT_SAID, "Shift")   # (the follow-up's 4c: it was 54 words, and said "slot" where Bram says "place")
	for side in 2:
		for v in views[side]:
			v.set_totem(game.players[side].slots[v.slot])
			if v.totem != null:
				if field != null:
					field.floor_wave(field.foot_world(side, v.slot), DuelFX.light(v.totem.element()), 2.6, 0.45 / speed)
				else:
					DuelFX.shockwave(fx_layer, _foot(v), DuelFX.light(v.totem.element()), 160.0 * v.depth, 0.4 / speed, 0.3, 6.0)
	await pause(0.25)


## Melee moves charge in and strike; everything else is thrown, breathed or
## cast. (Since 29 October the move's whole look comes from DuelFXStyle: its
## element, and the kind of move its name says it is.)
func _is_melee(move_name: String) -> bool:
	return DuelFXStyle.move_kind(move_name) == "melee"


func _target_point(t: DuelTotem, target) -> Vector2:
	if target is DuelTotem:
		return _center(_view(target))
	if target is String and target == DuelGame.LIFE:
		return _life_center(1 - t.owner)
	return _center(_view(t)) + Vector2(0, -120 if t.owner == me else 120)


func fx_attack(t: DuelTotem, i: int, target) -> void:
	_hide_detail()
	await _seat_acted(t.owner)
	if t.owner == me and _coached.has("attack"):
		_coach_hide(4.0)
	elif t.owner != me:
		_bark()
	var v := _view(t)
	var mv := t.move(i)
	var col := DuelFX.light(t.element())
	var src := _center(v)
	var dest := _target_point(t, target)
	# (29 October, Gary: "animations added to each card or attacks effect")
	# how this blow looks: its element, and the kind of move its name says
	# it is (a bite, a breath, a beam, something falling from above...)
	var st := DuelFXStyle.attack_style(t.id(), t.element(), mv, i)
	_strike = {"attacker": t, "move": String(mv.get("name", "")), "melee": String(st.kind) == "melee", "style": st, "target": target, "hit": {},
		"all": t.move_target(i) == "all_foes"}
	sfx.play("attack_charge")
	_cry(t, "attack", CRY_AFTER_CHARGE)
	# (30 November: a move with a clip of its own plays that, DuelField3D.MOVE_CLIPS)
	_strike["clip_len"] = _clip(t, "attack", speed, DuelField3D.move_clip(t.id(), String(mv.get("name", ""))))
	var hostile: bool = (target is DuelTotem and target.owner != t.owner) or (target is String and target == DuelGame.LIFE) or bool(_strike.all)
	if field != null:
		var aim: Vector3 = _body3(target) if target is DuelTotem else (field.life_world(1 - t.owner) if (target is String and target == DuelGame.LIFE) else _body3(t))
		_strike["aim3"] = aim
		if target is DuelTotem or (target is String and target == DuelGame.LIFE):
			field.face_at(t.owner, t.slot, aim, 1.8 / speed)
			if target is DuelTotem and target.owner != t.owner:
				field.face_at(target.owner, target.slot, _body3(t), 1.8 / speed)
		var staged := _staged() and hostile
		var shots := staged and attack_shots()
		# (the close-up is a big blow's: _big_coming; a small hit is two shots)
		var close := shots and (not small_two_shots or _big_coming(t, i, target))
		if staged:
			_stage_n += 1
			staged_attacks += 1
			_strike["staged"] = true
			_strike["shots"] = shots
			_strike["close"] = close
		if close:
			staged_closeups += 1
			# (25 November) shot one of three: close on it as it gathers its
			# power, cut to, a slow push in (_deliver_staged has the other two)
			var g: Array = _gather_shot(t)
			field.cam_shot(g[0], g[1], 0.0, float(g[2]), true)
			field.cam_shot((g[0] as Vector3).lerp(g[1] as Vector3, STAGE_PUSH), g[1], (STAGE_GATHER + 0.35) / speed, float(g[2]))
			field.snap_camera()
			# its key light, from beside the lens and above it, in its element's
			# colour warmed towards white (seen from the front, your own Totems
			# have the arena's light behind them)
			var key_at: Vector3 = (g[0] as Vector3) + Vector3(0, 1.3, 0) + ((g[0] as Vector3) - (g[1] as Vector3)).normalized().cross(Vector3.UP) * 1.2
			field.key_light(key_at, col.lerp(Color(1.0, 0.95, 0.88), 0.65), GATHER_KEY, (STAGE_GATHER + 0.5) / speed, 0.4 / speed)
			src = _center(v)   # (where it is on the screen in this shot)
			_strike["shot"] = true
			_cam_home_soon(CAM_HOME_FALLBACK)   # (an attack answered away never lands: home anyway)
		elif shots:
			# a small hit, shot one of two: the two of them, cut to now. It
			# gathers in the picture with what it's going for, then leaps
			# (_deliver_staged, which keeps this shot for the crossing)
			var on_life: bool = target is String and target == DuelGame.LIFE
			var end3: Vector3 = _lunge_end(t, aim) if (on_life and bool(_strike.melee)) else aim
			var c := _cross_place(t, _body3(t), end3, false)
			if not c.is_empty():
				# (held on the two of them as it gathers, creeping in a little;
				# the push in and the look round wait for the leap)
				field.cam_shot(c[0], c[1], 0.0, float(c[2]), true)
				field.cam_shot((c[0] as Vector3).lerp(c[1] as Vector3, STAGE_PUSH * 0.25), c[1], (STAGE_SMALL_GATHER + 0.15) / speed, float(c[2]))
				staged_crossings += 1
				_strike["crossed3"] = end3
				_strike["cross_c"] = c
				_strike["cross_moves"] = field.cam_moves
				field.snap_camera()
				src = _center(v)   # (where it is on the screen in this shot)
			_strike["shot"] = true
			_cam_home_soon(CAM_HOME_FALLBACK)   # (an attack answered away never lands: home anyway)
		elif staged:
			pass   # ("Attack shots" off: the camera stays where it is; the striker still leaps, _deliver_staged)
		elif _cine() and hostile and attack_shots():
			# (4 November) the camera pushes in low behind the attacker, looking
			# across at what it's about to hit; _deliver whips it to the blow
			var sh: Array = field.shot_behind(_body3(t), aim, t.owner)
			field.cam_shot(sh[0], sh[1], SHOT_IN / speed, DuelField3D.SHOT_FOV_BEHIND)
			_strike["shot"] = true
			_cam_home_soon(CAM_HOME_FALLBACK)   # (an attack answered away never lands: home anyway)
		else:
			field.cam_focus((_body3(t) + aim) * 0.5, 0.3, 0.45 / speed)
		field.flash_light(_body3(t), col, 4.0, 0.5 / speed, 5.0)
		# (24 November: in a film staged for it too, _film_strikes, over FILM_GATHER)
		var film_blow := _film_strikes() and hostile
		if (_cine() or film_blow) and hostile:
			# (5 November) it gathers its power: motes drawn in, a glow swelling,
			# its sigil flaring under it (the blow ends the charge, _deliver3)
			var gather := FILM_GATHER if film_blow else (STAGE_GATHER if close else (STAGE_SMALL_GATHER if shots else CHARGE_SECS)) / speed
			field.act_pulse(_foot3(t), col)
			_strike["charge"] = DuelStrikeFX.charge(field, st, _body3(t), _foot3(t), gather)
			# (it swells as it gathers, held while the die rolls, and snaps back
			# as the blow goes, _end_charge; by itself if the attack comes to nothing)
			var sw := create_tween()
			sw.tween_property(v, "pop", CHARGE_SWELL, gather).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			sw.tween_interval(maxf(0.0, DuelStrikeFX.CHARGE_MAX_SECS - gather))
			sw.tween_property(v, "pop", 1.0, 0.1 / speed)
			_strike["swell"] = sw
			_strike["film"] = film_blow
	# the move's name over the rival's Totem; beside your own (29 October:
	# above it, it sat in the blow's path across the Circle and hid it)
	var label_off := Vector2(0, -150 * v.depth)
	if t.owner == me and field != null:
		label_off = Vector2(330.0 if t.slot == 2 else -330.0, -20.0)
	var label := _move_label(src + label_off, String(mv.name), col)
	if field != null:
		# (4 November: it keeps to its Totem as the camera moves)
		label.follow = func() -> Vector2: return field.body_stage(t.owner, t.slot) + label_off
	# gather power: a glow, sparks drawn in, and a step back
	v.flash = 0.7
	v.flash_color = col
	create_tween().tween_property(v, "flash", 0.0, 0.45 / speed)
	DuelFX.flash(fx_layer, src, col, 170.0 * v.depth, 0.45 / speed)
	var back := -(dest - src).normalized() * 28.0
	var tw := create_tween()
	if bool(_strike.get("film", false)):
		# (a film's staged blow: its step back and its spring are the lunge's
		# own, in the field's space, and its gathering is held to be seen)
		tw.tween_interval(0.01)
		await pause(FILM_GATHER * speed)
	elif bool(_strike.get("staged", false)):
		# (a played duel's staged blow: the same, held for shot one; a small
		# hit's gather in its two-shot is shorter; with the shots off there's
		# no shot to hold, so the old short wait)
		tw.tween_interval(0.01)
		await pause(STAGE_GATHER if bool(_strike.get("close", true)) else (STAGE_SMALL_GATHER if bool(_strike.get("shots", true)) else WINDUP_PAUSE))
	else:
		tw.tween_property(v, "offset", back, 0.14 / speed).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		if not _strike.melee:
			tw.tween_property(v, "offset", Vector2.ZERO, 0.16 / speed).set_ease(Tween.EASE_IN_OUT)
		await pause(WINDUP_PAUSE)
	if bool(_strike.get("all", false)):
		pass   # (a blow on every Totem across: it's delivered to each as it lands, fx_totem_hit)
	elif (target is String and target == DuelGame.NONE) or (target is DuelTotem and target.owner == t.owner):
		# a self or ally move: its own picture (29 October), and no strike to deliver
		_strike = {}
		tw = create_tween()
		tw.tween_property(v, "offset", Vector2.ZERO, 0.15 / speed)
		await _self_move(t, mv, st, target)
		if field != null:
			field.cam_home(0.6 / speed)


## A move on its own side (29 October): help sent across to an ally (Petal
## Mend's petals), or a Totem bracing itself (Withdraw's shell of light);
## the healing and the boons then show as they land (fx_heal, fx_status).
func _self_move(t: DuelTotem, mv: Dictionary, st: Dictionary, target) -> void:
	if field == null:
		return
	var ops: Array = (mv.get("effects", []) as Array).map(func(e): return String((e as Dictionary).get("op", "")))
	if target is DuelTotem and target != t:
		await field.strike_travel(st, _body3(t), _body3(target), speed, 0.8)
		field.flash_sprite(_body3(target), st.hot, 1.8, 0.3)
	elif "shield" in ops:
		sfx.play("shield_block")
		DuelStrikeFX.shield(field, _foot3(t), st.col, 1.2, 0.35 / speed)
		await pause(0.3)
	elif not ("heal" in ops or "boon" in ops):
		field.aura(_foot3(t), st.col)
		await pause(0.3)


## Sends the attack across the field once its damage is known.
func _deliver(att: DuelTotem, to: Vector2) -> void:
	var v := _view(att)
	var from := _center(v) - v.offset
	var col := DuelFX.light(att.element())
	if field != null:
		if bool(_strike.get("staged", false)) and _cine():
			await _deliver_staged(att)   # (25 November: shots two and three)
			return
		if _strike.get("shot", false) and _cine():
			# (4 November) the camera whips from behind the attacker to where
			# the blow lands, arriving with it
			var land: Vector3 = _strike.get("to3", _body3(att))
			var on_life: bool = _strike.get("target") is String and _strike.get("target") == DuelGame.LIFE
			var sh: Array = field.shot_close(land, _body3(att), att.owner, on_life)
			field.cam_shot(sh[0], sh[1], (SHOT_WHIP_MELEE if _strike.get("melee", false) else SHOT_WHIP) / speed, DuelField3D.SHOT_FOV_CLOSE)
		await _deliver3(att, to)
		return
	if _strike.get("melee", false):
		sfx.play("melee_whoosh")
		var tw := create_tween()
		tw.tween_property(v, "offset", (to - from) * 0.8, 0.12 / speed).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		await tw.finished
		sfx.play("slash")
		var ang := randf_range(-0.9, -0.4)
		if to.x < from.x:
			ang = PI - ang
		DuelFX.slash(fx_layer, to, col, 150.0, ang, 0.26 / speed)
		DuelFX.slash(fx_layer, to + Vector2(10, 14), Color.WHITE, 120.0, ang + 0.25, 0.22 / speed)
		var back := create_tween()
		back.tween_property(v, "offset", Vector2.ZERO, 0.32 / speed).set_delay(0.08 / speed).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		return
	var el := att.element()
	sfx.play("cast_" + el)  # (28 November: Spirit has its own, Gary's cast_spirit)
	match el:
		"storm":
			DuelFX.flash(fx_layer, from, col, 140.0, 0.3 / speed)
			DuelFX.lightning(fx_layer, from, to, col, 0.36 / speed, 10.0)
			DuelFX.lightning(fx_layer, from, to, Color.WHITE, 0.22 / speed, 4.0)
			await pause(0.1)
		"psychic", "mystic", "spirit":
			var b := DuelFX.projectile(fx_layer, from, to, col, 0.34 / speed, 30.0, 40.0)
			for k in 2:
				DuelFX.shockwave(fx_layer, from, col, 120.0 + k * 60.0, 0.4 / speed, 1.0, 5.0)
			await b.arrived
			for k in 3:
				DuelFX.shockwave(fx_layer, to, col, 90.0 + k * 70.0, (0.3 + k * 0.1) / speed, 1.0, 6.0)
		_:
			var b := DuelFX.projectile(fx_layer, from, to, col, 0.3 / speed, 34.0, 110.0)
			await b.arrived


## The attack crossing the 3D field. `to` is where it lands on the stage;
## `_strike_to3` says where that is in the world.
func _deliver3(att: DuelTotem, to: Vector2) -> void:
	var v := _view(att)
	var col := DuelFX.light(att.element())
	var a3 := _body3(att)
	var b3: Vector3 = _strike.get("to3", a3)
	# (29 October) the move's own look, from DuelFXStyle (fx_attack)
	var st: Dictionary = _strike.get("style", {})
	if st.is_empty():
		st = DuelFXStyle.attack_style(att.id(), att.element(), {}, 0)
	_end_charge()
	if bool(_strike.get("film", false)):
		# (24 November) a film's staged blow, in the game's own seconds
		var melee: bool = _strike.get("melee", false)
		strike_goes.emit(att, b3, melee)
		if melee:
			field.lunge_trail(att.owner, att.slot, st, FILM_LUNGE + 0.25)
			# (the whoosh as it springs, not as it gathers)
			get_tree().create_timer(FILM_LUNGE * (1.0 - DuelField3D.LUNGE_FLIGHT), false).timeout.connect(func() -> void: sfx.play("melee_whoosh"))
			await field.lunge(att.owner, att.slot, b3, FILM_LUNGE, FILM_LUNGE_BACK)
			sfx.play("slash")
			var at2 := field.world_to_stage(b3)
			var ang2 := randf_range(-0.9, -0.4)
			DuelFX.slash(fx_layer, at2, col, 170.0, ang2, 0.3)
			DuelFX.slash(fx_layer, at2 + Vector2(10, 14), (st.hot as Color).lerp(Color.WHITE, 0.5), 135.0, ang2 + 0.25, 0.26)
			return
		# a cast blow: it leans into it as the blow leaves, and the blow takes
		# long enough across the Circle to be followed
		field.lunge(att.owner, att.slot, b3, 0.34, 0.5, 0.14)
		var el2 := att.element()
		sfx.play("cast_" + el2)
		await field.strike_travel(st, a3, b3, 1.0 / FILM_FLIGHT_K, float(_strike.get("k", 1.0)))
		return
	if _strike.get("melee", false):
		sfx.play("melee_whoosh")
		field.lunge_trail(att.owner, att.slot, st, 0.3 / speed)
		var tw := create_tween()
		tw.tween_property(v, "offset", (to - _center(v)) * 0.8, 0.12 / speed).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		await tw.finished
		sfx.play("slash")
		var ang := randf_range(-0.9, -0.4)
		if to.x < _center(v).x:
			ang = PI - ang
		DuelFX.slash(fx_layer, to, col, 150.0, ang, 0.26 / speed)
		DuelFX.slash(fx_layer, to + Vector2(10, 14), (st.hot as Color).lerp(Color.WHITE, 0.5), 120.0, ang + 0.25, 0.22 / speed)
		var back := create_tween()
		back.tween_property(v, "offset", Vector2.ZERO, 0.32 / speed).set_delay(0.08 / speed).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		return
	var el := att.element()
	sfx.play("cast_" + el)  # (28 November: Spirit has its own, Gary's cast_spirit)
	await field.strike_travel(st, a3, b3, speed, float(_strike.get("k", 1.0)))


## The flash, sparks and shake where a hit lands. With `st` (a blow's look,
## DuelFXStyle) the 3D field shows its element's own impact (29 October).
func _impact(pos: Vector2, col: Color, amount: int, st: Dictionary = {}) -> void:
	var big := amount >= 50
	if field != null and _impact3 != Vector3.ZERO and not st.is_empty():
		# (29 October) the element's own impact on the field carries the light;
		# only a soft glow over it here, so the Totem isn't lost in white
		DuelFX.flash(fx_layer, pos, col, 130.0 if big else 100.0, 0.25 / speed)
		field.strike_impact(st, _impact3, big, 0.85 if amount <= 20 else 1.0, _cine())
		field.floor_wave(_impact3 * Vector3(1, 0, 1), col, 3.0 if big else 2.2, 0.45 / speed)
		shake(5.0 + minf(float(amount), 100.0) * 0.12)
		_blow_lands(_impact3, col, big)
		return
	DuelFX.flash(fx_layer, pos, col, 230.0 if big else 170.0, 0.4 / speed)
	DuelFX.flash(fx_layer, pos, Color.WHITE, 90.0 if big else 70.0, 0.2 / speed)
	if field != null and _impact3 != Vector3.ZERO:
		field.burst(_impact3, col, 46 if big else 30, 8.0 if big else 6.0, 0.7, 0.13, 0.0)
		field.flash_light(_impact3, col, 9.0 if big else 6.0, 0.4 / speed)
		field.floor_wave(_impact3 * Vector3(1, 0, 1), col, 3.2 if big else 2.4, 0.45 / speed)
	else:
		DuelFX.burst(fx_layer, pos, col, 34 if big else 22, 620.0 if big else 480.0, 16.0, 0.65, Vector2(0, 420), 180.0, Vector2.UP, speed)
		DuelFX.shockwave(fx_layer, pos + Vector2(0, 50), col, 200.0 if big else 150.0, 0.45 / speed, 0.4, 9.0)
	shake(5.0 + minf(float(amount), 100.0) * 0.12)


## (5 November) What every blow does to the whole picture as it lands, on
## the 3D field with the touches on: the picture punched from where it landed
## (a radial smear and a chromatic split, DuelField3D.impact_punch), the
## camera kicked back, and the screen's edges flaring in the blow's colour
## (`wash` 0 and up sets how much; under 0 the blow's own, big or small).
func _blow_lands(at: Vector3, col: Color, big: bool, wash: float = -1.0) -> void:
	if not _cine():
		return
	field.impact_punch(at, PUNCH_BIG if big else PUNCH_SMALL)
	field.cam_kick(at, KICK_BIG if big else KICK_SMALL)
	if wash < 0.0:
		wash = WASH_BIG if big else WASH_SMALL
	if wash > 0.0:
		_vignette(col, wash)


## The attacker's charge ended (its blow is away, or the attack came to
## nothing): the motes and glow go, and it snaps back to its size.
func _end_charge() -> void:
	var c = _strike.get("charge")
	if is_instance_valid(c) and c is DuelStrikeFX.Charge:   # (25 November: valid first; a charge that had run its whole time and freed itself made `is` an error)
		(c as DuelStrikeFX.Charge).end()
		var sw = _strike.get("swell")
		if sw is Tween and (sw as Tween).is_valid():
			(sw as Tween).kill()
		var att = _strike.get("attacker")
		if att is DuelTotem:
			create_tween().tween_property(_view(att), "pop", 1.0, 0.1 / speed).set_ease(Tween.EASE_OUT)
	_strike.erase("charge")
	_strike.erase("swell")


func fx_roll(_pi: int, info: Dictionary) -> void:
	_coach("fate")
	var dv := DuelViews.DiceView.new()
	dv.info = info
	dv.position = Vector2(FIELD_CX - 590, 276)
	dv.size = Vector2(1180, 400)
	fx_layer.add_child(dv)
	_dice_view = dv
	var steps := int(14 / maxf(1.0, speed * 0.7))
	var rattle := Sfx.has_file("dice_roll")
	if rattle:
		sfx.play("dice_roll")
	if _pi == rival:
		story_bark("rival_first_fate")   # (a plea as it rolls: "Twenty. Come on. Twenty.")
	for k in steps:
		dv.face = randi_range(1, 20)
		dv.spin += 0.5
		if not rattle:
			sfx.play("click", 1.4 + randf() * 0.3)
		await pause(0.05)
	dv.face = int(info.roll)
	dv.spin = 0.0
	dv.landed = true
	if not _strike.is_empty():
		_strike["roll"] = int(info.roll)   # (a natural 20 stops time when its blow lands, fx_totem_hit)
	if int(info.roll) == 20:
		sfx.play("dice_crit")
	elif int(info.roll) == 1:
		sfx.play("dice_fumble")
	else:
		sfx.play("dice_land")
	var bands: Array = info.get("bands", [])
	var bi := int(info.get("index", -1))
	var missed := false
	if bi >= 0 and bi < bands.size() and int(bands[bi].get("damage", 0)) == 0 and String(bands[bi].get("text", "")) == "Miss":
		sfx.play("miss")
		missed = true
	var c := dv.position + dv.die_center()
	var col := UITheme.GOLD if int(info.roll) == 20 else (Color("ff6a5a") if int(info.roll) == 1 else Color(0.7, 0.6, 1.0))
	DuelFX.flash(fx_layer, c, col, 220.0, 0.5 / speed)
	DuelFX.burst(fx_layer, c, col, 26 if int(info.roll) == 20 else 14, 420.0, 12.0, 0.6, Vector2.ZERO, 180.0, Vector2.UP, speed)
	# (29 October, Gary: the battle's words "go by very quickly") long enough
	# to read what was rolled and what it does
	var said := "Rolled"
	if bi >= 0 and bi < bands.size():
		said += " " + DuelCards.outcome_text(int(bands[bi].get("damage", 0)), bands[bi].get("effects", []), "foe", String(bands[bi].get("text", "Miss")))
	else:
		said += " " + String(info.get("text", ""))
	await pause(_read(1.2, said))
	if tutor != null:
		# the die stays up while Bram explains it (the Lantern Duel's scripted
		# line, or the one-off lesson in a later duel)
		await tutor.event("fate" if _pi == me else "rival_fate")
		await tutor.lesson("fate", "That's a Fate roll. High, and it hits hard; low, nothing. The die doesn't care who you are.", "Fate", "die")
		# (16 December, the critic's j: two boxes, the second muddled: "A
		# narrow one's steady money.")
		# (17 December, the critic's night review, 4: it was said when Tam's
		# Hound rolled: advice on a choice the player couldn't make yet. Now
		# it waits for a Fate move of his own: as his Totem that has one is
		# called, fx_call, or here at his own first roll.)
		if _pi == me:
			await tutor.lesson("fate_bands", FATE_BANDS, "Fate", "detail")
	_dice_view = null
	var tw := dv.create_tween()
	tw.tween_property(dv, "modulate:a", 0.0, 0.15 / speed)
	tw.tween_callback(dv.queue_free)
	# (29 October) a Miss still flies: the blow goes wide of its mark
	var att = _strike.get("attacker")
	if missed and att is DuelTotem and (att as DuelTotem).owner == _pi and not bands.is_empty():
		await _whiff(att)


## A blow that misses (29 October): it still crosses the Circle, and goes
## past its target, a puff where it lands, and MISS.
func _whiff(att: DuelTotem) -> void:
	var to2: Vector2
	if field != null:
		var aim: Vector3 = _strike.get("aim3", _body3(att))
		var wide := aim + Vector3(1.5 if randf() < 0.5 else -1.5, -0.5, 0.5 if att.owner == me else -0.5)
		wide.y = maxf(0.3, wide.y)
		_strike["to3"] = wide
		_strike["k"] = 0.8
		to2 = field.world_to_stage(wide)
		await _deliver(att, to2)
		to2 = field.world_to_stage(wide)   # (25 November: where it is in the shot the blow ended in)
		field.burst(wide, Color(0.85, 0.85, 0.9), 16, 3.0, 0.5, 0.1, 0.0)
		field.floor_wave(wide * Vector3(1, 0, 1), Color(0.8, 0.8, 0.9), 1.8, 0.4 / speed)
	else:
		to2 = _target_point(att, _strike.get("target", DuelGame.NONE)) + Vector2(150, 40)
		await _deliver(att, to2)
		DuelFX.burst(fx_layer, to2, Color(0.85, 0.85, 0.9), 14, 260.0, 10.0, 0.5, Vector2.ZERO, 180.0, Vector2.UP, speed)
	DuelFX.number(fx_layer, to2 + Vector2(0, -50), "MISS", Color(0.85, 0.87, 0.95), 56, _read(1.0, "MISS") / speed)
	_strike["hit"] = {"_missed": true}
	await pause(0.3)
	_cam_home_soon(CAM_HOME_AFTER)


func fx_totem_hit(t: DuelTotem, amount: int, info: Dictionary) -> void:
	var v := _view(t)
	if v.totem != t:
		v.set_totem(t)
	var c := _center(v)
	var att = info.get("attacker")
	var src: String = info.get("source", "")
	_impact3 = _body3(t) if field != null else Vector3.ZERO
	# (29 October) the blow's own look where it lands: the attack's, a Rite's
	# element, or a Burn's or a Poison's
	var st := {}
	var struck: bool = att != null and src == "" and not _strike.is_empty() and _strike.get("attacker") == att   # (this attack's blow, not a Rite's or a Burn's)
	if struck:
		st = _strike.get("style", {})
		_strike["k"] = 0.85 if amount <= 20 else (1.2 if amount >= 50 else 1.0)
		_strike["to3"] = _impact3
		(_strike["hit"] as Dictionary)[t] = true
		# (25 November: a blow that matters has its crossing slowed, _deliver_staged)
		_strike["big"] = amount >= HIT_STOP_DAMAGE or t.weak_to(att.element()) or int(_strike.get("roll", 0)) == 20 \
			or (amount > 0 and t.is_knocked_out())
		await _deliver(att, c)
		strike_lands.emit(t, amount)   # (24 November: a film cuts to the blow as it lands)
		c = _center(v)   # (where it is now: the camera may have whipped to it)
	elif src == "thorns" or src == "recoil":
		DuelFX.burst(fx_layer, c, Color("9be15d") if src == "thorns" else Color(1, 0.6, 0.4), 14, 300.0, 10.0, 0.5, Vector2.ZERO, 180.0, Vector2.UP, speed)
	elif String(info.get("element", "")) != "":
		st = DuelFXStyle.attack_style("", String(info.element), {}, 0)
	elif src == "burn" or src == "poison":
		st = DuelFXStyle.attack_style("", "fire" if src == "burn" else "venom", {}, 0)
	var absorbed := int(info.get("absorbed", 0))
	if absorbed > 0:
		sfx.play("shield_block")
		DuelFX.shockwave(fx_layer, c, Color("9fe8ff"), 150.0 * v.depth, 0.4 / speed, 1.0, 8.0)
		if amount <= 0:
			# (the whole blow stopped: say so where the damage number would be)
			DuelFX.number(fx_layer, c + Vector2(0, -10), "BLOCKED", Color("9fe8ff"), 64, _read(1.0, "") / speed)
		if field != null:
			DuelStrikeFX.shield(field, _foot3(t), Color("9fe8ff"), 1.25, 0.2 / speed)
	# (11 November) what the blow did, in numbers, by the Totem: the shield's
	# share, and its Health before and after (DuelViews.HitStrip)
	_hit_strip(t, v, amount, absorbed)
	_last_hit_pos = c
	if amount <= 0:
		await pause(0.2)
		if struck:
			_cam_home_soon(CAM_HOME_AFTER)
		if tutor != null and absorbed > 0 and t.owner == me:
			await tutor.event("absorbed")
		return
	var weak: bool = att != null and t.weak_to(att.element())
	sfx.play("hit_weak" if weak else ("hit_heavy" if amount >= 40 else "hit_light"))
	if amount >= CRY_HURT_DAMAGE and src != "burn" and src != "poison" and not t.is_knocked_out():
		_cry(t, "hurt", 0.12)   # (a heavy blow it lives through; its fall has its own cry)
	_clip(t, "hit", speed)
	var col := Color(1.0, 0.45, 0.35)
	if att != null:
		col = DuelFX.light(att.element())
	elif src == "burn":
		col = Color(1.0, 0.55, 0.2)
	elif src == "poison":
		col = Color(0.65, 1.0, 0.3)
	elif String(info.get("element", "")) != "":
		col = DuelFX.light(String(info.element))   # (a Rite's)
	_impact(c, col, amount, st)
	if amount >= 40:
		punch(c, 0.025 + minf(float(amount), 120.0) * 0.0002)
	# (4 November) a big blow: the glow flares, and time stops for a blink
	# once the impact has begun (a frame or two in, so the sparks are out)
	var crit: bool = struck and int(_strike.get("roll", 0)) == 20
	var big: bool = amount >= HIT_STOP_DAMAGE or weak or crit
	if field != null:
		field.impact_glow(1.0 if big else 0.5)
		if crit:
			field.crit_ring(_foot3(t))   # (13 November, Gary's yes: gold across the floor)
	if big:
		_buzz(Haptics.BLOW)
	# (29 November, Gary's yes) a Summon's blow that knocks it out: time
	# slows right down as it lands, for a moment, in place of the blink
	var summon_ko: bool = not _summon_blow.is_empty() and t.is_knocked_out()
	if summon_ko and field != null:
		field.impact_glow(1.0)
	if (big or summon_ko) and _may_slow():
		await get_tree().process_frame
		await get_tree().process_frame
		if summon_ko:
			await _slow_time(SUMMON_KO_SLOW, SUMMON_KO_MS, SUMMON_KO_RAMP_MS)
		else:
			await _slow_time(HIT_STOP_SCALE, HIT_STOP_MS, HIT_STOP_RAMP_MS)
	v.flash = 1.0
	v.flash_color = HIT_FLASH_COL if _cine() else Color(1, 0.3, 0.25)
	if weak and att != null and att.owner == me and t.owner != me:
		_coach("weakness")
		story_bark("weakness_on_rival")
	if att != null and att.owner == me and t.owner == rival:
		if t.has_keyword("guardian"):
			story_bark("rival_guardian_hit")
		if amount >= 60:
			story_bark("my_big_hit")
	# (12 November, Gary's yes: the number in the blow's own colour, the
	# element's, a little lighter so it reads; it was always red, or orange
	# for a weakness, which still says so under it in gold)
	# (12 November, later, Gary's yes: a natural 20 on the strike's roll shows
	# as a critical, the number bigger and gold, CRITICAL under it)
	var under := hit_tag(crit, weak)
	var nl := DuelFX.number(fx_layer, c + Vector2(0, -10), "-%d" % amount, CRIT_GOLD if crit else hit_number_colour(col),
		CRIT_SIZE if crit else (96 if amount >= 50 or weak else 80), _read(1.1 if not crit else 1.4, under) / speed, under)
	if crit:
		_crit_mark(nl)
	# knocked back, then settles (5 November: away from whatever struck it,
	# and further the harder the blow)
	var push := Vector2(0, -16) if t.owner == me else Vector2(0, 12)
	if att != null and (_strike.get("melee", false) or _cine()):
		var away := c - _center(_view(att))
		if away.length() > 1.0:
			push = away.normalized() * (minf(KNOCKBACK_MAX, KNOCKBACK_PX + float(amount) * KNOCKBACK_PER_DAMAGE) if _cine() else 22.0)
	var tw := create_tween()
	tw.tween_property(v, "offset", push, 0.05 / speed)
	for k in 3:
		tw.tween_property(v, "offset", push * 0.5 + Vector2(randf_range(-10, 10), randf_range(-4, 4)), 0.04 / speed)
	tw.tween_property(v, "offset", Vector2.ZERO, 0.12 / speed)
	create_tween().tween_property(v, "flash", 0.0, 0.45 / speed)
	if _cine() and not t.is_knocked_out():
		# (5 November) it squashes under the blow and springs back
		v.pop = HIT_SQUASH
		create_tween().tween_property(v, "pop", 1.0, 0.4 / speed).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	await pause(HIT_PAUSE)
	if field != null and att != null:
		# (4 November: home after the attack, not after each of its blows)
		_cam_home_soon(CAM_HOME_AFTER)
	if tutor != null:
		if weak and att != null and att.owner == me and t.owner != me:
			await tutor.event("weakness")
			await tutor.lesson("weakness", "See that? Every element hurts something and fears something. Twelve of them. Hit a Totem on the element it fears and the blow does half as much again; the little sign on every card says what it fears. The chart in the menu has all twelve, but you'll learn them the way I did: by getting hit.", "The elements", "foe:" + t.id())
		elif t.owner == me:
			await tutor.event("hit_mine")


## A damage number's colour: the blow's (its element's light), drawn a
## little towards white so even a dark one reads over the field.
static func hit_number_colour(col: Color) -> Color:
	return col.lerp(Color.WHITE, 0.18)


## A critical's number: gold, bigger, and the word under it (with the
## weakness's, when it's both).
const CRIT_GOLD := Color(1.0, 0.84, 0.3)
const CRIT_SIZE := 124


static func hit_tag(crit: bool, weak: bool) -> String:
	if crit and weak:
		return "CRITICAL  ·  WEAK! ×1.5"
	if crit:
		return "CRITICAL"
	return "WEAK!  ×1.5" if weak else ""


## A critical's number made to stand out: a gold edge round its letters
## and a beat bigger as it lands.
func _crit_mark(l: Label) -> void:
	if l == null or not is_instance_valid(l):
		return
	l.add_theme_color_override("font_outline_color", Color(0.45, 0.27, 0.02, 1.0))
	l.add_theme_constant_override("outline_size", maxi(14, CRIT_SIZE / 5))
	l.scale = Vector2(2.4, 2.4)


## The Health strip by a Totem that's just been hit (DuelViews.HitStrip):
## under the damage number, following the Totem on the screen as the camera
## moves, kept inside the picture. Not in a film (nothing's written over the
## Night of the White Sky's duel), nor at the tests' autoplay speeds.
const HIT_STRIP_SECS := 1.7
var _strips := {}   # the strip up for each Totem (one at a time: a second blow takes its place)

func _hit_strip(t: DuelTotem, v: DuelViews.TotemView, amount: int, absorbed: int) -> void:
	if _filmed() or speed > 4.0 or fx_layer == null:
		return
	if amount <= 0 and absorbed <= 0:
		return
	var old = _strips.get(t)
	var before_was := -1
	if old != null and is_instance_valid(old):
		before_was = (old as DuelViews.HitStrip).before   # (two blows in a breath: from where the first began)
		(old as Node).queue_free()
	var hs := DuelViews.HitStrip.new()
	hs.after = maxi(0, t.hp_left())
	hs.before = before_was if before_was >= 0 else hs.after + maxi(0, amount)
	hs.max_hp = maxi(1, t.max_hp())
	hs.before = mini(hs.before, hs.max_hp)
	hs.absorbed = absorbed
	hs.shield_left = t.shield
	hs.name_text = t.card_name()
	hs.mine = t.owner == me
	fx_layer.add_child(hs)
	_strips[t] = hs
	var life := _read(HIT_STRIP_SECS, "") / speed
	var tw := hs.create_tween().set_parallel(true)
	tw.tween_property(hs, "t", 1.0, life)
	tw.tween_property(hs, "drain", 1.0, 0.55 / speed).set_delay(0.3 / speed).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.chain().tween_callback(hs.queue_free)
	# it rides with the Totem's body on the screen, under the number
	hs.where = func() -> Vector2:
		if not is_instance_valid(v):
			return hs.position
		var at := _center(v) + Vector2(-DuelViews.HitStrip.W * 0.5, 64.0)
		at.x = clampf(at.x, 24.0, DESIGN.x - DuelViews.HitStrip.W - 24.0)
		at.y = clampf(at.y, 150.0, DESIGN.y - 330.0)
		return at
	hs.position = hs.where.call()
	hs.tree_exiting.connect(func() -> void:
		if _strips.get(t) == hs:
			_strips.erase(t))


## A Totem's Health strip taken away now, faded over `secs`.
func _strip_away(t: DuelTotem, secs: float) -> void:
	var hs = _strips.get(t)
	if hs == null or not is_instance_valid(hs):
		return
	_strips.erase(t)
	var tw := (hs as Node).create_tween()
	tw.tween_property(hs, "modulate:a", 0.0, maxf(secs, 0.01))
	tw.tween_callback((hs as Node).queue_free)


func fx_life_hit(pi: int, amount: int, info: Dictionary) -> void:
	var p: DuelViews.PlayerPanel = panels[pi]
	var to := _life_center(pi)
	var att = info.get("attacker")
	var land3: Vector3 = field.life_world(pi) if field != null else Vector3.ZERO
	# the blow that ends the duel lands slowly, the camera close (27 October)
	var finishing: bool = game.players[pi].life <= 0 and not _finished_slow and not _watching_fast()
	if finishing:
		await _finishing_start(pi, land3)
	if info.get("spill", false):
		if field != null and _impact3 != Vector3.ZERO:
			var b3 := field.bolt(_impact3, land3, Color(1, 0.35, 0.4), 0.28 / speed, 0.7, 1.0)
			await b3.arrived
		else:
			var b := DuelFX.projectile(fx_layer, _last_hit_pos, to, Color(1, 0.35, 0.4), 0.28 / speed, 26.0, 80.0)
			await b.arrived
	elif att != null and not _strike.is_empty() and _strike.get("attacker") == att:
		_strike["to3"] = land3
		_strike["big"] = amount >= HIT_STOP_DAMAGE or int(_strike.get("roll", 0)) == 20
		if field != null:
			await _deliver(att, field.world_to_stage(land3))
		else:
			await _deliver(att, to)
	if field != null:
		_impact3 = land3
		# (29 October) the blow's own element where it lands, and the red of Life lost
		var lst: Dictionary = _strike.get("style", {}) if (att != null and _strike.get("attacker") == att) else {}
		if not lst.is_empty() and not info.get("spill", false):
			field.strike_impact(lst, land3, amount >= 50, 1.0, _cine())
		else:
			field.burst(land3, Color(1, 0.35, 0.4), 40, 7.0, 0.7, 0.13, 0.0)
			field.flash_light(land3, Color(1, 0.3, 0.4), 9.0, 0.5 / speed)
		field.floor_wave(land3 * Vector3(1, 0, 1), Color(1, 0.35, 0.4), 4.0, 0.5 / speed)
		field.impact_glow(1.0 if amount >= HIT_STOP_DAMAGE else 0.6)
		# (5 November) the whole picture takes the blow: the punch, the kick, and
		# the edges in the blow's colour (the rival's; yours flare red, below)
		if pi == rival:
			_blow_lands(land3, lst.col if lst.has("col") else Color(1, 0.35, 0.4), amount >= HIT_STOP_DAMAGE, WASH_LIFE)
		else:
			_blow_lands(land3, Color.WHITE, amount >= HIT_STOP_DAMAGE, 0.0)
	sfx.play("life_hit")
	p.flash = 1.0
	p.shake = 10.0
	var col := Color(1, 0.3, 0.4)
	DuelFX.flash(fx_layer, to, col, 220.0, 0.45 / speed)
	DuelFX.burst(fx_layer, to, col, 26, 520.0, 14.0, 0.6, Vector2(0, 300), 180.0, Vector2.UP, speed)
	shake(8.0 + minf(float(amount), 100.0) * 0.1)
	punch(Vector2(FIELD_CX, 476), 0.02)
	# (4 November) a big blow on Life stops time for a blink (not the
	# finishing one, which has its own slow motion)
	var crit: bool = att != null and _strike.get("attacker") == att and int(_strike.get("roll", 0)) == 20
	if not finishing and (amount >= HIT_STOP_DAMAGE or crit):
		_buzz(Haptics.BLOW)
	if not finishing and (amount >= HIT_STOP_DAMAGE or crit) and _may_slow():
		await get_tree().process_frame
		await get_tree().process_frame
		await _slow_time(HIT_STOP_SCALE, HIT_STOP_MS, HIT_STOP_RAMP_MS)
	# (2 November, Gary: "it doesn't explain why each player is getting hurt
	# ... 10 every turn": a draw from an empty deck is tagged on the number,
	# and the first one brings Bram's words on it)
	var fatigue: bool = String(info.get("source", "")) == "fatigue"
	var tag := "SPILL-OVER" if info.get("spill", false) else ("EMPTY DECK" if fatigue else "")
	var num_at := _life_number_pos(pi)
	if pi == rival and _letterbox != null and _letterbox.amount > 0.3:
		num_at.y += 70.0   # (under the top bar of the finishing blow)
	if crit and tag == "":
		tag = "CRITICAL"
	var ln := DuelFX.number(fx_layer, num_at, "-%d" % amount, CRIT_GOLD if crit else Color("ff4d6a"), (CRIT_SIZE - 16) if crit else (88 if tag == "" else 70),
		_read(1.2, tag) / speed, tag)
	if crit:
		_crit_mark(ln)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(p, "flash", 0.0, 0.5 / speed)
	tw.tween_property(p, "shake", 0.0, 0.45 / speed)
	if pi == me:
		_vignette(Color(1, 0.05, 0.1))
	if pi == rival and not finishing:
		if att != null and att.owner == me and amount >= 60:
			story_bark("my_big_hit")
		_rival_life_barks()
	await pause(LIFE_HIT_PAUSE if not finishing else 0.4)
	if finishing:
		await _finishing_end(to)
	if field != null:
		if finishing:
			field.cam_home(0.7 / speed)
		else:
			_cam_home_soon(CAM_HOME_AFTER)   # (4 November: home after the attack, not after each blow)
	if fatigue and tutor != null and not finishing:
		await tutor.lesson("fatigue", _fatigue_lesson(pi, amount), "Running dry", "life")
	# (16 December, the critic's 6, g and h, Gary's yes: a 30 took 26 off
	# Tam's Life and nobody said why; SPILL-OVER was a tag with no words)
	if tutor != null and not finishing and not fatigue:
		if info.get("spill", false):
			await tutor.lesson("spill", "Hit a Totem for more than it has left and the rest spills over onto its duellist's Life. Save your heavy move for the one that's nearly down.", "Life and Guard", "life" if pi == rival else "")
		if int(info.get("guarded", 0)) > 0:
			await tutor.lesson("guard_life", "The number by a duellist's Life is their own Guard: the person's, not the stance. It comes off every blow that reaches them, but no blow lands for less than %s." % _in_words(DuelRules.guard_min_hit), "Life and Guard", "life" if pi == rival else "")
	if pi == me:
		await _blank_eye_check()


## A small number as it's said ("twenty"), for Bram's lines; figures past a hundred.
static func _in_words(n: int) -> String:
	var tens := {10: "ten", 20: "twenty", 30: "thirty", 40: "forty", 50: "fifty", 60: "sixty", 70: "seventy", 80: "eighty", 90: "ninety", 100: "a hundred"}
	var ones := ["nought", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"]
	if n >= 0 and n < 10:
		return ones[n]
	return String(tens.get(n, str(n)))


## Why Life goes when a deck runs out (2 November): a friendly game's
## evening clock, or a real duel's price for an empty deck.
func _fatigue_lesson(pi: int, amount: int) -> Array:
	if game.friendly or game.gentle_deck:
		# (16 December, the critic's 27 and table, r: one box for two of 43
		# and 28 words, "the game itself wears you both down")
		return [
			"Deck's empty: nothing to draw. In a friendly that costs you nothing till both decks are out. Then the evening's getting on, and it takes %s Life from each of you, every turn." % _in_words(amount),
		]
	var whose := "Your" if pi == me else "Their"
	return [
		"%s deck's run dry. There's nothing left to draw, and the Circle doesn't let that pass: every draw from an empty deck costs %d Life instead of a card, every turn until the duel's over." % [whose, amount],
		"So a deck is a clock. Twelve cards is a short one; a bigger deck, or cards that go back into it, keep you in the duel longer. Count what's left on both sides, and finish the duel before the cards do.",
	]


## The finishing blow (27 October, Gary: "add all the go battles"): time
## slows to a crawl as it flies, the camera closes in on where it lands, the
## edges of the screen darken, and the one going down says their last line.
var _finished_slow := false
var _slow_shade: ColorRect
const FINISH_SLOW := 0.35


func _watching_fast() -> bool:
	return _watching() and speed > 4.0   # (the tests' autoplay at 20x: no slow motion)


func _finishing_start(pi: int, land3: Vector3) -> void:
	_finished_slow = true
	_buzz(Haptics.LONG)   # (the blow that ends it)
	if pi == rival:
		story_bark("rival_falls")
	_slow_shade = ColorRect.new()
	_slow_shade.color = Color(0, 0, 0, 0)
	_slow_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_slow_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slow_shade.material = _vignette_material()
	overlay.add_child(_slow_shade)
	overlay.move_child(_slow_shade, 0)
	var tw := _slow_shade.create_tween()
	tw.tween_property(_slow_shade, "color:a", 0.75, 0.25)
	if field != null:
		if bool(_strike.get("staged", false)) and bool(_strike.get("shots", true)):
			field.cam_cut_home()   # (25 November: from the striker's close-up, a cut; the lean is from home)
		field.cam_focus(land3, 1.0, 0.45)
		if DuelRules.cinematic and not _filmed():
			field.slow_grade(true, 0.4)   # (4 November: the colour drains with the clock)
	_bars(true)   # (4 November: the black bars of a film for the last blow)
	Engine.time_scale = FINISH_SLOW
	sfx.play("ascend")


func _finishing_end(at: Vector2) -> void:
	DuelFX.flash(fx_layer, at, Color(1, 0.95, 0.85), 420.0, 0.5)
	await pause(0.25)
	# back up to speed over a moment of real time (4 November: _time_ramp,
	# shared with the hit-stop and the knockout's slow motion)
	await _time_ramp(FINISH_SLOW, 450)
	if field != null and is_inside_tree():
		field.slow_grade(false, 0.5)
	_bars(false)
	if _slow_shade != null and is_instance_valid(_slow_shade):
		var tw := _slow_shade.create_tween()
		tw.tween_property(_slow_shade, "color:a", 0.0, 0.4)
		tw.tween_callback(_slow_shade.queue_free)


## A shade dark at the screen's edges and clear in the middle.
static func _vignette_material() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
void fragment() {
	vec2 c = UV - 0.5;
	float r = length(c * vec2(1.0, 0.75)) * 2.0;
	COLOR = vec4(0.0, 0.0, 0.0, COLOR.a * smoothstep(0.35, 1.05, r));
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	return m


func _exit_tree() -> void:
	_time_gen += 1            # (a freeze or slow motion still running leaves the clock alone from here)
	Engine.time_scale = 1.0   # (never left slow, whatever ended the duel)


## Story barks tied to the rival's Life: below a third ("rival_life_third"),
## and the player pulling ahead ("my_lead": less of their Life left than of
## yours, once they've lost a fifth of it).
func _rival_life_barks() -> void:
	var q: DuelPlayer = game.players[rival]
	var p: DuelPlayer = game.players[me]
	if q.life > 0 and q.life * 3 <= q.max_life:
		story_bark("rival_life_third")
	if q.max_life > 0 and p.max_life > 0 and q.life * 5 <= q.max_life * 4 \
			and float(q.life) / q.max_life < float(p.life) / p.max_life:
		story_bark("my_lead")


## Aldric's duel (spec.blank_eye): the first time your Life drops below a
## third, the duel freezes for a beat; the blank card in its slot flickers and
## a faint image shows on it, a white eye inside a ring of runes, then fades.
func _blank_eye_check() -> void:
	if not spec.get("blank_eye", false) or _barked.has("_blank_eye") or game.over:
		return
	var p: DuelPlayer = game.players[me]
	if p.life <= 0 or p.life * 3 > p.max_life:
		return
	_barked["_blank_eye"] = true
	var slot := stage.get_node_or_null("BlankCardSlot")
	if slot == null:
		return
	if field != null:
		field.cam_home(0.3)
	await pause(0.5)
	await slot.show_eye(2.4 / speed)
	if _herald != null and field != null:
		# Aldric doesn't see it. The Pale Herald's hood turns, very slightly.
		_herald.turn_hood(field.life_world(me))
		field.cam_focus(_herald.hood_pos(), 0.12, 0.8 / speed)
		await pause(1.6)
		field.cam_home(0.6)
	elif _herald2d != null:
		var tw := _herald2d.create_tween().set_parallel(true)
		tw.tween_property(_herald2d, "skew", -0.12, 0.9 / speed).set_trans(Tween.TRANS_SINE)
		tw.tween_property(_herald2d, "scale:x", _herald2d.scale.x * 0.9, 0.9 / speed).set_trans(Tween.TRANS_SINE)
		await pause(1.6)
	await pause(0.4)


func fx_heal(t: DuelTotem, amount: int) -> void:
	var v := _view(t)
	sfx.play("heal")
	var col := Color(0.45, 1.0, 0.55)
	v.flash = 0.8
	v.flash_color = col
	_clip(t, "victory", speed)
	create_tween().tween_property(v, "flash", 0.0, 0.6 / speed)
	if field != null:
		field.rise(_foot3(t), col, 40, 1.2, 1.4)
		field.floor_wave(_foot3(t), col, 2.8, 0.5 / speed)
		field.flash_light(_body3(t), col, 5.0, 0.6 / speed)
	else:
		DuelFX.rise(fx_layer, _foot(v) - Vector2(0, 10), col, 200.0 * v.depth, 34, 1.1, speed)
		DuelFX.shockwave(fx_layer, _foot(v), col, 180.0 * v.depth, 0.5 / speed, 0.3, 7.0)
	DuelFX.number(fx_layer, _center(v), "+%d" % amount, Color("7ee08a"), 76, _read(1.0, "") / speed)
	await pause(0.35)


func fx_life_gain(pi: int, amount: int) -> void:
	sfx.play("heal")
	var to := _life_center(pi)
	DuelFX.rise(fx_layer, to + Vector2(0, 40), Color(0.45, 1.0, 0.55), 260.0, 30, 1.0, speed)
	if amount > 0:
		DuelFX.number(fx_layer, _life_number_pos(pi), "+%d" % amount, Color("7ee08a"), 76, _read(1.0, "") / speed)
	else:
		DuelFX.number(fx_layer, _life_number_pos(pi), "SURVIVED!", UITheme.GOLD, 56, _read(1.3, "SURVIVED!") / speed)
	await pause(0.35)


func fx_status(t: DuelTotem, status: String) -> void:
	if status == "":
		return   # a condition was cleared; the nameplate redraws by itself
	if status == "poison":
		_coach("poison")
		if t.owner == me:
			story_bark("rival_poisons")
	var v := _view(t)
	var col: Color = DuelConditions.color(status)
	var c := _center(v)
	# (29 October) a blow that does no damage (a gaze, a snare, a Fate band
	# that only puts a condition on) still crosses to its target first
	var att = _strike.get("attacker")
	var hit: Dictionary = _strike.get("hit", {})
	if att is DuelTotem and (att as DuelTotem).owner != t.owner and not hit.has(t) and not hit.has("_missed") \
			and (is_same(_strike.get("target"), t) or bool(_strike.get("all", false))):
		hit[t] = true
		_impact3 = _body3(t) if field != null else Vector3.ZERO
		_strike["to3"] = _impact3
		_strike["k"] = 0.85
		await _deliver(att, c)
		_impact(c, DuelFX.light((att as DuelTotem).element()), 10, _strike.get("style", {}))
	if field != null and status == "silenced":
		# (12 November, Gary: "Show the silence"): the binder's ring leaps onto
		# it, the Glyph Warden's own glyphs in its violet, anything else's in
		# silver; it stays round its feet and its head while the Silence lasts
		var by: String = (att as DuelTotem).id() if att is DuelTotem else ""
		t.set_meta("silence_by", by)
		if att is DuelTotem and (att as DuelTotem).owner != t.owner:
			t.set_meta("silence_hold", true)
			var lc := DuelStatusMarks.SILENCE_GLYPH if by == "glyph_warden" else DuelStatusMarks.SILENCE_SILVER
			await get_tree().create_timer(field.glyph_leap(_foot3(att), _foot3(t), lc, 0.9 / speed)).timeout
			t.remove_meta("silence_hold")
	if field != null:
		# a ring of its colour: climbing the body for a boon, coming down round it for a condition
		field.status_ring(_foot3(t), col, DuelConditions.is_boon(status))
		match status:
			"burn":
				field.rise(_foot3(t), Color(1.0, 0.5, 0.15), 36, 0.9, 1.2)
			"poison":
				field.rise(_foot3(t), Color(0.6, 1.0, 0.3), 28, 1.1, 1.2)
			"stun":
				field.burst(_body3(t) + Vector3(0, 0.8, 0), Color(1.0, 0.9, 0.3), 20, 3.0, 0.6, 0.1, 0.0)
			_:
				field.rise(_body3(t), Color(0.7, 0.6, 1.0), 16, 1.3, 0.8)
		field.flash_light(_body3(t), col, 4.0, 0.4 / speed)
	else:
		match status:
			"burn":
				DuelFX.rise(fx_layer, _foot(v) - Vector2(0, 20), Color(1.0, 0.5, 0.15), 160.0 * v.depth, 30, 0.9, speed)
			"poison":
				DuelFX.rise(fx_layer, _foot(v) - Vector2(0, 20), Color(0.6, 1.0, 0.3), 160.0 * v.depth, 24, 1.1, speed)
			"stun":
				DuelFX.burst(fx_layer, c + Vector2(0, -60), Color(1.0, 0.9, 0.3), 18, 300.0, 12.0, 0.6, Vector2.ZERO, 180.0, Vector2.UP, speed)
			_:
				DuelFX.rise(fx_layer, c, Color(0.7, 0.6, 1.0), 120.0 * v.depth, 16, 1.2, speed)
	DuelFX.flash(fx_layer, c, col, 150.0 * v.depth, 0.4 / speed)
	var word := DuelConditions.display_name(status).to_upper() + "!"
	DuelFX.number(fx_layer, c + Vector2(0, 60), word, col, 44, _read(0.9, word) / speed)
	var snd := status
	if not status in ["burn", "poison", "stun", "sleep"]:
		snd = {"body": "poison", "mind": "stun", "soul": "sleep"}.get(DuelConditions.kind_of(status), "stun")
	sfx.play("status_" + snd)
	await pause(0.3)
	# the first time a condition (or boon) lands on either side, Bram says
	# what it does and how long it lasts, and it gets its Codex entry
	if tutor != null and (DuelConditions.is_condition(status) or DuelConditions.is_boon(status)):
		Game.meet_condition(status)
		await tutor.lesson("status:" + status, _status_lesson(t, status),
			"Conditions" if DuelConditions.is_condition(status) else "Boons",
			("totem:" if t.owner == me else "foe:") + t.id())


const FATE_BANDS := "Look close at a Fate move: it lists what each roll does, lowest to highest. Read it before you trust the die. A wide top band's worth a gamble; a narrow one isn't."

## What a condition does, as Bram would say it (17 December, the critic's
## night review, 3: "Rooted now. Can't Shift, and can attack only the slot
## opposite." was the card's words, with "slot" and with Shift before it's
## taught). {n}: its number, in words; {whose}: "your" or "their". Anything
## not here is said from its card text, with the same words put right.
const STATUS_SAID := {
	"rooted": "it can't change places, and can only strike what's straight across from it",
	# (17 December, the afternoon review's 11: without "Dawn", the last Ashford
	# memory that said it; {t}: how many turns, in words)
	"burn": "it loses {n} as {each}{whose} next {t} starts",
	"poison": "it takes {n} at each of {whose} Dawns, until it's cured",
	"stun": "it misses its next attack",
	"sleep": "it can't attack, and wakes when something hurts it",
	"marked": "every blow on it lands {n} harder",
	"shielded": "the next blow on it lands {n} lighter",
	"empowered": "its next blow lands {n} harder",
	"regenerating": "it mends {n} at each of {whose} Dawns",
}
const STATUS_N := {"burn": "burn_damage", "poison": "poison_damage", "marked": "marked_bonus",
	"shielded": "shielded_amount", "empowered": "empowered_bonus", "regenerating": "regen_heal"}


## Bram's one line on a condition: what it does, and how long it lasts.
func _status_lesson(t: DuelTotem, status: String) -> String:
	var who := "Your %s" % t.card_name() if t.owner == me else "Their %s" % t.card_name()
	var nm := DuelConditions.display_name(status)
	if STATUS_SAID.has(status):
		var n := int(DuelRules.get_value(String(STATUS_N[status]))) if STATUS_N.has(status) else 0
		var said: String = String(STATUS_SAID[status]).replace("{n}", _in_words(n)).replace("{whose}", "your" if t.owner == me else "their")
		var turns0 := DuelConditions.turns(status)
		var tail := "."
		if said.contains("{t}"):
			said = said.replace("{each}", "" if turns0 <= 1 else "each of ").replace("{t}", "turn" if turns0 <= 1 else "%s turns" % _in_words(turns0))
			return "%s's %s: %s." % [who, nm, said]
		if DuelConditions.breaks_free(status):
			tail = ", until it breaks free or it's cured."
		elif turns0 == 0:
			tail = "." if said.contains("until") or said.contains("next") else (", until it's cured." if DuelConditions.is_condition(status) else ", until it's used up.")
		elif said.contains("each of"):
			tail = ", for %s." % ("one turn" if turns0 == 1 else "%s turns" % _in_words(turns0))
		else:
			tail = ". %s, then it's %s." % ["One turn" if turns0 == 1 else "%s turns" % _in_words(turns0).capitalize(),
				"free" if DuelConditions.is_condition(status) else "gone"]
		return "%s's %s: %s%s" % [who, nm, said, tail]
	var what := DuelConditions.describe(status).replace("its owner's Dawn", "each of %s Dawns" % ("your" if t.owner == me else "their")) \
		.replace("the slot opposite", "what's straight across from it")
	var turns := DuelConditions.turns(status)
	var lasts := ""
	if DuelConditions.breaks_free(status):
		lasts = "It stays until it breaks free, or it's cured."
	elif turns == 0:
		lasts = "It stays until it's cured." if DuelConditions.is_condition(status) else "It stays until it's used up."
	elif turns == 1:
		lasts = "One turn, then it's gone."
	else:
		lasts = "%s turns, then it's gone." % ["Two", "Three", "Four", "Five"][clampi(turns - 2, 0, 3)]
	return "%s's %s now. %s %s" % [who, nm, what, lasts]


## A Totem knocked out (29 October, Gary: "When a card dies can we have the
## creature turn to dust or diamonds rather then just fall over"): no more
## falling over (the model's defeat clip). It stops still, turns to crystal
## from its feet up, cracks, and bursts into diamonds that fade into
## sparkling dust (DuelField3D.crystal_death; DuelCrystal.shatter_2d on the
## flat field), its card going to light. A Totem swept back to the hand (a
## bounce, Undertow) comes here too, and goes back into its card instead.
func fx_ko(t: DuelTotem) -> void:
	var v: DuelViews.TotemView = views[t.owner][t.slot]
	v.set_totem(t)
	var c := _center(v)
	if not t.is_knocked_out():
		await _recall(t, v)
		return
	# (16 December evening: a remark that's about one Totem is said only of
	# it, spec.bark_of: Tam's "Steady, girl. Back you come." of his Hound,
	# not of the Pebblit beside her)
	if t.owner == rival:
		if _bark_of("rival_ko_own", t):
			story_bark("rival_ko_own")
		if t.has_keyword("guardian"):
			story_bark("rival_guardian_ko")
	elif _bark_of("rival_kos_mine", _strike.get("attacker") if not _strike.is_empty() else null):
		story_bark("rival_kos_mine")
	var gem := DuelFXStyle.gem(t.element())
	var glass := Color(0.82, 0.94, 1.0).lerp(gem, 0.3)
	sfx.play("cast_frost", 1.15)
	_cry(t, "ko")   # (its last cry as the crystal takes it, before it breaks)
	var burst := func() -> void:
		sfx.play("ko")
		_buzz(Haptics.HEAVY)
		shake(12.0)
		var at := _center(v)   # (where it is now, under the close-up)
		punch(at, 0.045)
		if field != null:
			field.impact_glow(1.2)
			# (5 November) the burst punches the picture and kicks the camera, the
			# edges in the glass's colour
			_blow_lands(_body3(t), glass, true, WASH_KO)
		# (4 November) the burst in slow motion, the colour draining for it
		_slow_time(KO_SLOW, KO_SLOW_MS, KO_SLOW_RAMP_MS)
		# (higher under the close-up, clear of the toasts in the middle)
		# (13 November, Gary's yes: its Health strip, still up from the blow
		# that broke it and saying so, goes as the words come: kept inside
		# the picture by the strip's own clamp, it sat under them, the two
		# printed over each other on the rival's row)
		_strip_away(t, 0.18 / speed)
		DuelFX.number(fx_layer, at + Vector2(0, -150 if _cine() else -70), "KNOCKED OUT", Color("ff4d6a"), 54, _read(1.2, "KNOCKED OUT") / speed)
		# its plate goes as it bursts
		var tw := create_tween()
		tw.tween_property(v, "fade", 0.0, 0.45 / speed).set_ease(Tween.EASE_IN)
	if field != null:
		if _cine():
			# (4 November) a close-up for the crystal and the burst
			var sh: Array = field.shot_ko(t.owner, t.slot)
			field.cam_shot(sh[0], sh[1], 0.45 / speed, DuelField3D.SHOT_FOV_KO)
		else:
			field.cam_focus(_foot3(t), 0.4, 0.3 / speed)
		await field.crystal_death(t.owner, t.slot, t.element(), speed, func(stage: String) -> void:
			if stage == "crack":
				sfx.play("shield_block", 1.6)
			elif stage == "burst":
				burst.call())
		await pause(KO_TAIL)
	else:
		# the flat field: the cut-out goes to pale glass, cracks, and bursts
		v.flash_color = glass
		var tw0 := create_tween()
		tw0.tween_property(v, "flash", 0.85, 0.45 / speed)
		await tw0.finished
		sfx.play("shield_block", 1.6)
		DuelFX.burst(fx_layer, c, Color.WHITE, 10, 160.0, 8.0, 0.4, Vector2(0, 300), 180.0, Vector2.UP, speed)
		var tw1 := create_tween()
		for k in 4:
			tw1.tween_property(v, "offset", Vector2(randf_range(-5, 5), randf_range(-3, 3)), 0.06 / speed)
		await tw1.finished
		v.offset = Vector2.ZERO
		DuelCrystal.shatter_2d(fx_layer, c, glass, gem, v.depth, speed)
		var tw2 := create_tween().set_parallel(true)
		tw2.tween_property(v, "pop", 1.08, 0.08 / speed)
		tw2.tween_property(v, "fade", 0.0, 0.12 / speed).set_delay(0.04 / speed)
		burst.call()
		await pause(0.85)
	v.pop = 1.0
	v.fade = 1.0
	v.flash = 0.0
	v.set_totem(game.players[t.owner].slots[t.slot])
	if field != null:
		field.cam_home(0.7 / speed)
	if tutor != null and t.owner == rival:
		await tutor.event("ko_rival")


## A Totem swept back into its owner's hand (a bounce, Undertow): it shrinks
## back into its card in a swirl of its light, and the card goes home.
func _recall(t: DuelTotem, v: DuelViews.TotemView) -> void:
	var c := _center(v)
	var col := DuelFX.light(t.element())
	sfx.play("card_fly")
	if field != null:
		field.cam_focus(_foot3(t), 0.3, 0.3 / speed)
		field.swirl(_foot3(t), col, 0.7, 2.6)
		field.rise(_foot3(t), col, 30, 1.0, 1.0)
		field.flash_light(_body3(t), col, 5.0, 0.5 / speed)
	else:
		DuelFX.rise(fx_layer, _foot(v) - Vector2(0, 30), col, 160.0 * v.depth, 30, 1.0, speed)
	DuelFX.number(fx_layer, c + Vector2(0, -70), "BACK TO HAND", col.lightened(0.3), 46, _read(1.1, "BACK TO HAND") / speed)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(v, "pop", 0.15, 0.45 / speed).set_ease(Tween.EASE_IN)
	tw.tween_property(v, "fade", 0.0, 0.45 / speed).set_ease(Tween.EASE_IN)
	await tw.finished
	var home := Vector2(FIELD_CX, HAND_Y + 80) if t.owner == me else Vector2(FIELD_CX, 30)
	await _fly_card("" if (t.face_down and t.owner != me) else t.id(), _foot(v) - Vector2(0, 30), home, 0.3 / speed)
	v.pop = 1.0
	v.fade = 1.0
	v.flash = 0.0
	v.set_totem(game.players[t.owner].slots[t.slot])
	if field != null:
		field.cam_home(0.6 / speed)


## (28 November) `blow`: the game has the Demigod throw its own blow on the
## field after it lands (DuelGame._summon_strike, SummonBlow): it stays
## standing, the bars stay up, and fx_summon_cast / _reach / _after / _away
## play it. Without it (the stills tests), it roars and goes, as before.
var _summon_blow := {}

func fx_summon(pi: int, card: DuelCard, blow := false) -> void:
	_summon_blow = {}
	_hide_detail()
	_strike = {}
	# (28 November: it stays for its own blow, unless a film keeps it
	# standing for one of its own; 29 November, Gary's yes: your hand of cards
	# slides down out of the way meanwhile, so nothing hides it or your row)
	var stays := _filmed() and bool(spec.get("film_summon_stays", false))
	var keep := blow and field != null and not stays and SummonBlow.has_blow(card.id)
	_hand_aside = keep
	_layout_hand()
	if pi == rival and spec.get("crowd_on", {}).has("rival_summons"):
		# the crowd knows it from his banners before he can name it
		await _crowd(String(spec.crowd_on.rival_summons))
		story_bark("rival_summons")
		await pause(2.4)
	elif pi == me:
		if spec.get("mirrors_show", false) and not _barked.has("my_summons"):
			# the Trial of Light: every mirror in the hall shows the Demigod at once
			_mirrors_show(card)
			await pause(0.5)
		story_bark("my_summons")
	# (12 November) Gary's clip for it, the long one the first time, then the
	# short, when there is one; not in a filmed duel (the Night of the White
	# Sky directs its own Summon and lets the stinger ring on into the white).
	# The clip has its own sound, so its stinger isn't started under it: two
	# pieces of music at once (Orlanthe's clip has its own choir).
	# (14 November, Gary: "when bram plays the summon we need to see the
	# summons video": a film that asks for it has it too, spec.film_summon_clip;
	# summon_clip_on tells the film it's the whole screen now.)
	if not _filmed():
		await _fizzle_card(card.id, pi, false)
	var clip := "" if (_filmed() and not bool(spec.get("film_summon_clip", false))) else SummonVideo.pick(card.id)
	if clip == "" and not Music.stinger("summon_" + card.id):
		sfx.play("summon")
	_bars(true)   # (4 November: the black bars of a film, until the Demigod has landed)
	if clip != "":
		summon_clip_on = true
		# (a film's overlay is put away with the rest of the HUD: there the
		# video goes on the screen itself, or nothing of it would be seen)
		# (8 December: a film may ask for it blended in and out, film_summon_blend)
		await SummonVideo.play(self if _filmed() else overlay, card.id, spec.get("film_summon_blend", {}) if _filmed() else {})
		summon_clip_on = false
		summon_clips += 1
	else:
		var cine := SummonCine.new()
		cine.card_id = card.id
		cine.mine = pi == me
		cine.scene = DuelArt.summon_scene(card.id)
		cine.figure = DuelArt.summon(card.id)
		cine.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		overlay.add_child(cine)
		var tw := create_tween()
		cine.tween = tw
		tw.tween_property(cine, "t", 1.0, (3.2 if cine.has_art() else 1.9) / minf(speed, 2.0))
		await tw.finished
		cine.queue_free()
	var col := DuelFX.light(card.element())
	var landing := func() -> void:
		DuelFX.flash(fx_layer, Vector2(FIELD_CX, 470), col, 700.0, 0.6 / speed)
		sfx.play("summon_boom")
		_cry(card.id, "call", CRY_AFTER_LANDING)   # (12 November: its own voice as it lands, cry_<id>)
		if field != null:
			field.pillar(Vector3(0, 0, -0.8), col, 12.0, 5.0, 1.2 / speed)
			field.floor_wave(Vector3(0, 0, -0.8), col, 9.0, 0.9 / speed)
			field.burst(Vector3(0, 1.5, -0.8), col, 90, 12.0, 1.2, 0.18, 0.0)
			field.flash_light(Vector3(0, 2, -0.8), col, 16.0, 1.0 / speed, 14.0)
		shake(14.0)
		punch(Vector2(FIELD_CX, 476), 0.05)
		if field != null:
			field.impact_glow(1.3)
			if _cine():
				# (5 November) the landing: a shockwave standing up, dust rolling
				# out, stones thrown, the picture punched, the edges in its colour
				DuelStrikeFX.landing(field, Vector3(0, 0, -0.8), col)
				_blow_lands(Vector3(0, 1.0, -0.8), col, true, WASH_BIG)
	if keep and blow_seen(card.id):
		_summon_hurry_ok = true
		if _letterbox != null:
			_letterbox.note = HURRY_NOTE
	if field != null and DuelField3D.has_summon_model(card.id):
		# the Demigod itself comes down onto the field
		var hint_was := hint.visible
		hint.visible = false
		# (15 November: a film may bring it down at its own pace and keep it
		# standing for the blow, spec.film_summon_speed, film_summon_stays)
		var filmed := _filmed()
		var down_speed := float(spec.get("film_summon_speed", minf(speed, 2.0))) if filmed else minf(speed, 2.0)
		await field.summon_descend(card.id, col, down_speed, landing, stays, keep)
		hint.visible = hint_was
	else:
		landing.call()
	if keep:
		_summon_blow = {"pi": pi, "id": card.id, "el": card.element(), "hint": hint.visible}
		hint.visible = false
		return
	await _summon_done(pi)


## (29 November, Gary's yes) A Summon you've seen do its blow before (in
## this save) can be hurried along with a tap once its film is done: it
## all runs SUMMON_HURRY times as fast to its end (no slow motion meanwhile),
## "(Tap to hurry it along)" in the lower bar until then.
var _summon_hurry_ok := false
var _summon_hurried := false
const SUMMON_HURRY := 3.0
const HURRY_NOTE := "(Tap to hurry it along)"


## Has this Summon's blow been seen in this save? (Game.v2.summon_blow_seen)
static func blow_seen(id: String) -> bool:
	return bool((Game.v2.get("summon_blow_seen", {}) as Dictionary).get(id, false))


static func mark_blow_seen(id: String) -> void:
	if not Game.v2.has("summon_blow_seen"):
		Game.v2["summon_blow_seen"] = {}
	Game.v2["summon_blow_seen"][id] = true


func _summon_hurry() -> void:
	_summon_hurried = true
	_time_gen += 1   # (any slow motion under way lets the clock go)
	Engine.time_scale = SUMMON_HURRY
	if _letterbox != null:
		_letterbox.note = ""
	sfx.play("card_flip", 1.3, -8.0)


## The Summon gone: the bars down, your hand back up, and the lesson the
## first time.
func _summon_done(pi: int) -> void:
	_summon_hurry_ok = false
	if _summon_hurried:
		_summon_hurried = false
		Engine.time_scale = 1.0
	if _letterbox != null:
		_letterbox.note = ""
	_bars(false)
	if _hand_aside:
		_hand_aside = false
		_layout_hand()
	if tutor != null and pi == rival:
		await tutor.lesson("summon", "That was a Summon. One great blow, then it's gone, and it cost a fortune in Essence. Nobody can do that often.", "Summons")


## (28 November) The Summon's blow, readied: up or aside, turned on its
## targets, its power gathered; returns as the power leaves it.
func fx_summon_cast(_pi: int, _card: DuelCard, aims: Array) -> void:
	if _summon_blow.is_empty():
		return
	var pi: int = _summon_blow.pi
	var pts: Array = []
	for t in aims:
		if t is DuelTotem:
			pts.append(_body3(t))
	if pts.is_empty():
		pts.append(field.plate_world(1 - pi) + Vector3(0, 1.0, 0))
	sfx.play("cast_" + String(_summon_blow.el))
	await SummonBlow.cast(field, String(_summon_blow.id), String(_summon_blow.el), pts, pi == me, minf(speed, 2.0), DuelRules.cinematic)
	_cry(String(_summon_blow.id), "attack")


## Its blow on one of them, until it lands there (the damage comes next).
func fx_summon_reach(_pi: int, _card: DuelCard, t: DuelTotem, i: int) -> void:
	if _summon_blow.is_empty() or t == null:
		return
	if i > 0:
		sfx.play("cast_" + String(_summon_blow.el), randf_range(0.95, 1.08), -3.0)
	await SummonBlow.reach(field, String(_summon_blow.id), String(_summon_blow.el), _body3(t), _foot3(t), i, minf(speed, 2.0))


## What it does to the rest after its blow (`target`: the one it struck, if
## only one): the shock or the seals on the others, the rain or the light on
## its own side.
func fx_summon_after(_pi: int, _card: DuelCard, target) -> void:
	if _summon_blow.is_empty():
		return
	var pi: int = _summon_blow.pi
	var others: Array = []
	if target is DuelTotem:
		for t in game.players[1 - pi].totems():
			if t != target:
				others.append(_foot3(t))
	var allies: Array = []
	for t in game.players[pi].totems():
		allies.append(_foot3(t))
	var hold := SummonBlow.after(field, String(_summon_blow.id), String(_summon_blow.el), others, allies, field.plate_world(pi), minf(speed, 2.0))
	if hold > 0.0:
		await pause(hold)


## And it goes back up its column of light.
func fx_summon_away(_pi: int, _card: DuelCard) -> void:
	if _summon_blow.is_empty():
		return
	var pi: int = _summon_blow.pi
	mark_blow_seen(String(_summon_blow.id))
	var hint_was: bool = _summon_blow.hint
	_summon_blow = {}
	await pause(0.25)
	if field.summon_kept():
		await field.summon_away(minf(speed, 2.0))
	else:
		field.cam_home(0.8 / minf(speed, 2.0))
		await pause(0.5)
	hint.visible = hint_was
	await _summon_done(pi)


## Is Bram the one across the Circle (the practice round at the campfire)?
## Then his one-off lines are about his own cards.
## A Rite, the first time one is cast (2 November: a memory of Bram, the
## same words whoever cast it).
## (3 December, the critic's 6: in the Lantern Duel, where Bram's memory
## has said what a Rite is a moment before, only the advice)
const RITE_SHORT := "Spend a Rite when the board asks for it, not because it's in your hand."
const RITE_LESSON := "That was a Rite: magic you cast once, straight from the hand, and then it's gone to the discard. It answers at once, the moment it's cast: a wall of stone, a draught of healing, a bolt of fire. The Essence it costs is Essence you're not calling a Totem with, so spend it when the board asks for it, not because it's in your hand."


func _bram_rival() -> bool:
	var names: Array = spec.get("names", [])
	return names.size() > rival and String(names[rival]) == "Bram"


func fx_gift(pi: int, g: String) -> void:
	sfx.play("gift")
	_strike = {}
	var p: DuelPlayer = game.players[pi]
	# (a rival with no god isn't "the Unsworn": that's the player's name)
	var from: String = "A Divine Gift from %s" % Lore.GODS[p.patron()].name if p.patron() != "" \
		else ("A Divine Gift from the Unsworn" if pi == me else "Bound to no god")
	var at: Vector2 = panels[pi].position + panels[pi].portrait_center()
	DuelFX.flash(fx_layer, at, UITheme.GOLD, 260.0, 0.6 / speed)
	DuelFX.rise(fx_layer, at + Vector2(0, 40), UITheme.GOLD, 160.0, 40, 1.2, speed)
	await _banner(Lore.GIFTS[g].name.to_upper(), UITheme.GOLD, 1.2, 84, p.patron(), from)
	if pi == rival:
		story_bark("rival_gift")
	_refresh()
	# (17 December, the critic's 20: Bram's "bought with kneeling" is untrue
	# of the Unsworn's own, which kneels to nobody, and since the Gift went
	# out of the Prologue's day his own is the first the player sees. His is
	# his own thought; Bram's memory waits for the first god's Gift.)
	if tutor != null:
		if g == "unbound":
			if pi == me:
				await tutor.lesson("gift_own", "(Unbound Will. Two more cards, once a duel. Bram never taught me this one.)", "Gifts", "", "player")
		else:
			await tutor.lesson("gift", "A Gift. A god's favour, bought with kneeling. Nobody gets many.", "Gifts")


## Light Fingers (Wren): she's had a card out of your hand, and plays it as
## her own straight after.
func fx_light_fingers(pi: int, card: DuelCard) -> void:
	_hide_detail()
	_layout_hand()
	if pi == rival:
		story_bark("rival_steals")
	sfx.play("card_fly")
	var from := Vector2(FIELD_CX, HAND_Y + 60) if pi == rival else Vector2(FIELD_CX, 30)
	await _show_card_big(card.id, "LIGHT FINGERS", UITheme.GOLD, _read_card(1.1, card.id, false), from)
	if tutor != null and pi == rival:
		await tutor.lesson("steal", "She's had a card off you. Don't sit on what you can play now.", "Your hand", "hand")


## The Sunspire's Mirror (Aldric): at half Life the great mirror swings on its
## chains to put the sun on his side of the Circle.
func fx_mirror(pi: int) -> void:
	spec["_mirror_swung"] = true   # the story shows the mirror swung, afterwards
	_hide_detail()
	sfx.play("ascend")
	var col := Color(1.0, 0.92, 0.62)
	_screen_flash(Color(1.0, 0.96, 0.82, 0.55))
	if field != null:
		var at := Vector3(0, 0, -1.6) if pi == rival else Vector3(0, 0, 1.6)
		field.pillar(at, col, 14.0, 6.0, 1.6 / speed)
		field.floor_wave(at, col, 10.0, 1.0 / speed)
		field.flash_light(at + Vector3(0, 4, 0), col, 18.0, 1.4 / speed, 22.0)
	var sub := String(spec.get("mirror_text", "The great mirror swings to %s side of the Circle. Radiant cards cost one less there, for the rest of the duel." % _whose(String(game.players[pi].player_name)).to_lower()))
	await _banner("THE SUNSPIRE'S MIRROR", UITheme.GOLD, 2.0, 72, "", sub)
	_refresh()


## The Hall of Mirrors (spec.mirrors_show): a ring of tall mirrors round the
## Circle, every one of them showing the Demigod at once; they hold, then
## fade back to glass.
func _mirrors_show(card: DuelCard) -> void:
	var tex: Texture2D = DuelArt.summon(card.id)
	if tex == null:
		tex = DuelArt.summon_scene(card.id)
	var col := DuelFX.light(card.element())
	sfx.play("ascend")
	var panes: Array = []
	# round the hall: an ellipse about the Circle, its near side (the hand)
	# left open; behind the plates and the cards, as the walls are
	for side in [-1.0, 1.0]:
		for deg in [-62.0, -34.0, -6.0, 22.0, 50.0]:
			var a := deg_to_rad(deg)
			var c := Vector2(FIELD_CX + side * 830.0 * cos(a), 470.0 + 400.0 * sin(a))
			var m := MirrorPane.new()
			m.tex = tex
			m.col = col
			m.size = Vector2(140, 270) * lerpf(0.72, 1.0, (sin(a) + 1.0) * 0.5)
			m.position = c - m.size * 0.5
			m.pivot_offset = m.size * 0.5
			m.modulate.a = 0.0
			m.mouse_filter = Control.MOUSE_FILTER_IGNORE
			stage.add_child(m)
			stage.move_child(m, 0)
			panes.append(m)
	for m in panes:
		var tw := (m as Control).create_tween()
		tw.tween_property(m, "modulate:a", 1.0, 0.22 / speed)
		tw.parallel().tween_property(m, "lit", 1.0, 0.22 / speed)
		tw.tween_interval(2.0 / speed)
		tw.tween_property(m, "lit", 0.0, 0.7 / speed)
		tw.parallel().tween_property(m, "modulate:a", 0.0, 0.9 / speed)
		tw.tween_callback((m as Control).queue_free)
	_screen_flash(Color(col.r, col.g, col.b, 0.28))


## A shout from the crowd round the Circle, big across the top of the field.
func _crowd(text: String) -> void:
	sfx.play("duel_start")
	var l := UITheme.label(text, 120, UITheme.GOLD, "display_bold", 18)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(FIELD_CX - 900, 120)
	l.size = Vector2(1800, 170)
	l.pivot_offset = l.size * 0.5
	l.scale = Vector2(0.6, 0.6)
	l.modulate.a = 0.0
	fx_layer.add_child(l)
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "modulate:a", 1.0, 0.18 / speed)
	tw.tween_property(l, "scale", Vector2(1, 1), 0.3 / speed).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var hold := _read(1.4, text)
	tw.chain().tween_interval(hold / speed)
	tw.chain().tween_property(l, "modulate:a", 0.0, 0.5 / speed)
	tw.chain().tween_callback(l.queue_free)
	shake(6.0)
	await pause(hold - 0.1)


func fx_message(text: String) -> void:
	_toast(text)
	await pause(0.8)


func fx_game_over(winner: int, _reason: String) -> void:
	_time_gen += 1   # (4 November: a freeze or slow motion still running stops touching the clock)
	_time_busy = false
	Engine.time_scale = 1.0
	if field != null and DuelRules.cinematic:
		field.slow_grade(false, 0.3)
	_bars(false)
	close_zoom()
	if tutor != null:
		tutor.finish()
	Music.stop(0.4)
	var won := winner == me or (_watching() and winner in [0, 1])
	if not Music.stinger("victory" if won else "defeat", false):
		sfx.play("win" if won else "lose")
	await _winner_howls(winner)
	await pause(0.6)


## A duel won with a Totem standing that has a cry of its own for it
## (DuelField3D.WIN_CLIPS; 27 December, Gary's yes: "have him throw his head
## back and howl when he wins a duel"): the camera comes round to it, low and
## from the front, it plays its clip, its fire flares and its voice goes up,
## then the camera goes home for the result. The one that struck the last
## blow if it's one of them, or else the middle place first. Theirs does it
## too when they win. Not in a film, nor in a duel run faster than anyone
## watches; with "Attack shots" off the camera stays where it is. The hand, the
## Life and the buttons go for it (there's nothing left to press), and the
## result comes up over the Circle after. Seen from the side, where a howl
## reads: nose to the sky, tail down behind him; from the other side, or
## further round to the front, if a Totem or a lantern post is in the way.
const HOWL_HOLD := 2.6       # in the duel's seconds, before the camera goes home
const HOWL_OUT := 5.6        # metres away, for a Totem GATHER_H tall
const HOWL_ROUND := [64.0, 52.0, 40.0, 28.0]   # degrees round from straight in front, in turn
const HOWL_LENS := 38.0
var howls := 0               # (the tests')

func _winner_howls(winner: int) -> void:
	if field == null or _filmed() or speed > 4.0 or not winner in [0, 1] or not is_inside_tree():
		return
	var t: DuelTotem = null
	var last = _strike.get("attacker")
	for i in [1, 0, 2]:
		var o: DuelTotem = game.players[winner].slots[i]
		if o == null or not DuelField3D.WIN_CLIPS.has(o.id()):
			continue
		var sl0 = field.slots[winner][i]
		if sl0 == null or sl0.anim == null or not sl0.anim.has_animation(String(DuelField3D.WIN_CLIPS[o.id()])):
			continue
		if t == null or o == last:
			t = o
	if t == null:
		return
	howls += 1
	# (home from its last blow first)
	var waited := 0.0
	while field.lunge_of(t.owner, t.slot).length() > 0.05 and waited < 1.0:
		await get_tree().process_frame
		waited += get_process_delta_time()
	if not is_inside_tree():
		return
	var shot := _cine() and attack_shots()
	if shot:
		var a := _howl_shot(t)
		field.cam_moves += 1
		field.cam_shot(a[0], a[1], 0.0, HOWL_LENS, true)
		field.cam_shot((a[0] as Vector3).lerp(a[1] as Vector3, STAGE_PUSH), a[1], HOWL_HOLD / speed, HOWL_LENS)
		field.snap_camera()
		create_tween().tween_property(stage, "modulate:a", 0.0, 0.2 / speed)
	var secs := _clip(t, "victory", speed, String(DuelField3D.WIN_CLIPS[t.id()]))
	field.blaze(t.owner, t.slot, secs)
	var snd: Array = DuelField3D.WIN_SOUND.get(t.id(), [])
	if not snd.is_empty():
		get_tree().create_timer(maxf(0.01, float(snd[3]) / speed)).timeout.connect(func() -> void:
			var own := "cry_%s_win" % t.id()
			if Sfx.has_file(own):
				sfx.play(own, 1.0, float(snd[2]))
			else:
				sfx.play(String(snd[0]), float(snd[1]), float(snd[2])))
	await pause(HOWL_HOLD)
	if shot and field != null and is_inside_tree():
		field.cam_home(0.6 / speed)
		create_tween().tween_property(stage, "modulate:a", 1.0, 0.4 / speed)


## Would another Totem stand large in a picture taken from `pos` towards `at`?
## (near the camera, and inside what the lens sees rather than behind or beside it)
const LOOM_NEAR := 4.8
const LOOM_WIDE := 36.0       # degrees either side of the middle of the picture
func _looms(pos: Vector3, at: Vector3, but) -> bool:
	var aim := Vector2(at.x - pos.x, at.z - pos.z)
	for side in field.slots:
		for i in field.slots[side]:
			var sl = field.slots[side][i]
			if sl == null or sl == but or String(sl.card_id) == "":
				continue
			var c := field.foot_world(int(side), int(i))
			var to := Vector2(c.x - pos.x, c.z - pos.z)
			if to.length() < LOOM_NEAR and absf(rad_to_deg(aim.angle_to(to))) < LOOM_WIDE:
				return true
	return false


func _howl_shot(t: DuelTotem) -> Array:
	var sl = field.slots[t.owner][t.slot]
	var foot := field.foot_world(t.owner, t.slot)
	var h := float(sl.creature_h)
	var d := field.ahead_of(t.owner)
	var right := d.cross(Vector3.UP).normalized()
	var look := foot + Vector3(0, h * 0.62, 0)
	var out := HOWL_OUT * clampf(h / GATHER_H, 0.9, 1.45)
	var first := -signf(foot.x) if absf(foot.x) > 0.5 else 1.0
	# with another Totem large at the picture's edge, rather than no side view at all
	for crowd in [false, true]:
		for deg in HOWL_ROUND:
			for side in [first, -first]:
				var a := deg_to_rad(float(deg))
				var pos: Vector3 = foot + (d * cos(a) + right * sin(a) * float(side)) * out + Vector3(0, h * 0.3, 0)
				if field.blocked(pos, look, [sl]) or _lens_in_a_totem(pos, sl) or field.piece_between(pos, look):
					continue
				if crowd or not _looms(pos, look, sl):
					return [pos, look]
	var front: Array = field.shot_hero(t.owner, t.slot, 0.3, 1.2)
	return [front[0], look]


# --------------------------------------------------------- effect helpers ---

func _banner(text: String, col: Color, hold: float, size_px: int = 72, god: String = "", sub: String = "", wait := false, read_sub := true) -> void:
	var b := Banner.new()
	b.text = text
	b.sub = sub
	b.col = col
	b.size_px = size_px
	b.god = god
	# the band runs to the screen's edges, past the safe area kept for the stage
	b.edge = maxf(_edge, maxf(_stage_base.x / _base_k, (size.x - _stage_base.x) / _base_k - DESIGN.x))
	b.position = Vector2(0, 476)
	b.size = Vector2(DESIGN.x, 1)
	fx_layer.add_child(b)
	if not wait or _watching():
		hold = _read(hold, text + (" " + sub if read_sub else ""))   # (29 October: long enough to read)
	# (4 November: the words come in and go in a fixed moment each, and are
	# fully up for the whole hold; before, in and out were each 16% of the
	# whole and the duel waited 0.45 s past the hold. The hold itself is as it was.)
	var total := (hold + BANNER_IN + BANNER_OUT) / speed
	b.in_frac = BANNER_IN / maxf(0.01, hold + BANNER_IN + BANNER_OUT)
	b.out_frac = BANNER_OUT / maxf(0.01, hold + BANNER_IN + BANNER_OUT)
	if not wait or _watching():   # (nobody to tap when the computer plays both sides)
		var tw := b.create_tween()
		tw.tween_property(b, "t", 1.0, total)
		tw.tween_callback(b.queue_free)
		await pause(hold + BANNER_IN + BANNER_TAIL)
		return
	# in, then held at full until it's tapped; the band takes every tap, and
	# the interact key comes through _unhandled_input (tap_banner)
	b.footer = "TAP TO CONTINUE  ▸"
	var catcher := Control.new()
	catcher.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	catcher.gui_input.connect(func(e: InputEvent) -> void:
		if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) \
				or (e is InputEventScreenTouch and e.pressed):
			tap_banner())
	add_child(catcher)
	var tin := b.create_tween()
	tin.tween_property(b, "t", 0.5, total * 0.5)
	await pause(hold * 0.5 + BANNER_IN)   # (the words are in and still before a tap counts)
	banner_waiting = true
	await _banner_tapped
	banner_waiting = false
	catcher.queue_free()
	sfx.play("ui_tap")
	if is_instance_valid(b):
		# (4 November: tapped, it goes at once, not after another half of its time)
		var tout := b.create_tween()
		tout.tween_property(b, "t", 1.0, BANNER_OUT * 1.5 / speed)
		tout.tween_callback(b.queue_free)
	await pause(BANNER_OUT)


func _move_label(pos: Vector2, text: String, col: Color) -> MoveLabel:
	var m := MoveLabel.new()
	m.text = text
	m.col = col
	m.position = pos
	fx_layer.add_child(m)
	var tw := m.create_tween()
	tw.tween_property(m, "t", 1.0, _read(1.0, text) / speed)
	tw.tween_callback(m.queue_free)
	return m


var _toast_rows := [0, 0, 0, 0]   # when each row's line is gone (ms)

func _toast(text: String) -> void:
	# (28 October) several at once (a bond, a family and a pair side by side
	# can all form with one call) stack down instead of printing over each
	# other; (29 October) each stays long enough to read, and takes the first
	# row that's free, so a longer one is never printed over
	var now := Time.get_ticks_msec()
	var dur := DuelReading.secs(1.6, text)
	var row := 0
	for r in _toast_rows.size():
		if int(_toast_rows[r]) <= now:
			row = r
			break
		if int(_toast_rows[r]) < int(_toast_rows[row]):
			row = r
	_toast_rows[row] = now + int(dur * 1000.0 * 0.85)
	DuelViews.float_text(fx_layer, Vector2(FIELD_CX, 470 + 44 * row), text, UITheme.TEXT, 34, dur)


## Shows the tutorial line for this step (once), in a box at the top of the Circle.
func _coach(at: String) -> void:
	if _coached.has(at):
		return
	for line in spec.get("coach", []):
		if String(line.get("at", "")) != at:
			continue
		_coached[at] = true
		if _coach_box == null:
			_coach_box = PanelContainer.new()
			_coach_box.add_theme_stylebox_override("panel", UITheme.sb(Color(0.03, 0.04, 0.08, 0.9), UITheme.GOLD_DIM, 18, 2, 22))
			_coach_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var v := VBoxContainer.new()
			v.add_theme_constant_override("separation", 4)
			_coach_box.add_child(v)
			_coach_who = UITheme.label("", 22, UITheme.GOLD, "bold")
			v.add_child(_coach_who)
			_coach_label = UITheme.label("", 27, UITheme.TEXT)
			_coach_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_coach_label.custom_minimum_size = Vector2(560, 0)
			v.add_child(_coach_label)
			overlay.add_child(_coach_box)
		_coach_who.text = String(line.get("who", "")).to_upper()
		_coach_label.text = String(line.get("say", ""))
		_coach_box.modulate.a = 0.0
		_coach_box.visible = true
		await get_tree().process_frame
		# top right, clear of the rival's Totems and the turn banner
		var sr := _safe_rect()
		_coach_box.position = Vector2(sr.end.x - _coach_box.size.x - 24, sr.position.y + 72)
		var tw := _coach_box.create_tween()
		tw.tween_property(_coach_box, "modulate:a", 1.0, 0.35)
		sfx.play("ui_select")
		return


func _coach_hide(delay: float = 0.0) -> void:
	if _coach_box == null or not _coach_box.visible:
		return
	var tw := _coach_box.create_tween()
	tw.tween_property(_coach_box, "modulate:a", 0.0, 0.5).set_delay(delay)
	tw.tween_callback(func() -> void: _coach_box.visible = false)


## The rival's barks (spec.barks: a list of short lines), one at a time in a
## small box on their side of the Circle, roughly every other attack.
var _bark_box: PanelContainer
var _bark_label: Label
var _bark_i := 0
var _bark_skip := false


func _bark() -> void:
	var lines: Array = spec.get("barks", [])
	if lines.is_empty() or spec.has("bark_on"):
		return   # a story duel's barks are tied to what happens (story_bark)
	_bark_skip = not _bark_skip
	if _bark_skip and _bark_i > 0:
		return
	_show_bark(String(lines[_bark_i % lines.size()]))
	_bark_i += 1


## A story duel's barks (Master Script v3): each is tied to something that
## happens on the board and is said once per duel. spec.bark_on maps the
## event to the line: "rival_first_fate" (the rival's first Fate roll),
## "rival_poisons" (one of yours is Poisoned), "rival_ward_springs" (their
## Ward goes off), "my_lethal" (you have enough on the board to finish them),
## "weakness_on_rival" (you hit one of theirs on its weakness), "rival_ko_own"
## (one of theirs is knocked out), "my_oath" (you swear an Oath, Phase D),
## "my_oath_broken" and "rival_oath_broken" (an Oath breaks); and since 28
## October the ways cards work together: "my_kin"/"rival_kin" (a family
## together), "my_reaction"/"rival_reaction", "my_chain"/"rival_chain" (a
## third card in a turn), "my_graced"/"rival_graced" and "my_shunned"/
## "rival_shunned" (a Graced or Shunned card played). Their line for
## winning is spec.win_line (StoryLoss).
var _barked := {}


## True unless the duel keeps `event`'s remark for one Totem (spec.bark_of =
## {event: card id}) and `t` isn't it.
func _bark_of(event: String, t) -> bool:
	var only := String((spec.get("bark_of", {}) as Dictionary).get(event, ""))
	return only == "" or (t is DuelTotem and (t as DuelTotem).id() == only)


func story_bark(event: String) -> void:
	var lines := _bark_lines()
	if not lines.has(event) or _barked.has(event):
		return
	_barked[event] = true
	var line := DuelBarks.pick(lines, event)
	if line != "":
		PlayRecord.note("duel remark", "", line, {"when": event})
		_show_bark(line)


## The rival's lines: the story's (spec.bark_on), else, for a Lab rival or
## any duel without its own, DuelBarks.GENERIC (27 October). None in a
## lesson, on a set board, or with the computer playing both sides.
func _bark_lines() -> Dictionary:
	if spec.has("bark_on"):
		return spec.bark_on
	if spec.get("story", false) or spec.has("barks") or tutor != null or _watching() or spec.get("no_barks", false) \
			or (game != null and not game.puzzle.is_empty()):
		return {}
	return DuelBarks.GENERIC


## A story duel's own rule just made a difference on the board (DuelGame's
## fx_rule: a free Rite under licence, Fen's Patter, Pip scrapping, the
## Captain's discipline): the rival's line for it, once ("rule" in bark_on).
func fx_rule(pi: int, _rule_id: String) -> void:
	# (4 December, the critic's fourth review, 17) a duel's clock sounding,
	# both sides': its name and what it does now, above the field, its sound,
	# and the rival's "clock" remark the first time
	if _rule_id == "clock" and game != null:
		var c: Dictionary = game.clock_now() if game.clock_now() is Dictionary else {}
		var line := "%s: every blow +%d" % [String(c.get("name", "The clock")), game.clock_bonus()]
		sfx.play(String(c.get("sound", "turn_rival")))
		DuelViews.float_text(fx_layer, Vector2(FIELD_CX, NOTE_ABOVE_Y), line, Color("ffd890"), 30, DuelReading.secs(1.6, line))
		if game.clock_rings() == 1:
			story_bark("clock")
		return
	# (30 December) Dask's hounds, each round from the one they start to build in
	if _rule_id == "run_to_ground" and game != null:
		var said := "The hounds have the scent: their blows +%d" % game.run_to_ground_bonus(pi)
		sfx.play("cry_hound", 1.0, -3.0)
		DuelViews.float_text(fx_layer, Vector2(FIELD_CX, NOTE_ABOVE_Y), said, Color("ffd890"), 30, DuelReading.secs(1.6, said))
		return
	if pi == rival:
		story_bark("rule")


## "my_lethal": checked each time the player is about to act.
func _bark_if_lethal() -> void:
	if not _bark_lines().has("my_lethal") or _barked.has("my_lethal") or game == null or game.over:
		return
	if DuelAI.new()._lethal_available(game, me):
		story_bark("my_lethal")


func _show_bark(line: String) -> void:
	if _bark_box == null:
		_bark_box = PanelContainer.new()
		_bark_box.add_theme_stylebox_override("panel", UITheme.sb(Color(0.03, 0.04, 0.08, 0.88), UITheme.GOLD_DIM, 18, 2, 20))
		_bark_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 2)
		_bark_box.add_child(v)
		var who := UITheme.label(String(spec.get("bark_who", spec.get("names", ["", "Rival"])[1])).to_upper(), 20, UITheme.TEXT_DIM, "bold")
		v.add_child(who)
		_bark_label = UITheme.label("", 26, UITheme.TEXT)
		_bark_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_bark_label.custom_minimum_size = Vector2(460, 0)
		v.add_child(_bark_label)
		overlay.add_child(_bark_box)
	if _bark_tw != null and _bark_tw.is_valid():
		_bark_tw.kill()   # a new line takes over from one still showing
	_bark_label.text = line
	_bark_box.modulate.a = 0.0
	_bark_box.visible = true
	_bark_at = Time.get_ticks_msec()
	await get_tree().process_frame
	# just right of the rival's plate, below their hand, at the field's scale,
	# and kept inside the screen's safe area
	var sr := _safe_rect()
	var plate: Control = panels[rival]
	_bark_box.scale = Vector2(_base_k, _base_k) * 1.15 * SafeArea.ui_scale()   # (the player's text size)
	var at := plate.global_position + Vector2(plate.size.x + 12.0, 70.0) * _base_k
	var bs := _bark_box.size * _bark_box.scale
	at.x = clampf(at.x, sr.position.x + 8.0, maxf(sr.position.x + 8.0, sr.end.x - bs.x - 8.0))
	at.y = clampf(at.y, sr.position.y + 8.0, maxf(sr.position.y + 8.0, sr.end.y - bs.y - 8.0))
	_bark_box.position = at
	# (and a card shown big just now moves on past it: the critic's fourth
	# review, 18)
	for c in fx_layer.get_children():
		if c is BigCard and is_instance_valid(c):
			var nx := _clear_of_bark((c as Control).position.x, (c as Control).size, true)
			if nx != (c as Control).position.x:
				create_tween().tween_property(c, "position:x", nx, 0.2)
	var tw := _bark_box.create_tween()
	_bark_tw = tw
	_bark_need = DuelReading.secs(2.0, line)   # (29 October: long enough to read)
	tw.tween_property(_bark_box, "modulate:a", 1.0, 0.3)
	tw.tween_interval(DuelReading.secs(2.6, line))
	tw.tween_property(_bark_box, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func() -> void: _bark_box.visible = false)


var _bark_tw: Tween


var _bark_at := 0
var _bark_need := 2.0


## Bram waits for a line of the rival's to be read before he speaks (they
## sat in the same corner, his box over theirs): it stays up two seconds,
## then fades out at once.
func _bark_gone() -> void:
	if _bark_box == null or not _bark_box.visible or not is_inside_tree():
		return
	var left := _bark_need - float(Time.get_ticks_msec() - _bark_at) / 1000.0
	if left > 0.0:
		await get_tree().create_timer(left).timeout
	if _bark_box == null or not _bark_box.visible:
		return
	if _bark_tw != null and _bark_tw.is_valid():
		_bark_tw.kill()
	var tw := _bark_box.create_tween()
	_bark_tw = tw
	tw.tween_property(_bark_box, "modulate:a", 0.0, 0.25)
	tw.tween_callback(func() -> void: _bark_box.visible = false)
	await tw.finished


## Flips a card up in the middle of the Circle, flying in from `from`.
## Returns the card's centre.
func _show_card_big(id: String, tag: String, col: Color, hold: float, from := Vector2(-1, -1)) -> Vector2:
	var cv := BigCard.new()
	cv.card_id = id
	cv.tag = tag
	cv.tag_col = col
	cv.size = Vector2(300, 420)
	var home := Vector2(FIELD_CX - 150, 170)
	home.x = _clear_of_bark(home.x, cv.size)
	cv.pivot_offset = cv.size * 0.5
	fx_layer.add_child(cv)
	if from.x >= 0.0:
		cv.position = from - cv.size * 0.5
		cv.scale = Vector2(0.35, 0.35)
		cv.rotation = 0.3
		var tw0 := create_tween().set_parallel(true)
		tw0.tween_property(cv, "position", home, 0.24 / speed).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tw0.tween_property(cv, "scale", Vector2(1, 1), 0.24 / speed).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		tw0.tween_property(cv, "rotation", 0.0, 0.24 / speed)
	else:
		cv.position = home
		cv.scale = Vector2(0.05, 1.0)
		var tw := create_tween()
		tw.tween_property(cv, "scale", Vector2(1, 1), 0.18 / speed).set_ease(Tween.EASE_OUT)
	var c := home + cv.size * 0.5
	await pause(0.22)
	sfx.play("card_flip")
	DuelFX.flash(fx_layer, c, col.lightened(0.3), 300.0, 0.5 / speed)
	DuelFX.burst(fx_layer, c, col.lightened(0.4), 24, 520.0, 12.0, 0.7, Vector2.ZERO, 180.0, Vector2.UP, speed)
	await pause(hold)
	var tw2 := create_tween().set_parallel(true)
	tw2.tween_property(cv, "modulate:a", 0.0, 0.2 / speed)
	tw2.tween_property(cv, "scale", Vector2(1.15, 1.15), 0.2 / speed)
	tw2.chain().tween_callback(cv.queue_free)
	await pause(0.1)
	return c


## (4 December, the critic's fourth review, 18: the rival's remark box lay
## over the title of the card shown big.) Where a card shown big at `x`
## (the effects layer's own units) goes so it's clear of a remark that's up:
## on past the box's right edge if they'd meet.
func _clear_of_bark(x: float, sz: Vector2, coming := false) -> float:
	if _bark_box == null or not _bark_box.visible or (_bark_box.modulate.a < 0.05 and not coming):
		return x
	var inv := fx_layer.get_global_transform().affine_inverse()
	var bl := inv * _bark_box.global_position
	var br := inv * (_bark_box.global_position + _bark_box.size * _bark_box.scale)
	var top := 170.0
	if br.y < top or bl.y > top + sz.y:
		return x
	if x < br.x + 16.0 and x + sz.x > bl.x:
		return br.x + 16.0
	return x


## How long a called Totem's card lies on its place before the creature's up (s).
const CARD_DOWN := 0.42
## A card played for a Totem or a Summon goes in its element's fire, up out of the
## hand (the rival's is turned up in front of you first, so you see what it is):
## lifted, held for a breath, alight, gone. Its film, or the call, comes next.
const FIZZLE_SHADER := preload("res://assets/shaders/duel/card_fizzle.gdshader")
const FIZZLE_LIFT := 0.22
const FIZZLE_SECS := 0.62
const FIZZLE_SHOWN := 0.45     # the rival's, turned up to be read
## (the tests': how many have gone)
var fizzles := 0


func _fizzle_card(id: String, pi: int, face_down: bool, t: DuelTotem = null) -> void:
	var hv: DuelViews.HandCard = null
	if pi == me:
		for h in hand_views:
			if is_instance_valid(h) and (h.card == sel_card if (sel_card != null and sel_card.id == id) else h.card.id == id) and not game.players[me].hand.has(h.card):
				hv = h
				break
	var el: String = t.element() if t != null else String(DuelCards.CARDS[id].element)
	var col := DuelFX.light(el)
	var g := CanvasGroup.new()
	g.fit_margin = 60.0
	g.clear_margin = 60.0
	var m := ShaderMaterial.new()
	m.shader = FIZZLE_SHADER
	m.set_shader_parameter("card_size", HAND_CARD)
	m.set_shader_parameter("ember", col)
	g.material = m
	var fc := FlyCard.new()
	fc.card_id = "" if face_down else id
	fc.size = HAND_CARD
	g.add_child(fc)
	fx_layer.add_child(g)
	var mid := Vector2(FIELD_CX, 300)
	var big := 1.35
	if pi == me:
		var at := hv.position + HAND_CARD * 0.5 if hv != null else Vector2(FIELD_CX, HAND_Y + HAND_CARD.y * 0.5)
		if hv != null:
			g.rotation = hv.rotation
			hv.visible = false
		g.scale = Vector2.ONE
		mid = Vector2(lerpf(at.x, FIELD_CX, 0.35), at.y - 150.0)
		g.position = at - HAND_CARD * 0.5
	else:
		g.scale = Vector2(0.4, 0.4)
		g.position = Vector2(FIELD_CX, 60) - HAND_CARD * 0.2
	fizzles += 1
	sfx.play("card_lift")
	var up := create_tween().set_parallel(true).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	up.tween_property(g, "position", mid - HAND_CARD * 0.5 * big, FIZZLE_LIFT / speed)
	up.tween_property(g, "scale", Vector2(big, big), FIZZLE_LIFT / speed)
	up.tween_property(g, "rotation", 0.0, FIZZLE_LIFT / speed)
	await up.finished
	_layout_hand()   # (the rest of the hand closes up behind it)
	if pi != me and not face_down:
		await pause(FIZZLE_SHOWN)
	if not is_instance_valid(g):
		return
	sfx.play("card_fizzle")
	if fx_layer != null:
		DuelFX.flash(fx_layer, mid, col, 260.0, 0.4 / speed)
		DuelFX.rise(fx_layer, mid + Vector2(0, HAND_CARD.y * 0.35), col, HAND_CARD.x * big, 46, 1.2, speed)
	var burn := create_tween().set_parallel(true)
	burn.tween_method(func(k: float) -> void: m.set_shader_parameter("heat", sin(k * PI)), 0.0, 1.0, FIZZLE_SECS / speed)
	burn.tween_method(func(k: float) -> void: m.set_shader_parameter("gone", k), 0.0, 1.0, FIZZLE_SECS / speed).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	burn.tween_property(g, "position:y", g.position.y - 26.0, FIZZLE_SECS / speed)
	await burn.finished
	if is_instance_valid(g):
		g.queue_free()


## A card flying across the field, shrinking as it goes (to a slot or a Ward zone).
## An empty id flies a face-down card.
func _fly_card(id: String, from: Vector2, to: Vector2, dur: float, end_scale := Vector2(0.5, 0.2)) -> void:
	var fc := FlyCard.new()
	fc.card_id = id
	fc.size = HAND_CARD
	fc.pivot_offset = HAND_CARD * 0.5
	fc.position = from - HAND_CARD * 0.5
	fx_layer.add_child(fc)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(fc, "position", to - HAND_CARD * 0.5, dur).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(fc, "scale", end_scale, dur).set_ease(Tween.EASE_IN)
	tw.tween_property(fc, "rotation", randf_range(-0.15, 0.15), dur)
	await tw.finished
	fc.queue_free()


## The screen's edges flaring in a colour and fading: full for your Life
## lost, over everything; `k` under 1 (5 November) a lighter flare in a
## blow's colour as it lands, over the field but under the HUD, so the Life
## plates and the hand stay as they are.
func _vignette(col: Color, k: float = 1.0) -> void:
	var r := Vignette.new()
	r.col = col
	r.k = k
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if k < 1.0 and _arena != null:
		_arena.add_child(r)
	else:
		overlay.add_child(r)
	var tw := r.create_tween()
	tw.tween_property(r, "modulate:a", 0.0, 0.6 if k >= 1.0 else WASH_SECS)
	tw.tween_callback(r.queue_free)


func _screen_flash(col: Color) -> void:
	var r := ColorRect.new()
	r.color = col
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(r)
	var tw := r.create_tween()
	tw.tween_property(r, "modulate:a", 0.0, 0.35)
	tw.tween_callback(r.queue_free)


# ===================================================================== log ===

func _on_log(text: String, who: int) -> void:
	var col := "#ece7da"
	if who == me:
		col = "#8fd0ff"
	elif who == rival:
		col = "#ffb09a"
	elif who == -2:
		col = "#f2c96b"
	_log_lines.append("[color=%s]%s[/color]" % [col, text.replace("[", "(").replace("]", ")")])
	if _log_lines.size() > LOG_MAX:
		_log_lines.pop_front()
	if log_text != null:
		log_text.text = "\n".join(_log_lines)


# ================================================================== result ===

func _show_result(r: String) -> String:
	if r != "won" and spec.get("retry", false) and not _watching():
		# a main story duel: the story is taken back, and played again
		return await StoryLoss.new().play(self)
	if r != "won" and spec.get("trial", false) and not _watching():
		# the Trial of Light: a mistake, and the mirrors simply begin again
		return await _trial_reset()
	var title: String = {"won": "VICTORY", "lost": "DEFEAT", "draw": "DRAW"}[r]
	if _watching():
		var wn := String(game.players[game.winner].player_name) if game.winner in [0, 1] else ""
		title = "DRAW" if wn == "" else ("YOU WIN" if wn == "You" else "%s WINS" % wn.to_upper())
	var col := UITheme.GOLD if r == "won" or _watching() else (Color("c7cbe0") if r == "draw" else Color("e06070"))
	var burst := ResultBurst.new()
	burst.col = col
	burst.title = title
	burst.won = r == "won" or _watching()
	burst.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(burst)
	var bt := burst.create_tween()
	bt.tween_property(burst, "t", 1.0, 0.7)
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", UITheme.sb(Color(0.03, 0.04, 0.08, 0.92), UITheme.GOLD_DIM, 26, 2, 36))
	overlay.add_child(box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	box.add_child(v)
	var why := UITheme.label(game.win_reason, 30, UITheme.TEXT)
	why.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(why)
	var p: DuelPlayer = game.players[me]
	var q: DuelPlayer = game.players[rival]
	var st := UITheme.label("%d turns  ·  your Life %d  ·  their Life %d  ·  knockouts %d – %d" % [game.turn, maxi(0, p.life), maxi(0, q.life), p.stats.kos, q.stats.kos], 26, UITheme.TEXT_DIM)
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(st)
	if r == "won" and (not _watching() or Game.settings.get("debug_autoplay", false)):
		# the rewards scroll if there are many, so the buttons always stay on screen
		var sc := ScrollContainer.new()
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		sc.custom_minimum_size = Vector2(1100, 0)
		var lines := _reward_lines()
		var rv := VBoxContainer.new()
		rv.add_theme_constant_override("separation", 10)
		rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sc.add_child(rv)
		for line in lines:
			var rl := UITheme.label(line, 28, UITheme.GOLD)
			rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			rl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			rv.add_child(rl)
		v.add_child(sc)
		await get_tree().process_frame
		sc.custom_minimum_size.y = minf(rv.size.y + 8, overlay.size.y * 0.32)
		# an advert the player can choose to watch, to double this win
		if _won_resonance > 0 and spec.get("story", false) and Ads.can_offer_rewarded():
			var dbl := UITheme.button("Watch an advert: double this win's %s (%d left today)" % ["Resonance and Shards" if _won_shards > 0 else "Resonance", Ads.rewarded_left_today()], false, 0)
			dbl.custom_minimum_size = Vector2(0, 84)
			dbl.add_theme_font_size_override("font_size", 26)
			dbl.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			dbl.pressed.connect(func() -> void:
				dbl.disabled = true
				if await Ads.rewarded("double_resonance"):
					var extra := Game.add_resonance(_won_resonance)
					Game.add_shards(_won_shards)
					var t := "Doubled! +%d more Resonance." % _won_resonance
					if _won_shards > 0:
						t = "Doubled! +%d more Resonance, +%d more Shards." % [_won_resonance, _won_shards]
					if not extra.made.is_empty():
						t += "  %s crystallises in your hand!" % DuelCards.CARDS[extra.made[0]].name
					elif String(extra.get("target", "")) != "":
						t += "  %s: %d / %d" % [DuelCards.CARDS[extra.target].name, int(extra.banked_after), DuelRewards.card_cost(extra.target)]
					dbl.text = t
					Game.save_game()
				else:
					dbl.text = "No reward: the advert was stopped early."
				)
			v.add_child(dbl)
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 24)
	v.add_child(hb)
	var story: bool = spec.get("story", false)
	var again := UITheme.button("Try again" if story else String(spec.get("again_label", "Duel again")), not story or r != "won", 340)
	var back := UITheme.button("Continue" if story else String(spec.get("back_label", "Back to the Lab")), story and r == "won", 340)
	# spec.once: the result stands, win or lose (the Lantern Duel's rematch)
	again.visible = not (story and r == "won") and not spec.get("once", false)
	hb.add_child(again)
	hb.add_child(back)
	var picked := [""]
	again.pressed.connect(func() -> void: picked[0] = "again")
	back.pressed.connect(func() -> void: picked[0] = r if r != "draw" else "draw")
	box.modulate.a = 0.0
	await get_tree().process_frame
	await get_tree().process_frame
	# centred a little below the middle, and never off the bottom of the
	# screen; drawn at the player's text size, as big as fits
	var sr := _safe_rect()
	var k := minf(SafeArea.ui_scale(), minf((sr.size.x - 40.0) / maxf(1.0, box.size.x), (sr.size.y - 80.0) / maxf(1.0, box.size.y)))
	k = maxf(k, 0.5)
	box.scale = Vector2(k, k)
	var bsz := box.size * k
	var y := clampf(sr.position.y + sr.size.y * 0.56 - bsz.y * 0.5, sr.position.y + 40.0, sr.end.y - bsz.y - 40.0)
	# below the big title (ResultBurst) where there's room: a win's box, with
	# its rewards, is taller, and its top lay over the title's words
	var tk := minf(overlay.size.x / 1920.0, overlay.size.y / 1080.0)
	var under_title := overlay.size.y * 0.4 + 150.0 * tk * 0.55 + 16.0
	if y < under_title:
		y = maxf(y, minf(under_title, sr.end.y - bsz.y - 24.0))
	box.position = Vector2(sr.position.x + (sr.size.x - bsz.x) * 0.5, y)
	var tw := box.create_tween()
	tw.tween_property(box, "modulate:a", 1.0, 0.3).set_delay(0.5)
	while picked[0] == "":
		await get_tree().process_frame
	return picked[0]


## The Trial of Light not passed: the mirrors flare white, the keeper of the
## Trial says her line (spec.reset_lines: [on a reset, on the third reset]),
## and the board is set again. Returns "again".
func _trial_reset() -> String:
	var n := int(spec.get("_resets", 0)) + 1
	spec["_resets"] = n
	var lines: Array = spec.get("reset_lines", ["Again."])
	# (the second line once, on the third reset: Liora's; a riddle's hint
	# from spec.hint_after on, and every time after if spec.hint_stays)
	var ha := int(spec.get("hint_after", 3))
	var line := String(lines[1]) if lines.size() > 1 and (n == ha or (bool(spec.get("hint_stays", false)) and n > ha)) else String(lines[0])
	if hint != null:
		hint.visible = false
	var root := Control.new()
	root.name = "TrialReset"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(root)
	var glare := ColorRect.new()
	glare.color = Color(1.0, 0.98, 0.9, 0.0)
	glare.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	glare.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(glare)
	var tw := root.create_tween()
	tw.tween_property(glare, "color:a", 0.85, 0.5)
	tw.tween_property(glare, "color", Color(0.02, 0.02, 0.05, 0.8), 0.9)
	sfx.play("ward_spring")
	await tw.finished
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	root.add_child(box)
	var who := UITheme.label(String(spec.get("bark_who", "")).to_upper(), 34, UITheme.GOLD_DIM, "display_bold")
	who.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(who)
	var say := UITheme.label(line, 44, UITheme.TEXT, "body")
	say.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	say.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	say.custom_minimum_size = Vector2(minf(1300.0, size.x * 0.8), 0)
	box.add_child(say)
	await get_tree().process_frame
	box.position = (root.size - box.size) * 0.5
	box.modulate.a = 0.0
	root.create_tween().tween_property(box, "modulate:a", 1.0, 0.4)
	var tapped := [false]
	root.gui_input.connect(func(e: InputEvent) -> void:
		if (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed):
			tapped[0] = true)
	var t := 0.0
	var hold := 1.6 + line.length() * 0.06
	while t < hold and not (tapped[0] and t > 0.6):
		await get_tree().process_frame
		t += get_process_delta_time()
	return "again"


## What the win earned (v2 Resonance and Rank). In a story duel the
## player's progress is updated; in the Lab it only says what it's worth.
func _reward_lines() -> Array:
	var rw: Dictionary = spec.get("rewards", {})
	# a practice game (Master Script v7, Gary 24 October: the Lantern Duel,
	# the village's friendly games and Bram's lesson): no experience, no
	# Resonance, no card; experience starts with Dask
	if spec.get("practice", false):
		return [String(spec.get("practice_line", "A practice game: no experience is won or lost."))]
	var kind: String = rw.get("opponent", "kingdom")
	if rw.is_empty() or not spec.get("story", false):
		var res := DuelRewards.resonance(game, me, kind, bool(rw.get("thick", false)), false)
		return ["This win makes %d Resonance (%s)." % [res.total, _resonance_why(res)]]
	var out := Game.record_win(game, me, kind, bool(rw.get("thick", false)), false, String(rw.get("crowns", "")))
	_won_resonance = int(out.resonance.total)
	_won_shards = int(out.get("shards", 0))
	var lines := ["+%d Resonance  (%s)" % [out.resonance.total, _resonance_why(out.resonance)]]
	if _won_shards > 0:
		lines.append("+%d Shards spill over: yours to spend in the Codex (%d in all)" % [_won_shards, Game.shards()])
	var gold := int(out.get("crowns", 0))
	if gold > 0:
		lines.append("+%d crown%s  (%d in your purse)" % [gold, "" if gold == 1 else "s", Game.crowns()])
	var target: String = out.get("target", "")
	if not out.made.is_empty():
		lines.append("%s crystallises in your hand!" % DuelCards.CARDS[out.made[0]].name)
	elif target != "":
		lines.append("Building towards %s: %d / %d Resonance" % [DuelCards.CARDS[target].name, out.banked_after, DuelRewards.card_cost(target)])
	if int(out.overflow) > 0:
		lines.append("+%d to your Attunement pool" % out.overflow)
	var gl := String(out.get("glimpsed", ""))
	if gl != "":
		lines.append("New in your Codex: %s" % DuelCards.CARDS[gl].name)
	if int(out.ranks_gained) > 0:
		lines.append("Sigil Rank %d!  +%d attribute points to place" % [out.rank_after, int(out.ranks_gained) * DuelRewards.POINTS_PER_RANK])
	elif out.capped:
		lines.append("Sigil Rank %d: earn a Seal to rise higher" % out.rank_after)
	else:
		lines.append("Sigil Rank %d  ·  %d / %d to Rank %d" % [out.rank_after, out.xp_after, out.xp_next, out.rank_after + 1])
	return lines


static func _resonance_why(res: Dictionary) -> String:
	var parts := []
	for l in res.lines:
		if l.has("add"):
			parts.append("%s %+d" % [l.text, l.add])
		else:
			parts.append("%s ×%s" % [l.text, str(l.mult)])
	return ", ".join(parts)


# ============================================================ inner views ===

## The backdrop: the painted arena (dimmed so the cards stay readable) or,
## without art, a dark hall with a drawn duelling Circle.
class Arena:
	extends Control
	var stage: Control
	var edge := 0.0
	var overlay_only := false       # 3D field underneath: only draw the HUD shading and motes
	var tex: Texture2D = null
	var mote_col := Color(1.0, 0.8, 0.45)
	var _t := 0.0
	var _old_tex: Texture2D = null   # the ground a Terrain Rite is fading out (Phase D)
	var _fade := 1.0

	## A new painting fades in over the old one.
	func fade_to(t: Texture2D, dur: float = 1.2) -> void:
		if t == null or t == tex:
			return
		_old_tex = tex
		tex = t
		_fade = 0.0
		var tw := create_tween()
		tw.tween_property(self, "_fade", 1.0, dur)
		tw.tween_callback(func() -> void: _old_tex = null)

	## Where the painted Circle sits: this point of the picture (0-1)...
	const ART_ANCHOR := Vector2(0.5, 0.55)
	## ...lands on this point of the stage, with the picture at least this wide.
	const STAGE_ANCHOR := Vector2(1000, 486)
	const MIN_WIDTH := 1.22

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		if overlay_only and stage != null:
			_draw_overlay()
			return
		if tex != null and stage != null:
			_draw_art()
			return
		CardFace.vgrad_rect(self, Rect2(Vector2.ZERO, size), Color("141a33"), Color("06070d"))
		if stage == null:
			return
		var k := stage.scale.x
		var o := stage.position
		var c := o + Vector2(1000, 476) * k
		var rx := 640.0 * k
		var ry := 380.0 * k
		for i in 6:
			_ellipse(c, Vector2(rx, ry) * (1.0 - i * 0.05), Color(0.95, 0.8, 0.45, 0.018))
		_ring(c, Vector2(rx, ry), Color(UITheme.GOLD, 0.28 + 0.06 * sin(_t * 0.8)), 3.0 * k)
		_ring(c, Vector2(rx, ry) * 0.93, Color(UITheme.GOLD, 0.12), 2.0 * k)
		for i in 28:
			var a := TAU * i / 28.0 + _t * 0.03
			var p := c + Vector2(cos(a) * rx * 0.965, sin(a) * ry * 0.965)
			draw_circle(p, 3.5 * k, Color(UITheme.GOLD, 0.35))
		# the line between the two sides
		draw_line(o + Vector2(430, 476) * k, o + Vector2(1570, 476) * k, Color(UITheme.GOLD, 0.18), 2.0 * k)

	func _draw_art() -> void:
		var k := stage.scale.x
		var o := stage.position
		# the screen in stage units, so the picture covers it on any shape of screen
		var tl := -o / k
		var br := (size - o) / k
		var ax := STAGE_ANCHOR
		var w := MIN_WIDTH * 1920.0
		var aspect := float(tex.get_height()) / float(tex.get_width())
		w = maxf(w, (ax.x - tl.x) / ART_ANCHOR.x)
		w = maxf(w, (br.x - ax.x) / (1.0 - ART_ANCHOR.x))
		w = maxf(w, (ax.y - tl.y) / (ART_ANCHOR.y * aspect))
		w = maxf(w, (br.y - ax.y) / ((1.0 - ART_ANCHOR.y) * aspect))
		var sz := Vector2(w, w * aspect)
		var r := Rect2(o + (ax - sz * ART_ANCHOR) * k, sz * k)
		if _old_tex != null and _fade < 1.0:
			draw_texture_rect(_old_tex, r, false)
			draw_texture_rect(tex, r, false, Color(1, 1, 1, _fade))
		else:
			draw_texture_rect(tex, r, false)
		# dim it so the cards and numbers stay the brightest things on screen
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.07, 0.38))
		# darker under the hand, behind the side columns and at the very top
		var hand_top := o.y + 740.0 * k
		CardFace.vgrad_rect(self, Rect2(Vector2(0, hand_top), Vector2(size.x, size.y - hand_top)), Color(0.01, 0.01, 0.03, 0.0), Color(0.01, 0.01, 0.03, 0.82))
		CardFace.vgrad_rect(self, Rect2(Vector2.ZERO, Vector2(size.x, o.y + 120.0 * k)), Color(0.01, 0.01, 0.03, 0.55), Color(0.01, 0.01, 0.03, 0.0))
		_hgrad(Rect2(Vector2.ZERO, Vector2(o.x + (440.0 - edge) * k, size.y)), Color(0.01, 0.01, 0.03, 0.66), Color(0.01, 0.01, 0.03, 0.0))
		var rx := o.x + (1560.0 + edge) * k
		_hgrad(Rect2(Vector2(rx, 0), Vector2(size.x - rx, size.y)), Color(0.01, 0.01, 0.03, 0.0), Color(0.01, 0.01, 0.03, 0.7))
		# drifting motes of light
		for i in 34:
			var sd := float(i) * 12.9898
			var fx := absf(fmod(sin(sd) * 43758.5453, 1.0))
			var rise := 14.0 + 22.0 * absf(fmod(sin(sd * 1.7) * 9631.2, 1.0))
			var y := fmod(_t * rise + float(i) * 97.0, 1080.0)
			var p := o + Vector2(440.0 + fx * 1120.0 + sin(_t * 0.7 + i) * 18.0, 1000.0 - y) * k
			var life := sin(y / 1080.0 * PI)
			draw_circle(p, (2.0 + float(i % 3)) * k, Color(mote_col, 0.35 * life))

	## Over the 3D field: shade the HUD columns and the hand so they read.
	func _draw_overlay() -> void:
		var k := stage.scale.x
		var o := stage.position
		# (the field fills the whole screen on any shape: DuelField3D.fit_to_stage)
		var hand_top := o.y + 760.0 * k
		CardFace.vgrad_rect(self, Rect2(Vector2(0, hand_top), Vector2(size.x, size.y - hand_top)), Color(0.01, 0.01, 0.03, 0.0), Color(0.01, 0.01, 0.03, 0.75))
		CardFace.vgrad_rect(self, Rect2(Vector2.ZERO, Vector2(size.x, o.y + 110.0 * k)), Color(0.01, 0.01, 0.03, 0.5), Color(0.01, 0.01, 0.03, 0.0))
		_hgrad(Rect2(Vector2.ZERO, Vector2(o.x + (440.0 - edge) * k, size.y)), Color(0.01, 0.01, 0.03, 0.6), Color(0.01, 0.01, 0.03, 0.0))
		var rx := o.x + (1560.0 + edge) * k
		_hgrad(Rect2(Vector2(rx, 0), Vector2(size.x - rx, size.y)), Color(0.01, 0.01, 0.03, 0.0), Color(0.01, 0.01, 0.03, 0.65))

	func _hgrad(r: Rect2, a: Color, b: Color) -> void:
		var pts := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
		draw_polygon(pts, PackedColorArray([a, b, b, a]))

	func _ellipse(c: Vector2, r: Vector2, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in 64:
			var a := TAU * i / 64.0
			pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
		draw_colored_polygon(pts, col)

	func _ring(c: Vector2, r: Vector2, col: Color, w: float) -> void:
		var pts := PackedVector2Array()
		for i in 97:
			var a := TAU * i / 96.0
			pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
		draw_polyline(pts, col, w, true)


## The band that sweeps across the field for turns, the duel's start and Gifts.
class Banner:
	extends Control
	var text := ""
	var sub := ""
	var footer := ""      # "TAP TO CONTINUE": the banner waits for a tap
	var col := Color.WHITE
	var size_px := 72
	var god := ""
	var edge := 0.0
	var _pulse := 0.0
	var in_frac := 0.16    # the share of its whole time the words take coming in (set by _banner from BANNER_IN)...
	var out_frac := 0.16   # ...and going
	var t := 0.0:
		set(v):
			t = v
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		if footer != "":
			_pulse += delta
			queue_redraw()

	## The words under the title, in as many lines as they need at their own size
	## (30 December: a rule of two sentences was squeezed small on to one). It
	## breaks after a sentence if that leaves both lines room, else at the word
	## that makes them most alike.
	const SUB_WIDE := 1480.0
	static func sub_lines(words: String, px: int) -> Array:
		var f := CardFace.font("bold")
		var wide := func(x: String) -> float: return f.get_string_size(x, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var out: Array = []
		for whole in words.split("\n", false):
			var left := String(whole)
			while float(wide.call(left)) > SUB_WIDE:
				var parts := left.split(" ")
				var rows := ceili(float(wide.call(left)) / SUB_WIDE)
				var want: float = float(wide.call(left)) / rows
				var at := -1
				var best := INF
				for i in range(1, parts.size()):
					var first := " ".join(parts.slice(0, i))
					var w: float = wide.call(first)
					if w > SUB_WIDE:
						break
					var off := absf(w - want) - (want * 0.45 if first.ends_with(".") else 0.0)
					if off < best and float(wide.call(" ".join(parts.slice(i)))) <= SUB_WIDE * (rows - 1):
						best = off
						at = i
				if at < 1:
					break
				out.append(" ".join(parts.slice(0, at)))
				left = " ".join(parts.slice(at))
			out.append(left)
		return out

	func _draw() -> void:
		var tin := clampf(t / maxf(0.01, in_frac), 0.0, 1.0)
		var tout := clampf((t - (1.0 - out_frac)) / maxf(0.01, out_frac), 0.0, 1.0)
		var e_in := 1.0 - pow(1.0 - tin, 3.0)
		var sub_px := 30 if footer != "" else 28
		var lines := sub_lines(sub, sub_px) if sub != "" else []
		var more := 40.0 * maxi(0, lines.size() - 1)
		var h := ((200.0 if sub != "" else 180.0) + (60.0 if footer != "" else 0.0) + more) * e_in * (1.0 - tout)
		if h < 1.0:
			return
		var x0 := -edge - 40.0
		var x1 := 1920.0 + edge + 40.0
		var top := -h * 0.5
		var mid := Color(0.01, 0.01, 0.03, 0.84)
		var clear := Color(0.01, 0.01, 0.03, 0.0)
		CardFace.vgrad_rect(self, Rect2(Vector2(x0, top), Vector2(x1 - x0, h * 0.25)), clear, mid)
		draw_rect(Rect2(Vector2(x0, top + h * 0.25), Vector2(x1 - x0, h * 0.5)), mid)
		CardFace.vgrad_rect(self, Rect2(Vector2(x0, top + h * 0.75), Vector2(x1 - x0, h * 0.25)), mid, clear)
		DuelFX.draw_glow(self, Vector2(960, 0), Vector2(900, h * 0.6), Color(col, 0.2))
		var lw := 980.0 * e_in
		var la := 0.85 * (1.0 - tout)
		draw_line(Vector2(960 - lw, top + 16), Vector2(960 + lw, top + 16), Color(col, la), 2.5)
		draw_line(Vector2(960 - lw, -top - 16), Vector2(960 + lw, -top - 16), Color(col, la), 2.5)
		draw_line(Vector2(960 - lw * 0.7, top + 22), Vector2(960 + lw * 0.7, top + 22), Color(col, la * 0.4), 1.0)
		draw_line(Vector2(960 - lw * 0.7, -top - 22), Vector2(960 + lw * 0.7, -top - 22), Color(col, la * 0.4), 1.0)
		# a streak of light sweeping across
		var sx := lerpf(x0, x1, clampf((t - 0.04) / 0.5, 0.0, 1.0))
		DuelFX.draw_glow(self, Vector2(sx, 0), Vector2(300, h * 0.45), Color(1, 1, 1, 0.3 * (1.0 - tout)))
		# the words slide in, settle, then slip away
		var slide := (1.0 - e_in) * 240.0 - tout * 180.0
		var a := clampf(t / maxf(0.01, in_frac * 0.6), 0.0, 1.0) * (1.0 - tout)
		var fnt := CardFace.font("display_bold")
		var fs := CardFace.fit_size(fnt, text, size_px, 1400)
		var k := 1.0 + 0.22 * (1.0 - e_in)
		var y := fs * 0.34 - (16.0 if sub != "" else 0.0) - more * 0.5
		draw_set_transform(Vector2(960 + slide, 0), 0.0, Vector2(k, k))
		CardFace.text(self, fnt, Vector2(-900, y), text, fs, Color(col.lightened(0.3), a), HORIZONTAL_ALIGNMENT_CENTER, 1800, maxi(6, fs / 9), Color(0, 0, 0, 0.85 * a))
		for i in lines.size():
			CardFace.text(self, CardFace.font("bold"), Vector2(-900, y + 48 + 40.0 * i), String(lines[i]), sub_px, Color(1, 1, 1, 0.85 * a), HORIZONTAL_ALIGNMENT_CENTER, 1800, 4)
		if footer != "" and tout <= 0.0:
			# "TAP TO CONTINUE", breathing, once the words are in
			var fa := clampf((t - 0.3) / 0.15, 0.0, 1.0) * (0.55 + 0.3 * sin(_pulse * 3.2))
			CardFace.text(self, CardFace.font("bold"), Vector2(-900, y + 96 + more), footer, 22, Color(UITheme.GOLD, fa), HORIZONTAL_ALIGNMENT_CENTER, 1800, 3)
		draw_set_transform(Vector2.ZERO)
		if god != "" and DuelArt.god(god) != null and a > 0.05:
			var tw_px := fnt.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var gc := Vector2(960 + slide - tw_px * 0.5 - 120, 0)
			draw_circle(gc, 86, Color(0, 0, 0, 0.6 * a))
			DuelFX.draw_glow(self, gc, Vector2(150, 150), Color(UITheme.GOLD, 0.35 * a))
			DuelArt.god_medallion(self, gc, 76.0 * e_in * (1.0 - tout * 0.5), god, UITheme.GOLD)


## A move's name, flashed above the creature using it.
class MoveLabel:
	extends Node2D
	var text := ""
	var col := Color.WHITE
	var follow: Callable   # (4 November) where it should sit now, as the camera moves its Totem
	var t := 0.0:
		set(v):
			t = v
			queue_redraw()

	var _half := -1.0

	func _ready() -> void:
		_keep_on()

	func _process(_delta: float) -> void:
		if follow.is_valid():
			var p = follow.call()
			if p is Vector2 and (p as Vector2).is_finite():
				position = p
		_keep_on()

	## Kept wholly on the screen. (25 November: beside one of your own Totems
	## it's set 330 out to its side, and in a shot that has that Totem at the
	## picture's edge, the two of them as a blow crosses, half its name was
	## off the side of the screen.)
	func _keep_on() -> void:
		if not is_inside_tree():
			return
		if _half < 0.0:
			_half = (CardFace.font("display_bold").get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x + 64.0) * 0.5 * 1.35
		var half := _half * get_global_transform().get_scale().x
		var r := SafeArea.rect()
		var g := global_position
		g.x = clampf(g.x, r.position.x + half + 12.0, maxf(r.position.x + half + 12.0, r.end.x - half - 12.0))
		g.y = clampf(g.y, r.position.y + 70.0, maxf(r.position.y + 70.0, r.end.y - 40.0))
		if not g.is_equal_approx(global_position):
			global_position = g

	func _draw() -> void:
		var fnt := CardFace.font("display_bold")
		var fs := 34
		var w := fnt.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 64
		var k := 1.0 + 0.35 * (1.0 - clampf(t / 0.12, 0.0, 1.0))
		var a := clampf((1.0 - t) / 0.25, 0.0, 1.0)
		draw_set_transform(Vector2(0, -t * 30.0), 0.0, Vector2(k, k))
		var r := Rect2(Vector2(-w * 0.5, -28), Vector2(w, 56))
		CardFace.box(self, Rect2(r.position + Vector2(0, 4), r.size), 28, Color(0, 0, 0, 0.45 * a))
		CardFace.vgrad(self, r, 28, Color(0.12, 0.12, 0.2, 0.95 * a), Color(0.02, 0.02, 0.05, 0.95 * a))
		CardFace.box(self, r, 28, Color(0, 0, 0, 0), Color(col, a), 3.0)
		CardFace.text_in(self, fnt, r, text, fs, Color(1, 1, 1, a), HORIZONTAL_ALIGNMENT_CENTER, 4)
		draw_set_transform(Vector2.ZERO)


## A card in flight (from hand to slot, or into a Ward zone).
class FlyCard:
	extends Control
	var card_id := ""

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		DuelFX.draw_glow(self, size * 0.5, size * 0.9, Color(1, 0.95, 0.8, 0.45))
		if card_id == "":
			CardFace.draw_back(self, r)
		else:
			DuelCardFace.draw_card(self, r, card_id, {"compact": true})


## A wash of colour around the screen's edges (you've been hit).
## The black bars of a widescreen film, top and bottom (4 November): a
## Summon's and the finishing blow's. `amount` 0 is none, 1 the full bars;
## they ease in real time, since they come up as the clock slows.
class Letterbox:
	extends Control
	var amount := 0.0:
		set(v):
			amount = v
			queue_redraw()
	var _tw: Tween
	## (29 November) a line in the lower bar, in brackets: "(Tap to hurry it along)"
	var note := "":
		set(v):
			note = v
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)

	func show_bars(on: bool) -> void:
		if _tw != null and _tw.is_valid():
			_tw.kill()
		_tw = create_tween().set_ignore_time_scale(true)
		_tw.tween_property(self, "amount", 1.0 if on else 0.0, DuelScreen.LETTERBOX_SECS).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)

	func _draw() -> void:
		if amount <= 0.001:
			return
		var h := size.y * DuelScreen.LETTERBOX * amount
		draw_rect(Rect2(0, 0, size.x, h), Color.BLACK)
		draw_rect(Rect2(0, size.y - h, size.x, h), Color.BLACK)
		if note != "" and amount > 0.5:
			CardFace.text(self, CardFace.font("body"), Vector2(0, size.y - h * 0.5 + 10), note, 26,
				Color(1, 1, 1, 0.55 * (amount - 0.5) * 2.0), HORIZONTAL_ALIGNMENT_CENTER, size.x)


class Vignette:
	extends Control
	var col := Color.RED
	var k := 1.0   # how strong (5 November: a blow's flare is lighter than Life lost)

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w := size.x * 0.22
		var h := size.y * 0.3
		var c0 := Color(col, 0.55 * k)
		var c1 := Color(col, 0.0)
		_quad(Rect2(Vector2.ZERO, Vector2(w, size.y)), c0, c1, true)
		_quad(Rect2(Vector2(size.x - w, 0), Vector2(w, size.y)), c1, c0, true)
		_quad(Rect2(Vector2.ZERO, Vector2(size.x, h)), c0, c1, false)
		_quad(Rect2(Vector2(0, size.y - h), Vector2(size.x, h)), c1, c0, false)

	func _quad(r: Rect2, a: Color, b: Color, horizontal: bool) -> void:
		var pts := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
		if horizontal:
			draw_polygon(pts, PackedColorArray([a, b, b, a]))
		else:
			draw_polygon(pts, PackedColorArray([a, a, b, b]))


## Curved, flowing arrows from the attacking Totem to everything it can hit.
## The Respond strip (Phase A): what's coming, the answers in hand (greyed
## when they can't be paid for), a countdown bar and "Let it be".
class RespondStrip:
	extends Control
	signal done(card)
	var screen = null   # DuelScreen
	var event: Dictionary = {}
	var cards: Array = []
	var affordable: Array = []
	var left := 0.0
	var total := 6.0
	var _panel: PanelContainer
	var _finished := false

	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_STOP   # a tap elsewhere lets it be, below

	func setup(p_event: Dictionary, p_cards: Array, p_affordable: Array) -> void:
		event = p_event
		cards = p_cards
		affordable = p_affordable
		total = maxf(1.0, DuelRules.respond_secs)
		left = total
		_panel = PanelContainer.new()
		_panel.add_theme_stylebox_override("panel", UITheme.sb(Color(0.03, 0.035, 0.07, 0.96), UITheme.GOLD, 18, 3, 22))
		add_child(_panel)
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 10)
		_panel.add_child(col)
		var head := UITheme.label("RESPOND?", 30, UITheme.GOLD, "display_bold")
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(head)
		var what := UITheme.label(screen.event_text(event) + ". It hasn't landed yet.", 24, UITheme.TEXT)
		what.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		what.custom_minimum_size = Vector2(1000, 0)
		col.add_child(what)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_child(row)
		for c in cards:
			var card: DuelCard = c
			var b := ActionButton.new()
			b.title = card.card_name()
			var prob: String = screen.game.answer_problem(screen.me, card, event)
			b.sub = DuelCards.card_text(card.id) if prob == "" else prob
			b.cost = card.cost()
			b.enabled = prob == ""
			b.custom_minimum_size = Vector2(384, 96)
			b.pressed.connect(func() -> void:
				if b.enabled:
					screen.sfx.play("ui_tap")
					_finish(card)
				else:
					screen.sfx.play("ui_error")
					screen._show_detail(card.id, {"cost": card.cost()}))
			row.add_child(b)
		var foot := HBoxContainer.new()
		foot.add_theme_constant_override("separation", 20)
		foot.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_child(foot)
		var let := UITheme.button("Let it be", false, 300)
		let.custom_minimum_size = Vector2(300, 70)
		let.pressed.connect(func() -> void:
			screen.sfx.play("ui_back")
			_finish(null))
		foot.add_child(let)
		call_deferred("_place")

	func _place() -> void:
		var sz := _panel.get_combined_minimum_size()
		_panel.size = sz
		_panel.position = Vector2((size.x - sz.x) * 0.5, 540.0 - sz.y * 0.5)

	func _process(delta: float) -> void:
		left -= delta
		queue_redraw()
		if left <= 0.0:
			_finish(null)

	func _finish(card) -> void:
		if _finished:
			return
		_finished = true
		done.emit(card)

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
			if not _panel.get_global_rect().has_point(e.global_position):
				_finish(null)   # tapped away: let it be
			accept_event()

	func _unhandled_input(e: InputEvent) -> void:
		if e.is_action_pressed("ui_cancel"):
			_finish(null)
			get_viewport().set_input_as_handled()

	func _draw() -> void:
		if _panel == null or _panel.size == Vector2.ZERO:
			return
		# the countdown: a bar along the panel's top edge, draining
		var r := Rect2(_panel.position + Vector2(24, -10), Vector2(_panel.size.x - 48, 8))
		CardFace.box(self, r, 4, Color(0, 0, 0, 0.6))
		var k := clampf(left / total, 0.0, 1.0)
		var col := UITheme.GOLD if k > 0.35 else Color("ff8a5a")
		if k > 0.0:
			CardFace.box(self, Rect2(r.position, Vector2(r.size.x * k, r.size.y)), 4, col)


class TargetArrows:
	extends Control
	var screen: DuelScreen
	var _t := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		material = DuelFX.additive()

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		if screen == null or screen.mode != "main" or screen.sel_totem == null:
			return
		if screen.pending != "move" and screen.pending != "gift":
			return
		var from := screen._center(screen._view(screen.sel_totem))
		for tg in screen.targets:
			var to: Vector2
			if tg is DuelTotem:
				if tg == screen.sel_totem:
					continue
				to = screen._center(screen._view(tg))
			elif tg is String and tg == DuelGame.LIFE:
				to = screen._life_center(screen.rival)
			else:
				continue
			_arrow(from, to, UITheme.GOLD if not (tg is DuelTotem and tg.owner == screen.me) else Color(0.5, 1.0, 0.6))

	func _arrow(a: Vector2, b: Vector2, col: Color) -> void:
		var mid := (a + b) * 0.5 + Vector2(0, -minf(220.0, a.distance_to(b) * 0.35))
		var pts := PackedVector2Array()
		var n := 40
		for i in n + 1:
			var k := float(i) / n
			pts.append(a.lerp(mid, k).lerp(mid.lerp(b, k), k))
		# trim the ends so the arrow sits between the two
		var start := 6
		var stop := n - 5
		var body := pts.slice(start, stop + 1)
		draw_polyline(body, Color(col, 0.2), 24.0, true)
		draw_polyline(body, Color(col, 0.45), 8.0, true)
		# pulses flowing along it
		for j in 4:
			var f := fmod(_t * 0.9 + j * 0.25, 1.0)
			var idx := int(lerpf(start, stop, f))
			DuelFX.draw_glow(self, pts[idx], Vector2(22, 22), Color(col, 0.9 * sin(f * PI)))
		# the head
		var tip := pts[stop]
		var dir := (pts[stop] - pts[stop - 2]).normalized()
		var nn := Vector2(-dir.y, dir.x)
		var head := PackedVector2Array([tip + dir * 26, tip - dir * 10 + nn * 20, tip - dir * 10 - nn * 20])
		draw_colored_polygon(head, Color(col, 0.85))
		DuelFX.draw_glow(self, tip, Vector2(40, 40), Color(col, 0.6))


## The damage preview's chips, over each target being aimed at (27 October).
class PreviewChips:
	extends Control
	var screen: DuelScreen
	var _t := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		_t += delta
		if screen != null and not screen._previews.is_empty():
			queue_redraw()
		elif _t > 0.0:
			_t = 0.0
			queue_redraw()

	func _draw() -> void:
		if screen == null or screen.mode != "main" or screen.pending != "move" or screen._previews.is_empty():
			return
		var fnt := CardFace.font("display_bold")
		for key in screen._previews:
			var pv: Dictionary = screen._previews[key]
			var at: Vector2
			if key is String:
				var pan: Control = screen.panels[screen.rival]
				at = Vector2(pan.position.x + pan.size.x + 20, screen._life_center(screen.rival).y)
			elif is_instance_valid(key) and screen.targets.has(key):
				at = screen._center(screen._view(key)) + Vector2(0, -96)
			else:
				continue
			var words: Array = screen.preview_words(pv)
			var txt := String(words[0])
			var col: Color = words[1]
			var fs := 26
			var w := fnt.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 36
			if key is String:
				at.x += w * 0.5   # (beside the plate, not over it)
			var r := Rect2(at - Vector2(w * 0.5, 22), Vector2(w, 44))
			var pulse := 0.5 + 0.5 * sin(_t * 4.0)
			CardFace.box(self, Rect2(r.position + Vector2(0, 4), r.size), 22, Color(0, 0, 0, 0.5))
			CardFace.box(self, r, 22, Color(0.06, 0.03, 0.04, 0.94), Color(col, 0.6 + 0.4 * pulse), 2.5)
			CardFace.text_in(self, fnt, r, txt, fs, col, HORIZONTAL_ALIGNMENT_CENTER)


## The end of the duel: rays, a burst of light and the big word.
class ResultBurst:
	extends Control
	var col := Color.WHITE
	var title := ""
	var won := true
	var _time := 0.0
	var t := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _process(delta: float) -> void:
		_time += delta
		queue_redraw()

	func _draw() -> void:
		var e := 1.0 - pow(1.0 - clampf(t, 0.0, 1.0), 3.0)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.7 * e))
		var k := minf(size.x / 1920.0, size.y / 1080.0)
		var c := Vector2(size.x * 0.5, size.y * 0.4)
		if won:
			for i in 24:
				var a := TAU * i / 24.0 + _time * 0.15
				var d := Vector2(cos(a), sin(a))
				var nn := Vector2(-d.y, d.x)
				var L := size.length() * e
				draw_colored_polygon(PackedVector2Array([c + nn * 4, c + d * L + nn * L * 0.09, c + d * L - nn * L * 0.09, c - nn * 4]), Color(col, 0.06 + 0.03 * sin(_time * 2.0 + i)))
		DuelFX.draw_glow(self, c, Vector2(700, 300) * k * e, Color(col, 0.35))
		var fnt := CardFace.font("display_bold")
		var fs := int(150 * k * (0.7 + 0.3 * e))
		fs = CardFace.fit_size(fnt, title, fs, size.x - 100)
		var lw := 700.0 * k * e
		draw_line(c + Vector2(-lw, fs * 0.55), c + Vector2(lw, fs * 0.55), Color(col, 0.8), 3.0)
		draw_line(c + Vector2(-lw, -fs * 0.85), c + Vector2(lw, -fs * 0.85), Color(col, 0.8), 3.0)
		CardFace.text(self, fnt, Vector2(0, c.y + fs * 0.32), title, fs, Color(col.lightened(0.25), e), HORIZONTAL_ALIGNMENT_CENTER, size.x, maxi(8, fs / 10), Color(0, 0, 0, 0.85 * e))


## A patron's face in a gold ring.
class GodFace:
	extends Control
	var god := ""

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size * 0.5
		var rad := minf(size.x, size.y) * 0.5 - 6
		draw_circle(c, rad + 10, Color(UITheme.GOLD, 0.15))
		DuelArt.god_medallion(self, c, rad, god, UITheme.GOLD)


## The big card in the right column. Since 29 October a tap on it opens it
## much bigger to read (CardZoom); the magnifier on its corner says so.
class DetailCard:
	extends Control
	signal tapped
	var card_id := ""
	var opts := {}

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	func show_card(id: String, p_opts: Dictionary = {}) -> void:
		card_id = id
		opts = p_opts
		queue_redraw()

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			accept_event()   # (never a tap on the board, that would put the choice down)
			if card_id != "":
				tapped.emit()

	func _draw() -> void:
		if card_id == "":
			CardFace.box(self, Rect2(Vector2.ZERO, size), 16, Color(1, 1, 1, 0.03), Color(1, 1, 1, 0.08), 2.0)
			CardFace.text(self, CardFace.font("body"), Vector2(0, size.y * 0.5), "Tap any card to read it", 24, UITheme.TEXT_DIM, HORIZONTAL_ALIGNMENT_CENTER, size.x)
			return
		var o := opts.duplicate()
		o["compact"] = false
		DuelFX.draw_glow(self, size * 0.5, size * 0.75, Color(0.55, 0.75, 1.0, 0.25))
		CardFace.box(self, Rect2(Vector2(8, 14), size), 16, Color(0, 0, 0, 0.55))
		DuelCardFace.draw_card(self, Rect2(Vector2.ZERO, size), card_id, o)
		# a magnifier on its corner: tap to read it bigger
		var c := Vector2(size.x - 2.0, 6.0)
		draw_circle(c + Vector2(2, 3), 25.0, Color(0, 0, 0, 0.45))
		draw_circle(c, 25.0, Color(0.06, 0.07, 0.12, 0.96))
		draw_arc(c, 25.0, 0.0, TAU, 40, UITheme.GOLD, 2.5, true)
		draw_arc(c + Vector2(-3, -3), 9.0, 0.0, TAU, 28, UITheme.GOLD, 3.0, true)
		draw_line(c + Vector2(3.5, 3.5), c + Vector2(11, 11), UITheme.GOLD, 4.0, true)


## The card being looked at, much bigger, to read it properly (29 October,
## Gary: "During battle can we make it if a person clicks on the card preview
## on the [right] it makes it much bigger till you click off it so they can
## read it properly. Especially on the phone version"). A tap on the card
## panel opens it: the card in the middle, as tall as the screen allows,
## everything behind dimmed, and beside it (under it, on a screen taller
## than wide) its words written out large (Codex.describe). It stays until a
## tap anywhere, or Esc, B, E, Space or Enter, and that tap does nothing
## else: it never counts as a tap on the board (which would put down what
## the player had picked up). A tutor's line coming up closes it, so the
## line is read on top.
class CardZoom:
	extends Control
	signal closed
	var screen = null       # DuelScreen
	var card_id := ""
	var opts := {}
	var from_rect := Rect2()   # where it opens out of (the card panel)
	var t := 0.0:
		set(v):
			t = v
			_lay()
	var _face: ZoomFace
	var _panel: PanelContainer
	var _text: RichTextLabel
	var _foot: Label
	var _card_rect := Rect2()
	var _opened_at := 0
	var _closing := false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		z_index = 130   # (over the tutor's spotlight)

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_face = ZoomFace.new()
		_face.card_id = card_id
		_face.opts = opts
		_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_face)
		_panel = PanelContainer.new()
		_panel.add_theme_stylebox_override("panel", UITheme.sb(Color(0.03, 0.04, 0.08, 0.94), UITheme.GOLD_DIM, 18, 2, 26))
		_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_panel)
		_text = RichTextLabel.new()
		_text.bbcode_enabled = true
		_text.scroll_active = true
		_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_text.add_theme_font_override("normal_font", CardFace.font("body"))
		_text.add_theme_font_override("bold_font", CardFace.font("bold"))
		_text.add_theme_font_override("italics_font", CardFace.font("body"))
		_text.add_theme_color_override("default_color", UITheme.TEXT)
		_text.text = "[color=#%s][b]%s[/b][/color]\n%s" % [UITheme.GOLD.to_html(false), String(DuelCards.CARDS[card_id].name).to_upper(), Codex.describe(card_id)] \
			if DuelCards.CARDS.has(card_id) else ""
		_panel.add_child(_text)
		_foot = UITheme.label("TAP ANYWHERE TO CLOSE", 24, UITheme.GOLD, "bold", 4)
		_foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(_foot)
		_opened_at = Time.get_ticks_msec()
		resized.connect(_lay)
		t = 0.0
		var tw := create_tween()
		tw.tween_property(self, "t", 1.0, 0.24).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

	## Where everything goes for this screen's shape: the card as tall as the
	## safe area allows, and its words beside it (or below it) when there's
	## room enough for them to be large.
	func _lay() -> void:
		if _face == null:
			return
		var sr: Rect2 = screen._safe_rect() if screen != null else Rect2(Vector2.ZERO, size)
		var m := minf(sr.size.x, sr.size.y) * 0.04
		var area := sr.grow(-m)
		var aspect := DuelCardFace.W / DuelCardFace.H
		var foot_h := 40.0
		var gap := m
		var card := Rect2()
		var text := Rect2()
		if area.size.x >= area.size.y:
			# held sideways: the card full height, the words beside it
			var ch := area.size.y - foot_h
			var cw := ch * aspect
			var tw := minf(area.size.x - cw - gap, ch * 1.1)
			if tw < 420.0:
				tw = 0.0
				cw = minf(cw, area.size.x)
				ch = cw / aspect
			var total := cw + (gap + tw if tw > 0.0 else 0.0)
			var x0 := area.position.x + (area.size.x - total) * 0.5
			card = Rect2(Vector2(x0, area.position.y + (area.size.y - foot_h - ch) * 0.5), Vector2(cw, ch))
			if tw > 0.0:
				text = Rect2(Vector2(x0 + cw + gap, card.position.y), Vector2(tw, ch))
		else:
			# held upright: the card across (at most half the height), the
			# words under it in the rest
			var cw2 := area.size.x
			var ch2 := minf(cw2 / aspect, (area.size.y - foot_h) * 0.5)
			cw2 = ch2 * aspect
			var room := area.size.y - foot_h - ch2 - gap
			if room < 320.0:
				ch2 = minf(area.size.x / aspect, area.size.y - foot_h)
				cw2 = ch2 * aspect
				room = 0.0
			var total2 := ch2 + (gap + room if room > 0.0 else 0.0)
			var y0 := area.position.y + (area.size.y - foot_h - total2) * 0.5
			card = Rect2(Vector2(area.position.x + (area.size.x - cw2) * 0.5, y0), Vector2(cw2, ch2))
			if room > 0.0:
				text = Rect2(Vector2(area.position.x, y0 + ch2 + gap), Vector2(area.size.x, room))
		_card_rect = card
		var r := card
		if from_rect.size.x > 0.0 and t < 1.0:
			var e := t
			r = Rect2(from_rect.position.lerp(card.position, e), from_rect.size.lerp(card.size, e))
		_face.position = r.position
		_face.size = r.size
		_face.queue_redraw()
		_panel.visible = text.size.x > 0.0
		if _panel.visible:
			_panel.position = text.position
			_panel.size = text.size
			_panel.modulate.a = clampf(t * 1.6 - 0.4, 0.0, 1.0)
			if text.size != _text_box:
				_text_box = text.size
				_fit_text()
		_foot.position = Vector2(area.position.x, area.end.y - foot_h + 4.0)
		_foot.size = Vector2(area.size.x, foot_h)
		_foot.modulate.a = clampf(t * 2.0 - 1.0, 0.0, 1.0)
		queue_redraw()

	var _text_box := Vector2.ZERO

	## The words as large as reads well on this screen: about 13 points
	## (a phone's own pixels counted), never smaller than the card would
	## suggest, then smaller step by step only if they'd run out of the
	## panel (a tap closes it, so there's no scrolling it).
	func _fit_text() -> void:
		var vr := get_viewport_rect().size
		var px_per_unit := float(DisplayServer.window_get_size().y) / maxf(1.0, vr.y)
		var dpi_k := maxf(1.0, DisplayServer.screen_get_scale())
		var want := maxf(13.0 * dpi_k / maxf(0.05, px_per_unit), _card_rect.size.y * 0.034)
		var fs := int(clampf(want, 22.0, 84.0))
		var inner := _text_box - Vector2(52, 52)
		_text.size = inner
		while true:
			for k in ["normal_font_size", "bold_font_size", "italics_font_size"]:
				_text.add_theme_font_size_override(k, fs)
			if fs <= 18 or _text.get_content_height() <= inner.y:
				break
			fs -= 2
		_foot.add_theme_font_size_override("font_size", int(clampf(fs * 0.85, 20.0, 60.0)))

	func _process(_d: float) -> void:
		# a tutor's line coming up, or the duel ending, closes it
		if screen != null and not _closing:
			if (screen.tutor != null and screen.tutor.blocking) or screen.mode == "over":
				close()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.0, 0.0, 0.02, 0.76 * t))

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			accept_event()
			if Time.get_ticks_msec() - _opened_at > 150:
				close()

	func _input(e: InputEvent) -> void:
		if _closing:
			return
		var key_close: bool = e.is_action_pressed("menu") or e.is_action_pressed("interact") or e.is_action_pressed("ui_cancel") \
			or (e is InputEventKey and e.pressed and not e.echo and (e.physical_keycode == KEY_B or e.physical_keycode == KEY_ESCAPE)) \
			or (e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_B)
		var right_click: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT
		if key_close or right_click:
			get_viewport().set_input_as_handled()
			close()

	func close() -> void:
		if _closing:
			return
		_closing = true
		if screen != null and screen.sfx != null:
			screen.sfx.play("ui_back")
		var tw := create_tween()
		tw.tween_property(self, "t", 0.0, 0.16).set_ease(Tween.EASE_IN)
		tw.tween_callback(func() -> void:
			closed.emit()
			queue_free())


## The card drawn large for CardZoom, with a soft light behind it.
class ZoomFace:
	extends Control
	var card_id := ""
	var opts := {}

	func _draw() -> void:
		if card_id == "" or not DuelCards.CARDS.has(card_id):
			return
		var o := opts.duplicate()
		o["compact"] = false
		DuelFX.draw_glow(self, size * 0.5, size * 0.8, Color(0.55, 0.75, 1.0, 0.3))
		CardFace.box(self, Rect2(size * Vector2(0.025, 0.03), size), 22, Color(0, 0, 0, 0.55))
		DuelCardFace.draw_card(self, Rect2(Vector2.ZERO, size), card_id, o)


## A card flipped up in the middle of the Circle (a Rite being cast, a Ward springing).
class BigCard:
	extends Control
	var card_id := ""
	var tag := ""
	var tag_col := Color.WHITE

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_d: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		var tt := Time.get_ticks_msec() / 1000.0
		for i in 16:
			var a := TAU * i / 16.0 + tt * 0.35
			var d := Vector2(cos(a), sin(a))
			var nn := Vector2(-d.y, d.x)
			draw_colored_polygon(PackedVector2Array([c + nn * 6, c + d * 520 + nn * 60, c + d * 520 - nn * 60, c - nn * 6]), Color(tag_col.lightened(0.3), 0.07))
		DuelFX.draw_glow(self, c, size * 0.95, Color(tag_col.lightened(0.3), 0.5))
		CardFace.box(self, Rect2(Vector2(-10, -10), size + Vector2(20, 20)), 22, Color(0, 0, 0, 0.5))
		DuelCardFace.draw_card(self, Rect2(Vector2.ZERO, size), card_id, {"compact": false})
		var r := Rect2(Vector2(size.x * 0.5 - 90, -34), Vector2(180, 52))
		CardFace.box(self, r, 26, tag_col, Color.WHITE, 2.0)
		CardFace.text_in(self, CardFace.font("display_bold"), r, tag, 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 4)


## A column of light where a Totem is called.
class Beam:
	extends Control
	var col := Color.WHITE

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w := size.x
		for i in 5:
			var inset := w * 0.1 * i
			CardFace.vgrad_rect(self, Rect2(Vector2(inset, 0), Vector2(w - inset * 2, size.y)), Color(col, 0.0), Color(col, 0.12 + i * 0.05))


## One tall mirror of the Hall of Mirrors: arched, gilt-framed glass that
## shows the Demigod (its art, or a burning shape of its light with none) as
## `show` goes to 1, and is only glass again at 0.
class MirrorPane:
	extends Control
	var tex: Texture2D = null
	var col := Color.WHITE
	var lit := 0.0:
		set(v):
			lit = v
			queue_redraw()

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var arch := size.x * 0.5
		var glass := PackedVector2Array()
		# the glass: a rectangle under a round arch
		for i in 17:
			var a := PI + PI * float(i) / 16.0
			glass.append(Vector2(arch + cos(a) * (arch - 8.0), arch + sin(a) * (arch - 8.0)))
		glass.append(Vector2(size.x - 8.0, size.y - 8.0))
		glass.append(Vector2(8.0, size.y - 8.0))
		draw_colored_polygon(glass, Color(0.62, 0.66, 0.74, 0.55))
		if lit > 0.01:
			var inner := Rect2(Vector2(10, 10), size - Vector2(20, 20))
			if tex != null:
				DuelArt.cover(self, inner, tex, Vector2(0.5, 0.3), Color(1, 1, 1, lit))
			else:
				for i in 6:
					var rr := (size.x * 0.42) * (1.0 - i * 0.14)
					draw_circle(Vector2(arch, size.y * 0.48), rr, Color(col.r, col.g, col.b, 0.12 * lit))
			# the glass's own sheen over it
			draw_colored_polygon(glass, Color(1, 1, 1, 0.08 * lit))
		# the gilt frame
		var rim := glass.duplicate()
		rim.append(glass[0])
		draw_polyline(rim, Color(0.86, 0.7, 0.36, 0.95), 5.0, true)
		draw_polyline(rim, Color(col.r, col.g, col.b, 0.6 * lit), 2.0, true)
		draw_rect(Rect2(r.position + Vector2(-4, size.y - 10), Vector2(size.x + 8, 10)), Color(0.66, 0.52, 0.26, 0.95))


## The Summon cinematic: the heavens open and the Demigod descends.
class SummonCine:
	extends Control
	var card_id := ""
	var mine := true
	var tween: Tween = null
	var scene: Texture2D = null
	var figure: Texture2D = null
	var t := 0.0:
		set(v):
			t = v
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	## A tap hurries the cinematic along.
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and tween != null and tween.is_valid():
			tween.set_speed_scale(4.0)
			accept_event()

	func has_art() -> bool:
		return scene != null and figure != null

	func _draw() -> void:
		if has_art():
			_draw_painted()
		else:
			_draw_plain()

	func _draw_painted() -> void:
		var d: Dictionary = DuelCards.CARDS[card_id]
		var col := Lore.color(d.element, 0)
		var a := clampf(t * 7.0, 0.0, 1.0) * clampf((1.0 - t) * 7.0, 0.0, 1.0)
		var k := minf(size.x / 1920.0, size.y / 1080.0)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.9 * a))
		# the opened heavens, drifting slowly closer
		var zoom := 1.1 - 0.1 * t
		var sr := Rect2(size * 0.5 - size * zoom * 0.5, size * zoom)
		DuelArt.cover(self, sr, scene, Vector2(0.5, 0.5), Color(1, 1, 1, a))
		# the Demigod comes down the beam and lands in the Circle
		var land := clampf((t - 0.08) / 0.42, 0.0, 1.0)
		var eo := 1.0 - pow(1.0 - land, 3.0)
		var fa := clampf((t - 0.06) * 6.0, 0.0, 1.0) * clampf((1.0 - t) * 7.0, 0.0, 1.0)
		var fh := size.y * 0.74 * (0.82 + 0.18 * eo)
		var fs := Vector2(fh * figure.get_width() / float(figure.get_height()), fh)
		var foot := Vector2(size.x * 0.5, size.y * 0.86 + (1.0 - eo) * -size.y * 0.95)
		if land >= 1.0:
			foot.y += sin(t * 9.0) * 6.0 * k
		var halo := foot - Vector2(0, fs.y * 0.5)
		for i in 7:
			draw_circle(halo, fs.y * (0.62 - i * 0.07), Color(col.lightened(0.3), 0.05 * fa))
		draw_texture_rect(figure, Rect2(foot - Vector2(fs.x * 0.5, fs.y), fs), false, Color(1, 1, 1, fa))
		# the flash as it lands
		var flash := clampf(1.0 - absf(t - 0.5) * 9.0, 0.0, 1.0)
		if flash > 0.0:
			draw_rect(Rect2(Vector2.ZERO, size), Color(col.lightened(0.6), 0.55 * flash))
		# the name
		var ta := clampf((t - 0.48) * 6.0, 0.0, 1.0) * clampf((1.0 - t) * 7.0, 0.0, 1.0)
		if ta > 0.0:
			CardFace.vgrad_rect(self, Rect2(Vector2(0, size.y * 0.72), Vector2(size.x, size.y * 0.28)), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.8 * ta))
			var fnt := CardFace.font("display_bold")
			var nm := String(d.name).to_upper()
			var fsz := CardFace.fit_size(fnt, nm, int(84 * k), size.x - 80)
			CardFace.text(self, CardFace.font("bold"), Vector2(0, size.y - 150 * k), "SUMMON", int(34 * k), Color(col.lightened(0.4), ta), HORIZONTAL_ALIGNMENT_CENTER, size.x, int(6 * k))
			CardFace.text(self, fnt, Vector2(0, size.y - 60 * k), nm, fsz, Color(UITheme.GOLD, ta), HORIZONTAL_ALIGNMENT_CENTER, size.x, int(12 * k))

	func _draw_plain() -> void:
		var a := clampf(t * 4.0, 0.0, 1.0) * clampf((1.0 - t) * 5.0, 0.0, 1.0)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.85 * a))
		var d: Dictionary = DuelCards.CARDS[card_id]
		var col := Lore.color(d.element, 0)
		var c := size * 0.5
		for i in 16:
			var ang := TAU * i / 16.0 + t * 0.6
			var p1 := c + Vector2(cos(ang), sin(ang)) * 60.0
			var p2 := c + Vector2(cos(ang), sin(ang)) * size.length()
			draw_line(p1, p2, Color(col, 0.08 * a), 40.0)
		var k := minf(size.x / 1920.0, size.y / 1080.0)
		var cs := Vector2(420, 588) * k * (0.8 + 0.2 * clampf(t * 2.0, 0.0, 1.0))
		var drop := (1.0 - clampf(t * 2.5, 0.0, 1.0)) * -size.y * 0.5
		var r := Rect2(c - cs * 0.5 + Vector2(0, drop), cs)
		if a > 0.01:
			draw_set_transform(Vector2.ZERO)
			modulate.a = a
			DuelCardFace.draw_card(self, r, card_id, {"compact": false})
			var fnt := CardFace.font("display_bold")
			var fs := int(64 * k)
			CardFace.text(self, fnt, Vector2(0, r.end.y + 80 * k), String(d.name).to_upper(), CardFace.fit_size(fnt, String(d.name).to_upper(), fs, size.x - 80), UITheme.GOLD, HORIZONTAL_ALIGNMENT_CENTER, size.x, int(10 * k))
			CardFace.text(self, CardFace.font("bold"), Vector2(0, r.position.y - 30 * k), "SUMMON", int(36 * k), Color(col, 0.9), HORIZONTAL_ALIGNMENT_CENTER, size.x, int(6 * k))


## A move or card action in the right column: name, cost and small print.
class ActionButton:
	extends Control
	signal pressed
	var title := ""
	var sub := ""
	var cost := 0
	var enabled := true
	var _hover := false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_entered.connect(func() -> void:
			_hover = true
			queue_redraw())
		mouse_exited.connect(func() -> void:
			_hover = false
			queue_redraw())

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
			pressed.emit()
			accept_event()

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		CardFace.box(self, Rect2(r.position + Vector2(0, 5), r.size), 16, Color(0, 0, 0, 0.5))
		var top := Color("27325a") if enabled else Color("1a1d2a")
		var bot := Color("0d1226") if enabled else Color("0e1018")
		if _hover and enabled:
			top = Color("33427a")
		CardFace.vgrad(self, r, 16, top, bot)
		CardFace.vgrad(self, Rect2(r.position + Vector2(4, 3), Vector2(r.size.x - 8, r.size.y * 0.45)), 13, Color(1, 1, 1, 0.1 if enabled else 0.03), Color(1, 1, 1, 0.0))
		CardFace.box(self, r, 16, Color(0, 0, 0, 0), UITheme.GOLD if enabled else Color("3a3e54"), 2.5)
		CardFace.box(self, r.grow(-5), 12, Color(0, 0, 0, 0), Color(UITheme.GOLD, 0.18 if enabled else 0.05), 1.0)
		var x := 20.0
		if cost > 0:
			DuelCardFace.essence_gem(self, Vector2(42, size.y * 0.5), 24, cost, not enabled)
			x = 76.0
		var fnt := CardFace.font("display_bold")
		var col := Color.WHITE if enabled else Color("6a6d82")
		var ty := 44.0 if sub != "" else size.y * 0.5 + 11.0
		CardFace.text(self, fnt, Vector2(x, ty), title, CardFace.fit_size(fnt, title, 29, size.x - x - 16), col, HORIZONTAL_ALIGNMENT_LEFT, -1, 4)
		if sub != "":
			var body := CardFace.font("body")
			CardFace.text(self, body, Vector2(x, 78), sub, CardFace.fit_size(body, sub, 20, size.x - x - 16, 12), Color("b9c2e0") if enabled else Color("5a5d72"))


## An arena's painting (the flat field's), by day if the duel is and it has one.
func _painting(a: String) -> Texture2D:
	var by_day := DuelArt.arena(a + "_day") if bool(spec.get("day", false)) else null
	return by_day if by_day != null else DuelArt.arena(a)

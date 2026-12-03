extends CanvasLayer
## Hold to skip a Prologue cutscene played in the game's 3D (Ashford and the
## Thornwood), once the player has finished the Prologue once, in any save
## (Game.prologue_finished). 3 December, Gary's yes to the story critic's
## Revisit: "On a second save that's about four minutes in the snow and ten on
## Lantern Night before the player can do anything new ... they become
## skippable only after the player has finished the Prologue once." Gary's own
## films have their own Skip (StoryFilm), the Night of the White Sky its own
## (WhiteSky); this is for the scenes still played in the 3D until his films
## replace them.
##
## The scene isn't jumped over: it plays on behind black, fast (Engine
## time_scale), its lines passing as soon as they're up and its sound off, so
## every flag, card and place it sets is set as if watched. It stops, and the
## picture comes back, for anything that's the player's: a choice, the name
## or the deck being asked, the walk handed back, a duel, one of Gary's films,
## or the scene's end.
##
## World adds it in Ashford and the Thornwood (World._build_hud).

const FAST := 12.0          # how much faster than life the scene runs
const SHOW_AFTER := 0.6     # a scene's first moment: no button yet (s)

var w: World
var _btn: Button
var _hs: HoldSkip
var _black: ColorRect
var _note: Label
var _fast := false
var _shown_t := 0.0
var _was_scale := 1.0
var _was_mute := false


func setup(world: World) -> Node:
	w = world
	return self


func _ready() -> void:
	layer = 30   # (over the films' overlay, 14, and the HUD, 10)
	process_mode = Node.PROCESS_MODE_ALWAYS   # (on through a duel's disabling of the world, to notice it)
	_black = ColorRect.new()
	_black.color = Color(0, 0, 0, 1)
	_black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_black.modulate.a = 0.0
	_black.visible = false
	add_child(_black)
	_note = UITheme.label("Skipping", 30, Color(1, 1, 1, 0.55), "body", 4)
	_note.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_note.offset_left = -300
	_note.offset_right = 300
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_black.add_child(_note)
	# the button as the films have it: top right inside the safe area
	_btn = UITheme.button(HoldSkip.TEXT, false, 260)
	_btn.anchor_left = 1.0
	_btn.anchor_right = 1.0
	_btn.focus_mode = Control.FOCUS_NONE
	SafeArea.watch(_btn, func() -> void:
		var mg := SafeArea.insets()
		_btn.offset_left = -310 - mg.z
		_btn.offset_right = -40 - mg.z
		_btn.offset_top = 36 + mg.y
		_btn.offset_bottom = 132 + mg.y)
	_btn.visible = false
	add_child(_btn)
	# (no keys: E and a pad's A tap the lines on in a scene, and a long press
	# meant for a line mustn't skip it)
	_hs = HoldSkip.attach(_btn, false)
	_hs.done.connect(skip)


## Can the scene showing now be skipped?
func can_skip() -> bool:
	if w == null or not is_instance_valid(w) or not w.is_inside_tree():
		return false
	if not Game.prologue_finished() or not w.cine or w.get_tree().paused:
		return false
	return not _theirs()


## Is something up that's the player's to do (or someone else's to skip)?
func _theirs() -> bool:
	if w.process_mode == Node.PROCESS_MODE_DISABLED:
		return true   # (a duel: Main.run_duel stops the world under it)
	if w.hud != null:
		if w.hud.pad.visible:
			return true   # the walk is the player's (the tunnel, a gated step)
		if w.hud.menu_open():
			return true
		var dlg: DialogueBox = w.hud.dialogue
		if dlg != null and dlg._choices.visible:
			return true
	if w.has_meta("cine_overlay"):
		var ov = w.get_meta("cine_overlay")
		if is_instance_valid(ov) and ((ov as CineOverlay)._choices.visible or (ov as CineOverlay).asking):
			return true
	for c in w.get_children():
		if c is StoryFilm:
			return true   # Gary's film: its own Skip
	# something in the player's hands: the cart to heave off Corin, Tam's letter
	# to read, the pack's tour, the deck fanned out, the mirror
	var roots: Array = []
	if w.hud != null:
		roots.append(w.hud._root)
	if w.has_meta("cine_overlay") and is_instance_valid(w.get_meta("cine_overlay")):
		roots.append((w.get_meta("cine_overlay") as CineOverlay)._root)
	for r in roots:
		if r == null or not is_instance_valid(r):
			continue
		for c in (r as Node).get_children():
			var sc = c.get_script()
			if sc is Script and HANDS_ON.has(String((sc as Script).get_global_name())) and (c as CanvasItem).is_visible_in_tree():
				return true
	return false


## The screens a scene hands the player (CartHeave, LetterView, PackTour,
## DeckReveal, MirrorPicker): the skip stops at each.
const HANDS_ON := ["CartHeave", "LetterView", "PackTour", "DeckReveal", "MirrorPicker"]


func _process(delta: float) -> void:
	if _fast:
		_run_on()
		return
	var want := can_skip()
	if want:
		_shown_t += delta
	else:
		_shown_t = 0.0
	_btn.visible = want and _shown_t >= SHOW_AFTER
	_hs.on = _btn.visible


## Skips: black, sound off, the scene at FAST until something's the player's.
func skip() -> void:
	if _fast or not can_skip():
		return
	_fast = true
	_btn.visible = false
	_hs.on = false
	_black.visible = true
	_black.modulate.a = 1.0
	_was_scale = Engine.time_scale
	var master := AudioServer.get_bus_index("Master")
	_was_mute = AudioServer.is_bus_mute(master)
	AudioServer.set_bus_mute(master, true)
	PlayRecord.note("skipped", "", "the player held Skip on a Prologue cutscene")


func _run_on() -> void:
	if not is_instance_valid(w) or not w.cine or _theirs():
		_stop()
		return
	if w.get_tree().paused:
		return
	Engine.time_scale = FAST
	# every line moves on as soon as it's up (a voiced one too: its voice is off)
	if w.has_meta("cine_overlay"):
		var ov = w.get_meta("cine_overlay")
		if is_instance_valid(ov) and (ov as CineOverlay)._waiting:
			(ov as CineOverlay)._next.emit()
		if is_instance_valid(ov) and (ov as CineOverlay).passing:
			(ov as CineOverlay).end_over()
	if w.hud != null and w.hud.dialogue != null and w.hud.dialogue._waiting:
		w.hud.dialogue._advance.emit()


## Something's the player's that can't be seen from here (a duel starting,
## World._duel): back to life at once.
func stop_for_player() -> void:
	_stop()


func _stop() -> void:
	if not _fast:
		return
	_fast = false
	Engine.time_scale = _was_scale if _was_scale > 0.0 else 1.0
	if is_instance_valid(w):
		VoiceLines.stop(w)
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), _was_mute)
	var tw := create_tween()
	tw.tween_property(_black, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func() -> void: _black.visible = false)


func _exit_tree() -> void:
	# (the world going mid-skip: the clock and the sound put back)
	if _fast:
		_fast = false
		Engine.time_scale = _was_scale if _was_scale > 0.0 else 1.0
		AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), _was_mute)

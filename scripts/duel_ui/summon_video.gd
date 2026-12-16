class_name SummonVideo
extends Control
## Gary's clips for a Summon or a Totem called (23 October: "a video that
## plays when you summon: the first time you summon that character it plays
## a longer video, after that just a brief one, or a toggle"). A card has a
## clip when assets/movies/summons/<card id>_full.ogv or _short.ogv exists
## (Theora, for the phone link and the editor; made from his masters with
## the ffmpeg line in the README), or when the apps carry his masters as
## <card id>_full.mp4 / _short.mp4 on the "films" release, played by the
## native player (NativeVideoPlayer) as the opening film is. The first time
## a card is called or summoned in a save its full clip plays; every time
## after, the short one (whichever of the two exists). Options and the
## duel's Menu set "Summon videos" (Game.settings.summon_videos; 12 November,
## Gary: "a button in the game setting for summons play full video or 3
## second intro"): Full video ("always": the whole clip every time),
## 3-second intro ("short": the short cut every time), Full once ("full",
## what it was before and still is until one is chosen: the whole clip the
## first time, the intro after), Off (none: the SummonCine as before). A tap
## skips. On the web each card's
## clips are their own pack (tools/web_packs.py: summon_<id>), fetched the
## first time that card is summoned, with a loading bar that can be skipped.
## A card with no clip keeps the SummonCine.

const DIR := "res://assets/movies/summons/"
const SETTING := "summon_videos"
const MODES := ["always", "short", "full", "off"]
const MODE_NAMES := {"always": "Full video", "short": "3-second intro", "full": "Full once", "off": "Off"}
## What each choice does, in a line under the buttons.
const MODE_WORDS := {
	"always": "A Summon's whole film plays every time it's summoned.",
	"short": "A three-second cut of its film plays every time.",
	"full": "Its whole film plays the first time you summon each one, the three-second cut after that.",
	"off": "No film: the Summon arrives on the field as drawn.",
}
## NativeVideoPlayer.poll()'s events, as native_video_player.h numbers them
const NV_TAPPED := 1
const NV_SKIP_PRESSED := 2
const NV_FINISHED := 4
const NV_FAILED := 8
const READY_SECS := 4.0
## For the tests: card ids that count as having both clips (nothing plays).
static var stub_clips: Array = []

var _done := false
## (8 December, Gary, of Orlanthe's film in the Night of the White Sky: "can
## we create a better way to blend into the movie so it feels more natural
## rather then a random cut scene starting".) A film can be blended in and
## out instead of cut to: `blend` is {"colour": what the screen has been
## brought to before it (the film comes up out of that colour, laid under it
## here), "in": seconds its picture and sound take to come up, "out": seconds
## its end takes to go back to the colour, "after": seconds the colour then
## takes to clear off whatever the game is showing by now}. play() comes back
## when the film is over, with the colour still clearing. A tap goes back to
## the colour in SKIP_FADE. Empty: cut to and from, as always.
const SKIP_FADE := 0.25
var _blend := {}
var _backdrop: ColorRect = null


static func mode() -> String:
	var m := String(Game.settings.get(SETTING, "full"))
	return m if m in MODES else "full"


static func set_mode(m: String) -> void:
	Game.settings[SETTING] = m if m in MODES else "full"
	Game.save_settings()


## The native player (the apps), or null.
static func _native():
	if ClassDB.class_exists("NativeVideoPlayer"):
		return ClassDB.instantiate("NativeVideoPlayer")
	return null


## Whether a card has this clip anywhere it could play from: Theora in the
## project, a web pack not fetched yet, or a master in the apps' films.
static func has_clip(card_id: String, kind: String) -> bool:
	if stub_clips.has(card_id):
		return true
	var name := "%s_%s" % [card_id, kind]
	if ResourceLoader.exists(DIR + name + ".ogv"):
		return true
	if Packs.in_build("summon_" + card_id):
		return true
	var p = _native()
	if p == null:
		return false
	var found: bool = p.find_file(name + ".mp4") != ""
	if p is Node:
		(p as Node).queue_free()
	return found


## Has this card's clip been seen in this save?
static func seen(card_id: String) -> bool:
	return bool((Game.v2.get("summon_seen", {}) as Dictionary).get(card_id, false))


static func mark_seen(card_id: String) -> void:
	if not Game.v2.has("summon_seen"):
		Game.v2["summon_seen"] = {}
	Game.v2["summon_seen"][card_id] = true


## Which clip plays for this card now: "full", "short", or "" for none.
static func pick(card_id: String) -> String:
	var m := mode()
	if m == "off":
		return ""
	var want := "full" if m == "always" else ("short" if (m == "short" or seen(card_id)) else "full")
	var other := "short" if want == "full" else "full"
	for kind in [want, other]:
		if has_clip(card_id, kind):
			return kind
	return ""


## Plays the card's clip over `parent` (the duel's overlay), the music
## dipped under it, and returns when it ends or is tapped. The card is
## marked seen whether it was watched out or skipped.
static func play(parent: Control, card_id: String, blend := {}) -> void:
	var kind := pick(card_id)
	if kind == "":
		return
	mark_seen(card_id)
	if stub_clips.has(card_id):
		return
	var pack := "summon_" + card_id
	if Packs.in_build(pack) and not Packs.has(pack):
		if not await Packs.need(pack, true):
			return
		# now the pack's own clips can be seen, they decide
		if not ResourceLoader.exists(DIR + "%s_%s.ogv" % [card_id, kind]):
			kind = "short" if kind == "full" else "full"
			if not ResourceLoader.exists(DIR + "%s_%s.ogv" % [card_id, kind]):
				return
	var sv := SummonVideo.new()
	sv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sv.mouse_filter = Control.MOUSE_FILTER_STOP
	sv._blend = blend
	parent.add_child(sv)
	await sv._run("%s_%s" % [card_id, kind])
	if sv._backdrop != null and float(blend.get("after", 0.0)) > 0.0:
		sv._leave(float(blend.after))
	else:
		sv.queue_free()


## The film's over: the colour it went back to clears off the game's picture
## over `secs`, and this goes with it (taps go through meanwhile).
func _leave(secs: float) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_unhandled_input(false)
	var tw := create_tween()
	tw.tween_property(_backdrop, "color:a", 0.0, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(queue_free)


## How much of the film is showing (0..1): coming up over the blend's "in"
## from when it began (`shown` s ago), going back over its "out" before its
## end (`left` s to go; under 0: not known), and, tapped `quit` s ago (under
## 0: not), gone in SKIP_FADE.
func _showing(shown: float, left: float, quit: float) -> float:
	var k := 1.0
	var fin := float(_blend.get("in", 0.0))
	var fout := float(_blend.get("out", 0.0))
	if fin > 0.0:
		k = minf(k, smoothstep(0.0, 1.0, shown / fin))
	if fout > 0.0 and left >= 0.0:
		k = minf(k, smoothstep(0.0, 1.0, left / fout))
	if quit >= 0.0:
		k = minf(k, 1.0 - quit / SKIP_FADE)
	return clampf(k, 0.0, 1.0)


func _gui_input(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed):
		_done = true
		accept_event()


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("interact") or e.is_action_pressed("ui_accept") or e.is_action_pressed("ui_cancel"):
		_done = true
		get_viewport().set_input_as_handled()


## The clip itself: the native player when it has the master, else the
## Theora copy in a VideoStreamPlayer over black.
func _run(name: String) -> void:
	await _run_film(name)
	PerfLog.busy("")


func _run_film(name: String) -> void:
	var blended := not _blend.is_empty()
	if blended:
		_backdrop = ColorRect.new()
		_backdrop.color = _blend.get("colour", Color.WHITE)
		_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_backdrop)
	var p = _native()
	var path: String = p.find_file(name + ".mp4") if p != null else ""
	PerfLog.busy("Summon film %s: opening" % name)
	if path != "" and p.open(path):
		PerfLog.busy("Summon film %s" % name)
		# (blended: its view is clear over the game until it's ready, then
		# comes up; the game is showing the blend's colour under it)
		if blended:
			p.set_opacity(0.0)
		p.set_volume(0.0 if blended else 1.0)
		p.play()
		var waited := 0.0
		while not p.is_ready() and not p.has_failed() and waited < READY_SECS and not _done:
			await get_tree().process_frame
			waited += get_process_delta_time()
		# (3 December, the critic's 2: a film that hasn't started in a few
		# seconds, on a bad connection, is let go and the duel carries on)
		if not p.is_ready() and not _done:
			p.stop()
			if p is Node:
				(p as Node).queue_free()
			return
		Music.duck(maxf(float(p.get_length()), 2.0))
		var shown := 0.0
		var quit := -1.0
		while not p.has_failed():
			var ev: int = p.poll()
			if ev & (NV_FINISHED | NV_FAILED):
				break
			if _done or ev & (NV_TAPPED | NV_SKIP_PRESSED):
				if not blended:
					break
				if quit < 0.0:
					quit = 0.0
			await get_tree().process_frame
			if blended:
				var dt := get_process_delta_time()
				shown += dt
				if quit >= 0.0:
					quit += dt
				var length := float(p.get_length())
				var k := _showing(shown, length - float(p.get_position()) if length > 0.0 else -1.0, quit)
				p.set_opacity(k)
				p.set_volume(k)
				if quit >= SKIP_FADE:
					break
		p.stop()
		if p is Node:
			(p as Node).queue_free()
		return
	if p is Node:
		(p as Node).queue_free()
	var file := DIR + name + ".ogv"
	if not ResourceLoader.exists(file):
		return
	PerfLog.busy("Summon film %s: opening" % name)
	var stream = load(file)
	PerfLog.busy("Summon film %s" % name)
	if not (stream is VideoStream):
		return
	if not blended:
		var black := ColorRect.new()
		black.color = Color.BLACK
		black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		black.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(black)
	var vp := VideoStreamPlayer.new()
	vp.stream = stream
	vp.expand = true
	vp.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if blended:
		vp.modulate.a = 0.0
		vp.volume_db = -60.0
	add_child(vp)
	vp.play()
	Music.duck(maxf(vp.get_stream_length(), 2.0))
	# (a frame for it to start, so is_playing() is true)
	await get_tree().process_frame
	# (the critic's 2: if the picture stops moving for a few seconds, or never
	# starts, the duel carries on without it; and never past its length by more
	# than a few seconds, whatever the clock's doing)
	var last := -1.0
	var still := 0.0
	var ran := 0.0
	var cap := maxf(vp.get_stream_length(), 1.0) + READY_SECS
	var quit2 := -1.0
	while (blended or not _done) and vp.is_playing():
		await get_tree().process_frame
		var dt := get_process_delta_time()
		ran += dt
		var at := vp.stream_position
		still = still + dt if at <= last else 0.0
		last = maxf(last, at)
		if still > READY_SECS or ran > cap:
			break
		if blended:
			if _done:
				quit2 = 0.0 if quit2 < 0.0 else quit2 + dt
			var length2 := vp.get_stream_length()
			var k2 := _showing(ran, length2 - at if length2 > 0.0 else -1.0, quit2)
			vp.modulate.a = k2
			vp.volume_db = linear_to_db(maxf(k2, 0.001))
			if quit2 >= SKIP_FADE:
				break
	vp.stop()

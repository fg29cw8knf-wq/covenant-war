class_name NoticeScreen
extends CanvasLayer
## The first thing the game shows: who made it and owns it, with a word
## from Gary about why there are adverts. (3 December, Gary's yes to the
## story critic's note: one short note in his voice, where there were two
## pages, the second, since 23 October, saying it's one man's work and asking
## for reports. Opening on "there will be things that don't work right" told
## a new player to look for faults; the ask for reports stays on the Options
## page, "Found something that doesn't work or look right? Tell Gary".) Still
## built for more than one page (PAGES), should one come back.
## Each page stays up until Continue is pressed (or the interact key / pad
## button, which is the same thing): no timer, and a
## tap on the page itself doesn't count, so nobody loses it to a stray thumb.
## (Until 20 October it moved on by itself after seven seconds on every
## launch but the first, and any tap dismissed it; Gary asked for it to wait.)
## Continue isn't there at all for the first moment of each page
## (MIN_SECONDS), so a thumb still down from the splash, or a tap that lands
## before the page can be read, can't press it; nothing else (the Ashford
## build under the title, a held key, a key's repeat) moves it on.
## tests/controls_test.gd checks it.

signal finished
## Close the game pressed (the disk image's page, DISK_IMAGE_PAGE).
signal closing

const MIN_SECONDS := 1.2

const OWNERSHIP := "The Covenant War: Throne of Ages, and everything in it (the story, the characters, the artwork, the music and the creatures), was created by and belongs to Gary Mannion."
const NOTE := "I made this game on my own, and I want it free for everyone, so there are a few adverts. Each one helps keep new chapters coming. Thank you for playing."
const SIGN_OFF := "Gary"
const COPYRIGHT := "© 2026 Gary Mannion. All rights reserved."

## How to reach Gary with what's found (on the Options page).
const CONTACT := "garymannion@123mail.org"
const CONTACT_LINE := "Tell me at " + CONTACT

## The pages, in order: a heading, its paragraphs, and whether the maker's
## name and the ownership line head the page.
const PAGES := [
	{"made_by": true, "head": "A note from Gary", "paras": [NOTE]},
]

## (21 December, Gary, from his Mac: "Getting game ready when you first load
## takes a long time". He'd opened the game from inside its download, the
## disk image, not from Applications. It's packed tight in there (LZMA, so
## the baked app fits under GitHub's 2 GB), and every picture and model is
## unpacked again as it's read: two single loads took 18 and 19 seconds on an
## M1 Max. So a game that finds itself in its disk image says so before
## anything else, on a page of its own with a button to close it; it can be
## played from there all the same.)
const DISK_IMAGE_PAGE := {"made_by": false, "plain": true,
	"head": "Put the game in Applications first",
	"paras": [
		"You've opened The Covenant War from inside its download. It will run from here, but everything loads many times slower.",
		"Close the game, drag The Covenant War onto the Applications folder beside it, and open it from Applications.",
	],
	"close": "Close the game", "go_on": "Play from here anyway"}

## The pages this notice shows (PAGES, with DISK_IMAGE_PAGE before them when
## the app's in its disk image).
var pages: Array = PAGES
## Whether the app was opened from its disk image; the tests set it.
var from_disk_image := disk_image() != ""
## Off in the tests: Close the game says so (closing) but closes nothing.
var quit_on_close := true

var _root: Control
var _col: VBoxContainer
var _t := 0.0
var _done := false
var _continue: Button
var _close: Button = null   # the disk image page's Close the game
var page := 0            # the page showing now (pages)
var _turning := false    # between pages: no press counts


## The folder of the disk image the app was opened from, or "" if it wasn't.
## On a Mac a disk image is opened under /Volumes, and the game's has an
## Applications folder beside the app to drag it onto (tools/make_dmg.sh): an
## app with both is still in its download. (A game copied to an outside drive
## is under /Volumes too, with no Applications beside it, and is left alone.)
## `-- --from-disk-image` makes any run behave as one.
static func disk_image(exe: String = OS.get_executable_path(), volumes: String = "/Volumes/") -> String:
	if "--from-disk-image" in OS.get_cmdline_user_args():
		return volumes.path_join("The Covenant War")
	var at := exe.find(".app/")
	if at < 0 or not exe.begins_with(volumes):
		return ""
	var folder := exe.substr(0, at).get_base_dir()
	return folder if DirAccess.dir_exists_absolute(folder.path_join("Applications")) else ""


func _ready() -> void:
	layer = 40
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UITheme.make()
	_root.mouse_filter = Control.MOUSE_FILTER_STOP   # (swallows taps; only Continue moves on)
	add_child(_root)

	var bg := Backdrop.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(bg)

	if from_disk_image:
		pages = [DISK_IMAGE_PAGE] + PAGES
	_build_page()

	var cp := UITheme.label(COPYRIGHT, 22, Color(1, 1, 1, 0.45))
	cp.anchor_left = 0.0
	cp.anchor_right = 1.0
	cp.anchor_top = 1.0
	cp.anchor_bottom = 1.0
	cp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_root.add_child(cp)
	SafeArea.watch(cp, func() -> void:   # above a phone's home bar
		var b := maxf(24.0, SafeArea.insets().w)
		cp.offset_top = -40 - b
		cp.offset_bottom = -b)

	_root.modulate.a = 0.0
	create_tween().tween_property(_root, "modulate:a", 1.0, 0.8)


## The page's words and its Continue, centred in the safe area.
func _build_page() -> void:
	var spec: Dictionary = pages[page]
	var plain := bool(spec.get("plain", false))   # (no address, no signature: not a note from Gary)
	if PlayRecord.on():
		PlayRecord.note("notice", str(spec.get("head", "")), "\n".join(PackedStringArray(spec.get("paras", []))))
	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_CENTER)
	col.offset_left = -640
	col.offset_right = 640
	col.offset_top = -430
	col.offset_bottom = 430
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 26)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(col)
	_col = col

	if spec.made_by:
		var made := UITheme.label("CREATED BY", 26, UITheme.GOLD_DIM, "bold")
		made.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(made)
		var name_l := UITheme.label("GARY MANNION", 78, UITheme.GOLD, "display_bold", 12)
		name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(name_l)
		col.add_child(_rule())
		col.add_child(_para(OWNERSHIP, 30, UITheme.TEXT))
	var head := UITheme.label(String(spec.head), 40 if spec.made_by else 56, UITheme.GOLD, "display_bold")
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(head)
	if not spec.made_by:
		col.add_child(_rule())
	for p in spec.paras:
		col.add_child(_para(String(p), 30 if spec.made_by else 32, Color(UITheme.TEXT, 0.92)))
	if not spec.made_by and not plain:
		# the address, big enough to copy from a phone
		var who := UITheme.label(CONTACT_LINE, 34, UITheme.GOLD, "display_bold")
		who.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(who)
	if not plain:
		var sig := UITheme.label("~ " + SIGN_OFF, 34, UITheme.GOLD, "display")
		sig.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(sig)
	# (the disk image's page: Close the game is the one to press, and stands
	# first and gold; carrying on is the plain button under it. A key or a
	# pad's button still carries on, as on every page: it never closes the game.)
	_close = null
	var wide := 520 if spec.has("close") else 420   # (two buttons: one width, the longer's)
	if spec.has("close"):
		_close = UITheme.button(String(spec.close), true, wide)
		_close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_close.pressed.connect(_close_game)
		_close.modulate.a = 0.0
		_close.disabled = true
		_close.focus_mode = Control.FOCUS_NONE
		col.add_child(_close)
	_continue = UITheme.button(String(spec.get("go_on", "Continue")), _close == null, wide)
	_continue.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_continue.pressed.connect(_finish)
	_continue.modulate.a = 0.0
	# not there to be pressed until it shows (a press has to begin on it)
	_continue.disabled = true
	_continue.focus_mode = Control.FOCUS_NONE
	col.add_child(_continue)
	# drawn at the player's text size (Options), as big as fits in the safe
	# area (clear of a phone's Dynamic Island and home bar), centred in it
	SafeArea.watch(col, func() -> void:
		var r := SafeArea.rect()
		r.position.y += 16.0
		r.size.y -= 16.0 + 64.0   # (the copyright line at the foot)
		var need := col.get_combined_minimum_size()
		var w := maxf(need.x, 1280.0)
		var h := maxf(need.y, 1.0)
		var k := minf(SafeArea.ui_scale(), minf((r.size.x - 40.0) / w, r.size.y / h))
		col.pivot_offset = Vector2(w, h) * 0.5
		col.scale = Vector2(k, k)
		var c := r.get_center() - SafeArea.screen().get_center()
		col.offset_left = -w * 0.5 + c.x
		col.offset_right = w * 0.5 + c.x
		col.offset_top = -h * 0.5 + c.y
		col.offset_bottom = h * 0.5 + c.y)
	_t = 0.0


func _rule() -> Control:
	var r := ColorRect.new()
	r.color = Color(UITheme.GOLD, 0.5)
	r.custom_minimum_size = Vector2(520, 2)
	r.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return r


func _para(text: String, fs: int, c: Color) -> Label:
	var l := UITheme.label(text, fs, c)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(1180, 0)
	return l


func _process(delta: float) -> void:
	if _turning:
		return
	_t += delta
	if _t > MIN_SECONDS and _continue.disabled:
		_continue.disabled = false
		_continue.focus_mode = Control.FOCUS_ALL
		create_tween().tween_property(_continue, "modulate:a", 1.0, 0.4)
		_continue.grab_focus()
		if _close != null:
			_close.disabled = false
			_close.focus_mode = Control.FOCUS_ALL
			create_tween().tween_property(_close, "modulate:a", 1.0, 0.4)


func _unhandled_input(e: InputEvent) -> void:
	# a keyboard's or a pad's Continue: a fresh press (not a key held down
	# since before the page, or its repeats), once Continue is up
	if (e.is_action_pressed("interact") or e.is_action_pressed("menu")) and not e.is_echo():
		if not _continue.disabled and not _turning:
			_finish()
		get_viewport().set_input_as_handled()


## Continue: the next page, or, from the last, on to the title.
func _finish() -> void:
	if _done or _turning or _t < MIN_SECONDS:
		return
	if page < pages.size() - 1:
		await _turn_page()
		return
	_done = true
	Game.settings["seen_notice"] = true
	Game.save_settings()
	var tw := create_tween()
	tw.tween_property(_root, "modulate:a", 0.0, 0.6)
	await tw.finished
	finished.emit()
	queue_free()


## Close the game (the disk image's page): the game closes, to be dragged to
## Applications and opened from there.
func _close_game() -> void:
	if _done or _turning or _t < MIN_SECONDS:
		return
	closing.emit()
	if quit_on_close:
		get_tree().quit()


## The words fade out and the next page's fade in; the backdrop stays.
func _turn_page() -> void:
	_turning = true
	_continue.disabled = true
	if _close != null:
		_close.disabled = true
	var old := _col
	var tw := create_tween()
	tw.tween_property(old, "modulate:a", 0.0, 0.4)
	await tw.finished
	old.queue_free()
	page += 1
	_build_page()
	_col.modulate.a = 0.0
	var tin := create_tween()
	tin.tween_property(_col, "modulate:a", 1.0, 0.5)
	_turning = false


## Deep night, a slow gold glow and rising motes, like the title.
class Backdrop:
	extends Control
	var _t := 0.0
	var _motes: Array = []

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var rng := RandomNumberGenerator.new()
		rng.seed = 1171
		for i in 90:
			_motes.append(Vector4(rng.randf(), rng.randf(), rng.randf(), rng.randf()))

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		CardFace.vgrad_rect(self, r, Color("0d1020"), Color("030308"))
		var c := Vector2(size.x * 0.5, size.y * 0.42)
		for i in 9:
			draw_circle(c, size.y * (0.75 - i * 0.07), Color(UITheme.GOLD, 0.012 + 0.004 * sin(_t * 0.6)))
		for m: Vector4 in _motes:
			var pos := Vector2(fmod(m.x + _t * 0.004 * (m.z - 0.5), 1.0), fmod(m.y + 1.0 - _t * 0.01 * (0.3 + m.w), 1.0)) * size
			draw_circle(pos, 1.0 + m.z * 2.2, Color(UITheme.GOLD, 0.08 + 0.25 * m.w))

extends Node
## New Game from the waking, the tester's start (26 December, Gary: "can you
## give me a mac version that starts from waking in bed as im happy with the
## shard lands bit so dont need to check that anymore for errors or
## improvments"). The game's own main scene is started as the game starts it,
## as tests/first_launch_test does, with a watcher on the tree's root that
## does what a player would: the notice tapped on, the movie skipped, a
## button of the title pressed (the button itself, so the title's leaving is
## played).
##
##   (nothing): the snow's been seen through on this device. The title has
##     "New Game from the snow" down in its corner, in the screen, clear of
##     the column and the build's line. "New Game" is pressed: the Night of
##     the White Sky is never made, let alone played; the child's mark comes
##     up lit on the black with the title's theme still under it; the
##     caption; the theme out; he wakes on the mark with a start, as after
##     the memory; the walk to the washbasin is handed over; the save says
##     which start it was.
##   snow: the same device, "New Game from the snow" pressed: the memory is
##     made then (it wasn't under the title), and comes up, made, drawn.
##   fresh: a device that's never seen the snow: no corner button, New Game
##     is the snow, made ahead under the title, as it always was.
##   continue: a game from the waking closed in the attic and continued: it
##     wakes without the snow again.
##   off: Game.TESTER_START read as false is the same as fresh whatever's
##     been seen (it's a const: this case only says what it is).
##
##   godot --headless --fixed-fps 10 --path . res://tests/waking_start_test.tscn [-- snow | fresh | continue]
## Ends "WAKING START: ok" or the problems.


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var mode := "waking"
	for m in ["snow", "fresh", "continue"]:
		if m in args:
			mode = m
	Game.settings["seen_opening"] = true
	Game.settings["seen_white_sky"] = mode != "fresh"
	Game.settings["prologue_finished"] = false
	if FileAccess.file_exists(Game.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Game.SAVE_PATH))
	if mode == "continue":
		# a game begun from the waking and closed while he was still in bed
		Game.new_game("Sprout", "")
		Game.set_flag(AshfordP1.FROM_WAKING)
		Game.set_flag("p1_stage", "attic")
		Game.area = "ashford"
		Game.spawn = "green"
		Game.save_game()
	AshfordP1.woke_without_snow = 0
	AshfordP1.mark_wakes = 0
	AshfordP1.jolted = 0
	var w := Watcher.new()
	w.mode = mode
	get_tree().root.add_child.call_deferred(w)
	get_tree().change_scene_to_file.call_deferred("res://scenes/main.tscn")


class Watcher:
	extends Node
	var mode := "waking"
	var seen: Array = []          # what came up, in order
	var problems: Array = []
	var _t := 0.0
	var _title_t := 0.0
	var _pressed := false
	var _checked_title := false
	var _snow_ever := false       # a WhiteSky in the tree at any time, held or not
	var _snow_made_before_press := false
	var _mark_seen := false
	var _mark_lit := 0.0
	var _theme_under_mark := false
	var _caption := false
	var _theme_at_wake := "?"
	var _line_t := 0.0
	var _done := false

	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _note(what: String) -> void:
		if seen.is_empty() or seen[-1] != what:
			seen.append(what)
			print("  [%.1f] %s" % [_t, what])

	func _button(title: Node, text: String) -> Button:
		for b in title.find_children("*", "Button", true, false):
			if (b as Button).text == text and (b as Button).is_visible_in_tree():
				return b as Button
		return null

	func _check_title(title: Node) -> void:
		var corner := _button(title, TitleScreen.SNOW_TEXT)
		var want := mode != "fresh" and Game.TESTER_START
		if want and corner == null:
			problems.append("no \"%s\" on the title, on a device that's seen the snow" % TitleScreen.SNOW_TEXT)
		if not want and corner != null:
			problems.append("\"%s\" on the title of a device that's never seen the snow" % TitleScreen.SNOW_TEXT)
		if corner == null:
			return
		var view := get_viewport().get_visible_rect()
		var r := corner.get_global_rect()
		print("  the corner's button: %s in %s" % [str(r), str(view.size)])
		if not view.grow(-8.0).encloses(r):
			problems.append("the corner's button isn't wholly in the screen: %s of %s" % [str(r), str(view.size)])
		if corner.get_minimum_size().x > float(TitleScreen.SNOW_W) + 0.5:
			problems.append("the corner button's words are wider than it: %.0f px for %d" % [corner.get_minimum_size().x, TitleScreen.SNOW_W])
		for b in title.find_children("*", "Button", true, false):
			if b != corner and (b as Button).is_visible_in_tree() and (b as Button).get_global_rect().intersects(r):
				problems.append("the corner's button lies over \"%s\"" % (b as Button).text)
		for l in title.find_children("*", "Label", true, false):
			if (l as Label).is_visible_in_tree() and (l as Label).text.contains("Early build"):
				# (the label's box is wide and empty to its left: its words are at its right)
				var lr := (l as Label).get_global_rect()
				var words := Rect2(lr.end.x - (l as Label).get_minimum_size().x, lr.position.y, (l as Label).get_minimum_size().x, lr.size.y)
				if words.intersects(r):
					problems.append("the corner's button lies over the build's line")

	func _process(delta: float) -> void:
		_t += delta
		if _done:
			return
		var root := get_tree().root
		var notice := root.find_children("*", "NoticeScreen", true, false)
		var movie := root.find_children("*", "OpeningMovie", true, false)
		var title := root.find_children("*", "TitleScreen", true, false)
		var snow := root.find_children("*", "WhiteSky", true, false)
		if not notice.is_empty():
			_note("notice")
			(notice[0] as NoticeScreen)._finish()
		if not movie.is_empty():
			_note("movie")
			(movie[0] as OpeningMovie)._finish()
		if not snow.is_empty():
			_snow_ever = true
			if not _pressed and (snow[0] as WhiteSky).made:
				_snow_made_before_press = true
		if not title.is_empty() and movie.is_empty() and notice.is_empty() and not _pressed:
			_note("title")
			_title_t += delta
			# (its buttons are in by 2.6 s; a moment more, as a player takes.
			# A fresh device's snow is made under it first, as a player who
			# reads the title gives it time to be.)
			var ready := _title_t > 4.0
			if mode == "fresh":
				ready = _title_t > 4.0 and (_snow_made_before_press or _title_t > 200.0)
			if ready:
				if not _checked_title:
					_checked_title = true
					_check_title(title[0])
				var text := "New Game"
				if mode == "snow":
					text = TitleScreen.SNOW_TEXT
				elif mode == "continue":
					text = "Continue"
				var b := _button(title[0], text)
				_pressed = true
				if b == null:
					problems.append("no \"%s\" button on the title" % text)
					_finish()
					return
				_note("\"%s\" pressed" % text)
				b.pressed.emit()
		if not _pressed:
			if _t > 400.0:
				problems.append("never got to press anything: %s" % [seen])
				_finish()
			return
		# --- after the press ---
		var live := snow.filter(func(n) -> bool: return not (n as WhiteSky).held)
		if not live.is_empty():
			_note("the snow")
			var ws := live[0] as WhiteSky
			if mode in ["waking", "continue"]:
				problems.append("the Night of the White Sky came up")
			else:
				if not ws.made:
					problems.append("the snow came up without having been made and drawn once first")
				if mode == "fresh" and not _snow_made_before_press:
					problems.append("a fresh device's snow wasn't made ahead under the title")
				if mode == "snow" and _snow_made_before_press:
					problems.append("the snow was made under the title of a device that opens on the waking")
				if ws._vp.render_target_update_mode == SubViewport.UPDATE_DISABLED:
					problems.append("the snow's picture isn't drawn")
				if bool(Game.flag(AshfordP1.FROM_WAKING, false)):
					problems.append("the game says it's from the waking, and it's in the snow")
				if AshfordP1.woke_without_snow != 0:
					problems.append("the attic's waking ran before the snow")
			_finish()
			return
		if mode in ["snow", "fresh"]:
			if _t > 900.0:
				problems.append("the snow never came up: %s" % [seen])
				_finish()
			return
		# the waking: the mark on the black, the caption, the theme, the wake
		var held := SealMark.held(get_tree())
		if held != null:
			if not _mark_seen:
				_mark_seen = true
				_note("the child's mark on the black")
				_theme_under_mark = Music.current == "menu_theme"
			_mark_lit = maxf(_mark_lit, held.k)
		for ov in root.find_children("*", "CineOverlay", true, false):
			var o := ov as CineOverlay
			if o._cap != null and o._cap.modulate.a > 0.9 and o._cap.text == "Ashford" and AshfordP1.mark_wakes == 0:
				if not _caption:
					_caption = true
					_note("the caption")
					if _mark_lit < 0.9:
						problems.append("the caption came up before the mark was lit (%.2f)" % _mark_lit)
			# (any line that waits is read a moment and tapped on)
			if o._waiting:
				_line_t += delta
				if _line_t > 1.4:
					_line_t = 0.0
					o._next.emit()
		if AshfordP1.mark_wakes > 0 and _theme_at_wake == "?":
			_theme_at_wake = Music.current
			_note("he wakes on his own mark")
		if AshfordP1.jolted > 0:
			_note("he starts up out of sleep")
		if AshfordP1.mark_wakes > 0 and String(Game.flag("objective_key", "")) == "basin":
			_note("the walk is his")
			_finish()
			return
		if _t > 600.0:
			problems.append("nothing more after %s" % [seen])
			_finish()

	func _finish() -> void:
		_done = true
		if mode in ["waking", "continue"]:
			if _snow_ever:
				problems.append("a Night of the White Sky was made, on a start that leaves it out")
			if AshfordP1.woke_without_snow != 1:
				problems.append("the waking without the snow ran %d times, not once" % AshfordP1.woke_without_snow)
			if not _mark_seen:
				problems.append("the child's mark never came up on the black")
			if mode == "waking" and not _theme_under_mark:
				problems.append("the title's theme wasn't playing under the mark (it was \"%s\")" % Music.current)
			if not _caption:
				problems.append("the caption never came up")
			if AshfordP1.mark_wakes != 1:
				problems.append("he woke on his own mark %d times, not once" % AshfordP1.mark_wakes)
			if _theme_at_wake == "menu_theme":
				problems.append("the title's theme was still playing as he woke")
			if AshfordP1.jolted != 1:
				problems.append("he started up out of sleep %d times, not once" % AshfordP1.jolted)
			if not bool(Game.flag(AshfordP1.FROM_WAKING, false)):
				problems.append("the game doesn't say it's from the waking")
			# (and its save says so, for Continue)
			var saved := false
			if FileAccess.file_exists(Game.SAVE_PATH):
				var f := FileAccess.open(Game.SAVE_PATH, FileAccess.READ)
				var d = JSON.parse_string(f.get_as_text()) if f != null else null
				saved = d is Dictionary and bool((d as Dictionary).get("flags", {}).get(AshfordP1.FROM_WAKING, false))
			if not saved:
				problems.append("the save doesn't say the game is from the waking")
			var want: Array = ["title", "\"%s\" pressed" % ("Continue" if mode == "continue" else "New Game"), "the child's mark on the black", "the caption", "he wakes on his own mark", "he starts up out of sleep", "the walk is his"]
			var got := seen.filter(func(s) -> bool: return s != "notice" and s != "movie")
			if got != want:
				problems.append("came up as %s, not %s" % [got, want])
		print("WAKING START (%s): %s" % [mode, "ok" if problems.is_empty() else "%d problems: %s" % [problems.size(), "; ".join(problems)]])
		get_tree().quit(0 if problems.is_empty() else 1)

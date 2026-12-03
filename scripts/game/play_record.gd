class_name PlayRecord
## A record of everything a player is shown, in the order they're shown it,
## for the playtest bot and the story critic (2 December, Gary: "create a bot
## who has all the knowledge about these types of games and stories and every
## playthrough i want it to look at what is working in the story whats not
## working"; and "proficient in script so it knows if the dialogue works").
##
## Off unless the game is run with COVENANT_RECORD=<file> in the
## environment (or `-- --record=<file>`), and, with --fixed-fps N,
## COVENANT_RECORD_FPS=N (or `--record-fps=N`) for game time. The bot,
## tools/playtest_bot.py, sets them for every play-through it runs. Then each
## spoken line, film subtitle, title card, choice and the answer picked, the
## objective, hints, toasts, letters, who the player talks to, when a
## cutscene takes the camera and gives it back, when the player is free to
## move, and every duel with how it ended, is added to that file as one line
## of JSON: {"t": game seconds, "kind": ..., "who": ..., "text": ...}.
## Nothing here changes what the game does; with no --record it does nothing.

static var _path := ""
static var _checked := false
static var _fps := 0.0
static var _tags: RegEx = null


static func on() -> bool:
	if not _checked:
		_checked = true
		# (the bot sets these in the environment rather than on the command
		# line, so no test's own arguments are disturbed)
		_path = OS.get_environment("COVENANT_RECORD")
		if OS.get_environment("COVENANT_RECORD_FPS") != "":
			_fps = float(OS.get_environment("COVENANT_RECORD_FPS"))
		for a in OS.get_cmdline_user_args():
			var s := String(a)
			if s.begins_with("--record="):
				_path = s.substr(9)
			# game time, not the machine's: a run with --fixed-fps N steps
			# the game 1/N s a frame however fast the machine plays it, and
			# the engine keeps that flag to itself, so the bot repeats it
			elif s.begins_with("--record-fps="):
				_fps = float(s.substr(13))
	return _path != ""


## Seconds of game time since the run began.
static func now() -> float:
	if _fps > 0.0:
		return float(Engine.get_process_frames()) / _fps
	return float(Time.get_ticks_msec()) / 1000.0


## Adds one thing shown to the record (nothing when recording is off).
static func note(kind: String, who := "", text := "", extra := {}) -> void:
	if not on():
		return
	var d := {"t": snappedf(now(), 0.1), "kind": kind}
	if who != "":
		d["who"] = who
	if text != "":
		d["text"] = plain(text)
	d.merge(extra)
	var f: FileAccess
	if FileAccess.file_exists(_path):
		f = FileAccess.open(_path, FileAccess.READ_WRITE)
	else:
		f = FileAccess.open(_path, FileAccess.WRITE)
	if f == null:
		return
	f.seek_end()
	f.store_line(JSON.stringify(d))
	f.close()


## The words without the text's markup ([i], [color=...], [center]).
static func plain(text: String) -> String:
	if _tags == null:
		_tags = RegEx.create_from_string("\\[/?(i|b|u|s|color|center|right|left|font_size|outline_color|outline_size|wave|shake|fade|url)[^\\]]*\\]")
	return _tags.sub(text, "", true).strip_edges()


## The words of a list of choices (strings, or {"text", "off"}).
static func options(opts: Array) -> Array:
	var out: Array = []
	for o in opts:
		if o is Dictionary:
			out.append(plain(str(o.get("text", ""))) + (" (can't pick yet)" if bool(o.get("off", false)) else ""))
		else:
			out.append(plain(str(o)))
	return out

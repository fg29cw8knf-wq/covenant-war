extends Node
## The game as Gary starts it (13 December, Gary, from his Mac: the White Sky's
## first picture upside down and stuck on Morrowen's line, "TAP" doing
## nothing): main.tscn from the notice, the movie skipped, New Game pressed on
## the title, then the snow played with real key presses (move_up held, E to
## tap the line). Prints the memory's state every half second: held, shown,
## running, its camera's up and where it is, Bram's place, the line.
##   godot --headless --fixed-fps 10 --path . res://tests/opening_live_probe.tscn [-- secs=60 nokeys]


func _ready() -> void:
	Game.settings["seen_opening"] = true
	Game.settings["seen_white_sky"] = false
	if FileAccess.file_exists(Game.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Game.SAVE_PATH))
	var w := Watcher.new()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("secs="):
			w.secs = float(a.substr(5))
		if a == "nokeys":
			w.keys = false
	get_tree().root.add_child.call_deferred(w)
	get_tree().change_scene_to_file.call_deferred("res://scenes/main.tscn")


class Watcher:
	extends Node
	var secs := 60.0
	var keys := true
	var _t := 0.0
	var _pressed := false
	var _snow_t := -1.0
	var _next_log := 0.0
	var _walking := false
	var _tap_sent := 0
	var _line_seen := ""
	var _tap_last := 0.0

	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _key(code: Key, down: bool) -> void:
		var e := InputEventKey.new()
		e.physical_keycode = code
		e.keycode = code
		e.pressed = down
		Input.parse_input_event(e)

	func _process(delta: float) -> void:
		_t += delta
		var root := get_tree().root
		for n in root.find_children("*", "NoticeScreen", true, false):
			(n as NoticeScreen)._finish()
		for n in root.find_children("*", "OpeningMovie", true, false):
			(n as OpeningMovie)._finish()
		var title := root.find_children("*", "TitleScreen", true, false)
		var main := get_tree().current_scene
		if not title.is_empty() and not _pressed and _t > 3.0:
			var making: bool = main.get("_making") if main != null else false
			if not making and main.get("_prepared") != null and (main.get("_prepared") as World).prepared:
				_pressed = true
				print("[%.1f] New Game pressed (made ahead: %s)" % [_t, not making])
				main.call("_on_new_game")
		var snows := root.find_children("*", "WhiteSky", true, false)
		var live: Array = snows.filter(func(n) -> bool: return not (n as WhiteSky).held)
		if _pressed and _snow_t < 0.0 and not snows.is_empty() and (snows[0] as WhiteSky)._ov != null:
			_snow_t = _t
			print("[%.1f] the snow's play() began (%d WhiteSky in the tree)" % [_t, snows.size()])
		if _t >= _next_log and _pressed:
			_next_log = _t + 0.5
			for n in snows:
				var m := n as WhiteSky
				var cam: Camera3D = m._cam
				var ov: CineOverlay = m._ov
				var line := ""
				if ov != null and ov._waiting:
					line = ov._line.text.substr(8, 40)
				print("[%.1f] sky#%d held=%s made=%s shown=%s proc=%s can=%s vpc=%s vp_upd=%d open_k=%.2f roam=%s mode=%s cam_up=%s cam=%s bram=%s vel=%.2f wait=%s line=%s tree_paused=%s" % [
					_t, m.get_instance_id() % 1000, m.held, m.made, m.visible, m.process_mode, m.can_process(),
					m._vpc.visible if m._vpc != null else false,
					m._vp.render_target_update_mode if m._vp != null else -1,
					m._open_k, m._roam, m._cam_mode,
					str(cam.global_transform.basis.y.snapped(Vector3(0.01, 0.01, 0.01))) if cam != null else "-",
					str(cam.global_position.snapped(Vector3(0.1, 0.1, 0.1))) if cam != null else "-",
					str((m._bram as Node3D).global_position.snapped(Vector3(0.1, 0.1, 0.1))) if m._bram != null else "-",
					m._vel.length(), ov._waiting if ov != null else false, line, get_tree().paused])
		if keys and _snow_t >= 0.0:
			var since := _t - _snow_t
			# a line up for two seconds: tap it with E
			for n in live:
				var ov: CineOverlay = (n as WhiteSky)._ov
				if ov != null and ov._waiting:
					var txt := ov._line.text
					if txt != _line_seen:
						_line_seen = txt
						_tap_sent = 0
						print("[%.1f] line up: %s" % [_t, txt.substr(8, 60)])
					if since - _tap_last > 1.5 and _tap_sent < 3 and ov._line.modulate.a > 0.9 and Time.get_ticks_msec() - ov._shown_at > 600:
						_tap_last = since
						_tap_sent += 1
						print("[%.1f] E pressed on the line (%d), %d ms after it came up" % [_t, _tap_sent, Time.get_ticks_msec() - ov._shown_at])
						_key(KEY_E, true)
						_key(KEY_E, false)
			# walk forward from 8 s after the snow, for ten seconds
			if since > 8.0 and since < 18.0 and not _walking:
				_walking = true
				print("[%.1f] W held" % _t)
				_key(KEY_W, true)
			elif since >= 18.0 and _walking:
				_walking = false
				print("[%.1f] W let go" % _t)
				_key(KEY_W, false)
		if _snow_t >= 0.0 and _t - _snow_t > secs:
			print("PROBE: done")
			get_tree().quit(0)
		if _t > 600.0:
			print("PROBE: timed out")
			get_tree().quit(1)

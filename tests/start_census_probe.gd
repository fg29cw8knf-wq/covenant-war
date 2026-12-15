extends Node
## What the start draws (15 December, Gary, from his Mac: the 14 December build
## "ran real slow once it started", and the next day "just froze before loading
## new game"). Plays the real start as opening_live_probe does (the notice, the
## movie skipped, the title, New Game, the snow with keys), and every half
## second prints each view that is drawing: its update mode, its size, and what
## the renderer drew in it last frame (objects, primitives, draw calls), with
## the real time the last frames took. Drawn only (the counts are nothing
## headless):
##   xvfb-run ... godot --rendering-driver vulkan --rendering-method forward_plus
##     --path . res://tests/start_census_probe.tscn -- [secs=40] [nonew]


func _ready() -> void:
	Game.settings["seen_opening"] = true
	Game.settings["seen_white_sky"] = false
	if FileAccess.file_exists(Game.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Game.SAVE_PATH))
	var w := Watcher.new()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("secs="):
			w.secs = float(a.substr(5))
		if a == "nonew":
			w.press = false
	get_tree().root.add_child.call_deferred(w)
	get_tree().change_scene_to_file.call_deferred("res://scenes/main.tscn")


class Watcher:
	extends Node
	var secs := 40.0
	var press := true
	var _t := 0.0
	var _pressed := false
	var _snow_t := -1.0
	var _next_log := 0.0
	var _walking := false
	var _last_us := 0
	var _frames: Array = []
	var _title_t := -1.0
	var _made_t := -1.0

	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS
		_last_us = Time.get_ticks_usec()

	func _key(code: Key, down: bool) -> void:
		var e := InputEventKey.new()
		e.physical_keycode = code
		e.keycode = code
		e.pressed = down
		Input.parse_input_event(e)

	func _views() -> Array:
		var out: Array = [get_tree().root]
		for n in get_tree().root.find_children("*", "SubViewport", true, false):
			out.append(n)
		return out

	func _census() -> String:
		var parts: Array = []
		for v in _views():
			var vp := v as Viewport
			var upd := "root"
			if vp is SubViewport:
				var m := (vp as SubViewport).render_target_update_mode
				if m == SubViewport.UPDATE_DISABLED:
					continue
				upd = ["off", "once", "visible", "parent", "always"][m]
			var rid := vp.get_viewport_rid()
			var obj := RenderingServer.viewport_get_render_info(rid, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_OBJECTS_IN_FRAME)
			var prim := RenderingServer.viewport_get_render_info(rid, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
			var dc := RenderingServer.viewport_get_render_info(rid, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
			var sh := RenderingServer.viewport_get_render_info(rid, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
			var owner := vp.get_parent()
			var who := String(owner.name) if owner != null else "-"
			var anc := owner
			while anc != null and not (anc is WhiteSky) and not (anc is World) and anc != get_tree().root:
				anc = anc.get_parent()
			if anc != null and anc != get_tree().root:
				who = anc.get_class() + "/" + String(anc.name) + "/" + who
			parts.append("%s[%s %dx%d d3=%s] obj=%d prim=%dk dc=%d shadow_prim=%dk" % [
				who if vp is SubViewport else "ROOT", upd, vp.size.x, vp.size.y, not vp.disable_3d,
				obj, prim / 1000, dc, sh / 1000])
		return " | ".join(PackedStringArray(parts))

	func _process(delta: float) -> void:
		_t += delta
		var now := Time.get_ticks_usec()
		_frames.append(float(now - _last_us) / 1000.0)
		_last_us = now
		var root := get_tree().root
		for n in root.find_children("*", "NoticeScreen", true, false):
			(n as NoticeScreen)._finish()
		for n in root.find_children("*", "OpeningMovie", true, false):
			(n as OpeningMovie)._finish()
		var title := root.find_children("*", "TitleScreen", true, false)
		var main := get_tree().current_scene
		if not title.is_empty() and _title_t < 0.0:
			_title_t = _t
			print("[%.1f] title up" % _t)
		var making: bool = main.get("_making") if main != null and main.get("_making") != null else false
		if _title_t >= 0.0 and _made_t < 0.0 and not making and main.get("_prepared") != null and (main.get("_prepared") as World).prepared:
			_made_t = _t
			print("[%.1f] New Game's Ashford and the White Sky made under the title" % _t)
		if press and not title.is_empty() and not _pressed and _made_t >= 0.0 and _t - _made_t > 3.0:
			_pressed = true
			print("[%.1f] New Game pressed" % _t)
			main.call("_on_new_game")
		var snows := root.find_children("*", "WhiteSky", true, false)
		if _pressed and _snow_t < 0.0 and not snows.is_empty() and not (snows[0] as WhiteSky).held:
			_snow_t = _t
			print("[%.1f] the snow let go" % _t)
		if _t >= _next_log:
			_next_log = _t + 0.5
			var worst := 0.0
			var sum := 0.0
			for f in _frames:
				worst = maxf(worst, f)
				sum += f
			var avg := sum / maxf(1.0, float(_frames.size()))
			_frames.clear()
			var where := "title" if not _pressed else ("snow" if _snow_t >= 0.0 else "waiting")
			var held := ""
			for n in snows:
				held += " sky(held=%s made=%s)" % [(n as WhiteSky).held, (n as WhiteSky).made]
			# (anything still drawn whole: Gfx.draw_all's margin left on it)
			var whole := 0
			var geo := 0
			for g in root.find_children("*", "GeometryInstance3D", true, false):
				geo += 1
				if (g as GeometryInstance3D).extra_cull_margin >= 16000.0:
					whole += 1
			held += " geo=%d whole=%d" % [geo, whole]
			print("[%.1f] %s making=%s%s avg=%.0fms worst=%.0fms :: %s" % [_t, where, making, held, avg, worst, _census()])
		if _snow_t >= 0.0:
			var since := _t - _snow_t
			if since > 6.0 and since < 14.0 and not _walking:
				_walking = true
				_key(KEY_W, true)
			elif since >= 14.0 and _walking:
				_walking = false
				_key(KEY_W, false)
			if since > secs:
				print("PROBE: done")
				get_tree().quit(0)
		if not press and _made_t >= 0.0 and _t - _made_t > secs:
			print("PROBE: done (title only)")
			get_tree().quit(0)
		if _t > 900.0:
			print("PROBE: timed out")
			get_tree().quit(1)

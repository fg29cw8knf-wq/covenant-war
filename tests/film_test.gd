extends Node
## Plays the Prologue's film (or part of it) by itself, tapping through every
## line and choice, and saves a screenshot every so often. Duels are played
## out by the computer on both sides.
##
##   godot --headless --fixed-fps 10 res://tests/film_test.tscn -- <out_dir> <part> [every_n_frames]
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 960x540 \
##       --fixed-fps 4 res://tests/film_test.tscn -- <out_dir> <part> 8
##
## part: corin (Corin to midnight, with Bram's deck), midnight, dawn, taproom,
## burning, cellar (Ashford), or river, camp, morning, road, ridge (the
## Thornwood). Add "only" after the part to stop at the end of that part,
## "read=<frames>" to leave each dialogue-box line up that long (as a player
## reading it would) instead of tapping on at once, "choice=<n>" to answer
## every choice with its nth answer (from 0), "box=<n>" for which of Bram's
## four boxes to choose at the campfire, and flag=<name> to set a story flag
## first (flag=tam_told, flag=want_solhaven). "qa" watches the film for
## glitches as it plays (QAMonitor: jumps, slides, pops after cuts, two lines
## at once, music, hitches); "body" that and the body check (tests/body_check.gd:
## twisted joints, skin out of shape, hands and bodies through things and
## people, things left hanging; stills in <out_dir>/body); "look=<b|c|d>"
## plays the player as that look; "notap" leaves each subtitle up for its reading time,
## as they do for a player who just watches; "frames=a-b" (or
## "frames_list=a-b,c-d") keeps the every-n stills to those frames, for a
## close look at a moment the watch pointed at. "ui=1.3" plays it at the
## biggest Text and buttons size. "scale3d=0.5" draws the 3D at half size,
## for a quicker reference video recorded with Movie Maker; "stop=<frames>"
## ends the recording after that many frames. "storyboard" makes the stills
## clean (no subtitles, bars, buttons or dialogue box: the picture only, for
## Gary to make the film from), takes none at each line, and writes
## storyboard.txt beside them: each still's time and the line being said.
## "to_heave" stops a midnight run where the cart heave begins (the end of the
## Midnight film itself).

var out_dir := "user://"
var every := 0
var world: World
var _frame := 0
var _shots := 0
var _wait := 0
var _only := false
var _part := ""
var _keys := false       # draw only the frames that are kept (fast)
var _was_waiting := false
var _shooting := false
var _board := false      # "storyboard": clean stills and their lines
var _time := 0.0         # game seconds since the run began
var _line_frames := 0
var _start_part := ""
var _ending := false
var _read := 3
var _choice := 0
var _box := 1
const DrawHold = preload("res://tests/draw_hold.gd")
var _qa = null   # QA monitor (tests/qa_monitor.gd)
var _notap := false
var _line_secs := 0.0   # how long the subtitle now up has been up (game time)
var _stop := 0   # stop=<frames>: quit after that many frames (a recording of part of a part)
var _from := -1
var _to := -1
var _windows: Array = []


func _ready() -> void:
	# the pack pauses the game while it's open (23 October): a driver that
	# goes through it must keep running under the pause (its _process
	# stopped with the tree and the run sat paused for good)
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if args.size() > 0 else "user://"
	_part = args[1] if args.size() > 1 else "midnight"
	every = int(args[2]) if args.size() > 2 else 0
	_only = "only" in args
	_keys = "keys" in args
	_notap = "notap" in args
	# (3 December) "skipall": a player who has finished the Prologue once and
	# holds Skip on every cutscene it's offered on (scripts/world/cine_skip.gd);
	# the run should end where a watched one does, with the same flags
	_skipall = "skipall" in args
	Game.settings["prologue_finished"] = _skipall
	_board = "storyboard" in args
	for a in args:
		if String(a).begins_with("stop="):
			_stop = int(String(a).substr(5))
	for a in args:
		if String(a).begins_with("read="):
			_read = int(String(a).substr(5))
		elif String(a).begins_with("choice="):
			_choice = int(String(a).substr(7))
		elif String(a).begins_with("box="):
			_box = int(String(a).substr(4))
		elif String(a).begins_with("frames="):
			# frames=a-b: the stills every_n_frames only between those frames
			# (a close look at a moment the QA watch pointed at)
			var ab := String(a).substr(7).split("-")
			_from = int(ab[0])
			_to = int(ab[1]) if ab.size() > 1 else _from + 60
		elif String(a).begins_with("look="):
			DollArt.test_look = String(a).substr(5)   # the player as look B, C or D
		elif String(a).begins_with("frames_list="):
			for s in String(a).substr(12).split(","):
				var ab2 := s.split("-")
				_windows.append([int(ab2[0]), int(ab2[1]) if ab2.size() > 1 else int(ab2[0]) + 30])
	if _keys:
		DrawHold.start_keys()
	Game.new_game("Sprout", "")
	for f in ["arrived_ashford", "ash_started", "ash_tam", "ash_tilly", "ash_nell", "ash_ready"]:
		Game.set_flag(f)
	var thorn := _part in ["river", "camp", "shelter", "morning", "road", "ridge"]
	if _part != "corin":
		for f in ["first_deck", "ash_lantern_duel", "ash_won_lantern", "has_lantern_moth", "moth_given"]:
			Game.set_flag(f)
	if _part in ["awakening", "dawn", "that_day", "reckoning", "look_back", "taproom", "burning", "cellar"] or thorn:
		Game.set_flag("ash_marked")
		Game.set_flag("pro_part", _part if not thorn else "look_back")
	if _part in ["midnight", "awakening", "dawn", "that_day", "reckoning", "look_back"]:
		Game.set_flag("ash_evening")
		Game.player_name = "Rowan"
	if thorn:
		if _part in ["river", "camp", "shelter"]:
			Game.player_name = "Ash"   # Bram's decks are opened at the campfire
		else:
			Game.new_game("Ash", "tidegrove", true)
			for f in ["bram_deck", "hob_gift"]:
				Game.set_flag(f)
		for f in ["ash_marked", "pro_tunnel_done", "arrived_thornwood", "arrived_thornwood_film"]:
			Game.set_flag(f)
		Game.set_flag("thorn_part", _part)
	for a in args:
		if String(a).begins_with("flag="):
			Game.set_flag(String(a).substr(5))
		elif String(a).begins_with("ui="):
			Game.settings["ui_scale"] = float(String(a).substr(3))   # Options > Text and buttons size
		elif String(a).begins_with("scale3d="):
			# the 3D drawn smaller and scaled up, for a quicker reference
			# video recorded with Movie Maker: scale3d=0.5
			get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
			get_viewport().scaling_3d_scale = float(String(a).substr(8))
	Sfx.listen = true   # (26 November: the props' and doors' sounds played are listed at the end)
	world = World.new().setup("thornwood" if thorn else "ashford", "river" if thorn else "green")
	world.story_next.connect(func(what: String) -> void:
		print("FILM: story_next ", what, " after ", _frame, " frames, flags thorn_part=", Game.flag("thorn_part"), " pro_part=", Game.flag("pro_part"), " deck=", Game.unlocked("deck"), " codex=", Game.unlocked("codex"), " collection=", Game.v2.get("collection", {}), " lessons=", Game.lessons().size())
		await _shot("end")
		_say_heard()
		print("FILM: done")
		if _qa != null:
			print(_qa.summary())
		if _skipall:
			# (the setting's saved when a film's marked seen: put it back, so the
			# runs after this one aren't a finished player's)
			print("FILM: skipped %d times" % _skips)
			Game.settings["prologue_finished"] = false
			Game.save_settings()
		get_tree().quit())
	add_child(world)
	if "qa" in args or "body" in args:
		_qa = preload("res://tests/qa_monitor.gd").watch(world)
	await _frames(20)
	if _part == "corin":
		var c = world._npc_by_id("corin")
		world.player.global_position = c.body.global_position + Vector3(1.4, 0, 1.4)
		await _frames(4)
		world._talk(c)
	# midnight and the later parts start by themselves: World resumes a
	# Prologue film part-way on arrival
	_start_part = str(Game.flag("pro_part")) + str(Game.flag("thorn_part"))
	print("FILM: started ", _part)


func _use_later(u) -> void:
	for i in 8:
		await get_tree().process_frame
	# (17 December: a thing the player walks up to first, the Thornwood's
	# hound prints: walked there, as a tap on it would)
	if is_instance_valid(u) and u.reach > 0.0:
		for i in 600:
			if not is_instance_valid(u) or u._done or u.near():
				break
			world._move_target = u._where()
			await get_tree().process_frame
	if is_instance_valid(u) and not u._done:
		# E does it (headless, the card may sit off the screen for a tap)
		var down := InputEventAction.new()
		down.action = "interact"
		down.pressed = true
		Input.parse_input_event(down)
		await get_tree().process_frame
		var up := InputEventAction.new()
		up.action = "interact"
		up.pressed = false
		Input.parse_input_event(up)


var _skipall := false
var _skips := 0

func _process(_d: float) -> void:
	_frame += 1
	_time += _d
	if _skipall and world != null and is_instance_valid(world):
		var cs = world.get_node_or_null("CineSkip")
		if cs != null and cs._btn.visible:
			_skips += 1
			print("FILM: Skip held at frame %d (%d)" % [_frame, _skips])
			cs._hs.done.emit()
	if _stop > 0 and _frame >= _stop:
		print("FILM: stopped at frame ", _frame)
		get_tree().quit()
		return
	if world == null:
		return
	# tap through the world's dialogue box
	if world.hud != null and world.hud.dialogue._waiting:
		if _wait == 0 and "trace" in OS.get_cmdline_user_args():
			_trace()
		_wait += 1
		if _wait > _read:
			_wait = 0
			world.hud.dialogue._advance.emit()
	if world.hud != null and world.hud.dialogue._choices.visible:
		world.hud.dialogue._chosen.emit(0)
	# things to tap on in the world on the way (Tilly's moth to wake, the
	# last lantern's hook), as ashford_test taps them
	for u in world.get_children():
		if u is AshfordP1.Use and not u.has_meta("film_tapped") and not u._done:
			u.set_meta("film_tapped", true)
			_use_later(u)
	# and the film's subtitles, choices, name and deck
	if world.has_meta("cine_overlay"):
		var ov: CineOverlay = world.get_meta("cine_overlay")
		# lines are tapped on by game time (frames), so a slow render still
		# sees each one on screen
		if ov._waiting:
			_line_frames += 1
			_line_secs += _d
			if _notap:
				# as a player who just watches reads it: up for its reading
				# time (game time, so a slow recording still keeps it)
				var plain := ov._line.get_parsed_text()
				if _line_secs > CineOverlay.READ_BASE + plain.length() * CineOverlay.READ_PER_CHAR:
					_line_frames = 0
					_line_secs = 0.0
					ov._next.emit()
			elif _line_frames > 12:
				_line_frames = 0
				ov._next.emit()
		else:
			_line_frames = 0
			_line_secs = 0.0
		if ov._choices.visible and ov._choices.get_child_count() > 0:
			ov._chosen.emit(mini(_choice, ov._choices.get_child_count() - 1))
		for b in ov.find_children("*", "Button", true, false):
			var bt := b as Button
			if bt.is_visible_in_tree() and (bt.text == "That's me" or bt.text.begins_with("Choose ")):
				bt.pressed.emit()
				break
		if ov._chart != null:
			ov._chart.call("tap")
	# the cart off Corin (v7): heave, heave, then pull in the gold
	for q in get_tree().root.find_children("*", "CartHeave", true, false):
		var qh := q as CartHeave
		if not qh.has_meta("film_seen"):
			qh.set_meta("film_seen", true)
			print("FILM: the cart heave at frame ", _frame)
			if "to_heave" in OS.get_cmdline_user_args() and not _ending:
				# the Midnight film alone: it ends where the heave (played,
				# not filmed) begins
				_ending = true
				print("FILM: midnight film over at the heave, frame ", _frame)
				get_tree().quit()
				return
		if qh.phase == "heave" and _frame % 2 == 0:
			qh.heave()
		elif qh.phase == "pull":
			var g := qh.gold()
			if qh.marker > g.x + 0.03 and qh.marker < g.y - 0.03:
				qh.pull()
	# walked parts (the tunnel): a tap on the way on now and then
	if world.hud != null and String(Game.flag("objective", "")) == "Follow Bram through the tunnel." and _frame % 6 == 0 and world.has_meta("village"):
		var tv = world.get_meta("village")
		if tv.has_meta("tunnel"):
			var tend: Vector3 = tv.get_meta("tunnel").end
			if not world.cam.is_position_behind(tend):
				world.hud.tapped.emit(world.cam.unproject_position(tend))
	# Bram's four boxes at the campfire: tap one, then the same one again
	if world.has_meta("deck_boxes"):
		var picker = world.get_meta("deck_boxes")
		if is_instance_valid(picker) and picker.listening:
			_box_frames += 1
			if _box_frames > 10:
				_box_frames = 0
				var bi := clampi(_box, 0, picker.boxes.size() - 1)
				# where a tap on that box's place on screen lands
				var at: Vector2 = picker.cam.unproject_position((picker.boxes[bi] as Node3D).global_position)
				print("FILM: deck box %d is at %s on screen; a tap there picks box %d" % [bi, at, picker.box_at(at)])
				picker.tap(bi)
	# Bram's tour of the pack: tap on, or do what he asks
	for t in get_tree().root.find_children("*", "PackTour", true, false):
		_drive_tour(t as PackTour)
	for r in get_tree().root.find_children("*", "DeckReveal", true, false):
		if (r as DeckReveal)._ready_to_close:
			(r as DeckReveal)._close()
	for lv in get_tree().root.find_children("*", "LetterView", true, false):
		if not (lv as LetterView)._done and (lv as LetterView)._t > (lv as LetterView)._ready_at + 0.5:
			print("FILM: a page read: ", (lv as LetterView).body.split("\n")[0])
			(lv as LetterView)._close()
	if _keys and world.has_meta("cine_overlay"):
		var ov2: CineOverlay = world.get_meta("cine_overlay")
		if ov2._waiting and _line_frames == 4 and not _board:
			_shot("line_%04d" % _frame)
		_was_waiting = ov2._waiting
	if _board:
		_log_events()
	if every > 0 and _frame % every == 0 and _in_window():
		_shot("%07.3f" % _time if _board else "f%04d" % _frame)
	# "only": stop when the film moves on to its next part
	if _only and _start_part != "" and not _ending and _frame > 30:
		var now := str(Game.flag("pro_part")) + str(Game.flag("thorn_part"))
		if now != _start_part:
			_ending = true
			_say_heard()
			print("FILM: part over after ", _frame, " frames (", now, ")")
			# (26 December: Dask stakes Krell's paper, and none of his cards
			# change hands, whichever answer he's given)
			if _part == "road":
				var extra := []
				for id in DuelCards.card_list("dask_hounds"):
					if int(Game.v2.collection.get(id, 0)) > DuelCards.card_list("tidegrove").count(id) and not id in extra:
						extra.append(id)
				print("FILM: Dask's cards in the player's collection that Bram's deck didn't bring: %s (%s); kept his hound: %s, sent home: %s" % [
					str(extra), "OK" if extra.size() <= 1 else "FAILED", str(Game.flag("dask_kept_hound")), str(Game.flag("dask_sent_home"))])
			# (2 December, Gary's "3 yes": Morrowen's answer to Krell over Tam,
			# AshfordNight._tam_paid)
			if _start_part.begins_with("reckoning"):
				print("FILM: Morrowen's \"%s\" said over Tam: %s" % [String(WhiteSky.DEBT_INTEREST.say), str(AshfordNight.interest_said)])
				print("FILM: the shot over Tam from %s, the nearest anyone stood to its line %.2f m" % [str(AshfordNight.interest_cam), AshfordNight.interest_gap])
			await _shot("end")
			get_tree().quit()


## "storyboard": a log beside the stills (events.txt) of what happens
## between them, by game time: each camera cut, each line as it comes up
## (who and what), and each choice offered, for writing the shot scripts.
var _ev_cam := Transform3D()
var _ev_have_cam := false
var _ev_moved := 0.0
var _ev_turned := 0.0
var _ev_line := ""
var _ev_choice := false


func _log_events() -> void:
	var ev: Array = []
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		var t := cam.global_transform
		if _ev_have_cam:
			var moved := t.origin.distance_to(_ev_cam.origin)
			var turned := rad_to_deg(acos(clampf(t.basis.z.normalized().dot(_ev_cam.basis.z.normalized()), -1.0, 1.0)))
			# a jump, against how the camera was moving the frame before (a
			# drift or a follow moves about as much every frame; a close-up
			# cut to another close-up can jump less than a metre)
			if moved > maxf(0.3, _ev_moved * 4.0) or turned > maxf(8.0, _ev_turned * 4.0):
				ev.append("CUT\tmoved %.1f m, turned %.0f deg" % [moved, turned])
			_ev_moved = moved
			_ev_turned = turned
		_ev_cam = t
		_ev_have_cam = true
	# (a still being taken hides the words for a moment: not a line ending)
	if world != null and world.has_meta("cine_overlay") and not _shooting:
		var ov: CineOverlay = world.get_meta("cine_overlay")
		var line := ""
		if ov._line.is_visible_in_tree() and ov._line.modulate.a > 0.01:
			line = ov._line.get_parsed_text().strip_edges()
			if line != "" and ov._who.is_visible_in_tree() and ov._who.text.strip_edges() != "":
				line = ov._who.text.strip_edges().capitalize() + ": " + line
		if line != _ev_line:
			if line != "":
				ev.append("LINE\t" + line.replace("\n", " "))
			else:
				ev.append("LINE OFF")
			_ev_line = line
		var ch: bool = ov._choices.visible and ov._choices.get_child_count() > 0
		if ch and not _ev_choice:
			var opts: Array = []
			for b in ov._choices.find_children("*", "Button", true, false):
				opts.append((b as Button).text)
			ev.append("CHOICE\t" + " | ".join(opts))
		_ev_choice = ch
	if ev.is_empty():
		return
	var path := out_dir.path_join("events.txt")
	var f := FileAccess.open(path, FileAccess.READ_WRITE if FileAccess.file_exists(path) else FileAccess.WRITE)
	if f != null:
		f.seek_end()
		for e in ev:
			f.store_line("%.3f\t%d\t%s" % [_time, _frame, e])
		f.close()


func _in_window() -> bool:
	if _from < 0 and _windows.is_empty():
		return true
	if _from >= 0 and _frame >= _from and _frame <= _to:
		return true
	for wnd in _windows:
		if _frame >= int(wnd[0]) and _frame <= int(wnd[1]):
			return true
	return false


## "trace": each dialogue-box line as it comes up, with where Bram is.
var _last_line := ""


func _trace() -> void:
	var t: String = world.hud.dialogue._text.get_parsed_text()
	if t == _last_line:
		return
	_last_line = t
	var b = world._npc_by_id("bram")
	var bp: Vector3 = b.body.global_position if b != null else Vector3.ZERO
	var to := ""
	if world.has_meta("bram_stop"):
		to = " %.1fm from his mark" % Vector2(bp.x, bp.z).distance_to(Vector2(world.get_meta("bram_stop").x, world.get_meta("bram_stop").z))
	print("LINE frame %4d  Bram at (%.1f, %.1f)%s  | %s" % [_frame, bp.x, bp.z, to, t.left(60)])


func _shot(label: String) -> void:
	if DisplayServer.get_name() == "headless" or _shooting:
		return
	_shooting = true
	var hidden: Array = []
	var said := ""
	if _board:
		# the picture only: the film's words, bars and buttons, and the
		# game's own dialogue box and buttons, off for the still (the fade
		# to black stays: it's part of the picture)
		if world != null and world.has_meta("cine_overlay"):
			var ov: CineOverlay = world.get_meta("cine_overlay")
			if ov._line.is_visible_in_tree() and ov._line.get_parsed_text().strip_edges() != "":
				said = ov._line.get_parsed_text().strip_edges()
				if ov._who.is_visible_in_tree() and ov._who.text.strip_edges() != "":
					said = ov._who.text.strip_edges().capitalize() + ": " + said
			elif ov._cap.is_visible_in_tree() and ov._cap.text.strip_edges() != "":
				said = "(caption) " + ov._cap.text.strip_edges()
			for c in [ov._who, ov._line, ov._cap, ov._cap_sub, ov._choices, ov._hint, ov._top, ov._bot]:
				if c != null and (c as CanvasItem).visible:
					hidden.append(c)
		if world != null and world.hud != null:
			if said == "" and world.hud.dialogue.visible:
				said = world.hud.dialogue._text.get_parsed_text().strip_edges()
			if world.hud.visible:
				hidden.append(world.hud)
		# and the game's own panels over the picture (the cart heave's)
		for q in get_tree().root.find_children("*", "CartHeave", true, false):
			if (q as CanvasItem).visible:
				hidden.append(q)
		for h in hidden:
			h.visible = false
	if _keys:
		DrawHold.hold()
		await get_tree().process_frame
		await get_tree().process_frame
	if _board and world != null and world.has_meta("cine_overlay"):
		# a line that came up while we waited has shown its name and words
		# again (say() sets them visible): off again, for the frame we keep
		var ov3: CineOverlay = world.get_meta("cine_overlay")
		for c in [ov3._who, ov3._line, ov3._cap, ov3._cap_sub, ov3._choices, ov3._hint, ov3._top, ov3._bot]:
			if c != null and (c as CanvasItem).visible:
				(c as CanvasItem).visible = false
				if not hidden.has(c):
					hidden.append(c)
	await RenderingServer.frame_post_draw
	if _keys:
		DrawHold.release()
	_shooting = false
	_shots += 1
	get_viewport().get_texture().get_image().save_png(out_dir.path_join("%03d_%s.png" % [_shots, label]))
	for h in hidden:
		if is_instance_valid(h):
			h.visible = true
	if _board:
		var f := FileAccess.open(out_dir.path_join("storyboard.txt"), FileAccess.READ_WRITE if FileAccess.file_exists(out_dir.path_join("storyboard.txt")) else FileAccess.WRITE)
		if f != null:
			f.seek_end()
			f.store_line("%03d\t%s\t%s" % [_shots, label, said.replace("\n", " ")])
			f.close()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


var _tour_frames := 0
var _box_frames := 0


func _drive_tour(t: PackTour) -> void:
	if not t.running:
		return
	_tour_frames += 1
	if _tour_frames < 8:
		return
	_tour_frames = 0
	var menu := t.menu
	if t.blocking:
		t._tapped.emit()
		return
	var d := t.waiting_for()
	match d:
		"menu":
			world.hud.open_menu()
		"resume":
			menu.request_close()
		"close":
			menu.close_card()
		"card":
			menu._open_card(String(Game.v2.deck[0]))
		_:
			if d.begins_with("tab:"):
				menu.show_tab(d.substr(4))
			elif d.begins_with("card:"):
				menu._open_card(d.substr(5))


## The props' and doors' sounds played in this run, in order, each once
## (Sfx.listen): "FILM: heard chest_open, chest_stop, ...". Footsteps, cards,
## voices and the interface aren't listed.
func _say_heard() -> void:
	var names: Array = []
	for h in Sfx.heard:
		var n := String(h[1])
		if n.begins_with("step_") or n.begins_with("ui_") or n.begins_with("cry_") or n.begins_with("card_"):
			continue
		if not names.has(n):
			names.append(n)
	print("FILM: heard ", ", ".join(names))

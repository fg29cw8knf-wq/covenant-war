extends Node
## Stills of Corin putting the hero's collar straight on the mill-race wall
## (27 December, Gary's yes: AshfordDay.corin_collar, corin_collar_off): the
## evening's own film on the mill-race wall, his collar done up, drawn from
## the hand coming over to the two of them sat apart again, one picture every
## `every` s; how near Corin's fingers come to the collar, and that his hand's
## back on the wall after. `button`: the button given instead, up to it.
## `going`: only his arm on its way there and on its way back, for every=0.1;
## `joints`: nothing drawn (so --headless), but both arms of both of them read
## every `every` s from his first line to his hand back on the wall, and how far each is
## past what a person's arm does (tests/arm_limits.gd);
## `film`, with --write-movie <file.avi>: the button and the moment moving, with
## the music (the frames each is at are printed).
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 960x540 --fixed-fps 20 \
##       res://tests/corin_collar_peek.tscn -- <out_dir> [every=0.3] [button|going|joints|film]

var out := "/tmp/corin_collar"
var every := 0.3
var button := false
var film := false
var going := false
var joints := false
var world: World
const LIMITS := preload("res://tests/arm_limits.gd")


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	for a in args.slice(1):
		if String(a).begins_with("every="):
			every = float(String(a).substr(6))
		button = button or String(a) == "button"
		film = film or String(a) == "film"
		going = going or String(a) == "going"
		joints = joints or String(a) == "joints"
	DirAccess.make_dir_recursive_absolute(out)
	Game.new_game("Sprout", "")
	Game.settings["first_steps"] = 2   # (long past being told how to walk)
	# (arrived_ashford: past the opening, which would run behind this and put his collar back)
	for f in ["arrived_ashford", "ash_started", "p1_crate_down", "corin_met", "first_deck", "ash_won_lantern", "ash_tam", "ash_tilly", "ash_nell", "ash_evening", "tilly_thanks", "collar_done", "collar_up"]:
		Game.set_flag(f)
	Game.set_flag("p1_stage", "done")
	Sfx.listen = true
	world = World.new().setup("ashford", "green")
	add_child(world)
	await _wait(4.0)
	# (the evening's own film, its words, its camera and its box, as he plays
	# it: staged apart, without the film's cuts from face to face and with the
	# hero sat a hand's breadth out, this looked right when the game didn't)
	for i in 10:
		await get_tree().process_frame
	AshfordDay.to_mill(world)
	if joints:
		await _joints()
		get_tree().quit()
		return
	var n := 0
	var t := 0.0
	var before := false
	RenderingServer.render_loop_enabled = false
	while t < 240.0:
		await get_tree().process_frame
		var dt := get_process_delta_time()
		t += dt
		_answer(dt)
		var on := world.has_meta("corin_collar_hand")
		if button:   # (from "Wait", till his hand comes over)
			if on:
				break
			on = before or world.hud.dialogue._text.text.begins_with("Wait")
		if film:
			# (the button given, and then from "Hold still" to the end of what he
			# says after; what's between isn't drawn, and is cut out)
			if not before:
				var giving := world.has_node("ButtonGive")
				if giving != _giving:
					_giving = giving
					RenderingServer.render_loop_enabled = giving
					print("CORIN COLLAR PEEK: the button %s frame %d" % ["from" if giving else "to", Engine.get_process_frames()])
			if not before and world.hud.dialogue._text.text.begins_with("Hold still"):
				before = true
				RenderingServer.render_loop_enabled = true
				print("CORIN COLLAR PEEK: the film from frame %d" % Engine.get_process_frames())
			if before and AshfordDay.collar_set > 0 and not on:
				_after += dt
				if _after > 11.0:
					break
			continue
		if on or (before and _after < 4.0):
			before = true
			if not on:
				_after += dt
			# (`going`: only his arm on its way there, and on its way back)
			if going and on and AshfordDay.collar_set > 0:
				continue
			if going and _after > 1.6:
				break
			_since += dt
			if _since >= every:
				_since = 0.0
				n += 1
				await _still("set_%02d" % n)
				RenderingServer.render_loop_enabled = false
		elif before:
			break
	RenderingServer.render_loop_enabled = true
	var cb := Cine.body(world, "corin")
	var corin := Cine.fig(world, "corin") as Figure3D
	var heard := []
	for h in Sfx.heard:
		if String(h[1]).begins_with("cloth"):
			heard.append(h[1])
	print("CORIN COLLAR PEEK: %d stills in %s; set straight %d, his fingers %.1f cm from the collar's point; the hero's collar %.2f across; heard %s; his left palm back %.2f m up" % [
		n, out, AshfordDay.collar_set, AshfordDay.collar_gap * 100.0, CollarUp.amount(world.player_doll as Figure3D), heard, corin.palm_frame("left").origin.y - cb.global_position.y])
	get_tree().quit()


## Both arms of both of them, as drawn, through the button and the collar.
func _joints() -> void:
	var who := {"corin": Cine.fig(world, "corin") as Figure3D, "player": world.player_doll as Figure3D}
	var now := {}
	var was := {}      # (where each wrist was drawn last, in the world)
	var fast := {}     # (the furthest each has gone in a frame, and when)
	var clock := [0.0]
	for nm: String in who:
		var fig: Figure3D = who[nm]
		fig._skel.skeleton_updated.connect(func() -> void:
			for side in ["left", "right"]:
				var k: String = nm + " " + String(side)
				now[k] = LIMITS.measure(fig, side)
				var at: Vector3 = fig._skel.global_transform * fig._skel.get_bone_global_pose(fig._skel.find_bone(String(side).capitalize() + "Hand")).origin
				var by := at.distance_to(was.get(k, at))
				was[k] = at
				if float(clock[0]) > 0.0 and by > float(fast.get(k, [0.0])[0]):
					fast[k] = [by, float(clock[0])])
	var worst := {}
	var t := 0.0
	var on := false
	var since := 0.0
	var line := ""
	while t < 240.0:
		await get_tree().process_frame
		var dt := get_process_delta_time()
		_answer(dt)
		var words: String = world.hud.dialogue._text.text
		if not on:
			t += dt
			if t > 0.5 and words != "" and AshfordDay._corin_on_wall(world):
				on = true
				t = 0.0
			continue
		t += dt
		clock[0] = t
		since += dt
		var holding := world.has_meta("corin_collar_hand")
		if AshfordDay.collar_set > 0 and not holding:
			_after += dt
			if _after > 4.0:
				break
		for k: String in now:
			var o: Array = LIMITS.over(now[k])
			if float(o[0]) > float(worst.get(k, [0.0, "", 0.0])[0]):
				worst[k] = [o[0], o[1], t, now[k]]
		if since >= every:
			since = 0.0
			var said := words.left(28)
			print("%5.1f %s%s" % [t, "hand on collar " if holding else "", said if said != line else ""])
			line = said
			for k: String in now:
				print("      %-13s %s" % [k, LIMITS.text(now[k])])
	for k: String in fast:
		print("  %-13s its quickest: %.1f cm in a frame (%.1f m/s) at %.1f s" % [k, fast[k][0] * 100.0, fast[k][0] / get_process_delta_time(), fast[k][1]])
	print("ARM LIMITS: worst")
	for k: String in now:
		var o: Array = worst.get(k, [0.0, "", 0.0, now[k]])
		print("  %-13s %s at %.1f s   %s" % [k, "within a person's" if float(o[0]) < 0.5 else "%d degrees past (%s)" % [roundi(o[0]), o[1]], o[2], LIMITS.text(o[3])])


var _giving := false
var _since := 0.0
var _after := 0.0
var _held := 0.0


## The words moved on: a line HOLD s after it's up, and the wall's questions left
## alone ("I should find Bram.").
const HOLD := 1.6
func _answer(dt: float) -> void:
	var dlg := world.hud.dialogue
	if dlg._choices.visible:
		_held += dt
		if _held > (HOLD if not film or _after == 0.0 else 60.0):
			_held = 0.0
			dlg._chosen.emit(dlg._choices.get_child_count() - 1)
	elif dlg._waiting:
		if dlg._typing:
			dlg._tap()
		_held += dt
		if _held > ((HOLD + 1.2 if film else HOLD) if world.has_meta("corin_collar_hand") or (film and _since + _after > 0.0) or (film and dlg._text.text.begins_with("It's got five")) or (film and dlg._text.text.begins_with("Hold still")) else 0.1):
			_held = 0.0
			print("  %s: %s" % [dlg._name.text, dlg._text.text.left(90)])
			dlg._advance.emit()
	else:
		_held = 0.0


## Game time gone by with nothing drawn (needs --fixed-fps); each still draws its own.
func _wait(secs: float) -> void:
	RenderingServer.render_loop_enabled = false
	await get_tree().create_timer(secs).timeout
	RenderingServer.render_loop_enabled = true


func _still(label: String) -> void:
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, label])

extends Node
## (28 November, Gary: "i want when you do a summon in the battle as well as
## playing the movie that the summoned deity actually does something") Each
## Summon's own blow on the field (SummonBlow), played through the duel's
## rules (DuelGame._summon_strike) with both rows full: stills through it, and
## checks that it was still standing on the field when each blow landed, that
## its blow came at every Totem it struck, and that it's gone afterwards, the
## bars down and the hint back.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --audio-driver Dummy --rendering-driver opengl3 \
##       --rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 30 --path . \
##       res://tests/summon_blow_shot.tscn -- <out_dir> [ids,comma,separated] [me|rival|both] [every_s] [from_s] [noshots] [shortclip] [cams] [ko]
## (hurry: each Summon played twice, tapped as it throws: the first time,
## never seen, the tap must do nothing; the second it must hurry it along,
## and leave the clock at normal speed after.)
## (ko: those it strikes have 5 Health left, so its blow knocks them out:
## checks time slowed as it landed. 29 November: also checks your hand of
## cards went down out of the way during the blow and came back.)
## (from_s: the stills start this far in, past its film; default 3)
## Prints PASS or FAIL lines, and "SUMMON <id> <side> <secs>" for each.

const ROW := ["ember_whelp", "tidecaller", "stonehide", "dreamwisp", "ashling", "veil_moth"]

var out := "user://"
var screen: DuelScreen
var problems: Array = []
var shots := true
var from := 3.0
var ko := false
var until := 999.0   # (until=<s>: no stills after this far in)
var sampling := false
var slowest := 1.0
var fastest := 1.0
var hurry := false
var hand_lowest := 0.0


func _process(_d: float) -> void:
	if not sampling or screen == null:
		return
	slowest = minf(slowest, Engine.time_scale)
	fastest = maxf(fastest, Engine.time_scale)
	for hv in screen.hand_views:
		hand_lowest = maxf(hand_lowest, hv.position.y)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0] if args.size() > 0 else "user://"
	var ids: Array = Array((args[1] if args.size() > 1 else "pyraxis,thalassa,somnara,grondmaw,orlanthe,dawnmane").split(","))
	var sides: Array = [0, 1]
	if args.size() > 2 and args[2] == "me":
		sides = [0]
	elif args.size() > 2 and args[2] == "rival":
		sides = [1]
	var every := float(args[3]) if args.size() > 3 else 0.35
	from = float(args[4]) if args.size() > 4 and args[4].is_valid_float() else 3.0
	shots = not args.has("noshots")
	ko = args.has("ko")
	hurry = args.has("hurry")
	for a in args:
		if a.begins_with("until="):
			until = float(a.trim_prefix("until="))
	if args.has("shortclip"):
		Game.settings[SummonVideo.SETTING] = "short"   # (Orlanthe's 10 s film decodes slowly here)
	get_window().size = Vector2i(1280, 720)
	get_tree().root.theme = UITheme.make()
	var p0 := Lore.new_profile("You", "pyrrhane", 4)
	var p1 := Lore.new_profile("Rival", "oriel", 4)
	screen = DuelScreen.new().configure({"decks": ["emberstorm", "veilwild"], "names": ["You", "Wren"],
		"profiles": [p0, p1], "ai": [false, false], "seed": 7, "speed": 1.0})
	add_child(screen)
	await get_tree().create_timer(7.0).timeout   # (the duel's opening banners)
	for d in screen.overlay.get_children():
		if d is DuelViews.Dialog:
			d.answered.emit(true)
	await get_tree().create_timer(0.5).timeout
	var row := _row_ids()
	for id in ids:
		for side in sides:
			_fill(row)
			await get_tree().create_timer(0.6).timeout
			if hurry:
				(Game.v2.get("summon_blow_seen", {}) as Dictionary).erase(String(id))
				await _one(String(id), int(side), every, true)
				_fill(row)
				await get_tree().create_timer(0.6).timeout
				await _one(String(id), int(side), every, true)
			else:
				await _one(String(id), int(side), every)
	if problems.is_empty():
		print("PASS summon blows: ", ids, " sides ", sides)
	else:
		for p in problems:
			print("FAIL ", p)
	get_tree().quit()


## Six Totems with models, for the two rows.
func _row_ids() -> Array:
	var got: Array = []
	for id in ROW:
		if DuelCards.CARDS.has(id) and DuelField3D.model_path(id) != "":
			got.append(id)
	for id in DuelCards.CARDS:
		if got.size() >= 6:
			break
		if DuelCards.CARDS[id].kind == "totem" and DuelField3D.model_path(id) != "" and not got.has(id) and int(DuelCards.CARDS[id].get("tier", 1)) <= 2:
			got.append(id)
	return got


func _fill(row: Array) -> void:
	for side in 2:
		(screen.game.players[side] as DuelPlayer).life = 405   # (what spills over never ends the duel between them)
	for k in 6:
		var side := 0 if k < 3 else 1
		var slot := k % 3
		var p: DuelPlayer = screen.game.players[side]
		var t := DuelTotem.new(DuelCard.new(900 + k, String(row[k % row.size()]), 0), side, slot, 1, p.attributes())
		t.bonus_hp = 400
		p.slots[slot] = t
		screen.views[side][slot].set_totem(t)


func _one(id: String, pi: int, every: float, tap := false) -> void:
	var game: DuelGame = screen.game
	var card := DuelCard.new(990, id, pi)
	var foes: Array = game.players[1 - pi].totems()
	var target = foes[1] if foes.size() > 1 else (foes[0] if not foes.is_empty() else null)
	var all: bool = String(card.def.move.get("target", "foe_totem")) == "all_foes"
	if ko:
		for f in (foes if all else [target]):
			(f as DuelTotem).damage += (f as DuelTotem).hp_left() - 5
	slowest = 1.0
	fastest = 1.0
	hand_lowest = 0.0
	sampling = true
	var seen_before := DuelScreen.blow_seen(id)
	var st := {"done": false, "hits": 0, "kept_at_hits": [], "reached": [], "t0": Time.get_ticks_msec()}
	var on_beat := func(method: String, a: Array) -> void:
		if OS.get_cmdline_user_args().has("beats"):
			print("BEAT %.2f %s" % [(Time.get_ticks_msec() - int(st.t0)) / 1000.0, method])
		if method == "fx_totem_hit":
			st.hits += 1
			(st.kept_at_hits as Array).append(screen.field.summon_kept())
		elif method == "fx_summon_reach":
			(st.reached as Array).append(a[2])
		elif method == "fx_summon_cast" and tap:
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = true
			ev.position = Vector2(640, 360)
			screen._input(ev)
	game.beat.connect(on_beat)
	var runner := func() -> void:
		await game._summon_strike(pi, card, target)
		st.done = true
	runner.call()
	var n := 0
	var side_tag := "me" if pi == 0 else "rival"
	var secs := 0.0
	while not st.done and secs < 40.0:
		await get_tree().create_timer(every).timeout
		secs += every
		if OS.get_cmdline_user_args().has("cams"):
			print("CAM %.1f %s -> %s fov %.1f kept %s" % [secs, screen.field.cam_pos, screen.field.cam_look, screen.field.cam_fov, screen.field.summon_kept()])
		if shots and secs >= from and secs <= until:
			await _shot("%s_%s_%02d" % [id, side_tag, n])
		n += 1
	game.beat.disconnect(on_beat)
	sampling = false
	if tap:
		if not seen_before and fastest > 1.01:
			problems.append("%s %s: a tap hurried it along the first time it was seen" % [id, side_tag])
		if seen_before and fastest < DuelScreen.SUMMON_HURRY - 0.01:
			problems.append("%s %s: a tap didn't hurry it along, seen before (fastest %.2f)" % [id, side_tag, fastest])
		if not DuelScreen.blow_seen(id):
			problems.append("%s %s: its blow wasn't marked seen" % [id, side_tag])
	if absf(Engine.time_scale - 1.0) > 0.01:
		problems.append("%s %s: the clock was left at %.2f" % [id, side_tag, Engine.time_scale])
	if ko and DuelField3D.has_summon_model(id) and slowest > DuelScreen.SUMMON_KO_SLOW + 0.05:
		problems.append("%s %s: time didn't slow as its blow knocked them out (slowest %.2f)" % [id, side_tag, slowest])
	# (4 December: only for a Summon with a blow of its own on the field, as
	# the screen puts the hand aside for its blow; Dawnmane has none yet)
	if pi == 0 and SummonBlow.has_blow(id) and screen.hand_views.size() > 0 and hand_lowest < DuelScreen.HAND_Y + DuelScreen.HAND_ASIDE * 0.8:
		problems.append("%s %s: your hand didn't go down out of the way (lowest %.0f)" % [id, side_tag, hand_lowest])
	print("SUMMON %s %s %.1f s (stills %d)" % [id, side_tag, secs, n])
	if not st.done:
		problems.append("%s %s: the Summon never finished" % [id, side_tag])
		return
	var want: Array = foes if all else [target]
	if (st.reached as Array).size() != want.size():
		problems.append("%s %s: its blow came at %d of the %d it struck" % [id, side_tag, (st.reached as Array).size(), want.size()])
	if DuelField3D.has_summon_model(id):
		var kept: Array = st.kept_at_hits
		if kept.is_empty() or kept.has(false):
			problems.append("%s %s: not standing on the field when its blow landed (%s)" % [id, side_tag, kept])
	await get_tree().create_timer(0.3).timeout
	if screen.field.summon_kept() or not screen.field.summon_now.is_empty():
		problems.append("%s %s: still on the field afterwards" % [id, side_tag])
	if not screen._summon_blow.is_empty():
		problems.append("%s %s: the screen still thinks its blow is on" % [id, side_tag])
	await get_tree().create_timer(0.6).timeout
	for hv in screen.hand_views:
		if hv.position.y > DuelScreen.HAND_Y + 120.0:
			problems.append("%s %s: your hand didn't come back up (a card at %.0f)" % [id, side_tag, hv.position.y])
			break
	if screen._letterbox != null and screen._letterbox.amount > 0.5:
		await get_tree().create_timer(0.6).timeout
		if screen._letterbox.amount > 0.5:
			problems.append("%s %s: the bars stayed up" % [id, side_tag])
	if shots:
		await _shot("%s_%s_zz_after" % [id, side_tag])


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/" + name + ".png")

extends Node
## Aiming a move on the duel screen (16 December, Gary: "Sometimes when you
## click on enemy to attack it goes back to chose move"). A set board on the
## 3D field: your Brookfin across from a tall enemy (an Infernal Warg), a
## second enemy beside it. Splash is chosen and then, with real clicks:
##
##   1. a click on the Warg's head, well above its plate, must make the
##      attack (it was a click on the bare board: nothing, or back to the
##      moves);
##   2. a click on an enemy the move can't be aimed at (Veiled) must say why
##      and leave the move still being aimed (it went back to the moves);
##   3. a click on the empty place across the Circle, the same;
##   4. a click on the bare board well away from everything still changes
##      your mind, as before.
##
##   godot --headless --fixed-fps 30 --path . res://tests/duel_aim_test.tscn [-- old]
##
## "old": as it was (DuelScreen.body_clicks false): 1 to 3 must fail.

var ds: DuelScreen
var _fails := 0


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		print("duel_aim_test: FAIL ", what)


func _frames(n: int) -> void:
	for k in n:
		await get_tree().process_frame


## A real click at a point of the duel's stage.
func _click_stage(p: Vector2) -> void:
	var at: Vector2 = ds.stage.get_global_transform_with_canvas() * p
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		e.global_position = at
		get_viewport().push_input(e, true)
		await _frames(2)


func _spec() -> Dictionary:
	var sp := DuelPuzzles.spec(1, "You")
	var pz: Dictionary = (sp.puzzle as Dictionary).duplicate(true)
	pz["life"] = [100, 300]
	pz["essence_max"] = [3, 0]
	pz["board"] = [[["brookfin"], null, null], [["cinderpup", "blazehound", "infernal_warg"], null, ["cinderpup"]]]
	pz["hand"] = [[], []]
	pz["deck"] = [["essence_flask", "essence_flask", "essence_flask"], ["essence_flask", "essence_flask", "essence_flask"]]
	pz["wards"] = [[], []]
	pz["turns"] = 9
	pz["synergy"] = []
	sp["puzzle"] = pz
	sp["field3d"] = true
	sp["speed"] = 8.0
	sp.erase("tutorial")
	return sp


func _start() -> void:
	if ds != null and is_instance_valid(ds):
		ds.queue_free()
		await _frames(3)
	ds = DuelScreen.new().configure(_spec())
	add_child(ds)
	for k in 900:
		await get_tree().process_frame
		if ds.banner_waiting:
			ds.tap_banner()
		if ds.tutor != null and ds.tutor.blocking:
			ds.tutor.tap()
		if ds.mode == "main" and ds.game != null and ds.game.current == ds.me and ds.field != null:
			break
	await _frames(20)


## Brookfin's Splash chosen: the move is being aimed.
func _aim() -> bool:
	var mine: DuelTotem = ds.game.players[ds.me].slots[0]
	if mine == null:
		return false
	ds._on_slot_tapped(ds.views[ds.me][0])
	await _frames(3)
	ds._choose_move(mine, 0)
	await _frames(6)
	return ds.pending == "move"


func _ready() -> void:
	DuelScreen.body_clicks = not OS.get_cmdline_user_args().has("old")
	get_window().size = Vector2i(1600, 900)
	get_tree().root.theme = UITheme.make()
	Game.new_game("Sprout", "")
	# ---- 1. a click on the tall enemy's head, above its plate
	await _start()
	_expect(ds.mode == "main", "the duel never came to your turn (mode %s)" % ds.mode)
	_expect(await _aim(), "Splash couldn't be chosen (pending '%s')" % ds.pending)
	var v = ds.views[ds.rival][0]
	var plate := Rect2(v.position, v.size)
	var foot: Vector2 = ds.field.foot_stage(ds.rival, 0)
	var top: Vector2 = ds.field.world_to_stage(ds.field.foot_world(ds.rival, 0) + Vector3(0, ds.field.slots[ds.rival][0].creature_h * 0.95, 0))
	var head := Vector2(top.x, top.y + 6.0)
	print("duel_aim_test: the Warg stands %.0f px tall on the stage; its plate reaches %.0f px above its feet; the click on its head is %.0f px above them" % [foot.y - top.y, foot.y - plate.position.y, foot.y - head.y])
	_expect(not plate.has_point(head), "the head is inside the plate: this click wouldn't be the bare board's")
	var turn0: int = ds.game.turn
	var life0: int = ds.game.players[ds.rival].slots[0].hp_left()
	await _click_stage(head)
	await _frames(10)
	var struck: bool = ds.mode != "main" or ds.pending == "" and (ds.game.players[ds.rival].slots[0] == null or ds.game.players[ds.rival].slots[0].hp_left() < life0 or ds.game.players[ds.me].slots[0].attacked)
	_expect(ds.pending != "move" and struck, "a click on the Warg's head didn't make the attack (pending '%s', mode %s, body taps %d)" % [ds.pending, ds.mode, ds.body_taps])
	# ---- 2. an enemy the move can't be aimed at
	await _start()
	var veiled: DuelTotem = ds.game.players[ds.rival].slots[2]
	veiled.add_boon("veiled", ds.game.turn)
	_expect(await _aim(), "Splash couldn't be chosen the second time")
	_expect(not ds.targets.has(veiled), "the Veiled Cinderpup can still be aimed at")
	var v2 = ds.views[ds.rival][2]
	await _click_stage(v2.position + v2.size * Vector2(0.5, 0.6))
	await _frames(6)
	_expect(ds.pending == "move" and ds.sel_move == 0, "a click on an enemy that can't be aimed at dropped the move (pending '%s')" % ds.pending)
	_expect(ds.miss_told >= 1 or not DuelScreen.body_clicks, "it wasn't told why")
	# ---- 3. the empty place across the Circle
	var v1 = ds.views[ds.rival][1]
	await _click_stage(v1.position + v1.size * Vector2(0.5, 0.6))
	await _frames(6)
	_expect(ds.pending == "move", "a click on the empty place across the Circle dropped the move (pending '%s')" % ds.pending)
	# ---- 4. the bare board, well clear of everything: a change of mind still
	if ds.pending == "move":
		var clear := Vector2.INF
		var cands: Array = []
		for yy in [220.0, 300.0, 380.0, 460.0, 540.0, 620.0]:
			for xx in [140.0, 300.0, 460.0, 1460.0, 1620.0, 1780.0]:
				cands.append(Vector2(xx, yy))
		for cand: Vector2 in cands:
			var ok := not (ds.detail.visible and Rect2(ds.detail.position, ds.detail.size).grow(20).has_point(cand))
			# (and nothing else of the screen's there to take the click)
			var at_vp: Vector2 = ds.stage.get_global_transform_with_canvas() * cand
			for c in ds.find_children("*", "Control", true, false):
				var cc := c as Control
				if cc != ds.stage and cc.is_visible_in_tree() and cc.mouse_filter == Control.MOUSE_FILTER_STOP and cc.get_global_rect().has_point(at_vp):
					ok = false
					break
			for side in 2:
				for vv in ds.views[side]:
					if Rect2(vv.position, vv.size).grow(60).has_point(cand) or vv.body_rect_3d.grow(60).has_point(cand):
						ok = false
			if ok:
				clear = cand
				break
		if clear != Vector2.INF:
			await _click_stage(clear)
			await _frames(6)
			_expect(ds.pending == "", "a click on the bare board, clear of everything, didn't change your mind (pending '%s')" % ds.pending)
		else:
			print("duel_aim_test: (no clear place found on the board to try a change of mind)")
	print("duel_aim_test: %s" % ("PASS" if _fails == 0 else "%d FAILED" % _fails))
	get_tree().quit(0 if _fails == 0 else 1)

extends Node
## (1 January 2027, the bot's new watch on forearms: "player's right forearm is
## 7.8 cm inside their own's Spine1" as he takes the deck from Bram.) The morning
## on the green from Corin's call, as it's played, and every third frame from
## Bram's box coming out until the deck's shown: how far his carrying forearm is
## inside his own body by the skin (tests/touch_check.gd), and his arm as a
## doctor would measure it (tests/arm_limits.gd).
##   godot --headless --fixed-fps 30 --path . res://tests/deck_take_peek.tscn -- [elbow=x,y,z] [way=x,z] [yaw=a,b] [quiet]
## `elbow`, `way`, `yaw`: tried in place of Ashford.CASE_ELBOW, CASE_WAY_IN and CASE_YAW.
## Ends "DECK TAKE: ok" or what's wrong. (As it was until 1 January, which
## `elbow=0.243,-0.349,-0.162` plays: 8 cm, 1.75 s of it over 4 cm, and 8 degrees.)
const ArmLimits = preload("res://tests/arm_limits.gd")
const TOUCH = preload("res://tests/touch_check.gd")
## His forearm in his own body, by the skin (m), for longer than this (s): a fault
## (the bot's own watch, tests/hands_watch.gd: FORE and LASTS).
const DEEP := 0.04
const LONG := 0.25
## ... and his arm past where an arm goes easily (degrees: the bot's own watch
## calls an arm twisted from 30 for half a second).
const OVER := 25.0

var world: World
var me: Figure3D
var _done := false
var _wait := 0
var _t := 0.0
var _quiet := false
var _rows: Array = []
var _last := {}
var _hooked := false
var _taken := -1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var A: GDScript = load("res://scripts/world/areas/ashford.gd")
	var tries: Array = []
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("elbow="):
			var p := a.substr(6).split_floats(",")
			tries.resize(maxi(tries.size(), 1))
			tries[0] = Vector3(p[0], p[1], p[2])
		elif a.begins_with("way="):
			var p := a.substr(4).split_floats(",")
			if tries.is_empty():
				tries.append(A.CASE_ELBOW)
			tries.resize(2)
			tries[1] = Vector2(p[0], p[1])
		elif a.begins_with("yaw="):
			var p := a.substr(4).split_floats(",")
			if tries.is_empty():
				tries.append(A.CASE_ELBOW)
			if tries.size() < 2:
				tries.append(A.CASE_WAY_IN)
			tries.resize(3)
			tries[2] = Vector2(p[0], p[1])
		elif a == "quiet":
			_quiet = true
	A.case_try = tries
	Game.new_game("Sprout", "")
	# (the morning as it's played: the crate down, the lanterns hung, and Corin
	# about to call. Staged from _first_deck alone, with Bram fetched from his
	# stool, the two of them stood 2 cm of forearm kinder to each other than
	# they do in the game)
	for f in ["arrived_ashford", "ash_started", "p1_crate_down", "p1_hung", "p1_ate", "p1_menu_shown", "p1_shutter"]:
		Game.set_flag(f)
	Game.set_flag("p1_stage", "done")
	Game.settings["first_steps"] = 2
	world = World.new().setup("ashford", "green")
	add_child(world)
	_run.call_deferred()


func _run() -> void:
	for k in 40:
		await get_tree().process_frame
	me = world.player_doll as Figure3D
	TOUCH.watch(me)
	me._skel.skeleton_updated.connect(_measure)
	# Corin calls by himself (AshfordDay's watch), and every line's tapped on
	var t := 0.0
	while not world.has_meta("box_bram") and t < 240.0:
		await get_tree().create_timer(0.25, false).timeout
		t += 0.25
	if not world.has_meta("box_bram"):
		print("DECK TAKE: Bram's box never came out")
		get_tree().quit()
		return
	_hooked = true


func _measure() -> void:
	var side: String = world.area.carry_side(me)
	var m: Dictionary = ArmLimits.measure(me, side)
	_last = {"over": ArmLimits.over(m), "text": ArmLimits.text(m)}


## (every third frame: a reading is every triangle of his arm against every
## triangle of his body, and the scene crawled with one a frame)
var _n := 0
func _physics_process(d: float) -> void:
	if not _hooked or _done or me == null:
		return
	_t += d
	_n += 1
	if _n % 3 != 0:
		return
	var side: String = world.area.carry_side(me)
	var fore: Dictionary = TOUCH.read(me, side + " fore", me, ["body", "head", "legs"], 3)
	_rows.append([_t, float(fore.deep), String(fore.get("in", "")), 0.0, "", _last.get("over", []), _last.get("text", "")])


func _process(_d: float) -> void:
	if world == null or world.hud == null or _done:
		return
	_wait += 1
	if OS.has_environment("DECK_DEBUG") and Engine.get_process_frames() % 60 == 0:
		var ovd := Cine.overlay(world)
		print("  .. t %.1f rows %d busy %s dlg waiting %s choices %s overlay %s box_player %s" % [_t, _rows.size(), world.busy, world.hud.dialogue._waiting, world.hud.dialogue._choices.visible, ovd != null and ovd._waiting, world.has_meta("box_player")])
	# (the deck's shown on the screen and waits there: six seconds on from the
	# box being his is the end of it)
	if world.has_meta("box_player"):
		if _taken < 0.0:
			_taken = _t
		elif _t - _taken > 6.0:
			_end()
			return
	if _wait > 6:
		_wait = 0
		if world.hud.dialogue._waiting:
			world.hud.dialogue._advance.emit()
		var ov := Cine.overlay(world)
		if ov != null and ov._waiting and _hooked:
			_end()
	if world.hud.dialogue._choices.visible:
		world.hud.dialogue._chosen.emit(0)


func _end() -> void:
	if _done:
		return
	_done = true
	# the reach and the take (until the box is his), and bringing it in and having it
	var deep := [0.0, 0.0]
	var secs := [0.0, 0.0]
	var roll := [0.0, 0.0]
	var what := ["", ""]
	var step := 3.0 / float(Engine.physics_ticks_per_second)
	for r in _rows:
		var k := 0 if _taken < 0.0 or float(r[0]) < _taken else 1
		deep[k] = maxf(deep[k], float(r[1]))
		if float(r[1]) > DEEP:
			secs[k] += step
		var o: Array = r[5]
		if o.size() > 1 and float(o[0]) > roll[k]:
			roll[k] = float(o[0])
			what[k] = String(o[1])
		if not _quiet and (float(r[1]) > 0.005 or (o.size() > 1 and float(o[0]) > 0.0)):
			print("  %.2f s %s forearm %.1f cm in %s  %s" % [r[0], "reach" if k == 0 else "his  ", float(r[1]) * 100.0, r[2], o])
	print("DECK TAKE %s: reach %.1f cm (%.2f s over), past a joint %.0f deg (%s); his %.1f cm (%.2f s over), past a joint %.0f deg (%s); %d readings" % [
		load("res://scripts/world/areas/ashford.gd").case_try, deep[0] * 100.0, secs[0], roll[0], what[0], deep[1] * 100.0, secs[1], roll[1], what[1], _rows.size()])
	var wrong: Array = []
	if secs[0] + secs[1] > LONG:
		wrong.append("his forearm is in his own body for %.2f s" % (secs[0] + secs[1]))
	if maxf(roll[0], roll[1]) > OVER:
		wrong.append("his arm is %.0f degrees past where an arm goes (%s)" % [maxf(roll[0], roll[1]), what[0] if roll[0] > roll[1] else what[1]])
	print("DECK TAKE: ", "ok" if wrong.is_empty() else "; ".join(wrong))
	get_tree().quit()

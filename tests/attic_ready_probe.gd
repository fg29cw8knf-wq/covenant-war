extends Node
## New Game's Ashford made ahead as under the title screen (World.prepare),
## let go, the memory left out (AshfordP1.test_no_snow), and the attic played
## to the walk; then walked for a few seconds. Counts the shaders and
## pipelines built after it's let go: up to the walk, and while walking (9
## December, Gary: "it froze when trying to move player"). Only means
## anything drawn (Forward+ on lavapipe here):
##   VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a godot --rendering-driver vulkan \
##       --rendering-method forward_plus --disable-vsync --resolution 320x180 --fixed-fps 5 --path . res://tests/attic_ready_probe.tscn
## Ends "ATTIC READY: ..." with the totals.

var w: World
var _phase := ""
var _was := 0
var _t := 0.0
var _walk_t := -1.0
var _last := 0
var _to_walk := 0
var _walking := 0
var _worst_walk := 0


func _ready() -> void:
	get_tree().root.theme = UITheme.make()
	AshfordP1.test_memory = true
	AshfordP1.test_no_snow = true
	Game.new_game("Sprout", "")
	Game.settings["first_steps"] = 0
	w = World.new()
	w.ahead = true
	w.setup("ashford", "green")
	var p0 := PerfLog.pipes_now()
	var t0 := Time.get_ticks_msec()
	add_child(w)
	await w.prepare()
	print("ATTIC READY: made ahead in %d ms, %d shaders built while it was" % [Time.get_ticks_msec() - t0, PerfLog.pipes_now() - p0])
	for i in 3:
		await get_tree().process_frame
	_was = PerfLog.pipes_now()
	_last = Time.get_ticks_usec()
	_phase = "to the walk"
	w.release()


func _process(delta: float) -> void:
	if _phase == "":
		return
	_t += delta
	var now := Time.get_ticks_usec()
	var ms := (now - _last) / 1000
	_last = now
	var pn := PerfLog.pipes_now()
	var built := pn - _was
	_was = pn
	if built > 0:
		print("  [%.1f] %s: %d shaders built, %d ms" % [_t, _phase, built, ms])
	if _phase == "to the walk":
		_to_walk += built
		if String(Game.flag("objective_key", "")) == "basin":
			_phase = "walking"
			_walk_t = 0.0
			print("  [%.1f] the walk is his" % _t)
	elif _phase == "walking":
		_walking += built
		_worst_walk = maxi(_worst_walk, ms)
		_walk_t += delta
		Input.action_release("move_up")
		Input.action_release("move_left")
		if _walk_t < 2.0:
			Input.action_press("move_up")
		elif _walk_t < 4.0:
			Input.action_press("move_left")
		else:
			print("ATTIC READY: %d shaders built from New Game to the walk, %d while walking (slowest frame walking %d ms)" % [_to_walk, _walking, _worst_walk])
			_phase = ""
			get_tree().quit()
	if _t > 120.0:
		print("ATTIC READY: timed out in %s" % _phase)
		get_tree().quit()

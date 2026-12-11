extends Node
## The Night of the White Sky's first seconds, as New Game brings it up: how
## many shaders and pipelines the renderer builds after it starts, and the
## frames they cost (by the clock). "before": made at New Game, as until 9
## December. "after": made ahead (WhiteSky.prepare, as Main does under the
## title), then let go and played. Only means anything drawn:
##   VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a godot --rendering-driver vulkan \
##       --rendering-method mobile --resolution 320x180 --fixed-fps 10 --path . res://tests/snow_ready_probe.tscn -- after [secs]
## Ends "SNOW READY: <mode> ..." with the totals.

var m: WhiteSky
var _counting := false
var _last := 0
var _t := 0.0
var _secs := 12.0
var _built := 0
var _worst := 0
var _was := 0
var _mode := "before"


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	_mode = String(a[0]) if a.size() > 0 else "before"
	if a.size() > 1:
		_secs = float(a[1])
	get_tree().root.theme = UITheme.make()
	Game.settings["seen_white_sky"] = false
	await get_tree().process_frame
	m = WhiteSky.new()
	if _mode == "after":
		var p0 := PerfLog.pipes_now()
		var t0 := Time.get_ticks_msec()
		add_child(m)
		await m.prepare()
		print("SNOW READY: made ahead in %d ms, %d shaders built while it was" % [Time.get_ticks_msec() - t0, PerfLog.pipes_now() - p0])
		for i in 5:
			await get_tree().process_frame
		m.release()
	else:
		add_child(m)
	_was = PerfLog.pipes_now()
	_last = Time.get_ticks_usec()
	_counting = true
	m.play()


func _process(delta: float) -> void:
	if not _counting:
		return
	_t += delta
	var now := Time.get_ticks_usec()
	var ms := (now - _last) / 1000
	_last = now
	var pn := PerfLog.pipes_now()
	if pn != _was:
		print("  [%.1f] %d shaders built, %d ms (%s)" % [_t, pn - _was, ms, PerfLog.place])
	_built += pn - _was
	_was = pn
	_worst = maxi(_worst, ms)
	if "beat" in OS.get_cmdline_user_args():
		print("  beat %.1f %d ms" % [_t, ms])
	if _t >= _secs:
		print("SNOW READY: %s: %d shaders built in the first %.0f s after New Game, slowest frame %d ms" % [_mode, _built, _secs, _worst])
		set_process(false)
		get_tree().quit()

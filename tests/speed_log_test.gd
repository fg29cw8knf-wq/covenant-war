extends Node
## The speed log's catches say what was being built and what was new (16
## December, Gary: "Still freezes momentarily at parts"; his log of the 02:17
## build had fifteen catches in play, each "N shaders built" and nothing to
## say what they were). A catch now carries the kinds Godot counts apart (the
## ones built as a thing is drawn hold the frame; the ones built in the
## background don't) and the drawn things that joined the picture or were
## shown just before it, by the names the code gave them. A place slow to
## come up is listed too.
##
##   godot --headless --path . res://tests/speed_log_test.tscn [-- old]
##
## "old": nothing named (PerfLog.names false): must fail.

var _fails := 0


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_fails += 1
		print("speed_log_test: FAIL ", what)


func _frames(n: int) -> void:
	for k in n:
		await get_tree().process_frame


func _ready() -> void:
	var old := OS.get_cmdline_user_args().has("old")
	PerfLog.names = not old
	PerfLog.start(get_tree())
	await _frames(3)
	PerfLog.at("test: a room")
	await _frames(6)
	# the words for what was built
	_expect(PerfLog.built_text([0, 0, 0, 0, 0]) == "", "nothing built says nothing")
	var bt := PerfLog.built_text([6, 2, 0, 0, 31])
	_expect(bt == "39 shaders built (6 as it was drawn, 2 for something new in the scene, 31 in the background)", "the kinds, said apart: " + bt)
	# a thing the code named, with an unnamed shape in it; a named light; and
	# something made ahead, hidden
	var hand := Node3D.new()
	hand.name = "TinyHand"
	add_child(hand)
	hand.add_child(MeshInstance3D.new())
	var glow := OmniLight3D.new()
	glow.name = "HearthGlow"
	add_child(glow)
	var ahead := MeshInstance3D.new()
	ahead.name = "MadeAhead"
	ahead.visible = false
	add_child(ahead)
	await get_tree().process_frame
	OS.delay_msec(650)   # (the frame that builds them)
	await _frames(2)
	var last := String(PerfLog.catches.back()) if not PerfLog.catches.is_empty() else ""
	print("  ", last)
	_expect(last.begins_with("test: a room: ") and last.contains(" ms at "), "the catch is listed")
	_expect(last.contains("new: ") and last.contains("MeshInstance3D in TinyHand"), "the unnamed shape is named by what it's in")
	_expect(last.contains("OmniLight3D HearthGlow"), "the light is named")
	_expect(not last.contains("MadeAhead"), "a hidden thing isn't, until it's shown")
	# long after: something shown, and a catch
	await _frames(3)
	OS.delay_msec(1700)
	await _frames(2)
	ahead.visible = true
	await get_tree().process_frame
	OS.delay_msec(650)
	await _frames(2)
	last = String(PerfLog.catches.back())
	print("  ", last)
	_expect(last.contains("MeshInstance3D MadeAhead"), "a thing made ahead is named when it's shown")
	_expect(not last.contains("HearthGlow"), "and nothing from long before is")
	# a place that's slow to come up is listed with what was new
	await _frames(3)
	OS.delay_msec(1700)
	await _frames(1)
	var n0 := PerfLog.catches.size()
	PerfLog.at("test: the taproom")
	var keg := MeshInstance3D.new()
	keg.name = "Keg"
	add_child(keg)
	OS.delay_msec(700)
	await _frames(5)
	var up := ""
	for i in range(n0, PerfLog.catches.size()):
		if String(PerfLog.catches[i]).contains("to come up"):
			up = String(PerfLog.catches[i])
	print("  ", up)
	_expect(up.begins_with("test: the taproom: ") and up.contains("s to come up"), "a slow place is listed")
	_expect(up.contains("MeshInstance3D Keg"), "with what was new in it")
	# the report, a catch a line
	var rep := PerfLog.report()
	_expect(rep.contains("\ncatches:\n  test: a room: "), "the report has a catch a line")
	print("speed_log_test: %s" % ("PASS" if _fails == 0 else "%d FAILED" % _fails))
	get_tree().quit(1 if _fails > 0 else 0)

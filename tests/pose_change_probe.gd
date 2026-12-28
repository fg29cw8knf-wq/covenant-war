extends Node
## Hands going into their owner's own legs, body or clothes as they go from one
## thing to the next (28 December: the playtest bot's hands watch had a dozen of
## these about the Prologue, the hero's hands through his thighs as he looked up
## from his lap to speak, Bram's into his coat as he straightened up. They were
## all the same few changes of pose, whoever's scene it was). Each model named
## is put through the changes, by the skin itself (tests/touch_check.gd), and
## each one where a hand's deeper in than the watch allows (1.5 cm) is printed:
##
##   godot --headless --fixed-fps 30 --path . res://tests/pose_change_probe.tscn -- [model ...] [do=sit,sat_talk,sat,...] [trace]
##
##   POSE: bram_coat lift > idle  left 4.6 cm (LeftHandThumb1 in LeftUpLeg), 0.5 s from 0.2 s in
##
## Steps: idle talk lift walk kneel sit sat_talk sat sat_reach stand bed.
## Ends "POSE CHANGES: ok" or how many.

const TOUCH := preload("res://tests/touch_check.gd")
const OWN := 0.015
const SECS := {"idle": 1.6, "talk": 2.5, "lift": 0.0, "walk": 1.5, "kneel": 2.0, "sit": 2.0, "sat_talk": 3.5, "sat": 1.6, "sat_reach": 1.2, "stand": 1.6, "bed": 2.5}
const ALL := ["idle", "talk", "idle", "lift", "idle", "walk", "idle", "sit", "sat_talk", "sat", "sat_reach", "sat", "sat_talk", "sat_reach", "sat", "stand", "kneel", "idle"]
const CAST := ["player_a", "bram_coat", "bram", "corin", "tam", "tilly", "nell"]

var steps: Array = ALL
var trace := false
var bad := 0
var _f: Figure3D
var _hub: Node3D
var _mark: Node3D
var _seen := {}
var _t := 0.0
var _what := ""


func _ready() -> void:
	var models: Array = []
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("do="):
			steps = Array(s.substr(3).split(","))
		elif s == "trace":
			trace = true
		else:
			models.append(s)
	var cam := Camera3D.new()
	add_child(cam)
	cam.position = Vector3(0, 1.2, 4)
	for m in (models if not models.is_empty() else CAST):
		await _one(String(m))
	print("POSE CHANGES: ok" if bad == 0 else "POSE CHANGES: %d" % bad)
	get_tree().quit()


func _one(m: String) -> void:
	_hub = Node3D.new()
	add_child(_hub)
	_f = Figure3D.new().setup(m) as Figure3D
	_hub.add_child(_f)
	_mark = Node3D.new()
	_hub.add_child(_mark)
	for i in 5:
		await get_tree().process_frame
	TOUCH.watch(_f)
	for i in 30:
		await get_tree().process_frame
	var last := "idle"
	for st: String in steps:
		_what = "%s > %s" % [last, st]
		_seen = {}
		_t = 0.0
		await _do(st)
		for k: String in _seen:
			var e: Dictionary = _seen[k]
			# (as the watch has it: deep for a quarter of a second, or very deep for a tenth)
			if float(e.secs) >= 0.25 or (float(e.deep) >= 0.03 and float(e.secs) >= 0.1):
				bad += 1
				print("POSE: %s %s  %s %.1f cm (%s), %.2f s from %.2f s in" % [m, _what, k, float(e.deep) * 100.0, e["in"], e.secs, e.from])
		last = st
	_hub.queue_free()
	await get_tree().process_frame


func _do(st: String) -> void:
	match st:
		"idle":
			_f.walking = false
			_f.talking = false
			if _f._action != "":
				_f.release(0.3)
		"talk", "sat_talk":
			_f.talking = true
		"sat":
			_f.talking = false
			_f._reach("right", null, 0.4)
			_f.palm("right", Vector3.ZERO, 0.4)
		"walk":
			_f.walking = true
			_f.pace = 1.2
		"kneel":
			_f.kneel(0.6)
		"sit":
			_f.sit(0.46, 0.6)
		"stand":
			_f.talking = false
			_f.stand(0.6)
		"bed":
			_f.lie_on(0.46, 0.5)
		"sat_reach":
			_f.talking = false
			_mark.global_position = _f.bone_pos("Spine2") + _f.facing() * 0.42 + Vector3(0, -0.05, 0)
			_f._reach("right", _mark, 0.5)
		"lift":
			var done := [false]
			var go := func() -> void:
				await _f.act("lift")
				done[0] = true
			go.call()
			while not done[0] and _t < 6.0:
				await _look()
			return
	while _t < float(SECS[st]):
		await _look()


func _look() -> void:
	await get_tree().process_frame
	var dt := get_process_delta_time()
	_t += dt
	for side: String in ["left", "right"]:
		var h := TOUCH.read(_f, side, _f, ["legs", "body", "head"], 3)
		if trace and float(h.deep) > 0.01:
			var he = _f._skel.get_node_or_null("HandEase")
			print("  %s %.2f %s %.1f cm (%s in %s) clip %s, need %.1f held %.1f kc %.2f ka %.2f kr %.2f kt %.2f" % [_what, _t, side, float(h.deep) * 100.0, h.part, h["in"], _f._clip,
				float(_f._clear_need(side)[0]) * 100.0, rad_to_deg(float(_f._clear_held[side])), he.kc[side] if he else -1.0, he.ka[side] if he else -1.0, he.kr[side] if he else -1.0, he.kt[side] if he else -1.0])
		if float(h.deep) < OWN:
			continue
		if not _seen.has(side):
			_seen[side] = {"deep": 0.0, "in": "", "secs": 0.0, "from": _t}
		var e: Dictionary = _seen[side]
		e.secs += dt
		if float(h.deep) > float(e.deep):
			e.deep = h.deep
			e["in"] = "%s in %s" % [h.part, h["in"]]

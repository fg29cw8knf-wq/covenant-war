extends Node3D
## One pose going over into the next with no corner in it (Figure3D.Settle, 29
## December): somebody stood, talking, kneeling, up again half-way, sat, talking,
## up; every frame at 60, how fast each hand, the head and the hips are going, and
## the most any of them gains in one frame.
##
##   godot --headless --fixed-fps 60 --path . res://tests/settle_test.tscn -- [who=corin] [print] [old]
##
## Ends "SETTLE: ok", or with what still jumps. `old`: the straight blend, before.

var f: Figure3D
var last := {}
var vel := {}
var worst := {}
var step := ""
var bad: Array = []
var n := 0
var show_all := false


func _ready() -> void:
	var who := "corin"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("who="):
			who = a.substr(4)
		show_all = show_all or a == "print"
		if a == "old":
			Figure3D.settle = false
			Figure3D.ease_turns = false
	var cam := Camera3D.new()
	add_child(cam)
	cam.position = Vector3(0, 1.2, 3)
	f = Figure3D.make(who)
	add_child(f)
	f.face(Vector3(0, 0, 1), null)
	await _secs(0.5)
	f._skel.skeleton_updated.connect(_drawn)
	for s in [["talks", func() -> void: f.talking = true, 1.5], ["stops talking", func() -> void: f.talking = false, 1.2],
			["talks and stops quickly", func() -> void: f.talking = true, 0.2], ["(stops)", func() -> void: f.talking = false, 1.2],
			["turns", func() -> void: f.face(Vector3(1, 0, 0.2), null), 1.2], ["kneels", func() -> void: f.kneel(0.55, 0.6, false, true), 0.6],
			["gets up half-way down", func() -> void: f.rise(0.7), 1.6], ["sits", func() -> void: f.sit(0.45), 1.6],
			["talks sat down", func() -> void: f.talking = true, 1.2], ["stops, sat", func() -> void: f.talking = false, 1.2],
			["stands", func() -> void: f.stand(), 1.6]]:
		step = s[0]
		(s[1] as Callable).call()
		await _secs(s[2])
	for st in worst:
		print("  %-26s %s" % [st, worst[st]])
	print("SETTLE: %s" % ("ok" if bad.is_empty() else "%d corners: %s" % [bad.size(), "; ".join(bad)]))
	get_tree().quit()


func _secs(t: float) -> void:
	await get_tree().create_timer(t).timeout


func _drawn() -> void:
	n += 1
	for b in ["LeftHand", "RightHand", "Head", "Hips"]:
		var p := (f._skel.global_transform * f._skel.get_bone_global_pose(f._skel.find_bone(b))).origin
		if last.has(b):
			var v: Vector3 = (p - last[b]) * 60.0
			if vel.has(b):
				var gain := (v - (vel[b] as Vector3)).length()
				var w: Dictionary = worst.get_or_add(step, {})
				if gain > float(w.get(b, 0.0)):
					w[b] = snappedf(gain, 0.01)
				# (sat, a hand comes back over the thigh quicker than it would stood: Soften.SAT_SECS)
				if gain > (3.0 if step.contains("sat") or step.contains("sits") or step == "stands" else 1.0):
					bad.append("%s %s %.1f m/s in a frame (%d)" % [step, b, gain, n])
				if show_all:
					print("%d %s %s v %.2f gain %.2f  settle %s" % [n, step, b, v.length(), gain, f._skel.get_node_or_null("Settle") != null])
			vel[b] = v
		last[b] = p

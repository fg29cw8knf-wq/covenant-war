extends Node
## A saved game picked up on the green and in Solhaven's square, at each time of the
## story: everybody's where the story has them, in its light, from the first frame
## the picture's seen (28 December: people chapters early in the square, and a
## morning at dusk, for the half second it takes to fade up).
##
##   godot --headless --fixed-fps 30 --path . res://tests/saved_game_test.tscn
## Ends with "SAVED GAMES: ok" or how many went wrong.

const GREEN := ["arrived_ashford", "ash_started", "p1_crate_down", "corin_met"]
const SQUARE := ["ash_marked", "first_deck", "bram_deck", "hob_gift", "beat_hunter", "thornwood_done", "arrived_solhaven", "c1_done", "c2_done", "beat_hale"]
const SAVES := [
	["the green, morning", "ashford", "green", GREEN],
	["the green, afternoon", "ashford", "green", GREEN + ["p1_hung", "first_deck", "ash_won_lantern"]],
	["the green, evening", "ashford", "green", GREEN + ["p1_hung", "p1_lit", "first_deck", "ash_won_lantern", "ash_tam", "ash_tilly", "ash_nell", "tam_letter_seen", "ash_evening", "tilly_thanks", "has_lantern_moth"]],
	["the square, before Wren", "solhaven", "wagon", SQUARE],
	["the square, after Wren", "solhaven", "wagon", SQUARE + ["c3_done", "beat_wren", "wren_joined"]],
	["the square, after the Trial", "solhaven", "wagon", SQUARE + ["c3_done", "beat_wren", "c4_done", "c5_done", "trial_light_passed", "c6_done", "beat_aldric"]],
]
var wrong := 0


func _ready() -> void:
	for s: Array in SAVES:
		Game.new_game("Rowan", "tidegrove")
		for f: String in s[3]:
			Game.set_flag(f)
		if String(s[1]) == "ashford":
			Game.set_flag("p1_stage", "done")
		else:
			Game.set_flag("gate_choice", "children")
		Game.settings["first_steps"] = 2
		var w := World.new().setup(String(s[1]), String(s[2]))
		add_child(w)
		var first := _where(w)
		var bad: Array = []
		for i in 45:
			await get_tree().process_frame
			var now := _where(w)
			for id: String in first:
				var a: Dictionary = first[id]
				var b: Dictionary = now.get(id, {"seen": false, "at": Vector3.ZERO})
				if bool(a.seen) != bool(b.seen):
					bad.append("%s %s at frame %d" % [id, "is gone" if a.seen else "appears", i])
				elif bool(a.seen) and (a.at as Vector3).distance_to(b.at) > 0.6:
					bad.append("%s moves %.1f m at frame %d" % [id, (a.at as Vector3).distance_to(b.at), i])
			first = now
		var light := _light(w)
		print("SAVED %s: %s%s" % [s[0], "ok" if bad.is_empty() else "WRONG: " + "; ".join(bad), light])
		wrong += 0 if bad.is_empty() else 1
		w.queue_free()
		for i in 4:
			await get_tree().process_frame
	print("SAVED GAMES: %s" % ("ok" if wrong == 0 else "%d wrong" % wrong))
	get_tree().quit(0 if wrong == 0 else 1)


var _day := {}
func _where(w: World) -> Dictionary:
	var out := {}
	for n in w.npcs:
		var b: Node3D = n.body
		out[String(n.def.get("id", ""))] = {"seen": b.visible and b.global_position.y > -50.0 and b.global_position.length() < 500.0, "at": b.global_position}
	var sun: DirectionalLight3D = null
	for l in w.find_children("*", "DirectionalLight3D", true, false):
		sun = l
		break
	if sun != null:
		var e := sun.light_energy * (1.0 if sun.visible else 0.0)
		if not _day.has(w.get_instance_id()):
			_day[w.get_instance_id()] = [e, e, e]
		var d: Array = _day[w.get_instance_id()]
		d[1] = minf(d[1], e)
		d[2] = maxf(d[2], e)
	return out


func _light(w: World) -> String:
	var d: Array = _day.get(w.get_instance_id(), [0.0, 0.0, 0.0])
	if float(d[2]) - float(d[1]) > 0.15:
		wrong += 1
		return "; WRONG: the sun goes from %.2f to %.2f" % [d[1], d[2]]
	return "; the sun %.2f" % d[0]

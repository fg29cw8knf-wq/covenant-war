extends Node
## Win rate and length of Chapter 1's street duels, set up as the duel screen
## sets them (their spec's rule, Life scale and ground), the computer on both
## sides: a new player's plain play (0.3) against each at the story's strength
## (3 December, the critic's third review, 21: Wren's and the sworn side duels
## aimed at 15 to 20 turns this way, about 8 to 10 of the player's own).
##   godot --headless res://tests/story_sim.tscn -- <wren|mercy|fen|pip|hale> [games] [life=<scale>] [starter=<deck>]
## (4 December, the critic's fourth review, 21: "starter=" plays the player's
## side with one of the four starting decks, Ferryman's (tidegrove) if not
## given; and the spread of the turns is printed, not only the middle)
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var which: String = a[0] if a.size() > 0 else "wren"
	var n := int(a[1]) if a.size() > 1 and String(a[1]).is_valid_int() else 200
	var scale := -1.0
	var diff := -1.0
	for x in a:
		if String(x).begins_with("life="):
			scale = float(String(x).trim_prefix("life="))
		if String(x).begins_with("diff="):
			diff = float(String(x).trim_prefix("diff="))
	var starter := "tidegrove"
	for x in a:
		if String(x).begins_with("starter="):
			starter = String(x).trim_prefix("starter=")
	Game.new_game("Sprout", starter)
	Game.area = "solhaven"
	var Duels = load("res://scripts/world/solhaven/duels.gd")
	var Side = load("res://scripts/world/areas/solhaven/solhaven_side.gd")
	var wins := 0
	var turns := []
	var used := 1.0
	for i in n:
		var spec: Dictionary = Duels.wren_spec() if which == "wren" else Side.duel_spec(which)
		var g := DuelGame.new()
		g.setup(spec.decks, ["Sprout", String(spec.names[1])], [DuelAI.new(0.3), DuelAI.new(diff if diff >= 0.0 else float(spec.difficulty))],
			[Lore.new_profile("Sprout"), spec.profiles[1]], 3000 + i)
		used = scale if scale > 0.0 else float(spec.get("life_scale", 1.0))
		g.life_scale = used
		g.life_scales = spec.get("life_scales", []) if scale <= 0.0 else []
		for x in a:
			if String(x).begins_with("lives="):
				var two := String(x).trim_prefix("lives=").split(",")
				g.life_scales = [float(two[0]), float(two[1])]
		g.story_rules = (spec.get("story_rules", {}) as Dictionary).duplicate()
		g.place_god = String(spec.get("place_god", ""))
		await g.run()
		turns.append(g.turn)
		if g.winner == 0:
			wins += 1
	turns.sort()
	print("STORY SIM %s, %s (Life x%.2f, strength %s): %d games: player wins %d%%, median turns %d (min %d, 1 in 10 under %d, 9 in 10 by %d, max %d)" % [
		which, starter, used, str(diff) if diff >= 0.0 else "as set", n, wins * 100 / n, turns[n / 2], turns[0], turns[int(n * 0.1)], turns[mini(n - 1, int(n * 0.9))], turns[n - 1]])
	get_tree().quit()

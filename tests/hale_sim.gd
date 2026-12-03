extends Node
## Win rate of Warden Hale's test at the gate (3 December, the critic's 29:
## it ends when his Guardian breaks), set up as the duel screen sets it (his
## spec: half Life, Hold the Gate, the Guardian rule), the computer on both
## sides: a new player's plain play (0.3) against Hale at the story's strength.
## "old" plays it as before, without the Guardian ending, to compare.
##   godot --headless res://tests/hale_sim.tscn -- [games] [old]
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var n := int(a[0]) if a.size() > 0 and String(a[0]).is_valid_int() else 300
	var old := "old" in a
	Game.new_game("Sprout", "tidegrove")
	var Duels = load("res://scripts/world/solhaven/duels.gd")
	var wins := 0
	var by_guard := 0
	var turns := []
	for i in n:
		var spec: Dictionary = Duels.hale_spec()
		var g := DuelGame.new()
		g.setup(spec.decks, ["Sprout", "Warden Hale"], [DuelAI.new(0.3), DuelAI.new(float(spec.difficulty))],
			[Lore.new_profile("Sprout"), spec.profiles[1]], 2000 + i)
		g.life_scale = float(spec.get("life_scale", 1.0))
		g.story_rules = (spec.story_rules as Dictionary).duplicate()
		if old:
			g.story_rules.erase("break_the_guard")
		g.arena = ""
		await g.run()
		turns.append(g.turn)
		if g.winner == 0:
			wins += 1
			if String(g.win_reason).contains("breaks"):
				by_guard += 1
	turns.sort()
	print("HALE SIM (%s): %d games: player wins %d%% (%d by breaking his Guardian), median turns %d, longest %d" % [
		"as before" if old else "Guardian ends it", n, wins * 100 / n, by_guard, turns[n / 2], turns[n - 1]])
	get_tree().quit()

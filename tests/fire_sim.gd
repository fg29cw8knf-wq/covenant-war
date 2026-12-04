extends Node
## Balance check for Bram's duel by the fire (Prologue.practice_duel_spec:
## Bram plays the deck that shows the player's its weakness, at 0.35), with
## the computer playing both sides, for each of the four starter decks:
##   godot --headless res://tests/fire_sim.tscn -- [player ai] [bram ai] [games]
## The player's side at 0.3 stands for a player who has just learned the
## game; it should win more often than not, and never nearly always.
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var pa := float(a[0]) if a.size() > 0 and String(a[0]).is_valid_float() else 0.3
	var ba := float(a[1]) if a.size() > 1 and String(a[1]).is_valid_float() else -1.0
	var n := int(a[2]) if a.size() > 2 and String(a[2]).is_valid_int() else 200
	for mine in DuelCards.DECKS.keys():
		var spec: Dictionary = Prologue.practice_duel_spec(String(mine))
		var bram_ai := ba if ba >= 0.0 else float(spec.difficulty)
		var wins := 0
		var turns := []
		var stings := 0
		for i in n:
			var g := DuelGame.new()
			g.setup(spec.decks, ["Sprout", "Bram"], [DuelAI.new(pa), DuelAI.new(bram_ai)], [Lore.new_profile("Sprout"), Lore.new_profile("Bram")], i)
			# (28 October: as the screen sets a lesson duel up: its Circle and that
			# Circle's god, no comeback card, no events, no skills)
			if not "--bare" in OS.get_cmdline_user_args():
				g.arena = String(spec.get("arena", ""))
				g.place_god = String(spec.get("place_god", ""))
				g.comeback = false
				g.arena_events = false
			g.story_rules = spec.get("story_rules", {}).duplicate()   # (4 December: Old Hand)
			g.life_scale = float(spec.get("life_scale", 1.0))   # (3 December: half Life, both sides)
			g.life_scales = spec.get("life_scales", [])
			for a2 in OS.get_cmdline_user_args():
				if String(a2).begins_with("bram_scale="):
					g.life_scales = [float(spec.get("life_scale", 1.0)), float(String(a2).trim_prefix("bram_scale="))]
			await g.run()
			turns.append(g.turn)
			stings += g.old_hand_stings
			if g.winner == 0:
				wins += 1
		turns.sort()
		var p90: int = turns[int(n * 0.9)]
		print("FIRE SIM %-10s v %-10s  ai %.2f v %.2f: player wins %d%%, median turns %d (min %d, 9 in 10 by %d, max %d), Old Hand stings a duel %.1f" % [mine, Prologue.bram_pick(String(mine)), pa, bram_ai, wins * 100 / n, turns[n / 2], turns[0], p90, turns[-1], float(stings) / n])
	get_tree().quit()

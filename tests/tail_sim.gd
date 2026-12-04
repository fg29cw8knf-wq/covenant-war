extends Node
## The long tail of the story's longer duels (4 December, the critic's fourth
## review, 17: "tune by the long tail, not the middle"). Each duel set up as
## the duel screen sets it from its spec (its rule, Life, ground, and the
## skills, comeback card and Circle events a lesson leaves out), the computer
## on both sides (the player's side at a new player's 0.3), against each of
## the four starting decks. Prints, per duel and deck, the player's win rate
## and the turns: the middle, the ninth in ten (p90) and the longest; and for
## the whole duel, how many of all its games ran past 25 turns.
##   godot --headless res://tests/tail_sim.tscn -- <duels,comma,separated|all> [games per deck] [decks,comma|all]
## Duels: lesson (Bram's by the fire), wren, mercy (the Sergeant), fen, pip,
## hale (the Captain). Seeds 5000 + i: the same games each run.
const ALL := ["lesson", "wren", "mercy", "fen", "pip", "hale"]
const STARTERS := ["emberstorm", "tidegrove", "ironstone", "veilwild"]
const LONG := 25


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var which: Array = ALL if a.size() == 0 or a[0] == "all" else Array(String(a[0]).split(","))
	var n := int(a[1]) if a.size() > 1 and String(a[1]).is_valid_int() else 100
	var decks: Array = STARTERS if a.size() < 3 or a[2] == "all" else Array(String(a[2]).split(","))
	var Duels = load("res://scripts/world/solhaven/duels.gd")
	var Side = load("res://scripts/world/areas/solhaven/solhaven_side.gd")
	for d in which:
		var all_turns := []
		var all_wins := 0
		for mine in decks:
			Game.new_game("Sprout", String(mine))
			Game.area = "thornwood" if d == "lesson" else "solhaven"
			var wins := 0
			var turns := []
			var lost := []
			for i in n:
				var spec: Dictionary
				match String(d):
					"lesson":
						spec = Prologue.practice_duel_spec(String(mine))
					"wren":
						spec = Duels.wren_spec()
					_:
						spec = Side.duel_spec(String(d))
				var g := DuelGame.new()
				g.setup(spec.decks, ["Sprout", String(spec.names[1])], [DuelAI.new(0.3), DuelAI.new(_diff(a, float(spec.get("difficulty", 1.0))))],
					[Lore.new_profile("Sprout"), spec.profiles[1]], 5000 + i)
				g.story_rules = (spec.get("story_rules", {}) as Dictionary).duplicate()
				g.arena = "" if (spec.has("rule") or not g.story_rules.is_empty()) else String(spec.get("arena", ""))
				g.ai_oaths = not bool(spec.get("story", false))
				g.life_scale = float(spec.get("life_scale", 1.0))
				for x in a:
					if String(x).begins_with("life="):
						g.life_scale = float(String(x).trim_prefix("life="))
					if String(x) == "noclock":
						g.story_rules.erase("clock")
				g.life_scales = spec.get("life_scales", [])
				for x in a:
					if String(x).begins_with("lives="):
						var two := String(x).trim_prefix("lives=").split(",")
						g.life_scales = [float(two[0]), float(two[1])]
				var plain := bool(spec.get("lessons", false))
				g.skills = ["", ""] if plain else [DuelSkills.chosen(), String(spec.get("rival_skill", ""))]
				if plain:
					g.comeback = false
					g.arena_events = false
				g.place_god = String(spec.get("place_god", DuelSynergy.place_god("", String(spec.get("arena", "")))))
				await g.run()
				turns.append(g.turn)
				if g.winner == 0:
					wins += 1
				var p0: DuelPlayer = g.players[0]
				lost.append(100 - clampi(p0.life, 0, p0.max_life) * 100 / maxi(1, p0.max_life))
			turns.sort()
			lost.sort()
			all_turns.append_array(turns)
			all_wins += wins
			var long := turns.filter(func(t): return t > LONG).size()
			print("TAIL %s vs %s: %d games: player wins %d%%, turns median %d, p90 %d, max %d, past %d: %d%%; player's Life lost, median %d%%" % [
				d, mine, n, wins * 100 / n, turns[n / 2], turns[int(n * 0.9)], turns[n - 1], LONG, long * 100 / n, lost[n / 2]])
		all_turns.sort()
		var m := all_turns.size()
		var long_all := all_turns.filter(func(t): return t > LONG).size()
		print("TAIL %s ALL: %d games: player wins %d%%, turns median %d, p90 %d, max %d, past %d: %d%%" % [
			d, m, all_wins * 100 / m, all_turns[m / 2], all_turns[int(m * 0.9)], all_turns[m - 1], LONG, long_all * 100 / m])
	get_tree().quit()


## "diff=<0..1>": the rival's strength in place of the spec's.
func _diff(a: PackedStringArray, d: float) -> float:
	for x in a:
		if String(x).begins_with("diff="):
			return float(String(x).trim_prefix("diff="))
	return d

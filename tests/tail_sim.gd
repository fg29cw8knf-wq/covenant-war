extends Node
## The long tail of the story's longer duels (4 December, the critic's fourth
## review, 17: "tune by the long tail, not the middle"; Gary's "put 17 in").
## Each duel set up as the duel screen sets it from its spec (its rule, its
## clock, Life, ground, and the skills, comeback card and Circle events a
## lesson leaves out), the computer on both sides (the player's side at a new
## player's 0.3), against each of the four starting decks (the spec read with
## Game.starter set to that deck, so a duel tuned by deck is measured as it
## plays). Prints, per duel and deck, the player's win rate and the turns: the
## middle, the ninth in ten (p90) and the longest, how many ran past 25, and
## how much of the player's Life went; and the same for the duel overall.
##   godot --headless res://tests/tail_sim.tscn -- <duels,comma|all> [games per deck] [decks,comma|all] [options]
## Duels: lesson (Bram's by the fire), dask (the road; 17 December), wren,
## mercy (the Sergeant), fen, pip, hale (the Captain). Seeds 5000 + i: the same games each run.
## Options, to try a change without editing the specs:
##   life=<x>          both sides' Life scale
##   lives=<p>,<r>     the player's and the rival's
##   grid=<p>,<r>;...  each pair in turn (a line each), for a search
##   diff=<x>          the rival's strength
##   noclock           the duel's clock left out
##   rule=<name>,<n>   a number in the spec's story_rules, set or added (run_from, run_every, mirror_at)
##   hand=<p>,<r>      cards more (or fewer) in each opening hand, in place of the spec's
##   first=<0|1>       who goes first (0 the player), in place of the roll
##   nogift            the rival without his god's Gift
##   noground          no god's ground under them
const ALL := ["lesson", "wren", "mercy", "fen", "pip", "hale"]
const STARTERS := ["emberstorm", "tidegrove", "ironstone", "veilwild"]
const LONG := 25

var _Duels = load("res://scripts/world/solhaven/duels.gd")
var _Side = load("res://scripts/world/areas/solhaven/solhaven_side.gd")


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var which: Array = ALL if a.size() == 0 or a[0] == "all" else Array(String(a[0]).split(","))
	var n := int(a[1]) if a.size() > 1 and String(a[1]).is_valid_int() else 100
	var decks: Array = STARTERS if a.size() < 3 or a[2] == "all" or "=" in String(a[2]) else Array(String(a[2]).split(","))
	var grid: Array = []
	for x in a:
		if String(x).begins_with("grid="):
			for pair in String(x).trim_prefix("grid=").split(";"):
				var two := pair.split(",")
				grid.append([float(two[0]), float(two[1])])
	for d in which:
		var all_turns := []
		var all_wins := 0
		for mine in decks:
			if not grid.is_empty():
				for lv in grid:
					var r := await _run(String(d), String(mine), n, a, lv)
					print("GRID %s vs %s lives %.2f,%.2f: player wins %d%%, median %d, p90 %d, max %d, past %d: %d%%" % [
						d, mine, lv[0], lv[1], r.wins * 100 / n, r.turns[n / 2], r.turns[int(n * 0.9)], r.turns[n - 1], LONG, r.long * 100 / n])
				continue
			var r := await _run(String(d), String(mine), n, a, [])
			all_turns.append_array(r.turns)
			all_wins += int(r.wins)
			print("TAIL %s vs %s: %d games: player wins %d%%, turns median %d, p90 %d, max %d, past %d: %d%%; player's Life lost, median %d%%" % [
				d, mine, n, r.wins * 100 / n, r.turns[n / 2], r.turns[int(n * 0.9)], r.turns[n - 1], LONG, r.long * 100 / n, r.lost[n / 2]])
		if all_turns.is_empty():
			continue
		all_turns.sort()
		var m := all_turns.size()
		var long_all := all_turns.filter(func(t): return t > LONG).size()
		print("TAIL %s ALL: %d games: player wins %d%%, turns median %d, p90 %d, max %d, past %d: %d%%" % [
			d, m, all_wins * 100 / m, all_turns[m / 2], all_turns[int(m * 0.9)], all_turns[m - 1], LONG, long_all * 100 / m])
	get_tree().quit()


## `n` games of duel `d` with the player's starting deck `mine`; `lives` [p, r]
## in place of the spec's Life, or [] for the spec's.
func _run(d: String, mine: String, n: int, a: PackedStringArray, lives: Array) -> Dictionary:
	Game.new_game("Sprout", mine)
	Game.area = "thornwood" if d in ["lesson", "dask"] else "solhaven"
	var wins := 0
	var turns := []
	var lost := []
	for i in n:
		var spec: Dictionary
		match d:
			"lesson":
				spec = Prologue.practice_duel_spec(mine)
			"dask":
				spec = Prologue.road_duel_spec()
			"wren":
				spec = _Duels.wren_spec()
			"aldric":   # (30 December: the Trial, Dawnmane kept back as on the screen)
				spec = _Duels.aldric_spec()
			_:
				spec = _Side.duel_spec(d)
		var g := DuelGame.new()
		g.setup(spec.decks, ["Sprout", String(spec.names[1])], [DuelAI.new(0.3), DuelAI.new(_diff(a, float(spec.get("difficulty", 1.0))))],
			[Lore.new_profile("Sprout"), spec.profiles[1]], 5000 + i)
		g.story_rules = (spec.get("story_rules", {}) as Dictionary).duplicate(true)
		# (17 December, the critic's review of the day, 18: the Gift as the
		# screen gives it, DuelGame.gifts_from: the hero's from midnight on,
		# and none for a rival with no god. "oldgift": as before, both)
		if not a.has("oldgift"):
			g.gifts_from(spec, 0, true)
		g.arena = "" if (spec.has("rule") or not g.story_rules.is_empty()) else String(spec.get("arena", ""))
		g.ai_oaths = not bool(spec.get("story", false))
		g.life_scale = float(spec.get("life_scale", 1.0))
		g.life_scales = spec.get("life_scales", [])
		for x in a:
			if String(x).begins_with("life="):
				g.life_scale = float(String(x).trim_prefix("life="))
				g.life_scales = []
			if String(x).begins_with("lives="):
				var two := String(x).trim_prefix("lives=").split(",")
				g.life_scales = [float(two[0]), float(two[1])]
			if String(x) == "noclock":
				g.story_rules.erase("clock")
			if String(x).begins_with("rule="):
				var rn := String(x).trim_prefix("rule=").split(",")
				g.story_rules[rn[0]] = int(rn[1])
			# (17 December: the rival's Life, times this, on top of the spec's)
			if String(x).begins_with("playerx="):
				var kp := float(String(x).trim_prefix("playerx="))
				var lp: Array = (g.life_scales as Array).duplicate() if not (g.life_scales as Array).is_empty() else [g.life_scale, g.life_scale]
				lp[0] = float(lp[0]) * kp
				g.life_scales = lp
			if String(x).begins_with("rivalx="):
				var k := float(String(x).trim_prefix("rivalx="))
				var ls: Array = (g.life_scales as Array).duplicate() if not (g.life_scales as Array).is_empty() else [g.life_scale, g.life_scale]
				ls[1] = float(ls[1]) * k
				g.life_scales = ls
		if not lives.is_empty():
			g.life_scales = lives
		var plain := bool(spec.get("lessons", false))
		g.skills = ["", ""] if plain else [DuelSkills.chosen(), String(spec.get("rival_skill", ""))]
		if plain:
			g.comeback = false
			g.arena_events = false
		g.kept_back = (spec.get("kept_back", [[], []]) as Array).duplicate(true)
		g.place_god = String(spec.get("place_god", DuelSynergy.place_god("", String(spec.get("arena", "")))))
		for x in a:
			if String(x).begins_with("hand="):
				var hc := String(x).trim_prefix("hand=").split(",")
				g.extra_hand = [int(hc[0]), int(hc[1])]
			if String(x).begins_with("first="):
				g.first_forced = int(String(x).trim_prefix("first="))
		if a.has("nogift"):
			g.no_gift[1] = true
		if a.has("noground"):
			g.place_god = "-"
		await g.run()
		turns.append(g.turn)
		if g.winner == 0:
			wins += 1
		var p0: DuelPlayer = g.players[0]
		lost.append(100 - clampi(p0.life, 0, p0.max_life) * 100 / maxi(1, p0.max_life))
	turns.sort()
	lost.sort()
	return {"wins": wins, "turns": turns, "lost": lost, "long": turns.filter(func(t): return t > LONG).size()}


## "diff=<0..1>": the rival's strength in place of the spec's.
func _diff(a: PackedStringArray, d: float) -> float:
	for x in a:
		if String(x).begins_with("diff="):
			return float(String(x).trim_prefix("diff="))
	return d

extends Node
## Balance check for the afternoon's friendly games (Tam's, Nell's), set up as
## the story plays them (ashford.gd duel_spec: the player's deck with its
## Totems dealt first, theirs in its written order, 40 Life), with the
## computer playing both sides: a new player's plain play (0.3) against
## theirs at the story's strength. Prints the player's win rate and how many
## Totems each side had on the field at once, at most, on average.
##   godot --headless res://tests/friendly_sim.tscn -- [tam_friendly|nell_friendly] [player ai] [games] [player's skill]
##
## (16 December, Gary: "you only have one totem for a while might be boring
## for players. Also those you face only have 1 card": for trying other decks
## before any is written into the game) after those four, any of:
##   mine=<id,id,...>   the player's deck in place of the Spark deck (its Totems dealt first, as the game deals them)
##   theirs=<id,id,...> the rival's deck in its written order
##   d=<0..1>           the rival's strength
##   life=<n>           the rival's Life
##   mylife=<n>         the player's Life
##   hold=<id>:<life>   the rival holds that Totem in the hand while their Life is that or more; nohold: nobody holds
##   allrules           the gods' grace, chains and Combos and Rallying Light on, as before 16 December
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var id: String = a[0] if a.size() > 0 else "tam_friendly"
	var pa := float(a[1]) if a.size() > 1 and String(a[1]).is_valid_float() else 0.3
	var n := int(a[2]) if a.size() > 2 and String(a[2]).is_valid_int() else 200
	var skill: String = a[3] if a.size() > 3 else DuelSkills.DEFAULT
	var area = load("res://scripts/world/areas/ashford.gd")
	var mine_try: Array = []
	var theirs_try: Array = []
	var d_try := -1.0
	var life_try := -1
	var mylife_try := -1
	var hpmod_try := ""   # ("river_hound:-30": the rival's Hound 30 Health down)
	var hold_try := ""   # ("river_hound:40": the rival holds that card back while their Life is 40 or more)
	var old_rules := a.has("allrules")   # (everything switched on, as before 16 December)
	for x in a:
		var sx := String(x)
		if sx.begins_with("mine="):
			mine_try = Array(sx.substr(5).split(",", false))
		elif sx.begins_with("theirs="):
			theirs_try = Array(sx.substr(7).split(",", false))
		elif sx.begins_with("d="):
			d_try = float(sx.substr(2))
		elif sx.begins_with("life="):
			life_try = int(sx.substr(5))
		elif sx.begins_with("mylife="):
			mylife_try = int(sx.substr(7))
		elif sx.begins_with("hold="):
			hold_try = sx.substr(5)
		elif sx.begins_with("hpmod="):
			hpmod_try = sx.substr(6)
	for cid in mine_try + theirs_try:
		if not DuelCards.CARDS.has(String(cid)):
			print("FRIENDLY SIM: no card '%s'" % cid)
			get_tree().quit(1)
			return
	var wins := 0
	var turns := []
	var most := [0.0, 0.0]
	var rival_skill_fired := 0
	var lost_blows := 0
	var lost_clock := 0
	var won_blows := 0
	var won_clock := 0
	for i in n:
		var spec: Dictionary = area.duel_spec({"id": id})
		if not mine_try.is_empty():
			var tot: Array = []
			var rest: Array = []
			for c in mine_try:
				if String(DuelCards.CARDS[String(c)].get("kind", "")) == "totem":
					tot.append(c)
				else:
					rest.append(c)
			rest.shuffle()
			spec.decks[0] = tot + rest
		if not theirs_try.is_empty():
			spec.decks[1] = theirs_try.duplicate()
		if d_try >= 0.0:
			spec["difficulty"] = d_try
		if life_try > 0:
			spec["lives"] = [int((spec.get("lives", [spec.life, spec.life]) as Array)[0]), life_try]
		if mylife_try > 0:
			spec["lives"] = [mylife_try, int((spec.get("lives", [spec.life, spec.life]) as Array)[1])]
		var g := DuelGame.new()
		g.stacked = spec.get("stacked", [false, false])
		g.setup(spec.decks, ["Sprout", String(spec.names[1])], [DuelAI.new(pa), DuelAI.new(float(spec.difficulty))],
			[Lore.new_profile("Sprout"), Lore.new_profile(String(spec.names[1]))], 1000 + i)
		g.start_life = int(spec.life)
		g.start_lives = spec.get("lives", [])
		# (27 October: as the screen sets them up: the Circle and its events,
		# the comeback card, the rival's skill and the player's)
		g.story_rules = spec.get("story_rules", {})   # (Corin's Showboat, in his rematch)
		g.arena = "" if (spec.has("rule") or not g.story_rules.is_empty()) else String(spec.get("arena", ""))
		g.friendly = bool(spec.get("friendly", false))
		g.gentle_deck = bool(spec.get("gentle_deck", false))
		g.veils = not bool(spec.get("no_veils", false))
		g.echoes = not bool(spec.get("no_echo", false))
		g.gifts_from(spec, 0, false)
		g.holds = (spec.get("holds", [{}, {}]) as Array).duplicate(true)
		g.skill_for = (spec.get("skill_for", [{}, {}]) as Array).duplicate(true)
		g.hp_mods = (spec.get("hp_mods", [{}, {}]) as Array).duplicate(true)
		if hpmod_try != "":
			g.hp_mods = [{}, {hpmod_try.get_slice(":", 0): int(hpmod_try.get_slice(":", 1))}]
		if hold_try != "":
			var hp := hold_try.split(":")
			g.holds = [{}, {hp[0]: ({"life": int(hp[1]), "turn": int(hp[2])} if hp.size() > 2 else int(hp[1]))}]
		elif a.has("nohold"):
			g.holds = [{}, {}]
		g.skills = [skill, String(spec.get("rival_skill", ""))]
		# (16 December: and what the spec switches off, as the screen does:
		# the ways cards work together it doesn't name, and the comeback card)
		if spec.has("synergy"):
			for k in g.synergy:
				g.synergy[k] = (spec.synergy as Array).has(k)
		if bool(spec.get("no_comeback", false)) or old_rules:
			g.comeback = not bool(spec.get("no_comeback", false)) if not old_rules else true
		if old_rules:
			for k in g.synergy:
				g.synergy[k] = true
		var peak := [0, 0]
		g.state_changed.connect(func() -> void:
			for side in 2:
				peak[side] = maxi(peak[side], (g.players[side] as DuelPlayer).totems().size()))
		await g.run()
		turns.append(g.turn)
		most[0] += peak[0]
		most[1] += peak[1]
		if g.winner == 0:
			wins += 1
		# (17 December, the afternoon review's 12: how often the rival's skill
		# fired (Tam's Hound holding on), and how the player's losses came:
		# with both decks out (the friendly clock) or to blows)
		if g.skill_used(1):
			rival_skill_fired += 1
		# (18 December, the evening review's 6: how the player's wins come too)
		# (the loser's last blow: the empty decks' clock, or a Totem's)
		var decks_out := String(g.last_life_source[1 - g.winner]) == "fatigue" if g.winner >= 0 else false
		if g.winner == 0:
			if decks_out:
				won_clock += 1
			else:
				won_blows += 1
		if g.winner == 1:
			if decks_out:
				lost_clock += 1
			else:
				lost_blows += 1
	turns.sort()
	print("FRIENDLY SIM %s: the rival's skill fired in %d%% of games; the player's losses: %d to blows, %d to the clock; wins: %d to blows, %d to the clock" % [id, rival_skill_fired * 100 / n, lost_blows, lost_clock, won_blows, won_clock])
	print("FRIENDLY SIM %s (%s against %s): ai %.2f, %d games: player wins %d%%, median turns %d; Totems out at once, most: player %.1f, rival %.1f" % [
		id, skill, String(area.duel_spec({"id": id}).get("rival_skill", "")), pa, n, wins * 100 / n, turns[n / 2], most[0] / n, most[1] / n])
	get_tree().quit()

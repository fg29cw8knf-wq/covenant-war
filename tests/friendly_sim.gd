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
	for cid in mine_try + theirs_try:
		if not DuelCards.CARDS.has(String(cid)):
			print("FRIENDLY SIM: no card '%s'" % cid)
			get_tree().quit(1)
			return
	var wins := 0
	var turns := []
	var most := [0.0, 0.0]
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
		var g := DuelGame.new()
		g.stacked = spec.get("stacked", [false, false])
		g.setup(spec.decks, ["Sprout", String(spec.names[1])], [DuelAI.new(pa), DuelAI.new(float(spec.difficulty))],
			[Lore.new_profile("Sprout"), Lore.new_profile(String(spec.names[1]))], 1000 + i)
		g.start_life = int(spec.life)
		g.start_lives = spec.get("lives", [])
		# (27 October: as the screen sets them up: the Circle and its events,
		# the comeback card, the rival's skill and the player's)
		g.arena = String(spec.get("arena", ""))
		g.friendly = bool(spec.get("friendly", false))
		g.skills = [skill, String(spec.get("rival_skill", ""))]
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
	turns.sort()
	print("FRIENDLY SIM %s (%s against %s): ai %.2f, %d games: player wins %d%%, median turns %d; Totems out at once, most: player %.1f, rival %.1f" % [
		id, skill, String(area.duel_spec({"id": id}).get("rival_skill", "")), pa, n, wins * 100 / n, turns[n / 2], most[0] / n, most[1] / n])
	get_tree().quit()

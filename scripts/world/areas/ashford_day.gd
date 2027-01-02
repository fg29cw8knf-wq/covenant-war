class_name AshfordDay
extends RefCounted
## Prologue P1 from the Lantern Duel to midnight, as Master Script v7 has it
## (docs/script/v7_prologue.md): the afternoon's jobs (Tam at his watermill
## down the lane, Tilly by the well, Nell on her bench, and the two friendly
## games), the sun going down, and the festival evening (Tilly's thanks,
## Tam's bread, Nell's dance, Corin on the mill-race wall, Bram by the Great
## Lantern). The words are in ashford.gd; this file moves people, the light
## and the camera, and watches where the player walks.
##
## The time of day is kept in flags: "ash_won_lantern" (the afternoon has
## begun), "ash_jobs" (Tam, Tilly and Nell all seen: the sun's going down),
## "ash_evening" (the festival evening), "ash_lantern_duel" (midnight has
## begun; the old name, kept so saves and the Ledger still read it).

## The lane down to Tam's mill: off the ring road on the green's east side,
## out through the gap between the two cottages there, and up to a field
## gate at the edge of the village, where it runs on north-east over the
## fields (AshfordVillage.build_paths, lane_gate). Walking through the gate
## takes the player down to the mill (MillSet). (27 October, Gary: "it
## doesn't make sense where you go to get to Tam's, as it's right next to
## houses": the way down was a glowing spot by a cottage wall, a step off the
## green, where the old track ran in under two cottages' roofs.)
const LANE_MOUTH := Vector3(14.8, 0, -10.6)   # where it leaves the ring road
const LANE := Vector3(22.0, 0, -17.2)         # the gate
const LANE_R := 1.5
const LANE_DIR := Vector3(0.51, 0, -0.86)     # on through the gate, towards the mill
## Where they come back in from the mill: at the top of the lane by the
## green, facing it (further up, between the cottages, the game's camera
## behind them looked down through a cottage's thatch and lost them).
const LANE_BACK := Vector3(15.2, 0, -11.0)
## Where people stand, by the time of day (the rest stay put all day).
const CORIN_MORNING := Vector3(-8.6, 0, -2.4)
## "Over by the merchant carts": by the blue stall and its stacked crates.
const CORIN_CARTS := Vector3(-6.9, 0, -7.4)
const TILLY_MORNING := Vector3(5.2, 0, 8.4)
## "Near the well, Tilly is staring sadly at a flat, grey card."
const TILLY_WELL := Vector3(-7.4, 0, 6.1)
const TILLY_EVENING := Vector3(3.1, 0, 7.6)
## Tam behind the bread stall (the blue one) in the evening.
# (18 December, the evening review's 4: behind his stall's counter, the stall
# turned to face the green; it was (-3.4, -7.0), on the green's side of a
# stall that faced away from it. AshfordVillage builds the stall.)
const TAM_BREAD := Vector3(-4.33, 0, -9.68)   # (at -4.47 his hand went into the stall's post as he talked)
## And half a step back from the counter once the bread's handed over: he leant to it
## to give it, and his hands went into its edge as he talked (28 December).
const TAM_TALKS := Vector3(-4.27, 0, -9.84)
## How long the light takes to go (s): the sun goes down when the player
## finds Bram after the afternoon's jobs (his talk: "sunset"), so there's
## time first for another friendly game.
const SUNSET_SECS := 7.5
## The Objective lines (v7).
const FESTIVAL := "Explore Ashford and help prepare for the festival.\nOptional: challenge villagers to friendly card duels."
## Straight after the Lantern Duel, until Corin's told his news at the merchant
## carts (1 January 2027, Gary: the duel first, "then after the duel we can have
## the normal talk about the letter etc", and "12 yes": the critic's "after the
## first duel, show where a free game is"). The arrow's on him, and the lane to
## the mill waits for it (_corin_first).
## (The critic's read that night, its 1: Bram's last three boxes send him to Tam,
## so the objective owns up to both, in order; and "whenever you like" wasn't so,
## the game's offered once the letter's told.)
const CORIN_FIRST := "Corin first, by the merchant carts: he's bursting to tell you something. (Follow the arrow.)\nThen Tam, at his mill.\nOptional: Corin will give you a proper game there, once he's said his piece."
## Until Tam's been seen (29 October, Gary: "It's not clear for players how
## to get to Tam's mill"): where he is and the way there, and the way marked
## on the screen (WorldHUD.set_way: the signpost at the lane's mouth, then
## the field gate once they're in the lane).
const FESTIVAL_TAM := "Explore Ashford and help prepare for the festival.\nFind Tam at his mill. (Follow the arrow, or the light: the lane by the signpost, east of the green.)\nOptional: challenge villagers to friendly card duels."
## (1 November, Gary: "it says find Bram at the green lantern but he's still
## sat next to the pole": the Great Lantern is the pole, and Bram is on his
## stool beside it; the words say so now, and the arrow points at him)
## (8 November, Gary: Corin's evening can't be missed; until it's done Bram
## sends the player to him, so the words put Corin first.)
const EVENING_CORIN := "Enjoy the festival. Corin's gone off on his own, down by the mill race: find him. (Follow the arrow, or the light: the lane by the signpost, east of the green.)\nThen, before midnight, find Bram on his stool by the Great Lantern."
const SUN_GOING := "The sun's going down. Go back to Bram, on his stool by the Great Lantern."
## (17 December, the afternoon review's 7: by sundown he's hung lanterns on
## that pole and lit them at it; it needs no describing. The evening review's
## G1: nor in EVENING_CORIN and SUN_GOING)
const EVENING := "Enjoy the festival. Before midnight, find Bram on his stool by the Great Lantern."
## (17 December, the critic's 11, and yesterday evening's 11h: the objective
## names who's still to see. After Tam, nobody was named, and the sun goes
## down only once Tilly and Nell have both been seen; in the evening nothing
## sent the player back to Tam with Nell's message, and nothing to Hob.)
const LEFT_BOTH := "Tilly's by the well. Nell's on her bench beside it."
const LEFT_TILLY := "Tilly's by the well."
const LEFT_NELL := "Nell's on her bench by the well."
const TELL_TAM := "Tell Tam that Nell's waiting."
const HOB_OPTIONAL := "Optional: Hob's on the stall fence with three cards and nobody to play."


## What the objective says at this time of day, as things stand.
static func day_objective() -> String:
	match phase():
		"afternoon":
			if jobs_done():
				return SUN_GOING
			if not Game.flag("corin_letter"):
				return CORIN_FIRST
			if lane_pointed():
				return FESTIVAL_TAM
			if not Game.flag("ash_tam"):
				return FESTIVAL
			var left := LEFT_BOTH if not Game.flag("ash_tilly") and not Game.flag("ash_nell") else (LEFT_TILLY if not Game.flag("ash_tilly") else LEFT_NELL)
			return FESTIVAL.replace("\nOptional:", "\n" + left + "\nOptional:")
		"evening":
			var t := EVENING_CORIN if lane_pointed() else EVENING
			if Game.flag("nell_waiting") and not Game.flag("tam_dances"):
				t += "\n" + TELL_TAM
			if not Game.flag("beat_hob") and not Game.flag("hob_played"):
				t += "\n" + HOB_OPTIONAL
			return t
	return ""


## The objective set to the day's own (and remembered as the day's own, so
## that _watching keeps it up to date and leaves anything else alone).
static func set_day_objective(w: World) -> void:
	var t := day_objective()
	if t == "":
		return
	_set_objective(w, t)
	Game.set_flag("day_objective", t)


## Kept up to date while the day's own is what's showing (who's left changes
## as they're seen).
static func _refresh_objective(w: World) -> void:
	var now := String(Game.flag("objective", ""))
	if now != String(Game.flag("day_objective", "")) and now != "":
		return
	var t := day_objective()
	if t != "" and t != now:
		set_day_objective(w)


static func village(w: World) -> AshfordVillage:
	return w.get_meta("village") as AshfordVillage


static func coach(w: World) -> WorldCoach:
	return WorldCoach.of(w.hud)


## "morning" (to the Lantern Duel), "afternoon" or "evening".
static func phase() -> String:
	if not Game.flag("ash_won_lantern"):
		return "morning"
	if not Game.flag("ash_evening"):
		return "afternoon"
	return "evening"


## Tam, Tilly and Nell all seen (the afternoon's three jobs).
static func jobs_done() -> bool:
	return Game.flag("ash_tam") and Game.flag("ash_tilly") and Game.flag("ash_nell")


## Where someone stands at this time of day (npcs() and stage()).
static func spot(id: String) -> Vector3:
	var ph := phase()
	match id:
		"bram":
			return AshfordP1.STOOL + Vector3(0, 0, 0.16)
		"tam":
			return (TAM_TALKS if Game.flag("tam_bread") else TAM_BREAD) if ph == "evening" else MillSet.spot(MillSet.TAM)
		"corin":
			match ph:
				"morning":
					return CORIN_MORNING
				"afternoon":
					return CORIN_CARTS
			return MillSet.spot(MillSet.CORIN)
		"tilly":
			match ph:
				"morning":
					return TILLY_MORNING
				"afternoon":
					return TILLY_WELL
			return TILLY_EVENING
		"ned":
			return Vector3(-1.6, 0, -6.4)
		"hob":
			return Vector3(10.8, 0, 1.6)
		"nell":
			return AshfordP1.BENCH
	return Vector3.ZERO


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## Is someone down at the mill (its set stands far out past the village)?
static func at_mill(p: Vector3) -> bool:
	return p.x > MillSet.AT.x - 200.0


# ============================================================ the light ===

## Everyone and the light as this time of day has them (on arrival, after a
## game is loaded part-way through the day; again is harmless). `place`
## false keeps everyone where they are (straight after the opening:
## Ashford.resume).
static func stage(w: World, place := true) -> void:
	var v := village(w)
	if v == null or Game.flag("ash_lantern_duel"):
		return
	var ph := phase()
	v.set_daylight(0.0 if ph == "evening" else 1.0)
	# (a game picked up in the afternoon or evening: the mill's built with
	# the village, behind the black, not as the player turns down the lane)
	if ph == "afternoon" or ph == "evening":
		MillSet.build(v)
	if not Game.flag("ash_started"):
		return
	if place:
		for id in ["corin", "tilly", "tam"]:
			_to_spot(w, id)
	if ph == "evening":
		_sit_corin(w)
		if Game.flag("tam_dances"):
			_dancing(w)
		festival_loaf(w)
	lane_sign(w)
	if ph == "afternoon" or ph == "evening":
		set_day_objective(w)
	show_way(w)


## The way to the mill on the screen while there's someone to see down there
## and they're in the village: to the signpost at the lane's mouth, then
## (once they're nearer the gate than the green) to the field gate.
static func show_way(w: World) -> void:
	if w == null or w.hud == null:
		return
	if Game.flag("ash_lantern_duel"):
		w.hud.set_way(null, null)
		return
	var v := village(w)
	var p := w.player.global_position if w.player != null else Vector3.ZERO
	if at_mill(p):
		w.hud.set_way(null, null)
		return
	if phase() == "afternoon" and not Game.flag("corin_letter") and not jobs_done():
		# (1 January: his news first, at the merchant carts)
		var cb := Cine.body(w, "corin")
		if cb != null and _flat(p, cb.global_position) > 3.0:
			w.hud.set_way(w.cam, cb.global_position + Vector3(0, 0.2, 0), "Corin")
		else:
			w.hud.set_way(null, null)
		return
	if not lane_pointed():
		# the afternoon's jobs done, or the evening with nobody down the lane
		# (or nobody Bram has spoken of yet):
		# the arrow is on Bram, on his stool by the Great Lantern
		var bb := Cine.body(w, "bram")
		var to_bram := (phase() == "afternoon" and jobs_done()) or phase() == "evening"
		if to_bram and bb != null and not at_mill(bb.global_position) and _flat(p, bb.global_position) > 3.0:
			w.hud.set_way(w.cam, bb.global_position + Vector3(0, 0.2, 0), "Bram")
		else:
			w.hud.set_way(null, null)
		return
	var mouth := LANE_MOUTH
	mouth.y = v.height(mouth.x, mouth.z)
	var gate := LANE
	gate.y = v.height(gate.x, gate.z)
	var in_lane := _flat(p, gate) < _flat(mouth, gate) + 0.5 or _flat(p, mouth) < 2.0
	w.hud.set_way(w.cam, gate if in_lane else mouth, "Tam's mill" if phase() == "afternoon" else "Corin, at the mill race")


static func _set_objective(w: World, text: String) -> void:
	coach(w).objective("")
	Game.set_flag("objective", text)
	w.hud.set_objective(text)


## Someone straight to their spot for now: on the green's own ground, or on
## the mill set's floor.
static func _to_spot(w: World, id: String) -> void:
	var b := Cine.body(w, id)
	if b == null:
		return
	var at := spot(id)
	if at_mill(at):
		Cine.place(w, id, at, MillSet.spot(MillSet.ARRIVE))
	else:
		AshfordP1.put(w, id, at, Vector3.ZERO)


## Someone still to see down at the mill (Tam, until he's been seen; Corin,
## in the evening, until he has).
static func lane_wanted() -> bool:
	return (phase() == "afternoon" and not Game.flag("ash_tam") and bool(Game.flag("corin_letter"))) or (phase() == "evening" and not Game.flag("corin_pond"))


## Is the way to the mill pointed out: the Objective's words, the arrow, the
## light at the gate? (18 November, Gary: "Says about Corin at the mill before
## anyone has even mentioned anything shouldn't come up till Bram tells you".
## The evening's words, its arrow ("Corin, at the mill race") and the light
## over the lane were all up from the moment the sun went down, with nobody
## having said where he'd gone.) In the evening, only once Bram has said it
## ("bram_sent_corin": Ashford._bram_evening); until then the words and the
## arrow are Bram's, by the Great Lantern. The lane itself is open either
## way: someone who wanders down it finds Corin on the wall (lane_wanted).
static func lane_pointed() -> bool:
	if phase() == "evening" and not Game.flag("bram_sent_corin"):
		return false
	return lane_wanted()


## Back at the gate with nobody new to see: down to the mill again, or not.
## The lane to the mill before Corin's been heard at the carts (1 January 2027).
## The critic's read that night, its 3 and G2: he was let walk the whole lane to
## its gate and then sent all the way back, and the thought stopped him in full
## every time he tried it (four times in the bot's run). Now it's at the lane's
## mouth, by the signpost, as Bram's call is in the morning (AshfordP1.
## _toward_lane); said once as a box, a few steps back towards the green; and
## after that two words in passing that don't stop him. The gate itself still
## turns him round if he walks on to it: past it the village has no ground.
const CORIN_FIRST_THOUGHT := "[i](Corin said it won't keep. The mill will. Him first.)[/i]"
const CORIN_FIRST_AGAIN := "[i](Corin first.)[/i]"
const CORIN_FIRST_TOLD := "corin_first_told"


static func _corin_first(w: World, at_gate := false) -> void:
	var first: bool = not Game.flag(CORIN_FIRST_TOLD)
	Game.set_flag(CORIN_FIRST_TOLD)
	if not first and not at_gate:
		w.hud.dialogue.bark(w._speaker("player"), w._portrait("player"), CORIN_FIRST_AGAIN)
		return
	w._move_target = null
	var was_busy := w.busy
	w.busy = true
	if w.hud != null:
		w.hud.set_controls_visible(false)
	w.player.velocity = Vector3.ZERO
	w.player_doll.walking = false
	# a few steps back the way he came, towards the green
	var p := w.player.global_position
	var back := p + Vector3(-p.x, 0.0, -p.z).normalized() * 2.6
	back.y = village(w).height(back.x, back.z)
	w.staged_walk = true
	await Cine.path(w, "player", [back], 1.4)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	w.staged_walk = false
	var cb := Cine.body(w, "corin")
	if cb != null:
		Cine.look(w, "player", cb.global_position)
	if first:
		await w.run_steps([{"who": "player", "say": CORIN_FIRST_THOUGHT, "feel": "thinks"}], null)
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
		if w.hud != null:
			w.hud.dialogue.close()
	elif w.hud != null:
		w.hud.dialogue.bark(w._speaker("player"), w._portrait("player"), CORIN_FIRST_AGAIN)
	if w.hud != null:
		w.hud.set_controls_visible(true)
	w.busy = was_busy


static func _lane_go_again(w: World) -> bool:
	w._move_target = null
	Game.set_flag("lane_go", false)
	# the player stands still for the question (4 November, Gary: going back
	# to Tam's after the village "you go through the floor": the question
	# didn't take the controls, so a held key or the pad walked them on past
	# the gate, where the lane climbs and the village has no ground to stand
	# on, and the hillside rose over their head)
	var was_busy := w.busy
	w.busy = true
	if w.hud != null:
		w.hud.set_controls_visible(false)
	w.player.velocity = Vector3.ZERO
	w.player_doll.walking = false
	await w.run_steps([
		{"say": "[i](The lane runs on down to Tam's mill.)[/i]"},
		{"choice": ["Go down to the mill.", "Stay in the village."], "then": [[{"set": "lane_go"}], []]},
	], null)
	if is_instance_valid(w) and w.hud != null:
		w.hud.dialogue.close()
		w.hud.set_controls_visible(true)
	if is_instance_valid(w):
		w.busy = was_busy
	var go := bool(Game.flag("lane_go", false))
	Game.set_flag("lane_go", false)
	return go


## The signpost at the lane's mouth, and the glow at its gate while there's
## someone to see down there.
static func lane_sign(w: World) -> void:
	var v := village(w)
	var sign: Node3D = AshfordP1.meta(v, "lane_sign")
	if sign == null:
		sign = Node3D.new()
		sign.name = "MillLaneSign"
		v.get_meta("p1_root").add_child(sign)
		# at the lane's mouth, beside it, its board to the green
		var at := LANE_MOUTH + Vector3(LANE_DIR.z, 0, -LANE_DIR.x) * -1.15
		at.y = v.height(at.x, at.z)
		sign.position = at
		sign.rotation.y = atan2(-at.x, -at.z) - 0.35
		v.box(sign, Vector3(0.1, 1.5, 0.1), Vector3(0, 0.75, 0), v.mats.beam_v)
		v.box(sign, Vector3(0.75, 0.22, 0.04), Vector3(-0.3, 1.32, 0.05), v.mats.wood_h, Vector3(0, 0, 0.06))
		var label := Label3D.new()
		label.text = "TO THE MILL"
		label.font_size = 34
		label.pixel_size = 0.0034
		label.modulate = Color(0.16, 0.11, 0.07)
		label.outline_size = 0
		label.position = Vector3(-0.32, 1.32, 0.075)
		sign.add_child(label)
		v.set_meta("lane_sign", sign)
		lane_gate(v)
	var want := lane_pointed()
	var glow: Node3D = AshfordP1.meta(v, "lane_glow")
	if want and glow == null:
		var mark := Node3D.new()
		mark.name = "LaneMark"
		v.get_meta("p1_root").add_child(mark)
		var g := LANE
		g.y = v.height(g.x, g.z) + 0.15
		mark.position = g
		v.set_meta("lane_glow", AshfordP1.light_up(v, mark, Vector3.ZERO, 0.9))
		v.set_meta("lane_mark", mark)
		# and a soft pillar of light over the gate, seen over the roofs from
		# the green (29 October, as Solhaven marks where the story goes next)
		_beacon(mark)
	elif not want and glow != null:
		if is_instance_valid(glow):
			glow.queue_free()
		var mk = AshfordP1.meta(v, "lane_mark")
		if mk != null and is_instance_valid(mk):
			(mk as Node).queue_free()
		v.remove_meta("lane_glow")
		v.remove_meta("lane_mark")


## A soft pillar of light standing over `parent`, slowly turning and
## breathing, so the place can be found from anywhere in the village.
static func _beacon(parent: Node3D) -> void:
	var b := Node3D.new()
	b.name = "Beacon"
	parent.add_child(b)
	var glow := func(alpha: float, energy: float) -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(1.0, 0.85, 0.45, alpha)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		m.emission_enabled = true
		m.emission = Color(1.0, 0.85, 0.45)
		m.emission_energy_multiplier = energy
		return m
	var p := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.45
	cm.bottom_radius = 0.85
	cm.height = 10.0
	cm.cap_top = false
	cm.cap_bottom = false
	p.mesh = cm
	p.material_override = glow.call(0.16, 1.1)
	p.position.y = 5.0
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.add_child(p)
	var tw := b.create_tween().set_loops() if b.is_inside_tree() else null
	if tw == null:
		b.tree_entered.connect(func() -> void:
			var t2 := b.create_tween().set_loops()
			t2.tween_property(b, "scale", Vector3(0.82, 1.0, 0.82), 1.2).set_trans(Tween.TRANS_SINE)
			t2.tween_property(b, "scale", Vector3.ONE, 1.2).set_trans(Tween.TRANS_SINE), CONNECT_ONE_SHOT)
	else:
		tw.tween_property(b, "scale", Vector3(0.82, 1.0, 0.82), 1.2).set_trans(Tween.TRANS_SINE)
		tw.tween_property(b, "scale", Vector3.ONE, 1.2).set_trans(Tween.TRANS_SINE)


## The field gate where the lane leaves the village: two posts, the
## five-barred gate swung open against the field side, and a run of
## post-and-rail either side.
static func lane_gate(v: AshfordVillage) -> void:
	if AshfordP1.meta(v, "lane_gate") != null:
		return
	var g := Node3D.new()
	g.name = "MillLaneGate"
	v.get_meta("p1_root").add_child(g)
	var at := LANE
	at.y = v.height(at.x, at.z)
	g.position = at
	g.rotation.y = atan2(LANE_DIR.x, LANE_DIR.z)   # local +Z up the lane
	var wood: Material = v.mats.beam_v
	var rail: Material = v.mats.wood_h
	for sx in [-1.2, 1.2]:
		v.box(g, Vector3(0.16, 1.35, 0.16), Vector3(sx, 0.67, 0), wood)
	# the gate, open: hinged on the left post, swung back along the lane
	var gate := Node3D.new()
	g.add_child(gate)
	gate.position = Vector3(-1.12, 0, 0)
	gate.rotation.y = deg_to_rad(-100.0)
	for k in 5:
		v.box(gate, Vector3(2.1, 0.07, 0.05), Vector3(1.08, 0.3 + k * 0.2, 0), rail)
	v.box(gate, Vector3(0.09, 1.0, 0.07), Vector3(0.05, 0.62, 0), rail)
	v.box(gate, Vector3(0.09, 1.0, 0.07), Vector3(2.1, 0.62, 0), rail)
	v.box(gate, Vector3(2.3, 0.06, 0.05), Vector3(1.08, 0.7, 0), rail, Vector3(0, 0, 0.42))
	# a run of post and rail either side of it
	for run in [[Vector3(-1.2, 0, 0), Vector3(-3.4, 0, -0.2)], [Vector3(1.2, 0, 0), Vector3(3.4, 0, -0.2)]]:
		var a: Vector3 = run[0]
		var b: Vector3 = run[1]
		var mid := (a + b) * 0.5
		var L := a.distance_to(b)
		var yaw := atan2(-(b.z - a.z), b.x - a.x)
		v.box(g, Vector3(0.14, 1.1, 0.14), b + Vector3(0, 0.55, 0), wood)
		for h in [0.45, 0.85]:
			v.box(g, Vector3(L, 0.08, 0.06), mid + Vector3(0, h, 0), rail, Vector3(0, yaw, 0))
	# nobody walks on down the lane on their own feet: past the gate the lane
	# climbs and the village has no ground to stand on, so a solid wall just
	# beyond it (and along the fence) stops free walking there; the way to
	# the mill is to_mill()'s own walk through it (4 November, Gary: "you go
	# through the floor")
	var yaw_lane := atan2(LANE_DIR.x, LANE_DIR.z)
	v.solid_box(at + LANE_DIR * 2.2 + Vector3(0, 1.5, 0), Vector3(14.0, 3.0, 0.4), yaw_lane)
	v.set_meta("lane_gate", g)


# ============================================================= watching ===

## While the player is free in Ashford before midnight: Corin calls them over
## the moment the crate's down; the lane takes them down to the mill; once
## the afternoon's jobs are done the sun goes down when they come back to the
## Lantern; and in the evening Tilly comes running with her card. Started on
## every arrival in Ashford before midnight.
static func watch(w: World) -> void:
	if w.has_meta("day_watch"):
		return
	w.set_meta("day_watch", true)
	# (1 November) the people on the green get on with their afternoon
	AshfordLife.start(w)
	# (17 December, the critic's Prologue 3: and talk as the player passes)
	overhearing(w)
	await _watching(w)
	# (midnight, or the village left: the way to the mill goes)
	if is_instance_valid(w) and w.hud != null:
		w.hud.set_way(null, null)


# ================================================= things left about ===

## The things left about the green for the player to find (17 December,
## Gary's "do all the suggestions": the critic's answer to "is there anything
## we could add for the player to do"). Each glows while it's there to be
## used; walked up to and tapped (or E, or A), it plays its scene. None is
## asked for by the objective, and none is in the way.
static func _things(w: World, ph: String) -> void:
	var v := village(w)
	if v == null:
		return
	var base := Vector3(0, v.height(0, 0), 0)
	# Bram's riddle, on the barrel by his stool: the afternoon, till it's solved
	# (used from wherever he can stand within reach of it: Bram's stool is on one side)
	# (17 December, the critic's 3: the riddle and the cellar stay until
	# midnight, not sundown: both are a pace or a door from the man whose talk
	# ends the afternoon)
	_thing(w, "riddle", ph != "morning" and not Game.flag("bram_riddle"), AshfordP1.meta(v, "p1_riddle"),
		Vector3.INF, 1.3, 0.34, _riddle)
	# the winners' names on the hoist's stake: from the afternoon, till his own is cut
	_thing(w, "names", ph != "morning" and not Game.flag("name_cut"), AshfordP1.meta(v, "p1_names"),
		base + AshfordP1.HOOK_STAND, 1.3, 0.34, _names)
	# the inn's door: the barrel in the cellar that "wants moving" (Bram, at breakfast)
	_thing(w, "cellar", ph != "morning" and not Game.flag("cellar_marks"), _inn_door_mark(v),
		Vector3.INF, 1.5, 0.5, cellar_barrel)
	# (17 December, the critic's Prologue 9: his second riddle, after sundown,
	# once the first is solved: "He's never left two in a day.")
	_thing(w, "riddle2", ph == "evening" and Game.flag("bram_riddle") and not Game.flag("bram_riddle2"), AshfordP1.meta(v, "p1_riddle"),
		Vector3.INF, 1.3, 0.34, _riddle2)
	# (the critic's Prologue 11: Maudie at her bakery door, the afternoon)
	# (1 January 2027: once Corin's told his news at the carts. The duel comes
	# first now, and "Off to the city, my Corin" was his to say)
	var maudie_on: bool = ph == "afternoon" and not Game.flag("maudie_door") and bool(Game.flag("corin_letter"))
	_thing(w, "maudie", maudie_on, _maudie_mark(w) if maudie_on else null,
		Vector3.INF, 1.6, 0.3, _maudie_door)
	# (the afternoon review's 6: at the stall after Corin's wall, minding it)
	var maudie_eve: bool = ph == "evening" and Game.flag("maudie_minds") and Game.flag("corin_button") and not Game.flag("maudie_after_wall")
	_thing(w, "maudie_eve", maudie_eve, _maudie_mark(w) if maudie_eve else null,
		Vector3.INF, 1.6, 0.3, _maudie_stall)
	# (the critic's Prologue 7: Mr Hendry on his chair, counting roofs: put
	# there, and taken away at sundown, as the time of day has it)
	_hendry_place(w, ph)
	var hendry_on: bool = ph == "afternoon" and not Game.flag("hendry_met") and Cine.body(w, "hendry") != null
	_thing(w, "hendry", hendry_on, _hendry_mark(w) if hendry_on else null,
		Vector3.INF, 1.7, 0.3, _hendry)


static func _thing(w: World, id: String, on: bool, target, stand: Vector3, reach: float, glow_size: float, act: Callable) -> void:
	var key := "thing_" + id
	var u = AshfordP1.meta(w, key)
	if not on or target == null or not is_instance_valid(target):
		if u != null and is_instance_valid(u):
			if is_instance_valid(u.glow):
				u.glow.queue_free()
			u.queue_free()
		if w.has_meta(key):
			w.remove_meta(key)
		return
	if u != null and is_instance_valid(u):
		return
	var v := village(w)
	var nu := AshfordP1.Use.new()
	nu.name = "Thing_" + id
	nu.w = w
	nu.target = target
	nu.reach = reach
	nu.stand = stand
	nu.glow = AshfordP1.light_up(v, target, Vector3.ZERO, glow_size)
	nu.only_free = true
	w.add_child(nu)
	w.set_meta(key, nu)
	nu.used.connect(func() -> void:
		if is_instance_valid(nu.glow):
			nu.glow.queue_free()
		nu.queue_free()
		w.remove_meta(key)
		# (the scene has him from here: nothing else is used meanwhile)
		w.busy = true
		w.cine = true
		w._move_target = null
		w._talk_target = null
		w.hud.set_controls_visible(false)
		# (a press asked for inside the scene takes the objective's line, and
		# leaves it empty: the day's own goes back after)
		var day_objective := String(Game.flag("objective", ""))
		await act.call(w)
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
		w.hud.dialogue.close()
		if day_objective != "" and String(Game.flag("objective", "")) == "":
			# (the day's own as things now stand, if it was the day's own: what's
			# left may have changed in the scene)
			if day_objective == String(Game.flag("day_objective", "")):
				set_day_objective(w)
			else:
				_set_objective(w, day_objective)
		await AshfordP1.home(w, 0.8)
		w.end_cine()
		AshfordP1.controls_on(w)
		w.busy = false)


## A mark on the inn's door for its glow (the door's own node is the inn's).
static func _inn_door_mark(v: AshfordVillage) -> Node3D:
	var n: Node3D = AshfordP1.meta(v, "inn_door_mark")
	if n != null and is_instance_valid(n):
		return n
	var front := InnRooms.inn_front(v)
	n = Node3D.new()
	n.name = "InnDoorMark"
	v.add_child(n)
	var door: Vector3 = front.door
	var out: Vector3 = front.out
	n.global_position = Vector3(door.x, v.height(door.x, door.z) + 1.1, door.z) + out * 0.35
	v.set_meta("inn_door_mark", n)
	return n


## The barrel in the cellar (17 December, the critic's night review, 17).
## At breakfast Bram said there's a barrel in the cellar wants moving; in the
## afternoon the inn's door glows, and behind it the player is at the cask
## that stands against the old timber. He presses and holds it, two seconds,
## and walks it aside: knife cuts in the wood, in rows. Twenty-two. Nothing
## explains them: that's Bram's, on the worst night of the story ("Twenty-two
## marks. One for every roof in Ashford."), and at his stool he says only
## "Twenty-two. I know how many. Put the barrel back." The cask is back in
## its place when the cellar is next seen.
const CELLAR_SHIFT := Vector3(0.4, 0, 0.78)     # how far the cask is walked: out from the wall, and along it (m, the cellar's measure)


static func cellar_barrel(w: World) -> void:
	var v := village(w)
	await Cine.fade(w, 1.0, 0.6)
	var r: Dictionary = AshfordNight.cellar(v)
	var root: Node3D = r.root
	var cask: Node3D = r.cask
	var cask_home := cask.position
	var back_at := w.player.global_position
	AshfordP1.go_inside(v)
	# (everything here is in the cellar's own measure: x east from its middle,
	# z south, the floor at 0. The room is 6.5 by 5.5: the timber is on the
	# west wall at x -3.2, from z 1.05 to 2.17; the cask stands in front of it
	# at (-2.65, 1.6); the south wall is at z 2.75, a cask's width beyond; the
	# barrels on their sides run up the west wall north of z 0.7; the stairs
	# and the door are east. The first staging measured from the cask in the
	# world's axes and took the room for bigger than it is: its camera stood
	# outside the south wall, the cask was walked into that wall, and the
	# player stood between the camera and the marks.)
	var at := func(x: float, y: float, z: float) -> Vector3: return root.to_global(Vector3(x, y, z))
	var c := cask.global_position
	# daylight down the stairs from the door, and a little of it thrown back
	# off the flags onto the timber
	var day := OmniLight3D.new()
	day.light_color = Color(0.86, 0.9, 1.0)
	day.light_energy = 2.6
	day.omni_range = 9.0
	day.shadow_enabled = true
	root.add_child(day)
	day.position = Vector3(2.3, 2.1, 0.2)
	var fill := OmniLight3D.new()
	fill.light_color = Color(1.0, 0.86, 0.66)
	fill.light_energy = 1.1
	fill.omni_range = 4.0
	root.add_child(fill)
	fill.position = Vector3(-1.6, 1.4, 1.5)
	var stand: Vector3 = at.call(-1.85, 0.0, 1.75)
	AshfordP1.put(w, "player", at.call(-0.45, 0.0, 1.35), c)
	# from the north, along the wall: his side to the camera, the cask beyond
	# his hands, the timber edge-on at the picture's right (its cuts can't be
	# read from here: they're the next shot's)
	Cine.shot(w, at.call(-1.9, 1.5, -0.5), at.call(-2.45, 0.8, 1.65), 42.0)
	await Cine.fade(w, 0.0, 0.7)
	await Cine.path(w, "player", [stand], 1.1)
	Cine.look(w, "player", c)
	await Cine.wait(w, 0.3)
	await AshfordP1.use(w, cask, "move_barrel", 0.0, Vector3.INF, 0.5, 2.0)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	# both hands to it, and walked aside on its rim: out from the wall and
	# along it, into the corner
	# (his hands on its top rim, on a holder that goes with the cask and
	# doesn't turn with it: gripping the cask itself, his arms followed the
	# grips round as it rolled on its rim, one of them behind his back)
	var pf = w.player_doll
	var hold := Node3D.new()
	root.add_child(hold)
	hold.position = cask_home
	var gl := Node3D.new()
	var gr := Node3D.new()
	hold.add_child(gl)
	hold.add_child(gr)
	# (on the side of the rim that's towards him, from the first: they were put
	# to its east side and hopped round to him as it began to roll. 29 December)
	var grips := func() -> Vector3:
		var away := w.player.global_position - hold.global_position
		away.y = 0.0
		if away.length() < 0.01:
			return Vector3.ZERO
		away = away.normalized()
		var side := away.cross(Vector3.UP)
		gl.position = away * 0.27 + side * 0.15 + Vector3(0, AshfordVillage.BARREL_HALF - 0.02, 0)
		gr.position = away * 0.27 - side * 0.15 + Vector3(0, AshfordVillage.BARREL_HALF - 0.02, 0)
		return away
	grips.call()
	if pf is Figure3D:
		(pf as Figure3D).reach(gl, gr, 0.35)
	await Cine.wait(w, 0.4)
	Sfx.prop("crate_lift", -2.0, 0.7)
	# (he stays where he is and turns with it, his hands kept on the side of
	# the rim that's towards him: walked alongside, he faced the way he
	# walked, and the rim was behind his shoulder)
	var turn0 := cask.rotation.y
	var roll := w.create_tween()
	roll.tween_method(func(u: float) -> void:
		if not is_instance_valid(cask) or not is_instance_valid(hold) or not is_instance_valid(w) or w.player == null:
			return
		var p := cask_home + CELLAR_SHIFT * u
		cask.position = p
		cask.rotation.y = turn0 + 2.6 * u
		hold.position = p
		var away: Vector3 = grips.call()
		if pf is Figure3D and away != Vector3.ZERO:
			(pf as Figure3D).face(-away, w.cam), 0.0, 1.0, 1.5).set_trans(Tween.TRANS_SINE)
	await roll.finished
	Sfx.prop("crate_set", -4.0, 0.8)
	if pf is Figure3D:
		(pf as Figure3D).let_go(0.3)
	AshfordP1._free_after(hold, 0.5)
	# the timber it stood against, and what's cut into it, as he sees it
	Cine.look(w, "player", at.call(-3.16, 0.9, 1.55))
	# (from just north of where he stands: he doesn't step aside any more, and
	# from behind him the picture was his elbow)
	Cine.move(w, at.call(-1.9, 1.2, 0.95), at.call(-3.16, 1.0, 1.6), 1.4, 50.0)
	await Cine.wait(w, 1.5)
	Game.set_flag("cellar_marks")
	await w.run_steps(w.area.CELLAR_SEEN, null)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	w.hud.dialogue.close()
	await Cine.fade(w, 1.0, 0.6)
	# out again, the cask where the night will want it
	cask.position = cask_home
	day.queue_free()
	fill.queue_free()
	InnRooms.outside(v)
	var front := InnRooms.inn_front(v)
	AshfordP1.put(w, "player", back_at, back_at + (front.out as Vector3) * 3.0)
	w.cam.fov = World.CAM_FOV
	w._focus = w._cam_focus_target()
	w._place_camera()
	Game.save_game()
	await Cine.fade(w, 0.0, 0.7)


## Bram's riddle: the cards on the barrel, one turn to win.
static func _riddle(w: World) -> void:
	await _barrel_riddle(w, w.area.RIDDLE_BEFORE, {"v1": true, "id": "bram_riddle", "name": "Bram's riddle"}, w.area.RIDDLE_WON)
	# (17 December, the critic's 2: he's just done a Shift in front of Bram,
	# so Bram's memory of what one is isn't said again in Tam's game: it's
	# filed in How to Duel as it would have been)
	if Game.flag("bram_riddle") and not Game.learned("shift"):
		Game.learn("shift", "Shift", DuelTutor.WHO, DuelScreen.SHIFT_SAID)


## One of Bram's riddles on the barrel by his stool: to the barrel, his face
## over the cards, the thought, the board, and his words if it's solved.
static func _barrel_riddle(w: World, before: Array, duel: Dictionary, won: Array) -> void:
	var v := village(w)
	var top: Node3D = AshfordP1.meta(v, "p1_riddle")
	var at: Vector3 = top.global_position
	# to the barrel's end (whichever is nearer), Bram on his stool beyond it,
	# and the camera across the barrel from Bram: the cards in the middle of
	# the picture, his face over them, the player standing at its edge. (The
	# first shot looked down on the barrel's top from beside the player, and
	# all it had of Bram was his knees.)
	var bb := Cine.body(w, "bram")
	var to_bram := (bb.global_position - at) if bb != null else Vector3(0.9, 0, -0.95)
	to_bram.y = 0.0
	to_bram = to_bram.normalized()
	var perp := to_bram.cross(Vector3.UP)
	var from := w.player.global_position
	if (from - at).dot(perp) < 0.0:
		perp = -perp
	var stand := at + perp * 0.9
	stand.y = v.height(stand.x, stand.z)
	if Vector2(from.x - stand.x, from.z - stand.z).length() > 0.25:
		await Cine.path(w, "player", [stand], 1.2)
	# (high enough, and tilted enough, that the barrel's top is above the
	# talk box: level with their faces, the cards were behind his own words)
	var cam := at - to_bram * 1.9
	cam.y = v.height(cam.x, cam.z) + 2.0
	var look := at + to_bram * 0.45
	look.y = v.height(at.x, at.z) + 0.76
	Cine.shot(w, cam, look, 46.0)
	Cine.look(w, "player", at)
	Cine.look(w, "bram", at)
	# (the words are ashford.gd's, where the voice sheet finds them)
	await w.run_steps(before + [
		{"duel": duel, "win": won, "lose": []},
	], null)


## The winners' names on the stake; and his own cut under them, if he likes,
## by pressing and holding the board.
static func _names(w: World) -> void:
	var v := village(w)
	var nb: Node3D = AshfordP1.meta(v, "p1_names")
	var base := Vector3(0, v.height(0, 0), 0)
	# beside the board, not in front of it: the camera's south-west of it, and
	# from in front his back was all the picture had while he read
	# (near enough to put a knife to it: crouched at 0.45 and 0.53 his arm came a
	# hand's length short. 28 December)
	var stand := base + AshfordP1.STAKE + NAMES_STAND
	var at := nb.global_position
	# (17 December, the critic's 4: in, until the board is a third of the
	# picture, so the names can be read on a phone)
	Cine.shot(w, at + Vector3(-0.8, 0.55, 1.1), at + Vector3(0, 0.0, 0), 34.0)
	await Cine.path(w, "player", [stand], 1.2)
	Cine.look(w, "player", at)
	# down on a knee to read them (they're cut low on the stake): standing,
	# his shadow lay across the board and the names couldn't be read, and the
	# picture, level with the board, had him from the belt down. (It was back
	# on his heels: from there his arm wouldn't reach the board. 28 December)
	var pf = w.player_doll
	if pf is Figure3D:
		(pf as Figure3D).kneel(0.5, NAMES_LEAN, false, true)
		_shadow(pf as Figure3D, false)   # (his shadow lay right across the names again)
	await Cine.wait(w, 0.5)
	if pf is Figure3D:
		_hand_on_knee(pf as Figure3D)
	Game.set_flag("pole_read")
	await w.run_steps(w.area.NAMES_READ, null)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	if not Game.flag("name_cutting"):
		if pf is Figure3D:
			_hand_off_knee(pf as Figure3D)
			(pf as Figure3D).release(0.5)
			_shadow(pf as Figure3D, true)
		return
	Game.set_flag("name_cutting", false)
	w.hud.dialogue.close()
	# (18 December, the evening review's 1: the bar under the last "CORIN",
	# where his name goes, and his letters come up as it fills)
	var slot := AshfordP1.name_slot(v)
	# (28 December: with a knife. His letters came up under an empty hand)
	var knife := await _knife_out(w, pf as Figure3D, nb) if pf is Figure3D else {}
	AshfordP1.name_line_held(w, slot)
	await AshfordP1.use(w, slot, "cut_name", 0.0, Vector3.INF, 0.12, 2.0)
	if is_instance_valid(slot):
		slot.queue_free()
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	await AshfordP1.cut_name(w)
	Game.set_flag("name_cut")
	Game.save_game()
	await Cine.wait(w, 0.4)
	await _knife_away(w, knife)
	await w.run_steps(w.area.NAMES_CUT, null)
	if is_instance_valid(w) and w.is_inside_tree():
		w.hud.dialogue.close()
	if pf is Figure3D:
		_hand_off_knee(pf as Figure3D)
		(pf as Figure3D).release(0.5)
		await Cine.wait(w, 0.6)      # (up off his knee, and then the step: 29 December, he was stood up in one frame)
		# (the evening review's 1: standing, his shadow fell across the board
		# and the new name: up, and a step back from it, out of its light)
		await Cine.path(w, "player", [stand + Vector3(0.5, 0, 0.36)], 0.9)
		_shadow(pf as Figure3D, true)


## His own knife, for his name: out of his belt and its point to the board, and
## on from letter to letter as they're cut (KNIFE_TIP is where the blade ends, from
## the handle's middle; KNIFE_HOLD, how it lies in his palm: along his fingers, the
## blade on past them). Whatever his arm does, it's the point that's kept to the
## work: where it was drawn is read back and the hand moved by what it's out.
const KNIFE_TIP := Vector3(0.128, 0, 0)
const KNIFE_HOLD := Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(0.0, 0.016, 0.072))
const KNIFE_BELT := Vector3(-0.17, -0.06, 0.1)     # (off his hips, in his own frame)

static func _knife_out(w: World, f: Figure3D, nb: Node3D) -> Dictionary:
	var at := Node3D.new()
	at.name = "KnifeHand"
	w.add_child(at)
	var belt := func() -> Vector3: return f.to_world(f.to_own(f.bone_pos("Hips")) + KNIFE_BELT * f.stature())
	at.global_position = belt.call()
	f._reach("right", at, 0.3)
	await Cine.wait(w, 0.32)
	if not is_instance_valid(f) or not is_instance_valid(nb):
		return {}
	var kn: Node3D = AshfordNight._knife()
	var held: Node3D = AshfordNight._in_hand(f, kn, "right", KNIFE_HOLD)
	f.curl("right", 1.45, 0.12)
	# the blade in at a slant from his right, the back of his hand up and out
	var b := nb.global_basis.orthonormalized()
	var along := (b * KNIFE_IN).normalized()
	f.palm("right", (b.y - along * b.y.dot(along)).normalized().rotated(along, deg_to_rad(KNIFE_ROLL)), 0.4, 0.0, false, along)
	var k := {"f": f, "at": at, "held": held, "knife": kn, "on": true, "belt": belt, "tip": [Vector3.INF]}
	var seen := func() -> void:
		if is_instance_valid(kn) and kn.is_inside_tree():
			(k.tip as Array)[0] = kn.global_transform * KNIFE_TIP
	f._skel.skeleton_updated.connect(seen)
	k["seen"] = seen
	_knife_work(w, nb, k)
	await Cine.wait(w, 0.45)
	return k

## (28 December: looked for among nine hundred ways of holding it, from three places
## to kneel, for one that's easy on every joint. Straight on to the board, palm
## down, his forearm was rolled 64 degrees further than one goes.) In the
## board's own frame: the way the blade points, and the palm's turn about it.
const KNIFE_IN := Vector3(-0.8, 0.0, -1.0)
const KNIFE_ROLL := 240.0
const NAMES_STAND := Vector3(0.28, 0, 0.5)
const NAMES_LEAN := 0.6


static func _knife_work(w: World, nb: Node3D, k: Dictionary) -> void:
	var at: Node3D = k.at
	var t := 0.0
	var from := at.global_position
	var off := Vector3.ZERO     # (from the point's place to the hand's)
	while bool(k.on) and is_instance_valid(w) and w.is_inside_tree() and is_instance_valid(nb) and is_instance_valid(at):
		var dt := w.get_process_delta_time()
		t += dt
		# the letter he's at: down it and up, a stroke at a time, and in and out of the wood
		var want := nb.to_global(AshfordP1.name_point(nb) + Vector3(sin(t * 5.0) * 0.006, sin(t * 9.0) * 0.011, 0.002 + 0.003 * maxf(0.0, sin(t * 9.0 + 1.6))))
		var tip: Vector3 = (k.tip as Array)[0]
		if tip != Vector3.INF:
			off += (at.global_position - tip - off) * minf(1.0, dt * 22.0)
		at.global_position = from.lerp(want + off, smoothstep(0.0, 0.45, t))
		await w.get_tree().process_frame


static func _knife_away(w: World, k: Dictionary) -> void:
	if k.is_empty() or not is_instance_valid(k.f):
		return
	k.on = false
	var f: Figure3D = k.f
	if is_instance_valid(k.at):
		var back := w.create_tween()
		back.tween_property(k.at, "global_position", (k.belt as Callable).call(), 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await back.finished
	if is_instance_valid(f):
		if f._skel.skeleton_updated.is_connected(k.seen):
			f._skel.skeleton_updated.disconnect(k.seen)
		f.curl("right", 0.0, 0.25)
		f.palm("right", Vector3.ZERO, 0.3)
		f._reach("right", null, 0.3)
	if is_instance_valid(k.held):
		(k.held as Node).queue_free()
	if is_instance_valid(k.at):
		w.get_tree().create_timer(0.6, false).timeout.connect((k.at as Node).queue_free)


## Whether someone casts a shadow.
static func _shadow(f: Figure3D, on: bool) -> void:
	for mi: GeometryInstance3D in f.find_children("*", "GeometryInstance3D", true, false):
		if on and mi.has_meta("shadow_was"):
			mi.cast_shadow = mi.get_meta("shadow_was")
			mi.remove_meta("shadow_was")
		elif not on and not mi.has_meta("shadow_was") and mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			mi.set_meta("shadow_was", mi.cast_shadow)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Crouched, their left hand on that knee (27 December: left to the clip it hung
## through the thigh). release() and let_go() give it back.
const KNEE_OVER := 0.085    # the hand's middle over the knee's joint (a grown-up's m)
static func _hand_on_knee(f: Figure3D, secs := 0.35) -> void:
	var m := Node3D.new()
	m.name = "OnKnee"
	f.carry(m, Vector3.ZERO)
	# (with it as they go down and get up, however quickly that is)
	var follow := func() -> void:
		m.position = f.to_own(f.bone_pos("LeftLeg")) + Vector3(0.0, KNEE_OVER, -0.03) * f.stature()
	follow.call()
	f._reach("left", m, secs)
	f.palm("left", Vector3.DOWN, secs, 0.6, true, Vector3(-0.25, 0, 1).normalized())
	while is_instance_valid(m) and is_instance_valid(f) and m.name == "OnKnee":
		follow.call()
		await f.get_tree().process_frame


static func _hand_off_knee(f: Figure3D, secs := 0.3) -> void:
	var m := f._pivot.get_node_or_null("OnKnee") as Node3D
	if m == null:
		return
	if f._reach_target("left") == m:
		f._reach("left", null, secs)
		f.palm("left", Vector3.ZERO, secs)
	m.name = "OffKnee"
	AshfordP1._free_after(m, secs + 0.2)


static func _watching(w: World) -> void:
	while is_instance_valid(w) and w.is_inside_tree():
		await w.get_tree().create_timer(0.15, false).timeout
		if not is_instance_valid(w) or not w.is_inside_tree() or Game.flag("ash_lantern_duel"):
			break
		if not Game.flag("ash_started") or w.hud == null:
			continue
		if w.busy or w.cine or w.hud.menu_open() or w._talk_target != null:
			continue
		var p := w.player.global_position
		var ph := phase()
		# (17 December, the critic's 12: what Corin's button is, once he's back
		# from the mill race on the green, not the instant he stands up)
		if Game.flag("button_note_due") and not at_mill(p):
			Game.set_flag("button_note_due", false)
			w.busy = true
			await Cine.say(w, "", w.area.BUTTON_NOTE)
			if not is_instance_valid(w) or not w.is_inside_tree():
				break
			w.busy = false
			continue
		_things(w, ph)
		if ph != "morning":
			_refresh_objective(w)
			show_way(w)
			# (and the light at the lane's gate, once Bram has said where Corin is)
			if (AshfordP1.meta(village(w), "lane_glow") != null) != lane_pointed():
				lane_sign(w)
		if ph == "morning":
			if not Game.flag("corin_met") and w._npc_by_id("corin") != null:
				w._talk(w._npc_by_id("corin"))
			continue
		# (1 January 2027: the lane waits for Corin's news, and says so at its
		# mouth, not at its gate: _corin_first)
		if ph == "afternoon" and not Game.flag("corin_letter"):
			if not AshfordP1._toward_lane(p):
				w.set_meta("corin_first_armed", true)
			elif w.get_meta("corin_first_armed", true) and _flat(p, LANE) >= LANE_R:
				w.set_meta("corin_first_armed", false)
				await _corin_first(w)
				continue
		# the gate: once through it they're on their way down; back from the
		# mill they must walk off from it before it can take them again, and
		# with nobody new to see down there it asks first (27 October, Gary:
		# walking towards the houses after Tam's talk played it all again)
		var at_gate := _flat(p, LANE) < LANE_R
		if not at_gate:
			if _flat(p, LANE) > LANE_R + 1.2:
				w.set_meta("lane_armed", true)
		elif w.get_meta("lane_armed", true):
			w.set_meta("lane_armed", false)
			if ph == "afternoon" and not Game.flag("corin_letter"):
				await _corin_first(w, true)
				continue
			if lane_wanted() or await _lane_go_again(w):
				await to_mill(w)
			continue
		if ph == "afternoon":
			# the jobs done: the sun goes down when they find Bram (his talk)
			if jobs_done() and String(Game.flag("objective", "")) != SUN_GOING:
				set_day_objective(w)
			continue
		# the evening: Tilly runs up with her card the first time they're near
		if not Game.flag("tilly_thanks"):
			var tb := Cine.body(w, "tilly")
			var near_other: bool = w._near != null and String(w._near.def.id) != "tilly"
			if tb != null and not near_other and _flat(p, tb.global_position) < 5.5:
				w._talk(w._npc_by_id("tilly"))
	if is_instance_valid(w):
		w.remove_meta("day_watch")


# ======================================================== after the duel ===

## The cheer from the green (the children's: it's the winner they cheer);
## Corin can't believe it, then takes it badly (25 October, Gary: he was
## cheering his own loss; 27 October: the jolt of surprise looked scared, so
## now he just sags, beaten, held while he yields, and off it comes as he
## walks away).
static func after_lantern(w: World) -> void:
	w.cine = true
	for k in AshfordP1.KIDS:
		Cine.hop(w, String(k[0]), 0.2)
	AshfordP1.two_shot(w, "player", "corin", 3.4, 1.5, 36.0)
	var cf = Cine.fig(w, "corin")
	if cf is Figure3D:
		# (27 October, Gary: the recoil read as "more scared than defeated":
		# a beat of disbelief, then he sags, head down, shoulders gone,
		# held while he yields, and off as he walks away)
		await Cine.wait(w, 0.45)
		(cf as Figure3D).slump(0.85, 1.4)
		await Cine.wait(w, 1.2)
	else:
		await Cine.wait(w, 1.2)
	Cine.look(w, "corin", w.player.global_position)


## Corin wades off into the crowd towards the merchant carts, still
## complaining about losing (Gary's direction, 24 October).
##
## (1 November, Gary: "Corin's message about the wind should be him
## shouting it to everyone, not saying it, and his body should look like
## he's shouting it"; and the line "gets skipped really quickly": it was a
## passing remark that went by itself after a second and a half.) He gets a
## few strides off, stops, turns to the whole green, hands cupped round his
## mouth, and bellows it; the line waits for a tap like any other; then off
## he goes to the carts.
static func corin_off(w: World) -> void:
	var v := village(w)
	var to := CORIN_CARTS
	to.y = v.height(to.x, to.z)
	var cf = Cine.fig(w, "corin")
	var cb := Cine.body(w, "corin")
	if cf is Figure3D:
		(cf as Figure3D).release(0.3)   # (the defeat pose, off as he goes)
	var way := AshfordP1.round_lantern(w, cb.global_position, to)
	# a few strides along the way
	var first: Vector3 = way[0]
	var d := first - cb.global_position
	d.y = 0.0
	var stop := cb.global_position + d.normalized() * minf(2.6, d.length() * 0.6)
	stop = Cine.off_blockers(w, stop)
	stop.y = v.height(stop.x, stop.z)
	await Cine.path(w, "corin", [stop], 1.6)
	# turned to the green, hands to his mouth, chest out: a shout for everyone
	var green := Vector3(0.0, stop.y, 0.0)
	var crowd_dir := (green - stop)
	crowd_dir.y = 0.0
	crowd_dir = crowd_dir.normalized() if crowd_dir.length() > 0.5 else d.normalized()
	Cine.look(w, "corin", stop + crowd_dir * 4.0)
	var hands: Array = []
	if cf is Figure3D:
		var fig := cf as Figure3D
		await Cine.wait(w, 0.35)
		var head := Cine.head(w, "corin")
		var across := crowd_dir.cross(Vector3.UP).normalized()
		for sd in [-1.0, 1.0]:
			var hn := Node3D.new()
			w.add_child(hn)
			hn.global_position = head + crowd_dir * 0.13 + across * sd * 0.07 + Vector3(0, -0.1, 0)
			hands.append(hn)
		# (his left hand on his left side: across is his right)
		fig.palm("left", Vector3.ZERO, 0.2)
		fig.reach(hands[0], hands[1], 0.3)
	var mid := stop + crowd_dir * 1.2
	Cine.shot(w, AshfordP1.clear_cam(w, [mid + crowd_dir.cross(Vector3.UP) * 3.2 + Vector3(0, 1.4, 0), mid - crowd_dir.cross(Vector3.UP) * 3.2 + Vector3(0, 1.4, 0),
		stop + crowd_dir * 3.4 + Vector3(0, 1.3, 0)], stop + Vector3(0, 1.4, 0), ["corin", "player", "bram"]), stop + Vector3(0, 1.45, 0), 38.0)
	for k in AshfordP1.KIDS:
		Cine.look(w, String(k[0]), stop)
	w.shake(0.04)
	await w.hud.dialogue.say(w._speaker("corin") + " (shouting)", w._portrait("corin"), "[b]I only lost because of the WIND! It took the card clean out of my hand, everyone saw it![/b]")
	w.hud.dialogue.close()
	if cf is Figure3D:
		(cf as Figure3D).let_go(0.3)
	for hn in hands:
		(hn as Node).queue_free()
	Cine.path(w, "corin", AshfordP1.round_lantern(w, stop, to), 1.6)
	await Cine.wait(w, 0.6)


## Bram turns to the player, looking rather pleased.
static func bram_pleased(w: World) -> void:
	Cine.look(w, "bram", w.player.global_position)
	Cine.look(w, "player", Cine.body(w, "bram").global_position)
	AshfordP1.two_shot(w, "player", "bram", 3.2, 1.45, 34.0)
	await Cine.wait(w, 0.5)


## (He gives you a knowing smile.)
static func bram_smile(w: World) -> void:
	var bf = Cine.fig(w, "bram")
	if bf is Figure3D:
		(bf as Figure3D).act("talk", 0.8)
	await Cine.wait(w, 0.7)


## The afternoon begins: everyone answers, Bram goes back to his stool,
## Tilly goes and sits by the well with her grey card, the lane's sign
## lights, and the player has the village.
static func afternoon(w: World) -> void:
	var v := village(w)
	Game.save_game()
	AshfordP1.mute_all_but(w, [])
	AshfordP1.bram_to_stool(w)
	var tb := Cine.body(w, "tilly")
	if tb != null and _flat(tb.global_position, TILLY_WELL) > 0.5:
		var to := TILLY_WELL
		to.y = v.height(to.x, to.z)
		Cine.path(w, "tilly", AshfordP1.round_lantern(w, tb.global_position, to), 1.1)
	lane_sign(w)
	set_day_objective(w)
	show_way(w)
	await AshfordP1.home(w, 0.9)
	AshfordP1.controls_on(w)
	w.busy = false
	watch(w)


# ============================================================== the mill ===

## Down the lane to the mill: Tam by the wheel in the afternoon (his letter,
## his friendly game), Corin on the race wall in the evening. The player
## walks up to them, they talk, and it's back up the lane to the green.
static func to_mill(w: World) -> void:
	var v := village(w)
	var m := MillSet.build(v)
	var evening := phase() == "evening"
	var who := "corin" if evening else "tam"
	if Cine.body(w, who) == null:
		return
	w.busy = true
	w.cine = true
	w._move_target = null
	w._talk_target = null
	w.hud.set_controls_visible(false)
	coach(w).light("")
	# on through the gate and away up the lane as the picture goes
	if _flat(w.player.global_position, LANE) < LANE_R + 0.5:
		Cine.path(w, "player", [LANE + LANE_DIR * 3.0], 1.3)
		await Cine.fade(w, 1.0, 0.9)
	else:
		await Cine.fade(w, 1.0, 0.6)
	MillSet.enter(w)
	MillSet.lamps(v, evening)
	# (the arrow to the gate is for the village: at the mill it pointed back
	# up the lane, "Tam's mill · 668 m", with Tam in front of them)
	w.hud.set_way(null, null)
	if evening and not Game.flag("corin_pond"):
		# (1 November, Gary: the evening with Corin as a film, not a
		# conversation from behind the player's back)
		await _corin_pond_film(w, m)
		return
	var arrive: Vector3 = m.arrive
	_to_spot(w, who)
	if evening:
		_sit_corin(w)
	var them: Vector3 = Cine.body(w, who).global_position
	Cine.place(w, "player", arrive, them)
	if evening:
		_corin_eyes(w, arrive)
	else:
		Cine.look(w, who, arrive)
	var root: Node3D = m.root
	var cam := root.to_global(Vector3(-11.5, 4.4, 24.0))
	Cine.shot(w, cam, arrive + Vector3(0, 1.0, 0), 48.0)
	await Cine.fade(w, 0.0, 0.8)
	# walk up to them
	AshfordP1.controls_on(w)
	if evening:
		_set_objective(w, "Find Corin by the mill race.")
	else:
		coach(w).objective("mill_tam")
	await AshfordP1.walk_room(w, m, cam, func(q: Vector3) -> bool: return _flat(q, them) < 1.75)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	coach(w).objective("")
	w.hud.set_objective("")
	w.hud.set_controls_visible(false)
	Cine.look(w, "player", them)
	if evening:
		_corin_eyes(w, w.player.global_position)
	else:
		Cine.look(w, who, w.player.global_position)
	if evening:
		_mill_two_shot(w, "corin")
	else:
		AshfordP1.two_shot(w, "player", who, 3.4, 1.45, 36.0)
	var n = w._npc_by_id(who)
	if n != null:
		n.doll.set_marker("")
		await w.run_steps(n.def.talk, n)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	w.hud.dialogue.close()
	# back up the lane
	await Cine.fade(w, 1.0, 0.7)
	MillSet.leave(w)
	if evening:
		_corin_up(w)
		var cf = Cine.fig(w, "corin")
		if cf is Figure3D:
			(cf as Figure3D).stand(0.0)
	back_on_green(w)
	stage(w)
	await Cine.fade(w, 0.0, 0.7)
	AshfordP1.controls_on(w)
	w.busy = false


## Corin's evening by the mill race as a film (1 November, Gary: "the whole
## time you and Corin are talking in the evening you can just see the black
## of the player: I want this whole scene animated and more story film than
## just a conversation", the music "more serious" while they talk, and
## "Corin halfway through what he's sitting on"). The music goes quiet and
## serious; the mill at night from across the meadow, the wheel turning, the
## lanterns on the race wall and Corin alone on it, small; nearer, his coat
## folded beside him and a card turning over in his fingers; the player
## comes down along the bank to him and sits on the wall beside him. Then
## the talk, each line from in front of whoever speaks (PondDirector), with
## the two of them together between; his button; and as it ends he looks
## back at the water and the player gets up and leaves him to it. Corin's
## body stays square on the wall throughout (he'd been turned on it to face
## the player as they came, and his legs went into the stone).
static func _corin_pond_film(w: World, m: Dictionary) -> void:
	var v := village(w)
	var root: Node3D = m.root
	Music.play(["corin_evening", "river_farewell", "dawn_after"], 2.5, true)
	_to_spot(w, "corin")
	_sit_corin(w)
	var cb := Cine.body(w, "corin")
	var seat := cb.global_position
	var fwd := Vector3.LEFT   # (he faces the meadow, his back to the race)
	var along := Vector3.BACK # (along the wall, the way the player comes)
	var beside := seat + along * 0.78
	var arrive: Vector3 = m.arrive
	Cine.place(w, "player", arrive, beside)
	# his coat folded on the wall beside him, and a card in his fingers
	var coat := Node3D.new()
	coat.name = "CorinsCoat"
	coat.set_meta("p1_prop", true)
	root.add_child(coat)
	var blue := StandardMaterial3D.new()
	blue.albedo_color = Color(0.18, 0.24, 0.42)
	blue.roughness = 1.0
	v.box(coat, Vector3(0.36, 0.07, 0.26), Vector3.ZERO, blue)
	v.box(coat, Vector3(0.34, 0.05, 0.24), Vector3(0.0, 0.055, 0.0), blue, Vector3(0, 0.1, 0))
	# (on the wall's middle, beside him: he sits towards its meadow edge)
	coat.global_position = seat - along * 0.5 + Vector3(0.0, 0.535, 0)
	coat.global_position.x = MillSet.spot(RACE_WALL.get_center()).x
	var cf = Cine.fig(w, "corin")
	var card := Node3D.new()
	card.name = "SignedCard"
	card.set_meta("p1_prop", true)
	var cardm := StandardMaterial3D.new()
	cardm.albedo_color = Color(0.86, 0.8, 0.66)
	cardm.roughness = 0.8
	v.box(card, Vector3(0.063, 0.088, 0.003), Vector3.ZERO, cardm)
	w.set_meta("signed_card", card)
	if cf is Figure3D:
		_card_in_his(cf as Figure3D, card, 0.01)
	else:
		w.add_child(card)
	_boxes_off(w, coat)
	# the mill at night across the meadow: the windows lit, the wheel turning
	var est_a := root.to_global(Vector3(-9.5, 1.4, 15.5))
	var est_b := root.to_global(Vector3(-8.0, 1.8, 12.5))
	var look_a := seat + Vector3(0.0, 1.2, -2.0)
	Cine.shot(w, est_a, look_a, 46.0)
	await Cine.fade(w, 0.0, 1.2)
	await Cine.drift(w, est_a, est_b, look_a, seat + Vector3(0, 0.9, 0), 4.2, 44.0)
	# nearer: Corin alone on the wall, the card turning in his hand
	var near_cam := seat + fwd * 2.3 - along * 1.3 + Vector3(0, 1.0, 0)
	Cine.shot(w, near_cam, seat + Vector3(0, 0.75, 0), 34.0)
	var turning := [true]
	_card_turns(w, card, turning)
	Cine.drift(w, near_cam, seat + fwd * 1.9 - along * 0.9 + Vector3(0, 0.9, 0), seat + Vector3(0, 0.75, 0), seat + Vector3(0, 0.8, 0), 3.0, 32.0)
	await Cine.wait(w, 2.6)
	# the player comes down the bank to him, and sits on the wall beside him
	var stand_at := beside + fwd * 0.55
	Cine.shot(w, seat + fwd * 4.2 + along * 2.4 + Vector3(0, 1.5, 0), (seat + arrive) * 0.5 + Vector3(0, 0.9, 0), 40.0)
	var walk_done := [false]
	var walking := func() -> void:
		await Cine.path(w, "player", [stand_at], 1.4)
		walk_done[0] = true
	walking.call()
	var t := 0.0
	while not walk_done[0] and t < 14.0:
		await w.get_tree().process_frame
		t += w.get_process_delta_time()
		var pp := w.player.global_position
		w.cam.look_at(pp + Vector3(0, 1.0, 0) + (seat - pp) * 0.25, Vector3.UP)
	if not is_instance_valid(w):
		return
	Cine.look(w, "player", seat)
	# a two-shot as they sit: the pair on the wall, the race and the lit
	# mill behind them
	_pond_shot(w, "", seat, beside, fwd, along)
	# (8 November: their hands at rest on their thighs, and the wall solid to
	# them, as Corin's are: the sat clip's arms hang, down into the stone)
	var pfig = w.player_doll
	if pfig is Figure3D:
		(pfig as Figure3D).hands_off([_wall_box()])
	await AshfordP1.sit_down(w, "player", beside, fwd, 0.5, 0.6, true)
	await Cine.wait(w, 0.5)
	turning[0] = false
	var n = w._npc_by_id("corin")
	if n != null:
		n.doll.set_marker("")
		w.director = func(who: String) -> void:
			_pond_shot(w, who, seat, beside, fwd, along)
		await w.run_steps(n.def.talk, n)
		w.director = Callable()
		corin_grin(w)   # (however it ended)
		Music.hold_off()
		Ambience.low_to = 1.0
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	w.hud.dialogue.close()
	# he looks back at the water; the player gets up and leaves him to it
	if cf is Figure3D:
		(cf as Figure3D).unpinch("right", 0.3)
		if not ((cf as Figure3D).seat >= 0.0):
			AshfordP1.sit_down(w, "corin", seat, fwd, 0.5, 0.5)
	if is_instance_valid(card):
		card.queue_free()
	_pond_shot(w, "", seat, beside, fwd, along)
	await Cine.wait(w, 0.8)
	await AshfordP1.stand_up(w, "player", 0.5)
	if pfig is Figure3D and is_instance_valid(pfig):
		(pfig as Figure3D).hands_off([])
	Cine.path(w, "player", [beside + fwd * 1.4 + along * 1.2, arrive], 1.3)
	Cine.drift(w, seat + fwd * 3.6 - along * 1.0 + Vector3(0, 1.1, 0), seat + fwd * 4.4 - along * 1.6 + Vector3(0, 1.6, 0),
		seat + Vector3(0, 0.8, 0), seat + Vector3(0, 0.9, 0), 3.5, 38.0)
	await Cine.wait(w, 2.6)
	await Cine.fade(w, 1.0, 1.0)
	MillSet.leave(w)
	_corin_up(w)
	if is_instance_valid(coat):
		coat.queue_free()
	if cf is Figure3D:
		(cf as Figure3D).stand(0.0)
	back_on_green(w)
	stage(w)
	w.resume_music()
	await Cine.fade(w, 0.0, 0.7)
	AshfordP1.controls_on(w)
	w.busy = false


## The painted card in Corin's fingers as he sits: his forearm on his thigh, the
## card stood up in them for him to look at, the thumb on its face (27 December: it lay on a palm held out,
## his thumb and fingers up through it, and spun on its own; AshfordP1._fingers).
const CARD_SAT := [Vector2(-0.0155, -0.0093), 0.192, 1.049, Vector3(0.236, -0.524, -0.132)]
const CARD_SAT_AT := [0.468, 0.9035, -0.0286, Vector3(-0.2, 0.135, 0.0)]


static func _card_in_his(f: Figure3D, card: Node3D, secs: float) -> void:
	f.carry(card, f.hold_point(CARD_SAT_AT[0], CARD_SAT_AT[1]) + Vector3(float(CARD_SAT_AT[2]) * f.stature(), 0, 0))
	card.rotation = CARD_SAT_AT[3]
	AshfordP1._fingers(f, card, "right", CARD_SAT, secs, false, false, 0.003)


## ... turned a little one way and the other to the light while `state[0]`
## holds, his hand with it.
static func _card_turns(w: World, card: Node3D, state: Array) -> void:
	var t := 0.0
	var from := card.rotation
	while state[0] and is_instance_valid(card) and is_instance_valid(w):
		t += w.get_process_delta_time()
		card.rotation = from + Vector3(sin(t * 0.8) * 0.1, sin(t * 1.3) * 0.22, 0.0)
		await w.get_tree().process_frame
	if is_instance_valid(card) and is_instance_valid(w) and AshfordP1.meta(w, "signed_card") == card:
		AshfordP1.hand_tween(card).tween_property(card, "rotation", from, 0.4).set_trans(Tween.TRANS_SINE)


## His card boxes off his hip and on his folded coat while he's sat on the wall
## (27 December: they hung where his hand rests, and it was 3 cm into them for
## the whole of the evening), and on their strap again when he's up (_boxes_on).
static func _boxes_off(w: World, coat: Node3D) -> void:
	var cf = Cine.fig(w, "corin")
	if not (cf is Figure3D):
		return
	var b := (cf as Figure3D).model.find_child("CardBoxes", true, false) as Node3D
	if b == null:
		return
	var ba := b.get_parent()
	w.set_meta("corin_boxes", b)
	b.reparent(coat, false)
	if ba is BoneAttachment3D:
		(ba as Node).queue_free()
	# (on their sides, the strap across)
	b.position = Vector3(0.03, 0.12, 0.02)
	b.rotation = Vector3(PI * 0.5, 0.35, 0.0)


static func _boxes_on(w: World) -> void:
	var b = AshfordP1.meta(w, "corin_boxes")
	var cf = Cine.fig(w, "corin")
	if b == null or not is_instance_valid(b) or not (cf is Figure3D):
		return
	w.remove_meta("corin_boxes")
	AshfordP1.attach(cf, "Hips", b as Node3D, AshfordP1.HIP_BOXES, AshfordP1.HIP_BOXES_ROT)


## The pond's shots, by who's speaking: in front of Corin for his lines,
## in front of the player for theirs and their choices, low and a little to
## the side so the other's shoulder is at the edge; the two of them together
## from in front for anything else, and every few lines for a breath.
## Each shot drifts a little as the line plays.
static func _pond_shot(w: World, who: String, seat: Vector3, beside: Vector3, fwd: Vector3, along: Vector3) -> void:
	# (27 December: not while Corin's hand is on the hero's collar. The two of
	# them are held in one picture from "Hold still" till he lets go, whoever
	# speaks: cut from one to the other, there'd be nothing between them)
	if w.has_meta("corin_collar_hand"):
		return
	var n: int = w.get_meta("pond_lines", 0) + 1
	w.set_meta("pond_lines", n)
	# (their heads where they are now: sat, or Corin stood for his button)
	var ch := Cine.head(w, "corin") if Cine.body(w, "corin") != null else seat + Vector3(0, 1.12, 0)
	var ph := Cine.head(w, "player")
	var mid := (ch + ph) * 0.5
	var pos: Vector3
	var look: Vector3
	var fov := 30.0
	if who == "corin" and n % 4 != 0:
		pos = ch + fwd * 1.45 + along * 0.55 + Vector3(0, -0.12, 0)
		look = ch + Vector3(0, -0.04, 0)
	elif (who == "player" or who == "?") and n % 4 != 0:
		pos = ph + fwd * 1.45 - along * 0.55 + Vector3(0, -0.12, 0)
		look = ph + Vector3(0, -0.04, 0)
	else:
		pos = mid + fwd * 2.7 + Vector3(0, -0.15, 0)
		look = mid + Vector3(0, -0.2, 0)
		fov = 36.0
	var to := pos + fwd * -0.12 + Vector3(0, 0.02, 0)
	Cine.drift(w, pos, to, look, look, 6.0, fov)


## The race wall Corin sits on in the evening, in the mill set's own frame
## (MillSet.build: the low wall along the west bank, its meadow face at x
## 0.75, its top 0.5 m up), and where his hips sit on it: towards its meadow
## edge, the way anyone sits on a wall, so the thighs reach out over the
## edge and the shins hang down clear of its face (6 November, Gary: "his
## legs also go through the wall"; on the wall's middle the backs of his
## knees were on its edge and the calves against the stone).
const RACE_WALL := AABB(Vector3(0.75, 0.0, 4.5), Vector3(0.5, 0.5, 6.0))
const CORIN_SEAT := Vector3(0.9, 0, 7.0)


## Corin on the race wall, his back to the water, facing the meadow, his
## hands at rest on it (_corin_rests).
static func _sit_corin(w: World) -> void:
	var cb := Cine.body(w, "corin")
	if cb == null or not at_mill(cb.global_position):
		return
	var seat := MillSet.spot(CORIN_SEAT)
	AshfordP1.sit_down(w, "corin", seat, Vector3.LEFT, 0.5, 0.0)
	_corin_rests(w)


## The wall in the world (an AABB), for Figure3D.hands_off.
static func _wall_box() -> AABB:
	return AABB(MillSet.spot(RACE_WALL.position), RACE_WALL.size)


## Corin's hands while he sits on the wall (6 November, Gary: "When you meet
## Corin in evening his hands look through the wall he is sitting on": his
## sitting clip's arms hang at his sides, which on a wall top is down into
## the stone). The hand on the player's side rests flat on the wall's top
## beside his hip, the other (the card in it) in his lap on his thigh; the
## wall is a solid to his hands besides (Figure3D.hands_off), so nothing he
## does with them goes into it. _corin_up gives them back.
static func _corin_rests(w: World, secs := 0.0) -> void:
	var cf = Cine.fig(w, "corin")
	if not (cf is Figure3D):
		return
	var fig := cf as Figure3D
	if fig.seat < 0.0:
		return
	var top := MillSet.spot(RACE_WALL.end).y
	fig.hands_off([_wall_box()])
	var old = AshfordP1.meta(w, "pond_CorinRestL")
	if old != null and is_instance_valid(old):
		(old as Node).queue_free()
	var mark := Node3D.new()
	mark.name = "CorinRestL"
	w.add_child(mark)
	w.set_meta("pond_CorinRestL", mark)
	# (their own frame: x their left, z ahead; the player sits on his left)
	var s := fig.stature()
	var l: Vector3 = fig.to_world(WALL_REST[0] * s)
	l.y = top + 0.035 * s
	_hand_to(w, fig, "left", mark, l, secs)
	fig.palm_round("left", Vector3.DOWN, maxf(secs, 0.01), 1.0, true, WALL_REST[1])
	fig.elbow("left", WALL_REST[2] * s, maxf(secs, 0.01))
	fig._reach("left", mark, maxf(secs, 0.01))
	# (the other has the card in it, or it's just a hand, on his thigh. Held out
	# palm up with nothing in it, it looked like asking for something)
	if fig.pinching("right") == null:
		_corin_spare_hand(w, fig, maxf(secs, 0.01))


## A hand's mark put at `to`, from where the hand is reaching now, over `secs`
## (a reach given a new target is there in one frame).
static func _hand_to(w: World, fig: Figure3D, side: String, mark: Node3D, to: Vector3, secs: float) -> void:
	var was := fig._reach_target(side)
	if was == null or secs <= 0.05:
		mark.global_position = to
		return
	mark.global_position = was.global_position
	mark.create_tween().tween_property(mark, "global_position", to, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## How his hands rest and what they do on the wall (27 December, Gary, the
## fourth time of Corin's arm: "Arm is still twisted in a weird way"). They'd
## been placed by eye; read as a doctor would (tests/arm_limits.gd), the hand
## with the card was turned a third of a right angle past where a palm turns up,
## and the one on his thigh was bent sideways at the wrist by 45. These were
## searched for: the ones that ask nothing of an arm it doesn't do. In his own
## frame (x to his left, y up, z ahead; m, to his size): where the hand is, the
## way its fingers point, where the elbow's drawn to, and the way its palm faces.
const WALL_REST := [Vector3(0.26, 0.0, 0.04), Vector3(0.37, 0, 0.93), Vector3(0.17, 0.59, -0.64)]
## ... and his far hand on his thigh.
const SPARE_FINGERS := Vector3(0.15, 0, 0.99)
const SPARE_ELBOW := Vector3(-0.48, 0.18, -0.01)
const CLOSE_ELBOW := Vector3(0.65, 0.15, 0.07)   # (his near hand on his own leg)


static func _corin_spare_hand(w: World, fig: Figure3D, secs: float) -> void:
	AshfordP1.lap_hands(w, "corin", ["right"], secs, "thigh", Vector3.INF, SPARE_FINGERS)
	fig.elbow("right", SPARE_ELBOW * fig.stature(), secs)


## Up off the wall: the hands his own again, the wall no solid to them.
static func _corin_up(w: World) -> void:
	_boxes_on(w)
	var cf = Cine.fig(w, "corin")
	if cf is Figure3D:
		var fig := cf as Figure3D
		fig.let_go(0.0)
		fig.elbow("left", Vector3.INF, 0.01)
		fig.elbow("right", Vector3.INF, 0.01)
		fig.palm("left", Vector3.ZERO, 0.0)
		fig.palm("right", Vector3.ZERO, 0.0)
		fig.hands_off([])
		fig.eyes_on(null)
	for nm in ["CorinRestL"]:
		if not w.has_meta("pond_" + nm):
			continue
		var old = w.get_meta("pond_" + nm)
		if old != null and is_instance_valid(old):
			(old as Node).queue_free()
		w.remove_meta("pond_" + nm)


## Is Corin sat on the race wall?
static func _corin_on_wall(w: World) -> bool:
	var cf = Cine.fig(w, "corin")
	var cb := Cine.body(w, "corin")
	return cf is Figure3D and (cf as Figure3D).seat >= 0.0 and cb != null and at_mill(cb.global_position)


## Corin looks at something from the wall: with his head, not his whole body
## (a turn of the body on the seat swung his legs round into the stone: 6
## November, Gary, "his legs also go through the wall when he turns to you").
## Standing, he turns as anyone does.
static func _corin_eyes(w: World, at: Vector3) -> void:
	if _corin_on_wall(w):
		(Cine.fig(w, "corin") as Figure3D).eyes_on(at + Vector3(0, 1.1, 0) if at.y < Cine.body(w, "corin").global_position.y + 0.5 else at)
	else:
		Cine.look(w, "corin", at)


## A beat on the wall: he looks away, out over the meadow on the side away
## from the player, and back to them, his head turning and his body still.
static func _corin_beat(w: World) -> void:
	var fig := Cine.fig(w, "corin") as Figure3D
	var cb := Cine.body(w, "corin")
	var to_p := w.player.global_position - cb.global_position
	to_p.y = 0.0
	var away := cb.global_position + fig.facing() * 3.0 - to_p.normalized() * 2.0
	fig.eyes_on(away + Vector3(0, 0.9, 0))
	await Cine.wait(w, 0.8)
	fig.eyes_on(Cine.head(w, "player"))
	await Cine.wait(w, 0.5)
	# (and his head's his own again: it goes to whoever's talking)
	fig.eyes_on(null)


## The two of them on the race wall's side of the meadow, from the south
## west (looking north east, away from the village's land).
static func _mill_two_shot(w: World, who: String) -> void:
	var a := w.player.global_position
	var b := Cine.body(w, who).global_position
	var mid := (a + b) * 0.5
	Cine.shot(w, mid + Vector3(-1.6, 1.3, 3.4), mid + Vector3(0.2, 1.0, 0), 36.0)


## The player back on the green at the top of the lane, the game's camera
## behind them again (behind the black).
static func back_on_green(w: World) -> void:
	AshfordP1.put(w, "player", LANE_BACK, Vector3.ZERO)
	w.set_meta("lane_armed", false)   # (they walk off from the gate before it takes them again)
	var pf = w.player_doll
	if pf is Figure3D:
		(pf as Figure3D).release(0.0)
		(pf as Figure3D).let_go(0.0)
	w.cam.fov = World.CAM_FOV
	w.end_cine()
	w._focus = w._cam_focus_target()
	w._place_camera()


# =============================================================== sunset ===

## The sun drops behind the mill, the lanterns are lit one by one along the
## eaves and Ned's fiddle starts up properly: the green from the south as the
## light goes, and the evening's people go to their places behind it.
static func sunset(w: World) -> void:
	var v := village(w)
	await Cine.begin(w)
	coach(w).light("")
	w.hud.set_objective("")
	var top: Vector3 = v.great_lantern_top if v.great_lantern_top != Vector3.ZERO else Vector3(0, 8.0, 0)
	# (17 December, the critic's 7: if his three are up and dark, the green
	# waits for them: the light goes and nothing comes on, until his hand)
	if Game.flag("p1_hung") and not Game.flag("p1_lit"):
		for g in ["lantern", "bulb", "window"]:
			v.set_lamp_hold(g, 0.0)
	Cine.drift(w, Vector3(5.5, 2.4, 15.5), Vector3(3.6, 3.1, 13.2), top * 0.4, top * 0.55, SUNSET_SECS + 1.5, 50.0)
	var tw := w.create_tween()
	tw.tween_method(func(k: float) -> void:
		if is_instance_valid(v):
			v.set_daylight(k), 1.0, 0.0, SUNSET_SECS).set_trans(Tween.TRANS_SINE)
	await tw.finished
	await Cine.wait(w, 1.0)
	await Cine.fade(w, 1.0, 0.6)
	# (17 December, the night review's 21: the three he hung that morning are
	# his to light, as the rest of the green's come on by themselves)
	if Game.flag("p1_hung") and not Game.flag("p1_lit"):
		await AshfordP1.light_three(w)
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
	for g in ["lantern", "bulb", "window"]:
		v.set_lamp_hold(g, 1.0)
		await Cine.fade(w, 1.0, 0.6)
	Game.set_flag("ash_evening")
	Game.save_game()
	for id in ["tam", "corin", "tilly"]:
		_to_spot(w, id)
	festival_loaf(w)
	if not w.get_meta("bram_seated", false):
		AshfordP1.bram_sit(w)
	lane_sign(w)
	AshfordP1.put(w, "player", Vector3(1.2, 0, 6.2), Vector3.ZERO)
	w.cam.fov = World.CAM_FOV
	# (Bram first: his words are what send them to Corin at the mill race,
	# lane_pointed; until 18 November the evening's words said so from the start)
	set_day_objective(w)
	await Cine.overlay(w).bars(false)
	w.end_cine()
	w._focus = w._cam_focus_target()
	w._place_camera()
	await Cine.fade(w, 0.0, 0.8)
	AshfordP1.controls_on(w)
	w.busy = false


# ============================================================ the evening ===

## Gary's festival loaf (27 October) and the piece Tam tears off it.
const LOAF_MODEL := "res://assets/models/ashford/festival_loaf.glb"
const LOAF_PIECE_MODEL := "res://assets/models/ashford/loaf_piece.glb"
## The loaf has a little round table of its own beside Tam at the bread stall
## (the stall's counter is full of Gary's bowls and jars): where it stands,
## from Tam's evening spot, and how high and wide its top is.
const LOAF_TABLE := Vector3(0.910, 0, 0.35)
const LOAF_TABLE_H := 0.82
const LOAF_TABLE_R := 0.36
const LOAF_SCALE := 0.55


## The festival loaf on its table by the bread stall, all evening (it's what
## Tam's selling, and the first loaf off the stone is torn from it).
static func festival_loaf(w: World) -> void:
	var v := village(w)
	if v == null or v.has_meta("festival_loaf") or not ResourceLoader.exists(LOAF_MODEL):
		return
	var g := Node3D.new()
	g.name = "LoafTable"
	var at := loaf_table(v)
	g.position = at
	v.add_child(g)
	var stall := _bread_stall(v)
	# (18 December, the evening review's 4, Gary's yes: on the stall's own
	# counter, on the seller's half that the model leaves bare, in front of
	# where Tam stands: no round table of its own in front of the stall)
	var board_y := LOAF_TABLE_H
	if stall != null:
		g.rotation.y = stall.rotation.y
		board_y = LOAF_TABLE_H - 0.04
	else:
		# a round table on one leg, and a bread board on it (a cloth round the
		# edge was tried: in the lantern light it read as a pale plastic rim)
		v.cyl(g, 0.07, 0.1, LOAF_TABLE_H, Vector3(0, LOAF_TABLE_H * 0.5, 0), v.mats.wood, 10)
		v.cyl(g, 0.22, 0.26, 0.05, Vector3(0, 0.025, 0), v.mats.wood, 12)
		v.cyl(g, LOAF_TABLE_R, LOAF_TABLE_R, 0.045, Vector3(0, LOAF_TABLE_H, 0), v.mats.wood_h, 20)
		v.solid_round(at, LOAF_TABLE_R + 0.1)
	# the bread board, on the counter or the table
	v.cyl(g, 0.24, 0.24, 0.022, Vector3(0, board_y + 0.034, 0), v.mats.wood, 16)
	var loaf: Node3D = (load(LOAF_MODEL) as PackedScene).instantiate()
	loaf.name = "FestivalLoaf"
	loaf.scale = Vector3.ONE * LOAF_SCALE
	loaf.position = Vector3(0, board_y + 0.045, 0)
	loaf.rotation.y = 2.4
	g.add_child(loaf)
	for mi: MeshInstance3D in loaf.find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	v.set_meta("festival_loaf", loaf)
	# (17 December, the afternoon review's 5: a stall, not one loaf on a
	# pedestal: small loaves round the board, crust up)
	# (on the counter: in a row along it either side of the board, the
	# stall's own axes, g turned with it)
	for k in STALL_LOAVES.size():
		var a := float(STALL_LOAVES[k])
		var sl := _roll()
		g.add_child(sl)
		if stall != null:
			sl.position = COUNTER_ROLLS[k] + Vector3(0, board_y - 0.017, 0)
		else:
			sl.position = Vector3(cos(a) * 0.29, LOAF_TABLE_H + 0.023, sin(a) * 0.29)
		sl.rotation.y = a * 1.7


## Where the small loaves sit round the board on the loaf's table (radians).
const STALL_LOAVES := [0.5, 1.6, 2.7, 4.6, 5.6]
## On the counter, in the stall's own axes from the board: along it.
const COUNTER_ROLLS := [Vector3(0.33, 0, 0.02), Vector3(-0.31, 0, -0.03), Vector3(0.56, 0, 0.07), Vector3(-0.53, 0, 0.05), Vector3(0.45, 0, -0.14)]
## Where the bread board stands on the blue stall's counter, in the stall's
## own axes (its front, the panelled side, is +z; the seller stands at -z,
## the green's side), and how high the counter's top is.
const COUNTER_AT := Vector3(-0.85, 0, -0.3)
const COUNTER_TOP := 0.94


## Tam's bread stall (the blue-awninged one), or null without it.
static func _bread_stall(v: AshfordVillage) -> Node3D:
	if v == null or v.stalls.size() < 2 or not is_instance_valid(v.stalls[1]):
		return null
	return v.stalls[1] as Node3D


## The loaf's "table": below the board by LOAF_TABLE_H (where everything on
## the board is placed from): on the stall's counter, or the old round table.
static func loaf_table(v: AshfordVillage) -> Vector3:
	var stall := _bread_stall(v)
	if stall != null:
		var p := stall.to_global(COUNTER_AT + Vector3(0, COUNTER_TOP, 0))
		return p - Vector3(0, LOAF_TABLE_H, 0)
	var at := TAM_BREAD + LOAF_TABLE
	at.y = v.height(at.x, at.z)
	return at


## A small whole loaf, crust up (the stall's rolls, the afternoon review's 5:
## the torn piece's crumb read as white lumps at phone size).
static func _roll() -> Node3D:
	var n := Node3D.new()
	n.name = "Roll"
	AshfordNight._loaf(n)
	n.scale = Vector3.ONE * 0.62
	n.set_meta("p1_prop", true)
	return n


## The piece of bread Tam hands over: Gary's model, or (without it) a round of crust.
static func _bread_piece() -> Node3D:
	var bread := Node3D.new()
	bread.name = "Bread"
	if ResourceLoader.exists(LOAF_PIECE_MODEL):
		var inst: Node3D = (load(LOAF_PIECE_MODEL) as PackedScene).instantiate()
		# (made standing on its base, 14 cm across: held by its middle)
		inst.position = Vector3(0, -0.05, 0)
		bread.add_child(inst)
		for mi: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	else:
		var crust := StandardMaterial3D.new()
		crust.albedo_color = Color(0.72, 0.48, 0.24)
		crust.roughness = 0.85
		var s := SphereMesh.new()
		s.radius = 0.07
		s.height = 0.09
		var mi := MeshInstance3D.new()
		mi.mesh = s
		mi.material_override = crust
		bread.add_child(mi)
	bread.set_meta("p1_prop", true)
	return bread


## The bread in a hand (18 November, Gary's yes: it "sits round your wrist
## like a bracelet"): how far out of the palm its middle is (m: half its
## thickness, so it rests on the skin) and how far on towards the fingers.
## It lies on its side in the palm (it's made standing on its base, 14 by 12
## by 8.5 cm: its 8.5 out of the palm, its height along the fingers), and
## it's a piece a hand holds: BREAD_SIZE of the loaf's piece as made.
const BREAD_LIFT := 0.025
const BREAD_ALONG := 0.015
const BREAD_SIZE := 0.72
const BREAD_TURN := Basis(Vector3.RIGHT, -PI * 0.5)

## Tam breaks the first loaf off the stone and hands a piece over.
static func tam_bread(w: World) -> void:
	var tf = Cine.fig(w, "tam")
	var pf = w.player_doll
	festival_loaf(w)
	AshfordP1.two_shot(w, "player", "tam", 3.0, 1.4, 34.0)
	if not (tf is Figure3D):
		await Cine.wait(w, 0.6)
		return
	var bread := _bread_piece()
	# he reaches across to the loaf on the counter and tears the piece off it
	var v := village(w)
	var loaf: Node3D = v.get_meta("festival_loaf") if v != null and v.has_meta("festival_loaf") else null
	if loaf != null and is_instance_valid(loaf):
		var tear := Node3D.new()
		w.add_child(tear)
		tear.global_position = loaf.global_position + Vector3(0, 0.12, 0)
		Cine.look(w, "tam", loaf.global_position)
		(tf as Figure3D).reach(null, tear, 0.35)
		await Cine.wait(w, 0.7)
		(tf as Figure3D).let_go(0.3)
		tear.queue_free()
		Cine.look(w, "tam", Cine.body(w, "player").global_position)
	# (in his palm, held out: on the hand bone it sat round the wrist)
	(tf as Figure3D).in_palm(bread, "right", BREAD_LIFT, BREAD_ALONG, BREAD_TURN.scaled(Vector3.ONE * BREAD_SIZE))
	(tf as Figure3D).pose("play_card", 0.45, 0.35)
	await Cine.wait(w, 0.8)
	if pf is Figure3D:
		var to := Node3D.new()
		w.add_child(to)
		to.global_position = bread.global_position
		(pf as Figure3D).reach(null, to, 0.35)
		await Cine.wait(w, 0.4)
		(tf as Figure3D).hand_light(null)
		(tf as Figure3D).release(0.3)
		if bread.get_parent() != null:
			bread.get_parent().remove_child(bread)
		(pf as Figure3D).in_palm(bread, "right", BREAD_LIFT, BREAD_ALONG, BREAD_TURN.scaled(Vector3.ONE * BREAD_SIZE))
		to.queue_free()
		# and held in front of him on his open hand while Tam talks: in a
		# hand at his side, turned in to his leg, it went into the leg
		var me := pf as Figure3D
		var hold := Node3D.new()
		hold.name = "BreadHold"
		var hp := me.hold_point(BREAD_HOLD.z, BREAD_HOLD.y)
		me.carry(hold, Vector3(-me.arm_reach() * BREAD_HOLD.x, hp.y, hp.z))
		me.reach(null, hold, 0.45)
		me.palm("right", Vector3.UP, 0.45)
		# (his fingers cupped round it a little: Figure3D.close_hand)
		me.close_hand("right", BREAD_CUP, 0.45)
	var tb := Cine.body(w, "tam")
	if tb != null and tb.global_position.distance_to(TAM_TALKS) < 0.6:
		w.create_tween().tween_property(tb, "global_position", Vector3(TAM_TALKS.x, tb.global_position.y, TAM_TALKS.z), 0.4).set_trans(Tween.TRANS_SINE)
	await Cine.wait(w, 0.4)


## Where the bread's held while Tam talks, as a share of the arm's length:
## to his right of his middle, under the shoulder, ahead (hold_point's).
const BREAD_HOLD := Vector3(0.22, 0.62, 0.42)
const BREAD_CUP := 0.3


## The bread put away when Tam's done talking (his hand to the pocket at his
## right hip, the bread gone into it, the arm down).
static func tam_bread_away(w: World) -> void:
	var pf = w.player_doll
	if not (pf is Figure3D):
		return
	var me := pf as Figure3D
	var hold: Node3D = null
	for c in me._pivot.get_children():
		if c.name == "BreadHold":
			hold = c
	var pocket := Node3D.new()
	pocket.name = "BreadPocket"
	# (27 December, the bot's watch on hands: against his pocket, not a hand's
	# depth into his hip)
	me.carry(pocket, Vector3(-me.arm_reach() * 0.27 - 0.085 * me.stature(), me._hips * 1.03, me.arm_reach() * 0.08))
	me.palm("right", Vector3.ZERO, 0.3)
	me.reach(null, pocket, 0.45)
	await Cine.wait(w, 0.45)
	me.hand_light(null)
	me.close_hand("right", 0.0, 0.3)
	me.let_go(0.4)
	await Cine.wait(w, 0.4)
	for n in [hold, pocket]:
		if n != null and is_instance_valid(n):
			n.queue_free()


## "She said that?" He wipes his hands on his apron, twice, and goes to her:
## Tam and Nell dancing, badly, by the time the player looks round.
static func tam_to_nell(w: World) -> void:
	var v := village(w)
	var tf = Cine.fig(w, "tam")
	if tf is Figure3D:
		(tf as Figure3D).act("talk", 1.4)
	await Cine.wait(w, 0.9)
	if tf is Figure3D:
		(tf as Figure3D).release(0.25)   # (done with his hands before he walks: he slid off, talking)
	var seat := AshfordP1.bench_seat(w)
	var to := seat + AshfordP1.bench_facing(w) * 0.9
	to.y = v.height(to.x, to.z)
	# (briskly, before he thinks better of it: it's further, round the counter)
	await Cine.path(w, "tam", AshfordP1.round_lantern(w, Cine.body(w, "tam").global_position, to), 1.9)
	Game.set_flag("tam_dances")
	_dancing(w)


## Tam and Nell on the dancing grass (she's up off her bench).
static func _dancing(w: World) -> void:
	# (17 December, the critic's Prologue 8: once Corin's wall is done, she
	# sits a dance out on her bench, her knees, and Tam stands by her)
	if Game.flag("corin_button"):
		for who in ["tam", "nell"]:
			var hf = Cine.fig(w, who)
			if hf is Figure3D:
				(hf as Figure3D).release(0.0)
		AshfordP1.nell_sit(w)
		var seat := AshfordP1.bench_seat(w)
		var by := seat + AshfordP1.bench_facing(w) * 0.9 + AshfordP1.bench_facing(w).cross(Vector3.UP).normalized() * 0.5
		AshfordP1.put(w, "tam", by, seat)
		return
	var dance: Array = w.area.call("_dance_spot")
	var nf = Cine.fig(w, "nell")
	if nf is Figure3D:
		(nf as Figure3D).stand(0.0)
	AshfordP1.put(w, "tam", dance[0], dance[1])
	AshfordP1.put(w, "nell", dance[1], dance[0])
	for who in ["tam", "nell"]:
		var df = Cine.fig(w, who)
		if df is Figure3D:
			(df as Figure3D).hold("dance")


# ===================================================== holding the stall ===

## "Hold the stall." (17 December, the morning review's 22 and the night
## review's 15 and 16, Gary's "do all the suggestions"): Tam has gone to
## Nell, and the player is behind his bread. Three come up for a loaf, a
## press each: a villager from the dancing, a child, and last Maudie, whose
## loaf Tam said it was. Then the picture finds Tam and Nell, dancing badly,
## and one more press: he claps first, and the green follows. An hour on,
## Corin, on the wall: "you at the rope, clapping first so the rest had to".
## (who, their look, the name on their line, and where they come from; their
## words are ashford.gd's STALL_SAY, in the same order)
const STALL_LINES := [
	["p1_cust_a", "trader", "A villager", Vector3(-5.2, 0, -2.9), "serve_two"],
	["p1_cust_kid", "girl", "A child", Vector3(-4.6, 0, -2.3), "serve_child"],
	["corin_mam", "refugee", "Maudie", Vector3(-5.8, 0, -3.4), "serve_maudie"],
]
## How the place lies (measured 17 December, after two stagings that didn't
## know it): the stall is 3.55 by 2.05 m and turned, its south side running
## from (-6.0, -8.2) to its corner post at (-2.7, -7.0), the counter and the
## apples along it; the loaf's table is 0.45 m off that post, at (-2.35,
## -6.65); Tam stood at the counter's edge, a step west of the table; Ned the
## fiddler stands 0.8 m east of the table, at (-1.6, -6.4); and the reel
## goes round (-1.4, -3.7), 1.5 m out, so its dancers pass 2.2 m south-east
## of the table. (The first staging served the table eastwards: the three
## stood on Ned, and the camera in the reel. The second, southwards with the
## player north of the table, had no camera that wasn't looking through the
## dancers or the stall's post.)
## Where the player stands: at the stall's counter, the loaves on the board at
## his side. (18 December, the evening review's 4: it was (-3.1, -6.8), at a
## round table a step out from the stall, the counter at his back.)
const STALL_HERO := Vector3(-3.96, 0, -9.57)
## Where whoever's come for a loaf stands: across from him, on the green's
## side, the dancing beyond them. (It was (-2.45, -5.75); then (-3.72, -7.2),
## right behind the stall model's own basket of loaves, in the middle of the
## counter, so whoever came seemed to be holding them and the child was lost
## behind them: the build check's G1 and G2. Now 0.6 m along the counter, in
## the gap between the basket and the apples.)
const STALL_SPOT := Vector3(-4.28, 0, -7.41)
## Their way in and out (17 December, the critic's 10: the first villager
## was on screen as "Hold the stall." was said, and removed while still on
## it): from the green's west side, off the picture's right edge, round the
## reel's far side from the table.
const STALL_VIA := Vector3(-3.9, 0, -4.4)
## Where Ned plays while the player has the stall (the critic's 10: he stood
## between the hero and whoever had come, in every serving shot, and wasn't
## by the dancing he played for): by the reel, on the side away from the
## table, off the serving shot's edge.
const NED_BY_REEL := Vector3(1.0, 0, -4.0)
## Where Maudie stands after her loaf, beside the player along the counter,
## till she takes the stall from him (the critic's 9).
const MAUDIE_WAITS := Vector3(-4.9, 0, -9.84)
## Where the player steps out to when she does.
const STALL_OUT := Vector3(-1.91, 0, -7.95)


## Where Tam and Nell dance while he holds the stall: [Tam, Nell], a step
## apart across the child's shot, about 2.4 m beyond her, at the reel's near
## edge (the afternoon check's G5).
static func _stall_dance_spots(v: AshfordVillage, behind: Vector3) -> Array:
	var here := _kid_spot(v)
	var to_here := Vector3(here.x - behind.x, 0, here.z - behind.z).normalized()
	var sk := Vector3(-to_here.z, 0, to_here.x)
	var cam := behind - to_here * 1.3 - sk * 0.55
	var d := Vector3(here.x - cam.x, 0, here.z - cam.z).normalized()
	var across := Vector3(-d.z, 0, d.x)
	var c := here + d * 2.4
	var out: Array = []
	for k in [-1.0, 1.0]:
		var p: Vector3 = c + across * 0.3 * k
		p.y = v.height(p.x, p.z)
		out.append(p)
	return out


## Where the child stands for her loaf: at the counter's open end, east, by
## the jars (the build check's G1 and 3), in the stall's own axes; or the
## serving spot without the stall.
static func _kid_spot(v: AshfordVillage) -> Vector3:
	var stall := _bread_stall(v)
	var p := STALL_SPOT
	if stall != null:
		p = stall.to_global(KID_AT)
	p.y = v.height(p.x, p.z)
	return p

const KID_AT := Vector3(2.15, 0, 0.35)
## The counter's other end, on the server's side (the stall's own axes): where the
## player comes in from to serve.
const STALL_IN := Vector3(-2.3, 0, -1.15)


## Where the serving shot looks: whoever's come, a little towards him (lower
## for a child).
static func _serve_look(behind: Vector3, spot: Vector3, child := false) -> Vector3:
	return spot.lerp(behind, 0.2) + Vector3(0, 1.1 if child else 1.38, 0)


## The serving shot's places to stand: behind him, over one shoulder or the
## other, then higher over his head, then from the green's side (whoever's
## behind the counter, face on), then over his shoulder for a child.
static func _serve_cams(behind: Vector3, spot: Vector3) -> Array:
	var d := Vector3(spot.x - behind.x, 0, spot.z - behind.z).normalized()
	var sd := Vector3(-d.z, 0, d.x)
	var up := Vector3(0, behind.y + 2.07, 0)
	var b := Vector3(behind.x, 0, behind.z)
	# (0.62 to the side: at 0.36 his head hid whoever had come, in the stills;
	# 2.07 up and 1.5 back, the build check's G2: from 1.72 the counter's
	# basket stood across whoever had come)
	return [b - d * 1.5 - sd * 0.62 + up, b - d * 1.25 + sd * 0.36 + Vector3(0, behind.y + 1.72, 0), b - d * 0.9 + Vector3(0, behind.y + 1.95, 0),
		spot + d * 2.6 + sd * 1.2 + Vector3(0, 1.6, 0),
		b - d * 1.3 - sd * 0.62 + Vector3(0, behind.y + 2.37, 0)]


## Tam's right hand and Nell's free left (her right has the stick) meeting
## between them, in the dance: the point they hold, for _hands_go.
static func _hands_held(w: World) -> Node3D:
	var tb := Cine.body(w, "tam")
	var nb := Cine.body(w, "nell")
	var tf = Cine.fig(w, "tam")
	var nf = Cine.fig(w, "nell")
	if tb == null or nb == null or not (tf is Figure3D) or not (nf is Figure3D):
		return null
	var hold := Node3D.new()
	hold.name = "TamNellHands"
	w.add_child(hold)
	var b := nb.global_position
	var a := tb.global_position
	var across := (b - a)
	across.y = 0.0
	across = across.normalized()
	var mid := a.lerp(b, 0.5)
	# (a little to her free side of the line between them)
	var side := across.cross(Vector3.UP)
	hold.global_position = mid + side * 0.1 + Vector3(0, 0.95, 0)
	(tf as Figure3D).reach(null, hold, 0.8)
	(nf as Figure3D).reach(hold, null, 0.8)
	return hold


## Tam a step nearer Nell, behind the cut to the dance (from where they
## dance, nearly a metre apart, their hands reached for each other and didn't
## meet, in the stills).
static func _tam_steps_in(w: World) -> void:
	var tb := Cine.body(w, "tam")
	var nb := Cine.body(w, "nell")
	if tb == null or nb == null:
		return
	var across := nb.global_position - tb.global_position
	across.y = 0.0
	var gap := across.length()
	if gap <= 0.66:
		return
	AshfordP1.put(w, "tam", tb.global_position + across.normalized() * (gap - 0.62), nb.global_position)
	var tf = Cine.fig(w, "tam")
	if tf is Figure3D:
		(tf as Figure3D).hold("dance")


static func _hands_go(w: World, hold: Node3D) -> void:
	for who in ["tam", "nell"]:
		var f = Cine.fig(w, who)
		if f is Figure3D:
			(f as Figure3D).let_go(0.5)
	if is_instance_valid(hold):
		hold.queue_free()


static func hold_stall(w: World) -> void:
	var v := village(w)
	w.hud.dialogue.close()
	# (each press takes the objective's line and leaves it empty: the evening's own goes back after)
	var day_objective := String(Game.flag("objective", ""))
	var table := loaf_table(v)
	var behind := STALL_HERO
	behind.y = v.height(behind.x, behind.z)
	var spot := STALL_SPOT
	spot.y = v.height(spot.x, spot.z)
	var via := STALL_VIA
	via.y = v.height(via.x, via.z)
	var pf = w.player_doll
	var me := pf as Figure3D if pf is Figure3D else null
	# (the afternoon check's G5: Tam and Nell dance at the reel's near edge
	# while he holds the stall, behind the child as she asks "Is Tam
	# dancing?"; across the green, the reel's dancers stood in front of them)
	var near_reel := _stall_dance_spots(v, behind)
	AshfordP1.put(w, "tam", near_reel[0], near_reel[1])
	AshfordP1.put(w, "nell", near_reel[1], near_reel[0])
	for who in ["tam", "nell"]:
		var df = Cine.fig(w, who)
		if df is Figure3D:
			(df as Figure3D).hold("dance")
	# Ned by the reel, off the serving shot, for the rest of the evening
	var nb := Cine.body(w, "ned")
	if nb != null:
		var np := NED_BY_REEL
		np.y = v.height(np.x, np.z)
		AshfordP1.put(w, "ned", np, AshfordP1.DANCE)
		nb.set_meta("life_home", np)
		nb.remove_meta("life_facing")
	# to the table, where Tam served from; the camera south-west of it: the
	# player and the stall's counter on the left, whoever's come on the
	# right, both their faces to it, Ned and the dancing beyond
	# (a long lens: at 38 degrees the reel's dancers, who go round just
	# south-east of here, were half the picture)
	# (18 December, the evening review's 4: over his shoulder from behind the
	# counter, whoever's come across it, the reel's lanterns and the dancing
	# beyond them)
	# (not through clear_cam: the stall's solid, up to its awning, is in the
	# way of every shot from behind its counter, and the counter's all there
	# is between; the first try fell back to the green's side, his face)
	# (18 December, the build check's 3: the look swung towards the reel, so
	# its lanterns and dancers show over the counter beside whoever's come;
	# it was at the picture's edge, half behind the awning's post)
	var reel: Array = w.area.call("_dance_spot")
	var reel_mid: Vector3 = ((reel[0] as Vector3) + (reel[1] as Vector3)) * 0.5
	var to_reel := Vector3(reel_mid.x - spot.x, 0, reel_mid.z - spot.z).normalized()
	var serve_look := _serve_look(behind, spot) + to_reel * 1.4
	Cine.shot(w, _serve_cams(behind, spot)[0], serve_look, 32.0)
	# (in from the counter's end, behind it already as the shot opens: he walked
	# to it through the counter. 28 December)
	var bs := _bread_stall(v)
	if bs != null:
		var end_at := bs.to_global(STALL_IN)
		end_at.y = v.height(end_at.x, end_at.z)
		AshfordP1.put(w, "player", end_at, behind)
	await Cine.path(w, "player", [behind], 1.4)
	Cine.look(w, "player", spot)
	await Cine.wait(w, 0.3)
	var loaf: Node3D = AshfordP1.meta(v, "festival_loaf")
	var target: Node3D = loaf
	if target == null:
		target = Node3D.new()
		v.add_child(target)
		target.global_position = table + Vector3(0, LOAF_TABLE_H + 0.05, 0)
	var made: Array = []
	var says: Array = w.area.STALL_SAY
	var to_me := Vector3(behind.x - table.x, 0, behind.z - table.z).normalized()
	var to_them := Vector3(spot.x - table.x, 0, spot.z - table.z).normalized()
	var maudie_roll: Node3D = null
	for i in STALL_LINES.size():
		var row: Array = STALL_LINES[i]
		var id := String(row[0])
		var from: Vector3 = row[3]
		from.y = v.height(from.x, from.z)
		var home := from
		var b := Cine.body(w, id)
		if b == null:
			from = _out_of_sight(w, from, via)
			home = from
			Cine.spawn(w, id, String(row[1]), from, String(row[2]))
			made.append(id)
			b = Cine.body(w, id)
		else:
			Cine.call_by(w, id, String(row[2]))
			home = b.global_position
			b.set_meta("life_busy", true)
			# (she's across the green at her door: she starts from the edge of
			# the lantern light, as if she's walked over while he served)
			AshfordP1.put(w, id, from, via)
		# (18 December, the build check's G1 and 3: the child, a head shorter
		# than the counter's loaves, comes to the counter's open end, and he
		# turns to her: over his shoulder, Tam and Nell dancing behind her.
		# "Tam can't dance.")
		var child := id == "p1_cust_kid"
		var here := _kid_spot(v) if child else spot
		await Cine.path(w, id, [via, here], 1.5)
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
		Cine.look(w, id, behind)
		Cine.look(w, "player", here)
		var to_here := Vector3(here.x - behind.x, 0, here.z - behind.z).normalized()
		if child:
			var sk := Vector3(-to_here.z, 0, to_here.x)
			# (over his other shoulder, the afternoon check's G5: over this one
			# the awning's post and its lantern stood in front of Tam and Nell)
			Cine.shot(w, behind - to_here * 1.3 - sk * 0.55 + Vector3(0, 1.8, 0), here + Vector3(0, 1.05, 0), 34.0)
		await Cine.say(w, id, String((says[i] as Dictionary).say))
		await AshfordP1.use(w, target, String(row[4]), 0.0, Vector3.INF, 0.34)
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
		# a small loaf off the board and across the table to them (two, the
		# first time: "Two, Sprout. One's for the bailiffs")
		var rolls: Array = []
		for k in (2 if i == 0 else 1):
			var roll := _roll()   # (a small whole loaf, crust showing: the afternoon review's 5)
			v.add_child(roll)
			roll.global_position = table + to_me * 0.15 + Vector3(0.07 * k, LOAF_TABLE_H + 0.09 + 0.05 * k, 0)
			if child:
				# (from his own hand at the counter's end, not along it from the board)
				roll.global_position = behind + to_here * 0.4 + Vector3(0, 1.0, 0)
			rolls.append(roll)
		if me != null:
			me.reach(null, rolls[0], 0.3)
		await Cine.wait(w, 0.35)
		var cf = Cine.fig(w, id)
		var give := w.create_tween().set_parallel(true)
		for k in rolls.size():
			give.tween_property(rolls[k], "global_position", here - to_here * 0.38 + Vector3(0.06 * k, (0.8 if child else 1.0) + 0.05 * k, 0), 0.4).set_trans(Tween.TRANS_SINE)
		await give.finished
		Sfx.prop("crate_set", -14.0, 1.5)
		if cf is Figure3D:
			(cf as Figure3D).carry(rolls[0], (cf as Figure3D).hold_point())
			(cf as Figure3D).reach(rolls[0], rolls[0], 0.25)
		for k in range(1, rolls.size()):
			(rolls[k] as Node3D).reparent(rolls[0])
		if me != null:
			me.let_go(0.3)
		await Cine.wait(w, 0.5)
		# (17 December, the critic's Prologue 5: the first drops a copper on
		# the board, and the hero's hand closes on it. Nothing is said.)
		if i == 0 and not Game.flag("tam_copper"):
			await _stall_copper(w, v, table, to_them)
			if not is_instance_valid(w) or not w.is_inside_tree():
				return
		if id == "corin_mam":
			# (the critic's 9: she doesn't walk off with it. She comes round the
			# table to stand by him, and after the clap she takes the stall.)
			maudie_roll = rolls[0]
			var mw := MAUDIE_WAITS
			mw.y = v.height(mw.x, mw.z)
			await Cine.path(w, id, [mw], 1.2)
			Cine.look(w, id, AshfordP1.DANCE)
			continue
		# and off with it, the way they came (waited for only as far as the
		# corner of the green: the next comes in by it)
		if child:
			Cine.look(w, "player", spot)
			Cine.shot(w, _serve_cams(behind, spot)[0], serve_look, 32.0)
		await Cine.path(w, id, [via], 1.4)
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
		_stall_leaves(w, id, [from, home] if home != from else [from], rolls[0], made.has(id))
	# the picture finds Tam and Nell, dancing badly
	var dance: Array = near_reel
	var mid: Vector3 = ((dance[0] as Vector3) + (dance[1] as Vector3)) * 0.5
	mid.y = v.height(mid.x, mid.z)
	# (side on to the two of them, from the south: from the south-west, the
	# first place, it was Tam's back, with Bram's shoulder and Tilly's stall
	# at the picture's edges)
	var pair: Vector3 = ((dance[1] as Vector3) - (dance[0] as Vector3))
	pair.y = 0.0
	pair = pair.normalized()
	var dance_look := mid + Vector3(0, 1.0, 0)
	var dance_cam := AshfordP1.clear_cam(w, [mid + Vector3(-pair.z, 0, pair.x) * 3.6 + Vector3(0, 1.5, 0), mid + Vector3(-2.9, 1.5, 2.6)],
		dance_look, ["player", "tam", "nell"])
	_tam_steps_in(w)
	Cine.shot(w, dance_cam, dance_look, 38.0)
	await Cine.wait(w, 0.9)
	# (18 December, the evening review's 5: in the dance, Tam takes Nell's
	# free hand, the one without the stick; the clap's press is on it. "Forty
	# years married, and that man still pretends he can't dance.")
	var hands := _hands_held(w)
	await Cine.wait(w, 1.5)
	Game.set_flag("held_stall")
	# he claps first
	var them := Node3D.new()
	v.add_child(them)
	them.global_position = mid + Vector3(0, 1.1, 0)
	await AshfordP1.use(w, them, "clap_first", 0.0, Vector3.INF, 0.5)
	them.queue_free()
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	# him from the south, the stall's counter behind him, the loaf at the
	# picture's right
	Cine.shot(w, AshfordP1.clear_cam(w, [Vector3(-3.3, behind.y + 1.5, -4.4), Vector3(-3.9, behind.y + 1.5, -4.6)], behind + Vector3(0, 1.3, 0), ["player", "ned"]),
		behind + Vector3(0, 1.3, 0), 36.0)
	Cine.look(w, "player", mid)
	if me != null:
		var l := Node3D.new()
		var r := Node3D.new()
		var hp := me.hold_point(0.5, 0.35)
		me.carry(l, hp + Vector3(0.1, 0, 0))
		me.carry(r, hp + Vector3(-0.1, 0, 0))
		me.reach(l, r, 0.25)
		await Cine.wait(w, 0.3)
		for k in 5:
			var tin := w.create_tween().set_parallel(true)
			tin.tween_property(l, "position:x", hp.x + 0.012, 0.1)
			tin.tween_property(r, "position:x", hp.x - 0.012, 0.1)
			await tin.finished
			Sfx.prop("clap", -2.0)
			if k == 2:
				# the green follows
				Sfx.prop("clap_crowd")
				for id in AshfordLife.KIDS + ["p1_dance_a", "p1_dance_b", "p1_dance_c", "p1_dance_d", "hob"]:
					if Cine.body(w, id) != null:
						Cine.act(w, id, "cheer")
			var tout := w.create_tween().set_parallel(true)
			tout.tween_property(l, "position:x", hp.x + 0.1, 0.16)
			tout.tween_property(r, "position:x", hp.x - 0.1, 0.16)
			await tout.finished
		me.let_go(0.3)
		l.queue_free()
		r.queue_free()
	else:
		Sfx.prop("clap", -2.0)
		Sfx.prop("clap_crowd")
		await Cine.wait(w, 1.0)
	Game.set_flag("clapped_first")
	# the two of them again, the green clapping
	Cine.shot(w, dance_cam, dance_look, 38.0)
	await Cine.wait(w, 2.0)
	_hands_go(w, hands)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	# (the critic's 9: Maudie takes the stall from him, and says whose mam she
	# is, two minutes before Corin's "Don't tell her. She thinks I want to go.")
	if Cine.body(w, "corin_mam") != null:
		# (the build check's G3: from the green's side, the two of them behind
		# the counter face on; over his shoulder, she was off the picture, and
		# then had her back to it)
		var mind_cam: Vector3 = _serve_cams(behind, spot)[3]
		var mind_look := behind.lerp(MAUDIE_WAITS, 0.5) + Vector3(0, 1.4, 0)
		Cine.shot(w, mind_cam, mind_look, 36.0)
		var out := STALL_OUT
		out.y = v.height(out.x, out.z)
		Cine.look(w, "player", Cine.body(w, "corin_mam").global_position)
		Cine.look(w, "corin_mam", w.player.global_position)
		var mlines: Array = w.area.MAUDIE_MINDS
		await Cine.say(w, "corin_mam", String((mlines[0] as Dictionary).say))
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
		await Cine.path(w, "player", [out], 1.2)
		var mb := Cine.body(w, "corin_mam")
		# (a hand back from the counter: her hands go as she talks)
		await Cine.path(w, "corin_mam", [behind + Vector3(0, 0, -0.2)], 1.0)
		if is_instance_valid(maudie_roll):
			var mf = Cine.fig(w, "corin_mam")
			if mf is Figure3D:
				(mf as Figure3D).let_go(0.2)
			maudie_roll.queue_free()
		Cine.look(w, "corin_mam", out)
		Cine.look(w, "player", behind)
		await Cine.say(w, "corin_mam", String((mlines[1] as Dictionary).say))
		if mb != null:
			# (she keeps it till midnight: the village's life leaves her be)
			mb.set_meta("life_home", behind)
		Game.set_flag("maudie_minds")
	if day_objective != "":
		# (as things now stand: Nell's message has been taken)
		if day_objective == String(Game.flag("day_objective", "")):
			set_day_objective(w)
		else:
			_set_objective(w, day_objective)
	Game.save_game()


## Is somebody stood at `p` in the picture?
static func _in_sight(w: World, p: Vector3) -> bool:
	return w.cam != null and (w.cam.is_position_in_frustum(p + Vector3(0, 0.1, 0)) or w.cam.is_position_in_frustum(p + Vector3(0, 0.9, 0)) or w.cam.is_position_in_frustum(p + Vector3(0, 1.7, 0)))


## Somewhere out of the picture to come in from: `from`, or on past it the way
## they'd have come (away from `via`), or round to either side of that. (28
## December: the stall's customers were made where they could be seen.)
static func _out_of_sight(w: World, from: Vector3, via: Vector3) -> Vector3:
	var v := village(w)
	var way := from - via
	way.y = 0.0
	way = way.normalized()
	for d in 14:
		for turn: float in [0.0, 0.5, -0.5, 1.0, -1.0]:
			var p := from + way.rotated(Vector3.UP, turn) * 0.5 * d
			if not _in_sight(w, p) and Vector2(p.x, p.z).length() > 2.6:
				p.y = v.height(p.x, p.z)
				return p
	return from


## One of the stall's three walks off with their loaf, back the way they came.
static func _stall_leaves(w: World, id: String, way: Array, roll: Node3D, made: bool) -> void:
	await Cine.path(w, id, way, 1.4)
	if is_instance_valid(roll):
		roll.queue_free()
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	var cf = Cine.fig(w, id)
	if cf is Figure3D:
		(cf as Figure3D).let_go(0.2)
	if made:
		# (gone when nobody's looking, not under the camera's nose)
		var gone := Cine.body(w, id)
		for k in 40:
			if gone == null or not is_instance_valid(gone) or not _in_sight(w, gone.global_position):
				break
			await Cine.wait(w, 0.25)
			if not is_instance_valid(w) or not w.is_inside_tree():
				return
		Cine.despawn(w, id)
	else:
		var b := Cine.body(w, id)
		if b != null:
			b.remove_meta("life_busy")


# ============================================================ on the wall ===

## The two of them on the wall with nothing said: the game waits until the
## player chooses to get up (the night review's 14: "the hero's side, done
## by the player"). How long he sat is kept (wall_up): over WALL_LONG
## seconds and his last thought is said, "sat there longer than I'd any
## reason to"; under it, that isn't true, and isn't said.
const WALL_LONG := 5.0
## (17 December, the critic's 12: the button comes up this long after they
## sit, not 1.2 s: a button on a screen at once reads as an instruction, and
## nearly everyone pressed it in a second. And 13: still sitting this long
## after they sit, Corin says one thing, quietly, and nothing after it.)
const WALL_BUTTON := 3.0
const WALL_NUDGE := 12.0


static func wall_sit(w: World) -> void:
	w.hud.dialogue.close()
	var a := w.player.global_position
	var cb := Cine.body(w, "corin")
	var b: Vector3 = cb.global_position if cb != null else a
	var mid := (a + b) * 0.5
	# the two of them from the meadow, the picture coming in slowly
	Cine.drift(w, mid + Vector3(-1.9, 1.35, 3.9), mid + Vector3(-1.3, 1.25, 2.9), mid + Vector3(0.2, 1.0, 0), mid + Vector3(0.2, 1.0, 0), 24.0, 36.0)
	var tm := Timer.new()
	tm.name = "WallSat"
	tm.one_shot = true
	tm.wait_time = 3600.0
	w.add_child(tm)
	tm.start()
	_wall_nudge(w, tm)
	await Cine.wait(w, WALL_BUTTON)


## Corin, if they're still sat there (13).
static func _wall_nudge(w: World, tm: Timer) -> void:
	await Cine.wait(w, WALL_NUDGE)
	if not is_instance_valid(w) or not w.is_inside_tree() or not is_instance_valid(tm) or tm.is_queued_for_deletion():
		return
	Cine.look(w, "corin", w.player.global_position)
	# (timed: it goes by itself, and the button under it stays the player's)
	Cine.say(w, "corin", String(w.area.WALL_NUDGE_SAY.say), 3.6, true)


static func wall_up(w: World) -> void:
	var tm := w.get_node_or_null("WallSat") as Timer
	var sat := 0.0
	if tm != null:
		sat = 3600.0 - tm.time_left
		tm.queue_free()
	Game.set_flag("wall_sat_long", sat >= WALL_BUTTON + WALL_LONG)
	# (12: the Items note waits until he's back on the green, AshfordDay._watching:
	# the scene ends on the two of them, not on the menu)
	Game.set_flag("button_note_due")


## Corin twists one of the iron-plated buttons off his new coat and holds it
## out; it passes into the player's hand.
const BUTTON_MODEL := "res://assets/models/ashford/corin_button.glb"
## Where the player's palm comes to take it, from his (m): across towards
## the player, so the two palms are side by side and not one on the other,
## and down, so their fingertips pass under his.
const BUTTON_ACROSS := 0.1
const BUTTON_UNDER := 0.045
## How long their hand takes from the look at it to the pocket at their hip (s).
const BUTTON_POCKET := 0.45
## Sat side by side, how high over his hip joint his palm is held out (m, on
## a grown man; his thigh's top is about 0.08 over the joint).
const BUTTON_OVER_LAP := 0.19
## His hand closed over theirs: how far over their hand's mark his comes
## first (m), how far he presses it down, and
## how long he holds it there (s). And that he did (the tests read it).
const BUTTON_CLASP := 0.05
## (how far apart the two palms' skins are when his is on theirs, the button
## between; and how long his hand takes to settle there)
const BUTTON_CLASP_GAP := 0.014
const BUTTON_CLASP_SETTLE := 0.4
const BUTTON_PRESS := 0.008
static var button_hold := 1.0     # (static, so a test can stop them there)
## How far the hero's own fingers close on it (Figure3D.curl. 27 December: it
## was close_hand, which closes whatever skin is by the hand; on its way to
## his pocket it had his waistcoat and shirt out in strings after it).
const BUTTON_FIST := 1.5
## How far he turns to them for it (degrees); and, sat, the two hands as they
## give it, take it and close on it: the way the palm faces, the way the fingers
## point and where the elbow's drawn to, each in its owner's own frame (his left
## hand's, the hero's right's), as WALL_REST.
const BUTTON_LIFT := 0.017   # (on his new hand's skin: at 0.008 it was sunk in it to a sliver)
const BUTTON_TURN := 12.0   # (no more: his near shoulder goes back as he turns, and the hero's out of reach)
const BUTTON_GIVE := [Vector3(-0.42, 0.78, 0.46), Vector3(0.85, 0.2, 0.5), Vector3(0.2, 0.15, -0.4)]   # (tipped to the picture, so the button in it is seen)
const BUTTON_ALONG := 0.03   # (on past the middle of the palm: at it, it lay on his wrist)
const BUTTON_SHUT := 1.25   # (his fingers shut on it, to turn it over)
## The rest of it, the two of them sat (_button_sat): nobody's hand in anybody's
## (27 December, Gary: "with the button bit the hands go through each other").
## Searched for by the skin of the two hands (tests/touch_check.gd). TAKE_AT:
## from his hand to the hero's (m: along the wall to them, up, and out in front);
## OVER_AT: from the hero's hand to his as it's closed on theirs; KEEP and IN, in
## the hero's own frame to their size: the fist held in to them to be looked at,
## and at the pocket on their hip.
const BUTTON_TAKE_AT := Vector3(0.157, -0.056, -0.008)
const BUTTON_TAKE := [Vector3(0.28, 0.91, 0.31), Vector3(-0.41, -0.3, 0.86), Vector3(-0.22, 0.19, -0.28)]
const BUTTON_OVER_AT := Vector3(0.0, 0.069, 0.03)
const BUTTON_OVER := [Vector3(-0.09, -1.0, 0.01), Vector3(0.54, -0.27, 0.79), Vector3(0.42, 0.37, -0.15)]
## How far shut (Figure3D.curl): his on theirs, theirs on his, and theirs on the
## button once his is gone. (Shut on it before he comes, a fist with its thumb
## out keeps his hand off: it lay on their wrist.)
const BUTTON_CURLS := Vector3(0.78, 0.54, 1.17)
const BUTTON_FLATS := Vector2(0.33, 0.8)
const BUTTON_CLEAR := 0.10                  # (how high over theirs his hand turns over, and goes away)
const BUTTON_KEEP := [Vector3(-0.083, 0.764, 0.176), Vector3(0.54, 0.49, -0.68), Vector3(0.77, 0.08, 0.64), Vector3(-0.7, -0.07, 0.08)]
const BUTTON_IN := [Vector3(-0.185, 0.69, 0.135), Vector3(0.73, -0.52, -0.44), Vector3(0.27, -0.82, 0.5), Vector3(-0.53, 0.27, -0.42)]
static var button_clasped := false
## (which of his hands and which of theirs: for the test's measuring)
static var button_hands: Array = []


## A hand's mark taken along a curve, by way of `by`, over `secs`.
static func _hand_by(mark: Node3D, by: Vector3, to: Vector3, secs: float) -> Tween:
	var from := mark.global_position
	var tw := mark.create_tween()
	tw.tween_method(func(u: float) -> void:
		mark.global_position = from * (1.0 - u) * (1.0 - u) + by * 2.0 * (1.0 - u) * u + to * u * u, 0.0, 1.0, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return tw


## The button from his open palm into the hero's, the two of them sat side by
## side: their hand comes in under his fingers, clear of them; he shuts his hand
## on it, turns it over and lays it on theirs, palm on palm with the button
## between, and the two of them shut round each other and hold; then his is up
## and it's in theirs, their fingers shutting on it as his go. They hold it in to
## them for a look, and it goes in their pocket. It's never out of a hand.
static func _button_sat(w: World, corin: Figure3D, me: Figure3D, b: Node3D, give: Node3D, to_p: Vector3) -> void:
	var fwd := corin.facing()
	var ms := me.stature()
	var at := func(v: Vector3) -> Vector3: return to_p * v.x + Vector3(0, v.y, 0) + fwd * v.z
	# (they turn to him for it, and back as it's put away)
	me.turn_in(corin.global_position, COLLAR_TURN_ME, 0.7)
	me.look_turn = COLLAR_LOOK[1]
	var take := Node3D.new()
	take.name = "ButtonTake"
	w.add_child(take)
	var take_at: Vector3 = give.global_position + at.call(BUTTON_TAKE_AT)
	var was := me._reach_target("right")
	take.global_position = was.global_position if was != null else take_at - Vector3(0, 0.1, 0)
	me.palm_round("right", BUTTON_TAKE[0], 0.55, BUTTON_FLATS.y, true, BUTTON_TAKE[1])
	me.elbow("right", BUTTON_TAKE[2] * ms, 0.5)
	# (that hand alone: the other stays where it rests, in their lap)
	me._reach("right", take, 0.3)
	# (up by a way out in front of the two of them, and in under his)
	await _hand_by(take, take.global_position.lerp(take_at, 0.5) + fwd * 0.07 + to_p * 0.04, take_at, 0.6).finished
	await Cine.wait(w, 0.15)
	if not is_instance_valid(b) or not is_instance_valid(take):
		return
	# he shuts his hand on it, and it goes up and over, turning palm down
	# (18 November, Gary's yes: "Button: Corin closes your fingers over it".
	# 27 December, Gary: "button jumps from one hand to the other": he'd tipped
	# it, and it slid 16 cm through the air in a third of a second)
	corin.curl("left", BUTTON_SHUT, 0.3)
	await Cine.wait(w, 0.32)
	if not is_instance_valid(give):
		return
	var over: Vector3 = take_at + at.call(BUTTON_OVER_AT)
	var above := over + Vector3(0, BUTTON_CLEAR, 0)
	corin.palm_round("left", BUTTON_OVER[0], 0.45, BUTTON_FLATS.x, true, BUTTON_OVER[1])
	corin.elbow("left", BUTTON_OVER[2] * corin.stature(), 0.45)
	await _hand_by(give, give.global_position + Vector3(0, BUTTON_CLEAR * 1.2, 0), above, 0.45).finished
	if not is_instance_valid(give):
		return
	# ... and down on it, the two hands closing round each other
	corin.curl("left", BUTTON_CURLS.x, 0.5)
	await _hand_by(give, above.lerp(over, 0.5), over, 0.4).finished
	me.curl("right", BUTTON_CURLS.y, 0.35)
	# (it's in the two of their hands: theirs, from here)
	me.take_from_under(b, corin, "right", 0.013, 0.3, BUTTON_ALONG)
	button_clasped = true
	button_hands = ["left", "right"]
	var press := w.create_tween().set_parallel(true)
	press.tween_property(give, "global_position", over + Vector3(0, -BUTTON_PRESS, 0), 0.18).set_trans(Tween.TRANS_SINE)
	press.tween_property(take, "global_position", take_at + Vector3(0, -BUTTON_PRESS, 0), 0.18).set_trans(Tween.TRANS_SINE)
	await Cine.wait(w, button_hold)
	# up off it, and back to where it rests; and their fingers shut on it
	corin.curl("left", BUTTON_CURLS.x * 0.3, 0.3)
	var back := w.create_tween()
	back.tween_property(take, "global_position", take_at, 0.3).set_trans(Tween.TRANS_SINE)
	# (straight up, and back over his own side: across, it went through theirs)
	await _hand_by(give, over + Vector3(0, BUTTON_CLEAR, 0), above + Vector3(0, 0.02, 0) - to_p * 0.13, 0.4).finished
	me.curl("right", BUTTON_CURLS.z, 0.4)
	corin.curl("left", 0.0, 0.4)
	corin.turn_in(Vector3.INF, 0.0, 1.2)
	_corin_rests(w, 0.6)
	await Cine.wait(w, 0.15)
	# in to them for a look at it, and down into a pocket (it's in Items)
	me.palm_round("right", BUTTON_KEEP[1], 0.6, 0.3, true, BUTTON_KEEP[2])
	me.elbow("right", BUTTON_KEEP[3] * ms, 0.6)
	var keep := me.to_world(BUTTON_KEEP[0] * ms)
	await _hand_by(take, take.global_position.lerp(keep, 0.5) + fwd * 0.06, keep, 0.6).finished
	await Cine.wait(w, 0.4)
	var pocket := me.to_world(BUTTON_IN[0] * ms)
	# (round and down on it from outside his hip, turned by the time it's there)
	me.palm_round("right", BUTTON_IN[1], BUTTON_POCKET * 0.8, 0.3, true, BUTTON_IN[2])
	me.elbow("right", BUTTON_IN[3] * ms, BUTTON_POCKET * 0.8)
	await _hand_by(take, me.to_world((BUTTON_IN[0] as Vector3 + Vector3(-0.12, 0.22, 0.09)) * ms), pocket, BUTTON_POCKET * 1.5).finished
	# (11 November, Gary: the "coin lingers in air before disappearing": it's
	# in the hand till the hand's at the pocket, and gone as it gets there)
	if is_instance_valid(b):
		b.visible = false
	me.detach(b)
	# (up off his hip, the fingers opening once they're clear of his leg, and
	# down on it)
	await _hand_by(take, pocket + me.facing() * 0.03 + Vector3(0, 0.05, 0), me.to_world((BUTTON_IN[0] as Vector3 + Vector3(-0.02, 0.12, 0.1)) * ms), 0.28).finished
	me.elbow("right", Vector3.INF, 0.5)
	me.curl("right", 0.0, 0.3)
	AshfordP1.lap_hands(w, "player", ["right"], 0.55, "thigh", Vector3.INF, Vector3(0, 0, 1))
	await Cine.wait(w, 0.15)
	me.turn_in(Vector3.INF, 0.0, 1.0)
	me.look_turn = 1.0
	await Cine.wait(w, 0.4)
	take.queue_free()


static func corin_button(w: World) -> void:
	var cf = Cine.fig(w, "corin")
	var pf = w.player_doll
	if not (cf is Figure3D):
		await Cine.wait(w, 0.5)
		return
	var corin := cf as Figure3D
	# (27 December: the card he's been turning over is put down first, on the
	# wall by his folded coat, as the picture goes to his hands. He holds one
	# thing at a time (Figure3D.attach): with the button in his other hand the
	# card was let go of where it was, and hung in the air by him from then on)
	var held := corin.pinching("right")
	if held != null and held == AshfordP1.meta(w, "signed_card"):
		corin.pinch_off("right")
		held.reparent(w)
		held.global_transform = Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, PI * 0.5), corin.to_world(Vector3(-0.3 * corin.stature(), 0.0, 0.02)))
		held.global_position.y = MillSet.spot(RACE_WALL.end).y + 0.004
		if _corin_on_wall(w):
			_corin_spare_hand(w, corin, 0.01)
	var b := Node3D.new()
	b.name = "Button"
	if ResourceLoader.exists(BUTTON_MODEL):
		# Gary's button (26 October): iron-plated, a scrap of his coat's blue
		# wool on its back, 2.8 cm across, made lying flat
		var gm: Node3D = load(BUTTON_MODEL).instantiate()
		b.add_child(gm)
	else:
		var iron := StandardMaterial3D.new()
		iron.albedo_color = Color(0.42, 0.42, 0.44)
		iron.metallic = 0.85
		iron.roughness = 0.35
		var c := CylinderMesh.new()
		c.top_radius = 0.014
		c.bottom_radius = 0.014
		c.height = 0.006
		var mi := MeshInstance3D.new()
		mi.mesh = c
		mi.material_override = iron
		b.add_child(mi)
	b.set_meta("p1_prop", true)
	w.add_child(b)
	# (1 November: sat side by side on the race wall, he holds it out on the
	# flat of his hand towards the player, who takes it on theirs; standing
	# up off the wall where he sat put his legs in the stone. Both hands put
	# it there every frame, Figure3D.attach, so it's in a hand, not on an arm)
	var cb := Cine.body(w, "corin")
	var to_p := w.player.global_position - cb.global_position
	to_p.y = 0.0
	to_p = to_p.normalized()
	var his_side := "left" if to_p.dot(corin.facing().cross(Vector3.UP)) < 0.0 else "right"
	var give := Node3D.new()
	give.name = "ButtonGive"
	w.add_child(give)
	var seated := corin.seat >= 0.0
	var h := (corin.hold_point(0.0, 0.0).y - corin.arm_reach() * 0.55) if not seated else 0.95 * corin.stature()
	# (sat, nearer in to them: any further out his arm was straight before his
	# hand could be on theirs, and it lay on their wrist)
	give.global_position = cb.global_position + to_p * (0.332 if seated else 0.32) + corin.facing() * (0.233 if seated else 0.3) + Vector3(0, h, 0)
	if seated:
		# (18 November, Gary: "When Corin gives the button both characters have
		# their hands way to high it doesn't look normal". Sat on the wall, his
		# hand was held out 0.95 of his height above where he sits: level with
		# his chest, and the player's came up to it there. Now it's held out
		# low, just over their laps (BUTTON_OVER_LAP above his hip joint, as
		# he sits), the way something small is passed between two people sat
		# side by side.)
		give.global_position.y = corin.bone_pos("Hips").y + BUTTON_OVER_LAP * corin.stature() + 0.015
	# close on the hands, from in front of them and a little above (the
	# lines after it go back to the faces: _pond_shot)
	if seated:
		var at := give.global_position + to_p * BUTTON_ACROSS * 0.5 + Vector3(0, -0.02, 0)
		var cam_a := at + corin.facing() * 0.95 + to_p * 0.12 + Vector3(0, 0.32, 0)
		Cine.drift(w, cam_a, cam_a - corin.facing() * 0.12, at, at, 3.2, 34.0)
	var his := Vector3(1.0 if his_side == "left" else -1.0, 1, 1)
	if seated:
		# (27 December: round to them a little at the waist, and the other hand
		# left where it rests: sat square, his wrist had to break to lay his hand
		# along theirs)
		corin.turn_in(w.player.global_position, BUTTON_TURN, 0.6)
		_hand_to(w, corin, his_side, give, give.global_position, 0.5)
		corin.palm_round(his_side, BUTTON_GIVE[0] * his, 0.45, 0.9, true, BUTTON_GIVE[1] * his)
		corin.elbow(his_side, BUTTON_GIVE[2] * his * corin.stature(), 0.45)
		corin._reach(his_side, give, 0.45)
	else:
		corin.palm(his_side, Vector3.UP, 0.35, 0.6)
		corin.reach(give if his_side == "left" else null, give if his_side == "right" else null, 0.45)
	await Cine.wait(w, 0.2)
	corin.attach(b, "palm", his_side, BUTTON_LIFT)
	corin.held_along(BUTTON_ALONG)
	await Cine.wait(w, 0.6)
	if pf is Figure3D:
		var me := pf as Figure3D
		var my_side := "right" if (-to_p).dot(me.facing().cross(Vector3.UP)) > 0.0 else "left"
		if seated and me.seat >= 0.0 and his_side == "left" and my_side == "right":
			await _button_sat(w, corin, me, b, give, to_p)
			await _button_given(w, b, give)
			return
		# (6 November, Gary: "When Corin hands you something your hand goes
		# through his": their hand came down palm-down onto his, on the spot
		# his was, and turned palm up there, through it. Now it comes in
		# under the edge of his, palm up, on its own side and a little lower,
		# the fingertips just under his.)
		var take := Node3D.new()
		take.name = "ButtonTake"
		w.add_child(take)
		var take_at := give.global_position + to_p * BUTTON_ACROSS + Vector3(0, -BUTTON_UNDER, 0)
		take.global_position = take_at + to_p * 0.08 + Vector3(0, -0.07, 0)
		me.palm(my_side, Vector3.UP, 0.3, 0.6)
		# (that hand alone: the other stays where it rests, in their lap)
		me._reach(my_side, take, 0.4)
		var come := w.create_tween()
		come.tween_property(take, "global_position", take_at, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		await come.finished
		await Cine.wait(w, 0.15)
		# he shuts his hand on it, and it comes up and over theirs, palm down,
		# and onto their palm (18 November, Gary's yes: "Button: Corin closes
		# your fingers over it"): pressed there and held a breath, the button
		# between. (27 December: in his hand till it's in theirs too. It slid
		# from the one to the other through the air.)
		corin.curl(his_side, BUTTON_SHUT, 0.3)
		await Cine.wait(w, 0.32)
		corin.palm(his_side, Vector3.DOWN, 0.4, 0.15, false, to_p)
		await _hand_by(give, give.global_position + Vector3(0, BUTTON_CLEAR * 1.2, 0), take_at + Vector3(0, BUTTON_CLEAR + BUTTON_CLASP, 0), 0.42).finished
		corin.curl(his_side, BUTTON_CURLS.x, 0.4)
		var over := take_at + Vector3(0, BUTTON_CLASP, 0)
		var clasp := w.create_tween()
		clasp.tween_property(give, "global_position", over, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await clasp.finished
		# (onto it by what's seen of the two hands: a hand's mark is on the
		# line of its forearm, and a palm turned down at the wrist lies off
		# that line, 4 cm along and across here; so his mark is moved until
		# his palm is over the middle of theirs, BUTTON_CLASP_GAP off it. Each
		# palm is read as drawn, in its own bones' pass.)
		var palms := [null, null]
		var read_his := func() -> void:
			palms[0] = corin.palm_frame(his_side)
		var read_theirs := func() -> void:
			palms[1] = me.palm_frame(my_side)
		corin._skel.skeleton_updated.connect(read_his)
		me._skel.skeleton_updated.connect(read_theirs)
		var settle := 0.0
		while settle < BUTTON_CLASP_SETTLE and is_instance_valid(w) and w.is_inside_tree():
			await w.get_tree().process_frame
			var dt := w.get_process_delta_time()
			settle += dt
			if palms[0] != null and palms[1] != null:
				var theirs: Transform3D = palms[1]
				var want := theirs.origin + theirs.basis.y.normalized() * BUTTON_CLASP_GAP
				give.global_position += (want - (palms[0] as Transform3D).origin) * (1.0 - exp(-10.0 * dt))
		if corin._skel.skeleton_updated.is_connected(read_his):
			corin._skel.skeleton_updated.disconnect(read_his)
		if me._skel.skeleton_updated.is_connected(read_theirs):
			me._skel.skeleton_updated.disconnect(read_theirs)
		me.take_from_under(b, corin, my_side, 0.008, 0.25, BUTTON_ALONG)
		button_clasped = true
		button_hands = [his_side, my_side]
		over = give.global_position
		var press := w.create_tween().set_parallel(true)
		press.tween_property(give, "global_position", over + Vector3(0, -BUTTON_PRESS, 0), 0.16).set_trans(Tween.TRANS_SINE)
		press.tween_property(take, "global_position", take_at + Vector3(0, -BUTTON_PRESS, 0), 0.16).set_trans(Tween.TRANS_SINE)
		# (18 November, Gary's yes: the hero's own fingers close on it under
		# Corin's hand, and stay closed round it till it's in the pocket)
		me.curl(my_side, BUTTON_FIST, 0.35)
		await Cine.wait(w, button_hold)
		var free_it := w.create_tween().set_parallel(true)
		free_it.tween_property(give, "global_position", over + Vector3(0, 0.03, 0) - to_p * 0.04, 0.3).set_trans(Tween.TRANS_SINE)
		free_it.tween_property(take, "global_position", take_at, 0.3).set_trans(Tween.TRANS_SINE)
		await Cine.wait(w, 0.2)
		# his hand back to where it rests (on the wall), or down
		corin.turn_in(Vector3.INF, 0.0, 1.2)
		if _corin_on_wall(w):
			_corin_rests(w, 0.6)
		else:
			corin.palm(his_side, Vector3.ZERO, 0.35)
			corin.elbow(his_side, Vector3.INF, 0.35)
			corin.let_go(0.35)
		await Cine.wait(w, 0.3)
		# in to them, a look at it, and into a pocket (it's in Items)
		var chest := me.bone_pos("Spine1")
		var keep := take_at.lerp(chest, 0.45)
		keep.y = take_at.y + 0.03
		var tw := w.create_tween()
		tw.tween_property(take, "global_position", keep, 0.6).set_trans(Tween.TRANS_SINE)
		await tw.finished
		await Cine.wait(w, 0.4)
		# (11 November, Gary: the "coin lingers in air before disappearing":
		# it was let go here, where the hand had brought it, and hung there
		# while the hand went back to their lap, then vanished. Now the hand
		# carries it down to the pocket at their hip, still in the palm, and
		# it's gone as the hand gets there, into the pocket.)
		var pocket := me.bone_pos(("Right" if my_side == "right" else "Left") + "UpLeg")
		pocket = pocket.lerp(keep, 0.22) + Vector3(0, 0.06, 0)
		var put := w.create_tween()
		put.tween_property(take, "global_position", pocket, BUTTON_POCKET).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		me.palm(my_side, Vector3.ZERO, BUTTON_POCKET)
		await put.finished
		if is_instance_valid(b):
			b.visible = false
		me.detach(b)
		me.curl(my_side, 0.0, 0.4)
		if me.seat >= 0.0 and AshfordP1.lap_rest:
			# back to rest on their thigh (sat on the wall: hanging, it went
			# into the stone)
			AshfordP1.lap_hands(w, "player", [my_side], 0.45)
			await Cine.wait(w, 0.45)
		else:
			me._reach(my_side, null, 0.35)
			me.palm(my_side, Vector3.ZERO, 0.35)
		take.queue_free()
	else:
		corin.detach(b)
		corin.turn_in(Vector3.INF, 0.0, 1.2)
		if _corin_on_wall(w):
			_corin_rests(w, 0.6)
		else:
			corin.palm(his_side, Vector3.ZERO, 0.35)
			corin.elbow(his_side, Vector3.INF, 0.35)
			corin.let_go(0.35)
	await _button_given(w, b, give)


## However it was given: it's theirs.
static func _button_given(w: World, b: Node3D, give: Node3D) -> void:
	if is_instance_valid(b):
		b.queue_free()
	if is_instance_valid(give):
		give.queue_free()
	Game.set_flag("corin_button")
	# (17 December, the critic's Prologue 8: back on the green, Nell is sat
	# out on her bench for her knees, Tam stood by her; the player's at the
	# mill, so they're put there now)
	if Game.flag("tam_dances"):
		_dancing(w)
	await Cine.wait(w, 0.3)


## Corin puts the hero's collar straight, and his hand stays there (27
## December, Gary: "Corin notices the collar"; "I want the underlying romance
## and love between them to be real clear how its very much there and they want
## to act on it but dont"; and of the two of them leaning in, which it had for a
## few hours: "dont do the lean in ... the leaning in is to obvious"). Sat on
## the hero's right, the mark's side, he shuffles up along the wall to him
## (COLLAR_SHUFFLE m), turning to him at the waist, and his FAR hand comes up
## and across to the collar's point (COLLAR_REACH s), the thumb up, takes hold of
## it and gives it two small tugs (corin_collar). It's straight, and nobody
## moves: he's still got hold of it. They look at each other, and the grin goes
## off his face (corin_hold). Then he sees where his hand is, takes it back, and
## looks at the water (corin_collar_off).
##
## The far hand, and not the near one, because of what an arm does. It was the
## near one three times over, the hand made again, the two of them turned, the
## sleeve mended, and Gary each time: "deformed", "Arm is still distorted", "Arm
## is still twisted in a weird way". Someone's near hand laid on the chest of
## the person beside them has its back to the front: his forearm was rolled 90
## degrees further than one goes. Across, thumb up, is how anyone does it, and
## asks nothing of him (tests/arm_limits.gd; the pose was searched for by it).
## The other hand props him on the wall behind the two of them.
## `collar_set`: that he did; `collar_gap`: his fingers from the collar (m; the
## tests').
const COLLAR_REACH := 0.8
const COLLAR_TUG := 0.012
const COLLAR_LINGER := 0.5
const COLLAR_SHUFFLE := 0.26
## How far each turns to the other (degrees), and how much of the usual turn of
## the head goes on top of it.
const COLLAR_TURN := 62.0
const COLLAR_TURN_ME := 33.0
const COLLAR_LOOK := [0.6, 0.7]
## Where on the hero his hand goes (Player A's model, m: his right collar
## point, on the band's front corner); and his palm from there, by the way the
## hero's chest faces (x back towards his right, y out in front of him, z up).
const COLLAR_POINT := Vector3(-0.055, 1.452, 0.062)
const COLLAR_HAND := Vector3(0.0365, 0.0685, -0.0685)
## The hand on it: how far its palm's turned from flat on his chest towards his
## own near side, how far its fingers point up as they point across, and how
## far they're shut on the collar (Figure3D.curl).
const COLLAR_PALM := -0.374
const COLLAR_UP := 0.865
const COLLAR_GRIP := 0.52
## Where his elbow's drawn to (his own frame, for his right arm); and his other
## hand, on the wall behind them (as WALL_REST).
const COLLAR_ELBOW := Vector3(-0.075, 0.21, 0.285)
const COLLAR_LAP := Vector3(-0.1, 0.62, 0.27)   # (where it comes back to, over his thigh)
const COLLAR_PROP := [Vector3(0.2, 0.0, -0.05), Vector3(0.98, 0, 1.0), Vector3(0.17, 0.39, -0.3)]
## The music (27 December, Gary: "we can add the tension through the music with
## his hand on the collar for the extra moment"): as he takes hold of the collar
## the evening's tune sinks by COLLAR_HUSH dB; as his hand stays, it stops, and
## the one chord it was resting on is held in its place, swelling for as long
## as the hand's there (Music.hold_on; Gary's own `corin_collar` if it's in the
## game, or `corin_held`, drawn out of his tune by tools/make_corin_held.py); he
## lets go, and it's gone; and the tune comes back where that chord goes home
## (COLLAR_HOME s into it). The race behind them falls away under it, to
## COLLAR_RIVER of itself.
const COLLAR_HUSH := 7.0
const COLLAR_RIVER := 0.22
const COLLAR_HOME := 31.45
## The grin he was made with goes off his face, till he puts it back on for
## "Course you will. I'm wonderful." (corin_grin; Figure3D.smile, below 0).
## (30 December: -2.6 on his old face, made with twice the smile of his Smart Mesh one)
const CORIN_SOBER := -1.1
## The hero's collar's point as it's drawn (read in his bones' own pass: read
## outside it, a bone is where the clip alone has it).
static var _drawn := {}
static var collar_set := 0
static var collar_gap := -1.0


## Which of Corin's hands is the far one from the hero, and the way to him.
static func _collar_side(w: World, corin: Figure3D) -> Array:
	var to_p := w.player.global_position - Cine.body(w, "corin").global_position
	to_p.y = 0.0
	to_p = to_p.normalized()
	return ["right" if to_p.dot(corin.facing().cross(Vector3.UP)) < 0.0 else "left", to_p]


static func _watch_drawn(me: Figure3D) -> void:
	_drawn = {}
	var mine := func() -> void:
		_drawn["point"] = CollarUp.on_bone(me, "Spine2", COLLAR_POINT)
	me._skel.skeleton_updated.connect(mine)
	me.set_meta("drawn_watch", mine)


static func _watch_drawn_end(me: Figure3D) -> void:
	if is_instance_valid(me) and me.has_meta("drawn_watch"):
		var c: Callable = me.get_meta("drawn_watch")
		if me._skel.skeleton_updated.is_connected(c):
			me._skel.skeleton_updated.disconnect(c)
		me.remove_meta("drawn_watch")
	_drawn = {}


## The way the hero's chest faces, turned `deg` to Corin, and across it to his
## left.
static func _chest(me: Figure3D, to_p: Vector3, deg: float) -> Array:
	var out := me.facing()
	var by := deg_to_rad(deg) * signf(out.signed_angle_to(-to_p, Vector3.UP))
	return [out.rotated(Vector3.UP, by), to_p.rotated(Vector3.UP, by)]


static func _hand_at_collar(me: Figure3D, to_p: Vector3) -> Vector3:
	var point: Vector3 = _drawn.get("point", CollarUp.on_bone(me, "Spine2", COLLAR_POINT))
	if point == Vector3.INF:
		point = me.bone_pos("Neck") + me.facing() * 0.06
	var c := _chest(me, to_p, me._turn_in_now)
	return point - (c[1] as Vector3) * COLLAR_HAND.x + (c[0] as Vector3) * COLLAR_HAND.y + Vector3(0, COLLAR_HAND.z, 0)


static func corin_collar(w: World) -> void:
	w.hud.dialogue.close()
	var cf = Cine.fig(w, "corin")
	var pf = w.player_doll
	if not (cf is Figure3D) or not (pf is Figure3D):
		await Cine.wait(w, 0.5)
		return
	var corin := cf as Figure3D
	var me := pf as Figure3D
	var st := _collar_side(w, corin)
	var side: String = st[0]
	var to_p: Vector3 = st[1]
	var out := me.facing()
	out.y = 0.0
	out = out.normalized()
	# the two of them close, from in front: both their faces, and the collar
	var cb := Cine.body(w, "corin")
	var moved := to_p * COLLAR_SHUFFLE if _corin_on_wall(w) else Vector3.ZERO
	var look := (Cine.head(w, "corin") + moved + Cine.head(w, "player")) * 0.5 - Vector3(0, 0.15, 0)
	var cam := look + out * 1.5 + to_p * 0.06 + Vector3(0, 0.08, 0)
	Cine.drift(w, cam, cam - out * 0.1, look, look, 6.0, 28.0)
	corin.eyes_on(CollarUp.on_bone(me, "Spine2", COLLAR_POINT))
	me.eyes_on(Cine.head(w, "corin") + moved)
	# round to each other, at the waist: he first, and the hero to him
	corin.turn_in(w.player.global_position, COLLAR_TURN, 0.9)
	corin.look_turn = COLLAR_LOOK[0]
	me.look_turn = COLLAR_LOOK[1]
	me.turn_in(cb.global_position, COLLAR_TURN_ME, 1.2)
	# up along the wall to him, his near hand going with him, to prop him there
	if moved != Vector3.ZERO:
		corin.shift_seat(cb.global_position + moved, corin.facing(), 0.6, 0.02)
		if w.has_meta("pond_CorinRestL"):
			var rest = w.get_meta("pond_CorinRestL")
			if rest is Node3D and is_instance_valid(rest):
				var prop: Vector3 = corin.to_world(COLLAR_PROP[0] * corin.stature()) + moved
				prop.y = (rest as Node3D).global_position.y
				# (out round his hip as he turns, not through it)
				_hand_by(rest, (rest as Node3D).global_position.lerp(prop, 0.5) + to_p * 0.12 + Vector3(0, 0.05, 0), prop, 0.8)
				corin.palm_round("left", Vector3.DOWN, 0.8, 1.0, true, COLLAR_PROP[1])
				corin.elbow("left", COLLAR_PROP[2] * corin.stature(), 0.8)
	_watch_drawn(me)
	var hand := Node3D.new()
	hand.name = "CollarSet"
	w.add_child(hand)
	# (from where it's resting: a bone read here is where the clip has it)
	var was := corin._reach_target(side)
	var from := was.global_position if was != null else corin.bone_pos(("Left" if side == "left" else "Right") + "Hand")
	hand.global_position = from
	w.set_meta("corin_collar_hand", hand)
	Music.ease_under(COLLAR_HUSH, 1.6, 60.0, 2.0)   # (till corin_hold, or he lets go)
	# up off his thigh by a point out in front of the two of them, and in
	var turned := _chest(me, to_p, COLLAR_TURN_ME)
	var chest: Vector3 = turned[0]
	var across: Vector3 = turned[1]
	corin.palm_round(side, (-chest + across * COLLAR_PALM).normalized(), COLLAR_REACH * 0.9, 0.47, false, (across + Vector3.UP * COLLAR_UP).normalized())
	corin.elbow(side, COLLAR_ELBOW * Vector3(1.0 if side == "right" else -1.0, 1, 1) * corin.stature(), COLLAR_REACH * 0.8)
	corin._reach(side, hand, 0.12)
	var go := w.create_tween()
	go.tween_method(func(u: float) -> void:
		if is_instance_valid(hand) and is_instance_valid(me):
			var on_it := _hand_at_collar(me, to_p)
			var by := from.lerp(on_it, 0.45) + out * 0.2 + Vector3(0, 0.06, 0)
			var q := 1.0 - u
			hand.global_position = from * q * q + by * 2.0 * q * u + on_it * u * u, 0.0, 1.0, COLLAR_REACH).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await go.finished
	if not is_instance_valid(w) or not w.is_inside_tree() or not is_instance_valid(hand):
		return
	# taken hold of and put right, two small tugs; and his hand stays on it,
	# wherever the hero's chest goes after
	Sfx.prop("cloth_pull", -3.0)
	corin.curl(side, COLLAR_GRIP, 0.2)
	var tug := [0.0]
	var set_it := w.create_tween()
	for k in 2:
		set_it.tween_method(func(v: float) -> void: tug[0] = v, 0.0, 1.0, 0.14).set_trans(Tween.TRANS_SINE)
		set_it.tween_method(func(v: float) -> void: tug[0] = v, 1.0, 0.0, 0.2).set_trans(Tween.TRANS_SINE)
	_hand_stays(w, hand, me, to_p, tug)
	await set_it.finished
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	collar_set += 1
	# he looks up from it
	corin.eyes_on(Cine.head(w, "player"))
	await Cine.wait(w, 0.55)
	if not is_instance_valid(corin) or not is_instance_valid(me):
		return
	# (read as his hand's drawn, in his bones' own pass: the nearest of his
	# fingers' joints)
	var joints := []
	for f in ["Index", "Middle", "Ring"]:
		for k in ["1", "2", "3"]:
			joints.append(corin._skel.find_bone(("Left" if side == "left" else "Right") + "Hand" + f + k))
	var read_it := func() -> void:
		var point: Vector3 = _drawn.get("point", CollarUp.on_bone(me, "Spine2", COLLAR_POINT))
		var gap := INF
		for j: int in joints:
			if j >= 0:
				gap = minf(gap, (corin._skel.global_transform * corin._skel.get_bone_global_pose(j).origin).distance_to(point))
		collar_gap = gap
	corin._skel.skeleton_updated.connect(read_it, CONNECT_ONE_SHOT)


## His hand kept on the hero's collar as the two of them lean, until it's let
## go of (the world's "corin_collar_hand" taken back).
static func _hand_stays(w: World, hand: Node3D, me: Figure3D, to_p: Vector3, tug: Array) -> void:
	while is_instance_valid(w) and w.is_inside_tree() and is_instance_valid(hand) and is_instance_valid(me) \
			and w.has_meta("corin_collar_hand") and w.get_meta("corin_collar_hand") == hand:
		hand.global_position = _hand_at_collar(me, to_p) - (to_p + Vector3(0, 0.6, 0)) * COLLAR_TUG * float(tug[0])
		await w.get_tree().process_frame


## The collar's straight, and his hand is still there. Neither of them moves:
## they look at each other, and it goes on a breath longer than it should.
static func corin_hold(w: World) -> void:
	w.hud.dialogue.close()
	var corin := Cine.fig(w, "corin") as Figure3D
	var me := w.player_doll as Figure3D
	if corin == null or me == null:
		return
	if not Music.hold_on("corin_collar"):
		Music.hold_on("corin_held")
	Ambience.low_to = COLLAR_RIVER
	# in on the two of them, slowly
	var out := me.facing()
	var mid := (Cine.head(w, "corin") + Cine.head(w, "player")) * 0.5 - Vector3(0, 0.15, 0)
	Cine.drift(w, mid + out * 1.42 + Vector3(0, 0.08, 0), mid + out * 1.24 + Vector3(0, 0.06, 0), mid, mid + Vector3(0, 0.03, 0), 8.0, 28.0)
	corin.eyes_on(Cine.head(w, "player"))
	me.eyes_on(Cine.head(w, "corin"))
	me.pant(0.18, 0.4, 0.9)
	corin.pant(0.18, 0.4, 0.9)
	await Cine.wait(w, 0.5)
	var sober := w.create_tween()
	sober.tween_method(corin.smile, corin.smile_now(), CORIN_SOBER, 1.2).set_trans(Tween.TRANS_SINE)
	await Cine.wait(w, 1.9)


## The grin back on his face, over what's just happened (it doesn't wait).
static func corin_grin(w: World, secs := 0.5) -> void:
	var corin := Cine.fig(w, "corin") as Figure3D
	if corin == null or is_zero_approx(corin.smile_now()):
		return
	w.create_tween().tween_method(corin.smile, corin.smile_now(), 0.0, secs).set_trans(Tween.TRANS_SINE)


static func corin_collar_off(w: World) -> void:
	w.hud.dialogue.close()
	var cf = Cine.fig(w, "corin")
	var me := w.player_doll as Figure3D
	var hand: Node3D = w.get_meta("corin_collar_hand") if w.has_meta("corin_collar_hand") else null
	if not (cf is Figure3D) or hand == null or not is_instance_valid(hand):
		if w.has_meta("corin_collar_hand"):
			w.remove_meta("corin_collar_hand")
		return
	var corin := cf as Figure3D
	var side: String = _collar_side(w, corin)[0]
	var out := corin.facing()
	# (he sees where his hand is)
	corin.eyes_on(hand.global_position)
	await Cine.wait(w, COLLAR_LINGER)
	if not is_instance_valid(w) or not w.is_inside_tree() or not is_instance_valid(hand):
		return
	# out to the two of them as he takes it back
	var mid := (Cine.head(w, "corin") + Cine.head(w, "player")) * 0.5 - Vector3(0, 0.12, 0)
	Cine.move(w, mid + out * 1.9 + Vector3(0, 0.05, 0), mid, 1.6, 30.0)
	Sfx.prop("cloth_smooth", -4.0)
	# (his own tune's way home; a piece of Gary's own goes back to where it was)
	Music.hold_off(COLLAR_HOME if Music.current == "corin_evening" else -1.0)
	Ambience.low_to = 1.0
	w.remove_meta("corin_collar_hand")   # (his hand's his own: _hand_stays ends)
	if me != null:
		_watch_drawn_end(me)
	corin.pant(0.0, 0.42, 0.8)
	corin.turn_in(Vector3.INF, 0.0, 1.1)
	corin.look_turn = 1.0
	# (down to his own lap, by a way out in front of him, as he turns back)
	var off := hand.global_position
	var lap := corin.to_world(COLLAR_LAP * Vector3(1.0 if side == "right" else -1.0, 1, 1) * corin.stature())
	corin.curl(side, 0.0, 0.3)
	corin.elbow(side, SPARE_ELBOW * Vector3(1.0 if side == "right" else -1.0, 1, 1) * corin.stature(), 0.7)
	corin.palm_round(side, Vector3.DOWN, 0.65, 0.0, true, SPARE_FINGERS * Vector3(1.0 if side == "right" else -1.0, 1, 1))
	var away := w.create_tween()
	away.tween_method(func(u: float) -> void:
		if is_instance_valid(hand):
			var by := off.lerp(lap, 0.5) + out * 0.12
			hand.global_position = off * (1.0 - u) * (1.0 - u) + by * 2.0 * (1.0 - u) * u + lap * u * u, 0.0, 1.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await away.finished
	if _corin_on_wall(w):
		_corin_rests(w, 0.45)
		# (sat up close now, the wall by his hip is under the hero's leg)
		AshfordP1.lap_hands(w, "corin", ["left"], 0.6, "thigh", Vector3.INF, Vector3(0, 0, 1))
		corin.elbow("left", CLOSE_ELBOW * corin.stature(), 0.6)
	else:
		corin.palm(side, Vector3.ZERO, 0.35)
		corin.elbow(side, Vector3.INF, 0.35)
		corin.let_go(0.4)
	# (he looks at the water, not at him; the hero's a moment longer sitting up)
	var here := Cine.body(w, "corin").global_position
	corin.eyes_on(here + out * 4.0 - (w.player.global_position - here).normalized() * 1.5 + Vector3(0, 0.7, 0))
	await Cine.wait(w, 0.35)
	if me != null:
		me.turn_in(Vector3.INF, 0.0, 1.3)
		me.look_turn = 1.0
		me.pant(0.0, 0.42, 0.8)
	await Cine.wait(w, 1.0)
	hand.queue_free()
	if me != null:
		me.eyes_on(null)
	await Cine.wait(w, 0.4)
	if is_instance_valid(corin):
		corin.eyes_on(null)


# ======================================================= Tilly's moth ===

## "The protagonist kneels and gently touches the edge of the card. Instantly,
## the grey crystal surface flares with warm amber light. A spectral Lantern
## Moth flutters up from the card, circling Tilly's head." Then it sinks back
## into her card (it goes grey again by evening).
## How far from the card they kneel to touch it (m, on the ground: within a
## kneeling arm's reach of it), how long the going down takes before the hand
## goes out, the hand's way to it, and how long it's on the card before the
## card wakes (s).
const MOTH_TOUCH_FROM := 0.35
const MOTH_ASIDE := 0.15
const MOTH_KNEEL := 0.6
const MOTH_REACH := 0.45
const MOTH_TOUCH_HOLD := 0.2
## How far they bend forward over their knee to it (Figure3D.kneel's lean).
const MOTH_LEAN := 0.5

## How wide her mouth opens at it (Figure3D.jaw), and whether she did (the
## tests read it).
const TILLY_GASP := 0.8
static var tilly_gasped := false

## Tilly as the moth comes out of her card (18 November, Gary's yes: "her
## whole body reacts"): up on her toes with the gasp and both hands to her
## mouth (her fingers up, her palms to her face, either side of the middle
## of her lips), held a breath; then down onto her heels a little and her
## hands together under her chin, held there while she watches it go round
## her head (moth_for_tilly lets them go). Each place is in her own frame,
## from her mouth (Figure3D.MOUTHS: where her lips are), in a grown-up's
## metres, made her size by her face's (MOUTHS' third).
const TILLY_TOES := 1.0
const TILLY_TOES_AFTER := 0.45
const TILLY_HANDS_UP := 0.34
const TILLY_HANDS_HELD := 0.7
## the hands at her mouth: across from its middle, down, out in front
const TILLY_AT_MOUTH := Vector3(0.028, -0.01, 0.075)
## and together under her chin
const TILLY_UNDER_CHIN := Vector3(0.012, -0.11, 0.13)
## (for the tests: her hands went up to her mouth)
static var tilly_hands_up := false

static func _tilly_thrilled(w: World, tf: Figure3D) -> void:
	var size := tf._mouth_size()
	var hb := tf._skel.find_bone("Head")
	if hb < 0:
		return
	# her mouth in her own frame (x to her left, y up, z ahead)
	var e = Figure3D.MOUTHS.get(tf._model_name)
	var lips: Vector3 = (e as Array)[0] if e != null else Vector3(0, 0.03, 0.15)
	var m := tf.to_own(tf._skel.global_transform * tf._skel.get_bone_global_pose(hb) * lips)
	# (27 December: her card's in the one hand, all through it. Both of them
	# went to her mouth, and it hung in the air in front of her till she'd done)
	var free: Array = ["right"] if tf.pinching("left") != null else ["left", "right"]
	var hands := {}
	for side: String in free:
		var n := Node3D.new()
		n.name = "TillyHand_" + side
		var sgn := 1.0 if side == "left" else -1.0
		tf.carry(n, m + Vector3(TILLY_AT_MOUTH.x * sgn, TILLY_AT_MOUTH.y, TILLY_AT_MOUTH.z) * size)
		hands[side] = n
	tf.tiptoe(TILLY_TOES, 0.2)
	for side: String in free:
		tf.elbow(side, Vector3.INF, TILLY_HANDS_UP)
		tf._reach(side, hands[side], TILLY_HANDS_UP)
		# (its palm to her face, fingers up)
		tf.palm(side, Vector3(0, 0, -1), TILLY_HANDS_UP, 0.6, true, Vector3(0, 1, 0))
	tilly_hands_up = true
	await Cine.wait(w, TILLY_HANDS_UP + TILLY_HANDS_HELD)
	if not is_instance_valid(tf):
		return
	tf.tiptoe(TILLY_TOES_AFTER, 0.5)
	for side: String in free:
		var sgn := 1.0 if side == "left" else -1.0
		var to := m + Vector3(TILLY_UNDER_CHIN.x * sgn, TILLY_UNDER_CHIN.y, TILLY_UNDER_CHIN.z) * size
		var n: Node3D = hands[side]
		if is_instance_valid(n):
			w.create_tween().tween_property(n, "position", to, 0.5).set_trans(Tween.TRANS_SINE)
		# (palms together, fingers up and a little forward: hands clasped)
		tf.palm(side, Vector3(-sgn, 0, 0), 0.5, 0.3, true, Vector3(0, 0.8, 0.6))

## How long the grey card is held before the moth wakes (s).
const MOTH_HOLD := 2.0


static func moth_for_tilly(w: World) -> void:
	var v := village(w)
	var card: Node3D = AshfordP1.meta(w, "tilly_card_node")
	if card == null or not is_instance_valid(card):
		await AshfordP1.tilly_up(w)
		card = w.get_meta("tilly_card_node")
	# (17 December, the morning review's 32 and the night review's 19: by
	# pressing and holding it, two seconds, as Bram signed the Last Page)
	await AshfordP1.use(w, card, "moth", 0.0, Vector3.INF, 0.32, MOTH_HOLD)
	w.busy = true
	w.cine = true
	var pf = w.player_doll
	var tb := Cine.body(w, "tilly")
	var p := w.player.global_position
	var to_t := tb.global_position - p
	to_t.y = 0.0
	to_t = to_t.normalized()
	# (18 November, Gary: "When player touches Tilly card he actually has to
	# reach over and touch it". They went down on one knee where they stood,
	# as much as a metre and a half from her, and put a hand out at the card
	# from there: it stopped in the air well short of it, and the card lit
	# all the same.) They step up to her first, until the card is within
	# their arm's reach kneeling (MOTH_TOUCH_FROM of it, on the ground), and
	# face it; then down on one knee, the hand out to the card's near edge,
	# and the card wakes as the fingers get there, not before.
	var card_flat := card.global_position - p
	card_flat.y = 0.0
	if card_flat.length() > 0.05:
		to_t = card_flat.normalized()
	# (a little to their own left of straight in front of her: the foot they
	# plant as they kneel goes down beside her, not on her toes, and the card
	# is in front of the shoulder of the hand that reaches for it)
	var stand := card.global_position - to_t * MOTH_TOUCH_FROM + Vector3.UP.cross(to_t) * MOTH_ASIDE
	stand.y = p.y
	if Vector2(stand.x - p.x, stand.z - p.z).length() > 0.06:
		await Cine.path(w, "player", [stand], 1.0)
		if not is_instance_valid(w) or not w.is_inside_tree():
			return
		p = w.player.global_position
	Cine.look(w, "player", p + to_t * 3.0)
	var perp := to_t.cross(Vector3.UP).normalized()
	var look := tb.global_position + Vector3(0, 1.1, 0)
	Cine.move(w, AshfordP1.clear_cam(w, [p + to_t * 0.6 + perp * 3.6 + Vector3(0, 1.5, 0), p + to_t * 0.6 - perp * 3.6 + Vector3(0, 1.5, 0),
		p + to_t * 0.6 + perp * 3.0 + Vector3(0, 2.4, 0)], look, ["player", "tilly"]), look, 0.8, 38.0)
	# down on one knee, a hand to the card's edge
	# (a real kneel, Figure3D.kneel: the "lift" clip held part-way, which this
	# was until 18 November, is a stoop with the shoulders still 1.3 m up, and
	# a card held at a seven-year-old's waist was 75 cm from them: out of
	# reach from anywhere)
	if pf is Figure3D:
		(pf as Figure3D).kneel(MOTH_KNEEL, MOTH_LEAN, false, true)
		await Cine.wait(w, MOTH_KNEEL)
		var touch := Node3D.new()
		w.add_child(touch)
		touch.global_position = card.global_position - to_t * 0.03
		# (the fingers to it, the palm down over its edge)
		(pf as Figure3D).palm("right", Vector3.DOWN, MOTH_REACH, 0.5)
		(pf as Figure3D).reach(null, touch, MOTH_REACH)
		(pf as Figure3D).eyes_on(card.global_position)
		touch.set_meta("free_later", true)
		w.set_meta("moth_touch", touch)
		await Cine.wait(w, MOTH_REACH + MOTH_TOUCH_HOLD)
	else:
		await Cine.wait(w, 0.5)
	# the grey card flares amber
	var cg := card.get_node_or_null("CardGlow") as Node3D
	if cg != null:
		var gt := w.create_tween()
		gt.tween_property(cg, "scale", cg.scale * 2.4, 0.4).set_trans(Tween.TRANS_SINE)
	var cls = w.area.get_script_constant_map().get("LanternMothFlight")
	var moth: Node3D = cls.new()
	w.add_child(moth)
	var from := card.global_position
	moth.global_position = from
	moth.scale = Vector3.ONE * 0.05
	var grow := w.create_tween()
	grow.tween_property(moth, "scale", Vector3.ONE * 1.8, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# (18 November, Gary's yes: "Tilly: she gasps and smiles when the moth
	# appears".) Her mouth open as it comes up out of her card, held a
	# breath, and shut again into a smile that stays while it's round her
	# head; her eyes on it all the way (the flight, below).
	var tf = Cine.fig(w, "tilly")
	var tfig: Figure3D = tf as Figure3D if tf is Figure3D and (tf as Figure3D).has_mouth() else null
	if tfig != null:
		tilly_gasped = true
		var face := w.create_tween()
		face.tween_interval(0.12)
		face.tween_method(tfig.jaw, 0.0, TILLY_GASP, 0.16)
		face.tween_interval(0.6)
		face.tween_method(tfig.jaw, TILLY_GASP, 0.0, 0.35)
		face.parallel().tween_method(tfig.smile, 0.0, 1.0, 0.5)
		# (18 November, Gary's yes: "her whole body reacts".) Up on her toes
		# with the gasp, both hands up to her mouth; then, smiling, her hands
		# come down together under her chin as she watches it go round
		_tilly_thrilled(w, tfig)
	if pf is Figure3D:
		# (the hand stays on it a moment as the moth comes up out of it)
		await Cine.wait(w, 0.35)
		(pf as Figure3D).let_go(0.4)
		(pf as Figure3D).palm("right", Vector3.ZERO, 0.4)
		(pf as Figure3D).eyes_on(null)
		# (up off their knee as the moth goes up round her head)
		(pf as Figure3D).rise(0.7)
	# twice round Tilly's head
	var head := Cine.head(w, "tilly") + Vector3(0, 0.12, 0)
	var r := 0.55
	var a0 := atan2(-to_t.z, -to_t.x)
	var flight := w.create_tween()
	flight.tween_method(func(u: float) -> void:
		var pos: Vector3
		var ring := head + Vector3(cos(a0) * r, 0.0, sin(a0) * r)
		if u < 0.15:
			var k := u / 0.15
			pos = from.lerp(ring, k * k * (3.0 - 2.0 * k)) + Vector3(0, sin(k * PI) * 0.25, 0)
		elif u < 0.85:
			var k2 := (u - 0.15) / 0.7
			var a := a0 + k2 * TAU * 2.0
			pos = head + Vector3(cos(a) * r, sin(k2 * TAU * 3.0) * 0.1, sin(a) * r)
		else:
			var k3 := (u - 0.85) / 0.15
			pos = ring.lerp(card.global_position + Vector3(0, 0.05, 0), k3 * k3 * (3.0 - 2.0 * k3))
		if is_instance_valid(moth):
			moth.fly_to(pos)
			if tfig != null and is_instance_valid(tfig):
				tfig.eyes_on(pos), 0.0, 1.0, 6.0)
	Cine.look(w, "tilly", head + Vector3(0, 0.4, 0))
	await flight.finished
	if tfig != null and is_instance_valid(tfig):
		# (her eyes her own again; the smile goes more slowly; her hands down
		# and her heels too)
		tfig.eyes_on(null)
		if tfig.pinching("left") != null:
			AshfordP1.card_in_hers(tfig, card, AshfordP1.CARD_SHOWN, 0.6)
		else:
			tfig.let_go(0.6)
			tfig.palm("left", Vector3.ZERO, 0.6)
			tfig.palm("right", Vector3.ZERO, 0.6)
		tfig.tiptoe(0.0, 0.5)
		for n in tfig._pivot.get_children():
			if String(n.name).begins_with("TillyHand"):
				n.queue_free()
		w.create_tween().tween_method(tfig.smile, 1.0, 0.0, 2.2).set_delay(1.2)
	# back into her card, and its light goes down again
	var back := w.create_tween()
	back.tween_property(moth, "scale", Vector3.ONE * 0.05, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await back.finished
	moth.queue_free()
	if cg != null:
		var gt2 := w.create_tween()
		gt2.tween_property(cg, "scale", cg.scale / 2.4, 0.8)
	var t = AshfordP1.meta(w, "moth_touch")
	if t != null and is_instance_valid(t):
		(t as Node).queue_free()
	w.remove_meta("moth_touch")
	Cine.look(w, "tilly", p)
	AshfordP1.two_shot(w, "player", "tilly", 3.0, 1.2, 38.0)
	await Cine.wait(w, 0.4)


# ================================================================ scenes ===

## The scenes ashford.gd's v7 talk trees call for. True if it was one of these.
static func scene(name: String, w: World) -> bool:
	match name:
		"after_lantern":
			await after_lantern(w)
		"corin_off":
			await corin_off(w)
		"bram_pleased":
			await bram_pleased(w)
		"bram_smile":
			await bram_smile(w)
		"afternoon":
			await afternoon(w)
		"sunset":
			w.hud.dialogue.close()
			await sunset(w)
		"tilly_face":
			await AshfordP1.tilly_up(w)
		"moth_for_tilly":
			await moth_for_tilly(w)
		"tam_bread":
			await tam_bread(w)
		"tam_bread_away":
			await tam_bread_away(w)
		"tam_to_nell":
			await tam_to_nell(w)
		"corin_button":
			await corin_button(w)
		"corin_collar":
			await corin_collar(w)
		"corin_collar_off":
			await corin_collar_off(w)
		"corin_hold":
			await corin_hold(w)
		"corin_grin":
			corin_grin(w)
		"hold_stall":
			await hold_stall(w)
		"wall_sit":
			await wall_sit(w)
		"wall_up":
			wall_up(w)
		"beat":
			# (Corin's beats: on the race wall his head turns, not his body)
			if not _corin_on_wall(w):
				return false
			await _corin_beat(w)
		"beat_bram":
			await AshfordP1.beat(w, "bram")
		"day_objective":
			set_day_objective(w)
		# (17 December, the critic's Prologue review)
		"pause":
			w.hud.dialogue.close()
			await Cine.wait(w, 0.8)
		"tam_wheel":
			await tam_wheel(w)
		"tam_wheel_push":
			await tam_wheel_push(w)
		"tam_wheel_boot":
			await tam_wheel_boot(w)
		"tam_wheel_end":
			await tam_wheel_end(w)
		"ned_stops", "ned_plays":
			# (his fiddle stops for the verse: he says it low, not sung)
			w.hud.dialogue.close()
			if name == "ned_stops":
				Music.duck(9.0, 12.0)
			await Cine.wait(w, 0.6)
		"bram_sky":
			# (the critic's 6: after "Put the barrel back." a breath, Bram's
			# eyes going up to the sky and staying there)
			w.hud.dialogue.close()
			var bb := Cine.body(w, "bram")
			if bb != null:
				Cine.look(w, "bram", bb.global_position + Vector3(-6.0, 5.0, 2.0))
			await Cine.wait(w, 1.6)
			if bb != null:
				Cine.look(w, "bram", w.player.global_position)
		"beat_tam":
			await AshfordP1.beat(w, "tam")
		"tam_deck_out":
			var tf = Cine.fig(w, "tam")
			if tf is Figure3D:
				(tf as Figure3D).act("talk", 1.0)
			await Cine.wait(w, 0.6)
		_:
			return false
	return true


# ================================ the critic's Prologue review, 17 December ===
# (Gary's "Add all the critics suggestions", 13:15. The words are ashford.gd's,
# where the voice sheet finds them.)

# ----------------------------------------------------------- Tam's wheel ---

## The critic's Prologue 1: "Can I help with it?" Tam calls his River Hound
## into the race; she puts her shoulder to the paddles and the wheel groans a
## quarter-turn and sticks. The player calls his Brookfin in beside her, and
## works it up to speed on the meter that lifts the cart off Corin at
## midnight (CartHeave, its words the wheel's), so the meter is met in calm.
## The wheel catches and runs on by itself, faster for the rest of the day;
## the Hound comes out, shakes herself, and sits on his boot.
## Where things stand, in the mill set's own frame (MillSet.spot): the Hound
## and Brookfin in the race just south of the wheel's rim, the player and Tam
## on the meadow by the mill's south gable, the camera on the race's far bank.
const WHEEL_HOUND := Vector3(2.3, 0.06, 1.2)
const WHEEL_FIN := Vector3(3.1, 0.12, 1.45)
const WHEEL_ME := Vector3(1.05, 0, 4.5)
const WHEEL_TAM := Vector3(0.3, 0, 4.0)
const WHEEL_CAM := Vector3(5.4, 2.0, 6.6)
const WHEEL_LOOK := Vector3(2.2, 0.8, 1.0)
## The meter's words for the wheel.
const WHEEL_HEAVE := {"title": "Get the wheel turning.", "heave": "PUSH", "pull": "LET GO", "how": {
	"phone": ["(Tap PUSH again and again.)", "(Tap LET GO when the marker's in the gold.)"],
	"tablet": ["(Tap PUSH again and again.)", "(Tap LET GO when the marker's in the gold.)"],
	"computer": ["(Press E again and again.)", "(Press F when the marker's in the gold.)"],
	"controller": ["(Press A again and again.)", "(Press X when the marker's in the gold.)"]}}


static func _wheel_spin(w: World):
	var v := village(w)
	if v == null or not v.has_meta("mill_set"):
		return null
	return (v.get_meta("mill_set") as Dictionary).get("spin")


static func tam_wheel(w: World) -> void:
	w.hud.dialogue.close()
	var v := village(w)
	var spin = _wheel_spin(w)
	var at_hound := MillSet.spot(WHEEL_HOUND)
	var at_wheel := MillSet.spot(Vector3(2.45, 0.6, -0.3))
	await Cine.fade(w, 1.0, 0.4)
	AshfordP1.put(w, "player", MillSet.spot(WHEEL_ME), at_wheel)
	AshfordP1.put(w, "tam", MillSet.spot(WHEEL_TAM), at_wheel)
	Cine.shot(w, MillSet.spot(WHEEL_CAM), MillSet.spot(WHEEL_LOOK), 40.0)
	await Cine.fade(w, 0.0, 0.5)
	# he calls her down out of his card, into the race
	var tf = Cine.fig(w, "tam")
	if tf is Figure3D:
		(tf as Figure3D).act("talk", 1.0)
	Sfx.prop("call_totem", -6.0)
	Cine.beast(w, "wheel_hound", "river_hound", at_hound + Vector3(0, 0, 1.4))
	Cine.look(w, "wheel_hound", at_wheel)
	v.glow_sprite(v, at_hound + Vector3(0, 0.6, 1.4), Color(0.5, 0.8, 1.0), 1.2, 0.6)
	Sfx.prop("step_water", -4.0)
	await Cine.wait(w, 0.6)
	# her shoulder to the paddles: the wheel groans a quarter-turn, and sticks
	var hb := Cine.body(w, "wheel_hound")
	if hb != null:
		var tw := w.create_tween()
		tw.tween_property(hb, "global_position", at_hound, 0.7).set_trans(Tween.TRANS_SINE)
	Cine.beast_play(w, "wheel_hound", "attack", 0.7)
	await Cine.wait(w, 0.5)
	if spin != null:
		Sfx.prop("crate_lift", -2.0, 0.55)
		var wheel: Node3D = spin.wheel
		spin.k = 0.0
		if is_instance_valid(wheel):
			var turn := w.create_tween()
			turn.tween_property(wheel, "rotation:x", wheel.rotation.x - PI * 0.5, 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			await turn.finished
	await Cine.wait(w, 0.4)


static func tam_wheel_push(w: World) -> void:
	w.hud.dialogue.close()
	var v := village(w)
	var spin = _wheel_spin(w)
	var at_fin := MillSet.spot(WHEEL_FIN)
	var at_wheel := MillSet.spot(Vector3(2.45, 0.6, -0.3))
	# (Call Brookfin into the race.): the water beside her, glowing
	var mark := Node3D.new()
	mark.name = "BrookfinMark"
	w.add_child(mark)
	mark.global_position = at_fin + Vector3(0, 0.35, 0)
	await AshfordP1.use(w, mark, "call_brookfin", 0.0, Vector3.INF, 0.45)
	mark.queue_free()
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	Sfx.prop("cast_tide", -6.0)
	Cine.beast(w, "wheel_fin", "brookfin", at_fin + Vector3(0, 0, 0.8))
	Cine.look(w, "wheel_fin", at_wheel)
	v.glow_sprite(v, at_fin + Vector3(0, 0.4, 0.8), Color(0.45, 0.8, 1.0), 1.0, 0.6)
	var fb := Cine.body(w, "wheel_fin")
	if fb != null:
		w.create_tween().tween_property(fb, "global_position", at_fin, 0.6).set_trans(Tween.TRANS_SINE)
	await Cine.wait(w, 0.7)
	# the meter: push, push, and let go in the gold
	var hb := Cine.body(w, "wheel_hound")
	var hound_at: Vector3 = hb.global_position if hb != null else Vector3.ZERO
	var fin_at := at_fin
	var qte := CartHeave.open(Cine.overlay(w)._root, WorldCoach.of(w.hud).device(), func(lift: float) -> void:
		if spin != null:
			spin.k = lift * 1.3
		# both straining at the paddles, a little further in as it comes
		if hb != null and is_instance_valid(hb):
			hb.global_position = hound_at + Vector3(0, 0, -0.18 * lift)
		if fb != null and is_instance_valid(fb):
			fb.global_position = fin_at + Vector3(0, 0, -0.15 * lift), WHEEL_HEAVE)
	await qte.done
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	# it catches the race and runs on by itself; the stones start up inside
	Sfx.prop("step_water", -2.0, 0.8)
	if spin != null:
		var up := w.create_tween()
		up.tween_property(spin, "k", MillSet.WHEEL_HELPED, 1.4).set_trans(Tween.TRANS_SINE)
	await Cine.wait(w, 1.6)


static func tam_wheel_boot(w: World) -> void:
	w.hud.dialogue.close()
	# she comes out of the race, shakes herself over him, and sits on his boot
	var hb := Cine.body(w, "wheel_hound")
	if hb == null:
		return
	var me := w.player.global_position
	var fwd := (MillSet.spot(Vector3(2.45, 0, -0.3)) - me)
	fwd.y = 0.0
	fwd = fwd.normalized()
	var boot := me + fwd * 0.55 + fwd.cross(Vector3.UP) * 0.12
	boot.y = me.y
	Cine.beast_play(w, "wheel_hound", "run", 1.0)
	await Cine.path(w, "wheel_hound", [MillSet.spot(Vector3(1.0, 0, 2.4)), boot], 2.2)
	if not is_instance_valid(hb):
		return
	Cine.look(w, "wheel_hound", me)
	Sfx.prop("step_water", -8.0, 1.3)
	var shake := w.create_tween()
	for k in 4:
		shake.tween_property(hb, "rotation:z", 0.22 if k % 2 == 0 else -0.22, 0.09)
	shake.tween_property(hb, "rotation:z", 0.0, 0.1)
	Cine.beast_play(w, "wheel_hound", "idle", 1.0)
	Cine.shot(w, me + fwd.cross(Vector3.UP) * -1.9 + fwd * 1.6 + Vector3(0, 1.0, 0), boot + Vector3(0, 0.45, 0), 38.0)
	Cine.look(w, "player", boot)
	await Cine.wait(w, 0.9)


static func tam_wheel_end(w: World) -> void:
	w.hud.dialogue.close()
	await Cine.fade(w, 1.0, 0.5)
	Cine.despawn(w, "wheel_hound")
	Cine.despawn(w, "wheel_fin")
	Cine.place(w, "tam", MillSet.spot(MillSet.TAM), w.player.global_position)
	Cine.look(w, "player", Cine.body(w, "tam").global_position)
	Cine.over_shoulder(w, "player", "tam", 1.0, 34.0)
	await Cine.fade(w, 0.0, 0.5)


# ------------------------------------------------------- overheard Ashford ---

## The critic's Prologue 3: the village talking in passing as the player
## walks the green, in the box Bram's "The green. Big pole, middle of it."
## uses (nothing to press, and it doesn't stop the walk). Who's nearest says
## the first line; each exchange is heard once (Game flag "overheard"),
## never during a scene, OVERHEAR_GAP apart. Ashford.OVERHEARD has the words.
const OVERHEAR_NEAR := 4.0
const OVERHEAR_GAP := 20.0


static func overhearing(w: World) -> void:
	if w == null or w.has_meta("overhearing"):
		return
	w.set_meta("overhearing", true)
	var since := OVERHEAR_GAP - 4.0
	while is_instance_valid(w) and w.is_inside_tree():
		await w.get_tree().create_timer(0.5, false).timeout
		if not is_instance_valid(w) or not w.is_inside_tree() or Game.flag("ash_lantern_duel"):
			break
		since += 0.5
		if since < OVERHEAR_GAP or not Game.flag("ash_started") or w.hud == null:
			continue
		if w.busy or w.cine or w.hud.menu_open() or w._talk_target != null or w.hud.dialogue.visible:
			continue
		var ph := phase()
		if ph == "morning":
			continue
		var heard: Array = Game.flag("overheard", [])
		for o in w.area.OVERHEARD:
			if heard.has(o.id) or not _overhear_ok(w, o, ph):
				continue
			var where := _overhear_at(w, o)
			if where == Vector3.INF or _flat(where, w.player.global_position) > OVERHEAR_NEAR:
				continue
			# (17 December, the build check's 1: not while the player's in
			# talking reach of someone, who'd cut it off; and heard only once
			# its last line has been shown, so one cut off comes round again)
			if _in_talk_reach(w):
				continue
			since = 0.0
			if await _overhear(w, o):
				heard = (Game.flag("overheard", []) as Array).duplicate()
				heard.append(o.id)
				Game.set_flag("overheard", heard)
			break
	if is_instance_valid(w):
		w.remove_meta("overhearing")


## Where an exchange is heard from: its first speaker's figure, or its "at"
## ("hendry": the doorstep of the cottage Mr Hendry sits outside). INF if
## there's nowhere to hear it.
static func _overhear_at(w: World, o: Dictionary) -> Vector3:
	if String(o.get("at", "")) == "hendry":
		var hb := Cine.body(w, "hendry")
		return hb.global_position if hb != null else Vector3.INF
	var b := Cine.body(w, String((o.lines[0] as Array)[0]))
	if b == null or not b.is_visible_in_tree():
		return Vector3.INF
	return b.global_position


static func _overhear_ok(w: World, o: Dictionary, ph: String) -> bool:
	for c in o.get("when", []):
		var cond := String(c)
		match cond:
			"afternoon", "evening", "morning":
				if ph != cond:
					return false
			"!morning":
				if ph == "morning":
					return false
			"corin_here":
				var cb := Cine.body(w, "corin")
				if cb == null or at_mill(cb.global_position):
					return false
			_:
				if cond.begins_with("!"):
					if Game.flag(cond.substr(1)):
						return false
				elif not Game.flag(cond):
					return false
	return true


## How near someone the player can talk to has to be for a passing exchange
## to wait (m): they'd walk into a talk mid-exchange.
const TALK_REACH := 3.0


static func _in_talk_reach(w: World) -> bool:
	var p := w.player.global_position
	for n in w.npcs:
		if n.body != null and is_instance_valid(n.body) and _flat(n.body.global_position, p) < TALK_REACH:
			return true
	return false


## One exchange, a line at a time, each speaker turned to the one before.
## True if every line was shown.
static func _overhear(w: World, o: Dictionary) -> bool:
	var prev := ""
	for l in o.lines:
		if not is_instance_valid(w) or not w.is_inside_tree() or w.busy or w.cine or w._talk_target != null:
			return false
		var who := String(l[0])
		var f = Cine.fig(w, who) if who != "" else null
		if who != "" and prev != "" and Cine.body(w, prev) != null:
			Cine.look(w, who, Cine.body(w, prev).global_position)
		if f is Figure3D:
			(f as Figure3D).talk_mouth(true, clampf(String(l[2]).length() / 15.0, 0.7, 4.0))
		await w.hud.dialogue.bark(String(l[1]), null, String(l[2]))
		prev = who
	return is_instance_valid(w) and not w.busy and not w.cine and w._talk_target == null


# ---------------------------------------------- Maudie at the bakery door ---

## The critic's Prologue 11: Maudie talkable at her door in the afternoon,
## her side before Corin's "She thinks I want to go." (Gary's "add all": she
## doesn't know why he's going.)
static func _maudie_mark(w: World) -> Node3D:
	var b := Cine.body(w, "corin_mam")
	if b == null:
		return null
	# (untyped: the mark goes with its figure, and a freed one can't be held
	# in a typed variable)
	var held = w.get_meta("maudie_mark") if w.has_meta("maudie_mark") else null
	var n: Node3D = held if held != null and is_instance_valid(held) else null
	if n == null:
		n = Node3D.new()
		n.name = "MaudieMark"
		b.add_child(n)
		n.position = Vector3(0, 1.05, 0)
		w.set_meta("maudie_mark", n)
	return n


static func _maudie_door(w: World) -> void:
	var mb := Cine.body(w, "corin_mam")
	if mb == null:
		return
	Cine.look(w, "player", mb.global_position)
	Cine.look(w, "corin_mam", w.player.global_position)
	Cine.over_shoulder(w, "player", "corin_mam", 1.0, 32.0)
	var line: Dictionary = w.area.MAUDIE_DOOR
	Cine.call_by(w, "corin_mam", "Maudie")
	await Cine.say(w, "corin_mam", String(line.say))
	Game.set_flag("maudie_door")
	Game.set_flag("met_maudie")


## The afternoon review's 6: Maudie at the stall, after the player has been
## told "Don't tell her." He doesn't; she's pushing Corin to go; neither knows.
static func _maudie_stall(w: World) -> void:
	var mb := Cine.body(w, "corin_mam")
	if mb == null:
		return
	Cine.look(w, "player", mb.global_position)
	Cine.look(w, "corin_mam", w.player.global_position)
	Cine.over_shoulder(w, "player", "corin_mam", 1.0, 32.0)
	Cine.call_by(w, "corin_mam", "Maudie")
	await Cine.say(w, "corin_mam", String((w.area.MAUDIE_AFTER_WALL as Dictionary).say))
	Game.set_flag("maudie_after_wall")


# ------------------------------------------------- Bram's second riddle ---

## The critic's Prologue 9: after sundown, once his first is solved, a second
## board on the barrel, with the Salamander and Tilly's moth.
static func _riddle2(w: World) -> void:
	await _barrel_riddle(w, w.area.RIDDLE2_BEFORE, {"v1": true, "id": "bram_riddle2", "name": "Bram's riddle"}, w.area.RIDDLE2_WON)


# ---------------------------------------------------------- Mr Hendry ---

## The critic's Prologue 7: the House's clerk for the valley, a thin young man
## on a kitchen chair outside the rose cottage just south-east of the inn, on the way to the green (the one the return to Ashford gives
## him, a grey door and a brass plate by then), a ledger on his
## knee, counting doors (Bram: "They're always early when a note falls
## due"). Afternoon only; he stays for the lighting, and goes after it
## (Gary's "2 b", 18 December). (A stand-in look until
## Gary's model: "merchant".)
const HENDRY_DOOR := Vector3(-13.0, 0, 16.0)   # (near here: the cottage nearest it, cottage_c, the rose cottage south-east of the inn)
const HENDRY_LOOK := "merchant"
const HENDRY_NAME := "Mr Hendry"
const CHAIR_H := 0.46


static func _hendry_spot(v: AshfordVillage) -> Dictionary:
	# (outside the front of the cottage nearest HENDRY_DOOR, as Maudie's door
	# is found: AshfordP1.mam_spot; a door-step out and a little more)
	var best: Dictionary = {}
	var bd := INF
	for h in v.houses:
		if h.get("inn", false):
			continue
		var d := (h.root as Node3D).global_position.distance_to(HENDRY_DOOR)
		if d < bd:
			bd = d
			best = h
	if best.is_empty():
		var tg := (Vector3.ZERO - HENDRY_DOOR)
		tg.y = 0.0
		var a := HENDRY_DOOR + tg.normalized() * 1.7
		a.y = v.height(a.x, a.z)
		return {"at": a, "faces": tg.normalized()}
	var root: Node3D = best.root
	var out := root.global_transform.basis.z
	out.y = 0.0
	out = out.normalized()
	var at: Vector3 = root.global_position + out * (float(best.D) * 0.5 + 1.5) + out.cross(Vector3.UP) * 0.9
	at.y = v.height(at.x, at.z)
	return {"at": at, "faces": out}


static func _hendry_place(w: World, ph: String) -> void:
	var v := village(w)
	if v == null:
		return
	var there := Cine.body(w, "hendry") != null
	if ph != "afternoon" or Game.flag("ash_evening"):
		# (not while he's passing to say goodbye: hendry_goes has him)
		if there and not w.has_meta("hendry_passing"):
			Cine.despawn(w, "hendry")
		var ch: Node3D = AshfordP1.meta(v, "hendry_chair")
		if ch != null and is_instance_valid(ch):
			ch.queue_free()
			v.remove_meta("hendry_chair")
		return
	if there:
		return
	var sp := _hendry_spot(v)
	var at: Vector3 = sp.at
	var faces: Vector3 = sp.faces
	var chair := Node3D.new()
	chair.name = "HendryChair"
	v.add_child(chair)
	chair.global_position = at
	chair.rotation.y = atan2(faces.x, faces.z)
	_kitchen_chair(v, chair)
	v.set_meta("hendry_chair", chair)
	Cine.spawn(w, "hendry", HENDRY_LOOK, at, HENDRY_NAME)
	AshfordP1.sit_down(w, "hendry", at, faces, CHAIR_H, 0.0)
	# (his hands on his thighs: folded as his clip has them they were 2 cm in his belly)
	AshfordP1.lap_hands(w, "hendry", ["left", "right"], 0.01)
	AshfordLife.solid(w, "hendry")


## A plain kitchen chair: four legs, a seat, a back (in its own frame, facing +z).
static func _kitchen_chair(v: AshfordVillage, chair: Node3D) -> void:
	var m = v.mats.wood
	v.box(chair, Vector3(0.44, 0.04, 0.42), Vector3(0, CHAIR_H - 0.02, 0), m)
	for sx in [-0.19, 0.19]:
		for sz in [-0.18, 0.18]:
			v.box(chair, Vector3(0.04, CHAIR_H - 0.04, 0.04), Vector3(sx, (CHAIR_H - 0.04) * 0.5, sz), m)
	for sx in [-0.19, 0.19]:
		v.box(chair, Vector3(0.04, 0.5, 0.04), Vector3(sx, CHAIR_H + 0.25, -0.19), m)
	v.box(chair, Vector3(0.42, 0.1, 0.03), Vector3(0, CHAIR_H + 0.42, -0.19), m)


static func _hendry_mark(w: World) -> Node3D:
	var b := Cine.body(w, "hendry")
	if b == null:
		return null
	# (untyped: the mark goes with its figure, and a freed one can't be held
	# in a typed variable)
	var held = w.get_meta("hendry_mark") if w.has_meta("hendry_mark") else null
	var n: Node3D = held if held != null and is_instance_valid(held) else null
	if n == null:
		n = Node3D.new()
		n.name = "HendryMark"
		b.add_child(n)
		n.position = Vector3(0, 0.85, 0)
		w.set_meta("hendry_mark", n)
	return n


static func _hendry(w: World) -> void:
	var hb := Cine.body(w, "hendry")
	if hb == null:
		return
	Cine.look(w, "player", hb.global_position)
	Cine.call_by(w, "hendry", HENDRY_NAME)
	Cine.over_shoulder(w, "player", "hendry", 1.0, 32.0)
	await w.run_steps(w.area.HENDRY, null)


## At sundown, once the lanterns are lit and the player has the green again:
## he stayed for the lighting (Gary's "2 b"), and goes now, his chair under
## his arm, along the ring road past
## the player, and his goodbye in the passing box ("Happy Lantern Night. I
## mean it."). Only if he was met. (The build check's 4: it ran inside the
## lighting, and the camera turned from the lit green to him.)


static func hendry_goes(w: World) -> void:
	if not Game.flag("hendry_met") or Game.flag("hendry_gone"):
		return
	Game.set_flag("hendry_gone")
	# the player's own again first
	var t := 0.0
	while is_instance_valid(w) and w.is_inside_tree() and (w.busy or w.cine or w.hud.dialogue.visible) and t < 60.0:
		await w.get_tree().create_timer(0.25, false).timeout
		t += 0.25
	if not is_instance_valid(w) or not w.is_inside_tree() or Game.flag("ash_lantern_duel"):
		return
	var v := village(w)
	var p := w.player.global_position
	var out := Vector3(p.x, 0, p.z)
	out = out.normalized() if out.length() > 0.5 else Vector3.BACK
	var along := out.cross(Vector3.UP)
	var at := func(q: Vector3) -> Vector3:
		q.y = v.height(q.x, q.z)
		return Cine.off_blockers(w, q)
	# across the green past the player, a couple of paces off, and on out
	# towards the ring road and the pass
	var from: Vector3 = at.call(p - along * 8.0 + out * 2.5)
	var near: Vector3 = at.call(p + out * 2.2)
	var to: Vector3 = at.call(p + along * 9.0 + out * 6.0)
	if Cine.body(w, "hendry") != null:
		Cine.despawn(w, "hendry")
	w.set_meta("hendry_passing", true)
	Cine.spawn(w, "hendry", HENDRY_LOOK, from, HENDRY_NAME)
	AshfordLife.solid(w, "hendry")
	# his chair under his arm
	var hb := Cine.body(w, "hendry")
	if hb != null:
		var chair := Node3D.new()
		chair.name = "HendryChair"
		hb.add_child(chair)
		_kitchen_chair(v, chair)
		chair.scale = Vector3.ONE * 0.85
		chair.position = Vector3(0.32, 0.55, -0.05)
		chair.rotation = Vector3(0.0, PI * 0.5, 0.25)
	await Cine.path(w, "hendry", [near], 1.25)
	if not is_instance_valid(w) or not w.is_inside_tree() or Cine.body(w, "hendry") == null:
		if is_instance_valid(w):
			w.remove_meta("hendry_passing")
		return
	Cine.look(w, "hendry", w.player.global_position)
	# (he waits a moment if the player's in the middle of something)
	var wait := 0.0
	while is_instance_valid(w) and w.is_inside_tree() and (w.busy or w.cine or w.hud.dialogue.visible) and wait < 20.0:
		await w.get_tree().create_timer(0.25, false).timeout
		wait += 0.25
	if is_instance_valid(w) and w.is_inside_tree() and not w.busy and not w.cine and not w.hud.dialogue.visible:
		Cine.look(w, "hendry", w.player.global_position)
		for st in w.area.HENDRY_GOES:
			if (st as Dictionary).has("say"):
				await w.hud.dialogue.bark(HENDRY_NAME, null, String(st.say))
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	await Cine.path(w, "hendry", [to], 1.3)
	if is_instance_valid(w):
		w.remove_meta("hendry_passing")
		Cine.despawn(w, "hendry")



# ------------------------------------------------------------ Tam's copper ---

## The critic's Prologue 5: the first customer's copper on the board, and the
## player's hand on it: a press. It's found again That Day, at the satchel
## (AshfordNight), kept after Tam's death, and Morrowen notices it beside
## "paid in full".
static func _stall_copper(w: World, v: AshfordVillage, table: Vector3, to_them: Vector3) -> void:
	var coin := copper_coin(v)
	v.add_child(coin)
	coin.global_position = table + to_them * 0.12 + Vector3(0, LOAF_TABLE_H + 0.16, 0)
	var drop := w.create_tween()
	drop.tween_property(coin, "global_position:y", table.y + LOAF_TABLE_H + 0.012, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await drop.finished
	Sfx.prop("dice_land", -16.0, 1.8)
	await AshfordP1.use(w, coin, "take_copper", 0.0, Vector3.INF, 0.2)
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	var pf = w.player_doll
	if pf is Figure3D:
		(pf as Figure3D).reach(null, coin, 0.25)
	await Cine.wait(w, 0.35)
	if pf is Figure3D:
		(pf as Figure3D).let_go(0.3)
	coin.queue_free()
	Game.set_flag("tam_copper")


## A copper coin, small and dull (the stall's, and the one found That Day).
static func copper_coin(v: AshfordVillage) -> Node3D:
	var coin := Node3D.new()
	coin.name = "Copper"
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.62, 0.36, 0.2)
	m.metallic = 0.8
	m.roughness = 0.45
	v.cyl(coin, 0.012, 0.012, 0.004, Vector3.ZERO, m, 12)
	return coin

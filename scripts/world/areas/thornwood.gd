extends RefCounted
## The Thornwood: the end of the Prologue's film (Master Script v7, P5,
## docs/script/v7_prologue.md): the night walk to Bram's hidden shelter in the
## hillside, his four boxes and the class deck chosen, his lesson duel and the
## night (ThornwoodShelter), the morning, the road where Dask steps out of the
## trees (Run to Ground; the first duel that gives experience), and the ridge
## with Solhaven below in Solmaris's light. The place itself is ThornwoodSet.
## (v3's riverbank and campfire are kept below, unused, for their staging.)

const NAME := "The Thornwood"
const SUBTITLE := "The road east"
const BOUNDS := Rect2(-60.0, -20.0, 120.0, 120.0)
const CAMERA_X_LIMIT := 60.0
const CUSTOM_ENV := true
## The film begins the moment the place is entered, from black (intro_frame).
const INTRO := true
const RESUMES := true

const SPAWNS := {
	"river": Vector3(-3.0, 0, -3.6),
}
const ENV := {}


static func npcs() -> Array:
	# v7: only Bram comes this way (Ashford's people stay behind with Corin)
	return [
		{"id": "bram", "look": "bram", "name": "Bram", "pos": ThornwoodSet.SPOTS.tunnel + Vector3(0.9, 0, -0.6), "talk": []},
	]


static func build(root: Node3D) -> void:
	var v := ThornwoodSet.new()
	v.name = "Thornwood"
	root.add_child(v)
	root.set_meta("village", v)
	(root as World).music = []


static func village(w: Node) -> ThornwoodSet:
	return w.get_meta("village") as ThornwoodSet


## Underfoot (12 November: footsteps): Bram's shelter under the rise is
## trodden earth; the wood itself is the world's own rule (its paths dirt,
## the rest grass).
static func surface_at(w: World, at: Vector3) -> String:
	if at.y < World.INDOORS_BELOW:
		return "dirt"
	# (later the same day: a splash where the ground is under the river)
	var v := village(w)
	if v != null and v.height(at.x, at.z) < ThornwoodSet.WATER_Y:
		return "water"
	return ""


## What the Thornwood sounds like where the camera is looking (12 November:
## World.ambience): the river within earshot of it; else by the part of the
## wood that's lit (ThornwoodSet.scene_kind): the fire in the clearing on
## the first night, birds by morning and on the ridge at dawn, crickets and
## an owl on the road. Bram's shelter is quiet.
const RIVER_HEARD := 16.0

static func ambience_at(w: World, at: Vector3) -> String:
	if at.y < World.INDOORS_BELOW:
		return ""
	var v := village(w)
	if v == null:
		return ""
	if absf(at.z - (ThornwoodSet.RIVER_Z + 3.0 * sin(at.x / 25.0))) < RIVER_HEARD:
		return "amb_river"
	match v.scene_kind:
		"camp":
			return "amb_camp"
		"morning", "ridge":
			return "amb_wood_day"
	return "amb_night"


## The first frame: black, before anything is seen.
static func intro_frame(w: World) -> void:
	w.cine = true
	Cine.overlay(w).black(true)


static func intro(_w: World) -> void:
	pass


## Every visit to the Thornwood is the film, so it always starts on black.
static func starts_black() -> bool:
	return true


static func arrival() -> Array:
	return [{"scene": "film"}]


static func scene(name: String, w: World) -> void:
	if name == "film":
		await _film(w, "shelter")


static func resume(w: World) -> void:
	if Game.flag("thornwood_done"):
		w.story_next.emit("solhaven")
		return
	if not Game.flag("arrived_thornwood_film"):
		return
	await _film(w, String(Game.flag("thorn_part", "shelter")))


## The film from `part` to the end; each part saves, so a closed game
## carries on from where it was.
static func _film(w: World, part: String) -> void:
	Game.set_flag("arrived_thornwood_film")
	var parts := ["shelter", "morning", "road", "ridge"]
	part = String({"river": "shelter", "camp": "shelter"}.get(part, part))
	var i0 := maxi(0, parts.find(part))
	for i in range(i0, parts.size()):
		Game.set_flag("thorn_part", parts[i])
		Game.save_game()
		match parts[i]:
			"shelter":
				if Game.flag("bram_deck") and Game.flag("practice_on"):
					# the game was closed during Bram's lesson: straight back to it
					var r := ThornwoodShelter.room(village(w))
					await Cine.begin(w)
					Cine.overlay(w).black(true)
					AshfordP1.sit_down(w, "bram", r.bram_seat, Vector3.BACK, 0.44, 0.0)
					AshfordP1.sit_down(w, "player", r.player_seat, Vector3.FORWARD, 0.44, 0.0)
					await ThornwoodShelter.lesson(w, r, [])
					await ThornwoodShelter.after_lesson(w, r)
				else:
					await ThornwoodShelter.night(w)
			"morning":
				await ThornwoodShelter.morning(w)
			"road":
				await _road(w)
			"ridge":
				await _ridge(w)
	Game.set_flag("thornwood_done")
	Game.save_game()
	w.story_next.emit("solhaven")


static func _sfx(w: World, sound: String, pitch := 1.0) -> void:
	var s: Sfx
	if w.has_meta("film_sfx") and is_instance_valid(w.get_meta("film_sfx")):
		s = w.get_meta("film_sfx")
	else:
		s = Sfx.new()
		w.add_child(s)
		w.set_meta("film_sfx", s)
	s.play(sound, pitch)


## Sends everyone but the named away (out of sight) for a scene.
static func _only(w: World, keep: Array) -> void:
	for n in w.npcs:
		var b: Node3D = n.body
		var on: bool = n.def.id in keep
		n.doll.visible = on
		if not on:
			b.global_position = Vector3(0, -50, 0)


# ------------------------------------------------------------ the river ---

## Out of the tunnel onto the riverbank (v3, P4). Above, Ashford burns. On
## the far bank the village huddles, safe: Corin, soot on his face, holding
## Tilly's hand, and his mam with her arm round Nell. Corin stays; Hob wades
## in and skims his nine cabbage Sparks across; Nell looks back at the mill.
static func _river(w: World) -> void:
	var v := village(w)
	v.set_scene("river")
	v.burn_crest()
	await Cine.begin(w)
	Cine.overlay(w).black(true)
	var t: Vector3 = ThornwoodSet.SPOTS.tunnel
	var fb: Vector3 = ThornwoodSet.SPOTS.far_bank
	var near: Vector3 = ThornwoodSet.SPOTS.near_bank
	var crest := ThornwoodSet.CREST + Vector3(0, v.height(ThornwoodSet.CREST.x, ThornwoodSet.CREST.z) + 4.0, 0)
	# everyone on their bank
	for n in w.npcs:
		n.doll.visible = true
	Cine.place(w, "bram", t + Vector3(0, 0, -1.6), near + Vector3(0, 0, 6))
	Cine.place(w, "player", t + Vector3(0, 0, -2.4), near + Vector3(0, 0, 6))
	for n in w.npcs:
		if n.def.id != "bram":
			Cine.place(w, String(n.def.id), n.def.pos, near)
	Cine.place(w, "nell", fb + Vector3(4.6, 0, -0.6), near)
	Cine.place(w, "corin_mam", fb + Vector3(3.95, 0, -0.35), near)
	_corin_holds_tilly(w, near)
	CardFace.warm_art(Prologue.HOB_SPARKS)   # (Hob's nine fan out on screen later)
	Music.play(["river_farewell", "menu_theme"], 2.0, true)
	# from behind the villagers, across the water, up to the burning crest
	Cine.shot(w, fb + Vector3(-2.6, 3.4, 11.0), crest + Vector3(0, 1.0, 0), 42.0)
	await Cine.fade(w, 0.0, 2.0)
	await Cine.drift(w, fb + Vector3(-2.6, 3.4, 11.0), fb + Vector3(-2.0, 2.8, 9.0), crest + Vector3(0, 1.0, 0), near + Vector3(0, 1.5, 0), 4.0)
	Cine.walk(w, "bram", near + Vector3(0.6, 0, 0.2), 1.6)
	await Cine.walk(w, "player", near + Vector3(-0.8, 0, 0.4), 1.5)
	Cine.look(w, "bram", fb)
	Cine.look(w, "player", fb)
	# Corin shouts across the water
	Cine.shot(w, near + Vector3(-1.2, 1.7, -1.6), Cine.head(w, "corin") + Vector3(0, -0.3, 0), 16.0)
	await Cine.say(w, "corin", "Go! I'll see to them!")
	Cine.over_shoulder(w, "corin", "player", 1.0, 32.0)
	var a := await Cine.choose(w, ["Come with us!", "We'll come back for you!"])
	Cine.shot(w, near + Vector3(-1.2, 1.7, -1.6), Cine.head(w, "corin") + Vector3(0, -0.2, 0), 14.0)
	if a == 0:
		await Cine.say(w, "corin", "And leave Mam? And Nell? Somebody's got to stay.")
		await Cine.wait(w, 0.8)
		await Cine.say(w, "corin", "Go!", 1.6)
	else:
		await Cine.say(w, "corin", "You'd better.")
		await Cine.wait(w, 0.8)
		await Cine.say(w, "corin", "Go on! Before they see you!")
	# Hob wades in up to his knees, and skims his cabbage Sparks over the shallows
	var hob := Cine.body(w, "hob")
	var hp := hob.global_position
	Cine.shot(w, hp + Vector3(-3.4, 1.7, 4.4), hp + Vector3(0, 1.1, 0), 36.0)
	await Cine.say(w, "hob", "Wait!", 1.2)
	# out from the far bank until the water would be over his knees
	var wade := Vector3(hp.x, 0, hp.z)
	while wade.z > 0.0 and v.height(wade.x, wade.z - 0.2) > ThornwoodSet.WATER_Y - 0.45:
		wade.z -= 0.2
	# from the near bank, across the water at him
	var from_near := Vector3(hp.x - 2.0, 0, -1.6)
	from_near.y = maxf(v.height(from_near.x, from_near.z), ThornwoodSet.WATER_Y) + 1.5
	Cine.shot(w, from_near, Vector3(hp.x, 0.6, 5.5), 36.0)
	await Cine.walk(w, "hob", wade, 1.3)
	Cine.look(w, "hob", w.player.global_position)
	# (a little wider and higher than his head: tighter, the folk on the far
	# bank behind him had their heads cut off by the top of the picture)
	Cine.shot(w, from_near, Cine.head(w, "hob") + Vector3(0, -0.1, 0), 34.0)
	await Cine.say(w, "hob", "These came up in my cabbages. Tam said this morning you'd need them more than me.")
	await _skim(w, hob.global_position + Vector3(0, 1.2, 0), w.player.global_position + Vector3(0.5, 0.1, 0.6))
	Prologue.hob_sparks()
	await Cine.reveal(w, Prologue.HOB_SPARKS, "NINE SPARKS", "from Hob's cabbages")
	# Nell stands apart from the others, looking back at the mill. She does not wave.
	var nell := Cine.body(w, "nell")
	Cine.place(w, "nell", nell.global_position + Vector3(1.6, 0, -0.2), crest + Vector3(14.0, 0, 0))
	var nf_at := nell.global_position + Vector3(-0.8, 0, -4.5)
	nf_at.y = maxf(v.height(nf_at.x, nf_at.z), ThornwoodSet.WATER_Y) + 1.5
	Cine.shot(w, nf_at, Cine.head(w, "nell") + Vector3(0, -0.15, 0), 20.0)
	await Cine.wait(w, 3.0)
	# up the hill, the roof of the Crooked Lantern falls in
	Cine.shot(w, near + Vector3(1.6, 1.4, 2.8), crest, 30.0)
	Cine.look(w, "bram", crest)
	await Cine.wait(w, 1.4)
	v.inn_roof_falls()
	_sfx(w, "sigil_strike", 0.6)
	await Cine.wait(w, 2.0)
	Cine.shot(w, Cine.body(w, "bram").global_position + Vector3(0.6, 1.75, 1.4), crest + Vector3(0, -2, 0), 34.0)
	await Cine.wait(w, 3.2)
	Cine.look(w, "bram", w.player.global_position)
	Cine.over_shoulder(w, "player", "bram", -1.0, 30.0)
	await Cine.say(w, "bram", "We'll come back, Sprout. I swear it on the Lantern.")
	await Cine.fade(w, 1.0, 1.6)


## Corin holding Tilly's hand on the far bank: she stands close at his side
## (the side she was on), both looking across at `near`, hand in hand.
static func _corin_holds_tilly(w: World, near: Vector3) -> void:
	var c := Cine.body(w, "corin")
	var t := Cine.body(w, "tilly")
	if c == null or t == null or not (Cine.fig(w, "tilly") is Figure3D) or not (Cine.fig(w, "corin") is Figure3D):
		return
	var look := near - c.global_position
	look.y = 0.0
	var right := look.normalized().cross(Vector3.UP)
	var side := right if (t.global_position - c.global_position).dot(right) >= 0.0 else -right
	var at := c.global_position + side * 0.55 + look.normalized() * 0.05
	at.y = 0.0   # on the ground there
	Cine.place(w, "tilly", at, near)
	Cine.hold_hands(w, "corin", "tilly", 0.01)


## A bundle of cards skimmed across the river: two skips and a splash, then
## at your feet.
static func _skim(w: World, from: Vector3, to: Vector3) -> void:
	var v := village(w)
	var b := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.1, 0.06, 0.14)
	b.mesh = bm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.75, 0.62, 0.3)
	b.material_override = m
	w.add_child(b)
	var water := ThornwoodSet.WATER_Y
	var pts := [from, from.lerp(to, 0.38), from.lerp(to, 0.68), to]
	pts[1].y = water
	pts[2].y = water
	for i in 3:
		var a: Vector3 = pts[i]
		var c: Vector3 = pts[i + 1]
		var hgt := 1.6 if i == 0 else 0.6
		var tw := w.create_tween()
		tw.tween_method(func(u: float) -> void:
			b.global_position = a.lerp(c, u) + Vector3(0, sin(u * PI) * hgt, 0)
			b.rotation.y += 0.3, 0.0, 1.0, 0.5 if i == 0 else 0.3)
		await tw.finished
		if i < 2:
			v.dust_puff(Vector3(c.x, water, c.z))
	await Cine.wait(w, 0.3)
	b.queue_free()


# ------------------------------------------------------------- the camp ---

## Bram's line on each of his old decks, as the player looks at its box.
const DECK_LINES := {
	"emberstorm": "Emberstorm. Goes first and goes hardest. I won a duke's bet with it, and I was sorry by morning.",
	"tidegrove": "Tidegrove. Patient. Mends what the others break, then drowns them. Nobody ever thanked me for a win with it.",
	"ironstone": "Ironstone. Takes a beating and gives it back twice. The one I'd pick, if I'm honest about myself.",
	"veilwild": "Veilwild. Tricks and dreams. It's won duels it had no business winning. I never quite trusted it.",
}
## The colours of the four card boxes (as they were in the cellar chest).
const BOX_COLS := {"emberstorm": Color(0.55, 0.16, 0.08), "tidegrove": Color(0.1, 0.25, 0.45), "ironstone": Color(0.35, 0.33, 0.3), "veilwild": Color(0.32, 0.16, 0.42)}


## The first night (v3, P5): the walk east, then Bram's fire in a clearing.
## Tam, and what the player told him; Bram's four old decks on a log, one of
## them chosen and its deck screen walked round; why Bram stopped taking money
## for duels. It ends on "Then I stopped."
static func _camp(w: World) -> void:
	var v := village(w)
	if Game.flag("practice_on"):
		# the game was closed during Bram's duel by the fire: straight back
		# into it, then the rest of the night
		v.set_scene("camp")
		_only(w, ["bram"])
		await Cine.begin(w)
		Cine.overlay(w).black(true)
		var c0: Vector3 = ThornwoodSet.SPOTS.camp
		c0.y = v.height(c0.x, c0.z)
		Cine.place(w, "bram", c0 + Vector3(-1.2, 0, -0.9), c0)
		Cine.place(w, "player", c0 + Vector3(1.0, 0, 1.2), c0)
		var sack0 := _camp_sack(w, c0 + Vector3(-1.75, 0, -0.35))
		Music.play(["thornwood", "menu_theme"], 2.0, true)
		await _camp_duel(w, c0, sack0)
		await _camp_night(w, c0, sack0)
		return
	v.set_scene("road")
	_only(w, ["bram"])
	await Cine.begin(w)
	Cine.overlay(w).black(true)
	# the road east, walking
	var road: Vector3 = ThornwoodSet.SPOTS.road + Vector3(0, 0, 12.0)
	road.y = v.height(road.x, road.z)
	Cine.place(w, "bram", road, road + Vector3(0, 0, 10))
	Cine.place(w, "player", road + Vector3(-0.6, 0, -1.6), road + Vector3(0, 0, 10))
	Music.play(["thornwood", "menu_theme"], 2.0, true)
	await Cine.caption(w, "The Thornwood road", "east, towards Solhaven")
	Cine.shot(w, road + Vector3(2.4, 1.6, 9.0), road + Vector3(0, 1.3, 0), 40.0)
	Cine.fade(w, 0.0, 1.5)
	Cine.walk(w, "bram", road + Vector3(0.2, 0, 7.0), 1.3)
	await Cine.walk(w, "player", road + Vector3(-0.5, 0, 5.6), 1.3)
	await Cine.wait(w, 0.8)
	await Cine.fade(w, 1.0, 1.0)
	# the fire; something that was probably a rabbit; the sack beside him, unopened
	v.set_scene("camp")
	var c: Vector3 = ThornwoodSet.SPOTS.camp
	c.y = v.height(c.x, c.z)
	Cine.place(w, "bram", c + Vector3(-1.2, 0, -0.9), c)
	Cine.place(w, "player", c + Vector3(1.0, 0, 1.2), c)
	var sack := _camp_sack(w, c + Vector3(-1.75, 0, -0.35))
	Cine.shot(w, c + Vector3(4.6, 1.6, 4.0), c + Vector3(0, 0.8, 0), 40.0)
	Cine.fade(w, 0.0, 1.4)
	await Cine.drift(w, c + Vector3(4.6, 1.6, 4.0), c + Vector3(3.2, 1.4, 3.0), c + Vector3(0, 0.8, 0), c + Vector3(-0.6, 1.0, -0.4), 4.0)
	Cine.over_shoulder(w, "player", "bram", -1.0, 32.0)
	await Cine.say(w, "bram", "Tam ground my flour from the day I opened the inn. Never once weighed it in his own favour.")
	await Cine.say(w, "bram", "He stood there and lied to that woman's face for you. And I took you out the back.")
	await Cine.say(w, "bram", "I'd do it again tomorrow.")
	if Game.flag("tam_told"):
		await Cine.say(w, "bram", "You told him what that letter said, didn't you. So he knew exactly what she was offering him.")
		Cine.two_shot(w, "bram", "player", 3.4, 1.2, 1.0, 36.0)
		var t1 := await Cine.choose(w, ["He knew. He chose.", "I should have lied to him."])
		Cine.over_shoulder(w, "player", "bram", -1.0, 30.0)
		await Cine.say(w, "bram", "He did. Remember that, when you start thinking it was you." if t1 == 0 else "No. He'd have wanted to know what he was buying.")
	else:
		await Cine.say(w, "bram", "He didn't know the note was due, did he. He found out from her, and lied for you anyway.")
		Cine.two_shot(w, "bram", "player", 3.4, 1.2, 1.0, 36.0)
		var t2 := await Cine.choose(w, ["I should have told him.", "I'm glad he had his night."])
		Cine.over_shoulder(w, "player", "bram", -1.0, 30.0)
		await Cine.say(w, "bram", "Maybe. You gave him one good evening. That's not nothing." if t2 == 0 else "So am I.")
	# he unties the sack and sets the four boxes in a row on a log
	var ids: Array = DuelCards.DECKS.keys()
	var boxes := await _boxes_on_log(w, sack, ids)
	var lg := _log_spot(v)
	Cine.look(w, "bram", w.player.global_position)
	Cine.over_shoulder(w, "player", "bram", -1.0, 32.0)
	await Cine.say(w, "bram", "My old decks. One for every kind of fight I ever had. You'll want your own now; those Sparks won't last you past Solhaven.")
	var deck := await _choose_deck(w, boxes, ids, lg)
	_take_deck(deck)
	# choosing opens the deck screen for the first time, and Bram walks you round it
	await _deck_tour(w)
	# then he puts the other boxes away, keeps one out, and you play him
	await _camp_duel(w, c, sack, boxes, lg)
	await _camp_night(w, c, sack)


## Bram's duel by the fire (Gary, 23 October: "when Bram gives you the deck
## of cards he should do a duel with you and teach you more of the game").
## The three boxes go back in the sack and he keeps one out: the deck that
## shows yours its weakness (Prologue.bram_pick), and he says why. It's the
## second gated lesson duel (Prologue.practice_duel_spec), it can be lost,
## and the night goes on either way. `boxes` empty: the game was closed
## mid-duel and this is the way back in.
static func _camp_duel(w: World, c: Vector3, sack: Node3D, boxes: Array = [], lg: Dictionary = {}) -> void:
	var v := village(w)
	if lg.is_empty():
		lg = _log_spot(v)
	var mine := String(Game.starter)
	var pick := Prologue.bram_pick(mine)
	var side: Vector3 = (lg.along as Vector3).cross(Vector3.UP)
	var bf = Cine.fig(w, "bram")
	if not boxes.is_empty():
		await _boxes_to_sack(w, boxes, sack, pick, lg)
		Cine.look(w, "bram", w.player.global_position)
		Cine.over_shoulder(w, "player", "bram", -1.0, 32.0)
		await Cine.say(w, "bram", String(Prologue.BRAM_PICK_LINES.get(mine, "This one, against yours.")))
		await Cine.say(w, "bram", "Sit down. Thirty cards you've never played, and the first stranger who tries you won't go easy. I will. A little.")
	Game.set_flag("practice_on")
	Game.save_game()
	await Cine.fade(w, 1.0, 0.5)
	var won: bool = await w._duel(Prologue.practice_duel_spec(mine))
	Game.set_flag("practice_on", false)
	Game.save_game()
	Cine.overlay(w).black(true)
	if won:
		# he studies the cards on the log a while
		_cards_on_log(w, lg)
		# (on the ground beside the log: the log's middle is 0.2 m up)
		var by_log: Vector3 = (lg.mid as Vector3) - side * 0.75 + Vector3(0, 0, 0.1)
		Cine.place(w, "bram", Vector3(by_log.x, 0.0, by_log.z), lg.mid)
		Cine.shot(w, (lg.mid as Vector3) + side * 1.9 + Vector3(0, 1.5, 0), (lg.mid as Vector3) + Vector3(0, 0.6, 0) - side * 0.4, 40.0)
		if bf is Figure3D:
			(bf as Figure3D).pose("sit", 0.22, 0.5)   # bent over them
		await Cine.fade(w, 0.0, 0.6)
		await Cine.say(w, "bram", "Hm.", 1.4)
		await Cine.wait(w, 1.6)
		if bf is Figure3D:
			(bf as Figure3D).release(0.5)
		await Cine.say(w, "bram", "Not bad.")
		for n in v.get_children():
			if n.has_meta("log_card"):
				n.queue_free()
		Cine.place(w, "bram", c + Vector3(-1.2, 0, -0.9), c)
	else:
		Cine.over_shoulder(w, "player", "bram", -1.0, 32.0)
		await Cine.fade(w, 0.0, 0.6)
		await Cine.say(w, "bram", "I said easy. I never said soft.")
	_drop_box(w)
	await Cine.wait(w, 0.4)


## The rest of the first night: the lords, and the fire banked.
static func _camp_night(w: World, c: Vector3, sack: Node3D) -> void:
	var v := village(w)
	Cine.look(w, "bram", c)
	Cine.two_shot(w, "bram", "player", 3.4, 1.2, 1.0, 36.0)
	await Cine.say(w, "bram", "Lords used to hire me to settle their quarrels, you know. Duel for a field, duel for a dowry, duel for a bridge. Good money.")
	# both things can be asked, in either order (an ask list, as in a
	# conversation: one question needn't cost the other)
	await Cine.ask(w, ["Why did you stop?", "Were you any good?"], func(a: int) -> void:
		Cine.over_shoulder(w, "player", "bram", -1.0, 30.0)
		if a == 0:
			await Cine.say(w, "bram", "Someone paid me for a job I shouldn't have taken.")
			await Cine.wait(w, 1.2)
			await Cine.say(w, "bram", "Then I stopped.")
		else:
			await Cine.say(w, "bram", "Good enough that the people I beat still know my name. Not good enough to be proud of it."))
	# he banks the fire, and doesn't say anything else that night
	Cine.look(w, "bram", c)
	var bf = Cine.fig(w, "bram")
	if bf is Figure3D:
		(bf as Figure3D).act("lift", 0.9)
	var ft := w.create_tween()
	ft.tween_method(v.campfire_level, 3.2, 1.1, 3.0)
	Cine.drift(w, Cine.cam_pos(w), c + Vector3(6.0, 4.0, 6.0), c + Vector3(0, 1.0, 0), c + Vector3(0, 0.6, 0), 4.0)
	await Cine.wait(w, 2.6)
	await Cine.fade(w, 1.0, 1.6)
	v.campfire_level(3.2)
	if is_instance_valid(sack):
		sack.queue_free()


## Bram's deck becomes the player's real deck (the Spark deck and the
## Lantern Moth stay in the collection: new_game keeps it), with the
## Prologue's other gifts. A save from here comes back to the Thornwood.
static func _take_deck(deck: String) -> void:
	Game.new_game(Game.player_name, deck, true)
	Game.set_flag("bram_deck")
	Prologue.prologue_gifts()
	Game.area = "thornwood"
	Game.spawn = "river"
	Game.unlock("deck")
	Game.unlock("codex")
	Game.save_game()


## Bram's sack of card boxes, set down by the fire.
static func _camp_sack(w: World, at: Vector3) -> Node3D:
	var v := village(w)
	var n := Node3D.new()
	v.add_child(n)
	at.y = v.height(at.x, at.z)
	n.global_position = at
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.5, 0.41, 0.28)
	cloth.roughness = 1.0
	var body := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.2
	sm.height = 0.5
	body.mesh = sm
	body.material_override = cloth
	body.position = Vector3(0, 0.22, 0)
	body.scale = Vector3(1.0, 0.9, 0.85)
	n.add_child(body)
	var neck := MeshInstance3D.new()
	var nm := CylinderMesh.new()
	nm.top_radius = 0.06
	nm.bottom_radius = 0.035
	nm.height = 0.12
	neck.mesh = nm
	neck.material_override = cloth
	neck.position = Vector3(0, 0.46, 0)
	n.add_child(neck)
	return n


## The log by the fire: its middle, which way it runs, and the height of its top.
static func _log_spot(v: ThornwoodSet) -> Dictionary:
	var c: Vector3 = ThornwoodSet.SPOTS.camp
	c.y = v.height(c.x, c.z)
	var mid := c + Vector3(-0.2, 0.2, 1.7)
	var along := Basis.from_euler(Vector3(0, 0.3, PI / 2)) * Vector3.UP
	along.y = 0.0
	return {"mid": mid, "along": along.normalized(), "top": mid.y + 0.23}


## Bram takes the four boxes out of the sack and sets them in a row on the
## log: he turns to the sack and opens it, and after a moment's dip to black
## they're in their row (not flying across the camp by themselves: the log is
## three steps from where he sits).
static func _boxes_on_log(w: World, sack: Node3D, ids: Array) -> Array:
	var v := village(w)
	var lg := _log_spot(v)
	var mid: Vector3 = lg.mid
	var along: Vector3 = lg.along
	# from beside the log, the fire behind
	var side := along.cross(Vector3.UP)
	Cine.shot(w, mid - side * 1.9 + Vector3(0, 1.25, 0) + along * 0.4, mid + Vector3(0, 0.25, 0), 38.0)
	var bf = Cine.fig(w, "bram")
	Cine.look(w, "bram", sack.global_position)
	if bf is Figure3D:
		(bf as Figure3D).act("lift", 1.0)
	_sfx(w, "card_lift", 0.9)
	await Cine.wait(w, 1.5)
	await Cine.fade(w, 1.0, 0.35)
	var boxes: Array = []
	for i in ids.size():
		var m := StandardMaterial3D.new()
		m.albedo_color = BOX_COLS.get(ids[i], Color(0.4, 0.3, 0.2))
		m.roughness = 0.85
		var b := Node3D.new()
		v.add_child(b)
		v.box(b, Vector3(0.2, 0.09, 0.28), Vector3(0, 0.045, 0), m)
		var to := mid + along * (-0.48 + i * 0.32)
		to.y = float(lg.top)
		b.global_position = to
		b.rotation.y = atan2(along.x, along.z) + randf_range(-0.08, 0.08)
		b.set_meta("deck", ids[i])   # (so _boxes_to_sack knows which to keep out)
		boxes.append(b)
	await Cine.wait(w, 0.2)
	Cine.fade(w, 0.0, 0.45)
	_sfx(w, "card_lift", 0.9)
	await Cine.wait(w, 0.9)
	return boxes


## "Choose your deck. (Tap a box to see it. Tap again to choose.)" A box
## tapped is looked at, with Bram's line on it; the same box tapped again is
## chosen. Returns the deck's id.
static func _choose_deck(w: World, boxes: Array, ids: Array, lg: Dictionary) -> String:
	var mid: Vector3 = lg.mid
	var along: Vector3 = lg.along
	var side := along.cross(Vector3.UP)
	var row_cam := mid - side * 1.5 + Vector3(0, 1.15, 0) - along * 0.1
	Cine.shot(w, row_cam, mid + Vector3(0, 0.22, 0), 40.0)
	var picker := DeckBoxes.new()
	w.add_child(picker)
	picker.setup(w.cam, boxes, ids)
	w.set_meta("deck_boxes", picker)
	var chosen := ""
	while chosen == "":
		picker.listen()
		var r: Dictionary = await picker.tapped
		var i := int(r.index)
		var b: Node3D = boxes[i]
		if bool(r.again):
			chosen = String(ids[i])
			break
		# look at it: close on the box, its card at the side, Bram's word on it
		for k in boxes.size():
			var bk: Node3D = boxes[k]
			var lift := w.create_tween()
			lift.tween_property(bk, "position:y", float(lg.top) + (0.06 if k == i else 0.0), 0.25)
		Cine.move(w, b.global_position - side * 1.0 + Vector3(0, 0.75, 0), b.global_position + Vector3(0, 0.08, 0), 0.6, 36.0)
		picker.show_deck(i)
		await Cine.say(w, "bram", String(DECK_LINES.get(ids[i], "")))
		# back to the row, the card still up: tap it again to choose, or another
		Cine.move(w, row_cam, mid + Vector3(0, 0.22, 0), 0.5, 40.0)
	picker.hide_deck()
	picker.chosen = true
	# the deck screen opens on its paintings in a moment: start loading them
	# now, while he nods, so it comes up without a stall
	CardFace.warm_art(DuelCards.card_list(chosen))
	# that one: he nods slowly
	Cine.over_shoulder(w, "player", "bram", -1.0, 30.0)
	await Cine.say(w, "bram", "That one.")
	var bf = Cine.fig(w, "bram")
	if bf is Figure3D:
		(bf as Figure3D).pose("sit", 0.06, 0.5)   # a slow nod: his head dips and comes up
		await Cine.wait(w, 0.7)
		(bf as Figure3D).release(0.6)
	await Cine.wait(w, 0.5)
	await Cine.say(w, "bram", "Yes. That suits you.")
	picker.finish()
	w.remove_meta("deck_boxes")
	return chosen


## The deck screen opens by itself, and Bram walks the player round it one
## gated line at a time (PackTour.CAMP_DECK). The film's bars step aside.
static func _deck_tour(w: World) -> void:
	if w.hud == null:
		return
	await Cine.overlay(w).bars(false, 0.4)
	w.hud.open_menu("deck")
	await w.hud.pack_tour(PackTour.CAMP_DECK)
	w.hud.set_controls_visible(false)
	await Cine.overlay(w).bars(true, 0.4)


# --------------------------------------------------------- the second day ---

## The second morning (v3, P5). The practice round that was here is Bram's
## duel by the fire now (23 October, _camp_duel); what's left is the day's
## start, until the walk out of the Thornwood is staged (the build-up to
## Dask's road: its words are in docs/script/v3_prologue_films.md for Gary
## first).
static func _morning(w: World) -> void:
	var v := village(w)
	v.set_scene("morning")
	_only(w, ["bram"])
	await Cine.begin(w)
	Cine.overlay(w).black(true)
	var c: Vector3 = ThornwoodSet.SPOTS.camp
	c.y = v.height(c.x, c.z)
	Cine.place(w, "bram", c + Vector3(-1.2, 0, -0.9), c + Vector3(-0.2, 0, 1.7))
	Cine.place(w, "player", c + Vector3(1.0, 0, 1.2), c + Vector3(-1.2, 0, -0.9))
	var sack := _camp_sack(w, c + Vector3(-1.75, 0, -0.35))
	Music.play(["thornwood", "menu_theme"], 2.0, true)
	await Cine.caption(w, "The second day")
	Cine.shot(w, c + Vector3(5.0, 1.8, 3.6), c + Vector3(-0.4, 0.7, 0.4), 40.0)
	Cine.fade(w, 0.0, 1.6)
	await Cine.wait(w, 1.6)
	Cine.look(w, "bram", w.player.global_position)
	Cine.over_shoulder(w, "player", "bram", -1.0, 32.0)
	await Cine.say(w, "bram", "Solhaven's two days east. Eat walking.")
	await Cine.wait(w, 0.8)
	await Cine.fade(w, 1.0, 1.4)
	if is_instance_valid(sack):
		sack.queue_free()


## Bram sets the boxes back in the sack and keeps one deck out (`spare`).
static func _boxes_to_sack(w: World, boxes: Array, sack: Node3D, spare: String, lg: Dictionary) -> void:
	var side: Vector3 = (lg.along as Vector3).cross(Vector3.UP)
	Cine.shot(w, (lg.mid as Vector3) - side * 1.9 + Vector3(0, 1.25, 0), (lg.mid as Vector3) + Vector3(0, 0.25, 0), 38.0)
	var bf = Cine.fig(w, "bram")
	await Cine.wait(w, 0.8)
	Cine.look(w, "bram", sack.global_position)
	if bf is Figure3D:
		(bf as Figure3D).act("lift", 1.0)
	_sfx(w, "card_lift", 0.9)
	await Cine.wait(w, 1.2)
	# a moment later (a dip to black: no boxes flying back across the camp,
	# or jumping off the log into his hand) they're in the sack, and he's
	# kept one out
	await Cine.fade(w, 1.0, 0.35)
	var kept: Node3D = null
	for b in boxes:
		var bn: Node3D = b
		if String(bn.get_meta("deck")) == spare:
			kept = bn
		else:
			bn.queue_free()
	if kept != null:
		_hold_box(w, kept)
	await Cine.wait(w, 0.2)
	Cine.fade(w, 0.0, 0.45)
	await Cine.wait(w, 0.8)


## Bram keeps one deck out: its box in his hand.
static func _hold_box(w: World, box: Node3D) -> void:
	var f = Cine.fig(w, "bram")
	if f is Figure3D:
		box.get_parent().remove_child(box)
		(f as Figure3D).hand_light(box)
		box.position = Vector3(0.0, 0.05, 0.05)
		box.rotation = Vector3.ZERO
		w.set_meta("bram_box", box)
	else:
		box.queue_free()


static func _drop_box(w: World) -> void:
	var f = Cine.fig(w, "bram")
	if f is Figure3D:
		(f as Figure3D).hand_light(null)
	if w.has_meta("bram_box"):
		w.remove_meta("bram_box")


## The practice round's cards laid out on the log, for Bram to look at.
static func _cards_on_log(w: World, lg: Dictionary) -> void:
	var v := village(w)
	for k in 6:
		var cm := InnRooms.blank_card(null)
		(cm.material_override as StandardMaterial3D).albedo_color = Color(0.55, 0.45, 0.32) if k % 2 == 0 else Color(0.3, 0.38, 0.5)
		(cm.material_override as StandardMaterial3D).emission_energy_multiplier = 0.0
		cm.scale = Vector3.ONE * 2.2
		cm.set_meta("log_card", true)
		v.add_child(cm)
		var at: Vector3 = (lg.mid as Vector3) + (lg.along as Vector3) * (-0.55 + k * 0.22)
		at.y = float(lg.top) + 0.01
		cm.global_position = at
		cm.rotation = Vector3(-PI * 0.5, atan2(lg.along.x, lg.along.z) + randf_range(-0.2, 0.2), 0)


# ------------------------------------------------------------- the road ---

## The second night (v3, P5). The road narrows between thorn trees and the
## fireflies go out, all at once. Dask, young, a bronze mask over his mouth, a
## Shieldhound at his heel, his hands not steady: a sworn wager, his whole
## deck against the blank card. His duel rule is Run to Ground; losing it is
## taken back by Morrowen and played again (spec.retry). After it, his mam's
## note, Morne, and Keep your hound / Go home.
static func _road(w: World) -> void:
	var v := village(w)
	v.set_scene("morning")   # (v7: the morning after the shelter)
	_only(w, ["bram"])
	await Cine.begin(w)
	Cine.overlay(w).black(true)
	# Dask's Shieldhound steps out of the trees mid-shot: loaded now, behind the black
	Cine.keep(w, "res://assets/models/creatures/shieldhound.glb")
	var r: Vector3 = ThornwoodSet.SPOTS.road
	r.y = v.height(r.x, r.z)
	Cine.place(w, "bram", r + Vector3(0.3, 0, -9.0), r + Vector3(0, 0, 10))
	Cine.place(w, "player", r + Vector3(-0.5, 0, -10.4), r + Vector3(0, 0, 10))
	var dask_at := r + Vector3(0.0, 0, 3.4)
	var dask_cam := dask_at + Vector3(-3.0, 1.6, -4.0)
	var mid := (r + Vector3(-0.5, 0, -2.4) + dask_at) * 0.5
	# the game was closed during the duel: straight back into it
	if Game.flag("road_duel_on"):
		v.fireflies.amount_ratio = 0.0
		Cine.place(w, "bram", r + Vector3(0.3, 0, -1.0), dask_at)
		Cine.place(w, "player", r + Vector3(-0.5, 0, -2.4), dask_at)
		Cine.spawn(w, "dask", "dask", dask_at, "Dask")
		Cine.beast(w, "dhound", "shieldhound", dask_at + Vector3(1.0, 0, 0.6), Color(1.0, 0.8, 0.35, 1.0))
		Cine.look(w, "dask", w.player.global_position)
	else:
		await _road_meeting(w, r, dask_at, dask_cam, mid)
	Game.set_flag("road_duel_on")
	Game.save_game()
	var won := false
	while not won:
		won = await w._duel(Prologue.road_duel_spec())
	Game.set_flag("road_duel_on", false)
	Game.set_flag("beat_hunter")
	CardFace.warm_art(DuelCards.card_list("dask_hounds"))   # (his deck fans out on screen soon)
	# beaten: he stares at the ring of light as it fades
	Cine.overlay(w).black(true)
	var ring := _ring(w, mid, 1.0)
	Cine.shot(w, dask_cam, dask_at + Vector3(0.3, 1.25, 0), 34.0)
	await Cine.fade(w, 0.0, 0.6)
	await Cine.say(w, "dask", "No.", 1.6)
	Cine.look(w, "dask", mid)
	Cine.shot(w, dask_at + Vector3(-2.6, 1.6, 3.2), mid + Vector3(0, 0.1, 0), 40.0)
	var rf := w.create_tween().set_parallel(true)
	rf.tween_property(ring.material_override, "albedo_color:a", 0.0, 3.0)
	rf.tween_property(ring.get_child(0), "light_energy", 0.0, 3.0)
	await Cine.wait(w, 1.6)
	await Cine.say(w, "dask", "No, that was it. That was all of it.")
	ring.queue_free()
	Cine.look(w, "dask", w.player.global_position)
	Cine.shot(w, dask_cam, dask_at + Vector3(0.3, 1.25, 0), 30.0)
	await Cine.say(w, "dask", "My mam's note is with Ironvault. Eleven years. That card was the whole note.")
	# he unbuckles his deck box and sets it at your feet; the Shieldhound whines
	var feet := w.player.global_position + (dask_at - w.player.global_position).normalized() * 0.7
	var across := (dask_at - w.player.global_position).normalized().cross(Vector3.UP)
	Cine.shot(w, (feet + dask_at) * 0.5 + across * 3.4 + Vector3(0, 1.4, 0), (feet + dask_at) * 0.5 + Vector3(0, 1.0, 0), 40.0)
	await Cine.walk(w, "dask", feet + (dask_at - feet).normalized() * 0.45, 1.0)
	_kneel_cutout(w, "dask", true)
	var box := _deck_box(w, feet)
	Cine.shot(w, feet + Vector3(-1.2, 0.9, -1.0), feet + Vector3(0, 0.2, 0), 36.0)
	await Cine.wait(w, 0.8)
	if Sfx.has_file("hound_whine"):
		_sfx(w, "hound_whine")
	await Cine.wait(w, 0.6)
	_kneel_cutout(w, "dask", false)
	_front_shot(w, "dask", w.player.global_position, 36.0)
	await Cine.say(w, "dask", "Caldus Morne wants that card. Do you understand? Everyone on this road's going to know your face.")
	# the wager: his whole deck
	for id in DuelCards.card_list("dask_hounds"):
		Game.v2.collection[id] = int(Game.v2.collection.get(id, 0)) + 1
		if not Game.v2.codex.has(id):
			Game.v2.codex[id] = "seen"
	await Cine.reveal(w, DuelCards.card_list("dask_hounds").slice(0, 12), "DASK'S DECK", "thirty cards of hounds, traps and poison, yours by the Covenant")
	Cine.shot(w, w.player.global_position + Vector3(-1.4, 1.6, -1.8), Cine.head(w, "dask"), 34.0)
	# v7: his fate (remembered: he warns you off Krell's ambush, or leads it)
	var k := await Cine.choose(w, ["Let him keep his hound.", "Take everything and send him home."])
	var why := -1   # (what the hero said to his "...Why?", if he let him keep it)
	var dpos := Cine.body(w, "dask").global_position
	Game.shift_standing("dask", 1 if k == 0 else -1, "You let him keep his hound." if k == 0 else "You took everything and sent him home.")
	if k == 0:
		# you take his Shieldhound's card out of the deck and hold it out
		Game.set_flag("dask_kept_hound")
		Game.v2.collection["shieldhound"] = maxi(0, int(Game.v2.collection.get("shieldhound", 0)) - 1)
		var card := InnRooms.blank_card(null)
		(card.material_override as StandardMaterial3D).albedo_color = Color(0.62, 0.5, 0.3)
		(card.material_override as StandardMaterial3D).emission_energy_multiplier = 0.0
		var pf = Cine.fig(w, "player")
		if pf is Figure3D:
			(pf as Figure3D).hand_light(card)
			card.position = Vector3(0.0, 0.06, 0.04)
			(pf as Figure3D).pose("play_card", 0.42, 0.4)
		Cine.shot(w, (w.player.global_position + dpos) * 0.5 + (dpos - w.player.global_position).normalized().cross(Vector3.UP) * 2.2 + Vector3(0, 1.4, 0), (w.player.global_position + dpos) * 0.5 + Vector3(0, 1.15, 0), 36.0)
		await Cine.wait(w, 1.0)
		# he stares at it; he doesn't take it straight away
		_front_shot(w, "dask", w.player.global_position, 34.0)
		await Cine.wait(w, 1.8)
		await Cine.say(w, "dask", "...Why?")
		await Cine.wait(w, 0.6)
		# (28 November, Gary's "7 do that": his "...Why?" had no answer. The
		# hero gives one, his first choice that's all his own, and Bram
		# answers it as Dask goes.)
		why = await Cine.choose(w, ["Corin's mam has a note too.", "Tam would have."])
		Game.set_flag("dask_why", "corin" if why == 0 else "tam")
		_front_shot(w, "dask", w.player.global_position, 34.0)
		await Cine.wait(w, 1.3)   # he looks at you a long moment; then down at the card
		# he takes it (between the shots: it's in his hand as the wide one
		# opens), and backs into the trees without another word
		Cine.shot(w, r + Vector3(-1.2, 1.6, -4.0), dask_at + Vector3(2.0, 1.2, 2.0), 38.0)
		if pf is Figure3D:
			(pf as Figure3D).hand_light(null)
			(pf as Figure3D).release(0.4)
		if is_instance_valid(card):
			var df = Cine.fig(w, "dask")
			if df is Figure3D:
				if card.get_parent() != null:
					card.get_parent().remove_child(card)
				(df as Figure3D).hand_light(card)
				card.position = Vector3(0.0, 0.06, 0.04)
			else:
				var db := Cine.body(w, "dask")
				if card.get_parent() != null:
					card.get_parent().remove_child(card)
				db.add_child(card)
				var to_p := w.player.global_position - db.global_position
				to_p.y = 0.0
				card.position = to_p.normalized() * 0.3 + Vector3(0, 0.95, 0)
				card.rotation = Vector3(-0.4, atan2(to_p.x, to_p.z), 0)
		Cine.path(w, "dhound", [dpos + Vector3(1.2, 0, 0.4), r + Vector3(6.0, 0, 7.0)], 1.4)
		await Cine.path(w, "dask", [dpos + Vector3(0.0, 0, 0.8), r + Vector3(5.0, 0, 6.0)], 0.9)
	else:
		_front_shot(w, "dask", w.player.global_position, 34.0)
		await Cine.say(w, "dask", "Home.", 1.4)
		await Cine.wait(w, 0.9)   # it isn't a laugh
		await Cine.say(w, "dask", "Right.", 1.4)
		Game.set_flag("dask_sent_home")
		# he goes into the trees
		Cine.shot(w, r + Vector3(-1.2, 1.6, -4.0), dask_at + Vector3(2.0, 1.2, 2.0), 38.0)
		Cine.path(w, "dhound", [r + Vector3(6.0, 0, 7.0), r + Vector3(14.0, 0, 9.0)], 3.0)
		await Cine.path(w, "dask", [r + Vector3(5.0, 0, 6.0), r + Vector3(12.0, 0, 8.0)], 1.6)
	# Bram, to himself, looking after him: seen from the way Dask went, so
	# Dask and his hound are gone behind the camera as it cuts, not vanishing
	# in front of us (from over your shoulder, they were still in the shot)
	Cine.look(w, "bram", r + Vector3(12, 0, 8))
	_front_shot(w, "bram", r + Vector3(12, 0, 8), 30.0)
	Cine.despawn(w, "dask")
	Cine.despawn(w, "dhound")
	if is_instance_valid(box):
		box.queue_free()
	match why:
		0:
			await Cine.say(w, "bram", "Ironvault holds a note on half the mothers in Veyl, Sprout. You can't let them all off.")
			await Cine.wait(w, 1.0)
			await Cine.say(w, "bram", "...Doesn't make you wrong.")
			await Cine.wait(w, 0.8)
		1:
			await Cine.say(w, "bram", "He would.")
			await Cine.wait(w, 1.0)
			await Cine.say(w, "bram", "He'd have sent him off with a loaf as well.")
			await Cine.wait(w, 0.8)
	await Cine.say(w, "bram", "Morne.", 2.0)
	await Cine.wait(w, 1.0)
	await Cine.fade(w, 1.0, 1.2)
	if is_instance_valid(hound_prints):
		hound_prints.queue_free()


## (28 November, Gary's "6 do that": Dask came straight after the shelter,
## and Gary had wanted more build-up before him.) On the road, before Dask:
## Bram stops at a hound's prints in the mud, crossing out of the trees and
## casting up and down the road; he kneels to them, a hound bays a long way
## off, and his warning is the rule Dask's duel will have (Run to Ground:
## the hound hits harder every round). Then on up the road.
const HOUND_TRACK := [Vector3(-4.6, 0, -7.4), Vector3(-2.2, 0, -6.1), Vector3(-0.6, 0, -5.0),
	Vector3(0.9, 0, -5.4), Vector3(1.6, 0, -4.4), Vector3(0.4, 0, -3.5), Vector3(1.3, 0, -1.8),
	Vector3(2.2, 0, 0.6), Vector3(3.0, 0, 3.0)]
static var hound_prints: Node3D   # (the tests')

static func _hound_sign(w: World, r: Vector3) -> void:
	var v := village(w)
	var pts: Array = []
	for o in HOUND_TRACK:
		var q: Vector3 = r + o
		q.y = v.height(q.x, q.z)
		pts.append(q)
	hound_prints = _paw_prints(w, pts)
	# they come up the road; Bram, ahead, stops short of the prints
	var stop := r + Vector3(-0.2, 0, -6.2)
	Cine.walk(w, "player", r + Vector3(-0.9, 0, -7.5), 1.1)
	await Cine.walk(w, "bram", stop, 1.1)
	var pm: Vector3 = (pts[2] as Vector3).lerp(pts[3] as Vector3, 0.4)
	Cine.look(w, "bram", pm)
	await Cine.say(w, "bram", "Hold up.", 1.2)
	var bf = Cine.fig(w, "bram")
	if bf is Figure3D:
		(bf as Figure3D).kneel(0.9, 0.7)
	# low, in front of him, the prints between: his face over them
	var bp: Vector3 = Cine.body(w, "bram").global_position
	Cine.shot(w, pm + Vector3(1.1, 0.55, 1.5), pm.lerp(bp, 0.45) + Vector3(0, 0.45, 0), 34.0)
	await Cine.wait(w, 1.1)
	# down on the prints, from the far side of them: three or four in the
	# picture, his knee beyond them
	var pp: Vector3 = pts[2]
	var p3: Vector3 = pts[3]
	var mid := pp.lerp(p3, 0.5)
	var away := mid - bp
	away.y = 0.0
	away = away.normalized()
	var look := mid - away * 0.12
	Cine.shot(w, mid + away * 0.6 + Vector3(0, 0.85, 0), look, 40.0)
	Cine.drift_tween(w, mid + away * 0.6 + Vector3(0, 0.85, 0), mid + away * 0.5 + Vector3(0, 0.78, 0), look, look - away * 0.05, 4.5, 38.0)
	await Cine.say(w, "bram", "One hound. Young, by the size of it.")
	await Cine.say(w, "bram", "It's been up and down this road since first light. Someone's let it off the lead to find us.")
	Cine.shot(w, pm + Vector3(1.1, 0.55, 1.5), pm.lerp(bp, 0.45) + Vector3(0, 0.45, 0), 34.0)
	await Cine.wait(w, 0.5)
	# a long way off, up the road, it gives tongue
	if Sfx.has_file("cry_hound"):
		var s := Sfx.new()
		w.add_child(s)
		s.play("cry_hound", 0.82, -15.0)
		w.get_tree().create_timer(6.0, false).timeout.connect(s.queue_free)
	Cine.look(w, "bram", r + Vector3(3.0, 1.0, 12.0))
	Cine.look(w, "player", r + Vector3(3.0, 1.0, 12.0))
	await Cine.wait(w, 1.8)
	if bf is Figure3D:
		(bf as Figure3D).rise(0.8)
	await Cine.wait(w, 0.6)
	Cine.look(w, "bram", w.player.global_position)
	Cine.over_shoulder(w, "player", "bram", 1.0, 32.0)
	await Cine.say(w, "bram", "Keep walking. Don't run. A hound that's chasing gets braver with every step.")
	Cine.look(w, "bram", r + Vector3(0, 1.0, 10.0))
	Cine.look(w, "player", r + Vector3(0, 1.0, 10.0))


## A hound's prints along `pts` (on the ground): a print every PAW_STEP,
## left and right of the line by turns, toes along the way it went, each a
## dark wet impression in the mud (_paw_texture: the pad, four toes and a
## claw nick ahead of each, its edges soft), lit by the scene as the ground
## is. (A multiply shader drew them as black squares on the phone link's
## renderer: a picture with see-through edges works on all three.)
const PAW_STEP := 0.34
const PAW_SIZE := 0.15
static var _paw_tex: ImageTexture

static func _paw_texture() -> ImageTexture:
	if _paw_tex != null:
		return _paw_tex
	const N := 96
	var img := Image.create(N, N, false, Image.FORMAT_RGBA8)
	var blobs := [[Vector2(0.0, -0.32), Vector2(0.42, 0.34), 1.0],
		[Vector2(-0.5, 0.18), Vector2(0.17, 0.21), 1.0], [Vector2(-0.18, 0.5), Vector2(0.17, 0.22), 1.0],
		[Vector2(0.18, 0.5), Vector2(0.17, 0.22), 1.0], [Vector2(0.5, 0.18), Vector2(0.17, 0.21), 1.0],
		[Vector2(-0.6, 0.48), Vector2(0.06, 0.08), 0.7], [Vector2(-0.22, 0.84), Vector2(0.06, 0.08), 0.7],
		[Vector2(0.22, 0.84), Vector2(0.06, 0.08), 0.7], [Vector2(0.6, 0.48), Vector2(0.06, 0.08), 0.7]]
	for y in N:
		for x in N:
			# the toes' end at the foot of the picture: v 1, the quad's +z end,
			# which is laid along the way the hound went
			var q := Vector2((x + 0.5) / N * 2.0 - 1.0, (y + 0.5) / N * 2.0 - 1.0)
			var m := 0.0
			var rim := 0.0
			for b in blobs:
				var d := ((q - (b[0] as Vector2)) / (b[1] as Vector2)).length()
				m = maxf(m, float(b[2]) * (1.0 - smoothstep(0.7, 1.0, d)))
				# the mud pushed up round each pad's edge, catching the light
				rim = maxf(rim, float(b[2]) * smoothstep(0.9, 1.05, d) * (1.0 - smoothstep(1.05, 1.25, d)))
			# wet earth pressed down: dark in the pads, a faint lip round them
			var c := Color(0.035, 0.025, 0.02).lerp(Color(0.44, 0.37, 0.28), clampf(rim - m, 0.0, 1.0))
			img.set_pixel(x, y, Color(c.r, c.g, c.b, clampf(m * 0.94 + rim * 0.34, 0.0, 1.0)))
	img.generate_mipmaps()
	_paw_tex = ImageTexture.create_from_image(img)
	return _paw_tex

static func _paw_prints(w: World, pts: Array) -> Node3D:
	var v := village(w)
	var root := Node3D.new()
	root.name = "HoundPrints"
	v.add_child(root)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = _paw_texture()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 0.55   # (wet)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var q := QuadMesh.new()
	q.size = Vector2(PAW_SIZE, PAW_SIZE * 1.08)
	q.orientation = PlaneMesh.FACE_Y
	var rng := RandomNumberGenerator.new()
	rng.seed = 1128
	var left := true
	for i in range(pts.size() - 1):
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var d := b - a
		d.y = 0.0
		var n := maxi(1, int(d.length() / PAW_STEP))
		var fwd := d.normalized()
		var side := fwd.cross(Vector3.UP)
		for k in n:
			var at := a + d * (float(k) / n) + side * (0.07 if left else -0.07)
			left = not left
			# (on the ground as it's drawn, its triangles, not the smooth
			# height they're made from: laid on that, a print was under the
			# drawn ground wherever it dips between its corners)
			at.y = v.ground_y(at.x, at.z)
			# the ground's slope there
			var e := 0.15
			var nrm := Vector3(v.ground_y(at.x - e, at.z) - v.ground_y(at.x + e, at.z), 2.0 * e, v.ground_y(at.x, at.z - e) - v.ground_y(at.x, at.z + e)).normalized()
			var f2 := (fwd.rotated(Vector3.UP, rng.randf_range(-0.18, 0.18)))
			f2 = (f2 - nrm * f2.dot(nrm)).normalized()
			var sd := nrm.cross(f2).normalized()
			var mi := MeshInstance3D.new()
			mi.mesh = q
			mi.material_override = mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.global_transform = Transform3D(Basis(sd, nrm, f2) * Basis().scaled(Vector3.ONE * rng.randf_range(0.92, 1.06)), at + nrm * 0.015)
			root.add_child(mi)
	return root


## (28 November, Gary's "5 do that": the Prologue ended with no goal for the
## hero: he'd followed Bram all the way, and it closed on "There she is.
## Solhaven.") On the ridge, the hero looks back the way they came and says
## what he wants now, by how he's taken it (the latest of the attic's and
## the shelter's answers, `temper_now`); and Bram's promise from the old
## riverbank (v3), which no longer plays: it sets up the return to Ashford.
const VOWS := {
	"angry": "Krell's going to answer for Tam. Her, and whoever sent her.",
	"afraid": "I just want to be somewhere she can't follow. And then I want to go home.",
	"resolved": "I want to know what this mark is. All of it. Then I'm going back for them.",
}
static var vow_said := ""   # (the tests')

static func temper_now() -> String:
	var t := String(Game.flag("temper_now", ""))
	if VOWS.has(t):
		return t
	# (a save from before 28 November keeps only which were ever chosen)
	for k in ["resolved", "angry", "afraid"]:
		if Game.flag("temper_" + k):
			return k
	return "resolved"

static func _ridge_vow(w: World, sol: Vector3) -> void:
	var pp: Vector3 = w.player.global_position
	var ahead := sol - pp
	ahead.y = 0.0
	ahead = ahead.normalized()
	var home := pp - ahead * 40.0 + Vector3(0, 1.5, 0)   # back the way they came
	Cine.look(w, "player", home)
	await Cine.wait(w, 0.7)
	_front_shot(w, "player", home, 30.0)
	await Cine.wait(w, 1.4)
	var t := temper_now()
	vow_said = String(VOWS[t])
	# (each said as written, so the voice sheet lists all three: tools/vo_sheet.py)
	match t:
		"angry":
			await Cine.say(w, "player", "Krell's going to answer for Tam. Her, and whoever sent her.")
		"afraid":
			await Cine.say(w, "player", "I just want to be somewhere she can't follow. And then I want to go home.")
		_:
			await Cine.say(w, "player", "I want to know what this mark is. All of it. Then I'm going back for them.")
	Cine.look(w, "bram", w.player.global_position)
	await Cine.wait(w, 0.5)
	Cine.over_shoulder(w, "player", "bram", -1.0, 30.0)
	await Cine.wait(w, 0.9)
	await Cine.say(w, "bram", "We'll come back, Sprout. I swear it on the Lantern.")
	await Cine.wait(w, 0.6)
	# and both of them back to the city
	Cine.look(w, "bram", sol)
	Cine.look(w, "player", sol)
	var rg := pp.lerp(Cine.body(w, "bram").global_position, 0.5)
	Cine.shot(w, rg - ahead * 6.0 + Vector3(0.6, 2.0, 0), sol + Vector3(0, 14.0, 0), 34.0)
	await Cine.wait(w, 2.4)


## A three-quarter shot of someone's face as they look toward a point (for a
## cut-out that has moved off its mark: the fixed cameras would see its back).
static func _front_shot(w: World, who: String, toward: Vector3, fov: float) -> void:
	var p: Vector3 = Cine.body(w, who).global_position
	var f := toward - p
	f.y = 0.0
	f = f.normalized()
	var s := f.cross(Vector3.UP)
	Cine.shot(w, p + f * 2.5 - s * 1.5 + Vector3(0, 1.5, 0), p + Vector3(0, 1.2, 0), fov)


## The second night up to the oath: the fireflies go out, Dask steps out of
## the trees, the wager is sworn.
static func _road_meeting(w: World, r: Vector3, dask_at: Vector3, dask_cam: Vector3, mid: Vector3) -> void:
	var v := village(w)
	v.fireflies.amount_ratio = 0.0
	Cine.shot(w, r + Vector3(1.8, 1.4, 4.0), r + Vector3(0, 1.4, -8.0), 40.0)
	Cine.fade(w, 0.0, 1.6)
	await _hound_sign(w, r)
	Cine.shot(w, r + Vector3(1.8, 1.4, 4.0), r + Vector3(0, 1.4, -8.0), 40.0)
	Cine.walk(w, "bram", r + Vector3(0.3, 0, -1.0), 1.2)
	await Cine.walk(w, "player", r + Vector3(-0.5, 0, -2.4), 1.2)
	# further down the road, a young man steps out from the treeline: Dask,
	# Krell's tracker, a heavy crossbow, a snarling hound; terrified, determined
	Music.stop(1.0)
	Cine.spawn(w, "dask", "dask", r + Vector3(3.6, 0, 4.2), "Dask")
	Cine.beast(w, "dhound", "shieldhound", r + Vector3(4.6, 0, 5.4), Color(1.0, 0.8, 0.35, 1.0))
	Cine.shot(w, r + Vector3(-1.4, 1.4, -2.6), dask_at + Vector3(0, 1.3, 0), 36.0)
	Cine.path(w, "dhound", [dask_at + Vector3(1.0, 0, 0.6)], 1.4)
	await Cine.walk(w, "dask", dask_at, 1.3)
	Cine.look(w, "dask", w.player.global_position)
	Cine.look(w, "bram", dask_at)
	Cine.look(w, "player", dask_at)
	Music.play(["dask"], 1.0, true)
	Cine.shot(w, dask_cam, dask_at + Vector3(0.3, 1.25, 0), 34.0)
	_tremble(w, "dask", 2.4, 0.01)   # his hands aren't steady
	_crossbow(w)
	await Cine.say(w, "dask", "Stop right there! Krell put a bounty on you both. I stake every card I own on this duel.")
	await Cine.say(w, "dask", "If I bring you in, she clears my mother's note. If I don't... well, I'm not going back without trying!")
	# the oath: the air closes round the words like a lock, a ring of light
	await _oath(w, mid)
	await Cine.fade(w, 1.0, 0.5)


## The sworn oath: a ring of gold light round the two duellists, closing.
static func _oath(w: World, at: Vector3) -> void:
	var ring := _ring(w, at, 2.2)
	var m: StandardMaterial3D = ring.material_override
	var l: OmniLight3D = ring.get_child(0)
	Cine.shot(w, at + Vector3(0, 9.0, 7.0), at, 50.0)
	var tw := w.create_tween()
	tw.tween_property(ring, "scale", Vector3.ONE * 0.8, 1.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	_sfx(w, "ward_set", 0.8)
	w.shake(0.15)
	await w.flash(Color(1.0, 0.85, 0.5), 0.06, 0.6)
	var t2 := w.create_tween()
	t2.tween_property(m, "albedo_color:a", 0.0, 0.8)
	t2.parallel().tween_property(l, "light_energy", 0.0, 0.8)
	await t2.finished
	ring.queue_free()


## A ring of gold light on the ground round `at` (scale 1 = 3.7 m across).
static func _ring(w: World, at: Vector3, sc: float) -> MeshInstance3D:
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 3.6
	tm.outer_radius = 3.75
	tm.rings = 48
	ring.mesh = tm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(1.0, 0.82, 0.4) * 3.0
	m.albedo_color.a = 1.0
	ring.material_override = m
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(ring)
	ring.global_position = at + Vector3(0, 0.08, 0)
	ring.scale = Vector3.ONE * sc
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.8, 0.4)
	l.light_energy = 3.0
	l.omni_range = 10.0
	l.position = Vector3(0, 1.5, 0)
	ring.add_child(l)
	return ring


## Dask's deck box, set down at the player's feet.
static func _deck_box(w: World, at: Vector3) -> Node3D:
	var v := village(w)
	var n := Node3D.new()
	w.add_child(n)
	at.y = v.height(at.x, at.z)
	n.global_position = at
	var leather := StandardMaterial3D.new()
	leather.albedo_color = Color(0.16, 0.12, 0.1)
	leather.roughness = 0.6
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.7, 0.55, 0.25)
	brass.metallic = 0.8
	brass.roughness = 0.35
	v.box(n, Vector3(0.12, 0.08, 0.16), Vector3(0, 0.04, 0), leather)
	v.box(n, Vector3(0.125, 0.012, 0.03), Vector3(0, 0.07, 0.03), brass)
	n.scale = Vector3.ONE * 1.6
	n.rotation.y = randf() * TAU
	return n


## A cut-out crouching to set something down (down, or back up); a 3D one
## bends to it.
static func _kneel_cutout(w: World, who: String, down: bool) -> void:
	var f = Cine.fig(w, who)
	if f is Figure3D:
		if down:
			(f as Figure3D).pose("sit", 0.25, 0.4)
		else:
			(f as Figure3D).release(0.4)
	elif f != null:
		# (squashed down onto its feet, not sunk into the road)
		var n: Node3D = f
		w.create_tween().tween_property(n, "scale:y", 0.8 if down else 1.0, 0.35)


## Someone shaking: the whole figure trembles, very slightly, for `secs`.
static func _tremble(w: World, who: String, secs: float, amp := 0.015) -> void:
	var f = Cine.fig(w, who)
	if f == null or not (f is Node3D):
		return
	var n: Node3D = f
	var base := n.rotation
	var t := 0.0
	while t < secs and is_instance_valid(n):
		t += w.get_process_delta_time()
		n.rotation = base + Vector3(sin(t * 61.0) * amp * 0.6, 0.0, sin(t * 47.0 + 1.3) * amp)
		await w.get_tree().process_frame
	if is_instance_valid(n):
		n.rotation = base


# ------------------------------------------------------------ the ridge ---

## Gary's painting of Solhaven from the ridge (the ridge film's shot sol_03,
## assets/art/movie/ridge/sol_03.png), over the 3D while Bram says her name,
## drifting slowly closer; null until it exists. The rest of the ridge stays
## 3D until the whole film comes.
static func _ridge_painting(w: World) -> Control:
	var path := StoryFilm.still_path("ridge", "sol_03")
	if path == "":
		return null
	var ov := Cine.overlay(w)
	var tr := TextureRect.new()
	tr.name = "RidgePainting"
	tr.texture = load(path)
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ov._root.add_child(tr)
	ov._root.move_child(tr, 0)   # behind the bars and the subtitle
	tr.pivot_offset = ov._root.size * 0.5
	tr.modulate.a = 0.0
	var tw := tr.create_tween().set_parallel(true)
	tw.tween_property(tr, "modulate:a", 1.0, 0.8)
	tw.tween_property(tr, "scale", Vector2.ONE * 1.06, 9.0)
	return tr

## At dawn (v3, P5), white towers catch the first sun across the plains.
## Bram doesn't sound pleased. Gary's film of it (StoryFilm "ridge") plays
## instead of the 3D when it's there; Chapter 1's caption follows either.
static func _ridge(w: World) -> void:
	var v := village(w)
	v.set_scene("ridge")
	_only(w, ["bram"])
	await Cine.begin(w)
	Cine.overlay(w).black(true)
	var rg: Vector3 = ThornwoodSet.SPOTS.ridge
	rg.y = v.height(rg.x, rg.z)
	var sol := ThornwoodSet.SOLHAVEN
	w.cam.far = 1200.0   # Solhaven is a long way off across the plains
	Cine.place(w, "bram", rg + Vector3(0.8, 0, -2.4), sol)
	Cine.place(w, "player", rg + Vector3(-0.6, 0, -2.8), sol)
	if StoryFilm.available("ridge"):
		var r := await StoryFilm.play(w, "ridge")
		if r.get("played", true):
			Music.play(["solhaven_dawn", "menu_theme"], 1.0, true)
			# (28 November) the hero's vow, in the game, after Gary's film
			Cine.overlay(w).black(true)
			Cine.place(w, "bram", rg + Vector3(0.8, 0, 0.6), sol)
			Cine.place(w, "player", rg + Vector3(-0.6, 0, 0.3), sol)
			Cine.shot(w, rg + Vector3(0.6, 2.3, -5.0), sol + Vector3(0, 16.0, 0), 26.0)
			await Cine.fade(w, 0.0, 1.2)
			await _ridge_vow(w, sol)
			await Cine.fade(w, 1.0, 1.8)
			await Cine.caption(w, "Chapter 1", "The Sun's Court", 2.4)
			return
	Music.play(["solhaven_dawn", "menu_theme"], 2.0, true)
	# from behind the two of them, the plains, and Solhaven far off
	Cine.shot(w, rg + Vector3(1.2, 2.0, -7.5), sol + Vector3(0, 12.0, 0), 34.0)
	Cine.fade(w, 0.0, 2.2)
	Cine.walk(w, "bram", rg + Vector3(0.8, 0, 0.6), 1.0)
	await Cine.walk(w, "player", rg + Vector3(-0.6, 0, 0.3), 1.0)
	await Cine.drift(w, rg + Vector3(1.2, 2.0, -7.5), rg + Vector3(0.6, 2.3, -5.0), sol + Vector3(0, 12.0, 0), sol + Vector3(0, 16.0, 0), 4.5, 26.0)
	Cine.look(w, "bram", w.player.global_position)
	Cine.over_shoulder(w, "player", "bram", -1.0, 30.0)
	await Cine.say(w, "bram", "Go through Dask's cards when we stop. Swap in what's nastier than what you've got. That's most of duelling.")
	Cine.look(w, "bram", sol)
	Cine.shot(w, rg + Vector3(-1.7, 1.85, -3.2), sol + Vector3(0, 16.0, 0), 24.0)
	var pic := _ridge_painting(w)
	await Cine.say(w, "bram", "There she is. Solhaven.")
	if pic != null:
		pic.queue_free()
	# he doesn't sound pleased
	var bh := Cine.head(w, "bram")
	Cine.shot(w, bh + Vector3(1.1, -0.05, 1.3), bh + Vector3(0, -0.08, 0), 28.0)
	await Cine.wait(w, 2.2)
	await _ridge_vow(w, sol)
	await Cine.fade(w, 1.0, 1.8)
	await Cine.caption(w, "Chapter 1", "The Sun's Court", 2.4)


## Dask's heavy crossbow (v7), in his hands: Gary's model (5 November,
## assets/models/ashford/crossbow.glb: an oiled oak stock bound in leather
## at the grip, a steel prod, the stirrup at the front; 0.65 m across, as
## made) held low and ready in both hands, the way a frightened man holds a
## loaded one: the butt by his right hip, the prod ahead of him and a little
## across, pointed at the ground in front of them, his right hand on the
## leather grip and his left under the fore-stock (Figure3D.carry and
## reach, so the hands stay on it as he talks and shakes). The drawn one
## (a box in his right hand) stands in if the model is missing.
const CROSSBOW := "res://assets/models/ashford/crossbow.glb"
## The model's grip (the middle of its leather binding, 0.2 m behind its
## middle; its stock's middle 0.055 m up) and the fore-stock where the left
## hand goes (0.16 m ahead of the grip), in the model's own frame (front +z).
const CROSSBOW_GRIP := Vector3(0.0, 0.055, -0.2)
const CROSSBOW_FORE := 0.16
## Where the grip is held, in his frame (x to his left, y up from the
## hold_point at hip height, z ahead), and how the bow is turned: its front
## tipped down (x) and swung across to his left (y).
const CROSSBOW_AT := Vector3(-0.1, 0.0, -0.05)
const CROSSBOW_TURN := Vector3(0.22, 0.38, 0.0)

static func _crossbow(w: World) -> void:
	var f = Cine.fig(w, "dask")
	if not (f is Figure3D) or w.has_meta("dask_bow"):
		return
	var v := village(w)
	var bow := Node3D.new()
	bow.name = "Crossbow"
	if ResourceLoader.exists(CROSSBOW):
		var fig := f as Figure3D
		var m: Node3D = (load(CROSSBOW) as PackedScene).instantiate()
		bow.add_child(m)
		m.position = -CROSSBOW_GRIP
		for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		# the hands' marks: the palms just under the stock
		for k in [["R", Vector3(0.0, -0.035, 0.0)], ["L", Vector3(0.0, -0.04, CROSSBOW_FORE)]]:
			var t := Node3D.new()
			t.name = k[0]
			t.position = k[1]
			bow.add_child(t)
		bow.set_meta("p1_prop", true)
		fig.carry(bow, fig.hold_point(0.4, 0.8) + CROSSBOW_AT)
		bow.rotation = CROSSBOW_TURN
		fig.reach(bow.get_node("L"), bow.get_node("R"), 0.4)
		w.set_meta("dask_bow", bow)
		return
	else:
		var wood := StandardMaterial3D.new()
		wood.albedo_color = Color(0.32, 0.22, 0.13)
		var iron := StandardMaterial3D.new()
		iron.albedo_color = Color(0.22, 0.22, 0.24)
		iron.metallic = 0.7
		v.box(bow, Vector3(0.06, 0.06, 0.62), Vector3(0, 0, 0.18), wood)
		v.box(bow, Vector3(0.62, 0.03, 0.04), Vector3(0, 0.02, 0.44), iron)
	bow.set_meta("p1_prop", true)
	(f as Figure3D).hand_light(bow)
	w.set_meta("dask_bow", bow)

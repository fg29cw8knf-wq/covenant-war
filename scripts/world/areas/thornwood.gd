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
## (18 December, the stills of the evening review's 11: on the morning's walk
## along the bank the camera stood south of the player, eight metres up in
## the oaks, and for most of the half minute the picture was leaves. Along
## the bank it's behind him, a little out over the water, under three metres
## up, looking along the bank the way he walks: the river down the right of
## the picture, Bram ahead on the path (the build check's G7: from eight
## metres up on the river side there was no river and no Bram); up the thorn
## road, behind them and down under
## the boughs, where the oath's shot is (from eight metres up the thorns hid
## them too). The oaks are kept off the bank between the path and the water:
## ThornwoodSet.build_forest.)
const CAMERA_REACH := [
	# (further out over the water, the afternoon check's G8: from 0.35 the
	# river was a pale curve in the corner that read as a second path)
	{"rect": Rect2(-48.0, 3.0, 46.0, 12.0), "yaw": PI * 0.5 + 0.55, "offset": Vector3(0, 3.0, 6.5)},
	{"rect": Rect2(-47.5, 15.0, 11.0, 20.0), "yaw": PI, "offset": Vector3(0, 2.0, 6.6)},
]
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
					ThornwoodShelter.hands_on_table(w, r)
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


# ----------------------------------------------------- Bram's decks ---


## The colours of the four card boxes (as they were in the cellar chest).
const BOX_COLS := {"emberstorm": Color(0.55, 0.16, 0.08), "tidegrove": Color(0.1, 0.25, 0.45), "ironstone": Color(0.35, 0.33, 0.3), "veilwild": Color(0.32, 0.16, 0.42)}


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


## The second night (v3, P5). The road narrows between thorn trees and the
## fireflies go out, all at once. Dask, young, a bronze mask over his mouth, a
## Shieldhound at his heel, his hands not steady: a sworn wager, Krell's paper
## for the pair of them against the blank card (26 December, Gary's yes: it was
## his whole deck, and the loser's cards are never taken). His duel rule is Run to Ground; losing it is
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
	# (the build check's G13: and Dask and his hound made now too, out of
	# sight down the road: made when they step out, the picture stopped a
	# quarter of a second under "Keep walking. Don't run.")
	_dask_made(w)
	var r: Vector3 = ThornwoodSet.SPOTS.road
	r.y = v.height(r.x, r.z)
	# (17 December, the critic's Prologue 10 and the build check's 5: from
	# the thorn road's south end, so the walk up it to the prints is the
	# player's own, not three metres of it; the oaks stand clear of the road
	# north of z 14, ThornwoodSet.build_trees)
	var start_p: Vector3 = ROAD_WAY[0]
	var start_b: Vector3 = start_p + ((ROAD_WAY[1] as Vector3) - start_p).normalized() * ROAD_LEAD
	start_b.y = v.height(start_b.x, start_b.z)
	start_p.y = v.height(start_p.x, start_p.z)
	Cine.place(w, "bram", start_b, ROAD_WAY[1])
	Cine.place(w, "player", start_p, ROAD_WAY[1])
	var dask_at := r + Vector3(0.0, 0, 3.4)
	var dask_cam := dask_at + Vector3(-3.0, 1.6, -4.0)
	var mid := (r + Vector3(-0.5, 0, -2.4) + dask_at) * 0.5
	# the game was closed during the duel: straight back into it
	if Game.flag("road_duel_on"):
		v.fireflies.amount_ratio = 0.0
		Cine.place(w, "bram", r + Vector3(0.3, 0, -1.0), dask_at)
		Cine.place(w, "player", r + Vector3(-0.5, 0, -2.4), dask_at)
		_dask_out(w, dask_at, dask_at + Vector3(1.0, 0, 0.6))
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
	await Cine.say(w, "dask", "My mam's note is with Ironvault. Eleven years. You were the whole note.")
	# he takes Krell's paper out of his coat and sets it at your feet, the card
	# of the hound that came with it on top; the Shieldhound whines
	var feet := w.player.global_position + (dask_at - w.player.global_position).normalized() * 0.7
	var across := (dask_at - w.player.global_position).normalized().cross(Vector3.UP)
	Cine.shot(w, (feet + dask_at) * 0.5 + across * 3.4 + Vector3(0, 1.4, 0), (feet + dask_at) * 0.5 + Vector3(0, 1.0, 0), 40.0)
	await Cine.walk(w, "dask", feet + (dask_at - feet).normalized() * 0.45, 1.0)
	_kneel_cutout(w, "dask", true)
	var staked := _paper_down(w, feet)
	Cine.shot(w, feet + Vector3(-1.2, 0.9, -1.0), feet + Vector3(0, 0.2, 0), 36.0)
	await Cine.wait(w, 0.8)
	if Sfx.has_file("hound_whine"):
		_sfx(w, "hound_whine")
	await Cine.wait(w, 0.6)
	_kneel_cutout(w, "dask", false)
	_front_shot(w, "dask", w.player.global_position, 36.0)
	await Cine.say(w, "dask", "Caldus Sterne wants that card. Do you understand? Everyone on this road's going to know your face.")
	# the wager: the paper, read on screen. None of his cards change hands
	# (26 December, Gary: winning makes a card, the loser's is never taken)
	await Cine.read(w, LetterView.KRELL)
	Cine.shot(w, w.player.global_position + Vector3(-1.4, 1.6, -1.8), Cine.head(w, "dask"), 34.0)
	# v7: his fate (remembered: he warns you off Krell's ambush, or leads it)
	var k := await Cine.choose(w, ["Let him keep his hound.", "Take the paper and send him home."])
	var why := -1   # (what the hero said to his "...Why?", if he let him keep it)
	var dpos := Cine.body(w, "dask").global_position
	Game.shift_standing("dask", 1 if k == 0 else -1, "You let him keep his hound." if k == 0 else "You took Krell's paper and sent him home.")
	if k == 0:
		# you take the Shieldhound's card off the paper and hold it out
		Game.set_flag("dask_kept_hound")
		if is_instance_valid(staked):
			(staked.get_node("HoundCard") as Node3D).visible = false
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
		Cine.shot(w, r + DASK_GOES_CAM, r + DASK_GOES_LOOK, 40.0)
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
		# he goes into the trees, on his own. The hound was lent with the paper,
		# so it goes the other way, back down the road to the House
		Cine.shot(w, r + DASK_GOES_CAM, r + DASK_GOES_LOOK, 40.0)
		_hound_goes_back(w, r)
		await Cine.path(w, "dask", [r + Vector3(5.0, 0, 6.0), r + Vector3(12.0, 0, 8.0)], 1.6)
	# Bram, to himself, looking after him: seen from the way Dask went, so
	# Dask and his hound are gone behind the camera as it cuts, not vanishing
	# in front of us (from over your shoulder, they were still in the shot)
	Cine.look(w, "bram", r + Vector3(12, 0, 8))
	_front_shot(w, "bram", r + Vector3(12, 0, 8), 30.0)
	Cine.despawn(w, "dask")
	Cine.despawn(w, "dhound")
	if is_instance_valid(staked):
		staked.queue_free()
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
	await Cine.say(w, "bram", "Sterne.", 2.0)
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
## How near the player walks to the prints before they can be pressed (m).
const ROAD_REACH := 2.2
## Where the walk to the prints starts. (It was ROAD_START, r + (-0.5, 0, -21):
## the thorn road's foot, fourteen metres from them.) (18 December, the evening review's 11, Gary's yes: fourteen metres was
## eight seconds. The walk starts where the camp's path meets the river and
## goes along the bank to the thorn road's foot, then up it to the prints:
## about fifty metres, half a minute at a walk, Bram six or seven ahead. In
## the set, absolute, its paths ThornwoodSet.build_paths.)
const ROAD_WAY := [Vector3(-9.0, 0, 9.2), Vector3(-24.0, 0, 11.5), Vector3(-40.4, 0, 12.7), Vector3(-42.7, 0, 18.0)]
## How far ahead of the player Bram starts the walk (m), and his pace on it.
const ROAD_LEAD := 6.5
const ROAD_BRAM_PACE := 1.75
## The player's pace on it, a part of World.SPEED: a walk (1.8 m/s).
const ROAD_PACE := 0.33
## The player walks on the set's height() (it has no ground collider): World.
const FOLLOW_GROUND := true

## (18 December, the stills: a tap on the prints, or on the road ahead, walked
## the player straight to it through the wood, under the oaks, off the bank
## the camera is set for, and not the way Bram went. While the walk's on, a
## walk to somewhere further along the way, or back along it, heads for its
## next turn: along the bank to the road's foot, then up the road. A walk off
## into the trees is left as it is. World.move_guide.)
static func way_step(way: Array, from: Vector3, to: Vector3) -> Vector3:
	var a := _along(way, from)
	var b := _along(way, to)
	if a.y > 6.0 or b.y > 6.0:
		return to
	var s := 0.0
	for i in way.size():
		if i > 0:
			s += _flat(way[i - 1], way[i])
		if b.x > a.x and s > a.x + 0.6 and s < b.x - 0.6:
			return way[i]
	if b.x < a.x:
		s = 0.0
		var marks: Array = []
		for i in way.size():
			if i > 0:
				s += _flat(way[i - 1], way[i])
			marks.append(s)
		for i in range(way.size() - 1, -1, -1):
			if marks[i] < a.x - 0.6 and marks[i] > b.x + 0.6:
				return way[i]
	return to


## How far along `way` the nearest point to `q` is (x), and how far from it
## `q` is (y), flat.
static func _along(way: Array, q: Vector3) -> Vector2:
	var best := Vector2(0.0, INF)
	var s := 0.0
	var q2 := Vector2(q.x, q.z)
	for i in range(1, way.size()):
		var a := Vector2((way[i - 1] as Vector3).x, (way[i - 1] as Vector3).z)
		var b := Vector2((way[i] as Vector3).x, (way[i] as Vector3).z)
		var c := Geometry2D.get_closest_point_to_segment(q2, a, b)
		var d := c.distance_to(q2)
		if d < best.y:
			best = Vector2(s + a.distance_to(c), d)
		s += a.distance_to(b)
	return best


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


static func _hound_sign(w: World, r: Vector3) -> void:
	var v := village(w)
	var pts: Array = []
	for o in HOUND_TRACK:
		var q: Vector3 = r + o
		q.y = v.height(q.x, q.z)
		pts.append(q)
	hound_prints = _paw_prints(w, pts)
	var stop := r + Vector3(-0.2, 0, -6.2)
	var pm: Vector3 = (pts[2] as Vector3).lerp(pts[3] as Vector3, 0.4)
	# (17 December, the critic's Prologue 10: the Thornwood's one stretch of
	# the player's own walking. Bram goes on ahead, past the prints; they
	# glow faintly in the mud as the player comes up the road behind him, and
	# it's the player who finds them and calls him back.)
	var ahead := r + Vector3(0.6, 0, -2.6)
	ahead.y = v.height(ahead.x, ahead.z)
	# along the bank and up the thorn road, the player walking, not jogging
	var lead: Array = []
	for k in range(1, ROAD_WAY.size()):
		var q: Vector3 = ROAD_WAY[k]
		q.y = v.height(q.x, q.z)
		lead.append(q)
	lead.append(ahead)
	Cine.path(w, "bram", lead, ROAD_BRAM_PACE)
	w.pace = ROAD_PACE
	var mark := Node3D.new()
	mark.name = "HoundPrintsMark"
	w.add_child(mark)
	mark.global_position = pm + Vector3(0, 0.12, 0)
	var way: Array = ROAD_WAY.duplicate()
	way.append(pm)
	w.move_guide = func(from: Vector3, to: Vector3) -> Vector3: return way_step(way, from, to)
	w.get_tree().create_timer(0.05, false).timeout.connect(func() -> void:
		if is_instance_valid(w) and w.hud != null:
			w.hud.set_objective("Follow Bram up the road."))
	await AshfordP1.use(w, mark, "", ROAD_REACH, Vector3.INF, 0.3)
	w.pace = 1.0
	w.move_guide = Callable()
	mark.queue_free()
	w.hud.set_objective("")
	if not is_instance_valid(w) or not w.is_inside_tree():
		return
	Cine.look(w, "player", pm)
	await Cine.say(w, "player", "Bram.", 1.0)
	# he comes back to them, and kneels
	await Cine.walk(w, "bram", stop, 1.2)
	Cine.look(w, "bram", pm)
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
const VOW_TURN := 0.35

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
	# (out at the road they've come by, all of it. His head was going right round to
	# Bram as he spoke, his neck pulled after it. 28 December)
	if w.player_doll is Figure3D:
		(w.player_doll as Figure3D).look_turn = VOW_TURN
	# (each said as written, so the voice sheet lists all three: tools/vo_sheet.py)
	match t:
		"angry":
			await Cine.say(w, "player", "Krell's going to answer for Tam. Her, and whoever sent her.")
		"afraid":
			await Cine.say(w, "player", "I just want to be somewhere she can't follow. And then I want to go home.")
		_:
			await Cine.say(w, "player", "I want to know what this mark is. All of it. Then I'm going back for them.")
	if w.player_doll is Figure3D:
		(w.player_doll as Figure3D).look_turn = 1.0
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
	# (from behind them at the road's south end, up the road ahead)
	# (behind the player, the river on the right, Bram ahead along the bank)
	var rs: Vector3 = ROAD_WAY[0]
	rs.y = v.height(rs.x, rs.z)
	var d := ((ROAD_WAY[1] as Vector3) - rs)
	d.y = 0.0
	d = d.normalized()
	var sd := d.cross(Vector3.UP)
	Cine.shot(w, rs - d * 3.4 + sd * 1.4 + Vector3(0, 1.7, 0), rs + d * 8.0 + Vector3(0, 1.2, 0), 40.0)
	Cine.fade(w, 0.0, 1.6)
	await _hound_sign(w, r)
	Cine.shot(w, r + Vector3(1.8, 1.4, 4.0), r + Vector3(0, 1.4, -8.0), 40.0)
	Cine.walk(w, "bram", r + Vector3(0.3, 0, -1.0), 1.2)
	await Cine.walk(w, "player", r + Vector3(-0.5, 0, -2.4), 1.2)
	# further down the road, a young man steps out from the treeline: Dask,
	# Krell's tracker, a heavy crossbow, a snarling hound; terrified, determined
	Music.stop(1.0)
	_dask_out(w, r + Vector3(3.6, 0, 4.2), r + Vector3(4.6, 0, 5.4))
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
	await Cine.say(w, "dask", "Stay there! Krell's put a price on the pair of you. I stake her paper on this.")
	await Cine.say(w, "dask", "Bring you in and she clears my mam's note. And I'm not going home to Mam without trying.")
	# the oath: the air closes round the words like a lock, a ring of light
	await _oath(w, mid)
	await Cine.fade(w, 1.0, 0.5)


## Dask and his Shieldhound, made out of sight (hidden, far down the road)
## before they're needed (_road, behind its black).
static func _dask_made(w: World) -> void:
	if Cine.body(w, "dask") != null:
		return
	var far: Vector3 = ThornwoodSet.SPOTS.road + Vector3(0, -30.0, 40.0)
	Cine.spawn(w, "dask", "dask", far, "Dask")
	Cine.beast(w, "dhound", "shieldhound", far + Vector3(1.0, 0, 0.6), Color(1.0, 0.8, 0.35, 1.0))
	for id in ["dask", "dhound"]:
		var b := Cine.body(w, id)
		if b != null:
			b.visible = false


## Dask and his hound where they step out (made now if they weren't).
static func _dask_out(w: World, at: Vector3, hound_at: Vector3) -> void:
	_dask_made(w)
	var v := village(w)
	for k in [["dask", at], ["dhound", hound_at]]:
		var b := Cine.body(w, String(k[0]))
		if b == null:
			continue
		var p: Vector3 = k[1]
		p.y = v.height(p.x, p.z)
		b.global_position = p
		b.visible = true


## The sworn oath: a ring of gold light round the two duellists, closing.
static func _oath(w: World, at: Vector3) -> void:
	var ring := _ring(w, at, 2.2)
	var m: StandardMaterial3D = ring.material_override
	var l: OmniLight3D = ring.get_child(0)
	# (2 December, Gary's "3 yes": from 9 m up, the treetops hid two thirds
	# of the picture; now under the trees, back down the road the way Bram
	# and the hero came, below the boughs (up the road past Dask, or higher,
	# or to either side, the leaves hang into it), the whole ring and the
	# three of them in it)
	Cine.shot(w, at + Vector3(0.3, 1.8, -7.4), at + Vector3(0.0, 0.6, 0), 50.0)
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


## Dask going, whichever way he was sent: from beside the road, in front of
## Bram and the hero. (It was from behind the two of them, r + (-1.2, 1.6,
## -4.0), and he walked away hidden by their backs: 26 December.)
const DASK_GOES_CAM := Vector3(-1.5, 1.3, -0.9)
const DASK_GOES_LOOK := Vector3(1.7, 0.95, 4.4)
## Sent home, the hound lent with the paper doesn't go with him: it stands
## while he passes it, HOUND_WAITS s, then goes back the way it was sent from,
## past the camera and off the road where its prints came out of the trees.
const HOUND_WAITS := 2.6
const HOUND_BACK := [Vector3(-1.9, 0, 1.6), Vector3(-2.9, 0, -2.6), Vector3(-2.6, 0, -6.2), Vector3(-4.6, 0, -7.6)]


static func _hound_goes_back(w: World, r: Vector3) -> void:
	await Cine.wait(w, HOUND_WAITS)
	if not is_instance_valid(w) or Cine.body(w, "dhound") == null:
		return
	var way := []
	for p: Vector3 in HOUND_BACK:
		way.append(r + p)
	await Cine.path(w, "dhound", way, 2.4)


## Krell's paper, folded and sealed, set down flat on the road at the player's
## feet, with the card of the hound she lent with it ("HoundCard") on top.
static func _paper_down(w: World, at: Vector3) -> Node3D:
	var v := village(w)
	var n := Node3D.new()
	n.name = "KrellsPaper"
	w.add_child(n)
	at.y = v.height(at.x, at.z)
	n.global_position = at
	var paper := AshfordP1.letter(v)
	paper.rotation.x = -PI * 0.5
	paper.position.y = 0.012
	n.add_child(paper)
	var card := InnRooms.blank_card(null)
	card.name = "HoundCard"
	(card.material_override as StandardMaterial3D).albedo_color = Color(0.62, 0.5, 0.3)
	(card.material_override as StandardMaterial3D).emission_energy_multiplier = 0.0
	card.rotation = Vector3(-PI * 0.5, 0.0, 0.35)
	card.position = Vector3(0.05, 0.02, 0.02)
	n.add_child(card)
	# its painting on the face, so it's plainly the hound's
	var art := "res://assets/art/cards/shieldhound.jpg"
	if ResourceLoader.exists(art):
		var face := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.056, 0.081)
		face.mesh = q
		var fm := StandardMaterial3D.new()
		fm.albedo_texture = load(art)
		fm.uv1_scale = Vector3(0.69, 1.0, 1.0)
		fm.uv1_offset = Vector3(0.155, 0.0, 0.0)
		fm.roughness = 0.6
		face.material_override = fm
		face.position.z = 0.0019
		face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		card.add_child(face)
	n.scale = Vector3.ONE * 1.6
	n.rotation.y = 0.4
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
	await Cine.say(w, "bram", "Go through your cards when we stop. Cut what didn't earn its keep. That's most of duelling.")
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
## middle; its stock's middle 0.055 m up), in the model's own frame (front +z).
const CROSSBOW_GRIP := Vector3(0.0, 0.055, -0.2)
## Where the grip is held, in his frame (x to his left, y up from the
## hold_point at hip height, z ahead), and how the bow is turned: its front
## tipped down (x) and swung across to his left (y).
## (28 December: at the hip, both hands went flat through the stock. Held a
## hand's breadth higher now, across his belt, the right round the grip from its
## outside and the left cupped under the fore-stock. A hand is brought to its
## mark by the wrist and then turned, so the marks stand off where the palms end up.)
const CROSSBOW_AT := Vector3(-0.1, 0.1, -0.02)
const CROSSBOW_TURN := Vector3(0.3, 0.42, 0.0)
## Each hand: its mark off the grip, the way its palm faces and its fingers point
## (his own frame), how far they're shut.
const CROSSBOW_HANDS := {
	"right": ["R", Vector3(-0.045, -0.005, -0.02), Vector3(1.0, 0.15, -0.2), Vector3(0.3, -0.35, 0.9), 1.3],
	"left": ["L", Vector3(0.01, -0.145, 0.2), Vector3(-0.35, 0.9, 0.0), Vector3(-0.75, -0.05, 0.65), 1.3]}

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
		for sd: String in CROSSBOW_HANDS:
			var t := Node3D.new()
			t.name = CROSSBOW_HANDS[sd][0]
			t.position = CROSSBOW_HANDS[sd][1]
			bow.add_child(t)
		bow.set_meta("p1_prop", true)
		fig.carry(bow, fig.hold_point(0.4, 0.8) + CROSSBOW_AT)
		bow.rotation = CROSSBOW_TURN
		fig.reach(bow.get_node("L"), bow.get_node("R"), 0.4)
		for sd: String in CROSSBOW_HANDS:
			var hd: Array = CROSSBOW_HANDS[sd]
			fig.palm(sd, hd[2], 0.4, 0.3, true, hd[3])
			fig.curl(sd, hd[4], 0.4)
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

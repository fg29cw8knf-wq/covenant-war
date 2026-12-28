class_name AshfordLife
extends RefCounted
## Life on Ashford's green while the player has the run of it (1 November,
## Gary: "Corin and the kids around him just standing there solid, can we
## have them moving around so they look real, same for any other character
## that is just standing there"). Everyone who isn't in a scene does small
## things now and then, each in their own way and their own time:
##
##   Corin      holds court: turns from one child to another and talks with
##              his hands, shows off (a cheer, a fighting stance), shifts
##              his feet, eyes the player as they pass
##   the kids   dart about round Corin (wherever he is: by the drum in the
##              morning, the carts in the afternoon; round the Lantern in the
##              evening when he's gone), jump and cheer, and watch him
##   his mam    in the bakery door, keeps an eye on him, waves now and then
##   Hob, Ned   look about them, and talk to whoever's passing
##
## Nobody moves while a scene has the camera, while the player is talking to
## them, while they sit, carry, or play a pose, or once midnight's begun.
## Each one's standing clip is started at its own moment, so nobody breathes
## in step with anybody else. Started from AshfordDay.watch, and (2 November)
## from the opening as the player steps out of the inn (AshfordP1._street).
##
## (5 November, Gary: the children round Corin "take a while to come to
## life and they keep stopping and staring at player". Life began only once
## the walk out of the inn had ended, and nobody acted for up to four
## seconds after that; between their runs the children stood still for
## three or four seconds, and one time in five turned to stare at the
## player for as long. Now: the green's people may move through the
## opening's own scenes, which never have them in (`life_through_cine`,
## set by AshfordP1._street from the moment the inn's door opens and taken
## off when Corin's scene begins), everyone's first move comes within a
## second, and the children are hardly ever still: a run, then a hop, a
## cheer or a shuffle inside two seconds, their eyes on Corin; a glance at
## the player now and then, no longer than a glance.)

const KIDS := ["p1_kid_a", "p1_kid_b", "p1_kid_c"]
const ADULTS := ["corin_mam", "hob", "ned"]
## Those who may carry on through a cutscene that isn't theirs, when the
## world has `life_through_cine` set.
const THROUGH_CINE := ["corin", "p1_kid_a", "p1_kid_b", "p1_kid_c", "corin_mam"]
## How far the children range round whoever they're with (m).
const KID_NEAR := 1.3
const KID_FAR := 2.6
const LANTERN_FOOT := 2.6    # the Great Lantern's wall, from its middle, and a child's arm off it
## How often the loop looks round (s).
const TICK := 0.3
## How soon after life starts everyone has made their first move (s).
const FIRST_MOVE := 1.0
## A child's glance at the player: how long it lasts (s), and how likely
## it is when they're near.
const KID_GLANCE := Vector2(0.6, 1.1)
const KID_GLANCE_CHANCE := 0.12
## The bodies the green's extras stand in (m): a grown-up's and a child's
## half-width, about their shoulders (the talking villagers, Hob, Ned and
## the rest, have World's own, 0.45).
const BODY_R := 0.28
const KID_BODY_R := 0.21


## A body the player can't walk through, for one of the green's extras (the
## dancers by Ned's fiddle, the children round Corin, his mam at the bakery
## door; 8 November, Gary: "You can run through the villagers next to
## Ned"): an upright cylinder under their feet, a child of the node they
## stand in, so it goes where they go. Only the player is stopped by it: a
## staged walk sets positions and goes round people by Cine.route already,
## and Cine.blockers leaves it out (it's a person, not a thing in the set).
static var bodies := true

static func solid(w: World, id: String, r := BODY_R, h := 1.7) -> void:
	if not bodies:
		return
	var b := Cine.body(w, id)
	if b == null or b.has_node("Solid"):
		return
	var sb := StaticBody3D.new()
	sb.name = "Solid"
	sb.set_meta("extra_body", id)
	var cs := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = r
	cyl.height = h
	cs.shape = cyl
	cs.position.y = h * 0.5
	sb.add_child(cs)
	b.add_child(sb)


static func start(w: World) -> void:
	if w == null or w.has_meta("life_on"):
		return
	w.set_meta("life_on", true)
	_desync(w)
	_warm_duels()
	await _run(w)
	if is_instance_valid(w):
		w.remove_meta("life_on")


static func _ids() -> Array:
	return ["corin"] + KIDS + ADULTS


## The village's duels made ready while the player walks about (1 November,
## Gary: "everything is taking a long time to load"): the Totems of every
## deck played in Ashford (the player's, Corin's, Tam's, Nell's, Tilly's
## moth) read from disk in the background and kept, so a duel's Circle
## finds them loaded instead of reading each from disk as it's called. Only
## where there are threads to do it on (the phone link has none: there a
## request would load on the spot and stall the walk).
static var _kept: Array = []


static func _warm_duels() -> void:
	if OS.has_feature("web") or not _kept.is_empty():
		return
	var area = load("res://scripts/world/areas/ashford.gd")
	var ids := {}
	for deck in [area.PLAYER_DECK, area.CORIN_DECK, area.TAM_DECK, area.NELL_DECK, ["lantern_moth"],
			area.AFTERNOON_DECK, area.HOB_DECK, area.CORIN_REMATCH_DECK]:   # (16 December: the second Totems, Hob's three, Corin's Emberwisp)
		for id in deck:
			if String(DuelCards.CARDS.get(String(id), {}).get("kind", "")) in ["totem", "summon"]:
				ids[String(id)] = true
	var paths: Array = []
	for id in ids:
		var p := DuelField3D.model_path(String(id))
		if p != "" and not paths.has(p):
			paths.append(p)
	for p in paths:
		if ResourceLoader.load_threaded_request(p) == OK:
			_kept.append(p)
	_hold_kept.call_deferred()


## Once each has loaded, keep a reference so it stays in the cache.
static var _held: Array = []


static func _hold_kept() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	for p in _kept:
		while ResourceLoader.load_threaded_get_status(p) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await tree.create_timer(0.25, false).timeout
		if ResourceLoader.load_threaded_get_status(p) == ResourceLoader.THREAD_LOAD_LOADED:
			_held.append(ResourceLoader.load_threaded_get(p))


## Every standing figure's clip at its own moment, so their breathing and
## swaying aren't in step.
static func _desync(w: World) -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for id in _ids() + ["tilly", "bram"] + AshfordP1.DANCERS.map(func(d): return String(d[0])):
		var f = Cine.fig(w, String(id))
		if f is Figure3D and (f as Figure3D).anim != null:
			var a := (f as Figure3D).anim
			if a.current_animation != "" and a.current_animation_length > 0.1:
				a.seek(rng.randf() * a.current_animation_length, true)


## May `id` do something now?
static func _free(w: World, id: String) -> bool:
	if w.hud == null or w.hud.menu_open():
		return false
	if (w.cine or w.busy) and not (w.has_meta("life_through_cine") and THROUGH_CINE.has(id)):
		return false
	var b := Cine.body(w, id)
	var f = Cine.fig(w, id)
	if b == null or f == null or b.has_meta("life_busy"):
		return false
	if id == "corin" and w.has_meta("corin_coming"):
		return false   # (on his way over to the player: AshfordP1.corin_sets_off)
	if AshfordDay.at_mill(b.global_position):
		return false
	if w._talk_target != null and w._npc_by_id(id) == w._talk_target:
		return false
	if f is Figure3D:
		var fg := f as Figure3D
		if fg.seat >= 0.0 or fg._action != "" or fg.walking or fg.holding() != null or fg.reaching():
			return false
	return true


static func _run(w: World) -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var next := {}
	for id in _ids():
		next[id] = rng.randf_range(0.0, FIRST_MOVE)
	var t := 0.0
	while is_instance_valid(w) and w.is_inside_tree() and w.has_meta("life_on"):
		await w.get_tree().create_timer(TICK, false).timeout
		if not is_instance_valid(w) or Game.flag("ash_lantern_duel"):
			return
		t += TICK
		# (2 November, Gary: Corin and the children "still aren't moving when
		# you leave the inn": life waited for the opening to end; now it runs
		# from the moment the player steps out of the inn's door, the
		# opening's "street" and "green" parts included)
		if not Game.flag("ash_started") and not String(Game.flag("p1_stage", "")) in ["street", "green"]:
			continue
		for id in _ids():
			if t < float(next[id]):
				continue
			if not _free(w, id):
				next[id] = t + 0.4
				continue
			next[id] = t + _act(w, id, rng)


## One thing for `id` to do; how long until they next do something (s).
static func _act(w: World, id: String, rng: RandomNumberGenerator) -> float:
	if id == "corin":
		return _corin(w, rng)
	if KIDS.has(id):
		return _kid(w, id, rng)
	return _adult(w, id, rng)


static func _player_near(w: World, b: Node3D, r: float) -> bool:
	var p := w.player.global_position
	return Vector2(p.x - b.global_position.x, p.z - b.global_position.z).length() < r


## Corin with the children round him.
static func _corin(w: World, rng: RandomNumberGenerator) -> float:
	var b := Cine.body(w, "corin")
	var f = Cine.fig(w, "corin")
	var kids := _kids_near(w, b.global_position, 5.0)
	if _player_near(w, b, 7.0) and rng.randf() < 0.3:
		# eyes the player as they pass, then back to his audience
		Cine.look(w, "corin", w.player.global_position)
		if not kids.is_empty():
			_look_back(w, "corin", (kids[rng.randi_range(0, kids.size() - 1)] as Node3D).global_position, rng.randf_range(1.0, 1.6))
		return rng.randf_range(1.8, 2.8)
	var r := rng.randf()
	if r < 0.5 and not kids.is_empty():
		# turns to one of them and holds forth, hands going
		var k: Node3D = kids[rng.randi_range(0, kids.size() - 1)]
		Cine.look(w, "corin", k.global_position)
		if f is Figure3D:
			_talk_for(w, f as Figure3D, rng.randf_range(2.2, 3.8))
		return rng.randf_range(4.0, 6.0)
	if r < 0.68 and f is Figure3D:
		# showing off
		var show: String = ["cheer", "fight_stance", "cheer"][rng.randi_range(0, 2)]
		(f as Figure3D).act(show, 1.0, 0.25)
		return rng.randf_range(5.0, 7.5)
	# shifts his ground a step or two, round where he's been all along
	var home: Vector3 = b.get_meta("life_home", b.global_position)
	b.set_meta("life_home", home)
	var to := home + Vector3(rng.randf_range(-0.6, 0.6), 0.0, rng.randf_range(-0.6, 0.6))
	to = Cine.off_blockers(w, to, 0.4)
	if not _on_player(w, to, 0.45):
		_walk(w, "corin", to, 1.0)
	return rng.randf_range(4.0, 6.0)


## A child darting about, jumping, cheering, watching (and hardly ever
## still for long: see the note at the top).
static func _kid(w: World, id: String, rng: RandomNumberGenerator) -> float:
	var b := Cine.body(w, id)
	# (pulled up short at the Lantern's foot, giving way to somebody: out of it first)
	var off := Vector3(b.global_position.x, 0.0, b.global_position.z)
	if off.length() < LANTERN_FOOT and off.length() > 0.5 and absf(b.global_position.y - Cine.ground(w, b.global_position)) < 1.0:
		var clear := off.normalized() * (LANTERN_FOOT + 0.35)
		if not _on_player(w, clear, KID_BODY_R):
			_walk(w, id, clear, 1.6, "walk")
			return rng.randf_range(0.8, 1.2)
	var anchor := _kid_anchor(w, id)
	var r := rng.randf()
	var cb := Cine.body(w, "corin")
	var watch_at: Vector3 = cb.global_position if cb != null and not AshfordDay.at_mill(cb.global_position) else anchor
	# a glance at the player passing, and back to Corin: a glance, no more
	if _player_near(w, b, 6.0) and rng.randf() < KID_GLANCE_CHANCE:
		Cine.look(w, id, w.player.global_position)
		_look_back(w, id, watch_at, rng.randf_range(KID_GLANCE.x, KID_GLANCE.y))
		return rng.randf_range(KID_GLANCE.y, KID_GLANCE.y + 0.6)
	if r < 0.45:
		# off to another spot round whoever they're with, at a run
		var to := anchor
		for tries in 6:
			var a := rng.randf_range(0.0, TAU)
			var d := rng.randf_range(KID_NEAR, KID_FAR)
			to = anchor + Vector3(cos(a) * d, 0.0, sin(a) * d)
			# (clear of the Lantern's foot, and not where the player stands:
			# a run that ends on them would end inside them, 8 November)
			if Vector2(to.x, to.z).length() > LANTERN_FOOT and not _on_player(w, to, KID_BODY_R) \
					and _clear_run(w, b.global_position, to, KID_BODY_R):
				break
		# a spot on or against something solid (a cart, a stall, the drum) is
		# moved off it: a walk that ends on a thing goes straight through it
		# (2 November: p1_v7_test caught a child running through the stall
		# by the carts)
		to = Cine.off_blockers(w, to, 0.4)
		# (nor at the Lantern's foot, if six tries found nowhere better: he stood
		# there with his hand in its stones. 28 December)
		if _on_player(w, to, KID_BODY_R) or Vector2(to.x, to.z).length() <= LANTERN_FOOT or not _clear_run(w, b.global_position, to, KID_BODY_R):
			Cine.look(w, id, watch_at)
			Cine.hop(w, id, 0.2)
			return rng.randf_range(0.6, 1.2)
		_walk(w, id, to, rng.randf_range(2.6, 3.4), "run", watch_at)
		# (the next thing follows the run closely: _free waits for the run
		# itself to end)
		return rng.randf_range(0.5, 1.4)
	if r < 0.65:
		Cine.look(w, id, watch_at)
		Cine.hop(w, id, 0.2)
		return rng.randf_range(0.9, 1.8)
	if r < 0.82:
		Cine.look(w, id, watch_at)
		Cine.act(w, id, "cheer")
		return rng.randf_range(1.6, 2.6)
	# a shuffle: a step or two to one side, still watching him
	var side := rng.randf_range(-0.5, 0.5)
	var to := b.global_position + (watch_at - b.global_position).normalized().cross(Vector3.UP) * side
	to = Cine.off_blockers(w, to, 0.4)
	if not _on_player(w, to, KID_BODY_R) and Vector2(to.x, to.z).length() > LANTERN_FOOT and _clear_run(w, b.global_position, to, KID_BODY_R):
		_walk(w, id, to, 1.0, "walk", watch_at)
	return rng.randf_range(0.8, 1.6)


## Is the straight run from `from` to `to` clear of anything solid in the
## set, a body `r` wide, at a child's knee and chest? (8 November: the
## walk-through caught a child running through Nell's bench. A staged walk
## goes round the things in its way as circles, but a walk that starts in
## a thing's circle is let through it, and a long thin bench's circle
## reaches well past its seat; so a run that would cross a real solid isn't
## set off at all.) People (the villagers, the extras' bodies, the player)
## and the ground don't count.
static func _clear_run(w: World, from: Vector3, to: Vector3, r: float) -> bool:
	var d := to - from
	d.y = 0.0
	if d.length() < 0.05 or not w.is_inside_tree():
		return true
	var space := w.get_world_3d().direct_space_state
	var side := d.normalized().cross(Vector3.UP) * r
	var ga := Cine.ground(w, from)
	var gb := Cine.ground(w, to)
	for off: Vector3 in [Vector3.ZERO, side, -side]:
		for h: float in [0.3, 0.8]:
			var a: Vector3 = Vector3(from.x, ga + h, from.z) + off
			var e: Vector3 = Vector3(to.x, gb + h, to.z) + off
			var skip: Array[RID] = []
			for k in 6:
				var q := PhysicsRayQueryParameters3D.create(a, e)
				q.exclude = skip
				var hit := space.intersect_ray(q)
				if hit.is_empty():
					break
				var c = hit.collider
				var person := c is CharacterBody3D or (c is Node and ((c as Node).has_meta("npc")
						or (c as Node).has_meta("extra_body") or (c as Node).has_meta("beast")))
				var ground := (hit.normal as Vector3).y > 0.7
				if not person and not ground:
					return false
				skip.append(hit.rid)
	return true


## Would someone `r` wide standing at `p` be in the player (their capsule,
## and a little)?
## The point on the stretch from `a` to `b` nearest `at`, over the ground.
static func _nearest_on(a: Vector3, b: Vector3, at: Vector3) -> Vector3:
	var ab := Vector2(b.x - a.x, b.z - a.z)
	var l2 := ab.length_squared()
	if l2 < 0.000001:
		return a
	var t := clampf(Vector2(at.x - a.x, at.z - a.z).dot(ab) / l2, 0.0, 1.0)
	return a.lerp(b, t)


static func _on_player(w: World, p: Vector3, r: float) -> bool:
	if w.player == null:
		return false
	var pp := w.player.global_position
	return absf(pp.y - p.y) < 1.5 and Vector2(pp.x - p.x, pp.z - p.z).length() < 0.35 + r + 0.15


## Eyes back on `at` after `secs`.
static func _look_back(w: World, id: String, at: Vector3, secs: float) -> void:
	await w.get_tree().create_timer(secs, false).timeout
	if is_instance_valid(w) and Cine.body(w, id) != null:
		# (not if a scene has them walking somewhere by now: they'd turn back
		# and walk on facing where they'd been, 6 November)
		var f = Cine.fig(w, id)
		if f != null and f.walking:
			return
		Cine.look(w, id, at)


## Where a child keeps to: round Corin while he's on the green (by the drum,
## then the carts), else their own spot.
static func _kid_anchor(w: World, id: String) -> Vector3:
	var cb := Cine.body(w, "corin")
	if cb != null and not AshfordDay.at_mill(cb.global_position):
		return cb.global_position
	for k in AshfordP1.KIDS:
		if String(k[0]) == id:
			return k[2]
	return Vector3.ZERO


static func _kids_near(w: World, at: Vector3, r: float) -> Array:
	var out: Array = []
	for id in KIDS:
		var b := Cine.body(w, id)
		if b != null and b.global_position.distance_to(at) < r:
			out.append(b)
	return out


## Corin's mam, Hob, Ned: a look about them, a word to whoever's passing,
## and (his mam) a wave to her boy.
static func _adult(w: World, id: String, rng: RandomNumberGenerator) -> float:
	var b := Cine.body(w, id)
	var f = Cine.fig(w, id)
	var home: Vector3 = b.get_meta("life_home", b.global_position)
	b.set_meta("life_home", home)
	if not b.has_meta("life_facing") and f is Figure3D:
		b.set_meta("life_facing", (f as Figure3D).facing())
	var facing: Vector3 = b.get_meta("life_facing", Vector3.FORWARD)
	var r := rng.randf()
	if _player_near(w, b, 4.5) and r < 0.5:
		Cine.look(w, id, w.player.global_position)
		if f is Figure3D and rng.randf() < 0.5:
			_talk_for(w, f as Figure3D, rng.randf_range(1.5, 2.5))
		return rng.randf_range(3.0, 5.0)
	if id == "corin_mam":
		var cb := Cine.body(w, "corin")
		if cb != null and not AshfordDay.at_mill(cb.global_position) and r < 0.55:
			Cine.look(w, id, cb.global_position)
			if f is Figure3D and rng.randf() < 0.3:
				(f as Figure3D).act("wave", 1.0, 0.3)
			return rng.randf_range(5.0, 8.0)
	if r < 0.75:
		# a look about, round the way they face
		var a := rng.randf_range(-0.7, 0.7)
		Cine.look(w, id, b.global_position + facing.rotated(Vector3.UP, a) * 3.0)
		return rng.randf_range(4.0, 7.0)
	if f is Figure3D:
		Cine.look(w, id, b.global_position + facing * 3.0)
		_talk_for(w, f as Figure3D, rng.randf_range(1.2, 2.2))
	return rng.randf_range(6.0, 9.0)


## Talking with their hands for a while (the talk clip), then still again.
static func _talk_for(w: World, f: Figure3D, secs: float) -> void:
	f.talking = true
	await w.get_tree().create_timer(secs, false).timeout
	if is_instance_valid(f):
		f.talking = false


## A walk (or a run) somewhere, marked busy until it's done, then a look
## at `then_look` if there is one.
static func _walk(w: World, id: String, to: Vector3, speed: float, gait := "walk", then_look = null) -> void:
	var b := Cine.body(w, id)
	if b == null:
		return
	to.y = Cine.ground(w, to)
	b.set_meta("life_busy", true)
	_give_way(w, id, b)
	await Cine.path(w, id, [to], speed, gait)
	if is_instance_valid(b):
		b.remove_meta("life_busy")
		if then_look != null and is_instance_valid(w):
			Cine.look(w, id, then_look)


## (3 December, found by the playtest bot's mischief round: a child's run went
## straight through the player, their middles 0.2 m apart. A run is only set
## off if it doesn't end on the player, but they can step into its way after
## it starts, and the run moves the child by its place, which nothing stops.)
## While one of the green's people walks or runs, they stop short and face the
## player the moment they're about to walk into them, as a child running
## about would pull up.
static func _give_way(w: World, id: String, b: Node3D) -> void:
	var r := KID_BODY_R if id in KIDS else BODY_R
	var last := b.global_position
	var last_pp := w.player.global_position if w.player != null else Vector3.ZERO
	while is_instance_valid(w) and is_instance_valid(b) and b.has_meta("life_busy"):
		await w.get_tree().process_frame
		if not is_instance_valid(w) or not is_instance_valid(b) or not b.has_meta("life_busy"):
			return
		var p := b.global_position
		# where they'll be a few frames on, at the pace they're going
		var ahead := p + (p - last) * 4.0
		# (16 December, late, the bot again, twice: a child stopped 0.26 m
		# and then 0.29 m from the player's middle. Two things. Only the two
		# ends of the next few frames' run were looked at, and the player
		# can stand between them: so the whole stretch is, by its nearest
		# point to them. And both are moving: by the next look each has
		# gone a frame's worth further, which at a slow frame rate is more
		# than the room that was left. So the room allowed is wider by what
		# the two of them covered in the frame just gone.)
		var pp := w.player.global_position if w.player != null else last_pp
		var pad := Vector2(p.x - last.x, p.z - last.z).length() + Vector2(pp.x - last_pp.x, pp.z - last_pp.z).length()
		pad = minf(pad, 1.5)   # (a cut to another place isn't a step)
		last = p
		last_pp = pp
		var near := ahead if w.player == null else _nearest_on(p, ahead, pp)
		if _on_player(w, p, r + pad) or _on_player(w, ahead, r) or _on_player(w, near, r + pad):
			# (stopped where they are, then turned to look, not snapped round)
			Cine.place(w, id, p)
			Cine.look(w, id, w.player.global_position)
			return


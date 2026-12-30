extends RefCounted
## Chapter 1's films (Master Script v3, Chapter 1 tab; a copy of the lines is
## in docs/script/v3_chapter1.md), staged in Solhaven's own 3D with Cine:
##
##   gate    C1 · The Golden Gate: the refugees, Warden Hale, his duel, the gate
##   wagon   C2 · The wagon: the horse-trader, Turnip, the Crooked Lantern lit
##   thief   C3 · Thief in the Market: Wren, the chase, the alley duel
##   court   C4 · The Sun Court: the Hierarch, the Herald, Solmaris stops time
##   trial   C5 · The Trial of Light: Liora and the Hall of Mirrors
##   spire   C6 · The Golden Knight: Ser Aldric on the Sunspire
##   vault   C7 · Gold in the Dark: the wagon at night, and Morne's vault
##
## run() plays a part and the ones that follow it without a break (the gate,
## then the wagon), saving which part it's in (flag sol_film) so a closed game
## carries on there; a duel it was in goes straight back to the duel.
##
## Voices, played with their lines once Gary records them (assets/audio/vo/,
## .ogg, .wav or .mp3): herald_14 to herald_16, solmaris_01 to _09 and
## morne_01 to _08. Until then each line is a subtitle.

const SolSet := preload("res://scripts/world/solhaven/solhaven_set.gd")
const Duels := preload("res://scripts/world/solhaven/duels.gd")
const Chase := preload("res://scripts/world/solhaven/chase.gd")

const PARTS := ["gate", "wagon", "thief", "court", "trial", "spire", "vault"]
## The square's music between scenes (Gary's solhaven_town when it's in).
const TOWN := ["solhaven_town", "solhaven_dawn"]
## The parts that run straight on into the next.
const NEXT := {"gate": "wagon"}


static func run(w: World, part: String) -> void:
	var p := part
	# (the light over the next door is the square's, not the film's)
	if _v(w) != null:
		_v(w).mark("")
	while p != "" and w.is_inside_tree():
		Game.set_flag("sol_film", p)
		Game.save_game()
		match p:
			"gate":
				await _gate(w)
			"wagon":
				await _wagon(w)
			"thief":
				await _thief(w)
			"court":
				await _court(w)
			"trial":
				await _trial(w)
			"spire":
				await _spire(w)
			"vault":
				await _vault(w)
		if not w.is_inside_tree():
			return
		Game.set_flag("c%d_done" % (PARTS.find(p) + 1))
		p = String(NEXT.get(p, ""))
	Game.set_flag("sol_film", "")
	Game.save_game()


# ================================================================ helpers ===

static func _v(w: World) -> Node3D:
	return w.get_meta("solhaven_set") as Node3D


## Someone who isn't one of the square's people (a refugee, a guard, Krell),
## played by characters/<model>.glb when it's in (else the cut-out for `look`).
static func _extra(w: World, id: String, look: String, pos: Vector3, name := "", model := "") -> Node3D:
	_drop(w, id)
	var b := Node3D.new()
	b.name = "Extra_" + id
	w.add_child(b)
	b.global_position = pos
	var d := Figure3D.make(look, model if model != "" else id)
	b.add_child(d)
	var ex: Dictionary = w.get_meta("extras", {}) if w.has_meta("extras") else {}
	ex[id] = {"body": b, "doll": d}
	w.set_meta("extras", ex)
	# (the films' own, so _clear() leaves the side stories' people be)
	var mine: Array = w.get_meta("film_extras", []) if w.has_meta("film_extras") else []
	if not mine.has(id):
		mine.append(id)
		w.set_meta("film_extras", mine)
	if name != "":
		Cine.call_by(w, id, name)
	return b


## Takes someone a film brought on out of it: gone from sight at once, and
## freed a little later, once any walk they were on (a tween holding them)
## is over.
static func _drop(w: World, id: String) -> void:
	var ex: Dictionary = w.get_meta("extras", {}) if w.has_meta("extras") else {}
	if not ex.has(id):
		return
	var b: Node3D = ex[id].body
	ex.erase(id)
	if is_instance_valid(b):
		b.visible = false
		b.set_meta("cine_path", -1)
		b.global_position = Vector3(2000, -200, 2000)
		w.get_tree().create_timer(40.0, false).timeout.connect(b.queue_free)


## Everyone a film brought on, sent off again (only the films' own: the
## side stories' people about the square stay).
static func _clear(w: World) -> void:
	var mine: Array = w.get_meta("film_extras", []) if w.has_meta("film_extras") else []
	for id in mine:
		_drop(w, String(id))
	w.set_meta("film_extras", [])
	for n in ["PaleHerald", "Dawnmane", "Coin", "Seal", "CardFlight"]:
		var x := w.get_node_or_null(n)
		if x != null:
			x.queue_free()


## A film's end, behind the black (28 December, the glitch watch's first look at
## Solhaven: at every one of them somebody was taken away, or put back in the
## square, in plain sight as the picture went home). Call it with the picture
## faded out: the part's marked done, the square's people are where they stand from
## here, and the game's camera's on the player; then fade in and Cine.end(w, false).
static func _home(w: World, part: String) -> void:
	_clear(w)
	# (his feet on the square: placed there from the Sunspire's roof he kept the
	# height he had, and stood forty metres up over an empty picture)
	w.player.global_position.y = 0.0
	w.player.velocity = Vector3.ZERO
	Game.set_flag("c%d_done" % (PARTS.find(part) + 1))
	w.area.people(w)
	w.cine_home(0.01)


## Someone taken out of a scene once nobody can see them go: they carry on with
## whatever they were doing till then.
static func drop_unseen(w: World, id: String, most := 40.0) -> void:
	var ex: Dictionary = w.get_meta("extras", {}) if w.has_meta("extras") else {}
	if not ex.has(id):
		return
	var b: Node3D = ex[id].body
	var t := 0.0
	while is_instance_valid(w) and w.is_inside_tree() and is_instance_valid(b) and t < most:
		if w.cam == null or not (w.cam.is_position_in_frustum(b.global_position) or w.cam.is_position_in_frustum(b.global_position + Vector3(0, 1.6, 0))):
			break
		t += w.get_process_delta_time()
		await w.get_tree().process_frame
	if is_instance_valid(w) and w.is_inside_tree() and (w.get_meta("extras", {}) as Dictionary).get(id, {}).get("body") == b:
		_drop(w, id)


## Off the fountain's rim, for whoever a scene stands about in the square.
static func _off_fountain(p: Vector3) -> Vector3:
	var f := SolSet.SPOTS.fountain as Vector3
	var d := Vector3(p.x - f.x, 0, p.z - f.z)
	if d.length() >= FOUNTAIN_R:
		return p
	return Vector3(f.x, p.y, f.z) + (d.normalized() if d.length() > 0.05 else Vector3.BACK) * FOUNTAIN_R

const FOUNTAIN_R := 4.0


## A voiced line: its recording (assets/audio/vo/<file>) plays with it when
## it's there, and the subtitle stays up as long as it speaks. A line of more
## than two sentences comes as `parts`, shown one after another over the one
## recording.
static func _voice(w: World, file: String, who: String, parts: Array) -> void:
	var length := -1.0
	var ap: AudioStreamPlayer = null
	for ext in ["ogg", "wav", "mp3"]:
		var path := "res://assets/audio/vo/%s.%s" % [file, ext]
		if ResourceLoader.exists(path):
			ap = AudioStreamPlayer.new()
			ap.stream = load(path)
			w.add_child(ap)
			ap.play()
			ap.finished.connect(ap.queue_free)
			length = ap.stream.get_length()
			break
	var total := 0
	for p in parts:
		total += String(p).length()
	for p in parts:
		var hold := -1.0
		if length > 0.0:
			hold = length * float(String(p).length()) / float(maxi(1, total)) + (0.45 if p == parts[-1] else 0.1)
		await Cine.say(w, who, String(p), hold, hold > 0.0)


## A line of dialogue (Cine.say) that holds more than two sentences, shown as
## the script breaks it: one box after another.
static func _say(w: World, who: String, parts) -> void:
	if parts is String:
		await Cine.say(w, who, parts)
		return
	for p in parts:
		await Cine.say(w, who, String(p))


static func _narrate(w: World, text: String) -> void:
	await Cine.say(w, "", text)


## Is someone still a cut-out (no 3D model of them in yet)?
static func _doll(w: World, who: String) -> bool:
	var f = Cine.fig(w, who)
	return f != null and not (f is Figure3D)


## A three-quarter shot of someone's face as they look toward a point. (A
## cut-out's big painted head is framed a little wider and lower, so its face
## isn't the whole screen and the subtitle falls on its coat.)
static func _front(w: World, who: String, toward: Vector3, fov := 32.0, height := 1.5, side := 1.0) -> void:
	var b := Cine.body(w, who)
	if b == null:
		return
	var p: Vector3 = b.global_position
	var f := toward - p
	f.y = 0.0
	if f.length() < 0.01:
		f = Vector3(0, 0, 1)
	f = f.normalized()
	var doll := _doll(w, who)
	var look: Vector3 = p + Vector3(0, 1.22, 0) if doll else Cine.head(w, who) - Vector3(0, 0.05, 0)
	var fwd := 3.4 if doll else 2.6
	var aside := 1.7 if doll else 1.4
	var up := height - 0.1 if doll else height
	# the first of these with nobody standing in the way (or between the
	# camera and the face): this side, the other, a little nearer
	var b_s := f.cross(Vector3.UP) * side
	var tries := [[fwd, aside, b_s], [fwd, aside, -b_s], [fwd * 0.7, aside * 0.8, b_s], [fwd * 0.7, aside * 0.8, -b_s],
		[fwd * 0.55, aside * 1.2, b_s], [fwd * 0.55, aside * 1.2, -b_s]]
	var at: Vector3 = p + f * fwd - b_s * aside + Vector3(0, up, 0)
	for t in tries:
		var cand: Vector3 = p + f * float(t[0]) - (t[2] as Vector3) * float(t[1]) + Vector3(0, up, 0)
		if _view_clear(w, cand, p, b):
			at = cand
			break
	Cine.shot(w, at, look, fov)


## Nobody (the player, the square's people, a film's extras) stands near the
## line from the camera to `to`, except `subject` itself.
static func _view_clear(w: World, cam: Vector3, to: Vector3, subject: Node3D) -> bool:
	var bodies: Array = [w.player]
	for n in w.npcs:
		bodies.append(n.body)
	var ex: Dictionary = w.get_meta("extras", {}) if w.has_meta("extras") else {}
	for k in ex:
		bodies.append(ex[k].body)
	var a := Vector2(cam.x, cam.z)
	var z := Vector2(to.x, to.z)
	var seg := z - a
	for o in bodies:
		var nb := o as Node3D
		if nb == null or nb == subject or not is_instance_valid(nb) or not nb.is_visible_in_tree():
			continue
		var q := Vector2(nb.global_position.x, nb.global_position.z)
		var u := clampf((q - a).dot(seg) / maxf(seg.length_squared(), 0.001), 0.0, 1.0)
		if u > 0.85 and q.distance_to(z) < 0.9:
			continue   # beside the subject, not in front
		if (a + seg * u).distance_to(q) < 0.75:
			return false
	return true


## A close shot of someone's face from `cam`; a cut-out from further back
## along the same line, so its painted head isn't the whole screen.
static func _close(w: World, who: String, cam: Vector3, fov: float) -> void:
	if not _doll(w, who):
		Cine.shot(w, cam, Cine.head(w, who), fov)
		return
	var at: Vector3 = Cine.body(w, who).global_position + Vector3(0, 1.22, 0)
	var back := cam - at
	Cine.shot(w, at + back * 1.7, at, fov + 4.0)


## Over `from`'s shoulder onto `to`'s face; when `from` is a cut-out (a
## painted card always turned to the camera, which would fill the frame from
## that close), a clean shot of `to` looking at them instead.
static func _ots(w: World, from: String, to: String, side := 1.0, fov := 30.0) -> void:
	if _doll(w, from):
		_front(w, to, Cine.body(w, from).global_position, fov, 1.5, side)
		return
	Cine.over_shoulder(w, from, to, side, fov)


## The player pulls their collar aside and the mark on the side of the neck
## glows white (Master Script v7: the mark is there, not on the hand; on the
## neck, not the collarbone, since 15 November).
static func _raise_mark(w: World) -> Node3D:
	var glow := Node3D.new()
	var l := OmniLight3D.new()
	l.light_color = Color(0.85, 0.92, 1.0)
	l.light_energy = 0.0
	l.omni_range = 3.0
	glow.add_child(l)
	var f = Cine.fig(w, "player")
	w.player.add_child(glow)
	glow.position = Vector3(-0.05, 1.5, 0.12)
	glow.name = "MarkGlow"
	var mi := SealMark.on_hero(w)
	if mi != null:
		glow.global_position = mi.global_position + mi.global_transform.basis.z.normalized() * 0.06
	if f is Figure3D:
		# his right hand up to the collar under it, drawing it down and aside
		var collar := Node3D.new()
		collar.name = "CollarHand"
		w.player.add_child(collar)
		collar.global_position = glow.global_position + Vector3(0, -0.09, 0) + (f as Figure3D).facing() * 0.03
		glow.set_meta("collar_hand", collar)
		(f as Figure3D).reach(null, collar, 0.4)
	SealMark.show_on(w, true)
	SealMark.blaze(w, 0.9, 0.5)
	w.create_tween().tween_property(l, "light_energy", 2.2, 0.6)
	return glow


static func _lower_mark(w: World) -> void:
	var f = Cine.fig(w, "player")
	if f is Figure3D:
		(f as Figure3D).let_go(0.4)
		(f as Figure3D).release(0.4)
	SealMark.blaze(w, 0.0, 0.6)
	SealMark.show_on(w, false)
	for c in w.player.get_children():
		if c is Node3D and (String(c.name) == "MarkGlow" or String(c.name).begins_with("CollarHand")):
			c.queue_free()


## A main-story duel: straight back into it if the game was closed during it
## (flag `on`), lost ones played again (the duel screen's story loss), and
## won before it returns.
static func _duel(w: World, spec_fn: Callable, on: String) -> void:
	Game.set_flag(on)
	Game.save_game()
	var won := false
	while not won and w.is_inside_tree():
		won = await w._duel(spec_fn.call())
	Game.set_flag(on, false)


## Turns a figure to stone of light (the court when Solmaris stops time), or back.
static func _statue(w: World, who: String, on: bool) -> void:
	var f = Cine.fig(w, who)
	if f == null:
		return
	if f is Figure3D:
		var fig := f as Figure3D
		for mi: MeshInstance3D in fig.find_children("*", "MeshInstance3D", true, false):
			mi.material_overlay = _light_stone() if on else null
		if fig.anim != null:
			fig.anim.speed_scale = 0.0 if on else 1.0
	elif f is PaperDoll:
		var d := f as PaperDoll
		d._sprite.modulate = Color(2.4, 2.2, 1.7) if on else Color.WHITE
		d.set_process(not on)


static var _stone: StandardMaterial3D


static func _light_stone() -> StandardMaterial3D:
	if _stone == null:
		_stone = StandardMaterial3D.new()
		_stone.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_stone.albedo_color = Color(1.0, 0.95, 0.78, 0.82)
		_stone.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_stone.emission_enabled = true
		_stone.emission = Color(1.0, 0.9, 0.6)
		_stone.emission_energy_multiplier = 1.6
	return _stone


static func _sfx(w: World, sound: String, pitch := 1.0) -> void:
	var s: Sfx
	if w.has_meta("film_sfx") and is_instance_valid(w.get_meta("film_sfx")):
		s = w.get_meta("film_sfx")
	else:
		s = Sfx.new()
		w.add_child(s)
		w.set_meta("film_sfx", s)
	s.play(sound, pitch)


## A v2 card into the collection (and the Codex), shown big.
static func _give_card(w: World, id: String, title: String, sub: String) -> void:
	var v: Dictionary = Game.v2
	v.collection[id] = int(v.collection.get(id, 0)) + 1
	v.bonded[id] = true
	v.codex[id] = "champion" if int(DuelCards.CARDS[id].get("tier", 1)) >= 4 else "seen"
	Game.save_game()
	await Cine.reveal(w, [id], title, sub)


# ============================================================== C1 · the gate ===

## The refugees on the road, by the verge: [id, look, model, where, name].
const REFUGEES := [
	["gate_ysa", "refugee", "ysa", Vector3(-4.3, 0, 30.6), "Refugee"],
	["gate_tobin", "child_b", "tobin", Vector3(-4.0, 0, 30.9), ""],
	["refugee_b", "farmer", "refugee_b", Vector3(4.8, 0, 31.4), "Refugee"],
	["refugee", "refugee", "refugee", Vector3(5.6, 0, 33.6), "Refugee"],
	["refugee_c", "child_c", "refugee_c", Vector3(-5.8, 0, 33.4), ""],
	["ref_1", "farmer", "refugee_b", Vector3(-5.2, 0, 37.0), ""],
	["ref_2", "refugee", "refugee", Vector3(6.4, 0, 38.6), ""],
	# (5 November: Tobin has his own model now, so this sleeping child further
	# back is the boy of the green, child_b, not a second Tobin)
	["ref_3", "child", "child_b", Vector3(-6.4, 0, 40.6), ""],
	["ref_4", "farmer", "refugee_b", Vector3(5.4, 0, 43.6), ""],
	["ref_5", "refugee", "refugee", Vector3(-5.6, 0, 46.0), ""],
	["ref_6", "child_b", "refugee_c", Vector3(6.6, 0, 48.0), ""],
	["ref_7", "farmer", "refugee_b", Vector3(-6.0, 0, 52.0), ""],
]
## Hale and the line of guards in front of the shut gate.
const HALE_AT := Vector3(0.0, 0, 27.6)
## (12 November: Gary's gate stands 4.9 m deep, its towers' faces at z 27.45,
## so the outer two, at z 26.6 beyond the arch's 2.85, stood knee-deep in
## the stone and read as a guard with a leg lifted; they stand in front of
## the towers now. The inner two are in the arch, which is open.)
const GUARDS := [Vector3(-2.4, 0, 27.0), Vector3(2.4, 0, 27.0), Vector3(-4.2, 0, 28.0), Vector3(4.2, 0, 28.0)]
## Where they stand aside when Hale opens the gate: the inner two out of the
## arch to its sides, in front of the towers, the outer two a step outwards,
## so the line pours through between them (before, all four stepped back
## 1.6 m: the outer two into the towers, the inner two into the doors' swing).
const GUARDS_ASIDE := [Vector3(-3.3, 0, 28.6), Vector3(3.3, 0, 28.6), Vector3(-4.8, 0, 28.3), Vector3(4.8, 0, 28.3)]
## Where Bram and the player stop, facing the gate; the Circle on the road.
const STOP_P := Vector3(-0.7, 0, 32.0)
const STOP_B := Vector3(0.9, 0, 32.6)


## Ysa on the verge (12 November, Gary: Tobin wasn't in her lap; he lay
## flat on the road somewhere behind her and she sat on air): she sits on a
## bedroll with her legs out, facing the road where the player stops (she
## doesn't turn after: turning would swing her legs out from under him), and
## Tobin sleeps on his back along the bedroll at her right, his head in her
## lap, her right hand on his hair.
const YSA_FACES := Vector3(-0.7, 0, 34.0)
const YSA_SEAT := 0.07          # the bedroll's thickness (m)
## Where his head rests, from her hips: on the bedroll against the outside of
## her right thigh (any nearer and it went into her skirt), x to her right,
## z along her legs; his body runs away from her, out to her right and a
## little towards her feet (TOBIN_LIES).
const TOBIN_HEAD := Vector3(0.24, 0, 0.28)
const TOBIN_LIES := Vector3(1.0, 0, 0.35)
const TOBIN_HEAD_TO_HIPS := 0.6


static func _ysa_and_tobin(w: World) -> void:
	var at: Vector3 = REFUGEES[0][3]
	var fwd := (YSA_FACES - at) * Vector3(1, 0, 1)
	fwd = fwd.normalized()
	var right := fwd.cross(Vector3.UP)
	var lies := (right * TOBIN_LIES.x + fwd * TOBIN_LIES.z).normalized()
	var tob_at := at + right * TOBIN_HEAD.x + fwd * TOBIN_HEAD.z + lies * TOBIN_HEAD_TO_HIPS
	Cine.place(w, "gate_ysa", at, at + fwd)
	# the bedroll under them both (hers: it goes when she does)
	var roll := LevelKit.box(Cine.body(w, "gate_ysa"), right * 0.5 + fwd * 0.3, Vector3(2.1, YSA_SEAT, 1.15), "cloth_white", false, rad_to_deg(atan2(fwd.x, fwd.z)) - 12.0)
	var rm := StandardMaterial3D.new()
	rm.albedo_color = Color(0.42, 0.33, 0.24)
	rm.roughness = 0.95
	roll.material_override = rm
	Cine.body(w, "gate_ysa").set_meta("bedroll", roll)
	var ysa = Cine.fig(w, "gate_ysa")
	if ysa is Figure3D:
		(ysa as Figure3D).sit_long(YSA_SEAT, 0.01)
	Cine.place(w, "gate_tobin", tob_at, tob_at + lies)
	var tob = Cine.fig(w, "gate_tobin")
	if tob is Figure3D:
		(tob as Figure3D).lie_on(YSA_SEAT, 0.01)
		# her hand resting on his hair (on his chest, out of her reach, it
		# came to rest over his face)
		_hand_on_hair(w)
	else:
		Cine.body(w, "gate_tobin").position.y = -0.6


## A guard steps out of the way and turns to watch the road come through.
## Where his head really is, once he's lying there (28 December: worked out from
## where he was put, her hand went ten centimetres into her own skirt).
static func _hand_on_hair(w: World) -> void:
	for i in 4:
		await w.get_tree().process_frame
	var tob = Cine.fig(w, "gate_tobin")
	if not (tob is Figure3D) or Cine.body(w, "gate_ysa") == null:
		return
	var hd: Vector3 = (tob as Figure3D).bone_pos("Head")
	AshfordP1.lap_hands(w, "gate_ysa", ["right"], 0.0, "at", hd + (tob as Figure3D).facing() * HAIR_AT.x + Vector3(0, HAIR_AT.y, 0))

const HAIR_AT := Vector2(-0.12, 0.145)     # (from the head bone: back along him, and up)


## The boy's woken, and goes with her (28 December: he was gone in a blink as she
## got up, with the whole line in the picture).
static func _tobin_up(w: World) -> void:
	# (their bedroll left where it lay: it was hers, and slid off down the road
	# under her)
	var yb := Cine.body(w, "gate_ysa")
	if yb != null and yb.has_meta("bedroll"):
		var roll = yb.get_meta("bedroll")
		yb.remove_meta("bedroll")
		if is_instance_valid(roll):
			(roll as Node3D).reparent(_v(w))
			w.get_tree().create_timer(40.0, false).timeout.connect((roll as Node).queue_free)
	var f = Cine.fig(w, "gate_tobin")
	if f is Figure3D:
		(f as Figure3D).stand(0.5)
	elif Cine.body(w, "gate_tobin") != null:
		Cine.body(w, "gate_tobin").position.y = 0.0


static func _aside(w: World, id: String, to: Vector3) -> void:
	await Cine.walk(w, id, to, 1.2)
	Cine.look(w, id, Vector3(0, 0, 27.4))


static func _gate_people(w: World) -> void:
	for r in REFUGEES:
		_extra(w, String(r[0]), String(r[1]), r[3], String(r[4]), String(r[2]))
	_ysa_and_tobin(w)
	# the girl asleep on the sacks
	var girl = Cine.fig(w, "refugee_c")
	if girl is Figure3D:
		(girl as Figure3D).lie_down(0.01, true)
	else:
		Cine.body(w, "refugee_c").position.y = -0.6
	for id in ["ref_3", "ref_6"]:
		var f = Cine.fig(w, id)
		if f is Figure3D:
			(f as Figure3D).lie_down(0.01, true)
		else:
			Cine.body(w, id).position.y = -0.6
	for id in ["refugee_b", "refugee", "ref_1", "ref_2", "ref_4", "ref_5", "ref_7"]:
		Cine.look(w, id, Vector3(0, 0, 33))
	_extra(w, "hale_gate", "guard", HALE_AT, "Hale", "hale")
	Cine.look(w, "hale_gate", Vector3(0, 0, 40))
	for i in GUARDS.size():
		_extra(w, "guard_%d" % i, "guard", GUARDS[i], "", "sun_guard")
		Cine.look(w, "guard_%d" % i, Vector3(GUARDS[i].x, 0, 40))


## C1: the road to the shut gate, Hale, his duel, and the gate.
static func _gate(w: World) -> void:
	var v := _v(w)
	v.set_scene("day")
	v.open_gate(false, 0.01)
	await Cine.begin(w)
	Cine.overlay(w).black(true)
	_gate_people(w)
	if Game.flag("gate_duel_on"):
		Cine.place(w, "player", STOP_P, HALE_AT)
		Cine.place(w, "bram", STOP_B, HALE_AT)
	else:
		await _gate_meeting(w)
	await _duel(w, Callable(Duels, "hale_spec"), "gate_duel_on")
	Game.set_flag("beat_hale")
	await _gate_after(w)
	_clear(w)


static func _gate_meeting(w: World) -> void:
	Cine.place(w, "player", Vector3(-0.7, 0, 60.0), Vector3(0, 0, 0))
	Cine.place(w, "bram", Vector3(0.9, 0, 60.6), Vector3(0, 0, 0))
	Music.play(["solhaven_dawn", "menu_theme"], 2.0, true)
	# Solhaven revealed: white walls, gold domes, the Sunspire's mirror throwing the sun
	Cine.shot(w, Vector3(10.0, 3.0, 78.0), Vector3(-10.0, 16.0, -20.0), 42.0)
	Cine.fade(w, 0.0, 2.4)
	await Cine.drift(w, Vector3(10.0, 3.0, 78.0), Vector3(4.0, 7.5, 70.0), Vector3(-10.0, 16.0, -20.0), Vector3(-22.0, 30.0, -26.0), 4.0, 40.0)
	# the road to the gate is crowded with refugees
	Cine.walk(w, "bram", STOP_B + Vector3(0, 0, 6.0), 1.25)
	Cine.walk(w, "player", STOP_P + Vector3(0, 0, 6.0), 1.25)
	Cine.shot(w, Vector3(-3.5, 1.7, 47.0), Vector3(0.0, 1.0, 36.0), 40.0)
	await _narrate(w, "Three days after the fire, you reach Solhaven with the smoke still in your clothes. So does everyone else on the road.")
	# a woman with a sleeping boy across her lap
	Cine.walk(w, "bram", STOP_B, 1.2)
	Cine.walk(w, "player", STOP_P, 1.2)
	var ysa := Cine.body(w, "gate_ysa").global_position
	Cine.shot(w, ysa + Vector3(2.4, 1.3, 1.6), ysa + Vector3(0, 0.8, 0), 34.0)
	await Cine.say(w, "gate_ysa", "Two days we've waited at this gate. They let the pilgrims through. Not us.")
	Cine.look(w, "refugee_b", w.player.global_position)
	_front(w, "refugee_b", w.player.global_position, 30.0)
	await Cine.say(w, "refugee_b", "We pray to the Rootmother where we're from. Seems that's the wrong god this year.")
	# the gate is shut; in front of it, Warden Hale in white and gold, and a line of guards
	Cine.look(w, "player", HALE_AT)
	Cine.look(w, "bram", HALE_AT)
	Cine.shot(w, Vector3(1.8, 1.6, 36.4), Vector3(0, 3.0, 25.0), 44.0)
	await Cine.wait(w, 1.4)
	Cine.look(w, "hale_gate", w.player.global_position)
	_front(w, "hale_gate", w.player.global_position, 30.0)
	await Cine.say(w, "hale_gate", "Gate's closed. During the Turning, by the Hierarch's order, Solhaven admits sun-marked pilgrims and nobody else.")
	_ots(w, "player", "bram", -1.0, 30.0)
	Cine.look(w, "bram", w.player.global_position)
	await Cine.say(w, "bram", "We're not pilgrims.")
	# (3 December, the critic's 30, Gary's "apply all": twenty years of
	# "keep your head down" cost him a beat before he drops it)
	await Cine.say(w, "bram", "Collar, Sprout. I know what I've always said. Show him.")
	Cine.look(w, "player", HALE_AT)
	Cine.look(w, "bram", HALE_AT)
	var mark := _raise_mark(w)
	Cine.shot(w, w.player.global_position + Vector3(1.6, 1.5, 1.4), w.player.global_position + Vector3(0.1, 1.45, -0.3), 30.0)
	await _narrate(w, "You pull your collar aside. The mark on your neck glows white.")
	# he looks closer
	Cine.shot(w, w.player.global_position + Vector3(-1.4, 1.7, 1.8), HALE_AT + Vector3(0, 1.4, 0), 32.0)
	await Cine.walk(w, "hale_gate", HALE_AT + Vector3(0, 0, 2.6), 1.0)
	_front(w, "hale_gate", w.player.global_position, 28.0)
	await Cine.say(w, "hale_gate", "They sell those in the Shardlands. Paint and a pinch of Spark-dust. Crown a dozen.")
	_lower_mark(w)
	if is_instance_valid(mark):
		mark.queue_free()
	_ots(w, "hale_gate", "bram", 1.0, 30.0)
	await Cine.say(w, "bram", "A Pale Herald called this one by name. In front of a whole village.")
	_front(w, "hale_gate", w.player.global_position, 28.0)
	await Cine.say(w, "hale_gate", "Then it won't mind being tested.")
	var k := await Cine.choose(w, ["Test me, then.", "Why the pilgrims and not them?"])
	if k == 0:
		await Cine.say(w, "hale_gate", "Circle's there.")
	else:
		await Cine.say(w, "hale_gate", "Because a god's as strong as the people praying to her, and this is the year she needs every one.")
		await Cine.wait(w, 0.6)
		await Cine.say(w, "hale_gate", "That's the Hierarch's arithmetic. Not mine. Circle's there.")
	# the Circle on the road
	Cine.look(w, "hale_gate", Vector3(0, 0, 31.0))
	Cine.shot(w, Vector3(5.6, 4.0, 37.0), Vector3(0, 0.4, 30.4), 40.0)
	Cine.walk(w, "hale_gate", HALE_AT + Vector3(0, 0, 1.0), 1.0)
	await Cine.wait(w, 1.0)
	await Cine.fade(w, 1.0, 0.5)


static func _gate_after(w: World) -> void:
	var v := _v(w)
	Cine.place(w, "player", STOP_P, HALE_AT)
	Cine.place(w, "bram", STOP_B, HALE_AT)
	Cine.place(w, "hale_gate", HALE_AT + Vector3(0, 0, 1.6), w.player.global_position)
	_front(w, "hale_gate", w.player.global_position, 28.0)
	await Cine.fade(w, 0.0, 0.6)
	# he lowers his cards
	var hf = Cine.fig(w, "hale_gate")
	if hf is Figure3D:
		(hf as Figure3D).pose("play_card", 0.15, 0.5)
	await Cine.wait(w, 0.8)
	await Cine.say(w, "hale_gate", "Not paint.")
	if hf is Figure3D:
		(hf as Figure3D).release(0.4)
	await Cine.say(w, "hale_gate", "The gate's open to you, and whoever's with you.")
	Cine.shot(w, w.player.global_position + Vector3(-1.6, 1.7, 2.4), HALE_AT + Vector3(0, 1.3, 0), 36.0)
	var k := await Cine.choose(w, ["Open it for all of them.", "Let the children in, at least.", "Thank you, Warden."])
	match k:
		0:
			Game.set_flag("gate_choice", "all")
			Game.set_flag("gate", "all")
			Game.set_flag("let_refugees_in")
			_front(w, "hale_gate", w.player.global_position, 28.0)
			await Cine.say(w, "hale_gate", "The Hierarch's orders are —", 1.6)
			Cine.shot(w, HALE_AT + Vector3(-1.2, 1.6, 0.2), w.player.global_position + Vector3(0, 1.5, 0), 30.0)
			await _narrate(w, "You hold his eye. He's just opened his gate for a mark on your neck.")
			await _narrate(w, "Behind you are people whose homes burned the same night yours did.")
			# a long breath; then, to his guards
			_front(w, "hale_gate", w.player.global_position, 30.0)
			await Cine.wait(w, 1.2)
			Cine.look(w, "hale_gate", Vector3(0, 0, 25))
			await Cine.say(w, "hale_gate", "Open it. All the way.")
			Cine.shot(w, Vector3(6.0, 3.2, 38.0), Vector3(0, 3.0, 25.0), 44.0)
			for i in GUARDS.size():
				_aside(w, "guard_%d" % i, GUARDS_ASIDE[i])
			await v.open_gate(true, 3.0)   # (it makes its own sound now: SolhavenSet.open_gate)
			Cine.look(w, "hale_gate", w.player.global_position)
			_front(w, "hale_gate", w.player.global_position, 28.0)
			await Cine.say(w, "hale_gate", "Get them off the road before His Grace is up.")
			# the line pours through
			Cine.shot(w, Vector3(-7.0, 2.4, 22.0), Vector3(0, 1.2, 34.0), 44.0)
			var into := [Vector3(-1.5, 0, 14.0), Vector3(1.5, 0, 12.0), Vector3(-0.5, 0, 10.0), Vector3(1.0, 0, 8.0)]
			var walkers := ["refugee_b", "refugee", "ref_1", "ref_2", "ref_4", "ref_5", "ref_7"]
			for i in walkers.size():
				Cine.path(w, walkers[i], [Vector3(-1.0 + (i % 3) * 1.0, 0, 27.0), into[i % into.size()] + Vector3(0, 0, i * 0.7)], 1.3 + (i % 3) * 0.15)
			await Cine.wait(w, 2.6)
			# the woman with the sleeping boy stops in front of you
			var ysaf = Cine.fig(w, "gate_ysa")
			if ysaf is Figure3D:
				(ysaf as Figure3D).stand()
			_tobin_up(w)
			Cine.walk(w, "gate_tobin", w.player.global_position + Vector3(-1.75, 0, -1.35), 1.15)
			await Cine.walk(w, "gate_ysa", w.player.global_position + Vector3(-0.9, 0, -1.3), 1.1)
			Cine.look(w, "gate_tobin", w.player.global_position)
			Cine.look(w, "gate_ysa", w.player.global_position)
			Cine.look(w, "player", Cine.body(w, "gate_ysa").global_position)
			_front(w, "gate_ysa", w.player.global_position, 30.0)
			await Cine.say(w, "gate_ysa", "What's your name?")
			# you tell her
			_ots(w, "gate_ysa", "player", 1.0, 30.0)
			var pf = Cine.fig(w, "player")
			if pf is Figure3D:
				(pf as Figure3D).talking = true
			await Cine.wait(w, 1.4)
			if pf is Figure3D:
				(pf as Figure3D).talking = false
			_front(w, "gate_ysa", w.player.global_position, 30.0)
			await Cine.say(w, "gate_ysa", "I'll teach it to the boy.")
			Cine.walk(w, "gate_ysa", Vector3(-1.0, 0, 12.0), 1.2)
			Cine.walk(w, "gate_tobin", Vector3(-1.8, 0, 12.3), 1.2)
		1:
			Game.set_flag("gate_choice", "children")
			Game.set_flag("gate", "children")
			Game.set_flag("gate_children")
			# he looks along the line, at the children asleep on the sacks
			Cine.look(w, "hale_gate", Cine.body(w, "refugee_c").global_position)
			Cine.shot(w, HALE_AT + Vector3(1.4, 1.7, 0.6), Vector3(-5.6, 0.4, 35.0), 34.0)
			await Cine.wait(w, 1.4)
			Cine.look(w, "hale_gate", w.player.global_position)
			_front(w, "hale_gate", w.player.global_position, 28.0)
			await Cine.say(w, "hale_gate", "Children, and one grown-up with each. That's my limit, and it's past the Hierarch's.")
			await v.open_gate(true, 2.4)
			# a third of the line goes through, the woman and her boy among them
			var ysaf = Cine.fig(w, "gate_ysa")
			if ysaf is Figure3D:
				(ysaf as Figure3D).stand()
			_tobin_up(w)
			for id in ["refugee_c", "ref_3", "ref_6"]:
				var f = Cine.fig(w, id)
				if f is Figure3D:
					(f as Figure3D).get_up(0.5)
				else:
					Cine.body(w, id).position.y = 0.0
			Cine.shot(w, Vector3(-7.0, 2.4, 22.0), Vector3(0, 1.2, 34.0), 44.0)
			Cine.path(w, "gate_ysa", [Vector3(-0.6, 0, 27.0), Vector3(-1.2, 0, 13.0)], 1.2)
			Cine.path(w, "gate_tobin", [Vector3(-1.4, 0, 27.3), Vector3(-2.0, 0, 13.4)], 1.2)
			Cine.path(w, "refugee_c", [Vector3(0.4, 0, 27.0), Vector3(-0.3, 0, 12.4)], 1.2)
			Cine.path(w, "ref_3", [Vector3(0.6, 0, 27.0), Vector3(0.8, 0, 11.5)], 1.3)
			Cine.path(w, "ref_2", [Vector3(1.2, 0, 27.0), Vector3(1.4, 0, 10.8)], 1.2)
			Cine.path(w, "ref_6", [Vector3(1.0, 0, 27.0), Vector3(1.8, 0, 12.0)], 1.25)
			await Cine.wait(w, 2.2)
			# the rest watch them go
			Cine.look(w, "refugee", Vector3(0, 0, 20))
			_front(w, "refugee", Vector3(0, 0, 20), 32.0)
			await Cine.say(w, "refugee", "That's my sister's girl. Go on, love. Go on.")
		_:
			Game.set_flag("gate_choice", "shut")
			Game.set_flag("gate", "shut")
			_front(w, "hale_gate", w.player.global_position, 28.0)
			await Cine.say(w, "hale_gate", "Don't thank me. Thank whatever chose you.")
			Cine.look(w, "hale_gate", Vector3(5.0, 0, 38.0))
			await Cine.wait(w, 0.8)
			Cine.look(w, "hale_gate", w.player.global_position)
			await Cine.say(w, "hale_gate", "I've my orders.")
			await v.open_gate(true, 2.0)
	# through the gate, into Solhaven
	Cine.shot(w, Vector3(3.0, 2.0, 18.0), Vector3(0, 1.3, 27.0), 42.0)
	Cine.walk(w, "bram", Vector3(0.9, 0, 21.0), 1.3)
	await Cine.walk(w, "player", Vector3(-0.7, 0, 21.4), 1.3)
	await Cine.fade(w, 1.0, 0.9)
	if String(Game.flag("gate_choice", "")) != "all":
		v.open_gate(false, 0.01)


# ============================================================== C2 · the wagon ===

static func _wagon(w: World) -> void:
	var v := _v(w)
	v.set_scene("day")
	v.wagon_to("wagon")
	v.light_wagon_lamp(false)
	if not Cine.overlay(w)._bars_on:
		await Cine.begin(w)
	Cine.overlay(w).black(true)
	var wg := SolSet.SPOTS.wagon as Vector3
	# the stable yard: Bram counts his last coins into a horse-trader's palm
	_extra(w, "horse_trader", "trader", wg + Vector3(-1.6, 0, 3.4), "Horse-trader")
	Cine.place(w, "bram", wg + Vector3(-2.4, 0, 2.8), wg + Vector3(-1.6, 0, 3.4))
	Cine.place(w, "player", wg + Vector3(-3.6, 0, 4.2), wg + Vector3(-1.6, 0, 3.4))
	Cine.look(w, "horse_trader", Cine.body(w, "bram").global_position)
	Music.play(TOWN, 2.0, true)
	Cine.shot(w, wg + Vector3(-7.0, 2.2, 7.0), wg + Vector3(0, 1.0, 0), 40.0)
	await Cine.fade(w, 0.0, 1.0)
	var bf = Cine.fig(w, "bram")
	if bf is Figure3D:
		(bf as Figure3D).pose("play_card", 0.4, 0.4)
	Cine.shot(w, wg + Vector3(-1.9, 1.5, 5.0), wg + Vector3(-2.0, 1.1, 3.1), 30.0)
	for i in 4:
		_sfx(w, "coin" if Sfx.has_file("coin") else "click", 1.0 + i * 0.05)
		await Cine.wait(w, 0.45)
	if bf is Figure3D:
		(bf as Figure3D).release(0.4)
	_front(w, "horse_trader", Cine.body(w, "bram").global_position, 32.0)
	await Cine.say(w, "horse_trader", "Wagon, lamp hook, one mule. Mule's called Turnip. He bites.")
	_ots(w, "horse_trader", "bram", 1.0, 30.0)
	await Cine.say(w, "bram", "Hard?")
	_front(w, "horse_trader", Cine.body(w, "bram").global_position, 32.0)
	await Cine.say(w, "horse_trader", "Not hard.")
	Cine.walk(w, "horse_trader", wg + Vector3(-8.0, 0, 10.0), 1.3)
	# Bram hangs a lamp on the hook and lights it
	await Cine.walk(w, "bram", wg + Vector3(1.4, 0, 2.6), 1.2)
	Cine.look(w, "bram", wg + Vector3(0.9, 2.2, 1.6))
	Cine.shot(w, wg + Vector3(2.8, 1.8, 4.6), wg + Vector3(0.9, 2.0, 1.7), 32.0)
	if bf is Figure3D:
		(bf as Figure3D).pose("lift", 0.45, 0.4)
	await Cine.wait(w, 0.9)
	v.light_wagon_lamp(true)
	_sfx(w, "ward_set", 1.4)
	await Cine.wait(w, 0.8)
	if bf is Figure3D:
		(bf as Figure3D).release(0.4)
	Cine.look(w, "bram", w.player.global_position)
	Cine.shot(w, wg + Vector3(-1.2, 1.7, 4.8), Cine.head(w, "bram"), 32.0)
	await Cine.say(w, "bram", "The Crooked Lantern.")
	_ots(w, "player", "bram", -1.0, 30.0)
	await Cine.say(w, "bram", "That's the last of my money. We sleep here, we eat here, and you sort your cards on the tailboard.")
	# Turnip bites your sleeve
	await Cine.walk(w, "player", wg + Vector3(0.9, 0, -3.6), 1.4)
	var mule: Vector3 = v.turnip.global_position
	Cine.look(w, "player", mule + Vector3(0, 1.2, 0))
	# from the side: you and the mule, nose to sleeve
	var mid := (mule + w.player.global_position) * 0.5
	Cine.shot(w, mid + Vector3(-3.6, 1.5, 1.2), mid + Vector3(0, 1.05, 0), 36.0)
	await Cine.wait(w, 0.4)
	v.turnip_bite()
	await _narrate(w, "Turnip bites your sleeve. Not hard.")
	_drop(w, "horse_trader")
	# why the Sun Court (Gary, 24 October: a claim on the Throne is only true
	# once a Sun Court has registered it; registered, anyone may challenge you
	# for your mark; and its writ must be shown at the Throne at the end)
	Cine.look(w, "bram", w.player.global_position)
	Cine.look(w, "player", Cine.body(w, "bram").global_position)
	_ots(w, "player", "bram", -1.0, 30.0)
	await Cine.say(w, "bram", "In the morning, the Sun Court.")
	# (3 December, the critic's 31, Gary's "apply all": registration has a
	# reason. An entered claimant can only be taken in a Circle, under a
	# Herald's eye; anyone unentered can be taken anywhere. It gives Chapter 1
	# its want, explains Bram taking the boy to a public book, and makes
	# Morne's last move follow: the price off the Unsworn, who's entered now,
	# and onto Holloway, who isn't. Aldric's writ gives the rules.)
	await Cine.say(w, "bram", "Hiding's done, Sprout. I saw to that at the gate. From here you're either hunted, or you're entered.")
	await Cine.say(w, "bram", "Entered, nobody can touch you but in a Circle, with a Herald watching. Hunted, anybody can, anywhere.")
	await Cine.say(w, "bram", "So we go up the hill, you show them your collar, and you let the Hierarch talk.")
	Game.set_flag("objective", "Register your mark at the Sun Court. (The gold building up the hill.)")
	w.hud.set_objective("Register your mark at the Sun Court. (The gold building up the hill.)")
	await Cine.fade(w, 1.0, 0.5)
	Cine.place(w, "player", wg + Vector3(-2.4, 0, 2.8), Vector3(0, 0, -10))
	_home(w, "wagon")
	await Cine.fade(w, 0.0, 0.7)
	await Cine.end(w, false)


# ======================================================= C3 · the thief ===

static func _thief(w: World) -> void:
	var v := _v(w)
	v.set_scene("day")
	await Cine.begin(w)
	if Game.flag("alley_duel_on"):
		await _alley(w, true)
		return
	# on the way to the Sun Court the crowd thickens
	var p := w.player.global_position
	var crowd := []
	var looks := ["courtier", "merchant", "refugee", "farmer", "child_b", "courtier", "trader", "elder", "courtier", "merchant"]
	for i in looks.size():
		var a := TAU * i / looks.size() + 0.4
		var at := _off_fountain(p + Vector3(cos(a) * (2.0 + (i % 3) * 0.9), 0, sin(a) * (2.2 + (i % 2) * 1.1) - 1.5))
		var id := "film_crowd_%d" % i
		_extra(w, id, looks[i], at, "", "courtier" if looks[i] == "courtier" else "")
		crowd.append(id)
	for i in crowd.size():
		var at: Vector3 = Cine.body(w, crowd[i]).global_position
		Cine.path(w, crowd[i], [_off_fountain(at + Vector3(sin(i * 1.7) * 3.0, 0, -4.0 + (i % 3) * 3.0))], 0.7 + (i % 4) * 0.1)
	Cine.place(w, "bram", _off_fountain(p + Vector3(1.2, 0, 0.8)), p + Vector3(0, 0, -6))
	Cine.look(w, "player", p + Vector3(0, 0, -6))
	Cine.shot(w, p + Vector3(-3.0, 2.6, 4.4), p + Vector3(0, 1.2, -1.0), 40.0)
	# a girl in a patched leather jacket bumps into you
	_extra(w, "film_wren", "wren", p + Vector3(-3.0, 0, -2.6), "Wren", "wren")
	Cine.look(w, "film_wren", p)
	await Cine.walk(w, "film_wren", p + Vector3(-0.35, 0, -0.45), 3.4, "run")
	w.shake(0.1)
	_sfx(w, "click", 0.7)
	_front(w, "film_wren", p, 30.0)
	await Cine.say(w, "film_wren", "Sorry. Busy day.", 1.6)
	Cine.walk(w, "film_wren", Vector3(8.0, 0, -3.0), 3.2, "run")
	Cine.shot(w, p + Vector3(-1.6, 1.7, 2.2), Cine.head(w, "player"), 32.0)
	await _narrate(w, "She's gone. A beat. Your pocket is empty.")
	Cine.look(w, "bram", Vector3(8.0, 0, -3.0))
	_ots(w, "player", "bram", -1.0, 30.0)
	await Cine.say(w, "bram", "Your pocket! Go! I'll come round!")
	for id in crowd:
		_drop(w, id)
	_drop(w, "film_wren")
	# the chase
	var ch := Chase.new()
	await ch.play(w)
	await _alley(w, false)


## The dead-end alley: the card burns Wren and flies home; the deal; the duel;
## and after it, the price on the card, the tag, and whether she comes.
static func _alley(w: World, resumed: bool) -> void:
	var v := _v(w)
	var end_at := SolSet.SPOTS.dead_end as Vector3
	var wren_at := end_at + Vector3(0, 0, -1.6)
	var me_at := end_at + Vector3(-0.3, 0, 3.2)
	var bram_at := end_at + Vector3(1.6, 0, 6.6)
	_extra(w, "film_wren", "wren", wren_at, "Wren", "wren")
	if resumed:
		Cine.place(w, "player", me_at, wren_at)
		Cine.place(w, "bram", bram_at, wren_at)
		Cine.look(w, "film_wren", me_at)
	else:
		Cine.place(w, "player", me_at, wren_at)
		Cine.place(w, "bram", Vector3(60.0, 0, 30.0))
		Cine.look(w, "film_wren", me_at)
		# Wren turns, grinning, and holds up the blank card
		var card := InnRooms.blank_card(null)
		card.name = "CardFlight"
		var wf = Cine.fig(w, "film_wren")
		if wf is Figure3D:
			(wf as Figure3D).hand_light(card)
			card.position = Vector3(0.0, 0.06, 0.04)
			(wf as Figure3D).pose("play_card", 0.42, 0.4)
		else:
			Cine.body(w, "film_wren").add_child(card)
			card.position = Vector3(0.3, 1.5, 0.2)
		_front(w, "film_wren", me_at, 30.0)
		await Cine.fade(w, 0.0, 0.5)
		await Cine.say(w, "film_wren", "Right. Let's see what all the fuss is —", 1.8)
		# the card flares white; she yelps and drops it, and it flies back into your hand
		(card.material_override as StandardMaterial3D).emission_energy_multiplier = 8.0
		w.flash(Color(0.92, 0.96, 1.0), 0.08, 0.6)
		_sfx(w, "ward_spring", 1.2)
		await Cine.wait(w, 0.3)
		var from := card.global_position
		if wf is Figure3D:
			(wf as Figure3D).hand_light(null)
			(wf as Figure3D).release(0.2)
		else:
			card.queue_free()
		var fly := InnRooms.blank_card(null)
		fly.name = "CardFlight"
		w.add_child(fly)
		fly.global_position = from
		(fly.material_override as StandardMaterial3D).emission_energy_multiplier = 4.0
		# (along the alley: it's too narrow to stand off to the side)
		Cine.shot(w, (from + me_at) * 0.5 + Vector3(1.5, 1.3, 2.8), (from + me_at) * 0.5 + Vector3(-0.2, 1.2, -0.6), 46.0)
		var tw := w.create_tween()
		tw.tween_property(fly, "global_position", me_at + Vector3(0.25, 1.05, -0.3), 0.7).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(fly, "rotation", Vector3(0, TAU * 2.0, 0), 0.7)
		await _narrate(w, "The card flares white. Wren yelps and drops it, and it flies back through the air into your hand.")
		fly.queue_free()
		var held := InnRooms.blank_card(null)
		var pf = Cine.fig(w, "player")
		if pf is Figure3D:
			(pf as Figure3D).hand_light(held)
			held.position = Vector3(0.0, 0.06, 0.04)
		# shaking her hand: a red welt across the palm
		_front(w, "film_wren", me_at, 30.0)
		await Cine.say(w, "film_wren", "Nobody said it bites.")
		if pf is Figure3D:
			(pf as Figure3D).hand_light(null)
		Cine.shot(w, me_at + Vector3(-1.4, 1.7, 1.6), Cine.head(w, "film_wren"), 32.0)
		var k := await Cine.choose(w, ["That's mine.", "Who sent you?"])
		_front(w, "film_wren", me_at, 30.0)
		if k == 0:
			await Cine.say(w, "film_wren", "So I see.")
		else:
			await Cine.say(w, "film_wren", "Nobody sends me. I go where the money is, and you're carrying more of it than I've ever seen.")
		await Cine.say(w, "film_wren", "Here's a deal. Beat me, and I'll tell you what you're worth, and how many people know it.")
		await Cine.say(w, "film_wren", "Lose, and you buy me dinner.")
		# Bram comes round the end of the alley, out of breath, and stops where he can see your cards
		Cine.place(w, "bram", end_at + Vector3(0.8, 0, 13.0), me_at)
		Cine.shot(w, me_at + Vector3(-2.0, 1.8, -2.6), end_at + Vector3(1.0, 1.2, 9.0), 36.0)
		await Cine.walk(w, "bram", bram_at, 2.6, "run")
		Cine.look(w, "bram", me_at)
		await Cine.wait(w, 1.0)
		await Cine.fade(w, 1.0, 0.5)
	await _duel(w, Callable(Duels, "wren_spec"), "alley_duel_on")
	Game.set_flag("beat_wren")
	await _alley_after(w, me_at, wren_at, bram_at)
	_clear(w)


static func _alley_after(w: World, me_at: Vector3, wren_at: Vector3, bram_at: Vector3) -> void:
	Cine.place(w, "player", me_at, wren_at)
	Cine.place(w, "bram", bram_at, me_at)
	Cine.place(w, "film_wren", wren_at, me_at)
	_front(w, "film_wren", me_at, 30.0)
	await Cine.fade(w, 0.0, 0.6)
	await Cine.say(w, "film_wren", "All right. All right. A deal's a deal.")
	await Cine.say(w, "film_wren", "Ten thousand crowns. Posted this morning in every black market from here to the Shards, for a blank Sigil and the hand that holds it.")
	await Cine.say(w, "film_wren", "Sealed with this.")
	# she flicks you a wax seal
	var seal := MeshInstance3D.new()
	seal.name = "Seal"
	var cm := CylinderMesh.new()
	cm.top_radius = 0.04
	cm.bottom_radius = 0.045
	cm.height = 0.012
	seal.mesh = cm
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.55, 0.08, 0.06)
	sm.roughness = 0.4
	seal.material_override = sm
	w.add_child(seal)
	seal.global_position = Cine.head(w, "film_wren") + Vector3(0, -0.4, 0)
	Cine.shot(w, (seal.global_position + me_at) * 0.5 + Vector3(1.3, 0.4, 2.2), (seal.global_position + me_at) * 0.5 + Vector3(-0.2, 1.0, -0.5), 40.0)
	var tw := w.create_tween()
	tw.tween_property(seal, "global_position", me_at + Vector3(0.25, 1.05, -0.25), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(seal, "rotation", Vector3(TAU * 3.0, 0, 0), 0.55)
	# (30 December, on Gary's yes, the critic's 17: on Corin's as well, if he read it)
	if bool(Game.flag("corin_sheet")):
		await _narrate(w, "She flicks you a wax seal: a coin crossed with a key. The same seal as on Tam's letter, and on Corin's.")
	else:
		await _narrate(w, "She flicks you a wax seal: a coin crossed with a key. The same seal as on Tam's letter.")
	seal.queue_free()
	_ots(w, "player", "bram", -1.0, 30.0)
	await Cine.say(w, "bram", "Ironvault.")
	_front(w, "film_wren", me_at, 30.0)
	await Cine.say(w, "film_wren", "Ironvault. And now everyone who can count to ten thousand is a hunter.")
	await Cine.say(w, "film_wren", "I've just told you, which my fence won't love.")
	await Cine.say(w, "film_wren", "He doesn't pay for failures. He collects on them.")
	# she tugs back her sleeve: a black-market marker on a cord, her name stamped in tin
	var wf = Cine.fig(w, "film_wren")
	if wf is Figure3D:
		(wf as Figure3D).pose("play_card", 0.3, 0.4)
	Cine.shot(w, wren_at + Vector3(1.0, 1.3, 1.4), wren_at + Vector3(0.2, 1.1, 0.3), 30.0)
	await Cine.wait(w, 1.4)
	if wf is Figure3D:
		(wf as Figure3D).release(0.4)
	_front(w, "film_wren", me_at, 30.0)
	await Cine.say(w, "film_wren", "So. You need someone who knows where hunters drink.")
	await Cine.say(w, "film_wren", "I need someone they're more interested in than me.")
	Cine.shot(w, me_at + Vector3(-1.4, 1.7, 1.6), Cine.head(w, "film_wren"), 32.0)
	var k := await Cine.choose(w, ["Prove you know these people.", "Why should we trust a thief?"])
	if k == 0:
		# she tosses you the tag: real tin, a real stamp, a Shardlands fence's mark
		# (3 December, the critic's 32: said, so "it" is something)
		Game.set_flag("wren_tag")
		Cine.shot(w, me_at + Vector3(0.9, 1.4, 1.0), me_at + Vector3(0.2, 1.1, -0.2), 30.0)
		await _narrate(w, "She tosses you a tin tag on a cord: her name, stamped, under a Shardlands fence's mark.")
		_front(w, "film_wren", me_at, 30.0)
		await Cine.say(w, "film_wren", "Keep it if you like. I've another.")
	else:
		_front(w, "film_wren", me_at, 30.0)
		await Cine.say(w, "film_wren", "You shouldn't. That's what makes me useful.")
		await Cine.say(w, "film_wren", "I know exactly how people like me think.")
	# she pulls on a pair of fingerless gloves
	if wf is Figure3D:
		(wf as Figure3D).pose("play_card", 0.55, 0.4)
	await Cine.wait(w, 1.0)
	if wf is Figure3D:
		(wf as Figure3D).release(0.3)
	await Cine.say(w, "film_wren", "I'm Wren.")
	Cine.look(w, "bram", w.player.global_position)
	_ots(w, "player", "bram", -1.0, 30.0)
	await Cine.say(w, "bram", "I don't like it.")
	await Cine.wait(w, 0.6)
	await Cine.say(w, "bram", "Your call, Sprout.")
	Cine.shot(w, me_at + Vector3(-1.4, 1.7, 1.6), Cine.head(w, "film_wren"), 32.0)
	var j := await Cine.choose(w, ["She comes with us.", "She doesn't."])
	_front(w, "film_wren", me_at, 30.0)
	if j == 0:
		Game.set_flag("wren_joined")
		await Cine.say(w, "film_wren", "Good. Board, and a tenth of whatever you win.")
		await Cine.say(w, "film_wren", "I'll keep the accounts.")
	else:
		Game.set_flag("wren_joined", false)
		Game.set_flag("wren_declined")
		await Cine.say(w, "film_wren", "Fair.")
		# she walks off up the alley without looking back
		Cine.shot(w, me_at + Vector3(-1.0, 1.6, 2.0), wren_at + Vector3(0, 1.0, 6.0), 38.0)
		await Cine.path(w, "film_wren", [wren_at + Vector3(1.6, 0, 3.0), wren_at + Vector3(1.6, 0, 14.0)], 1.5)
	await Cine.fade(w, 1.0, 0.8)
	_drop(w, "film_wren")
	# back to the square, by the market
	Cine.place(w, "player", Vector3(9.0, 0, 9.0), Vector3(0, 0, -10))
	Cine.place(w, "bram", Vector3(10.6, 0, -1.6))
	var obj := "Register your mark at the Sun Court. (The gold building up the hill.)"
	Game.set_flag("objective", obj)
	w.hud.set_objective(obj)
	_home(w, "thief")
	await Cine.fade(w, 0.0, 0.8)
	await Cine.end(w, false)


# ===================================================== C4 · the Sun Court ===

const COURTIERS := [
	Vector3(-3.4, 0, -6.0), Vector3(3.4, 0, -7.0), Vector3(-3.6, 0, -10.4), Vector3(3.5, 0, -11.6),
	Vector3(-3.3, 0, -15.0), Vector3(3.4, 0, -16.2), Vector3(-3.6, 0, -19.6), Vector3(3.3, 0, -20.8),
]


static func _court(w: World) -> void:
	var v := _v(w)
	await Cine.begin(w)
	await Cine.fade(w, 1.0, 0.6)
	v.set_scene("court")
	var c := SolSet.SPOTS.court as Vector3
	var throne := c + Vector3(0, 0.9, -30.0)
	# the Hierarch on his throne, Aldric at his side, the Herald by a pillar, Bram and Wren by the doors
	_extra(w, "hierarch", "hierarch", throne + Vector3(0, 0, 0.35), "Hierarch", "hierarch")
	var hf = Cine.fig(w, "hierarch")
	if hf is Figure3D:
		(hf as Figure3D).sit(0.62)
	Cine.look(w, "hierarch", c)
	_extra(w, "aldric_court", "aldric", throne + Vector3(1.9, 0, 0.9), "Aldric", "aldric")
	Cine.look(w, "aldric_court", c)
	var herald := PaleHerald.new()
	herald.name = "PaleHerald"
	herald.form = "shroud"   # (v7's Herald: grey burial cloth and chains, as at dawn in Ashford)
	w.add_child(herald)
	herald.global_position = c + Vector3(-6.4, 0, -21.0)
	herald.snap_dir(Vector3(1, 0, 0.4))
	Cine.call_by(w, "herald", "The Pale Herald")
	for i in COURTIERS.size():
		_extra(w, "courtier_%d" % i, "courtier", c + COURTIERS[i], "Courtier", "courtier")
		Cine.look(w, "courtier_%d" % i, c + Vector3(0, 0, COURTIERS[i].z))
	Cine.place(w, "bram", c + Vector3(1.9, 0, 0.0), c + Vector3(0, 0, -20))
	if Game.flag("wren_joined"):
		_extra(w, "film_wren", "wren", c + Vector3(-1.9, 0, 0.2), "Wren", "wren")
		Cine.look(w, "film_wren", c + Vector3(0, 0, -20))
	Cine.place(w, "player", c + Vector3(0, 0, -0.8), c + Vector3(0, 0, -30))
	Music.play(["sun_court", "solhaven_dawn"], 2.0, false)
	# a vast white hall under a sun-window; light in a single gold column on the throne
	Cine.shot(w, c + Vector3(0, 2.2, 1.2), throne + Vector3(0, 3.0, 0), 44.0)
	await Cine.fade(w, 0.0, 1.2)
	await Cine.drift(w, c + Vector3(0, 2.2, 1.2), c + Vector3(0, 3.6, -2.0), throne + Vector3(0, 3.0, 0), throne + Vector3(0, 6.0, 0), 3.0, 44.0)
	# the aisle; the courtiers whisper as you pass
	Cine.walk(w, "player", c + Vector3(0, 0, -8.5), 1.1)
	Cine.look(w, "courtier_2", c + Vector3(0, 0, -6))
	Cine.look(w, "courtier_3", c + Vector3(0, 0, -6))
	_front(w, "courtier_2", c + Vector3(0, 0, -7.0), 34.0)
	await Cine.say(w, "courtier_2", "That's the Unsworn? From one of the Shardland villages, I heard.")
	_front(w, "courtier_3", c + Vector3(0, 0, -8.0), 34.0, 1.5, -1.0)
	await Cine.say(w, "courtier_3", "They pray to whatever falls on them, out there.")
	await Cine.walk(w, "player", c + Vector3(0, 0, -24.5), 1.2)
	Cine.look(w, "player", throne)
	_front(w, "hierarch", w.player.global_position, 30.0, 1.9)
	await Cine.say(w, "hierarch", "The Goddess welcomes every pilgrim, child. Even the ones she didn't send for.")
	await Cine.say(w, "hierarch", "You'll present your mark, as the law requires.")
	var mark := _raise_mark(w)
	Cine.shot(w, w.player.global_position + Vector3(1.6, 1.5, 1.4), w.player.global_position + Vector3(0.1, 1.45, -0.3), 30.0)
	await _narrate(w, "You pull your collar aside; the mark glows white.")
	_lower_mark(w)
	if is_instance_valid(mark):
		mark.queue_free()
	_front(w, "hierarch", w.player.global_position, 30.0, 1.9)
	await Cine.say(w, "hierarch", "Thank you. And you'll give that card into the Goddess's keeping, as any loyal subject of the Throne would.")
	await Cine.say(w, "hierarch", "A blank Sigil in a farmhand's pocket is a danger to us all.")
	# the Herald
	herald.turn_hood(w.player.global_position + Vector3(0, 1.4, 0))
	Cine.shot(w, herald.global_position + Vector3(4.4, 2.0, -1.2), herald.hood_pos() - Vector3(0, 0.6, 0), 40.0)
	await _voice(w, "herald_14", "herald", ["The Covenant forbids it."])
	Cine.shot(w, c + Vector3(3.0, 2.8, -14.0), throne + Vector3(0, 1.6, 0), 40.0)
	await _narrate(w, "The hall goes silent.")
	_front(w, "hierarch", w.player.global_position, 30.0, 1.9)
	await Cine.say(w, "hierarch", "Of course. I only meant to offer.")
	# Aldric steps forward
	await Cine.walk(w, "aldric_court", throne + Vector3(1.2, 0, 1.4), 1.0)
	Cine.look(w, "aldric_court", throne)
	# (seen from the aisle side: the throne's back is behind him)
	_front(w, "aldric_court", w.player.global_position, 30.0)
	await Cine.say(w, "aldric_court", "Then let the Unsworn be tested, honestly. No challenger enters the Turning without the Sun Court's Trial.")
	await Cine.say(w, "aldric_court", "I'll give it myself, before the whole city. Your Grace?")
	_front(w, "hierarch", (Cine.body(w, "aldric_court").global_position + w.player.global_position) * 0.5, 30.0, 1.9)
	await Cine.wait(w, 1.0)
	await Cine.say(w, "hierarch", "As you wish, Ser Aldric. After the Trial of Light, as every pilgrim must.")
	await Cine.say(w, "hierarch", "If they pass it, the Court will enter their name.")
	await _solmaris(w, throne)
	# the steps outside: Aldric catches you up, away from the courtiers
	await Cine.fade(w, 1.0, 0.8)
	_clear(w)
	v.set_scene("day")
	var steps := SolSet.SPOTS.temple_door as Vector3
	Cine.place(w, "player", steps + Vector3(-0.4, 0, 2.0), steps + Vector3(0, 0, 8))
	_extra(w, "aldric_court", "aldric", steps + Vector3(-1.6, 0, 0.2), "Aldric", "aldric")
	Cine.place(w, "bram", Vector3(10.6, 0, -1.6))
	Music.play(TOWN, 2.0, true)
	Cine.shot(w, steps + Vector3(3.2, 1.6, 5.4), steps + Vector3(-0.6, 1.3, 1.4), 34.0)
	await Cine.fade(w, 0.0, 0.8)
	await Cine.walk(w, "aldric_court", steps + Vector3(-1.2, 0, 2.6), 1.6)
	Cine.look(w, "aldric_court", w.player.global_position)
	Cine.look(w, "player", Cine.body(w, "aldric_court").global_position)
	_front(w, "aldric_court", w.player.global_position, 30.0)
	await Cine.say(w, "aldric_court", "The Goddess spoke to you. I saw your eyes change.")
	await Cine.say(w, "aldric_court", "She hasn't spoken to me in a month.")
	Cine.shot(w, steps + Vector3(2.4, 1.7, 6.0), steps + Vector3(-2.0, 1.2, 4.0), 38.0)
	Cine.path(w, "aldric_court", [steps + Vector3(-4.0, 0, 4.4), Vector3(-12.0, 0, -6.0)], 1.5)
	await _narrate(w, "He walks away before you can answer.")
	await Cine.fade(w, 1.0, 0.5)
	_home(w, "court")
	await Cine.fade(w, 0.0, 0.7)
	await Cine.end(w, false)


## The sun-window blazes white and sound stops: the court turns to statues of
## light, and only you can move. Above the throne, Solmaris leans down out of
## the glare, quiet, the way you'd speak at a sickbed.
static func _solmaris(w: World, throne: Vector3) -> void:
	var v := _v(w)
	var still := ["hierarch", "aldric_court", "bram", "film_wren"]
	for i in COURTIERS.size():
		still.append("courtier_%d" % i)
	Music.stop(0.3)
	Music.stinger("the_marking")
	w.flash(Color(1.0, 0.98, 0.9), 0.35, 1.2)
	await Cine.wait(w, 0.3)
	for id in still:
		_statue(w, id, true)
	var herald := w.get_node_or_null("PaleHerald")
	if herald != null:
		herald.process_mode = Node.PROCESS_MODE_DISABLED
	v.court_blaze(1.0, 1.0)
	Cine.shot(w, w.player.global_position + Vector3(1.4, 1.2, 2.6), w.player.global_position + Vector3(0, 1.5, -2.0), 38.0)
	Cine.look(w, "player", throne + Vector3(-3, 0, 2))
	await Cine.wait(w, 1.2)
	Cine.look(w, "player", throne + Vector3(3, 0, 2))
	await Cine.wait(w, 1.0)
	# something vast leans down out of the glare
	Cine.look(w, "player", throne)
	var pf = Cine.fig(w, "player")
	if pf is Figure3D:
		(pf as Figure3D).pose("look_up", 0.6, 0.8)
	var face: Vector3 = v.solmaris_face()
	Cine.shot(w, w.player.global_position + Vector3(-0.8, 0.9, 2.6), face + Vector3(0, -3.0, 0), 52.0)
	await Cine.wait(w, 1.6)
	# you, small, under her: she bends to you out of the light
	var under: Vector3 = w.player.global_position + Vector3(1.4, 0.6, 3.0)
	Cine.shot(w, under, face + Vector3(0, -2.6, 0), 50.0)
	await _voice(w, "solmaris_01", "solmaris", ["Don't be frightened. Nobody else can hear us."])
	await _voice(w, "solmaris_02", "solmaris", ["I watched your village burn. Nobody there was praying to me, and I can't answer a prayer nobody says."])
	Cine.shot(w, throne + Vector3(5.0, 2.4, 7.5), face + Vector3(0, -3.0, 0), 48.0)
	await _voice(w, "solmaris_03", "solmaris", ["And what I want from you, I can't take.", "The Covenant lets me ask. Nothing more."])
	Cine.shot(w, under, face + Vector3(0, -2.6, 0), 48.0)
	await _voice(w, "solmaris_04", "solmaris", ["So I will offer. Give me that card, freely, and Ashford will stand again by the next new moon.", "Every roof. Every note paid.", "The mill turning."])
	await _voice(w, "solmaris_05", "solmaris", ["I can't give you back the miller. Morrowen keeps what she keeps.", "Everything else, I can."])
	if pf is Figure3D:
		(pf as Figure3D).release(0.6)
	Cine.shot(w, w.player.global_position + Vector3(-1.6, 1.6, 3.0), face + Vector3(0, -4.0, 0), 46.0)
	var k := await Cine.choose(w, ["No. Tam didn't die so I could sell it.", "Not yet.", "Tell me what it is first."])
	Cine.shot(w, throne + Vector3(-3.0, 2.0, 7.0), face + Vector3(0, -2.0, 0), 44.0)
	match k:
		0:
			Game.set_flag("solmaris_favour", "refused")
			await _voice(w, "solmaris_06", "solmaris", ["Nobody says yes the first time."])
		1:
			Game.set_flag("solmaris_favour", "not_yet")
			await _voice(w, "solmaris_07", "solmaris", ["Then keep my offer. It doesn't spoil."])
		_:
			Game.set_flag("solmaris_favour", "curious")
			await _voice(w, "solmaris_08", "solmaris", ["Something I have spent two thousand years making sure nobody found.", "And then it found you."])
	Cine.shot(w, under, face + Vector3(0, -2.6, 0), 48.0)
	await _voice(w, "solmaris_09", "solmaris", ["I'll ask again, when you've seen what that card costs the people around you."])
	# the light folds away and time comes back
	await v.court_blaze(0.0, 1.0)
	for id in still:
		_statue(w, id, false)
	if herald != null:
		herald.process_mode = Node.PROCESS_MODE_INHERIT
	Cine.shot(w, w.player.global_position + Vector3(-2.0, 2.0, 4.0), throne + Vector3(0, 2.0, 0), 42.0)
	await _narrate(w, "The light folds away and time comes back. Nobody else seems to have seen a thing.")
	var obj := "Pass the Trial of Light in the Sun Temple."
	Game.set_flag("objective", obj)
	w.hud.set_objective(obj)


# ================================================ C5 · the Trial of Light ===

static func _trial(w: World) -> void:
	var v := _v(w)
	await Cine.begin(w)
	await Cine.fade(w, 1.0, 0.6)
	v.set_scene("mirrors")
	var m := SolSet.SPOTS.mirrors as Vector3
	var liora_at := m + Vector3(5.6, 0, -6.4)
	var me_at := m + Vector3(0, 0, 9.0)
	_extra(w, "liora_hall", "acolyte", liora_at, "Liora", "liora")
	Cine.place(w, "player", me_at, m)
	Music.play(["mirrors", "solhaven_dawn"], 2.0, false)
	if not Game.flag("trial_duel_on"):
		# a young acolyte in white, with a gold circlet, lighting the last of the candles
		var taper := MeshInstance3D.new()
		var tm := CylinderMesh.new()
		tm.top_radius = 0.008
		tm.bottom_radius = 0.008
		tm.height = 0.4
		taper.mesh = tm
		taper.material_override = LevelKit.mat("lamp_glow")
		var lf = Cine.fig(w, "liora_hall")
		if lf is Figure3D:
			(lf as Figure3D).hand_light(taper)
			taper.position = Vector3(0, 0.1, 0.05)
			(lf as Figure3D).pose("play_card", 0.4, 0.4)
		Cine.look(w, "liora_hall", m + Vector3(8.5, 0, -6.0))
		Cine.shot(w, me_at + Vector3(0, 2.2, 2.0), m + Vector3(0, 2.0, -4.0), 46.0)
		await Cine.fade(w, 0.0, 1.2)
		await Cine.drift(w, me_at + Vector3(0, 2.2, 2.0), me_at + Vector3(2.0, 2.4, -2.0), m + Vector3(0, 2.0, -4.0), liora_at + Vector3(0, 1.4, 0), 3.0, 44.0)
		await Cine.walk(w, "player", m + Vector3(1.0, 0, -1.6), 1.2)
		if lf is Figure3D:
			(lf as Figure3D).hand_light(null)
			(lf as Figure3D).release(0.4)
		# she keeps looking at the mirrors instead of at you
		Cine.look(w, "liora_hall", w.player.global_position)
		Cine.look(w, "player", liora_at)
		_front(w, "liora_hall", w.player.global_position, 30.0)
		await Cine.say(w, "liora_hall", "You're the Unsworn. I'm Liora.")
		Cine.look(w, "liora_hall", m + Vector3(-8.0, 0, -6.0))
		await Cine.say(w, "liora_hall", "I keep the Trial.")
		await Cine.say(w, "liora_hall", "I've kept it two years and never been nervous. I don't know why I am now.")
		Cine.look(w, "liora_hall", w.player.global_position)
		_front(w, "liora_hall", w.player.global_position, 30.0)
		await Cine.say(w, "liora_hall", "The mirrors set the board, and you must win within three turns.")
		Cine.shot(w, m + Vector3(-3.0, 2.6, 4.0), m + Vector3(6.0, 3.0, -7.0), 44.0)
		await Cine.say(w, "liora_hall", "If you get it wrong, they begin again. They're patient.")
		_front(w, "liora_hall", w.player.global_position, 30.0)
		await Cine.say(w, "liora_hall", "Your deck carries a Summon: a Demigod asleep in one card.")
		await Cine.say(w, "liora_hall", "The mirrors have put it in your hand. It costs everything you have.")
		var obj := "Win within three turns. (A fixed board and hand, built around your deck's Summon. A mistake resets the board.)"
		Game.set_flag("objective", obj)
		w.hud.set_objective(obj)
		Cine.shot(w, m + Vector3(0, 7.0, 6.0), m, 50.0)
		await Cine.caption(w, "The Trial of Light", obj, 3.2)
		await Cine.fade(w, 1.0, 0.5)
	await _duel(w, Callable(Duels, "trial_spec"), "trial_duel_on")
	Game.set_flag("trial_light_passed")
	# passed: every mirror still bright with what it showed
	Cine.place(w, "player", m + Vector3(1.0, 0, -1.6), liora_at)
	Cine.look(w, "liora_hall", w.player.global_position)
	v.mirrors_show(0.6, Color(1.0, 0.95, 0.8), 0.01)
	_front(w, "liora_hall", w.player.global_position, 30.0)
	await Cine.fade(w, 0.0, 0.8)
	v.mirrors_show(0.0, Color(1.0, 0.95, 0.8), 2.5)
	await Cine.say(w, "liora_hall", "You've passed. You may challenge the Sun's Champion.")
	# she gives you the Revival Candle
	var candle := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.03
	cm.bottom_radius = 0.035
	cm.height = 0.22
	candle.mesh = cm
	candle.material_override = LevelKit.mat("cloth_white")
	var lf2 = Cine.fig(w, "liora_hall")
	if lf2 is Figure3D:
		(lf2 as Figure3D).hand_light(candle)
		candle.position = Vector3(0, 0.08, 0.05)
		(lf2 as Figure3D).pose("play_card", 0.45, 0.4)
	Cine.two_shot(w, "player", "liora_hall", 3.4, 1.4, 1.0, 34.0)
	await Cine.say(w, "liora_hall", "Every pilgrim who passes is given one. It has carried more than one Totem back from the dark.")
	if lf2 is Figure3D:
		(lf2 as Figure3D).hand_light(null)
		(lf2 as Figure3D).release(0.4)
	w.hud.toast("Got: The Revival Candle")
	_front(w, "liora_hall", w.player.global_position, 30.0)
	await Cine.say(w, "liora_hall", "Can I tell you something? I'm not meant to.")
	await Cine.say(w, "liora_hall", "The mirrors showed you twice.")
	await _twice(w, m)
	_front(w, "liora_hall", w.player.global_position, 30.0)
	await Cine.say(w, "liora_hall", "They've never done that. Not in any book I've read, and I've read all of them.")
	Cine.shot(w, w.player.global_position + Vector3(-1.4, 1.7, 1.8), Cine.head(w, "liora_hall"), 32.0)
	var k := await Cine.choose(w, ["What does it mean?", "Don't tell anyone."])
	_front(w, "liora_hall", w.player.global_position, 30.0)
	if k == 0:
		await Cine.say(w, "liora_hall", "I don't know.")
		await Cine.wait(w, 0.7)
		await Cine.say(w, "liora_hall", "I don't want to.")
	else:
		await Cine.say(w, "liora_hall", "Nobody listens to acolytes. Tonight I'm glad of it.")
	var obj2 := "Climb the Sunspire and face Ser Aldric."
	Game.set_flag("objective", obj2)
	w.hud.set_objective(obj2)
	await Cine.fade(w, 1.0, 0.8)
	_clear(w)
	v.set_scene("day")
	var steps := SolSet.SPOTS.temple_door as Vector3
	Cine.place(w, "player", steps + Vector3(0, 0, 2.2), Vector3(0, 0, 10))
	Music.play(TOWN, 2.0, true)
	_home(w, "trial")
	await Cine.fade(w, 0.0, 0.8)
	await Cine.end(w, false)


## "Once as you are. And once all in white." Two mirrors, and the player in
## each: as they are, and all in white.
static func _twice(w: World, m: Vector3) -> void:
	var v := _v(w)
	var frames: Array = v.mirror_frames
	if frames.size() < 2:
		await Cine.say(w, "liora_hall", "Once as you are. And once all in white.")
		return
	var a: Node3D = frames[0]
	var b: Node3D = frames[1]
	var made := []
	for k in 2:
		var fr: Node3D = a if k == 0 else b
		var ghost := Figure3D.make("player", "player")
		var holder := Node3D.new()
		holder.name = "Reflection%d" % k
		w.add_child(holder)
		holder.add_child(ghost)
		holder.global_position = fr.global_position - fr.global_transform.basis.z * 0.5
		if ghost is Figure3D:
			(ghost as Figure3D).snap_face(fr.global_transform.basis.z)
		made.append(holder)
		if k == 1:
			_statue_node(ghost)
	var mid := (a.global_position + b.global_position) * 0.5
	Cine.shot(w, mid + (m - mid).normalized() * 5.0 + Vector3(0, 1.8, 0), mid + Vector3(0, 1.6, 0), 40.0)
	await Cine.say(w, "liora_hall", "Once as you are. And once all in white.")
	await Cine.wait(w, 0.8)
	for h in made:
		(h as Node3D).queue_free()


static func _statue_node(f) -> void:
	if f is Figure3D:
		for mi: MeshInstance3D in (f as Figure3D).find_children("*", "MeshInstance3D", true, false):
			mi.material_overlay = _light_stone()
	elif f is PaperDoll:
		(f as PaperDoll)._sprite.modulate = Color(2.4, 2.3, 2.0)


# ===================================================== C6 · the Sunspire ===

static func _spire(w: World) -> void:
	var v := _v(w)
	await Cine.begin(w)
	await Cine.fade(w, 1.0, 0.6)
	var top := (SolSet.SPOTS.spire as Vector3) + Vector3(0, SolSet.ROOF_Y + 0.5, 0)
	var me_at := top + Vector3(0, 0, 2.6)
	var ald_at := top + Vector3(0, 0, -2.6)
	_roof_people(w, top)
	if not Game.flag("spire_duel_on"):
		await _climb(w)
		v.set_scene("day")
		Cine.place(w, "player", top + Vector3(11.0, 0, 0.6), top)
		Cine.place(w, "bram", top + Vector3(11.4, 0, 2.0), top)
		Music.play(["arena_solhaven", "solhaven_dawn"], 2.0, true)
		# the roof: the great circle under the colossal mirror, the stands packed
		Cine.shot(w, top + Vector3(16.0, 7.0, 16.0), top + Vector3(0, 4.0, 0), 50.0)
		await Cine.fade(w, 0.0, 1.0)
		await Cine.drift(w, top + Vector3(16.0, 7.0, 16.0), top + Vector3(10.0, 12.0, 20.0), top + Vector3(0, 4.0, 0), top + Vector3(0, 9.0, 6.0), 3.0, 52.0)
		Cine.walk(w, "player", me_at, 1.3)
		Cine.walk(w, "bram", top + Vector3(5.8, 0, 3.6), 1.2)
		_crowd_cheer(w, true)
		Cine.shot(w, top + Vector3(-3.0, 6.5, 6.0), top + Vector3(3.0, 3.0, -7.0), 52.0)
		await Cine.say(w, "crowd", "ALDRIC! ALDRIC! ALDRIC!")
		# Ser Aldric walks into the circle and salutes the crowd, then you
		Cine.place(w, "aldric_roof", top + Vector3(-11.0, 0, -0.4), top)
		Cine.shot(w, top + Vector3(2.0, 1.8, 6.0), top + Vector3(-4.0, 1.6, -2.0), 40.0)
		await Cine.walk(w, "aldric_roof", ald_at, 1.4)
		Cine.look(w, "aldric_roof", top + Vector3(0, 0, -10))
		var af = Cine.fig(w, "aldric_roof")
		if af is Figure3D:
			await (af as Figure3D).act("wave")
		Cine.look(w, "aldric_roof", me_at)
		if af is Figure3D:
			await (af as Figure3D).act("wave")
		_crowd_cheer(w, false)
		Cine.look(w, "player", ald_at)
		_front(w, "aldric_roof", me_at, 30.0)
		await Cine.say(w, "aldric_roof", "They say the sky fell on your village, and men with torches came after it.")
		await Cine.say(w, "aldric_roof", "I'm sorry. Nobody in this city will say so to you, so I will.")
		await Cine.say(w, "aldric_roof", "Whatever you are, I'll fight you fairly. It's the only promise anyone can make in this circle.")
		Cine.shot(w, me_at + Vector3(-1.4, 1.7, 1.8), Cine.head(w, "aldric_roof"), 32.0)
		var k := await Cine.choose(w, ["And I'll fight you the same.", "Your goddess made me an offer."])
		_front(w, "aldric_roof", me_at, 30.0)
		if k == 0:
			await Cine.say(w, "aldric_roof", "Then she'll judge us both.")
		else:
			# very still
			await Cine.wait(w, 1.0)
			await Cine.say(w, "aldric_roof", "Then she's speaking to someone.")
			await Cine.wait(w, 0.7)
			await Cine.say(w, "aldric_roof", "I'm glad.")
		var herald := w.get_node_or_null("PaleHerald") as PaleHerald
		if herald != null:
			_herald_shot(w, herald, top)
		await _voice(w, "herald_15", "herald", ["The Sun Court's Trial, by the Covenant. If the Unsworn wins, they may challenge for any Seat in Veyl until the Turning closes.", "Begin."])
		await Cine.fade(w, 1.0, 0.5)
	else:
		v.set_scene("day")
	var spec_holder := [{}]
	var make_spec := func() -> Dictionary:
		spec_holder[0] = Duels.aldric_spec()
		return spec_holder[0]
	await _duel(w, make_spec, "spire_duel_on")
	Game.set_flag("beat_aldric")
	if String(Game.flag("gate_choice", "")) == "all":
		Game.set_flag("hale_stripped")   # the Hierarch's orders, for opening the gate
	await _spire_after(w, top, me_at, ald_at, bool((spec_holder[0] as Dictionary).get("_mirror_swung", false)))
	# back down in the square, the afternoon of the Trial
	await Cine.fade(w, 1.0, 0.8)
	_clear(w)
	var d := SolSet.SPOTS.spire_door as Vector3
	Cine.place(w, "player", d + Vector3(2.4, 0, 0), Vector3(0, 0, -2))
	Game.set_flag("objective", "")
	w.hud.set_objective("")
	Music.play(TOWN, 2.0, true)
	_home(w, "spire")
	await Cine.fade(w, 0.0, 0.8)
	await Cine.end(w, false)


## The climb up the Sunspire's spiral stair, crowd noise growing.
static func _climb(w: World) -> void:
	var v := _v(w)
	v.set_scene("day")
	var s := SolSet.SPOTS.spire as Vector3
	var door := SolSet.SPOTS.spire_door as Vector3
	Cine.place(w, "player", door + Vector3(1.6, 0, 0.4), door)
	Cine.place(w, "bram", door + Vector3(2.4, 0, 1.2), door)
	Cine.shot(w, door + Vector3(7.0, 2.0, 3.0), door + Vector3(-1.0, 2.4, 0), 40.0)
	await Cine.fade(w, 0.0, 0.8)
	Cine.walk(w, "bram", door + Vector3(-0.8, 0, 0.6), 1.3)
	await Cine.walk(w, "player", door + Vector3(-0.95, 0, -0.2), 1.3)
	await Cine.fade(w, 1.0, 0.6)
	# up and round, the windows going by, the noise growing
	var stair := _stair(w)
	var steps := 3
	for i in steps:
		var a := TAU * i / 5.0 + 0.6
		var y := 6.0 + i * 11.0
		# (28 December: on the stairs, and climbing them. They stood stock still
		# through the climb, one time in the middle of a step and the others off the
		# stair altogether, three metres up the shaft)
		y = _stair_y(a, y)
		var at := _on_stair(s, a, y)
		_climbing(w, "player", s, a, y)
		_climbing(w, "bram", s, a - 0.42, _stair_y(a - 0.42, y - 0.42 * STAIR_RISE))
		var cam := s + Vector3(cos(a + 0.9) * 1.6, y + 1.6, sin(a + 0.9) * 1.6)
		Cine.shot(w, cam, at + Vector3(0, 1.2, 0), 54.0)
		await Cine.fade(w, 0.0, 0.4)
		_sfx(w, "crowd_roar" if Sfx.has_file("crowd_roar") else "duel_start", 0.6 + i * 0.15)
		await Cine.wait(w, 1.4)
		await Cine.fade(w, 1.0, 0.4)
	for who in ["player", "bram"]:
		_climbed(Cine.body(w, who))
		var f = Cine.fig(w, who)
		if f != null:
			f.walking = false
	stair.queue_free()


## The stair's own way up: a step every fifteen degrees, 0.3 m up from the last
## (_stair); the top of the step at an angle nearest a height, and a place on it.
const STAIR_RISE := 0.3 * 24.0 / TAU
const STAIR_R := 3.4

static func _stair_y(a: float, near: float) -> float:
	var base := 1.1 + a * STAIR_RISE
	return base + roundf((near - base) / 7.2) * 7.2


static func _on_stair(s: Vector3, a: float, y: float) -> Vector3:
	return s + Vector3(cos(a) * STAIR_R, y, sin(a) * STAIR_R)


## Up a bit of it, from angle `a` at height `y`, for as long as a window takes to go by.
static func _climbing(w: World, who: String, s: Vector3, a: float, y: float) -> void:
	var b := Cine.body(w, who)
	var f = Cine.fig(w, who)
	if b == null:
		return
	_climbed(b)
	Cine.place(w, who, _on_stair(s, a, y), _on_stair(s, a + 0.3, y))
	if f is Figure3D:
		(f as Figure3D).gait = "walk"
		(f as Figure3D).pace = 1.0
	if f != null:
		f.walking = true
	var tw := w.create_tween()
	b.set_meta("climb", tw)
	tw.tween_method(func(u: float) -> void:
		if is_instance_valid(b):
			var d := a + u * 0.65
			b.global_position = _on_stair(s, d, y + u * 0.65 * STAIR_RISE)
			if f != null:
				f.look_toward(_on_stair(s, d + 0.3, y), w.cam), 0.0, 1.0, 2.2)
	tw.tween_callback(func() -> void:
		if is_instance_valid(b) and f != null:
			f.walking = false)


static func _climbed(b: Node3D) -> void:
	if b != null and b.has_meta("climb"):
		var tw = b.get_meta("climb")
		if tw is Tween and (tw as Tween).is_valid():
			(tw as Tween).kill()
		b.remove_meta("climb")


## The inside of the tower, for the climb: a dim shaft with a stair winding up
## its wall and the windows letting in bars of sun.
static func _stair(w: World) -> Node3D:
	var s := SolSet.SPOTS.spire as Vector3
	var n := Node3D.new()
	n.name = "SpireStair"
	w.add_child(n)
	var wall := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 4.4
	cm.bottom_radius = 4.4
	cm.height = 40.0
	cm.radial_segments = 32
	cm.flip_faces = true
	wall.mesh = cm
	wall.material_override = LevelKit.mat("marble")
	wall.position = s + Vector3(0, 20.0, 0)
	n.add_child(wall)
	for i in 120:
		var a := TAU * i / 24.0
		var y := 1.0 + i * 0.3
		var st := LevelKit.box(n, s + Vector3(cos(a) * 3.4, y, sin(a) * 3.4), Vector3(1.8, 0.2, 0.7), "sandstone", false)
		st.rotation.y = -a
	for i in 8:
		var a := TAU * i / 3.0 + 0.3
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.85, 0.6)
		l.light_energy = 2.0
		l.omni_range = 6.0
		n.add_child(l)
		l.global_position = s + Vector3(cos(a) * 3.8, 4.0 + i * 4.6, sin(a) * 3.8)
	return n


## The Sunspire's crowd: the people of Solhaven packed in the stands, the
## Hierarch in his shaded box, the Herald at the circle's edge, Pip on
## someone's shoulders, and, if the gate was opened, the refugees in the cheap
## seats at the very top.
static func _roof_people(w: World, top: Vector3) -> void:
	var v := _v(w)
	var spots: Array = v.roof_crowd_spots
	var looks := ["courtier", "merchant", "farmer", "courtier", "child_b", "elder", "trader", "courtier", "guard", "merchant"]
	for i in spots.size():
		var id := "film_crowd_%d" % i
		var look: String = looks[i % looks.size()]
		_extra(w, id, look, spots[i], "", "courtier" if look == "courtier" else ("sun_guard" if look == "guard" else ""))
		Cine.look(w, id, top)
	Cine.call_by(w, "crowd", "Crowd")
	var cheap: Array = v.cheap_seat_spots
	var opened := String(Game.flag("gate_choice", "")) == "all"
	var kids := String(Game.flag("gate_choice", "")) == "children"
	for i in cheap.size():
		var id := "cheap_%d" % i
		var look: String = "refugee" if opened else ("child_c" if kids and i % 4 == 0 else ["courtier", "merchant", "farmer"][i % 3])
		if kids and i % 4 != 0 and not opened:
			look = ["courtier", "merchant", "farmer"][i % 3]
		var model := ""
		if opened:
			model = ["ysa", "refugee_b", "refugee", "refugee_c"][i % 4]
		_extra(w, id, look, cheap[i], "", model)
		Cine.look(w, id, top)
	# the Hierarch in his shaded box, the Herald at the circle's edge
	_extra(w, "hierarch", "hierarch", top + Vector3(0, 1.2, -10.4), "Hierarch", "hierarch")
	var hf = Cine.fig(w, "hierarch")
	if hf is Figure3D:
		(hf as Figure3D).sit(0.5)
	Cine.look(w, "hierarch", top)
	var herald := PaleHerald.new()
	herald.name = "PaleHerald"
	herald.form = "shroud"   # (v7's Herald: grey burial cloth and chains, as at dawn in Ashford)
	w.add_child(herald)
	herald.global_position = top + Vector3(-5.4, 0, 4.4)
	herald.snap_dir(top - herald.global_position)
	Cine.call_by(w, "herald", "The Pale Herald")
	# Pip, on someone's shoulders
	var pip_at: Vector3 = spots[3] if spots.size() > 3 else top + Vector3(7, 1, 0)
	_extra(w, "pip_roof", "child", pip_at + Vector3(0, 0.95, 0), "Pip", "pip")
	Cine.look(w, "pip_roof", top)
	_extra(w, "aldric_roof", "aldric", top + Vector3(-11.0, 0, -0.4), "Aldric", "aldric")


## The Herald at the Circle's edge, seen from inside the Circle (the stands
## behind it, nobody between).
static func _herald_shot(w: World, herald: PaleHerald, top: Vector3) -> void:
	var at := herald.global_position
	var into := (top - at) * Vector3(1, 0, 1)
	var cam := at + into.normalized() * 4.2 + into.normalized().cross(Vector3.UP) * 0.8 + Vector3(0, 2.7, 0)
	Cine.shot(w, cam, herald.hood_pos() - Vector3(0, 0.5, 0), 40.0)


static func _crowd_cheer(w: World, on: bool) -> void:
	var ex: Dictionary = w.get_meta("extras", {}) if w.has_meta("extras") else {}
	for id in ex.keys():
		if not (String(id).begins_with("film_crowd_") or String(id).begins_with("cheap_")):
			continue
		var f = ex[id].get("doll")
		if f is Figure3D:
			if on:
				(f as Figure3D).hold("cheer")
			else:
				(f as Figure3D).release(0.4)
		elif on:
			Cine.hop(w, String(id), 0.12)


static func _spire_after(w: World, top: Vector3, me_at: Vector3, ald_at: Vector3, swung: bool) -> void:
	var v := _v(w)
	Cine.place(w, "player", me_at, ald_at)
	Cine.place(w, "aldric_roof", ald_at, me_at)
	Cine.place(w, "bram", top + Vector3(5.8, 0, 3.6), me_at)
	if swung:
		v.swing_mirror(1.0, 0.01)
	Music.stop(0.4)
	# Aldric's last Totem falls, and the light it sheds pours into your hand.
	# Silence across the stands. Nobody moves.
	Cine.shot(w, me_at + Vector3(1.6, 1.4, 1.6), me_at + Vector3(0, 1.2, -0.6), 34.0)
	await Cine.fade(w, 0.0, 0.8)
	var light := _light_into_hand(w, ald_at + Vector3(0, 1.0, 0), me_at)
	await Cine.wait(w, 2.0)
	Cine.shot(w, top + Vector3(9.0, 4.0, 9.0), top + Vector3(0, 1.4, -3.0), 48.0)
	await Cine.wait(w, 1.6)
	var herald := w.get_node_or_null("PaleHerald") as PaleHerald
	if herald != null:
		herald.turn_hood(w.player.global_position + Vector3(0, 1.4, 0))
		_herald_shot(w, herald, top)
	await _voice(w, "herald_16", "herald", ["The Unsworn is tested and found worthy. Challenge whom you will."])
	# the light his fallen Totems shed cools into a card: a lion of your own
	Cine.shot(w, me_at + Vector3(1.0, 1.4, 1.2), me_at + Vector3(0.1, 1.2, -0.3), 30.0)
	await _narrate(w, "The light his fallen Totems shed gathers in your open hand and cools into a card: a lion of your own.")
	if is_instance_valid(light):
		light.queue_free()
	await _give_card(w, "sunmane_lion", "SUNMANE LION", "Relic · Radiant · lesser kin of Dawnmane")
	# watching it form
	_front(w, "aldric_roof", me_at, 30.0)
	await Cine.say(w, "aldric_roof", "My Lion's light, made yours. Treat it well.")
	# still silence; the Hierarch rises and leaves his box without a word
	var hb := Cine.body(w, "hierarch")
	var hf = Cine.fig(w, "hierarch")
	Cine.shot(w, top + Vector3(3.0, 2.6, -4.0), hb.global_position + Vector3(0, 1.4, 0), 36.0)
	await Cine.wait(w, 0.8)
	if hf is Figure3D:
		(hf as Figure3D).stand()
	await Cine.wait(w, 0.6)
	await Cine.walk(w, "hierarch", hb.global_position + Vector3(4.0, 0, -1.0), 1.0)
	_drop(w, "hierarch")
	match String(Game.flag("gate_choice", "")):
		"all":
			# from the cheap seats at the very top, one voice, then a dozen: the refugees
			var cheap: Array = v.cheap_seat_spots
			var ex: Dictionary = w.get_meta("extras", {})
			var first := "cheap_0"
			if cheap.size() > 0:
				Cine.shot(w, top + Vector3(0, 3.6, 2.0), cheap[0] + Vector3(0, 1.4, 0), 40.0)
			var f0 = ex.get(first, {}).get("doll")
			if f0 is Figure3D:
				(f0 as Figure3D).hold("cheer")
			Cine.call_by(w, "refugees", "Refugees")
			await Cine.say(w, "refugees", "{name}!", 1.4)
			for id in ex.keys():
				if String(id).begins_with("cheap_"):
					var f = ex[id].get("doll")
					if f is Figure3D:
						(f as Figure3D).hold("cheer")
					else:
						Cine.hop(w, String(id), 0.14)
			Cine.shot(w, top + Vector3(-4.0, 6.0, 8.0), top + Vector3(0, 3.0, -9.0), 50.0)
			await Cine.say(w, "refugees", "{name}! {name}!", 2.2)
			# nobody else joins them; nobody stops them
			await Cine.wait(w, 1.4)
		"children":
			# from high in the stands, children's voices, shouting your name until somebody hushes them
			var cheap2: Array = v.cheap_seat_spots
			if cheap2.size() > 0:
				Cine.shot(w, top + Vector3(0, 3.6, 2.0), cheap2[0] + Vector3(0, 1.4, 0), 40.0)
			Cine.call_by(w, "children", "Children")
			await Cine.say(w, "children", "{name}! {name}!", 1.8)
			await Cine.wait(w, 1.0)
		_:
			# a single coin spins down from the stands and rings on the stone at your feet
			var coin := MeshInstance3D.new()
			coin.name = "Coin"
			var cm := CylinderMesh.new()
			cm.top_radius = 0.035
			cm.bottom_radius = 0.035
			cm.height = 0.006
			coin.mesh = cm
			coin.material_override = LevelKit.mat("gold")
			w.add_child(coin)
			coin.global_position = top + Vector3(1.0, 5.0, 8.0)
			var to := me_at + Vector3(0.3, 0.05, 0.5)
			Cine.shot(w, to + Vector3(1.2, 0.5, 1.2), to, 34.0)
			var tw := w.create_tween()
			tw.tween_property(coin, "global_position", to, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.parallel().tween_property(coin, "rotation", Vector3(TAU * 4.0, TAU, 0), 1.1)
			await tw.finished
			_sfx(w, "coin" if Sfx.has_file("coin") else "click", 1.6)
			var t2 := w.create_tween()
			t2.tween_property(coin, "rotation", Vector3(PI * 0.5, TAU * 3.0, 0), 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			await t2.finished
			await Cine.wait(w, 1.0)
	await _the_writ(w, top, me_at)
	# Pip, on someone's shoulders, crying, and furious about it
	var pf = Cine.fig(w, "pip_roof")
	Cine.shot(w, Cine.body(w, "pip_roof").global_position + Vector3(1.4, 0.6, 2.0), Cine.head(w, "pip_roof"), 32.0)
	if pf is Figure3D:
		(pf as Figure3D).pose("defeat", 0.4, 0.5)
	await Cine.wait(w, 2.2)
	_front(w, "aldric_roof", me_at, 30.0)
	await Cine.say(w, "aldric_roof", "Who taught you?")
	Cine.shot(w, me_at + Vector3(-1.4, 1.7, 1.8), Cine.head(w, "aldric_roof"), 32.0)
	var k := await Cine.choose(w, ["An innkeeper.", "Nobody, till last week."])
	_front(w, "aldric_roof", me_at, 30.0)
	if k == 0:
		Game.set_flag("told_aldric_innkeeper")
		await Cine.say(w, "aldric_roof", "Then I'd like to meet him.")
	else:
		var af = Cine.fig(w, "aldric_roof")
		if af is Figure3D:
			(af as Figure3D).pose("play_card", 0.2, 0.6)
		await Cine.wait(w, 0.8)
		await Cine.say(w, "aldric_roof", "Twenty years, I've trained.")
		if af is Figure3D:
			(af as Figure3D).release(0.4)
	# he looks up at the mirror
	var af2 = Cine.fig(w, "aldric_roof")
	if af2 is Figure3D:
		(af2 as Figure3D).pose("look_up", 0.6, 0.8)
	Cine.shot(w, ald_at + Vector3(-1.6, 0.9, -2.0), v.sun_mirror.global_position + Vector3(0, -8.0, 0), 44.0)
	await Cine.say(w, "aldric_roof", "She'll know of this before the sun sets.")
	_front(w, "aldric_roof", me_at, 30.0)
	await Cine.say(w, "aldric_roof", "Not from me. She'd have to ask.")
	if af2 is Figure3D:
		(af2 as Figure3D).release(0.5)
	v.swing_mirror(0.0, 3.0)


## The Hierarch has gone without entering your name; Ser Aldric enters it
## himself, as the Court's Champion, and gives you the Court's writ: a gold
## seal on white silk, to be shown at the Throne when the Turning ends
## (Gary, 24 October). It goes into Items (flag sun_writ).
static func _the_writ(w: World, top: Vector3, me_at: Vector3) -> void:
	var v := _v(w)
	var ab := Cine.body(w, "aldric_roof")
	var af = Cine.fig(w, "aldric_roof")
	Cine.look(w, "aldric_roof", top + Vector3(3.0, 0, -4.0))
	_front(w, "aldric_roof", me_at, 30.0)
	await Cine.wait(w, 0.8)
	Cine.look(w, "aldric_roof", me_at)
	await Cine.say(w, "aldric_roof", "He's gone without entering you. Until your name's in that book, Ironvault can take you in the street. He knows that.")
	await Cine.say(w, "aldric_roof", "A Champion of the Court can enter a name as well as a Hierarch can.")
	# the seal: a gold disc stamped with the sun, on a strip of white silk
	var writ := Node3D.new()
	writ.name = "SunWrit"
	var disc := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.045
	cm.bottom_radius = 0.045
	cm.height = 0.012
	disc.mesh = cm
	disc.material_override = LevelKit.mat("gold")
	disc.rotation = Vector3(PI * 0.5, 0, 0)
	writ.add_child(disc)
	var silk := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.035, 0.22, 0.004)
	silk.mesh = bm
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.95, 0.94, 0.9)
	sm.roughness = 0.6
	silk.material_override = sm
	silk.position = Vector3(0, -0.12, -0.008)
	writ.add_child(silk)
	v.add_child(writ)
	if af is Figure3D:
		v.remove_child(writ)
		(af as Figure3D).hand_light(writ)
	else:
		writ.global_position = ab.global_position + Vector3(0, 1.2, 0.3)
	await Cine.walk(w, "aldric_roof", me_at + (ab.global_position - me_at).normalized() * 0.8, 0.9)
	# it goes into your hand, and you hold it up to look at it: close on it
	var pf = Cine.fig(w, "player")
	if is_instance_valid(writ):
		if writ.get_parent() != null:
			writ.get_parent().remove_child(writ)
		if pf is Figure3D:
			(pf as Figure3D).hand_light(writ)
			(pf as Figure3D).pose("play_card", 0.42, 0.4)
		else:
			v.add_child(writ)
			writ.global_position = me_at + Vector3(0, 1.1, 0.3)
	await Cine.wait(w, 0.5)
	# the two of them from the side (close on the hand, his stand-in cut-out
	# filled the picture)
	Cine.two_shot(w, "player", "aldric_roof", 2.8, 1.45, 1.0, 34.0)
	await _narrate(w, "He unpins a gold seal on a strip of white silk from his belt, turns it over once, and presses it into your hand.")
	_front(w, "aldric_roof", me_at, 30.0)
	await Cine.say(w, "aldric_roof", "The Court's writ. Your name's in the book now, beside your mark, whatever His Grace thinks of it. Keep it close. They'll ask for it at the Throne.")
	if pf is Figure3D:
		(pf as Figure3D).release(0.4)
	Game.set_flag("sun_writ")
	# (the critic's 17: the game's note waits for the scene's end)
	await Cine.note(w, "[i](The Sun Court's writ is in your Items. You're entered now: nobody can take you outside a Circle, but anyone can challenge you in one.)[/i]")
	if is_instance_valid(writ):
		writ.queue_free()


## The light a fallen Totem sheds, pouring into the player's open hand.
static func _light_into_hand(w: World, from: Vector3, to: Vector3) -> Node3D:
	var p := GPUParticles3D.new()
	p.amount = 60
	p.lifetime = 1.2
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.6
	var d := (to + Vector3(0, 1.1, 0)) - from
	pm.direction = d.normalized()
	pm.spread = 12.0
	pm.initial_velocity_min = d.length() * 0.7
	pm.initial_velocity_max = d.length() * 0.95
	pm.gravity = Vector3.ZERO
	pm.scale_min = 0.6
	pm.scale_max = 1.2
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.06, 0.06)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.albedo_color = Color(1.0, 0.9, 0.6)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.85, 0.5)
	m.emission_energy_multiplier = 5.0
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	q.material = m
	p.draw_pass_1 = q
	w.add_child(p)
	p.global_position = from
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.85, 0.5)
	l.light_energy = 1.6
	l.omni_range = 3.0
	p.add_child(l)
	l.global_position = to + Vector3(0, 1.1, 0)
	return p


# ===================================================== C7 · Gold in the Dark ===

## Wren rolled in her cloak in the wagon wheel's shadow (while she's a
## cut-out): a dark shape, and her eyes, which open (returned, hidden till then).
static func _sleeper(w: World, at: Vector3, along: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "WrenSleeping"
	w.add_child(root)
	root.global_position = at
	root.look_at(at + along, Vector3.UP)
	var cloak := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.24
	cm.height = 1.5
	cloak.mesh = cm
	cloak.rotation.x = PI * 0.5
	cloak.position = Vector3(0, 0.22, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("2f5a34").darkened(0.35)
	mat.roughness = 0.95
	cloak.material_override = mat
	root.add_child(cloak)
	var eyes := Node3D.new()
	eyes.visible = false
	eyes.position = Vector3(0, 0.27, -0.8)   # (just past the hood, out of the cloak)
	root.add_child(eyes)
	for x in [-0.05, 0.05]:
		var e := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.018
		sm.height = 0.036
		e.mesh = sm
		var em := StandardMaterial3D.new()
		em.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		em.albedo_color = Color(1.0, 0.92, 0.7)
		em.emission_enabled = true
		em.emission = Color(1.0, 0.85, 0.55)
		em.emission_energy_multiplier = 3.0
		e.material_override = em
		e.position = Vector3(x, 0, 0)
		eyes.add_child(e)
	return eyes

static func _vault(w: World) -> void:
	var v := _v(w)
	await Cine.begin(w)
	await Cine.fade(w, 1.0, 1.2)
	# night: the wagon in a field outside Solhaven's walls; Turnip asleep
	v.set_scene("night")
	v.wagon_to("field")
	v.light_wagon_lamp(true)
	Music.play(["solhaven_night", "the_marking"], 2.0, false)
	var f := SolSet.SPOTS.field as Vector3
	var board: Vector3 = v.tailboard()
	var tail: Vector3 = v.wagon.to_global(Vector3(board.x, 0, board.z))
	tail.y = 0.0
	Cine.place(w, "bram", tail, tail + v.wagon.global_transform.basis.z * 3.0)
	var bf = Cine.fig(w, "bram")
	if bf is Figure3D:
		(bf as Figure3D).sit(board.y)
	Cine.place(w, "player", Vector3(1000, 0, 1000))
	var wheel: Vector3 = v.wagon.to_global(Vector3(-1.9, 0, 0.6))
	wheel.y = 0.0
	_extra(w, "film_wren", "wren", wheel, "Wren", "wren")
	var wf = Cine.fig(w, "film_wren")
	var out: Vector3 = -v.wagon.global_transform.basis.x.normalized()
	var along: Vector3 = v.wagon.global_transform.basis.z.normalized()
	var eyes: Node3D = null
	if wf is Figure3D:
		(wf as Figure3D).lie_down(0.01, true)
	else:
		# (a cut-out can't lie down: a cloaked shape rolled in the wheel's shadow)
		Cine.body(w, "film_wren").visible = false
		eyes = _sleeper(w, wheel, along)
	# from outside the wheels, low, on her face end (where her eyes open)
	var under_at: Vector3 = wheel + along * 0.8 + Vector3(0, 0.28, 0)
	var under_cam: Vector3 = under_at + out * 3.2 + along * 1.4 + Vector3(0, 0.45, 0)
	var turnip_was: float = v.turnip.rotation.z
	v.turnip.rotation.z = 0.0
	# the blank card, turned under the lamp
	var card := InnRooms.blank_card(null)
	if bf is Figure3D:
		(bf as Figure3D).hand_light(card)
		card.position = Vector3(0.0, 0.06, 0.04)
		(bf as Figure3D).pose("play_card", 0.4, 0.4)
	Cine.shot(w, f + Vector3(-9.0, 2.0, 9.0), v.wagon.global_position + Vector3(0, 1.2, 0), 40.0)
	await Cine.fade(w, 0.0, 1.6)
	if not Game.flag("wren_joined"):
		Cine.shot(w, under_cam, under_at, 36.0)
		await _narrate(w, "That night, she's asleep under the wagon. Turnip hasn't bitten her.")
	Cine.shot(w, Cine.head(w, "bram") + Vector3(0.9, -0.1, 1.2), card.global_position, 30.0)
	await Cine.wait(w, 1.2)
	# the faint image comes back: a white eye inside a ring of runes
	var eye := _eye_on(card)
	await Cine.wait(w, 1.6)
	# (3 December, the critic's 36: whose card it is, and what he's looking at)
	await _narrate(w, "By the lamp, Bram has your white card out of your coat. On its blank face, faint, an eye in a ring of runes.")
	Cine.shot(w, Cine.head(w, "bram") + Vector3(1.0, 0.0, 1.0), Cine.head(w, "bram") + Vector3(0, -0.05, 0), 26.0)
	await Cine.say(w, "bram", "I burned every word about you. Every word.")
	if is_instance_valid(eye):
		eye.queue_free()
	if bf is Figure3D:
		(bf as Figure3D).hand_light(null)
		(bf as Figure3D).release(0.6)
	Cine.shot(w, f + Vector3(-5.0, 1.5, 5.0), v.wagon.global_position + Vector3(0, 1.0, 0), 38.0)
	await _narrate(w, "He tucks the card back into your coat and stares into the dark for a long time.")
	Cine.shot(w, under_cam, under_at, 28.0)
	if eyes != null:
		eyes.visible = true   # her eyes open, catching the lamp
	await _narrate(w, "In the shadow of the wagon wheel, Wren is awake.")
	await _narrate(w, "She heard. She says nothing.")
	await Cine.fade(w, 1.0, 1.2)
	v.turnip.rotation.z = turnip_was
	if bf is Figure3D:
		(bf as Figure3D).stand()
	_drop(w, "film_wren")
	if w.has_node("WrenSleeping"):
		w.get_node("WrenSleeping").queue_free()
	await _morne(w)
	# End of Chapter One
	Game.set_flag("ch1_done")
	Game.set_flag("objective", "")
	w.hud.set_objective("")
	# (3 December, the critic's 34: the caption waits for the wagon leaving at
	# dawn, so the free afternoon and the side stories sit inside the chapter)
	_clear(w)
	v.set_scene("day")
	v.wagon_to("wagon")
	Cine.place(w, "player", Vector3(9.2, 0, 0.4), Vector3(0, 0, -6))
	Music.play(TOWN, 2.0, true)
	_home(w, "vault")
	await Cine.fade(w, 0.0, 1.2)
	await Cine.end(w, false)


## The seal on the blank card, faint, as if seen through it.
static func _eye_on(card: Node3D) -> Node3D:
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.056, 0.056)
	q.mesh = qm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = _seal_texture()
	m.albedo_color = Color(1, 1, 1, 0.0)
	m.emission_enabled = true
	m.emission = Color(0.8, 0.88, 1.0)
	m.emission_energy_multiplier = 1.2
	q.material_override = m
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	card.add_child(q)
	q.position = Vector3(0, 0, 0.0025)
	var tw := q.create_tween()
	tw.tween_property(m, "albedo_color:a", 0.9, 1.4).set_trans(Tween.TRANS_SINE)
	return q


static var _seal_tex: Texture2D


static func _seal_texture() -> Texture2D:
	if _seal_tex != null:
		return _seal_tex
	var runes := ""
	for i in 12:
		var a := TAU * i / 12.0
		var x := 128.0 + cos(a) * 98.0
		var y := 128.0 + sin(a) * 98.0
		runes += "<path d='M%.1f %.1f l%.1f %.1f m%.1f %.1f l%.1f %.1f' stroke='#9fb2e8' stroke-width='5' stroke-linecap='round'/>" % [
			x - 6, y - 8, 12, 16, -12, 0 if i % 2 == 0 else 8, 8 if i % 2 == 0 else 12, 0 if i % 2 == 0 else -8]
	var svg := "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 256 256'>" + \
		"<circle cx='128' cy='128' r='112' fill='none' stroke='#9fb2e8' stroke-width='4'/>" + \
		"<circle cx='128' cy='128' r='84' fill='none' stroke='#9fb2e8' stroke-width='3'/>" + runes + \
		"<path d='M52 128 Q128 62 204 128 Q128 194 52 128 Z' fill='#ffffff' stroke='#c9d6ff' stroke-width='4'/>" + \
		"<circle cx='128' cy='128' r='26' fill='#b8c8ff'/><circle cx='128' cy='128' r='12' fill='#2c3460'/></svg>"
	var img := Image.new()
	if img.load_svg_from_string(svg, 1.0) != OK:
		img = Image.create(8, 8, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
	img.generate_mipmaps()
	_seal_tex = ImageTexture.create_from_image(img)
	return _seal_tex


## Ironvault. For the first time, the face: Caldus Morne at his ledger desk,
## Huntmaster Krell standing before it.
static func _morne(w: World) -> void:
	var v := _v(w)
	v.set_scene("vault")
	v.old_ledger(false)
	v.ledger_label.text = ""
	var c := SolSet.SPOTS.vault as Vector3
	_extra(w, "morne", "morne", c + Vector3(0, 0, -0.9), "Sterne", "morne")
	Cine.look(w, "morne", c + Vector3(0, 0, 4))
	_extra(w, "krell", "krell", c + Vector3(0.3, 0, 2.2), "Krell", "krell")
	Cine.look(w, "krell", c)
	Music.play(["morne", "ironvault"], 2.0, false)
	# the vault from the opening movie: racks of glowing cards climbing into the dark
	Cine.shot(w, c + Vector3(0, 1.2, 9.0), c + Vector3(0, 9.0, -12.0), 50.0)
	await Cine.fade(w, 0.0, 1.6)
	await Cine.drift(w, c + Vector3(0, 1.2, 9.0), c + Vector3(1.4, 1.8, 5.0), c + Vector3(0, 9.0, -12.0), c + Vector3(0, 1.3, -0.6), 4.0, 44.0)
	_close(w, "morne", c + Vector3(1.6, 1.5, 1.4), 30.0)
	await Cine.wait(w, 1.2)
	_front(w, "krell", c, 32.0)
	await Cine.say(w, "krell", "The Unsworn beat the Sun's knight. On the Sunspire, in front of the whole city.")
	# (3 December, the critic's third review, 24: Sterne's last move follows from it)
	await Cine.say(w, "krell", "And Ser Aldric entered them himself, with his own writ.")
	_close(w, "morne", c + Vector3(-1.2, 1.4, 1.6), 28.0)
	await _voice(w, "morne_01", "morne", ["Good."])
	_front(w, "krell", c, 32.0)
	await Cine.say(w, "krell", "Sir?")
	_close(w, "morne", c + Vector3(-1.2, 1.4, 1.6), 28.0)
	await _voice(w, "morne_02", "morne", ["Every Champion they beat is one we needn't. Let them do the work.", "What else?"])
	_front(w, "krell", c, 32.0)
	await Cine.say(w, "krell", "Ashford's closed. Nobody pointed.")
	await Cine.say(w, "krell", "We took the mill and the farms under the terms. The inn we burned.")
	_close(w, "morne", c + Vector3(-1.2, 1.4, 1.6), 28.0)
	await _voice(w, "morne_03", "morne", ["And the miller?"])
	_front(w, "krell", c, 32.0)
	await Cine.say(w, "krell", "He lied to me.")
	# he makes a note
	Cine.shot(w, c + Vector3(0.6, 1.6, 0.8), c + Vector3(0.4, 1.0, 0.1), 30.0)
	v.ledger_label.text = "Hayes, T. · the mill · marked paid"
	await Cine.wait(w, 0.8)
	_close(w, "morne", c + Vector3(-1.2, 1.4, 1.6), 28.0)
	await _voice(w, "morne_04", "morne", ["Give his widow back the mill, with the note marked paid. Profit from a death looks like exactly what it is."])
	_front(w, "krell", c, 32.0)
	await Cine.say(w, "krell", "There's an old man travelling with the Unsworn. Sixty or more.")
	await Cine.say(w, "krell", "Calls himself Bram.")
	await Cine.say(w, "krell", "His was the only roof in Ashford we never held paper on. He paid for it in gold, twenty years back.")
	# Morne's pen stops
	Cine.shot(w, c + Vector3(0.5, 1.4, 0.7), c + Vector3(0.3, 1.05, 0.1), 26.0)
	await Cine.wait(w, 1.4)
	_close(w, "morne", c + Vector3(-1.0, 1.4, 1.4), 26.0)
	await _voice(w, "morne_05", "morne", ["Holloway."])
	_front(w, "krell", c, 32.0)
	await Cine.say(w, "krell", "You know him, sir?")
	_close(w, "morne", c + Vector3(-1.2, 1.4, 1.6), 28.0)
	await _voice(w, "morne_06", "morne", ["He has an account with us."])
	# he takes down an old ledger, thirty years of dust on it, and opens it beside today's
	await Cine.walk(w, "morne", c + Vector3(-3.2, 0, -2.0), 1.0)
	Cine.shot(w, c + Vector3(-1.0, 1.8, 2.4), c + Vector3(-3.6, 1.8, -2.6), 34.0)
	await Cine.wait(w, 1.0)
	await Cine.walk(w, "morne", c + Vector3(0, 0, -0.9), 1.0)
	Cine.look(w, "morne", c + Vector3(0, 0, 4))
	v.old_ledger(true)
	v.ledger_label.text = "HOLLOWAY, B. · 4,000 cr. · outstanding."
	Cine.shot(w, c + Vector3(0.95, 1.55, 0.55), c + Vector3(0.95, 1.05, 0.1), 24.0)
	# (3 December, the critic's 35: long enough to read on a phone, and Morne
	# reads it under his breath over the page; morne_09, when Gary records it)
	await Cine.wait(w, 2.0)
	await _voice(w, "morne_09", "morne", ["Holloway, B. Four thousand. Outstanding."])
	await Cine.wait(w, 1.6)
	_close(w, "morne", c + Vector3(-1.2, 1.4, 1.6), 28.0)
	await _voice(w, "morne_07", "morne", ["Take the price off the Unsworn. Let them win."])
	# he dips the pen
	Cine.shot(w, c + Vector3(0.5, 1.4, 0.7), c + Vector3(0.3, 1.05, 0.1), 26.0)
	await Cine.wait(w, 1.0)
	_close(w, "morne", c + Vector3(-1.0, 1.4, 1.4), 26.0)
	await _voice(w, "morne_08", "morne", ["Put it on Holloway. Alive."])
	# he writes today's date beside the old line
	Cine.shot(w, c + Vector3(0.95, 1.55, 0.55), c + Vector3(0.95, 1.05, 0.1), 24.0)
	await Cine.wait(w, 0.6)
	v.ledger_label.text = "HOLLOWAY, B. · 4,000 cr. · outstanding.\nthe fourth day of the Turning"
	await Cine.wait(w, 2.4)
	await Cine.fade(w, 1.0, 1.4)
	_drop(w, "morne")
	_drop(w, "krell")


# =============================================================== the dawn ===

## Whether the last beat of Chapter 1 is still to play (v3: "Next time the
## game opens": the first time Solhaven is opened from a save once "End of
## Chapter One" has been seen).
static func dawn_due() -> bool:
	return bool(Game.flag("ch1_done")) and not bool(Game.flag("veyl_dawn"))


## "Next time the game opens: dawn. The wagon rolls out of Solhaven, Turnip in
## front, Bram at the reins, you beside him, Wren on the roof. The map of Veyl
## opens on six kingdoms, a Champion's banner flying over each." Bram:
## "Pyreholt's nearest." Objective: "Choose a kingdom. (Tap a banner on the
## map.)" (25 November: Gary's yes to building it on his map.)
##
## One shot, from inside the Golden Gate: the wagon already through it and
## rolling away down the road into the sunrise, Wren up
## on the canvas with her legs over the tail, looking back at the city, and
## through the canvas's open ends Bram and you on the seat, two backs against
## the light. It's seen from behind on purpose: the wagon is one piece (its
## wheels can't turn) and Turnip has no model yet, and from here the wagon
## itself hides its wheels' faces and the mule. When Turnip has a model and
## the wheels turn, a second shot from the road ahead can show their faces.
## The warden at the gate watches it go.
## Then the map (VeylMap) under the film's bars, Bram's line over it, the
## bars away and the banners to choose from.
##
## No kingdom's road is built yet, so the only way on from the map is back to
## Solhaven: the square by day as the chapter's end left it, where the light
## stands over the wagon and Bram's "The map of Veyl" opens the map again
## (map(), below). Flag "veyl_dawn" once Bram has said his line.
static func dawn(w: World) -> void:
	var v := _v(w)
	await Cine.begin(w)
	Cine.overlay(w).black(true)
	v.set_scene("dawn")
	v.mark("")
	v.open_gate(true, 0.01)
	# (the Lantern's lamp is out: against the sunrise its glow is a flat
	# white ball at Bram's shoulder)
	v.light_wagon_lamp(false)
	Music.play(["solhaven_dawn", "menu_theme"], 2.0, true)
	var gate := SolSet.SPOTS.gate as Vector3
	var from := gate + Vector3(0.4, 0, 6.0)
	var to := gate + Vector3(0.4, 0, 22.5)
	v.wagon.position = from
	v.wagon.rotation.y = PI   # (Turnip's head to the south)
	# who rides where (the wagon's own measure: x across, y the seat's height,
	# z along it, its tail at +z): Bram at the reins and you beside him on the
	# seat at the bed's front, facing the road; Wren on the canvas's top by its
	# back hoop, her legs over the tail, facing the city. Each is carried: the
	# spot they sat down on moves with the wagon (`_seat_at`), or the first
	# metre of road would stand them up.
	var riders: Array = []   # [body, figure, seat, faces the road]
	for r in [["bram", Vector3(0.44, 1.32, -1.42), true], ["player", Vector3(-0.44, 1.32, -1.42), true],
			["wren", Vector3(0.1, 2.62, 1.72), false]]:
		var rb := Cine.body(w, String(r[0]))
		var rf = Cine.fig(w, String(r[0]))
		if rb == null:
			continue
		if not (rf is Figure3D):
			rb.visible = false   # (a cut-out can't sit on a wagon)
			continue
		var seat: Vector3 = r[1]
		var foot: Vector3 = v.wagon.to_global(Vector3(seat.x, 0, seat.z))
		Cine.place(w, String(r[0]), foot, foot + Vector3(0, 0, 4.0 if r[2] else -4.0))
		(rf as Figure3D).sit(seat.y, 0.01)
		riders.append([rb, rf, seat])
	# the warden at the gate watches it go
	for id in ["hale", "gate_warden"]:
		var gb := Cine.body(w, id)
		if gb != null and gb.visible:   # (whichever of them the gate was left to)
			Cine.look(w, id, to)
	# (no nearer the square than this: on a phone's wide screen the warden at
	# his post by the gate is half in the frame's edge from further back)
	var cam_a := gate + Vector3(-1.0, 2.1, -8.8)
	var cam_b := gate + Vector3(-0.8, 2.9, -5.8)
	# (it starts tilted up a little: level, the strip of bare ground under
	# the gate's threshold is in the foot of the frame)
	var look_a := gate + Vector3(0.4, 3.1, 16.0)
	var look_b := gate + Vector3(0.4, 2.7, 26.0)
	Cine.shot(w, cam_a, look_a, 34.0)
	await Cine.wait(w, 0.3)
	Cine.fade(w, 0.0, 1.6)
	# it rolls: a walking mule's pace, the bed rocking a little on the stones
	# (its wheels and Turnip's hooves on the flags: "wagon_roll", one
	# recording the length of the shot with its fades and its drawing away
	# written into it, 26 November. About as loud as a place's own sound:
	# under the music, over nothing else.)
	Sfx.prop("wagon_roll", 6.0)
	var secs := 8.0
	var tw := w.create_tween()
	tw.tween_method(func(u: float) -> void:
		if not is_instance_valid(v) or not is_instance_valid(v.wagon):
			return
		var t := u * secs
		v.wagon.position = from.lerp(to, u) + Vector3(0, 0.012 * sin(t * 7.3) + 0.008 * sin(t * 11.9), 0)
		v.wagon.rotation.z = 0.007 * sin(t * 4.1) + 0.004 * sin(t * 9.7)
		for r in riders:
			if not is_instance_valid(r[0]) or not is_instance_valid(r[1]):
				continue
			var foot: Vector3 = v.wagon.to_global(Vector3((r[2] as Vector3).x, 0, (r[2] as Vector3).z))
			(r[0] as Node3D).global_position = Vector3(foot.x, v.wagon.position.y, foot.z)
			(r[1] as Figure3D)._seat_at = (r[1] as Figure3D).global_position, 0.0, 1.0, secs)
	Cine.drift(w, cam_a, cam_b, look_a, look_b, secs, 34.0)
	await Cine.wait(w, secs - 1.4)
	await Cine.fade(w, 1.0, 1.4)
	if tw.is_valid():
		tw.kill()
	# (the critic's 34: the chapter ends here, as the wagon leaves Solhaven)
	await Cine.caption(w, "End of Chapter One: The Sun's Court.", "", 3.6)
	# the map of Veyl opens on six kingdoms, a Champion's banner over each
	var map := VeylMap.open_on(w)
	await Cine.wait(w, 0.5)
	await Cine.fade(w, 0.0, 1.2)
	map.stir("pyreholt")
	# (3 December, the critic's 44: the new party's first morning gets a
	# moment together; Bram's line becomes his dry answer to hers)
	if Game.flag("wren_joined"):
		Cine.call_by(w, "film_wren", "Wren")
		await Cine.say(w, "film_wren", "So. Six kingdoms, six Champions, one mule. Which are we losing to first?")
	await Cine.say(w, "bram", "Pyreholt's nearest.")
	Game.set_flag("veyl_dawn")
	Game.set_flag("objective", VeylMap.OBJECTIVE)
	w.hud.set_objective(VeylMap.OBJECTIVE)
	Game.save_game()
	await Cine.overlay(w).bars(false)
	map.offer("pyreholt")
	var chosen: String = await map.closed
	# (no kingdom's road is built: "" is the only answer there is. A built
	# kingdom's id will leave for it from here.)
	await Cine.fade(w, 1.0, 0.7)
	await map.shut(0.0)
	_back_to_square(w)
	await Cine.fade(w, 0.0, 1.0)
	await Cine.end(w, false)
	if chosen != "":
		push_warning("VeylMap chose \"%s\", and no kingdom's road is built" % chosen)


## The square by day again after the dawn (the wagon back in the stable
## yard, Wren down off its roof), behind a fade.
static func _back_to_square(w: World) -> void:
	var v := _v(w)
	_clear(w)
	for id in ["bram", "player", "wren"]:
		var f = Cine.fig(w, id)
		if f is Figure3D:
			(f as Figure3D).stand(0.01)
		var b := Cine.body(w, id)
		if b != null:
			b.visible = true
	v.wagon.rotation = Vector3.ZERO
	v.set_scene("day")
	v.wagon_to("wagon")
	v.open_gate(String(Game.flag("gate_choice", "")) == "all", 0.01)
	Cine.place(w, "player", Vector3(9.2, 0, 0.4), Vector3(0, 0, -6))
	Cine.place(w, "bram", Vector3(10.6, 0, -1.6))
	Music.play(TOWN, 2.0, true)
	w.cine_home(0.01)


## The map of Veyl opened again from the square (Bram's "The map of Veyl",
## once the dawn has been seen): the banners at once, no line, and back to
## the square when it's closed.
static func map(w: World) -> void:
	if w.hud != null:
		w.hud.set_controls_visible(false)
	var m := VeylMap.open_on(w)
	m.offer("pyreholt")
	var chosen: String = await m.closed
	await m.shut(0.4)
	if chosen != "":
		push_warning("VeylMap chose \"%s\", and no kingdom's road is built" % chosen)

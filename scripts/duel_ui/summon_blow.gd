class_name SummonBlow
extends RefCounted
## (28 November, Gary: "i want when you do a summon in the battle as well as
## playing the movie that the summoned deity actually does something")
## A Summon's own blow, on the field. It comes down (its film first, if it
## has one) and now stays (DuelField3D.summon_descend's `keep`): it rises if
## crosses to the side of the Circle (off the rows, so it hides none of them
## and is seen side-on, not from behind), rising if it flies, turns on those
## it's striking, gathers its power, and throws it at each of them in
## turn; each blow lands as its damage does (DuelGame._summon_strike asks the
## screen for each, DuelScreen.fx_summon_cast / _reach / _after / _away), and
## only then does it go back up its column of light. Each its own move:
##   Pyraxis, Sunfall: up on its wings, a sun gathering at its breast, and a
##     ball of fire thrown down onto each Totem across, one after another
##   Thalassa, Tidal Embrace: up on the water, a jet of the sea at each of
##     them and a wave breaking over it; then rain on her own side (the
##     healing)
##   Somnyx, Endless Dream: up, wings wide, and rings of sleep drifting onto
##     each of them, a mist of dream over it
##   Grondmaw, Worldbreaker: its fists up and down onto the ground; a fissure
##     of stone runs to its target and bursts up under it, and the shock rolls
##     on under the rest (their Stun)
##   Orlanthe, Final Entry: up, a glyph gathering in her hands, and a beam of
##     light writing the target's end, a seal closing over it; smaller seals
##     on the rest (their Doom)
##   Dawnmane, Dawn's Roar: no model of its own yet, so its light stays where
##     it came down and roars, rings of sunlight onto each of them, and then
##     light comes down on its own side (their Blessing)
## (Not in a film that directs its own Summon: the Night of the White Sky
## keeps Orlanthe standing for its own blow, film_summon_stays.)

## Each Summon's blow. lift: m it rises off the floor for it (0: it stays on
## its feet); clip: the move it throws it with: its own `blow` (29 November,
## Gary's yes to bigger moves: the wind-up and the throw in one, made by
## tools/creature_clips.py), or Orlanthe's seal_cast after `charge` (a clip
## held while its power gathers); release: how far into `clip` the power
## leaves it; again: the quicker throw at each target after the first, and
## again_release its moment; at: how far up it the power comes from; how:
## what it throws (reach); close_out, close_below, close_low: its own
## close-up, if the usual framing on its head doesn't suit its shape
## (summon_closeup; Thalassa's camera sits lower, to see her face under the
## whirlpool she lifts).
const BLOWS := {
	"pyraxis": {"lift": 0.9, "clip": "blow", "release": 0.5, "again": "blow_again", "again_release": 0.4, "at": 0.55, "how": "sunfall"},
	"thalassa": {"lift": 0.5, "clip": "blow", "release": 0.5, "again": "blow_again", "again_release": 0.4, "at": 0.5, "how": "tide", "close_low": 0.16},
	"somnara": {"lift": 0.8, "clip": "blow", "release": 0.5, "again": "blow_again", "again_release": 0.4, "at": 0.55, "how": "dream"},
	"grondmaw": {"lift": 0.0, "clip": "blow", "release": 0.5, "at": 0.4, "how": "quake", "walk": "run"},
	"orlanthe": {"lift": 0.5, "clip": "seal_cast", "charge": "seal_charge", "release": 0.45, "at": 0.55, "how": "entry"},
	"dawnmane": {"lift": 0.0, "clip": "", "release": 0.0, "at": 0.5, "how": "roar"},
}
const DEFAULT := {"lift": 1.0, "clip": "attack", "release": 0.42, "at": 0.55, "how": "bolt"}

const STAND := Vector3(5.5, 0.0, -1.2)   # where it crosses to for its blow: off the end of the rows, between them, nearer the far row (yours: turned on them it's seen side-on)
const STAND_RIVAL := Vector3(5.5, 0.0, 0.2)   # (the rival's: nearer your row, turned on it, a little towards you)
const CROSS_SECS := 0.9       # crossing there (rising, or striding) and turning, at Normal
const CHARGE_SECS := 0.75     # its power gathering (Orlanthe's, and Dawnmane's light; the rest gather in their own wind-up)
const CLOSE_IN := 0.45        # the camera's push in close on it as it gathers (s, at Normal)
const STONE := Color(0.55, 0.47, 0.38)
const DAWN_AT := Vector3(0, 2.4, -0.8)   # where Dawnmane's light roars from (it has no model)


static func of(id: String) -> Dictionary:
	return BLOWS.get(id, DEFAULT)


## Does this Summon have a blow on the field? (A model to throw it, or its
## light, for one with none yet.)
static func has_blow(id: String) -> bool:
	return DuelField3D.has_summon_model(id) or BLOWS.has(id)


## Gets it ready: up, or aside; turned on them; the camera on it all; its
## power gathered. Returns at the moment the power leaves it. `aims`: the
## middles of its targets (the far side's plate, if none); `mine`: you
## called it; `close`: the camera in close on it as it gathers (the duel's
## cinematic touches on).
static func cast(f: DuelField3D, id: String, el: String, aims: Array, mine: bool, spd: float, close := true) -> void:
	var b := of(id)
	var col := DuelFX.light(el)
	var centre := Vector3.ZERO
	for p: Vector3 in aims:
		centre += p
	centre /= maxf(1.0, aims.size())
	var wide: Array = []
	if f.summon_kept():
		var stand := STAND if mine else STAND_RIVAL
		var walk := String(b.get("walk", ""))
		if walk != "":
			f.summon_clip(walk, 1.3 * spd, 0.2)
		f.summon_move(stand, float(b.lift), CROSS_SECS / spd)
		f.summon_face(stand + (stand - f.summon_feet()), CROSS_SECS * 0.35 / spd)   # (the way it goes...)
		# (a tween on the field, not a timer, so it dies with the duel: see
		# DuelStrikeFX.fissure)
		f.create_tween().tween_callback(func() -> void:
			f.summon_face(centre, CROSS_SECS * 0.45 / spd)).set_delay(CROSS_SECS * 0.55 / spd)   # (...then round on them)
		if float(b.lift) > 0.0:
			f.rise(stand, col, int(30 * DuelField3D.fx_scale()), CROSS_SECS / spd + 0.4, 2.0)
		wide = aims + [stand, stand + Vector3(0, float(b.lift) + DuelField3D.SUMMON_H, 0)]
		f.summon_frame(wide, (CROSS_SECS + 0.2) / spd)
		await f.get_tree().create_timer(CROSS_SECS / spd).timeout
		f.summon_clip("idle", 1.0, 0.25)
	else:
		f.summon_frame(aims + [DAWN_AT, Vector3(DAWN_AT.x, 0, DAWN_AT.z)], 0.6 / spd)
	# its power gathering: in its own wind-up (its `blow`, the throw at its
	# release), or Orlanthe's seal held while it gathers and then cast
	var from := power_at(f, id)
	var st := {"col": col, "hot": col.lightened(0.55)}
	var gather := CHARGE_SECS / spd
	var len := 0.0
	var held := String(b.get("charge", ""))
	if f.summon_kept() and held == "" and String(b.clip) != "":
		len = f.summon_clip(String(b.clip), spd, 0.15)
		if len > 0.0:
			gather = len * float(b.release)
	var ch := DuelStrikeFX.charge(f, st, from, from - Vector3(0, from.y, 0), gather)
	if held != "":
		f.summon_clip(held, spd, 0.2)
	if close and f.summon_kept():
		# (29 November, Gary's yes: in close on it as its power gathers, then
		# the cut out wide as it throws)
		f.summon_closeup(minf(CLOSE_IN / spd, gather * 0.6), float(b.get("close_out", -1.0)), float(b.get("close_below", -1.0)), float(b.get("close_low", -1.0)))
	match String(b.how):
		"sunfall":
			f.flames(Vector3(from.x, 0.0, from.z), col)
		"tide":
			f.swirl(f.summon_feet(), col, gather + 0.4, 1.4)
		"dream":
			f.cloud(f.summon_feet(), col, gather + 0.6)
		"entry":
			DuelStrikeFX.cast_sigil(f, from + Vector3(0, -from.y + 0.05, 0), col, 4.0, gather + 0.3)
		"roar":
			f.pillar(Vector3(DAWN_AT.x, 0, DAWN_AT.z), col, 12.0, 2.6, gather + 0.3)
			f.flash_light(DAWN_AT, col, 8.0, gather + 0.3, 12.0)
	if len > 0.0:
		await f.get_tree().create_timer(gather).timeout
	else:
		await f.get_tree().create_timer(CHARGE_SECS / spd * 0.7).timeout
		# and the move that throws it
		var len2 := f.summon_clip(String(b.clip), spd, 0.15) if String(b.clip) != "" else 0.0
		if len2 > 0.0:
			await f.get_tree().create_timer(len2 * float(b.release)).timeout
		else:
			await f.get_tree().create_timer(CHARGE_SECS / spd * 0.3).timeout
	if ch != null and is_instance_valid(ch):
		ch.end()
	if close and f.summon_kept():
		f.summon_frame(wide, 0.0, true)
	f.flash_light(power_at(f, id), col, 9.0, 0.5 / spd, 10.0)
	f.impact_glow(1.0)
	if String(b.how) == "quake":
		# (its fists come down on the ground)
		var fists := fists_down(f)
		f.floor_wave(fists, STONE, 6.0, 0.6 / spd)
		DuelStrikeFX.rocks(f, fists, STONE, 7, 1.0)
		DuelStrikeFX.landing(f, fists, STONE)
		f.cam_shake(20.0)

## Where Grondmaw's fists come down: on the floor in front of it.
static func fists_down(f: DuelField3D) -> Vector3:
	var p := f.summon_point(0.0, FISTS_OUT)
	return Vector3(p.x, 0.0, p.z)


const FISTS_OUT := 2.0   # m in front of it


## Where its power comes from now: up at its breast (or its hands), out in
## front of it; Dawnmane's light, where it came down.
static func power_at(f: DuelField3D, id: String) -> Vector3:
	if not f.summon_kept():
		return DAWN_AT
	return f.summon_point(float(of(id).at), 0.9)


## Its blow on one of them (`i`: the first, the second...): thrown, and
## awaited until it lands there (the damage comes as this returns).
static func reach(f: DuelField3D, id: String, el: String, body: Vector3, foot: Vector3, i: int, spd: float) -> void:
	var b := of(id)
	var col := DuelFX.light(el)
	var hot := col.lightened(0.55)
	var from := power_at(f, id)
	if i > 0 and f.summon_kept() and String(b.get("again", "")) != "":
		# (its quicker throw at each after the first: a beat of its wings or
		# a thrust of its arms, the blow away at its moment)
		var l2 := f.summon_clip(String(b.again), spd, 0.1)
		if l2 > 0.0:
			await f.get_tree().create_timer(l2 * float(b.get("again_release", 0.4))).timeout
			from = power_at(f, id)
	match String(b.how):
		"sunfall":
			await DuelStrikeFX.missile(f, "fireball", from, body, col, hot, 1.7, spd * 0.8)
			f.flames(foot, col)
		"tide":
			var flat := Vector3(foot.x - from.x, 0, foot.z - from.z)
			f.wave(foot, flat.normalized() if flat.length() > 0.05 else Vector3(0, 0, -1), col)
			await DuelStrikeFX.missile(f, "water_jet", from, body, col, hot, 1.6, spd * 0.8)
		"dream":
			f.cloud(foot, col, 1.4)
			await DuelStrikeFX.missile(f, "mind_rings", from, body, col, hot, 1.6, spd * 0.7)
		"quake":
			await DuelStrikeFX.fissure(f, fists_down(f), foot, col, STONE, 1.5, spd)
			f.rockfall(foot, STONE)
			f.cam_shake(14.0)
		"entry":
			await DuelStrikeFX.beam(f, from, body, col, hot, 1.6, spd * 0.8)
			DuelStrikeFX.rune_seal(f, body, col)
		"roar":
			await DuelStrikeFX.howl(f, from, body, col, hot, 2.0, spd * 0.8)
		_:
			await DuelStrikeFX.missile(f, "orb", from, body, col, hot, 1.5, spd)


## After its blow, what it does to the rest: the shock under the others
## (Grondmaw's Stun), the seals on them (Orlanthe's Doom), the rain on its
## own side (Thalassa's healing), the light on it (Dawnmane's Blessing).
## `others`: the foes' feet it didn't strike; `allies`: its caller's.
## Returns how long to hold for it.
static func after(f: DuelField3D, id: String, el: String, others: Array, allies: Array, own_side: Vector3, spd: float) -> float:
	var col := DuelFX.light(el)
	match String(of(id).how):
		"quake":
			for p: Vector3 in others:
				f.floor_wave(p, STONE, 2.6, 0.5 / spd)
				DuelStrikeFX.rocks(f, p, STONE, 5, 0.9)
			return 0.45 if not others.is_empty() else 0.0
		"entry":
			for p: Vector3 in others:
				DuelStrikeFX.rune_seal(f, p + Vector3(0, 1.0, 0), col)
			return 0.5 if not others.is_empty() else 0.0
		"tide":
			_to_own_side(f, allies, own_side, spd)
			for p: Vector3 in (allies if not allies.is_empty() else [own_side]):
				f.rain_sheet(p, col, 1.1)
			return 1.0
		"roar":
			_to_own_side(f, allies, own_side, spd)
			for p: Vector3 in (allies if not allies.is_empty() else [own_side]):
				DuelStrikeFX.blessing(f, p, col)
			return 0.9
	return 0.0


## The camera round to its own side, for what it does there: that row, and
## it (or its light).
static func _to_own_side(f: DuelField3D, allies: Array, own_side: Vector3, spd: float) -> void:
	var pts: Array = []
	for p: Vector3 in (allies if not allies.is_empty() else [own_side]):
		pts.append(p + Vector3(0, 1.0, 0))
	if f.summon_kept():
		var feet := f.summon_feet()
		pts.append(feet)
		pts.append(feet + Vector3(0, f.summon_point(1.0, 0.0).y - feet.y, 0))
	else:
		pts.append(DAWN_AT)
	f.summon_frame(pts, 0.5 / spd)

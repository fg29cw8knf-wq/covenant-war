class_name DuelArt
extends RefCounted
## Finds the painted art for the duel. Every picture is optional: when a
## file is missing the game falls back to its drawn placeholder.
##
##   assets/art/cards/<card id>.jpg        card paintings (CardFace.art)
##   assets/art/creatures/<card id>.webp   battlefield cut-outs (transparent)
##   assets/art/summons/<card id>.webp     Summon cut-outs (transparent)
##   assets/art/summons/<card id>_scene.jpg  the sky behind a Summon
##   assets/art/arenas/arena_<name>.jpg    duel backgrounds
##   assets/art/gods/<god id>.jpg          patron portraits
##   assets/art/card_back.jpg

static var _cache := {}

## Creatures that float rather than stand.
## (The Unspent Hour, Gary's 8 November model: a winged hourglass spirit with no feet.)
const FLYERS := ["emberwisp", "bloomsprite", "lantern_moth", "sunlance_seraph", "unspent_hour"]

## Which arena each starter deck calls home.
const DECK_ARENA := {
	"emberstorm": "emberforge", "tidegrove": "tidegrove", "ironstone": "ironstone", "veilwild": "veilwild",
}


static func _load(base: String, exts: Array = ["webp", "png", "jpg"]) -> Texture2D:
	if _cache.has(base):
		return _cache[base]
	var tex: Texture2D = null
	for ext in exts:
		var p := "%s.%s" % [base, ext]
		if ResourceLoader.exists(p):
			tex = load(p)
			break
	_cache[base] = tex
	return tex


static func creature(id: String) -> Texture2D:
	return _load("res://assets/art/creatures/" + id)


## The creature's cut-out, or its stand-in's while it has none (a
## second-stage Ascension waiting for Gary's painting, Phase C).
static func creature_or_stand_in(id: String) -> Texture2D:
	var tex := creature(id)
	if tex == null and DuelCards.CARDS.has(id) and DuelCards.CARDS[id].has("stand_in"):
		tex = creature(String(DuelCards.CARDS[id].stand_in))
	return tex


## The colour a stand-in is drawn in (white for a Totem with its own art).
static func stand_in_tint(id: String) -> Color:
	if creature(id) != null or not DuelCards.CARDS.has(id) or not DuelCards.CARDS[id].has("stand_in_tint"):
		return Color.WHITE
	return soft_tint(Color(String(DuelCards.CARDS[id].stand_in_tint)))


## A stand-in's colour as it's laid over the stand-in's own paint: a wash,
## not a dye (27 October: the full colour made Tam's River Hound a blue lump).
static func soft_tint(c: Color) -> Color:
	return Color(c, 1.0).lerp(Color.WHITE, 0.55)


static func summon(id: String) -> Texture2D:
	return _load("res://assets/art/summons/" + id)


static func summon_scene(id: String) -> Texture2D:
	return _load("res://assets/art/summons/%s_scene" % id, ["jpg", "webp", "png"])


static func arena(name: String) -> Texture2D:
	return _load("res://assets/art/arenas/arena_" + name, ["jpg", "webp", "png"])


static func god(id: String) -> Texture2D:
	if id == "":
		return null
	return _load("res://assets/art/gods/" + id, ["jpg", "webp", "png"])


## A god's face for a medallion: their portrait, or a demigod's own card painting
## ([the picture, where in it: its middle and how wide, as shares of it]). 29 December.
const DEMIGOD_FACE := {"dawnmane": [0.54, 0.30, 0.42], "pyraxis": [0.53, 0.31, 0.34], "somnara": [0.5, 0.15, 0.28],
	"thalassa": [0.515, 0.15, 0.3], "grondmaw": [0.58, 0.21, 0.34]}

static func god_face(id: String) -> Texture2D:
	var tex := god(id)
	return tex if tex != null or not DEMIGOD_FACE.has(id) else _load("res://assets/art/cards/" + id, ["jpg", "webp", "png"])


## The arena seen from above, for the 3D field's floor.
static func mat(name: String) -> Texture2D:
	return _load("res://assets/art/mats/mat_" + name, ["jpg", "webp", "png"])


## The scenery round the 3D field (1 January: made to go right round, its ends
## meeting: tools/round_backdrop.py; the strip it's made from if it's missing).
static func backdrop(name: String) -> Texture2D:
	var t := _load("res://assets/art/mats/round_" + name, ["jpg", "webp", "png"])
	return t if t != null else _load("res://assets/art/mats/back_" + name, ["jpg", "webp", "png"])


static func card_back() -> Texture2D:
	return _load("res://assets/art/card_back", ["jpg", "webp", "png"])


static func arena_for_deck(deck) -> String:
	if deck is String:
		if DuelArchetypes.DECKS.has(deck):
			# (a way's sample deck, Phase E: its starter's Circle, or one that suits it)
			var arch := String(DuelArchetypes.DECKS[deck].archetype)
			var starter := String(DuelArchetypes.ARCHETYPES[arch].deck)
			return DECK_ARENA.get(starter, {"dawn_blessing": "solhaven", "frost_stillness": "tidegrove", "stars_shadow": "veilwild"}.get(arch, "solhaven"))
		return DECK_ARENA.get(deck, "solhaven")
	return "solhaven"


## Draws `tex` to fill `r` completely, cropping the edges (focus 0-1 picks which part stays).
static func cover(ci: CanvasItem, r: Rect2, tex: Texture2D, focus := Vector2(0.5, 0.5), mod := Color.WHITE) -> void:
	var ts := Vector2(tex.get_width(), tex.get_height())
	var k := maxf(r.size.x / ts.x, r.size.y / ts.y)
	var src_size := r.size / k
	var src := Rect2((ts - src_size) * focus, src_size)
	ci.draw_texture_rect_region(tex, r, src, mod)


## A face-crop of a god's portrait inside a circle.
static func god_medallion(ci: CanvasItem, c: Vector2, rad: float, id: String, rim: Color) -> bool:
	var tex := god_face(id)
	if tex == null:
		return false
	var ts := Vector2(tex.get_width(), tex.get_height())
	var side := ts.x * 0.44
	var src := Rect2(Vector2((ts.x - side) * 0.5, ts.y * 0.06), Vector2(side, side))
	if ts.y < ts.x * 1.15:
		# (29 December: Kit's portraits are square, head and shoulders: the face a
		# little under the middle of the top half, not at the top of a tall one)
		side = ts.x * 0.62
		src = Rect2(Vector2((ts.x - side) * 0.5, ts.y * 0.1), Vector2(side, side))
	if DEMIGOD_FACE.has(id) and god(id) == null:
		var fc: Array = DEMIGOD_FACE[id]
		side = ts.x * float(fc[2])
		src = Rect2(Vector2(ts.x * float(fc[0]), ts.y * float(fc[1])) - Vector2(side, side) * 0.5, Vector2(side, side))
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	for i in 40:
		var a := TAU * i / 40.0
		var d := Vector2(cos(a), sin(a))
		pts.append(c + d * rad)
		uvs.append((src.position + (d * 0.5 + Vector2(0.5, 0.5)) * src.size) / ts)
	ci.draw_polygon(pts, PackedColorArray([Color.WHITE]), uvs, tex)
	ci.draw_arc(c, rad, 0, TAU, 48, rim, maxf(2.0, rad * 0.08), true)
	return true


## Draws `tex` stretched over `r` with rounded corners.
static func rounded(ci: CanvasItem, r: Rect2, radius: float, tex: Texture2D, mod := Color.WHITE) -> void:
	var pts := CardFace.round_rect_points(r, radius)
	var uvs := PackedVector2Array()
	for p in pts:
		uvs.append((p - r.position) / r.size)
	ci.draw_polygon(pts, PackedColorArray([mod]), uvs, tex)

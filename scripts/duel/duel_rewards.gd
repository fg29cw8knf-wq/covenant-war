class_name DuelRewards
extends RefCounted
## What a won duel is worth ("Duel Rules v2": Resonance, Attunement, Sigil
## Rank). No UI here: the duel screen shows the result and Game keeps the
## player's progress.

# --- Resonance -----------------------------------------------------------------
## Base Resonance by who was beaten.
const BASE := {"village": 10, "kingdom": 20, "rival": 40, "champion": 80, "boss": 100}
const KO_BASIC := 5
const KO_ASCENDED := 10
const CLEAN_MULT := 1.25       # half your starting Life or more left
const QUICK_MULT := 1.25       # won in 10 of your own turns or fewer
const QUICK_TURNS := 10
const OATH_MULT := 1.25        # the winner kept the Oath they swore (Phase D)
const THICK_MULT := 1.5        # a temple, a Sigilfall crater or the Convocation
const AD_MULT := 2.0           # the once-a-day rewarded ad

## Resonance needed to crystallise a card, by tier (1 Spark .. 4 Relic).
const TIER_COST := [0, 30, 80, 160, 320]
## Duels never make cards above Relic.
const MAX_RESONANCE_TIER := 4

# --- Shards --------------------------------------------------------------------------
## A Shard is crystallised Resonance (one Shard, one Resonance) the player keeps
## and spends themselves, from the Codex, on any card their wins could build
## towards (Gary, 3 November: "spending shards you should be able to do
## yourself"). Kept slow on purpose: shards_test.gd's pacing check holds them
## to about a quarter of a chapter's card income.
## Every won story duel also spills this share of its Resonance as Shards.
const SHARD_SPILL := 0.1
## Sigilfall shards in the world: what each spot holds, and the most a day.
const SIGILFALL_DAILY_CAP := 12
## A story side quest finished, by its size (one time each).
const QUEST_SHARDS := {"side_mercy": 20, "side_fen": 15, "side_pip": 15, "side_scar": 20, "side_hale": 25}
## The quest flag values that aren't the end yet (any other value is).
const QUEST_NOT_DONE := {"side_fen": ["pending"], "side_pip": ["seen", "pending"]}
## (3 December, the critic's 42, Gary's "apply all": a sworn side duel won
## pays a little more than one lost, so a win's worth fighting for and a loss
## still pays.) The endings that are the player's duel won, and lost, and
## how far each moves the quest's Shards.
const QUEST_WON := {"side_fen": ["beaten"], "side_hale": ["won"], "side_mercy": ["anselm_won"]}
const QUEST_LOST := {"side_fen": ["won"], "side_hale": ["lost"], "side_mercy": ["anselm_lost"]}
const QUEST_WIN_MORE := 5

# --- Crowns ---------------------------------------------------------------------------
## Crowns are the money in the player's purse (5 November): won story duels
## pay a few, Tamsin's stall takes them for sealed caches, and two of
## Solhaven's side stories can be settled with forty. Kept scarce, like the
## cards they buy. A won story duel pays by its kind, [least, most]: the least
## for a plain win, half the gap more for a Clean win and half for a Quick one.
## A lesson (a practice game) pays nothing, and nor does anything in the
## Prologue (record_win). Gold isn't Resonance: the advert that doubles a win
## doesn't double its crowns.
const CROWNS := {"lesson": [0, 0], "early": [3, 5], "normal": [6, 10], "big": [15, 25]}
## A duel's kind when its spec doesn't name one ("rewards": {"crowns": ...}),
## from who was beaten.
const CROWN_KIND := {"village": "early", "kingdom": "normal", "rival": "normal", "champion": "big", "boss": "big"}
## Tamsin's sealed caches: the price of a card by its tier (1 Spark .. 4 Relic).
## A Relic is never on the counter before the first Seal (cache_ok).
const CACHE_PRICE := [0, 8, 15, 30, 60]
## "Everything's dearer today, love": after the Trial (Ser Aldric beaten).
const DEARER := 1.5
## Caches on Tamsin's counter a day (restocked by the device's calendar).
const CACHES_A_DAY := 3

# --- Attunement ------------------------------------------------------------------
## Points one spare copy gives its own Totem's store, by tier.
const COPY_POINTS := [0, 2, 2, 3, 6]
const ASCEND_POINTS := 6       # to manifest the Ascended card
const EXALT_POINTS := 12       # then the Exalted card
const POOL_RATE := 0.5         # pool points count half in any store

# --- Sigil Rank -------------------------------------------------------------------
const MAX_RANK := 20
const START_CAP := 4
const CAP_PER_SEAL := 2
const POINTS_PER_RANK := 2
## The Rank needed for each tier to answer you (index = tier).
const TIER_RANK := [0, 1, 3, 6, 10, 13, 16, 20]


## The breakdown of a won duel's Resonance. `opponent` is a BASE key;
## `thick` and `ad` are the multipliers that apply.
static func resonance(game: DuelGame, winner: int, opponent: String = "kingdom", thick := false, ad := false) -> Dictionary:
	var lines := []
	var base: int = BASE.get(opponent, 20)
	lines.append({"text": "Beat a %s" % _opponent_word(opponent), "add": base})
	var kos := 0
	var loser: DuelPlayer = game.players[1 - winner]
	for st in loser.fallen:
		kos += KO_ASCENDED if int(st) > 0 else KO_BASIC
	if kos > 0:
		lines.append({"text": "%d Totem%s knocked out" % [loser.fallen.size(), "" if loser.fallen.size() == 1 else "s"], "add": kos})
	var total := float(base + kos)
	var w: DuelPlayer = game.players[winner]
	if w.life * 2 >= w.max_life:
		total *= CLEAN_MULT
		lines.append({"text": "Clean win", "mult": CLEAN_MULT})
	if turns_taken(game, winner) <= QUICK_TURNS:
		total *= QUICK_MULT
		lines.append({"text": "Quick win", "mult": QUICK_MULT})
	if w.oath_state == "kept":
		total *= OATH_MULT
		lines.append({"text": "Oath kept", "mult": OATH_MULT})
	if thick:
		total *= THICK_MULT
		lines.append({"text": "Thick magic", "mult": THICK_MULT})
	if ad:
		total *= AD_MULT
		lines.append({"text": "Doubled", "mult": AD_MULT})
	return {"total": int(round(total)), "lines": lines}


## How many turns the duellist had.
static func turns_taken(game: DuelGame, pi: int) -> int:
	var t := game.turn
	if pi == game.first_player:
		return int(ceil(t / 2.0))
	return int(floor(t / 2.0))


static func _opponent_word(opponent: String) -> String:
	match opponent:
		"village": return "village duellist"
		"kingdom": return "kingdom duellist"
		"rival": return "named rival"
		"champion": return "Champion"
		"boss": return "boss"
	return "duellist"


# --- costs and caps -----------------------------------------------------------------

static func card_cost(id: String) -> int:
	var tier := int(DuelCards.CARDS.get(id, {}).get("tier", 1))
	return TIER_COST[clampi(tier, 1, MAX_RESONANCE_TIER)]


## Can Resonance be poured into this card at this Rank? Relics only once a
## Champion or a boss has been seen playing one.
static func eligible(id: String, rank: int, codex: Dictionary) -> bool:
	if not DuelCards.CARDS.has(id) or not codex.has(id):
		return false
	var d: Dictionary = DuelCards.CARDS[id]
	var tier := int(d.get("tier", 1))
	if tier > MAX_RESONANCE_TIER or tier > tier_cap(rank):
		return false
	if d.kind == "summon" or DuelCards.is_ascension(id):
		return false   # Summons come from the story; Ascensions from Attunement
	if pvp_only(d):
		return false   # PvP prizes are won in ranked play, never made
	if tier == 4 and String(codex[id]) != "champion":
		return false
	return true


## A PvP prize (weekly top rankers, event days, tournaments): won in ranked
## play, never crystallised or forged. No card carries the flag yet.
static func pvp_only(d: Dictionary) -> bool:
	return bool(d.get("pvp_only", false))


## The Shards a won duel spills, from its final Resonance (at least one).
static func shard_spill(resonance_total: int) -> int:
	if resonance_total <= 0:
		return 0
	return maxi(1, int(round(resonance_total * SHARD_SPILL)))


## The crowns a won story duel pays: its kind's least, and the rest of its
## range by halves for a Clean win and a Quick win. `kind` is a CROWNS key
## ("" or an unknown one: from the opponent, CROWN_KIND).
static func duel_crowns(kind: String, opponent: String, game: DuelGame, winner: int) -> int:
	if not CROWNS.has(kind):
		kind = String(CROWN_KIND.get(opponent, "normal"))
	var r: Array = CROWNS[kind]
	var lo := int(r[0])
	var gap := int(r[1]) - lo
	if gap <= 0 or game == null:
		return lo
	var w: DuelPlayer = game.players[winner]
	var n := lo
	if w.life * 2 >= w.max_life:
		n += gap / 2
	if turns_taken(game, winner) <= QUICK_TURNS:
		n += gap - gap / 2
	return n


## Can this card be sold at Tamsin's stall? The cards a win could hand out
## (the picker in DuelArchetypes), never a Summon, an Ascension, a PvP prize
## or the comeback card, nothing above Relic, and no Relic before the first Seal.
static func cache_ok(id: String, seals: int) -> bool:
	if not DuelCards.CARDS.has(id):
		return false
	var d: Dictionary = DuelCards.CARDS[id]
	var tier := int(d.get("tier", 1))
	if d.kind == "summon" or DuelCards.is_ascension(id) or pvp_only(d) or bool(d.get("granted", false)):
		return false
	if tier < 1 or tier >= CACHE_PRICE.size():
		return false
	return tier < 4 or seals >= 1


## A sealed cache's price at Tamsin's stall: by the card's tier, half as much
## again once everything's dearer (after the Trial).
static func cache_price(id: String, dearer := false) -> int:
	var tier := clampi(int(DuelCards.CARDS.get(id, {}).get("tier", 1)), 1, CACHE_PRICE.size() - 1)
	var p := int(CACHE_PRICE[tier])
	return int(ceil(p * DEARER)) if dearer else p


## What a spare copy is worth in Shards once its Totem has nothing left to
## manifest and is fully Tempered: a tenth of its crystallising cost.
static func copy_shards(id: String) -> int:
	return int(ceil(card_cost(id) / 10.0))


## The Shards a finished side quest gives (0 if it isn't one, or isn't done).
static func quest_shards(flag: String, value, wager := "") -> int:
	if not QUEST_SHARDS.has(flag):
		return 0
	if value == null or value is bool or String(value) == "":
		return 0
	if String(value) in QUEST_NOT_DONE.get(flag, []):
		return 0
	var base := int(QUEST_SHARDS[flag])
	# (the quest's sworn duel, wager_<id>, when it had one: Pip's ends in
	# "delivered" or "kept" either way, so the wager says how it went)
	if wager == "won":
		return base + QUEST_WIN_MORE
	if wager == "lost":
		return base - QUEST_WIN_MORE
	if String(value) in QUEST_WON.get(flag, []):
		return base + QUEST_WIN_MORE
	if String(value) in QUEST_LOST.get(flag, []):
		return base - QUEST_WIN_MORE
	return base


## The highest tier that answers a duellist of this Rank.
static func tier_cap(rank: int) -> int:
	var cap := 1
	for tier in range(1, TIER_RANK.size()):
		if rank >= TIER_RANK[tier]:
			cap = tier
	return cap


## Rank XP needed to go from `rank` to rank + 1.
static func xp_to_next(rank: int) -> int:
	return 40 + 30 * (rank - 1)


static func rank_cap(seals: int, convocation_won := false) -> int:
	if convocation_won:
		return MAX_RANK
	return mini(MAX_RANK - 2, START_CAP + CAP_PER_SEAL * seals)


# --- Attunement ------------------------------------------------------------------

## The Ascension card a Totem manifests next ("" if none is left).
static func next_ascension(base_id: String, stage_done: int) -> String:
	var want := base_id
	for i in stage_done + 1:
		var found := ""
		for id in DuelCards.CARDS:
			var d: Dictionary = DuelCards.CARDS[id]
			if d.kind == "totem" and d.get("ascends_from", "") == want:
				found = id
				break
		if found == "":
			return ""
		want = found
	return want


static func copy_points(id: String) -> int:
	var tier := int(DuelCards.CARDS.get(id, {}).get("tier", 1))
	return COPY_POINTS[clampi(tier, 1, 4)]


static func store_needed(stage_done: int) -> int:
	return ASCEND_POINTS if stage_done == 0 else EXALT_POINTS

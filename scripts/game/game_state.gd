extends Node
## Autoload "Game": the player's profile, deck, collection, story flags and
## where they are in the world. Saved to user://save.json.

signal changed
## A god's or a person's opinion of the player moved (see Standing).
signal standing_changed(who: String, by: int, why: String)
## A part of the pack (pause menu) opened up for the first time (see unlock()).
signal feature_unlocked(feature: String)
## Shards came in from somewhere other than a duel's result screen (a side
## quest finished, a Sigilfall shard picked up, a spare copy turned in); the
## world's HUD says so ("+3 Shards").
signal shards_gained(amount: int, why: String)
## Crowns came into the purse from somewhere other than a duel's result screen
## (the world's HUD says "+5 crowns").
signal crowns_gained(amount: int, why: String)

const SAVE_PATH := "user://save.json"
const SETTINGS_PATH := "user://settings.json"
## 2: New Game starts with no cards; Bram hands over the first deck in Ashford.
const SAVE_VERSION := 2
## Parts of the pack that open up as the story goes (unlock()), and their names.
const FEATURES := {"deck": "Deck", "codex": "Codex"}

var player_name := "Ash"
var profile: Dictionary = {}
var starter := ""
var deck: Array = []            # card ids in the player's current deck
var collection: Dictionary = {} # card id -> count owned (including the deck)
var flags: Dictionary = {}
var area := "solhaven"
var spawn := "gate"
var play_seconds := 0.0
## cam_zoom: the world camera's zoom (World.zoom_setting(); 1 is the usual view).
var settings := {"music": 0.8, "sfx": 0.9, "text_speed": 1.0, "violence": "full", "cam_zoom": 1.0}
## v2 progress (see DuelRewards and "Duel Rules v2"): the player's v2 card
## collection, Sigil Rank, Seals, Codex, Resonance and Attunement.
var v2 := {}
## Direct nudges to how gods and people see the player, on top of what the
## story's flags already say (see Standing), and the reasons, oldest first.
var standing := {}
var standing_log: Array = []
## Things carried (item id -> count) and the equipment worn (slot -> item id).
var items := {}
var equipped := {}
## Parts of the pack the story has opened up (feature id -> true; see FEATURES).
var features := {}


func _ready() -> void:
	_setup_input()
	load_settings_only()
	Gfx.setup(get_tree())
	Sfx.watch_buttons(get_tree())   # (12 November: every button clicks)
	Ambience.start(get_tree())      # (...and each place has its own quiet bed of sound)


func _process(delta: float) -> void:
	play_seconds += delta


# ------------------------------------------------------------ new game ---

## starter_deck "" starts with no cards at all: New Game does that, and Bram
## hands over the first deck in Ashford (give_first_deck()).
## keep_progress: keep the v2 Rank, Codex, Resonance, cards and lessons
## already earned (the Prologue calls this again once the player picks Bram's deck).
func new_game(p_name: String, starter_deck: String = "", keep_progress := false) -> void:
	var kept := v2.duplicate(true) if keep_progress else {}
	player_name = p_name.strip_edges() if p_name.strip_edges() != "" else "Ash"
	starter = starter_deck
	profile = Lore.new_profile(player_name, "")
	var bonus: Dictionary = DuelCards.DECKS.get(starter_deck, SigilDB.DECKS.get(starter_deck, {})).get("attributes", {})
	for k in bonus:
		Lore.add_attribute(profile, k, int(bonus[k]))
	# The old-rules deck, still used by the Solhaven prototype's duels until
	# Chapter 1 moves to the v2 rules. Veilwild has no old version, so it
	# borrows the old Psychic deck.
	deck = SigilDB.card_list(starter_deck if SigilDB.DECKS.has(starter_deck) else "wren")
	collection = {}
	for id in deck:
		collection[id] = int(collection.get(id, 0)) + 1
	if not keep_progress:
		flags = {}   # the Prologue's choices in Ashford survive the deck choice
		standing = {}
		standing_log = []
		items = {}
		equipped = {}
		features = {}
	area = "solhaven"
	spawn = "gate"
	play_seconds = 0.0
	v2 = new_v2(starter_deck)
	if not kept.is_empty():
		for k in ["rank", "xp", "points", "banked", "target", "pool", "lessons", "conditions"]:
			if kept.has(k):
				v2[k] = kept[k]
		for id in kept.get("codex", {}):
			if not v2.codex.has(id) or String(kept.codex[id]) == "champion":
				v2.codex[id] = kept.codex[id]
		# cards already given (Bram's Spark deck) stay in the collection
		for id in kept.get("collection", {}):
			v2.collection[id] = int(v2.collection.get(id, 0)) + int(kept.collection[id])
		for id in kept.get("bonded", {}):
			v2.bonded[id] = true
	refresh_profile()
	changed.emit()


# ------------------------------------------------------------- v2 progress ---

## Fresh v2 progress: Bram's starter deck, Bonded (so every card answers at
## any Rank), Rank 1. With no deck ("") there are no cards at all.
static func new_v2(starter_deck: String) -> Dictionary:
	var v := {"rank": 1, "xp": 0, "points": 0, "seals": [], "convocation": false,
		"collection": {}, "bonded": {}, "codex": {}, "target": "", "target_chosen": false, "banked": {},
		"attune": {}, "stage": {}, "pool": 0, "deck": [], "shards": 0, "crowns": 0}
	if DuelCards.DECKS.has(starter_deck):
		v.deck = DuelCards.card_list(starter_deck)
		for id in v.deck:
			v.collection[id] = int(v.collection.get(id, 0)) + 1
			v.bonded[id] = true
			v.codex[id] = "seen"
	return v


func _v2() -> Dictionary:
	if v2.is_empty():
		v2 = new_v2(starter)
	return v2


# ------------------------------------------------------------- lessons ---

## Everything Bram has taught about duelling, in the order he said it, for
## the pause menu's How to Duel page: [{id, group, who, say}, ...].
func lessons() -> Array:
	var v := _v2()
	if not v.has("lessons"):
		v["lessons"] = []
	return v.lessons


func learned(id: String) -> bool:
	for l in lessons():
		if String(l.get("id", "")) == id:
			return true
	return false


## Keeps a lesson line (once per id).
func learn(id: String, group: String, who: String, text: String) -> void:
	if learned(id):
		return
	lessons().append({"id": id, "group": group, "who": who, "say": text})


## Conditions and boons the player has met (and had explained): their Codex entries.
func conditions_met() -> Dictionary:
	var v := _v2()
	if not v.has("conditions"):
		v["conditions"] = {}
	return v.conditions


func meet_condition(id: String) -> void:
	conditions_met()[id] = true


func rank() -> int:
	return int(_v2().rank)


func rank_cap() -> int:
	return DuelRewards.rank_cap(_v2().seals.size(), bool(_v2().convocation))


## Does this card answer the player at their Rank?
func card_answers(id: String) -> bool:
	var v := _v2()
	if v.bonded.has(id):
		return true
	var tier := int(DuelCards.CARDS.get(id, {}).get("tier", 1))
	return tier <= DuelRewards.tier_cap(int(v.rank))


## Every card the player could pour Resonance into right now: the ones they
## own fewest of first, then the cheapest.
func resonance_choices() -> Array:
	var v := _v2()
	var out := []
	for id in v.codex:
		if DuelRewards.eligible(id, int(v.rank), v.codex):
			out.append(id)
	out.sort_custom(func(a, b):
		var na := int(v.collection.get(a, 0))
		var nb := int(v.collection.get(b, 0))
		if na != nb:
			return na < nb
		if DuelRewards.card_cost(a) != DuelRewards.card_cost(b):
			return DuelRewards.card_cost(a) < DuelRewards.card_cost(b)
		return a < b)
	return out


## The player picks which card their Resonance builds towards.
func set_resonance_target(id: String) -> void:
	_v2().target = id
	_v2().target_chosen = true
	changed.emit()


## Records a won v2 duel: adds the cards seen to the Codex, pours the
## Resonance into the target card (crystallising it when full, overflow to
## the Attunement pool), adds Rank XP and puts the duel's crowns in the purse
## (`crowns_kind`: a DuelRewards.CROWNS key, "" for the opponent's usual).
## Returns what happened, for the result screen.
func record_win(game: DuelGame, me: int, opponent_kind: String, thick := false, ad := false, crowns_kind := "") -> Dictionary:
	var v := _v2()
	var seen_as := "champion" if opponent_kind in ["champion", "boss"] else "seen"
	for p in game.players:
		for id in p.played:
			if String(v.codex.get(id, "")) != "champion":
				v.codex[id] = seen_as
	var res := DuelRewards.resonance(game, me, opponent_kind, thick, ad)
	var out := add_resonance(int(res.total))
	out["resonance"] = res
	# some of the win spills over as Shards, kept for the player to spend
	# (never in the Prologue, which teaches the game: Ads.in_prologue())
	var spill := 0 if not flag("beat_hunter") else DuelRewards.shard_spill(int(res.total))
	v.shards = int(v.get("shards", 0)) + spill
	out["shards"] = spill
	# and a few crowns, by the kind of duel (none in the Prologue either)
	var gold := 0 if not flag("beat_hunter") else DuelRewards.duel_crowns(crowns_kind, opponent_kind, game, me)
	v["crowns"] = crowns() + gold
	out["crowns"] = gold
	# the story hands out the deeper duel's cards (Phase E): one the player
	# hasn't met comes into the Codex, from the pools this chapter has opened
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d:%d:%d" % [int(v.rank), int(v.xp), v.codex.size()])
	var g := DuelArchetypes.glimpse(v.codex, (v.seals as Array).size() + 1, int(v.rank), rng)
	if g != "":
		v.codex[g] = "seen"
	out["glimpsed"] = g
	return out


## Pours Resonance into the target card (crystallising it when full, overflow
## to the Attunement pool) and adds the same as Rank XP. Used by a won duel
## and by the advert that doubles a win. Returns what happened.
func add_resonance(amount: int) -> Dictionary:
	var v := _v2()
	var out := {"made": [], "overflow": 0, "rank_before": int(v.rank), "xp_before": int(v.xp), "amount": amount}
	if v.target == "" or not DuelRewards.eligible(String(v.target), int(v.rank), v.codex):
		var ch := resonance_choices()
		v.target = ch[0] if not ch.is_empty() else ""
		v.target_chosen = false
	out["target"] = v.target
	out["banked_before"] = int(v.banked.get(v.target, 0))
	if v.target == "":
		v.pool = int(v.pool) + amount
		out.overflow = amount
	else:
		var have := int(v.banked.get(v.target, 0)) + amount
		var cost := DuelRewards.card_cost(v.target)
		if have >= cost:
			v.collection[v.target] = int(v.collection.get(v.target, 0)) + 1
			out.made.append(v.target)
			v.banked.erase(v.target)
			v.pool = int(v.pool) + (have - cost)
			out.overflow = have - cost
			if not bool(v.get("target_chosen", false)):
				v.target = ""   # an automatic target moves on to the next card
		else:
			v.banked[v.target] = have
	out["banked_after"] = int(v.banked.get(v.target, 0))
	# Rank
	var cap := rank_cap()
	v.xp = int(v.xp) + amount
	var ups := 0
	while int(v.rank) < cap and int(v.xp) >= DuelRewards.xp_to_next(int(v.rank)):
		v.xp = int(v.xp) - DuelRewards.xp_to_next(int(v.rank))
		v.rank = int(v.rank) + 1
		v.points = int(v.points) + DuelRewards.POINTS_PER_RANK
		ups += 1
	out["rank_after"] = int(v.rank)
	out["xp_after"] = int(v.xp)
	out["xp_next"] = DuelRewards.xp_to_next(int(v.rank))
	out["capped"] = int(v.rank) >= cap
	out["ranks_gained"] = ups
	changed.emit()
	return out

# ------------------------------------------------------------- Shards ---
# A Shard is crystallised Resonance the player keeps and spends themselves,
# from the Codex (forge()). Duels spill a little (record_win), side quests
# give some once (set_flag), Sigilfall shards lie about the world once a day
# (collect_sigilfall, SigilShards), and spare copies with nothing left to
# feed turn into them (reabsorb). DuelRewards has the numbers.

func shards() -> int:
	return int(_v2().get("shards", 0))


## Adds Shards to the wallet. `why` (if any) is said by the world's HUD.
func add_shards(amount: int, why := "") -> void:
	if amount <= 0:
		return
	var v := _v2()
	v.shards = int(v.get("shards", 0)) + amount
	changed.emit()
	if why != "":
		shards_gained.emit(amount, why)


## Shards still needed to forge a copy of `id` (its cost less what's banked).
func forge_needed(id: String) -> int:
	var v := _v2()
	return maxi(0, DuelRewards.card_cost(id) - int(v.banked.get(id, 0)))


## Can Shards be poured into this card now? (The same cards a win can build
## towards: DuelRewards.eligible.)
func can_forge(id: String) -> bool:
	var v := _v2()
	return shards() > 0 and DuelRewards.eligible(id, int(v.rank), v.codex)


## Pours the player's Shards into `id`'s bank: only what it needs, the rest
## stays in the wallet. A full bank crystallises a copy. No Rank experience
## (that comes from duels). Returns {"poured", "made" ("" or the id), "banked", "cost"}.
func forge(id: String) -> Dictionary:
	var v := _v2()
	var out := {"poured": 0, "made": "", "banked": int(v.banked.get(id, 0)), "cost": DuelRewards.card_cost(id)}
	if not can_forge(id):
		return out
	var pour := mini(shards(), forge_needed(id))
	v.shards = shards() - pour
	var have := int(v.banked.get(id, 0)) + pour
	out.poured = pour
	if have >= int(out.cost):
		v.collection[id] = int(v.collection.get(id, 0)) + 1
		v.banked.erase(id)
		out.made = id
		out.banked = 0
		if String(v.target) == id and not bool(v.get("target_chosen", false)):
			v.target = ""   # an automatic target moves on to the next card
	else:
		v.banked[id] = have
		out.banked = have
	changed.emit()
	return out


## Shards left lying in the world after a Sigilfall: picks up the one at
## `spot` (a key unique to its area) if it's there today and the day's cap
## isn't reached. Returns the Shards gained (0 if none). They come back each
## day by the device's calendar.
func collect_sigilfall(spot: String, amount: int, today := "") -> int:
	if today == "":
		today = calendar_day()
	var v := _v2()
	var st: Dictionary = v.get("sigilfall", {})
	if String(st.get("day", "")) != today:
		st = {"day": today, "got": [], "total": 0}
	if (st.got as Array).has(spot):
		return 0
	var room := DuelRewards.SIGILFALL_DAILY_CAP - int(st.total)
	var n := mini(amount, room)
	if n <= 0:
		return 0
	(st.got as Array).append(spot)
	st.total = int(st.total) + n
	v["sigilfall"] = st
	add_shards(n, "Sigilfall")
	return n


## Is the Sigilfall shard at `spot` still there today (and is there room)?
func sigilfall_here(spot: String, today := "") -> bool:
	if today == "":
		today = calendar_day()
	var st: Dictionary = _v2().get("sigilfall", {})
	if String(st.get("day", "")) != today:
		return true
	return not (st.get("got", []) as Array).has(spot) and int(st.get("total", 0)) < DuelRewards.SIGILFALL_DAILY_CAP


## A side quest's flag has moved: if it just finished, its Shards (once).
func _quest_shards(key: String, value) -> void:
	var n := DuelRewards.quest_shards(key, value, String(flags.get("wager_" + key.trim_prefix("side_"), "")))
	if n <= 0:
		return
	var v := _v2()
	var paid: Dictionary = v.get("quest_shards", {})
	if paid.has(key):
		return
	paid[key] = n
	v["quest_shards"] = paid
	add_shards(n, "Story")


## The day by the device's calendar ("2026-11-05"): what the Sigilfall shards
## and Tamsin's counter come back by.
static func calendar_day() -> String:
	return Time.get_date_string_from_system()


# ------------------------------------------------------------- Crowns ---
# The money in the player's purse (5 November). Won story duels pay a few
# (record_win, DuelRewards.CROWNS), Tamsin's stall sells sealed caches for
# them (stall_caches, buy_cache), and the Temple's price and the Sergeant's
# fine in Solhaven's side stories are forty each.

func crowns() -> int:
	return int(_v2().get("crowns", 0))


## Puts crowns in the purse. `why` (if any) is said by the world's HUD.
func add_crowns(amount: int, why := "") -> void:
	if amount <= 0:
		return
	var v := _v2()
	v["crowns"] = crowns() + amount
	changed.emit()
	if why != "":
		crowns_gained.emit(amount, why)


## Takes crowns from the purse; false (and nothing taken) if there aren't enough.
func spend_crowns(amount: int) -> bool:
	if amount < 0 or crowns() < amount:
		return false
	_v2()["crowns"] = crowns() - amount
	changed.emit()
	return true


## Tamsin's counter today: [{"id", "sold"}], three sealed caches a day from the
## cards the story can hand out by now (DuelArchetypes.sealed_caches), stocked
## afresh each calendar day like the Sigilfall shards. Kept in the save, so the
## day's caches don't change when the game is closed and opened again.
func stall_caches(day := "") -> Array:
	if day == "":
		day = calendar_day()
	var v := _v2()
	var st: Dictionary = v.get("stall", {})
	if String(st.get("day", "")) != day:
		var rng := RandomNumberGenerator.new()
		rng.seed = hash("%s:%s:%d" % [day, player_name, v.codex.size()])
		var ids := DuelArchetypes.sealed_caches(v.codex, (v.seals as Array).size() + 1, int(v.rank), DuelRewards.CACHES_A_DAY, rng)
		var caches := []
		for id in ids:
			caches.append({"id": id, "sold": false})
		st = {"day": day, "caches": caches}
		v["stall"] = st
	return st.caches


## The crier's cache comes off today's counter; if the counter's sold out, one
## more from the same picker goes on it first (a card not already there).
func stall_one_more(day := "") -> void:
	var caches := stall_caches(day)
	var have := []
	for c in caches:
		if not bool(c.sold):
			return
		have.append(String(c.id))
	var v := _v2()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s:%s:more%d" % [String(v.stall.day), player_name, caches.size()])
	for id in DuelArchetypes.sealed_caches(v.codex, (v.seals as Array).size() + 1, int(v.rank), caches.size() + 1, rng):
		if not have.has(id):
			caches.append({"id": id, "sold": false})
			return


## Everything's dearer after the Trial (Tamsin: "Fame has a price, and I've
## just set it").
func stall_dearer() -> bool:
	return bool(flag("c6_done"))


## What the cache at `i` on today's counter costs (0 if there's none there).
func cache_price(i: int, day := "") -> int:
	var caches := stall_caches(day)
	if i < 0 or i >= caches.size():
		return 0
	return DuelRewards.cache_price(String(caches[i].id), stall_dearer())


## Buys the sealed cache at `i` on today's counter (`free`: the crier's cache,
## no crowns): the crowns come out of the purse and the card goes into the
## collection and the Codex, owned. Returns the card's id, or "" if it's
## sold already, not there, or the purse is short.
func buy_cache(i: int, free := false, day := "") -> String:
	var caches := stall_caches(day)
	if i < 0 or i >= caches.size() or bool(caches[i].sold):
		return ""
	var id := String(caches[i].id)
	if not free and not spend_crowns(DuelRewards.cache_price(id, stall_dearer())):
		return ""
	caches[i].sold = true
	var v := _v2()
	v.collection[id] = int(v.collection.get(id, 0)) + 1
	if not v.codex.has(id):
		v.codex[id] = "seen"
	changed.emit()
	return id


## Spends an attribute point on one attribute.
func spend_point(attribute: String) -> bool:
	var v := _v2()
	if int(v.points) <= 0 or int(profile.get("base", {}).get(attribute, 10)) >= 10:
		return false
	v.points = int(v.points) - 1
	Lore.add_attribute(profile, attribute, 1)
	refresh_profile()
	changed.emit()
	return true


## Recomputes the attributes duels use: earned, plus the patron's blessing,
## plus whatever equipment is worn (never above 10).
func refresh_profile() -> void:
	if profile.is_empty():
		return
	Lore.set_patron(profile, String(profile.get("patron", "")))
	var bonus := Items.gear_bonus(equipped)
	var attrs: Dictionary = profile.attributes
	for a in bonus:
		attrs[a] = mini(Items.ATTRIBUTE_CAP, int(attrs.get(a, 0)) + int(bonus[a]))


## True once the player has a full deck of their own to edit: Bram's full
## deck from the cellar (the Prologue's deck choice). The Spark deck he hands
## over before the Lantern Duel doesn't count: it can't be changed.
func has_deck() -> bool:
	return bool(flag("bram_deck")) or bool(flag("beat_hunter")) or area != "ashford"


## Bram's first deck (the Spark deck, before the Lantern Duel): the cards join
## the collection and become the player's deck, Bonded and in the Codex.
## Sets the flag "first_deck". The Deck and Codex tabs open with unlock().
func give_first_deck(cards: Array) -> void:
	var v := _v2()
	v.deck = []
	for id in cards:
		if not DuelCards.CARDS.has(id):
			push_warning("give_first_deck: no card '%s'" % id)
			continue
		v.deck.append(id)
		v.collection[id] = int(v.collection.get(id, 0)) + 1
		v.bonded[id] = true
		if not v.codex.has(id):
			v.codex[id] = "seen"
	set_flag("first_deck")


# ------------------------------------------------------------- features ---

## Opens a part of the pack for good ("deck" or "codex", see FEATURES). The
## world shows "New in your pack: ..." the first time. Returns true if it was new.
func unlock(feature: String) -> bool:
	var was := unlocked(feature)
	features[feature] = true
	if was:
		return false
	feature_unlocked.emit(feature)
	changed.emit()
	return true


## Has the story opened this part of the pack yet? Anyone who has Bram's
## full deck, or is past Ashford (old saves too), has them all.
func unlocked(feature: String) -> bool:
	return bool(features.get(feature, false)) or bool(flag("bram_deck")) or bool(flag("beat_hunter")) or area != "ashford"


# ------------------------------------------------------------- standing ---

## Nudges how a god or a person sees the player (Standing has the rest).
func shift_standing(who: String, by: int, why: String = "") -> void:
	if by == 0:
		return
	standing[who] = int(standing.get(who, 0)) + by
	standing_log.append({"who": who, "by": by, "why": why})
	standing_changed.emit(who, by, why)
	changed.emit()


# ---------------------------------------------------------------- items ---

func give_item(id: String, n: int = 1) -> void:
	items[id] = int(items.get(id, 0)) + n
	changed.emit()


## Wears a piece of equipment in its slot ("" to take that slot off).
func equip(slot: String, id: String) -> void:
	if id == "":
		equipped.erase(slot)
	elif Items.is_gear(id) and int(items.get(id, 0)) > 0 and String(Items.ITEMS[id].slot) == slot:
		equipped[slot] = id
	refresh_profile()
	changed.emit()


## Spare copies of a Totem: owned beyond the copies in the deck, never the last one.
func spare_copies(id: String) -> int:
	var v := _v2()
	var owned := int(v.collection.get(id, 0))
	var in_deck := 0
	for c in v.get("deck", []):
		if c == id:
			in_deck += 1
	return maxi(0, owned - maxi(1, in_deck))


## Re-absorbs spare copies of a Basic Totem into its Attunement store.
## Returns the Ascension card manifested, if the store filled.
func reabsorb(id: String, copies: int) -> String:
	var v := _v2()
	copies = mini(copies, spare_copies(id))
	if copies <= 0 or not DuelCards.is_basic_totem(id):
		return ""
	# a Totem with nothing left to manifest and fully Tempered: its spare
	# copies have nowhere to go, so they turn into Shards instead
	var spent := 0
	while spent < copies and spare_is_shards(id):
		v.collection[id] = int(v.collection[id]) - 1
		add_shards(DuelRewards.copy_shards(id))   # (the Codex says so itself)
		spent += 1
	copies -= spent
	if copies <= 0:
		return ""
	v.collection[id] = int(v.collection[id]) - copies
	v.attune[id] = int(v.attune.get(id, 0)) + copies * DuelRewards.copy_points(id)
	# Tempering (Phase C, Gary's rule): each copy re-absorbed marks the card
	# for good, three times at most: +20 Life, a kinder Fate, a new move
	var tm: Dictionary = v.get("temper", {})
	tm[id] = mini(3, int(tm.get(id, 0)) + copies)
	v["temper"] = tm
	return _try_manifest(id)


## True when a spare copy of this Basic Totem has nowhere left to go (no
## Ascension left to manifest and Tempered three times), so re-absorbing it
## gives Shards (DuelRewards.copy_shards).
func spare_is_shards(id: String) -> bool:
	var v := _v2()
	if not DuelCards.is_basic_totem(id):
		return false
	return DuelRewards.next_ascension(id, int(v.stage.get(id, 0))) == "" and temper_of(id) >= 3


## How many times a card has been Tempered (0 to 3).
func temper_of(id: String) -> int:
	return int(_v2().get("temper", {}).get(id, 0))


## Every Tempered card's marks, for a duel (DuelTotem.temper).
func temper_marks() -> Dictionary:
	return (_v2().get("temper", {}) as Dictionary).duplicate()


## Pours Attunement pool points (at half value) into a Totem's store.
func pour_pool(id: String, points: int) -> String:
	var v := _v2()
	points = mini(points, int(v.pool))
	if points <= 0:
		return ""
	v.pool = int(v.pool) - points
	v.attune[id] = int(v.attune.get(id, 0)) + int(points * DuelRewards.POOL_RATE)
	return _try_manifest(id)


func _try_manifest(id: String) -> String:
	var v := _v2()
	var done := int(v.stage.get(id, 0))
	var next := DuelRewards.next_ascension(id, done)
	if next == "":
		return ""
	var need := DuelRewards.store_needed(done)
	if int(v.attune.get(id, 0)) < need:
		changed.emit()
		return ""
	v.attune[id] = int(v.attune[id]) - need
	v.stage[id] = done + 1
	v.collection[next] = int(v.collection.get(next, 0)) + 1
	changed.emit()
	return next


## Earns a kingdom's Seal (raises the Rank cap).
func add_seal(kingdom: String) -> void:
	var v := _v2()
	if not v.seals.has(kingdom):
		v.seals.append(kingdom)
	changed.emit()


func flag(key: String, default = false):
	return flags.get(key, default)


func set_flag(key: String, value = true) -> void:
	var before = flags.get(key, null)
	flags[key] = value
	if key.begins_with("side_"):
		_quest_shards(key, value)
	if before == null or str(before) != str(value):
		var e := Standing.effect_of(key, value)
		if not e.is_empty() and not bool(e.get("quiet", false)):
			standing_changed.emit(String(e.who), int(e.by), String(e.why))
	changed.emit()


func add_card(id: String, n: int = 1) -> void:
	collection[id] = int(collection.get(id, 0)) + n
	changed.emit()


## A duellist profile for an NPC: attributes and patron for their AI.
static func npc_profile(npc_name: String, patron: String, bumps: Dictionary = {}) -> Dictionary:
	var p := Lore.new_profile(npc_name, patron)
	for k in bumps:
		Lore.add_attribute(p, k, int(bumps[k]))
	return p


# ---------------------------------------------------------------- save ---

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> bool:
	var data := save_data()
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_warning("Couldn't write the save file: %s" % error_string(FileAccess.get_open_error()))
		return false
	f.store_string(JSON.stringify(data, "\t"))
	return true


## Everything a save holds, as plain data.
func save_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"player_name": player_name,
		"profile": profile,
		"starter": starter,
		"deck": deck,
		"collection": collection,
		"flags": flags,
		"area": area,
		"spawn": spawn,
		"play_seconds": play_seconds,
		"settings": settings,
		"v2": v2,
		"standing": standing,
		"standing_log": standing_log,
		"items": items,
		"equipped": equipped,
		"features": features,
		"saved_at": Time.get_datetime_string_from_system(),
	}


func load_game() -> bool:
	return load_data(_read_save())


## Restores a save made by save_data() (read back from JSON).
func load_data(data: Dictionary) -> bool:
	if data.is_empty():
		return false
	player_name = data.get("player_name", "Ash")
	profile = data.get("profile", Lore.new_profile(player_name))
	# JSON turns ints into floats; tidy the attributes back into ints.
	for key in ["base", "attributes"]:
		var d: Dictionary = profile.get(key, {})
		for a in d:
			d[a] = int(d[a])
	starter = data.get("starter", "")
	deck = data.get("deck", [])
	collection = {}
	var c: Dictionary = data.get("collection", {})
	for k in c:
		collection[k] = int(c[k])
	flags = data.get("flags", {})
	area = data.get("area", "solhaven")
	spawn = data.get("spawn", "gate")
	play_seconds = float(data.get("play_seconds", 0.0))
	settings.merge(data.get("settings", {}), true)
	v2 = _ints(data.get("v2", {}))
	standing = _ints(data.get("standing", {}))
	standing_log = _ints(data.get("standing_log", []))
	items = _ints(data.get("items", {}))
	equipped = data.get("equipped", {})
	features = data.get("features", {})
	# Before version 2, New Game handed out Bram's Emberstorm deck at once. A
	# save still in Ashford, before Bram's first deck, starts with no cards now.
	if int(data.get("version", 1)) < 2 and area == "ashford" and not has_deck() and not flag("first_deck"):
		var fresh := new_v2("")
		for k in ["deck", "collection", "bonded", "codex"]:
			v2[k] = fresh[k]
		for k in fresh:
			if not v2.has(k):
				v2[k] = fresh[k]
	_fill_deck()
	refresh_profile()
	changed.emit()
	return true


## A save from before 30 December has a deck of thirty, and a full one's sixty
## now: it's made up with the rest of the deck Bram gave them, theirs to keep,
## whatever they'd changed in it left as it was. (Bram's starter box, twelve
## cards, isn't a full deck and isn't touched: `starter` is only set once one of
## his four is chosen.)
func _fill_deck() -> void:
	var mine: Array = v2.get("deck", [])
	if not DuelCards.DECKS.has(starter) or mine.is_empty() or mine.size() >= DuelRules.deck_size:
		return
	var whole := DuelCards.card_list(starter)
	for id in whole:
		var want := whole.count(id)
		if int(v2.collection.get(id, 0)) < want:
			v2.collection[id] = want
		v2.bonded[id] = true
		if not v2.codex.has(id):
			v2.codex[id] = "seen"
	var out := mine.duplicate()
	# (what the whole deck has more of than theirs, then anything of it, then
	# anything they own, as many as a deck may hold)
	var big := func(id: String) -> bool: return int(DuelCards.CARDS.get(id, {}).get("tier", 1)) >= 6
	for id in whole:
		if out.size() < DuelRules.deck_size and out.count(id) < whole.count(id) and not (big.call(id) and out.any(big)):
			out.append(id)
	for id in whole + v2.collection.keys():
		var d: Dictionary = DuelCards.CARDS.get(id, {})
		if d.is_empty() or big.call(id) or DuelCards.is_ascension(id):
			continue
		while out.size() < DuelRules.deck_size and out.count(id) < mini(int(v2.collection.get(id, 0)), int(DuelCards.TIER_MAX_COPIES[int(d.get("tier", 1))])):
			out.append(id)
	v2.deck = out if DuelCards.deck_problems(out).is_empty() else whole


## JSON turns every number into a float; turn whole numbers back into ints.
static func _ints(x):
	if x is Dictionary:
		var d := {}
		for k in x:
			d[k] = _ints(x[k])
		return d
	if x is Array:
		return x.map(func(e): return _ints(e))
	if x is float and x == floor(x):
		return int(x)
	return x


func load_settings_only() -> void:
	var data := _read_save()
	if not data.is_empty():
		settings.merge(data.get("settings", {}), true)
	if FileAccess.file_exists(SETTINGS_PATH):
		var f := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
		var parsed = JSON.parse_string(f.get_as_text()) if f != null else null
		if parsed is Dictionary:
			settings.merge(parsed, true)


## Has this player finished the Prologue (reached Solhaven) at least once, in
## any save? Kept in the settings, so a New Game afterwards knows it. (3
## December, Gary's yes to the story critic's Revisit: "The White Sky and the
## Prologue's films can't be skipped, even after they've been seen ...
## they become skippable only after the player has finished the Prologue
## once." Until then, since 16 November, none of it could be skipped ever.)
func prologue_finished() -> bool:
	return bool(settings.get("prologue_finished", false))


func mark_prologue_finished() -> void:
	if not prologue_finished():
		settings["prologue_finished"] = true
		save_settings()


## The tester's start (26 December, Gary: "can you give me a mac version that
## starts from waking in bed as im happy with the shard lands bit so dont need
## to check that anymore for errors or improvments"). On a device that has
## seen the Night of the White Sky through to its end (settings.seen_white_sky,
## which the memory sets as it closes), New Game opens on the hero waking in
## the attic, the memory left out: the title screen's New Game does that, with
## "New Game from the snow" under it for the whole of it (TitleScreen, Main).
## A device that has never seen the snow gets it, and one button, as ever.
## This is for building the game, not for players: theirs is the Skip once
## the Prologue's been finished (above). TESTER_START false before release:
## New Game is the snow for everyone again, and nothing else changes.
const TESTER_START := true

func new_game_at_waking() -> bool:
	return TESTER_START and bool(settings.get("seen_white_sky", false))


## Settings are also kept on their own, so they survive without a save game.
func save_settings() -> void:
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(settings, "\t"))


func save_summary() -> String:
	var data := _read_save()
	if data.is_empty():
		return ""
	var mins := int(float(data.get("play_seconds", 0)) / 60.0)
	return "%s  ·  %s  ·  %dh %02dm" % [data.get("player_name", "?"), String(data.get("area", "")).capitalize(), mins / 60, mins % 60]


func _read_save() -> Dictionary:
	if not has_save():
		return {}
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return {}
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		return parsed
	return {}


# --------------------------------------------------------------- input ---

func _setup_input() -> void:
	var keys := {
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"move_up": [KEY_W, KEY_UP],
		"move_down": [KEY_S, KEY_DOWN],
		"interact": [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER],
		# the second hand: pulling Corin out from under the cart (v7, P2)
		"pull": [KEY_F],
		"menu": [KEY_ESCAPE, KEY_TAB],
		# the camera in the world: + (the = key) and - on the main keys or the keypad
		"zoom_in": [KEY_EQUAL, KEY_KP_ADD],
		"zoom_out": [KEY_MINUS, KEY_KP_SUBTRACT],
	}
	for action in keys:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action, 0.2)
		for k in keys[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(action, ev)
	var pads := {
		"interact": JOY_BUTTON_A,
		"pull": JOY_BUTTON_X,
		"menu": JOY_BUTTON_START,
	}
	for action in pads:
		var ev := InputEventJoypadButton.new()
		ev.button_index = pads[action]
		InputMap.action_add_event(action, ev)
	var axes := {"move_left": [JOY_AXIS_LEFT_X, -1.0], "move_right": [JOY_AXIS_LEFT_X, 1.0],
		"move_up": [JOY_AXIS_LEFT_Y, -1.0], "move_down": [JOY_AXIS_LEFT_Y, 1.0],
		"zoom_in": [JOY_AXIS_RIGHT_Y, -1.0], "zoom_out": [JOY_AXIS_RIGHT_Y, 1.0]}
	for action in axes:
		var ev := InputEventJoypadMotion.new()
		ev.axis = axes[action][0]
		ev.axis_value = axes[action][1]
		InputMap.action_add_event(action, ev)
	# a pad's A presses whichever button has the keyboard focus (the title
	# screen's buttons, the notice's Continue), as Enter does
	var pad_ok := InputEventJoypadButton.new()
	pad_ok.button_index = JOY_BUTTON_A
	if not InputMap.action_has_event("ui_accept", pad_ok):
		InputMap.action_add_event("ui_accept", pad_ok)

class_name Pantheon
extends RefCounted
## Every god of Veyl the player could have heard of, the demigods they send and
## the few who keep the dead: whose house each belongs to, what they want, who
## they're kin to, who they stand with and who they stand against. The menu's
## Standing page is drawn from it (GodsPage: the family tree and the list).
##
## (29 December, Gary: "need to change to everyone going trying for the throne
## then a section underneath of additional gods/demi gods/deities and other
## celestial beings. Then the section for people and in fact would it be better
## to have it like a family tree so we can see what god deity etc is connected
## to who or against who".) The gods and their feuds are the pantheon doc's
## ("The Covenant War: the world, its gods, lore and rules", 4 November).
##
## Only what people say aloud is here. Kept out, for the story to tell: who
## really has Pyreholt, what Mirrin counted, what Solmaris hides, and Kaethis,
## who isn't shown at all until the story names it (`until`).

## The houses, in the order the tree has them, left to right.
const HOUSES := [
	["sun", "The Sun Court", "Light, law and the calendar. The Throne has been theirs for two thousand years."],
	["forge", "The Forge", "Fire, steel, coin and war."],
	["sky", "The Sky", "Storm, stars, wind and luck."],
	["deep", "The Deep", "The sea, the ice, and what lies under both."],
	["veil", "The Veil", "Night, secrets and the hunt."],
	["mire", "The Mire", "Sickbeds, and whoever sits beside them."],
	["hearth", "The Hearth", "Bread, home and harvest. They want to be fed and left alone."],
	["dead", "The Keepers of the Dead", "They take no side. They outlive them all."],
]

## What a god is after, highest first: the tree's rows and the list's sections.
const RANKS := {
	"throne": ["After the Throne", "Seven hold a kingdom each, and every one of them means to have the Throne when the year ends."],
	"seat": ["Want a kingdom of their own", "They hold nothing yet. In a Turning year, anyone's Seat can be taken."],
	"maker": ["Choose who sits there", "Great enough to try for it. They'd sooner own whoever wins."],
	"lesser": ["The old and local gods", "A trade, a valley, a season. These are who most people really pray to."],
	"demigod": ["Demigods", "A god's own power in one body. They come when a duellist calls them, once in a duel."],
	"apart": ["Apart from it all", "They want nothing from the Throne. They write down who gets it."],
	"faded": ["Forgotten", "Nobody living prays to them, or knows their names."],
}
const RANK_ORDER := ["throne", "seat", "maker", "lesser", "demigod", "apart", "faded"]

## kin: [who, what they are to this one]. likes / hates: ids.
const ALL := {
	# ------------------------------------------------------- after the Throne
	"solmaris": {"house": "sun", "rank": "throne", "wants": "To keep the Throne. She has held it for two thousand years, and she has never once raised her voice.",
		"likes": ["cael", "mirrin", "ysolde"], "hates": ["nocthra"]},
	"aldrith": {"house": "sun", "rank": "throne", "wants": "To win the Throne in a court of law. If it isn't written down, Ulmeth says, it didn't happen.",
		"likes": ["cael", "sephira", "mirrin"], "hates": ["oriel", "quillon"]},
	"pyrrhane": {"house": "forge", "rank": "throne", "wants": "The Throne he swears was stolen from him. He doesn't ask for things: he fights for them.",
		"likes": ["hethrin", "khoros"], "hates": ["vaelith", "vexa"]},
	"ixara": {"house": "sky", "rank": "throne", "wants": "The Throne, this year, by storm. The only one of the Seven who thinks any of this is fun.",
		"likes": ["lirael", "tibalt", "khoros"], "hates": ["orrun"]},
	"oriel": {"house": "sky", "rank": "throne", "wants": "The one future, in a thousand, where the Throne is won without a fight. Oriel is waiting for it.",
		"likes": ["aster", "elspet", "tollin"], "hates": ["aldrith"]},
	"vaelith": {"house": "deep", "rank": "throne", "wants": "To stop the clock. If the year never closes, the longest winter wins.",
		"kin": [["hrista", "Her daughter"]], "likes": ["hrista", "ondrel", "mirrin"], "hates": ["pyrrhane", "lirael"]},
	"nocthra": {"house": "veil", "rank": "throne", "wants": "Her turn. The Sun has had an Age, and hidden things are owed one.",
		"likes": ["quillon", "ruadh", "skarl", "vexa"], "hates": ["solmaris", "ysolde"]},
	# ------------------------------------------------- want a kingdom of their own
	"ysolde": {"house": "sun", "rank": "seat", "wants": "Everything out in the open. She has told the truth all her life and never been thanked for it.",
		"likes": ["solmaris", "mirrin", "quillon"], "hates": ["maerith", "nocthra"]},
	"hethrin": {"house": "forge", "rank": "seat", "wants": "The great forges of Pyreholt. They make his steel and leave his name off it.",
		"likes": ["sephira", "khoros", "orrun", "pyrrhane"], "hates": ["aster"]},
	"aster": {"house": "sky", "rank": "seat", "wants": "A Seat in the north, where the sky is clear, and a map of what happens next.",
		"likes": ["oriel", "lirael", "tibalt"], "hates": ["hethrin"]},
	"maerith": {"house": "deep", "rank": "seat", "wants": "Stormreach. Its fleet sails on her water and has never paid her for it.",
		"kin": [["ondrel", "Her husband, long drowned"], ["maud", "Her daughter"], ["thalassa", "Her own power, given a body"]],
		"likes": ["ondrel", "lirael", "tollin", "maud"], "hates": ["ysolde"]},
	"vexa": {"house": "mire", "rank": "seat", "wants": "To be prayed to when every other god has said no. A saint, she says, is only someone who stays at the bedside.",
		"likes": ["nocthra", "quillon", "ondrel"], "hates": ["verdanthe", "brannoc"]},
	"verdanthe": {"house": "hearth", "rank": "seat", "wants": "One kingdom, somewhere, that is fed. She doesn't argue. She waits for spring.",
		"likes": ["brannoc", "hollin", "maud", "elspet", "orrun"], "hates": ["vexa", "khoros"]},
	# ------------------------------------------------------ choose who sits there
	"cael": {"name": "Cael", "title": "the Oathbinder", "element": "spirit", "house": "sun", "rank": "maker",
		"wants": "Every word kept and every wager stood. The Covenant itself was written in his ink.",
		"likes": ["solmaris", "aldrith", "sephira"], "hates": ["tibalt", "weylin"]},
	"mirrin": {"name": "Mirrin", "title": "the Keeper of Hours", "element": "radiant", "house": "sun", "rank": "maker",
		"wants": "The hours to come out right. He keeps the Sun Court's calendar, and he looks tired.",
		"likes": ["solmaris", "aldrith", "ysolde"], "hates": []},
	"sephira": {"name": "Sephira", "title": "the Tally", "element": "metal", "house": "forge", "rank": "maker",
		"wants": "A god on the Throne who owes her. She lends to all of them, and she has never forgiven a debt.",
		"likes": ["cael", "hethrin"], "hates": ["ellowen", "brannoc"]},
	"khoros": {"name": "Khoros", "title": "the Red Drum", "element": "storm", "house": "forge", "rank": "maker",
		"wants": "A long year and a real war in it. He doesn't mind who wins.",
		"likes": ["ixara", "hethrin", "pyrrhane"], "hates": ["verdanthe", "elspet"]},
	"lirael": {"name": "Lirael", "title": "the Weaver of Winds", "element": "wind", "house": "sky", "rank": "maker",
		"wants": "Open roads, and the year over quickly. She carries everyone's letters and reads none of them.",
		"likes": ["aster", "ixara", "weylin", "sorrel"], "hates": ["vaelith"]},
	"ondrel": {"name": "Ondrel", "title": "the Drowned King", "element": "tide", "house": "deep", "rank": "maker",
		"wants": "His wife on a Seat, and his old kingdom back up out of the sea.",
		"kin": [["maerith", "His wife"]], "likes": ["maerith", "vexa", "tollin", "morrowen"], "hates": ["ysolde", "solmaris"]},
	# -------------------------------------------------------- old and local gods
	"tibalt": {"name": "Tibalt", "title": "the Gambler", "element": "astral", "house": "sky", "rank": "lesser",
		"wants": "One more throw. Every Fate roll in a duel is his, and every wager is sworn in his name.",
		"likes": ["aster", "ixara", "sorrel", "weylin"], "hates": ["cael"]},
	"sorrel": {"name": "Sorrel Quickstep", "title": "god of fiddles", "element": "wind", "house": "sky", "rank": "lesser",
		"wants": "The last song of the night, and to be gone before the sweeping up. Ned plays for him.",
		"likes": ["lirael", "tibalt", "ellowen", "brannoc"], "hates": ["cael", "vaelith"]},
	"hrista": {"name": "Hrista", "title": "of the Snows", "element": "frost", "house": "deep", "rank": "lesser",
		"wants": "First snow, frozen ponds and somebody to play with. She is older than she looks.",
		"kin": [["vaelith", "Her mother"]], "likes": ["vaelith", "maud", "sorrel"], "hates": ["pyrrhane", "brannoc"]},
	"quillon": {"name": "Quillon", "title": "the Rookfather", "element": "umbral", "house": "veil", "rank": "lesser",
		"wants": "Your news, before you've finished having it. He is fond of everyone and loyal to nobody.",
		"likes": ["nocthra", "ysolde", "vexa", "weylin"], "hates": ["aldrith"]},
	"ruadh": {"name": "Ruadh", "title": "of the Hunt", "element": "verdant", "house": "veil", "rank": "lesser",
		"wants": "A fair chase and a clean end to it. Huntmasters and bounty men pray to him.",
		"likes": ["nocthra", "skarl", "khoros"], "hates": ["elspet", "brannoc"]},
	"skarl": {"name": "Skarl", "title": "the Scavenger", "element": "void", "house": "veil", "rank": "lesser",
		"wants": "What's left in the Shardlands when the sky has finished falling. There is a hood, and nobody has seen what's in it.",
		"likes": ["nocthra", "ruadh", "ondrel"], "hates": ["ellowen", "elspet"]},
	"weylin": {"name": "Weylin", "title": "of the Crossroads", "element": "umbral", "house": "veil", "rank": "lesser",
		"wants": "A bargain. He never cheats, and he never warns you either.",
		"likes": ["nocthra", "lirael", "tibalt"], "hates": ["cael"]},
	"ellowen": {"name": "Ellowen", "title": "the Lantern Keeper", "element": "spirit", "house": "hearth", "rank": "lesser",
		"wants": "Everyone walked home, the dead as well. Ashford's Lantern Night is hers.",
		"likes": ["morrowen", "tollin", "brannoc", "verdanthe"], "hates": ["sephira", "skarl"]},
	"orrun": {"name": "Orrun", "title": "the Stone Warden", "element": "earth", "house": "hearth", "rank": "lesser",
		"wants": "Things left where he put them. Miners leave him the first stone they cut.",
		"kin": [["grondmaw", "His own power, given a body"]], "likes": ["hethrin", "verdanthe"], "hates": ["ixara"]},
	"brannoc": {"name": "Brannoc", "title": "the Hearthwarden", "element": "fire", "house": "hearth", "rank": "lesser",
		"wants": "The fire kept in and the door on the latch. Bram has kept his fire for twenty years.",
		"likes": ["verdanthe", "ellowen", "hollin", "maud"], "hates": ["sephira", "vexa", "khoros"]},
	"maud": {"name": "Maud", "title": "of the Millrace", "element": "tide", "house": "hearth", "rank": "lesser",
		"wants": "Water that works for its living. Tam says good morning to her every day.",
		"after": "Water that works for its living. Nobody says good morning to her now.",
		"kin": [["maerith", "Her mother"]], "likes": ["verdanthe", "brannoc", "maerith"], "hates": ["sephira"]},
	"hollin": {"name": "Hollin", "title": "of the Hedgerow", "element": "verdant", "house": "hearth", "rank": "lesser",
		"wants": "The barley in before the rain. He isn't much impressed by Ages. Hob swears by him.",
		"likes": ["verdanthe", "orrun", "elspet"], "hates": ["khoros", "vexa"]},
	"elspet": {"name": "Elspet", "title": "the Midwife", "element": "spirit", "house": "hearth", "rank": "lesser",
		"wants": "Every child breathing, and named. She knows what a birthmark means.",
		"likes": ["verdanthe", "oriel", "ellowen", "morrowen"], "hates": ["khoros", "vexa"]},
	# ------------------------------------------------------------------ demigods
	"dawnmane": {"name": "Dawnmane", "title": "the Sun Lion", "element": "radiant", "house": "sun", "rank": "demigod",
		"kin": [["solmaris", "Sent by"]], "wants": "He goes where Solmaris points him, and roars.", "likes": ["solmaris"], "hates": ["nocthra"]},
	"pyraxis": {"name": "Pyraxis", "title": "Heart of the Pyre", "element": "fire", "house": "forge", "rank": "demigod",
		"kin": [["pyrrhane", "Sent by"]], "wants": "To burn, and get up, and burn again.", "likes": ["pyrrhane"], "hates": ["vaelith"]},
	"somnara": {"name": "Somnyx", "title": "the Dreaming Veil", "element": "psychic", "house": "sky", "rank": "demigod",
		"kin": [["oriel", "Sent by"]], "wants": "Everyone asleep, and dreaming kindly.", "likes": ["oriel"], "hates": ["aldrith"]},
	"thalassa": {"name": "Thalassa", "title": "the Deep Mother", "element": "tide", "house": "deep", "rank": "demigod",
		"kin": [["maerith", "Sent by"]], "wants": "To hold what the sea has taken, and mend it.", "likes": ["maerith"], "hates": ["ysolde"]},
	"grondmaw": {"name": "Grondmaw", "title": "the Mountain's Heart", "element": "earth", "house": "hearth", "rank": "demigod",
		"kin": [["orrun", "Sent by"]], "wants": "To be left asleep. He gets up angry.", "likes": ["orrun"], "hates": ["ixara"]},
	# ------------------------------------------------------------- apart from it
	"morrowen": {"name": "Morrowen", "title": "the Keeper of the Dead", "element": "void", "house": "dead", "rank": "apart",
		"wants": "The account kept straight. Every soul is in her book, and no god alive can take one out.",
		"kin": [["herald", "Her witness"], ["tollin", "Her ferryman"]], "likes": ["tollin", "ellowen", "elspet", "cael"], "hates": []},
	"herald": {"name": "The Pale Herald", "title": "the Covenant's witness", "element": "void", "house": "dead", "rank": "apart",
		"wants": "To see it, and to say it. He names the champions when an Age turns.",
		"kin": [["morrowen", "He speaks for her"]], "likes": ["morrowen", "tollin"], "hates": []},
	"tollin": {"name": "Tollin", "title": "of the Last Bridge", "element": "tide", "house": "dead", "rank": "apart",
		"wants": "The toll, a coin or a name. He never speaks first.",
		"kin": [["morrowen", "He works for her"]], "likes": ["morrowen", "ellowen", "ondrel", "elspet"], "hates": ["sephira"]},
	# ----------------------------------------------------------------- not yet
	"kaethis": {"house": "dead", "rank": "apart", "until": "kaethis_named",
		"wants": "The one thing in Veyl that isn't written, written.", "likes": [], "hates": []},
	"harrow": {"name": "Old Harrow", "title": "of the First Furrow", "element": "earth", "house": "", "rank": "faded", "until": "faded_met", "wants": "To be remembered.", "likes": [], "hates": []},
	"oswin": {"name": "Oswin", "title": "the Unspoken", "element": "void", "house": "", "rank": "faded", "until": "faded_met", "wants": "Nothing he can say.", "likes": [], "hates": []},
	"caradoc": {"name": "Caradoc", "title": "the Last Spear", "element": "metal", "house": "", "rank": "faded", "until": "faded_met", "wants": "One more fight.", "likes": [], "hates": []},
}


static func has(id: String) -> bool:
	return ALL.has(id)


## May the player see this one yet?
static func known(id: String) -> bool:
	if not ALL.has(id):
		return false
	var u := String(ALL[id].get("until", ""))
	return u == "" or bool(Game.flag(u))


static func god_name(id: String) -> String:
	return String(Lore.GODS[id].name) if Lore.GODS.has(id) else String(ALL.get(id, {}).get("name", id.capitalize()))


## What they want; "after": what's said once Ashford has burned and Tam with it.
static func wants(id: String) -> String:
	var g: Dictionary = ALL[id]
	# (1 January, the critic's lore 3: it went by the Herald, so it was said in the tunnel, a minute before Tam's fall is seen)
	if g.has("after") and LedgerEntries.check(LorePages.AFTER):
		return String(g.after)
	return String(g.wants)


static func title(id: String) -> String:
	return String(Lore.GODS[id].title) if Lore.GODS.has(id) else String(ALL.get(id, {}).get("title", ""))


static func element(id: String) -> String:
	return String(Lore.GODS[id].element) if Lore.GODS.has(id) else String(ALL.get(id, {}).get("element", "any"))


static func house_name(key: String) -> String:
	for h in HOUSES:
		if h[0] == key:
			return h[1]
	return ""


## Everyone of a rank the player may see, in the order above.
static func of_rank(rank: String) -> Array:
	return ALL.keys().filter(func(id: String) -> bool: return ALL[id].rank == rank and known(id))


## How `a` stands with `b`: "kin", "friend", "foe" or "". A feud or a
## friendship either side tells of counts for both; a feud wins.
static func tie(a: String, b: String) -> String:
	if a == b or not ALL.has(a) or not ALL.has(b):
		return ""
	for pair in [[a, b], [b, a]]:
		for k in ALL[pair[0]].get("kin", []):
			if String(k[0]) == String(pair[1]):
				return "kin"
	if b in ALL[a].hates or a in ALL[b].hates:
		return "foe"
	if b in ALL[a].likes or a in ALL[b].likes:
		return "friend"
	return ""


## Everyone tied to `id` that way whom the player may see.
static func ties(id: String, how: String) -> Array:
	return ALL.keys().filter(func(o: String) -> bool: return known(o) and tie(id, o) == how)


## What `other` is to `id`, in words ("Her daughter"), or "".
static func kin_word(id: String, other: String) -> String:
	for k in ALL[id].get("kin", []):
		if String(k[0]) == other:
			return String(k[1])
	return ""


## Slips in the table: a name in a likes, hates or kin list that isn't anyone,
## or somebody listed as both a friend and an enemy (the tests').
static func problems() -> Array:
	var out := []
	for id in ALL:
		var g: Dictionary = ALL[id]
		if not RANKS.has(g.rank):
			out.append("%s has no such rank: %s" % [id, g.rank])
		if g.house != "" and house_name(g.house) == "":
			out.append("%s has no such house: %s" % [id, g.house])
		for o in Array(g.likes) + Array(g.hates) + Array(g.get("kin", [])).map(func(k: Array) -> String: return k[0]):
			if not ALL.has(o):
				out.append("%s is tied to nobody called %s" % [id, o])
		for o in g.likes:
			if o in g.hates or (ALL.has(o) and id in ALL[o].hates):
				out.append("%s likes %s, and they're enemies" % [id, o])
	return out

class_name LorePages
extends RefCounted
## The story behind everyone on the menu's Standing page (1 January 2027, Gary:
## "Under standing. You should be able to click to read the background and story
## of each character for those who are interested in lore"). A page each: the
## people, and every god in Pantheon. GodsPage shows it when one is tapped.
##
## A page is its paragraphs one after another, each [when, words] or [when, words,
## until]: shown once `when` holds and until `until` does, both in LedgerEntries'
## own terms ("" always; "flag"; "a | b"; "a & b"; "flag=word,word"). So a page
## grows as the story's told, and nothing is on it before the game has said it:
## Corin's page has the second sheet of his letter only once he's owned up to it.
## A paragraph still to come isn't shown, only that there's more (more()).
##
## Where the words are from. The people: the Prologue as the game plays it
## (Master Script v7, docs/script/v7_prologue.md), Chapter 1 and the side stories,
## and Morrowen's own lines (LedgerEntries.PEOPLE). The gods: Pantheon, the map's
## kingdoms (VeylMap) and the world doc ("The Covenant War: the world, its gods,
## lore and rules", 4 November). Kept out, as Pantheon keeps them out, for the
## story to tell: who really has Pyreholt, what Mirrin counted, what Solmaris
## hides, whose the faceless hunter was, who Bram served, and anything the doc
## only proposes about a kingdom the game hasn't been to. No god's face is
## described: Gary paints them.

## The Pale Herald has named the Champions (and him).
const HERALD := "pro_part=taproom,burning,cellar,that_day,reckoning,tunnel | pro_tunnel_done | arrived_thornwood | arrived_solhaven"
## He's been to Solhaven, where the seven Seats and who holds them are cut in stone.
const SEATS := "arrived_solhaven"
## Ashford's Reckoning has been.
const AFTER := "pro_part=cellar,tunnel | pro_tunnel_done | arrived_thornwood"

const PEOPLE := {
	"bram": [
		["", "Bram keeps the Crooked Lantern, the one roof in Ashford that Ironvault holds no paper on. He brought you up under it. The attic is yours, the cellar is where he taught you the rules of a duel, and you have been Sprout to him for as long as you can remember."],
		["", "He isn't from the valley, and he doesn't talk about where he is from. He wants your collar done up over the mark on your neck, every day, and a question about it gets you a barrel that wants moving."],
		["ash_tilly | has_lantern_moth", "Dead cards wake for you. They always have. It was Bram who taught you to laugh it off before anyone looked twice."],
		["first_deck", "He never let you have a deck of your own until the last Lantern Night of the Age. 'I always said: when you're ready.' Twelve old Sparks, out of a worn box from inside his coat."],
		["nell_bram_night", "Nell was there the night he came. He walked in off the Shards with the sky burning white behind him and you tucked inside his coat, and he paid for the inn with gold that smelled of ash. She has never asked him where he found you."],
		["bram_roof", "He paid Aurex Sterne for the inn in full the week he came down off the Shards: four thousand gold crowns, signed and sealed on a single page, before the son took the desk. 'Gold I bled for. Some debts you pay off in coin, Sprout. Some you carry around in your ribs until your knees give out.'"],
	],
	"corin": [
		["", "Maudie the baker's son, and your best friend. Ashford's best duellist, by his own account, and its loudest by anyone's. He calls you Sprout, the way Bram does."],
		["corin_letter", "He has a letter from the Guild of Notaries at Ironvault: a clerk's desk, his board, and a new wool coat that is his already. He goes in the spring, on the first cart out after the thaw. He put your name down as well, without asking. 'You'd have said no. You always say no.'"],
		["corin_sheet", "There's a second sheet to the letter that he took back before you could read it. 'There's a line on it I'd sooner say than have you read.'", "corin_truth"],
		["corin_truth", "The clerkship isn't for the warm rooms. His mam's note falls due in the spring, and two years clerking for the House writes it off. You're the only one he has told. Maudie thinks he wants to go."],
		["corin_ice", "When you were eight he went through the ice on the millpond, and you went in after him without taking your boots off. Bram tanned you for ruining them. All Corin remembers is a hand in black water that wasn't letting go. It took him twelve years to say thank you."],
		["corin_pond", "On the mill race wall he twisted the best button off his new coat and gave it to you. 'It's got five. It only needs four.' There's room on the cart when he goes. He only said it so he'd said it."],
	],
	"tam": [
		["", "Tam Hayes, Ashford's miller, and forty years married to Nell. He calls a River Hound down every morning to help him with the wheel. He used to carry you round the green on his shoulders on festival nights.", AFTER],
		[AFTER, "Tam Hayes was Ashford's miller, and forty years married to Nell. He called a River Hound down every morning to help him with the wheel. He used to carry you round the green on his shoulders on festival nights."],
		["tam_letter_seen | tam_told", "He couldn't read. Ironvault's letter sat in his apron until you read it to him: seventy crowns borrowed for seed, grown to four hundred in three winters, and due at midnight, or the wheel and the water went to the House. He made you promise not to tell Nell until the festival was over. He wanted her to have one warm evening first."],
		["tam_wheel", "You put your shoulder to the wheel beside him, and his River Hound came out and sat on your boot. 'She likes you. She doesn't like anybody.'"],
		["tam_bread", "On Lantern Night he gave you the first loaf off the stone, and told you how you used to pull his ears to steer. Left for the cider, right for the cakes."],
		[AFTER, "The evening after, he stood between Ironvault's Huntmaster and the inn and challenged the debt himself, and she set the stakes. Seventy crowns borrowed. Paid in full."],
	],
	"nell": [
		["", "Nell Hayes: forty years married to Tam the miller, and Ashford's oldest memory. She misses very little. Her knees gave up dancing years ago and her hands never did. She was playing cards before Bram knew which end of a deck to hold."],
		["ash_nell", "She knew about the bank's letter, and let Tam think she didn't. 'A man's pride is a heavy thing to carry on festival night.'"],
		["nell_bram_night", "She was there the night Bram walked in off the Shards with you inside his coat, and she has never asked him where he found you."],
		["clapped_first", "On Lantern Night she sent you to tell Tam she was waiting, and had no intention of waiting long. He took the hand without the stick. They danced badly, and you clapped first, so the green had to."],
	],
	"tilly": [
		["", "Seven years old, and never far behind you on the green. She'd say it's you that follows her."],
		["met_tilly | ash_tilly | has_lantern_moth", "Her father bought her a Lantern Moth from a merchant last winter: a Spark card, gone grey, that wouldn't wake for her or for anybody. She tried shaking it."],
		["ash_tilly | has_lantern_moth", "It woke for you. You touched the edge of the card and the moth went up round her head. 'Why does it only fly for you?' You didn't have an answer she believed."],
		["has_lantern_moth", "It went grey again for her, so she gave it to you, arms straight, not looking at it. A Spark goes grey for good, her father says, if it's kept from the one it likes. She means to visit it. Every day."],
	],
	"ned": [
		["", "Ashford's fiddler. He knows one reel, three ways, and he has played you home from the green since you could walk. Sorrel Quickstep is who he plays for: the last song of the night, and gone before the sweeping up."],
		["ned_verse", "The reel is as old as the Age. Somebody stood on the green and played it the last time the sky changed hands. It has a last verse that nobody sings now, and his gran wouldn't have it sung on a night like that one. Bad luck, she said, and never said for who. 'Seven at the table when the old sky's done, and a chair at the bottom for the one who owes none.'"],
	],
	"hob": [
		["", "A farmer, and not much impressed by Ages: the barley's in and the roof's patched, and if the Age wants to end, it can end tonight. He swears by Hollin of the Hedgerow. He has known you since you were no bigger than a cabbage."],
		["met_hob | hob_played | beat_hob | hob_basket", "He ploughed three Spark cards up with his cabbages this year, and can't think why. Corin won't play him any more. He says Hob's Sparks smell of cabbage. They do."],
	],
	"maudie": [
		["", "Corin's mam, and Ashford's baker. The festival loaves are hers, and she can tell her own by the crust. There's always a loaf put by for you. She won't say who by."],
		["corin_truth", "She has a note with Ironvault that falls due in the spring. She thinks Corin wants the city, the warm rooms and the desk, and she'll not stand in his way."],
	],
	"hendry": [
		["", "Clerk to the House of Ironvault for the valley. He was sent to count Ashford's roofs by daylight and be over the pass by dark, and he made it twenty-one. They told him Ashford would be quiet."],
		["hendry_inn", "The inn's paid, so he's not to count it. 'Lucky inn.'"],
		["hendry_gone", "He wished you a happy Lantern Night on his way out of the valley. Then he said he meant it."],
	],
	"hale": [
		["", "Warden of Solhaven's Golden Gate, in the Sun's white and gold. In the Turning year, by the Hierarch's order, the city admits sun-marked pilgrims and nobody else. He has his orders."],
		["beat_hale", "They sell painted marks in the Shardlands at a crown a dozen, so he tested yours in the Circle, and lowered his cards. 'Not paint.'"],
	],
	"wren": [
		["", "A thief in Solhaven. Nobody sends her: she goes where the money is. She had the blank card out of your pocket and ran you across the city with it, and found out in a dead-end alley that it bites."],
		["beat_wren", "She keeps her deals. Beaten, she told you what you're worth and how many people know it: ten thousand crowns, Ironvault's price."],
	],
	"refugees": [
		["", "Families from the burned villages, in a line on the road outside Solhaven's Golden Gate, their children asleep on the sacks. The gate is shut to anyone without the Sun's mark."],
	],
	"aldric": [
		["", "Ser Aldric Vane, Solhaven's Champion: he holds the Sun's Seat for Solmaris. He was the only one in his city who said he was sorry about Ashford."],
		["c4_done | beat_aldric", "His goddess hasn't spoken to him in a month."],
		["beat_aldric", "He lost his first Trial to you on the Sunspire, in front of his city, and fairly, as he'd promised. He gave you his Lion's light."],
	],
	"ysa": [
		["", "From the line at the gate, with her son Kit, who is six and has had a burn fever since the night the sky fell. She prays to Verdanthe, the Rootmother, and wears a green leaf."],
	],
	"anselm": [
		["", "He heals under the dyers' bridge in Solhaven, and all he asks for it is one word: the name of Ilvane, a god of people on the road at night, whom almost nobody remembers. He keeps Ilvane alive one word at a time."],
	],
	"fen": [
		["", "A Shardlander with a quick tongue. He sold the Unsworn's blessing at the fountain in Solhaven for a copper a time, with white on his hand, and put most of the money in the soup."],
	],
	"corvin": [
		["", "A priest of the Sun Temple in Solhaven. He smiles a great deal, and he smiles the whole time he's warning you."],
	],
}

const GODS := {
	# (What each wants is Pantheon's, and is on the page under this: it isn't said twice.)
	# ------------------------------------------------------- after the Throne
	"solmaris": [
		["", "The Age that's ending is named for her. Solhaven is hers: white walls, gold domes, and two thousand years of good harvests."],
		["", "She doesn't take. The Covenant lets a god ask, and nothing more, so she asks. She means to win the Turning and have another Age."],
		[HERALD, "Ser Aldric Vane holds her Seat."],
	],
	"aldrith": [
		["", "Ulmeth, the Runeweaver: the god of what is written down, of runes that bind and ledgers that prove. Glyphmere, the scholars' kingdom, is his."],
		["", "Precise, dry and unforgiving. Oriel's futures die on paper, which is the whole of the quarrel between them."],
		[HERALD, "Magister Tobias Crane holds Glyphmere for him."],
	],
	"pyrrhane": [
		["", "The Burning Crown: fire, and the Forge's own by birth. Pyreholt is his, a forge-fortress in a dead volcano that grows nothing and eats well by selling steel to every war in Veyl."],
		["", "Proud, blunt, and honest to a fault. He remembers a kindness for forty years and a slight for two thousand. Fire and ice: Vaelith is the one he can't abide."],
		[SEATS, "Warlord Vorn holds Pyreholt."],
	],
	"ixara": [
		["", "The Storm Herald: storm and wind, and the loudest of the Seven. A god who is announced by the weather. Stormreach, the sea power, is Ixara's kingdom."],
		["", "Quick, generous and reckless. Orrun the Stone Warden holds the one ground a storm can't move, and has never been forgiven for it."],
		[SEATS, "Captain Rook holds Stormreach."],
	],
	"oriel": [
		["", "The Dreaming Eye sees everything, and acts on almost none of it: a voice that answers questions you haven't asked yet. Somnara is Oriel's kingdom."],
		["", "Gentle, maddening and exact. Aster the Starwatcher is Oriel's one friend. Ulmeth, who writes things down and so fixes them, is the enemy."],
		[SEATS, "Sister Maelis holds Somnara."],
	],
	"vaelith": [
		["", "The Frost Queen: a queen of long winters, who thinks in centuries and finds the Turning year vulgar in its hurry. Hrimmark is hers, and Hrista of the Snows is her daughter."],
		["", "She never raises her voice. The cold does it for her. Winter is the one season that can wait for ever."],
		[SEATS, "King Eiran holds Hrimmark. There has been snow there at harvest, and the caravans are a week late. They say the boy-king's goddess has stopped minding the calendar."],
	],
	"nocthra": [
		["", "The Veiled Mother, and the other side of the coin from Solmaris for two thousand years. Where the Sun shines, the Veil keeps everything the Sun can't look at. Umbravel is hers."],
		["", "She keeps secrets because people need them kept, and she keeps them for ever. Quillon's rooks bring her the news. Ysolde, whose fire unveils, she can't forgive."],
		[SEATS, "Silk holds Umbravel for her."],
	],
	# ------------------------------------------------- want a kingdom of their own
	"ysolde": [
		["", "The Unveiling Flame. There are two fires in Veyl: Pyrrhane's, which burns, and hers, which shows what's hidden. Her cards turn a Ward face up."],
		["", "Sharp, bright and impatient. She stands with the Sun Court. Maerith, whose deep water hides things, is her rival."],
	],
	"hethrin": [
		["", "The Forgefather: a maker, who loves the made thing and has no opinion on what it's used for. Gruff, fair and exact, the god of guilds, proofs and warranties. Ironstone's Circle is his ground."],
		["", "He has no time for Aster. Forge smoke hides the stars."],
	],
	"aster": [
		["", "The Starwatcher: the god of charts, navigators and the long view. Calm, curious, unhurried, and honest about the odds."],
		["", "Oriel's friend, and no friend of Hethrin's."],
	],
	"maerith": [
		["", "The Tide Mother, a mother the way the sea is one: she gives everything, and takes it back. Tidegrove's Circle is her ground. Ondrel the Drowned King is her husband, and Maud of the Millrace her daughter."],
	],
	"vexa": [
		["", "The Plague Saint. Her sign is a serpent coiled round a censer, painted on doors the years the cough comes through. Pleasant, patient and amused."],
		["", "'I always stay.' Verdanthe is her oldest rival: blight and root. A warm kitchen is a cure, so she has no love for Brannoc either."],
	],
	"verdanthe": [
		["", "The Rootmother: the god of roots, bread, orchards and things that grow back. Broad, slow, warm, and not to be moved."],
		["", "She backs nobody for the Throne, and nothing of hers is sold to a war. The Hearth's gods are her own: Brannoc, Hollin, Maud, Elspet, Orrun."],
	],
	# ------------------------------------------------------ choose who sits there
	"cael": [
		["", "The Oathbinder: the god of oaths, sworn words and sealed pages. Severe, fair to the letter, and not known for his jokes."],
		["", "He doesn't want the Throne. He wants a Throne with a contract on it. Tibalt's wagers and Weylin's bargains are the same page to him, meant differently."],
	],
	"mirrin": [
		["", "The Keeper of Hours. Every bell and feast day in the Sun Court's calendar is his."],
	],
	"sephira": [
		["", "The Tally: the god of ledgers, coin and debt. Polite, and tireless."],
		["", "Ellowen, under whose lanterns the dead walk home with their debts behind them, and Brannoc, who feeds people for nothing, are the two she can't abide."],
	],
	"khoros": [
		["", "The Red Drum: the god of battle, sieges, and the drum that keeps a march in step. Cheerful, loyal, simple and terrible."],
		["", "The Hearth's gods, who count what a war costs, have no love for him."],
	],
	"lirael": [
		["", "The Weaver of Winds: the god of travellers, messengers, kites, roads, and good weather for a journey. Light, kind, forgetful, and never in one place."],
		["", "Snow on the roads at harvest is Vaelith's doing, and she hasn't forgiven it."],
	],
	"ondrel": [
		["", "The Drowned King. He held a Seat before the Covenant was written, and lost it to the sea. He rules the drowned now: slow, sorrowful and royal, and as patient as silt."],
	],
	# -------------------------------------------------------- old and local gods
	"tibalt": [
		["", "The Gambler: the god of dice, wagers, odds and the sworn bet. Generous, dishonest, and honest about it."],
		["", "Cael, who'd have every bet stood to the letter, is no friend of his."],
	],
	"sorrel": [
		["", "Sorrel Quickstep, the god of fiddles, dances and festivals. Never still, never serious, and always the first to leave."],
		["", "He gets on with Ellowen, whose festival it is, and with Brannoc, whose floor it is."],
	],
	"hrista": [
		["", "Hrista of the Snows, Vaelith's daughter: the god of sledges, frozen millponds, and the cold that's kind. Playful, and cruel by accident."],
	],
	"quillon": [
		["", "The Rookfather: the god of rooks, rumour, notice boards, and news that travels faster than horses."],
		["", "Talkative. Nocthra's eyes, and Ysolde's errand-boy when it suits him."],
	],
	"ruadh": [
		["", "Ruadh of the Hunt: the god of hounds and the chase. Fierce, and without malice. The hunt is the hunt."],
	],
	"skarl": [
		["", "The Scavenger, the god of the Shardlands: black glass, craters, salvage, and whatever hunts in a storm. The card-hunters who comb the craters pray to him."],
		["", "Silent, patient and hungry."],
	],
	"weylin": [
		["", "Weylin of the Crossroads: the god of bargains, choices, and the price of a short cut. Charming, and fair."],
	],
	"ellowen": [
		["", "The Lantern Keeper: the god of lanterns, roads home, and the dead who walk them. She isn't afraid of the dead."],
		["", "The green at Ashford is her ground. Its Great Lantern is lit only when an Age ends."],
	],
	"orrun": [
		["", "The Stone Warden: the old god of quarries, cairns and boundary stones. Slow, silent, and as honest as a wall."],
		["", "He holds the one ground Ixara's storms can't move."],
	],
	"brannoc": [
		["", "The Hearthwarden: the god of inns, bread, guests, and the fire that's never let go out. Hospitable, nosy, and fierce about his roof."],
		["", "The gods who empty inns are the ones he can't abide: Sephira, Vexa and Khoros."],
	],
	"maud": [
		["", "Maud of the Millrace, the Tide Mother's daughter: the god of mills, millwheels and weirs. Small, tireless, and bad-tempered when idle."],
		["ash_tam | tam_letter_seen | tam_wheel", "Since the Sigilfall up in the Shardlands, Tam's stream has run cold and dark, and his wheel grinds slow.", AFTER],
	],
	"hollin": [
		["", "Hollin of the Hedgerow: the god of hedges, orchards, barley, and the harvest got in. Practical and dry."],
	],
	"elspet": [
		["", "The Midwife: the god of births, names and first breaths. Kind and blunt, and frightened of nothing but a child's silence."],
	],
	# ------------------------------------------------------------------ demigods
	"dawnmane": [
		["", "The Sun Lion. A demigod is a god's own power in one body: it comes when a duellist calls it, once in a duel. Dawnmane is Solmaris's."],
	],
	"pyraxis": [
		["", "Heart of the Pyre: Pyrrhane's own fire, given a body."],
	],
	"somnara": [
		["", "The Dreaming Veil: Oriel's own power, given a body."],
	],
	"thalassa": [
		["", "The Deep Mother: Maerith's own power, given a body."],
	],
	"grondmaw": [
		["", "The Mountain's Heart: Orrun's own power, given a body."],
	],
	# ------------------------------------------------------------- apart from it
	"morrowen": [
		["", "The Keeper of the Dead. Dry, exact, not unkind, and never on anyone's side. She outlives them all."],
		["", "She wants nothing from the Throne. She writes down who gets it. The Ledger in your menu is hers, and so is the voice it's written in."],
	],
	"herald": [
		["", "The Covenant's witness. He speaks for Morrowen: what the Covenant gives him to say, and nothing else."],
		[HERALD, "At the dawn after the Age turned he stood on Ashford's green and counted the holders of the seven Seats. Then the Covenant gave him an eighth to name."],
	],
	"tollin": [
		["", "Tollin of the Last Bridge: the god of the crossing, the ferry and the last bridge. He works for Morrowen."],
	],
	# ----------------------------------------------------------------- not yet
	"kaethis": [
		["", "The Hand Before."],
	],
	"harrow": [
		["", "Old Harrow, of the First Furrow. Nobody living prays to him."],
	],
	"oswin": [
		["", "Oswin, the Unspoken: a god of the things nobody says."],
	],
	"caradoc": [
		["", "Caradoc, the Last Spear. A war god whose war ended a long time ago."],
	],
}


static func _rows(id: String) -> Array:
	return PEOPLE.get(id, GODS.get(id, []))


static func has(id: String) -> bool:
	return not _rows(id).is_empty()


## Their page as it stands now: its paragraphs, in order.
static func page(id: String) -> Array:
	var out := []
	for r: Array in _rows(id):
		if LedgerEntries.check(String(r[0])) and not (r.size() > 2 and LedgerEntries.check(String(r[2]))):
			out.append(String(r[1]))
	return out


## Is there something on their page the story hasn't told yet?
static func more(id: String) -> bool:
	for r: Array in _rows(id):
		if not LedgerEntries.check(String(r[0])) and not (r.size() > 2 and LedgerEntries.check(String(r[2]))):
			return true
	return false


## Morrowen's own line on somebody, as her Ledger has it now ("" for a god, or
## somebody she hasn't written up).
static func ledger_line(id: String) -> String:
	for p: Dictionary in LedgerEntries.PEOPLE:
		if String(p.id) == id:
			var said := ""
			for l: Array in p.lines:
				if LedgerEntries.check(String(l[0])):
					said = String(l[1])
			return said
	return ""


## Slips in the tables (the tests'): a page for nobody, somebody with no page,
## a paragraph with no words.
static func problems() -> Array:
	var out := []
	for id in PEOPLE:
		if not Standing.PEOPLE.has(id):
			out.append("a page for nobody on the People page: %s" % id)
	for id in Standing.PEOPLE:
		if not PEOPLE.has(id):
			out.append("%s has no page" % id)
	for id in GODS:
		if not Pantheon.ALL.has(id):
			out.append("a page for no god: %s" % id)
	for id in Pantheon.ALL:
		if not GODS.has(id):
			out.append("%s has no page" % id)
	for id in PEOPLE.keys() + GODS.keys():
		for r: Array in _rows(id):
			if r.size() < 2 or String(r[1]).strip_edges() == "":
				out.append("%s has a paragraph with no words" % id)
	return out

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
##
## Read the same day by the story critic, who hadn't seen it written
## (docs/critic/reviews/2027-01-01-lore.md): its 23 musts are in (a paragraph
## shown before the game had said it, a line said on one answer only, four
## pages wrong the moment they could be read, four gods given a "he" Pantheon
## doesn't give them). Its 17 on the voice wait for Gary.

## The Pale Herald has named the Champions (and him).
const HERALD := "pro_part=taproom,burning,cellar,that_day,reckoning,tunnel,look_back | pro_tunnel_done | arrived_thornwood | arrived_solhaven"
## He's been to Solhaven, where the seven Seats and who holds them are cut in stone.
const SEATS := "arrived_solhaven"
## Ashford's Reckoning has been, and Tam's fall has been seen.
const AFTER := "pro_part=cellar,tunnel,look_back | pro_tunnel_done | arrived_thornwood"
## He's woken after midnight, and Bram has told him some of it.
const TOLD := "pro_part=dawn,taproom,burning,cellar,that_day,reckoning,tunnel,look_back | pro_tunnel_done | arrived_thornwood | arrived_solhaven"
## He's left Ashford.
const GONE := "pro_tunnel_done | arrived_thornwood | arrived_solhaven"

const PEOPLE := {
	"bram": [
		["", "Bram keeps the Crooked Lantern, the one roof in Ashford that Ironvault holds no paper on. He brought you up under it. The attic is yours, the cellar is where he taught you the rules of a duel, and you have been Sprout to him for as long as you can remember.", GONE],
		[GONE, "Bram kept the Crooked Lantern for twenty years, the one roof in Ashford that Ironvault held no paper on, and brought you up under it. The attic was yours, the cellar was where he taught you the rules of a duel, and you're Sprout to him still."],
		["", "He tells it in one breath: he found you in the snow, out in the Shardlands, and carried you home inside his coat. What he was doing out there he has never said. He wants your collar done up over the mark on your neck, every day, and he has never said why.", TOLD],
		[TOLD, "Twenty years he told you he found you in the snow. 'That's true. It just isn't all of it.' The collar, the cellar, keeping your head down: none of it was manners. It was so nobody would ever come looking for you."],
		[TOLD, "'Innkeeping was a coat I put on. So's the name. But keeping you safe... that was the truest thing I've ever done.'"],
		["ash_tilly | has_lantern_moth", "Dead cards wake for you. They always have. It was Bram who taught you to laugh it off before anyone looked twice."],
		["first_deck", "He never let you have a deck of your own until the last Lantern Night of the Age. 'I always said: when you're ready.' Twelve old Sparks, out of a worn box from his apron pocket."],
		["nell_bram_night", "Nell was there the night he came, with the sky burning white behind him. The gold he paid for the inn with smelled of ash, she says. She has never asked him where he found you."],
		["bram_roof", "He paid Aurex Sterne for the inn in full the week he came down off the Shards: four thousand gold crowns, signed and sealed on a single page, before the son took the desk. 'Gold I bled for. Some debts you pay off in coin, Sprout. Some you carry around in your ribs until your knees give out.'"],
		["bram_deck", "'I lived by a deck once, up and down the kingdoms. I'm not proud of all of it.' In a shelter under the Thornwood he set four worn deck-boxes on the table and let you choose one."],
		["c2_done", "In Solhaven he spent the last of his money on a battered wagon with a lamp hook, and a mule called Turnip. He hung a lamp on the hook and lit it. 'The Crooked Lantern.'"],
	],
	"corin": [
		["", "Maudie the baker's son, and your best friend. The loudest man in Ashford, by anyone's account. He calls you Sprout, the way Bram does."],
		["corin_letter", "He has a letter from the Guild of Notaries at Ironvault: a clerk's desk, his board, and a new coat he says is his already. He goes in the spring, on the first cart out after the thaw. And he put your name down as well. 'One more thing, and you can hit me for it.'"],
		["corin_sheet", "You read the first sheet. Two years, from the thaw. The coat is to be paid for out of his wages, and he is to bring his own hand and swear it to the House."],
		["corin_sheet", "The terms are on a second sheet, and he kept that one. 'There's a line on it I'd sooner say than have you read.'", "corin_truth"],
		["corin_truth", "His mam's note falls due in the spring, and two years clerking for the House writes it off. That's the clerkship. He asked you not to tell her."],
		["corin_ice", "When you were eight he went through the ice on the millpond, and you went in after him without taking your boots off. Bram tanned you for ruining them. All Corin remembers is a hand in black water that wasn't letting go. It took him twelve years to say thank you."],
		["corin_pond & !corin_ice", "When you were eight he went through the ice, and you went in after him, boots and all. All he remembers is your hand, not letting go. He had never said thank you."],
		["corin_pond", "On the mill-race wall he twisted the best button off his new coat and gave it to you. 'It's got five. It only needs four.' There's room on the cart when he goes. He only said it so he'd said it."],
		["ash_marked", "At midnight the sky tore open and a cart came down across his leg. You got him out from under it. Then he watched the white card come down to you and nobody else. 'It came to you. It just came to you.'"],
		[GONE, "He came up the hill after you, limping, and saw the button in your hand. 'Sell it, I said. Don't you dare sell it.' He means to take the clerkship after all, and find out how to make the House answer for Ashford. 'You get clear. I'll see you in the city.'"],
	],
	"tam": [
		["", "Tam Hayes, Ashford's miller, and forty years married to Nell. He calls a River Hound down every morning to help him with the wheel. He used to carry you round the green on his shoulders on festival nights.", AFTER],
		[AFTER, "Tam Hayes was Ashford's miller, and forty years married to Nell. He called a River Hound down every morning to help him with the wheel. He used to carry you round the green on his shoulders on festival nights."],
		["tam_letter_seen | tam_told", "Ironvault's letter went round in his pocket all day like it was hot, until you read it to him: seventy crowns borrowed for seed, grown to four hundred in three winters, and due at midnight, or the wheel and the water go to the House. You promised not to tell Nell until the festival was over."],
		["tam_wheel", "You called your Brookfin into his race beside his River Hound, and the wheel turned. She came out, shook herself, and sat on your boot. 'She likes you. She doesn't like anybody.'"],
		["tam_bread", "On Lantern Night he gave you the first loaf off the stone, and told you how you used to pull his ears to steer. Left for the cider, right for the cakes."],
		[AFTER, "The evening after, he stood between Ironvault's Huntmaster and the inn and challenged the debt himself, and she set the stakes. Seventy crowns borrowed. Paid in full."],
	],
	"nell": [
		["", "Nell Hayes: forty years married to Tam the miller, and Ashford's oldest memory. She misses very little. Her knees gave up dancing years ago and her hands never did. She was playing cards before Bram knew which end of a deck to hold."],
		["nell_letter", "She told you she knew about the bank's letter, and that Tam thought she didn't. 'A man's pride is a heavy thing to carry on festival night.'"],
		["nell_bram_night", "She was there the night Bram walked in off the Shards with you inside his coat, and she has never asked him where he found you."],
		["clapped_first", "On Lantern Night she sent you to tell Tam she was waiting, and had no intention of waiting long. He took the hand without the stick. They danced badly, and you clapped first, so the green had to."],
	],
	"tilly": [
		["", "Seven years old, and never far behind you on the green. She'd say it's you that follows her."],
		["met_tilly | ash_tilly | has_lantern_moth", "Her father bought her a Lantern Moth from a merchant last winter: a Spark card, gone grey, that wouldn't wake for her or for anybody. Even Tam couldn't wake it."],
		["ash_tilly | has_lantern_moth", "It woke for you. You touched the edge of the card and the moth went up round her head. 'Why does it only fly for you?' You didn't have an answer she believed."],
		["has_lantern_moth", "It went grey again for her, so she gave it to you, arms straight, not looking at it. A Spark goes grey for good, her father says, if it's kept from the one it likes. She means to visit it. Every day."],
	],
	"ned": [
		["", "Ashford's fiddler. He knows one reel, three ways, and he has played you home from the green since you could walk. Sorrel Quickstep is who he plays for: the last song of the night, and gone before the sweeping up."],
		["ned_verse", "The reel is as old as the Age. Somebody stood on the green and played it the last time the sky changed hands. It has a last verse that nobody sings now, and his gran wouldn't have it sung on a night like that one. Bad luck, she said, and never said for who. 'Seven at the table when the old sky's done, and a chair at the bottom for the one who owes none.'"],
	],
	"hob": [
		["", "A farmer, and not much impressed by Ages: the barley's in and the roof's patched, and if the Age wants to end, it can end tonight. He swears by Hollin of the Hedgerow. He has known you since you were no bigger than a cabbage."],
		["met_hob | hob_played | beat_hob", "He ploughed three Spark cards up with his cabbages this year, and can't think why."],
		["hob_played | beat_hob", "Corin won't play him any more. He says Hob's Sparks smell of cabbage. They do."],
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
		["", "Warden of Solhaven's Golden Gate, in the Sun's white and gold. In the Turning year, by the Hierarch's order, the city admits sun-marked pilgrims and nobody else.", "hales_orders_begun & !side_hale=won"],
		["hales_orders_begun & !side_hale=won", "He was Warden of Solhaven's Golden Gate, in the Sun's white and gold, under the Hierarch's order to admit sun-marked pilgrims and nobody else."],
		["beat_hale", "They sell painted marks in the Shardlands at a crown a dozen, so he tested yours in the Circle, and lowered his cards. 'Not paint.'"],
		["gate=all", "'The Hierarch's orders are—' You held his eye. 'Open it. All the way.' Then, quietly: 'Get them off the road before His Grace is up.'"],
		["gate=children", "'That's my limit, and it's past the Hierarch's.'"],
		["gate=shut", "'Don't thank me. Thank whatever chose you. I've my orders.'"],
	],
	"wren": [
		["", "A thief in Solhaven. Nobody sends her: she goes where the money is. She had the blank card out of your pocket and ran you across the city with it, and found out in a dead-end alley that it bites."],
		["beat_wren", "She keeps her deals. Beaten, she told you what you're worth and how many people know it: ten thousand crowns, Ironvault's price."],
	],
	"refugees": [
		["", "Families from the villages that burned the night the sky fell. They had waited two days on the road outside Solhaven's Golden Gate, their children asleep on the sacks, while the pilgrims went through. 'We pray to the Rootmother where we're from. Seems that's the wrong god this year.'"],
		["gate=all", "Hale opened it all the way, and the line poured through. A woman with a sleeping boy stopped in front of you and asked your name. 'I'll teach it to the boy.'"],
		["gate=children", "Hale let the children through, and one grown-up with each: a third of the line. The rest watched them go. 'That's my sister's girl. Go on, love. Go on.'"],
		["beat_aldric & gate=all", "On the Sunspire they had the cheap seats at the very top. When you won they were on their feet, shouting your name. Nobody else joined them. Nobody stopped them."],
		["beat_aldric & gate=children", "When you won on the Sunspire, a handful of children high in the stands shouted your name until somebody hushed them."],
	],
	"aldric": [
		["", "Ser Aldric Vane holds the Sun's Seat for Solmaris."],
		["c4_done", "In the Sun Court, when the Hierarch had asked for your card and been refused, it was Ser Aldric who stepped forward. 'Then let the Unsworn be tested, honestly.' On the steps afterwards he said he'd seen your eyes change, and walked away before you could answer."],
		["beat_aldric", "'Whatever you are, I'll fight you fairly. It's the only promise anyone can make in this circle.' He kept it."],
		["beat_aldric", "The Hierarch left without entering your name, so Ser Aldric did it himself, with the seal off his own belt. 'A Champion of the Court can enter a name as well as a Hierarch can.'"],
		["beat_aldric", "'She'll know of this before the sun sets. Not from me. She'd have to ask.'"],
	],
	"ysa": [
		["", "From the line at Solhaven's gate. When you met her she was kneeling by her son Kit, who is six and had a burn fever from the night the sky fell. She had a green leaf on a string at her throat: the Rootmother's. The Temple wanted forty crowns to heal him, or an oath to the Sun and a copper."],
		["", "'You're the Unsworn. You don't kneel to anyone. So tell me. Should I?'"],
		["side_mercy=swore,her_choice", "Next day Kit was well. She thanked you, and didn't look you in the eye."],
		["side_mercy=paid", "The healer came back and counted the crowns twice."],
		["side_mercy=anselm_won,anselm_lost,anselm_fine", "'One name. The Rootmother won't mind. She's not here.'"],
	],
	"anselm": [
		["", "'If you're the Guard, I'm nearly done. If you're not, sit down, you're in my light.' You found him under the dyers' bridge in Solhaven, grey and thin, binding a docker's hand."],
		["", "'Four hundred years ago she had a shrine in every town. Now she has me, and about three hundred people who still say her name. When nobody says it, she's gone.'"],
		["side_mercy=anselm_won,anselm_fine", "'She's a little brighter. Can you see? You don't owe her anything for it. That's rather the point of her.'"],
	],
	"fen": [
		["", "A Shardlander on the rim of the fountain in Solhaven, with a white mark painted on his neck, touching foreheads for a copper each. 'Owe nothing! Kneel to nobody!' When he saw your collar he told the crowd you were his apprentice."],
		["", "Most of the coppers went into a soup pot for the refugees. 'Soup's dear.' A man in the line told you that when Fen touched his forehead he felt like nobody owned him, just for a minute. He'd pay a copper for that again."],
	],
	"corvin": [
		["", "A priest of the Sun Temple in Solhaven. He smiles a great deal, and he smiles the whole time he's warning you."],
	],
}

const GODS := {
	# (What each wants is Pantheon's, and is on the page under this: it isn't said twice.)
	# ------------------------------------------------------- after the Throne
	"solmaris": [
		["", "The Age that's ending is hers. So is Solhaven: white walls, gold domes, and two thousand years of good harvests.", HERALD],
		[HERALD, "The Age that has just ended was hers. Solhaven is hers still: white walls, gold domes, and two thousand years of good harvests."],
		[HERALD, "Ser Aldric Vane holds her Seat."],
		["c4_done", "In the Sun Court she stopped the light and spoke to you alone, quietly. What she wants from you she can't take: the Covenant lets her ask, and nothing more. So she offered. The card, freely given, and Ashford stands again by the next new moon: every roof, every note paid, the mill turning. She can't give you back the miller."],
	],
	"aldrith": [
		["", "What is written down is Ulmeth's: runes that bind, and ledgers that prove. So is Glyphmere, the scholars' kingdom."],
		["", "Precise, dry and unforgiving. Oriel's futures die on paper, which is the whole of the quarrel between them."],
		[HERALD, "Magister Tobias Crane holds Glyphmere."],
	],
	"pyrrhane": [
		["", "Fire, and the Forge's own by birth. Pyreholt is his."],
		["", "Proud, blunt, and honest to a fault. He remembers a kindness for forty years and a slight for two thousand. Fire and ice: he can't abide Vaelith."],
		[SEATS, "Warlord Vorn holds Pyreholt."],
	],
	"ixara": [
		["", "The Storm Herald: storm and wind, and the loudest of the Seven. A god who is announced by the weather. Stormreach, the sea power, is Ixara's kingdom."],
		["", "Quick, generous and reckless. Orrun the Stone Warden holds the one ground a storm can't move, and has never been forgiven for it."],
		[SEATS, "Captain Rook holds Stormreach."],
	],
	"oriel": [
		["", "The Dreaming Eye sees everything, and acts on almost none of it: a voice that answers questions you haven't asked yet. Somnara is Oriel's kingdom."],
		["", "Gentle, maddening and exact. Aster the Starwatcher is Oriel's friend. Ulmeth, who writes things down and so fixes them, is the enemy."],
		[SEATS, "Sister Maelis holds Somnara."],
	],
	"vaelith": [
		["", "The Frost Queen: a queen of long winters, who thinks in centuries and finds the Turning year vulgar in its hurry. Hrimmark is hers, and Hrista of the Snows is her daughter."],
		["", "She never raises her voice. The cold does it for her. Winter is the one season that can wait for ever."],
		[SEATS, "King Eiran holds Hrimmark."],
		["met_tamsin", "In Solhaven they say the Hrimmark caravan is a week late: snow, at harvest. They say the boy-king's goddess has stopped minding the calendar."],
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
		["", "The Plague Saint. Pleasant, patient and amused."],
		["", "Verdanthe is her oldest rival: blight and root. A warm kitchen is a cure, so she has no love for Brannoc either."],
	],
	"verdanthe": [
		["", "The Rootmother: the god of roots, bread, orchards and things that grow back. Broad, slow, warm, and not to be moved."],
		["", "She backs nobody for the Throne, and nothing of hers is sold to a war. The Hearth's gods are her people."],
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
		["", "Vaelith, who shuts roads with snow, is the one she can't forgive."],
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
		["", "The Scavenger, the god of the Shardlands: black glass, craters, salvage, and whatever hunts in a storm. The card-hunters who comb the craters pray to Skarl."],
		["", "Silent, patient and hungry."],
	],
	"weylin": [
		["", "Weylin of the Crossroads: the god of bargains, choices, and the price of a short cut. Charming, and fair."],
	],
	"ellowen": [
		["", "The Lantern Keeper: the god of lanterns, roads home, and the dead who walk them. She isn't afraid of the dead."],
		["", "The green at Ashford is her ground. Every year the village hangs lanterns on it to see the new year in. Its Great Lantern is lit only when an Age ends."],
	],
	"orrun": [
		["", "The Stone Warden: the old god of quarries, cairns and boundary stones. Slow, silent, and as honest as a wall."],
		["", "He holds the one ground Ixara's storms can't move."],
	],
	"brannoc": [
		["", "Inns, bread, guests, and the fire that's never let go out. Hospitable, nosy, and fierce about a roof."],
		["", "The gods who empty inns are the ones Brannoc can't abide: Sephira, Vexa and Khoros."],
	],
	"maud": [
		["", "Maud of the Millrace, the Tide Mother's daughter: the god of mills, millwheels and weirs. Small, tireless, and bad-tempered when idle."],
		["tam_wheel", "Since the Sigilfall up in the Shardlands, Tam's stream has run cold and dark, and his wheel grinds slow.", AFTER],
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
		["", "Nobody living prays to Old Harrow."],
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
			# (not before she's written them up: on the first morning Tam's said he couldn't read)
			if not LedgerEntries.check(String(p.get("met", ""))):
				return ""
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

class_name WhiteSky
extends CanvasLayer
## The Night of the White Sky (3 November 2026, Gary: "add that to the story
## and build it"; "Bram should face a faceless hunter"): the memory that opens
## a New Game, twenty years before the attic. It takes the place of the five
## seconds of stars that were the dream.
##
##   1. Black, the caption "The Shardlands / Twenty years ago."; the night sky
##      over the snow, Morrowen's line ("Every soul in my book starts with a
##      debt...") over it.
##   2. The sky tears white over the Shardlands and cards rain down as Sigils.
##   3. The player walks as Bram, seen from behind and never his face (15
##      November, Gary: "we can see the side of the face it will be clear who
##      he is anyway": where his head turns to the child the side of it is
##      seen, _small_hand; from the front it still isn't shown), through
##      the storm towards the light of a crater: free to walk about (the pad,
##      the keys, a tap on the snow) from the first moment, while Morrowen
##      speaks; once she stops the sky tears over him as he walks (nothing
##      stops him), and an arrow comes up in the bottom left corner pointing
##      the way to the light (4 November, Gary: "have him able to walk around
##      as Morrowen is talking - once she stops talking ... a compass in the
##      bottom left with an arrow pointing direction you need to go, this can
##      become the map later"; 5 November: "Compass should be more of an
##      arrow"). Something stands in the snow off to the side, and is gone.
##   4. In the crater, a crying baby with an ash-grey mark, seen from the rim
##      by the light it lies in. The player goes down to it and picks the
##      child up (gated): Bram kneels to it, lifts it and stands with it;
##      he tucks it into his coat ("Hush, now. I've got you."), and turns:
##      the faceless hunter on the crater's rim. "Not this one."
##   5. Bram's duel, played (12 November, Gary: "Bram's duel becomes played,
##      not watched ... three gated moves as Bram (call a Totem, attack, play
##      the Last Page), with no costs or numbers, and it can't be lost"): the
##      real duel engine (DuelScreen, spec.film) with no HUD, out in the snow,
##      cut into already joined and going badly, every move of it written out
##      (WhiteSkyDuel.PLAY_TURNS). The hunter's pack breaks one of his Totems;
##      then the player, as Bram, makes three moves, each waited for (_ask_move:
##      his hand as paintings, no names, costs or numbers, the card to play
##      glowing, the instruction in brackets): he calls the Unspent Hour; it
##      strikes a hound and breaks it; the pack answers and another of his
##      falls; he plays the Last Page, and when Orlanthe's book opens the
##      screen burns white. Nobody sees who won. Each move's payoff is filmed
##      by its beats as the watched duel was (8 November: _on_beat), and by
##      Gary's own shot of it once he's made one (StoryFilm "white_sky_move_1"
##      to "_3": _move_film). Bram's cards are his god's (Kaethis, the Hand
##      Before, never named here). The duel watched whole, 68 seconds of it,
##      is gone from here: Gary's film of it, "white_sky_duel", plays later,
##      on the Thornwood road, once the player knows the rules.
##   6. Black. Morrowen: "Twenty years later, the debt came due." Then the attic
##      (AshfordP1._attic): the player wakes, the mark under his collar fading.
##
## 14 November (Gary: "make the bram bit at the beginning look visually better
## and smoother - I want best looking graphics and scenery - also how could we
## make the battle more dramatic"): the set is ShardSet's now, the walk's and
## the duel's alike (the night, the snow, the great shards on the horizon,
## the storm, the crater's column of light: _build_set, _dress_duel); his
## walk and the camera behind him are eased (_roam_step, _process); and the
## duel has its own drama at the film's beats (the note over _dress_duel).
##
## None of it can be skipped until the player has finished the Prologue
## once, in any save (8 November, Gary: "Make it so you can't skip Bram's bit
## at the beginning"; 16 November: "Remove the able to skip the prologue";
## from 12 November to then a Skip button came up once it had been seen. 3
## December, his yes to the story critic's Revisit: after the Prologue's been
## finished once, a held Skip, _make_skip). Taps move the lines on as
## everywhere else. The gate
## at dawn and the clerk counting the crowns are kept back for the Reckoning
## (the reckoning film's shot rk_02b), so the opening doesn't say where Bram's
## gold came from.
##
##   var m := WhiteSky.new(); m.w = world; add_child(m); await m.play()
##
## tests/white_sky_test.tscn plays it on its own and takes stills;
## tests/white_sky_probe.gd finds the duel's seed (SEED).

signal finished

# ----------------------------------------------------------------- lines ---
const OPEN := {"who": "morrowen", "say": "Every soul in my book starts with a debt. Most spend a lifetime paying interest on a life they never asked for, trying to balance an account that was written before they were born.", "vo": "morrowen_attic"}
## (19 November, Gary: "when he talks to the baby it's not clear he's talking
## to the baby". It was "Hush, now. I've got you.": "little one" says who it's
## to before anything is seen; the child coos back once it's said, _crater.)
const HUSH := {"who": "bram", "say": "Hush now, little one. I've got you."}
const NOT_THIS := {"who": "bram", "say": "Not this one."}
## Morrowen's last two lines (19 November, Gary: "20 years later the debt came
## due doesn't really make sense or blend well with the title then coming
## up"). It was the one line, "Twenty years later, the debt came due.", and
## nothing in the memory had said a debt was taken on. Now the Last Page's
## price is said before it's played (PAGE_PRICE) and Bram takes it in his
## name; OUT_DEBT is said over him standing with the child at the end of the
## walk out, as the mark's light comes up; DEBT_DUE on the black under the
## mark, and it ends on the Age ending, which is what the title (THE COVENANT
## WAR / THRONE OF AGES) and the attic's caption ("The last night of the
## Age.") go on from.
## (19 November, afternoon: Gary chose what the debt is, "1, 3 and 7" of
## Claude's seven: a life for a life, the debt that grows, and Bram's last
## duel. docs/script/bram_debt.md has the whole of it.) The child was meant to
## die that night; the Last Page moved that death into Bram's name, due when
## the Age ends; and a moved death gathers interest (DEBT_INTEREST, on the
## black before DEBT_DUE: it answers her opening, "paying interest on a life
## they never asked for").
const OUT_DEBT := {"who": "morrowen", "say": "He walked out of the Shardlands with the child in his coat, and the child's death in his own name."}
## (28 November, Gary's "9 fix all that": it was "But a death that is moved
## is never paid in full.", and the next line says "borrowed": one word for
## it now, both lines. It had no recording.)
const DEBT_INTEREST := {"who": "morrowen", "say": "But a borrowed death is never paid in full. It gathers interest."}
## (2 December, Gary's "3 yes" to moving it: "said when Tam dies on Lantern
## Night: shown, then named".) It isn't said here any more: Morrowen says it on
## Lantern Night, straight after Krell's "The debt is settled.", which its
## "But" answers (AshfordNight._tam_paid), with Gary's recording of it as it
## is. Kept here, unsaid, so the voice sheet keeps its number (0005):
## tools/vo_sheet.py notes where it's said now. `interest_at_end` true says it
## here again (the tests' before).
static var interest_at_end := false
## (25 November, Gary, of DEBT_DUE: "Every debt in my book came due - is that
## possible?" As it stood, no: her first line says every soul in her book
## starts with a debt, so every debt falling due is everyone dying at once.
## His yes to "...and every borrowed death came due.": it's the moved deaths
## that come due, Bram's the one this story is about. It had no recording.)
## (2 December, Gary: "Need to change the line and every borrowed death came
## due or loads of people throughout the world would just die maybe change it
## to something like and this debt came due". His words. The two lines before
## it are about one borrowed death, Bram's, so "this debt" is that one and
## nobody else's. Its recording, 0006, was of the old words: his to record
## again; until then the line waits for a tap, with no voice.)
const DEBT_DUE := {"who": "morrowen", "say": "Twenty years later, the Age came to its end... and this debt came due."}
## (19 November, Gary: "he says write it in my name then for no reason") What
## the Last Page costs, said in the hush before it's played (_ask_move, the
## last gate), so that "Write it in my name, then." answers it.
## (19 November, afternoon: what it costs, said plainly. It was "His last card
## was the Last Page. It would save the child... but its price is always
## written in my book, under someone's name.", and Gary: "what debt exactly is
## he taking?")
const PAGE_PRICE := {"who": "morrowen", "say": "The child's death was already written in my book. The Last Page could save him... but only by writing another name in its place."}
## (15 November, Gary's "7 yes": where "Sprout" begins) to the child on the
## walk out of the crater, when its small hand has come up out of his coat
## like a shoot and taken the white card (_small_hand): the first time the
## name is heard, twenty years before the attic's "Bram still calls me
## Sprout."
const COME_ON := {"who": "bram", "say": "Come on then, Sprout."}
## What he says under his breath as each of the three moves is made (12
## November, Gary's yes to "a short remembered Bram line at each move"): the
## Unspent Hour called, an hour he hasn't got; the hound struck as it comes
## for the child; the Last Page, and what it costs him written down to him.
## Said over the move, gone by itself (_move_line), never waited on.
## (19 November, Gary's "1 yes": "call" was "One more hour. That's all I
## need.", which only made sense knowing the card's name.)
## (3 December, Gary's yes to the critic's 12 and 13: "That's all I need." cut
## from his recording, a stock tag on top of his call; "Get back from him."
## moved off the strike, where it doubled "Break it.", to the Warg's charge
## at the child (BEAT_LINES "charge"). The strike keeps its call alone.)
## (22 December, night, Gary's "i went for 1": "Buy me some time." is in his
## call of the Unspent Hour now, SHOUT_HOUR, as "Hold them off." went into the
## Serpent's that day: both cards are called the same way, the name, a beat,
## the order, one line, and neither has a second. The first move has no line
## of its own; with his calls off (the tests' before) it has none.)
const MOVE_LINES := {
	"last_page": {"who": "bram", "say": "Write it in my name, then."},
}
## (CALL_LINES, the Weft Serpent's own line at the first move, went on 22
## December: "Hold them off." is in its call, SHOUT_SERPENT, Gary's "going for
## number 3", where "Serpent. Stand." then "Hold them off." went soft, hard,
## then high in three seconds.)
## (2 December, night, Gary's "1 yes" to "Bram's short calls in the duel":
## he'd asked whether Bram should call out the moves, like a battle on
## television.) His call as each move is made, the moment the card goes
## down: the Totem's name and one word, low and hard, a command, not the
## move's name shouted. Then the move's own line as before. Kept as plain
## words (not a line as the voice sheet reads them where it stands) so they
## go on the end of the sheet and no earlier number moves (tools/vo_sheet.py,
## LATE). Without his recording each shows for SHOUT_SECS and goes, as the
## move's own lines do. `move_calls` false: none (the tests' before).
static var move_calls := true
const SHOUT_HOUR := "Hour. Buy me some time."   # (22 December, night: was "Hour. Stand.", then "Buy me some time." as its own line; heard as "our stand")
const SHOUT_SERPENT := "Serpent. Hold them off."   # (22 December: was "Serpent. Stand.", then "Hold them off." as its own line)
const SHOUT_ATTACK := "Break it."
const SHOUT_SECS := 1.0
## (3 December, the playtest's stills: at 0.1 s his call's subtitle came up
## over his hand as it went, the card just played still rising off it and the
## instruction still fading. His hand is off the picture in 0.4 s, the card
## gone in 0.32 (_play_hand): the call as it goes.)
const SHOUT_AT := 0.3
## (22 December, Gary's "do suggestion 2", the critic's review of the new
## call) the Weft Serpent answers its name: its cry comes this much later
## than a called Totem's does, so it falls in the beat between "Serpent," and
## "hold them off." in his take (his "Serpent" ends 0.58 s in, "hold" starts
## at 1.32 s; the cry was under the name, 0.1 s after the card at the film's
## speed, and his call starts 0.17 s after it). Real seconds. Only with his
## calls on.
const SERPENT_CRY_LATE := 0.6
## (22 December, night) the close-up of the child's face in the Hour's glass
## comes as he says "Buy me some time.", as it did when that was its own line:
## this many seconds into his call, where "Buy" begins in his take ("Hour"
## ends 0.32 s in, "Buy" starts at 0.90 s, the line 2.03 s).
const HOUR_FACE_AT := 0.9
var calls_said: Array = []
## (15 November, Gary's yes to 16, 17 and 18; he'd asked "is it worth adding
## dialogue during the duel to make it more action and story led?") His
## lines at three of the duel's beats: when the first of his Totems breaks;
## down on his knee, to the child in his coat; and coming up off it, to the
## hunter, before the Last Page is called ("Write it in my name, then."
## follows it). With the moves' lines the duel has six of his: Not yet. /
## Buy me some time. / Get back from him. / Shh, little one. / You'll not
## have him. / Write it in my name, then.
## (19 November: "knee" was "I've got you. I've got you.", which could have been
## to anyone; Gary, again, "when he talks to the baby it's not clear he's
## talking to the baby". Now it says who: and the child coos back,
## _to_the_child.)
## (3 December, Gary's yes to the critic's 13) "charge": at the Warg as it
## goes for the Loomwarden, the blow that puts him on his knee: a shout at
## the beast coming for the child, then his whisper to the child.
const BEAT_LINES := {
	"first_loss": {"who": "bram", "say": "Not yet. Not yet."},
	# (22 December, Gary's "3": "Get back." It was "Get back from him.": the
	# bundle and its lit mark are in the picture, so "him" is seen; and it's
	# what a man says to drive a dog off. The take is his own, cut after
	# "back", until he records it whole: on the Still to Make list.)
	"charge": {"who": "bram", "say": "Get back."},
	"knee": {"who": "bram", "say": "Shh, little one. I've got you."},
	"rise": {"who": "bram", "say": "You'll not have him."},
}
## The hooded figure's one line (30 November, Gary: "Maybe we could have the
## shadow hunter announce something like the child will be mine just before
## Bram says his line and then uses the summon"; of three wordings he chose
## "1 the child is owed"). It has been silent all night (on the rim it
## reaches for the child without a word): it speaks once, here, in the hush
## before the Last Page is signed (2 December; until then, once it had been),
## and never again in the memory. His name written answers it, then "You'll
## not have him.", and "Write it in my name, then." pays what it says is
## owed. Said by _hunter_claims, over
## the film's own shot of it; shown with no name over it (it has none). Its
## recording is Gary's (speaker `hunter` on the sheet, 0620; in since the
## afternoon of 30 November); without one the words stand CLAIM_MIN s.
## (Two plain strings, not a line as the others here are written: the voice
## sheet numbers every such line in the order it finds them, and one more
## here would push every number after it up by one, under Gary's to-do list
## and his saved takes, which go by number. tools/vo_sheet.py lists this one
## at the end instead: LATE.)
## (30 November, night: Gary's yes to one line of Morrowen's over the walk
## in, "He had been sent for what fell that night. He was not the only one
## sent.") Nothing in the memory said why he was out there, or what the
## hooded figure was to him: his own decision of that day (Bram sent by
## Kaethis for the child, the hooded figure working for another god) was in
## no line. It's said over the glimpse of the figure in the snow, once it
## has formed (SENT_AFTER s after it begins to), the walk still his under
## it; the figure stands until she's said it (SENT_STAY_MAX longer than its
## own hold at most) and goes with the gust on her last words. If he got to
## the crater without the glimpse (walked there from the first second), it's
## said over the first sight of the bowl. Two plain strings, as CLAIM's
## are, for the same reason: tools/vo_sheet.py lists it at the end (LATE),
## 0621. Without a recording it's up for its reading time. (2 December: his
## recording is in, 5.5 s, "He had been sent for what fell that night." and,
## after a second's pause, "He was not the only one sent.")
const SENT_WHO := "morrowen"
const SENT_SAY := "He had been sent for what fell that night. He was not the only one sent."
const SENT_AFTER := 1.9
const SENT_STAY_MAX := 3.2
## (the tests: it was said, how long its recording played (0 with none);
## and while it's being said)
var sent_said := false
var sent_voice := 0.0
var _sent_on := false
## (1 December: the sky can tear, and the figure be seen, while her first
## line is still being said. This one waits for that one's end and a breath
## after it, SENT_GAP; the figure stays on only for a line that has begun.)
const SENT_GAP := 0.7
var _sent_saying := false
const CLAIM_WHO := "hunter"
const CLAIM_SAY := "The child is owed."
const CLAIM_MIN := 2.6
const CLAIM_CARDS_DOWN := 0.6
## (30 November, later: Gary's recording of it is in, 2.55 s, "The child...
## is owed.") the picture rests on its hood this long after its last word,
## in the hush, before its cards go back up and the storm returns.
const CLAIM_AFTER := 0.5
## (the tests: it was heard, its recording's length; 0 while it had none)
var claim_voice := 0.0
## (the tests: it was said)
var claimed := false
## (2 December, Gary: "Bram's name needs to probably come after shard hunter
## said the bits about the child is owed". It spoke once his name had been
## written, in _before_summon_clip: he signed, then was told what he'd signed
## for. Now, in the hush before the Last Page: Morrowen says what the page
## costs; the picture cuts across the Circle and the hooded figure says the
## child is owed; back behind him, his hand comes up and the page is held
## down and signed; then the storm, "You'll not have him.", "Write it in my
## name, then." and the calling, as before. `claim_before_sign` false: as it
## was, the tests' before. CLAIM_BACK: the picture back behind him this long
## before his hand comes up. `claimed_before_signing`: the tests'.)
static var claim_before_sign := true
const CLAIM_BACK := 0.6
var claimed_before_signing := false
const CAPTION := ["The Shardlands", "Twenty years ago."]
## The falling Sigils' colours (the village's, Ashford.SIGIL_COLS).
const SIGIL_COLS := [Color(1.0, 0.25, 0.12), Color(1.0, 0.55, 0.12), Color(1.0, 0.85, 0.35), Color(0.35, 0.7, 1.0),
	Color(0.65, 0.3, 1.0), Color(0.2, 1.0, 0.8), Color(0.45, 1.0, 0.3), Color(1.0, 0.35, 0.7)]

## The bracketed instructions (never in a character's voice), by device.
const HOW_WALK := {"phone": "(Drag anywhere, or tap the snow, to walk.)", "tablet": "(Drag anywhere, or tap the snow, to walk.)",
	"computer": "(W A S D or the arrow keys to walk, or click the snow.)", "controller": "(Left stick to walk.)"}
## The compass's name for where the light is.
const COMPASS_LABEL := "The light"
const HOW_TAKE := {"phone": "(Tap the screen to pick up the child.)", "tablet": "(Tap the screen to pick up the child.)",
	"computer": "(Press E, or click, to pick up the child.)", "controller": "(Press A to pick up the child.)"}

## The player's three moves in Bram's duel (WhiteSkyDuel.PLAY_GATES).
const HOW_MOVE := {
	"call": {"phone": "(Tap the glowing card to call a Totem.)", "tablet": "(Tap the glowing card to call a Totem.)",
		"computer": "(Click the glowing card, or press E, to call a Totem.)", "controller": "(Press A to call a Totem.)"},
	"attack": {"phone": "(Tap the hound to strike it.)", "tablet": "(Tap the hound to strike it.)",
		"computer": "(Click the hound, or press E, to strike it.)", "controller": "(Press A to strike the hound.)"},
	# (30 November, night: the Last Page is signed, held down, not tapped: _sign_page)
	"last_page": {"phone": "(Press and hold the glowing card to sign the Last Page.)", "tablet": "(Press and hold the glowing card to sign the Last Page.)",
		"computer": "(Hold the mouse button down on the glowing card, or hold E, to sign the Last Page.)", "controller": "(Hold A to sign the Last Page.)"},
	# (let go of before his name was written)
	"sign_on": {"phone": "(Keep holding until his name is written.)", "tablet": "(Keep holding until his name is written.)",
		"computer": "(Keep holding until his name is written.)", "controller": "(Keep holding A until his name is written.)"},
	# (15 November: the first move is a choice of two)
	"choose": {"phone": "(Tap either glowing card to call a Totem.)", "tablet": "(Tap either glowing card to call a Totem.)",
		"computer": "(Click either glowing card to call a Totem.)", "controller": "(Left or right to choose, then A to call a Totem.)"},
}

# ------------------------------------------------------------------ duel ---
## The duel itself (the board and every move of it) is WhiteSkyDuel's, so its
## probe can run without the game's autoloads.
## Where Bram and the hunter stand on the duel's field (its own coordinates:
## Bram's row at z 2, the hunter's at -2.6).
const BRAM_AT := Vector3(-0.6, 0.0, 6.4)
## (3 December, Gary's yes to the critic's 2: "the hunter in plain view
## whenever it's faced or answered". At x 0 it stood straight behind its
## Warg, in the middle slot, from every shot over Bram's shoulder: under
## "You'll not have him." only its fan of cards showed, over the Warg's head,
## and in the duel's first low shot his Loomwarden covered it. Now it stands
## in the gap between the Warg and the Veilfox, DuelField3D.RIVAL_X 0 and
## 3.1, clear of both from behind Bram.)
const HUNTER_AT := Vector3(1.55, 0.0, -7.4)
## The film's shots: [camera, looking at, lens]. Every one is on Bram's side
## of him or looking away from him, so his face is never seen.
const SHOTS := [
	[Vector3(1.9, 3.4, 12.4), Vector3(0.0, 1.0, -1.6), 42.0],
	[Vector3(-3.6, 1.5, 9.6), Vector3(0.4, 1.4, -3.0), 36.0],
	[Vector3(9.4, 2.4, 2.8), Vector3(-1.0, 0.9, -1.2), 40.0],
	[Vector3(0.6, 1.0, 10.2), Vector3(0.0, 2.4, -7.4), 32.0],
	[Vector3(-9.0, 2.8, 0.6), Vector3(1.2, 0.8, -1.0), 40.0],
]
const SHOT_SECS := 6.5
## The filmed duel's wide shots, for when nothing has happened for a while
## (8 November: SHOTS' two from out at the sides of the Circle had him
## three-quarters on, his face in the corner of a widened picture, so the
## director keeps to these, each checked by _face_seen): behind him high,
## behind and low on his left, low behind him up at the hunter, a crane
## high over his back, the pack's two flanks from between the rows (looking
## away from him), and behind him on his right.
const WIDES := [
	[Vector3(1.9, 3.4, 12.4), Vector3(0.0, 1.0, -1.6), 42.0],
	[Vector3(6.2, 2.0, 0.4), Vector3(-1.2, 1.0, -4.8), 40.0],
	[Vector3(-3.6, 1.5, 9.6), Vector3(0.4, 1.4, -3.0), 36.0],
	[Vector3(0.0, 8.0, 14.5), Vector3(0.0, 0.2, -2.5), 38.0],
	[Vector3(-6.4, 2.4, -0.2), Vector3(1.4, 1.0, -4.6), 40.0],
	[Vector3(0.6, 1.0, 10.2), Vector3(0.0, 2.4, -7.4), 32.0],
	[Vector3(4.8, 1.2, 8.6), Vector3(-0.8, 1.2, -2.0), 34.0],
]
## When his Summon is called: from behind Bram and to his right, higher
## than his head and back far enough for all of Orlanthe, 4.8 m of it, to
## stand in the picture once it has landed (the descent ends at this plus
## (0, 0.4, 0.6), looking at (0, 2.0, -0.8)): Bram's head and shoulders low
## on the left, clear of it, the hunter behind it (12 November, Gary: "we
## want to see it". It came down behind his Loomwarden from low behind him,
## at (1.2, 0.9, 10.6), in the watched duel; in the played one the Loomwarden
## has fallen by then, and a nearer camera between his Totems cut it off at
## the waist).
const CLIMAX := [Vector3(2.0, 2.4, 12.0), Vector3(0.0, 2.4, -0.8), 42.0]
## The longest the duel may run before the white comes anyway (s).
const FILM_MAX := 140.0

# ------------------------------------------------------------------- set ---
## The crater the child lies in (the set's own coordinates; Bram walks from
## WALK_FROM towards it, -z).
const CRATER := Vector3(0.0, 0.0, -30.0)
const CRATER_R := 7.0
const CRATER_DEPTH := 2.4
const WALK_FROM := Vector3(0.0, 0.0, -2.0)
const WALK_SPEED := 1.3
## How far from the crater's middle the walk ends (just outside its lip) and
## the hunter is glimpsed; how far he can wander from the crater at all.
const RIM_AT := 8.6
## How near the crater the sky tears over him (m: he sets out 28 from it), if
## Morrowen's first line hasn't ended first (_open). Four metres on is the
## hooded figure's glimpse (GLIMPSE_AT), which the tear's own three seconds
## bring him to.
const TEAR_AT := 24.0
## (30 November, night: 22.5, was 19: Morrowen's line is said over the
## glimpse now, and a man who walks on through it shouldn't be at the rim
## before she's done)
const GLIMPSE_AT := 22.5
const ROAM_R := 60.0
## How far short of the child he stops to kneel to it (m: it lies across in
## front of his knees, clear of the forward foot).
const CHILD_STOP := 0.42
## Gary's models, used when they exist (stand-ins are drawn till then).
const BABY_MODEL := "res://assets/models/ashford/baby_bundle.glb"

var w: World = null            # the world it plays in (null in its test)
var quality := 2
var _root: Control
var _vpc: SubViewportContainer
var _vp: SubViewport
var _set: Node3D
var _cam: Camera3D
var _env: Environment
var _sky: ShaderMaterial
var _moon: DirectionalLight3D
var _tear_light: DirectionalLight3D
var _crater_light: OmniLight3D
var _ground_mat: ShaderMaterial
var _snow: GPUParticles3D
var _bram: Node3D
var _baby: Node3D
var _hunter: Hunter
var _ov: CineOverlay
var _black: ColorRect
var _white: ColorRect
var _hint: Label
var _screen: DuelScreen
var _wind: AudioStreamPlayer
var _cry: AudioStreamPlayer
var _t := 0.0
var _cam_pos := Vector3.ZERO
var _cam_look := Vector3.ZERO
var _cam_ease := 0.0          # 0: cut; otherwise how fast the camera follows
var _held := false            # a finger or the mouse held down
var _tapped := false
var _last_input := ""
var _skipping := false
var _done := false
var _tap_at := Vector2.INF       # where the last tap or click was (Vector2.INF: a key or a button)
var _falling: Array = []      # [node, velocity, spin, colour]
var _rng := RandomNumberGenerator.new()
## Walking about (the pad, the keys, a tap on the snow): on through the walk.
var _roam := false
var _pad: WorldHUD.TouchPad
var _compass: WorldHUD.Compass
var _flat := Vector3.ZERO        # where he is on the plan (y 0)
var _move_target := Vector3.INF  # a tap on the snow to walk to
var _cam_yaw := PI               # the camera's heading behind him (eased)
var _spires: Array = []          # [x, z, radius]: the glass he walks round
var _landed: Array = []          # the Sigils standing in the snow (the oldest go)
var _line_over := false
var _sky_look := 0.0             # 0..1: the roaming camera's eyes lifted to the tear
var _vignette: ColorRect
var _flash: ColorRect


static func seen() -> bool:
	return bool(Game.settings.get("seen_white_sky", false))


## Made ahead, under the title screen (9 December, Gary, from his iPhone: "it
## took ages to load the shard lands at the beginning". His speed log: 20.8 s
## on black before the snow came up, then a 15.6 s freeze under the caption,
## on the first launch of the build. Nearly all of it was the phone building
## the Shardlands' shaders and pipelines as they were first drawn; the set
## itself takes about a second.) Main builds the memory with the New Game's
## Ashford (AshfordP1.prepare_memory): the set, the duel under it, the
## Sigils', the ice's sounds and every piece of the Shardlands drawn once
## (Gfx.draw_all), hidden and still; then New Game lets it go (release) and
## the caption comes up at once. On the first launch of a build it's done
## behind the "Getting the game ready" bar.
##   var m := WhiteSky.new(); m.w = world; world.add_child(m); await m.prepare()
##   ... m.release(); await m.play()
var held := false
var made := false        # prepare() has finished
var _warmed := false     # the Sigils' and the ice's warm-ups done (by prepare)
var _vp_mode := SubViewport.UPDATE_WHEN_VISIBLE
## The made-ahead picture is drawn this many frames at the least (its shaders
## and pipelines asked for), and on until the Sigils' warm-up pit is gone, up
## to the most; then not again until it's let go (15 December).
const AHEAD_FRAMES := 4
const AHEAD_FRAMES_MOST := 30
## Frames the made-ahead picture was drawn (the tests read it).
var ahead_drawn := 0

func prepare() -> void:
	if held or made:
		return
	held = true
	# (13 December, Gary, from his Mac: the game opened on the Shardlands
	# upside down, crystals hanging from the top, Morrowen's line up and
	# "doesn't go off that screen". It wasn't upside down: it was the last
	# picture drawn here, from under the snow, frozen. Hiding the memory
	# makes its picture's container (a SubViewportContainer) stop its view
	# drawing, and the way it was drawing was read after that, so release()
	# put back "not drawn" and nothing was drawn again. It's read first now.)
	_vp_mode = _vp.render_target_update_mode
	if _vp_mode == SubViewport.UPDATE_DISABLED:
		_vp_mode = SubViewport.UPDATE_WHEN_VISIBLE
	visible = false
	if _skip_btn != null:
		(_skip_btn.get_parent() as CanvasLayer).visible = false
	# (its world is still and hidden under the title: this runs on its own
	# while it warms, then stops until it's let go)
	process_mode = Node.PROCESS_MODE_ALWAYS
	# the opening's first picture: the wide shot over him, and him where he
	# starts (13 December: _process ran the camera all through the warm-up and
	# put it at the world's middle, under the snow, as _cam_pos was nothing
	# yet; that was the picture Gary saw frozen. It's held on the wide shot
	# now, as _open has it.)
	var from := Vector3(WALK_FROM.x, height(WALK_FROM.x, WALK_FROM.z), WALK_FROM.z)
	_bram.position = from
	_face(_bram, Vector3.FORWARD)
	_cam_mode = "fixed"
	_cam_pos = from + OPEN_FROM
	_cam_look = from + OPEN_LOOK
	_cam.fov = OPEN_LENS
	_apply_cam()
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var all := Gfx.draw_all(_set)
	_warmed = true
	PerfLog.busy("making the White Sky: drawn once")
	_ask_flash_models()
	if warm_sigils:
		_warm_sigils()
	# (22 December: the walk out's first things made and drawn now, not under
	# the white: _warm_out_ahead)
	_warm_out_ahead()
	# (and one small thing of every kind of material the duel and the walk
	# out are known to make as they play: WarmKinds, its list written by
	# tests/shader_watch.gd)
	WarmKinds.draw(_set, WarmKinds.WHITE_SKY, _bram.position + WARM_AT + Vector3(0.3, -0.1, 0.0))
	_warm_ice_sounds()
	# (15 December, Gary, from his Mac, the 14 December build: "it ran real
	# slow once it started", and the next day "it just froze before loading
	# new game". This picture was drawn every frame of the making, all of the
	# Shardlands at once with nothing left out, through the whole of the
	# duel's building under it too (up to DUEL_WARM_MAX s): two whole 3D
	# pictures a frame under the title, which on a launch after the first is
	# live, not behind a bar. Until 13 December its camera sat under the
	# snow and drew next to nothing; on the wide shot, as it should be, it
	# drew everything. Its shaders are asked for on the first frame or two,
	# and the Sigils' pit is gone in eleven: it's drawn for those and no
	# more, then the duel is made with the machine to itself.)
	var drawn := 0
	while drawn < AHEAD_FRAMES or ((_set.get_node_or_null("Warm") != null or _set.get_node_or_null("WarmOutAhead") != null or _set.get_node_or_null("WarmKinds") != null) and drawn < AHEAD_FRAMES_MOST):
		if not is_inside_tree():
			return
		await get_tree().process_frame
		drawn += 1
	ahead_drawn = drawn
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if prep_early:
		PerfLog.busy("making the White Sky: Bram's duel")
		_prepare_duel()
		var el := 0.0
		while not _prep_done and el < DUEL_WARM_MAX_AHEAD + 2.0 and is_inside_tree():
			await get_tree().process_frame
			el += get_process_delta_time()
		PerfLog.busy("making the White Sky: the duellists and the flashes")
		await _warm_duellists()
	PerfLog.busy("")
	if not is_inside_tree():
		return
	Gfx.draw_all_end(all)
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	process_mode = Node.PROCESS_MODE_DISABLED
	made = true


## Bram, the child and the hunter drawn once on the duel's ice, in its own
## picture, where the flashes and the duel stand them (_stage_duellists),
## then put back in the snow as they were. The duel's picture is drawn
## another way from the walk's (on a phone with its edges smoothed, and its
## own sky and haze), so each of them had to be built again for it the
## first time they stood there: on Gary's iPhone, catches of a second at the
## flashes and two and a third as Bram's duel began (9 December).
func _warm_duellists() -> void:
	if _prep == null or not is_instance_valid(_prep) or _prep.field == null or _prep.field.world == null:
		return
	var f := _prep.field
	var kept: Array = []
	for n in [_bram, _hunter, _baby]:
		if n != null and is_instance_valid(n):
			kept.append([n, n.get_parent(), (n as Node3D).transform, (n as Node3D).visible])
	if is_instance_valid(_bram):
		_bram.reparent(f.world, false)
		_bram.position = BRAM_AT
	if is_instance_valid(_hunter):
		_hunter.reparent(f.world, false)
		_hunter.position = HUNTER_AT
		_hunter.visible = true
	if is_instance_valid(_baby):
		_baby.reparent(f.world, false)
		_baby.position = BRAM_AT + Vector3(0.4, 0.9, 0.3)
	# (16 December) the flashes' creatures drawn here too, as the flashes
	# draw them (smoke or not), under the mat
	await _warm_flash_models(f)
	# (22 December: the same list in the duel's own picture, under its mat)
	WarmKinds.draw(f.world, WarmKinds.WHITE_SKY, Vector3(0.8, -3.0, 0.0))
	# (and the Totems already standing, as a blow will light them)
	f.warm_standing()
	# (and one of the Last Page's pages of light, under the mat)
	var pg := PageSwirl.new()
	pg.name = "WarmPages"
	pg.mode = "rise"
	pg.centre = Vector3(1.2, -3.4, 0.0)
	pg.radius = 0.05
	pg.top = 0.2
	pg.n = 1
	pg.col = PAGE_PAPER
	f.world.add_child(pg)
	var all := Gfx.draw_all(f.world)
	var mode := f.vp.render_target_update_mode if f.vp != null else SubViewport.UPDATE_DISABLED
	if f.vp != null:
		f.vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for i in 4:
		await get_tree().process_frame
		if not is_instance_valid(f) or not is_inside_tree():
			break
	# (the pits it laid here drawn to their end, a frame or two more)
	var more := 0
	while more < 8 and is_instance_valid(f) and is_inside_tree() and (f.world.get_node_or_null("WarmKinds") != null or f.world.get_node_or_null("WarmStood") != null):
		await get_tree().process_frame
		more += 1
	Gfx.draw_all_end(all)
	if is_instance_valid(pg):
		pg.queue_free()
	_flash_clear()
	if is_instance_valid(f) and f.vp != null and not _screen_live:
		f.vp.render_target_update_mode = mode
	for k in kept:
		var n = k[0]
		if is_instance_valid(n) and is_instance_valid(k[1]):
			(n as Node3D).reparent(k[1], false)
			(n as Node3D).transform = k[2]
			(n as Node3D).visible = bool(k[3])


## Lets a memory made ahead go: drawn and running, ready for play().
func release() -> void:
	if not held:
		return
	held = false
	process_mode = Node.PROCESS_MODE_INHERIT
	visible = true
	if _skip_btn != null:
		(_skip_btn.get_parent() as CanvasLayer).visible = true
	# (shown, every SubViewportContainer in it turns its view on: the
	# memory's own as it was before it was hidden, and the waiting duel's
	# off again, as _prepare_duel left it, not drawn until the cut. 13
	# December: on, it was a second 3D picture drawn under the walk.)
	_vp.render_target_update_mode = _vp_mode
	if is_instance_valid(_prep) and _prep.field != null and _prep.field.vp != null and not _screen_live:
		_prep.field.vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	# (nothing pressed under the title counts here)
	_tapped = false
	_held = false
	_tap_at = Vector2.INF


func _ready() -> void:
	layer = 13               # under the subtitles (CineOverlay is 14)
	Figure3D.as_signed_off(true)      # (signed off as it was)
	_rng.seed = 2006
	quality = Gfx.level()
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = UITheme.make()
	add_child(_root)
	_vpc = SubViewportContainer.new()
	_vpc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vpc.stretch = true
	_vpc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_vpc)
	_vp = SubViewport.new()
	_vp.own_world_3d = true
	_vp.msaa_3d = Viewport.MSAA_2X if quality >= 2 else Viewport.MSAA_DISABLED
	if quality >= 1:
		_vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	_vpc.add_child(_vp)
	Gfx.apply(_vp)
	_build_set()
	# (14 November) the picture's corners drawn down a little, and a flash of
	# colour at its edges for the duel's blows (_wash): over the 3D, the
	# walk's and the duel's, and under everything else
	_vignette = ShardSet.vignette(0.42)
	_root.add_child(_vignette)
	_flash = ShardSet.wash()
	_root.add_child(_flash)
	# the touch pad (drag: a joystick; a tap: walk there), under everything
	# else drawn over the picture
	_pad = WorldHUD.TouchPad.new()
	_pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pad.tapped.connect(_tap_snow)
	_root.add_child(_pad)
	_black = _rect(Color.BLACK, 1.0)
	_white = _rect(Color(1.0, 0.99, 0.96), 0.0)
	_hint = Label.new()
	_hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_hint.offset_top = -170
	_hint.offset_bottom = -110
	_hint.offset_left = -700
	_hint.offset_right = 700
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", int(30 * SafeArea.ui_scale()))
	_hint.add_theme_color_override("font_color", Color(0.95, 0.95, 1.0))
	_hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_hint.add_theme_constant_override("outline_size", 8)
	_hint.modulate.a = 0.0
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_hint)
	_compass = WorldHUD.Compass.new()
	_compass.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_compass.cam = _cam
	_compass.label = COMPASS_LABEL
	_root.add_child(_compass)
	SafeArea.fit(_compass)
	# (16 November, Gary, "Remove the able to skip the prologue": no Skip
	# button; it came up once the memory had been seen, from 12 November.
	# 3 December, his yes to the story critic: a Skip, held, once the player
	# has finished the Prologue once, in any save: Game.prologue_finished)
	if Game.prologue_finished():
		_make_skip()
	_wind = _sound("storm_wind", WIND_DB, true)
	_cry = _sound("baby_cry", -6.0, true)


func _rect(col: Color, a: float) -> ColorRect:
	var r := ColorRect.new()
	r.color = col
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.modulate.a = a
	_root.add_child(r)
	return r


## A sound from assets/sfx (Gary's: storm_wind, a loop, and baby_cry), or
## nothing until it's there.
func _sound(nm: String, db: float, loop: bool) -> AudioStreamPlayer:
	for ext in ["ogg", "wav", "mp3"]:
		var p := "res://assets/sfx/%s.%s" % [nm, ext]
		if ResourceLoader.exists(p):
			var s: AudioStream = load(p)
			if loop and s is AudioStreamOggVorbis:
				(s as AudioStreamOggVorbis).loop = true
			var a := AudioStreamPlayer.new()
			a.stream = s
			a.volume_db = db
			add_child(a)
			return a
	return null


# ================================================================== play ===

## Keeps the place's bed of sound (Ambience) out of the memory while it
## plays, and lets it back after; however the memory ends, or is taken away.
var _hushed := false

func _hush(on: bool) -> void:
	if on == _hushed:
		return
	_hushed = on
	Ambience.hush = maxi(0, Ambience.hush + (1 if on else -1))


func _exit_tree() -> void:
	_hush(false)
	Figure3D.as_signed_off(false)
	DuelCracks.ice = false
	if _slowed:
		Engine.time_scale = 1.0   # (taken away in the middle of a blow's slow motion)


## Plays the whole memory; returns once it has ended on black.
func play() -> void:
	_hush(true)   # (the storm is this memory's own sound: no bed from the world it's played over)
	_ov = Cine.overlay(w) if w != null else _own_overlay()
	if w != null:
		_ov.black(false)
	Music.play(["white_sky", "sigilfall"], 2.0)
	if _wind != null:
		_wind.play()
	# (24 November: each part named to the speed log, PerfLog)
	PerfLog.at("snow: the opening")
	await _open()
	if not _skipping:
		PerfLog.at("snow: the sky tears")
		await _sigilfall()
	if not _skipping:
		PerfLog.at("snow: the walk")
		await _walk()
	if not _skipping:
		PerfLog.at("snow: the crater")
		await _crater()
	if not _skipping:
		PerfLog.at("snow: the hunter")
		await _the_hunter()
	if not _skipping:
		PerfLog.at("snow: the flashes")
		await _flashes()
	if not _skipping:
		await _late_caption()
	if not _skipping:
		PerfLog.at("snow: Bram's duel")
		await _duel()
	if not _skipping:
		PerfLog.at("snow: the walk out")
		await _walk_out()
	PerfLog.at("snow: the end and the title")
	await _close()


func _own_overlay() -> CineOverlay:
	var ov := CineOverlay.new()
	add_child(ov)
	return ov


## The Skip button, held (HoldSkip), top right as the films have it: only
## once the Prologue's been finished (see the note at the top).
var _skip_btn: Button
var _skip_hs: HoldSkip

func _make_skip() -> void:
	var lay := CanvasLayer.new()
	lay.layer = 30   # (over the lines' overlay)
	add_child(lay)
	_skip_btn = UITheme.button(HoldSkip.TEXT, false, 260)
	_skip_btn.anchor_left = 1.0
	_skip_btn.anchor_right = 1.0
	_skip_btn.focus_mode = Control.FOCUS_NONE
	SafeArea.watch(_skip_btn, func() -> void:
		var mg := SafeArea.insets()
		_skip_btn.offset_left = -310 - mg.z
		_skip_btn.offset_right = -40 - mg.z
		_skip_btn.offset_top = 36 + mg.y
		_skip_btn.offset_bottom = 132 + mg.y)
	lay.add_child(_skip_btn)
	# (no keys: the walk and the duel's moves are the keys' and taps' here)
	_skip_hs = HoldSkip.attach(_skip_btn, false)
	_skip_hs.done.connect(func() -> void:
		_skip_btn.visible = false
		_skip_hs.on = false
		PlayRecord.note("skipped", "", "the player held Skip on the Night of the White Sky")
		skip())


## Skips the rest: the white, then the last line and the attic. The play-
## throughs hurry past the memory with it, and since 3 December the Skip
## button does (once the Prologue's been finished).
func skip() -> void:
	_skipping = true
	if _ov != null and _ov._waiting:
		_ov._next.emit()
	if _ov != null and _ov.passing:
		# (a line said over the walk: down with it, and its voice)
		_ov.end_over()
		VoiceLines.stop(w if w != null else self)
	# (the critic's G26: the Warg's ember and the growl under the wait, if
	# it's skipped while he's choosing; only the tap put them out)
	_ember_off(0.0)
	_coil_bed_off(0.0)
	_tapped = true


# --- 1. the sky ---------------------------------------------------------
## The caption on black; then Bram from behind under the night sky, his to
## walk about from the first moment, while Morrowen speaks over him. Her
## line ends on its own (voiced) or on a tap; the walk goes on through it.
func _open() -> void:
	_flat = WALK_FROM
	_bram.position = Vector3(WALK_FROM.x, height(WALK_FROM.x, WALK_FROM.z), WALK_FROM.z)
	_face(_bram, Vector3.FORWARD)
	_cam_yaw = PI
	_cam_mode = "roam"
	_cam_pos = Vector3.ZERO   # (snaps to its place behind him on the first frame)
	_cam.fov = 50.0
	if warm_sigils and not _warmed:
		_warm_sigils()   # (under the caption's black, a few frames; not waited for)
	# the duel built now too, under the caption's black, and the black held
	# until it is (11 November, Gary: "Whole game running slow keeps freezing
	# especially when Bram goes to pick up baby": see _prepare_duel)
	var early := prep_early
	if early:
		_prepare_duel()
	if not _warmed:
		_warm_ice_sounds()   # (under the caption's black too; not waited for)
	# (19 November, Gary: "the whole prologue feels rushed": the opening's
	# caption held 3.4 s, was 2.6; the black lifts over 2.2 s, was 1.4; the
	# wide shot hangs and comes down slower, OPEN_*)
	await _ov.caption(CAPTION[0], CAPTION[1], 3.4)
	if _skipping:
		return
	var held := 0.0
	while early and not _prep_done and held < DUEL_WARM_MAX and not _skipping:
		await get_tree().process_frame
		held += get_process_delta_time()
	# (14 November) it opens high and far off, him small in the Shardlands,
	# and comes down behind him (_open_k: the roaming camera's own picture is
	# what it comes down to). The walk is his from the first frame all the
	# same: steered, he sets off at once and the camera hurries in after him.
	# How to walk is shown as it arrives.
	_open_k = 1.0
	_open_t = 0.0
	# (the black lifts quicker than it did, 1.4 s for 2.2: the wide shot is
	# to be seen whole before it starts down)
	_fade(_black, 0.0, 2.2)
	_roam = true
	await _wait(0.8)
	while _open_k > OPEN_LINE_AT and not _skipping:
		await get_tree().process_frame
	_line_over = false
	_say_over(OPEN)
	while _open_k > OPEN_HINT_AT and not _skipping:
		await get_tree().process_frame
	if not _skipping and _vel.length() < 0.05:
		_show_hint(HOW_WALK)
	# (1 December, Gary's "1 yes": the sky tears at a place on the walk, not
	# at a time. It waited for her line's end, thirteen and a half seconds:
	# a man who walked from the first second was at the crater's lip by
	# then, the sky opened over the bowl, and the hooded figure in the snow
	# was never seen. Now it tears as he comes within TEAR_AT of the crater,
	# her line going on over it; standing, at her line's end as before.)
	while not _line_over and _crater_dist() > TEAR_AT and not _skipping:
		await get_tree().process_frame


## The opening's wide shot (14 November, Gary's yes to "an opening wide shot:
## camera high and far with Bram tiny in the Shardlands, sweeping down behind
## him before the player takes control"): where the camera is at first and
## what it looks at, from where he stands (m: behind him, high, off to his
## right; the crater's light ahead of him), its lens, how long it hangs
## there as the black lifts and how long it takes to come down; steered
## meanwhile (the pad, a key, a tap on the snow), it comes in in OPEN_HURRY
## instead. _open_k: 1 up there .. 0 behind him.
## (The place was looked for: from behind his right a great shard stood
## square in the middle of the picture with the crater's light behind it;
## from higher and further back two of them walled the picture in on either
## side. From here none stands near, he's small in the foot of the picture a
## little right of its middle, and the crater's light is at its heart.)
## Morrowen's line waits for the camera to be half way down (OPEN_LINE_AT):
## spoken at once, its words lay across the foot of the picture, over him.
const OPEN_FROM := Vector3(-7.0, 10.0, 18.0)
const OPEN_LOOK := Vector3(0.0, 1.0, -30.0)
const OPEN_LENS := 44.0
## (19 November: 2.8, 5.8 and 1.6, were 1.9, 4.6 and 0.9)
const OPEN_HANG := 2.8
const OPEN_SECS := 5.8
## (24 November: OPEN_HURRY 1.0, was 1.6: steered, he was a speck under a
## camera still a second and a half from him, which read as the walk not
## answering)
const OPEN_HURRY := 1.0
const OPEN_LINE_AT := 0.5
const OPEN_HINT_AT := 0.12
var _open_k := 0.0
var _open_t := 0.0


## The wide shot's frame of time: hung, then down; hurried once he's steered.
func _open_step(delta: float) -> void:
	_open_t += delta
	var steered := _vel.length() > 0.08 or _move_target != Vector3.INF
	if steered:
		_open_k = maxf(0.0, _open_k - delta / OPEN_HURRY)
	elif _open_t > OPEN_HANG:
		_open_k = maxf(0.0, _open_k - delta / OPEN_SECS)
	if _skipping:
		_open_k = 0.0


## The ice's stand-in sounds made now, under the black, one a frame (Sfx
## makes a stand-in the first time it's asked for: a tenth of a second's
## work each, which would be a catch in the walk).
func _warm_ice_sounds() -> void:
	for nm in ["ice_ring", "ice_crack", "ice_shatter", "mark_wake", "circle_draw", "child_tune"]:
		Sfx.get_stream(nm)
		await get_tree().process_frame


## A line spoken over whatever's happening (the walk goes on under it);
## _line_over goes true when it's done.
func _say_over(line: Dictionary) -> void:
	await _say(line)
	_line_over = true


## Morrowen's line over the walk in (SENT_SAY), once, and not over another
## line.
func _say_sent(after := 0.0) -> void:
	if sent_said or _skipping:
		return
	sent_said = true
	_sent_on = true
	if after > 0.0:
		await _wait(after)
	var waited := false
	while (not _line_over or (_ov != null and (_ov.passing or _ov.waiting()))) and not _skipping:
		waited = true
		await get_tree().process_frame
	if waited:
		await _wait(SENT_GAP)
	var line := {}
	line["who"] = SENT_WHO
	line["say"] = SENT_SAY
	_sent_saying = true
	sent_voice = await _say_passing(line)
	_sent_saying = false
	_sent_on = false


## (2 December, Gary's "2 yes" to "one line of Morrowen's saying this was
## Bram's last errand, and his name would come out of her book when it was
## done; the signing then costs him his freedom on screen".) Bram's story,
## as Gary set it down on 30 November (docs/script/bram_debt.md): he owed
## Kaethis from a life before, served it, and the child was the last thing
## she asked of him; his payment was life and a clean slate. Nothing said it.
## Now, over the first sight of the child in the bowl and the walk down to
## it (said over the walk, never waited on; the pick-up prompt waits for its
## end): "It was the last thing asked of him. Bring the child out of the
## Shardlands, and his own name would come out of my book." So PAGE_PRICE
## ("...only by writing another name in its place") lands on a man who was
## about to be free, his name goes back into the book as he signs, and
## OUT_DEBT ("He walked out of the Shardlands with the child in his coat,
## and the child's death in his own name.") answers it at the end: he did
## bring the child out, and his name went in, not out. Plain strings, as
## SENT's are (the voice sheet's LATE). `errand_line` false leaves it out
## (the tests' before); `errand_said`, `errand_voice`: the tests'.
const ERRAND_WHO := "morrowen"
const ERRAND_SAY := "It was the last thing asked of him. Bring the child out of the Shardlands, and his own name would come out of my book."
const ERRAND_GAP := 0.5
static var errand_line := true
var errand_said := false
var errand_voice := 0.0
var _errand_saying := false

## (`after`: a beat first, CRY_BEAT; the line's counted as on its way from
## the start of it, so nothing waiting on it goes on without it)
const CRY_BEAT := 0.5
## (the tests: when the first cry was heard, by the scene's clock, and how
## long after it Morrowen's line at the bowl began, s; -1 not yet)
var _cry_t := -1.0
var errand_after_cry := -1.0

func _say_errand(after := 0.0) -> void:
	if not errand_line or errand_said or _skipping:
		return
	errand_said = true
	_errand_saying = true
	if after > 0.0:
		await _wait(after)
	if _skipping:
		_errand_saying = false
		return
	# (after her line of the walk in, if it's still being said)
	var waited := false
	while (_sent_on or (_ov != null and (_ov.passing or _ov.waiting()))) and not _skipping:
		waited = true
		await get_tree().process_frame
	if waited:
		await _wait(ERRAND_GAP)
	var line := {}
	line["who"] = ERRAND_WHO
	line["say"] = ERRAND_SAY
	if _cry_t >= 0.0:
		errand_after_cry = _t - _cry_t
	errand_voice = await _say_passing(line)
	_errand_saying = false


## A line said over the walk that neither waits for a tap nor takes one
## (CineOverlay.say_over): up for its recording's length, or with none for
## its reading time (`brisk`: a shorter one), and gone by itself (returns
## its recording's length, 0 with none). A press on
## the screen while it's up is the walk's (_say's line would be tapped past
## by it).
var _passing_no := 0

func _say_passing(line: Dictionary, brisk := false) -> float:
	if _skipping:
		return 0.0
	var who := String(line.who)
	var host: Node = w if w != null else self
	var secs := VoiceLines.play(host, who, String(line.say), String(line.get("vo", "")))
	var nm: String = w._speaker(who) if w != null else who.capitalize()
	var text: String = w._fmt(String(line.say)) if w != null else String(line.say)
	var speed := maxf(0.4, float(Game.settings.get("text_speed", 1.0)))
	var read := (CineOverlay.READ_BASE + text.length() * CineOverlay.READ_PER_CHAR) / speed
	if brisk:
		read = (1.2 + text.length() * 0.045) / speed   # (a word in a fight: as the moves' lines, _move_line)
	_mouth(who, secs, text)
	_passing_no += 1
	var mine := _passing_no
	await _ov.say_over(nm, text, secs if secs > 0.0 else read, secs > 0.0, maxf(1.0, read) if secs > 0.0 else 0.0)
	# (8 December, evening: unless a line begun since has the mouth: "Get back
	# from him." begins in the breath "Not yet. Not yet." is still up for)
	if _passing_no == mine:
		_mouth(who, 0.0, "")
	return maxf(secs, 0.0)


## What the tear first brings, drawn once under the caption's black and
## freed (8 November, Gary: "After Morrowen speaks at the beginning it
## glitches for a bit": the moment her line ended the Sigils began, and
## everything they're made of was made then, for the first time, in the
## seconds after it: a card of each new colour read its painting off the
## disk (eight paintings of 1536 pixels) and compiled its own copy of the
## card shader, each colour's pool its own copy of the pool's, the first
## ribbon the streak shader, the first sparks and the first strike's sparks
## their particle shaders. Each came as a hitch, spread over the first
## seconds of the tear). Now, while the caption is still on black, a pit
## stands small in front of the camera for a few frames with a card of every
## colour, each with its sparks and its pool, a ribbon, a streak and a
## strike's sparks (one colour a frame, so no frame does it all), the hunter
## is drawn once faded and once whole (its first showing is the glimpse on
## the way), and his look-up clip is made sure of (his own model has it; a
## stand-in would borrow it from another file here, not as the sky opens);
## then the pit goes. Nothing of it is seen: the screen is black, and the
## pit is a twentieth of its size. `warm_sigils` false leaves it out (the
## hitch test's before).
var warm_sigils := true
## Where the pit stands, from him (m): in front of his chest, in the
## camera's view but behind his back from where it stands over his right
## shoulder, so even with the caption tapped through early nothing of it
## shows.
const WARM_AT := Vector3(-0.3, 1.0, -1.2)

func _warm_sigils() -> void:
	if not is_inside_tree() or _set == null:
		return
	var pit := Node3D.new()
	pit.name = "Warm"
	pit.position = _bram.position + WARM_AT
	pit.scale = Vector3.ONE * 0.05
	_set.add_child(pit)
	# the ribbon, a streak and a strike's sparks (one of each: their shaders
	# are shared by every colour)
	var col0: Color = SIGIL_COLS[0]
	var trail := _trail_mesh(col0)
	trail.transform = Transform3D(Basis(Vector3(1.3, 0, 0), Vector3(0, -0.8, 0), Vector3(0, 0, 1)), Vector3(0.3, 0.4, 0))
	pit.add_child(trail)
	var streak := _streak_mesh(col0)
	streak.transform = Transform3D(Basis(Vector3(0.9, 0, 0), Vector3(0, 2.0, 0), Vector3(0, 0, 1)), Vector3(-0.3, 1.0, 0))
	pit.add_child(streak)
	var burst := _impact_sparks(col0)
	burst.one_shot = false
	pit.add_child(burst)
	burst.emitting = true
	# (and the frost off the ice: _frost_puff)
	var frost := _frost_puff(Vector3.ZERO, Vector3.RIGHT, true)
	if frost != null:
		frost.reparent(pit, false)
		frost.position = Vector3(0.2, 0.6, 0)
	# a strike's light on it all (the Compatibility renderer makes another
	# variant of a shader for things an omni light falls on, the first time)
	var glow := OmniLight3D.new()
	glow.light_color = col0.lerp(Color.WHITE, 0.4)
	glow.light_energy = 1.0
	glow.omni_range = 0.5   # (the pit only: not the snow a metre under it)
	glow.position = pit.position + Vector3(0, 0.1, 0)
	_set.add_child(glow)
	pit.tree_exiting.connect(glow.queue_free)
	# the hunter: drawn faded (the glimpse fades it in) and then whole, small
	# in the pit's place, and put back as it was (hidden, its size)
	var hunter_was := [_hunter.visible, _hunter.scale, _hunter.position, _hunter._fade]
	_hunter.position = pit.position + Vector3(0.1, -0.1, 0)
	_hunter.scale = Vector3.ONE * 0.05
	_hunter.visible = true
	_hunter._set_fade(0.5)
	# his look up at the tear (borrowed from another model's file if his
	# hasn't it: fetched now, not as the sky opens), and the strikes' sound
	if _bram is Figure3D:
		(_bram as Figure3D)._ensure("look_up")
	if ResourceLoader.exists(STRIKE_SFX):
		load(STRIKE_SFX)
	await get_tree().process_frame
	# a card of each colour with its sparks and its pool, one colour a frame
	for i in SIGIL_COLS.size():
		if not is_instance_valid(pit) or not pit.is_inside_tree() or _done:
			break
		var col: Color = SIGIL_COLS[i]
		var card := sigil_card(col)
		card.position = Vector3(-0.7 + 0.2 * i, 0.4, 0.0)
		card.rotation = Vector3(-0.3, 0.4 * i, 0.1)
		pit.add_child(card)
		if quality >= 1:
			var sparks := _card_sparks(col)
			card.add_child(sparks)
			sparks.emitting = true
		var pool := _pool_mesh(col)
		pool.position = Vector3(-0.7 + 0.2 * i, -0.2, 0.0)
		pool.rotation = Vector3(-PI * 0.5, 0, 0)
		pit.add_child(pool)
		if i == SIGIL_COLS.size() / 2 and is_instance_valid(_hunter):
			_hunter._set_fade(1.0)
		await get_tree().process_frame
	# two more drawn frames for the last of them, then it all goes
	for k in 2:
		await get_tree().process_frame
	if is_instance_valid(_hunter):
		_hunter._set_fade(float(hunter_was[3]))
		_hunter.visible = bool(hunter_was[0])
		_hunter.scale = hunter_was[1]
		_hunter.position = hunter_was[2]
	if is_instance_valid(pit):
		pit.queue_free()


# --- 2. the sky tears ---------------------------------------------------------
## The sky opens over him as he walks (5 November, Gary: "Why does Bram pause
## after Morrowen finishes talking?": he was stopped here for four seconds,
## stood still with the camera on the sky, and it read as the game hanging.
## Nothing takes the walk from him now): the camera behind him lifts its eyes
## to the tear (SKY_LOOK_UP, held SKY_LOOK_HOLD, down again over
## SKY_LOOK_DOWN, the picture still following him), the Sigils begin to
## fall, and if he happens to be standing he looks up himself; then the arrow
## comes up in the corner pointing to the light.
## (19 November: the look up at the tear 1.4 s and held 2.7, were 1.0 and 1.9)
const SKY_LOOK_UP := 1.4
const SKY_LOOK_HOLD := 2.7
const SKY_LOOK_DOWN := 1.3
## How long after the tear begins the arrow comes up (s).
const COMPASS_AT := 2.6

## (the tests: how far he was from the crater when the sky tore, and whether
## it tore for where he was, her line still being said)
var tore_at := -1.0
var tore_by_place := false
var glimpse_seen := false

func _sigilfall() -> void:
	tore_at = _crater_dist()
	tore_by_place = not _line_over
	# the camera's eyes up to the sky and back, the walk going on under it
	var look := create_tween()
	look.tween_property(self, "_sky_look", 1.0, SKY_LOOK_UP).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	look.tween_interval(SKY_LOOK_HOLD)
	look.tween_property(self, "_sky_look", 0.0, SKY_LOOK_DOWN).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _wait(0.5)
	if _skipping:
		return
	var tw := create_tween().set_parallel(true)
	tw.tween_method(func(k: float) -> void: _sky.set_shader_parameter("tear_open", k), 0.0, 1.25, 3.2).set_trans(Tween.TRANS_SINE)
	# (14 November) the light changes hands: what lit him was the moon, low
	# ahead on his right; now it's the tear, ahead and over him, brighter and
	# in its own colour, and every shadow swings round to it (under the white
	# that washes over the screen as it opens). The haze takes its colour, the
	# great shards on the horizon stand out of the dark, the colours hang
	# under it, and the snow glints (_set_sky_k).
	tw.tween_property(_moon, "rotation_degrees", TEAR_ROT, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_moon, "light_color", TEAR_COL, 2.6)
	tw.tween_property(_moon, "light_energy", TEAR_ENERGY, 2.8)
	tw.tween_property(_moon, "light_volumetric_fog_energy", TEAR_HAZE, 2.8)
	tw.tween_property(_tear_light, "light_energy", TEAR_FILL, 3.0)
	tw.tween_property(_env, "ambient_light_energy", TEAR_AMBIENT, 3.0)
	tw.tween_method(_set_sky_k, 0.0, 1.0, 3.2).set_trans(Tween.TRANS_SINE)
	# the white of the tear washes over the screen once, as it opens
	var fl := create_tween()
	fl.tween_interval(1.0)
	fl.tween_property(_white, "modulate:a", 0.55, 0.35)
	if BAKED_LIGHT:
		fl.tween_callback(func() -> void: BakedLight.use(_set, "shards", "torn"))   # (the bounce of the torn sky's light, under the white)
	fl.tween_property(_white, "modulate:a", 0.0, 1.6)
	_strike_burst(6, 0.4)
	if _bram is Figure3D and not (_bram as Figure3D).walking:
		_act(_bram, "look_up")
	_rain_cards(true)
	await _wait(COMPASS_AT)
	if _skipping:
		return
	# the arrow: the way to the light
	_compass.target = CRATER
	_compass.show_compass(true)


# --- 3. the walk ------------------------------------------------------------------
## His to walk (the pad, the keys, a tap on the snow: _process moves him)
## until he reaches the crater's lip; the hunter is glimpsed on the way.
func _walk() -> void:
	var glimpsed := false
	while _crater_dist() > RIM_AT and not _skipping:
		if not glimpsed and _crater_dist() < GLIMPSE_AT:
			glimpsed = true
			_glimpse()
		await get_tree().process_frame
	# (2 December, night: the figure goes as he nears the lip, _figure_near;
	# anything of it still going is finished here, the rim's is the same one)
	_end_glimpse()
	_roam = false
	_vel = Vector3.ZERO
	_set_walking(_bram, false)
	_move_target = Vector3.INF
	_hide_hint()
	_compass.show_compass(false, 0.8)


## How far he is from the crater's middle, on the plan.
func _crater_dist() -> float:
	return Vector2(_flat.x - CRATER.x, _flat.z - CRATER.z).length()


## The way he's facing, flat.
func _heading() -> Vector3:
	if _bram is PaperDoll:
		var f: Vector3 = (_bram as PaperDoll).facing()
		f.y = 0.0
		if f.length() > 0.01:
			return f.normalized()
	return Vector3.FORWARD


## A tap on the snow: walk there (the ray from the camera through the tap,
## marched down onto the snow).
func _tap_snow(pos: Vector2) -> void:
	if not _roam or _cam == null:
		return
	# (24 November: a line said over the walk leaves the screen to the walk,
	# _say; a tap on the line itself moves the line on)
	if _ov != null and _ov.waiting() and _ov.line_rect().has_point(pos):
		_ov.tap()
		return
	var vpp := Vector2(pos.x / maxf(1.0, _root.size.x) * float(_vp.size.x), pos.y / maxf(1.0, _root.size.y) * float(_vp.size.y))
	var from := _cam.project_ray_origin(vpp)
	var dir := _cam.project_ray_normal(vpp)
	var t := 0.5
	var last := from
	while t < 90.0:
		var p := from + dir * t
		if p.y <= height(p.x, p.z):
			# between last and p: halve in
			var a := last
			var b := p
			for k in 6:
				var m := (a + b) * 0.5
				if m.y <= height(m.x, m.z):
					b = m
				else:
					a = m
			_move_target = Vector3(b.x, 0.0, b.z)
			return
		last = p
		t += 0.5


## The hunter, off to the side in the snow ahead, for a few seconds: then a
## gust and it's gone. (8 November, Gary: "Think there needs to be more of a
## pause or action before hooded figure shows up": it faded in the moment he
## came within GLIMPSE_AT, with nothing to say anything was there.) Now the
## storm drops first: the wind falls away and the music dips under it, the
## Sigils stop coming down and the snow thins (GLIMPSE_HUSH); the camera's
## eyes are drawn off to the side of the way ahead (GLIMPSE_EYES of the way
## to it, the picture still following him) and his head turns with them; a
## gust lifts the snow there, and as it thins the figure is standing in it,
## watching him (GLIMPSE_FORM), held (GLIMPSE_HOLD); then the wind comes
## back with a gust, and it's gone. The walk stays his the whole time
## (5 November, Gary: nothing should take it from him).
const GLIMPSE_HUSH := 1.6
const GLIMPSE_EYES := 0.5
const GLIMPSE_FORM := 1.8
const GLIMPSE_HOLD := 3.0
## Its sounds on the walk (29 November): the whisper as it forms (dB), and
## when the dark hit is started (s after the gust: the recording's hit is
## 0.34 s in, so it lands as the fade's all but whole) and how loud.
const GLIMPSE_WHISPER_DB := -4.0
const GLIMPSE_HIT_AT := 1.05
const GLIMPSE_HIT_DB := -2.0
## The rim's (29 November): the strike's crack and roll for the ice's crack
## and the far thunder, and the dark hit under it as the shape is seen.
const RIM_THUNDER_DB := -1.0
const RIM_HIT_DB := -3.0
var _gust_quiet := false
## How loud the wind is at its height, and in a hush (dB).
const WIND_DB := -14.0
const WIND_HUSH_DB := -32.0
var _glimpse_at := Vector3.INF   # where the roaming camera's eyes are drawn
var _glimpse_look := 0.0         # 0..1: how far they're drawn there

func _glimpse() -> void:
	_glimpsing = true
	glimpse_seen = true
	_glimpse_n += 1
	var n := _glimpse_n
	var f := _heading()
	var at := _bram.position + f * 9.0 - f.cross(Vector3.UP) * 7.5
	at.y = height(at.x, at.z)
	_glimpse_at = at + Vector3(0, 1.3, 0)
	# the hush: the wind falls away, the music dips, the Sigils stop and the
	# snow thins
	_wind_to(WIND_HUSH_DB, GLIMPSE_HUSH)
	Music.duck(GLIMPSE_HUSH + GLIMPSE_FORM + GLIMPSE_HOLD + 0.6 + SENT_STAY_MAX * 0.8, 9.0)
	_raining = false
	_storm_to(0.35, 0.45, GLIMPSE_HUSH)
	await _wait(GLIMPSE_HUSH * 0.55)
	if n != _glimpse_n:
		return
	# the eyes drawn off to it, his head turning with them
	create_tween().tween_property(self, "_glimpse_look", 1.0, 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if _bram is Figure3D:
		(_bram as Figure3D).eyes_on(_glimpse_at + Vector3(0, 0.6, 0))
	await _wait(GLIMPSE_HUSH * 0.45)
	if n != _glimpse_n:
		return
	# a gust lifts the snow there, and it's standing in it
	_gust(at)
	_hunter.position = at
	_hunter.look_at_dir(_bram.position - _hunter.position)
	_hunter.visible = true
	_hunter.fade_to(1.0, GLIMPSE_FORM)
	# (29 November, Gary: "When the hooded creature appears for the first
	# time I don't like the sound effect change it to something better".
	# It came in silent, and went in the gust with the ice's high ring.) Now
	# its own: a whisper on the breeze as it forms, and as it's all but whole
	# a dark rush that lands as a deep hit (tools/fit_hunter_sounds.py, real
	# recordings, CC0).
	_snd("hunter_whisper", 1.0, GLIMPSE_WHISPER_DB)
	get_tree().create_timer(GLIMPSE_HIT_AT, false).timeout.connect(func() -> void:
		if not _skipping and not _done:
			_snd("hunter_reveal", 1.0, GLIMPSE_HIT_DB))
	# (30 November, night) Morrowen, over it standing there: why he's out
	# here, and that he isn't the only one. It stays until she's said it.
	# (2 December, night: and if he's sent it off before then by walking up
	# to it, she still says it, over the walk: FIGURE_GONE_AT)
	get_tree().create_timer(SENT_AFTER, false).timeout.connect(func() -> void:
		if not _skipping and not _done and glimpse_seen and not _out:
			_say_sent())
	# held, until its time's up and her line is said (SENT_STAY_MAX at most
	# past its hold); or (2 December, night) until he comes too near it, or
	# near the crater's lip, and it goes at once (_figure_near)
	var el := 0.0
	var stay := 0.0
	while not _skipping:
		if figure_goes and _figure_near():
			figure_fled = true
			break
		if el >= GLIMPSE_FORM + GLIMPSE_HOLD and (not _sent_saying or stay >= SENT_STAY_MAX):
			break
		await get_tree().process_frame
		var dt := get_process_delta_time()
		el += dt
		if el >= GLIMPSE_FORM + GLIMPSE_HOLD:
			stay += dt
	# the storm back with a gust over it, and it's gone
	if is_instance_valid(_hunter) and n == _glimpse_n:
		_wind_to(WIND_DB, 0.7)
		_storm_to(1.0, 1.0, 0.7)
		_gust(_hunter.position)
		# (its whisper again, lower, carried off in the gust; the gust that
		# follows on him has no ring of ice this once: _gust_quiet)
		_snd("hunter_whisper", 0.82, GLIMPSE_WHISPER_DB - 3.0)
		_gust_quiet = true
		if _bram is Figure3D:
			(_bram as Figure3D).eyes_on(null)
		create_tween().tween_property(self, "_glimpse_look", 0.0, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		if figure_fled:
			# (sent off: the music back up with the storm, not left dipped for
			# the rest of a hold it didn't get)
			Music.duck(0.6, 9.0)
		await _hunter.fade_to(0.0, FIGURE_GONE_SECS if figure_fled else 0.9)
		if n != _glimpse_n:
			return   # (the walk ended under it and finished it: _end_glimpse)
		_hunter.visible = false
	if n != _glimpse_n:
		return
	_raining = true
	# (14 November: and the storm's return is a gust on him too, _gust_step)
	_glimpsing = false
	_gust_next = _t
	_gust_force = true


## (2 December, night, Gary: "Shard hunter should disappear if Bram gets too
## close. Slowing Bram down looks weird".) Since the afternoon his pace had
## died away as he walked at the figure (and as he neared the crater's lip
## under it), and he came to a stand a few steps off it: it looked as if
## something held him. Now nothing touches his pace. The figure is there
## only as long as he keeps off: come within FIGURE_GONE_AT of it, or within
## GLIMPSE_STAY of the lip, and it goes at once in its gust (FIGURE_GONE_SECS,
## quicker than its own going), the storm back with it; Morrowen's line is
## said over the walk all the same. `figure_goes` false: it stands its time
## whatever he does, and nothing slows him (the tests' "walkthrough", to
## show he'd walk into it). `figure_fled`: it went because he came near (the
## tests'); `figure_nearest`: the nearest he came to it while it stood (m).
const FIGURE_GONE_AT := 5.0
const FIGURE_GONE_SECS := 0.6
static var figure_goes := true
var figure_fled := false
var figure_nearest := INF
## (whose glimpse is running: the walk's end finishes one still going)
var _glimpse_n := 0

func _figure_near() -> bool:
	if not is_instance_valid(_hunter) or not _hunter.visible:
		return false
	var d := Vector2(_flat.x - _hunter.position.x, _flat.z - _hunter.position.z).length()
	figure_nearest = minf(figure_nearest, d)
	return d < FIGURE_GONE_AT or _crater_dist() - RIM_AT < GLIMPSE_STAY


## The glimpse finished at once (he's at the lip with it still going: the
## rim's own figure is the same one, and must be left to the rim).
func _end_glimpse() -> void:
	if not _glimpsing:
		return
	_glimpse_n += 1
	if is_instance_valid(_hunter):
		_hunter.stop_fade()
		_hunter._set_fade(0.0)
		_hunter.visible = false
	_glimpse_look = 0.0
	_raining = true
	_glimpsing = false
	_gust_next = _t
	_gust_force = true


## The wind's loudness to `db` over `secs`.
func _wind_to(db: float, secs: float) -> void:
	if _wind != null:
		create_tween().tween_property(_wind, "volume_db", db, secs).set_trans(Tween.TRANS_SINE)


## The storm's snow to `blown` of its driven sheets and `fall` of its flakes
## (0..1 of how many there are, and how fast they go: at the hunter's coming
## the snow all but hangs in the air), over `secs`.
func _storm_to(blown: float, fall: float, secs: float) -> void:
	_walk_storm = blown
	var tw := create_tween().set_parallel(true)
	var pairs: Array = [[_blown, blown], [_mist, blown], [_snow, fall], [_near_snow, fall]]
	# (29 November) the snow off the crystals' points hushes with the wind:
	# fewer wisps, not slower ones (slowed, they hung by the point as a puff)
	for sd in _spindrift:
		if sd != null and is_instance_valid(sd):
			tw.tween_property(sd, "amount_ratio", clampf(blown, 0.0, 1.0), secs)
			tw.tween_property(sd, "speed_scale", clampf(0.6 + 0.4 * blown, 0.6, 1.0), secs)
	for pair in pairs:
		var p := pair[0] as GPUParticles3D
		if p == null or not is_instance_valid(p):
			continue
		var k := float(pair[1])
		tw.tween_property(p, "amount_ratio", clampf(0.25 + 0.75 * k, 0.0, 1.0), secs)
		tw.tween_property(p, "speed_scale", clampf(k, 0.08, 1.0), secs)


# --- 4. the crater --------------------------------------------------------------
## On the lip: the bowl below him and the child in its light at the bottom,
## seen and held (4 November, Gary: "you should be able to see there is
## something there, not just there one second"); then down to it, the
## camera coming down with him and the child kept in the picture; the
## pick-up (gated), the child in his arms.
var _ad := Vector3.FORWARD    # the way he came down into the crater, flat
var _bottom := Vector3.ZERO   # where he stands by the child

func _crater() -> void:
	_ad = CRATER - _bram.position
	_ad.y = 0.0
	_ad = _ad.normalized()
	var rt := _ad.cross(Vector3.UP)
	_face(_bram, _ad)
	var b := _bram.position
	# where he kneels: square on to the bundle's side, so it lies across in
	# front of his knees and a hand goes under each end of it (6 November;
	# he used to come at it end on, and one hand couldn't reach the far end),
	# on the side of it he came down from
	var kd := _kneel_dir(_ad)
	_bottom = _kneel_spot(kd)
	_bottom.y = height(_bottom.x, _bottom.z)
	# over his shoulder from the rim, high, down into the bowl: him on the
	# lip, the light and the child at the bottom
	var reveal := b - _ad * 2.6 + rt * 1.3 + Vector3(0, 3.4, 0)
	# (14 November: the walk's camera rises to it, REVEAL_RISE, where it used
	# to cut; a cut only if he came at the rim from so far round that the
	# camera would have to swing through him)
	var child_look := _baby.position + Vector3(0, 0.3, 0)
	if _cam_pos != Vector3.ZERO and _cam_pos.distance_to(reveal) < 6.0 and (_cam_pos - b).dot(_ad) < 0.0:
		_cam_mode = "fixed"   # (the walk's camera lets go of it)
		var lens := create_tween()
		lens.tween_property(_cam, "fov", 44.0, REVEAL_RISE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_drift(_cam_pos, reveal, _cam_look, child_look, REVEAL_RISE)
	else:
		_shot(reveal, child_look, 44.0)
	_child_beacon(true)
	if beacon_low_for_look:
		create_tween().tween_property(self, "_beacon_k", BEACON_LOOK, 0.6).set_trans(Tween.TRANS_SINE)
	# (from the rim the column would stand over the whole picture: it has
	# sunk as he came near, _process, and goes; the child's own small light
	# is what's seen)
	create_tween().tween_property(self, "_shaft_k", 0.0, REVEAL_RISE * 0.6)
	if _cry != null:
		_cry.play()
	_cry_t = _t
	# (he came all the way without the glimpse on the way: her line of the
	# walk in over the first sight of the bowl, _say_sent)
	# (2 December, night, Gary: "Need half a second pause before Morrowen says
	# her line after we hear the baby cry for first time": she began on the
	# cry's first frame. Now the cry is heard alone for CRY_BEAT first.)
	if not sent_said:
		_say_sent(CRY_BEAT)
	# (2 December) and what it was to him: his last errand (_say_errand)
	_say_errand(CRY_BEAT)
	await _wait(maxf(REVEAL_SECS, REVEAL_RISE + 0.5))
	if _skipping:
		return
	_shot(reveal, child_look, 44.0)   # (where the rise ended: the way down starts from it)
	# down the slope to it, the camera coming down behind him and keeping
	# the child in the middle of the picture
	var krt := kd.cross(Vector3.UP)
	var close := _bottom - kd * 2.4 + krt * 1.1 + Vector3(0, 2.3, 0)
	var secs := DOWN_SECS
	var way := _bottom - b
	way.y = 0.0
	if _bram is PaperDoll and way.length() > 0.05:
		(_bram as PaperDoll).face(way.normalized(), _cam)
	_drift(reveal, close, _baby.position + Vector3(0, 0.3, 0), _baby.position + Vector3(0, 0.1, 0), secs)
	if beacon_low_for_look:
		create_tween().tween_property(self, "_beacon_k", 1.0, secs * 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_set_walking(_bram, true)
	if _bram is Figure3D:
		(_bram as Figure3D).pace = b.distance_to(_bottom) / secs
	var from := b
	# (7 December, Gary: "Bram body glitches before you press something to
	# pick up the baby". He walked straight down to his place by the child
	# and, there, was turned square on to it at the turn's own pace: a
	# quarter turn and more in a quarter of a second, on the spot, his walk
	# still running out under him, a leg flung out and an arm swinging over
	# the bundle. Now his way down curves in to his place (`approach_curved`):
	# down towards a point APPROACH_BACK behind it, then the last of it
	# straight in, facing the way he goes all the way, so he comes to it
	# already square on and stops.)
	var ctrl := _bottom - kd * minf(APPROACH_BACK, from.distance_to(_bottom) * 0.45)
	ctrl.y = height(ctrl.x, ctrl.z)
	if approach_curved and _bram is Figure3D:
		var arc := 0.0
		var lp := from
		for i in range(1, 17):
			var q := _bezier(from, ctrl, _bottom, float(i) / 16.0)
			arc += lp.distance_to(q)
			lp = q
		(_bram as Figure3D).pace = arc / secs
	# (by the frames' own clock, as the camera's drift is, so the two keep
	# step however slowly the frames come)
	var el := 0.0
	while el < secs:
		if _skipping:
			return
		await get_tree().process_frame
		el = minf(secs, el + get_process_delta_time())
		var p := from.lerp(_bottom, el / secs)
		if approach_curved:
			# (eased off at the very end, as a man slows to stop)
			var u := el / secs
			u = u if u < 0.85 else 0.85 + (1.0 - pow(1.0 - (u - 0.85) / 0.15, 2.0)) * 0.15
			p = _bezier(from, ctrl, _bottom, u)
			var tan := _bezier(from, ctrl, _bottom, minf(1.0, u + 0.02)) - _bezier(from, ctrl, _bottom, maxf(0.0, u - 0.02))
			tan.y = 0.0
			if _bram is PaperDoll and tan.length() > 0.001:
				(_bram as PaperDoll).face(tan.normalized(), _cam)
			# (his stride slowing with him)
			var dt := get_process_delta_time()
			if _bram is Figure3D and dt > 0.0:
				var v := Vector2(p.x - _bram.position.x, p.z - _bram.position.z).length() / dt
				var fg := _bram as Figure3D
				fg.pace = lerpf(fg.pace, v, 1.0 - exp(-dt / 0.15))
		p.y = height(p.x, p.z)
		_bram.position = p
	_set_walking(_bram, false)
	if _bram is Figure3D:
		(_bram as Figure3D).pace = 0.0
	# square on to it (turned as a man turns, not snapped)
	_ad = kd
	rt = _ad.cross(Vector3.UP)
	if _bram is PaperDoll:
		(_bram as PaperDoll).face(_ad, _cam)
	_cam_yaw = atan2(_ad.x, _ad.z)
	if lift_shadow:
		_lay_lift_shadow()
	await _wait(PROMPT_BEAT)
	# (her line over the way down said to its end first: the prompt sits
	# where its words are)
	while _errand_saying and not _skipping:
		await get_tree().process_frame
	_show_hint(HOW_TAKE)
	# (the duel is built already, under the opening's black: _open. Until 11
	# November it was built here, behind the picture, while the prompt waited,
	# and a tap straight away had him kneel and lift the child through it.)
	if not prep_early:
		_prepare_duel()
	_tapped = false
	while not _tapped and not _skipping:
		if Input.is_action_just_pressed("interact"):
			break
		await get_tree().process_frame
	_hide_hint()
	if _skipping:
		return
	# he kneels to it and lifts it, and stands with it; the crying stops in
	# his arms (closer, low over his right shoulder, the child in the middle)
	# (6 November: further round to his right and lower, so the child, lying
	# in front of his right knee, is seen clear of his back as his hands go
	# under it and it comes up in them)
	_shot(lift_cam(_bottom, _ad), _baby.position + Vector3(0, 0.2, 0), 40.0)
	_child_beacon(false)
	await _lift_child()
	if _skipping:
		return
	# high over his shoulder, steeply down at the child in his arms (his face
	# stays out of it: the camera is behind and above him)
	var held: Array = _held_shot()
	_shot(held[0], held[1], 36.0)
	# (15 November, Gary's yes to "a tune for the child": a few soft notes as
	# it's quiet in his arms, the walk's music down under them; heard again
	# when the small hand closes on the light, and when the hero wakes)
	_tune_in()
	tune_played += 1
	# (19 November: a breath on the child in his arms before he speaks)
	await _wait(_bk(HUSH_BEFORE, HUSH_BEFORE_B))
	await _say(HUSH)
	# (19 November) and the child answers him: a small coo, so it's plain who
	# he said it to
	if not _skipping:
		_snd("baby_coo", randf_range(0.97, 1.03), HAND_COO_DB)
		coo_played += 1
	await _wait(_bk(HUSH_AFTER, HUSH_AFTER_B))
	# into his coat, held in his left arm from here on
	_tuck()
	await _wait(_bk(1.3, TUCK_WAIT_B))


## The child's tune in his arms, blended with the music (2 December, night,
## Gary: "can we blend the music and the baby music better rather then it
## just cutting one to the other"). It was the music taken down 15 dB in a
## fifth of a second on the tune's first note, the tune at full from its
## first frame, and the music back up in 0.8 s on its last. Now: the music
## starts easing down as his hands go under the child and the crying dies
## (_tune_under, over TUNE_DOWN: about the length of the lift, so it's low
## as he stands); the tune swells in over TUNE_SWELL; and the music comes
## back up under its last notes, from TUNE_RISE_AT s into it over TUNE_UP,
## so the tune's tail and the music's return cross. Down TUNE_DIP dB, not
## 15: still there under it, and both heard together. `tune_blend` false: as
## it was (the tests' before). `tune_blended`: the tests'.
const TUNE_DIP := 11.0
const TUNE_DOWN := 2.0
const TUNE_SWELL := 0.45
const TUNE_RISE_AT := 4.0
const TUNE_UP := 2.8
static var tune_blend := true
var tune_blended := false

func _tune_under() -> void:
	if tune_blend and not _skipping:
		Music.ease_under(TUNE_DIP, TUNE_DOWN, 30.0, 1.0)


func _tune_in() -> void:
	if _skipping:
		return
	if not tune_blend:
		_snd("child_tune", 1.0, -2.0)
		Music.duck(TUNE_SECS, 15.0)
		return
	var s: Sfx = _screen.sfx if is_instance_valid(_screen) and is_instance_valid(_screen.sfx) else Sfx.shared()
	s.play_swell("child_tune", 1.0, -2.0, TUNE_SWELL)
	Music.ease_under(TUNE_DIP, 0.3, TUNE_RISE_AT - 0.3, TUNE_UP)
	tune_blended = true


## (19 November, Gary: "the whole prologue feels rushed") the moment on the
## child in his arms before "Hush now, little one" (s), and after it, the
## child's coo heard, before it goes into his coat.
const HUSH_BEFORE := 1.1
const HUSH_AFTER := 0.9

## (2 December, evening, Gary: "Shard hunter takes a while to appear then a
## while before the battle starts make both faster - make it all more
## dramatic and excited like the player was watching a Pokémon battle on
## tv".) From the child in his coat to the hooded figure seen in the
## lightning was 7.3 s; from there to the duel's first move about 30 s. Both
## are about half now, and nothing is cut: every beat is still there, each
## played quicker and harder, the way a battle on television cuts. The
## child's moment (HUSH_*_B) a little shorter, the wait after the tuck
## (TUCK_WAIT_B); the stillness and the howl (RIM_*_B); the dark after the
## lightning; its forming and its walk to the edge; its reach for the child
## and his turning away; the pack's eyes snapping open along the rim one
## after another; the cards and the Circle; the flashes of the fight (not
## slowed so much); the caption; the duel's opening shot. And harder: a
## crash zoom on it as the lightning shows it (RIM_ZOOM), the thunder in the
## picture (a shake), a push in on his back as he answers it, and the Circle
## closing with a flash, a shake and the duel's own opening sting
## (_circle_closes). `brisk` false: as it was (the tests' before).
static var brisk := true
const HUSH_BEFORE_B := 0.7
const HUSH_AFTER_B := 0.5
const TUCK_WAIT_B := 0.45

## The brisk value, or as it was.
static func _bk(was: float, now: float) -> float:
	return now if brisk else was


## High over his left shoulder, steeply down at the child held in his left
## arm against his chest: [camera, looking at]. (6 November: it was over his
## right shoulder and a metre back, and his head hid the child.) His face
## stays out of it: the camera is behind and above him.
func _held_shot() -> Array:
	var rt := _ad.cross(Vector3.UP)
	return [_bottom - _ad * 0.45 - rt * 0.5 + Vector3(0, 2.6, 0), _bottom + _ad * 0.3 - rt * 0.05 + Vector3(0, 1.0, 0)]


## The way he faces kneeling to the child: square on to the bundle's side,
## on the side of it nearer `approach` (the way he came).
func _kneel_dir(approach: Vector3) -> Vector3:
	var along := Basis(Vector3.UP, _baby.rotation.y) * Vector3.BACK
	var kd := along.cross(Vector3.UP).normalized()
	return -kd if kd.dot(approach) < 0.0 else kd


## Where he kneels facing `kd`: CHILD_STOP short of the child and a hand's
## width to its left, so it lies in front of his right knee (the one that
## goes down), clear of the forward foot, and under his shoulders.
const CHILD_SIDE := 0.12

func _kneel_spot(kd: Vector3) -> Vector3:
	var p := CRATER - kd * (CHILD_STOP_UP if lift_upright else CHILD_STOP) - kd.cross(Vector3.UP) * CHILD_SIDE
	p.y = height(p.x, p.z)
	return p


# --- the hunter on the rim ----------------------------------------------------
## (8 November, Gary: "Think there needs to be more of a pause or action
## before hooded figure shows up": a heartbeat after the child was tucked into
## his coat it was simply there on the rim.) Now the night goes still first.
## The child is quiet in his coat; the wind falls away, the Sigils stop
## coming down and the snow all but hangs in the air (_storm_to), the
## crater's light sinks (_crater_k) and the music dips; cut wide and low
## behind him, small at the bottom of the bowl with the empty rim above him,
## the camera creeping in (RIM_HUSH). Then a sound up there in the dark: one
## wolf's howl, far off across the ice (RIM_SOUND; 30 November, _far_howl:
## it was a hound's whine, slowed). His head comes up from the
## child to the rim. Snow lifts off the lip in a gust and the shape of
## something stands in it, half there (RIM_FORM_HALF), then whole
## (RIM_FORM), and walks to the edge on its long legs (RIM_STEP) and stops,
## looking down at him. "Not this one." The cards rise. His face is never
## seen: every shot here is from behind him.
## (30 November, evening, Gary: "Lead up to the battle is a little slow when
## Bram and shard hunter are standing in the snow together. Make that bit a
## tiny bit faster". STANDOFF: from the hooded figure whole on the rim to the
## white, about 23.5 s with his line, is about 3.4 s shorter, a seventh.
## Nothing is cut: each wait is a little shorter. It forms in 2.45 s (2.9),
## is at the edge 0.4 s before its arm comes out (0.6); its reach 2.0 s and
## held 1.9 (2.3 and 2.3, 19 November's; 1.8 and 1.5 before that); the
## pack's eyes one every 0.25 s (0.3) with 0.45 before and 0.65 after (0.6,
## 0.9); its cards 1.0 s (1.2), his 0.85 (1.0), the Circle drawn in 1.3 s and
## held 1.8 (1.5, 2.2). The hush and the howl before it's seen, and the
## lightning, are as they were.)
const RIM_HUSH := 3.4
## (30 November: 2.6, was 1.3: the howl has risen and is heard for what it
## is, and his head is up, before the lightning; it dies away under the
## thunder)
const RIM_SOUND := 2.6
## When his head comes up to it (s after it starts), and how loud it is in
## the hush (dB: far off).
const RIM_HEAD_UP := 0.9
const RIM_HOWL_DB := -4.0
const RIM_FORM_HALF := 1.35   # (30 November, evening: was 1.6; see STANDOFF below)
const RIM_FORM := 1.1          # (was 1.3)
const RIM_STEP := 1.2
## How far back from the lip it takes form, and how far it walks to it (m).
const RIM_BACK := 1.6
## The lens on it as it forms and walks to the edge (degrees), and the cold
## light that finds it.
const RIM_LENS := 26.0
const RIM_LIGHT := 1.1
var _hunter_light: OmniLight3D
var _crater_k := 1.0   # the crater's light, 0..1 of its own
## (2 December, evening: brisk) the same beats, quicker: the stillness, the
## howl and his head coming up to it, the forming, the walk to the edge, and
## the first wait on the child before the wide.
const RIM_HUSH_B := 1.5
const RIM_SOUND_B := 1.3
const RIM_HEAD_UP_B := 0.4
const RIM_FORM_HALF_B := 0.5
const RIM_FORM_B := 0.4
const RIM_STEP_B := 0.85
const RIM_FIRST_B := 0.3
## (brisk) the crash zoom as the lightning shows it: the close shot comes in
## on its hood from this lens to RIM_LENS in RIM_ZOOM_SECS, hard, the way a
## battle on television snaps in on the rival as it's first seen; and the
## thunder shakes the picture (RIM_SHAKE).
const RIM_ZOOM_FROM := 40.0
## (brisk) how far in towards what it looks at the camera comes on his "Not
## this one." (of the way), and over how long.
const NOT_THIS_PUSH := 0.22
const NOT_THIS_PUSH_SECS := 1.4
const RIM_ZOOM_SECS := 0.28
const RIM_SHAKE := 0.05
var rim_zoomed := false

func _the_hunter() -> void:
	var rim := CRATER + _ad * RIM_AT
	var rt := _ad.cross(Vector3.UP)
	var b := _bram.position
	var hush := _bk(RIM_HUSH, RIM_HUSH_B)
	var sound := _bk(RIM_SOUND, RIM_SOUND_B)
	var head_up := _bk(RIM_HEAD_UP, RIM_HEAD_UP_B)
	var form_half := _bk(RIM_FORM_HALF, RIM_FORM_HALF_B)
	var form_secs := _bk(RIM_FORM, RIM_FORM_B)
	var step := _bk(RIM_STEP, RIM_STEP_B)
	var first := _bk(1.2, RIM_FIRST_B)
	# the stillness: the child quiet in the high shot a moment longer, as the
	# storm falls away round them
	_wind_to(WIND_HUSH_DB - 4.0, hush)
	_raining = false
	_storm_to(0.15, 0.12, hush)
	create_tween().tween_property(self, "_crater_k", 0.32, hush).set_trans(Tween.TRANS_SINE)
	# (2 December, night: eased down with the storm falling away, over most of
	# the hush, not dropped in a fifth of a second: the tune's music had just
	# come back up under it, _tune_in)
	if tune_blend:
		Music.ease_under(12.0, hush * 0.8, sound + form_half + form_secs + step + 1.5 + hush * 0.2 - 0.4, 0.8)
	else:
		Music.duck(hush + sound + form_half + form_secs + step + 1.5, 12.0)
	# his eyes on the child in his coat (so his head coming up reads)
	if _bram is Figure3D and is_instance_valid(_baby):
		(_bram as Figure3D).eyes_on(_baby.global_position)
	await _wait(first)
	if _skipping:
		return
	# wide and low behind him: small in the bottom of the bowl, the empty
	# rim up the slope ahead, the snow hanging; creeping in
	var w0 := b - _ad * 6.2 + rt * 2.2 + Vector3(0, 0.9, 0)
	var w1 := b - _ad * 4.9 + rt * 1.7 + Vector3(0, 1.05, 0)
	# (14 November: these two stood under the bowl's lip, looking up through
	# the back of the snow; the picture's bottom corner was a hole into the
	# sky. Kept just over the slope they stand on.)
	w0.y = maxf(w0.y, height(w0.x, w0.z) + 0.4)
	w1.y = maxf(w1.y, height(w1.x, w1.z) + 0.4)
	var rim_look := Vector3(rim.x, height(rim.x, rim.z) + 1.1, rim.z)
	# (and from up there the picture is aimed between him and the rim, on a
	# wider lens, so he's whole in the foot of it with the empty rim over him)
	var mid0 := b + _ad * 1.4 + Vector3(0, 1.9, 0)
	var mid1 := b + _ad * 2.2 + Vector3(0, 2.2, 0)
	_shot(w0, mid0, 46.0)
	_drift(w0, w1, mid0, mid1, hush + sound + 1.0)
	await _wait(hush - first)
	if _skipping:
		return
	# a sound up there in the dark; his head comes up to the rim
	_far_howl()
	await _wait(head_up)
	if _bram is Figure3D:
		(_bram as Figure3D).eyes_on(rim_look + Vector3(0, 0.9, 0))
	await _wait(sound - head_up)
	if _skipping:
		return
	# (14 November) lightning out beyond the rim: for the length of the flash
	# something stands up there, black against it; then the dark, and nothing
	var form := rim + _ad * RIM_BACK
	form.y = height(form.x, form.z)
	await _rim_flash(form)
	if _skipping:
		return
	# the snow lifts off the lip round it where it stands, a little back
	# from the edge: it's been there since the lightning showed it (18
	# November; until then it went with the flash and formed again here, out
	# of nothing, half there and then whole)
	_gust(form)
	_hunter.position = form
	_hunter.look_at_dir(_bram.position - _hunter.position)
	_hunter.visible = true
	_hunter._set_fade(1.0)
	# the cold light on it comes up (dark on the dark sky, it was all but
	# lost at that distance)
	_hunter_cold_light()
	create_tween().tween_property(_hunter_light, "light_energy", RIM_LIGHT, form_half + form_secs)
	# low behind his right shoulder, up at the rim on a long lens (he's a
	# shoulder in the corner of it)
	# (more nearly behind him than the old 0.9 m aside: on the long lens, with
	# his head up, the edge of his cheek showed past his hair)
	var c0 := b - _ad * 2.6 + rt * 0.6 + Vector3(0, 1.0, 0)
	var c1 := b - _ad * 2.0 + rt * 0.45 + Vector3(0, 1.2, 0)
	if brisk:
		# (brisk) snapped in on it: the lens closing hard on its hood, the
		# thunder still in the picture
		_shot(c0, form + Vector3(0, 1.8, 0), RIM_ZOOM_FROM)
		create_tween().tween_property(_cam, "fov", RIM_LENS, RIM_ZOOM_SECS).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		_cam_shake = maxf(_cam_shake, RIM_SHAKE)
		rim_zoomed = true
	else:
		_shot(c0, form + Vector3(0, 1.8, 0), RIM_LENS)
	await _wait(form_half)
	if _skipping:
		return
	await _wait(form_secs)
	if _skipping:
		return
	# it walks to the edge, slowly, and stops, looking down at him
	rim.y = height(rim.x, rim.z)
	_hunter.walk_to(rim, step)
	_drift(c0, c1, form + Vector3(0, 1.8, 0), rim + Vector3(0, 1.9, 0), step + _bk(4.0, 2.0))
	await _wait(step + _bk(0.4, 0.15))   # (was + 0.6: STANDOFF)
	_hunter.look_at_dir(_bram.position - _hunter.position)
	# (14 November, evening) what it has come for, before his answer to it
	await _the_demand(rim, b, rt)
	if _skipping:
		return
	if brisk:
		# (brisk) in on his back as he answers it
		var to := _cam_pos.lerp(_cam_look, NOT_THIS_PUSH)
		to.y = maxf(to.y, height(to.x, to.z) + 0.5)
		_drift(_cam_pos, to, _cam_look, _cam_look, NOT_THIS_PUSH_SECS)
	await _say(NOT_THIS)
	if _skipping:
		return
	# (14 November) and it hasn't come alone: its pack's eyes open in the dark
	# along the rim to either side of it, one pair after another
	await _rim_pack(rim, b, rt)
	if _skipping:
		return
	# its cards rise; his come up in answer, and the Circle draws itself in
	# the snow between them
	await _to_the_duel(rim, b, rt)
	if _skipping:
		return
	var fl := create_tween()
	fl.tween_property(_white, "modulate:a", 1.0, _bk(0.5, 0.25))
	await fl.finished


## A bigger arrival for the hunter (14 November, Gary's yes to "lightning
## behind it showing a black shape on the rim, then the pack's eyes opening
## one by one along the rim before the duel").
##
## _rim_flash: before the gust it forms in, in the wide shot from behind
## Bram: a bolt comes down out on the Shardlands beyond the rim and the sky
## behind it is lit for a moment (RIM_FLASH of its own light, twice, as
## lightning flickers), the haze behind the rim glows with it and the light
## from ahead flares (every shard's shadow thrown down the bowl at him); and
## for that moment the hunter is stood on the rim, whole and unlit, a black
## shape against it; the ice cracks, thunder follows. Then the dark again
## (RIM_FLASH_DARK), and it's still there (18 November: it used to go with
## the light and form again in the gust), a cold light just finding it; the
## gust and the close shot come after.
##
## _rim_pack: after "Not this one.", wide again from behind him with the
## whole far rim in the picture: RIM_EYES pairs of eyes to either side of
## the hunter open in the dark along the lip, working outwards from it, one
## every RIM_EYES_EVERY or so, a low growl among them. Then its cards rise.
const RIM_FLASH := 4.5
const RIM_FLASH_LIGHT := 2.4
const RIM_FLASH_SHEET := 1.05
const RIM_FLASH_SECS := 0.8
const RIM_FLASH_DARK := 1.4   # (19 November: was 0.9)
## (6 December, the critic's sign-off review, 9: a row of white lamps. Fewer
## (RIM_EYES 2 to each side of it, from 4), narrower (RIM_EYES_SQUINT, from
## 0.5), a dull amber, the fire hounds' own (RIM_EYES_COL, not white), and
## opening as a blink does: _eye_pair's `wake`.)
const RIM_EYES := 2
const RIM_EYES_COL := Color(1.45, 0.72, 0.24, 1.0)
const RIM_EYES_EVERY := 0.25   # (30 November, evening: was 0.3, STANDOFF)
## (2 December, evening: brisk) snapping open along the rim, one pair hard on
## the last
const RIM_EYES_EVERY_B := 0.1
## (Their glow's width, m: bigger than an eye, to be seen as eyes from the
## bottom of the bowl on a phone; and how far open, of round: narrowed, they
## read as eyes, where round and big they were a row of lamps.)
const RIM_EYES_SIZE := 0.27
const RIM_EYES_SQUINT := 0.3
const RIM_EYES_LENS := 42.0
## How many pairs of eyes have opened on the rim (the tests read it).
var rim_eyes := 0
var rim_flashed := false


## How much of the cold light on the hunter (RIM_LIGHT) is left on it in the
## dark after the lightning, before the gust: enough to see it's still there.
const RIM_STAYS := 0.45

## The cold light that finds the hunter on its rim (made once).
func _hunter_cold_light() -> void:
	if _hunter_light != null and is_instance_valid(_hunter_light):
		return
	_hunter_light = OmniLight3D.new()
	_hunter_light.light_color = Color(0.72, 0.8, 1.0)
	_hunter_light.light_energy = 0.0
	_hunter_light.omni_range = 4.5
	_hunter_light.position = Vector3(0.0, 2.0, 1.6)
	_hunter.add_child(_hunter_light)


func _rim_flash(form: Vector3) -> void:
	_rim_flash_on(form)
	# struck, all but gone, struck again and held a moment (long enough for
	# what's on the rim to be seen), dying away: as lightning flickers
	var tw := create_tween()
	tw.tween_method(_rim_light, 0.0, 1.0, 0.04)
	tw.tween_method(_rim_light, 1.0, 0.22, 0.1)
	tw.tween_method(_rim_light, 0.22, 0.9, 0.04)
	tw.tween_method(_rim_light, 0.9, 0.7, 0.22)
	tw.tween_method(_rim_light, 0.7, 0.0, 0.4)
	_wash(Color(0.8, 0.84, 1.0), 0.22, 0.5)
	# (29 November: a real strike's crack and roll, and the hooded figure's
	# dark hit under it as it's seen; it was the ice's crack, then the far
	# thunder half a second on. Either stand-in still plays if its file is
	# ever missing.)
	if Sfx.has_file("hunter_thunder"):
		_snd("hunter_thunder", 1.0, RIM_THUNDER_DB)
	else:
		_snd("ice_crack", _rng.randf_range(0.9, 1.1), -3.0)
		get_tree().create_timer(0.5, false).timeout.connect(func() -> void:
			if not _skipping and not _done:
				_snd("thunder_far", _rng.randf_range(0.9, 1.05), -2.0))
	_snd("hunter_reveal", 0.94, RIM_HIT_DB)
	await _wait(RIM_FLASH_SECS)
	# (18 November, Gary: "the hooded figure appears then disappears then
	# reappears again". It went with the light here, the rim stood empty
	# RIM_FLASH_DARK, and then it formed again in the gust: there, gone,
	# there. Now what the lightning showed stays where it stands: as the
	# flash dies a cold light finds it, faintly (RIM_STAYS of RIM_LIGHT), so
	# it's still a shape up on the rim in the dark, and the gust and the
	# close shot that follow are of the thing already seen.)
	_rim_light(0.0)
	if is_instance_valid(_rim_sheet):
		_rim_sheet.queue_free()
	if is_instance_valid(_hunter):
		_hunter_cold_light()
		create_tween().tween_property(_hunter_light, "light_energy", RIM_LIGHT * RIM_STAYS, 0.5).set_trans(Tween.TRANS_SINE)
	await _wait(RIM_FLASH_DARK)


## The flash's things put in place, unlit: the hunter on the rim at `form`,
## the bolt coming down out beyond it (straight behind it as the camera sees
## it), and the haze behind the rim that the bolt lights (a soft sheet of
## light it stands black against). _rim_light then lights them.
var _rim_sheet: MeshInstance3D
var _rim_bolt: ShardSet.SkyBolt
var _rim_was := [1.0, 1.0]   # the sky's and the tear's light before it

func _rim_flash_on(form: Vector3) -> void:
	rim_flashed = true
	_hunter.position = form
	_hunter.look_at_dir(_bram.position - form)
	_hunter.visible = true
	_hunter._set_fade(1.0)
	var away := form - _cam_pos
	away.y = 0.0
	away = away.normalized() if away.length() > 0.01 else _ad
	var side := away.cross(Vector3.UP)
	var foot := form + away * 42.0 + side * _rng.randf_range(3.0, 7.0) * (1.0 if _rng.randf() < 0.5 else -1.0)
	_rim_bolt = ShardSet.SkyBolt.new()
	_rim_bolt.a = foot + away * 6.0 + side * _rng.randf_range(-12.0, 12.0) + Vector3(0, 56.0, 0)
	_rim_bolt.b = Vector3(foot.x, height(foot.x, foot.z), foot.z)
	_rim_bolt.col = Color(0.8, 0.8, 1.0)
	_rim_bolt.width = 0.9
	_rim_bolt.secs = RIM_FLASH_SECS + 0.1
	_rim_bolt.cam = _cam
	_set.add_child(_rim_bolt)
	_rim_sheet = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(30.0, 17.0)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	sm.disable_fog = true
	sm.albedo_texture = ShardSet.soft_tex()
	sm.albedo_color = Color(0, 0, 0)
	q.material = sm
	_rim_sheet.mesh = q
	_rim_sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rim_sheet.position = form + away * 9.0 + Vector3(0, 3.2, 0)
	_set.add_child(_rim_sheet)
	_rim_was = [_env.background_energy_multiplier, _moon.light_energy]


## The flash at `v` of its height (0: the night as it was): the sky, the
## haze behind the rim, and the light from ahead that everything this side
## of it is edged with and throws its shadow down the bowl by.
func _rim_light(v: float) -> void:
	_env.background_energy_multiplier = float(_rim_was[0]) * (1.0 + (RIM_FLASH - 1.0) * v)
	_moon.light_energy = float(_rim_was[1]) * (1.0 + RIM_FLASH_LIGHT * v)
	if is_instance_valid(_rim_sheet):
		((_rim_sheet.mesh as QuadMesh).material as StandardMaterial3D).albedo_color = Color(0.55, 0.62, 1.0) * (RIM_FLASH_SHEET * v)


func _rim_pack(rim: Vector3, b: Vector3, rt: Vector3) -> void:
	var e0 := b - _ad * 5.6 + rt * 1.3 + Vector3(0, 1.5, 0)
	var e1 := b - _ad * 4.9 + rt * 1.15 + Vector3(0, 1.6, 0)
	e0.y = maxf(e0.y, height(e0.x, e0.z) + 0.5)
	e1.y = maxf(e1.y, height(e1.x, e1.z) + 0.5)
	var look := Vector3(rim.x, height(rim.x, rim.z) + 0.9, rim.z)
	var every := _bk(RIM_EYES_EVERY, RIM_EYES_EVERY_B)
	_shot(e0, look, RIM_EYES_LENS)
	_drift(e0, e1, look, look + Vector3(0, 0.3, 0), RIM_EYES * every * 2.0 + _bk(3.5, 1.6))
	await _wait(_bk(0.45, 0.15))
	var base := atan2(_ad.x, _ad.z)
	for i in RIM_EYES:
		for sgn in [-1.0, 1.0]:
			if _skipping:
				return
			var ang: float = base + sgn * deg_to_rad(12.0 + 11.0 * i + _rng.randf_range(-4.0, 4.0))
			var p := CRATER + Vector3(sin(ang), 0, cos(ang)) * (RIM_AT + _rng.randf_range(-0.3, 0.6))
			p.y = height(p.x, p.z) + _rng.randf_range(0.45, 0.95)
			_eye_pair(_set, p, b - p, 0.0, RIM_EYES_SIZE, RIM_EYES_SQUINT, RIM_EYES_COL, true)
			rim_eyes += 1
			if rim_eyes % 4 == 2:
				_snd("cry_hound", _rng.randf_range(0.5, 0.62), -15.0)   # (low in a throat, off in the dark)
			await _wait(every * _rng.randf_range(0.7, 1.3))
	await _wait(_bk(0.65, 0.3))


## What comes before "Not this one." (14 November, evening; Gary: "need
## something before bram says not this one otherwise whole thing doesn't make
## much sense"). The hunter has no face and no voice (the script), so what
## it wants is shown. Stood on the rim looking down at him, it puts out its
## long arm, the hand open, at the child in his coat (Hunter.reach_for; seen
## from beside it on the rim, close against the sky: from his side the arm
## comes straight at the camera). The mark on the child's neck answers it: its light spills out round him
## through his coat and across the glass, motes of it lifting off towards
## the open hand, and the child cries out (DEMAND_HOLD). Then he turns the
## child away from it, his right shoulder to the hunter, his back bent and
## both arms round the bundle; the light is shut in, the crying muffled. And
## only then: "Not this one."
## He isn't in the shot of its arm; every other is from behind his right
## shoulder and he turns to his left, away from the camera, so his face is
## never seen.
## (19 November: its reach for the child 2.3 s and held 2.3, were 1.8 and 1.5)
## (30 November, evening: 2.0 and 1.9, STANDOFF)
const DEMAND_REACH := 2.0
const DEMAND_HOLD := 1.9
const DEMAND_TURN := 0.9
## (2 December, evening: brisk) its reach, held, and his turning away
const DEMAND_REACH_B := 1.15
const DEMAND_HOLD_B := 1.15
const DEMAND_TURN_B := 0.6
const DEMAND_GLOW := 2.6
## How bright the mark's light stands round his outline, seen from behind
## (most of the sheet is behind his back: what shows is its soft edge).
const MARK_HALO := 1.5
const MARK_HALO_ON_HIM := 0.2
const MARK_GLOW_WARM := Color(1.0, 0.85, 0.66)
const SHIELD_TURN := 32.0
## It was asked for, and he turned the child away (the tests read them).
var demanded := false
var shielded := false
var _motes: GPUParticles3D


func _the_demand(rim: Vector3, b: Vector3, rt: Vector3) -> void:
	demanded = true
	var fig: Figure3D = _bram as Figure3D if _bram is Figure3D else null
	var chest := b + Vector3(0, 1.22, 0) + _ad * 0.22
	# its arm comes out at the child: seen from beside it on the rim, close,
	# against the sky (from his side the arm comes straight at the camera
	# and is lost against its cloak; and he isn't in this picture at all)
	var hp := _hunter.global_position
	var p0 := hp + rt * 3.3 - _ad * 1.0 + Vector3(0, 1.95, 0)
	var p1 := p0 - rt * 0.35 + Vector3(0, -0.1, 0)
	p0.y = maxf(p0.y, height(p0.x, p0.z) + 1.0)
	p1.y = maxf(p1.y, height(p1.x, p1.z) + 1.0)
	var arm_at := hp + Vector3(0, 1.72 * _hunter.scale.y, 0) - _ad * 0.45
	var reach := _bk(DEMAND_REACH, DEMAND_REACH_B)
	var hold := _bk(DEMAND_HOLD, DEMAND_HOLD_B)
	var turn := _bk(DEMAND_TURN, DEMAND_TURN_B)
	_shot(p0, arm_at, 30.0)
	_drift(p0, p1, arm_at, arm_at, reach + 1.0)
	await _wait(_bk(0.3, 0.1))
	# (28 November: Gary said yes to "summon" here, but it puts both arms
	# over the head, and its robe, skinned to its arms, pulls its hood out
	# of shape; "shard_cast", its other move with an arm put out at what it
	# wants, was played instead. 30 November, evening: not that either. Seen
	# a third of a second at a time (tests' hunter_peek arms), shard_cast
	# brings both hands up to its hood and throws both arms out wide, one
	# before it and one behind, for most of a second before the one arm
	# settles: with twigs for arms it went by; with its sleeves it stands
	# there like a scarecrow. Now it's one slow move: the arm comes up and
	# out at the child, the hand opening palm up (Hunter.reach_for), and it
	# leans in after it, its hood down towards him (Hunter.lean_in).)
	_hunter.reach_for(chest, reach)
	_hunter.lean_in(1.0, reach)
	await _wait(reach + _bk(0.2, 0.05))
	if _skipping:
		return
	# behind him again, from the knees up, the hunter over him with its hand
	# out. The mark answers: its light out through his coat, the child crying
	var s0 := b - _ad * 3.0 + rt * 0.95 + Vector3(0, 1.5, 0)
	var s1 := b - _ad * 2.7 + rt * 0.85 + Vector3(0, 1.55, 0)
	s0.y = maxf(s0.y, height(s0.x, s0.z) + 0.5)
	s1.y = maxf(s1.y, height(s1.x, s1.z) + 0.5)
	var up_at := b + _ad * 3.0 + Vector3(0, 1.7, 0)
	_shot(s0, up_at, 40.0)
	_drift(s0, s1, up_at, up_at, hold + turn + _bk(3.0, 1.6))
	var glow := _baby.get_node_or_null("MarkGlow") as OmniLight3D if is_instance_valid(_baby) else null
	var glow_was := [0.15, 0.9]
	if glow != null:
		glow_was = [glow.light_energy, glow.omni_range]
		var gt := create_tween().set_parallel(true)
		gt.tween_property(glow, "light_energy", DEMAND_GLOW, 0.8).set_trans(Tween.TRANS_SINE)
		gt.tween_property(glow, "omni_range", 3.4, 0.8)
	if _cry != null:
		_cry.volume_db = -10.0
		_cry.pitch_scale = 1.0
		_cry.play()
	_snd("mark_wake", 1.0, -3.0)
	var hand := hp + Vector3(0, 1.6 * _hunter.scale.y, 0) + (chest - hp).normalized() * 0.9
	_motes = _drawn_light(chest + _ad * 0.3, hand)
	# (and seen from behind him: the light of it round his outline)
	var halo := _mark_halo(chest + _ad * 0.28)
	var hm := (halo.mesh as QuadMesh).material as StandardMaterial3D
	create_tween().tween_property(hm, "albedo_color", Color(0.62 * MARK_HALO, 0.7 * MARK_HALO, 1.0 * MARK_HALO, 1.0), 0.8).set_trans(Tween.TRANS_SINE)
	await _wait(hold)
	if _skipping:
		return
	# he turns it away, his back bent and both arms round it
	shielded = true
	if fig != null:
		fig.face(_ad.rotated(Vector3.UP, deg_to_rad(SHIELD_TURN)), _cam)
		if _lean == null:
			_lean = _bend(fig, "Lean", GUST_LEAN)
		if _lean != null:
			create_tween().tween_property(_lean, "amount", 0.85, turn).set_trans(Tween.TRANS_SINE)
		# his free arm across it too
		_shield_arm(fig, turn * 0.8)
	if glow != null:
		var gt2 := create_tween().set_parallel(true)
		gt2.tween_property(glow, "light_energy", float(glow_was[0]), turn)
		gt2.tween_property(glow, "omni_range", float(glow_was[1]), turn)
	if _cry != null:
		var ct := create_tween()
		ct.tween_property(_cry, "volume_db", -24.0, turn)
		ct.tween_property(_cry, "volume_db", -40.0, 1.6)
		ct.tween_callback(_cry.stop)
	if is_instance_valid(_motes):
		_motes.emitting = false
		get_tree().create_timer(3.0, false).timeout.connect(_motes.queue_free)
	var out := create_tween()
	out.tween_property(hm, "albedo_color", Color(0, 0, 0), turn * 0.8)
	out.tween_callback(halo.queue_free)
	await _wait(turn + _bk(0.35, 0.1))


## Struck in the duel with the child in his arms and his right hand free
## (it hangs by his side through the duel): it comes over the child for the
## flinch (_shield_arm, quickly) and goes back to the clip once it's past.
## A hand already reaching for something (a card) is left to it.
const FLINCH_COVER := 0.12
const FLINCH_HOLD := 1.1
var _flinch_n := 0

func _shield_flinch() -> void:
	if not (_bram is Figure3D) or not is_instance_valid(_baby):
		return
	var fig := _bram as Figure3D
	if fig._reach_target("right") != null and fig._reach_target("right") != _shield_mark:
		return
	_flinch_n += 1
	var n := _flinch_n
	if is_instance_valid(_shield_mark):
		_shield_mark.queue_free()
	_shield_arm(fig, FLINCH_COVER)
	await _wait(FLINCH_HOLD)
	if n != _flinch_n or not is_instance_valid(fig) or _skipping:
		return
	if fig._reach_target("right") == _shield_mark:
		fig._reach("right", null, 0.5)
		fig.palm("right", Vector3.ZERO, 0.5)
		fig.elbow("right", Vector3.INF, 0.5)
	flinch_covers += 1


## (for the tests: how many times his hand came over the child as he was hit)
var flinch_covers := 0


## His free (right) arm across the child as he turns it away. Its mark was
## 2 cm off the bundle's middle, inside it (18 November, the body check: "his
## right hand is 10.0 cm inside ... baby_bundle"): the forearm ran into the
## wool to the wrist and the hand was in the middle of the child. Now the
## hand is laid over the top of it, over the child's face (SHIELD_OVER, in
## his own frame, off the bundle's middle), the palm down to it and a little
## towards him (SHIELD_PALM), the fingers across it, curled as his hand
## hangs (SHIELD_FINGERS), the elbow out at his side and level so the
## forearm comes in over its end, not through it (SHIELD_ELBOW).
const SHIELD_OVER := Vector3(-0.02, 0.135, 0.03)
const SHIELD_PALM := Vector3(0.0, -1.0, -0.25)
const SHIELD_FINGERS := Vector3(0.95, -0.3, 0.05)
const SHIELD_ELBOW := Vector3(-0.7, 1.15, 0.2)
var _shield_mark: Node3D

func _shield_arm(fig: Figure3D, secs: float) -> void:
	if not is_instance_valid(_baby):
		return
	var hold := Node3D.new()
	hold.name = "Shield"
	_baby.add_child(hold)
	var inv := _baby.basis.orthonormalized().inverse()
	hold.position = inv * SHIELD_OVER
	_shield_mark = hold
	fig._reach("right", hold, secs)
	fig.palm("right", SHIELD_PALM, secs, 0.0, true, SHIELD_FINGERS)
	fig.elbow("right", SHIELD_ELBOW * fig.stature(), secs)


## The mark's light seen from behind him: a soft sheet of it in front of his
## chest at `at`, which his body stands black against (dark to begin with).
func _mark_halo(at: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2.3, 2.3)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.disable_fog = true
	m.albedo_texture = ShardSet.soft_tex()
	m.albedo_color = Color(0, 0, 0)
	q.material = m
	mi.mesh = q
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = at
	_set.add_child(mi)
	return mi


## Motes of the mark's light lifting off `from` towards `to` (the hunter's
## open hand), thinning as they go.
func _drawn_light(from: Vector3, to: Vector3) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = [14, 22, 30][clampi(quality, 0, 2)]
	p.lifetime = 2.6
	p.randomness = 1.0   # (not let go at even beats: they went up in a row like a string of pearls)
	p.local_coords = false
	var way := to - from
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.2
	pm.direction = way.normalized()
	pm.spread = 13.0
	pm.initial_velocity_min = way.length() / 3.6
	pm.initial_velocity_max = way.length() / 1.9
	pm.gravity = Vector3.ZERO
	pm.scale_min = 0.4
	pm.scale_max = 1.5
	var cr := Curve.new()
	cr.add_point(Vector2(0.0, 0.0))
	cr.add_point(Vector2(0.15, 1.0))
	cr.add_point(Vector2(1.0, 0.0))
	var ct := CurveTexture.new()
	ct.curve = cr
	pm.alpha_curve = ct
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.075, 0.075)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.disable_fog = true
	m.albedo_texture = _soft_dot()
	m.albedo_color = Color(1.5, 1.6, 1.9)
	q.material = m
	p.draw_pass_1 = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.position = from
	_set.add_child(p)
	return p


## What leads into the duel (the same evening; Gary: "and maybe something
## that leads into the battle"). After his line and the pack's eyes, seen
## from behind and above him with the bowl's floor between the two of them
## in the picture: the hunter's arm drops and its cards rise about it, as
## before. He squares to it again and his own come up in answer, a fan of
## his god's light by his free hand (LEAD_CARDS). And the Circle draws
## itself in the snow and the glass between them, a ring of light run round
## from his feet both ways until it closes under the rim (the snow's own
## shader draws it: ShardSet's "ring"). Then the white.
const LEAD_CARDS := 4
const LEAD_RING := 3.9         # the Circle's radius (m)
const LEAD_RING_SECS := 1.3   # (30 November, evening: was 1.5, STANDOFF)
const LEAD_HOLD := 1.8        # (19 November: 2.2, was 1.5; 30 November, evening: 1.8)
## (2 December, evening: brisk) the Circle drawn round in 0.75 s, and the
## moment it closes held 0.55 before the white
const LEAD_RING_SECS_B := 0.75
const LEAD_HOLD_B := 0.55
## The colour of Bram's cards' light (his Totems are of the stars).
const BRAM_LIGHT := Color(1.0, 0.86, 0.55)
## His cards came up and the Circle was drawn (the tests read them).
var led_in := false
var _bram_fan: Array = []


func _to_the_duel(rim: Vector3, b: Vector3, rt: Vector3) -> void:
	var fig: Figure3D = _bram as Figure3D if _bram is Figure3D else null
	var g0 := b - _ad * 4.6 + rt * 1.7 + Vector3(0, 2.7, 0)
	var g1 := b - _ad * 4.0 + rt * 1.5 + Vector3(0, 2.5, 0)
	g0.y = maxf(g0.y, height(g0.x, g0.z) + 0.6)
	g1.y = maxf(g1.y, height(g1.x, g1.z) + 0.6)
	var mid := b + _ad * 4.2 + Vector3(0, 0.9, 0)
	_shot(g0, mid, 50.0)
	_drift(g0, g1, mid, mid, _bk(6.5, 3.0))
	# its cards
	_hunter.drop_arm(0.7)
	_hunter.lean_in(0.0, 0.7)
	_hunter.act("intimidate", 0.35)
	_hunter.raise_cards()
	await _wait(_bk(1.0, 0.55))
	if _skipping:
		return
	# his, in answer
	if fig != null:
		fig.face(_ad, _cam)
		fig.eyes_on(null)
		if _lean != null and is_instance_valid(_lean):
			create_tween().tween_property(_lean, "amount", 0.0, 0.6).set_trans(Tween.TRANS_SINE)
	_raise_bram_cards(b, rt, fig)
	_snd("card_draw", 0.9, 2.0)
	await _wait(_bk(0.85, 0.5))
	if _skipping:
		return
	# the Circle
	led_in = true
	_snd("ward_set", 0.75, 1.0)
	if _ground_mat != null:
		var c := b + _ad * (LEAD_RING + 0.35)
		_ground_mat.set_shader_parameter("ring", Vector4(c.x, c.z, LEAD_RING, 1.0))
		_ground_mat.set_shader_parameter("ring_from", Vector2(-_ad.x, -_ad.z))
		_ground_mat.set_shader_parameter("ring_col", Color(0.8, 0.86, 1.0))
		var rt2 := create_tween()
		rt2.tween_method(func(v: float) -> void: _ground_mat.set_shader_parameter("ring_sweep", v), 0.0, 1.0, _bk(LEAD_RING_SECS, LEAD_RING_SECS_B)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_snd("circle_draw", 1.0, -3.0)
	if not brisk:
		await _wait(LEAD_RING_SECS + LEAD_HOLD)
		return
	await _wait(LEAD_RING_SECS_B)
	if _skipping:
		return
	_circle_closes(b)
	await _wait(LEAD_HOLD_B)


## (2 December, evening: brisk) the Circle closing as the start of a battle:
## a flash of its light off the snow (CLOSE_FLASH), the picture shaken, the
## duel's own opening sting (Sfx "duel_start", the one every duel opens on)
## over the thunder, the ring flaring as it meets, and the phone's knock.
const CLOSE_FLASH := 0.42
const CLOSE_SHAKE := 0.07
var circle_closed := false

func _circle_closes(b: Vector3) -> void:
	circle_closed = true
	_wash(Color(0.82, 0.88, 1.0), CLOSE_FLASH, 0.45)
	_cam_shake = maxf(_cam_shake, CLOSE_SHAKE)
	_snd("duel_start", 1.0, 0.0)
	_snd("ward_set", 0.6, 2.0)
	Haptics.kind(Haptics.HEAVY)
	if _ground_mat != null:
		var c := b + _ad * (LEAD_RING + 0.35)
		create_tween().tween_method(func(r: float) -> void:
			if _ground_mat != null:
				_ground_mat.set_shader_parameter("ring", Vector4(c.x, c.z, r, 1.0)), LEAD_RING, LEAD_RING * 1.06, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## His cards: LEAD_CARDS of light rising out of his coat into a fan by his
## free hand, which comes up to them.
func _raise_bram_cards(b: Vector3, rt: Vector3, fig: Figure3D) -> void:
	var base := b + rt * 0.44 + _ad * 0.3
	var yaw := atan2(_ad.x, _ad.z)
	for i in LEAD_CARDS:
		var c := sigil_card(BRAM_LIGHT)
		c.scale = Vector3.ONE * 0.62
		_set.add_child(c)
		var a := (float(i) - (LEAD_CARDS - 1) * 0.5) * 0.3
		c.position = base + Vector3(0, 0.95, 0)
		c.rotation = Vector3(0, yaw, 0)
		var to := base + rt * sin(a) * 0.36 + Vector3(0, 1.42 - absf(a) * 0.14, 0) + _ad * 0.05
		var tw := create_tween()
		tw.tween_interval(i * 0.1)
		tw.tween_property(c, "position", to, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(c, "rotation", Vector3(0.0, yaw - a * 0.9, -a * 0.55), 0.8)
		_bram_fan.append(c)
	if fig != null:
		var grip := Node3D.new()
		grip.name = "Fan"
		_set.add_child(grip)
		grip.position = base + Vector3(0, 1.12, 0) + _ad * 0.06
		# (off the child, where it lay across it: its turn and its elbow his
		# own again, _shield_arm)
		fig.palm("right", Vector3.ZERO, 0.6)
		fig.elbow("right", Vector3.INF, 0.6)
		fig._reach("right", grip, 0.6)


## Between the rim and the duel (the same evening; Gary: "something that
## shows we are now seeing the end of the battle"). The duel that follows
## is its last three moves: his Scrivener and Loomwarden hurt, the Last Page
## in his hand. Cut to straight from the hunter's raised cards it read as
## the duel's beginning. So the white of the cards goes to black, and a
## caption stands on it as the opening's does (LATER), before the black
## lifts on the Circle.
## (19 November: "The end of the duel" said the fight was skipped; "Near dawn"
## says it went on all night, and the walk out is at first light)
const LATER := ["Near dawn", "Bram is down to his last cards."]
## (2 December, evening: brisk) up long enough to read, no longer
const LATER_SECS_B := 2.5
var later_shown := false


func _late_caption() -> void:
	later_shown = true
	_black.modulate.a = 1.0   # (under the white)
	var wt := create_tween()
	wt.tween_property(_white, "modulate:a", 0.0, _bk(0.7, 0.4)).set_trans(Tween.TRANS_SINE)
	await wt.finished
	if _skipping:
		return
	await _ov.caption(LATER[0], LATER[1], _bk(3.3, LATER_SECS_B))


## A howl far off in the dark: the hunter's pack, before anything is seen.
##
## (30 November, Gary: "The sound after Bram picks up the baby as shard hunter
## appears is weird change it for something better". It was his hound_whine,
## a hurt hound's whimper, slowed to 0.72 of itself and played quietly in the
## hush: slowed, it was neither a hound nor anything else. Now one wolf's
## howl, a real one recorded across a frozen valley with its own echo off the
## ice (`hunter_howl`: tools/fit_hunter_sounds.py, CC0), at its own pitch:
## it rises out of the stillness, his head comes up, and the lightning breaks
## over it RIM_SOUND later. Heard: `howl_heard`, for the tests. Without the
## file, nothing: the hush holds until the lightning.)
var howl_heard := false

func _far_howl() -> void:
	if not Sfx.has_file("hunter_howl"):
		return
	_snd("hunter_howl", 1.0, RIM_HOWL_DB)
	howl_heard = true


# --- 5. the duel, filmed ----------------------------------------------------------
## The duel's screen, built behind the memory while Bram is down in the
## crater (6 November, Gary: "When Bram's battle happens in the beginning it
## stays on a white screen for ages": the whole duel, its 3D field out in
## the snow, every model either deck could call and every effect's shader,
## was built and drawn for the first time in the white, so the white held
## while all that loaded, and on the Mac the first frames of a new field
## crawled while their shaders were made). Now it's built (spec.hold: the
## duel waits for go()) as the pick-up prompt comes up, under the memory's
## own picture (drawn, so its models and shaders are warmed, then not
## drawn again till the cut: DUEL_WARM_SECS), and the white is a short,
## deliberate flash of the book's light (WHITE_HOLD) before it opens on the
## duel.
## (11 November, Gary: "Whole game running slow keeps freezing especially
## when Bram goes to pick up baby": building it as the pick-up prompt came up
## meant a tap on the prompt had him kneel, lift the child and stand while
## the duel's models were still being read, put on the field and drawn for
## the first time behind the picture, two 3D pictures drawn at once, for up
## to DUEL_WARM_MAX seconds: the worst catch in the game, on the one moment
## that's a close-up. Now it's built at the very start, under the caption's
## black (_open; `prep_early`), which holds until it's done; from then on
## its picture isn't drawn at all until the cut, so the walk, the crater and
## the lift have the machine to themselves.)
const DUEL_WARM_SECS := 1.5
const DUEL_WARM_MAX := 10.0
## (22 December) Made ahead under the title there's no caption waiting on it,
## and on a build's first launch ten seconds wasn't always enough to read and
## draw every model: the ones left were never drawn, and were built as they
## were called (Orlanthe, the last on the list: 2.3 s on Gary's Mac). Held
## under the title, it's given this long.
const DUEL_WARM_MAX_AHEAD := 60.0
const WHITE_HOLD := 0.25
## False builds it as the pick-up prompt comes up, as before (the tests'
## before).
var prep_early := true
var _prep_done := false


func _prepare_duel() -> void:
	if _prep != null or _screen != null or _skipping:
		return
	var spec := duel_spec()
	spec["hold"] = true
	_players = spec.get("controllers", [])
	var sc: DuelScreen = DuelScreen.new().configure(spec)
	_prep = sc
	if move_calls:
		sc.call_cry_late = {"weft_serpent": SERPENT_CRY_LATE}
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(sc)
	_root.move_child(sc, 0)   # under the memory's own picture
	if sc.field != null:
		_dress_duel(sc.field)
		# (22 December: the cards in hand, and both the Totems he can call
		# first, drawn ahead as well. The duel's own warm-up goes by the
		# decks: its hands aren't dealt yet when it asks, so the Unspent
		# Hour, its glass, sand and bulb, was built as it was called.)
		# (And the Totems standing as it opens, the hunter's three: the
		# board is laid as the duel begins, so their files were read and
		# their smoke and rims built then: most of the 4.5 s Bram's duel
		# took to come up on Gary's Mac. They, the two he can call and the
		# Last Page's Summon are certain to be wanted: their files are kept
		# loaded from here.)
		var first: Array = WhiteSkyDuel.PLAY_CHOICE.duplicate()
		var smoke: Array = []
		var sure: Array = WhiteSkyDuel.PLAY_CHOICE.duplicate()
		sure.append(WhiteSkyDuel.SUMMON)
		first.append(WhiteSkyDuel.SUMMON)
		# (the set board, the hands and the decks are the spec's "puzzle")
		var laid: Dictionary = spec.get("puzzle", {})
		for h in laid.get("hand", []):
			if h is Array:
				first.append_array(h)
		var boards: Array = laid.get("board", [])
		var smoke_side := int(spec.get("spectral_side", -1))
		for side in boards.size():
			if not (boards[side] is Array):
				continue
			for chain in boards[side]:
				if not (chain is Array) or (chain as Array).is_empty():
					continue
				first.append_array(chain)
				sure.append((chain as Array).back())
				if side == smoke_side:
					smoke.append_array(chain)
		var decks: Array = laid.get("deck", [])
		if smoke_side >= 0 and smoke_side < decks.size() and decks[smoke_side] is Array:
			smoke.append_array(decks[smoke_side])
		sc.field.warm_models(first, smoke, sure)
	# (9 December: the whole of the duel's ice drawn while it warms, whatever
	# its camera sees, Gfx.draw_all; and drawn at all when it's being made
	# ahead under the title, where the memory isn't showing)
	var all: Array = []
	if sc.field != null and sc.field.world != null:
		all = Gfx.draw_all(sc.field.world)
		if held and sc.field.vp != null:
			sc.field.vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	# drawn until every model and effect has been warmed (DuelField3D's
	# "Warm" and "WarmFX" pits gone), DUEL_WARM_SECS at the least and
	# DUEL_WARM_MAX at the most; then not drawn again until the cut
	var el := 0.0
	var most := DUEL_WARM_MAX_AHEAD if held else DUEL_WARM_MAX
	while el < most and is_instance_valid(sc) and not _screen_live:
		await get_tree().process_frame
		if not is_instance_valid(sc):
			break   # (skipped while it warmed: the screen's gone)
		el += get_process_delta_time()
		if el >= DUEL_WARM_SECS and sc.field != null and sc.field.world != null and not warming(sc.field.world):
			break
	Gfx.draw_all_end(all)
	if is_instance_valid(sc) and sc.field != null and sc.field.vp != null and not _screen_live:
		sc.field.vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_prep_done = true


## True while any of a duel's warm-up pits is still under `world` (their
## names all have "Warm" in them; a second pit of a name gets a number).
static func warming(world: Node) -> bool:
	for c in world.get_children():
		if String(c.name).contains("Warm") and not c.is_queued_for_deletion():
			return true
	return false


## A duel screen let go: its duel ended first and cut off from the screen
## (6 November: freed with its duel still going, the duel's next step found
## no screen to wait on, so every step after it came at once, for ever, in
## one frame, and the game hung on the white as the memory ended).
static func _end_screen(sc: DuelScreen) -> void:
	if not is_instance_valid(sc):
		return
	if sc.game != null:
		sc.game.presenter = null
		sc.game._finish(2, "")
	sc.queue_free()


## The duel built and waiting (_prepare_duel), until _duel makes it _screen;
## and its two sides' players (WhiteSkyDuel.Staged: Bram's waits for the
## player at each of his three moves).
var _prep: DuelScreen
## His breath in the cold (Breath, made with him).
var _cold: Breath = null
var _screen_live := false
var _players: Array = []


## The Shardlands' ice round the duel too (6 November: the filmed duel stood
## on open snow): crystal clusters in a ring well outside the Circle and its
## cameras, big ones far off in the haze, a few smaller near.
## The great crystals nearer the Circle (30 November): where each stands,
## how tall, and its lean (about x and z, radians).
const NEAR_ICE := [
	[Vector3(-12.5, 0.0, -12.0), 15.5, 0.06, 0.1],
	[Vector3(15.0, 0.0, -9.0), 13.0, -0.05, -0.12],
	[Vector3(9.5, 0.0, -17.5), 17.0, 0.04, -0.05],
]

func _ice_round_duel(f: DuelField3D) -> void:
	var ice := ice_material(quality, false)
	var r := RandomNumberGenerator.new()
	r.seed = 31
	# (29 November: more of them, the Shardlands as thick with ice round the
	# Circle as on the walk in; 14, 20, 28 until then)
	var n: int = [20, 30, 42][clampi(quality, 0, 2)]
	var feet: Array = []
	for i in n:
		var big: bool = i % 3 == 0
		var ang := r.randf() * TAU
		var dist := r.randf_range(26.0, 50.0) if big else r.randf_range(13.0, 30.0)
		var p := Vector3(cos(ang) * dist, 0.0, sin(ang) * dist)
		var hgt := r.randf_range(8.0, 18.0) if big else r.randf_range(1.5, 5.0)
		var rad := hgt * r.randf_range(0.07, 0.1)
		var mi := MeshInstance3D.new()
		mi.mesh = _crystal_mesh(r, hgt, rad, r.randi_range(1, 4))
		mi.material_override = ice
		mi.set_instance_shader_parameter("seed", r.randf() * 10.0)
		mi.set_instance_shader_parameter("glow", r.randf_range(0.7, 1.1))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# (14 November: on the duel's own dunes, its foot at the lowest of the snow round it)
		var lo := duel_height(p.x, p.z)
		for k in 8:
			var a := TAU * k / 8.0
			lo = minf(lo, duel_height(p.x + cos(a) * rad * 2.5, p.z + sin(a) * rad * 2.5))
		mi.position = p + Vector3(0, lo - 0.08, 0)
		mi.rotation = Vector3(r.randf_range(-0.2, 0.2), r.randf() * TAU, r.randf_range(-0.2, 0.2))
		f.world.add_child(mi)
		_duel_ice.append(mi)
		feet.append([p, rad, hgt, big, mi.transform])
	# (30 November, Gary's yes to "Bring a few big crystals nearer the
	# duel's Circle, so the opening shot shows the drifts and blowing snow")
	# three great crystals nearer in, on the ridge's slope behind the pack's
	# flanks (NEAR_ICE): in the opening shot's picture, and framing the
	# hunter in the low shots, clear of every shot's view of the Circle
	for ni in NEAR_ICE:
		var p: Vector3 = ni[0]
		var hgt: float = ni[1]
		var rad := hgt * 0.085
		var mi := MeshInstance3D.new()
		mi.mesh = _crystal_mesh(r, hgt, rad, 3)
		mi.material_override = ice
		mi.set_instance_shader_parameter("seed", r.randf() * 10.0)
		mi.set_instance_shader_parameter("glow", r.randf_range(0.9, 1.1))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var lo := duel_height(p.x, p.z)
		for k in 8:
			var a := TAU * k / 8.0
			lo = minf(lo, duel_height(p.x + cos(a) * rad * 2.5, p.z + sin(a) * rad * 2.5))
		mi.position = p + Vector3(0, lo - 0.08, 0)
		mi.rotation = Vector3(float(ni[2]), r.randf() * TAU, float(ni[3]))
		f.world.add_child(mi)
		_duel_ice.append(mi)
		feet.append([p, rad, hgt, true, mi.transform])
	if _duel_ground != null:
		_drifts_and_spindrift(f.world, feet, _duel_ground, func(x: float, z: float) -> float: return duel_height(x, z), Vector3.ZERO, false, DUEL_DRIFT_K)

# --- the duel's set, and its drama (14 November) --------------------------------
## Gary (14 November): "how could we make the battle more dramatic". Two
## things were holding it back. The duel stood on a set of its own that had
## nothing to do with the walk: a flat dark blue floor that read as sea under
## a black sky, with a few ice crystals (DuelField3D.film_mode). And a film
## has none of what an ordinary duel has had since 5 November: no slow motion
## on a broken Totem, no freeze on a big blow, no punch, no flash.
##
## The set (_dress_duel): the walk's own Shardlands. The same snow, level
## under the Circle and in dunes beyond it (duel_height); the great shards
## on the horizon; the torn sky across the picture behind the hunter, its
## colours hanging under it; the light from it, behind the pack, so every
## Totem is edged with it and throws its shadow towards Bram; the same storm
## about the camera; and out in the dark behind the hunter the eyes of the
## rest of its pack, more of them each time one of Bram's Totems falls.
##
## The drama, at the film's own beats (_on_beat):
##   a big blow         time freezes for a blink (_slow), the picture is
##                      punched from where it landed and its edges flare,
##                      snow is thrown up in a ring
##   a Totem broken     slow motion as it bursts, the sky flares and a bolt
##                      comes down out on the Shardlands, thunder a moment
##                      after (_sky_flare). One of Bram's: the child cries
##                      out in his coat, he staggers, the hunter comes a
##                      pace nearer, more eyes open in the dark, the storm
##                      rises. One of the pack's: a flash of the blow's light
##   the Last Page      waited for in a hush: the wind drops, the snow hangs,
##                      the hunter raises its cards for the end. Played, the
##                      storm comes back at once; and as Orlanthe lands the
##                      sky splits wide, three bolts fall, a wave of light and
##                      a wall of snow run out from the Circle, the ice all
##                      round it blazes, and the white follows the blow
## Nothing of it changes what happens in the duel or how long the player has
## to choose; skipped or left, the clock is never left slow.

## Where the light comes from on the duel's field (behind the hunter, a
## little to the left as Bram sees it), and Bram's side's fill.
## (low: the snow under the Circle lies in the Totems' long shadows and the
## pale hounds stand out on it; at 33 degrees it was one bright sheet they
## were lost against)
const DUEL_KEY_ROT := Vector3(-19.0, 166.0, 0.0)
## The duel's look (29 November; until then tone 0.8, sparkle 0.7, relief
## 0.32, fog 0.024, ambient 0.32, contrast 1.13, saturation 0.94, white 1.7).
const DUEL_SNOW_TONE := 0.6
const DUEL_SNOW_SPARKLE := 1.0
const DUEL_SNOW_RELIEF := 0.42
const DUEL_FOG := 0.019
const DUEL_AMBIENT := 0.26
const DUEL_CONTRAST := 1.2
const DUEL_SATURATION := 1.04
const DUEL_WHITE := 2.1
const DUEL_FILL_ROT := Vector3(-18.0, -22.0, 0.0)
## The tear across the duel's sky, behind the hunter (its two ends).
const DUEL_TEAR := [Vector3(-0.72, 0.3, -0.62), Vector3(0.66, 0.2, -0.72)]
## How far the hunter comes forward each time one of Bram's Totems falls (m).
## (30 November, Gary: "The white eyes dotted around during the battle look
## weird. Remove them": the pack's eyes in the dark round the Circle, 4 at
## first and 6 more at each fall, and the 6 to 10 pairs along the ridge, are
## all gone from the duel. The pack is still out there in what's left: its
## tracks down off the ridge, the hound that walks its crest, the howl
## before the hunter is seen. The eyes on the crater's rim before the duel,
## _rim_pack, are as they were.)
const DUEL_KEY := 1.7
const HUNTER_STEP := 0.85
var _duel_storm := {}
var _duel_sky: ShaderMaterial
var _duel_ground: ShaderMaterial
var _duel_range: ShaderMaterial
var _duel_ice: Array = []
var _hunter_at := HUNTER_AT
var _slowed := false
var _storm_k := 1.0
var _blow_k := 1.0   # the snow snaking over the duel's ground (its shader's "blow")


## The snow at (x, z) on the duel's field: level out past the Circle, Bram
## and the hunter; then the walk's dunes, and the hills far out.
static func duel_height(x: float, z: float) -> float:
	var d := Vector2(x, z).length()
	var out := smoothstep(11.5, 25.0, d)
	var h := out * (0.5 * sin(x * 0.083 + 0.9 + 0.7 * sin(z * 0.05)) * cos(z * 0.071 - 1.1)
		+ 0.3 * sin((x * 0.28 - z * 0.96) * 0.17 + 2.0) + 0.2 * sin(x * 0.21 + 1.3) * cos(z * 0.17 - 0.4))
	var hills := smoothstep(64.0, 190.0, d)
	return h + duel_ridge(x, z) + hills * hills * (20.0 + 7.0 * sin(x * 0.031 + 1.7) * cos(z * 0.027 + 0.6))


## The ridge behind the hunter (30 November, Gary's yes to "Raise a real
## ridge in the snow behind the hunter, so the eyes open along a skyline"):
## a long bank of snow curving round the back of the Circle, its crest
## RIDGE_R (give or take) out from the middle of the pack's side
## (RIDGE_FROM_C), RIDGE_H high (give or take: lower and higher along it),
## rising gently out of the snow over RIDGE_FRONT on the Circle's side and
## falling away more steeply behind (RIDGE_BACK) to a little above the snow
## beyond; fading out round the sides of the Circle. From every shot of the
## duel, which all look the hunter's way, it's the skyline behind the pack;
## their tracks come down off it (_pack_tracks) and a hound walks its crest
## now and then (_prowl). (The eyes that opened along it are gone: 30
## November, above.)
const RIDGE_FROM_C := Vector2(0.0, -1.5)
const RIDGE_R := 23.0
const RIDGE_H := 3.4
const RIDGE_FRONT := 11.0
const RIDGE_BACK := 6.0

static func duel_ridge(x: float, z: float) -> float:
	var d := Vector2(x - RIDGE_FROM_C.x, z - RIDGE_FROM_C.y)
	var ang := atan2(d.x, -d.y)   # (0 straight out behind the hunter)
	var side := 1.0 - smoothstep(1.15, 1.75, absf(ang))
	if side <= 0.0:
		return 0.0
	var r := d.length()
	var crest := ridge_crest(ang)
	var prof := 0.0
	if r < crest:
		var t := clampf(1.0 - (crest - r) / RIDGE_FRONT, 0.0, 1.0)
		prof = t * t * (3.0 - 2.0 * t)
	else:
		var t2 := clampf((r - crest) / RIDGE_BACK, 0.0, 1.0)
		prof = 1.0 - 0.7 * t2 * t2 * (3.0 - 2.0 * t2)
	return side * ridge_top(ang) * prof


## How far out its crest is at `ang` (radians from straight behind the
## hunter, round the pack's side), and how high it stands there.
static func ridge_crest(ang: float) -> float:
	return RIDGE_R + 1.8 * sin(ang * 2.3 + 0.7) + 0.8 * sin(ang * 5.1 + 2.0)


static func ridge_top(ang: float) -> float:
	return RIDGE_H + 1.0 * sin(ang * 3.1 + 1.9) + 0.4 * sin(ang * 7.3)


## The point on the ridge's crest at `ang` (on the duel's snow as it lies).
static func ridge_point(ang: float) -> Vector3:
	var r := ridge_crest(ang)
	var x := RIDGE_FROM_C.x + sin(ang) * r
	var z := RIDGE_FROM_C.y - cos(ang) * r
	return Vector3(x, duel_height(x, z), z)


func _dress_duel(f: DuelField3D) -> void:
	if f.world == null:
		return
	# the snow: the Circle's own floor and the field beyond it, one surface
	_duel_ground = ShardSet.ground_material(Vector3.ZERO, 0.0)
	# (29 November, Gary: "Battle doesn't look very good at the beginning":
	# the snow under the Circle was a pale lavender sheet that the pale pack
	# stood lost against, the picture milky with haze. Darker snow, more of
	# its crust and glitter, so the pack and the Circle's light stand out)
	_duel_ground.set_shader_parameter("sparkle", DUEL_SNOW_SPARKLE)
	_duel_ground.set_shader_parameter("tone", DUEL_SNOW_TONE)
	_duel_ground.set_shader_parameter("relief", DUEL_SNOW_RELIEF)   # (the light lies low across it: much more, and it reads as water)
	f._mat.material_override = _duel_ground
	# (4 December, the critic's fourth review, 3: "the seam and dashes in the
	# phone's board view". The duel's mat, a flat square 16 m across in the
	# snow's own material, lies 3 cm over the snow round it, and its edge cast
	# a thin shadow onto it: a line dashed across the snow. It casts none now.
	# (Taken away altogether, the small things laid under it showed.))
	f._mat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in f.world.get_children():
		if c is MeshInstance3D and c != f._mat and (c as MeshInstance3D).mesh is PlaneMesh and absf((c as Node3D).position.y + 0.03) < 0.001:
			(c as MeshInstance3D).visible = false
	var g := MeshInstance3D.new()
	g.mesh = ShardSet.ground_mesh(Vector3.ZERO, 190.0, 150 if quality >= 1 else 96, 0.8, duel_height)
	g.material_override = _duel_ground
	g.position.y = -0.03
	# (30 November: the snow throws no shade of its own. The duel's light is
	# low behind the pack, and the ridge behind it (duel_ridge) laid its
	# whole face towards the Circle in a black pool of its own shadow; its
	# face is shaded by how it turns from the light instead)
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.extra_cull_margin = 2.0
	f.world.add_child(g)
	# the night's air, the sky open
	ShardSet.night(f._env, quality)
	f._env.fog_light_color = ShardSet.HAZE_TORN
	f._env.fog_density = DUEL_FOG
	f._env.ambient_light_color = Color(0.3, 0.37, 0.58)
	f._env.ambient_light_energy = DUEL_AMBIENT
	# (and graded: a little more contrast and colour, the brightest of the
	# pack's light kept from burning to flat white)
	f._env.adjustment_contrast = DUEL_CONTRAST
	f._env.adjustment_saturation = DUEL_SATURATION
	f._env.tonemap_white = DUEL_WHITE
	f._env.glow_intensity = 0.55
	f.flash_k = 0.4   # (the duel's own flashes, made for a dark floor, on white snow)
	if quality >= 2:
		f._env.volumetric_fog_length = 44.0
	f._glow_base = f._env.glow_intensity
	f._sat_base = f._env.adjustment_saturation
	if f._env.sky != null and f._env.sky.sky_material is ShaderMaterial:
		_duel_sky = f._env.sky.sky_material
		_duel_sky.set_shader_parameter("zenith", Color(0.004, 0.007, 0.022))
		_duel_sky.set_shader_parameter("horizon", ShardSet.HAZE_TORN)
		_duel_sky.set_shader_parameter("tear_open", 1.25)
		_duel_sky.set_shader_parameter("sky_dim", 0.9)
		_duel_sky.set_shader_parameter("tear_a", DUEL_TEAR[0])
		_duel_sky.set_shader_parameter("tear_b", DUEL_TEAR[1])
		_duel_sky.set_shader_parameter("aurora", 1.0)
		_duel_sky.set_shader_parameter("village_glow", 0.0)
		_duel_sky.set_shader_parameter("moon_dir", Vector3(0.7, -0.4, 0.3))   # (down: the storm has it)
	# the tear's light from behind the pack; a soft fill from Bram's side so
	# his own Totems' backs aren't lost; the Circle's own light a cold white
	f.sun.rotation_degrees = DUEL_KEY_ROT
	f.sun.light_color = Color(0.76, 0.74, 1.0)
	f.sun.light_energy = DUEL_KEY
	f.sun.light_volumetric_fog_energy = 0.45
	f.sun.shadow_blur = 1.6
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = DUEL_FILL_ROT
	fill.light_color = Color(0.52, 0.64, 1.0)
	fill.light_energy = 0.26
	fill.light_volumetric_fog_energy = 0.0
	fill.shadow_enabled = false
	f.world.add_child(fill)
	if f._hall != null:
		f._hall.light_color = Color(0.82, 0.88, 1.0)
		f._hall.light_energy = 0.55
		f._hall.light_volumetric_fog_energy = 0.25
	# the storm, the walk's (the field's own plain snowfall put away)
	if f._snow != null and is_instance_valid(f._snow):
		f._snow.emitting = false
		f._snow.visible = false
	_duel_storm = ShardSet.storm(f.world, quality)
	ShardSet.place_storm(_duel_storm, SHOTS[0][0], (SHOTS[0][1] as Vector3) - (SHOTS[0][0] as Vector3), 0.0)
	# the great shards, lower on this sky so the tear stands over them
	_duel_range = ShardSet.far_range(f.world, Vector3.ZERO, quality, 57, 130.0, 225.0, duel_height, 0.36)
	_duel_range.set_shader_parameter("lit", 1.0)
	_duel_range.set_shader_parameter("haze", ShardSet.FAR_TORN)
	_duel_range.set_shader_parameter("lit_dir", -_light_dir(DUEL_KEY_ROT))
	# the picture punched where a big blow lands (a film's field is undressed
	# of the stage that carries it: DuelField3D.dress_stage)
	if quality >= 2 and f._punch_mat == null:
		f._punch_mat = ShaderMaterial.new()
		f._punch_mat.shader = load("res://assets/shaders/duel/impact_punch.gdshader")
		f._punch_mat.set_shader_parameter("strength", 0.0)
		f.material = f._punch_mat
	_ice_round_duel(f)
	_pack_tracks(f)
	_bram_tracks(f)


## The pack's tracks (30 November, Gary's yes to "Pawprints in the snow
## leading from the ridge to where each of the pack stands"): from the
## ridge's crest behind the hunter (duel_ridge), a line of prints down the
## slope and across the snow to each of the pack's three places on the
## Circle, coming in at a trot (a hound's prints one before the other,
## a little to either side), wandering a little, round the hunter where it
## stands, and stopping short of where each one stands. Each print a dent
## in the snow (_paw_texture: the pad and four toes, in shadow), lying on it
## as it lies; one MultiMesh for all of them. `pack_prints` for the tests.
const PAW_SIZE := 0.26
const PAW_STEP := 0.42
var pack_prints := 0

func _pack_tracks(f: DuelField3D) -> void:
	if f == null or not is_instance_valid(f) or f.world == null or not f.slots.has(1):
		return
	var r := RandomNumberGenerator.new()
	r.seed = 53
	var xs: Array = []   # [transform]
	var starts := [-0.42, 0.12, 0.5]
	var n := 0
	for i in f.slots[1]:
		var sl = f.slots[1][i]
		if sl == null:
			continue
		var to: Vector3 = (sl as Node3D).position
		var ang: float = starts[n % starts.size()] + r.randf_range(-0.06, 0.06)
		n += 1
		var from := ridge_point(ang) + Vector3(sin(ang), 0.0, -cos(ang)) * 1.2
		# (a curve down off the ridge: bowed out to one side, and round the
		# hunter rather than through it)
		var mid := (from + to) * 0.5
		var across := Vector3(-(to.z - from.z), 0.0, to.x - from.x).normalized()
		var bow := r.randf_range(1.5, 3.0) * (1.0 if r.randf() < 0.5 else -1.0)
		var ctrl := mid + across * bow
		var hunter := Vector3(HUNTER_AT.x, 0.0, HUNTER_AT.z)
		for _k in 6:
			var worst := 99.0
			var at := Vector3.ZERO
			for j in 21:
				var t := float(j) / 20.0
				var q := from.lerp(ctrl, t).lerp(ctrl.lerp(to, t), t)
				var dq := Vector2(q.x - hunter.x, q.z - hunter.z).length()
				if dq < worst:
					worst = dq
					at = q
			if worst > 2.2:
				break
			var away := Vector3(at.x - hunter.x, 0.0, at.z - hunter.z)
			if away.length() < 0.01:
				away = across
			ctrl += away.normalized() * 1.6
		# along it a step at a time, by length
		var pts: PackedVector3Array = []
		for j in 201:
			var t := float(j) / 200.0
			pts.append(from.lerp(ctrl, t).lerp(ctrl.lerp(to, t), t))
		var run := 0.0
		var left := true
		var next := 0.0
		for j in range(1, pts.size()):
			var a: Vector3 = pts[j - 1]
			var b: Vector3 = pts[j]
			var seg := Vector2(b.x - a.x, b.z - a.z).length()
			run += seg
			if run < next:
				continue
			# (stopping short of where it stands)
			if Vector2(to.x - b.x, to.z - b.z).length() < 0.75:
				break
			var dir := Vector3(b.x - a.x, 0.0, b.z - a.z).normalized()
			var side := Vector3(-dir.z, 0.0, dir.x)
			var c := b + side * (0.07 if left else -0.07) * r.randf_range(0.7, 1.3) + dir * r.randf_range(-0.04, 0.04)
			left = not left
			next = run + PAW_STEP * r.randf_range(0.88, 1.12)
			var y := _duel_snow_at(c.x, c.z)
			var e := 0.25
			var nrm := Vector3(_duel_snow_at(c.x - e, c.z) - _duel_snow_at(c.x + e, c.z), 2.0 * e, _duel_snow_at(c.x, c.z - e) - _duel_snow_at(c.x, c.z + e)).normalized()
			var fwd := (dir - nrm * dir.dot(nrm)).normalized()
			var rt := fwd.cross(nrm).normalized()
			var sz := PAW_SIZE * r.randf_range(0.9, 1.08)
			var bs := Basis(rt * sz, nrm, -fwd * sz) * Basis(Vector3.UP, r.randf_range(-0.12, 0.12))
			xs.append(Transform3D(bs, Vector3(c.x, y + 0.012, c.z)))
	if xs.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var pm := PlaneMesh.new()
	pm.size = Vector2.ONE
	mm.mesh = pm
	mm.instance_count = xs.size()
	for i in xs.size():
		mm.set_instance_transform(i, xs[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "PackTracks"
	mmi.multimesh = mm
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = _paw_texture()
	m.albedo_color = Color(0.17, 0.21, 0.4, 0.85)
	m.roughness = 1.0
	m.metallic_specular = 0.0
	m.disable_receive_shadows = false
	mmi.material_override = m
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.world.add_child(mmi)
	pack_prints = xs.size()


## Bram's own tracks into the Circle (30 November, Gary's yes to "Bram's
## own footprints lead into the Circle behind him, from the way he came"):
## one line of his boot prints (ShardSet.PRINT, the walk's own) from far
## back behind him (BRAM_TRACK_FROM, out of every shot's picture) in a long
## easy curve to a step behind where he stands: a tired man's stride
## (BRAM_STRIDE), his feet a little apart. `bram_prints` for the tests.
const BRAM_TRACK_FROM := Vector3(4.0, 0.0, 36.0)
const BRAM_STRIDE := 0.68
var bram_prints := 0

func _bram_tracks(f: DuelField3D) -> void:
	if f == null or not is_instance_valid(f) or f.world == null:
		return
	var r := RandomNumberGenerator.new()
	r.seed = 61
	var to := BRAM_AT + Vector3(0.04, 0.0, 0.5)
	var from := BRAM_TRACK_FROM
	var ctrl := (from + to) * 0.5 + Vector3(-2.6, 0.0, 0.0)
	var pts: PackedVector3Array = []
	for j in 241:
		var t := float(j) / 240.0
		pts.append(from.lerp(ctrl, t).lerp(ctrl.lerp(to, t), t))
	var xs: Array = []
	var run := 0.0
	var next := 0.0
	var left := true
	for j in range(1, pts.size()):
		var a: Vector3 = pts[j - 1]
		var b: Vector3 = pts[j]
		run += Vector2(b.x - a.x, b.z - a.z).length()
		if run < next:
			continue
		var dir := Vector3(b.x - a.x, 0.0, b.z - a.z).normalized()
		var side := Vector3(-dir.z, 0.0, dir.x)
		var c := b + side * (0.13 if left else -0.13) + dir * r.randf_range(-0.03, 0.03)
		left = not left
		next = run + BRAM_STRIDE * r.randf_range(0.93, 1.07)
		var y := _duel_snow_at(c.x, c.z)
		var e := 0.25
		var up := Vector3(_duel_snow_at(c.x - e, c.z) - _duel_snow_at(c.x + e, c.z), 2.0 * e, _duel_snow_at(c.x, c.z - e) - _duel_snow_at(c.x, c.z + e)).normalized()
		var fwd := (dir - up * dir.dot(up)).normalized().rotated(up, r.randf_range(-0.1, 0.1) + (0.08 if left else -0.08))
		var sd := up.cross(fwd).normalized()
		xs.append(Transform3D(Basis(sd, up, fwd), Vector3(c.x, y, c.z) + up * 0.025))
	if xs.is_empty():
		return
	var q := QuadMesh.new()
	q.size = ShardSet.Prints.SIZE
	q.orientation = PlaneMesh.FACE_Y
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = q
	mm.instance_count = xs.size()
	for i in xs.size():
		mm.set_instance_transform(i, xs[i])
	var sh := Shader.new()
	# (deeper than the walk's: the duel's snow is darker, and they're seen
	# from further off)
	sh.code = ShardSet.PRINT
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("depth", 0.95)
	m.set_shader_parameter("tint", Vector3(0.3, 0.37, 0.6))
	m.set_shader_parameter("life", 1.0e9)   # (they stay: no fading as the walk's do)
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "BramTracks"
	mmi.multimesh = mm
	mmi.material_override = m
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.world.add_child(mmi)
	bram_prints = xs.size()


## The snow's top in the duel at (x, z): the Circle's floor (DuelField3D.MAT
## square, at 0) or the field round it (duel_height, its mesh 3 cm down).
static func _duel_snow_at(x: float, z: float) -> float:
	var half := DuelField3D.MAT * 0.5
	if absf(x) < half and absf(z) < half:
		return 0.0
	return duel_height(x, z) - 0.03


## A hound's print in snow, for _pack_tracks: the heel pad and four toes
## ahead of it (the top of the picture is the way it went), each a soft
## dent, in a little wider dimple of trodden snow.
static var _paw_tex: ImageTexture

static func _paw_texture() -> ImageTexture:
	if _paw_tex != null:
		return _paw_tex
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	# [centre x, centre y, radius x, radius y, depth]: the heel pad, the toes
	var blobs := [[32.0, 40.0, 11.0, 9.0, 1.0], [21.0, 24.0, 5.2, 6.4, 0.9], [28.5, 16.0, 5.0, 6.4, 0.95],
		[35.5, 16.0, 5.0, 6.4, 0.95], [43.0, 24.0, 5.2, 6.4, 0.9]]
	for y in sz:
		for x in sz:
			var a := 0.0
			for bl in blobs:
				var dx := (float(x) + 0.5 - float(bl[0])) / float(bl[2])
				var dy := (float(y) + 0.5 - float(bl[1])) / float(bl[3])
				var d := sqrt(dx * dx + dy * dy)
				a = maxf(a, float(bl[4]) * (1.0 - smoothstep(0.65, 1.15, d)))
			# (the trodden dimple the whole foot made)
			var ox := (float(x) + 0.5 - 32.0) / 22.0
			var oy := (float(y) + 0.5 - 30.0) / 26.0
			var dimple := 0.28 * (1.0 - smoothstep(0.6, 1.0, sqrt(ox * ox + oy * oy)))
			a = maxf(a, dimple)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	img.generate_mipmaps()
	_paw_tex = ImageTexture.create_from_image(img)
	return _paw_tex


## A hound of the pack padding along the ridge (30 November, Gary's yes to
## "Now and then during the duel, a hound's dark shape pads along the ridge
## against the sky"): PROWL_FIRST s into the duel, then every PROWL_EVERY
## (give or take), one comes up over the crest from behind, walks along it
## for a stretch (PROWL_ARC radians of it, at PROWL_SPEED) and goes back
## down behind it, a shape as dark as the night against the torn sky behind
## (the River Hound's own walk: PROWL_MODEL). Not once the end has begun
## (_finale); the Last Page's light takes it if it's up there then
## (_light_takes_prowler). `prowls` for the tests.
const PROWL_MODEL := "res://assets/models/creatures/river_hound.glb"
const PROWL_FIRST := 9.0
const PROWL_EVERY := [24.0, 36.0]
const PROWL_ARC := [0.55, 0.85]
const PROWL_SPEED := 1.15
const PROWL_TALL := 1.3
const PROWL_COL := Color(0.02, 0.025, 0.045)
var prowls := 0
var _prowler: Node3D

func _make_prowler(f: DuelField3D) -> Node3D:
	if not ResourceLoader.exists(PROWL_MODEL):
		return null
	var ps := load(PROWL_MODEL) as PackedScene
	if ps == null:
		return null
	var inst := ps.instantiate() as Node3D
	if inst == null:
		return null
	var dark := StandardMaterial3D.new()
	dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dark.albedo_color = PROWL_COL
	for mi in inst.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).material_override = dark
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var holder := Node3D.new()
	holder.name = "RidgeHound"
	holder.add_child(inst)
	var bb := DuelField3D._merged_aabb(inst)
	if bb.size.y > 0.01:
		var k := PROWL_TALL / bb.size.y
		inst.scale = Vector3.ONE * k
		inst.position = Vector3(-(bb.position.x + bb.size.x * 0.5) * k, -bb.position.y * k, -(bb.position.z + bb.size.z * 0.5) * k)
	holder.visible = false
	f.world.add_child(holder)
	for ap in inst.find_children("*", "AnimationPlayer", true, false):
		var an := ap as AnimationPlayer
		if an.has_animation("walk"):
			an.get_animation("walk").loop_mode = Animation.LOOP_LINEAR
			_prowl_anim = an
		break
	return holder


## The hound's walk on while it's up there, off while it's not; and gone
## for good when the duel's end has done with it.
var _prowl_anim: AnimationPlayer

func _prowler_walks(on: bool) -> void:
	if _prowl_anim == null or not is_instance_valid(_prowl_anim):
		return
	if on:
		_prowl_anim.play("walk")
	else:
		_prowl_anim.stop()


func _prowler_gone() -> void:
	_prowler_walks(false)
	if _prowler != null and is_instance_valid(_prowler):
		_prowler.queue_free()
	_prowler = null
	_prowl_anim = null


func _prowl(f: DuelField3D) -> void:
	if f == null or not is_instance_valid(f) or f.world == null:
		return
	_prowler = _make_prowler(f)
	if _prowler == null:
		return
	var wait := PROWL_FIRST
	var from_left := _rng.randf() < 0.5
	while true:
		# (a frame at a time, not one long timer: it lets go as soon as the
		# duel's end begins, and leaves nothing waiting once the night's over)
		var waited := 0.0
		while waited < wait:
			await get_tree().process_frame
			if _skipping or _finale_on or f != _dir_f or not is_instance_valid(f) or not is_instance_valid(_prowler):
				_prowler_gone()
				return
			waited += get_process_delta_time()
		var arc := _rng.randf_range(float(PROWL_ARC[0]), float(PROWL_ARC[1]))
		var mid := _rng.randf_range(-0.55, 0.55)
		var a0 := clampf(mid - arc * 0.5, -1.05, 1.05)
		var a1 := clampf(mid + arc * 0.5, -1.05, 1.05)
		if not from_left:
			var sw := a0
			a0 = a1
			a1 = sw
		from_left = not from_left
		prowls += 1
		var secs := absf(a1 - a0) * RIDGE_R / PROWL_SPEED
		_prowler.visible = true
		_prowler_walks(true)
		var t := 0.0
		var last := _ridge_walk_at(a0, 0.0)
		while t < secs:
			if _skipping or not is_instance_valid(f) or not is_instance_valid(_prowler) or not _prowler.visible:
				if not _finale_on:
					_prowler_gone()
				return
			if _finale_on:
				break   # (it stands where it is: the light will take it)
			t += get_process_delta_time()
			var u := clampf(t / secs, 0.0, 1.0)
			var at := _ridge_walk_at(lerpf(a0, a1, u), u)
			var way := at - last
			way.y = 0.0
			if way.length() > 0.0005:
				_prowler.rotation.y = lerp_angle(_prowler.rotation.y, atan2(way.x, way.z), 0.2)
			_prowler.position = at
			last = at
			await get_tree().process_frame
		if _finale_on:
			_prowler_walks(false)   # (it stops and stands, looking down at the Circle, as the end begins)
			return
		_prowler.visible = false
		_prowler_walks(false)
		wait = _rng.randf_range(float(PROWL_EVERY[0]), float(PROWL_EVERY[1]))


## Where the hound on the ridge is at `ang` along it, `u` of the way along:
## up over the crest from behind at the start, along it, and back down
## behind it at the end.
func _ridge_walk_at(ang: float, u: float) -> Vector3:
	var behind := 2.6 * (1.0 - smoothstep(0.0, 0.16, u)) + 2.6 * smoothstep(0.84, 1.0, u)
	var r := ridge_crest(ang) + behind
	var x := RIDGE_FROM_C.x + sin(ang) * r
	var z := RIDGE_FROM_C.y - cos(ang) * r
	return Vector3(x, duel_height(x, z) - 0.03, z)


## One pair of eyes in the dark at `p` in `parent`, turned to look along
## `toward`: pale, `size` across each, opening after `delay` s and blinking
## now and then. (The pack on the crater's rim, _rim_pack; the duel's own,
## in the dark round the Circle and along its ridge, went on 30 November.)
var _eye_mat: StandardMaterial3D

## (6 December, the critic's sign-off review, 9: the rim's eyes read as a
## row of lamps.) `col` given: eyes of that colour (their own material, made
## once a colour); `wake` true: they open as a blink does, a crack first,
## a breath, then open, rather than switching on.
var _eye_mats := {}

func _eye_pair(parent: Node3D, p: Vector3, toward: Vector3, delay: float, size := 0.13, open := 1.0, col := Color(0, 0, 0, 0), wake := false) -> Node3D:
	var mat: StandardMaterial3D = null
	if col.a > 0.0:
		mat = _eye_mats.get(col, null)
		if mat == null:
			mat = StandardMaterial3D.new()
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			mat.billboard_keep_scale = true
			mat.disable_fog = true
			mat.albedo_texture = _soft_dot()
			mat.albedo_color = Color(col.r, col.g, col.b, 1.0)
			_eye_mats[col] = mat
	if _eye_mat == null:
		_eye_mat = StandardMaterial3D.new()
		_eye_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_eye_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_eye_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		_eye_mat.billboard_keep_scale = true
		_eye_mat.disable_fog = true
		_eye_mat.albedo_texture = _soft_dot()
		_eye_mat.albedo_color = Color(2.2, 2.7, 3.6)
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	q.material = mat if mat != null else _eye_mat
	var pair := Node3D.new()
	pair.position = p
	pair.rotation.y = atan2(toward.x, toward.z)
	for sx in [-0.73 * size, 0.73 * size]:
		var e := MeshInstance3D.new()
		e.mesh = q
		e.position.x = sx
		e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pair.add_child(e)
	pair.scale = Vector3(1.0, 0.01, 1.0)
	pair.add_to_group("pack_eyes")   # (the tests: none of them in the duel)
	parent.add_child(pair)
	var tw := pair.create_tween()
	if delay > 0.0:
		tw.tween_interval(delay)
	if wake:
		tw.tween_property(pair, "scale:y", open * 0.28, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_interval(0.14)
		tw.tween_property(pair, "scale:y", open, 0.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	else:
		tw.tween_property(pair, "scale:y", open, 0.25)
	var blink := pair.create_tween().set_loops()
	blink.tween_interval(_rng.randf_range(2.2, 6.5))
	blink.tween_property(pair, "scale:y", 0.02, 0.07)
	blink.tween_property(pair, "scale:y", open, 0.1)
	return pair


## Time slowed to `scale` for `hold` s and run back up over `ramp` s (as a
## watch would time it, however slowly the game's own clock is running), the
## colour draining with it: a blink's freeze on a big blow, slow motion on a
## Totem breaking. One at a time; never left slow (_exit_tree, _close).
func _slow(scale: float, hold: float, ramp: float) -> void:
	if _slowed or _skipping or Engine.time_scale < 0.99 or not is_inside_tree():
		return
	await _slow_now(scale, hold, ramp)


## The same, taking over from a slow motion already running (24 November: a
## staged blow's crossing is slowed, _on_strike_goes, and the blow's own
## freeze comes in the middle of its run back up; `_slow_id` says whose the
## clock is, so the one taken over from leaves it alone).
var _slow_id := 0

func _slow_now(scale: float, hold: float, ramp: float) -> void:
	if _skipping or not is_inside_tree():
		return
	_slow_id += 1
	var mine := _slow_id
	_slowed = true
	var f := _dir_f
	if f != null and is_instance_valid(f):
		f.slow_grade(true, 0.1)
	Engine.time_scale = scale
	var el := 0.0
	while el < hold and not _skipping and not _done and _slow_id == mine:
		await get_tree().process_frame
		el += get_process_delta_time() / maxf(Engine.time_scale, 0.001)
	el = 0.0
	while el < ramp and not _skipping and not _done and _slow_id == mine:
		await get_tree().process_frame
		el += get_process_delta_time() / maxf(Engine.time_scale, 0.001)
		var k := clampf(el / maxf(ramp, 0.01), 0.0, 1.0)
		Engine.time_scale = lerpf(scale, 1.0, k * k)
	if _slow_id != mine:
		return   # (another has the clock now, and will put it back)
	Engine.time_scale = 1.0
	if f != null and is_instance_valid(f):
		f.slow_grade(false, 0.3)
	_slowed = false


## The picture's edges flared in `col` (0..1), gone over `secs`.
func _wash(col: Color, k: float, secs := 0.5) -> void:
	if _flash == null or _skipping:
		return
	var m := _flash.material as ShaderMaterial
	m.set_shader_parameter("col", col)
	var tw := create_tween().set_ignore_time_scale(true)
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("k", v), k, 0.0, secs).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)


## The sky answers: the tear flares wider and settles, the whole field is
## lit by it for a moment, `bolts` of lightning come down out on the
## Shardlands behind the hunter, and thunder follows.
func _sky_flare(k: float, bolts := 1) -> void:
	var f := _dir_f
	if f == null or not is_instance_valid(f) or _skipping:
		return
	if _duel_sky != null:
		var st := create_tween()
		st.tween_method(func(v: float) -> void: _duel_sky.set_shader_parameter("tear_open", v), 1.25, 1.25 + 0.25 * k, 0.12)
		st.tween_method(func(v: float) -> void: _duel_sky.set_shader_parameter("tear_open", v), 1.25 + 0.25 * k, 1.25, 1.1).set_trans(Tween.TRANS_SINE)
	var lt := create_tween()
	lt.tween_property(f.sun, "light_energy", DUEL_KEY * (1.0 + 0.4 * k), 0.07)
	lt.tween_property(f.sun, "light_energy", DUEL_KEY, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	f.impact_glow(clampf(k * 0.5, 0.0, 1.0))
	for i in bolts:
		get_tree().create_timer(0.16 * i + _rng.randf() * 0.08, false).timeout.connect(_bolt)
	# (the ice it strikes among cracks, a moment before the thunder gets here)
	get_tree().create_timer(0.2, false).timeout.connect(func() -> void:
		if not _skipping and not _done:
			_snd("ice_crack", _rng.randf_range(0.85, 1.15), lerpf(-9.0, -3.0, clampf(k, 0.0, 1.0))))
	get_tree().create_timer(0.55, false).timeout.connect(func() -> void:
		if not _skipping and not _done:
			_snd("thunder_far" if _rng.randf() < 0.5 else "thunder_far_2", _rng.randf_range(0.85, 1.05), lerpf(-5.0, 1.0, clampf(k, 0.0, 1.0))))


func _bolt() -> void:
	var f := _dir_f
	if f == null or not is_instance_valid(f) or f.world == null or _skipping:
		return
	var b := ShardSet.SkyBolt.new()
	var x := _rng.randf_range(-44.0, 44.0)
	var z := _rng.randf_range(-95.0, -55.0)
	b.a = Vector3(x + _rng.randf_range(-14.0, 14.0), _rng.randf_range(46.0, 60.0), z - 12.0)
	b.b = Vector3(x, duel_height(x, z), z)
	b.col = Color(0.78, 0.76, 1.0)
	b.secs = _rng.randf_range(0.42, 0.6)
	b.cam = f.cam
	f.world.add_child(b)


## The storm on the duel's field to `k` of itself (1: as the walk's; 0.12:
## all but hanging in the air; more: driven harder) over `secs`.
func _duel_storm_to(k: float, secs: float) -> void:
	_storm_k = k
	if _duel_storm.is_empty():
		return
	var tw := create_tween().set_parallel(true)
	for key in _duel_storm:
		var p := _duel_storm[key] as GPUParticles3D
		if p == null or not is_instance_valid(p):
			continue
		tw.tween_property(p, "amount_ratio", clampf(0.3 + 0.7 * k, 0.0, 1.0), secs)
		tw.tween_property(p, "speed_scale", clampf(k, 0.08, 1.6), secs)
	# (29 November: the snow off the crystals' points, thinned, not slowed)
	for sd in _duel_spindrift:
		if sd != null and is_instance_valid(sd):
			tw.tween_property(sd, "amount_ratio", clampf(k, 0.0, 1.0), secs)
			tw.tween_property(sd, "speed_scale", clampf(0.6 + 0.4 * k, 0.6, 1.4), secs)
	if _duel_ground != null:
		var from := _blow_k
		_blow_k = clampf(k, 0.1, 1.4)
		tw.tween_method(func(v: float) -> void: _duel_ground.set_shader_parameter("blow", v), from, _blow_k, secs)


## One of Bram's Totems has fallen: the child cries out in his coat (a
## moment of it, then hushed), he staggers, the hunter comes a pace nearer
## and more of its pack's eyes open in the dark.
func _bram_loses_one() -> void:
	var f := _dir_f
	if f == null or not is_instance_valid(f):
		return
	_bram_lost += 1
	if _bram_lost == 1 and not not_yet_at_page:   # (8 December, night: on his knee now, _decide)
		_beat_line("first_loss", 0.45)   # ("Not yet. Not yet.")
	var down := _bram_lost >= KNEE_AT and not _kneeling and not knelt and _bram is Figure3D
	if down:
		_carry_child(_bram as Figure3D)
	_act(_bram, "hit_react")
	# (18 November, Gary's yes to the small glitches: struck, the hit clip
	# swung his free right arm in through the child, 10 cm into the bundle.
	# Now, as he's hit, that hand comes over the child and holds it to him
	# through the flinch, and is let go after: _shield_flinch)
	_shield_flinch()
	if _cry != null:
		_cry.volume_db = -11.0
		_cry.pitch_scale = 1.0
		_cry.play()
		var ct := create_tween()
		# (15 November, evening) going down on his knee, the crying goes on
		# until he speaks to the child (_to_the_child hushes it); a long
		# while on, it's let die away anyway
		ct.tween_interval(1.5 if not down else 5.5)
		ct.tween_property(_cry, "volume_db", -40.0, 1.2)
		ct.tween_callback(_cry.stop)
	if down:
		_to_knee()   # (the hunter's pace nearer is taken in its shot)
	elif is_instance_valid(_hunter):
		_hunter_at += Vector3(0, 0, HUNTER_STEP)
		_hunter.walk_to(_hunter_at, 1.3)


## Driven to one knee (14 November, Gary's yes to "Bram driven to one knee
## when his second Totem falls, rising as he plays the Last Page").
##
## His Loomwarden breaks (the KNEE_AT-th of his to fall): he staggers as
## before, and KNEE_AFTER later, as the slow motion on the Totem runs out,
## the picture cuts to low behind him (never his face: _pick) and he goes
## down on his right knee in the snow, bent over the child in his coat, the
## snow jumping where the knee lands and the phone shaking in the hand; and
## past his shoulder the hunter comes its pace nearer. He stays down through
## the hush in which the Last Page is waited for (seen from over his back,
## PLAY_SHOT), and comes up off the knee as it's played, his arm going up
## with the card as he rises (_rise_to_play; the Last Page's own shot starts
## low over his shoulder and so rises with him).
##
## The child goes down and comes up with him (_carry_child: it was carried
## in his own frame, a fixed place in front of where his chest stands, which
## would have left it in the air over him). The shots that are placed by his
## head (_over_bram) and the check that keeps his face out of every shot
## (_face_seen) take his head from where it is on his knee (_bram_head).
const KNEE_AT := 2
const KNEE_AFTER := 0.7
const KNEE_DOWN := 0.55
const KNEE_UP := 0.75
const KNEE_LEAN := 0.45
const KNEE_HOLD := 2.8   # (19 November: was 2.3)
## His head from where he stands, standing and down on his knee (m).
const HEAD_UP := Vector3(0.0, 1.68, 0.0)
const HEAD_KNELT := Vector3(0.0, 1.1, -0.15)
var _bram_lost := 0
var _kneeling := false
var _carry_on := false
var _carry: Carry
## He went down on his knee, and came up off it (the tests read them).
var knelt := false
var rose := false


func _bram_head() -> Vector3:
	return BRAM_AT + (HEAD_KNELT if _kneeling else HEAD_UP)


func _to_knee() -> void:
	var fig := _bram as Figure3D
	var f := _dir_f
	_kneeling = true
	knelt = true
	await _wait(KNEE_AFTER)
	if _skipping or _climax or f != _dir_f or f == null or not is_instance_valid(f) or not is_instance_valid(fig):
		return
	# low behind him, the whole of him in the foot of the picture (his knee
	# in the snow: from nearer the film's bar cut him off at the thigh), the
	# hunter coming on past his shoulder
	var to := Vector3(-0.1, 1.0, -3.0)
	var c := _pick([[BRAM_AT + Vector3(1.35, 0.85, 3.9), to, 38.0], [BRAM_AT + Vector3(-1.35, 0.85, 3.9), to + Vector3(0.2, 0, 0), 38.0]])
	if not c.is_empty():
		_take(c, 0.0, KNEE_HOLD)
	fig.kneel(KNEE_DOWN, KNEE_LEAN, false, true)
	_knee_hand(true, KNEE_DOWN)
	if is_instance_valid(_hunter):
		_hunter_at += Vector3(0, 0, HUNTER_STEP)
		_hunter.walk_to(_hunter_at, 1.5)
	await _wait(KNEE_DOWN * 0.75)
	if _skipping or f != _dir_f or not is_instance_valid(f):
		return
	# his knee into the snow
	f.burst(BRAM_AT + Vector3(0.14, 0.06, 0.0), Color(0.9, 0.93, 1.0), int(22 * DuelField3D.fx_scale()), 3.2, 0.7, 0.09, 0.8)
	f.cam_shake(4.0)
	_snd("step_snow", 0.7, 4.0)
	Haptics.kind(Haptics.BLOW)
	_to_the_child(f)   # (bent over the child: "I've got you. I've got you.")


## (15 November, evening, Gary: "When Bram talks to baby during duel we need to
## make it clearer it's the baby he's talking to".) His line on his knee, to
## the child, used to be said over the low shot behind him with the hunter
## coming on past his shoulder: it could have been to anyone. Now, a moment
## after the knee lands, the picture cuts in close at his left side: the old
## man bowed over the bundle in his arm, the child's face in its hood under
## his (the side of his face is seen: Gary, earlier that day, "we can see the
## side of the face it will be clear who he is anyway"; from behind, his
## shoulders hid the child altogether, and from above it too). The fight
## falls away round them (the wind and the music down, the snow all but
## still); the child's crying, which began as his Totem fell, is still going;
## he says it to the child, and it quietens under his words; the child's
## mark answers with a soft light in its hood. Then the hush before the Last
## Page (_ask_move), the hunter a pace nearer. TO_CHILD_CAM: where the camera
## stands from his head (m: out to his left, up, back), and how far from his
## head down to the child it looks (16 November: further down, 0.62 to 0.74,
## now the child is held out in front of his coat and not half inside it:
## it sat behind his words at the foot of the picture).
## (3 December, Gary's yes to the critic's 4: "the knee shot hides the
## child". Gary's remade bundle, 30 November, lies in his arm with its head
## to his left and its face turned up and forward, so from straight out at
## his left the camera looked along it at the top of its cap: a blue-grey
## ball, no face, and his line printed across it. Now the camera stands out
## to his left, forward of him and higher, looking down past his bowed head
## (the side of it, Gary's 15 November yes) into the child's face; aimed
## just above the child, so it sits in the middle of the picture, clear of
## the line at the foot; and the mark on its neck comes up bright as he
## speaks to it (TO_CHILD_GLOW, its patch to TO_CHILD_MARK) and goes down as
## it coos. Measured: the child's face turned 46 degrees from the lens; his
## face 72 degrees from it, under his brow, as a profile from above.)
const TO_CHILD_AFTER := 0.55
const TO_CHILD_LENS := 40.0
const TO_CHILD_HUSH := 0.6
const TO_CHILD_CAM := Vector3(-1.15, 0.45, -0.75)
const TO_CHILD_LOOK := 0.12
const TO_CHILD_GLOW := 0.6
const TO_CHILD_MARK := 2.6
## The mark's answer (the critic's third review, 7): a small warm light just
## off the mark, on the child's cheek and the cloth at its throat.
const MARK_ANSWER_COL := Color(1.0, 0.86, 0.62)
const MARK_ANSWER_E := 1.5
const MARK_ANSWER_RANGE := 0.28
const MARK_ANSWER_OFF := Vector3(0.0, 0.05, -0.03)
## What the tests read: the shot of him and the child was taken for the line.
var to_child_shot := false


func _to_the_child(f: DuelField3D) -> void:
	await _wait(TO_CHILD_AFTER)
	if _skipping or _climax or f != _dir_f or f == null or not is_instance_valid(f) or not is_instance_valid(_baby):
		_hush_child(1.0)
		return
	var head := _bram_head()
	if _bram is Figure3D:
		head = (_bram as Figure3D).bone_pos("Head")
	var child := _baby.global_position
	# (only when the child's in his coat: on its own, the duel played without
	# the walk before it, it's still lying in the crater)
	var with_him := f.world.is_ancestor_of(_baby) and child.distance_to(head) < 1.0
	var look := child.lerp(head, TO_CHILD_LOOK)
	var cam := head + TO_CHILD_CAM
	if with_him and not _in_the_way(cam):
		# (19 November: held through his word and the child's coo after it)
		_take([cam, look, TO_CHILD_LENS], 0.0, 4.6)
		f.cam_shot(cam.lerp(look, 0.12), look, 4.8, TO_CHILD_LENS - 2.0)
		to_child_shot = true
	if _bram is Figure3D:
		(_bram as Figure3D).eyes_on(child)
	# the fight falls away round them for it
	var wind_was := WIND_DB
	var storm_was := _storm_k
	_wind_to(WIND_HUSH_DB, TO_CHILD_HUSH)
	_duel_storm_to(0.25, TO_CHILD_HUSH)
	Music.duck(4.8, 8.0)
	var glow := _baby.get_node_or_null("MarkGlow") as OmniLight3D
	if glow != null:
		var gt := create_tween()
		gt.tween_property(glow, "light_energy", TO_CHILD_GLOW, 0.8).set_trans(Tween.TRANS_SINE)
		gt.tween_interval(2.6)
		gt.tween_property(glow, "light_energy", 0.15, 1.2).set_trans(Tween.TRANS_SINE)
	var mk := _baby.get_node_or_null("Mark") as MeshInstance3D
	# (3 December, the critic's third review, 7: the mark answering him. The
	# glow over the bundle was lost in the moonlight; now a small warm light
	# close by the mark itself, on the child's cheek and the cloth at its
	# throat, coming up as he bends to it and fading as it settles)
	if mk != null:
		var ans := OmniLight3D.new()
		ans.name = "MarkAnswer"
		ans.light_color = MARK_ANSWER_COL
		ans.light_energy = 0.0
		ans.omni_range = MARK_ANSWER_RANGE
		ans.omni_attenuation = 1.4
		ans.shadow_enabled = false
		ans.light_volumetric_fog_energy = 0.0
		ans.position = mk.position + MARK_ANSWER_OFF
		_baby.add_child(ans)
		var at := create_tween()
		at.tween_property(ans, "light_energy", MARK_ANSWER_E, 0.9).set_trans(Tween.TRANS_SINE)
		at.tween_interval(2.4)
		at.tween_property(ans, "light_energy", 0.0, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		at.tween_callback(ans.queue_free)
	if mk != null and mk.material_override is StandardMaterial3D:
		var mm := mk.material_override as StandardMaterial3D
		var was_e := mm.emission_energy_multiplier
		var mt := create_tween()
		mt.tween_property(mm, "emission_energy_multiplier", TO_CHILD_MARK, 0.8).set_trans(Tween.TRANS_SINE)
		mt.tween_interval(2.6)
		mt.tween_property(mm, "emission_energy_multiplier", was_e, 1.2).set_trans(Tween.TRANS_SINE)
	await _wait(0.2)
	if _skipping or _climax or f != _dir_f:
		_hush_child(0.5)
		return
	# his word, to it; it quietens under it
	_hush_child(1.8)
	await _beat_line("knee")
	if _skipping or f != _dir_f:
		return
	# (19 November) the crying gone, the child answers him with a small coo:
	# it's the child he spoke to
	_snd("baby_coo", randf_range(0.95, 1.0), HAND_COO_DB + 1.0)
	coo_played += 1
	await _wait(0.9)
	if _skipping or f != _dir_f:
		return
	if _bram is Figure3D:
		(_bram as Figure3D).eyes_on(null)
	# (the storm back, unless the hush before the Last Page has come in the
	# meantime: in Bram's duel it follows this at once, and the night stays
	# still from his word to the child into it)
	await _wait(1.2)
	if _skipping or f != _dir_f or _hushed_for_page or _climax:
		return
	_wind_to(wind_was, 0.8)
	_duel_storm_to(storm_was, 0.8)


## The child's crying (begun as his Totem fell, _bram_loses_one) let die away
## over `secs`.
func _hush_child(secs: float) -> void:
	if _cry == null or not _cry.playing:
		return
	var ct := create_tween()
	ct.tween_property(_cry, "volume_db", -40.0, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	ct.tween_callback(_cry.stop)


## His line at one of the duel's beats (BEAT_LINES), `after` a moment: said
## over the film as it runs (_say_passing: it holds nothing and takes no
## tap); the next move isn't asked for till it's been said (_ask_move).
## beat_lines_said: which have been (the tests read it).
var beat_lines_said: Array = []
## Whose charge "Get back from him." is said at, and which of its charges;
## said CHARGE_AFTER into it, as it gathers.
const CHARGE_BY := "infernal_warg"
## The shot for it (the critic's third review, 2): close behind his
## shoulder on the side he holds the child, a little low (CHARGE_BACK behind
## his head, CHARGE_SIDE out, CHARGE_DOWN under it): his arm round the
## bundle in the near side of the frame, and past him the loom and the
## Warg's white bulk coming at it. He draws the child in to him as he says it
## (_clutch: CLUTCH_BY in his own frame, held CLUTCH_HOLD).
## (6 December, the critic's sign-off review, 26: the loom filled the
## picture and the Warg wasn't in it for "Get back from him.") A step further
## out to his side (CHARGE_SIDE, from 0.72), the lens a little wider
## (CHARGE_LENS, from 42) and the look further on towards the blow
## (CHARGE_LOOK, from 0.4), so the Warg is seen coming round the loom.
const CHARGE_LENS := 50.0
const CHARGE_BACK := 0.6
const CHARGE_SIDE := 1.15
const CHARGE_DOWN := 0.18
const CHARGE_LOOK := 0.6
const CHARGE_HOLD := 1.9
const CLUTCH_BY := Vector3(0.0, 0.025, -0.025)
const CLUTCH_HOLD := 1.6
var charge_on_him := false
var charge_saw_warg := false
## While his line plays over him, the blow's landing and anything it spills
## onto him shake the shot rather than cut away from it (_beat_hit, _beat_life).
var _on_him_until := -1.0

## (the stills after it: the loom still stood between the camera and the
## Warg, which comes at it from the far side. With `charge_sees_warg` the
## look goes to the middle of the Warg's way to the loom and the places out
## to his side and up over his head are tried, nearest first, for one the
## Warg is seen from past the loom as it gathers and sets off, the line
## said then (DuelField3D.blocked); the old two if none is. It comes at the
## loom from straight beyond it, so on its way it goes behind it.)
## Drawn on 6 December: from a little over him the loom still hid the Warg,
## and from high enough to clear it he and the child were out of the
## picture and the loom hid it anyway. Off (`false`): the shot stays on him
## and the bundle, the loom past him (CHARGE_SIDE, CHARGE_LENS, CHARGE_LOOK).
## Seeing the Warg there needs it to come round the loom, not through it:
## a question for Gary.
static var charge_sees_warg := false
## (out to his side, up over his head: the places tried, in turn. The Warg
## comes at the loom from straight beyond it, so it's over the loom that it's
## seen as it gathers: from out at his side his face came into the picture
## first, and from a little over him the loom still hid it. Higher, the
## picture looks down past his shoulder and the child, over the loom, to it)
const CHARGE_OUT := [Vector2(0.0, 1.2), Vector2(0.3, 1.2), Vector2(0.0, 1.5)]
## (how far on towards the Warg's way the look goes from the child, and the
## lens: wide enough to keep his shoulder and the bundle at the frame's foot,
## the stills of 6 December: at 0.6 and 50 he was all but out of it)
const CHARGE_LOOK_WARG := 0.42
const CHARGE_LENS_WARG := 56.0
const CHARGE_WAY := 0.5

func _charge_shots(to3: Vector3, from3 := Vector3.INF) -> Array:
	var head := _bram_head()
	var fwd := Vector3.FORWARD
	if is_instance_valid(_bram) and _bram is PaperDoll:
		fwd = (_bram as PaperDoll).facing()
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length() > 0.01 else Vector3.FORWARD
	var lft := Vector3.UP.cross(fwd).normalized()
	var child := head + fwd * 0.3 + Vector3(0, -0.45, 0)
	if is_instance_valid(_baby) and _baby.global_position.distance_to(head) < 1.0:
		child = _baby.global_position
	var look := child.lerp(Vector3(to3.x, child.y + 0.3, to3.z), CHARGE_LOOK)
	var out: Array = []
	# (the child's side first: it's cradled on his left)
	var child_side := lft if (child - head).dot(lft) >= 0.0 else -lft
	if charge_sees_warg and from3 != Vector3.INF and _dir_f != null and is_instance_valid(_dir_f):
		var way := to3.lerp(from3, CHARGE_WAY)
		var look2 := child.lerp(Vector3(way.x, child.y + 0.3, way.z), CHARGE_LOOK_WARG)
		for side: Vector3 in [child_side, -child_side]:
			for o: Vector2 in CHARGE_OUT:
				var at := head - fwd * CHARGE_BACK + side * (CHARGE_SIDE + o.x) + Vector3(0, o.y - CHARGE_DOWN, 0)
				if not _dir_f.blocked(at, from3):
					out.append([at, look2, CHARGE_LENS_WARG])
	for side: Vector3 in [child_side, -child_side]:
		out.append([head - fwd * CHARGE_BACK + side * CHARGE_SIDE + Vector3(0, -CHARGE_DOWN, 0), look, CHARGE_LENS])
	return out


func _clutch(on_cut := false) -> void:
	if not is_instance_valid(_baby) or not (_bram is Figure3D):
		return
	if _baby.global_position.distance_to(_bram_head()) > 1.0 or _baby.get_parent() != (_bram as Figure3D)._pivot:
		return
	# (30 December: it moved the child itself, to where it had been. Shielding it
	# from the Warg he's bowed over it by then, and the child is his chest's to
	# carry (Carry), so the two fought: twice it went up out of his arm by 20 cm
	# over half a second and dropped back in one frame, his hand after it. It's
	# how far he has it drawn in now, `_hug`, wherever it's being carried)
	if _hug_tw != null and _hug_tw.is_valid():
		_hug_tw.kill()
	if _hug == 0.0:
		_hug_at = _baby.position
	_hug_tw = create_tween()
	if on_cut:
		_hug_to(1.0)
		clutched_on_cut += 1
	else:
		_hug_tw.tween_method(_hug_to, _hug, 1.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_hug_tw.tween_interval(CLUTCH_HOLD)
	_hug_tw.tween_method(_hug_to, 1.0, 0.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


var _hug := 0.0                 # how far he has the child drawn in to him (_clutch), 0 to 1
var _hug_at := Vector3.ZERO     # its place in his arm with it at 0, until his chest carries it
var _hug_tw: Tween

func _hug_to(v: float) -> void:
	_hug = v
	if not is_instance_valid(_baby):
		return
	if is_instance_valid(_carry):
		_carry.nudge = CLUTCH_BY * v
	else:
		_baby.position = _hug_at + CLUTCH_BY * v
const CHARGE_NTH := 2
const CHARGE_AFTER := 0.1
var _charges := 0

# --- the shield (7 December) ---------------------------------------------------
## Gary, 7 December: "Get back from him is at a random spot and makes no sense
## why don't we have him have no totems and so the enemy's totem goes to
## attack the baby and Bram shields him and takes the blow then he draws the
## serpent or hour glass". With nothing of his standing (WhiteSkyDuel.
## shield_first), the hunter's first move is the Warg's charge at him and the
## child in his coat:
##   it gathers itself, seen over his shoulder on the child's side with the
##     bundle in his arm, and he draws the child in: "Get back from him."
##     (_shield_gather);
##   as it springs, the cut: from its side of him, over the way it comes,
##     his back to us. He has turned his back on it at the cut (the turn is
##     the cut's), curled over the child, his free arm across it; it comes
##     across the picture at his back, slowed (_shield_strike);
##   it lands on his back: the blow's freeze, the punch, the snow off him; he's
##     driven a step on, and the child cries out (_shield_lands);
##   then back behind him, faced round again, still bowed, straightening
##     (and back to his place) as he says "Not yet. Not yet." (_shield_back).
## His face is never seen: he's turned at the cuts.
## SHIELD_CAM: the shot from its side, [back from him along its way, out to
## the side, up from his chest, the lens]; tried each side, then wider.
## `shield_staged` false: the blow taken as any other (the tests' before).
static var shield_staged := true
static var flash_loom := true
var clutched_on_cut := 0   # (tests: the gather shot's clutch was on its cut)
## (the stills of 7 December: from 3.4 m back along its way and 1.5 m out the
## Warg went by a metre from the lens and filled the picture, and he stood
## nearly straight. From out at his side now, so it crosses the picture and
## is seen to reach him; he's turned a little further from the camera's side
## than square, so it's his back that's seen, never his face; and he's
## curled right over the child, SHIELD_CURL, not the gust's lean.)
const SHIELD_CAMS := [[1.7, 4.3, 0.75, 36.0], [2.6, 5.2, 1.1, 34.0], [1.0, 3.6, 0.6, 40.0]]
const SHIELD_OFF := 22.0      # degrees his back is turned past square to it, from the camera's side
const SHIELD_CURL := {"Spine": Vector3(24, 0, 0), "Spine1": Vector3(16, 0, 0), "Spine2": Vector3(10, 0, 0),
	"Neck": Vector3(12, 0, 0), "Head": Vector3(8, 0, 0)}
const SHIELD_LEAN := 1.0      # how far he curls over the child (of SHIELD_CURL)
const SHIELD_STUMBLE := 0.32  # m the blow drives him on
const SHIELD_HOLD := 1.05     # s on him, bowed, after it lands
const SHIELD_UP := 1.3        # s to straighten (and step back to his place)
const SHIELD_SHAKE := 15.0
const SHIELD_GLOW := 1.4      # the child's mark under him as he curls (MarkGlow's energy)
## (where the blows at him land, from where he stands: a little past his
## middle, so a leap at him that stops short of its mark, as every leap
## does, stops at his back)
const SHIELD_LIFE_AT := Vector3(0.0, 1.15, 0.0)
## (the Warg gathering itself: [back from his head, out to the child's side,
## up, the lens])
## (7 December, the critic's 21: from 1.8 back and 0.85 out, the child was
## behind his back until the shot's push had carried the lens past his
## shoulder. Nearer and further out now, pushing in less, SHIELD_GATHER_PUSH:
## the bundle in the picture from its first frame)
const SHIELD_GATHER := [[1.3, 1.2, 0.1, 42.0], [1.7, 1.45, 0.25, 40.0]]
const SHIELD_GATHER_PUSH := 0.025
## (the tests) he took it, his back to it; it was filmed from its side; how
## many blows came at him, and how many were filmed as they landed
var shield_taken := false
var shield_filmed := false
var _shielding := false
var _life_strikes := 0
var _life_hits := 0
var _shield_away := Vector3.BACK
var _curl: Stoop


## The Warg gathers itself to go for the child: over his shoulder on the
## child's side, the bundle in his arm, the Warg across the Circle; he draws
## the child in and his eyes go to it.
func _shield_gather(t: DuelTotem) -> void:
	var f := _dir_f
	shield_gathered = true
	# (the stills: from close at his shoulder the bundle filled the edge of the
	# picture, cut in half. Further back now, the bundle and his arm low in the
	# near corner, the Warg in the middle of it, SHIELD_GATHER)
	var head := _bram_head()
	var fwd := Vector3.FORWARD
	if _bram is PaperDoll:
		fwd = (_bram as PaperDoll).facing()
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length() > 0.01 else Vector3.FORWARD
	var lft := Vector3.UP.cross(fwd).normalized()
	var child := head + fwd * 0.3 + Vector3(0, -0.45, 0)
	if is_instance_valid(_baby) and _baby.global_position.distance_to(head) < 1.0:
		child = _baby.global_position
	var side := lft if (child - head).dot(lft) >= 0.0 else -lft
	var cands: Array = []
	for sg: Array in SHIELD_GATHER:
		var at: Vector3 = head - fwd * float(sg[0]) + side * float(sg[1]) + Vector3(0, float(sg[2]), 0)
		cands.append([at, _body(t).lerp(child, 0.12) + Vector3(0, 0.15, 0), float(sg[3])])
	var c := _pick(cands + _charge_shots(_body(t), _body(t)))
	if not c.is_empty():
		strike_shots += 1
		_take(c, 0.0, DuelScreen.FILM_GATHER + 0.5)
		_hunter_clear(c[0], _body(t))
		var p: Vector3 = (c[0] as Vector3).lerp(c[1] as Vector3, SHIELD_GATHER_PUSH)
		_home_on([p, c[1], float(c[2])])
		f.cam_shot(p, c[1], DuelScreen.FILM_GATHER + 0.3, float(c[2]))
	# (7 December, the critic's 21: the bundle came round into the picture
	# over the shot's first fifth of a second, so its first frames were the
	# Warg and his back, no child. Clutched on the cut now: the move hides in it)
	_clutch(c.is_empty() == false)
	if _bram is Figure3D:
		(_bram as Figure3D).eyes_on(_body(t) + Vector3(0, 0.4, 0))


## It springs: the cut to its side of him, his back to it.
func _shield_strike(att: DuelTotem, to3: Vector3, melee: bool) -> void:
	var f := _dir_f
	shield_taken = true
	charge_on_him = true
	_shielding = true
	_free_at = _t + 60.0   # (nothing else cut to till he's turned round again)
	var from := _body(att)
	var away := Vector3(BRAM_AT.x - from.x, 0.0, BRAM_AT.z - from.z)
	away = away.normalized() if away.length() > 0.01 else Vector3.BACK
	_shield_away = away
	var fig: Figure3D = _bram as Figure3D if _bram is Figure3D else null
	var seen := shield_turns_seen and fig != null
	if fig != null:
		fig.eyes_on(null)
		# (the critic's review of 7 December, 17: curled over with the child
		# left where it was in front of his chest, the child went into him and
		# out of sight, and his hand, reaching to its place over the bundle,
		# was clamped on the back of his own head. The child goes down with
		# his chest now, as on his knee (_carry_child), his hand over it there;
		# and the child's mark lights his coat from under him, as on the rim)
		_carry_child(fig)
		_mark_glow_to(SHIELD_GLOW, SHIELD_TURN_SECS if seen else 0.25)
		_curl = _bend(fig, "ShieldCurl", SHIELD_CURL)
		if _curl != null:
			# (8 December: he bows over the child as he comes round, not at once)
			var ct := create_tween()
			if seen:
				ct.tween_interval(SHIELD_TURN_SECS * 0.2)
				ct.tween_property(_curl, "amount", SHIELD_LEAN, SHIELD_TURN_SECS * 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			else:
				ct.tween_property(_curl, "amount", SHIELD_LEAN, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_shield_arm(fig, SHIELD_TURN_SECS * 0.7 if seen else 0.12)
	_clutch()
	var chest := BRAM_AT + Vector3(0, 1.2, 0)
	var lft := Vector3.UP.cross(away).normalized()
	# (out at his side, each side in turn, his back turned a little from it)
	var c: Array = []
	var yaw_was := fig._yaw if fig != null else 0.0
	var want_was := fig._want_yaw if fig != null else 0.0
	var to_face := away.rotated(Vector3.UP, deg_to_rad(SHIELD_OFF))
	for sc: Array in SHIELD_CAMS:
		for side: float in [1.0, -1.0]:
			if not c.is_empty():
				break
			var turned := away.rotated(Vector3.UP, deg_to_rad(SHIELD_OFF))
			if turned.dot(lft * side) > 0.0:
				turned = away.rotated(Vector3.UP, -deg_to_rad(SHIELD_OFF))
			# (the shot is picked for how he'll stand once he's turned)
			if fig != null:
				fig.snap_face(turned)
			var at: Vector3 = chest - away * float(sc[0]) + lft * side * float(sc[1]) + Vector3(0, float(sc[2]), 0)
			c = _pick([[at, chest + Vector3(0, -0.2, 0) - away * 0.7, float(sc[3])]])
			if not c.is_empty():
				to_face = turned
	if fig != null and not seen:
		fig.snap_face(to_face)
	var lead := 0.0
	if seen:
		# (8 December) as he stood, then: the turn is made in the picture. It
		# begins over his shoulder, in the shot the Warg gathered in, and the
		# cut to his side comes SHIELD_TURN_LEAD into it, on the move: by
		# then he's far enough round that it's the back of his head the side
		# shot opens on, his face never towards it (he goes round the far
		# way from that camera, the child's side of him leading, so the child
		# is taken from the Warg first)
		fig._yaw = yaw_was
		fig._want_yaw = want_was
		fig._pivot.rotation.y = yaw_was
		var y1 := yaw_was + wrapf(atan2(to_face.x, to_face.z) - yaw_was, -PI, PI)
		shield_turn_deg = absf(rad_to_deg(y1 - yaw_was))
		_turn_bram(to_face, SHIELD_TURN_SECS)
		# a pace from it as he turns, and the snow his boots throw
		var st := create_tween()
		st.tween_property(_bram, "position", BRAM_AT + away * SHIELD_TURN_STEP, SHIELD_TURN_SECS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		get_tree().create_timer(SHIELD_TURN_SECS * 0.35, false).timeout.connect(func() -> void:
			if _dir_f == f and is_instance_valid(f) and not _skipping:
				f.burst(BRAM_AT + Vector3(0, 0.08, 0), Color(0.9, 0.93, 1.0), int(22 * DuelField3D.fx_scale()), 1.9, 0.45, 0.05, 0.6)
				_snd("step_snow", 1.1, 2.0))
		lead = SHIELD_TURN_LEAD
		await get_tree().create_timer(lead, false).timeout
		if _skipping or _dir_f != f:
			return
		shield_turn_at_cut = absf(rad_to_deg(fig._yaw - yaw_was))
	if not c.is_empty():
		shield_filmed = true
		strikes_seen += 1
		_take(c, 0.0, 60.0)
		var p: Vector3 = (c[0] as Vector3).lerp(c[1] as Vector3, 0.1)
		_home_on([p, c[1], float(c[2]) - 2.0])
		f.cam_shot(p, c[1], DuelScreen.FILM_LUNGE / CROSS_SLOW, float(c[2]) - 2.0)
	# (its gathering on its haunches at the clock's own pace; the leap slowed)
	if melee:
		await get_tree().create_timer(maxf(0.02, DuelScreen.FILM_LUNGE * (1.0 - DuelField3D.LUNGE_FLIGHT) * 0.9 - lead), false).timeout
		if _skipping or _dir_f != f:
			return
		_slow(CROSS_SLOW, CROSS_HOLD, CROSS_RAMP)
		await get_tree().create_timer(DuelScreen.FILM_LUNGE * DuelField3D.LUNGE_FLIGHT * 1.1, false).timeout
	else:
		await get_tree().create_timer(maxf(0.02, 0.32 * DuelScreen.FILM_FLIGHT_K - lead), false).timeout
	if _skipping or _dir_f != f:
		return
	_shield_lands()


## (8 December, Gary, of the build of that day: "when bram is attacked now you
## seem him with his back to the creature but you never see him turn around
## to shield the baby then turn back so looks like a mistake".) Both turns
## were the cuts' own until now: facing it in one shot, his back to it in the
## next, facing it again in the one after. They're made in the picture now.
## From it: begun over his shoulder as it springs, the cut to his side on the
## move (_shield_strike), a pace taken from it and the snow thrown from his
## boots, bowing over the child as he comes round, done before it reaches
## him. Back to it: after the blow's hold he comes round the way he went, the
## child kept on the far side of him from the pack, slower (he's hurt),
## straightening as he comes; the cut behind him comes SHIELD_ROUND_CUT of
## the way through, on the move again, and he finishes it there, facing them
## (_shield_back). The side of his face is seen for a moment in each (Gary,
## 15 November: "we can see the side of the face it will be clear who he is
## anyway"); never the front of it. `shield_turns_seen` false: turned at the
## cuts, as on the 7th (the tests' before).
static var shield_turns_seen := true
## (the strips of 8 December, thirty frames a second: at 0.46 s with the cut
## 0.13 in, the side shot opened on him square side on, 29 degrees round, and
## he was round in a quarter of a second of it. A little longer now. (The
## cut later still, 0.17 in, and the shot over his shoulder, close on him,
## had his face coming round to it: 0.14, about 25 degrees.)
## Coming back, the cut behind him came 59 degrees round, with him side on
## to it and his cheek lit; at 0.62 of the way, 105 degrees, most of the
## turn is seen from his side, his back to that camera throughout, and the
## shot behind him opens on the back of his shoulder.)
const SHIELD_TURN_SECS := 0.54   # his turn from it, round over the child (s)
const SHIELD_TURN_LEAD := 0.14   # how much of that is seen over his shoulder before the cut to his side
const SHIELD_TURN_STEP := 0.12   # m he steps from it as he turns
const SHIELD_ROUND := 1.05       # his turn back to them (s)
const SHIELD_ROUND_CUT := 0.62   # how far through it (of its time) the cut behind him comes
## (the tests) how far he had to turn from it, how far round he was at the
## cut to his side; and the same of the turn back at the cut behind him
var shield_turn_deg := 0.0
var shield_turn_at_cut := -1.0
var shield_round_deg := 0.0
var shield_round_at_cut := -1.0

## Turns him to face along `to` over `secs`, the short way round, eased in
## and out (a figure's own turn is quicker than a hurt man's and can't be
## timed to a cut).
func _turn_bram(to: Vector3, secs: float) -> Tween:
	if not (_bram is Figure3D):
		if _bram is PaperDoll:
			(_bram as PaperDoll).face(to, null)
		return null
	var fig := _bram as Figure3D
	to.y = 0.0
	if to.length() < 0.01:
		return null
	var y0 := fig._yaw
	var y1 := y0 + wrapf(atan2(to.x, to.z) - y0, -PI, PI)
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void:
		if is_instance_valid(fig):
			fig._yaw = lerpf(y0, y1, k)
			fig._want_yaw = fig._yaw, 0.0, 1.0, maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return tw


## On his back.
func _shield_lands() -> void:
	var f := _dir_f
	if f == null or not is_instance_valid(f) or not is_instance_valid(_bram):
		_shielding = false
		return
	var away := _shield_away
	var pace := SHIELD_TURN_STEP if shield_turns_seen and _bram is Figure3D else 0.0
	var back := BRAM_AT + away * pace + Vector3(0, 1.25, 0) - away * 0.22
	f.cam_shake(SHIELD_SHAKE)
	f.impact_punch(back, 0.35)
	_wash(Color(0.75, 0.82, 1.0), 0.24, 0.5)
	f.burst(back, Color(0.9, 0.93, 1.0), int(30 * DuelField3D.fx_scale()), 5.0, 0.7, 0.1, 0.9)
	f.burst(BRAM_AT + Vector3(0, 0.12, 0), Color(0.9, 0.93, 1.0), int(22 * DuelField3D.fx_scale()), 3.0, 0.6, 0.09, 0.8)
	Haptics.kind(Haptics.BLOW)
	_slow_now(0.08, 0.1, 0.16)
	# driven a step on, away from it
	var to := BRAM_AT + away * (SHIELD_STUMBLE + pace)
	to.y = BRAM_AT.y
	create_tween().tween_property(_bram, "position", to, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_snd("step_snow", 0.8, 3.0)
	if _cry != null:
		_cry.volume_db = -9.0
		_cry.pitch_scale = 1.0
		_cry.play()
	# (the hunter a pace nearer, as when one of his fell)
	if is_instance_valid(_hunter):
		_hunter_at += Vector3(0, 0, HUNTER_STEP)
		_hunter.walk_to(_hunter_at, 1.3)
	_sky_flare(0.8, 1)
	_blow_at = _t
	if (not_yet_bowed or not_yet_at_page) and shield_turns_seen and _bram is Figure3D:
		# (8 December, evening: said from under the blow, his back to them)
		# (8 December, night: said on his knee now, _decide; here only the
		# breath he takes bowed over the child before he comes round)
		await _wait(NOT_YET_AFTER)
		if _skipping or _dir_f != f:
			_shielding = false
			return
		var secs := 0.0
		if not not_yet_at_page:
			secs = _beat_secs("first_loss")
			_not_yet_line(secs)
		# (his first "Not yet.", still bowed over the child; round to them
		# through the take's own pause)
		var first := SHIELD_BREATH if not_yet_at_page else (secs * NOT_YET_FIRST if secs > 0.0 else NOT_YET_FIRST_READ)
		# (the picture easing in on him under it, and his back lifting with
		# the breath he says it on: nothing in that shot moved)
		var p: Vector3 = f.cam_pos.lerp(f.cam_look, NOT_YET_CREEP)
		_home_on([p, f.cam_look, f.cam_fov])
		f.cam_shot(p, f.cam_look, first + SHIELD_ROUND * SHIELD_ROUND_CUT, f.cam_fov)
		if _curl != null and is_instance_valid(_curl):
			var ht := create_tween()
			ht.tween_property(_curl, "amount", SHIELD_LEAN - NOT_YET_HEAVE, first * 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			ht.tween_property(_curl, "amount", SHIELD_LEAN + NOT_YET_HEAVE * 0.4, first * 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			ht.tween_property(_curl, "amount", SHIELD_LEAN, first * 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await _wait(first)
		if _skipping or _dir_f != f:
			_shielding = false
			return
		_shield_back()
		return
	await _wait(SHIELD_HOLD)
	if _skipping or _dir_f != f:
		_shielding = false
		return
	_shield_back()


## (8 December, evening, Gary's yes to the critic's 1: "Begin 'Not yet. Not
## yet.' while he's still bowed over the child, so it runs through the bow
## and the turn back, and 'Get back from him.' comes the moment he's round".)
## Since that morning the line waited until he had turned round to the pack
## and was up, and then held one picture of his back for 4.6 s, a third of
## the duel's opening, with nothing in it moving. Now: the blow; NOT_YET_AFTER
## on, his back still to them and bowed over the child, the first "Not yet.";
## he comes round to them through the pause in his take (its first word is
## over NOT_YET_FIRST of the way through it: 1.5 s of 3.56), the cut behind
## him part way round as before; the second, quieter one as he finishes
## straightening, facing them; and the moment it's said, the cut over his
## shoulder and "Get back from him." (_shield_warn). Both lines, in the same
## order, from the same takes. `not_yet_bowed` false: as that morning (the
## tests' before).
static var not_yet_bowed := true
## (8 December, night, Gary: "put the lone not yet not yet just before put it
## in my name as it makes no sense where it is at the moment".) At the blow
## it was said to no one: the Warg had struck, nothing had been lost yet, and
## "Get back from him." came straight after it. It's said on his knee now
## (_decide), after Morrowen's price and the hooded figure's "The child is
## owed.": the child isn't going, not yet; and then what he'll pay so he
## doesn't, "Write it in my name, then.". At the blow, bowed over the child,
## his back lifts with one breath (SHIELD_BREATH, after NOT_YET_AFTER), he
## comes round to them as before, the Warg starts for the child again as he
## straightens, and the moment he's round (NOT_YET_SETTLE) the cut over his
## shoulder and "Get back from him." (_shield_warn). `not_yet_at_page`
## false: said at the blow, as that evening (the tests' before).
static var not_yet_at_page := true
const SHIELD_BREATH := 1.0        # s bowed over the child, his back lifting with a breath, before he comes round
const NOT_YET_PAGE_GAP := 0.6     # s on him between it and "Write it in my name, then."
var not_yet_page_at := -1.0       # (tests) when it was begun on his knee (the memory's clock)
var not_yet_after_claim := false  # (tests) begun after the hooded figure's line
const NOT_YET_AFTER := 0.6        # s after the blow lands
const NOT_YET_FIRST := 0.42       # how far through his take its first "Not yet." ends
const NOT_YET_FIRST_READ := 0.8   # the same with no recording (s)
const NOT_YET_SETTLE := 0.45      # at the least, round and this long facing them before the next cut (s)
const NOT_YET_CREEP := 0.05       # how far the shot from his side eases in on him under its first word
const NOT_YET_HEAVE := 0.1        # how far his back lifts with the breath (of SHIELD_CURL)
var _blow_at := 0.0
var _not_yet_on := false
var _not_yet_end := 0.0
var not_yet_at := -1.0            # (tests) how long after the blow the line began (s)
var not_yet_back_deg := -1.0      # (tests) how far he was turned from the pack as it began (degrees)
var not_yet_round_deg := -1.0     # (tests) and as it ended

func _not_yet_line(secs: float) -> void:
	_not_yet_on = true
	not_yet_at = _t - _blow_at
	not_yet_back_deg = _bram_off_pack()
	var speed := maxf(0.4, float(Game.settings.get("text_speed", 1.0)))
	# (when its voice is done: the subtitle's own breath after it, VoiceLines.TAIL,
	# isn't waited for)
	_not_yet_end = _t + (secs if secs > 0.0 else (1.2 + String(BEAT_LINES.first_loss.say).length() * 0.045) / speed)
	await _beat_line("first_loss")   # ("Not yet. Not yet.")
	_not_yet_on = false


## How far Bram is turned from facing the pack (degrees; 0 facing them).
func _bram_off_pack() -> float:
	if not (_bram is Figure3D):
		return 0.0
	return absf(rad_to_deg(wrapf((_bram as Figure3D)._yaw - atan2(Vector3.FORWARD.x, Vector3.FORWARD.z), -PI, PI)))


## How long a duel line's recording is (s; 0 with none).
func _beat_secs(key: String) -> float:
	var line: Dictionary = BEAT_LINES.get(key, {})
	if line.is_empty():
		return 0.0
	var vo := String(line.get("vo", ""))
	var stem := vo if vo != "" else VoiceLines.line_id(String(line.say))
	if VoiceLines.stub.has(stem):
		return float(VoiceLines.stub[stem])
	var path := VoiceLines.file_for(String(line.who), String(line.say), vo)
	if path == "":
		return 0.0
	var st = load(path)
	return float((st as AudioStream).get_length()) if st is AudioStream else 0.0


## Behind him again, faced round, still bowed; straightening, and back to his
## place, as he says it.
func _shield_back() -> void:
	var f := _dir_f
	var seen := shield_turns_seen and _bram is Figure3D
	if _bram is Figure3D:
		var fig := _bram as Figure3D
		if seen:
			# (8 December) round to them again in the picture: begun in the
			# shot from his side, the way he went
			var y0 := fig._yaw
			shield_round_deg = absf(rad_to_deg(wrapf(atan2(Vector3.FORWARD.x, Vector3.FORWARD.z) - y0, -PI, PI)))
			_turn_bram(Vector3.FORWARD, SHIELD_ROUND)
			_snd("step_snow", 0.9, 0.0)
		else:
			fig.snap_face(Vector3.FORWARD)
		if _curl != null and is_instance_valid(_curl):
			var lt := create_tween()
			lt.tween_property(_curl, "amount", 0.55, SHIELD_ROUND * SHIELD_ROUND_CUT if seen else 0.25)
			lt.tween_property(_curl, "amount", 0.0, SHIELD_UP).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		if fig._reach_target("right") == _shield_mark:
			fig._reach("right", null, 0.7)
			fig.palm("right", Vector3.ZERO, 0.7)
			fig.elbow("right", Vector3.INF, 0.7)
	create_tween().tween_property(_bram, "position", BRAM_AT, SHIELD_UP).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_mark_glow_to(0.15, 1.2)
	if seen:
		var fig2 := _bram as Figure3D
		var y_from := fig2._yaw
		await _wait(SHIELD_ROUND * SHIELD_ROUND_CUT)
		if _skipping or _dir_f != f or not is_instance_valid(fig2):
			_shielding = false
			return
		shield_round_at_cut = absf(rad_to_deg(fig2._yaw - y_from))
	# (the critic's 19: lower and a step wider than the turn's own shot, his
	# back and shoulders in the foot of the picture rising against the pack)
	# (8 December: picked for how he'll stand when he's round; he's side on
	# to it at the cut, the child on its side of him, and finishes the turn in it)
	var c: Array = []
	if seen:
		var fig3 := _bram as Figure3D
		var y_now := fig3._yaw
		fig3._yaw = atan2(Vector3.FORWARD.x, Vector3.FORWARD.z)
		c = _pick([_over_bram(_hunter_at + Vector3(0, 0.9, 0), 42.0, 3.6, 1.4, 0.55), _over_bram(_hunter_at + Vector3(0, 1.2, 0), 40.0, 3.0, 1.2, 0.8), SHOTS[0]])
		fig3._yaw = y_now
	else:
		c = _pick([_over_bram(_hunter_at + Vector3(0, 0.9, 0), 42.0, 3.6, 1.4, 0.55), _over_bram(_hunter_at + Vector3(0, 1.2, 0), 40.0, 3.0, 1.2, 0.8), SHOTS[0]])
	if not c.is_empty():
		_take(c, 0.0, 60.0, not seen)
		if seen:
			# (its creep in once he's round: side on, it would be his face it crept in on)
			_creep(c, SHIELD_ROUND * (1.0 - SHIELD_ROUND_CUT) + 0.05)
	_shielding = false
	_hush_child(2.6)
	# (the critic's 18: the shot held on him until "Not yet. Not yet." has been
	# said, however long the take; then the turn's own shots may come)
	var line_up := _not_yet_on or (not_yet_bowed and not_yet_at >= 0.0)
	if line_up or not_yet_at_page:
		# (8 December, evening: it was begun under the blow, _shield_lands;
		# its second "Not yet." is said in this shot as he straightens, and
		# the cut over his shoulder is the moment it's over. The Warg starts
		# for the child again under that second one: _warg_comes)
		# (8 December, night: said on his knee now, _decide. The cut over his
		# shoulder the moment he's round, the Warg coming as he straightens)
		var round_by := _t + (SHIELD_ROUND * (1.0 - SHIELD_ROUND_CUT) + NOT_YET_SETTLE if seen else 0.3)
		var cut_at := maxf(_not_yet_end, round_by) if line_up else round_by
		var came := false
		while _t < cut_at and not _skipping and _dir_f == f:
			if not came and charge_after_blow and cut_at - _t <= WARG_COMES_LEAD:
				came = true
				if tap_says_it:
					# (22 December: and gathers itself when it's there, _shield_coil)
					_warg_comes(_the_warg(), maxf(COIL_SECS, cut_at - _t + 0.5), true)
				else:
					_warg_comes(_the_warg(), maxf(0.0, cut_at - _t) + WARN_BEAT + WARG_STOPS)
			await get_tree().process_frame
		not_yet_round_deg = _bram_off_pack()
		# (its words off the screen on the cut: the breath they'd stay up
		# for would lie over the Warg)
		if line_up and _ov != null and is_instance_valid(_ov) and not _skipping:
			_ov.end_over()
	else:
		# (8 December: said as he finishes coming round to them)
		await _beat_line("first_loss", SHIELD_ROUND * (1.0 - SHIELD_ROUND_CUT) * 0.75 if seen else 0.3)   # ("Not yet. Not yet.")
	if _skipping or _dir_f != f:
		return
	if charge_after_blow:
		if tap_says_it:
			# (22 December: nothing said here now. The Warg comes for the
			# child again and gathers itself to spring, and the game asks for
			# the player's Totem at once: _shield_coil, _tap_rescue)
			_shield_coil()
		else:
			await _shield_warn()
		if _skipping or _dir_f != f:
			return
	_free_at = _t + 0.35
	if charge_after_blow and tap_says_it and coil_hold and _coiled and _coil_due > 0.0:
		# (the critic's 12: this shot held until it has gathered, lit its
		# ember and growled, and a moment on it; then up to the cards)
		_free_at = maxf(_free_at, _coil_due + COIL_SEEN)
	_cut_at = _t


## (22 December, Gary: "Get back form him doesn't seem to flow how can we make
## that part better", and his "1 and 3" to the ways put to him.) As it was
## since 8 December: the blow on his back; he comes round; the cut over his
## shoulder, the Warg coming for the child again; "Get back from him."; and
## on his word it stopped. Then a hold, the cut to the wide, his hand up, the
## cards, the bracket: by the scene's own clock three and a half seconds at
## the least between the end of his line and the first moment a tap could
## land, and the danger his line was about had ended when he spoke. The
## stills (white_sky_test, only=shield) showed the same thing from outside:
## he told it to get back after it had.
## Now the player's tap is what answers it (as built that evening; the
## night's changes, the critic's 12 to 14 and 16, are set out under the
## settings below):
##   as he finishes coming round, the Warg leaves its ring at a stalk,
##     reaches its mark WARG_COMES out and sinks into its gather, the crouch
##     it sprang from the first time; its ember lit, a growl; the child's
##     mark lit on the bundle. Nothing is said. The shot behind him is held
##     for that, then the picture goes up and his hand comes up with the two
##     cards and the bracket: 5.3 s after the blow, where it was 6.4
##     (_shield_coil, _warg_comes);
##   while the player chooses it holds its gather, its ember lit, and growls
##     again every COIL_GROWL seconds, rocking forward and back with each. It
##     never comes nearer: nothing can be lost (_coil_growl, from _ask_move's
##     wait);
##   on the tap: the cut over his shoulder on the child's side, the shot his
##     line had, easing towards the place his Totem will be called into. It
##     springs, slowed. His word, RESCUE_WORD after the cut: "Get back."
##     (_tap_rescue);
##   as his word ends the Totem is called: in the same shot, its light comes
##     up at its place (RESCUE_PILLAR after the call), crosses the snow to
##     the Warg (RESCUE_CROSS), and the Warg breaks against it and is driven
##     back onto its ring in RESCUE_BACK, ploughing a furrow. The shot is
##     held until it's back and RESCUE_SEEN more before the cut (_beat_call);
##   then the low shot up the Totem and, on the cut, "Hour. Buy me some
##     time." (or the Serpent's), to something standing in the picture, the
##     face in the glass coming at "Buy" (HOUR_FACE_AT).
## (The Totem is called into its old place, on his left. In the middle place,
## straight in the Warg's way, it spoiled the Last Page: WhiteSkyDuel.
## PLAY_CALL_SLOT.)
## The order Gary set on 8 December holds: he takes the blow, he says it, and
## he calls. `tap_says_it` false: as it was (the tests' before).
static var tap_says_it := true
const COIL_SECS := 1.3                    # s from leaving its ring to its mark (1.5 until the critic's 12)
const COIL_SINK := 0.35                   # s sinking into its gather there (0.45)
const COIL_LOW := Vector2(1.14, 0.76)     # gathered: broader and lower than its stalk (Slot.lunge_pose)
const COIL_GROWL := [2.2, 3.0]            # s between its growls while the player chooses
## (22 December, night, Gary's "all apart from 15" to the critic's 12 to 16
## on the new beat: reviews/2026-12-22b.md.)
## 12, "see it gather, then go up": the shot behind him is held until the
## Warg has stopped at its mark, sunk, lit its ember and growled, and COIL_SEEN
## more; then the picture goes up to the cards, which come up
## COIL_SETTLE_LESS sooner into that move (the picture is behind him
## already). The first tap a quarter of a second later than it was; the
## player goes up to the cards knowing it's coiled. `coil_hold` false: the
## picture goes up 0.35 s after he's round, as it did (the tests' before).
## 13, "keep it alive in the high shot", from where it was a small still
## thing with a flash every few seconds: its ember stays lit, low and
## flickering, a light on the snow in front of it towards him, flaring on
## each growl (_ember_on); on each growl it rocks COIL_ROCK forward and back
## over COIL_ROCK_SECS, never nearer when it's done; a soft buzz with each
## growl, COIL_BUZZ, which is the whole beat for a phone with its sound off;
## and after its third the growls come every COIL_GROWL_LATER, lower: not a
## metronome for a player who takes his time. `coil_alive` false: the flash
## and the shiver, as it was.
static var coil_hold := true
static var coil_alive := true
static var keep_early_tap := true   # (the critic's 16: _ask_move)
## (13 d, the part that wants a sound of Gary's: "a long low growl, four to
## six seconds, that can loop under the whole wait, so the threat is
## continuous and each growl is a swell on it". If assets/sfx has one under
## this name it's played from the moment the Warg has gathered, begun again
## each time it ends, and faded out on the tap; without it, nothing. On the
## Still to Make list.)
static var coil_bed_sound := "warg_growl_low"
const COIL_BED_DB := -9.0
var _coil_bed: AudioStreamPlayer
var _coil_bed_next := 0.0
var coil_bed_plays := 0   # (tests) how many times it was begun
var coil_bed_tries := 0   # (tests) ...and asked for: with no sound card (the tests) a player never finishes, and there are eight

func _coil_bed_tick() -> void:
	if not coil_alive or not _coiled or _skipping or coil_bed_sound == "" or not Sfx.has_file(coil_bed_sound):
		return
	if _coil_bed != null and is_instance_valid(_coil_bed) and _coil_bed.playing:
		return
	var sx: Sfx = _screen.sfx if is_instance_valid(_screen) and is_instance_valid(_screen.sfx) else Sfx.shared()
	if _t < _coil_bed_next:
		return
	_coil_bed = sx._play(coil_bed_sound, 1.0, COIL_BED_DB)
	coil_bed_tries += 1
	if _coil_bed != null:
		coil_bed_plays += 1
	else:
		_coil_bed_next = _t + 0.5   # (every one of the screen's players busy: again in a moment)


func _coil_bed_off(secs := 0.25) -> void:
	var pl := _coil_bed
	_coil_bed = null
	if pl == null or not is_instance_valid(pl) or not pl.playing:
		return
	var tw := pl.create_tween()
	tw.tween_property(pl, "volume_db", -60.0, secs)
	tw.tween_callback(pl.stop)

const COIL_SEEN := 0.25                   # s the shot behind him stays on it once it's gathered and lit
const COIL_SETTLE_LESS := 0.45            # s off MOVE_SETTLE at this ask
const COIL_GROWL_LATER := [4.0, 6.0]      # s between its growls after its third
const COIL_GROWLS_QUICK := 3
const COIL_ROCK := 0.18                   # m forward and back on a growl
const COIL_ROCK_SECS := 0.5
const COIL_BUZZ := [60, 0.33]             # ms, strength: soft, longer than a tap
const EMBER_COL := Color(1.0, 0.42, 0.14)
const EMBER_LIGHT := [1.3, 3.0, 3.6]      # its light on the snow: steady, at a flare, its reach (m)
const EMBER_GLOW := [0.7, 1.5, 1.1]       # the glow at its jaws: steady, at a flare, its size (m)
const RESCUE_WORD := 0.1                  # s after the cut that his word begins
const SPRING_TO := 3.3                    # m off its place its spring would carry it: short of the place across from it (4.6)
const RESCUE_SPRING := 2.0                # s it would take to get there (slowed: it's cut off long before)
const SPRING_HIGH := Vector2(0.94, 1.1)   # in the air: longer and higher (Slot.lunge_pose)
const RESCUE_BACK := 0.5                  # s to be driven back onto its ring as the Totem lands
const RESCUE_PILLAR := 0.3                # s after the call that its light comes up (DuelScreen.fx_call's pause)
## 14, "the save, in the same shot, with the Totem on his left": the first
## light is the Totem's own, at its place; RESCUE_CROSS on, a blade of that
## light has crossed the snow from its place to a step in front of the Warg,
## in the Totem's colour (_rescue_blade); the Warg breaks against it (the
## flash and sparks in that colour, a heavy buzz, the game's own hurt cry: a
## hurt hound whines, the first whimper only, _warg_whine) and is driven back
## in RESCUE_BACK, ploughing: snow thrown up along its path and a furrow left
## in it from where it was struck to its ring, which stays (_plough). The
## shot is held RESCUE_SEEN on that: the Warg back on its ring, the furrow
## between it and him, the Totem's light standing. And while he says "Get
## back." the shot eases RESCUE_PAN to its left and opens RESCUE_LENS_OUT, so
## the Totem's place is well inside the picture when its light comes, with
## his shoulder where it was (_warn_shot's `bring`). His call of the Totem
## begins on the cut to the low shot up it (RESCUE_LINE_LATER; "Hour." was
## to be said over the held shot, written when "Buy me some time." was a
## line of its own: with the two one line since that night, the face in the
## glass comes HOUR_FACE_AT into it, and the low shot between must have its
## time). `save_staged` false: the cream flash and the yelp, 0.2 s held.
static var save_staged := true
const RESCUE_CROSS := 0.2                 # s for the Totem's light to cross to it
const RESCUE_SEEN := 0.5                  # s the shot over his shoulder is held on the Warg back on its ring before the cut to the Totem (0.2 before the critic's 14)
const RESCUE_LINE_LATER := 1.35           # s later his call of the Totem is said: a tenth of a second after the cut to the shot up it (0.6)
const BLADE_REACH := 1.4                  # the blade's sheets run this much past the Warg, fading (their far end is the texture's faint one)
const RESCUE_PAN := 3.5                   # degrees the shot eases towards the Totem's place while he says it
const RESCUE_LENS_OUT := 4.5              # degrees its lens opens by, where the line said before the cards closed 1.5 (WARN_LENS_IN). (4.0 until it closed RESCUE_LENS_IN through his word, 23 December: half a degree more keeps his head as far inside the picture's edge at the word's end as it was)
const BLADE_TALL := 0.7                   # the blade of light, on its edge (m)
const BLADE_WIDE := 1.0                   # ...and flat on the snow
const WHINE_FIRST := 0.47                 # s of hound_whine that is its first whimper
const FURROW_STEP := 0.2                  # m between the furrow's marks
## (23 December, Gary: "yes to all 5", the critic's 17 to 21 from its second
## look at this move, reviews/2026-12-22c.md.) Each behind a switch, false
## for the tests' before:
## `spring_steady` (17 a): its spring at one pace from its gather to the
## moment the Totem's light reaches it (SPRING_STRIKE after the tap), so it
## is SPRING_AT_STRIKE off its ring and still coming when it's hit. It was
## quickest at first and all but stopped by then: "the Warg has stopped
## coming before the light reaches it".
## `rescue_composed` (17 b): the shot over his shoulder is taken already
## turned towards the Totem's place and opened, and its lens closes
## RESCUE_LENS_IN through his word, where it eased round and open through
## it: the Totem's empty place is in the picture from the cut, and the Warg
## grows as it comes.
## `ember_rides` (17 c): its ember stays lit through its spring and flares
## as it leaves the snow; the Totem's light is what puts it out.
## `early_quick` (18): a tap kept from while the cards were coming up is
## played as the second card lands, not MOVE_SHOWN after; the tapped card
## lifts twice as far and the other dims; a second tap changes the choice.
## `ruts_as_snow` (19): the ruts about half as dark and towards the
## shadows' violet, each mark's breadth, length and turn its own, a pale rim
## of heaped snow along the outer side of each and a churned patch where it
## was struck.
## `rock_big` (20): on a growl its weight goes back COIL_ROCK_BACK and then
## forward COIL_ROCK_FWD, 40 cm in all where it was 18 forward and back; and
## the buzz comes with its gather and its first COIL_GROWLS_QUICK growls
## only (a phone left lying isn't buzzed every five seconds).
## `hour_turns_back` (21, the critic's 14 b): called against it, the Unspent
## Hour doesn't strike the Warg: it turns its last second back. The Warg's
## spring runs backwards along its own path to where it gathered and on
## back to its ring (_warg_turns_back), the falling snow in the whole
## picture rises for half a second (_snow_turns), a tick of glass in place
## of its whimper (_hour_tick), no ruts. The Weft Serpent keeps the blade.
static var spring_steady := true
static var rescue_composed := true
static var ember_rides := true
static var early_quick := true
static var ruts_as_snow := true
static var rock_big := true
static var hour_turns_back := true
const SPRING_STRIKE := 1.7                # s from the tap to the Totem's light reaching it (the Hour turns it 0.2 s sooner)
const SPRING_AT_STRIKE := 3.2             # m off its ring it has come by then
const RESCUE_LENS_IN := 1.5               # degrees the composed shot's lens closes through his word
const COIL_ROCK_BACK := 0.14              # m its weight goes back on a growl
const COIL_ROCK_FWD := 0.26               # ...and then forward
const COIL_ROCK_BIG_SECS := 0.9
const EARLY_LIFT := 0.14                  # of its height a card tapped early lifts (0.07 for one chosen by a key)
const EARLY_DIM := Color(0.55, 0.55, 0.62)   # the other card then
const TURN_SPRING := 0.45                 # s its spring takes run backwards to where it gathered
const TURN_RING := 0.35                   # ...and its coming-in, back onto its ring
const TURN_SEEN := 0.4                    # s held on it back on its ring (with the two above, as long as the blade's save)
const SNOW_TURN := 0.5                    # s the falling snow rises
const SNOW_FLIP := 0.25                   # s it takes to turn, each way
const HOUR_TICK_SOUND := "hour_tick"      # Gary's own, if it's ever in assets/sfx; ice_crack's first snap until then
var ember_at_strike := false   # (tests) its ember was still lit as the Totem's light reached it
var warn_composed := false     # (tests) the shot over his shoulder was taken already turned and opened
var warn_lens: Array = []      # (tests) its lens at the cut and at his word's end
var warn_place_at := -1.0      # (tests) where the Totem's place stood across the picture at the cut (0..1)
var coil_buzzes := 0           # (tests) how many of its growls came with a buzz
var coil_rock_least := 99.0    # (tests) the nearest its ring it rocked back to (m off it)
var rim_marks := 0             # (tests) the pale marks along the ruts
var turned_back := false       # (tests) the Hour turned its spring back
var turn_crouch := -1.0        # (tests) how far off its ring it was as it passed back through its gather
## (false: the low shot after the held one as every call's is, the tests' before)
static var hero_keeps_head := true
## That shot: [m behind the Totem, m out to its side, the lens's height at
## its start and its end (m), how far up the Totem it looks at its start and
## its end (of its height), the lens at its start and its end].
static var HEAD_SHOT: Array = [4.2, 2.6, 0.5, 0.9, 0.62, 0.6, 44.0, 42.0]
var hero_head_kept := false    # (tests) the low shot after the held one was the one that keeps the Totem's head
var hero_cand := -1            # (tests) which of the low shot's places was taken at the last call
var hero_why: Array = []       # (tests) for each tried: [his face seen from its start, from its end, its start in the way, its end]
var hero_h2 := 0.0             # (tests) the Totem's height as its model stands (m)
var ember_at_head := false     # (tests) its ember is carried on its head's bone
var ember_reach := -1.0        # (tests) how far ahead of its middle its ember last was (m, flat)
var snow_turned := 0           # (tests) how often the falling snow was turned back
var snow_flip := 0.0           # (tests) how long each turn of it took (s)
var snow_speed := 0.0          # (tests) the storm's speed then (its particles' speed_scale)
var tick_heard := false        # (tests) the Hour's tick was asked for
var early_taps := 0            # (tests) taps taken while the cards were coming up
var early_dimmed := 0          # (tests) cards dimmed for a card tapped early
const FURROW_APART := 0.36                # m each of its two ruts lies from the line it was driven back along: its paws' width, and clear of the hunter's shadow, which lies along that line
var _coiled := false
var _coil_next := 0.0
var coil_began := -1.0      # (tests) the scene's clock as the player's move was handed over (s)
var coiled_at := -1.0       # (tests) how far off its ring it stood, gathered (m)
var coil_growls := 0        # (tests) its growls while the player chose
var tap_rescued := false    # (tests) the tap was answered with the cut, its spring and his word
var charge_on_tap := false  # (tests) his word was said on the tap, not before the cards
var sprang_to := -1.0       # (tests) how far off its ring its spring had carried it as it was thrown back (m)
var _coil_due := 0.0        # the scene's clock when it will have gathered
var coil_ready_at := -1.0   # (tests) ...and when it had
var call_asked_at := -1.0   # (tests) when the picture began up to the cards
var coil_growl_at: Array = []   # (tests) the scene's clock at each growl while the player chose
var coil_rocks := 0         # (tests) its rocks forward and back
var coil_rock_most := 0.0   # (tests) the furthest off its ring one took it (m)
var ember_lit_at := -1.0    # (tests) when its ember was lit
var ember_flares := 0       # (tests)
var ember_at_tap := false   # (tests) still lit as the card was tapped
var early_tap_kept := false # (tests) a tap made while the cards were coming up was played
var blade_at := -1.0        # (tests) the scene's clock as the Totem's light set off for the Warg
var blade_len := 0.0        # (tests) how far it crossed (m)
var furrow_marks := 0       # (tests) the marks of the furrow it ploughed
var whine_heard := false    # (tests) its hurt cry as it broke against the light
var warn_pan_deg := 0.0     # (tests) how far the shot over his shoulder eased towards the Totem's place
var rescue_held := false    # the shot over his shoulder held through the throw, once
var rescue_call_at := -1.0  # (tests) the scene's clock as the Totem was called
var rescue_cut_at := -1.0   # (tests) and at the cut to the Totem, after the throw

func _shield_coil() -> void:
	var f := _dir_f
	if f == null or not is_instance_valid(f) or _skipping or _climax:
		return
	var warg := _the_warg()
	if warg == null:
		return
	# (it set off as he came round, _shield_back; here if it hadn't)
	_warg_comes(warg, COIL_SECS, true)
	if not _warg_out:
		return
	_coiled = true
	coil_began = _t
	# (its next as the cards have come up: _ask_move's wait)
	_coil_next = maxf(_t, _coil_due) + randf_range(float(COIL_GROWL[0]), float(COIL_GROWL[1]))
	if _bram is Figure3D:
		(_bram as Figure3D).eyes_on(_body(warg) + _warg_to + Vector3(0, 0.4, 0))
	# (low in its throat, on its way: under the growl it gives when it's
	# gathered, _warg_comes)
	_snd("cry_hound", _rng.randf_range(0.56, 0.62), -11.0 if coil_alive else -7.0)
	# (the child's mark on the bundle: what it's coming for)
	_mark_glow_to(WARN_GLOW, 0.6)


## Its ember, lit while it's gathered (the critic's 13 a): a glow at its jaws
## and a light on the snow in front of it towards him, low and flickering,
## flaring on each growl (_ember_flare). The glow is flash_sprite's own
## thing, kept; the light casts no shadow. Out at the tap (_ember_off).
var _ember: Sprite3D
var _ember_light: OmniLight3D
var _ember_tw: Tween
var _ember_boost := 0.0

func _ember_on(s) -> void:
	var f := _dir_f
	if f == null or not is_instance_valid(f) or s == null or not is_instance_valid(s) or _warg_to.length() < 0.01:
		return
	if _ember != null and is_instance_valid(_ember):
		return
	var sp := Sprite3D.new()
	sp.name = "WargEmber"
	sp.texture = DuelFX.glow_tex()
	sp.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sp.shaded = false
	sp.transparent = true
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	sp.pixel_size = float(EMBER_GLOW[2]) / 128.0
	sp.no_depth_test = true
	# (23 December: it comes up and goes out by its alpha, as the field's own
	# flash does. It came up from black and went out to black, and a sprite
	# is laid over the picture, not added to it: for those tenths of a second
	# it was a dark smudge on the Warg's face, seen in the strip of the
	# Serpent's save. The blade's head the same.)
	sp.modulate = Color(EMBER_COL.r, EMBER_COL.g, EMBER_COL.b, 0.0)
	f._fx_parent().add_child(sp)
	var l := OmniLight3D.new()
	l.name = "WargEmberLight"
	l.light_color = EMBER_COL
	l.light_energy = 0.0
	l.omni_range = float(EMBER_LIGHT[2])
	l.shadow_enabled = false
	l.light_specular = 0.2
	f._fx_parent().add_child(l)
	_ember = sp
	_ember_light = l
	_ember_boost = 0.0
	ember_lit_at = _t
	var dir := _warg_to.normalized()
	# (23 December: at its jaws. It was 0.55 m ahead of its middle, and on a
	# beast this long that's its chest: seen so from the high shot, the
	# critic's second look. The last of its head's bones, wherever its clip
	# has put it, and a little ahead of that; its middle and 1.3 m, if it
	# has no such bone.)
	var sk: Skeleton3D = null
	var hb := -1
	if s.model != null and is_instance_valid(s.model):
		for k: Skeleton3D in (s.model as Node).find_children("*", "Skeleton3D", true, false):
			for i in k.get_bone_count():
				if k.get_bone_name(i).to_lower().contains("head"):
					sk = k
					hb = i
	ember_at_head = sk != null
	var up := [0.0]   # (kindling: up from nothing over a third of a second)
	create_tween().tween_method(func(k: float) -> void: up[0] = k, 0.0, 1.0, 0.35)
	_ember_tw = create_tween().set_loops()
	_ember_tw.tween_method(func(k: float) -> void:
		if not is_instance_valid(sp) or not is_instance_valid(l) or not is_instance_valid(s):
			return
		var flick := 0.88 + 0.12 * sin(k * TAU) + 0.05 * sin(k * TAU * 3.0 + 1.3)
		var g: float = float(EMBER_GLOW[0]) * flick + (float(EMBER_GLOW[1]) - float(EMBER_GLOW[0])) * _ember_boost
		var at: Vector3 = s.global_position + s.lunge + dir * 1.3 + Vector3(0, 0.6, 0)
		if sk != null and is_instance_valid(sk) and hb >= 0:
			# (and 17 cm under it: on the bone itself it was on its brow from
			# over his shoulder, the critic's G28)
			at = sk.global_transform * sk.get_bone_global_pose(hb).origin + dir * 0.18 + Vector3(0, -0.17, 0)
		sp.position = at
		ember_reach = Vector2(at.x - s.global_position.x - s.lunge.x, at.z - s.global_position.z - s.lunge.z).length()
		sp.scale = Vector3.ONE * (0.85 + 0.45 * _ember_boost)
		sp.modulate = Color(EMBER_COL.r * g, EMBER_COL.g * g, EMBER_COL.b * g, clampf(float(up[0]), 0.0, 1.0))
		l.position = Vector3(at.x, s.global_position.y + 0.4, at.z) + dir * 0.5
		l.light_energy = (float(EMBER_LIGHT[0]) * flick + (float(EMBER_LIGHT[1]) - float(EMBER_LIGHT[0])) * _ember_boost) * float(up[0]), 0.0, 1.0, 0.62)


func _ember_flare() -> void:
	if _ember == null or not is_instance_valid(_ember):
		return
	ember_flares += 1
	var tw := create_tween()
	tw.tween_property(self, "_ember_boost", 1.0, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "_ember_boost", 0.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _ember_off(secs := 0.25) -> void:
	if _ember_tw != null and _ember_tw.is_valid():
		_ember_tw.kill()
	_ember_tw = null
	var sp := _ember
	var l := _ember_light
	_ember = null
	_ember_light = null
	if sp != null and is_instance_valid(sp):
		var tw := sp.create_tween()
		tw.tween_property(sp, "modulate:a", 0.0, secs)
		tw.tween_callback(sp.queue_free)
	if l != null and is_instance_valid(l):
		var tl := l.create_tween()
		tl.tween_property(l, "light_energy", 0.0, secs)
		tl.tween_callback(l.queue_free)


## Its fire kindling in its jaws as it growls, gathered: an ember's glow at
## its head, seen from the high shot the cards come up in (from there the
## crouch alone is a small thing).
func _coil_ember(s) -> void:
	var f := _dir_f
	if f == null or not is_instance_valid(f) or s == null or not is_instance_valid(s) or _warg_to.length() < 0.01:
		return
	var at: Vector3 = s.global_position + s.lunge + _warg_to.normalized() * 0.55 + Vector3(0, 0.55, 0)
	f.flash_sprite(at, Color(1.0, 0.42, 0.14), 1.3, 0.7)


## It growls again where it's gathered, and shivers with it.
func _coil_growl() -> void:
	# (after its third: further apart, and lower)
	var later := coil_alive and coil_growls >= COIL_GROWLS_QUICK
	var gap: Array = COIL_GROWL_LATER if coil_alive and coil_growls + 1 >= COIL_GROWLS_QUICK else COIL_GROWL
	_coil_next = _t + randf_range(float(gap[0]), float(gap[1]))
	var s = _warg_slot
	if not _coiled or not _warg_out or s == null or not is_instance_valid(s) or _warg_busy(s) or _skipping:
		return
	coil_growls += 1
	coil_growl_at.append(_t)
	_snd("cry_hound", _rng.randf_range(0.45, 0.5) if later else _rng.randf_range(0.52, 0.58), -10.0 if later else -8.0)
	if not coil_alive:
		_coil_ember(s)
		var tw0 := create_tween()
		tw0.tween_method(func(k: float) -> void:
			if is_instance_valid(s) and not _warg_busy(s) and _coiled:
				s.lunge_pose = COIL_LOW + Vector2(0.03, -0.04) * sin(k * PI), 0.0, 1.0, 0.5)
		return
	_ember_flare()
	# (the critic's 20: with its first growls only. A phone left lying isn't
	# to be buzzed every five seconds for as long as it lies there.)
	if not rock_big or coil_growls <= COIL_GROWLS_QUICK:
		Haptics.buzz(int(COIL_BUZZ[0]), float(COIL_BUZZ[1]))
		coil_buzzes += 1
	# (forward and back: a move that reads from the high shot. Never nearer
	# when it's done)
	coil_rocks += 1
	var dir := _warg_to.normalized()
	var tw := create_tween()
	if rock_big:
		# (the critic's 20: 18 cm forward and back was 12 px of the high
		# shot. Its weight back first, lower, then forward, longer: 40 cm.)
		tw.tween_method(func(k: float) -> void:
			if is_instance_valid(s) and not _warg_busy(s) and _coiled:
				var d := -COIL_ROCK_BACK * sin(PI * k / 0.32) if k < 0.32 else COIL_ROCK_FWD * sin(PI * (k - 0.32) / 0.68)
				s.lunge = _warg_to + dir * d
				s.lunge_pose = COIL_LOW + (Vector2(0.03, -0.04) * (-d / COIL_ROCK_BACK) if d < 0.0 else Vector2(0.05, -0.02) * (d / COIL_ROCK_FWD))
				coil_rock_most = maxf(coil_rock_most, _warg_off())
				coil_rock_least = minf(coil_rock_least, _warg_off()), 0.0, 1.0, COIL_ROCK_BIG_SECS)
		return
	tw.tween_method(func(k: float) -> void:
		if is_instance_valid(s) and not _warg_busy(s) and _coiled:
			var out := sin(k * PI)
			s.lunge = _warg_to + dir * (COIL_ROCK * out)
			s.lunge_pose = COIL_LOW + Vector2(0.04, -0.05) * out
			coil_rock_most = maxf(coil_rock_most, _warg_off()), 0.0, 1.0, COIL_ROCK_SECS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## The player's Totem is called: what answers the Warg (tap_says_it, above).
## Waited on by _ask_move before the move is made.
func _tap_rescue() -> void:
	var f := _dir_f
	var was_coiled := _coiled
	_coiled = false
	ember_at_tap = _ember != null and is_instance_valid(_ember)
	# (the critic's 17 c: lit through its spring; the Totem's light puts it
	# out, _beat_call. It went out here, on the tap.)
	var rides := ember_rides and save_staged
	if not rides:
		_ember_off(0.25)
	_coil_bed_off(0.25)
	if f == null or not is_instance_valid(f) or _skipping or _climax:
		_ember_off(0.1)
		return
	var warg := _the_warg()
	if warg == null or not _warg_out or not was_coiled:
		_ember_off(0.1)
		# (it's gone, somehow, or never came: said where he stands)
		await _beat_line("charge", 0.1)
		charge_said_after = beat_lines_said.has("charge")
		charge_on_tap = charge_said_after
		return
	tap_rescued = true
	warg_at_cut = _warg_off()
	# (it springs from where it gathered, not from the top of a rock forward)
	if _warg_slot != null and is_instance_valid(_warg_slot) and not _warg_busy(_warg_slot):
		_warg_slot.lunge = _warg_to
	# (the critic's 14: easing towards the place his Totem will be called
	# into, so its light is in the picture when it comes)
	var place := Vector3.INF
	if save_staged and f.slots.has(0) and WhiteSkyDuel.PLAY_CALL_SLOT < f.slots[0].size() and f.slots[0][WhiteSkyDuel.PLAY_CALL_SLOT] != null:
		place = (f.slots[0][WhiteSkyDuel.PLAY_CALL_SLOT] as Node3D).global_position + Vector3(0, 1.0, 0)
	_warn_shot(warg, RESCUE_WORD + 1.6, place)
	# (this shot is held through the Totem's call: the screen's lean at the
	# Totem isn't to fall on it, _beat_call)
	f.focus_held = rescue_pin
	# (and the Weft Serpent still answers its name: its cry is timed to the
	# gap after "Serpent," in his call, SERPENT_CRY_LATE, and his call is
	# said RESCUE_LINE_LATER later at this move, _move_line: so is the cry)
	if move_calls and is_instance_valid(_screen) and _screen.call_cry_late.has("weft_serpent"):
		_screen.call_cry_late["weft_serpent"] = SERPENT_CRY_LATE + RESCUE_LINE_LATER
		serpent_cry_kept = true
	_warg_springs()
	if rides:
		_ember_flare()
	# (its snarl as it leaves the snow)
	_snd("cry_hound", _rng.randf_range(0.8, 0.86), -3.0)
	_mark_glow_to(WARN_GLOW, 0.15)
	Haptics.kind(Haptics.BLOW)
	await _beat_line("charge", RESCUE_WORD)   # ("Get back.")
	charge_said_after = beat_lines_said.has("charge")
	charge_on_tap = charge_said_after
	warg_came = _warg_off()
	_mark_glow_to(0.15, 1.2)
	if _bram is Figure3D and is_instance_valid(_bram):
		(_bram as Figure3D).eyes_on(null)


## It springs for the child from its gather: slowed, and cut off by the
## Totem's coming long before it gets there (_beat_call).
func _warg_springs() -> void:
	var f := _dir_f
	var s = _warg_slot
	if f == null or not is_instance_valid(f) or not _warg_out or _warg_busy(s) or _warg_to.length() < 0.01:
		return
	if _warg_tw != null and _warg_tw.is_valid():
		_warg_tw.kill()
	var from: Vector3 = s.lunge
	var pose: Vector2 = s.lunge_pose
	var to := _warg_to.normalized() * SPRING_TO
	f.play_clip(int(_warg_at[0]), int(_warg_at[1]), "run", 0.6)
	_warg_tw = create_tween()
	# (the critic's 17 a: at one pace, so it's still coming when the Totem's
	# light reaches it, SPRING_STRIKE on; never past SPRING_TO, as before)
	var secs := RESCUE_SPRING
	var gone := Vector2(from.x, from.z).length()
	if spring_steady and SPRING_AT_STRIKE > gone + 0.2:
		secs = maxf(0.3, (SPRING_TO - gone) * SPRING_STRIKE / (SPRING_AT_STRIKE - gone))
	_warg_tw.tween_method(func(k: float) -> void:
		if not _warg_busy(s):
			s.lunge = from.lerp(to, k)
			s.lunge_pose = pose.lerp(SPRING_HIGH, minf(1.0, k * 3.0)), 0.0, 1.0, secs).set_trans(Tween.TRANS_LINEAR if spring_steady else Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


## (8 December, Gary: "Get back from him still doesn't work you were going to
## create that Bram has no totems out gets attacked by enemy totem while
## protecting the baby from it then says get back and summons serpent or hour
## glass".) Since the 7th the line was shouted as the Warg gathered itself,
## before it had come for the child: now it's what he says once he's taken
## the blow and is up again, at the beast that struck at the child, and the
## Totem the player calls next is what makes it good. After "Not yet. Not
## yet." (said to himself, straightening), the cut: over his shoulder on the
## child's side again, as it was seen gathering, nearer now, the bundle and
## his arm in the foot of the picture and the Warg across the Circle; it
## growls, low; his eyes on it, he says it, the lens easing in. Then the wide, his hand comes up with the
## card he draws, and the player calls. `charge_after_blow` false: as on the
## 7th, said as it gathers (the tests' before). WARN_CAMS as SHIELD_GATHER.
static var charge_after_blow := true
## (the stills of 8 December: from 1.55 back and 0.22 over his head on a 36
## lens the bundle was under the picture's foot, and the push of 6% carried
## him out of its side by the line's end. Lower than his head now and
## nearer, so the bundle is in it; and the push a creep, WARN_PUSH)
const WARN_CAMS := [[1.25, 1.05, -0.12, 40.0], [1.3, 1.2, 0.1, 42.0], [1.9, 1.4, 0.3, 36.0]]
const WARN_BEAT := 0.3       # the cut and its growl, then his word (s)
const WARN_HOLD := 0.3       # on it after his word
## (the stills again: he stands 1.3 m from the lens, and a creep of even 2%
## towards the Warg, 16 cm, slid him out of the picture's side. The lens
## alone comes in now, WARN_LENS_IN degrees, and it looks further round to him)
const WARN_PUSH := 0.0       # how far the picture moves in on it (none: the lens does it)
const WARN_LENS_IN := 1.5    # how much narrower the lens is by his word's end
const WARN_LOOK := 0.3       # how far back from the Warg to the child it looks
var charge_said_after := false
var shield_gathered := false

## (8 December, the critic's glitch 3: "the hooded figure half hidden behind
## its Warg in the two over-shoulder shots".) From straight behind Bram it
## stands clear in the gap between the Warg and the Fox (HUNTER_AT, 3
## December); the shot of the Warg gathering and the one for "Get back from
## him." stand off to the child's side, and from there its hood came up out
## of the Warg's back. For a shot from `cam` of the Totem at `over`: a step
## along its rim, away from that Totem, until the two stand side by side
## from the lens (TOTEM_BREADTH, HUNTER_BREADTH; no further than HUNTER_ASIDE
## m: with the Warg come 1.8 m nearer, that evening, it's 1.4), made on the cut,
## and back to its place on the next cut (_hunter_home, the field's on_cut).
const HUNTER_BREADTH := 0.35   # its own half-breadth from the lens (m)
const TOTEM_BREADTH := 0.78    # the Totem's, standing three-quarters on (m)
const HUNTER_ASIDE := 1.75   # (1.6 until 23 December: from some of the places the shot over his shoulder is taken, as his head moves, 1.6 left it a tenth of a degree short of clear; it only steps as far as it needs)
var _hunter_aside := false
var hunter_stepped := 0       # (tests) how often it stood aside for a shot
var hunter_clear_by := 99.0   # (tests) the least it stood clear by in those shots (degrees; under 0: behind it)

func _hunter_clear(cam: Vector3, over: Vector3, breadth := TOTEM_BREADTH) -> void:
	var f := _dir_f
	if f == null or not is_instance_valid(_hunter) or _hunter.get_parent() != f.world:
		return
	var to_it := Vector2(over.x - cam.x, over.z - cam.z)
	var to_h := Vector2(_hunter_at.x - cam.x, _hunter_at.z - cam.z)
	if to_it.length() < 0.5 or to_h.length() < to_it.length():
		return   # (it isn't behind that Totem from here)
	# (whichever way along its rim opens the gap)
	var way := 1.0
	if absf(to_it.angle_to(to_h + Vector2(-0.05, 0))) > absf(to_it.angle_to(to_h + Vector2(0.05, 0))):
		way = -1.0
	# (the angle the two take up between their middles, side by side from the lens)
	var need := rad_to_deg(atan2(breadth, to_it.length()) + atan2(HUNTER_BREADTH, to_h.length()))
	var at := _hunter_at
	var gap := absf(rad_to_deg(to_it.angle_to(to_h)))
	var moved := 0.0
	while gap < need and moved < HUNTER_ASIDE - 0.001:
		moved += 0.05
		at = _hunter_at + Vector3(way * moved, 0, 0)
		gap = absf(rad_to_deg(to_it.angle_to(Vector2(at.x - cam.x, at.z - cam.z))))
	hunter_clear_by = minf(hunter_clear_by, gap - need)
	if moved <= 0.0:
		return
	_hunter.position = at
	_hunter_aside = true
	hunter_stepped += 1
	f.on_cut = _hunter_home


## Back to its place, as the picture next cuts (DuelField3D.on_cut).
func _hunter_home() -> void:
	var f := _dir_f
	if f != null and is_instance_valid(f):
		f.on_cut = Callable()
	if not _hunter_aside:
		return
	_hunter_aside = false
	if is_instance_valid(_hunter):
		_hunter.position = _hunter_at


## (8 December, evening, Gary's yes to the critic's 2: "Have the Warg come
## for the child again as he says 'Get back from him.', and give ground on
## his words, with the child lit in that picture".) It stood on its ring,
## across the Circle, through the whole of the line: he was telling it to do
## what it had already done. Now, under his second "Not yet." (WARG_COMES_LEAD
## before the cut over his shoulder), it starts for the child again: off its
## ring towards him at a stalk, low (its run, slowed; the slot's own lunge and
## pose, as a blow's), so that it's in the picture over his shoulder already
## on its way, WARG_COMES from its place by WARG_STOPS into his words; there
## it stops, and stands. The child's mark is lit on the bundle for the line
## (WARN_GLOW). It gives ground, backing onto its ring, as the Totem the
## player calls comes (_beat_call): the call is what makes his words good.
## (Its ring is 3.1 m across: at 1.8 m its hind feet are on the rim.)
## `warg_comes_again` false: it stands on its ring (the tests' before).
static var warg_comes_again := true
const WARG_COMES := 1.8          # m off its place, towards him
const WARG_COMES_LEAD := 1.0     # s before the cut over his shoulder that it starts
const WARG_STOPS := 0.6          # s after his word begins that it has stopped ("Get back")
const WARG_STALK := 0.4          # its run clip's speed as it comes
const WARG_BACK_SECS := 1.1      # s to back onto its ring (quickest at first: it shies from the light)
const WARG_LOW := Vector2(1.05, 0.9)   # low to the snow as it comes: broader, lower (Slot.lunge_pose)
const WARN_GLOW := 1.0           # the child's mark on the bundle as he says it (MarkGlow's energy)
const WARG_HEAD_ON := 0.62       # its half-breadth from over his shoulder as it comes (m; _hunter_clear)
var _warg_slot = null
var _warg_at := [1, 0]           # its side and slot
var _warg_to := Vector3.ZERO     # how far it comes, from its place
var _warg_tw: Tween = null
var _warg_out := false
var warg_came := -1.0            # (tests) how far off its ring it stood as his line ended (m)
var warg_at_cut := -1.0          # (tests) and at the cut over his shoulder
var warg_at_call := -1.0         # (tests) and as the player's Totem was called
var warg_backed := false         # (tests) it backed onto its ring

func _the_warg() -> DuelTotem:
	if is_instance_valid(_screen) and _screen.game != null:
		for t: DuelTotem in _screen.game.players[1].totems():
			if t.id() == CHARGE_BY:
				return t
	return null


## Is the duel screen moving it itself (a blow's lunge)?
func _warg_busy(s) -> bool:
	return s == null or not is_instance_valid(s) or s.dying or (s.lunge_tw != null and (s.lunge_tw as Tween).is_valid() and (s.lunge_tw as Tween).is_running())


## How far off its place it is now (m).
func _warg_off() -> float:
	var s = _warg_slot
	if s == null or not is_instance_valid(s):
		return 0.0
	return Vector2(s.lunge.x, s.lunge.z).length()


func _warg_comes(warg: DuelTotem, secs: float, gather := false) -> void:
	var f := _dir_f
	if not warg_comes_again or _warg_out or warg == null or f == null or not is_instance_valid(f) or _skipping:
		return
	var s = f.slots[warg.owner][warg.slot]
	if s == null or s.model == null or _warg_busy(s):
		return
	var from: Vector3 = s.global_position
	var way := Vector3(BRAM_AT.x - from.x, 0.0, BRAM_AT.z - from.z)
	if way.length() < WARG_COMES + 3.0:
		return
	var dir := way.normalized()
	_warg_slot = s
	_warg_at = [warg.owner, warg.slot]
	_warg_to = dir * WARG_COMES
	_warg_out = true
	f.face_at(warg.owner, warg.slot, BRAM_AT, 600.0)
	f.play_clip(warg.owner, warg.slot, "run", WARG_STALK)
	if _warg_tw != null and _warg_tw.is_valid():
		_warg_tw.kill()
	_warg_tw = create_tween()
	_warg_tw.tween_method(func(k: float) -> void:
		if not _warg_busy(s):
			s.lunge = dir * (WARG_COMES * k)
			s.lunge_pose = Vector2.ONE.lerp(WARG_LOW, minf(1.0, k * 2.5)), 0.0, 1.0, maxf(0.3, secs)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if gather:
		# (22 December: and sinks into its gather there, as it did before its
		# first spring: the player knows what comes next)
		_warg_tw.tween_callback(func() -> void:
			if not _warg_busy(s) and is_instance_valid(f):
				f.play_clip(int(_warg_at[0]), int(_warg_at[1]), "idle"))
		_warg_tw.tween_method(func(k: float) -> void:
			if not _warg_busy(s):
				s.lunge_pose = WARG_LOW.lerp(COIL_LOW, k), 0.0, 1.0, COIL_SINK).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_coil_due = _t + maxf(0.3, secs) + COIL_SINK
		_warg_tw.tween_callback(func() -> void:
			coiled_at = _warg_off()
			coil_ready_at = _t
			if not _warg_busy(s):
				if coil_alive:
					# (gathered: its ember lit, and its growl, which the shot
					# behind him is held for, the critic's 12)
					_ember_on(s)
					_ember_flare()
					_snd("cry_hound", _rng.randf_range(0.5, 0.56), -6.5)
					Haptics.buzz(int(COIL_BUZZ[0]), float(COIL_BUZZ[1]))
					_coil_bed_tick()
				else:
					_coil_ember(s))
		return
	_warg_tw.tween_callback(func() -> void:
		# (stopped: standing, still low, its eyes on him)
		if not _warg_busy(s) and is_instance_valid(f):
			f.play_clip(int(_warg_at[0]), int(_warg_at[1]), "idle"))


## It gives ground: backing onto its ring over `secs`. `driven` (22
## December): thrown back by the Totem landing in its way, quick, not a slow
## backing-off with its eyes on him.
func _warg_backs(secs := WARG_BACK_SECS, driven := false, col := Color(1.0, 0.96, 0.86)) -> void:
	if not _warg_out:
		return
	_warg_out = false
	var f := _dir_f
	var s = _warg_slot
	if _warg_tw != null and _warg_tw.is_valid():
		_warg_tw.kill()
	# (its ember never outlasts its going back, whichever way it goes)
	_ember_off(0.12)
	if f == null or not is_instance_valid(f) or _warg_busy(s):
		return   # (a blow of its own has it: that brings it home)
	warg_backed = true
	var from: Vector3 = s.lunge
	var pose: Vector2 = s.lunge_pose
	# (its run, played backwards and slow: backing off, its eyes still on him)
	var run := DuelField3D._clip_name(s, "run")
	if s.anim != null and run != "":
		s.anim.speed_scale = 1.6 if driven else WARG_STALK * 0.8
		s.anim.play(run, 0.1 if driven else 0.2, -1.0, true)
	if driven:
		# (the Totem's light it breaks against, a step in front of it, and
		# its yelp)
		var wall: Vector3 = s.global_position + from + (_warg_to.normalized() * 0.9 if _warg_to.length() > 0.01 else Vector3.ZERO) + Vector3(0, 0.8, 0)
		f.flash_sprite(wall, col, 3.4, 0.45)
		f.burst(wall, col.lightened(0.25), 36, 6.0, 0.5, 0.1)
		if save_staged:
			# (the critic's 14: in the Totem's colour, with its own light on
			# the snow; the game's hurt cry for a hound, not its growl a
			# fourth time; a heavy buzz; and it ploughs)
			f.flash_light(wall, col, 5.0, 0.5, 6.0)
			_warg_whine()
			Haptics.kind(Haptics.HEAVY)
			_plough(f, s, from, secs)
		else:
			_snd("cry_hound", _rng.randf_range(1.15, 1.25), -6.0)
	_warg_tw = create_tween()
	_warg_tw.tween_method(func(k: float) -> void:
		if not _warg_busy(s):
			s.lunge = from.lerp(Vector3.ZERO, k)
			s.lunge_pose = pose.lerp(Vector2.ONE, k), 0.0, 1.0, maxf(0.1, secs)).set_trans(Tween.TRANS_CUBIC if driven else Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_warg_tw.tween_callback(func() -> void:
		if not _warg_busy(s) and is_instance_valid(f):
			s.lunge = Vector3.ZERO
			s.lunge_pose = Vector2.ONE
			f.play_clip(int(_warg_at[0]), int(_warg_at[1]), "idle")
			f.face_at(int(_warg_at[0]), int(_warg_at[1]), BRAM_AT, 0.0))


## (23 December, the critic's 21, Gary's yes.) The Unspent Hour doesn't
## strike the Warg: it turns its last second back. From where its spring
## had carried it, the Warg goes back along its own path, its run played
## backwards: to where it gathered in TURN_SPRING (its ember, lit through
## its spring, still lit there), and on back onto its ring in TURN_RING,
## its ember going out as it un-gathers. A ring of the Hour's light runs out
## over the snow from its foot; the falling snow in the whole picture rises
## (_snow_turns); a tick of glass (_hour_tick). No blow, no cry, no ruts.
func _warg_turns_back(f: DuelField3D, foot: Vector3, col: Color) -> void:
	if not _warg_out:
		return
	_warg_out = false
	var s = _warg_slot
	if _warg_tw != null and _warg_tw.is_valid():
		_warg_tw.kill()
	if f == null or not is_instance_valid(f) or _warg_busy(s):
		_ember_off(0.1)
		return   # (a blow of its own has it: that brings it home)
	warg_backed = true
	turned_back = true
	var from: Vector3 = s.lunge
	var pose: Vector2 = s.lunge_pose
	var crouch := _warg_to
	f.floor_wave(foot, col, 7.0, TURN_SPRING + TURN_RING)
	f.flash_light(foot + Vector3(0, 1.2, 0), col, 4.0, TURN_SPRING + TURN_RING, 9.0)
	_hour_tick()
	Haptics.buzz(35, 0.7)
	_snow_turns(SNOW_TURN)
	# (its run, backwards, as much faster than it sprang as this is shorter)
	var run := DuelField3D._clip_name(s, "run")
	if s.anim != null and run != "":
		s.anim.speed_scale = 0.6 * SPRING_STRIKE / TURN_SPRING
		s.anim.play(run, 0.05, -1.0, true)
	_warg_tw = create_tween()
	_warg_tw.tween_method(func(k: float) -> void:
		if not _warg_busy(s):
			s.lunge = from.lerp(crouch, k)
			s.lunge_pose = COIL_LOW.lerp(pose, clampf((1.0 - k) * 3.0, 0.0, 1.0)), 0.0, 1.0, TURN_SPRING)
	_warg_tw.tween_callback(func() -> void:
		turn_crouch = _warg_off()
		_ember_off(TURN_RING * 0.8)
		if s.anim != null and run != "" and not _warg_busy(s):
			s.anim.speed_scale = WARG_STALK * COIL_SECS / TURN_RING
			s.anim.play(run, 0.05, -1.0, true))
	_warg_tw.tween_method(func(k: float) -> void:
		if not _warg_busy(s):
			s.lunge = crouch.lerp(Vector3.ZERO, k)
			s.lunge_pose = Vector2.ONE.lerp(COIL_LOW, clampf((1.0 - k) * 2.5, 0.0, 1.0)), 0.0, 1.0, TURN_RING).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_warg_tw.tween_callback(func() -> void:
		if not _warg_busy(s) and is_instance_valid(f):
			s.lunge = Vector3.ZERO
			s.lunge_pose = Vector2.ONE
			f.play_clip(int(_warg_at[0]), int(_warg_at[1]), "idle")
			f.face_at(int(_warg_at[0]), int(_warg_at[1]), BRAM_AT, 0.0))


## The falling snow in the whole picture turned back for `secs` (the
## critic's 21: "that is what says it's time turned and not a stutter").
## The duel's storm is three sets of flakes blown along the wind
## (ShardSet.storm: the fall, the few by the lens, the sheets along the
## ground), each moved by its own speed and a gravity. A pull against the
## way they're going, twice their speed's worth over SNOW_FLIP, turns them
## round; the same pull the other way turns them back, `secs` of rising
## later. No flake is made while they're turned (one born then would get
## only half of it and be left at three times its speed), and each set's
## own gravity is put back at the end. Nothing is built for it: a number
## on a material the storm already has.
func _snow_turns(secs: float) -> void:
	if _duel_storm.is_empty():
		return
	var got: Array = storm_turn_sets(_duel_storm)
	var sets: Array = got[0]
	var flip: float = got[1]
	if sets.is_empty():
		return
	snow_turned += 1
	snow_flip = flip
	snow_speed = float((sets[0] as Array)[4])
	for e: Array in sets:
		(e[0] as GPUParticles3D).emitting = false
	storm_pull(sets, 1.0, flip)
	var tw := create_tween()
	tw.tween_interval(flip)
	tw.tween_callback(func() -> void: storm_pull(sets, 0.0, flip))
	tw.tween_interval(maxf(0.05, secs - flip))
	tw.tween_callback(func() -> void: storm_pull(sets, -1.0, flip))
	tw.tween_interval(flip)
	tw.tween_callback(func() -> void:
		storm_pull(sets, 0.0, flip)
		for e: Array in sets:
			if is_instance_valid(e[0]):
				(e[0] as GPUParticles3D).emitting = true)


## The storm's sets of flakes that are turned (_snow_turns), each as [its
## particles, their material, its own gravity, its flakes' mean velocity,
## its speed], and how long a turn takes: SNOW_FLIP, or longer for a storm
## slowed so far that it would be fewer than six of its own steps.
static func storm_turn_sets(storm: Dictionary) -> Array:
	var sets: Array = []
	var flip := SNOW_FLIP
	for key in ["fall", "near", "blown"]:
		var p := storm.get(key) as GPUParticles3D
		if p == null or not is_instance_valid(p):
			continue
		var pm := p.process_material as ParticleProcessMaterial
		if pm == null:
			continue
		var sc := maxf(0.1, p.speed_scale)
		flip = maxf(flip, 6.0 / (float(maxi(10, p.fixed_fps)) * sc))
		sets.append([p, pm, pm.gravity, pm.direction.normalized() * ((pm.initial_velocity_min + pm.initial_velocity_max) * 0.5), sc])
	return [sets, flip]


## The pull on those sets: `way` 1 against the way they're blown (turning
## them back over `flip` s), -1 with it (turning them again), 0 their own
## gravity.
static func storm_pull(sets: Array, way: float, flip: float) -> void:
	for e: Array in sets:
		if is_instance_valid(e[0]):
			(e[1] as ParticleProcessMaterial).gravity = (e[2] as Vector3) - (e[3] as Vector3) * (way * 2.0 / (flip * float(e[4])))


## The Hour's tick as it turns the Warg's spring back (the critic's 21: "a
## tick of glass in place of the whimper"): Gary's own if there's ever an
## hour_tick in assets/sfx; until then the first snap of his ice_crack,
## pitched up and cut off before the split runs on through it.
func _hour_tick() -> void:
	var sx: Sfx = _screen.sfx if is_instance_valid(_screen) and is_instance_valid(_screen.sfx) else Sfx.shared()
	tick_heard = true
	if Sfx.has_file(HOUR_TICK_SOUND):
		sx._play(HOUR_TICK_SOUND, 1.0, -3.0)
		return
	var pl := sx._play("ice_crack", 1.7, -7.0)
	if pl != null:
		var tw := pl.create_tween()
		tw.tween_interval(0.07)
		tw.tween_property(pl, "volume_db", -60.0, 0.05)
		tw.tween_callback(pl.stop)


## The top of a slot's model as it stands: the middle of the top face of its
## meshes' own boxes (as it's made, not as its clip has it; a box's corner
## would be half its breadth off to one side). Vector3.INF with no model.
func _model_top(s) -> Vector3:
	if s == null or not is_instance_valid(s) or s.model == null or not is_instance_valid(s.model):
		return Vector3.INF
	var pts: Array = []
	var hi := -INF
	for mi: MeshInstance3D in (s.model as Node).find_children("*", "MeshInstance3D", true, false):
		var b := mi.get_aabb()
		for i in 8:
			var pt: Vector3 = mi.global_transform * b.get_endpoint(i)
			pts.append(pt)
			hi = maxf(hi, pt.y)
	if pts.is_empty():
		return Vector3.INF
	var sum := Vector3.ZERO
	var n := 0
	for pt: Vector3 in pts:
		if pt.y > hi - 0.02:
			sum += pt
			n += 1
	return sum / float(maxi(1, n))


## The Totem's light crossing the snow to the Warg (the critic's 14): a blade
## of it, low, from the Totem's place to `to`, growing out from the Totem
## over RESCUE_CROSS with a head of light running at its tip, then fading;
## one sheet on its edge and one flat on the snow. Each is the call's own
## pillar of light laid over (DuelField3D.pillar's material and texture, so
## nothing new is built for it): brightest at the Totem, thinning past the
## Warg (BLADE_REACH: run the other way up, its far end was a hard bright
## edge). The head is flash_sprite's own thing, moved.
func _rescue_blade(f: DuelField3D, from: Vector3, to: Vector3, col: Color) -> void:
	var a := Vector3(from.x, 0.0, from.z)
	var b := Vector3(to.x, 0.0, to.z)
	var span := a.distance_to(b)
	if span < 0.6 or f == null or not is_instance_valid(f):
		return
	var dir := (b - a) / span
	var side := dir.cross(Vector3.UP).normalized()
	var ya := duel_height(a.x, a.z)
	blade_at = _t
	blade_len = span
	# (a sheet of its own, soft at both ends: the pillar's picture ends hard
	# at its foot, and that end stood at the Totem as a straight edge in the
	# snow, seen 22 December)
	var tex: Texture2D = _blade_texture()
	var full := span * BLADE_REACH
	for k in 2:
		var mi := MeshInstance3D.new()
		mi.name = "RescueBlade%d" % k
		var q := QuadMesh.new()
		q.size = Vector2(BLADE_TALL if k == 0 else BLADE_WIDE, full)
		q.center_offset = Vector3(0, full * 0.5, 0)
		mi.mesh = q
		var mat := DuelField3D._additive(tex)
		mat.albedo_color = Color(col.r * 1.9, col.g * 1.9, col.b * 1.9, 0.95)
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var bs := Basis(Vector3.UP, dir, Vector3.UP.cross(dir).normalized()) if k == 0 else Basis(side, dir, Vector3.UP)
		mi.transform = Transform3D(bs, a + Vector3(0, ya + (0.45 if k == 0 else 0.07), 0))
		mi.scale = Vector3(0.5, 0.04, 1.0)
		f._fx_parent().add_child(mi)
		var tw := mi.create_tween()
		tw.tween_property(mi, "scale", Vector3.ONE, RESCUE_CROSS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_interval(0.1)
		tw.tween_property(mat, "albedo_color:a", 0.0, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tw.tween_callback(mi.queue_free)
	# (its head: a knot of the same light, running from the Totem to the Warg)
	var sp := Sprite3D.new()
	sp.name = "RescueBladeHead"
	sp.texture = DuelFX.glow_tex()
	sp.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sp.shaded = false
	sp.transparent = true
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	sp.modulate = Color(col.r * 2.0 * f.flash_k * 1.6, col.g * 2.0 * f.flash_k * 1.6, col.b * 2.0 * f.flash_k * 1.6, 1.0)
	sp.pixel_size = 1.5 / 128.0
	sp.no_depth_test = true
	sp.position = a + Vector3(0, ya + 0.5, 0)
	f._fx_parent().add_child(sp)
	var th := sp.create_tween()
	th.tween_property(sp, "position", b + Vector3(0, ya + 0.5, 0), RESCUE_CROSS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	th.tween_property(sp, "modulate:a", 0.0, 0.3)
	th.tween_callback(sp.queue_free)
	# (and its light on the snow, running with it)
	var l := OmniLight3D.new()
	l.light_color = col
	l.light_energy = 3.0 * f.flash_k
	l.omni_range = 4.5
	l.shadow_enabled = false
	l.position = a + Vector3(0, ya + 0.6, 0)
	f._fx_parent().add_child(l)
	var tl := l.create_tween()
	tl.tween_property(l, "position", b + Vector3(0, ya + 0.6, 0), RESCUE_CROSS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tl.tween_property(l, "light_energy", 0.0, 0.45)
	tl.tween_callback(l.queue_free)


## The Warg's cry as it breaks against the light: the game's own for a hound
## hurt (Sfx.cry_of: Gary's hound_whine, at a Warg's size), its first whimper
## only (WHINE_FIRST of the file), where it had its growl a fourth time,
## pitched up.
func _warg_whine() -> void:
	var warg := _the_warg()
	var c: Array = Sfx.cry_of(String(warg.id()) if warg != null else "infernal_warg", "hurt")
	if String(c[0]) == "":
		_snd("cry_hound", _rng.randf_range(1.15, 1.25), -6.0)
		return
	var sx: Sfx = _screen.sfx if is_instance_valid(_screen) and is_instance_valid(_screen.sfx) else Sfx.shared()
	var pl := sx._play(String(c[0]), float(c[1]), float(c[2]) + 3.0)
	whine_heard = true
	if pl != null and String(c[0]) == "hound_whine":
		var secs := WHINE_FIRST / maxf(0.2, float(c[1]))
		var tw := pl.create_tween()
		tw.tween_interval(maxf(0.05, secs - 0.07))
		tw.tween_property(pl, "volume_db", -60.0, 0.07)
		tw.tween_callback(pl.stop)


## It ploughs (the critic's 14): driven back over `secs` from where it was
## struck (`from`, off its place) to its ring, snow thrown up along the way
## and a furrow left in it, which stays: marks FURROW_STEP apart lying on
## the snow as it lies, each in shadow as the pack's prints are (the same
## kind of thing, _pack_tracks: one MultiMesh, their material, a mark of its
## own, _furrow_texture), laid as it passes.
func _plough(f: DuelField3D, s, from: Vector3, secs: float) -> void:
	if f == null or not is_instance_valid(f) or f.world == null or s == null or not is_instance_valid(s):
		return
	var p0: Vector3 = s.global_position + Vector3(from.x, 0.0, from.z)
	var way := Vector3(-from.x, 0.0, -from.z)
	var span := way.length() - 0.55   # (stopping short of where it stands)
	if span < 0.6:
		return
	var dir := way.normalized()
	var r := RandomNumberGenerator.new()
	r.seed = 71
	var xs: Array = []
	var rs: Array = []   # (the pale rim and the clods, ruts_as_snow)
	var n := int(ceil(span / FURROW_STEP)) + 1
	var across := Vector3(-dir.z, 0.0, dir.x)
	# (23 December, the critic's 19, Gary's yes: "two straight, even, navy
	# bars with a ladder of bands along them, darker than any shadow on the
	# field. Ploughed snow under a low sun is a blue trough with a pale
	# heaped rim." Each mark's breadth, length and turn its own; a pale mark
	# along the outer side of each; and where it was struck, laid first, a
	# patch of broken snow, dark hollows and pale clods.)
	var soft := ruts_as_snow
	if soft:
		for j in 17:
			var ang := r.randf_range(0.0, TAU)
			var c0 := p0 + Vector3(cos(ang), 0.0, sin(ang)) * r.randf_range(0.08, 0.8) - dir * 0.15
			var y0 := _duel_snow_at(c0.x, c0.z)
			var pale := j % 2 == 1
			var w0 := r.randf_range(0.14, 0.3) if pale else r.randf_range(0.26, 0.5)
			var l0 := r.randf_range(0.16, 0.34) if pale else r.randf_range(0.28, 0.55)
			var x0 := Transform3D(Basis(Vector3.UP, r.randf_range(0.0, TAU)) * Basis(Vector3(w0, 0, 0), Vector3.UP, Vector3(0, 0, l0)), Vector3(c0.x, y0 + (0.036 if pale else 0.03), c0.z))
			if pale:
				rs.append(x0)
			else:
				xs.append(x0)
	# (two ruts, one under each side's paws, FURROW_APART from the line it
	# went back along: one trough down that line lay under the hunter's own
	# shadow from the high shot and under the Warg's from the one over his
	# shoulder, and couldn't be told from either, seen 22 December)
	# (both drawn together along their length, as it goes: i, then the rut)
	for i in n:
		var u := float(i) / float(maxi(1, n - 1))
		for rut in 2:
			var sgn := 1.0 if rut == 0 else -1.0
			var off := FURROW_APART * sgn
			var c := p0 + dir * (span * u + (r.randf_range(-0.06, 0.06) if soft else 0.0)) + across * (off + (r.randf_range(-0.06, 0.06) if soft else r.randf_range(-0.03, 0.03)))
			var y := _duel_snow_at(c.x, c.z)
			var e := 0.25
			var nrm := Vector3(_duel_snow_at(c.x - e, c.z) - _duel_snow_at(c.x + e, c.z), 2.0 * e, _duel_snow_at(c.x, c.z - e) - _duel_snow_at(c.x, c.z + e)).normalized()
			var fwd := (dir - nrm * dir.dot(nrm)).normalized()
			var rt := fwd.cross(nrm).normalized()
			# (deepest and widest where it was struck, where its feet dug
			# in. Small marks close together, each lying as the snow lies
			# under it)
			var wid := lerpf(0.42, 0.3, u) * (r.randf_range(0.7, 1.3) if soft else r.randf_range(0.9, 1.1))
			var lng := 0.5 * (r.randf_range(0.8, 1.35) if soft else r.randf_range(0.9, 1.15))
			var turn := r.randf_range(-0.3, 0.3) if soft else r.randf_range(-0.1, 0.1)
			xs.append(Transform3D(Basis(rt * wid, nrm, -fwd * lng) * Basis(Vector3.UP, turn), Vector3(c.x, y, c.z) + nrm * 0.03))
			if soft:
				# (the snow heaped along its outer side)
				var rc := c + across * (sgn * (wid * 0.5 + r.randf_range(0.03, 0.1)))
				rs.append(Transform3D(Basis(rt * r.randf_range(0.13, 0.22), nrm, -fwd * (lng * r.randf_range(0.8, 1.1))) * Basis(Vector3.UP, turn + r.randf_range(-0.2, 0.2)), Vector3(rc.x, _duel_snow_at(rc.x, rc.z), rc.z) + nrm * 0.036))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var pm := PlaneMesh.new()
	pm.size = Vector2.ONE
	mm.mesh = pm
	mm.instance_count = xs.size()
	for i in xs.size():
		mm.set_instance_transform(i, xs[i])
	mm.visible_instance_count = 0
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "WargFurrow"
	mmi.multimesh = mm
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = _furrow_texture()
	# (about half as dark, and towards the violet of the field's shadows)
	m.albedo_color = Color(0.2, 0.18, 0.42, 0.5) if soft else Color(0.1, 0.13, 0.3, 0.8)
	m.roughness = 1.0
	m.metallic_specular = 0.0
	m.disable_receive_shadows = false
	mmi.material_override = m
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.world.add_child(mmi)
	furrow_marks = xs.size()
	var tw := mmi.create_tween()
	tw.tween_method(func(k: float) -> void: mm.visible_instance_count = clampi(int(ceil(k * xs.size())), 0, xs.size()), 0.0, 1.0, maxf(0.1, secs)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# (the pale marks: the same kind of thing again, white, laid as it goes)
	if not rs.is_empty():
		var mm2 := MultiMesh.new()
		mm2.transform_format = MultiMesh.TRANSFORM_3D
		var pm2 := PlaneMesh.new()
		pm2.size = Vector2.ONE
		mm2.mesh = pm2
		mm2.instance_count = rs.size()
		for i in rs.size():
			mm2.set_instance_transform(i, rs[i])
		mm2.visible_instance_count = 0
		var rim := MultiMeshInstance3D.new()
		rim.name = "WargFurrowRim"
		rim.multimesh = mm2
		var m2 := StandardMaterial3D.new()
		m2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m2.albedo_texture = _furrow_texture()
		m2.albedo_color = Color(1.0, 1.0, 1.0, 0.62)
		m2.roughness = 1.0
		m2.metallic_specular = 0.0
		m2.disable_receive_shadows = false
		rim.material_override = m2
		rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		f.world.add_child(rim)
		rim_marks = rs.size()
		var tw2 := rim.create_tween()
		tw2.tween_method(func(k: float) -> void: mm2.visible_instance_count = clampi(int(ceil(k * rs.size())), 0, rs.size()), 0.0, 1.0, maxf(0.1, secs)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# (the snow it throws up as it goes)
	var snow := Color(0.93, 0.96, 1.0)
	for i in 3:
		var u2: float = [0.08, 0.4, 0.78][i]
		var at := p0 + dir * (span * u2)
		at.y = _duel_snow_at(at.x, at.z) + 0.15
		get_tree().create_timer(maxf(0.01, secs * [0.03, 0.2, 0.42][i]), false).timeout.connect(func() -> void:
			if is_instance_valid(f) and not _skipping:
				f.burst(at, snow, 20, 3.4, 0.6, 0.1, 1.5))


## The furrow's mark: a soft-edged trough, ragged at its rim (64 x 64, white,
## its depth in the alpha).
static var _furrow_tex: ImageTexture

## The blade's sheet of light, for _rescue_blade: bright along its middle,
## soft at both sides; it comes up out of nothing over its first tenth (the
## Totem's end, the foot of the picture), is full to a little past the Warg
## and fades from there to its far end. The same kind of material as the
## Totem's pillar (DuelField3D._additive), with this picture in it.
static var _blade_tex: ImageTexture


static func _blade_texture() -> ImageTexture:
	if _blade_tex != null:
		return _blade_tex
	var w := 32
	var h := 128
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		# (the quad's foot, v = 1, is at the Totem)
		var along := 1.0 - (float(y) + 0.5) / float(h)
		var k := smoothstep(0.0, 0.12, along) * (1.0 - smoothstep(0.55, 1.0, along))
		for x in w:
			var u := absf((float(x) + 0.5) / float(w) * 2.0 - 1.0)
			var across := pow(maxf(0.0, 1.0 - u), 1.6)
			img.set_pixel(x, y, Color(1, 1, 1, clampf(k * across, 0.0, 1.0)))
	_blade_tex = ImageTexture.create_from_image(img)
	return _blade_tex


static func _furrow_texture() -> ImageTexture:
	if _furrow_tex != null:
		return _furrow_tex
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var r := RandomNumberGenerator.new()
	r.seed = 73
	for y in sz:
		for x in sz:
			var u := (float(x) + 0.5) / float(sz) * 2.0 - 1.0
			var v := (float(y) + 0.5) / float(sz) * 2.0 - 1.0
			var d := sqrt(u * u + v * v * 0.8)
			var a := clampf(1.0 - smoothstep(0.35, 0.98, d + r.randf_range(-0.07, 0.07)), 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	_furrow_tex = ImageTexture.create_from_image(img)
	return _furrow_tex


## The shot over his shoulder on the child's side, the Warg across the
## Circle and the bundle in the foot of the picture, the lens easing in over
## `secs`; his eyes on it. (_shield_warn's own until 22 December; the tap's
## too now, _tap_rescue.)
## `bring` (22 December, night, the critic's 14): a place to be brought into
## the picture over `secs`, the shot easing up to RESCUE_PAN towards it and
## its lens opening RESCUE_LENS_OUT, where otherwise the lens closes in
## (WARN_LENS_IN). The two together leave his shoulder where it was in the
## picture: a pan alone would put his head out of its side.
func _warn_shot(warg: DuelTotem, secs: float, bring := Vector3.INF) -> void:
	var f := _dir_f
	if f == null or not is_instance_valid(f) or warg == null:
		return
	var head := _bram_head()
	var fwd := Vector3.FORWARD
	if _bram is PaperDoll:
		fwd = (_bram as PaperDoll).facing()
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length() > 0.01 else Vector3.FORWARD
	var lft := Vector3.UP.cross(fwd).normalized()
	var child := head + fwd * 0.3 + Vector3(0, -0.45, 0)
	if is_instance_valid(_baby) and _baby.global_position.distance_to(head) < 1.0:
		child = _baby.global_position
	# (22 December: his left, where he carries the child, while he's holding
	# it. It was whichever side of his head's line the bundle lay, and the
	# bundle lies 0 to 6 cm left of that line and sways across it as he
	# breathes: taken at the player's tap, at no fixed moment, the shot
	# sometimes came from over his other shoulder, his head half out of the
	# picture's side and the bundle behind him.)
	var holding := is_instance_valid(_baby) and _baby.global_position.distance_to(head) < 1.0
	var side := lft if holding or (child - head).dot(lft) >= 0.0 else -lft
	warn_side_left = side == lft
	var at_it := _body(warg) + (_warg_to if _warg_out else Vector3.ZERO)
	var cands: Array = []
	for wc: Array in WARN_CAMS:
		var at: Vector3 = head - fwd * float(wc[0]) + side * float(wc[1]) + Vector3(0, float(wc[2]), 0)
		# (looking part of the way back to the child from it, WARN_LOOK: aimed
		# at the Warg itself, he stood at the picture's very edge)
		cands.append([at, at_it.lerp(child, WARN_LOOK) + Vector3(0, 0.15, 0), float(wc[3])])
	cands.append(_over_bram(at_it, 36.0, 2.4, 1.0, 0.5))
	var c := _pick(cands)
	if not c.is_empty():
		var p: Vector3 = (c[0] as Vector3).lerp(c[1] as Vector3, WARN_PUSH)
		var look: Vector3 = c[1]
		var lens := float(c[2]) - WARN_LENS_IN
		var composed := false
		if bring != Vector3.INF:
			var d0: Vector3 = look - p
			var d1: Vector3 = bring - p
			var turn := wrapf(atan2(d1.x, d1.z) - atan2(d0.x, d0.z), -PI, PI)
			turn = signf(turn) * minf(absf(turn), deg_to_rad(RESCUE_PAN))
			look = p + d0.rotated(Vector3.UP, turn)
			lens = float(c[2]) + RESCUE_LENS_OUT
			warn_pan_deg = rad_to_deg(turn)
			composed = rescue_composed
		if composed:
			# (the critic's 17 b: taken already turned and opened, the
			# Totem's place in the picture from the cut; and the lens closes
			# through his word, so the Warg grows as it comes)
			_take([c[0], look, lens], 0.0, 60.0)
			warn_composed = true
			warn_lens = [lens, lens - RESCUE_LENS_IN]
			if f.cam != null and f.cam.get_viewport() != null and not f.cam.is_position_behind(bring):
				warn_place_at = f.cam.unproject_position(bring).x / maxf(1.0, f.cam.get_viewport().get_visible_rect().size.x)
			lens -= RESCUE_LENS_IN
			secs = minf(secs, RESCUE_WORD + 0.9)
		else:
			_take(c, 0.0, 60.0)
		# (coming at him it's head on to this lens, narrower: WARG_HEAD_ON)
		_hunter_clear(c[0], at_it, WARG_HEAD_ON if _warg_out else TOTEM_BREADTH)
		_home_on([p, look, lens])
		f.cam_shot(p, look, secs, lens)
	if _bram is Figure3D:
		(_bram as Figure3D).eyes_on(at_it + Vector3(0, 0.4, 0))

var rescue_pinned := false   # (tests) the screen's lean was being turned away as the Totem was called
var warn_side_left := false  # (tests) the shot over his shoulder was taken on his left, the child's side
var serpent_cry_kept := false  # (tests) the Weft Serpent's cry was put back as far as his call was
## (false: the screen's lean left to fall on the held shot, the tests' before)
static var rescue_pin := true


func _shield_warn() -> void:
	var f := _dir_f
	if f == null or not is_instance_valid(f) or _skipping or _climax:
		return
	var warg := _the_warg()
	if warg == null:
		# (it's gone, somehow: said where he stands)
		await _beat_line("charge", 0.1)
		charge_said_after = beat_lines_said.has("charge")
		return
	# (8 December, evening: it's on its way to him again; with the line said
	# in the morning's order it starts here, on the cut)
	_warg_comes(warg, WARN_BEAT + WARG_STOPS)
	warg_at_cut = _warg_off() if _warg_out else 0.0
	_warn_shot(warg, WARN_BEAT + 2.2)
	# (low in its throat, still on him)
	_snd("cry_hound", _rng.randf_range(0.56, 0.62), -7.0)
	# (the child's mark on the bundle: the "him" of it)
	if _warg_out:
		_mark_glow_to(WARN_GLOW, 0.35)
	await _beat_line("charge", WARN_BEAT)   # ("Get back from him.")
	charge_said_after = beat_lines_said.has("charge")
	if _warg_out:
		warg_came = _warg_off()
		_mark_glow_to(0.15, 1.2)
	if _skipping or _dir_f != f:
		return
	await _wait(WARN_HOLD)
	if _bram is Figure3D and is_instance_valid(_bram):
		(_bram as Figure3D).eyes_on(null)


## The second blow on him lands, `secs` after it set off: down on his knee
## with the child crying, as when his second Totem fell until 7 December.
func _downed_after(secs: float) -> void:
	var f := _dir_f
	await get_tree().create_timer(secs, false).timeout
	if _skipping or _climax or _dir_f != f:
		return
	_bram_downed()


func _bram_downed() -> void:
	var f := _dir_f
	if f == null or not is_instance_valid(f) or not (_bram is Figure3D) or _kneeling or knelt:
		return
	_carry_child(_bram as Figure3D)
	_act(_bram, "hit_react")
	_shield_flinch()
	f.cam_shake(9.0)
	Haptics.kind(Haptics.BLOW)
	_wash(Color(0.75, 0.82, 1.0), 0.2, 0.5)
	if _cry != null:
		_cry.volume_db = -11.0
		_cry.pitch_scale = 1.0
		_cry.play()
		var ct := create_tween()
		ct.tween_interval(5.5)
		ct.tween_property(_cry, "volume_db", -40.0, 1.2)
		ct.tween_callback(_cry.stop)
	_duel_storm_to(minf(_storm_k + 0.2, 1.4), 0.8)
	_to_knee()


## The order his lines at the duel's beats are said in (the tests).
static func beat_order() -> Array:
	# (8 December, night: "Not yet. Not yet." on his knee, just before "Write
	# it in my name, then.", and "You'll not have him." as he rises after)
	if not_yet_at_page:
		if decide_before_sign and claim_before_sign:
			return ["charge", "knee", "first_loss", "rise"]
		return ["charge", "knee", "rise", "first_loss"]   # (both said as the page is called)
	if WhiteSkyDuel.shield_first and not charge_after_blow:
		return ["charge", "first_loss", "knee", "rise"]
	# (8 December: "Not yet. Not yet.", then "Get back from him.": as written)
	return BEAT_LINES.keys()
## (Gary's 26 - b) said as the Warg gathers itself, CHARGE_EARLY_AFTER in:
## the gather lasts DuelScreen.FILM_GATHER (0.85 s), so at 0.25 in the line
## had only 0.6 s over the Warg before the cut to the loom
static var charge_line_early := true
const CHARGE_EARLY_AFTER := 0.05
var _gathers := 0
var charge_said_early := false

func _beat_line(key: String, after := 0.0) -> void:
	if not BEAT_LINES.has(key) or _skipping:
		return
	var f := _dir_f
	if after > 0.0:
		await _wait(after)
	if _skipping or _climax or f != _dir_f or f == null or not is_instance_valid(f):
		return
	beat_lines_said.append(key)
	await _say_passing(BEAT_LINES[key], true)


## Up off his knee as the Last Page is played, the card going down as he
## comes up. `card_after` (15 November): he's up first, with a word for the
## hunter, and his arm goes up with the card that long after he starts to
## rise (as the page is called: _before_summon_clip).
func _rise_to_play(card_after := 0.0) -> void:
	rose = true
	if _bram is Figure3D:
		(_bram as Figure3D).rise(KNEE_UP)
	_knee_hand(false, KNEE_UP)
	if card_after > KNEE_UP:
		await _wait(KNEE_UP)
		_kneeling = false
		await _wait(card_after - KNEE_UP - RISE_CARD_LEAD)
		if is_instance_valid(_bram) and not _skipping:
			_act(_bram, "play_card")
		return
	await _wait(KNEE_UP * 0.45)
	if is_instance_valid(_bram) and not _skipping:
		_act(_bram, "play_card")
	await _wait(KNEE_UP * 0.55)
	_kneeling = false


## The child in his coat carried by his chest from here on (its place off
## the chest bone as it is now, kept every time his bones are posed), so it
## goes down on the knee and comes up with him.
func _carry_child(fig: Figure3D) -> void:
	var sk := fig._skel
	if _carry_on or sk == null or not is_instance_valid(_baby):
		return
	var ci := sk.find_bone("Spine2")
	if ci < 0:
		ci = sk.find_bone("Spine1")
	if ci < 0:
		return
	_carry_on = true
	# (18 November: it was put where his chest is after every one of his
	# bones had been posed for the frame, his arm's reach for it included,
	# so his left hand reached for where it had been the frame before. Now
	# it's moved as one of the things done to his bones in order, after his
	# back has been bent and before his arms reach: Carry.)
	var old := sk.get_node_or_null("Carry")
	if old != null:
		sk.remove_child(old)
		old.queue_free()
	var cm := Carry.new()
	cm.name = "Carry"
	cm.bone = ci
	cm.node = _baby
	cm.nudge = CLUTCH_BY * _hug
	_carry = cm
	sk.add_child(cm)
	var at := cm.get_index()
	for c in sk.get_children():
		if c is TwoBoneIK3D or c.name == "HandTurn" or c.name == "HandsOff":
			at = mini(at, c.get_index())
	sk.move_child(cm, at)


## The Last Page lands: the sky splits wide and stays so, three bolts, a wave
## of light and a wall of snow out from the Circle, the ice round it blazing.
func _last_page_lands() -> void:
	var f := _dir_f
	if f == null or not is_instance_valid(f) or _skipping:
		return
	var at := Vector3(0.0, 0.2, -0.8)
	Haptics.kind(Haptics.LONG)
	_shatter_ice(f)
	_sky_flare(1.5, 3)
	if _duel_sky != null:
		create_tween().tween_method(func(v: float) -> void: _duel_sky.set_shader_parameter("aurora", v), 1.0, 1.5, 0.6)
	_duel_storm_to(1.6, 0.3)
	_wash(Color(1.0, 0.92, 0.72), 0.55, 0.9)
	f.floor_wave(at, Color(1.0, 0.9, 0.62), 15.0, 1.0)
	f.floor_wave(at, Color(0.85, 0.9, 1.0), 22.0, 1.5)
	f.flash_light(at + Vector3(0, 2.5, 0), Color(1.0, 0.92, 0.75), 12.0, 1.2, 26.0)
	f.burst(at, Color(0.9, 0.94, 1.0), int(110 * DuelField3D.fx_scale()), 15.0, 1.3, 0.16, 0.4)
	# the ice all round the Circle takes the light
	for mi in _duel_ice:
		if is_instance_valid(mi):
			var was = (mi as MeshInstance3D).get_instance_shader_parameter("glow")
			var from := float(was) if was != null else 1.0
			var gt := create_tween()
			gt.tween_method(func(v: float) -> void:
				if is_instance_valid(mi):
					(mi as MeshInstance3D).set_instance_shader_parameter("glow", v), from, from * 3.2, 0.5).set_ease(Tween.EASE_OUT)
	# (15 November, later: the hunter's fan of cards isn't put away here any
	# more; it burns in its hand when the light reaches it, _finale)
	# (15 November) it lands with Orlanthe standing there; every page in the
	# air is flung out over the pack, and the hounds are thrown back by it
	page_stood = f.summon_standing != null and is_instance_valid(f.summon_standing)
	# (3 December, Gary's yes to the critic's 3: the blow landed while the
	# picture stayed close under her, and the pages flung out over the pack,
	# the hounds thrown back and the ice bursting were all out of it.) Cut
	# wide for it, from the Circle's flank, the pack across the middle; then
	# back in on her for her seal (_finale: BLOW_WIDE_SECS before it).
	if blow_wide:
		var c := _flank_wide(f)
		if not c.is_empty():
			_take(c, 0.0, BLOW_WIDE_SECS)
			blow_wide_taken = true
	if _page_fall != null and is_instance_valid(_page_fall):
		_page_fall.blast(at + Vector3(0, 1.5, 0.8))
		page_blown = true
	for i in 3:
		var slot = f.slots[1][i] if f.slots.size() > 1 and i < f.slots[1].size() else null
		if slot != null and slot.model != null and is_instance_valid(slot.model) and slot.model.visible:
			var body := f.body_world(1, i)
			f.play_clip(1, i, "hit")
			f.burst(body, PAGE_PAPER, int(34 * DuelField3D.fx_scale()), 7.0, 0.9, 0.11, 0.5)
	if is_instance_valid(_page_beam):
		create_tween().tween_method(func(v: float) -> void:
			if is_instance_valid(_page_beam):
				(_page_beam.material_override as ShaderMaterial).set_shader_parameter("k", v), PAGE_BEAM, PAGE_BEAM * 2.2, 0.25)
	_finale(f)


# --- the end of the duel (15 November, evening) ---------------------------------
## Gary (15 November, having seen the Last Page rebuilt): "When the summon
## happens can we animate it anymore after the video and make the finish of
## the battle look more dramatic and powerful that wipes out the rest of the
## cards and makes the hooded figure disappear". The blow used to land and
## the white came a second later: the pack still stood, the hunter still
## stood, and it was gone from its rim on the walk out with a gust.
##
## Now, from the blow (_last_page_lands, above):
##   1. FIN_HOLD on Orlanthe standing as its blow lands (the shot it came
##      down in, low, looking up at it).
##   2. The pack wiped out: a cut to wide over the Circle from the pack's
##      flank, and a wall of Orlanthe's light rolls out across the snow from
##      its feet (FIN_WAVE_SPEED). Each of the hunter's Totems still standing
##      turns to glass and bursts as it passes (the game's own breaking,
##      DuelField3D.crystal_death); the ice beyond flares. (The pack's
##      eyes in the dark beyond the Circle went out with it until 30
##      November: there are none in the duel now.)
##   3. The hunter: a cut to it, close, on a long lens, as the light reaches
##      it. Its fan of white cards is torn out of its hand and burns; it puts
##      an arm up against the light and is driven back a step; and it burns
##      away from the hem up, ash and embers streaming off it on the wind,
##      the empty hood last of all (Hunter.burn_away). A last flare where
##      the hood was, and the ash blowing away.
##   4. Wide behind Bram: the Circle empty but for Orlanthe, still in its
##      column of light. It goes back up the light (_page_departs) and the
##      white comes down out of it.
## Nothing of the duel's rules changes: the duel holds after the Last Page
## (WhiteSkyDuel: Bram's side waits, the hunter's never moves again), so
## this is the film's alone. Skipped, it's gone with the rest.
const FIN_HOLD := 0.75
const FIN_WAVE_SPEED := 11.0
const FIN_PACK_SECS := 1.9
const FIN_HUNTER_SECS := 3.1
## Its arm thrown up against the light as it's driven back: not since 30
## November (Gary: "Shadow hunters form looks weird before he disappears":
## the arm went straight up over its hood, thin and bare, its fist in the
## air, and stayed up as it burned). Its whole body recoils instead
## (Hunter.recoil) and its robe is blown out behind it by the light.
const FIN_ARM_UP := false
const FIN_BURN := 1.9
const FIN_LAST := 1.25   # (how long the end after the hunter was until 30 November: END_SECS now, _page_closes)
## Gary's two sounds for it (18 November), against the duel's other effects (dB).
const LIGHT_WAVE_DB := 0.0
const HUNTER_BURN_DB := -1.0
## The wide over the Circle from the pack's flank (Orlanthe on the left of
## the picture, the pack across the middle, the hunter beyond: from behind
## Bram, Orlanthe stood in front of the pack's middle), and the others tried
## if that one would show his face or stand in something.
## (30 November: the first two are new, and come first. The old first one
## looked on from behind Bram's line, at Orlanthe's back, the dark side of
## her filling the middle of the picture with her seal and the pack hidden
## behind her. These stand out on the Circle's flank level with the gap
## between her and the pack, low, looking across it: she's in profile at one
## edge, turned on the pack, the pack across the middle and the hunter at
## the far edge, so her beams cross the picture to them and the wall of
## light rolls across it. Bram is out past the edge of the picture behind
## the camera's shoulder: _face_seen is asked, as for every shot.)
## The wide from over the hunter's hood (30 November): [from where the
## hunter stands, looking at, lens]. High and a little behind it.
const FIN_OVER := [Vector3(0.4, 6.2, -3.9), Vector3(0.0, 2.2, -1.5), 50.0]
## (the tests: that shot was the one used)
var wide_over := false
const FIN_WIDE := [
	[Vector3(8.6, 1.5, -2.2), Vector3(-0.6, 2.9, -5.4), 46.0],
	[Vector3(-8.6, 1.5, -2.2), Vector3(0.6, 2.9, -5.4), 46.0],
	[Vector3(9.4, 4.6, 4.6), Vector3(-1.3, 0.9, -4.6), 40.0],
	[Vector3(-7.6, 3.6, 2.2), Vector3(1.0, 0.9, -4.4), 46.0],
	[Vector3(3.0, 7.5, 12.0), Vector3(0.0, 0.6, -4.2), 44.0],
]
## The hunter close as the light reaches it: from in front of it and off to
## its left, on a long lens (from the hunter: m).
## (6 December, the critic's sign-off review, 21: from low its raised fan of
## cards stood in front of its hood. At its hood's height now, looking a
## little down at it, so the hood is seen under its cards.)
## (and the stills after it: at its hood's height the fan still hid the
## hood. The cards are held up 0.8 m in front of its face, at its face's
## height, so from in front, low or high, they cover it. From well round to
## its side, 66 degrees off its front, the look at its hood passes beside
## the fan: the hood is seen, the cards in front of it.)
const FIN_ON_HUNTER := [Vector3(-3.7, 2.35, 1.6), Vector3(0.0, 1.95, 0.0), 30.0]
## (and the light as it reaches it: from behind it, cold and hard, a white
## rim along its edges with the cloth still black, FIN_RIM; it was a warm
## light from the front and a wash over the picture, and it went gold all
## over. As it burns, what's left sinks towards the snow as the fire climbs,
## FIN_SINK of its height, so the hood goes last and lowest: it burned
## hanging in the air)
const FIN_RIM := Color(0.86, 0.92, 1.0)
const FIN_RIM_E := 7.0
## (well behind it and only a little to its sides, from the camera: at 0.9
## behind and 1.1 out they lit the side of it the camera sees, silver)
const FIN_RIM_BACK := 1.5     # (behind it, from the camera)
const FIN_RIM_SIDE := 0.55    # (out to either side of it)
const FIN_SHADE := 0.3
## (and the five cards catching lit its robe gold all over: their light a
## quarter as strong, and reaching only round them)
const FIN_CARD_LIGHT := 0.25
const FIN_SINK := 0.62
var fin_hunter_framed := false
static var fin_rim := true
## The last picture before the white: behind Bram and low on his left, the
## empty Circle and Orlanthe in its light.
const FIN_END := [Vector3(-3.4, 1.4, 10.4), Vector3(0.3, 2.0, -3.6), 40.0]
## What the tests read: the pack broken by the light (how many), the
## hunter's cards burned, the hunter burned away, Orlanthe gone back up, the
## finale done.
var pack_wiped := 0
var cards_burned := false
var hunter_burned := false
var page_departed := false
var finale_done := false
var _finale_on := false
## Gary's end music (white_sky_end) started at the blow (the tests read it),
## and how quickly the duel's climax goes out under it (s).
var end_music := false
const END_MUSIC_IN := 0.6
## (30 November, night: Gary's yes to a piece of about twelve seconds for the
## quiet after) his music from the book shutting, through her going and the
## white, into first light (`white_sky_after`; the tests read that it was
## begun). white_sky_end has died away a second and more before. (2
## December: his piece is in, cut to 15 s from the 98.6 s he made: a deep
## bell on D ringing away under her going and the white, a low D held, five
## high notes falling as the picture clears on his hand and the page, and
## gone to silence as the walk becomes his.)
var after_music := false


func _start_end_music() -> void:
	if end_music or _skipping or _done or not _finale_on:
		return
	if Music.stinger("white_sky_end", false):
		Music.stop(END_MUSIC_IN)
		end_music = true


## (3 December, the critic's 3) the blow's wide, how long it's held, and that
## it was taken (the tests). `blow_wide` false: as before.
static var blow_wide := true
const BLOW_WIDE_SECS := 1.2
var blow_wide_taken := false

## The blow's own wides, first (3 December, the critic's third review, 4:
## "pulled back half a step, so Orlanthe stands whole in the frame and the
## fox breaks in front of her, not over her"). FIN_WIDE's two from the
## Circle's flank have Bram's face in them, so the high one from behind his
## right was the one taken, close on her: she was cut off at the head and
## the beasts broke across her robe. These are from well behind Bram's
## shoulder line and out to the side, 14 m off: she stands whole, the pack
## beyond her to one side, the fox clear of her.
const BLOW_WIDE := [
	[Vector3(9.0, 3.5, 10.5), Vector3(1.2, 2.8, -2.5), 42.0],
	[Vector3(-9.0, 3.5, 10.5), Vector3(-1.2, 2.8, -2.5), 42.0],
]

## The wide from the Circle's flank towards which Orlanthe is turned (her
## face and the pack across the middle of the picture), or the next of
## BLOW_WIDE and FIN_WIDE that keeps Bram's face out; empty if none.
func _flank_wide(f: DuelField3D) -> Array:
	var towards := 0.0
	var page0 := f.summon_standing
	if page0 != null and is_instance_valid(page0):
		for i in f.slots[1].size():
			var sl = f.slots[1][i]
			if sl != null and String(sl.card_id) != "" and sl.model != null and is_instance_valid(sl.model) and sl.model.visible:
				towards += f.foot_world(1, i).x - page0.position.x
	var cands: Array = BLOW_WIDE + FIN_WIDE
	var order: Array = [0, 1, 2, 3, 4, 5, 6] if towards >= 0.0 else [1, 0, 3, 2, 4, 5, 6]
	for ci: int in order:
		if ci >= cands.size():
			continue
		var c: Array = cands[ci]
		if not _face_seen(c[0], c[1], float(c[2])) and not _in_the_way(c[0]):
			return c
	return []


func _finale(f: DuelField3D) -> void:
	if _finale_on or _skipping:
		return
	_finale_on = true
	# (18 November) Gary's own end for the duel's music (white_sky_end, 7 s:
	# it swells as the light takes the pack and the hunter and is gone before
	# the white): it takes over from the climax looping under the duel, which
	# goes out under its first swell. Without the file the climax runs on to
	# the white and stops dead there, as before.
	# (30 November: her seal takes FIN_CAST_SECS now, 2.2 s until then, and
	# his piece is cut to the light taking the pack 2.95 s into it: so it
	# starts that much later, END_MUSIC_AFTER, the climax looping on under her
	# seal's gathering until then)
	if END_MUSIC_AFTER <= 0.0:
		_start_end_music()
	else:
		get_tree().create_timer(END_MUSIC_AFTER, false).timeout.connect(_start_end_music)
	await _wait(maxf(FIN_HOLD, BLOW_WIDE_SECS if blow_wide_taken else 0.0))
	if _skipping or f != _dir_f or not is_instance_valid(f):
		finale_done = true
		return
	# 2. the pack wiped out
	var wide: Array = []
	# (30 November) from over the hunter's hood, down the middle of the
	# Circle: its hood and its cards at the foot of the picture, the pack
	# across the middle and Orlanthe beyond, facing the camera, her seal
	# behind her, casting straight at it. Bram is wholly behind her from
	# there (_behind_page: or it isn't used).
	var over: Array = [Vector3(_hunter_at.x + FIN_OVER[0].x, FIN_OVER[0].y, _hunter_at.z + FIN_OVER[0].z), FIN_OVER[1], FIN_OVER[2]]
	if _behind_page(f, over[0]) and _behind_page(f, (over[0] as Vector3).lerp(over[1], 0.08)):
		wide = over
		wide_over = true
	if wide.is_empty():
		# (else from a flank: the one she's turned towards, so it's her face
		# and the gold of her, if both may be used; then the old ones)
		var towards := 0.0
		var page0 := f.summon_standing
		if page0 != null and is_instance_valid(page0):
			for i in f.slots[1].size():
				var sl = f.slots[1][i]
				if sl != null and String(sl.card_id) != "" and sl.model != null and is_instance_valid(sl.model) and sl.model.visible:
					towards += f.foot_world(1, i).x - page0.position.x
		var order: Array = [0, 1, 2, 3, 4] if towards >= 0.0 else [1, 0, 2, 3, 4]
		for ci: int in order:
			if ci >= FIN_WIDE.size():
				continue
			var c: Array = FIN_WIDE[ci]
			if not _face_seen(c[0], c[1], float(c[2])) and not _in_the_way(c[0]):
				wide = c
				break
	_film_bars(true, 0.3, BAR_CLIMAX)
	# (29 November, Gary: "When the summon appears in brams battle it doesn't
	# actually do anything?") She does it herself now: up off the snow, a
	# glyph of light gathering in her hands, and her seal cast at every
	# hound still standing, a beam to each and a seal closing over it; the
	# wall of light rolls out from her as she casts.
	# (30 November, Gary: "I want it still more dramatic": close on her as it
	# gathers, the wide over the Circle only as she lets it go: _orlanthe_casts)
	await _orlanthe_casts(f, wide)
	if _skipping or f != _dir_f or not is_instance_valid(f):
		finale_done = true
		return
	var at := Vector3(0.0, 0.15, -0.8)
	f.floor_wave(at, PAGE_LIGHT, 26.0, 26.0 / FIN_WAVE_SPEED)
	f.floor_wave(at, PAGE_PAPER, 18.0, 18.0 / FIN_WAVE_SPEED * 1.15)
	f.flash_light(at + Vector3(0, 2.0, 0), PAGE_PAPER, 10.0, 1.4, 22.0)
	_wash(PAGE_PAPER, 0.4, 1.1)
	# (18 November: Gary's light_wave, his boom with its overtones and a
	# rush of air added so a phone's speaker gives it too: tools/sfx_lift.py)
	if Sfx.has_file("light_wave"):
		_snd("light_wave", 1.0, LIGHT_WAVE_DB)
	else:
		_snd("summon_boom", 0.7, -2.0)
		_snd("cast_wind", 0.6, -1.0)
	Haptics.kind(Haptics.HEAVY)
	_wipe_pack(f, at)
	_light_takes_prowler(at)
	await _wait(FIN_PACK_SECS)
	if _skipping or f != _dir_f or not is_instance_valid(f):
		finale_done = true
		return
	# 3. the hunter (and behind the picture, her work done, Orlanthe turns
	# back to the man who called her)
	var page := f.summon_standing
	if page != null and is_instance_valid(page):
		var to_bram := Vector3(BRAM_AT.x - page.position.x, 0.0, BRAM_AT.z - page.position.z)
		var yaw_b := page.rotation.y + wrapf(atan2(to_bram.x, to_bram.z) - 0.12 - page.rotation.y, -PI, PI)
		create_tween().tween_property(page, "rotation:y", yaw_b, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_delay(0.6)
	if is_instance_valid(_hunter) and _hunter.visible:
		var hp := _hunter.position
		# (3 December: from the side of it away from the Circle's middle,
		# where Orlanthe stands. With the hunter moved out to the gap between
		# its Warg and its Veilfox (HUNTER_AT x 1.55), from its left the
		# camera stood in her robe and it filled the picture)
		var off: Vector3 = FIN_ON_HUNTER[0]
		if hp.x > 0.3:
			off.x = -off.x
		var c := [hp + off, hp + FIN_ON_HUNTER[1] * HUNTER_SCALE, FIN_ON_HUNTER[2]]
		if fin_rim and _hunter._wind_mat != null:
			# (the stills after it: lit by the Last Page's light from its side,
			# its robe went silver-white, then gold-less but pale as the light
			# reached it. Darker for its end, a black shape the light edges)
			var hm0: ShaderMaterial = _hunter._wind_mat
			create_tween().tween_method(func(k: float) -> void: hm0.set_shader_parameter("shade_k", k), 1.0, FIN_SHADE, 0.4)
		if not _face_seen(c[0], c[1], float(c[2])) and not _in_the_way(c[0]):
			fin_hunter_framed = true
			_home_on(c)
			f.cam_shot(c[0], c[1], 0.0, float(c[2]), true)
			f.cam_shot((c[0] as Vector3).lerp(c[1], 0.12), c[1], FIN_HUNTER_SECS, float(c[2]) - 3.0)
		await _hunter_burns(f)
	else:
		await _wait(FIN_HUNTER_SECS)
	if _skipping or f != _dir_f or not is_instance_valid(f):
		finale_done = true
		return
	# 4. the Circle empty: the Last Page closes, and Orlanthe goes back up
	# her light (30 November, evening: _page_closes; until then she went in a
	# second and a quarter, FIN_LAST, with one made sound)
	await _page_closes(f)
	finale_done = true


# --- the Last Page closes (30 November, evening) --------------------------------
## Gary: "When the summon is finished give it a better ending with better
## sound effects". The end of the Summon was FIN_LAST, a second and a
## quarter: a cut to behind Bram, and Orlanthe gone up her light under a
## white already coming, with one made sound (`ascend`, a rising tone). The
## pack and the hunter each had their end; she had none.
##
## Now hers, END_SECS in all, from behind Bram (FIN_END), her turned to him:
##
##   The still (END_STILL). The storm drops to a hush. The Circle is empty
##   but for her in her column of light, and the pages her blow threw out
##   over the pack come drifting back down all over it.
##
##   The gathering (END_GATHER). She opens her hand (her "hand_open"), and
##   every page in the air is drawn back to her book: each sets off in its
##   own time, round and in on a closing spiral, smaller as it comes, and
##   gone into the book (PageSwirl.gather). The great ring of runes on the
##   snow draws in to her feet with them and her lamp climbs. Heard: a
##   book's pages riffled, twice over (`page_gather`, and `page_flutter`
##   over it, higher and lower): real recordings, as all of these are.
##
##   The book shut (END_SHUT). The last page in, the book shuts: a flash at
##   her hands, the body of it (`book_thud`) and under that a deep round
##   boom (`book_shut`); a ring of light out across the snow from her feet
##   and the snow lifted off it, the ring of runes gone, the ice round the
##   Circle ringing once as the light passes it and going dark after. The
##   picture is knocked once.
##
##   Her going (END_RISE). Her free hand is up to the sky since the book
##   shut (her "victory"); her column of light
##   narrows and burns brighter, and she goes up it, slowly and then very
##   fast, her last pages turning up the light after her, the camera lifting
##   its eyes with her. Heard: `page_ascend`, a slow bright shimmer that
##   comes to its height as she's gone and dies away under the white and
##   into first light. Where she goes into the tear the sky flares in its
##   colours and closes a little, the light she came down goes out from the
##   top, and thunder follows a long way off.
##
##   A breath of the night with nothing in it (END_AFTER); then the white.
##
## Nothing in the duel changes (it has stood since the Last Page). Without
## her model it's a beat on the last shot. `page_closed`, `pages_gathered`,
## `book_shut`, `ascend_heard` for the tests.
const END_STILL := 0.6
const END_GATHER := 1.6
const END_SHUT := 0.75
const END_RISE := 2.2
const END_AFTER := 0.45
const END_SECS := END_STILL + END_GATHER + END_SHUT + END_RISE + END_AFTER
## How loud each is against the duel's other effects (dB), and how far off
## its own pitch the second riffle is played.
const GATHER_DB := 1.0
const THUD_DB := 2.0
const SHUT_DB := -1.0
const ASCEND_DB := 2.0
var page_closed := false
var pages_gathered := 0
var book_shut := false
var ascend_heard := false
var _page_back: PageSwirl


func _page_closes(f: DuelField3D) -> void:
	page_closed = true
	var god := f.summon_standing
	var shot_ok := not _face_seen(FIN_END[0], FIN_END[1], float(FIN_END[2]))
	if shot_ok:
		_home_on(FIN_END)
		f.cam_shot(FIN_END[0], FIN_END[1], 0.0, float(FIN_END[2]), true)
		# (in on her, slowly, through the gathering and the book shutting)
		f.cam_shot((FIN_END[0] as Vector3).lerp(FIN_END[1], 0.1), FIN_END[1] + Vector3(0, 0.3, 0), END_STILL + END_GATHER + END_SHUT, float(FIN_END[2]) - 2.0)
		_cut_at = _t
	_duel_storm_to(0.2, 0.8)
	_wind_to(WIND_HUSH_DB, 0.8)
	if god == null or not is_instance_valid(god):
		await _wait(1.0)
		return
	var anim := DuelField3D._find_anim(god)
	var feet := Vector3(god.position.x, 0.0, god.position.z)
	var yaw := god.rotation.y + 0.12
	var facing := Vector3(sin(yaw), 0.0, cos(yaw))
	var book := feet + Vector3(0, DuelField3D.SUMMON_H * 0.55, 0) + facing * 0.9
	var lamp: OmniLight3D = null
	for c in god.get_children():
		if c is OmniLight3D:
			lamp = c
	# --- the still: her pages coming back down over the Circle
	_page_back = PageSwirl.new()
	_page_back.mode = "fall"
	_page_back.centre = feet
	_page_back.radius = 8.0
	_page_back.top = 6.5
	_page_back.n = [26, 40, 56][clampi(quality, 0, 2)]
	_page_back.col = PAGE_PAPER
	f.world.add_child(_page_back)
	await _wait(END_STILL)
	if _skipping or f != _dir_f or not is_instance_valid(f) or not is_instance_valid(god):
		return
	# --- the gathering
	if anim != null and anim.has_animation("hand_open"):
		anim.speed_scale = clampf(anim.get_animation("hand_open").length / END_GATHER, 0.5, 1.5)
		anim.play("hand_open", 0.3)
		orlanthe_moves.append("hand_open")
	_page_back.gather(book, END_GATHER)
	if Sfx.has_file("page_gather"):
		_snd("page_gather", 0.92, GATHER_DB)
		for after: Array in [[0.35, 1.12, -2.0], [0.9, 0.84, -3.0]]:
			get_tree().create_timer(float(after[0]), false).timeout.connect(func() -> void:
				if not _skipping and not _done:
					_snd("page_flutter", float(after[1]), GATHER_DB + float(after[2])))
	else:
		_snd("page_turn", 1.3, 1.0)
		_snd("shuffle", 0.8, 0.0)
	# (the great ring of runes on the snow drawn in to her feet)
	if _duel_ground != null:
		create_tween().tween_method(func(r: float) -> void:
			_duel_ground.set_shader_parameter("ring", Vector4(feet.x, feet.z, r, 1.0)), PAGE_GREAT_RING, 0.9, END_GATHER).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	var lamp_was := lamp.light_energy if lamp != null else 0.0
	if lamp != null:
		create_tween().tween_property(lamp, "light_energy", maxf(lamp_was, 2.6) * 2.2, END_GATHER).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	f.rise(feet, PAGE_PAPER, int(30 * DuelField3D.fx_scale()), END_GATHER, 3.0)
	await _wait(END_GATHER)
	pages_gathered = _page_back.gathered if is_instance_valid(_page_back) else 0
	if _skipping or f != _dir_f or not is_instance_valid(f) or not is_instance_valid(god):
		return
	# --- the book shut (her free hand up to the sky with it, her "victory":
	# seen from behind Bram her "gaze_up" is a nod; she goes up with it raised)
	book_shut = true
	if anim != null and anim.has_animation("victory"):
		anim.speed_scale = 1.0
		anim.play("victory", 0.25)
		orlanthe_moves.append("victory")
	if Sfx.has_file("book_shut"):
		_snd("book_thud", 0.9, THUD_DB)
		_snd("book_shut", 1.0, SHUT_DB)
	else:
		_snd("summon_boom", 0.6, -4.0)
	if Music.stinger("white_sky_after", false):
		after_music = true
	Haptics.kind(Haptics.HEAVY)
	f.flash_sprite(book, PAGE_PAPER, 3.0, 0.45)
	f.flash_light(book, PAGE_PAPER, 11.0, 0.7, 16.0)
	_wash(PAGE_PAPER, 0.28, 0.6)
	f.cam_shake(7.0)
	f.cam_punch(0.03)
	_seal_ring(f, feet + Vector3(0, 0.14, 0), Vector3.UP, PAGE_PAPER, 0.5, 24.0, 1.3)
	_seal_ring(f, feet + Vector3(0, 0.1, 0), Vector3.UP, PAGE_LIGHT, 0.3, 13.0, 0.9)
	f.floor_wave(feet + Vector3(0, 0.12, 0), PAGE_PAPER, 20.0, 1.2)
	var snow := DuelStrikeFX.emit(f, feet + Vector3(0, 0.15, 0), {"amount": int(90 * DuelField3D.fx_scale()), "life": 1.2, "speed": [2.5, 6.5],
		"dir": Vector3(1, 0.2, 0), "spread": 180.0, "gravity": Vector3(0, -2.6, 0), "damp": [1.0, 2.2], "tex": "glow", "blend": "mix",
		"size": 0.3, "grow": "grow", "shape": "sphere", "radius": 1.1, "cols": [Color(0.92, 0.95, 1.0, 0.6), Color(0.85, 0.9, 1.0, 0.0)]})
	if snow != null:
		snow.flatness = 0.85
	if _duel_ground != null:
		_duel_ground.set_shader_parameter("ring", Vector4(0.0, 0.0, 0.0, 0.0))
	# the ice round the Circle takes the light as it passes, rings, and goes dark
	for mi in _duel_ice:
		if is_instance_valid(mi):
			var m3 := mi as MeshInstance3D
			var was = m3.get_instance_shader_parameter("glow")
			var from := float(was) if was != null else 1.0
			var gt := create_tween()
			gt.tween_interval(clampf(m3.position.length() / 24.0, 0.0, 1.2))
			# (it's still lit from the Last Page's blow, three times itself: a
			# little brighter as the ring passes, then down to less than it began)
			gt.tween_method(func(v: float) -> void:
				if is_instance_valid(m3):
					m3.set_instance_shader_parameter("glow", v), from, maxf(from, 1.0) * 1.35, 0.18)
			gt.tween_method(func(v: float) -> void:
				if is_instance_valid(m3):
					m3.set_instance_shader_parameter("glow", v), maxf(from, 1.0) * 1.35, 0.55, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	get_tree().create_timer(0.45, false).timeout.connect(func() -> void:
		if not _skipping and not _done:
			_snd("ice_ring", 0.8, -6.0))
	if lamp != null:
		create_tween().tween_property(lamp, "light_energy", maxf(lamp_was, 2.6), 0.6)
	await _wait(END_SHUT)
	if _skipping or f != _dir_f or not is_instance_valid(f) or not is_instance_valid(god):
		return
	# --- her going
	if shot_ok:
		# (the camera's eyes up the light after her, the lens opening)
		var from_pos: Vector3 = (FIN_END[0] as Vector3).lerp(FIN_END[1], 0.1)
		f.cam_shot(from_pos + Vector3(0.0, -0.25, 0.4), Vector3(feet.x * 0.5, 9.5, feet.z), END_RISE + 0.3, float(FIN_END[2]) + 8.0)
	_page_departs(f, END_RISE)
	# (30 November, night: one page of her book left behind, his name on it,
	# coming down out of her light towards him as she goes: _leaf_falls)
	var eye: Vector3 = (FIN_END[0] as Vector3).lerp(FIN_END[1], 0.1) + Vector3(0.0, -0.25, 0.4)
	var gaze := (Vector3(feet.x * 0.5, 9.5, feet.z) - eye).normalized()
	get_tree().create_timer(END_RISE * LEAF_FALL_AT, false).timeout.connect(func() -> void:
		if not page_in_hand and not _skipping and not _done and f == _dir_f and is_instance_valid(f):
			_leaf_falls(f, feet + Vector3(0.5, 9.0, 0.6), eye + gaze * 2.0 + Vector3(-0.1, -0.2, 0.0), END_RISE * (1.0 - LEAF_FALL_AT) + 0.35))
	await _wait(END_RISE)
	if _skipping or f != _dir_f or not is_instance_valid(f):
		return
	# where she goes into the tear: the sky's colours flare and it closes a
	# little after her; the light she came down goes out; thunder, far off
	if _duel_sky != null:
		var at := create_tween()
		at.tween_method(func(v: float) -> void: _duel_sky.set_shader_parameter("aurora", v), 1.5, 2.6, 0.15)
		at.tween_method(func(v: float) -> void: _duel_sky.set_shader_parameter("aurora", v), 2.6, 0.9, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		var tt := create_tween()
		tt.tween_method(func(v: float) -> void: _duel_sky.set_shader_parameter("tear_open", v), 1.25, 1.6, 0.12)
		tt.tween_method(func(v: float) -> void: _duel_sky.set_shader_parameter("tear_open", v), 1.6, 1.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	f.impact_glow(0.6)
	_wash(PAGE_PAPER, 0.3, 0.9)
	if is_instance_valid(_page_beam):
		create_tween().tween_method(func(v: float) -> void:
			if is_instance_valid(_page_beam):
				(_page_beam.material_override as ShaderMaterial).set_shader_parameter("k", v), PAGE_BEAM * 3.4, 0.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	get_tree().create_timer(0.35, false).timeout.connect(func() -> void:
		if not _skipping and not _done:
			_snd("hunter_thunder" if Sfx.has_file("hunter_thunder") else "thunder_far", 0.62, -9.0))
	await _wait(END_AFTER)


## Orlanthe's own move at the end of Bram's duel (29 November, Gary: "When the
## summon appears in brams battle it doesn't actually do anything?"): she
## turns on the pack and rises off the snow, her seal gathering, then casts
## it: a beam of her light to each hound still standing and a seal closing
## over each; the wave of light and the breaking follow (_finale). Without
## her model (the tests' drawn stand-in) it's only a beat.
##
## (30 November, Gary: "Can we do something about the summon animation I
## want it still more dramatic". Until then all of it was played in 2.2 s in
## the wide over the Circle from the pack's flank, where she's a small
## figure at the edge of the picture: a glyph under her, a glow in her
## hands, three thin beams.) Now, in three parts, FIN_CAST_SECS in all:
##
##   The hush (FIN_HUSH). Cut in close on her from straight in front, level
##   with her heart, from just over the hunter's hood (SEAL_AXIS; Bram is
##   wholly behind her from there, _behind_page, or _seal_close's low shot
##   from the pack's row is used). She turns on the hunter and rises
##   FIN_CAST_LIFT off the snow. The night
##   holds its breath for her: the wind drops, the snow all but hangs, the
##   light of the torn sky dims and her own comes up; and every page in the
##   air over the Circle is drawn in behind her into a great turning wheel
##   (PageSwirl.wheel).
##
##   The seal written (FIN_CHARGE). Her seal writes itself in the air behind
##   her, a ring of runes as tall as she is, turning, and a second, small,
##   between her hands, turning the other way; the glyph on the snow under
##   her spreads to the width of the Circle; light comes down out of the
##   sky behind her, through the middle of her seal; lightning walks in
##   across the Shardlands, each strike sooner than the last; the camera
##   moves in on her and the picture begins to shake.
##
##   The cast. Everything stops for a blink (a freeze); the picture cuts to
##   the wide over the Circle; the small seal is thrown at the pack and
##   bursts over it, the great one opens out and is gone, a ring of light
##   stands out from her hands across the Circle, the wheel of pages is flung
##   after it, a beam to each hound and a seal closing over each, the sky
##   torn wider and three bolts down. Then the wall of light (_finale).
##
## Returns as the seals land.
const FIN_CAST_LIFT := 1.1
const FIN_HUSH := 0.9
const FIN_CHARGE := 1.9
const FIN_BEAM_EVERY := 0.11
const FIN_CAST_SECS := 4.3
## How much later than the blow Gary's end music starts (the seal's 2.2 s
## that his piece was cut to, against FIN_CAST_SECS now).
const END_MUSIC_AFTER := FIN_CAST_SECS - 2.2
## Her great seal, across (m), the small one between her hands, and the
## wheel of pages behind her.
const SEAL_GREAT := 7.4
const SEAL_SMALL := 1.7
## The close shot of her seal, from straight in front of her (see
## _orlanthe_casts): [m in front of her, the camera's height, the height
## looked at, the lens], as it starts and as she casts.
const SEAL_AXIS := [[3.8, 3.6, 4.3, 52.0], [3.1, 3.9, 4.6, 48.0]]
const SEAL_WHEEL := 3.3
## How far the sky's light and the air's sink while her seal gathers (of
## themselves), and how bright her own lamp burns (it stands at 2.6).
const SEAL_DIM := 0.5
## (4 December, the critic's fourth review, 1: was 7.5; her pale robe went
## white under it, and stayed white through the cast)
const SEAL_LAMP := 4.2
## The cast itself (the critic's fourth review, 1: the frame of the cast
## burned her out, only the book seen through the white): the flash's light
## at her hands, its sprite, the white over the picture and the glow. They
## were 14, 4.2, 0.5 and 1.2; the blink still reads, and she's seen in it.
const SEAL_CAST_LIGHT := 5.5
const SEAL_CAST_SPRITE := 2.2
const SEAL_CAST_WASH := 0.28
const SEAL_CAST_GLOW := 0.6
## (the tests read them: her moves, how many hounds her seal reached, and
## that it was filmed close on her and the pages were drawn into her wheel)
var orlanthe_moves: Array = []
var orlanthe_sealed := 0
var seal_close := false
var seal_axis := false
var seal_wheel := false
var seal_bolts := 0
## Her seal's sound (29 November, `orlanthe_seal`: a recording Claude found,
## CC0, until Gary makes his own; tools/fit_hunter_sounds.py): how far into
## it its boom is (s), and how loud against the duel.
const SEAL_BOOM_AT := 1.0
const SEAL_DB := 1.0
var seal_heard := false


## A shot close under Orlanthe: [camera, looking at, lens]. From low on the
## snow in front of her (the way she faces, `facing`) and off to one side,
## looking steeply up past her hands to her face: the first of a few places
## round her front with no Totem standing in it or on it, and Bram's face
## nowhere in the picture (empty if there's none). `lift`: how far off the
## snow she stands or will stand. Facing Bram, as she lands, it's from his
## side of her, looking away from him; turned on the pack, for her seal,
## it's from the pack's side, steep enough that Bram, beyond her, is under
## the bottom of the picture.
func _orlanthe_close(f: DuelField3D, god: Node3D, facing: Vector3, lift := 0.0) -> Array:
	var side := facing.cross(Vector3.UP).normalized()
	var feet := Vector3(god.position.x, 0.0, god.position.z)
	var h := DuelField3D.SUMMON_H
	var look := feet + Vector3(0, h * 0.74 + lift, 0)
	var best: Array = []
	var best_n := INF
	for way in [[1.0, 3.1, 0.55], [-1.0, 3.1, 0.55], [1.0, 2.5, 0.5], [-1.0, 2.5, 0.5], [1.0, 3.8, 0.7], [-1.0, 3.8, 0.7], [0.35, 3.4, 0.5], [-0.35, 3.4, 0.5]]:
		var pos: Vector3 = feet + facing * float(way[1]) + side * (2.3 * float(way[0]))
		pos.y = maxf(float(way[2]), duel_height(pos.x, pos.z) + 0.4)
		if _face_seen(pos, look, 52.0) or _in_the_way(pos):
			continue
		# (not standing in a Totem, of either row)
		var near := INF
		for row in [0, 1]:
			if not f.slots.has(row):
				continue
			for i in f.slots[row].size():
				var sl = f.slots[row][i]
				if sl != null and String(sl.card_id) != "" and sl.model != null and is_instance_valid(sl.model) and sl.model.visible:
					var ft := f.foot_world(row, i)
					near = minf(near, Vector2(ft.x - pos.x, ft.z - pos.z).length())
		if near < 1.5:
			continue
		var n := f.in_shot(pos, look)
		if n < best_n - 0.001:
			best_n = n
			best = [pos, look, 52.0]
		if n <= 0.0:
			break
	return best


## The shot close under Orlanthe as her seal gathers, from the pack's side:
## [camera, looking at, lens]. Low on the snow where one of the pack has
## already fallen (its place in their row is empty), or failing that in a gap
## between two of them, a pace behind their row: looking steeply up past her
## hands to her hood, the great seal behind her, steep enough that Bram,
## beyond her, is under the bottom of the picture (_face_seen is asked). Not
## within SEAL_CLEAR of a hound still standing (the first try stood under
## the Warg, and its white flank was half the picture); of those left, the
## one with least of a Totem in it. Empty if there's none.
const SEAL_CLEAR := 2.0

func _seal_close(f: DuelField3D, god: Node3D) -> Array:
	var feet := Vector3(god.position.x, 0.0, god.position.z)
	var look := feet + Vector3(0, DuelField3D.SUMMON_H * 0.74 + FIN_CAST_LIFT + 0.35, 0)
	var standing: Array = []
	var spots: Array = []
	for i in f.slots[1].size():
		var sl = f.slots[1][i]
		var ft := f.foot_world(1, i)
		if sl != null and String(sl.card_id) != "" and sl.model != null and is_instance_valid(sl.model) and sl.model.visible and not bool(sl.dying):
			standing.append(ft)
		elif absf(ft.x - feet.x) > 1.5:
			spots.append(Vector3(ft.x, 0.5, ft.z - 0.3))   # (where one fell)
	var rz: float = DuelField3D.RIVAL_Z
	for gx: float in [1.55, -1.55, 4.6, -4.6]:
		spots.append(Vector3(gx, 0.5, rz - (1.2 if absf(gx) < 3.0 else 0.2)))
	var best: Array = []
	var best_n := INF
	for sp: Vector3 in spots:
		var pos := sp
		pos.y = maxf(pos.y, duel_height(pos.x, pos.z) + 0.4)
		if _face_seen(pos, look, 52.0) or _in_the_way(pos):
			continue
		var near := INF
		for ft: Vector3 in standing:
			near = minf(near, Vector2(ft.x - pos.x, ft.z - pos.z).length())
		if near < SEAL_CLEAR:
			continue
		var n := f.in_shot(pos, look)
		if n < best_n - 0.001:
			best_n = n
			best = [pos, look, 52.0]
		if n <= 0.0:
			break
	return best


## Is Bram wholly behind Orlanthe as seen from `pos`? The straight lines from
## there to his head and to his feet both pass through the middle of her
## (within PAGE_HIDES of her axis, between her hem and her shoulders, lifted
## or standing). A shot from the far side of the Circle may look his way
## only like this: his face is never seen.
const PAGE_HIDES := 0.9

func _behind_page(f: DuelField3D, pos: Vector3) -> bool:
	var god := f.summon_standing
	if god == null or not is_instance_valid(god) or not god.visible:
		return false
	var c := Vector2(god.position.x, god.position.z)
	var a := Vector2(pos.x, pos.z)
	for target: Vector3 in [_bram_head(), Vector3(BRAM_AT.x, 0.2, BRAM_AT.z), _bram_head() + Vector3(0.4, -0.3, 0), _bram_head() + Vector3(-0.4, -0.3, 0)]:
		var ab := Vector2(target.x, target.z) - a
		if ab.length_squared() < 0.01:
			return false
		var t := clampf((c - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		var p := pos.lerp(target, t)
		if Vector2(p.x, p.z).distance_to(c) > PAGE_HIDES or p.y < FIN_CAST_LIFT + 0.5 or p.y > DuelField3D.SUMMON_H - 0.7:
			return false
	return true


## Orlanthe has landed (30 November, Gary: "I want it still more dramatic":
## she came down the light and stood there in the shot from behind Bram, a
## figure in the middle distance). As her feet touch the snow the picture
## cuts in close and low under her, from his side of her, looking up: she
## stands over the whole picture against the torn sky, her hand raised, and
## the camera creeps in on her until her blow lands. A ring of light out
## across the snow from her feet, the snow thrown up off it, and the sky
## answers her with a bolt. `page_landed`, `landed_close` for the tests.
var page_landed := false
var landed_close := false

func _page_landed(f: DuelField3D) -> void:
	var god := f.summon_standing
	if page_landed or god == null or not is_instance_valid(god) or _skipping:
		return
	page_landed = true
	if pale_orlanthe:
		_pale_orlanthe(god)
	var yaw := god.rotation.y + 0.12
	var facing := Vector3(sin(yaw), 0.0, cos(yaw))
	var feet := Vector3(god.position.x, 0.0, god.position.z)
	var c := _orlanthe_close(f, god, facing)
	if not c.is_empty():
		landed_close = true
		_home_on(c)
		f.cam_shot(c[0], c[1], 0.0, float(c[2]), true)
		f.cam_shot((c[0] as Vector3).lerp(c[1], 0.12), (c[1] as Vector3) + Vector3(0, 0.2, 0), 2.4, float(c[2]) - 3.0)
		_cut_at = _t
	_seal_ring(f, feet + Vector3(0, 0.2, 0), Vector3.UP, PAGE_PAPER, 0.6, 12.0, 0.9)
	_seal_ring(f, feet + Vector3(0, 0.12, 0), Vector3.UP, PAGE_LIGHT, 0.3, 7.0, 0.6)
	var snow := DuelStrikeFX.emit(f, feet + Vector3(0, 0.15, 0), {"amount": int(110 * DuelField3D.fx_scale()), "life": 1.1, "speed": [3.5, 8.0],
		"dir": Vector3(1, 0.25, 0), "spread": 180.0, "gravity": Vector3(0, -3.2, 0), "damp": [1.0, 2.2], "tex": "glow", "blend": "mix",
		"size": 0.34, "grow": "grow", "shape": "sphere", "radius": 1.3, "cols": [Color(0.92, 0.95, 1.0, 0.7), Color(0.85, 0.9, 1.0, 0.0)]})
	if snow != null:
		snow.flatness = 0.8
	_sky_flare(0.9, 1)
	Haptics.kind(Haptics.HEAVY)


## (3 December, Gary's yes to the critic's 6: "Orlanthe as your film shows
## her, in every shot". Straight after his film, close under her, she was lit
## in navy and mustard stripes with a dark brown slab of a book: her model is
## metal where Tripo made it so, and that metal gave back the night sky's
## blue and her own gold lamp. As the film has her, pale parchment lit from
## within: her metal ORL_METAL of itself, her own colours glowing ORL_GLOW
## through her (her book lifted with the rest), her lamp warm white, and a
## white light down on her from the column above (ORL_TOP). On her copy of
## the materials only: the model's own are left as they are. `pale_orlanthe`
## false: as before; `orlanthe_paled` for the tests.)
static var pale_orlanthe := true
const ORL_METAL := 0.15
const ORL_GLOW := 0.32
const ORL_GLOW_COL := Color(1.0, 0.95, 0.86)
const ORL_LAMP := Color(1.0, 0.96, 0.9)
const ORL_TOP := 2.2
var orlanthe_paled := false

func _pale_orlanthe(holder: Node3D) -> void:
	for node in holder.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(i)
			if not mat is BaseMaterial3D:
				continue
			var m2 := (mat as BaseMaterial3D).duplicate() as BaseMaterial3D
			m2.metallic *= ORL_METAL
			m2.emission_enabled = true
			m2.emission = ORL_GLOW_COL
			m2.emission_texture = m2.albedo_texture
			m2.emission_energy_multiplier = ORL_GLOW
			mi.set_surface_override_material(i, m2)
	for node in holder.get_children():
		if node is OmniLight3D:
			(node as OmniLight3D).light_color = ORL_LAMP
	var top := OmniLight3D.new()
	top.name = "FromTheColumn"
	top.light_color = Color(1.0, 0.98, 0.95)
	top.light_energy = 0.0
	top.omni_range = 9.0
	top.shadow_enabled = false
	top.position = Vector3(0.0, DuelField3D.SUMMON_H * 1.15, 0.6)
	holder.add_child(top)
	create_tween().tween_property(top, "light_energy", ORL_TOP, 0.4)
	orlanthe_paled = true


## A thin ring of light thrown out from `at`, square on to `axis`, from `r0`
## to `r1` m across its middle over `secs`, fading as it goes. (As
## DuelStrikeFX._ring_pulse, whose ring is made a metre across and scaled
## up: at this size its line was a white tube a metre thick. This one's line
## is SEAL_LINE thick at its widest.)
const SEAL_LINE := 0.09
## Her seal's picture (DuelStrikeFX's textures).
const SEAL_TEX := "page_seal"
## How strong the seal's rings show (were 0.85 and 0.8).
const SEAL_GREAT_A := 0.5
const SEAL_SMALL_A := 0.45
## (the critic's fourth review, 1) the charge's glow at her hands, and the
## light from them (were full, and 5.0)
const SEAL_CHARGE_K := 0.35
const SEAL_FLASH := 2.0
const SEAL_PILLAR_K := 0.55
const SEAL_PILLAR_LIGHT := 1.5

func _seal_ring(f: DuelField3D, at: Vector3, axis: Vector3, col: Color, r0: float, r1: float, secs: float) -> void:
	var r := DuelStrikeFX.ring_mesh(col, 1.0, SEAL_LINE / maxf(r1, 0.1))
	f._fx_parent().add_child(r)
	r.position = at
	if axis.length() > 0.01 and absf(axis.normalized().y) < 0.98:
		r.look_at(at + axis, Vector3.UP)
		r.rotate_object_local(Vector3.RIGHT, PI * 0.5)
	r.scale = Vector3.ONE * r0
	var mat := r.material_override as StandardMaterial3D
	var tw := r.create_tween().set_parallel(true)
	tw.tween_property(r, "scale", Vector3.ONE * r1, secs).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(mat, "albedo_color:a", 0.0, secs).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(r.queue_free)


func _orlanthe_casts(f: DuelField3D, wide: Array = []) -> void:
	var god := f.summon_standing
	if god == null or not is_instance_valid(god):
		if not wide.is_empty():
			_home_on(wide)
			f.cam_shot(wide[0], wide[1], 0.0, float(wide[2]), true)
		await _wait(0.3)
		return
	var anim := DuelField3D._find_anim(god)
	var feet := Vector3(god.position.x, 0.0, god.position.z)
	var aims: Array = []
	for i in f.slots[1].size():
		var s = f.slots[1][i]
		if s == null or String(s.card_id) == "" or s.model == null or not is_instance_valid(s.model) or not s.model.visible:
			continue
		aims.append(f.body_world(1, i))
	var centre := feet + Vector3(0, 0, -4.0)
	if not aims.is_empty():
		centre = Vector3.ZERO
		for p: Vector3 in aims:
			centre += p
		centre /= float(aims.size())
	# --- the hush: round on them, up off the snow, close under her
	# (30 November: she turns on the hunter, straight down the middle of the
	# Circle, with its pack between them, not on the middle of what's left of
	# the pack: with two hounds left on one side she stood half turned away
	# from both the close shot and the wide)
	var d := Vector3(_hunter_at.x - feet.x, 0.0, _hunter_at.z - feet.z)
	var facing := d.normalized() if d.length() > 0.1 else Vector3.FORWARD
	var tw := create_tween().set_parallel(true)
	if d.length() > 0.1:
		var yaw := god.rotation.y + wrapf(atan2(d.x, d.z) - 0.12 - god.rotation.y, -PI, PI)
		tw.tween_property(god, "rotation:y", yaw, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(god, "position:y", FIN_CAST_LIFT, FIN_HUSH + 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	f.rise(feet, PAGE_LIGHT, int(40 * DuelField3D.fx_scale()), 1.4, 2.4)
	# Close on her from straight in front, level with her heart: from just
	# over the hunter's hood, down the middle of the Circle (SEAL_AXIS: how
	# far in front of her, how high, the height looked at, the lens; at the
	# start and at the cast). Her empty hood, the book held to her, her hand
	# raised, the great seal standing behind her like a halo. It looks Bram's
	# way: used only while he's wholly behind her (_behind_page), as the wide
	# from over the hunter is. (The first try, low on the snow in the pack's
	# row, looked up at her so steeply that her hood was hidden behind her
	# own chest: a mound of pages with a fist on top. _seal_close is what's
	# left of it, for when this can't be used.)
	var side := facing.cross(Vector3.UP).normalized()
	var a0: Array = SEAL_AXIS[0]
	var a1: Array = SEAL_AXIS[1]
	var c0 := feet + facing * float(a0[0]) + side * 0.25 + Vector3(0, float(a0[1]), 0)
	var c1 := feet + facing * float(a1[0]) + side * 0.2 + Vector3(0, float(a1[1]), 0)
	var close: Array = []
	if _behind_page(f, c0) and _behind_page(f, c1) and not _in_the_way(c0) and not _in_the_way(c1):
		close = [c0, feet + Vector3(0, float(a0[2]), 0), float(a0[3])]
		seal_axis = true
	if not close.is_empty():
		seal_close = true
		_home_on(close)
		f.cam_shot(close[0], close[1], 0.0, float(close[2]), true)
		# (and in on her through all of it, to the cast)
		f.cam_shot(c1, feet + Vector3(0, float(a1[2]), 0), FIN_HUSH + FIN_CHARGE + 0.3, float(a1[3]))
	else:
		close = _seal_close(f, god)
	if not close.is_empty() and not seal_axis:
		seal_close = true
		_home_on(close)
		f.cam_shot(close[0], close[1], 0.0, float(close[2]), true)
		# (and climbing in on her through all of it, to the cast)
		var up_in: Vector3 = (close[0] as Vector3).lerp(close[1], 0.2) + Vector3(0, 0.35, 0)
		f.cam_shot(up_in, (close[1] as Vector3) + Vector3(0, 0.25, 0), FIN_HUSH + FIN_CHARGE + 0.3, float(close[2]) - 5.0)
	elif close.is_empty() and not wide.is_empty():
		_home_on(wide)
		f.cam_shot(wide[0], wide[1], 0.0, float(wide[2]), true)
	_cut_at = _t
	# the night holds its breath: the wind and the snow, the sky's light
	_wind_to(WIND_HUSH_DB, FIN_HUSH * 0.7)
	_duel_storm_to(0.14, FIN_HUSH * 0.7)
	var sun_was := f.sun.light_energy
	var amb_was := f._env.ambient_light_energy
	var dim := create_tween().set_parallel(true)
	dim.tween_property(f.sun, "light_energy", DUEL_KEY * SEAL_DIM, FIN_HUSH).set_trans(Tween.TRANS_SINE)
	dim.tween_property(f._env, "ambient_light_energy", DUEL_AMBIENT * SEAL_DIM, FIN_HUSH).set_trans(Tween.TRANS_SINE)
	var lamp: OmniLight3D = null
	for c in god.get_children():
		if c is OmniLight3D:
			lamp = c
	var lamp_was := lamp.light_energy if lamp != null else 0.0
	if lamp != null:
		create_tween().tween_property(lamp, "light_energy", SEAL_LAMP, FIN_HUSH + FIN_CHARGE).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	# every page in the air drawn in behind her, into a wheel
	var back := feet - facing * 1.25 + Vector3(0, DuelField3D.SUMMON_H * 0.6 + FIN_CAST_LIFT, 0)
	if _page_fall != null and is_instance_valid(_page_fall):
		_page_fall.wheel(back, facing, SEAL_WHEEL)
		seal_wheel = true
		_snd("page_turn", 1.25, 2.0)
		get_tree().create_timer(0.3, false).timeout.connect(func() -> void:
			if not _skipping:
				_snd("page_turn", 1.0, 0.0))
	Haptics.kind(Haptics.LONG)
	var hands := func() -> Vector3:
		var yaw2 := god.rotation.y + 0.12
		return god.position + Vector3(0, DuelField3D.SUMMON_H * 0.55, 0) + Vector3(sin(yaw2), 0, cos(yaw2)) * 0.9
	if anim != null and anim.has_animation("seal_charge"):
		# (her gathering stretched to fill the hush and the writing)
		anim.speed_scale = clampf(anim.get_animation("seal_charge").length / (FIN_HUSH + FIN_CHARGE), 0.35, 1.0)
		anim.play("seal_charge", 0.3)
		orlanthe_moves.append("seal_charge")
	await _wait(FIN_HUSH)
	if _skipping or not is_instance_valid(god):
		return
	# --- the seal written
	var yaw_f := atan2(facing.x, facing.z)
	# (3 December, Gary's yes to the critic's 7: written in runes, as the ring
	# on the stone in his film is; it was the rune ring, tick marks like a
	# clock's face)
	var great := DuelStrikeFX.floor_disc(f, Vector3.ZERO, PAGE_PAPER, SEAL_TEX, SEAL_GREAT)
	great.position = back - facing * 0.25
	great.rotation = Vector3(0.0, yaw_f, 0.0)
	great.scale = Vector3.ONE * 0.12
	var great_m := great.material_override as StandardMaterial3D
	great_m.albedo_color.a = 0.0
	var gt := great.create_tween().set_parallel(true)
	gt.tween_property(great, "scale", Vector3.ONE, FIN_CHARGE * 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# (the critic's third review, 4: held down, so she's seen through her runes)
	gt.tween_property(great_m, "albedo_color:a", SEAL_GREAT_A, FIN_CHARGE * 0.35)
	gt.tween_property(great, "rotation:z", 2.4, FIN_CHARGE + 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	var small := DuelStrikeFX.floor_disc(f, Vector3.ZERO, PAGE_LIGHT, SEAL_TEX, SEAL_SMALL)
	small.position = hands.call() + facing * 0.55
	small.rotation = Vector3(0.0, yaw_f, 0.0)
	small.scale = Vector3.ONE * 0.1
	var small_m := small.material_override as StandardMaterial3D
	small_m.albedo_color.a = 0.0
	var smt := small.create_tween().set_parallel(true)
	smt.tween_property(small, "scale", Vector3.ONE, FIN_CHARGE * 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	smt.tween_property(small_m, "albedo_color:a", SEAL_SMALL_A, FIN_CHARGE * 0.3)
	smt.tween_property(small, "rotation:z", -5.0, FIN_CHARGE + 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	# the glyph on the snow, out to the width of the Circle
	DuelStrikeFX.cast_sigil(f, feet + Vector3(0, 0.05, 0), PAGE_PAPER, 9.5, FIN_CHARGE + 0.9)
	var ch := DuelStrikeFX.charge(f, {"col": PAGE_LIGHT, "hot": PAGE_PAPER}, hands.call(), feet, FIN_CHARGE)
	# (4 December, the critic's fourth review, 1: her seal still burned her
	# out, her hood, book and hand lost in one white blaze. The charge's glow
	# at her hands (drawn over everything, added on) and the light from them
	# held down, so she's seen through it while the runes turn round her)
	if ch != null and ch.glow != null and ch.glow.material_override is StandardMaterial3D:
		var gm := ch.glow.material_override as StandardMaterial3D
		gm.albedo_color = Color(gm.albedo_color.r * SEAL_CHARGE_K, gm.albedo_color.g * SEAL_CHARGE_K, gm.albedo_color.b * SEAL_CHARGE_K, gm.albedo_color.a)
	# (light drawn down out of the sky behind her, through the middle of
	# her seal: behind her, so it's round her and not across her hood)
	# (the critic's fourth review, 1: narrower and dimmer, and its own light on
	# her back from behind (6.0) held down: her pale robe went white in it)
	f.pillar(feet - facing * 1.25, PAGE_LIGHT * Color(SEAL_PILLAR_K, SEAL_PILLAR_K, SEAL_PILLAR_K, 1.0), 30.0, 0.55, FIN_CHARGE + 0.2, SEAL_PILLAR_LIGHT)
	f.flash_light(hands.call(), PAGE_PAPER, SEAL_FLASH, FIN_CHARGE, 9.0)
	var release := 0.25
	if anim != null and anim.has_animation("seal_cast"):
		release = anim.get_animation("seal_cast").length * 0.45
	# lightning walking in behind her, each strike sooner than the last, and
	# the picture beginning to shake
	for at_k: float in [0.12, 0.42, 0.64, 0.8, 0.92]:
		get_tree().create_timer(FIN_CHARGE * at_k, false).timeout.connect(func() -> void:
			if _skipping or _done or not is_instance_valid(f):
				return
			_bolt()
			seal_bolts += 1
			f.cam_shake(2.0 + 5.0 * at_k)
			var fl := create_tween()
			fl.tween_property(f.sun, "light_energy", DUEL_KEY * (SEAL_DIM + 0.55), 0.05)
			fl.tween_property(f.sun, "light_energy", DUEL_KEY * SEAL_DIM, 0.22))
	# (29 November, Gary's yes to "Give Orlanthe's seal its own sound"): her
	# seal's sound, its whir rising as it gathers and its boom as she casts,
	# started so the boom lands on the cast (SEAL_BOOM_AT into the file);
	# without the file, the astral cast as before
	var own_seal := Sfx.has_file("orlanthe_seal")
	if own_seal:
		var lead := maxf(0.0, FIN_CHARGE + release - SEAL_BOOM_AT)
		get_tree().create_timer(lead, false).timeout.connect(func() -> void:
			if not _skipping:
				_snd("orlanthe_seal", 1.0, SEAL_DB)
				seal_heard = true)
	else:
		_snd("cast_astral", 0.85, -2.0)
	await _wait(FIN_CHARGE)
	if _skipping:
		return
	# --- and cast
	if anim != null and anim.has_animation("seal_cast"):
		anim.speed_scale = 1.0
		anim.play("seal_cast", 0.15)
		orlanthe_moves.append("seal_cast")
	await _wait(release)
	if ch != null and is_instance_valid(ch):
		ch.end()
	if _skipping or not is_instance_valid(f):
		return
	var from: Vector3 = hands.call()
	# everything stops for a blink, and it's the wide over the Circle
	if not wide.is_empty():
		_home_on(wide)
		f.cam_shot(wide[0], wide[1], 0.0, float(wide[2]), true)
		f.cam_shot((wide[0] as Vector3).lerp(wide[1], 0.08), wide[1], FIN_PACK_SECS + 1.6, float(wide[2]) - 2.0)
		_cut_at = _t
	_slow_now(0.08, 0.14, 0.32)
	_wash(PAGE_PAPER, SEAL_CAST_WASH, 0.7)
	f.flash_light(from, PAGE_PAPER, SEAL_CAST_LIGHT, 0.6, 18.0)
	f.flash_sprite(from + facing * 0.6, PAGE_PAPER, SEAL_CAST_SPRITE, 0.4)
	f.impact_glow(SEAL_CAST_GLOW)
	f.cam_shake(20.0)
	f.cam_punch(0.07)
	_sky_flare(1.6, 3)
	# (the night lets its breath go)
	create_tween().tween_property(f._env, "ambient_light_energy", amb_was, 0.5)
	_wind_to(WIND_DB + 3.0, 0.3)
	_duel_storm_to(1.8, 0.2)
	if lamp != null:
		create_tween().tween_property(lamp, "light_energy", maxf(lamp_was, 3.2), 0.8)
	if not own_seal:
		_snd("cast_astral", 1.0, 0.0)
	_snd("summon_boom", 0.85, -3.0)
	Haptics.kind(Haptics.HEAVY)
	# the small seal thrown out over the pack, laid flat above it and spread
	# to cover all of it (seen from the Circle's flank as a great ring of
	# runes over their heads) before a seal closes on each; the great one
	# opens out and is gone; rings of light out from her hands, across the
	# Circle and standing
	var over_pack := centre + Vector3(0, 2.3, 0)
	var st := small.create_tween().set_parallel(true)
	st.tween_property(small, "position", over_pack, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	st.tween_property(small, "rotation:x", -PI * 0.5, 0.3).set_trans(Tween.TRANS_SINE)
	st.tween_property(small, "scale", Vector3.ONE * 4.2, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	st.tween_property(small_m, "albedo_color:a", 0.0, 0.35).set_delay(0.55)
	st.chain().tween_callback(small.queue_free)
	var go := great.create_tween().set_parallel(true)
	go.tween_property(great, "scale", Vector3.ONE * 1.9, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	go.tween_property(great_m, "albedo_color:a", 0.0, 0.5)
	go.chain().tween_callback(great.queue_free)
	_seal_ring(f, from, Vector3.UP, PAGE_PAPER, 0.8, 14.0, 0.75)
	_seal_ring(f, from, facing, PAGE_PAPER, 0.8, 11.0, 0.7)
	_seal_ring(f, from + facing * 0.4, facing, PAGE_LIGHT, 0.4, 6.0, 0.5)
	# the wheel of pages flung after it, over the pack
	if _page_fall != null and is_instance_valid(_page_fall):
		_page_fall.blast(back - facing * 2.5)
	var n := 0
	for p: Vector3 in aims:
		var lag := FIN_BEAM_EVERY * n
		n += 1
		get_tree().create_timer(lag, false).timeout.connect(func() -> void:
			if _skipping or not is_instance_valid(f):
				return
			DuelStrikeFX.beam(f, from, p, PAGE_LIGHT, PAGE_PAPER, 2.6, 1.0)
			f.cam_shake(9.0)
			get_tree().create_timer(0.25, false).timeout.connect(func() -> void:
				if not _skipping and is_instance_valid(f):
					DuelStrikeFX.rune_seal(f, p, PAGE_LIGHT)
					f.flash_light(p, PAGE_PAPER, 6.0, 0.4, 6.0)
					orlanthe_sealed += 1))
	await _wait(maxf(0.35, FIN_CAST_SECS - FIN_HUSH - FIN_CHARGE - release - 0.6) + FIN_BEAM_EVERY * n)
	# (the sky's own light back as the wall of light rolls out)
	if is_instance_valid(f):
		create_tween().tween_property(f.sun, "light_energy", sun_was, 0.6)
	# (down to her feet again as the light rolls out)
	if is_instance_valid(god):
		create_tween().tween_property(god, "position:y", 0.0, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		if anim != null and anim.has_animation("idle"):
			get_tree().create_timer(0.4, false).timeout.connect(func() -> void:
				if is_instance_valid(anim):
					anim.play("idle", 0.4))


## Every one of the hunter's Totems still standing breaks as the wall of light
## reaches it (its distance from `at` over FIN_WAVE_SPEED), in the game's own
## way (DuelField3D.crystal_death), tinted with the light. One the duel itself
## has knocked out already (the Last Page's own target, if its blow broke it)
## is left to the duel's screen.
func _wipe_pack(f: DuelField3D, at: Vector3) -> void:
	if f.slots.size() < 2:
		return
	for i in f.slots[1].size():
		var s = f.slots[1][i]
		if s == null or String(s.card_id) == "" or s.model == null or not is_instance_valid(s.model) or not s.model.visible:
			continue
		var foot := f.foot_world(1, i)
		var delay: float = 0.12 + Vector2(foot.x - at.x, foot.z - at.z).length() / FIN_WAVE_SPEED + 0.08 * float(i)
		get_tree().create_timer(delay, false).timeout.connect(_wipe_one.bind(f, i))


func _wipe_one(f: DuelField3D, i: int) -> void:
	if _skipping or _done or f == null or not is_instance_valid(f) or f.slots.size() < 2:
		return
	var s = f.slots[1][i]
	if s == null or String(s.card_id) == "" or bool(s.dying) or s.model == null or not is_instance_valid(s.model):
		return
	# (knocked out by the duel itself: its screen breaks it)
	if is_instance_valid(_screen) and _screen.game != null:
		for t in _screen.game.players[1].totems():
			if t != null and int(t.slot) == i and t.is_knocked_out():
				return
	pack_wiped += 1
	var body := f.body_world(1, i)
	f.play_clip(1, i, "hit")
	f.flash_sprite(body, PAGE_PAPER, 2.8, 0.3)
	f.burst(body, PAGE_PAPER, int(40 * DuelField3D.fx_scale()), 8.0, 0.9, 0.12, 0.6)
	f.crystal_death(1, i, "astral", 1.5, func(stage: String) -> void:
		if stage == "crack":
			_snd("shield_block", 1.5, -5.0)
		elif stage == "burst":
			_snd("ko", _rng.randf_range(0.8, 0.95), -2.0 - 1.5 * pack_wiped)
			_snd("ice_shatter", _rng.randf_range(0.9, 1.1), -4.0)
			Haptics.kind(Haptics.BLOW))
	_snd("cry_hound", _rng.randf_range(0.7, 0.85), -6.0)


## The hound on the ridge, if it's up there as the Last Page's light rolls
## out (_prowl), goes to smoke when the light reaches it. (Until 30 November
## the pack's eyes, in the dark beyond the Circle and along the ridge, went
## out with it, one after another: _put_out_eyes. The eyes are gone.)
func _light_takes_prowler(at: Vector3) -> void:
	var f := _dir_f
	if _prowler != null and is_instance_valid(_prowler) and _prowler.visible:
		var pp := _prowler.position
		var pd := 0.1 + Vector2(pp.x - at.x, pp.z - at.z).length() / FIN_WAVE_SPEED
		get_tree().create_timer(pd, false).timeout.connect(func() -> void:
			if f != null and is_instance_valid(f) and is_instance_valid(_prowler) and _prowler.visible:
				f.burst(_prowler.position + Vector3(0, 0.6, 0), Color(0.8, 0.84, 0.95), int(26 * DuelField3D.fx_scale()), 2.2, 1.2, 0.14, 1.0)
			_prowler_gone())
	elif _prowler != null:
		_prowler_gone()


## The hunter as the light reaches it: its cards torn out of its hand and
## burned, its arm up against the light, driven back a step; then it burns
## away from the hem up (Hunter.burn_away), the hood last, and a last flare
## where the hood was.
func _hunter_burns(f: DuelField3D) -> void:
	var hp := _hunter.position
	var hood := hp + Vector3(0, 2.15 * HUNTER_SCALE, 0)
	var light_from := Vector3(0.0, 2.5, -0.8)
	# (the smoke it trails is put away as the picture comes to it: close on
	# the long lens its soft puffs stood in front of it as pale discs)
	var smoke := _hunter.get_node_or_null("Smoke") as GPUParticles3D
	if smoke != null:
		smoke.emitting = false
		smoke.visible = false
	if fin_rim:
		# (from behind it and to either side, so the light grazes its edges
		# where the camera sees them: from straight behind it lit only its
		# back, and in the stills of 6 December no rim showed)
		var eye := f.cam.global_position if f.cam != null and is_instance_valid(f.cam) else (_cam.global_position if is_instance_valid(_cam) else hp + Vector3(0, 0, 4))
		var away := hp - eye
		away.y = 0.0
		away = away.normalized() if away.length() > 0.01 else Vector3.FORWARD
		var across := away.cross(Vector3.UP).normalized()
		for sd in [-1.0, 1.0]:
			var rl := OmniLight3D.new()
			rl.position = hp + away * FIN_RIM_BACK + across * sd * FIN_RIM_SIDE + Vector3(0, 1.9 * HUNTER_SCALE, 0)
			rl.light_color = FIN_RIM
			rl.omni_range = 4.0
			rl.shadow_enabled = false
			rl.light_volumetric_fog_energy = 0.0   # (no ball of light in the mist behind it)
			rl.light_energy = 0.0
			_hunter.get_parent().add_child(rl)
			var rt := rl.create_tween()
			rt.tween_property(rl, "light_energy", FIN_RIM_E, 0.12)
			rt.tween_interval(0.5)
			rt.tween_property(rl, "light_energy", 0.0, 0.9).set_ease(Tween.EASE_IN_OUT)
			rt.tween_callback(rl.queue_free)
		_wash(FIN_RIM, 0.08, 0.5)
		_hunter.card_light_k = FIN_CARD_LIGHT
	else:
		f.flash_light(hp + Vector3(0, 1.6, 1.2), PAGE_PAPER, 9.0, 1.2, 9.0)
		_wash(PAGE_PAPER, 0.3, 0.6)
	await _wait(0.2)   # (its cards seen whole in its hand first)
	if _skipping or not is_instance_valid(_hunter):
		return
	_hunter.burn_cards(light_from)
	cards_burned = true
	_snd("rite_cast", 0.7, -3.0)
	_snd("cast_fire", 0.8, -4.0)
	await _wait(0.3)
	if _skipping or not is_instance_valid(_hunter):
		return
	# driven back by it: its back bowed away, its hood thrown back and aside,
	# its robe blown out behind it (an arm thrown up, until 30 November)
	if FIN_ARM_UP:
		_hunter.reach_for(hood + Vector3(0.0, 0.25, 1.2), 0.35, "Left")
	else:
		_hunter.recoil(1.0, 0.45)
		_hunter_blast = 1.25
		_hunter.wind(1.25)
	var back := hp + Vector3(0.0, 0.0, -0.55)
	back.y = duel_height(back.x, back.z)
	create_tween().tween_property(_hunter, "position", back, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	f.cam_shake(6.0)
	# (30 November: his hound_whine was played here at 0.55 of its speed, loud,
	# as the hooded figure's own cry: the same slowed whimper he called weird
	# on the rim, from a thing with no voice. It goes without a sound of its
	# own now, under the fire's: hunter_burn follows.)
	await _wait(0.35)
	if _skipping or not is_instance_valid(_hunter):
		return
	# (18 November: Gary's hunter_burn, a roar of fire and wind dying to
	# embers over 2.7 s, for the stand-ins)
	if Sfx.has_file("hunter_burn"):
		_snd("hunter_burn", 1.0, HUNTER_BURN_DB)
	else:
		_snd("cast_fire", 0.6, -2.0)
		_snd("storm_wind", 1.3, -6.0)
	Haptics.kind(Haptics.LONG)
	_hunter.burn_away(FIN_BURN, PAGE_PAPER)
	if fin_rim:
		# (the burning's line is in the world, not on it: sunk without it,
		# the line climbed it twice as fast and it was all but gone half way
		# through, in the stills of 6 December. The line goes down with it.)
		var y_was := _hunter.position.y
		var drop := FIN_SINK * 2.15 * HUNTER_SCALE
		var hm: ShaderMaterial = _hunter._wind_mat
		var o_was = hm.get_shader_parameter("burn_o") if hm != null else null
		create_tween().tween_method(func(k: float) -> void:
			if not is_instance_valid(_hunter):
				return
			_hunter.position.y = y_was - drop * k
			if o_was is Vector3 and hm != null:
				hm.set_shader_parameter("burn_o", (o_was as Vector3) - Vector3(0, drop * k, 0)),
			0.0, 1.0, FIN_BURN).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await _wait(FIN_BURN * 0.92)
	if _skipping or not is_instance_valid(_hunter):
		return
	# the hood, last, flares and is gone
	var top := _hunter.position + Vector3(0, 2.1 * HUNTER_SCALE, 0)
	f.flash_sprite(top, PAGE_PAPER, 2.2, 0.35)
	f.flash_light(top, PAGE_PAPER, 7.0, 0.6, 8.0)
	f.burst(top, Color(0.4, 0.38, 0.4), int(40 * DuelField3D.fx_scale()), 3.0, 1.6, 0.1, 0.4)
	f.burst(top, PAGE_PAPER, int(26 * DuelField3D.fx_scale()), 4.0, 0.8, 0.08, 0.8)
	_snd("ice_shatter", 0.7, -3.0)
	hunter_burned = true
	hunter_gone = true
	# (its node is left up, hidden of itself (Hunter.burn_away), so the ash
	# off it drifts on; the walk out puts it away)
	await _wait(maxf(0.0, FIN_HUNTER_SECS - 0.95 - FIN_BURN * 0.92))


## Orlanthe back up her column of light over `secs`: slowly, then very
## fast (30 November, evening: it was 1.6 s at one pace to 14 m, most of it
## under the white), smaller as she goes, the column narrowing and burning
## brighter round her, her last pages turning up it after her. Heard:
## `page_ascend` (a real recording; the made `ascend` without the file).
## What happens where she goes into the tear is _page_closes's.
## One page of her book, left: it comes down out of her light as she goes,
## swaying, from `from` to `to` (in front of the camera as it looks up after
## her) in `secs`, quick at first and slower as it nears, and sinks on in
## front of the picture as the white comes; his name on it still alight. It's the page that lies in the snow at his feet
## at first light (_signed_dawn).
const LEAF_FALL_AT := 0.2   # of her going's length: when it's let fall
var leaf_fell := false

func _leaf_falls(f: DuelField3D, from: Vector3, to: Vector3, secs: float) -> void:
	var leaf := NameSign.leaf()
	leaf.position = from
	(leaf.material_override as ShaderMaterial).set_shader_parameter("lit", 0.8)
	f.world.add_child(leaf)
	leaf_fell = true
	var side := (to - from).cross(Vector3.UP)
	side = side.normalized() if side.length() > 0.01 else Vector3.RIGHT
	var t := 0.0
	while t < secs + 2.5 and is_instance_valid(leaf) and is_instance_valid(f) and not _skipping:
		await get_tree().process_frame
		if not is_instance_valid(leaf):   # (the duel's field went under the white, and it with it)
			return
		t += get_process_delta_time()
		var k := t / maxf(0.1, secs)
		# (quick while it's far up the light, slower as it nears him; then
		# sinking on slowly in front of the picture as the white takes it)
		var e := 1.0 - pow(1.0 - minf(k, 1.0), 2.0)
		var sway := sin(t * 2.5) * 0.4 * (1.0 - 0.6 * minf(k, 1.0))
		leaf.position = from.lerp(to, e) + side * sway + Vector3(0, absf(cos(t * 2.5)) * 0.14 - maxf(0.0, t - secs) * 0.35, 0)
		# (its face down and towards him, so its writing's the right way round from under it)
		leaf.rotation = Vector3(0.75 + sin(t * 2.5) * 0.32, sin(t * 1.3) * 0.45 - 0.2, cos(t * 2.5) * 0.3)
	if is_instance_valid(leaf):
		leaf.queue_free()


func _page_departs(f: DuelField3D, secs := 1.6) -> void:
	var god := f.summon_standing
	if god == null or not is_instance_valid(god):
		return
	page_departed = true
	var at := Vector3(god.position.x, 0.0, god.position.z)
	# (the pillar stood behind her from where it's filmed, as at her charge:
	# through her middle its two sheets cut her figure with a hard white bar
	# for the first half second, seen in the stills of 30 November)
	var behind := at
	var cam := f.cam
	var par := god.get_parent() as Node3D
	if cam != null and is_instance_valid(cam) and par != null:
		var eye := par.to_local(cam.global_position)
		var away := Vector3(at.x - eye.x, 0.0, at.z - eye.z)
		if away.length() > 0.1:
			behind = at + away.normalized() * 1.4
	f.pillar(behind, PAGE_LIGHT, 44.0, 2.2, secs + 0.4)
	f.flash_light(at + Vector3(0, 3.0, 0), PAGE_PAPER, 10.0, secs, 16.0)
	f.rise(at, PAGE_PAPER, int(70 * DuelField3D.fx_scale()), secs, 3.0)
	if Sfx.has_file("page_ascend"):
		_snd("page_ascend", 1.0, ASCEND_DB)
		ascend_heard = true
	else:
		_snd("ascend", 0.8, -2.0)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(god, "position:y", 34.0, secs).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUART)
	tw.tween_property(god, "scale", Vector3.ONE * 0.5, secs).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	if is_instance_valid(_page_beam):
		tw.tween_method(func(v: float) -> void:
			if is_instance_valid(_page_beam):
				(_page_beam.material_override as ShaderMaterial).set_shader_parameter("k", v), PAGE_BEAM * 2.2, PAGE_BEAM * 3.4, secs * 0.8)
		# (narrower: a thread of light by the time she's gone)
		tw.tween_property(_page_beam, "scale", Vector3(0.3, 1.0, 0.3), secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	# her last pages, turning up the light after her
	var tail := PageSwirl.new()
	tail.mode = "rise"
	tail.centre = at
	tail.radius = 1.5
	tail.top = 18.0
	tail.n = [10, 16, 24][clampi(quality, 0, 2)]
	tail.col = PAGE_PAPER
	tail.once = true
	f.world.add_child(tail)
	tail.speed_up(2.6)


## The burn Gary's hunter goes in (Hunter.burn_away): its own paint
## (albedo_tex, or `tint` alone), cut away by a ragged line that climbs it
## from `y0` to `y1` (world heights: the hem to the top of the hood) as
## `burn` goes from 0 to 1, charred just above the line and glowing along it
## in `edge_col`. Made once.
static var _burn_sh: Shader

static func burn_shader() -> Shader:
	if _burn_sh != null:
		return _burn_sh
	_burn_sh = Shader.new()
	_burn_sh.code = """shader_type spatial;
render_mode cull_disabled;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform bool has_tex = false;
uniform vec4 tint : source_color = vec4(1.0);
uniform float burn = 0.0;
uniform float y0 = 0.0;
uniform float y1 = 2.6;
uniform vec3 edge_col : source_color = vec3(1.0, 0.93, 0.78);
varying vec3 wpos;
float h3(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float n3(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	float a = mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y);
	float b = mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y);
	return mix(a, b, f.z);
}
void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec4 c = has_tex ? texture(albedo_tex, UV) * tint : tint;
	float hk = clamp((wpos.y - y0) / max(y1 - y0, 0.01), 0.0, 1.0);
	float n = n3(wpos * 5.0) * 0.6 + n3(wpos * 13.0) * 0.4;
	float v = hk * 0.78 + n * 0.22;
	float cut = burn * 1.3 - 0.12;
	if (burn > 0.0 && v < cut) { discard; }
	float edge = burn > 0.0 ? 1.0 - smoothstep(0.0, 0.07, v - cut) : 0.0;
	float charred = burn > 0.0 ? 1.0 - smoothstep(0.0, 0.2, v - cut) : 0.0;
	ALBEDO = mix(c.rgb, vec3(0.015, 0.012, 0.012), charred * 0.85);
	ROUGHNESS = 0.92;
	EMISSION = edge_col * edge * edge * 6.0;
}
"""
	return _burn_sh


## The ice breaks (14 November, Gary's yes to "shards near the Circle shatter
## when the Last Page lands"): the nearest of the crystals across the Circle
## from Bram (those the last shot has in its picture; not the great ones)
## burst one after another as the blow runs out to them at SHATTER_WAVE,
## SHATTER_N of them by Gfx.level(). Each: a flash at its heart, its
## splinters thrown up and out and falling (the ice's own material, lit from
## within), a puff of its frost, a stump left standing in the snow; and the
## sound of it, the first few.
const SHATTER_N := [4, 6, 8]
const SHATTER_WAVE := 30.0
const SHATTER_TALL := 7.5
## How many have burst (the tests read it).
var shattered := 0
var _splinter: ArrayMesh


func _shatter_ice(f: DuelField3D) -> void:
	var near: Array = []
	for mi in _duel_ice:
		if not is_instance_valid(mi):
			continue
		var m := mi as MeshInstance3D
		if m.position.z < 4.0 and m.mesh != null and m.mesh.get_aabb().size.y < SHATTER_TALL:
			near.append(m)
	near.sort_custom(func(a: MeshInstance3D, b: MeshInstance3D) -> bool: return a.position.length() < b.position.length())
	var n := mini(int(SHATTER_N[clampi(quality, 0, 2)]), near.size())
	for i in n:
		var m: MeshInstance3D = near[i]
		var wait := 0.1 + maxf(0.0, m.position.length() - 8.0) / SHATTER_WAVE
		get_tree().create_timer(wait, false).timeout.connect(_shatter_one.bind(m, i))


func _shatter_one(m: MeshInstance3D, i: int) -> void:
	var f := _dir_f
	if not is_instance_valid(m) or f == null or not is_instance_valid(f) or f.world == null or _done:
		return
	shattered += 1
	var hgt := m.mesh.get_aabb().size.y
	var mid := m.position + m.basis.y.normalized() * hgt * 0.45
	# a stump left standing
	m.scale = Vector3(1.0, 0.14, 1.0)
	m.set_instance_shader_parameter("glow", 2.0)
	if _splinter == null:
		var r := RandomNumberGenerator.new()
		r.seed = 5
		_splinter = _crystal_mesh(r, 0.34, 0.045, 0)
	var p := GPUParticles3D.new()
	p.amount = maxi(8, int(clampf(hgt * 8.0, 14.0, 36.0) * DuelField3D.fx_scale()))
	p.lifetime = 1.7
	p.one_shot = true
	p.explosiveness = 0.94
	p.emitting = false
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(hgt * 0.09, hgt * 0.4, hgt * 0.09)
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 70.0
	pm.initial_velocity_min = 2.5
	pm.initial_velocity_max = 10.5
	pm.gravity = Vector3(0, -12.0, 0)
	# (each pointing the way it flies: all stood upright, turning on the spot,
	# they hung in the air like a shower of pins)
	pm.particle_flag_align_y = true
	pm.scale_min = 0.45
	pm.scale_max = 1.5
	var cr := Curve.new()
	cr.add_point(Vector2(0.0, 1.0))
	cr.add_point(Vector2(0.65, 1.0))
	cr.add_point(Vector2(1.0, 0.0))
	var ct := CurveTexture.new()
	ct.curve = cr
	pm.scale_curve = ct
	p.process_material = pm
	p.draw_pass_1 = _splinter
	p.material_override = ice_material(quality, true)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.position = mid
	f.world.add_child(p)
	p.emitting = true
	get_tree().create_timer(2.6, false).timeout.connect(p.queue_free)
	f.flash_light(mid, Color(0.7, 0.86, 1.0), 7.0, 0.6, 15.0)
	f.burst(mid, Color(0.86, 0.93, 1.0), int(36 * DuelField3D.fx_scale()), 8.0, 1.0, 0.1, 0.9)
	if i < 3:
		_snd("ice_shatter", _rng.randf_range(0.85, 1.15), -1.0 - 2.5 * i)


## Bram's duel, played (12 November; the note at the top, 5). The duel was
## built under the opening's black (_prepare_duel) and waits; here it's cut
## to and begun. Its two sides are WhiteSkyDuel.Staged players: the hunter's
## plays its turns as written; Bram's waits at each of the player's three
## moves (_ask_move) and makes it when they do. Between the moves it's a
## film, as the watched duel was (8 November, Gary: "Can we make the battle
## more movie like"): every beat the duel's presenter is told of
## (DuelGame.beat) chooses its shot (_on_beat). A Totem called rises in a
## low hero shot; an attack is seen from behind the attacker, and a big blow
## cuts to where it lands, the camera shaken by it; a Totem broken is held
## close; a blow on Bram is seen over his shoulder as he takes it; the black
## bars of a widescreen film over it all (_film_bars), off while the player
## chooses. Every shot is checked against Bram's face (_face_seen): a shot
## that would show it is passed over for the next of its kind, so it's never
## seen. Called down, the Last Page has the picture to itself: over his
## shoulder, low, rising to CLIMAX as it comes down. (The duel's own
## cinematic shots stay off in a film, DuelScreen._filmed: the camera here
## is the film's alone, through DuelField3D.cam_shot, set_home and cam_home.)
const FILM := "white_sky_duel"
## Where the choosing is done from: high over his back, looking down the
## Circle, his row and the pack's one above the other and the hunter beyond
## ([camera, looking at, lens]). From SHOTS[0], lower, his Loomwarden hid the
## Warg behind it and the ring on the hound lay across the Unspent Hour's
## wing.
const PLAY_SHOT := [Vector3(1.2, 8.4, 14.2), Vector3(0.0, 0.4, 0.4), 40.0]
## (2 December, evening, Gary: "Battle thing we need a more zoomed out view
## so the player can actually understand what's happening".) Looked at in
## stills: the choosing was from straight behind him down the Circle's
## middle line, so each Totem of his stood in front of the hound across from
## it (the Loomwarden over the Warg); and between the choosing, the film
## was close shots one after another, an attack's first shot so close on the
## Warg that it was all fur and light. Now a battle's wide, the way a battle
## on television keeps coming back to the whole field: high and round to
## his right, three-quarters on, so the two rows lie across the picture on
## a slant, every hound seen between his Totems, him low on the left and the
## hunter up on the right (BATTLE_WIDE; BATTLE_WIDE_L the same from his left;
## ASK_WIDE the choosing's, everything lifted up the picture clear of his
## hand of cards). Every turn begins on it; the picture comes back out to it
## once a blow has landed (WIDE_AFTER_HIT) and once a Totem has broken; the
## film's idle wide is it; and the hunter's creatures gathering for a blow
## are seen from it, the lens closing on the one that's about to strike
## (_gather_from_wide: who strikes at whom, then the strike close), not from
## a hand's breadth off its fur. `wide_view` false: as it was (the tests'
## before).
static var wide_view := true
## (3 December, Gary's yes to the critic's 8: aimed 0.4 m up, Bram's feet
## stood 0.82 of the way down from the picture's middle, under the film's bar,
## at "Not yet. Not yet." and as his second turn began. Aimed 0.6 m under the
## snow now: his feet 0.67 down, clear of the bar, the hunter's hood 0.7 up.)
const BATTLE_WIDE := [Vector3(7.0, 8.5, 12.5), Vector3(-0.6, -0.6, -1.6), 40.0]
const BATTLE_WIDE_L := [Vector3(-8.0, 8.5, 12.5), Vector3(-0.2, -0.6, -1.6), 40.0]
const ASK_WIDE := [Vector3(7.0, 9.0, 12.5), Vector3(-0.6, -1.4, 0.0), 42.0]
const WIDE_AFTER_HIT := 1.0
const TURN_HOLD_W := 1.3
## The lens a gathering hound is closed on to from the wide, and how much of
## its gathering the closing takes.
const GATHER_LENS := 17.0
const GATHER_ZOOM := 0.55
## (the tests: how many times the picture came out to the wide, and how many
## gatherings were seen from it)
var wides_taken := 0
var gathers_from_wide := 0
var _wide_side := 0
## The duel's establishing shot (29 November): where the camera starts, high
## and far back over his back, and how long it takes down to SHOTS[0].
## `duel_open` false: straight onto SHOTS[0], as before (the tests' before).
const DUEL_OPEN_FROM := [Vector3(4.2, 12.5, 22.0), Vector3(0.0, 0.2, -3.0), 40.0]
const DUEL_OPEN_SECS := 3.2
const DUEL_OPEN_SECS_B := 2.2   # (2 December, evening: brisk)
static var duel_open := true
## The move of his being waited for ("": none), and how long the duel has
## stood waiting for the player in all (not counted against FILM_MAX).
var _asking := ""
var _asked_secs := 0.0
## The hush before the Last Page: on now, and the longest the music stays
## dipped for it if the player never plays the card (s).
var _hushed_for_page := false
const PAGE_HUSH_MAX := 600.0
var _move_go := false
## The Summon's video: playing now, wanted for this play of the Last Page,
## and how many have played (the tests read it).
var _summon_clip := false
var _clip_wanted := false
var summon_clips := 0
var _hand: Control = null
var _ring: MoveRing = null
var _ring_of: DuelTotem = null
var _clip_on := false

func _duel() -> void:
	if _prep == null:
		_prepare_duel()
	_screen = _prep
	_prep = null
	_screen_live = true
	DuelCracks.ice = true   # (8 December: on the snow a hurt Totem's cracks are in the ice, not dark red)
	if is_instance_valid(_hunter_light):
		_hunter_light.queue_free()
	_root.move_child(_screen, _vpc.get_index() + 1)
	if _screen.field != null and _screen.field.vp != null:
		_screen.field.vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	while _screen.game == null:
		await get_tree().process_frame
	_vpc.visible = false
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var f := _screen.field
	if f != null:
		_stage_duellists(f)   # (there already, if the flashes of the fight were shown)
		# (7 December) a blow on his Life lands on him, not in the snow
		# before him: the Warg's charge at the child reaches his back
		if WhiteSkyDuel.shield_first:
			f.life_at[0] = BRAM_AT + SHIELD_LIFE_AT
		_hunter.lower_cards()
		if _bram is Figure3D:
			(_bram as Figure3D).release(0.2)   # (out of the flashes' last stagger)
	_dir_f = f
	ice_sky(1.0)   # (the sky's open over the duel: the ice round the Circle has its colours)
	_film_bars(true)
	var st := {"called": -1.0, "struck": -1.0, "over": false}
	_screen.game.logged.connect(func(t: String, who: int) -> void:
		if who == 0 and is_instance_valid(_bram) and (t.contains(" plays ") or t.contains(" calls ") or t.contains(" sets ") or t.contains(" casts ")):
			if _kneeling and not rose:
				_rise_to_play()   # (up off his knee with it)
			elif not _kneeling and not (_clip_wanted and t.contains("calls down")):
				_act(_bram, "play_card")
		if who == 0 and t.contains("calls down") and t.contains(WhiteSkyDuel.summon_name()) and st.called < 0.0:
			st.called = _t
		# the Last Page's blow landing on the hunter's side
		if st.called >= 0.0 and st.struck < 0.0 and who == 1 and t.contains(" takes "):
			st.struck = _t
			if _dir_f != null and is_instance_valid(_dir_f):
				_dir_f.cam_shake(14.0)
			_last_page_lands()
			_slow(0.3, 0.3, 0.5))
	# (deferred: after the screen's own camera calls for the same beat, its
	# home and its lean, so the film's shot is the one that stands)
	_screen.game.beat.connect(_on_beat, CONNECT_DEFERRED)
	# (24 November) a staged blow setting off across the Circle, and arriving
	_screen.strike_goes.connect(_on_strike_goes)
	_screen.strike_lands.connect(_on_strike_lands)
	_screen.finished.connect(func(_r) -> void: st.over = true)
	# Bram's side waits for the player at each of his three moves
	if not _players.is_empty() and _players[0] != null and "ask" in _players[0]:
		_players[0].ask = _ask_move
	_screen.go()
	_wind_to(WIND_DB, 1.2)   # (the storm's back round the Circle after the hush on the rim)
	_duel_storm_to(1.0, 0.1)
	# (29 November, Gary: "Battle doesn't look very good at the beginning.
	# Make it look better") It opened flat on the director's first wide, out
	# of the white. Now an establishing shot: high and far back over him, the
	# whole Circle lit below, the pack across it and the hunter beyond, the
	# crystals round it; and the camera comes down out of the storm to the
	# first wide behind him as the Circle ignites (DUEL_OPEN_SECS; the
	# director's first cut waits for it).
	var open_secs := _bk(DUEL_OPEN_SECS, DUEL_OPEN_SECS_B)
	if f != null and duel_open:
		f.cam_shot(DUEL_OPEN_FROM[0], DUEL_OPEN_FROM[1], 0.0, float(DUEL_OPEN_FROM[2]), true)
		f.cam_shot(SHOTS[0][0], SHOTS[0][1], open_secs, float(SHOTS[0][2]))
	if f != null:
		_prowl(f)   # (30 November: a hound along the ridge now and then)
	var fade := create_tween()
	fade.tween_interval(WHITE_HOLD)
	if _black.modulate.a > 0.5:
		# (after the caption: out of black)
		_white.modulate.a = 0.0
		fade.tween_property(_black, "modulate:a", 0.0, _bk(1.2, 0.7)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		fade.tween_property(_white, "modulate:a", 0.0, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	var start := _t
	_asked_secs = 0.0
	_cut_at = _t
	_free_at = _t + (open_secs if duel_open else 1.6)
	_wide_i = 0
	while not _skipping and not st.over and _t - start - _asked_secs < FILM_MAX:
		if f != null:
			_hide_plates(f)
		if _bars_fade_at >= 0.0 and _t - _bars_fade_at >= PAGE_BLOOM_OUT * 0.5:
			bars_half_up = (_bars[0] as ColorRect).modulate.a if not _bars.is_empty() else 1.0
			_bars_fade_at = -1.0
		# (14 November, evening) the Summon's own video (DuelScreen.fx_summon):
		# the film's clock stands while it plays, its bars and the picture's
		# shaded corners are off it, a tap skips it, and the Last Page's own
		# shot begins when it's over
		var clip_on := is_instance_valid(_screen) and _screen.summon_clip_on
		if clip_on != _summon_clip:
			_summon_clip = clip_on
			# (8 December, the critic's glitch 1: out of a film led off through
			# the page's light, its bars come up with the picture, under the
			# white as it clears, rather than sliding on black over it)
			var up_with := PAGE_BLOOM_OUT if not clip_on and page_blend and page_bloomed else 0.0
			_film_bars(not clip_on, 0.25, BAR_CLIMAX if not clip_on else 0.0, up_with)
			if _vignette != null:
				_vignette.visible = not clip_on
			# (the storm out from under it: the video has its own sound)
			_wind_to(-60.0 if clip_on else WIND_DB + 3.0, 0.3 if clip_on else 0.6)
			if clip_on:
				summon_clips += 1
				_tapped = false
				_page_bloom_off()   # (8 December: his film has laid the same light under itself)
		if clip_on:
			var dt := get_process_delta_time()
			_asked_secs += dt
			if st.called >= 0.0:
				st.called += dt
			if _tapped:
				_tapped = false
				_skip_summon_clip()
		var clip_over: bool = summon_clips > 0 or (is_instance_valid(_screen) and _screen.summon_clips > 0)
		if f != null and st.called >= 0.0 and not _climax and not clip_on and (not _clip_wanted or clip_over or _t - st.called > 1.5):
			_climax = true
			if _bloom != null and is_instance_valid(_bloom):
				# (the film never came: the light clears off the arrival itself)
				_page_bloom_off(PAGE_BLOOM_OUT)
				_film_bars(true, 0.25, BAR_CLIMAX)
				_wind_to(WIND_DB + 3.0, 0.6)
			_page_arrives()
			_climax_shot()
		# (30 November) as Orlanthe's feet touch the snow: close under her
		if f != null and _climax and not page_landed and f.summon_standing != null and is_instance_valid(f.summon_standing):
			_page_landed(f)
		# (8 December: nor while the Last Page is being called. The calling is
		# five seconds in shots of its own that are moved, not cut to, so
		# 3.8 s after its first a wide of the board cut in over the look up
		# the page's light, a second before his film: the film came in on a
		# picture of nothing in particular)
		if f != null and not _climax and _asking == "" and _t - _cut_at > IDLE_WIDE and not clip_on and not (_shielding or _t < _free_at - 10.0) and not _calling_page:
			_wide_shot()
		# (15 November, evening) after the blow, the end of the duel plays out
		# (_finale: the pack wiped out, the hunter burned away, Orlanthe gone
		# back up its light) before the white
		if st.called >= 0.0 and ((st.struck >= 0.0 and (finale_done or _t - st.struck > FINALE_MAX)) or _t - st.called > 10.0 + FINALE_MAX):
			break
		await get_tree().process_frame
	# (Gary's shot of the last move, to its end: it ends on the white too)
	while _clip_on and not _skipping:
		await get_tree().process_frame
	# (the blow's slow motion run out first: the white comes at the clock's own pace)
	while _slowed and not _skipping:
		await get_tree().process_frame
	_asking = ""
	_drop_hand(0.2)
	_drop_ring()
	_hide_hint()
	# the white: the book opening on the Last Page's blow; the music (Gary's
	# white_sky_duel, its climax looping under the duel) stops dead with it
	# (with his end music, white_sky_end, the climax went out at the blow and
	# that piece has died away by now of itself: _finale)
	var wt := create_tween()
	wt.tween_property(_white, "modulate:a", 1.0, 1.5 if not _skipping else 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await wt.finished
	_dir_f = null
	_film_bars(false, 0.0)
	Music.stop(0.12)
	if _skipping and (end_music or after_music):
		Music.end_stinger(0.2)


# --- the player's three moves (12 November) -----------------------------------
## A tap on the Summon's video: over (the Theora player's; the apps' own
## player takes its taps itself).
func _skip_summon_clip() -> void:
	if not is_instance_valid(_screen):
		return
	for c in _screen.get_children():
		if c is SummonVideo:
			(c as SummonVideo)._done = true


## The Last Page played (14 November: he comes up off his knee, low over
## his shoulder, his line with it, before the move is made and the Summon's
## video takes the whole screen; Gary: "when bram plays the summon we need to
## see the summons video").
##
## (15 November, Gary: "can we make the whole summon process look more
## magical and better". It was a plain shot of his back for a second and a
## half, his video, and then a wide shot in which a wave of light came from
## nowhere: Orlanthe had come down and gone again before its blow landed.)
## Now, in three parts.
##
## The calling, before the video (_call_the_page, LAST_PAGE_FIRST): the card
## leaves his hand as a page of light and climbs over his head, turning; a
## ring of runes writes itself in the snow round his feet; letters lift off
## the snow and pages of light turn up round him in a rising spiral
## (PageSwirl); then the page takes fire, a thread of light goes up from it
## into the tear, the sky answers, and the camera, which has drawn back and
## low behind him, lifts its eyes up the light. The video comes in on that:
## the stars coming down in it are the sky's answer.
##
## The arrival, after it (_page_arrives): the great ring of runes on the
## Circle's snow, a column of light standing in it from the sky, pages
## coming slowly down all over the Circle; Orlanthe comes down the light at
## its own pace (PAGE_DOWN of a duel's) and stays, seen from low behind him
## (CLIMAX_LOW).
##
## The blow (_last_page_lands, as before, and): it lands with Orlanthe
## standing there; every page in the air is flung out over the pack, and the
## hounds are thrown back by it.
## With no video (Summon videos Off in Options) the calling and the arrival
## are played all the same, one after the other.
const LAST_PAGE_FIRST := 3.6
## How long he has, coming up off his knee, for his word to the hunter
## before the page is called, and how long before the calling his arm starts
## up with the card.
const RISE_WORD := 1.4
const RISE_CARD_LEAD := 0.35
const PAGE_LIGHT := Color(0.86, 0.91, 1.0)
const PAGE_PAPER := Color(1.0, 0.93, 0.78)
const PAGE_RING := 2.3
const PAGE_GREAT_RING := 4.6
const PAGE_DOWN := 0.75
## The column of light it comes down: how bright (ShardSet.shaft's k; at
## 0.85 and half as wide again it was a white wall across the middle of the
## picture, and nothing of what stood in it could be seen).
const PAGE_BEAM := 0.42
const CLIMAX_LOW := [Vector3(2.0, 1.0, 12.2), Vector3(0.0, 3.5, -0.8), 48.0]
## What the tests read: the calling played, the arrival played, the pages
## flung out at the blow, the Summon standing when it landed.
var page_called := false
var page_arrived := false
var page_blown := false
var page_stood := false
var _page_card: Node3D
var _page_swirl: PageSwirl
var _page_fall: PageSwirl
var _page_beam: MeshInstance3D

## The storm back at once, harder than before, as the page turns (the hush
## before the Last Page is over).
func _storm_back() -> void:
	if not _hushed_for_page:
		return
	_hushed_for_page = false
	_wind_to(WIND_DB + 3.0, 0.4)
	_duel_storm_to(1.35, 0.4)
	Music.duck(0.6, 7.0)   # (the music back up: a dip that ends now)


## The hooded figure speaks, once (CLAIM_SAY). The picture cuts across the
## Circle to it, over its pack on the long lens (the film's own shot of it,
## _on_hunter), its cards raised, and creeps in; the hush before the Last
## Page holds; it lowers its cards from in front of its hood
## (Hunter.part_cards); its words come up with no name over them, and its
## voice with them when Gary has recorded it. Then its cards go back up,
## the storm comes back and Bram answers (_before_summon_clip).
func _hunter_claims() -> void:
	var f := _dir_f
	if claimed or f == null or not is_instance_valid(f) or _skipping or not is_instance_valid(_hunter) or not _hunter.visible:
		return
	claimed = true
	claimed_before_signing = sign_begun == 0
	# (its raised fan stands right across its hood from here, and it would
	# speak from behind its cards: it lowers them as the picture reaches it,
	# its empty hood clear against the storm, and raises them again after)
	_hunter.part_cards(1.0, CLAIM_CARDS_DOWN)
	var c := _pick([_on_hunter(19.0, 0.35), _on_hunter(19.0)])
	if not c.is_empty():
		_take(c, 0.0, CLAIM_MIN + 0.6)
		f.cam_shot((c[0] as Vector3).lerp(c[1], 0.1), c[1], CLAIM_MIN + CLAIM_AFTER + 1.4, float(c[2]) - 2.0)
	await _wait(CLAIM_CARDS_DOWN)
	if not _skipping:
		var host: Node = w if w != null else self
		var text := CLAIM_SAY
		var secs := VoiceLines.play(host, CLAIM_WHO, text)
		claim_voice = secs
		await _ov.say("", text, secs if secs > 0.0 else CLAIM_MIN, true, true, 1 if secs > 0.0 else 0, CineOverlay.read_secs(text) if secs > 0.0 else 0.0, Callable(), true)
		if secs > 0.0:
			VoiceLines.stop(host)
			if not _skipping:
				await _wait(CLAIM_AFTER)
	if is_instance_valid(_hunter):
		_hunter.part_cards(0.0, 0.01 if _skipping else 0.9)


## (the Last Page being called, from his word to the hunter to the arrival:
## no idle wide cuts in, _duel; the tests read that none did)
var _calling_page := false
var wides_in_calling := 0

func _before_summon_clip() -> void:
	_calling_page = true
	_clip_wanted = SummonVideo.pick(WhiteSkyDuel.SUMMON) != ""
	# (30 November) the hooded figure's word first, in the hush; then the
	# storm comes back and he answers it as he comes up off his knee
	# (2 December: its word is said before his name is written now,
	# _ask_move; here only if it wasn't, `claim_before_sign` false)
	if not claimed:
		await _hunter_claims()
	_storm_back()
	_move_line(WhiteSkyDuel.PLAY_GATES[-1])   # (not waited)
	var start := _over_bram(Vector3(_hunter_at.x * 0.6, 3.0, -6.0), 40.0, 1.6, 0.7, 0.15)
	if not _face_seen(start[0], start[1], float(start[2])):
		_take(start, 0.0, LAST_PAGE_FIRST + 0.5 + RISE_WORD)
	# (where the calling is placed from: his head as it is now, on his knee,
	# as it always was; he's up by the time it starts)
	var head := _bram_head()
	# (15 November, Gary's yes to 18) up off his knee first, with a word for
	# the hunter across the Circle, "You'll not have him." (_move_line says
	# it); RISE_WORD later the card goes up and the page is called. (Over
	# that came "Write it in my name, then." until 6 December: it's said
	# before the hold now, _decide.)
	if _kneeling and not rose:
		_rise_to_play(RISE_WORD)
	elif is_instance_valid(_bram):
		get_tree().create_timer(RISE_WORD - RISE_CARD_LEAD, false).timeout.connect(func() -> void:
			if is_instance_valid(_bram) and not _skipping and not _done:
				_act(_bram, "play_card"))
	await _wait(RISE_WORD)
	await _call_the_page(start, head)


## The calling (see above): `start` is the shot it begins in, `head` where
## his head is taken to be for placing it.
func _call_the_page(start: Array, head: Vector3) -> void:
	var f := _dir_f
	if f == null or not is_instance_valid(f) or f.world == null or _skipping:
		return
	page_called = true
	var hand := head + Vector3(0.38, 0.1, -0.4)
	if _bram is Figure3D:
		hand = (_bram as Figure3D).bone_pos("RightHand")
	var over := Vector3(BRAM_AT.x + 0.1, head.y + 1.25, BRAM_AT.z - 0.7)
	# the page: up out of his hand, turning, to stand over him
	var page := sigil_card(PAGE_LIGHT, WhiteSkyDuel.SUMMON)
	page.scale = Vector3.ONE * 0.5
	page.position = hand
	page.rotation = Vector3(0.0, 0.0, 0.0)   # (its painting to the camera behind him, at the turn's end as at its start)
	f.world.add_child(page)
	_page_card = page
	var pt := create_tween().set_parallel(true)
	pt.tween_property(page, "position", over, 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	pt.tween_property(page, "scale", Vector3.ONE * 1.25, 1.3).set_trans(Tween.TRANS_SINE)
	pt.tween_property(page, "rotation", Vector3(-0.2, TAU, 0.0), 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	var lamp := OmniLight3D.new()
	lamp.light_color = PAGE_PAPER
	lamp.light_energy = 0.0
	lamp.omni_range = 7.0
	lamp.shadow_enabled = false
	page.add_child(lamp)
	create_tween().tween_property(lamp, "light_energy", 2.2, 1.4)
	# the ring of runes writing itself in the snow round his feet
	_page_ring(BRAM_AT, PAGE_RING, 1.4)
	_snd("circle_draw", 1.15, -3.0)
	# letters off the snow, and pages turning up round him
	# (few, and close in round him: the camera stands a pace behind him, and
	# a ring of them as wide as the runes put great soft discs across the lens)
	f.rise(BRAM_AT + Vector3(0, 0.05, -0.6), PAGE_LIGHT, int(24 * DuelField3D.fx_scale()), 2.6, 0.9)
	_page_swirl = PageSwirl.new()
	_page_swirl.mode = "rise"
	_page_swirl.centre = BRAM_AT
	_page_swirl.radius = PAGE_RING * 0.9
	_page_swirl.top = 7.5
	_page_swirl.n = [18, 28, 38][clampi(quality, 0, 2)]
	_page_swirl.col = PAGE_PAPER
	f.world.add_child(_page_swirl)
	# the camera back and low behind him, its eyes going up the light
	var d := Vector3(0, 0, -1)
	var r := d.cross(Vector3.UP)
	var back := [head - d * 4.4 + r * 1.15 + Vector3(0, -0.55, 0), over + Vector3(0.0, 1.6, -1.2), 46.0]
	if not _face_seen(back[0], back[1], float(back[2])) and not _in_the_way(back[0]):
		_home_on(back)
		f.cam_shot(back[0], back[1], LAST_PAGE_FIRST - 0.2, float(back[2]))
	await _wait(1.7)
	if _skipping or not is_instance_valid(f):
		return
	# the page takes fire: a thread of light up into the tear, and the sky answers
	f.pillar(over, PAGE_LIGHT, 46.0, 1.3, LAST_PAGE_FIRST - 1.7 + 0.8)
	f.flash_light(over, PAGE_LIGHT, 9.0, 1.4, 12.0)
	f.flash_sprite(over, PAGE_PAPER, 2.4, 0.5)
	f.burst(over, PAGE_PAPER, int(50 * DuelField3D.fx_scale()), 5.0, 1.1, 0.1, 0.6)
	_sky_flare(1.2, 0)
	if _duel_sky != null:
		create_tween().tween_method(func(v: float) -> void: _duel_sky.set_shader_parameter("aurora", v), 1.0, 1.35, 0.8)
	_wash(PAGE_LIGHT, 0.3, 0.9)
	_snd("rite_cast", 0.9, -1.0)
	Haptics.kind(Haptics.BLOW)
	var up := [back[0] + Vector3(0.0, -0.1, 0.5), over + Vector3(0.0, 9.0, -3.0), 50.0]
	# (30 November, Gary's yes to "When Orlanthe is called, the camera looks
	# up at the glowing snow streaming off the crystals") the sky's answer
	# runs through the snow blowing off the great crystals' points: it flares
	# in the sky's colours (_plume_flare), and the camera's eyes, going up
	# the light, take in the nearest of them with it (_plume_up)
	_plume_flare(PLUME_FLARE, LAST_PAGE_FIRST)
	var lit := _plume_up(up[0], over + Vector3(0.0, 9.0, -3.0))
	if not lit.is_empty():
		up = [up[0], lit[0], lit[1]]
		plume_looks += 1
		# (where the plume and the light are in its picture: the tests read it)
		plume_seen = [f.seen_from(up[0], up[1], float(up[2]), lit[2]), f.seen_from(up[0], up[1], float(up[2]), over + Vector3(0.0, 4.0, -1.0)), up]
	if not _face_seen(up[0], up[1], float(up[2])) and not _in_the_way(up[0]):
		f.cam_shot(up[0], up[1], LAST_PAGE_FIRST - 1.7, float(up[2]))
	# (8 December) with his film to come: the light it's looking up takes the
	# whole picture over the last of the look up, and the film comes out of it
	if page_blend and _clip_wanted:
		# (his swell is at its height FLOOD_PEAK in: begun that long before
		# the screen is white, which is a little before the light starts to rise)
		var lead := clampf(FLOOD_PEAK - PAGE_BLOOM_IN, 0.0, LAST_PAGE_FIRST - 1.7 - PAGE_BLOOM_IN) if Sfx.has_file("page_flood") else 0.0
		await _wait(LAST_PAGE_FIRST - 1.7 - PAGE_BLOOM_IN - lead)
		if _skipping or not is_instance_valid(f):
			return
		if lead > 0.0:
			_page_flood_sound()
			await _wait(lead)
			if _skipping or not is_instance_valid(f):
				return
		_page_bloom_up()
		await _wait(PAGE_BLOOM_IN)
	else:
		await _wait(LAST_PAGE_FIRST - 1.7)


## (8 December, Gary: "when you sign the card just before the summon movie
## starts can we create a better way to blend into the movie so it feels more
## natural rather then a random cut scene starting".) The calling ended with
## the camera's eyes going up the page's thread of light into the tear, and
## then his film was simply there: another place, cut to. Now the light is
## what takes us there and brings us back:
##   over the last PAGE_BLOOM_IN of the look up, the page's light floods the
##     whole screen (the film's bars going with it), and the storm dies away
##     under it (_page_bloom_up);
##   his film comes up out of that light, picture and sound, over
##     PAGE_FILM_IN (SummonVideo's blend: the apps' own player and the Theora
##     one both);
##   its last PAGE_FILM_OUT, the column of light over the book, goes back up
##     to the same light; and the light clears over PAGE_BLOOM_OUT off the
##     arrival, the column of light standing on the Circle, which has begun
##     under it (the film's own end is a column of light: light to light).
## A tap on the film goes to the light in a quarter of a second and on from
## there. If the film never starts, the light clears when the arrival begins
## without it. With Summon videos Off there's no flood: the calling goes
## straight on to the arrival as before. `page_blend` false: cut to and from
## (the tests' before).
static var page_blend := true
const PAGE_BLOOM := Color(0.93, 0.96, 1.0)
const PAGE_BLOOM_IN := 0.8
const PAGE_FILM_IN := 0.9
const PAGE_FILM_OUT := 0.5
const PAGE_BLOOM_OUT := 0.8
var page_bloomed := false   # (tests) the light took the screen before his film
var flood_heard := false    # (tests) and Gary's swell was played with it
const FLOOD_DB := 0.0
var _bloom: ColorRect

static func page_blend_spec() -> Dictionary:
	if not page_blend:
		return {}
	return {"colour": PAGE_BLOOM, "in": PAGE_FILM_IN, "out": PAGE_FILM_OUT, "after": PAGE_BLOOM_OUT}


func _page_bloom_up() -> void:
	if _root == null or _skipping:
		return
	page_bloomed = true
	if _bloom == null or not is_instance_valid(_bloom):
		_bloom = _rect(PAGE_BLOOM, 0.0)
		_bloom.name = "PageBloom"
	_root.move_child(_bloom, -1)   # (over everything: the bars, his hand, the hint)
	_bloom.visible = true
	var tw := _bloom.create_tween()
	tw.tween_property(_bloom, "modulate:a", 1.0, PAGE_BLOOM_IN).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	# (the bars off under it, so the film's own colour is laid under a clear screen)
	_film_bars(false, PAGE_BLOOM_IN * 0.9)
	_wind_to(-60.0, PAGE_BLOOM_IN)
	_page_flood_sound()


## (8 December, Gary's yes to "a short rising sound under the flood of light
## ... a swell that stops dead as the film's own sound comes in"; his Page
## Flood, made in AI Music Lab and sent that evening.) The game's cut of it
## (tools/fit_page_flood.py: how his piece opens, one glassy note, the F
## above the staff, coming up out of silence twice, the second time stronger)
## is at its height FLOOD_PEAK in and gone a tenth of a second after:
## _call_the_page starts it so that its height is the screen going white.
## The film's own sound then comes up on a low E, a semitone under it. With
## no file: nothing, the storm dying away is all that's heard.
const FLOOD_PEAK := 1.08
var _flood_played := false

func _page_flood_sound() -> void:
	if _flood_played or not Sfx.has_file("page_flood"):
		return
	_flood_played = true
	_snd("page_flood", 1.0, FLOOD_DB)
	flood_heard = true


## The light put away: at once when his film has it (it lays the same colour
## under itself, and clears it when it's over), or cleared over `secs` when
## there's no film after all.
func _page_bloom_off(secs := 0.0) -> void:
	if _bloom == null or not is_instance_valid(_bloom):
		return
	var b := _bloom
	_bloom = null
	if secs <= 0.0:
		b.queue_free()
		return
	var tw := b.create_tween()
	tw.tween_property(b, "modulate:a", 0.0, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(b.queue_free)


## A ring of runes in the duel's snow about `at` (the field's own place),
## `radius` across, written round over `secs` (0: there at once).
func _page_ring(at: Vector3, radius: float, secs: float) -> void:
	if _duel_ground == null:
		return
	_duel_ground.set_shader_parameter("ring", Vector4(at.x, at.z, radius, 1.0))
	_duel_ground.set_shader_parameter("ring_from", Vector2(0.0, 1.0))
	_duel_ground.set_shader_parameter("ring_col", PAGE_LIGHT)
	if secs <= 0.0:
		_duel_ground.set_shader_parameter("ring_sweep", 1.0)
		return
	create_tween().tween_method(func(v: float) -> void:
		_duel_ground.set_shader_parameter("ring_sweep", v), 0.0, 1.0, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## The arrival (see above): the calling's page and its spiral put away, the
## great ring on the Circle, the column of light from the sky, the pages
## coming down. Orlanthe's coming down it is the duel screen's own
## (DuelScreen.fx_summon, at this film's pace, and left standing).
func _page_arrives() -> void:
	var f := _dir_f
	if f == null or not is_instance_valid(f) or f.world == null or _skipping:
		return
	page_arrived = true
	# (3 December, the critic's third review, 4: the arrival cleaned up. The
	# snow streaming off the crystals' points drifted across her close shots
	# as a puff of smoke by her hand: thinned to a breath for her coming)
	_plume_fade(PLUME_HER, 0.6)
	if _page_card != null and is_instance_valid(_page_card):
		_page_card.queue_free()
	_page_card = null
	if _page_swirl != null and is_instance_valid(_page_swirl):
		_page_swirl.queue_free()
	_page_swirl = null
	var at := Vector3(0.0, 0.0, -0.8)
	_page_ring(at, PAGE_GREAT_RING, 0.0)
	_page_beam = ShardSet.shaft(70.0, 4.2, PAGE_LIGHT)
	_page_beam.position = at + Vector3(0, -0.3, 0)
	(_page_beam.material_override as ShaderMaterial).set_shader_parameter("k", 0.0)
	f.world.add_child(_page_beam)
	create_tween().tween_method(func(v: float) -> void:
		if is_instance_valid(_page_beam):
			(_page_beam.material_override as ShaderMaterial).set_shader_parameter("k", v), 0.0, PAGE_BEAM, 0.5).set_trans(Tween.TRANS_SINE)
	_page_fall = PageSwirl.new()
	_page_fall.mode = "fall"
	_page_fall.centre = at
	_page_fall.radius = 9.0
	_page_fall.top = 9.0
	_page_fall.n = [30, 50, 70][clampi(quality, 0, 2)]
	_page_fall.col = PAGE_PAPER
	f.world.add_child(_page_fall)
	f.flash_light(at + Vector3(0, 3.0, 0), PAGE_LIGHT, 8.0, 1.6, 20.0)
	_wash(PAGE_LIGHT, 0.35, 1.0)
	_snd("page_turn", 0.8, 1.0)
	_wind_to(WIND_DB + 1.0, 0.6)


## One of the player's three moves, waited for: called by Bram's side of the
## duel (WhiteSkyDuel.Staged.ask) with the move's name and the action it's
## about to make, and awaited; the action is made when this returns. The
## last blow's shot has its moment first (and Gary's shot of the last move
## its end). Then the picture goes back behind Bram (PLAY_SHOT), the film's
## bars come off, and what's to be done is shown: for a card (the Totem to
## call, the Last Page) his hand comes up along the bottom of the picture as
## paintings alone, no names, costs or numbers, the card to play lifted and
## glowing and the rest dimmed; for the attack a ring of light closes on the
## hound to strike. The instruction is in brackets, by device (HOW_MOVE).
## Nothing else moves the duel on: a tap on the glowing card or the ringed
## hound (or near it: MOVE_NEAR), E or Enter, or A on a controller. Then the
## card flies from his hand, the bars come back and the move plays out,
## filmed (_on_beat), and Gary's shot of it over that when there is one
## (_move_film).
const MOVE_NEAR := 34.0
const MOVE_SETTLE := 0.75
const MOVE_SHOWN := 0.45

## The move waited for now ("": none), and making it without a tap (a key,
## a controller's button; the tests).
func asking() -> String:
	return _asking


## (`pick`: which of a choice of cards; "" the one that's chosen now.)
func play_move(pick := "") -> void:
	if _asking != "":
		_move_pick = pick
		_move_go = true


## (15 November, Gary's yes to "one real choice in Bram's duel: two glowing
## cards, and either works") The first move's cards: both of the two in his
## hand are lifted and glowing, and whichever is tapped is the one called
## (left and right choose between them for a key or a controller's button,
## the chosen one a little higher). What was called (the tests, and his line
## and Gary's own shots of the moves, which are of the Unspent Hour).
var call_picked := ""
var call_offered := 0
var _move_pick := ""
var _hand_lit: Array = []
var _hand_sel := 0


## Morrowen's PAGE_PRICE in the hush before the Last Page: the quiet before
## and after it (s), and that it was said (the tests read it).
const PRICE_BEAT := 0.9
var price_said := false
## (3 December, the critic's 1) Her price over Bram on his knee: low behind
## him and out to his right, the hunter beyond his shoulder raising its
## cards, the lens creeping in through her whole line (PRICE_PUSH s, PRICE_IN
## m nearer, the lens PRICE_LENS_IN narrower), the child's mark in his coat
## lit up to PRICE_GLOW under it. `price_on_him` false: over the board, as
## before (the tests' before). `price_shot_taken` for the tests.
static var price_on_him := true
const PRICE_CAM := Vector3(1.3, 0.8, 3.7)
const PRICE_LOOK := Vector3(0.35, 1.25, -3.0)
const PRICE_LENS := 38.0
const PRICE_LENS_IN := 6.0
const PRICE_IN := 1.4
const PRICE_PUSH := 12.0
const PRICE_GLOW := 0.55
var price_shot_taken := false

func _price_shot() -> bool:
	var f := _dir_f
	var cam := BRAM_AT + PRICE_CAM
	var look := PRICE_LOOK + Vector3(_hunter_at.x * 0.3, 0, 0)
	if f == null or _face_seen(cam, look, PRICE_LENS) or _in_the_way(cam):
		return false
	var to := (look - cam).normalized()
	var near := cam + to * PRICE_IN
	_take([cam, look, PRICE_LENS], 0.0, 3600.0)
	_home_on([near, look, PRICE_LENS - PRICE_LENS_IN])
	f.cam_shot(near, look, PRICE_PUSH, PRICE_LENS - PRICE_LENS_IN)
	price_shot_taken = true
	return true


## (6 December, Gary's "1 yes" to the critic's sign-off review, 1: "Write it
## in my name, then." came six seconds after the player had signed, so Bram
## asked for what had just been done.) It's his decision now, made before the
## deed: straight after the hooded figure's "The child is owed.", the picture
## back on him on his knee where her price was said over him (the hunter
## beyond his shoulder), creeping in, and his line said low (Gary: his take
## is "a quiet line"); then the bars come off, his hand comes up and the
## player signs what he's just offered; then "You'll not have him." as he
## rises with the page (_move_line), and the calling. `decide_before_sign`
## false: as it was, the tests' before. `decided_before_signing`: the tests'.
static var decide_before_sign := true
const DECIDE_BEAT := 0.35   # (the cut back to him, then his word)
const DECIDE_AFTER := 0.45  # (the hush held on him after it)
const DECIDE_IN := 0.6      # (how far into her price's creep in it goes, 0..1)
const DECIDE_PUSH := 5.0
var decided := false
var decided_before_signing := false

func _decide() -> void:
	var f := _dir_f
	if decided or f == null or not is_instance_valid(f) or _skipping:
		return
	decided = true
	decided_before_signing = sign_begun == 0
	# (8 December, night, Gary) "Not yet. Not yet." first, low, on his knee:
	# the creep in runs under both lines, at the pace it had under one
	var more := 0.0
	if not_yet_at_page:
		var secs := _beat_secs("first_loss")
		more = (secs if secs > 0.0 else 1.2 + String(BEAT_LINES.first_loss.say).length() * 0.045) + NOT_YET_PAGE_GAP
	if price_shot_taken:
		var cam := BRAM_AT + PRICE_CAM
		var look := PRICE_LOOK + Vector3(_hunter_at.x * 0.3, 0, 0)
		var to := (look - cam).normalized()
		# (her price's own shot from its start, creeping in again as he speaks:
		# pushed on past where hers ended, he went off the picture's edge and
		# only the hooded figure was left in it)
		var near := cam + to * (PRICE_IN * DECIDE_IN)
		var lens := PRICE_LENS - PRICE_LENS_IN * DECIDE_IN
		_take([cam, look, PRICE_LENS], 0.0, 3600.0)
		_home_on([near, look, lens])
		f.cam_shot(near, look, DECIDE_PUSH + more, lens)
	await _wait(DECIDE_BEAT)
	if not_yet_at_page and not _skipping and _dir_f == f:
		not_yet_page_at = _t
		not_yet_after_claim = claimed
		beat_lines_said.append("first_loss")
		await _say(BEAT_LINES["first_loss"])   # ("Not yet. Not yet.")
		if not _skipping:
			await _wait(NOT_YET_PAGE_GAP)
	if not _skipping:
		await _say(MOVE_LINES[WhiteSkyDuel.PLAY_GATES[-1]])
	if not _skipping:
		await _wait(DECIDE_AFTER)


## The child's mark in his coat brought to `energy` over `secs` (its light,
## MarkGlow). Returns the light, or null if there's none.
func _mark_glow_to(energy: float, secs: float) -> OmniLight3D:
	if not is_instance_valid(_baby):
		return null
	var glow := _baby.get_node_or_null("MarkGlow") as OmniLight3D
	if glow == null:
		return null
	create_tween().tween_property(glow, "light_energy", energy, secs).set_trans(Tween.TRANS_SINE)
	return glow

func _ask_move(gate: String, action: Dictionary, choices: Array = []) -> String:
	if _skipping or _dir_f == null or not is_instance_valid(_dir_f) or not is_instance_valid(_screen):
		return ""
	while (_t < _free_at or _clip_on) and not _skipping:
		await get_tree().process_frame
	if _skipping or _dir_f == null or not is_instance_valid(_dir_f):
		return ""
	# (the last move's line gone first: the overlay holds taps while it's up)
	while _move_line_on and not _skipping:
		await get_tree().process_frame
	_asking = gate
	var coiled_ask := gate == "call" and _coiled
	if coiled_ask:
		call_asked_at = _t
	# (3 December, Gary's yes to the critic's 1) her price said over him on
	# his knee, low behind him, not over the board from up high where he
	# was a dot at the foot of the picture: _price_shot
	var price_first := gate == WhiteSkyDuel.PLAY_GATES[-1] and not price_said and knelt and price_on_him
	if price_first:
		price_first = _price_shot()
	if not price_first:
		_take(ASK_WIDE if wide_view else PLAY_SHOT, 0.9, 3600.0)
	# (2 December: at the Last Page the film's bars stay on through Morrowen's
	# line and the hooded figure's, and come off as his hand comes up)
	var claim_first := claim_before_sign and gate == WhiteSkyDuel.PLAY_GATES[-1] and not claimed
	if not claim_first:
		_film_bars(false, 0.5)
	if gate == WhiteSkyDuel.PLAY_GATES[-1]:
		# (14 November) the last of his Totems but one is down. The night
		# goes still, as it did on the rim before the hunter came: the wind
		# drops, the snow hangs, the music dips, and across the Circle the
		# hunter raises its cards for the end. The Last Page is played into
		# that.
		_wind_to(WIND_HUSH_DB, 1.2)
		_duel_storm_to(0.12, 1.2)
		Music.duck(PAGE_HUSH_MAX, 7.0)
		_hushed_for_page = true
		if is_instance_valid(_hunter):
			_hunter.act("intimidate", 0.35)
			_hunter.raise_cards()
		# (and in the quiet the ice round the Circle can be heard ringing)
		get_tree().create_timer(1.1, false).timeout.connect(func() -> void:
			if _hushed_for_page and not _skipping and not _done:
				_snd("ice_ring", 0.8, -7.0))
	# (the picture back behind him first: his hand came up over the last
	# blow's close shot while the camera was still on its way)
	# (22 December, the critic's 12: less of it with the Warg coiled, where
	# the picture was held behind him for it and is there already)
	await _wait(MOVE_SETTLE - (COIL_SETTLE_LESS if coiled_ask and coil_hold else 0.0))
	# (a line of his over the beat before, said out first: his hand of cards
	# comes up where its words are)
	while _ov != null and _ov.passing and not _skipping:
		await get_tree().process_frame
	if gate == WhiteSkyDuel.PLAY_GATES[-1] and not price_said and not _skipping:
		# (19 November) in the hush, Morrowen says what the Last Page costs,
		# so his "Write it in my name, then." is the answer to it
		price_said = true
		var t0 := _t
		var glow: OmniLight3D = _mark_glow_to(PRICE_GLOW, 1.4) if price_first else null
		await _wait(PRICE_BEAT)
		await _say(PAGE_PRICE)
		await _wait(PRICE_BEAT)
		if glow != null:
			_mark_glow_to(0.15, 1.0)
		if price_first and not claim_first and not _skipping and _dir_f != null and is_instance_valid(_dir_f):
			_take(ASK_WIDE if wide_view else PLAY_SHOT, 0.9, 3600.0)
		_asked_secs += _t - t0   # (the film's clock stands while she speaks)
	if claim_first and not claimed and not _skipping and _dir_f != null and is_instance_valid(_dir_f):
		# (2 December, Gary: "Bram's name needs to probably come after shard
		# hunter said the bits about the child is owed") the hooded figure's
		# word now, in the same hush, before the page is put in his hand to
		# sign: she says what the page costs, it says the child is owed, and
		# his name written is the answer to both. Then back behind him, the
		# bars off, and his hand comes up.
		var t1 := _t
		await _hunter_claims()
		if decide_before_sign and not _skipping:
			await _decide()
		if not _skipping and _dir_f != null and is_instance_valid(_dir_f):
			_take(ASK_WIDE if wide_view else PLAY_SHOT, 0.0, 3600.0)
			_film_bars(false, 0.5)
			await _wait(CLAIM_BACK)
		_asked_secs += _t - t1   # (and while it does)
	elif claim_first:
		_film_bars(false, 0.5)
	if _skipping or _dir_f == null or not is_instance_valid(_dir_f) or not is_instance_valid(_screen):
		_asking = ""
		return ""
	var card: Control = null
	var choosing := false
	if gate == "attack":
		_show_ring(action.get("target"))
		_snd("ward_set", 1.25, -5.0)   # (the mark closing on the hound)
	elif action.get("card") is DuelCard:
		_tapped = false   # (a tap from before his hand: not one on a card)
		card = _show_hand(String((action.card as DuelCard).id), choices)
		choosing = _hand_lit.size() > 1
		if choosing:
			call_offered = _hand_lit.size()
		_snd("card_draw")   # (his hand coming up)
	# (22 December, night, the critic's 16: a tap on one of the two cards made
	# while they're still coming up, the Hour in the picture and glowing for
	# 1.2 s before the other is drawn in and the bracket fades up, is kept:
	# the card it landed on lifts at once, so the tap is seen to have been
	# taken, and it's played the moment both are up, with no instruction put
	# up first. With a Warg crouched in front of them that's when a quick
	# player taps. A key's or a button's press isn't kept: it would play a
	# card the player hadn't been shown the choice of. `keep_early_tap`
	# false: dropped, as it was.)
	var early := false
	if keep_early_tap and choosing:
		var up_by := _t + MOVE_SHOWN + _draw_in
		# (23 December, the critic's 18: played as the second card lands, not
		# MOVE_SHOWN after it, which is the wait for a bracket and a line that
		# a kept tap doesn't show; the tapped card lifted twice as far and
		# the other dimmed; and a second tap changes the choice)
		var land_by := _t + _draw_in
		while _t < up_by and not _skipping and not (early and early_quick and _t >= land_by):
			await get_tree().process_frame
			if _tapped and (early_quick or not early):
				_tapped = false
				var on := _card_at(_tap_at, true) if _tap_at != Vector2.INF else -1
				if on >= 0:
					early = true
					early_tap_kept = true
					early_taps += 1
					_choose_card(on, early_quick)
					_snd("card_lift", 1.1, -4.0)
	else:
		await _wait(MOVE_SHOWN + _draw_in)
	# (just over his hand when it's up; where the walk's and the pick-up's
	# were otherwise)
	if card != null:
		_hint.offset_bottom = -(card.size.y * 0.96 + 14.0)
		_hint.offset_top = _hint.offset_bottom - 60.0
	if not early:
		_show_hint(HOW_MOVE["choose"] if choosing else HOW_MOVE.get(gate, HOW_MOVE["call"]))
	_tapped = false
	_move_go = early
	_move_pick = ""
	while not _skipping:
		await get_tree().process_frame
		_asked_secs += get_process_delta_time()
		# (22 December: the Warg, gathered, growls again while he chooses)
		if gate == "call" and _coiled:
			_coil_bed_tick()
			if _t >= _coil_next:
				_coil_growl()
		if choosing:
			# (a key or a controller: left and right choose between them)
			var turn := int(Input.is_action_just_pressed("move_right")) - int(Input.is_action_just_pressed("move_left"))
			if turn != 0:
				_choose_card(_hand_sel + turn)
		# (30 November, night: the Last Page is signed. A press on it, or the
		# key or the button, begins his name; held to its end, it's played;
		# let go of, the writing's gone and it waits again: _sign_page)
		var signing := hold_to_sign and gate == WhiteSkyDuel.PLAY_GATES[-1] and card != null and is_instance_valid(card)
		if _move_go:
			if choosing and _move_pick != "":
				for i in _hand_lit.size():
					if is_instance_valid(_hand_lit[i]) and String((_hand_lit[i] as PlayCard).id) == _move_pick:
						_choose_card(i)
			if signing:
				# (made without a hand on it, the tests': held down for them)
				_move_go = false
				if await _sign_page(card, 2):
					break
				continue
			break
		if _tapped:
			_tapped = false
			if card != null and not is_instance_valid(card):
				card = null
			if choosing and _tap_at != Vector2.INF:
				var hit := _card_at(_tap_at)
				if hit >= 0:
					_choose_card(hit)
					break
			elif _tap_at == Vector2.INF or _on_move(_tap_at, card):
				if signing and card != null:
					if await _sign_page(card, 1 if _tap_at == Vector2.INF else 0):
						break
					_tapped = false
					if not _skipping:
						_show_hint(HOW_MOVE["sign_on"])
					continue
				break
	_move_go = false
	var picked := ""
	if choosing and _hand_sel >= 0 and _hand_sel < _hand_lit.size() and is_instance_valid(_hand_lit[_hand_sel]):
		card = _hand_lit[_hand_sel]
		picked = String((card as PlayCard).id)
		call_picked = picked
	elif gate == "call" and action.get("card") is DuelCard:
		call_picked = String((action.card as DuelCard).id)
	_hide_hint()
	_asking = ""
	_free_at = _t   # (the move's own shot may cut in at once)
	_cut_at = _t
	# (skipped while it waited: the close has taken his hand away already)
	if card != null and not is_instance_valid(card):
		card = null
	if _skipping:
		_drop_hand(0.0)
		_drop_ring()
		_hint_home()
		return ""
	_film_bars(true, 0.4)
	# (at the Last Page the hush holds to the end of the signing, and a breath
	# on: _before_summon_clip lets the storm back as he answers the hunter)
	if _hushed_for_page and gate != WhiteSkyDuel.PLAY_GATES[-1]:
		_storm_back()
	_move_sound(gate, action)
	var answers := gate == "call" and tap_says_it and (_coiled or (charge_after_blow and WhiteSkyDuel.shield_first and shield_taken and not beat_lines_said.has("charge")))
	_play_hand(card, answers)
	_drop_ring()
	# (22 December: the tap is what answers the Warg: the cut over his
	# shoulder, its spring, "Get back."; and the Totem's called as his word
	# ends: _tap_rescue)
	if answers:
		# (the instruction off at once: his word comes up where it was)
		if _hint_tw != null and _hint_tw.is_valid():
			_hint_tw.kill()
		_hint_tw = null
		_hint.modulate.a = 0.0
		await _tap_rescue()
		_free_at = _t
		_cut_at = _t
		if _skipping:
			_hint_home()
			return ""
	# (Gary's own shots of the first two moves are of the Unspent Hour: not
	# shown over the Weft Serpent's)
	if gate == WhiteSkyDuel.PLAY_GATES[-1] or call_picked == "" or call_picked == String(WhiteSkyDuel.PLAY_CHOICE[0]):
		_move_film(gate)
	_hint_home()
	if gate == WhiteSkyDuel.PLAY_GATES[-1]:
		# (his two lines there come after his name's written: _before_summon_clip)
		await _before_summon_clip()
	else:
		_move_line(gate)   # (not waited on)
	# (and back at once: the move is made the moment this returns)
	return picked


## The Last Page, signed (30 November, night; Gary's yes to "hold to sign the
## Last Page instead of tapping it: writing draws across the page while you
## hold"). "Write it in my name, then." was a tap like the two moves before
## it. Now the card is pressed and held: it comes up out of his hand to the
## middle of the picture (clear of the thumb that's on it), and his name is
## written across the foot of it in light, a quill heard on the page, for as
## long as it's held (SIGN_SECS for all of it: NameSign, PageSign). Let go of
## before the end, the writing fades and the card goes back to his hand
## (SIGN_BACK), and it waits to be held again. Written to its end, the whole
## name flares, and the move is made as it was. `how`: what's holding it (0
## a finger or the mouse, 1 the key or the controller's button, 2 nobody:
## held for the tests). True when it's signed.
## `hold_to_sign` false is the tap it was.
static var hold_to_sign := true
const SIGN_SECS := 1.9
const SIGN_BACK := 0.45
const SIGN_LIFT := 0.3
const SIGN_SCALE := 1.5
const SIGN_AT := 0.41      # the card's middle while it's written on, down the picture
## (8 December, Gary's yes to "hold the signed card's flare slightly longer":
## at 0.35 s the card was played while its flare was still washing over it,
## and the finished signature was never seen whole. The flare's wash is gone
## in half a second, PageSign.flare; it's held on in its own light after)
const SIGN_FLARE := 0.95   # signed: held this long in its light before it's played
const QUILL_DB := 4.0
## (the tests) how often it was begun, how often let go of early, and that
## it was signed to its end by being held
var sign_begun := 0
var sign_let_go := 0
var signed := false
var _quill: AudioStreamPlayer

func _sign_page(card: Control, how: int) -> bool:
	if _skipping or card == null or not is_instance_valid(card):
		return true
	sign_begun += 1
	_hide_hint()
	if not card.has_meta("hand_pos"):
		card.set_meta("hand_pos", card.position)
		card.set_meta("hand_rot", card.rotation)
	var sig := card.get_node_or_null("Sign") as PageSign
	if sig == null:
		sig = PageSign.new()
		sig.name = "Sign"
		card.add_child(sig)
	sig.alpha = 1.0
	# (3 December, Gary's yes to the critic's 10: the signing on the screen
	# alone) the snow and the board dimmed under it, and the rest of his hand
	# sunk away off the foot of the picture
	if sign_alone:
		_sign_dim_to(SIGN_DIM, SIGN_LIFT)
		_sink_others(card, true)
	# up out of his hand: its middle SIGN_AT down the picture, half as big again
	var sz := _root.size
	var up := Vector2(sz.x * 0.5 - card.size.x * 0.5, sz.y * SIGN_AT - card.size.y + card.size.y * SIGN_SCALE * 0.5)
	var lift := create_tween().set_parallel(true)
	lift.tween_property(card, "position", up, SIGN_LIFT).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	lift.tween_property(card, "scale", Vector2.ONE * SIGN_SCALE, SIGN_LIFT).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	lift.tween_property(card, "rotation", 0.0, SIGN_LIFT).set_trans(Tween.TRANS_SINE)
	_snd("card_lift")
	var k := sig.k
	var writing := false
	var tick := 0.0
	var done := false
	while not _skipping and is_instance_valid(card):
		await get_tree().process_frame
		var dt := get_process_delta_time()
		_asked_secs += dt
		var holding := how == 2 or _held or Input.is_action_pressed("interact")
		if holding:
			k = minf(1.0, k + dt / SIGN_SECS)
			if not writing:
				writing = true
				_quill_on(true, k)
			tick += dt
			if tick > 0.3:
				tick = 0.0
				Haptics.kind(Haptics.TAP)
		else:
			k = maxf(0.0, k - dt / SIGN_BACK)
			if writing:
				writing = false
				_quill_on(false)
		sig.k = k
		if k >= 1.0:
			done = true
			break
		if k <= 0.0 and not holding:
			break
	_quill_on(false)
	if _skipping or not is_instance_valid(card):
		return true
	if not done:
		# let go of: back to his hand, to be held again
		sign_let_go += 1
		lift.kill()
		if sign_alone:
			_sign_dim_to(0.0, 0.3)
			_sink_others(card, false)
		var back := create_tween().set_parallel(true)
		back.tween_property(card, "position", card.get_meta("hand_pos"), 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		back.tween_property(card, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_SINE)
		back.tween_property(card, "rotation", float(card.get_meta("hand_rot")), 0.3).set_trans(Tween.TRANS_SINE)
		return false
	signed = true
	sig.flare()
	Haptics.kind(Haptics.HEAVY)
	_snd("mark_wake", 1.3, -5.0)
	await _wait(SIGN_FLARE)
	_sign_dim_to(0.0, 0.4)
	return true


## (3 December) `sign_alone` false: the signing over the board as it was (the
## tests' before). How dark the world goes under it, and that it did (the tests).
static var sign_alone := true
const SIGN_DIM := 0.58
const SIGN_SINK := 0.45
var sign_dimmed := false
var _sign_dim: ColorRect

func _sign_dim_to(a: float, secs: float) -> void:
	if _sign_dim == null or not is_instance_valid(_sign_dim):
		if a <= 0.0 or _root == null or not is_instance_valid(_hand):
			return
		_sign_dim = ColorRect.new()
		_sign_dim.name = "SignDim"
		_sign_dim.color = Color(0.0, 0.01, 0.04, 0.0)
		_sign_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_sign_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_root.add_child(_sign_dim)
		_root.move_child(_sign_dim, _hand.get_index())   # (under his hand, over the duel and its bars)
	if a > 0.0:
		sign_dimmed = true
	var d := _sign_dim
	var tw := d.create_tween()
	tw.tween_property(d, "color:a", a, secs).set_trans(Tween.TRANS_SINE)
	if a <= 0.0:
		tw.tween_callback(d.queue_free)
		_sign_dim = null


## The cards in his hand other than `card` sunk away down off the picture
## (`down`) or brought back up to where they were.
func _sink_others(card: Control, down: bool) -> void:
	if not is_instance_valid(_hand):
		return
	for c in _hand.get_children():
		if c == card or not c is Control or c is PageSign:
			continue
		var cc := c as Control
		if not cc.has_meta("sink_from"):
			cc.set_meta("sink_from", cc.position)
		var home: Vector2 = cc.get_meta("sink_from")
		var tw := cc.create_tween().set_parallel(true)
		tw.tween_property(cc, "position", home + (Vector2(0, cc.size.y * 1.4) if down else Vector2.ZERO), SIGN_SINK).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN if down else Tween.EASE_OUT)
		tw.tween_property(cc, "modulate:a", 0.0 if down else 1.0, SIGN_SINK)


## The quill on the page, while his name is being written (`from`: how far
## through it the writing is, so the sound's taken up from there).
func _quill_on(on: bool, from := 0.0) -> void:
	if not on:
		if _quill != null and is_instance_valid(_quill) and _quill.playing:
			var q := _quill
			var tw := create_tween()
			tw.tween_property(q, "volume_db", -60.0, 0.12)
			tw.tween_callback(q.stop)
		return
	if not Sfx.has_file("quill_write"):
		return
	if _quill == null or not is_instance_valid(_quill):
		_quill = AudioStreamPlayer.new()
		add_child(_quill)
	var st := Sfx.get_stream("quill_write")
	if st == null:
		return
	_quill.stream = st
	var level := linear_to_db(maxf(0.001, float(Game.settings.get("sfx", 0.9)) / 0.9))
	_quill.volume_db = -8.0 + level + QUILL_DB
	_quill.play(clampf(from, 0.0, 0.9) * maxf(0.0, st.get_length() - 0.3))
	if Sfx.listen:
		Sfx.heard.append([Engine.get_process_frames(), "quill_write", 1.0])


## The card of the lit ones under a tap at `pos` (the nearest, where two
## overlap; MOVE_NEAR px round each counts), or -1.
func _card_at(pos: Vector2, landed := false) -> int:
	var best := -1
	var best_d := INF
	for i in _hand_lit.size():
		var c: Control = _hand_lit[i]
		if not is_instance_valid(c):
			continue
		# (`landed`, the critic's G20: not the card being drawn in, until
		# it's down in his hand. It waits unseen up and to the right of his
		# hand before it flies in, where a right thumb rests.)
		if landed and c == _draw_card and _t < _draw_lands:
			continue
		var r := c.get_global_rect()
		if r.grow(MOVE_NEAR * SafeArea.ui_scale()).has_point(pos):
			var d := absf(pos.x - r.get_center().x)
			if d < best_d:
				best_d = d
				best = i
	return best


## The `i`-th of the lit cards chosen: a little higher than the other.
## `kept` (the critic's 18): chosen by a tap made while the cards were still
## coming up: lifted twice as far, and the other dimmed, so the tap is seen
## to have been taken.
func _choose_card(i: int, kept := false) -> void:
	if _hand_lit.is_empty():
		return
	_hand_sel = clampi(i, 0, _hand_lit.size() - 1)
	for k in _hand_lit.size():
		var c: Control = _hand_lit[k]
		if not is_instance_valid(c) or not c.has_meta("home_y"):
			continue
		# (the card being drawn in is left to its flight: its place and its
		# light are being written by that, _show_hand)
		var flying := c == _draw_card and _t < _draw_lands + 0.4
		if flying and k != _hand_sel:
			continue
		var y := float(c.get_meta("home_y")) - (c.size.y * (EARLY_LIFT if kept else 0.07) if k == _hand_sel else 0.0)
		create_tween().tween_property(c, "position:y", y, 0.14).set_trans(Tween.TRANS_SINE)
		if kept and not flying:
			if k != _hand_sel:
				early_dimmed += 1
			create_tween().tween_property(c, "modulate", EARLY_DIM if k != _hand_sel else Color.WHITE, 0.14)


## His line for a move (MOVE_LINES), over the move as it's made: up for its
## recording's length, or for its reading time if there's none, and gone by
## itself (a line elsewhere waits for a tap; this one mustn't hold the duel).
## The Last Page has two, one after the other: his word to the hunter
## (BEAT_LINES "rise") and then its own.
var _move_line_on := false

func _move_line(gate: String) -> void:
	if (not MOVE_LINES.has(gate) and not (move_calls and gate in ["call", "attack"])) or _skipping:
		return
	var lines: Array = [MOVE_LINES[gate]] if MOVE_LINES.has(gate) else []
	if gate == WhiteSkyDuel.PLAY_GATES[-1] and decided:
		lines = []   # (6 December: said before the hold now, _decide)
	var first := 0.35   # (the card down first)
	# (2 December, night) his call first, as the card goes down
	var shout := ""
	if move_calls:
		if gate == "call":
			shout = SHOUT_SERPENT if call_picked == "weft_serpent" else SHOUT_HOUR
		elif gate == "attack":
			shout = SHOUT_ATTACK
	if shout != "":
		lines.push_front({"who": "bram", "say": shout, "shout": true})
		first = SHOUT_AT
		# (22 December: at the first call the shot over his shoulder is held
		# on the Warg thrown back; his call is said over that, and the shot
		# up the Totem has its time before "Buy me some time." cuts to the
		# face in the glass, HOUR_FACE_AT into his call)
		if gate == "call" and tap_rescued:
			first += RESCUE_LINE_LATER
	if gate == WhiteSkyDuel.PLAY_GATES[-1]:
		# (15 November) at the Last Page he has a word for the hunter
		# first, as he comes up off his knee; the move's own line is said
		# over the calling that follows (RISE_WORD)
		lines.push_front(BEAT_LINES["rise"])
		first = 0.15
		# (8 December, night: "Not yet. Not yet." just before "Write it in my
		# name, then.", where that's said here, as the page is called)
		if not_yet_at_page and not decided:
			lines.insert(1, BEAT_LINES["first_loss"])
	_move_line_on = true
	await _wait(first)
	for line: Dictionary in lines:
		if _skipping:
			break
		if line == BEAT_LINES["rise"]:
			beat_lines_said.append("rise")
		if line == BEAT_LINES["first_loss"]:
			beat_lines_said.append("first_loss")
		if gate == "call" and line.get("shout", false) and call_picked == "unspent_hour":
			_hour_face_in(HOUR_FACE_AT)
		var who := String(line.who)
		var host: Node = w if w != null else self
		var secs := VoiceLines.play(host, who, String(line.say), String(line.get("vo", "")))
		var nm: String = w._speaker(who) if w != null else who.capitalize()
		var text: String = w._fmt(String(line.say)) if w != null else String(line.say)
		var hold := secs if secs > 0.0 else 1.2 + text.length() * 0.045
		if line.get("shout", false):
			calls_said.append(String(line.say))
			if secs <= 0.0:
				hold = SHOUT_SECS
		_mouth(who, secs, text)
		await _ov.say(nm, text, hold, true, true, 1 if secs > 0.0 else 0, CineOverlay.read_secs(text, true) if secs > 0.0 else 0.0, Callable(), true)
		_mouth(who, 0.0, "")
		if secs > 0.0:
			VoiceLines.stop(host)
	_move_line_on = false


## A sound the moment each move is made (12 November, Gary said yes to "a
## sound on each tap: the card going down, the hound's cry, a page
## turning"): the card off his hand, the hound's snarl as it is marked, the
## Last Page turning. What the move does then has the duel's own sounds (the
## call, the Totems' voices, the blows: DuelScreen).
func _move_sound(gate: String, action: Dictionary) -> void:
	match gate:
		"attack":
			var t = action.get("target")
			if t is DuelTotem:
				var c := Sfx.cry_of((t as DuelTotem).id(), "call")
				if String(c[0]) != "":
					_snd(String(c[0]), float(c[1]), float(c[2]))
		"last_page":
			_snd("page_turn", 1.0, 2.0)
		_:
			_snd("card_lift")


## A sound over the memory, at the duel's own loudness when its screen is up.
func _snd(sound: String, pitch: float = 1.0, gain_db: float = 0.0) -> void:
	var s: Sfx = _screen.sfx if is_instance_valid(_screen) and is_instance_valid(_screen.sfx) else Sfx.shared()
	s.play(sound, pitch, gain_db)


## The hint back where the walk's and the pick-up's were, once it has faded
## (it sits over his hand for a card).
func _hint_home() -> void:
	await get_tree().create_timer(0.45, false).timeout
	if _asking == "" and is_instance_valid(_hint):
		_hint.offset_top = -170
		_hint.offset_bottom = -110


## Is a tap at `pos` on what's to be tapped: the glowing card, or the ring on
## the hound (MOVE_NEAR px round either counts)?
func _on_move(pos: Vector2, card: Control) -> bool:
	if card != null and is_instance_valid(card):
		return card.get_global_rect().grow(MOVE_NEAR * SafeArea.ui_scale()).has_point(pos)
	if _ring != null and is_instance_valid(_ring):
		return pos.distance_to(_ring.centre) <= _ring.radius + MOVE_NEAR * SafeArea.ui_scale()
	return true


## Bram's hand along the bottom of the picture, as paintings (PlayCard: no
## names, costs or numbers), the card to play (`glow_id`) lifted and glowing
## and the rest dimmed; with a choice, `also`'s cards lifted and glowing too
## (_hand_lit: all of them). Returns the glowing card (null if it isn't there).
## (6 December, the critic's sign-off review, 24: at the first move's choice
## the third card, which can't be played, still caught the eye beside the two
## that glow, and the two at the hold beside the Last Page.) The cards that
## can't be played sit lower in his hand (HAND_UNLIT_UP of their height
## showing, from 0.78) and darker (HAND_UNLIT, from 0.5 to 0.62), so the only
## bright things are the ones to play.
const HAND_UNLIT_UP := 0.62
const HAND_UNLIT := Color(0.3, 0.31, 0.38)

## (7 December, Gary: "then he draws the serpent or hour glass") The card he
## drew as his turn began comes into his hand after it has come up: in from
## his deck's side, turning into its place, a flash of light as it lands and
## the draw's sound (DRAW_AFTER, DRAW_SECS). The other cards wait for it.
## `draw_shown` false: his hand comes up whole (the tests' before).
static var draw_shown := true
const DRAW_AFTER := 0.3
const DRAW_SECS := 0.42
var _drawn_ids: Array = []
var draws_shown := 0
var _draw_in := 0.0     # how long the card drawn takes to land (s; 0 with none)
var _draw_card: Control = null   # the card being drawn in, and when (by _t) it's down in his hand
var _draw_lands := 0.0

func _show_hand(glow_id: String, also: Array = []) -> Control:
	_drop_hand(0.0)
	_hand_lit = []
	_hand_sel = 0
	_draw_in = 0.0
	_draw_card = null
	if not is_instance_valid(_screen) or _screen.game == null:
		return null
	var ids: Array = []
	for c in _screen.game.players[0].hand:
		ids.append(String((c as DuelCard).id))
	if ids.is_empty():
		return null
	_hand = Control.new()
	_hand.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_hand)
	_root.move_child(_hand, _white.get_index())   # over the duel and its bars, under the white and the black
	var sz := _root.size
	var hgt := clampf(sz.y * 0.32, 190.0, 420.0)
	var wid := hgt * 5.0 / 7.0
	var step := wid * 0.86
	var n := ids.size()
	var picked: PlayCard = null
	for i in n:
		var pc := PlayCard.new()
		pc.id = ids[i]
		pc.element = String(DuelCards.CARDS.get(ids[i], {}).get("element", ""))
		pc.size = Vector2(wid, hgt)
		var off := float(i) - float(n - 1) * 0.5
		var lit: bool = (ids[i] == glow_id and picked == null) or (also.has(ids[i]) and ids[i] != glow_id and not _hand_lit.any(func(c): return String(c.id) == ids[i]))
		pc.position = Vector2(sz.x * 0.5 + off * step - wid * 0.5, sz.y - hgt * (0.96 if lit else HAND_UNLIT_UP) + absf(off) * hgt * 0.03)
		pc.pivot_offset = Vector2(wid * 0.5, hgt)
		pc.rotation = deg_to_rad(off * 4.5)
		pc.lit = lit
		if not lit:
			pc.modulate = HAND_UNLIT
		_hand.add_child(pc)
		if lit:
			pc.set_meta("home_y", pc.position.y)
			_hand_lit.append(pc)
			if ids[i] == glow_id:
				picked = pc
	if picked != null:
		_hand.move_child(picked, -1)
		_hand_sel = _hand_lit.find(picked)
	_hand.position.y = hgt
	create_tween().tween_property(_hand, "position:y", 0.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# (the card he drew this turn: last in his hand, it comes in after the rest)
	if draw_shown and not _drawn_ids.is_empty():
		var drawn := String(_drawn_ids[-1])
		var dc: PlayCard = null
		for c in _hand.get_children():
			if c is PlayCard and String((c as PlayCard).id) == drawn:
				dc = c
		if dc != null:
			draws_shown += 1
			_draw_in = DRAW_AFTER + DRAW_SECS
			_draw_card = dc
			_draw_lands = _t + _draw_in
			var home := dc.position
			var home_rot := dc.rotation
			var col := dc.modulate
			dc.position = home + Vector2(wid * 1.7, -hgt * 0.45)
			dc.rotation = home_rot + deg_to_rad(16.0)
			dc.modulate = Color(col.r, col.g, col.b, 0.0)
			var dt := create_tween()
			dt.tween_interval(DRAW_AFTER)
			dt.tween_callback(func() -> void: _snd("card_draw", 1.05))
			dt.tween_property(dc, "modulate:a", col.a, 0.12)
			dt.parallel().tween_property(dc, "position", home, DRAW_SECS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			dt.parallel().tween_property(dc, "rotation", home_rot, DRAW_SECS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			dt.tween_property(dc, "modulate", Color(col.r * 1.9, col.g * 1.85, col.b * 1.7, col.a), 0.08)
			dt.tween_property(dc, "modulate", col, 0.3)
		_drawn_ids = []
	return picked


## The card played: up out of his hand and gone, the rest of the hand down.
## (3 December, Gary's yes to the critic's 11: "the card and its Totem, one
## thing". Since nothing flies down to the snow in a film any more, the
## played painting flares as it goes up off his hand, white-hot for a moment
## (CARD_FLARE: how much brighter, how long), and the Totem rises out of the
## call's light on the Circle as it goes. `card_flare` false: it fades, as
## before.)
static var card_flare := true
const CARD_FLARE := 2.4
const CARD_FLARE_SECS := 0.14
var cards_flared := 0

## `quick` (22 December): gone in a third of the time, for the move whose
## line comes up at once where the card goes (the first call: "Get back."
## stood over the card's white flare for the first third of its caption, the
## critic's G13).
func _play_hand(card: Control, quick := false) -> void:
	var k := 0.35 if quick else 1.0
	if card != null and is_instance_valid(card):
		var tw := create_tween().set_parallel(true)
		tw.tween_property(card, "position:y", card.position.y - card.size.y * 0.7, 0.32 * k).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		if card_flare:
			cards_flared += 1
			var hot := Color(CARD_FLARE, CARD_FLARE * 0.97, CARD_FLARE * 0.9, 1.0)
			var fl := create_tween()
			fl.tween_property(card, "modulate", hot, CARD_FLARE_SECS * k).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			fl.tween_property(card, "modulate", Color(CARD_FLARE, CARD_FLARE, CARD_FLARE, 0.0), (0.32 - CARD_FLARE_SECS * 0.5) * k).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		else:
			tw.tween_property(card, "modulate:a", 0.0, 0.32 * k).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_drop_hand(0.4 * k)


func _drop_hand(secs: float) -> void:
	var h := _hand
	_hand = null
	if h == null or not is_instance_valid(h):
		return
	if secs <= 0.0:
		h.queue_free()
		return
	var tw := create_tween()
	tw.tween_property(h, "position:y", clampf(_root.size.y * 0.32, 190.0, 420.0) * 1.1, secs).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(h.queue_free)


## The ring of light on the hound to strike (it follows the hound as the
## picture settles: _place_ring, each frame).
func _show_ring(target) -> void:
	_drop_ring()
	if not (target is DuelTotem):
		return
	_ring_of = target
	_ring = MoveRing.new()
	_ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ring.modulate.a = 0.0
	_root.add_child(_ring)
	_root.move_child(_ring, _white.get_index())
	_place_ring()
	create_tween().tween_property(_ring, "modulate:a", 1.0, 0.4)


func _drop_ring() -> void:
	var r := _ring
	_ring = null
	_ring_of = null
	if r != null and is_instance_valid(r):
		var tw := create_tween()
		tw.tween_property(r, "modulate:a", 0.0, 0.2)
		tw.tween_callback(r.queue_free)


func _place_ring() -> void:
	var f := _dir_f
	if _ring == null or not is_instance_valid(_ring) or _ring_of == null or f == null or not is_instance_valid(f) or f.cam == null:
		return
	var foot := f.foot_world(_ring_of.owner, _ring_of.slot)
	var a := _field_px(f, foot)
	var b := _field_px(f, foot + Vector3(0, _height(_ring_of), 0))
	_ring.centre = (a + b) * 0.5
	_ring.radius = clampf(a.distance_to(b) * 0.66, 64.0 * SafeArea.ui_scale(), 260.0 * SafeArea.ui_scale())


## A point on the duel's field, where it's drawn on the screen (this layer's
## own pixels).
func _field_px(f: DuelField3D, p: Vector3) -> Vector2:
	var px := f.cam.unproject_position(p)
	if f.vp != null and f.vp.size.x > 0 and f.vp.size.y > 0:
		px *= f.size / Vector2(f.vp.size)
	return f.get_global_transform() * px


## Gary's own shot of one of the three moves, over the duel as it plays the
## move out underneath (StoryFilm "white_sky_move_1", "_2", "_3": the brief's
## in docs/script/films_plan.md), when he's made it; nothing until then. The
## next move isn't asked for, and the white doesn't come, until it has ended
## (_clip_on).
func _move_film(gate: String) -> void:
	var nm := "white_sky_move_%d" % (WhiteSkyDuel.PLAY_GATES.find(gate) + 1)
	if w == null or not StoryFilm.available(nm):
		return
	_clip_on = true
	var was := layer
	layer = 11   # (under the film: StoryFilm is 12, the subtitles 14)
	await StoryFilm.play(w, nm)
	layer = was
	if _ov != null:
		_ov.black(false)
	if gate != WhiteSkyDuel.PLAY_GATES[-1] and not _skipping:
		Music.play(["white_sky_duel", "white_sky", "sigilfall"], 0.3)
	_clip_on = false


# --- the filmed duel's camera (8 November) --------------------------------------
## How the film cuts: no new cut sooner than this after the last, unless a
## blow lands (s of the memory's clock); a turn's opening and a Rite held
## this long; with nothing happening for IDLE_WIDE, a wide shot drifting.
const MIN_HOLD := 1.3
## How long a change of shot takes (s): 0, a cut (it was 0.25 to 0.35, and
## 2.4 for a wide shot: a sweep across the Circle each time).
const FILM_SWEEP := 0.0
const TURN_HOLD := 1.8
const CALL_HOLD := 2.2
const HIT_HOLD := 1.1
const KO_HOLD := 1.6
const IDLE_WIDE := 3.8
## The hero shot's rise up a Totem just called (s), and a turn's creep in.
const HERO_RISE_SECS := 1.7
const CREEP_SECS := 4.0
## How big the hunter stands on the duel's field (its scale).
const HUNTER_SCALE := 1.15
## A blow this big shakes the camera harder.
const BIG_BLOW := 60
## The black bars of a widescreen film: the picture kept to FILM_ASPECT
## where the screen is narrower, each bar between BAR_MIN and BAR_MAX of
## the height (a phone's wide screen needs little, a Mac's more); a little
## more for the Last Page.
const FILM_ASPECT := 2.35
const BAR_MIN := 0.04
const BAR_MAX := 0.1
const BAR_CLIMAX := 0.025
## How long the Last Page's blow is held before the white comes (s; 0.5
## until 8 November, when the Last Page was barely seen before the white).
## (15 November, evening: the end of the duel plays out after it, _finale;
## FINALE_MAX the longest it may take before the white comes anyway.)
const CLIMAX_HOLD := 1.0
## (30 November: longer by what her seal's staging grew by.)
## (30 November, evening: and by the Last Page's own ending, _page_closes.)
const FINALE_MAX := 9.0 + (FIN_CAST_SECS - 2.2) + (END_SECS - FIN_LAST)

var _dir_f: DuelField3D = null
var _cut_at := 0.0        # when the last cut came
var _free_at := 0.0       # no ordinary cut before this
var _wide_i := 0
var _climax := false
var _attacker: DuelTotem = null
var _bars: Array = []     # [top, bottom]


func _on_beat(method: String, args: Array) -> void:
	if _dir_f == null or not is_instance_valid(_dir_f) or _climax or _skipping:
		return
	match method:
		"fx_draw":
			# (7 December: drawn into his hand as he's shown it, _show_hand)
			if int(args[0]) == 0 and args.size() > 1 and args[1] is Array:
				_drawn_ids = (args[1] as Array).map(func(c): return String((c as DuelCard).id) if c is DuelCard else "")
		"fx_turn":
			_beat_turn(int(args[0]))
		"fx_call", "fx_ascend", "fx_revive":
			var t = args[0] if not args.is_empty() else null
			if t is DuelTotem:
				_beat_call(t)
		"fx_attack":
			if args[0] is DuelTotem:
				_beat_attack(args[0], args[2] if args.size() > 2 else null)
		"fx_totem_hit":
			if args[0] is DuelTotem:
				# (24 November: an attack's own blow is cut to as it lands,
				# _on_strike_lands; the beat comes as it sets off)
				var info: Dictionary = args[2] if args.size() > 2 and args[2] is Dictionary else {}
				if staged_strikes and info.get("attacker") != null and String(info.get("source", "")) == "":
					return
				_beat_hit(args[0], int(args[1]))
		"fx_life_hit":
			_beat_life(int(args[0]), int(args[1]))
		"fx_ko":
			if args[0] is DuelTotem:
				_beat_ko(args[0])
		"fx_rite":
			_beat_rite(int(args[0]), args[2] if args.size() > 2 else null)
		"fx_status":
			# (only a Doom: the rest come thick and fast and would chop the film up)
			if args[0] is DuelTotem and String(args[1]) == "doomed":
				_beat_close(args[0], MIN_HOLD + 0.6)
		"fx_ward_spring":
			_beat_rite(int(args[0]), null)


## A shot: [camera, looking at, lens]; cut to it (glide 0) or glide over
## `glide` s, held `hold` s before an ordinary cut may follow; then, if
## `creep`, a slow creep in over CREEP_SECS unless something else has
## moved the camera meanwhile.
func _take(c: Array, glide: float, hold: float, creep := false) -> void:
	var f := _dir_f
	if c.is_empty() or f == null:
		return
	_home_on(c)
	f.cam_shot(c[0], c[1], glide, float(c[2]), glide <= 0.0)
	# (22 December, night, the critic's G19: a cut places the camera as it's
	# made. Most of this film's cuts are made off a timer, after the field
	# has placed its camera for the frame, so the new shot was drawn a frame
	# late while whatever the cut switches was switched at once: the hooded
	# figure, sent home on the cut from the shot over Bram's shoulder
	# (cam_shot's on_cut), stood behind its Warg for the last frame of that
	# shot. _hour_face had this for its own cut already.)
	if glide <= 0.0:
		f._place_camera()
	_cut_at = _t
	_free_at = _t + maxf(hold, MIN_HOLD)
	if creep:
		_creep(c, maxf(glide, 0.05))


## The field's home made this shot (the duel screen still sends the camera
## home, and leans it a little towards what's happening, in a film too: so
## it goes home to the shot it's in, not back to the wide), without moving
## the camera.
func _home_on(c: Array) -> void:
	var f := _dir_f
	var p := f.cam_pos
	var l := f.cam_look
	var was := f.cam_fov
	f.cam_fov = float(c[2])
	f.set_home(c[0], c[1])
	f.cam_pos = p
	f.cam_look = l
	f.cam_fov = was


func _creep(c: Array, after: float) -> void:
	var f := _dir_f
	var moves := f.cam_moves
	await get_tree().create_timer(after, false).timeout
	if _dir_f != f or f == null or not is_instance_valid(f) or f.cam_moves != moves or _climax:
		return
	var p: Vector3 = (c[0] as Vector3).lerp(c[1] as Vector3, 0.14)
	if _face_seen(p, c[1], float(c[2]) - 3.0):
		return
	_home_on([p, c[1], float(c[2]) - 3.0])
	f.cam_shot(p, c[1], CREEP_SECS, float(c[2]) - 3.0)


## The first of `cands` that keeps Bram's face out of the picture and the
## camera out of the hunter (empty if none does: the camera stays put).
func _pick(cands: Array) -> Array:
	for c in cands:
		if c.is_empty():
			continue
		if not _face_seen(c[0], c[1], float(c[2])) and not _in_the_way(c[0]):
			return c
	return []


## Would Bram's face be in this shot? His head in the picture (with room to
## spare: the duel's picture is widened past the lens on wide screens, and
## the drift and shake move it) with the camera anywhere but behind his
## shoulders. (Side-on counts: a profile is a face.)
func _face_seen(pos: Vector3, look: Vector3, fov: float) -> bool:
	var head := _bram_head()
	var fwd := Vector3.FORWARD
	if is_instance_valid(_bram) and _bram is PaperDoll:
		fwd = (_bram as PaperDoll).facing()
		fwd.y = 0.0
		fwd = fwd.normalized() if fwd.length() > 0.01 else Vector3.FORWARD
	var to_cam := pos - head
	if to_cam.length() < 0.01:
		return true
	if to_cam.normalized().dot(fwd) < -0.3:
		return false   # behind him: the back of his head
	var z := (look - pos).normalized()
	if z.length() < 0.5:
		return true
	var x := z.cross(Vector3.UP).normalized()
	var y := x.cross(z)
	var h := head - pos
	var depth := h.dot(z)
	if depth <= 0.05:
		return false   # behind the camera
	var tv := tan(deg_to_rad(fov) * 0.5) * 1.45 + 0.08
	var th := tv * 2.25 + 0.08
	return absf(h.dot(x) / depth) < th and absf(h.dot(y) / depth) < tv


## A camera standing in the hunter (or under the snow) is no shot.
func _in_the_way(pos: Vector3) -> bool:
	if pos.y < 0.25:
		return true
	return Vector2(pos.x - _hunter_at.x, pos.z - _hunter_at.z).length() < 1.3 and pos.y < 3.2


## Over Bram's right shoulder, past him at `at`: [camera, look, lens].
func _over_bram(at: Vector3, fov := 36.0, back := 2.4, side := 0.9, up := 0.5) -> Array:
	var head := _bram_head()
	var d := Vector3(at.x - head.x, 0, at.z - head.z)
	d = d.normalized() if d.length() > 0.01 else Vector3.FORWARD
	var r := d.cross(Vector3.UP)
	return [head - d * back + r * side + Vector3(0, up, 0), at, fov]


## The hunter across the Circle from Bram's side, on a long lens.
func _on_hunter(fov := 19.0, near := 0.0) -> Array:
	var h := _hunter_at + Vector3(0, 1.75 * HUNTER_SCALE, 0)
	# (high enough to look over its pack: from lower the hounds' flames and
	# cards stood between)
	var off := Vector3(1.5, 1.2, 7.6).lerp(Vector3(1.1, 0.9, 4.6), near)
	# (3 December, the critic's third review: with the hunter moved out to
	# its right, HUNTER_AT, the Veilfox at its side stood across this shot
	# from the right: from its other side, as FIN_ON_HUNTER is)
	if _hunter_at.x > 0.3:
		off.x = -off.x
	return [h + off, h + Vector3(0, 0.15, 0), fov]


func _body(t: DuelTotem) -> Vector3:
	return _dir_f.body_world(t.owner, t.slot)


func _foot(t: DuelTotem) -> Vector3:
	return _dir_f.foot_world(t.owner, t.slot)


func _height(t: DuelTotem) -> float:
	var s = _dir_f.slots[t.owner][t.slot]
	return float(s.creature_h) if s != null and String(s.card_id) != "" else 2.0


## From low behind a Totem and out to its side, over its shoulder at what
## it faces across the Circle (Bram's own Totems from his side of them: from
## in front the picture would look back into his face).
func _behind_low(t: DuelTotem, k := 1.0, fov := 40.0) -> Array:
	var foot := _foot(t)
	var hgt := _height(t)
	var d := _dir_f.ahead_of(t.owner)
	var out := Vector3(signf(foot.x) if absf(foot.x) > 0.5 else 1.0, 0, 0)
	var pos := foot - d * 3.4 + out * 2.0 + Vector3(0, lerpf(0.6, hgt * 0.8, k), 0)
	return [pos, foot + d * 3.0 + Vector3(0, hgt * 0.5, 0), fov]


## From out to the side of the Circle, low, across at a Totem (a long lens).
func _side_on(t: DuelTotem, k := 1.0, fov := 28.0) -> Array:
	var foot := _foot(t)
	var hgt := _height(t)
	var out := Vector3(signf(foot.x) if absf(foot.x) > 0.5 else 1.0, 0, 0)
	var pos := foot + out * 5.2 + _dir_f.ahead_of(t.owner) * 1.0 + Vector3(0, lerpf(0.6, hgt * 0.8, k), 0)
	return [pos, foot + Vector3(0, hgt * 0.55, 0), fov]


func _beat_turn(pi: int) -> void:
	if pi == 1 and _warg_out:
		_warg_backs(0.6)   # (its side's turn, and no Totem was called at it: it goes back)
	if _t < _free_at:
		return
	if wide_view:
		# (2 December, evening) the whole field as each turn begins
		_battle_wide(TURN_HOLD_W)
		return
	var c: Array
	if pi == 0:
		c = _pick([_over_bram(Vector3(0, 1.0, -1.5), 40.0, 3.0, 1.2, 0.8), SHOTS[0]])
	else:
		c = _pick([_on_hunter(19.0), SHOTS[3]])
	_take(c, 0.0, TURN_HOLD, true)


## A Totem called (or ascended, or back from the dead): the low hero shot,
## rising up it as it comes.
func _beat_call(t: DuelTotem) -> void:
	var f := _dir_f
	if t.owner == 0 and _warg_out:
		# (8 December, evening: the Warg gives ground as his Totem comes)
		warg_at_call = _warg_off()
		if tap_rescued and not rescue_held:
			# (22 December: mid-spring, and the Totem's light bursts across
			# its path: seen in the shot over his shoulder before the cut to
			# the Totem itself. The Warg is thrown as the Totem's light comes
			# up, RESCUE_PILLAR after the call, not before it. And the shot
			# is kept on Bram: the screen leans the camera at the Totem's
			# foot as it's called (DuelScreen.fx_call's cam_focus, begun
			# before this is told of the call, which every other call's shot
			# ends by cutting), 36 cm down and off him with the far blur on:
			# no lean is taken from the tap until this shot is cut from
			# (DuelField3D.focus_held, set in _tap_rescue). The critic's G9
			# to G11.)
			rescue_held = true
			rescue_call_at = _t
			rescue_pinned = f.focus_held
			var col := DuelFX.light(t.element())
			# (the critic's 21: the Hour turns its spring back, where the
			# Serpent's light strikes it)
			var turns := hour_turns_back and save_staged and String(t.id()) == "unspent_hour"
			await _wait(RESCUE_PILLAR)
			if turns and not _skipping and not _climax and _dir_f == f and is_instance_valid(f) and _warg_out and is_instance_valid(_warg_slot):
				if _ov != null and is_instance_valid(_ov) and _ov.passing:
					_ov.end_over()
				sprang_to = _warg_off()
				ember_at_strike = _ember != null and is_instance_valid(_ember)
				_warg_turns_back(f, f.foot_world(t.owner, t.slot), col)
				await _wait(TURN_SPRING + TURN_RING + TURN_SEEN)
			elif save_staged and not _skipping and not _climax and _dir_f == f and is_instance_valid(f) and _warg_out and is_instance_valid(_warg_slot):
				# (the critic's 14: the Totem's light crosses the snow to it,
				# from its place to a step in front of where the Warg will be)
				var lead: Vector3 = _warg_to.normalized() * 1.0
				var to: Vector3 = _warg_slot.global_position + _warg_slot.lunge + lead
				# (the critic's G21: his word off the screen as the light
				# sets off. It's said by now, and its reading-time stay kept
				# it across the Warg's forefeet at the strike.)
				if _ov != null and is_instance_valid(_ov) and _ov.passing:
					_ov.end_over()
				_rescue_blade(f, f.foot_world(t.owner, t.slot), to, col)
				await _wait(RESCUE_CROSS)
			if not _skipping and not _climax and _dir_f == f and is_instance_valid(f) and _warg_out:
				sprang_to = _warg_off()
				# (the critic's 17 c: its ember, lit till now, put out by it)
				ember_at_strike = _ember != null and is_instance_valid(_ember)
				_warg_backs(RESCUE_BACK, true, col if save_staged else Color(1.0, 0.96, 0.86))
				f.cam_shake(5.0)
				await _wait(RESCUE_BACK + (RESCUE_SEEN if save_staged else 0.2))
			if is_instance_valid(f):
				f.focus_held = false
			_ember_off(0.1)
			if _skipping or _climax or _dir_f != f or f == null or not is_instance_valid(f) or not is_instance_valid(_screen):
				return
			rescue_cut_at = _t
		else:
			_warg_backs()
	# (never left on past the call it was for)
	if t.owner == 0 and f != null and is_instance_valid(f):
		f.focus_held = false
	var lo: Array = f.shot_hero(t.owner, t.slot, 0.0)
	var hi: Array = f.shot_hero(t.owner, t.slot, 1.0)
	var cands_lo: Array = [[lo[0], lo[1], DuelField3D.SHOT_FOV_HERO], _side_on(t, 0.0), _behind_low(t, 0.0)]
	var cands_hi: Array = [[hi[0], hi[1], DuelField3D.SHOT_FOV_HERO - 4.0], _side_on(t, 1.0, 25.0), _behind_low(t, 1.0, 36.0)]
	# (23 December, the critic's G31: "the low shot on the Serpent's side
	# opens on coils". The low shot of one of Bram's own Totems is the one
	# from low behind it, over its shoulder at what it faces (_behind_low:
	# from in front the picture would look back into his face). It was made
	# for a Totem rising into it, and the head of one still coming up passes
	# through the picture. Since the save is held over Bram's shoulder first
	# (22 December), the Totem has risen by the cut: the Weft Serpent's head
	# was above the picture for the whole of the shot, coils and a column of
	# neck as he called it by name. After the held shot, for a Totem with no
	# close-up of its own to come: from further back and out, low, looking
	# up past its head (the top of its model as it stands), so its head is in
	# the picture all the way and the pack across the Circle is under it.
	# (The Hour keeps its own: its face is the close-up that follows.))
	hero_why = []
	if hero_keeps_head and t.owner == 0 and rescue_cut_at >= 0.0 and absf(rescue_cut_at - _t) < 0.01 and String(t.id()) != "unspent_hour":
		var foot := f.foot_world(t.owner, t.slot)
		var top := _model_top(f.slots[t.owner][t.slot])
		var h2 := maxf(_height(t), top.y - foot.y) if top != Vector3.INF else _height(t)
		hero_h2 = h2
		var d := f.ahead_of(t.owner)
		var out := Vector3(signf(foot.x) if absf(foot.x) > 0.5 else 1.0, 0, 0)
		var hs: Array = HEAD_SHOT
		var from: Vector3 = foot - d * float(hs[0]) + out * float(hs[1])
		cands_lo.push_front([from + Vector3(0, float(hs[2]), 0), foot + d * 1.0 + Vector3(0, h2 * float(hs[4]), 0), float(hs[6])])
		cands_hi.push_front([from + Vector3(0, float(hs[3]), 0), foot + d * 1.0 + Vector3(0, h2 * float(hs[5]), 0), float(hs[7])])
		hero_head_kept = true
	for i in cands_lo.size():
		var a: Array = cands_lo[i]
		var b: Array = cands_hi[i]
		hero_why.append([_face_seen(a[0], a[1], float(a[2])), _face_seen(b[0], b[1], float(b[2])), _in_the_way(a[0]), _in_the_way(b[0])])
		if not _face_seen(a[0], a[1], float(a[2])) and not _face_seen(b[0], b[1], float(b[2])) and not _in_the_way(a[0]) and not _in_the_way(b[0]):
			hero_cand = i
			_take(a, 0.0, CALL_HOLD)
			_home_on(b)
			f.cam_shot(b[0], b[1], HERO_RISE_SECS, float(b[2]))
			return


## (4 December, the critic's fourth review, 5; Gary: "hour face should be
## seen") The child's face in the glass of the Hour, once, as Bram says "Buy
## me some time.": close on its upper bulb, three-quarters on, so the face
## catches its edge light, from a little below (the sky behind it, not Bram).
## HOUR_FACE: the face, and the upper bulb's middle, in the model's own space
## (Gary's model: the face full on at the front of the upper bulb). The shot:
## [round from the face (degrees), how far off (m), how far below the face
## (m), the lens], the first that keeps Bram's face out.
const HOUR_FACE := Vector3(0.0, 0.6, 0.33)
const HOUR_UPPER := Vector3(0.0, 0.6, 0.137)
## (22 December: with the Hour tried in the middle place, straight between
## Bram and this lens, every one of the first six had his face in the picture
## behind the glass, and the close-up wasn't shown at all, with nothing to
## say so. The Hour is back on his left, where the first of them is taken;
## the last five stay as a net under it. They're from lower and nearer,
## looking up some thirty degrees: the face is 2.5 m up, his head 1.7, and
## from there he's under the foot of the picture and the sky is behind the
## glass. The test fails if the close-up isn't shown.)
const HOUR_FACE_SHOTS := [[38.0, 2.3, 0.35, 30.0], [-38.0, 2.3, 0.35, 30.0], [50.0, 2.0, 0.5, 32.0], [-50.0, 2.0, 0.5, 32.0], [30.0, 2.6, 0.7, 28.0], [-30.0, 2.6, 0.7, 28.0],
	[38.0, 2.0, 1.55, 28.0], [-38.0, 2.0, 1.55, 28.0], [32.0, 2.1, 1.7, 28.0], [-32.0, 2.1, 1.7, 28.0], [0.0, 1.9, 1.4, 26.0]]
const HOUR_FACE_HOLD := 2.4
const HOUR_FACE_DROP := 0.17
var hour_face_seen := false
var hour_face_shot := -1    # (tests) which of HOUR_FACE_SHOTS it was
## (6 December) the close-up drawn with the face clean (DuelField3D.
## hour_face_clean); false: as it was, the inside of the glass seen through
## it as a ladder of pale diamonds by the mouth (the tests' before).
static var hour_face_clean := true

## The close-up, `secs` from now, not waited on (his call goes on over it).
## (22 December, night, the critic's G15: only while his call is still being
## said and no card is asked for. A tap in its first 0.9 s cut the call short
## and the strike was asked for; the close-up came anyway and stayed till the
## strike was made, the ring to tap off the screen: on a phone, nothing to tap.)
func _hour_face_in(secs: float) -> void:
	await _wait(secs)
	if not _skipping and _move_line_on and _asking == "":
		_hour_face()


func _hour_face() -> void:
	var f := _dir_f
	if f == null or f.slots.is_empty():
		return
	var s = null
	for i in f.slots[0].size():
		var sl = f.slots[0][i]
		if sl != null and String(sl.card_id) == "unspent_hour" and sl.model != null and is_instance_valid(sl.model):
			s = sl
	if s == null:
		return
	var sks: Array = (s.model as Node).find_children("*", "Skeleton3D", true, false)
	if sks.is_empty():
		return
	var sk := sks[0] as Skeleton3D
	var bi := sk.find_bone(DuelField3D.HOUR_NECK_BONE)
	if bi < 0:
		return
	var by := sk.global_transform * (sk.get_bone_global_pose(bi) * sk.get_bone_global_rest(bi).affine_inverse())
	var face: Vector3 = by * HOUR_FACE
	var mid: Vector3 = by * HOUR_UPPER
	var out := face - mid
	out.y = 0.0
	if out.length() < 0.001:
		return
	out = out.normalized()
	for c: Array in HOUR_FACE_SHOTS:
		var dir := out.rotated(Vector3.UP, deg_to_rad(float(c[0])))
		var pos: Vector3 = face + dir * float(c[1]) - Vector3(0, float(c[2]), 0)
		# (the picture's middle a little under the face, so the face sits in
		# the picture's upper half, clear of his line's caption)
		var look: Vector3 = face.lerp(mid, 0.35) - Vector3(0, HOUR_FACE_DROP, 0)
		if _face_seen(pos, look, float(c[3])) or _in_the_way(pos):
			continue
		_take([pos, look, float(c[3])], 0.0, HOUR_FACE_HOLD)
		hour_face_shot = HOUR_FACE_SHOTS.find(c)
		# (a slow drift in on it while he says it)
		var p2: Vector3 = pos.lerp(look, 0.12)
		_home_on([p2, look, float(c[3]) - 2.0])
		f.cam_shot(p2, look, HOUR_FACE_HOLD + 0.3, float(c[3]) - 2.0)
		# (22 December: the camera put there now. This runs off a timer,
		# after the field has placed its camera for the frame, so the cut
		# was drawn a frame late, and for that frame the glass's clean face
		# (below) was on in the shot before: the Warg's mane showed its own
		# orange through the Hour's upper bulb. Seen in a still of the tap's
		# new beat; there since 6 December.)
		f._place_camera()
		hour_face_seen = true
		# (6 December, Gary's "18 yes") the face as the glass's own, with
		# nothing behind it drawn over it, for as long as the close-up holds
		# (DuelField3D.hour_face_clean)
		if hour_face_clean:
			f.hour_face_clean(true)
			get_tree().create_timer(HOUR_FACE_HOLD + 0.3, false).timeout.connect(func() -> void:
				if is_instance_valid(f):
					f.hour_face_clean(false))
		return


## An attack: from behind the attacker, across at what it's going for; the
## hunter's seen coming from behind what they're going for (from behind
## his hounds the picture would look back into Bram's face).
## (24 November, Gary: "can we actually see the totems attacking better so
## it's clearer what is going on. Add dramatic cinematic to make it look
## really good battle". An attack's shot was dropped if the shot before it
## was still being held, the camera then sat behind the striker with what it
## was going for small beyond it, and the cut to the blow came as it set off,
## so the blow itself was never in the picture. Now every attack has its own
## shot, cut to at once: the two of them in one picture (_two_shot: the
## striker big in the near side, low, what it's going for across the Circle
## in the far side), held while it gathers its power (DuelScreen.FILM_GATHER);
## as it springs the camera goes with it (_on_strike_goes), time slowed for
## the crossing; and the cut to the blow comes as it lands (_on_strike_lands).
## `staged_strikes` false: as it was (the tests' before).)
static var staged_strikes := true
## How many attacks had their own shots, and how many blows were seen to
## cross the Circle (the tests read them).
var strike_shots := 0
var strikes_seen := 0
## How slow the crossing is (Engine.time_scale), for how long (s by the
## clock), and how long it takes to run back up.
const CROSS_SLOW := 0.42
const CROSS_HOLD := 0.4
const CROSS_RAMP := 0.24

func _beat_attack(t: DuelTotem, target) -> void:
	_attacker = t
	_struck = false
	if _warg_out and t.owner == 1:
		_warg_backs(0.3)   # (still off its ring as its side strikes: home first)
	# (6 December, Gary: "26 - b": "Get back from him." said a beat earlier,
	# over the Warg gathering itself, where it's seen coming; then the cut to
	# the loom taking the blow over him as before (_on_strike_goes))
	# (7 December: at its first charge now, at the child: WhiteSkyDuel.shield_first)
	var at_child: bool = WhiteSkyDuel.shield_first and t.owner == 1 and target is String and target == DuelGame.LIFE
	if charge_line_early and t.owner == 1 and t.id() == CHARGE_BY:
		_gathers += 1
		# (8 December: with the shield, said after the blow, _shield_warn)
		if _gathers == (1 if WhiteSkyDuel.shield_first else CHARGE_NTH) and not (WhiteSkyDuel.shield_first and charge_after_blow):
			_beat_line("charge", CHARGE_EARLY_AFTER)
			charge_said_early = true
	if at_child and t.id() == CHARGE_BY and shield_staged and not shield_taken and _dir_f != null:
		_shield_gather(t)
		return
	var staged := staged_strikes and target is DuelTotem and (target as DuelTotem).owner != t.owner
	# (7 December: and a blow at him past his Totem, the Veilfox's Mirage)
	if staged_strikes and at_child:
		staged = true
	if _t < _free_at and not staged:
		return   # (a flurry: seen in the shot already up)
	var f := _dir_f
	if staged and wide_view and _gather_from_wide(t, target):
		return
	if staged:
		# close on it as it gathers its power: from its front quarter, low,
		# looking up at it (Bram's own from its side or from behind it: from
		# in front the picture would look back into his face); cut to (eased
		# to if the last cut was only just now) and held until it springs
		var h: Array = f.shot_hero(t.owner, t.slot, 0.3, 0.85)
		var c := _pick([[h[0], h[1], 36.0], _side_on(t, 0.45, 29.0), _behind_low(t, 0.55, 36.0)])
		if not c.is_empty():
			strike_shots += 1
		# (always a cut: eased to from the shot before, the camera swept
		# through whatever stood between the two, the loom's own frame once)
		_take(c, 0.0, DuelScreen.FILM_GATHER)
		if not c.is_empty():
			# a slow push in on it while it gathers
			var p: Vector3 = (c[0] as Vector3).lerp(c[1] as Vector3, 0.16)
			_home_on([p, c[1], float(c[2])])
			f.cam_shot(p, c[1], DuelScreen.FILM_GATHER + 0.2, float(c[2]))
		return
	var aim: Vector3
	if target is DuelTotem:
		aim = _body(target)
	elif target is String and target == DuelGame.LIFE:
		aim = f.life_world(1 - t.owner)
	else:
		aim = _body(t) + f.ahead_of(t.owner) * 4.6
	var me := _body(t)
	var b: Array = f.shot_behind(me, aim, t.owner)
	var cands: Array = [[b[0], b[1], DuelField3D.SHOT_FOV_BEHIND]]
	if target is DuelTotem:
		var r: Array = f.shot_behind(aim, me, (target as DuelTotem).owner)
		cands.append([r[0], r[1], DuelField3D.SHOT_FOV_BEHIND])
	elif t.owner == 1:
		cands.append(_over_bram(me, 34.0, 2.2, 1.0, 0.55))
	cands.append(_side_on(t, 0.8, 32.0))
	if t.owner == 0:
		# (his own, going across the Circle on a slant: over his shoulder,
		# watching it go)
		cands.append(_over_bram(aim, 38.0, 2.6, 1.0, 0.6))
	# (24 November, Gary: "Game is really glitchy through Bram's battle": a
	# new shot was flown to over a third of a second from wherever the last
	# one stood, across the Circle and through any Totem in the way, at every
	# attack, Rite and Doom. A change of shot is a cut now, FILM_SWEEP 0; only
	# a move within a shot glides: the rise up a Totem called, a creep in,
	# the push in with a blow, the Last Page's.)
	_take(_pick(cands), FILM_SWEEP, MIN_HOLD)


## The two of them in one picture, for a blow's crossing: from beside and a
## little behind `near` (`hand`: 1 its right, -1 its left, as it faces
## `far`; `back` and `aside` m), low, looking across at `far`. `near` stands
## in the near side of the picture and `far` across the Circle in the other,
## so what crosses between them crosses the picture. `h`: how tall `near`
## stands. [camera, looking at, lens]
func _two_shot(near: Vector3, far: Vector3, hand: float, h: float, back := 1.0, aside := 3.6, lens := 44.0) -> Array:
	return _dir_f.two_shot(near, far, hand, h, back, aside, lens)   # (25 November: the field's, every duel's now)


## Is another Totem standing between the camera at `pos` and `at`? (`but`:
## the Totems' own places, left out.)
func _hidden(pos: Vector3, at: Vector3, but: Array) -> bool:
	return _dir_f.blocked(pos, at, but)


## The crossing's shot for a blow from `me` to `aim` (the Totems `t` and
## whatever stands at `aim`): the two of them (_two_shot) from Bram's half of
## the Circle looking into the hunter's, so his face is behind the lens; the
## first of the places tried from which both are seen clear of every other
## Totem, the Circle's outer side before its inner.
func _crossing_shot(t: DuelTotem, me: Vector3, aim: Vector3) -> Array:
	var f := _dir_f
	var near := me if t.owner == 0 else aim
	var far := aim if t.owner == 0 else me
	var near_slot = null
	var far_slot = null
	for side in f.slots:
		for i in f.slots[side]:
			var sl = f.slots[side][i]
			if sl == null or String(sl.card_id) == "":
				continue
			var c := f.body_world(int(side), int(i))
			if Vector2(c.x - near.x, c.z - near.z).length() < 0.9 and near_slot == null:
				near_slot = sl
			elif Vector2(c.x - far.x, c.z - far.z).length() < 0.9 and far_slot == null:
				far_slot = sl
	var h := float(near_slot.creature_h) if near_slot != null else 2.0
	var d := Vector3(far.x - near.x, 0.0, far.z - near.z).normalized()
	var outer := signf(near.x) if absf(near.x) > 0.5 else (signf(near.x - far.x) if absf(near.x - far.x) > 0.5 else 1.0)
	var hand := 1.0 if d.cross(Vector3.UP).x * outer >= 0.0 else -1.0
	var fallback: Array = []
	for place in [[1.4, 4.2], [0.4, 4.6], [2.6, 3.4], [3.4, 2.4]]:
		for hd in [hand, -hand]:
			var c := _two_shot(near, far, hd, h, float(place[0]), float(place[1]))
			if c.is_empty() or _face_seen(c[0], c[1], float(c[2])) or _in_the_way(c[0]):
				continue
			if fallback.is_empty():
				fallback = c
			if not _hidden(c[0], far, [near_slot, far_slot]) and not _hidden(c[0], near, [near_slot, far_slot]):
				return c
	return fallback


## The blow sets off across the Circle (DuelScreen.strike_goes): cut to the
## two of them (_crossing_shot), the camera going in with the blow, and time
## slowed for the crossing so it's seen (a striker's own leap once it has
## sprung; a cast blow from the moment it leaves).
func _on_strike_goes(att: DuelTotem, to3: Vector3, melee: bool) -> void:
	# (7 December) a blow at him: the Warg's first, at the child, he turns his
	# back to and takes (_shield_strike); the next one at him (the Veilfox's
	# Mirage past his Totem) puts him on his knee as it lands (_downed_after)
	if WhiteSkyDuel.shield_first and att != null and is_instance_valid(att) and att.owner == 1 \
			and _dir_f != null and is_instance_valid(_dir_f) and to3.distance_to(_dir_f.life_world(0)) < 0.6:
		_life_strikes += 1
		if _life_strikes == 1 and shield_staged and att.id() == CHARGE_BY and not _skipping and not _climax:
			_shield_strike(att, to3, melee)
			return
		if _life_strikes >= 2:
			_downed_after(DuelScreen.FILM_LUNGE if melee else 0.32 * DuelScreen.FILM_FLIGHT_K)
			# (over his shoulder as it comes at him: the crossing's two-shot,
			# made from beside him, showed the side of his face)
			if staged_strikes and not _skipping and not _climax:
				var cm := _pick([_over_bram(_body(att), 36.0, 2.6, 1.0, 0.6), _over_bram(_body(att), 40.0, 3.2, 1.3, 0.9)])
				if not cm.is_empty():
					_take(cm, 0.0, 1.2)
					strikes_seen += 1
					if melee:
						await get_tree().create_timer(DuelScreen.FILM_LUNGE * (1.0 - DuelField3D.LUNGE_FLIGHT) * 0.9, false).timeout
					_slow(CROSS_SLOW, CROSS_HOLD, CROSS_RAMP)
					return
	# (3 December, the critic's 13) his shout at the Warg's second charge, at
	# the Loomwarden between it and the child (its first broke the Scrivener
	# as the duel began)
	var on_him := false
	if not WhiteSkyDuel.shield_first and att != null and is_instance_valid(att) and att.owner == 1 and att.id() == CHARGE_BY:
		_charges += 1
		if _charges == CHARGE_NTH:
			if not charge_said_early:
				_beat_line("charge", CHARGE_AFTER)
			on_him = true
	if not staged_strikes or _dir_f == null or not is_instance_valid(_dir_f) or _climax or _skipping:
		return
	# (3 December, the critic's third review, 2: "Get back from him." is about
	# the child, so it plays over him: close over Bram's shoulder, the bundle in
	# his arms at the frame's foot and the Warg's white bulk coming at the loom)
	if on_him:
		var cs := _pick(_charge_shots(to3, _body(att)))
		charge_saw_warg = not cs.is_empty() and _dir_f.blocked(cs[0], _body(att)) == false
		if not cs.is_empty():
			_take(cs, 0.0, CHARGE_HOLD)
			_clutch()
			charge_on_him = true
			_on_him_until = _t + CHARGE_HOLD
			_slow(CROSS_SLOW, CROSS_HOLD, CROSS_RAMP)
			strikes_seen += 1
			return
	var f := _dir_f
	var c := _crossing_shot(att, _body(att), to3)
	var secs := DuelScreen.FILM_LUNGE if melee else 0.32 * DuelScreen.FILM_FLIGHT_K
	if not c.is_empty():
		_take(c, 0.0, secs + 0.3)
		# in with it: a quarter of the way to where it was looking, its eyes
		# brought round towards where the blow will land
		var far := to3 if att.owner == 0 else _body(att)
		var p: Vector3 = (c[0] as Vector3).lerp(c[1] as Vector3, 0.22)
		var to_far := Vector3(far.x, (c[1] as Vector3).y, far.z)
		var land := Vector3(to3.x, (c[1] as Vector3).y, to3.z)
		var l: Vector3 = (c[1] as Vector3).lerp(land, 0.4) if att.owner == 0 else (c[1] as Vector3).lerp(to_far, 0.0).lerp(land, 0.45)
		var lens := float(c[2]) - 3.0
		if not _face_seen(p, l, lens) and not _in_the_way(p):
			_home_on([p, l, lens])
			f.cam_shot(p, l, secs / CROSS_SLOW * 0.6, lens)
	strikes_seen += 1
	if melee:
		# (its gathering on its haunches at the clock's own pace; the leap slowed)
		await get_tree().create_timer(DuelScreen.FILM_LUNGE * (1.0 - DuelField3D.LUNGE_FLIGHT) * 0.9, false).timeout
		if _skipping or _dir_f != f:
			return
	_slow(CROSS_SLOW, CROSS_HOLD, CROSS_RAMP)


## And lands (DuelScreen.strike_lands): the cut to the blow.
func _on_strike_lands(t: DuelTotem, amount: int) -> void:
	if not staged_strikes or _dir_f == null or not is_instance_valid(_dir_f) or _climax or _skipping:
		return
	_struck = false
	_beat_hit(t, amount, true)


## A blow landing on a Totem: a big one cut to and the camera shaken by it;
## a small one only shakes the shot that's up (8 November: a cut to every
## blow had the film cutting every second).
var _struck := false

func _beat_hit(t: DuelTotem, amount: int, landed := false) -> void:
	var f := _dir_f
	# (24 November: a staged blow that lands is cut to whatever its size,
	# `landed`: its whole crossing has just been watched)
	if (amount < BIG_BLOW and not (landed and amount > 0)) or _struck:
		f.cam_shake(4.5)
		return
	if _t < _on_him_until:
		f.cam_shake(7.0)
		return
	_struck = true
	var land := _body(t)
	var from := _body(_attacker) if _attacker != null and is_instance_valid(_attacker) and _attacker.owner != t.owner else land - f.ahead_of(t.owner) * 5.0
	var cl: Array = f.shot_close(land, from, 1 - t.owner)
	var cands: Array = [[cl[0], cl[1], DuelField3D.SHOT_FOV_CLOSE]]
	if t.owner == 0:
		# Bram's own, struck: from behind it, the blow coming at it
		var d := f.ahead_of(0)
		var out := Vector3(signf(land.x) if absf(land.x) > 0.5 else 1.0, 0, 0)
		cands.append([land - d * 3.4 + out * 1.5 + Vector3(0, 1.1, 0), land + d * 0.8, 36.0])
	cands.append(_side_on(t, 0.7, 30.0))
	_take(_pick(cands), 0.0, HIT_HOLD)
	if wide_view:
		_wide_after(_cut_at, WIDE_AFTER_HIT)
	f.cam_shake(9.0 if amount >= BIG_BLOW else 4.5)
	# (14 November) the blow itself: time stops for a blink, the picture is
	# punched from where it landed, its edges flare, and the snow jumps
	var foot := _foot(t)
	f.impact_punch(land, 0.3)
	_wash(Color(0.75, 0.82, 1.0) if t.owner == 0 else Color(1.0, 0.9, 0.78), 0.2, 0.45)
	f.floor_wave(foot, Color(0.82, 0.88, 1.0), 4.2, 0.55)
	f.burst(foot + Vector3(0, 0.15, 0), Color(0.88, 0.92, 1.0), int(34 * DuelField3D.fx_scale()), 6.5, 0.8, 0.11, 1.0)
	Haptics.kind(Haptics.BLOW)
	if landed:
		# (the crossing's slow motion may still be running: let go of it, so
		# the blow's own freeze is taken)
		_slow_now(0.08, 0.1, 0.16)
	else:
		_slow(0.08, 0.09, 0.14)


## A blow on a duellist: on Bram, over his shoulder as he takes it (he
## flinches); on the hunter, the hunter close.
func _beat_life(pi: int, amount: int) -> void:
	var f := _dir_f
	if pi == 0 and WhiteSkyDuel.shield_first:
		_life_hits += 1
		if staged_strikes:
			return   # (as each sets off: staged as it goes and lands, _on_strike_goes)
		# (no staged blows, the tests' before: the first taken as it comes, the
		# second puts him down)
		if _life_hits >= 2:
			_bram_downed()
			return
	if _t < _on_him_until:
		f.cam_shake(7.0)
		return
	var c: Array
	if pi == 0:
		var from := _body(_attacker) if _attacker != null and is_instance_valid(_attacker) else _hunter_at
		c = _pick([_over_bram(from, 32.0, 1.7, 0.75, 0.4), SHOTS[3]])
		_act(_bram, "hit_react")
		_shield_flinch()
	else:
		c = _pick([_on_hunter(28.0, 0.6), _on_hunter(24.0)])
	# (24 November: what spills past a Totem onto him lands a fifth of a second
	# after the blow's own cut; a second cut then was a flicker. The blow's
	# shot is kept, and shaken.)
	if staged_strikes and _t - _cut_at < LIFE_CUT_AFTER:
		f.cam_shake(10.0 if amount >= BIG_BLOW else 5.0)
		Haptics.kind(Haptics.BLOW)
		return
	_take(c, 0.0, HIT_HOLD)
	f.cam_shake(10.0 if amount >= BIG_BLOW else 5.0)
	Haptics.kind(Haptics.BLOW)


## No cut to a blow on a duellist sooner than this after the last cut (s).
const LIFE_CUT_AFTER := 0.8
## How long after a Totem breaks the picture goes wide again (s): its glass
## has burst and fallen by then, and the shot was left on the empty snow.
const KO_THEN_WIDE := 1.25

## A Totem broken: held close as it goes.
func _beat_ko(t: DuelTotem) -> void:
	var f := _dir_f
	var k: Array = f.shot_ko(t.owner, t.slot)
	_take(_pick([[k[0], k[1], DuelField3D.SHOT_FOV_KO], _behind_low(t, 0.8, 36.0), _side_on(t, 0.6, 28.0)]), 0.0, KO_HOLD)
	if staged_strikes:
		_wide_after_ko(_cut_at)
	f.cam_shake(6.0)
	Haptics.kind(Haptics.HEAVY)
	# (14 November) it breaks in slow motion and the sky answers; one of
	# Bram's, and the night closes in on him (_bram_loses_one)
	# (24 November: taking over from the blow's own freeze if that's still
	# running; it was passed over then, and most knockouts broke at full speed)
	if staged_strikes:
		_slow_now(0.32, 0.42, 0.3)
	else:
		_slow(0.32, 0.42, 0.3)
	_sky_flare(1.0 if t.owner == 0 else 0.6, 1)
	if t.owner == 0:
		_wash(Color(0.45, 0.55, 1.0), 0.24, 0.9)
		_bram_loses_one()
		_duel_storm_to(minf(_storm_k + 0.2, 1.4), 0.8)
	else:
		_wash(Color(1.0, 0.94, 0.8), 0.2, 0.6)


## (2 December, evening) the battle's wide, cut to and creeping in, held
## `hold` s; this side of him or the other, turn about, whichever keeps his
## face out of it. False if neither would.
func _battle_wide(hold: float) -> bool:
	var both := [BATTLE_WIDE, BATTLE_WIDE_L] if _wide_side % 2 == 0 else [BATTLE_WIDE_L, BATTLE_WIDE]
	for c: Array in both:
		if not _face_seen(c[0], c[1], float(c[2])) and not _in_the_way(c[0]):
			_wide_side += 1
			wides_taken += 1
			_take([c[0], c[1], c[2]], 0.0, hold, true)
			return true
	return false


## (2 December, evening) `after` s after the cut at `cut`, if nothing has cut
## since: the battle's wide, so what the blow did is seen whole.
func _wide_after(cut: float, after: float) -> void:
	await get_tree().create_timer(after, false).timeout
	var f := _dir_f
	if f == null or not is_instance_valid(f) or _climax or _skipping or _asking != "" or not is_equal_approx(_cut_at, cut):
		return
	_battle_wide(MIN_HOLD)


## (2 December, evening) A creature gathering for a blow, seen from the
## battle's wide: cut to the wide, its eyes on the one about to strike, and
## the lens closed hard on it over GATHER_ZOOM of its gathering, so the
## picture says who is about to strike and at what before the strike's own
## close shots. The hunter's creatures only: from the wide behind Bram they
## face the camera. Bram's own are seen from behind them, looking across at
## what they go for (DuelField3D.shot_behind). False: neither would do, and
## the close shot it always had is taken.
func _gather_from_wide(t: DuelTotem, target) -> bool:
	var f := _dir_f
	if f == null or not (target is DuelTotem or (t.owner == 1 and target is String and target == DuelGame.LIFE)):
		return false
	var me := _body(t)
	if t.owner == 0:
		var aim := _body(target)
		var b: Array = f.shot_behind(me, aim, t.owner)
		var c := [b[0], b[1], DuelField3D.SHOT_FOV_BEHIND + 4.0]
		if _face_seen(c[0], c[1], float(c[2])) or _in_the_way(c[0]):
			return false
		strike_shots += 1
		gathers_from_wide += 1
		_take(c, 0.0, DuelScreen.FILM_GATHER)
		var p: Vector3 = (c[0] as Vector3).lerp(c[1] as Vector3, SHIELD_GATHER_PUSH)
		_home_on([p, c[1], float(c[2])])
		f.cam_shot(p, c[1], DuelScreen.FILM_GATHER + 0.2, float(c[2]))
		return true
	for w: Array in [BATTLE_WIDE, BATTLE_WIDE_L]:
		var look := me + Vector3(0, -0.2, 0)
		if _face_seen(w[0], look, float(w[2])) or _in_the_way(w[0]):
			continue
		strike_shots += 1
		gathers_from_wide += 1
		wides_taken += 1
		_take([w[0], look, w[2]], 0.0, DuelScreen.FILM_GATHER)
		_home_on([w[0], look, GATHER_LENS])
		f.cam_shot(w[0], look, DuelScreen.FILM_GATHER * GATHER_ZOOM, GATHER_LENS)
		return true
	return false


## Once the broken Totem's glass has fallen, if the film hasn't cut away
## already: a wide shot (it sat on the empty snow until the next beat came).
func _wide_after_ko(cut: float) -> void:
	await get_tree().create_timer(KO_THEN_WIDE, false).timeout
	# (by the game's clock: the knockout's slow motion stretches it)
	var f := _dir_f
	if f == null or not is_instance_valid(f) or _climax or _skipping or _asking != "" or not is_equal_approx(_cut_at, cut):
		return
	_wide_shot()


## Close on a Totem something has happened to (a Doom, a curse).
func _beat_close(t: DuelTotem, hold: float) -> void:
	var f := _dir_f
	var k: Array = f.shot_ko(t.owner, t.slot)
	_take(_pick([[k[0], k[1], DuelField3D.SHOT_FOV_KO + 4.0], _side_on(t, 0.7, 30.0), _behind_low(t, 0.9, 38.0)]), FILM_SWEEP, hold)


## A Rite cast: whoever casts it (Bram over his shoulder, his hand up with
## the card; the hunter across the Circle).
func _beat_rite(pi: int, target) -> void:
	if _t < _free_at:
		return
	var at := Vector3(0, 1.0, -1.0)
	if target is DuelTotem:
		at = _body(target)
	var c: Array = _pick([_over_bram(at, 36.0, 2.2, 0.9, 0.5), SHOTS[0]]) if pi == 0 else _pick([_on_hunter(21.0, 0.3), SHOTS[3]])
	_take(c, FILM_SWEEP, MIN_HOLD + 0.4)


## Nothing for a while: one of the wide shots, drifting into place.
func _wide_shot() -> void:
	if page_called and not _climax:
		wides_in_calling += 1
	if wide_view and _battle_wide(MIN_HOLD):
		return
	for k in WIDES.size():
		var s: Array = WIDES[_wide_i % WIDES.size()]
		_wide_i += 1
		if not _face_seen(s[0], s[1], float(s[2])):
			# (cut to, then its slow creep in: it drifted there over 2.4 s
			# from wherever the last shot was, through whatever stood between)
			_take([s[0], s[1], s[2]], FILM_SWEEP * 8.0, MIN_HOLD, true)
			return
	_cut_at = _t


## The Last Page called down: low over his shoulder, then back and up to
## CLIMAX, the whole of what comes down in the picture; the bars a little
## deeper.
func _climax_shot() -> void:
	var f := _dir_f
	# (15 November: low, looking up at what has come down, where his face
	# can't be seen from there; CLIMAX otherwise, as before)
	var c: Array = CLIMAX_LOW
	if _face_seen(c[0], c[1], float(c[2])) or _in_the_way(c[0]):
		c = CLIMAX
	var start := _over_bram(Vector3(_hunter_at.x * 0.6, 3.0, -6.0), 40.0, 1.6, 0.7, 0.15)
	if not _face_seen(start[0], start[1], float(start[2])):
		f.cam_shot(start[0], start[1], 0.0, float(start[2]), true)
	_home_on(c)
	f.cam_shot(c[0], c[1], 2.6, float(c[2]))
	_film_bars(true, 0.8, BAR_CLIMAX)


## The Totems' cards lying under them on the field, with their names and
## numbers, kept out of the film (8 November: a film, not a game; the rune
## rings still mark the Circle's places).
func _hide_plates(f: DuelField3D) -> void:
	for side in f.slots:
		for i in f.slots[side]:
			var s = f.slots[side][i]
			if s != null and s.card != null and s.card.visible:
				s.card.visible = false


## The film's black bars over the duel (on), or gone.
## `fade` over 0 (on only): at their height at once and brought up out of
## nothing over that long, as the picture under them is (bars_faded).
var bars_faded := 0
var bars_half_up := -1.0     # (tests) how far up they were, half way through being brought up
var _bars_fade_at := -1.0
var _bars_fade: Tween = null
func _film_bars(on: bool, secs := 0.6, extra := 0.0, fade := 0.0) -> void:
	if _bars.is_empty():
		if not on:
			return
		for i in 2:
			var r := ColorRect.new()
			r.color = Color.BLACK
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			r.anchor_right = 1.0
			if i == 1:
				r.anchor_top = 1.0
				r.anchor_bottom = 1.0
			_root.add_child(r)
			_bars.append(r)
	var sz := _root.size
	var k := 0.0
	if on and sz.y > 1.0:
		k = clampf((1.0 - (sz.x / sz.y) / FILM_ASPECT) * 0.5, BAR_MIN, BAR_MAX) + extra
	var hgt := sz.y * k
	for i in 2:
		var r: ColorRect = _bars[i]
		# over the duel, under the white and the black
		var at := _white.get_index()
		if r.get_index() > at:
			_root.move_child(r, at)
		if r.has_meta("bar_tw"):
			var was = r.get_meta("bar_tw")
			if was is Tween and (was as Tween).is_valid():
				(was as Tween).kill()
		if on and fade > 0.0:
			# (there at once, and brought up out of nothing: _bars_fade below)
			r.modulate.a = 0.0
			if i == 0:
				r.offset_bottom = hgt
			else:
				r.offset_top = -hgt
			continue
		# (a call for them while they're being brought up leaves that be: the
		# Last Page's own shot asks for them again the moment the film ends)
		var fading := _bars_fade != null and _bars_fade.is_valid() and _bars_fade.is_running()
		if not on and fading:
			_bars_fade.kill()
			fading = false
		if not fading:
			r.modulate.a = 1.0
		var tw := create_tween().set_parallel(true)
		r.set_meta("bar_tw", tw)
		if i == 0:
			tw.tween_property(r, "offset_bottom", hgt, maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE)
		else:
			tw.tween_property(r, "offset_top", -hgt, maxf(secs, 0.01)).set_trans(Tween.TRANS_SINE)
	if on and fade > 0.0:
		bars_faded += 1
		_bars_fade_at = _t
		if _bars_fade != null and _bars_fade.is_valid():
			_bars_fade.kill()
		_bars_fade = create_tween().set_parallel(true)
		for r: ColorRect in _bars:
			_bars_fade.tween_property(r, "modulate:a", 1.0, fade).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## The duel's spec for DuelScreen (tests read it too): the played duel's set
## board and its two sides' players (WhiteSkyDuel.play_board,
## play_controllers), with no HUD (film).
static func duel_spec() -> Dictionary:
	var D := WhiteSkyDuel
	return {"decks": [D.bram_deck_now(), D.PLAY_HUNTER_DECK.duplicate()], "stacked": [true, true],
		"puzzle": D.play_board(), "story_rules": D.story_rules(),
		"names": ["Bram", "The hunter"], "profiles": [D.bram_profile(), D.hunter_profile()],
		"ai": [true, true], "controllers": D.play_controllers(), "difficulty": D.SKILL, "seed": D.SEED, "speed": D.FILM_SPEED,
		"film": true, "film_strikes": staged_strikes, "film_summon_clip": true, "film_summon_blend": page_blend_spec(), "film_summon_speed": PAGE_DOWN, "film_summon_stays": true, "arena": "ironstone", "spectral_side": 1, "life_floor": D.LIFE_FLOOR.duplicate(),
		"music": ["white_sky_duel", "white_sky", "sigilfall"], "film_home": SHOTS[0], "field3d": true}


# --- three flashes of the fight (15 November) -----------------------------------
## Gary's yes to "three quick flashes of the fight before 'The end of the
## duel', so it feels like a battle has been going on". The Circle closes in
## the snow and the picture goes white, as before; then, out of the white,
## three cuts of the duel the caption is about to say is nearly over, each
## FLASH_SECS long with a white flash between (FLASH_GAP):
##   1. the hunter's pack coming at him across the Circle, seen from low
##      behind his shoulder, his hand up with a card;
##   2. one of his Totems, a Weft Serpent, struck by a bolt from the
##      hunter's cards and breaking into light;
##   3. a hound in the air at him, the blow landing at his feet, him thrown
##      back on his heel with his arm round the child; the child cries out.
## Then the white, the black and the caption (_late_caption).
## They're played on the duel's own field (built and waiting under the
## memory since the opening's black), with creatures of their own (the same
## models the duel uses, the hunter's as white smoke), taken away again
## before the duel's set board is drawn. He and the hunter are stood on the
## field for them (_stage_duellists), where _duel wants them. His face is
## never seen: every shot is from behind him or without him.
const FLASH_SECS := 0.72
## The hound's leap in the third flash: the part of its pounce that's in the
## air (seconds of the clip), how high it's carried, and its pitch.
const LEAP_FROM := 0.42
const LEAP_TO := 0.82
const LEAP_UP := 0.7
const LEAP_NOSE_UP := -0.42
const LEAP_NOSE_DOWN := 0.12
const FLASH_GAP := 0.26   # (19 November: was 0.16)
## (19 November, Gary: the prologue "feels rushed") the flashes are played in
## slow motion at this pace (Engine.time_scale): each 0.72 s of them is seen
## over 1.3 s, the blows heavier for it.
const FLASH_SLOW := 0.55
## (2 December, evening: brisk) not so slow, and the white between them
## shorter: three hard cuts of a fight, not three slow ones
const FLASH_SLOW_B := 0.8
const FLASH_GAP_B := 0.12
const FLASH_FIRST_B := 0.1
## How many were shown (the tests read it).
var flashes := 0
var _flash_bits: Array = []


func _flashes() -> void:
	# (19 November) in slow motion (FLASH_SLOW), the clock's own pace again after
	var was := Engine.time_scale
	var f: DuelField3D = _prep.field if is_instance_valid(_prep) else null
	var slowed := not _skipping and not _slowed
	if slowed:
		Engine.time_scale = _bk(FLASH_SLOW, FLASH_SLOW_B)
		if f != null and is_instance_valid(f):
			f.slow_grade(true, 0.1)   # (the slow motion's own grade, as the blows have)
	await _flashes_run()
	if slowed:
		Engine.time_scale = was if was > 0.0 else 1.0
		if f != null and is_instance_valid(f):
			f.slow_grade(false, 0.3)


func _flashes_run() -> void:
	var sc := _prep
	if _skipping or not is_instance_valid(sc) or sc.field == null or sc.field.world == null:
		return
	var f := sc.field
	# the duel's field up over the walk's set, under the white
	_root.move_child(sc, _vpc.get_index() + 1)
	if f.vp != null:
		f.vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_vpc.visible = false
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_stage_duellists(f)
	_hunter.raise_cards()
	_dir_f = f
	_film_bars(true, 0.0)
	_wind_to(WIND_DB + 2.0, 0.2)
	_duel_storm_to(1.0, 0.05)
	var smoke := Color(0.86, 0.9, 1.0)
	var gold := BRAM_LIGHT
	var my_z := DuelField3D.MY_Z
	var their_z := DuelField3D.RIVAL_Z
	await _wait(_bk(0.2, FLASH_FIRST_B))
	if _skipping:
		_flashes_away(f)
		return

	# 1. the pack coming at him, from low behind his shoulder
	var warg := _flash_model(f, "infernal_warg", Vector3(0.7, 0.0, their_z + 0.4), Vector3(-0.2, 0.0, 1.0), 2.1, true)
	var hound := _flash_model(f, "blazehound", Vector3(-2.7, 0.0, their_z - 0.4), Vector3(0.25, 0.0, 1.0), 1.35, true)
	var fox := _flash_model(f, "veilfox", Vector3(3.0, 0.0, their_z - 0.2), Vector3(-0.3, 0.0, 1.0), 1.1, true)
	var scriv := _flash_model(f, "scrivener", Vector3(-3.3, 0.0, my_z), Vector3(0.1, 0.0, -1.0), 1.6, false)
	for pair in [[warg, "run", 1.7], [hound, "run", 1.5], [fox, "run", 1.5], [scriv, "idle", 1.0]]:
		_flash_clip(pair[0], String(pair[1]), float(pair[2]))
	_flash_run(warg, Vector3(-0.1, 0.0, my_z + 1.9), FLASH_SECS + 0.1)
	_flash_run(hound, Vector3(-2.0, 0.0, my_z - 1.0), FLASH_SECS + 0.1)
	_flash_run(fox, Vector3(2.3, 0.0, my_z - 1.6), FLASH_SECS + 0.1)
	_act(_bram, "play_card")
	var c1 := [BRAM_AT + Vector3(1.55, 0.72, 2.2), Vector3(0.0, 1.15, 1.2), 46.0]
	_flash_cut(f, c1, [c1[0] + Vector3(-0.15, 0.03, -0.3), c1[1]])
	_snd("cry_hound", 0.9, -2.0)
	_snd("melee_whoosh", 0.8, -3.0)
	await _flash_show(f, 5.0)
	if _skipping:
		_flashes_away(f)
		return

	# 2. one of his Totems struck by a bolt from the hunter's cards, breaking
	_flash_clear()
	var warden_at := Vector3(3.3, 0.0, my_z)
	# (the Weft Serpent: his Glyph Warden, a dark hooded shape, read as the hunter from behind)
	# (7 December, Gary's "22 yes" to the critic: his Loomwarden, the Totem
	# that stood on his side until that day, so the flash is why his side of
	# the Circle is empty, and the Weft Serpent he draws isn't one just seen
	# die. `flash_loom` false: the Serpent, as before.)
	var warden := _flash_model(f, "loomwarden" if flash_loom else "weft_serpent", warden_at, Vector3(-0.2, 0.0, -1.0), 1.7, false)
	var fox2 := _flash_model(f, "veilfox", Vector3(3.0, 0.0, their_z + 0.8), Vector3(0.0, 0.0, 1.0), 1.1, true)
	_flash_clip(warden, "hit", 1.0)
	_flash_clip(fox2, "attack", 1.3)
	var body := warden_at + Vector3(0, 1.0, 0)
	var c2 := [Vector3(6.3, 1.25, my_z + 2.9), Vector3(2.7, 1.1, my_z - 0.6), 38.0]
	_flash_cut(f, c2, [c2[0] + Vector3(-0.3, 0.0, -0.25), c2[1]])
	var bolt_at := func() -> void:
		if not is_instance_valid(f):
			return
		f.lightning(HUNTER_AT + Vector3(0.3, 2.5, 0.4), body, smoke, 0.34, 0.1, true)
		f.flash_light(body, smoke, 9.0, 0.5, 9.0)
		f.flash_sprite(body, smoke, 2.6, 0.3)
		f.cam_shake(9.0)
		_wash(Color(0.8, 0.86, 1.0), 0.35, 0.3)
		_snd("ice_crack", 1.1, -1.0)
		_snd("life_hit", 0.9, -3.0)
		Haptics.kind(Haptics.BLOW)
	get_tree().create_timer(0.16, false).timeout.connect(bolt_at)
	var breaks := func() -> void:
		if not is_instance_valid(f) or warden == null or not is_instance_valid(warden):
			return
		# (gone into light: squashed flat it lay there like a dropped cloak)
		warden.visible = false
		f.flash_sprite(body, gold, 3.0, 0.35)
		f.burst(body, gold, 80, 8.0, 0.8, 0.13)
		f.burst(body, smoke, 40, 5.0, 0.7, 0.1)
		_snd("ko", 1.0, -3.0)
	get_tree().create_timer(0.44, false).timeout.connect(breaks)
	await _flash_show(f, 0.0)
	if _skipping:
		_flashes_away(f)
		return

	# 3. a hound in the air at him, the blow landing at his feet
	_flash_clear()
	# (in from his right, clear of his back: straight at him it was hidden behind him)
	var leap := _flash_model(f, "blazehound", BRAM_AT + Vector3(2.6, 0.3, -4.6), Vector3(-0.45, 0.0, 1.0), 1.5, true)
	# (27 December: the new Blazehound stands square on its feet, where the old
	# one was rigged mid-lunge and so was always leaping; with its attack it
	# hung in the air here like a statue. Its pounce, from the moment its feet
	# leave the ground to just before they'd land, slowed to fill the flash,
	# nose up as it comes and dropping onto him. The clip lifts it itself, so
	# it's carried a little less high. A model with no pounce: as before.)
	var leap_up := 1.0
	var la: AnimationPlayer = DuelField3D._find_anim(leap) if leap != null else null
	if la != null and DuelField3D._clip_in(la, "pounce") != "":
		leap_up = LEAP_UP
		_flash_clip(leap, "pounce", (LEAP_TO - LEAP_FROM) / FLASH_SECS)
		la.seek(LEAP_FROM, true)
		leap.rotation.x = LEAP_NOSE_UP
		create_tween().tween_property(leap, "rotation:x", LEAP_NOSE_DOWN, FLASH_SECS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	else:
		_flash_clip(leap, "attack", 1.5)
	if leap != null:
		var lt := create_tween()
		lt.tween_property(leap, "position", BRAM_AT + Vector3(1.0, leap_up, -1.3), FLASH_SECS * 0.72).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	var c3 := [BRAM_AT + Vector3(-0.55, 0.7, 2.6), BRAM_AT + Vector3(0.8, 1.3, -2.0), 44.0]
	_flash_cut(f, c3, [c3[0] + Vector3(0.1, 0.0, -0.25), c3[1]])
	_snd("cry_hound", 1.15, -1.0)
	var lands := func() -> void:
		if not is_instance_valid(f):
			return
		var at := BRAM_AT + Vector3(0.6, 0.1, -1.1)
		f.floor_wave(at, smoke, 3.6, 0.5)
		f.flash_light(at + Vector3(0, 0.8, 0), smoke, 10.0, 0.5, 9.0)
		f.burst(at + Vector3(0, 0.3, 0), Color(0.95, 0.97, 1.0), 60, 7.0, 0.7, 0.12)
		f.cam_shake(13.0)
		_wash(Color(0.85, 0.9, 1.0), 0.5, 0.35)
		_act(_bram, "hit_react")
		_shield_flinch()
		_snd("life_hit", 0.8, 0.0)
		_snd("thunder_far", 1.2, -4.0)
		Haptics.kind(Haptics.HEAVY)
		if _cry != null:
			_cry.volume_db = -12.0
			_cry.pitch_scale = 1.05
			_cry.play()
			var ct := create_tween()
			ct.tween_interval(1.2)
			ct.tween_property(_cry, "volume_db", -40.0, 0.9)
			ct.tween_callback(_cry.stop)
	get_tree().create_timer(FLASH_SECS * 0.6, false).timeout.connect(lands)
	await _flash_show(f, 0.0, true)
	_flashes_away(f)


## One of the flashes shown: the white off it at once, FLASH_SECS of it, the
## white back over it (and held FLASH_GAP, or, `last`, left up for the
## caption's black to come under).
func _flash_show(f: DuelField3D, shake: float, last := false) -> void:
	flashes += 1
	if shake > 0.0:
		f.cam_shake(shake)
	var el := 0.0
	var up := create_tween()
	up.tween_property(_white, "modulate:a", 0.0, 0.1)
	while el < FLASH_SECS and not _skipping:
		await get_tree().process_frame
		el += get_process_delta_time()
		_hide_plates(f)
	var down := create_tween()
	down.tween_property(_white, "modulate:a", 1.0, 0.09)
	await down.finished
	if not last:
		await _wait(_bk(FLASH_GAP, FLASH_GAP_B))


## The duel's camera cut to `c` ([place, looking at, lens]) and pushed on to
## `to` ([place, looking at]) over the flash.
func _flash_cut(f: DuelField3D, c: Array, to: Array) -> void:
	f.set_home(c[0], c[1])
	f.cam_shot(c[0], c[1], 0.0, float(c[2]), true)
	f.cam_shot(to[0], to[1], FLASH_SECS + 0.2, float(c[2]))


## A creature for a flash: its model (the duel's own, dressed as the duel
## dresses it; `smoke`: as the hunter's are) stood at `at` facing `face`,
## `tall` high. Null if it has no model.
## The flashes' creatures, smoke or not (as _flashes_run calls them; the
## warden is the Loomwarden or the Weft Serpent, so both).
const FLASH_MODELS := [["infernal_warg", true], ["blazehound", true], ["veilfox", true],
		["scrivener", false], ["loomwarden", false], ["weft_serpent", false]]
## Their models, loaded while the memory is made and held here, so the
## flashes don't read them from disk as they come (16 December, Gary's Mac:
## two catches of over two seconds in the flashes, each building shaders).
var _flash_scenes := {}


## Asks for the flashes' models in the background (made ahead).
func _ask_flash_models() -> void:
	for m in FLASH_MODELS:
		var path := DuelField3D.model_path(String(m[0]))
		if path != "" and not _flash_scenes.has(path) and ResourceLoader.exists(path):
			ResourceLoader.load_threaded_request(path)
			_flash_scenes[path] = null


## Takes the flashes' models as they come (a few seconds at the most) and
## puts each under the duel's mat, dressed as the flashes dress it, for the
## frames the duellists are drawn; _flash_clear() takes them away after.
func _warm_flash_models(f: DuelField3D) -> void:
	var waited := 0.0
	while waited < FLASH_LOAD_MAX and is_inside_tree():
		var waiting := false
		for path in _flash_scenes.keys():
			if _flash_scenes[path] != null:
				continue
			var st := ResourceLoader.load_threaded_get_status(String(path))
			if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				waiting = true
			elif st == ResourceLoader.THREAD_LOAD_LOADED:
				_flash_scenes[path] = ResourceLoader.load_threaded_get(String(path))
		if not waiting:
			break
		await get_tree().process_frame
		waited += get_process_delta_time()
	# (any its background load didn't bring: the duel's own warm-up may have
	# taken the same file's load first, or it's slow; read here, one a frame,
	# while it's still being made, not in the middle of the flashes)
	for path in _flash_scenes.keys():
		if _flash_scenes[path] == null and is_inside_tree():
			PerfLog.busy("making the White Sky: loading %s" % String(path).get_file())
			_flash_scenes[path] = load(String(path))
			await get_tree().process_frame
	if not is_instance_valid(f) or f.world == null:
		return
	var x := -3.0
	for m in FLASH_MODELS:
		var path := DuelField3D.model_path(String(m[0]))
		if _flash_scenes.get(path) == null:
			continue
		_flash_model(f, String(m[0]), Vector3(x, -3.0, 0.0), Vector3.BACK, 0.4, bool(m[1]))
		x += 1.2


const FLASH_LOAD_MAX := 4.0


func _flash_model(f: DuelField3D, id: String, at: Vector3, face: Vector3, tall: float, smoke: bool) -> Node3D:
	var path := DuelField3D.model_path(id)
	if path == "":
		return null
	if _flash_scenes.get(path) == null:
		PerfLog.busy("the flashes: loading %s" % id)
	var scene := (_flash_scenes.get(path) if _flash_scenes.get(path) != null else load(path)) as PackedScene
	PerfLog.busy("")
	if scene == null:
		return null
	var inst := scene.instantiate() as Node3D
	if inst == null:
		return null
	var holder := Node3D.new()
	holder.add_child(inst)
	f.world.add_child(holder)
	var box := DuelField3D._merged_aabb(inst)
	var k := tall / maxf(0.01, maxf(box.size.y, maxf(box.size.z, box.size.x) * 0.8))
	inst.scale = Vector3.ONE * k
	inst.position = Vector3(0.0, -box.position.y * k, 0.0)
	DuelField3D._dress_model(inst)
	if smoke:
		DuelField3D.spectral(inst)
	holder.position = at
	holder.rotation.y = atan2(face.x, face.z)
	_flash_bits.append(holder)
	return holder


## A flash's creature playing one of its clips (by the duel's names for them).
func _flash_clip(holder, want: String, speed: float) -> void:
	if holder == null or not is_instance_valid(holder):
		return
	var anim := DuelField3D._find_anim(holder)
	if anim == null:
		return
	var clip := DuelField3D._clip_in(anim, want)
	if clip == "":
		clip = DuelField3D._clip_in(anim, "run" if want == "attack" else "idle")
	if clip != "":
		anim.play(clip, 0.0, speed)


## A flash's creature run flat out to `to` over `secs`.
func _flash_run(holder, to: Vector3, secs: float) -> void:
	if holder == null or not is_instance_valid(holder):
		return
	var tw := create_tween()
	tw.tween_property(holder, "position", to, secs)


func _flash_clear() -> void:
	for b in _flash_bits:
		if is_instance_valid(b):
			(b as Node).queue_free()
	_flash_bits.clear()


## The flashes' creatures gone and the field handed back as _duel expects
## to find it (not yet filmed: the caption's black comes first).
func _flashes_away(f: DuelField3D) -> void:
	_flash_clear()
	_dir_f = null
	if is_instance_valid(_hunter):
		_hunter.lower_cards()


## He and the hunter stood on the duel's field, where the duel has them
## (the flashes first, then _duel).
func _stage_duellists(f: DuelField3D) -> void:
	if _bram.get_parent() != f.world:
		_bram.reparent(f.world, false)
	_bram.position = BRAM_AT
	_face(_bram, Vector3.FORWARD)
	if _bram is Figure3D:
		# (his free hand off the fan of cards he raised on the walk's set,
		# his back straight, his eyes his own)
		(_bram as Figure3D)._reach("right", null, 0.01)
		(_bram as Figure3D).palm("right", Vector3.ZERO, 0.01)
		(_bram as Figure3D).elbow("right", Vector3.INF, 0.01)
		(_bram as Figure3D).eyes_on(null)
	if _lean != null and is_instance_valid(_lean):
		_lean.amount = 0.0
	if _hunter.get_parent() != f.world:
		_hunter.reparent(f.world, false)
	_hunter_at = HUNTER_AT
	_hunter.position = HUNTER_AT
	_hunter.scale = Vector3.ONE * HUNTER_SCALE
	_hunter.look_at_dir(Vector3.BACK)
	_hunter.visible = true
	_hunter._set_fade(1.0)


# --- 7. the walk out (15 November) ---------------------------------------------
## Gary's yes to "the walk out", "a small hand" and "the mark links the two
## times" (15 November: "i still feel something more is missing from the
## prologue"). The memory ended on the Last Page's white and went to black:
## a bang, and no quiet after it.
##
## Now, out of the white: the storm is over and it's first light (_first_light:
## the tear closed, the stars paling, a low warm light on the horizon the way
## he came). Bram stands in the bowl with the child in his coat, his back to
## the rim the hunter stood on, and the walk is the player's again (OUT_PACE
## of his pace: a tired man carrying a child): up out of the crater towards
## the light, his prints the one line in the new snow. (15 November,
## evening: the hunter burned away in the Last Page's light at the end of
## the duel, _finale. Until then it stood on the rim behind him here,
## watching him go, and went with a gust as he walked on: Gary, "makes the
## hooded figure disappear". The rim it stood on is empty: a scorch in the
## snow where it was, HUNTER_KEEP still keeping him off it.)
##
## On the way (HAND_AT from the crater's middle: over the lip, on level
## snow; on the bowl's steep side the camera, a spring behind him, hung low
## and the hand stood in the top of the picture) one of the last of the
## night's lights comes down to them, the white card, and a small hand comes
## up out of his coat and takes it (_small_hand: the picture comes in over his
## shoulder for it and the child's tune is heard; he walks on under it, or
## stands, as the player has him). His head comes round to it, and he says
## it: "Come on then, Sprout." (COME_ON; 15 November, Gary's "7 yes", and
## then "22 yes": where "Sprout" begins. Said over the walk, _say_passing:
## it waits for nothing, and a press on the screen under it is the walk's
## and doesn't put it out.)
##
## Past OUT_AT the walk is over. From the rim where the hunter stood, low
## over its scorch in the snow: him small beyond the far lip, walking on
## into the light, the line of his prints up out of the bowl (_track); a
## gust takes the last of its ash off the rim.
## Then behind him, stopped, his head down to the child: the mark's light
## comes up round him, the picture closes to black about it, and the mark is
## all that's left (SealMark.hold): the last picture of the memory, held
## through Morrowen's last line, the title (_title_card) and the attic's
## caption until the hero wakes under it (AshfordP1._wake_on_the_mark).
## His face is never seen: every shot is from behind him.
const OUT_AT := 13.0
const OUT_PACE := 0.84
## (18 November: the white clears in 1.9 s; it took 2.4, after half a second
## held: with whatever the device spent making the walk out's things, that
## was the "while to load" before the walk could be seen.)
const OUT_WHITE := 1.9
const OUT_HINT_AFTER := 2.6
## The walk out's wind (dB), and (2 December, Gary's "1 yes" to keeping the
## wind down under his music for the quiet after) how it waits for that
## piece: held at the glimpse's hush while white_sky_after plays (its five
## high notes come as the white clears), it rises as the piece fades
## (AFTER_FADE, the cut's last seconds) over AFTER_WIND_RISE, as the walk
## becomes his. Timed by the piece's own place (Music.stinger_left), so a
## slowed clock can't put it out of step. Without the piece, as before.
const OUT_WIND_DB := -27.0
const AFTER_FADE := 1.8
const AFTER_WIND_RISE := 2.4
## (the tests: the wind held under the piece, and brought back up)
var after_wind_held := false
var after_wind_rose := false
## (19 November: the hunter stands watching him go through it, OUT_WATCH, and
## goes with the gust over OUT_GONE; they were 3.0 and 1.9 over an empty rim)
const OUT_WATCH := 4.6
const OUT_GONE := 2.4
const HUNTER_KEEP := 4.5
const OUT_LENS := 24.0
## Where the mark is held on the picture (its middle, as a share of the
## screen) and how tall (a share of its height): clear above the captions,
## the title under it.
const MARK_AT := Vector2(0.5, 0.33)
const MARK_SIZE := 0.15
## (19 November: MARK_DARK was 1.9; the black comes down slower about the mark)
const MARK_PUSH := 3.4
const MARK_DARK := 2.6
const MARK_LENS := 38.0
## The first light: how far the sky has turned to dawn, the haze's colour and
## the far shards', the light's own colour and strength.
const DAWN_K := 0.4
const DAWN_HAZE := Color(0.2, 0.19, 0.25)
const DAWN_FAR := Color(0.34, 0.3, 0.36)
const DAWN_COL := Color(1.0, 0.8, 0.66)
const DAWN_ENERGY := 0.7
## What the tests read: the walk out was walked, the hunter went, the mark
## was left up on black.
var walked_out := false
var hunter_gone := false
var mark_held := false
var out_line_said := false
var _calm := false           # the storm's over: no gusts
var _out := false            # the walk out is on (his pace, the trail, the hunter kept clear of)
var _auto_on := false        # he walks on by himself, _auto's way (ZERO: he comes to a stand)
var _auto := Vector3.ZERO
var _track: MeshInstance3D
var _track_pts := PackedVector3Array()
var _seal: SealMark.Held


## What the walk out shows for the first time, made and drawn once under
## the white and put away (18 November, Gary: "When you walk out of the
## crater ... takes a while to load"). The small hand was made the moment it
## was first wanted, a few steps over the crater's lip: its model read off
## the disk there, its skin's and its sleeve's shaders compiled there, its
## card's light with them, and the title's painting read as the title came
## up: each a stop in the walk or a wait on black. Now, while the white
## still covers everything (WARM_OUT_FRAMES frames of it, before it starts
## to clear), the hand and a card of its kind stand small in front of the
## walk's camera, the card once as one of the night's and once turning
## white, with the light the mark gives; and the title's painting is asked
## for in the background. `warm_out` false leaves it out (the hitch test's
## before); `warmed_out`: that it was done (the tests').
var warm_out := true
var warmed_out := false
const WARM_OUT_FRAMES := 5
## (22 December, Gary, from his Mac, the 21 December build: "Brams battle
## still running slow and glitches". Its speed log: 6.0 s stopped as the
## walk out began, 39 shaders built in it, "new: HandMesh, Card, Glow,
## OmniLight3D Light": this warm-up itself, done under the white. Hidden,
## but six seconds of white after the Summon is a stop all the same, and it
## was 9.5 s on the 16th. The same things are made and drawn once when the
## memory is made ahead now, under the title (prepare): the small hand's
## model read from disk there, its skin's and its sleeve's shaders and the
## held card's and the halo's built there; the white's own pass then finds
## them built and is five quick frames. `warm_out_ahead` false: as it was
## (the tests' before); `warmed_out_ahead`: that it was done (the tests').)
var warm_out_ahead := true
var warmed_out_ahead := false

func _warm_out_ahead() -> void:
	if not warm_out or not warm_out_ahead or not is_inside_tree() or _set == null or not is_instance_valid(_bram):
		return
	var pit := Node3D.new()
	pit.name = "WarmOutAhead"
	# (beside the Sigils' pit, in the made-ahead picture's wide shot)
	pit.position = _bram.position + WARM_AT + Vector3(0.12, 0.0, 0.0)
	pit.scale = Vector3.ONE * 0.05
	_set.add_child(pit)
	if _tiny == null and _bram is Figure3D:
		_tiny = _make_tiny_hand()
		_set.add_child(_tiny)
	var tiny_was := Transform3D.IDENTITY
	if _tiny != null and is_instance_valid(_tiny):
		tiny_was = _tiny.global_transform
		_tiny.visible = true
		_tiny.global_transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.05), pit.position + Vector3(0.0, 0.02, 0.0))
	var card := _make_held_card()
	pit.add_child(card)
	# (and the page with his name on it, as he holds it at first light)
	var leaf := NameSign.leaf(Vector2(0.25, 0.35), true)
	leaf.position = Vector3(0.6, 0.0, 0.0)
	pit.add_child(leaf)
	var face := card.get_node_or_null("Card") as MeshInstance3D
	var halo := _mark_halo(pit.position)
	halo.scale = Vector3.ONE * 0.01
	((halo.mesh as QuadMesh).material as StandardMaterial3D).albedo_color = Color(0.2, 0.22, 0.3)
	for k in WARM_OUT_FRAMES:
		if face != null and is_instance_valid(face):
			face.set_instance_shader_parameter("white_k", float(k) / float(WARM_OUT_FRAMES - 1))
			face.set_instance_shader_parameter("heat", 1.0 + 0.1 * k)
		await get_tree().process_frame
		if not is_inside_tree():
			return
	if _tiny != null and is_instance_valid(_tiny):
		_tiny.visible = false
		_tiny.global_transform = tiny_was
	if is_instance_valid(halo):
		halo.queue_free()
	if is_instance_valid(pit):
		pit.queue_free()
	warmed_out_ahead = true

func _warm_out() -> void:
	if not warm_out or not is_inside_tree() or _set == null or not is_instance_valid(_bram):
		return
	var f := _heading()
	var pit := Node3D.new()
	pit.name = "WarmOut"
	# (ahead of him, where the walk's camera looks from behind him)
	pit.position = _bram.position + f * 1.8 + Vector3(0, 1.2, 0)
	pit.scale = Vector3.ONE * 0.05
	_set.add_child(pit)
	if _tiny == null and _bram is Figure3D:
		_tiny = _make_tiny_hand()
		_set.add_child(_tiny)
	if _tiny != null and is_instance_valid(_tiny):
		_tiny.visible = true
		_tiny.global_transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.2), pit.position + Vector3(0.0, 0.05, 0.0))
	var card := _make_held_card()
	pit.add_child(card)
	var face := card.get_node_or_null("Card") as MeshInstance3D
	var halo := _mark_halo(pit.position)
	halo.scale = Vector3.ONE * 0.02
	((halo.mesh as QuadMesh).material as StandardMaterial3D).albedo_color = Color(0.2, 0.22, 0.3)
	for art: String in [TitleScreen.KEY_ART, TitleScreen.CLOUDS]:
		var path := TitleScreen.art_path(art)
		if path != "" and not ResourceLoader.has_cached(path):
			ResourceLoader.load_threaded_request(path)
	for k in WARM_OUT_FRAMES:
		if face != null:
			face.set_instance_shader_parameter("white_k", float(k) / float(WARM_OUT_FRAMES - 1))
			face.set_instance_shader_parameter("heat", 1.0 + 0.1 * k)
		await get_tree().process_frame
		if not is_inside_tree():
			return
	if _tiny != null and is_instance_valid(_tiny):
		_tiny.visible = false
	if is_instance_valid(halo):
		halo.queue_free()
	if is_instance_valid(pit):
		pit.queue_free()
	warmed_out = true


func _walk_out() -> void:
	await _wait(0.3)   # (the white, held)
	if _skipping:
		return
	# under the white: the duel's screen away, he and the hunter back in the
	# Shardlands, where he stood with the child
	if is_instance_valid(_bram) and _bram.get_parent() != _set:
		_bram.reparent(_set, false)
	if is_instance_valid(_hunter) and _hunter.get_parent() != _set:
		_hunter.reparent(_set, false)
	_end_screen(_screen)
	_screen = null
	_dir_f = null
	_film_bars(false, 0.0)
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_vpc.visible = true
	if _vignette != null:
		_vignette.visible = true
	# (22 December, the critic's G3: the storm is over at first light; his
	# breath isn't blown aside any more)
	if is_instance_valid(_cold):
		_cold.wind = Vector3.ZERO
	var away := -_ad
	var b := _bottom
	_flat = Vector3(b.x, 0.0, b.z)
	_bram.position = Vector3(b.x, height(b.x, b.z), b.z)
	_vel = Vector3.ZERO
	_move_target = Vector3.INF
	_kneeling = false
	if _bram is Figure3D:
		var fig := _bram as Figure3D
		fig.release(0.01)
		fig.snap_face(away)
		fig.eyes_on(null)
		fig._reach("right", null, 0.01)
		fig.palm("right", Vector3.ZERO, 0.01)
		fig.elbow("right", Vector3.INF, 0.01)
		fig.pace = 0.0
	_set_walking(_bram, false)
	if _lean != null and is_instance_valid(_lean):
		_lean.amount = 0.0
	for c in _bram_fan:
		if is_instance_valid(c):
			(c as Node).queue_free()
	_bram_fan.clear()
	var grip := _set.get_node_or_null("Fan")
	if grip != null:
		grip.queue_free()
	# where the hunter stood on its rim before the duel: gone (it burned
	# away in the Last Page's light, _finale), a scorch in the snow and the
	# last of its ash there (15 November, evening)
	var rim := CRATER + _ad * RIM_AT
	rim.y = height(rim.x, rim.z)
	_hunter_at = rim
	_hunter.position = rim
	_hunter.scale = Vector3.ONE
	_hunter.lower_cards()
	_hunter.drop_arm(0.01)
	_hunter.look_at_dir(_bram.position - rim)
	_hunter.visible = false
	hunter_gone = true
	_scorch(rim)
	_first_light(away)
	_signed_dawn(away)
	_prints.clear()
	_prints.long_lived(600.0)
	# the walk's camera behind him, looking the way out
	_cam_mode = "roam"
	_cam_yaw = atan2(away.x, away.z)
	_cam_yaw_v = 0.0
	_cam_pos = Vector3.ZERO   # (taken up where it should be, not flown there)
	_open_k = 0.0
	_sky_look = 0.0
	_glimpse_look = 0.0
	_out = true
	_roam = true
	_last_rain_begins()
	var left := Music.stinger_left("white_sky_after")
	if left > 0.0:
		after_wind_held = true
		_wind_to(WIND_HUSH_DB, 0.5)
		get_tree().create_timer(maxf(0.0, left - AFTER_FADE), false, false, true).timeout.connect(func() -> void:
			if _out and _roam and not _skipping:
				after_wind_rose = true
				_wind_to(OUT_WIND_DB, AFTER_WIND_RISE))
	else:
		_wind_to(OUT_WIND_DB, 1.5)
	if _wind != null and not _wind.playing:
		_wind.play()
	# (what the walk out shows for the first time, made now under the white)
	await _warm_out()
	if _skipping:
		_out = false
		return
	var wt := create_tween()
	wt.tween_property(_white, "modulate:a", 0.0, OUT_WHITE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_signed_begin()
	# the walk, his
	var el := 0.0
	var hinted := false
	while _crater_dist() < OUT_AT and not _skipping:
		await get_tree().process_frame
		el += get_process_delta_time()
		# (how to walk, if he's standing there; not over a line of his, nor
		# while the picture's still on his hand and the page)
		if not hinted and el > OUT_HINT_AFTER and not _ov.passing and _vel.length() < 0.1 and _signed_k <= 0.0:
			hinted = true
			_show_hint(HOW_WALK)
		if not hand_caught and not _hand_on and _crater_dist() > HAND_AT and el > OUT_WHITE * 0.7:
			_small_hand()
	# (the small hand, to its end, and his line over it: the walk's still his
	# under them)
	while (_hand_on or _ov.passing) and not _skipping:
		await get_tree().process_frame
	_hide_hint()
	_signed_end()
	_roam = false
	_move_target = Vector3.INF
	if _skipping:
		_out = false
		return
	walked_out = true
	# he walks on by himself, straight away from it
	var hp := _hunter.position
	var on := _bram.position - hp
	on.y = 0.0
	on = on.normalized()
	_auto = on
	_auto_on = true
	# from the rim where the hunter stood, low over its scorch: him small
	# beyond the far lip, the line of his prints up out of the bowl
	var side := on.cross(Vector3.UP)
	if _track != null:
		create_tween().tween_property(_track.material_override, "albedo_color:a", TRACK_SEEN, 0.01)
	var far := _bram.position + on * 2.0 + Vector3(0, 1.0, 0)
	# (on a long lens, the scorch in the near corner of the picture; from
	# whichever side of it, and how far back, the way to him is clearest of
	# the ice)
	var best := [1.0, 4.4]
	var best_c := -INF
	for back: float in [4.4, 3.3]:
		for sgn: float in [1.0, -1.0]:
			var clear := _sight_clear(hp - on * back + side * 1.3 * sgn, _bram.position + on * 3.0)
			if clear > best_c + 0.25:
				best_c = clear
				best = [sgn, back]
	var h0 := hp - on * float(best[1]) + side * 1.3 * float(best[0]) + Vector3(0, 2.6, 0)
	var h1 := hp - on * (float(best[1]) - 0.4) + side * 1.2 * float(best[0]) + Vector3(0, 2.55, 0)
	# (19 November, Gary: "I like to be able to see the hooded figure as Bram
	# walks away, it adds to the prologue". It stood here watching him go
	# until the evening of 15 November, when it was made to burn away at the
	# end of the duel and the rim was left empty. Now it's back where it
	# burned: whole, ash still coming off its hem, its hood turned after him
	# as he goes. It isn't finished.)
	if watch_out:
		_hunter_watches(hp)
	_shot(h0, far, OUT_LENS)
	_drift(h0, h1, far, far + on * 2.0, OUT_WATCH + OUT_GONE + 0.5)
	await _wait(OUT_WATCH)
	if _skipping:
		_out = false
		_auto_on = false
		_hunter_watching = false
		return
	# a gust, and it goes with the last of its ash off the rim
	_gust(hp)
	_ash_off(hp)
	_wind_to(-17.0, 0.5)
	if _hunter_watching and is_instance_valid(_hunter):
		_hunter_watching = false
		_hunter.hem_ash(false)
		_hunter.burn_away(OUT_GONE * 0.85, Color(0.62, 0.68, 0.85), true)
		_snd("hunter_burn", 0.8, -9.0)
	await _wait(0.9)
	_wind_to(-27.0, 1.2)
	await _wait(OUT_GONE - 0.9)
	if is_instance_valid(_hunter):
		_hunter.visible = false
	_hunter_watching = false
	hunter_gone = true
	if _skipping:
		_out = false
		_auto_on = false
		return
	# behind him, stopped, his head down to the child
	_auto = Vector3.ZERO
	_vel = Vector3.ZERO
	_auto_on = false
	_set_walking(_bram, false)
	var f := on
	if _bram is Figure3D:
		(_bram as Figure3D).pace = 0.0
		(_bram as Figure3D).snap_face(f)
		if is_instance_valid(_baby):
			(_bram as Figure3D).eyes_on(_baby.global_position)
	var p := _bram.position
	var chest := p + Vector3(0, 1.3, 0)
	var shots: Array = []
	for d: float in [3.5, 2.35]:
		var tall := 2.0 * d * tan(deg_to_rad(MARK_LENS) * 0.5)
		shots.append([p - f * d + Vector3(0, 1.4, 0), chest - Vector3(0, (0.5 - MARK_AT.y) * tall, 0)])
	_shot(shots[0][0], shots[0][1], MARK_LENS)
	# (2 December, night: the push-in comes to rest as he sets off again and
	# the picture starts back, _walk_off; it ran on into the black before)
	_drift(shots[0][0], shots[1][0], shots[0][1], shots[1][1], ANSWER_STOOD + ANSWER_UP + ANSWER_HOLD + 0.45 if walk_off else MARK_PUSH + MARK_DARK)
	# the mark's light comes up round him
	var glow := _baby.get_node_or_null("MarkGlow") as OmniLight3D if is_instance_valid(_baby) else null
	if glow != null:
		var gt := create_tween().set_parallel(true)
		gt.tween_property(glow, "light_energy", DEMAND_GLOW, MARK_PUSH).set_trans(Tween.TRANS_SINE)
		gt.tween_property(glow, "omni_range", 3.4, MARK_PUSH)
		# (6 December, the critic's 25, and the stills after the first go at
		# it: the round glow in the air at the end was this light lit up in
		# the mist, and the halo over his chest. Its light on him and the
		# snow at his feet now, warmer, none of it in the mist; the halo a
		# fifth as bright, a warmth at his chest more than a ball)
		if card_light_on_him:
			glow.light_volumetric_fog_energy = CARD_FOG
			gt.tween_property(glow, "light_color", MARK_GLOW_WARM, MARK_PUSH)
	var halo := _mark_halo(chest + f * 0.28)
	var hm := (halo.mesh as QuadMesh).material as StandardMaterial3D
	var hk := MARK_HALO * (MARK_HALO_ON_HIM if card_light_on_him else 1.0)
	create_tween().tween_property(hm, "albedo_color", Color(0.62 * hk, 0.7 * hk, 1.0 * hk, 1.0), MARK_PUSH).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_snd("mark_wake", 1.0, -8.0)
	# (19 November) Morrowen over him, the mark's light coming up: he walked out
	# with the child and the debt in his own name (OUT_DEBT; it was all left to
	# one line on the black, "Twenty years later, the debt came due.")
	var t0 := _t
	if walk_off:
		# (2 December, night, Gary: "When morroween says last line have camera
		# zoom right back as Bram walks off".) He stood with his back to us
		# through her line, the picture pushing in on him, and it closed to
		# black there. Now his mark answers the child's here, stood, while
		# the picture is close enough to see it (it answered as she said
		# whose name the death was in: from far back the back of his hand is
		# a pixel); his eyes go back to the child; and with her first words
		# he walks on into the first light, and the picture pulls right back
		# and up from where he stood, slowly, the whole of her line and on
		# into the black, him small in the snow with the child's light on him
		# and the Shardlands round him: _walk_off.
		if not _skipping:
			_mark_answers(ANSWER_STOOD)
			await _wait(ANSWER_STOOD + ANSWER_UP + ANSWER_HOLD + 0.45)
		if not _skipping:
			if _bram is Figure3D:
				(_bram as Figure3D).palm("right", Vector3.ZERO, 0.6)
			_walk_off(on, halo)
			await _say(OUT_DEBT)
			await _wait(OFF_AFTER)
	elif not _skipping:
		await _wait(1.0)
		if not _skipping:
			# (1 December: and his own mark answers it, as she says whose name
			# the death is in: _mark_answers, not waited on. Her line tapped
			# past before that, it answers as her line goes, and the picture
			# waits for it to come up before it closes: it was lost under the
			# black)
			_mark_answers()
			await _say(OUT_DEBT)
			if not mark_answered and not _skipping and is_instance_valid(_name_mark):
				_answer_now()
				await _wait(ANSWER_UP + ANSWER_HOLD * 0.6)
		await _wait(maxf(0.3, MARK_PUSH - (_t - t0)))
	if _skipping:
		_out = false
		_auto_on = false
		return
	# the picture closes to black about it: the mark is what's left
	var where := MARK_AT
	if _cam != null and _vp.size.y > 0:
		var px := _cam.unproject_position(_bram.position + Vector3(0, 1.3, 0) + f * 0.28 if walk_off else chest + f * 0.28)
		where = Vector2(clampf(px.x / float(_vp.size.x), 0.3, 0.7), clampf(px.y / float(_vp.size.y), 0.22, 0.42))
		off_mark_at = px / Vector2(_vp.size)
	_seal = SealMark.hold(w if w != null else self, where, MARK_SIZE)
	# (as the last of its light round him goes, not before: come up while he
	# could still be seen, it sat on his back as if it were his)
	var st := _seal.create_tween()
	st.tween_interval(MARK_DARK * 0.55)
	st.tween_property(_seal, "k", 1.0, MARK_DARK * 0.75).set_trans(Tween.TRANS_SINE)
	_black.modulate.a = 0.0
	_root.move_child(_black, _root.get_child_count() - 1)
	var bt := create_tween()
	bt.tween_property(_black, "modulate:a", 1.0, MARK_DARK).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_wind_to(-60.0, MARK_DARK)
	await bt.finished
	await _wait(MARK_DARK * 0.35)
	mark_held = true
	_out = false
	# (his walk on into the light stops with the picture: _walk_off; her line
	# tapped past, the black came down before the picture was all the way back)
	if _off_tw != null and _off_tw.is_valid():
		_off_tw.kill()
	_off_halo = null
	_auto_on = false
	_auto = Vector3.ZERO
	_vel = Vector3.ZERO
	_set_walking(_bram, false)
	if is_instance_valid(halo):
		halo.queue_free()


## The sun coming up where he's walking (2 December, night, Gary's "2 yes" to
## "a soft glow where the sun is coming up, in the direction Bram walks, so it
## reads as sunrise"). First light had the sun just under the horizon behind
## the far hills, and the sky a flat pale wash over them in the last picture.
## Over his walk off and on into the black the sun rises, straight ahead of
## him, to SUN_UP over the horizon: it clears the hills (about 6 degrees up,
## 20 m high and 190 m off) and stands over him in the picture, its disc
## blooming (the sky's own sun, over the glow's threshold), the sky warming
## round it (the sky's `dawn`, DAWN_K to SUN_DAWN) and the haze with it
## (SUN_HAZE). `sunrise` false: as it was. `sun_up`: how high it got (rad, the
## tests').
static var sunrise := true
const SUN_UP := 0.115
const SUN_DAWN := 0.72
const SUN_HAZE := Color(0.34, 0.26, 0.26)
## (and its halo, the sky's `sun_glow`: drawn, the sun alone was a small
## bright spot over the hills, easy to miss)
const SUN_GLOW := 1.0
var sun_up := -1.0

func _sunrise(f: Vector3, secs: float) -> void:
	if not sunrise or _sky == null:
		return
	var s0 = _sky.get_shader_parameter("sun_dir")
	var from: Vector3 = (s0 as Vector3).normalized() if s0 is Vector3 else Vector3(f.x, -0.04, f.z).normalized()
	var flat := Vector3(f.x, 0.0, f.z).normalized()
	var to := (flat * cos(SUN_UP) + Vector3.UP * sin(SUN_UP)).normalized()
	var haze0: Color = _env.fog_light_color if _env != null else SUN_HAZE
	var tw := create_tween()
	tw.tween_method(func(u: float) -> void:
		if _sky == null:
			return
		var d := from.slerp(to, u).normalized()
		_sky.set_shader_parameter("sun_dir", d)
		_sky.set_shader_parameter("dawn", lerpf(DAWN_K, SUN_DAWN, u))
		_sky.set_shader_parameter("sun_glow", SUN_GLOW * smoothstep(0.0, 0.6, u))
		if _env != null:
			_env.fog_light_color = haze0.lerp(SUN_HAZE, u)
		sun_up = asin(clampf(d.y, -1.0, 1.0)), 0.0, 1.0, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## He walks on, the picture pulling right back (2 December, night, Gary's "have
## camera zoom right back as Bram walks off", over OUT_DEBT). From close
## behind him (where the push-in left it) the camera goes back and up from
## where he stood, OFF_BACK m back and OFF_UP up, slowly (a sine's ease, over
## the length of her line and OFF_AFTER and on into the black, OFF_SECS
## more), the lens opening a little (OFF_LENS); its eyes on him the whole
## way, him held where the mark will be left on the black (MARK_AT), so the
## picture closes on him; he walks on the way he was going (_auto), at the
## walk out's pace, the child's light (the halo) going with him. Where it
## goes back to is the clearest of the ice of a few (back and to either
## side), for the camera's own way back and its sight of him at the end.
## `walk_off` false: as it was, him stood and the picture pushing in (the
## tests' before). The tests read `walked_off`, `off_back` (how far the
## camera came back from where it began, m), `off_from` (how far from him it
## was at the end, m), `off_walked` (how far he walked, m) and
## `off_mark_at` (where on the picture he was as the black began).
static var walk_off := true
const ANSWER_STOOD := 1.5
const OFF_BACK := 15.0
## (2 December, night, Gary's "4 yes" to "lower the camera at the end so more
## of the sunrise is in view": it went up 3.6 m on a 44-degree lens, looking
## down on him, and the dawn was a strip along the top of the picture. Lower,
## and wider, the first light over the Shardlands fills the top of it, him
## small under it where the mark is left)
const OFF_UP := 1.9
const OFF_LENS := 52.0
## (where he's held on the picture at the end, as a share of its height from
## the top: lower than MARK_AT, the most the mark may be left at (_walk_out's
## `where`), for more of the dawn over him; and how far the camera stops
## from any crystal, m)
const OFF_AT_Y := 0.41
const OFF_ROOM := 3.0
const OFF_AFTER := 0.6
const OFF_SECS := 2.2
var walked_off := false
var off_back := 0.0
var off_from := 0.0
var off_walked := 0.0
var off_mark_at := Vector2(-1, -1)
var _off_tw: Tween
var _off_halo: MeshInstance3D

func _walk_off(on: Vector3, halo: MeshInstance3D) -> void:
	if not is_instance_valid(_bram):
		return
	walked_off = true
	var p := _bram.position
	var f := Vector3(on.x, 0.0, on.z).normalized()
	var side := f.cross(Vector3.UP)
	# how long: her line (its recording, or its reading time) and on into the black
	var line_secs := 6.3
	var path := VoiceLines.file_for(String(OUT_DEBT.who), String(OUT_DEBT.say), String(OUT_DEBT.get("vo", "")))
	if path != "":
		var st = load(path)
		if st is AudioStream:
			line_secs = (st as AudioStream).get_length() + VoiceLines.TAIL
	var secs := line_secs + OFF_AFTER + OFF_SECS
	var speed := WALK_SPEED * OUT_PACE
	# (the way on clear of the ice: turned a little if a crystal stands in it)
	for turn: float in [0.0, 0.2, -0.2, 0.4, -0.4]:
		var g := f.rotated(Vector3.UP, turn)
		if _sight_clear(p, p + g * speed * secs) > 0.3:
			f = g
			break
	side = f.cross(Vector3.UP)
	var him_end := p + f * speed * secs
	# where it goes back to: the clearest of the ice, the straight back first
	var start := _cam_pos
	var best := Vector3.INF
	var best_c := -INF
	for back: float in [OFF_BACK, OFF_BACK * 0.8, OFF_BACK * 0.6]:
		for sgn: float in [0.0, 1.0, -1.0, 2.0, -2.0]:
			var e := p - f * back + side * 2.5 * sgn
			var clear := minf(_sight_clear(start, e), _sight_clear(e, him_end))
			clear = minf(clear, _sight_clear(start.lerp(e, 0.5), p + f * speed * secs * 0.5))
			# (and not ending up with a crystal at its elbow, filling a side of
			# the last picture: OFF_ROOM clear of every one where it stops)
			clear = minf(clear, _sight_clear(e, e) - OFF_ROOM + 0.6)
			if clear > 0.6:
				best = e
				best_c = clear
				break
			if clear > best_c:
				best_c = clear
				best = e
		if best_c > 0.6:
			break
	var end := best
	end.y = maxf(p.y + OFF_UP, height(end.x, end.z) + 1.5)
	# off he goes
	_auto = f
	_auto_on = true
	# (the sun straight over him as the picture comes to rest: on the line
	# from where the camera stops to where he'll be)
	var sun_way := Vector3(him_end.x - end.x, 0.0, him_end.z - end.z)
	_sunrise(sun_way if sun_way.length() > 0.5 else f, secs)
	var lens0 := _cam.fov
	var chest_up := Vector3(0, 1.3, 0)
	_cam_mode = "drift"   # (the push-in's drift let go of: this one has the camera)
	_drift_n += 1
	var n := _drift_n
	_off_halo = halo
	var tw := create_tween()
	_off_tw = tw
	tw.tween_method(func(u: float) -> void:
		if _cam_mode != "drift" or n != _drift_n or not is_instance_valid(_bram):
			return
		var pos := start.lerp(end, u)
		pos.y = maxf(pos.y, height(pos.x, pos.z) + 0.8)
		_cam.fov = lerpf(lens0, OFF_LENS, u)
		var chest := _bram.position + chest_up
		# (him where the mark will be left: from MARK_AT of the picture's height
		# down to OFF_AT_Y as it goes back, so the sky over him opens out)
		var d := pos.distance_to(chest)
		var tall := 2.0 * d * tan(deg_to_rad(_cam.fov) * 0.5)
		_cam_pos = pos
		_cam_look = chest - Vector3(0, (0.5 - lerpf(MARK_AT.y, OFF_AT_Y, u)) * tall, 0)
		_apply_cam()
		if is_instance_valid(_off_halo):
			_off_halo.position = chest + f * 0.28
		off_back = start.distance_to(pos)
		off_from = pos.distance_to(chest)
		off_walked = Vector2(_bram.position.x - p.x, _bram.position.z - p.z).length(), 0.0, 1.0, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Bram's mark answers the boy's (1 December, Gary's "3 yes": "Bram's mark
## warms for a moment when the boy's mark glows at the end of the walk
## out"). The last picture is behind him as he stands with the child, the
## light of the child's mark coming up round him, Morrowen over it: "He
## walked out of the Shardlands with the child in his coat, and the child's
## death in his own name." As she comes to whose name it's in (ANSWER_AT s
## into her line), the mark on the back of his right hand takes a coal's
## glow again (ANSWER_EMBER of its first), throws a little of it on his
## coat and the snow (ANSWER_LIGHT), holds, and dies back to dark; his head
## goes down to his hand for the length of it and back to the child. His
## palm is turned to the way he's facing from the start of the picture
## (ANSWER_PALM, his own frame), so the back of his hand is to the camera
## behind him. The two marks' colours are their own: the child's cold, his
## an ember's.
const ANSWER_AT := 4.2
const ANSWER_UP := 0.7
const ANSWER_HOLD := 0.8
const ANSWER_DOWN := 1.8
const ANSWER_EMBER := 0.85
const ANSWER_LIGHT := 0.6
const ANSWER_PALM := Vector3(0.5, -0.1, 0.85)
## (22 December) `answer_square` false: the set pose, as it was (the tests'
## before).
static var answer_square := true
const ANSWER_SQUARE := 0.85
## (the tests: it warmed)
var mark_answered := false
## (2 December, Gary's "3 yes") the five high notes of his music for the
## quiet after (white_sky_after), once more and softly as his mark answers
## the boy's: `white_sky_motif`, cut from the same phrase of his piece (its
## 19.49 to 26.9 s: D, A, B-flat, G, E, the drone under them thinned below
## 260 Hz), at its own soft level (-26 LUFS) under Morrowen's line. It
## plays on its own and rings on into the black; the title's music fades it
## if it's still sounding. (the tests: it was begun)
const MOTIF := "white_sky_motif"
var motif_played := false

func _mark_answers(at := ANSWER_AT) -> void:
	if not is_instance_valid(_name_mark) or not is_instance_valid(_bram) or not (_bram is Figure3D):
		return
	var fig := _bram as Figure3D
	# (22 December, Gary: "Light in brams hand at end should be back of his
	# hand at the moment it's on the front". Measured in this picture
	# (white_sky_test): the back of his hand stood 36 to 51 degrees off the
	# camera, half edge-on, so its light read as coming from the side of his
	# hand or his palm. His palm is turned away from where the camera stands
	# now, not to a set way: the back of his hand nearly square to it
	# (ANSWER_SQUARE of the way from the set pose to exactly square).)
	var want := ANSWER_PALM.normalized()
	if answer_square and _cam != null:
		var pf := fig.palm_frame("right")
		var away := pf.origin - _cam.global_position
		if away.length() > 0.2:
			var own := fig.global_basis.orthonormalized() * Basis(Vector3.UP, fig._yaw)
			var local := (own.inverse() * away.normalized()).normalized()
			# (never turned to face behind him or up: his hand hangs at his side)
			local.y = clampf(local.y, -0.35, 0.1)
			want = want.lerp(local.normalized(), ANSWER_SQUARE).normalized()
	fig.palm("right", want, minf(1.4, at), 0.0, true)
	await _wait(at)
	_answer_now()


## His mark warms, now (once).
func _answer_now() -> void:
	if mark_answered or _skipping or not _out or not is_instance_valid(_name_mark) or not is_instance_valid(_bram) or not (_bram is Figure3D):
		return
	var fig := _bram as Figure3D
	mark_answered = true
	var lamp := OmniLight3D.new()
	lamp.light_color = NameSign.MARK_EMBER
	lamp.omni_range = 1.2
	lamp.shadow_enabled = false
	lamp.light_energy = 0.0
	if card_light_on_him:
		lamp.light_volumetric_fog_energy = CARD_FOG   # (on his hand and coat, not a ball in the mist)
	# (on his hand's own bone, a little off the back of it, so it goes with it)
	_name_mark.get_parent().add_child(lamp)
	lamp.position = _name_mark.position + _name_mark.basis.y.normalized() * 0.07
	var warm := func(v: float) -> void:
		NameSign.set_ember(_name_mark, v)
		if is_instance_valid(lamp):
			lamp.light_energy = ANSWER_LIGHT * v / ANSWER_EMBER
	var tw := create_tween()
	tw.tween_method(warm, 0.0, ANSWER_EMBER, ANSWER_UP).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_interval(ANSWER_HOLD)
	tw.tween_method(warm, ANSWER_EMBER, 0.0, ANSWER_DOWN).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(lamp.queue_free)
	if Music.stinger(MOTIF, false):
		motif_played = true
	Haptics.kind(Haptics.TAP)
	var pf := fig.palm_frame("right")
	fig.eyes_on(pf.origin)
	get_tree().create_timer(ANSWER_UP + ANSWER_HOLD + 0.3, false).timeout.connect(func() -> void:
		if is_instance_valid(fig) and is_instance_valid(_baby) and _out and not _skipping:
			fig.eyes_on(_baby.global_position))


## Where the hunter stood on the rim (15 November, evening: it burned away in
## the Last Page's light): a scorch in the new snow, dark and ragged, with a
## thread of ash still lifting off it.
var _scorch_node: Node3D

func _scorch(at: Vector3) -> void:
	if _scorch_node != null and is_instance_valid(_scorch_node):
		_scorch_node.queue_free()
	var root := Node3D.new()
	root.position = at + Vector3(0, 0.03, 0)
	_set.add_child(root)
	_scorch_node = root
	var q := QuadMesh.new()
	q.size = Vector2(2.2, 2.2)
	q.orientation = PlaneMesh.FACE_Y
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = ShardSet.soft_tex()
	m.albedo_color = Color(0.05, 0.045, 0.05, 0.72)
	m.roughness = 1.0
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	var wisp := DuelField3D.snow_particles(int(24 * DuelField3D.fx_scale()) + 6, Vector3(0.4, 0.05, 0.4), Vector3(-0.6, 0.7, 0.2))
	(wisp.draw_pass_1 as QuadMesh).size = Vector2(0.06, 0.06)
	var wm := (wisp.draw_pass_1 as QuadMesh).material
	if wm is StandardMaterial3D:
		wm = (wm as StandardMaterial3D).duplicate()
		(wm as StandardMaterial3D).albedo_color = Color(0.22, 0.21, 0.22, 0.8)
		(wisp.draw_pass_1 as QuadMesh).material = wm
	wisp.lifetime = 2.5
	root.add_child(wisp)


## A gust taking the last of the hunter's ash off the rim.
func _ash_off(at: Vector3) -> void:
	var p := DuelField3D.snow_particles([60, 110, 170][clampi(quality, 0, 2)], Vector3(0.7, 1.2, 0.7), Vector3(-4.5, 1.2, 1.0))
	p.one_shot = true
	p.explosiveness = 0.7
	p.lifetime = 2.4
	p.preprocess = 0.0
	(p.draw_pass_1 as QuadMesh).size = Vector2(0.07, 0.07)
	var pm := (p.draw_pass_1 as QuadMesh).material
	if pm is StandardMaterial3D:
		pm = (pm as StandardMaterial3D).duplicate()
		(pm as StandardMaterial3D).albedo_color = Color(0.2, 0.19, 0.2, 0.85)
		(p.draw_pass_1 as QuadMesh).material = pm
	p.position = at + Vector3(0, 1.2, 0)
	_set.add_child(p)
	p.emitting = true
	get_tree().create_timer(3.0, false).timeout.connect(p.queue_free)
	if _scorch_node != null and is_instance_valid(_scorch_node):
		for c in _scorch_node.get_children():
			if c is GPUParticles3D:
				(c as GPUParticles3D).emitting = false


## The hunter back on its rim, on the scorch where it burned, watching him
## go (19 November): whole again, faint ash off its hem on the wind, its
## cold light on it, turned after him every frame while it stands there
## (_process: _hunter_watching). `watch_out` false leaves the rim empty (the
## 15 November evening's way). `hunter_watched`: that it was seen (the tests').
var watch_out := true
var hunter_watched := false
var _hunter_watching := false

func _hunter_watches(at: Vector3) -> void:
	if not is_instance_valid(_hunter):
		return
	_hunter.unburn()
	_hunter.position = at
	_hunter.scale = Vector3.ONE   # (as it stood on the rim before the duel)
	_hunter.lower_cards()
	_hunter.drop_arm(0.01)
	_hunter.recoil(0.0, 0.01)   # (upright again: it was bowed back by the light as it burned)
	_hunter_blast = 0.0
	_hunter.look_at_dir(_bram.position - at)
	_hunter._set_fade(1.0)
	_hunter.visible = true
	_hunter.wind(0.7)
	_hunter.hem_ash(true)
	_hunter_cold_light()
	if is_instance_valid(_hunter_light):
		_hunter_light.light_energy = RIM_LIGHT * RIM_STAYS * 0.8
	_hunter_watching = true
	hunter_watched = true
	hunter_gone = false
	# (a low cold note under the wind as it's seen)
	_snd("ice_ring", 0.62, -9.0)


## How clear of the glass the straight way from `a` to `b` is, on the plan
## (m: the nearest any spire's side comes to it; under 0, one stands in it).
func _sight_clear(a: Vector3, b: Vector3) -> float:
	var a2 := Vector2(a.x, a.z)
	var ab := Vector2(b.x, b.z) - a2
	var clear := INF
	for sp in _spires:
		var c := Vector2(float(sp[0]), float(sp[1]))
		var u := clampf((c - a2).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
		clear = minf(clear, (a2 + ab * u).distance_to(c) - float(sp[2]))
	return clear


## First light over the Shardlands, the storm blown out: the tear closed and
## the stars paling, a low warm light along the horizon `toward` (flat: the
## way he walks out), a few last flakes coming down slowly. Set at once (it's
## done under the white).
## What the Last Page left (30 November, night; Gary's yes to "a small dark
## mark on Bram's hand at first light, where his name was taken; older Bram
## has it" and "one page left lying in the snow after she goes, still there
## on the walk out"). Made under the white: the mark on the back of his
## right hand (NameSign.mark), fresh, a coal's glow in it; and the page that
## came down as she went (_leaf_falls), lying on the snow a step ahead of
## him with his name across its foot, still alight.
## (1 December, Gary's "2 yes": "Bram turns his hand over and looks at the
## mark as the white lifts".) As the white lifts he brings his right hand up
## in front of him, palm up, the hand that held the page (LOOK_UP); turns it
## over (LOOK_TURN), and there on the back of it is the mark; and looks at
## it while its glow dies to the dark thing it is (LOOK_HOLD, EMBER_SECS).
## The picture is down on his hand from by his right eye, as he sees it
## (LOOK_CAM: from over his shoulder behind him his own arm was all there
## was to see). Then his hand goes back down to his side, his eyes go to the
## page lying ahead of him, and the picture comes down to it (SIGNED_DOWN),
## where his name goes dark as it's looked at (LEAF_DARK_SECS), is held
## there SIGNED_LEAF, and draws back and up to the walk's own picture
## behind him (SIGNED_OUT). All from behind him, so the last of it is the
## camera rising to the way out. The walk is his from the first frame all
## the same, as at the opening: steered, his hand goes down at once and each
## move of the picture is done in SIGNED_HURRY. _signed_k: 2 on his hand ..
## 1 on the page .. 0 the walk's picture. The page stays where it lies: it's
## there in the bowl for as long as he's in it.
## (It was a picture of his hand hanging at his side, his palm turned in to
## his leg to show the back of it: a held pose, not a man looking at his
## hand. `look_at_mark` false is that.)
static var look_at_mark := true
const LOOK_UP := 1.1
const LOOK_TURN := 0.9
const LOOK_HOLD := 1.6
const LOOK_DOWN := 1.0
const SIGNED_HANG := LOOK_UP + LOOK_TURN + LOOK_HOLD
const SIGNED_DOWN := 1.3
const SIGNED_LEAF := 1.5
const SIGNED_OUT := 2.1
const SIGNED_HURRY := 0.6
## (6 December, Gary's "19 yes" to the critic's sign-off review: in every
## one of the ten stills of his hand at first light the top left third of
## the picture was the child's bundle at his chest, from inches away, a
## smooth beige dome with no wool and no child in it.) Measured (6 December,
## a probe at first light): the bundle lies across his chest, its right end
## (his right) 0.31 m out and 1.34 m up, and the look from by his eye down to
## his hand passed 7 cm from it. His hand is held out in front of him now,
## lower and further ahead (LOOK_AT_HAND, LOOK_ELBOW, the forearm's line with
## it: LOOK_FOREARM), the camera a little out from his eye (LOOK_CAM), the
## lens a little longer (SIGNED_HAND_LENS, from 36): the look passes 20 cm
## clear of the bundle, which falls below the picture's foot, and his hand,
## the mark, the card and the page fill it with the snow ahead behind them.
const SIGNED_HAND_LENS := 28.0
const SIGNED_LEAF_LENS := 36.0
## Where his hand is held to be looked at, his elbow's hint and the way his
## fingers lie (his own frame from his feet: x to his left, y up, z ahead; m
## on a grown man), and where the camera is: by his right eye, a hand's
## length out from it.
const LOOK_AT_HAND := Vector3(-0.40, 0.98, 0.56)
const LOOK_ELBOW := Vector3(-0.46, 0.92, 0.12)
const LOOK_FINGERS := Vector3(0.38, 0.06, 0.92)
const LOOK_CAM := Vector3(-0.46, 1.51, 0.30)
## (2 December, Gary: "When we see the mark on Bram's hand it's deformed".
## Looked at in the stills, the mark was as it's drawn; it was his hand. Its
## fingers stood out stiff and spread, as his standing clip has them; it was
## asked to come up palm flat to the sky, which his wrist can't do from
## there, so it came up edge on, a flipper with a thumb; and turned over it
## was held level on a rising forearm, bent 28 degrees at the wrist. Now:
## his fingers fall into a hand's loose curl as it comes up (LOOK_CURL,
## Figure3D.curl); it comes up palm in and up to him, as far round as a
## forearm rolls (LOOK_ROLL short of where it ends); and turned over it lies
## along his forearm's own line, only rolled about it until the back of it
## is square to the camera (_look_palm). `old_look`: as it was.)
## LOOK_FOREARM: his forearm's line as his hand is held (his own frame), for
## the roll's axis.
static var old_look := false
const LOOK_ROLL := 110.0
const LOOK_FOREARM := Vector3(0.14, 0.14, 0.98)
const LOOK_CURL := 1.0
## The page, from where he stands: to his right and ahead of him (m). A
## step on from his feet: by his boot it was under the foot of the walk's
## own picture, and never seen again once the camera had drawn back.
const LEAF_AT := Vector2(0.62, 1.0)
const EMBER_SECS := 3.6
## (the picture of his hand at his side: his palm turned in to his leg,
## SIGNED_PALM, in his own frame) And a small lamp by the camera
## (SIGNED_LAMP, its light's strength): first light is ahead of him, and
## the mark, once its glow has died, is dark on skin in shade.
const SIGNED_PALM := Vector3(0.9, -0.1, 0.4)
const SIGNED_LAMP := 0.75
var _signed_lamp: OmniLight3D
## (6 December, the critic's follow-up, 30: behind his hand at first light was
## a flat navy blur, where four seconds later the walk out is a peach
## morning.) What's behind his hand is the bowl's floor, black glass: the
## dawn caught in it (ShardSet.GROUND's `dawn_glass`) while the picture is on
## his hand, so the blur behind it is peach-grey. (A warm light on it, tried
## first, lit nothing on the glass but a hard point of shine.)
static var dawn_behind_hand := true
const DAWN_GLASS := Color(0.55, 0.42, 0.36)
var _dawn_glass_k := 0.0
const DAWN_GLASS_OUT := 0.3
const LEAF_DARK_AFTER := SIGNED_HANG + 0.4
const LEAF_DARK_SECS := 3.2
var _signed_k := 0.0
var _signed_t := 0.0
var _signed_go := false
var _leaf: MeshInstance3D
var _name_mark: Decal
var _look_mark: Node3D
var _looking := false
## How far his hand is up to where it's held, 0..1 (for the camera: a bone
## asked after between frames is where its clip has it, at his side; his
## arm's reach is laid on only while the skeleton's being posed).
var _look_k := 0.0
## (the tests: the mark's on him; the page lies there; he turned his hand
## over and looked at it, to the end)
var name_marked := false
var leaf_left := false
var mark_looked := false

func _signed_dawn(away: Vector3) -> void:
	var rt := away.cross(Vector3.UP)
	var at := _bottom + rt * LEAF_AT.x + away * LEAF_AT.y
	var e := 0.12
	var n := Vector3(height(at.x - e, at.z) - height(at.x + e, at.z), 2.0 * e, height(at.x, at.z - e) - height(at.x, at.z + e)).normalized()
	# (its head a little off the way he'll go, as a thing lies that fell)
	var head := (away.rotated(Vector3.UP, 0.4))
	head = (head - n * head.dot(n)).normalized()
	if is_instance_valid(_leaf):
		_leaf.queue_free()
	if page_in_hand and _bram is Figure3D and (_bram as Figure3D)._skel != null:
		_make_held_page()
	else:
		_leaf = NameSign.leaf()
		_leaf.basis = Basis(head.cross(n).normalized(), head, n)
		_leaf.position = Vector3(at.x, height(at.x, at.z), at.z) + n * 0.014
		_set.add_child(_leaf)
		leaf_left = true
	if _bram is Figure3D and (_name_mark == null or not is_instance_valid(_name_mark)):
		_name_mark = NameSign.mark(_bram as Figure3D, "right", 1.0)
	name_marked = _name_mark != null and is_instance_valid(_name_mark)
	NameSign.set_ember(_name_mark, 1.0)
	if not is_instance_valid(_signed_lamp):
		_signed_lamp = OmniLight3D.new()
		_signed_lamp.light_color = DAWN_COL
		_signed_lamp.omni_range = 2.4
		_signed_lamp.shadow_enabled = false
		_signed_lamp.light_energy = 0.0
		_set.add_child(_signed_lamp)
	_signed_k = 2.0
	_signed_t = 0.0
	if is_instance_valid(_lift_shadow):
		_lift_shadow.queue_free()
	_lift_shadow = null
	_signed_go = false
	_look_k = 0.0


## A direction in his own frame (x to his left, y up, z ahead), in the world.
func _bram_way(v: Vector3) -> Vector3:
	var fig := _bram as Figure3D
	return (fig.global_basis.orthonormalized() * Basis(Vector3.UP, fig._yaw) * v).normalized()


## The white begins to lift: his hand starts up, the mark's glow and the
## name's light start to die, and the picture's clock starts.
func _signed_begin() -> void:
	if _signed_k <= 0.0:
		return
	_signed_go = true
	_signed_t = 0.0
	# (his hand moved now, not under the white with the rest: the walk out
	# gives his hand back to his clip as it begins, and that giving back
	# took a turn of his palm made there with it a moment later)
	if _bram is Figure3D:
		var fig := _bram as Figure3D
		if look_at_mark and fig._skel != null:
			var st := fig.stature()
			if is_instance_valid(_look_mark):
				_look_mark.queue_free()
			_look_mark = Node3D.new()
			_look_mark.name = "LookMark"
			fig.carry(_look_mark, LOOK_AT_HAND * Vector3(1, st, 1))
			fig.elbow("right", LOOK_ELBOW * st, LOOK_UP)
			fig._reach("right", _look_mark, LOOK_UP)
			# (up with his palm up and a little in to him: the hand that held it)
			if old_look:
				fig.palm("right", _bram_way(Vector3(0.14, 1.0, 0.0)), LOOK_UP * 0.8, 0.25, false, _bram_way(LOOK_FINGERS))
			else:
				fig.palm("right", _look_palm(0.0), LOOK_UP * 0.8)
				fig.curl("right", PAGE_CURL if is_instance_valid(_held_page) else LOOK_CURL, LOOK_UP)
			fig.eyes_on(fig.to_world(LOOK_AT_HAND * Vector3(1, st, 1)))
			_looking = true
		else:
			fig.palm("right", SIGNED_PALM, 0.05, 0.0, true)
	if is_instance_valid(_held_page) and _looking:
		_page_begin()
	if is_instance_valid(_name_mark):
		var tw := create_tween()
		if _looking and is_instance_valid(_held_page) and mark_takes_light:
			# (22 December, Gary: "Light in brams hand at end should be back
			# of his hand at the moment it's on the front". The mark began to
			# die as his hand came over, and was dark on the back of his hand
			# by the time the page lay open under his fingers with his name
			# alight on it: the last light in the picture was in his palm.
			# Now the light goes the other way. The mark is banked low while
			# the card flares white and opens (the page's the brighter then);
			# as his name on the page dies to ink the mark takes its light,
			# up to its full glow as the name goes dark, so the last light in
			# the close-up is the mark on the back of his hand; held as the
			# page goes to his coat, and dying as the picture draws back.)
			tw.tween_interval(PAGE_EMBER_AT)
			tw.tween_method(func(v: float) -> void: NameSign.set_ember(_name_mark, v), 1.0, MARK_BANKED, maxf(0.2, PAGE_T_CARD + 0.15 - PAGE_EMBER_AT)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			# (up in the first part of the name's dying, MARK_UP_IN of it, so it's
			# at its full glow for most of a second with the page still under
			# his fingers: the stills showed it only reaching it as his hand left)
			var dying := maxf(0.2, PAGE_NAME_DARK - PAGE_T_CARD - 0.15)
			tw.tween_method(func(v: float) -> void: NameSign.set_ember(_name_mark, v), MARK_BANKED, 1.0, dying * MARK_UP_IN).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			tw.tween_interval(dying * (1.0 - MARK_UP_IN))
			tw.tween_callback(func() -> void: mark_took_light = true)
			tw.tween_interval(MARK_LIT_HOLD)
			tw.tween_method(func(v: float) -> void: NameSign.set_ember(_name_mark, v), 1.0, 0.0, PAGE_EMBER_DIE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		elif _looking and is_instance_valid(_held_page):
			# (2 December, evening: glowing until his hand turns over with the
			# page, and dying as he puts it away)
			tw.tween_interval(PAGE_EMBER_AT)
			tw.tween_method(func(v: float) -> void: NameSign.set_ember(_name_mark, v), 1.0, 0.0, PAGE_EMBER_DIE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		elif _looking:
			# (whole as his hand comes over and it's first seen, and dying
			# while he looks at it: begun as his hand came up, it was half
			# gone before the back of his hand was in the picture)
			tw.tween_interval(LOOK_UP + LOOK_TURN * 0.7)
			tw.tween_method(func(v: float) -> void: NameSign.set_ember(_name_mark, v), 1.0, 0.0, LOOK_HOLD + 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		else:
			tw.tween_interval(0.5)
			tw.tween_method(func(v: float) -> void: NameSign.set_ember(_name_mark, v), 1.0, 0.0, EMBER_SECS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if is_instance_valid(_leaf):
		var lm := _leaf.material_override as ShaderMaterial
		var lt := create_tween()
		lt.tween_interval(LEAF_DARK_AFTER)
		lt.tween_method(func(v: float) -> void:
			if is_instance_valid(_leaf):
				lm.set_shader_parameter("glow", v), 1.0, 0.0, LEAF_DARK_SECS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		if _bram is Figure3D and not _looking:
			(_bram as Figure3D).eyes_on(_leaf.position)


## The picture's clock at first light (_signed_dawn), and his hand turned
## over as it's looked at: a frame of it.
func _signed_step(delta: float) -> void:
	if _skipping or not _out:
		_signed_end()
	if not _signed_go or _signed_k <= 0.0:
		return
	var was := _signed_k
	_signed_t += delta
	var want := 2.0
	var t := _signed_t - SIGNED_HANG
	if _paging:
		# (2 December, evening) his own page: on his hand till it's put away,
		# then straight out to the walk (there's nothing lying ahead of him)
		t = _signed_t - PAGE_T_AWAY
		if t > 0.0:
			want = 1.0 - clampf(t / SIGNED_OUT, 0.0, 1.0)
	elif t > 0.0:
		want = 2.0 - clampf(t / SIGNED_DOWN, 0.0, 1.0)
		t -= SIGNED_DOWN + SIGNED_LEAF
		if t > 0.0:
			want = 1.0 - clampf(t / SIGNED_OUT, 0.0, 1.0)
	if _vel.length() > 0.08 or _move_target != Vector3.INF:
		if _paging and page_opened and _signed_k >= 2.0 and not page_name_dark:
			# (the critic's fourth review, 6: his name goes dark in the
			# picture, quickly, before it leaves his hand)
			_name_dark_now()
		else:
			_signed_k = maxf(0.0, _signed_k - delta / SIGNED_HURRY)
	_signed_k = minf(_signed_k, want)
	if _looking:
		_look_k = smoothstep(0.0, 1.0, clampf(_signed_t / LOOK_UP, 0.0, 1.0))
	else:
		_look_k = move_toward(_look_k, 0.0, delta / LOOK_DOWN)
	# his hand turned over, once it's up: his palm round from up, in towards
	# him, to down and a little away, so the back of it is to his face
	if _looking and _signed_k >= 2.0 and _bram is Figure3D:
		var u := smoothstep(0.0, 1.0, clampf((_signed_t - LOOK_UP) / LOOK_TURN, 0.0, 1.0))
		if _signed_t > LOOK_UP and old_look:
			var a := u * PI * 0.94
			(_bram as Figure3D).palm_to("right", _bram_way(Vector3(sin(a) + 0.14 * (1.0 - u), cos(a), 0.24 * u)), _bram_way(LOOK_FINGERS))
		elif not old_look:
			# (every frame, the rise too: the camera's place goes with him)
			(_bram as Figure3D).palm_to("right", _look_palm(u))
		if _signed_t > LOOK_UP + LOOK_TURN + LOOK_HOLD * 0.6:
			mark_looked = true
	# (his hand his clip's again as the picture leaves it, his eyes to the
	# page; and off the page as it leaves that)
	var page_out := false
	if was >= 2.0 and _signed_k < 2.0 and _paging:
		# (into his coat with it as the picture draws back; at once if he's
		# walked on. And the picture straight on out: there's nothing ahead
		# of him to look at)
		page_out = true
		if _vel.length() > 0.08 or _move_target != Vector3.INF:
			_page_away()
			_look_over(0.35)
		else:
			_page_to_coat()
		if _signed_k > 1.0:
			_signed_k = 1.0
	if was >= 2.0 and _signed_k < 2.0 and _bram is Figure3D and not page_out:
		_look_over(LOOK_DOWN if _signed_k > 1.0 else 0.35)
		if is_instance_valid(_leaf) and _signed_k > 0.0:
			(_bram as Figure3D).eyes_on(_leaf.position)
	if was >= 1.0 and _signed_k < 1.0 and _bram is Figure3D:
		(_bram as Figure3D).eyes_on(null)
	if _signed_k <= 0.0:
		_signed_end()


## The way his palm faces `u` of the way through its turning over (world).
## Turned over (1): away from the camera that looks down on it, so the back
## of his hand and its mark are square to the picture; his fingers are left
## on along his forearm (no way is asked for them), so his wrist isn't bent
## to get there. Before that, the same rolled back about his forearm's line
## by LOOK_ROLL, the way that has his palm up and in to him.
func _look_palm(u: float) -> Vector3:
	var fig := _bram as Figure3D
	var st := fig.stature()
	var cam := fig.to_world(LOOK_CAM * Vector3(1, st, 1))
	var hand := fig.to_world(LOOK_AT_HAND * Vector3(1, st, 1))
	var over := (hand - cam).normalized()
	var axis := _bram_way(LOOK_FOREARM)
	over = (over - axis * over.dot(axis)).normalized()
	var a := deg_to_rad(LOOK_ROLL)
	var up_in := (Vector3.UP * 0.8 - _bram_way(Vector3(0, 0, 1)) * 0.6).normalized()
	var way := 1.0 if (Basis(axis, a) * over).dot(up_in) >= (Basis(axis, -a) * over).dot(up_in) else -1.0
	return (Basis(axis, way * a * (1.0 - clampf(u, 0.0, 1.0))) * over).normalized()


## His hand back down to his side (or, as it was, his palm given back to his
## clip), over `secs`.
func _look_over(secs: float) -> void:
	if not is_instance_valid(_bram) or not (_bram is Figure3D):
		return
	var fig := _bram as Figure3D
	fig.palm("right", Vector3.ZERO, secs)
	fig.curl("right", 0.0, secs)
	if _looking:
		_looking = false
		fig._reach("right", null, secs)
		fig.elbow("right", Vector3.INF, secs)
		var lm := _look_mark
		_look_mark = null
		if is_instance_valid(lm):
			get_tree().create_timer(secs + 0.1, false).timeout.connect(func() -> void:
				if is_instance_valid(lm):
					lm.queue_free())


## His own page (2 December, evening, Gary: "Rather then having the paper on
## the ground after the battle have the card he used to summon turn into the
## paper in his hand with his name on it and him put it away"). Since 30
## November a page of Orlanthe's book had come down out of her light as she
## went and lay in the snow a step ahead of him, his name on it. Now nothing
## falls and nothing lies there. As the white lifts, his right hand comes up
## and turns over as it did (from by his right eye, as he sees it: the mark
## on the back of his hand, its coal still in it), and held out from his
## fingers is the card he signed and called her with, the Last Page's own
## painting on it, face up to him (PAGE_CARD of a Sigil's size; pinched at
## its foot between his thumb and his fingers, PAGE_PINCH). Its light comes
## up white through it (PAGE_WHITE_AT of PAGE_CARD_SECS), a breath of its
## light goes up off it, and it opens out into a page: the paper of her
## book, bigger than the card was, his name across the foot of it in the
## light it was written in (NameSign.leaf, PAGE_SIZE), a page's rustle with
## it. He looks at it while his name and the mark on his hand both die to
## ink (PAGE_READ). Then he puts it away: his hand goes down to his coat's
## pocket at his right hip (PAGE_POCKET), the page turned to hang from his
## fingers, and in and down out of sight (PAGE_POCKET_IN, _page_sink), with
## the cloth's sound, and a press of his hand on it there;
## while the picture draws back and up to the walk's own, behind him
## (SIGNED_OUT). Steered before it's done, it's put away at once
## (_page_away) and the walk is his.
## `page_in_hand` false: the page lies in the snow, as it was (the tests'
## before). `page_carded`, `page_opened`, `page_stowed`: the tests'.
static var page_in_hand := true
const PAGE_CARD := 0.27
const PAGE_SIZE := Vector2(0.13, 0.18)
## Where its foot is held (the palm's own frame: y out of the palm, z to the
## fingers): at the ends of his fingers, a little on the palm's side of
## them; and how far in under them its foot goes.
const PAGE_PINCH := Vector3(0.0, 0.012, 0.1)
const PAGE_GRIP := 0.022
const PAGE_CURL := 0.45
## The light off it as it opens (its lamp's peak; held close to a page under
## a lens this long it burned the page white, his name and all), and how much
## the paper shines of itself.
const PAGE_FLARE := 0.22
const PAGE_LIT := 0.03
## His coat's pocket, at his right hip on the front of the coat (his own frame
## from his feet, x to his left; a grown man's), and in and down from there;
## his palm in to his hip, his fingers down, the page hanging from them; his
## elbow back. Seen from behind him as the picture draws back to the walk:
## (POCKET_OUT, the child's card's, is up under his collar, and from behind
## his hand there was at his face.)
const PAGE_POCKET := Vector3(-0.24, 1.0, 0.1)
const PAGE_POCKET_IN := Vector3(-0.21, 0.9, 0.06)
const PAGE_POCKET_PALM := Vector3(0.95, 0.0, -0.3)
const PAGE_POCKET_FINGERS := Vector3(0.0, -1.0, 0.15)
const PAGE_POCKET_ELBOW := Vector3(-0.3, 1.12, -0.14)
## Its clock from the white starting to lift (s): his hand up and turned over
## (LOOK_UP, LOOK_TURN), a breath, the card opened into the page
## (PAGE_CARD_SECS: white by PAGE_WHITE_AT of it, open from there), looked at
## (PAGE_READ), then put away (PAGE_T_AWAY on: POCKET_ACROSS, POCKET_SLIDE,
## POCKET_PAT) as the picture draws back.
const PAGE_CARD_SECS := 1.0
const PAGE_WHITE_AT := 0.45
const PAGE_READ := 1.7
const PAGE_T_OPEN := LOOK_UP + LOOK_TURN + 0.25
const PAGE_T_CARD := PAGE_T_OPEN + PAGE_CARD_SECS
const PAGE_T_AWAY := PAGE_T_CARD + PAGE_READ
## (the critic's fourth review, 6) His name ink on the page by here, while
## it's still on his hand in the picture; and the test's: it was.
const PAGE_NAME_DARK := PAGE_T_AWAY - 0.4
var page_name_dark := false
## (steered on before it's gone: it goes now, quickly, the picture held on
## the page that long, NAME_DARK_QUICK)
const NAME_DARK_QUICK := 0.35
var _name_tw: Tween
var _name_quick := false

func _name_dark_now() -> void:
	if _name_quick or page_name_dark:
		return
	_name_quick = true
	if _name_tw != null and _name_tw.is_valid():
		_name_tw.kill()
	var leaf := _held_page.get_node_or_null("Leaf") as MeshInstance3D if is_instance_valid(_held_page) else null
	if leaf == null or not leaf.visible:
		page_name_dark = true
		return
	var lm := leaf.material_override as ShaderMaterial
	var from := float(lm.get_shader_parameter("glow"))
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void:
		if is_instance_valid(leaf):
			lm.set_shader_parameter("glow", v), from, 0.12, NAME_DARK_QUICK).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func() -> void: page_name_dark = true)
const PAGE_EMBER_AT := LOOK_UP + LOOK_TURN * 0.7
const PAGE_EMBER_DIE := 3.0
## (22 December) The mark takes the page's light (_signed_begin): how low it's
## banked while the page is the brighter, and how long it's held at its full
## glow after his name has gone to ink, before it dies. `mark_takes_light`
## false: dying from the moment his hand comes over, as until then (the
## tests' before); `mark_took_light`: it came up as the name went dark (the
## tests').
static var mark_takes_light := true
const MARK_BANKED := 0.4
const MARK_UP_IN := 0.6
const MARK_LIT_HOLD := 1.2
var mark_took_light := false
var page_carded := false
var page_opened := false
var page_stowed := false
var _held_page: Node3D
var _paging := false
var _page_open := 0.0
var _page_white := 0.0
var _page_sink := 0.0
var _page_hang := 0.0
var _page_going := false

## The card he called her with, in his hand, and the page it opens into
## (hidden: _page_open), made under the white.
func _make_held_page() -> void:
	if is_instance_valid(_held_page):
		_held_page.queue_free()
	var root := Node3D.new()
	root.name = "HisPage"
	var card := sigil_card(PAGE_LIGHT, WhiteSkyDuel.SUMMON)
	card.name = "Card"
	card.scale = Vector3.ONE * PAGE_CARD
	card.set_instance_shader_parameter("white_k", 0.0)
	card.set_instance_shader_parameter("heat", 0.8)
	root.add_child(card)
	var leaf := NameSign.leaf(PAGE_SIZE, true)
	leaf.name = "Leaf"
	var lm := leaf.material_override as ShaderMaterial
	lm.set_shader_parameter("glow", 1.0)
	lm.set_shader_parameter("lit", PAGE_LIT)
	leaf.visible = false
	root.add_child(leaf)
	var l := OmniLight3D.new()
	l.name = "Light"
	l.light_color = PAGE_PAPER
	l.light_energy = 0.0
	l.omni_range = 0.6
	l.shadow_enabled = false
	l.position = Vector3(0, 0.0, 0.16)
	root.add_child(l)
	_set.add_child(root)
	_held_page = root
	_paging = true
	page_carded = true
	page_name_dark = false
	_name_quick = false
	_page_open = 0.0
	_page_white = 0.0
	_page_sink = 0.0
	_page_hang = 0.0
	_page_going = false
	var fig := _bram as Figure3D
	if fig._skel != null and not fig._skel.skeleton_updated.is_connected(_on_page):
		fig._skel.skeleton_updated.connect(_on_page)


## The white lifting: the card's light and its opening into the page, on
## their own clock.
func _page_begin() -> void:
	if not is_instance_valid(_held_page):
		return
	var card := _held_page.get_node_or_null("Card") as MeshInstance3D
	var leaf := _held_page.get_node_or_null("Leaf") as MeshInstance3D
	var lamp := _held_page.get_node_or_null("Light") as OmniLight3D
	var tw := create_tween()
	tw.tween_interval(PAGE_T_OPEN)
	# its light up white through it
	tw.tween_method(func(v: float) -> void:
		_page_white = v
		if is_instance_valid(card):
			card.set_instance_shader_parameter("white_k", v)
			card.set_instance_shader_parameter("heat", lerpf(0.8, 2.6, v))
		if is_instance_valid(lamp):
			lamp.light_energy = PAGE_FLARE * v, 0.0, 1.0, PAGE_CARD_SECS * PAGE_WHITE_AT).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		if _skipping or not is_instance_valid(_held_page):
			return
		page_opened = true
		if is_instance_valid(leaf):
			leaf.visible = true
		_snd("page_flutter" if Sfx.has_file("page_flutter") else "page_turn", 1.15, -2.0)
		_snd("page_turn", 1.3, -6.0))
	# and open into the page
	tw.tween_method(func(v: float) -> void:
		_page_open = v
		if is_instance_valid(lamp):
			lamp.light_energy = lerpf(PAGE_FLARE, PAGE_FLARE * 0.3, v), 0.0, 1.0, PAGE_CARD_SECS * (1.0 - PAGE_WHITE_AT)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# his name dying to ink as he looks at it
	# (4 December, the critic's fourth review, 6: it was still dying as the
	# page went to his coat and the picture drew back, so the end of it was
	# off the picture. Now it's ink by PAGE_NAME_DARK, the page still on his
	# hand and the picture still on it; the shot as long as it was)
	if is_instance_valid(leaf):
		var lm := leaf.material_override as ShaderMaterial
		var gt := create_tween()
		_name_tw = gt
		gt.tween_interval(PAGE_T_CARD + 0.15)
		gt.tween_method(func(v: float) -> void:
			if is_instance_valid(leaf):
				lm.set_shader_parameter("glow", v), 1.0, 0.12, PAGE_NAME_DARK - PAGE_T_CARD - 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		gt.tween_callback(func() -> void: page_name_dark = true)
	if is_instance_valid(lamp):
		var lt := create_tween()
		lt.tween_interval(PAGE_T_CARD + 0.3)
		lt.tween_property(lamp, "light_energy", 0.0, PAGE_READ).set_trans(Tween.TRANS_SINE)


## Into his coat with it (the picture drawing back behind him the while):
## his hand to the opening at his collar, the page turned to hang from his
## fingers, in and down, a press there, and his hand back to his side.
func _page_to_coat() -> void:
	if _page_going or not is_instance_valid(_held_page) or not (_bram is Figure3D):
		_page_away()
		_look_over(0.35)
		return
	_page_going = true
	var fig := _bram as Figure3D
	var st := fig.stature()
	var lm := _look_mark
	var from: Vector3 = lm.position if is_instance_valid(lm) else LOOK_AT_HAND * Vector3(1, st, 1)
	var mouth := PAGE_POCKET * Vector3(1, st, 1)
	var inside := PAGE_POCKET_IN * Vector3(1, st, 1)
	fig.eyes_on(null)
	fig.elbow("right", PAGE_POCKET_ELBOW * st, POCKET_ACROSS)
	fig.palm("right", _bram_way(PAGE_POCKET_PALM), POCKET_ACROSS, 0.15, false, _bram_way(PAGE_POCKET_FINGERS))
	fig.curl("right", 0.3, POCKET_ACROSS)
	create_tween().tween_property(self, "_page_hang", 1.0, POCKET_ACROSS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if is_instance_valid(lm):
		create_tween().tween_method(func(u: float) -> void:
			if is_instance_valid(lm):
				# (out from him a little on the way down, clear of his coat)
				lm.position = from.lerp(mouth, u) + Vector3(-0.08, 0.0, 0.04) * sin(u * PI), 0.0, 1.0, POCKET_ACROSS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _wait(POCKET_ACROSS)
	if _skipping or not is_instance_valid(_held_page):
		_page_away()
		return
	if is_instance_valid(lm):
		create_tween().tween_method(func(u: float) -> void:
			if is_instance_valid(lm):
				lm.position = mouth.lerp(inside, u), 0.0, 1.0, POCKET_SLIDE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	create_tween().tween_property(self, "_page_sink", 1.0, POCKET_SLIDE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_snd("box_open", 1.35, -12.0)   # (the cloth of his coat, as the child's card into it did)
	await _wait(POCKET_SLIDE)
	_page_away()
	# a press on it there, his hand flat
	fig.palm("right", _bram_way(PAGE_POCKET_PALM), POCKET_PAT * 0.5, 0.6, false, _bram_way(Vector3(0.1, -0.95, 0.3)))
	await _wait(POCKET_PAT)
	_look_over(0.6)


## Put away (or put away at once: he's walked on, or the memory's ending).
func _page_away() -> void:
	if not page_stowed:
		page_stowed = true
	if is_instance_valid(_held_page):
		_held_page.queue_free()
	_held_page = null
	if is_instance_valid(_bram) and _bram is Figure3D:
		var fig := _bram as Figure3D
		if fig._skel != null and fig._skel.skeleton_updated.is_connected(_on_page):
			fig._skel.skeleton_updated.disconnect(_on_page)


## Where the middle of the card or the page is, and its frame, from his palm
## as drawn now: held out from the ends of his fingers, face out of the
## back of his hand (to his eyes, his hand turned over), its foot under his
## fingertips and its top away from his wrist; and, going into his coat
## (_page_hang), hanging from his fingers face to his chest, sliding on
## down past them (_page_sink).
func _page_xf(palm: Transform3D, tall: float) -> Transform3D:
	var py := palm.basis.y.normalized()
	var pz := palm.basis.z.normalized()
	var n := -py   # (its face the way the back of his hand faces)
	var up := pz
	var x := up.cross(n).normalized()
	var foot := palm.origin + py * PAGE_PINCH.y + pz * (PAGE_PINCH.z - PAGE_GRIP)
	var at := foot + up * tall * 0.5
	if _page_sink > 0.0:
		var k := smoothstep(0.0, 1.0, _page_sink)
		at += pz * 0.12 * k + py * 0.02 * k
	return Transform3D(Basis(x, up, n), at)


## The card or the page on his hand, as his hand is drawn this frame (inside
## the skeleton's own pass, after his reach and his hand's turn); the card
## the size it is until it opens, the page growing out of it.
func _on_page() -> void:
	if not is_instance_valid(_held_page) or not is_instance_valid(_bram) or not (_bram is Figure3D):
		return
	var fig := _bram as Figure3D
	var palm := fig.palm_frame("right")
	var o := clampf(_page_open, 0.0, 1.2)
	var card_tall := PAGE_CARD * CARD_SIZE.y
	var tall := lerpf(card_tall, PAGE_SIZE.y, clampf(o, 0.0, 1.0))
	_held_page.global_transform = _page_xf(palm, tall)
	var card := _held_page.get_node_or_null("Card") as Node3D
	var leaf := _held_page.get_node_or_null("Leaf") as Node3D
	if card != null:
		# (shrinking into the page's light as it opens)
		card.scale = Vector3.ONE * PAGE_CARD * maxf(0.001, 1.0 - smoothstep(0.0, 0.45, o))
		card.visible = o < 0.45
	if leaf != null:
		var grow := lerpf(card_tall / PAGE_SIZE.y, 1.0, o)
		var shrink := lerpf(1.0, 0.6, smoothstep(0.0, 1.0, _page_sink))
		leaf.scale = Vector3.ONE * maxf(0.001, grow * shrink)
		# (just off the card's face: it's what's seen, not the card behind it)
		leaf.position = Vector3(0, 0, 0.004)


## The picture at first light over (or cut short): his hand and his eyes his
## clip's again, the lamp gone.
func _signed_end() -> void:
	var was := _signed_k
	_signed_k = 0.0
	if _paging:
		if not _page_going:
			_page_away()
		_paging = false
	if is_instance_valid(_signed_lamp):
		_signed_lamp.queue_free()
	_signed_lamp = null
	if _signed_go and is_instance_valid(_bram) and _bram is Figure3D:
		_look_over(0.3)
		if was >= 1.0:
			(_bram as Figure3D).eyes_on(null)
	_signed_go = false


## Where the picture is at first light: [the camera on his hand, his hand,
## its lens, the camera on the page, the page, its lens], from where he
## stands (`p`), the way he's facing (`f`) and his right (`r`).
func _signed_keys(p: Vector3, f: Vector3, r: Vector3) -> Array:
	var hand := p + r * 0.32 + Vector3(0, 0.82, 0)
	var st := 1.0
	if _bram is Figure3D and (_bram as Figure3D)._skel != null:
		var pf := (_bram as Figure3D).palm_frame("right")
		hand = pf.origin - pf.basis.y.normalized() * NameSign.MARK_BACK
		st = (_bram as Figure3D).stature()
	var on_hand := hand + (r * 0.85 - f * 0.45 + Vector3(0, 0.12, 0)).normalized() * 0.5
	var lens := 27.0
	if look_at_mark:
		# (from by his right eye, down on it: on its way up from his side
		# to where it's held, _look_k)
		on_hand = p - r * LOOK_CAM.x + f * LOOK_CAM.z + Vector3(0, LOOK_CAM.y * st, 0)
		lens = SIGNED_HAND_LENS
		if _bram is Figure3D:
			hand = hand.lerp((_bram as Figure3D).to_world(LOOK_AT_HAND * Vector3(1, st, 1)), _look_k)
	if _paging:
		# (2 December, evening) its eyes on his hand and the page held out
		# from it; nothing lies ahead of him to come down to
		if is_instance_valid(_held_page) and not _page_going:
			hand = hand.lerp(_held_page.global_position, 0.4 * clampf(_page_open, 0.0, 1.0) + 0.2)
		return [on_hand, hand, lens, on_hand, hand, lens]
	var leaf := _leaf.position if is_instance_valid(_leaf) else p + r * LEAF_AT.x + f * LEAF_AT.y
	return [on_hand, hand, lens, leaf - f * 0.62 + r * 0.3 + Vector3(0, 0.6, 0), leaf, SIGNED_LEAF_LENS]


func _first_light(toward: Vector3) -> void:
	_calm = true
	_raining = false
	# (3 December, the critic's third review, 6: the bundle at first light
	# with no flat discs on it. Where the night was skipped before his hand
	# brushed it, the lumps of snow that lay on it in the crater were still
	# there at dawn; he's carried it inside his coat all night)
	if is_instance_valid(_baby):
		var cover := _baby.get_node_or_null("SnowCover")
		if cover != null:
			cover.queue_free()
	_gust_k = 0.0
	_gust_t = -1.0
	_gust_next = INF
	_walk_storm = 0.1
	_coat_wind = COAT_WIND * 0.1
	for part in [_blown, _mist]:
		if part != null and is_instance_valid(part):
			(part as GPUParticles3D).emitting = false
			(part as GPUParticles3D).visible = false
	for part in [_snow, _near_snow]:
		if part != null and is_instance_valid(part):
			(part as GPUParticles3D).amount_ratio = 0.16
			(part as GPUParticles3D).speed_scale = 0.3
	# where the light's coming up, and where it shines from (a little up the
	# sky, so it lies along the snow)
	var sun := (toward + Vector3(0, -0.04, 0)).normalized()
	var from := (toward + Vector3(0, 0.15, 0)).normalized()
	_set_sky_k(0.0)
	if _sky != null:
		_sky.set_shader_parameter("tear_open", 0.0)
		_sky.set_shader_parameter("aurora", 0.0)
		_sky.set_shader_parameter("dawn", DAWN_K)
		_sky.set_shader_parameter("sun_dir", sun)
		# (the moon's down. Not straight down: the sky's shader takes a cross
		# product of it with "up", and a moon dead under the world made every
		# pixel of the sky not-a-number, black, with a white glow round all
		# that stood against it)
		_sky.set_shader_parameter("moon_dir", Vector3(-toward.x, -0.8, -toward.z).normalized())
	if _env != null:
		_env.fog_light_color = DAWN_HAZE
		_env.fog_density = 0.014
		_fog_base = _env.fog_density
		_env.ambient_light_color = Color(0.36, 0.4, 0.58)
		_env.ambient_light_energy = 0.46
		if _env.volumetric_fog_enabled:
			_env.volumetric_fog_density = 0.005
	if _moon != null:
		_moon.look_at_from_position(Vector3.ZERO, -from, Vector3.UP)
		_moon.light_color = DAWN_COL
		_moon.light_energy = DAWN_ENERGY
		_moon.light_volumetric_fog_energy = 0.3
	if _tear_light != null:
		_tear_light.light_color = Color(0.6, 0.68, 1.0)
		_tear_light.light_energy = 0.22
	if _fill != null:
		# (on his back, from where the camera follows him)
		_fill.look_at_from_position(Vector3.ZERO, (toward + Vector3(0, -0.7, 0)).normalized(), Vector3.UP)
		_fill.light_energy = 0.5
	if _range_mat != null:
		_range_mat.set_shader_parameter("lit", 0.5)
		_range_mat.set_shader_parameter("lit_dir", from)
		_range_mat.set_shader_parameter("haze", DAWN_FAR)
	if _ground_mat != null:
		_ground_mat.set_shader_parameter("sparkle", 0.5)
		_ground_mat.set_shader_parameter("blow", 0.25)
		_ground_mat.set_shader_parameter("ring", Vector4(0.0, 0.0, 0.0, 0.0))
	ice_sky(0.22)
	# the crater's light went with the child
	_crater_k = 0.1
	# (and the bounce baked for the night: dawn's comes from wherever he
	# walks out, so it isn't baked)
	if BAKED_LIGHT:
		BakedLight.off(_set)
	_shaft_k = 0.0
	_child_beacon(false)
	if is_instance_valid(_hunter_light):
		_hunter_light.queue_free()


## He walks on by himself (_auto's way), or comes to a stand: a frame of it.
func _auto_step(delta: float) -> void:
	if not is_instance_valid(_bram) or _bram.get_parent() != _set:
		return
	_vel = _vel.move_toward(_auto * WALK_SPEED * OUT_PACE * _climb_pace(_auto), WALK_ACCEL * delta)
	var speed := _vel.length()
	if speed > 0.02:
		# (round the ice, walking on by himself too)
		var want := _flat + Vector3(_vel.x, 0.0, _vel.z) * delta
		var nf := _off_ice(_flat, want)
		_brush_ice(want, nf, delta)
		_flat = Vector3(nf.x, 0.0, nf.z)
		_bram.position = Vector3(_flat.x, _walk_ground(_flat.x, _flat.z), _flat.z)
		if _bram is PaperDoll and speed > 0.05:
			(_bram as PaperDoll).face(_vel.normalized(), _cam)
	_set_walking(_bram, speed > 0.12)
	if _bram is Figure3D:
		(_bram as Figure3D).pace = speed / _stride_now()


## How long his stride is now, of his clip's own (1 without SlopeFeet, which
## is what shortens it).
func _stride_now() -> float:
	return clampf(_climb_k, 0.5, 1.0) if _slope != null and is_instance_valid(_slope) else 1.0


## The line of his prints, seen from a long way off: a soft dark furrow laid
## where he has walked (the prints themselves are a few pixels from across
## the bowl). Not on the bowl's glass; unseen on the walk itself (the prints
## are there), TRACK_SEEN of itself in the shot from the rim.
const TRACK_W := 0.5
const TRACK_SEEN := 0.9

func _track_step() -> void:
	if not is_instance_valid(_bram) or _bram.get_parent() != _set:
		return
	var p := Vector3(_bram.position.x, 0.0, _bram.position.z)
	if Vector2(p.x - CRATER.x, p.z - CRATER.z).length() < CRATER_R * 0.8:
		return
	var n := _track_pts.size()
	if n > 0 and _track_pts[n - 1].distance_to(p) < 0.3:
		return
	_track_pts.append(p)
	if _track == null:
		_track = MeshInstance3D.new()
		_track.mesh = ImmediateMesh.new()
		var tm := StandardMaterial3D.new()
		tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		tm.vertex_color_use_as_albedo = true
		tm.albedo_color = Color(0.03, 0.035, 0.1, 0.0)
		tm.cull_mode = BaseMaterial3D.CULL_DISABLED
		tm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		_track.material_override = tm
		_track.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_set.add_child(_track)
	n = _track_pts.size()
	if n < 2:
		return
	var im := _track.mesh as ImmediateMesh
	im.clear_surfaces()
	for half in 2:
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in n:
			var a := _track_pts[maxi(i - 1, 0)]
			var c := _track_pts[mini(i + 1, n - 1)]
			var dir := (c - a).normalized()
			var out := dir.cross(Vector3.UP) * (TRACK_W * 0.5) * (1.0 if half == 0 else -1.0)
			var mid := _track_pts[i]
			var edge := mid + out
			# (soft at its ends as at its sides)
			var ends := minf(1.0, float(mini(i, n - 1 - i)) / 3.0 + 0.25)
			im.surface_set_color(Color(1, 1, 1, 0.0))
			im.surface_add_vertex(Vector3(edge.x, height(edge.x, edge.z) + 0.035, edge.z))
			im.surface_set_color(Color(1, 1, 1, ends))
			im.surface_add_vertex(Vector3(mid.x, height(mid.x, mid.z) + 0.035, mid.z))
		im.surface_end()


# --- a small hand (15 November) -------------------------------------------------
## Gary's yes to "a small hand: on the walk out, a tiny hand comes up out of
## his coat and catches one of the last falling lights". A last light comes
## down to them as he climbs out of the bowl (the white card: below); the
## picture comes in over his left shoulder from behind (_hand_k: the walk's
## own camera, drawn in; the walk stays his under it); a small hand in a
## sleeve of the blanket's wool comes up by his shoulder, open, and takes it;
## the child's tune is heard (Sfx "child_tune": Gary's, or the stand-in); and
## it goes back down into the blanket with it. (16 November: a model of its
## own now, _make_tiny_hand, up out of the bundle in front of his left
## shoulder, _tiny_xf; it was round shapes, carried over his shoulder joint,
## and its sleeve went down through him.)
##
## 15 November, later (Gary, to "the line after the small hand instead: the
## hand comes up out of his coat like a shoot, catches its light, and then
## 'Come on then, Sprout.'": "yes but we want to clearly see the hand take
## the card", and then, shown it as one of the night's Sigils with the
## game's card back on it: "card in hand should be the white card"; and that
## evening: "we need to make it so the baby doesnt catch the white card let
## it be a normal card that lands in his hand then turns white", turning
## white straight away, for a moment). What comes down is one of the night's
## own Sigils, its painted face to the camera (_make_held_card), turning over
## as it flutters down. Once the small hand has it, the white climbs it from
## the fingers to its top (_mote_white, HAND_WHITE_*): for a moment it's the
## white card, the one that comes down to the hero at midnight twenty years
## on, a sign of it; and as the hand takes it down into his coat the white
## goes out of it, an ordinary card again. The hand is
## up and open, its back to the camera and its palm ahead; the card comes
## down beyond it and settles upright against the palm, so the hand is seen
## against the white of it; the fingers come together onto its near face and
## the thumb goes round under its lower edge behind it: it's held between
## them, standing up over the hand, flaring as it's taken. (Held the other
## way round first, palm to the camera and the fingers curled over the
## card's edge: single joints, they went through it, and Gary saw it. Since
## 16 November the fingers bend at all three joints, and how far each closes
## is worked out from where the card is: _tiny_grip.) It's held there
## HAND_HOLD seconds. Bram's
## head comes round and down to it (the side of his face is seen: Gary, the
## same day, "we can see the side of the face it will be clear who he is
## anyway"), and HAND_LINE_AFTER the take he says it: "Come on then,
## Sprout." (COME_ON; said over the walk, _say_passing: nothing waits for
## it), the card white in the small fist. Then the hand takes the card down
## into his coat, the white going out of it.
const HAND_AT := 7.9
const HAND_LENS := 30.0
## The camera for it, from where he stands: to his left, up, behind (m).
## (16 November: closer in and higher over his left shoulder, looking down
## past it at the hand up out of the blanket in front of him; it was set
## for the hand up by his shoulder, 1.1 m back.)
const HAND_CAM := Vector3(0.42, 1.80, 0.50)
## Where the hand's wrist is when it's up, off his left shoulder joint in
## his own frame (x to his left, z ahead); how it's turned (its fingers up and
## a little out and forward, its palm ahead, the back of it to the camera
## behind him: radians about x, y, z of his frame); and how far back down
## its own forearm it starts, in the blanket in his arm.
## (16 November, Gary: "hand goes through bram". It was 5 cm ahead of his
## shoulder joint and leaning in over it, so its sleeve, running down from
## the wrist, went down through his shoulder and his collar. Now it's out
## in front of his shoulder, clear of his coat, where the child in his left
## arm can reach up to, its forearm coming up out of the bundle:
## tests/held_child_probe.gd "hand" measures how much of it is inside him.)
## (6 December, the critic's sign-off review, 22: the knitted sleeve from his
## collar to the little hand was longer than Bram's head is tall, a child of
## three or four, not an infant.) Lower and nearer (from 0.08 up and 0.32
## ahead): the hand comes up just over his collar, an infant's reach, about a
## third less arm showing.
const TINY_AT := Vector3(0.0, -0.01, 0.28)
const TINY_TURN := Vector3(-0.15, 0.0, -0.10)
const TINY_DOWN := 0.22
## The card in the small hand: its size (of a falling Sigil's, CARD_SIZE:
## 8.2 by 11.5 cm, a little bigger than the game's 6.3 by 8.8, to be seen in
## so small a hand), the colour of its light once it's turned white (the
## white light's at midnight, Ashford._the_white_light), how bright the white
## card's own face was (LAST_CARD_SHINE: until the evening of 15 November,
## when it was the white card that came down), the glow about it and the
## light it gives, and where its middle sits
## in the hand's own frame once it's held (its lower edge down by the
## thumb, just clear of the palm, ahead of it).
const LAST_CARD := 0.273
const LAST_CARD_COL := Color(0.85, 0.9, 1.0)
const LAST_CARD_SHINE := 1.1
const LAST_CARD_GLOW := 0.22
const LAST_CARD_LIGHT := 0.14
static var card_light_on_him := true
const CARD_FOG := 0.0
const CARD_LIGHT_REACH := 1.9
const LAST_CARD_HELD := Vector3(0.0, 0.093, 0.029)
## How long the card is held up in the fist before it's taken down, and how
## long after the take he speaks.
const HAND_HOLD := 3.9
const HAND_LINE_AFTER := 1.9
## (16 November, Gary's yes to "the fingers open and close a little as it
## reaches, the way babies' do, before the card lands") how long the card
## takes to come down to the hand (s; it was 2.5) and when the hand starts
## up for it (s from the card's start; it was 1.2): up sooner, and the card
## slower, so it's reaching for it a while. TINY_GRASP: how far the fingers
## close and open as it reaches (rad at the knuckle; the other joints by
## TINY_BEND), how fast (closings a second), each finger a little behind the
## one before (rad); stopped before the card is in reach (_mote_k
## TINY_GRASP_UNTIL) and while the hand's coming up (_tiny_rise
## TINY_GRASP_FROM).
const HAND_CARD_FALL := 3.8
const HAND_UP_AT := 0.6
const TINY_GRASP := 0.55
const TINY_GRASP_HZ := 1.3
const TINY_GRASP_LAG := 0.45
const TINY_GRASP_FROM := Vector2(0.3, 0.75)
const TINY_GRASP_UNTIL := Vector2(0.88, 0.97)
## (16 November, Gary's yes) the grasping slows as the card comes close, as if
## the child is watching it come: down to TINY_GRASP_SLOW of its speed between
## these points of the card's coming (_mote_k).
const TINY_GRASP_SLOW := 0.4
const TINY_GRASP_SLOWING := Vector2(0.5, 0.9)
## (16 November, Gary's yes) the child's coo as its fingers first close on the
## air (s after the hand starts up; how loud, dB).
const HAND_COO_AT := 0.5
const HAND_COO_DB := -6.0
var coo_played := 0
var _grasp_ph := 0.0
var _grasp_t := -1.0

## (16 November, Gary's yes: "As the hand goes back down into the blanket with
## the card, Bram's thumb pulls the blanket's edge up over it") his right
## hand comes over to the top of the bundle where the small hand went in
## (TUCK_OVER_AT: in his own frame from the bundle's middle), palm down,
## and draws the blanket over it towards his left (TUCK_OVER_DRAW, m),
## TUCK_OVER_AFTER seconds after the hand starts down; then goes back to
## his side. `tucking`: the tests'.
const TUCK_OVER_AT := Vector3(0.07, 0.15, 0.03)
const TUCK_OVER_DRAW := Vector3(0.06, 0.0, 0.02)
## (27 November: up from 1.3, so the forearm comes down to the blanket
## from above rather than lying along it: the wide sleeve was 3.1 cm in)
const TUCK_OVER_ELBOW := Vector3(-0.5, 1.38, 0.05)
const TUCK_OVER_WIDE := Vector3(-0.38, 0.06, -0.06)
const TUCK_OVER_AFTER := 0.35
const TUCK_OVER_IN := 0.55
const TUCK_OVER_HOLD := 0.75
const TUCK_OVER_BACK := 0.6
var tucking := false
var _tuck_look := 0.0

## (18 November: his hand now takes the card from the small fist first and
## brings it down to this place with it, _take_card; drawing the blanket
## over is the end of that, in the same places and times as these.)

## (15 November, evening) its turning white: how long after the take it
## begins, how long the white takes to climb it, how long it takes to go out
## of it as the hand goes down; and that it did (the tests read it).
const HAND_WHITE_AFTER := 0.45
const HAND_WHITE_IN := 1.15
const HAND_WHITE_OUT := 0.9
var card_whitened := false
var _mote_white := 0.0
var hand_caught := false
## The child's tune (Sfx "child_tune"): how long it is, and how many times
## it's been asked for (the tests read it).
const TUNE_SECS := 6.6
var tune_played := 0
var _hand_on := false
var _hand_k := 0.0
var _hand_look := false   # his head round to the hand and its card
var _tiny: Node3D
var _tiny_rise := 0.0
var _tiny_curl := 0.0
var _mote: Node3D
var _mote_k := 0.0
var _mote_heat := 1.0


func _small_hand() -> void:
	if _hand_on or hand_caught or not (_bram is Figure3D):
		return
	_hand_on = true
	if _tiny == null:
		_tiny = _make_tiny_hand()
		_set.add_child(_tiny)
	_tiny_side = 0.0   # (which of the child's shoulders it comes up from: chosen as it starts)
	_tiny_rise = 0.0
	_tiny_curl = 0.0
	card_taken = false
	card_tucked = false
	_take_k = -1.0
	_take_in = 0.0
	_tiny_give = 0.0
	_grasp_ph = 0.0   # (open as it starts: its first closing a moment after it's up)
	_tuck_look = 0.0
	_grasp_t = -1.0
	_tiny.visible = true
	_mote = _make_held_card()
	_set.add_child(_mote)
	_mote_k = 0.0
	_mote_heat = 1.0
	_mote_white = 0.0
	_mote_far = 1.0
	_mote_last = Vector3.INF
	if mote_from_afar:
		# (2 December) one of the last of the night's Sigils: high ahead of
		# him first, in the walk's own picture, coming down to them with its
		# ribbon behind it; the picture comes in over his shoulder as it nears
		_mote_far = 0.0
		mote_far_seen = true
		_mote_trail = _trail_mesh(_mote.get_meta("col", LAST_CARD_COL))
		_mote_trail.visible = false
		_mote_trail.top_level = true
		_mote.add_child(_mote_trail)
		_tiny_step()
		create_tween().tween_property(self, "_mote_far", 1.0, MOTE_FAR_SECS)
		await _wait(MOTE_FAR_SECS - MOTE_FAR_CAM)
		create_tween().tween_property(self, "_hand_k", 1.0, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await _wait(MOTE_FAR_CAM)
		_mote_far = 1.0
		_mote_trail_out()
	else:
		_tiny_step()
		create_tween().tween_property(self, "_hand_k", 1.0, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	create_tween().tween_property(self, "_mote_k", 1.0, HAND_CARD_FALL).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await _wait(HAND_UP_AT)
	# the hand comes up for it, open, its fingers opening and closing on the
	# air as it waits for it (_pose_tiny's grasping: 16 November, Gary's yes)
	create_tween().tween_property(self, "_tiny_rise", 1.0, 1.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# (16 November, Gary's yes) and a soft coo from the child as its fingers
	# first close on the air (Sfx baby_coo: silent until Gary's is saved)
	get_tree().create_timer(HAND_COO_AT, false).timeout.connect(func() -> void:
		if not _skipping and _hand_on:
			_snd("baby_coo", randf_range(0.97, 1.04), HAND_COO_DB)
			coo_played += 1)
	await _wait(HAND_CARD_FALL - HAND_UP_AT - 0.1)
	# and takes it: the fingers close over the card's lower edge, and it flares
	create_tween().tween_property(self, "_tiny_curl", 1.0, 0.34).set_trans(Tween.TRANS_SINE)
	var ht := create_tween()
	# (a little: flared to twice itself its glow spread over the fingers
	# lying on it, at the moment they're to be seen taking it)
	ht.tween_property(self, "_mote_heat", 1.45, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	ht.tween_property(self, "_mote_heat", 1.1, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if not _skipping:
		_snd("child_tune", 1.0, -1.0)
		tune_played += 1
		Haptics.kind(Haptics.TAP)
	hand_caught = true
	# his head round to it
	_hand_look = true
	# (15 November, evening) and in the small hand the card turns white: the
	# white climbs it from the fingers to its top, for a moment, a sign of the
	# white card that comes down to him at midnight twenty years on
	var wt := create_tween()
	wt.tween_interval(HAND_WHITE_AFTER)
	wt.tween_property(self, "_mote_white", 1.0, HAND_WHITE_IN).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	wt.tween_callback(func() -> void: card_whitened = true)
	await _wait(HAND_LINE_AFTER)
	# "Come on then, Sprout.": where the name begins (over the walk: nothing
	# waits for it)
	if not _skipping and not out_line_said:
		out_line_said = true
		_say_passing(COME_ON)
	await _wait(HAND_HOLD - HAND_LINE_AFTER)
	# (18 November, Gary: "Once baby takes card and Bram goes to take it it
	# just dissapears rather then Bram taking it". The small hand used to take
	# the card back down into the blanket while his right hand came over to
	# draw the blanket up: his hand was seen going for the card, and the card
	# was simply gone from under it.) Now he takes it: _take_card.
	if child_keeps_card and is_instance_valid(_mote) and is_instance_valid(_tiny):
		await _keep_card()
	elif _bram is Figure3D and is_instance_valid(_baby) and is_instance_valid(_tuck_hand) and is_instance_valid(_mote):
		await _take_card()
	else:
		# (no arm to take it with, the tests' drawn stand-in: the small hand
		# takes it back down, as before)
		create_tween().tween_property(self, "_mote_white", 0.0, HAND_WHITE_OUT).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		create_tween().tween_property(self, "_tiny_rise", 0.0, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		create_tween().tween_property(self, "_hand_k", 0.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await _wait(1.05)
		if is_instance_valid(_mote):
			_mote.queue_free()
		_mote = null
		if is_instance_valid(_tiny):
			_tiny.visible = false
		_hand_look = false
		if _bram is Figure3D:
			(_bram as Figure3D).eyes_on(null)
	await _wait(0.5)
	_hand_k = 0.0 if _skipping else _hand_k
	_hand_on = false


## (2 December, evening, Gary: "Then have the card stay in the baby's hand as
## Bram walks away".) Since 18 November his hand had come over and taken it
## from the small fist and put it inside his coat (_take_card,
## _pocket_card). Now it's the child's: the white goes out of it (an
## ordinary card again, as before), the small fist settles a little lower
## with it, the fingers held shut on it (KEEP_RISE), his head goes back to
## the way out and the picture back to the walk, and the child holds it up
## in front of his shoulder all the way out of the Shardlands, its light on
## his coat: from the rim it's a small light going away in his arms. What he
## takes from that night and puts away in his coat is his own page now
## (_signed_dawn). `child_keeps_card` false: he takes it, as before (the
## tests' before). `card_kept`: the tests'.
static var child_keeps_card := true
const KEEP_RISE := 0.88
const KEEP_HEAT := 1.0
var card_kept := false

func _keep_card() -> void:
	card_kept = true
	create_tween().tween_property(self, "_mote_white", 0.0, HAND_WHITE_OUT).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	create_tween().tween_property(self, "_mote_heat", KEEP_HEAT, 0.8).set_trans(Tween.TRANS_SINE)
	create_tween().tween_property(self, "_tiny_rise", KEEP_RISE, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# (shut on it: no more grasping at the air)
	_tiny_curl = 1.0
	_grasp_t = -1.0
	await _wait(0.5)
	# his eyes back to the way out, and the picture back to the walk
	_hand_look = false
	if _bram is Figure3D:
		(_bram as Figure3D).eyes_on(null)
	create_tween().tween_property(self, "_hand_k", 0.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _wait(1.0)


## Bram takes the card (18 November, Gary: "it just dissapears rather then
## Bram taking it"). The small hand brings the card in and down a little
## towards him as his hand comes (TINY_GIVE: held up by his left shoulder it
## was at the height of his mouth, and his arm crossed his face to get to
## it). His right hand comes across his chest to it and takes it by its near
## edge, the one towards his right: his fingers pointing across past it on
## its far face, his palm to himself, his thumb on its near face (TAKE_UP
## seconds; TAKE_AT: where the middle of his palm comes, from the card's
## middle in his own frame). It rests on it a moment (TAKE_ON), the white
## going out of the card; then the small fingers open and it's his
## (`card_taken`): from here the card goes where his hand goes, held as he
## took it (_take_rel, read as his hand is drawn: _on_take).
## The small hand goes back down into the blanket. He brings the card down
## onto the top of the bundle, where the small hand went in, turning it flat
## under his palm as it comes (TAKE_DOWN), slides it in under the blanket's
## edge (it goes into the wool under his hand, TAKE_IN) and draws the
## blanket over it and the small hand both (TUCK_OVER_DRAW, as before); then
## his hand goes back to his side. The camera stays over his shoulder and
## looks down with it (_tuck_look), and his eyes are on it till it's done.
const TAKE_UP := 0.85
## (how much of TAKE_UP is the first part of its way: out past the bundle's
## end and up, TUCK_OVER_WIDE, before it comes across to the card; straight
## up from his side his hand went through the end of the bundle in his arm)
const TAKE_ROUND := 0.42
const TAKE_ON := 0.3
const TAKE_DOWN := 0.85
const TAKE_IN := 0.5
## Where the middle of his palm comes to take it, from the card's middle
## (his own frame: x his left, y up, z ahead: to his right of it, his fingers
## reaching on across its far face), which way his palm faces and his fingers
## point as he does, and his elbow's hint.
const TAKE_AT := Vector3(-0.08, 0.045, 0.023)
const TAKE_PALM := Vector3(0.0, -0.12, -1.0)
const TAKE_FINGERS := Vector3(1.0, -0.04, 0.16)
## (27 November: the elbow higher, 1.18 to 1.32: his Smart Mesh coat's
## sleeve hangs wide, and with the forearm level as he reached for the
## card its underside went 4.2 cm into the top of the bundle)
const TAKE_ELBOW := Vector3(-0.44, 1.32, 0.2)
## How far the small hand brings the card in towards him and down as his
## hand comes for it (his own frame, m).
## (24 November, Gary: "When Bram takes card from baby his hand motion is
## still a little weird". Looked at still by still: the card was taken at
## the height of his chin, so his hand came up in front of his beard; he then
## turned his palm to the ground and carried the card down under a flat hand
## held level in the air, the card out of sight beneath it; and his hand
## left by way of a mark out at his side at chest height, his forearm stuck
## out level. Now the small hand brings the card down to the top of his
## chest (TINY_GIVE: 20 cm down, was 10.5); his hand keeps its palm to his
## own chest all the way down, its fingers sloping down across him
## (TAKE_CARRY_PALM, TAKE_CARRY_FINGERS), as a hand does putting something
## inside a coat; the card rides out past his fingertips where it can be
## seen (TAKE_FLAT: 7 cm along his fingers, was 1); and his hand leaves low,
## down past the bundle's end (TUCK_OVER_WIDE). `old_take`: as it was.)
static var old_take := false
const TINY_GIVE_NEW := Vector3(-0.09, -0.2, 0.05)
const TAKE_CARRY_PALM := Vector3(0.0, -0.3, -1.0)
const TAKE_CARRY_FINGERS := Vector3(0.88, -0.42, 0.2)
const TAKE_FLAT_NEW := Vector3(0.0, 0.014, 0.07)
const TUCK_OVER_WIDE_NEW := Vector3(-0.36, -0.09, 0.0)
## His elbow down by his ribs as he brings it down (tried, and not used: his
## forearm then lay through the end of the bundle. The lifted camera,
## TAKE_CAM, has his elbow out of the picture instead.)
const TAKE_CARRY_ELBOW := Vector3(-0.4, 1.14, 0.14)
## The camera while he takes it (HAND_CAM's way: to his left, up, behind):
## the card is taken at the top of his chest now, which from HAND_CAM was
## behind his own shoulder.
const TAKE_CAM := Vector3(0.54, 1.98, 0.14)
var _take_cam := 0.0
const TINY_GIVE := Vector3(-0.07, -0.105, 0.03)
var _tiny_give := 0.0
## The card under his palm on the bundle (the palm's own frame: its y the way
## the palm faces, its z the way the fingers point): flat against it.
const TAKE_FLAT := Vector3(0.0, 0.012, 0.01)
var card_taken := false
var card_tucked := false
var _take_grab := false
var _take_k := -1.0          # under 0: the small hand's; 0..1: his, turned flat under his palm
var _take_in := 0.0          # 0..1: slid in under the blanket
var _take_rel := Transform3D.IDENTITY
var _take_mark: Node3D
var _take_follow := false
var _take_u := 0.0           # 0: his hand's mark out past the bundle's end; 1: by the card
## Where the middle of his palm was from the card's as he took it, and which
## way his palm faced and his fingers pointed (his own frame: the tests').
var take_palm_at := Vector3.INF
var take_palm_way := Vector3.ZERO
var take_palm_fingers := Vector3.ZERO

func _take_card() -> void:
	var fig := _bram as Figure3D
	var own := func(v: Vector3) -> Vector3:
		return fig.global_basis.orthonormalized() * Basis(Vector3.UP, fig._yaw) * v
	var t := Node3D.new()
	t.name = "TakeCard"
	_baby.add_child(t)
	_take_mark = t
	_take_follow = true
	_take_k = -1.0
	_take_in = 0.0
	_take_grab = false
	_take_u = 0.0
	tucking = true
	_take_step()
	if fig._skel != null and not fig._skel.skeleton_updated.is_connected(_on_take):
		fig._skel.skeleton_updated.connect(_on_take)
	# (the small hand brings it in towards him as his comes)
	create_tween().tween_property(self, "_tiny_give", 1.0, TAKE_UP * 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	create_tween().tween_property(self, "_take_cam", 1.0, TAKE_UP).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# up to it: out past the bundle's end and up first, then across to the card
	fig.elbow("right", TAKE_ELBOW * fig.stature(), TAKE_UP)
	fig.reach(_tuck_hand, t, TAKE_UP * TAKE_ROUND)
	fig.palm("right", (own.call(TAKE_PALM) as Vector3).normalized(), TAKE_UP, 0.3, false, (own.call(TAKE_FINGERS) as Vector3).normalized())
	await _wait(TAKE_UP * TAKE_ROUND * 0.8)
	create_tween().tween_property(self, "_take_u", 1.0, TAKE_UP * (1.0 - TAKE_ROUND * 0.8)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _wait(TAKE_UP * (1.0 - TAKE_ROUND * 0.8))
	# on it: the white goes out of it under his fingers
	create_tween().tween_property(self, "_mote_white", 0.0, HAND_WHITE_OUT).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _wait(TAKE_ON)
	if _skipping or not is_instance_valid(_baby) or not is_instance_valid(t):
		_take_done(fig, t)
		return
	# and it's his: the small fingers open, and the small hand goes back down
	_take_grab = true
	card_taken = true
	create_tween().tween_property(self, "_tiny_curl", 0.0, 0.3).set_trans(Tween.TRANS_SINE)
	create_tween().tween_property(self, "_mote_heat", 0.7, 0.6).set_trans(Tween.TRANS_SINE)
	await _wait(0.2)
	_take_follow = false
	create_tween().tween_property(self, "_tiny_rise", 0.0, 0.95).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if pocket_take:
		await _pocket_card(fig, t)
		return
	# down onto the top of the bundle with it, turning it flat under his palm
	var inv := _baby.basis.orthonormalized().inverse()
	var up_at := t.position
	# (a little over its place on the bundle as it comes down with the card:
	# his forearm lies along the top of the wool here, and pressed 2.6 cm in)
	var on_at := inv * (TUCK_OVER_AT + Vector3(0.0, 0.015, 0.0))
	create_tween().tween_property(self, "_tuck_look", 1.0, TAKE_DOWN).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	create_tween().tween_property(self, "_take_k", 1.0, TAKE_DOWN).from(0.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var dn := create_tween()
	dn.tween_method(func(u: float) -> void:
		if is_instance_valid(t):
			# (out towards him a little on the way, not straight through the small hand)
			t.position = up_at.lerp(on_at, u) + inv * Vector3(-0.03, 0.035, 0.0) * sin(u * PI), 0.0, 1.0, TAKE_DOWN).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if old_take:
		fig.palm("right", (own.call(Vector3(0.0, -1.0, 0.1)) as Vector3).normalized(), TAKE_DOWN, 0.3, false, (own.call(Vector3(0.75, -0.1, 0.65)) as Vector3).normalized())
	else:
		# (his palm kept to his own chest as it comes down, his fingers sloping across him)
		fig.palm("right", (own.call(TAKE_CARRY_PALM) as Vector3).normalized(), TAKE_DOWN, 0.15, false, (own.call(TAKE_CARRY_FINGERS) as Vector3).normalized())
	# (his elbow kept up and out as it was, TUCK_OVER_ELBOW: brought down by
	# his ribs, TAKE_CARRY_ELBOW, his forearm lay through the end of the
	# bundle, 1.6 cm, and the bundle 4.8 cm into it: held_child_probe)
	fig.elbow("right", TUCK_OVER_ELBOW * fig.stature(), TAKE_DOWN)
	await _wait(TAKE_DOWN)
	if is_instance_valid(_tiny):
		_tiny.visible = false
	# in under the blanket's edge with it, and the blanket drawn over
	create_tween().tween_property(self, "_take_in", 1.0, TAKE_IN).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	create_tween().tween_property(t, "position", inv * (TUCK_OVER_AT + TUCK_OVER_DRAW), TUCK_OVER_HOLD).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _wait(TAKE_IN)
	card_tucked = true
	if is_instance_valid(_mote):
		_mote.queue_free()
	_mote = null
	await _wait(maxf(0.0, TUCK_OVER_HOLD - TAKE_IN))
	# the picture back to the walk as his hand comes away
	create_tween().tween_property(self, "_hand_k", 0.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# (up off it and out past the bundle's end, as it comes in to draw the
	# blanket: straight back to his side it went through the bundle's end)
	create_tween().tween_property(t, "position", inv * (TUCK_OVER_AT + (TUCK_OVER_WIDE if old_take else TUCK_OVER_WIDE_NEW)), TUCK_OVER_BACK * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _wait(TUCK_OVER_BACK * 0.5)
	_take_done(fig, t)
	await _wait(TUCK_OVER_BACK)


## (29 November, Gary: "When Bram takes the card from sprout he pushes it into
## the baby's head he should put it in his pocket".) He brought it down onto
## the top of the bundle and slid it in under the blanket's edge there, by
## the child's head. Now it goes into his coat: from where he took it his hand
## comes to the top of his chest, just under his collar on his right of the
## coat's opening (POCKET_OUT, his own frame from his feet), the card turned
## to hang along his fingers, his palm to his chest (POCKET_PALM,
## POCKET_FINGERS); in at the opening and down to the inside pocket
## (POCKET_IN), the card sliding down out of sight inside the coat
## (_take_in); a moment's pat there (his hand pressed flat on the coat over
## it); then his hand back to his side. The camera stays over his left
## shoulder and its eyes go with his hand (_pocket_look).
## `pocket_take` false: into the blanket, as it was (the tests' before).
static var pocket_take := true
## (Just under his collar, on his right of the coat's opening: seen from over
## his left shoulder, where the camera is, the card goes from the small hand
## to the front of his coat at his collar and is gone, his arm up to his
## chest; his hand in at the coat is in front of him, and the camera keeps
## behind him. Tried lower, over his ribs; and a camera brought round to his
## right to see his hand go in, which showed his face; and one higher over
## his shoulder, which still had his head in the way.)
const POCKET_OUT := Vector3(-0.045, 1.5, 0.2)
const POCKET_IN := Vector3(-0.06, 1.41, 0.11)
const POCKET_PALM := Vector3(0.0, 0.05, -1.0)
const POCKET_FINGERS := Vector3(0.3, -0.95, 0.05)
const POCKET_ELBOW := Vector3(-0.46, 1.16, 0.12)
const POCKET_ACROSS := 0.8
const POCKET_SLIDE := 0.55
const POCKET_PAT := 0.45
var _pocket_look := 0.0
var card_pocketed := false


func _pocket_card(fig: Figure3D, t: Node3D) -> void:
	var own := func(v: Vector3) -> Vector3:
		return fig.global_basis.orthonormalized() * Basis(Vector3.UP, fig._yaw) * v
	var st := fig.stature()
	var from := t.global_position
	# across to the mouth of the pocket, the card turning to hang along his fingers
	create_tween().tween_property(self, "_pocket_look", 1.0, POCKET_ACROSS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	create_tween().tween_property(self, "_take_k", 1.0, POCKET_ACROSS).from(0.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	fig.palm("right", (own.call(POCKET_PALM) as Vector3).normalized(), POCKET_ACROSS, 0.15, false, (own.call(POCKET_FINGERS) as Vector3).normalized())
	fig.elbow("right", POCKET_ELBOW * st, POCKET_ACROSS)
	var across := create_tween()
	across.tween_method(func(u: float) -> void:
		if is_instance_valid(t) and is_instance_valid(fig):
			# (a little out from him on the way, clear of the bundle's top)
			t.global_position = from.lerp(fig.to_world(POCKET_OUT * Vector3(1, st, 1)), u) + (own.call(Vector3(0.0, 0.0, 0.05)) as Vector3) * sin(u * PI), 0.0, 1.0, POCKET_ACROSS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _wait(POCKET_ACROSS)
	if _skipping or not is_instance_valid(t):
		_take_done(fig, t)
		return
	# in under the lapel and down: the card slides out of sight into the coat
	var mouth := POCKET_OUT * Vector3(1, st, 1)
	var inside := POCKET_IN * Vector3(1, st, 1)
	var slide := create_tween()
	slide.tween_method(func(u: float) -> void:
		if is_instance_valid(t) and is_instance_valid(fig):
			t.global_position = fig.to_world(mouth.lerp(inside, u)), 0.0, 1.0, POCKET_SLIDE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	create_tween().tween_property(self, "_take_in", 1.0, POCKET_SLIDE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_snd("box_open", 1.35, -14.0)   # (the cloth of the coat as it goes in)
	await _wait(POCKET_SLIDE)
	card_tucked = true
	card_pocketed = true
	if is_instance_valid(_mote):
		_mote.queue_free()
	_mote = null
	# a pat on the coat over it, his hand flat
	fig.palm("right", (own.call(POCKET_PALM) as Vector3).normalized(), POCKET_PAT * 0.5, 0.6, false, (own.call(Vector3(0.45, -0.88, 0.1)) as Vector3).normalized())
	await _wait(POCKET_PAT)
	# the picture back to the walk as his hand comes away, down to his side
	create_tween().tween_property(self, "_hand_k", 0.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	create_tween().tween_property(self, "_pocket_look", 0.0, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_take_done(fig, t)
	await _wait(TUCK_OVER_BACK)
	_take_in = 0.0


## His hand given back to his side, the card gone into the blanket (or put
## away, if the memory's skipped out from under it).
func _take_done(fig: Figure3D, t: Node3D) -> void:
	if is_instance_valid(fig):
		if fig._skel != null and fig._skel.skeleton_updated.is_connected(_on_take):
			fig._skel.skeleton_updated.disconnect(_on_take)
		if is_instance_valid(_tuck_hand):
			fig.reach(_tuck_hand, null, TUCK_OVER_BACK)
		fig.palm("right", Vector3.ZERO, TUCK_OVER_BACK)
		fig.elbow("right", Vector3.INF, TUCK_OVER_BACK)
		fig.eyes_on(null)
	_hand_look = false
	_take_follow = false
	_take_k = -1.0
	_take_grab = false
	tucking = false
	create_tween().tween_property(self, "_take_cam", 0.0, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if is_instance_valid(_mote):
		_mote.queue_free()
	_mote = null
	if is_instance_valid(_tiny):
		_tiny.visible = false
	if is_instance_valid(t):
		t.queue_free()
	_take_mark = null


## His hand's mark kept by the card while it's the small hand's (it rocks a
## little, and he may be walking): TAKE_AT from its middle, in his own frame.
func _take_step() -> void:
	if not _take_follow or _take_mark == null or not is_instance_valid(_take_mark) or not is_instance_valid(_mote) or not (_bram is Figure3D):
		return
	var fig := _bram as Figure3D
	var own := fig.global_basis.orthonormalized() * Basis(Vector3.UP, fig._yaw)
	var by_card := _mote.global_position + own * TAKE_AT
	var wide := (_baby.global_position + own * (TUCK_OVER_AT + TUCK_OVER_WIDE)) if is_instance_valid(_baby) else by_card
	_take_mark.global_position = wide.lerp(by_card, _take_u)


## The card in his hand, as his hand is drawn this frame (inside the
## skeleton's own pass, after his reach and his hand's turn): where it was
## when he took it (_take_rel), turned flat under his palm as he brings it
## down (_take_k), and slid on under the blanket's edge, down into the wool
## and along the way he draws it (_take_in).
func _on_take() -> void:
	if not (_bram is Figure3D) or _mote == null or not is_instance_valid(_mote):
		return
	var palm := (_bram as Figure3D).palm_frame("right")
	if _take_grab:
		_take_grab = false
		_take_rel = palm.affine_inverse() * _mote.global_transform
		_take_k = 0.0
		var fig := _bram as Figure3D
		var own := (fig.global_basis.orthonormalized() * Basis(Vector3.UP, fig._yaw)).inverse()
		take_palm_at = own * (palm.origin - _mote.global_position)
		take_palm_way = own * palm.basis.y
		take_palm_fingers = own * palm.basis.z
	if _take_k < 0.0:
		return
	var k := smoothstep(0.0, 1.0, _take_k)
	# (flat under the palm: its face the palm's, its length along the fingers)
	var flat := Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), TAKE_FLAT if old_take else TAKE_FLAT_NEW)
	var rel := Transform3D(Basis(_take_rel.basis.orthonormalized().get_rotation_quaternion().slerp(flat.basis.get_rotation_quaternion(), k)), _take_rel.origin.lerp(flat.origin, k))
	var xf := palm * rel
	if _take_in > 0.0:
		var ik := smoothstep(0.0, 1.0, _take_in)
		if pocket_take:
			# (into his coat: in past the cloth and on down along his fingers)
			xf.origin += palm.basis.y * 0.035 * ik + palm.basis.z * 0.09 * ik
		else:
			xf.origin += palm.basis.y * 0.045 * ik + palm.basis.z * 0.03 * ik
			xf.basis = xf.basis.scaled(Vector3.ONE * lerpf(1.0, 0.82, ik))
	_mote.global_transform = xf


## Where the small hand is now (between its palm and the middle of the card it takes).
func _hand_point() -> Vector3:
	if _bram is Figure3D:
		var p := _tiny_xf(1.0) * Vector3(0.0, 0.06, 0.012)
		if _tuck_look > 0.0 and is_instance_valid(_baby):
			# (down to the blanket where it went in, as he draws it over it)
			var fig := _bram as Figure3D
			var own := fig.global_basis.orthonormalized() * Basis(Vector3.UP, fig._yaw)
			p = p.lerp(_baby.global_position + own * TUCK_OVER_AT, smoothstep(0.0, 1.0, _tuck_look))
		if _pocket_look > 0.0:
			# (across to his coat with his hand, 29 November)
			var fig2 := _bram as Figure3D
			p = p.lerp(fig2.to_world((POCKET_OUT + POCKET_IN) * 0.5 * Vector3(1, fig2.stature(), 1)), smoothstep(0.0, 1.0, _pocket_look))
		return p
	return _bram.position + Vector3(0, 1.7, 0)


## The small hand and its card, a frame of them: the hand up out of the
## child's blanket in front of his left shoulder (TINY_AT, TINY_TURN), its
## back to the camera behind him, risen by _tiny_rise along its own forearm
## and closed by _tiny_curl; the night's card fluttering down beyond it to
## its palm (_mote_k), turning over as it comes, then held upright against
## it, and turning white in it for a moment (_mote_white).
func _tiny_step() -> void:
	# (valid first: once the memory is skipped to its end he's freed, and `is`
	# on a freed thing is an error, every frame until the scene goes)
	if not is_instance_valid(_bram) or not (_bram is Figure3D):
		return
	var fig := _bram as Figure3D
	if _tiny != null and is_instance_valid(_tiny) and _tiny.visible:
		_tiny.global_transform = _tiny_xf(_tiny_rise)
		var wm := _tiny.get_meta("wool", null) as ShaderMaterial
		if wm != null:
			wm.set_shader_parameter("cut_on", 1.0 if _tiny_cut.size() == 2 else 0.0)
			if _tiny_cut.size() == 2:
				# (a centimetre under the wool, so the cuff doesn't end in the air at its edge)
				wm.set_shader_parameter("cut_at", (_tiny_cut[0] as Vector3) - (_tiny_cut[1] as Vector3) * 0.01)
				wm.set_shader_parameter("cut_dir", _tiny_cut[1])
		var sk := _tiny.get_meta("skel", null) as Skeleton3D
		if sk != null and is_instance_valid(sk):
			_pose_tiny(sk, _tiny_curl)
		else:
			for i in _tiny.get_meta("fingers", []).size():
				var pv: Node3D = _tiny.get_meta("fingers")[i]
				var open: Vector3 = pv.get_meta("open")
				var shut: Vector3 = pv.get_meta("shut")
				pv.rotation = open.lerp(shut, smoothstep(0.0, 1.0, _tiny_curl))
		if _mote != null and is_instance_valid(_mote) and _take_k < 0.0 and not card_taken:
			_card_in_small_hand(fig)
	if _hand_look:
		fig.eyes_on(_hand_point())
	if _mote != null and is_instance_valid(_mote):
		# (his hand's mark kept on it, and its light, whoever has it)
		_take_step()
		_card_light()


## The card as the small hand has it: fluttering down beyond the open hand
## to its palm (_mote_k), turning over as it comes, then held upright
## against it.
func _card_in_small_hand(fig: Figure3D) -> void:
	# (held: upright against the palm)
	var held := _tiny.global_transform * Transform3D(Basis.IDENTITY, LAST_CARD_HELD)
	var own := fig.global_basis.orthonormalized() * Basis(Vector3.UP, fig._yaw)
	var mk := _mote_k
	# (from above and ahead of his shoulder: it comes down into the
	# picture from its top, and slides down beyond the open hand)
	var start := held.origin + Vector3(0.0, 0.8, 0.0) + own * Vector3(0.22, 0.0, 0.25)
	var sway := Vector3(sin(_t * 1.9) * 0.06, 0.0, cos(_t * 1.3) * 0.05) * (1.0 - mk)
	# (turning over and rocking like a leaf, less and less as it settles)
	var loose := 1.0 - smoothstep(0.0, 1.0, mk)
	var turn := Basis(Vector3.UP, loose * TAU * 1.5) * Basis.from_euler(Vector3(sin(_t * 2.3) * 0.5, 0.0, cos(_t * 1.7) * 0.4) * loose)
	var size := 1.0
	if _mote_far < 1.0:
		# (2 December) before that, one of the last Sigils in the air: from
		# MOTE_FAR up and ahead of there, lying to the air and turning as
		# they do, the size they are at that height; slowing as it comes
		# (its pace at the end of this way is the pace the rest begins at)
		var u := clampf(_mote_far, 0.0, 1.0)
		var e := (2.0 - MOTE_FAR_END) * u - (1.0 - MOTE_FAR_END) * u * u
		var far := start + Vector3(0.0, MOTE_FAR.y, 0.0) + own * Vector3(MOTE_FAR.x, 0.0, MOTE_FAR.z)
		start = far.lerp(start, e)
		var out := 1.0 - smoothstep(0.0, 1.0, e)
		sway += Vector3(sin(_t * 1.1 + 0.7) * 0.22, 0.0, cos(_t * 0.9) * 0.18) * out
		turn = Basis(Vector3.UP, out * TAU * 0.8) * Basis(Vector3.RIGHT, -1.1 * out) * turn
		size = lerpf(MOTE_FAR_SIZE, 1.0, smoothstep(0.0, 1.0, e))
	var at := start.lerp(held.origin, mk) + sway
	_mote.global_transform = Transform3D(held.basis.orthonormalized() * turn * Basis.from_scale(Vector3.ONE * size), at)
	# its ribbon, streaming back along the way it has come (the falling cards': _flutter)
	if is_instance_valid(_mote_trail) and _mote_last != Vector3.INF:
		var dt := get_process_delta_time()
		var moved := at - _mote_last
		if dt > 0.0 and moved.length() > 0.0005:
			var v := moved / dt
			var dir := v.normalized()
			# (as big to its card as theirs are to them)
			var big := size * LAST_CARD
			var length := clampf(v.length() * TRAIL_LEN, 0.3, 1.2) * big
			_mote_trail.global_transform = Transform3D(Basis(Vector3(1.3 * big, 0, 0), -dir * length, Vector3(0, 0, 1)), at - dir * length * 0.5)
			_mote_trail.visible = true
	_mote_last = at


## (2 December, Gary: the card the child catches "just appears out of
## nowhere ... one ends up in the baby's hand") Where the child's card is
## first seen: MOTE_FAR from where it used to begin (0.8 m over the small
## hand), in his own frame (x to his left, y up, z ahead): 3 m higher and 3.4
## m on ahead of him, just over the top of the walk's picture, so it comes
## down into it from the top among the last of the others. It takes
## MOTE_FAR_SECS to come down to there, slowing all the way (MOTE_FAR_END:
## its pace at the end, of its mean pace: what the rest of its way begins
## at, so there's no check in it); the picture starts in over his shoulder
## MOTE_FAR_CAM before it's there. MOTE_FAR_SIZE: its size up there, of the
## size it is in the hand (a falling Sigil is 3.7 times the card the small
## hand holds; it's nearer two and a half times by the time it's seen, and
## down to the hand's size as it comes in over him: against the sky nothing
## says how big it is). `mote_from_afar` false: made over his shoulder, as it
## was (the tests' before). `mote_far_seen`: the tests'.
static var mote_from_afar := true
const MOTE_FAR := Vector3(0.6, 3.0, 3.4)
const MOTE_FAR_SECS := 3.4
const MOTE_FAR_END := 0.28
const MOTE_FAR_CAM := 0.7
const MOTE_FAR_SIZE := 2.5
var mote_far_seen := false
var _mote_far := 1.0
var _mote_last := Vector3.INF
var _mote_trail: MeshInstance3D

## Its ribbon goes out as it comes in over him.
func _mote_trail_out() -> void:
	var trail := _mote_trail
	_mote_trail = null
	if not is_instance_valid(trail):
		return
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void:
		if is_instance_valid(trail):
			trail.set_instance_shader_parameter("intensity", k), TRAIL_GLOW, 0.0, 0.5)
	tw.tween_callback(func() -> void:
		if is_instance_valid(trail):
			trail.queue_free())


## The card's light, wherever it is: its own, the glow about it and the
## light it gives (up as it's taken, _mote_heat), and its white (a Sigil of
## the night's, turning white for a moment in the hand: _mote_white).
func _card_light() -> void:
	var wk := smoothstep(0.0, 1.0, _mote_white)
	var col: Color = (_mote.get_meta("col", LAST_CARD_COL) as Color).lerp(LAST_CARD_COL, wk)
	var card := _mote.get_node_or_null("Card") as MeshInstance3D
	if card != null:
		card.set_instance_shader_parameter("heat", _mote_heat)
		card.set_instance_shader_parameter("white_k", _mote_white)
	var gl := _mote.get_node_or_null("Glow") as MeshInstance3D
	if gl != null and gl.material_override is StandardMaterial3D:
		var gk := LAST_CARD_GLOW * _mote_heat * (1.0 + 0.4 * wk)
		(gl.material_override as StandardMaterial3D).albedo_color = Color(col.r * gk, col.g * gk, col.b * gk, 1.0)
	var ml := _mote.get_node_or_null("Light") as OmniLight3D
	if ml != null:
		ml.light_color = col
		ml.light_energy = LAST_CARD_LIGHT * _mote_heat * (1.0 + 0.5 * wk)


## Where the small hand is (its wrist, its frame: fingers +y, palm +z) risen
## `k` of the way: off his left shoulder joint in his own frame (TINY_AT),
## turned TINY_TURN, and TINY_DOWN back down its own forearm's line before
## it's risen (so it comes up out of the blanket, not up through him), a
## baby's unsteadiness on it.
func _tiny_xf(k: float) -> Transform3D:
	var fig := _bram as Figure3D
	var own := fig.global_basis.orthonormalized() * Basis(Vector3.UP, fig._yaw)
	var b := own * Basis.from_euler(TINY_TURN)
	var wob := Vector3(sin(_t * 5.3) * 0.006, sin(_t * 3.1) * 0.004, sin(_t * 4.1) * 0.006) * k
	var up_at := fig.bone_pos("LeftArm") + own * (TINY_AT + wob + (TINY_GIVE if old_take else TINY_GIVE_NEW) * _tiny_give)
	if tiny_from_child and is_instance_valid(_baby):
		# (19 November) its forearm from the child's own shoulder to the
		# wrist: it comes up out of the blanket there, and as the hand moves
		# (towards Bram as he takes the card) the arm turns about that place
		# rather than sliding through the bundle
		var base := _tiny_base(up_at)
		var d := up_at - base
		var reach := d.length()
		if reach > 0.03:
			var u := d / reach
			# (never laid over flatter than TINY_MIN_UP: given towards him and
			# down, it lay along the top of the bundle)
			var bu := _baby.global_basis.orthonormalized().y
			if u.dot(bu) < TINY_MIN_UP:
				var flat := (u - bu * u.dot(bu)).normalized()
				u = (flat * sqrt(1.0 - TINY_MIN_UP * TINY_MIN_UP) + bu * TINY_MIN_UP).normalized()
			var palm := b.z - u * b.z.dot(u)
			if palm.length() < 0.05:
				palm = b.x.cross(u)
			palm = palm.normalized()
			var arm := Basis(u.cross(palm), u, palm)
			_tiny_cut = [base, u]
			return Transform3D(arm, base + u * lerpf(-TINY_HIDE, reach, k))
	_tiny_cut = []
	var at := up_at - b.y * TINY_DOWN * (1.0 - k)
	return Transform3D(b, at)


## Where the small arm comes out of the bundle (19 November, Gary: "Baby's
## arm goes through its body when it takes card and goes funny when Bram goes
## to take the card"). It was set off Bram's shoulder and rose and fell along
## a line of its own, so its sleeve, 23 cm of it, went straight down through
## the bundle wherever that line crossed it (by the child's head), and as the
## hand gave the card towards him it slid 7 cm sideways and 10 down through the
## wool. Now it comes out of the blanket at the child's shoulder (TINY_FROM:
## in the bundle's own frame, head to -z and face up, on the side nearer the
## hand, chosen once as the hand starts up), and the forearm runs from there to
## the wrist: what's under the blanket stays under it. TINY_HIDE: how far
## under the wool the wrist is before it rises (the fingertips just under it).
## `tiny_from_child` false: the old way (the tests' before).
const TINY_FROM := Vector3(0.06, 0.085, -0.04)
const TINY_HIDE := 0.1
## How upright the small forearm stays at least (the cosine of its angle off
## the bundle's own up), and where the sleeve goes into the wool this frame
## ([place, up the arm], for the wool's cut; empty: the old way).
const TINY_MIN_UP := 0.55
var tiny_from_child := true
var _tiny_side := 0.0
var _tiny_cut: Array = []

func _tiny_base(_wrist: Vector3) -> Vector3:
	var bx := _baby.global_transform
	if _tiny_side == 0.0:
		# (the child's outer shoulder, away from his chest: the near one is
		# pressed to his coat in the crook of his arm, and a hand coming up
		# there came up through his sleeve)
		var a := bx * TINY_FROM
		var c := bx * Vector3(-TINY_FROM.x, TINY_FROM.y, TINY_FROM.z)
		var him := _bram.global_position
		var da := Vector2(a.x - him.x, a.z - him.z).length()
		var dc := Vector2(c.x - him.x, c.z - him.z).length()
		_tiny_side = 1.0 if da >= dc else -1.0
	return bx * Vector3(TINY_FROM.x * _tiny_side, TINY_FROM.y, TINY_FROM.z)


## The small hand (16 November, Gary: "When baby hand reaches for card hand
## doesn't look very real"): one smooth skin over its own skeleton
## (assets/models/whitesky/small_hand.glb, made by tools/make_small_hand.py):
## a plump palm with a baby's pads, the fat crease round the wrist, dimples
## for knuckles, short soft fingers that bend at all three joints and a thumb
## at its three, little nails, the creases pinker and darker, coming out of a
## sleeve of the blanket's cream wool with a rolled, ribbed cuff. Skin that
## the light wraps round and comes through (TINY_SKIN: lit from behind by
## the card), the wool knitted (TINY_WOOL). Its wrist at its
## own origin, the fingers up +y, the palm facing +z. A third bigger than a
## baby's hand is: at the size it's seen, a true one was a pale dot on a grey
## post. Until 16 November it was made here of round shapes, a ball for a
## palm and a stiff capsule for each finger (_make_drawn_hand, kept for when
## the model isn't there).
const SMALL_HAND := "res://assets/models/whitesky/small_hand.glb"

func _make_tiny_hand() -> Node3D:
	if not ResourceLoader.exists(SMALL_HAND):
		return _make_drawn_hand()
	var root := Node3D.new()
	root.name = "SmallHand"
	var m := (load(SMALL_HAND) as PackedScene).instantiate() as Node3D
	root.add_child(m)
	var sk: Skeleton3D = null
	for n in m.find_children("*", "Skeleton3D", true, false):
		sk = n as Skeleton3D
	var skin := ShaderMaterial.new()
	skin.shader = _tiny_shader("skin")
	var wool := ShaderMaterial.new()
	wool.shader = _tiny_shader("wool")
	root.set_meta("wool", wool)
	for n in m.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		mi.layers |= FILL_LAYER   # (the soft light on him, on it too)
		for si in mi.mesh.get_surface_count():
			var nm := String(mi.mesh.surface_get_material(si).resource_name) if mi.mesh.surface_get_material(si) != null else ""
			mi.set_surface_override_material(si, wool if nm == "wool" or si == 1 else skin)
	if sk != null:
		root.set_meta("skel", sk)
		_tiny_grip(sk)
	return root


## The small hand's digits (the model's bones, Index1 to Little3, Thumb1 to
## Thumb3), each bending at its three joints in these shares of its first
## (a finger curls more at its middle joint than at its knuckle, least at
## its end; a thumb least at its root), and the radii of each at its root
## and its tip with its last joint's length (the model's own:
## tools/make_small_hand.py prints them).
const TINY_FINGERS := ["Index", "Middle", "Ring", "Little"]
const TINY_BEND := [1.0, 1.3, 0.8]
const TINY_THUMB_BEND := [0.5, 1.0, 0.8]
const TINY_R := {"Index": [0.0060, 0.0049, 0.0088], "Middle": [0.0062, 0.0050, 0.0092], "Ring": [0.0059, 0.0048, 0.0088],
	"Little": [0.0052, 0.0042, 0.0075], "Thumb": [0.0076, 0.0049, 0.0104]}
## Open, reaching for it: each digit's three joints (rad; less than nothing
## is bent back) and its spread about the palm's normal (rad, towards the
## thumb): the fingers apart and a little back, as a baby's spread when it
## reaches; the thumb out and back, clear of the card coming down.
const TINY_OPEN := {
	"Index": [[-0.10, 0.12, 0.06], 0.07], "Middle": [[-0.12, 0.12, 0.06], 0.0],
	"Ring": [[-0.10, 0.12, 0.06], -0.05], "Little": [[-0.06, 0.14, 0.08], -0.12],
	"Thumb": [[-0.45, -0.15, 0.0], 0.0],
}
## Shut on the card, the fingers a little closer together than their rest.
const TINY_SHUT_SPREAD := {"Index": -0.03, "Middle": 0.0, "Ring": 0.02, "Little": 0.06, "Thumb": 0.0}
## How far off the card the closed fingers' pads and the thumb stop (m),
## and the most a finger curls (rad at its knuckle).
const TINY_GAP := 0.0004
const TINY_CURL_MOST := 0.95
## The shut bend worked out for each digit (_tiny_grip), and whether the
## thumb found its way round behind the card (the tests read it).
var _tiny_shut := {}
var tiny_grip_ok := false


## Each digit's bones posed for a curl of `k` (0 open, 1 shut on the card);
## and, open and reaching, the fingers closing and opening on the air in
## turn, a baby's grasping, until the card's nearly there (`grasping`, the
## tests' to see).
var grasping := 0.0

func _pose_tiny(sk: Skeleton3D, k: float) -> void:
	var e := smoothstep(0.0, 1.0, k)
	grasping = smoothstep(TINY_GRASP_FROM.x, TINY_GRASP_FROM.y, _tiny_rise) \
		* (1.0 - smoothstep(TINY_GRASP_UNTIL.x, TINY_GRASP_UNTIL.y, _mote_k)) * (1.0 - e)
	# (its own clock, slowing as the card comes close)
	if _grasp_t >= 0.0 and _tiny_rise > TINY_GRASP_FROM.x:
		var hz := TINY_GRASP_HZ * lerpf(1.0, TINY_GRASP_SLOW, smoothstep(TINY_GRASP_SLOWING.x, TINY_GRASP_SLOWING.y, _mote_k))
		_grasp_ph += TAU * hz * maxf(0.0, _t - _grasp_t)
	_grasp_t = _t
	var order := TINY_FINGERS + ["Thumb"]
	for di in order.size():
		var d: String = order[di]
		var open: Array = TINY_OPEN[d]
		var shut: float = float(_tiny_shut.get(d, 0.6))
		var ratio: Array = TINY_THUMB_BEND if d == "Thumb" else TINY_BEND
		var spread := lerpf(float(open[1]), float(TINY_SHUT_SPREAD[d]), e)
		# (closing on the air: 0 open, 1 closed, each finger behind the last;
		# the thumb less, with the first)
		var g := 0.0
		if grasping > 0.0:
			var ph := _grasp_ph - (TINY_GRASP_LAG * di if d != "Thumb" else 0.0)
			g = grasping * (0.5 - 0.5 * cos(ph)) * (0.45 if d == "Thumb" else 1.0)
			spread = lerpf(spread, float(TINY_SHUT_SPREAD[d]), g)
		for j in 3:
			var b := sk.find_bone("%s%d" % [d, j + 1])
			if b < 0:
				continue
			var bend := lerpf(float((open[0] as Array)[j]), shut * float(ratio[j]), e) + g * TINY_GRASP * float(ratio[j])
			var q := Quaternion(Vector3.RIGHT, bend)
			if j == 0:
				q = Quaternion(Vector3.BACK, spread) * q
			sk.set_bone_pose_rotation(b, sk.get_bone_rest(b).basis.get_rotation_quaternion() * q)


## Points down a digit's middle with their radii ([point, radius] in the
## hand's frame), bent `bend` at its first joint (its shares at the others)
## and spread `spread`, from the skeleton's rest.
func _digit_line(sk: Skeleton3D, d: String, bend: float, spread: float) -> Array:
	var r: Array = TINY_R[d]
	var ratio: Array = TINY_THUMB_BEND if d == "Thumb" else TINY_BEND
	var b0 := sk.find_bone(d + "1")
	if b0 < 0:
		return []
	var xf := sk.get_bone_global_rest(sk.get_bone_parent(b0))
	var lens: Array = []
	for j in 3:
		lens.append(sk.get_bone_rest(sk.find_bone("%s%d" % [d, j + 2])).origin.length() if j < 2 else float(r[2]) - 0.55 * float(r[1]))
	var total: float = float(lens[0]) + float(lens[1]) + float(lens[2])
	var run := 0.0
	var out: Array = []
	for j in 3:
		var b := sk.find_bone("%s%d" % [d, j + 1])
		var rest := sk.get_bone_rest(b)
		var q := Quaternion(Vector3.RIGHT, bend * float(ratio[j]))
		if j == 0:
			q = Quaternion(Vector3.BACK, spread) * q
		xf = xf * Transform3D(Basis(rest.basis.get_rotation_quaternion() * q), rest.origin)
		for s in 6:
			var t := float(s) / 5.0
			var along: float = float(lens[j]) * t
			out.append([xf * Vector3(0.0, along, 0.0), lerpf(float(r[0]), float(r[1]), (run + along) / total)])
		run += float(lens[j])
	return out


## Works out how far each digit closes to take the card where it's held
## (LAST_CARD_HELD, upright, its face to the palm): each finger until the
## pad of it rests on the card's near face (TINY_GAP off it), nothing of it
## through it; the thumb until all of it that's higher than the card's lower
## edge is behind the card's far face, so it has gone under the edge and
## round (from the camera behind him it's hidden by the card).
func _tiny_grip(sk: Skeleton3D) -> void:
	var half_th := 0.003 * LAST_CARD
	var near := LAST_CARD_HELD.z - half_th - TINY_GAP
	var far := LAST_CARD_HELD.z + half_th + TINY_GAP
	var low := LAST_CARD_HELD.y - CARD_SIZE.y * LAST_CARD * 0.5
	var half_w := CARD_SIZE.x * LAST_CARD * 0.5
	for d in TINY_FINGERS:
		var sp := float(TINY_SHUT_SPREAD[d])
		var reach := func(a: float) -> float:
			var most := -INF
			for pr in _digit_line(sk, d, a, sp):
				most = maxf(most, (pr[0] as Vector3).z + float(pr[1]))
			return most
		# (a finger too short to reach the card, the little one, curls in on
		# itself only so far: TINY_CURL_MOST)
		var lo := 0.0
		var hi := TINY_CURL_MOST
		if float(reach.call(lo)) >= near:
			_tiny_shut[d] = 0.0
			continue
		for it in 24:
			var mid := (lo + hi) * 0.5
			if float(reach.call(mid)) < near:
				lo = mid
			else:
				hi = mid
		_tiny_shut[d] = lo
	# the thumb: the least bend that has all of it clear of the card
	var sp_t := float(TINY_SHUT_SPREAD["Thumb"])
	var worst := func(a: float) -> float:
		var w := INF
		for pr in _digit_line(sk, "Thumb", a, sp_t):
			var p: Vector3 = pr[0]
			var r := float(pr[1])
			if p.y + r < low or absf(p.x) - r > half_w:
				continue   # (under its edge, or off its side)
			w = minf(w, (p.z - r) - far)   # (how far behind it)
		return w
	tiny_grip_ok = false
	var best := 0.0
	var best_w := -INF
	for i in 81:
		var a := i * 0.02
		var w := float(worst.call(a))
		if w >= 0.0:
			best = a
			tiny_grip_ok = true
			break
		if w > best_w:
			best_w = w
			best = a
	_tiny_shut["Thumb"] = best
	if not tiny_grip_ok:
		push_warning("WhiteSky: the small hand's thumb can't get behind its card (%.1f mm short)" % (-best_w * 1000.0))


## The small hand as it was made here until 16 November, for when the model
## isn't there: a soft sleeve of the blanket's wool, a wrist, a palm, four
## fingers and a thumb, each finger on its own knuckle (its open and shut
## turns kept on it).
func _make_drawn_hand() -> Node3D:
	var root := Node3D.new()
	root.name = "SmallHand"
	var wool := StandardMaterial3D.new()
	wool.albedo_color = Color(0.7, 0.66, 0.58)
	wool.roughness = 1.0
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.96, 0.78, 0.7)
	skin.roughness = 0.6
	# (the light it reaches for shows through it, as light does through a hand)
	skin.backlight_enabled = true
	skin.backlight = Color(0.95, 0.45, 0.32)
	if quality >= 2:
		skin.subsurf_scatter_enabled = true
		skin.subsurf_scatter_strength = 0.5
	var parts: Array = []
	# (the sleeve: one soft shape, rounded, narrowing to the wrist, and a
	# rolled cuff. A plain tube with the fist lit on top of it read as a
	# candle; folds made of separate rounds, as a stack of pebbles or a spring)
	for fold in [[-0.15, 0.043, 0.3], [-0.03, 0.027, 0.03]]:
		var fm0 := SphereMesh.new()
		fm0.radius = float(fold[1])
		fm0.height = float(fold[2])
		fm0.radial_segments = 18
		fm0.rings = 12
		var fo := MeshInstance3D.new()
		fo.mesh = fm0
		fo.material_override = wool
		fo.position = Vector3(0.0, float(fold[0]), 0.0)
		root.add_child(fo)
		parts.append(fo)
	var wrist := MeshInstance3D.new()
	var wm := CapsuleMesh.new()
	wm.radius = 0.015
	wm.height = 0.05
	wrist.mesh = wm
	wrist.material_override = skin
	wrist.position = Vector3(0.0, -0.002, 0.0)
	root.add_child(wrist)
	parts.append(wrist)
	var palm := MeshInstance3D.new()
	var pm := SphereMesh.new()
	pm.radius = 0.027
	pm.height = 0.054
	palm.mesh = pm
	palm.material_override = skin
	palm.scale = Vector3(1.0, 0.95, 0.52)
	palm.position = Vector3(0.0, 0.034, 0.0)
	root.add_child(palm)
	parts.append(palm)
	var fingers: Array = []
	for i in 4:
		var pv := Node3D.new()
		var u := float(i) - 1.5
		pv.position = Vector3(u * 0.0128, 0.054 - absf(u) * 0.004, 0.0)
		# (open: spread wide and bent back a little; shut: curled into the palm)
		pv.set_meta("open", Vector3(-0.2, 0.0, -u * 0.3))
		# (not a fist: there's a card behind them. Brought together and
		# bent forward this far, their ends rest on the card's near face
		# and nothing of them goes into it. 15 November, Gary: the "child's
		# fingers are going through white card": curled 1.4 with the palm
		# to the camera, single joints as they are, they went in at its
		# face and came out at the front)
		pv.set_meta("shut", Vector3(0.4, 0.0, -u * 0.04))
		root.add_child(pv)
		var fm := CapsuleMesh.new()
		fm.radius = 0.0068
		fm.height = 0.034 - absf(u) * 0.004
		var fi := MeshInstance3D.new()
		fi.mesh = fm
		fi.material_override = skin
		fi.position = Vector3(0.0, fm.height * 0.5 - 0.005, 0.0)
		pv.add_child(fi)
		parts.append(fi)
		fingers.append(pv)
	var tp := Node3D.new()
	tp.position = Vector3(-0.024, 0.026, 0.004)
	tp.set_meta("open", Vector3(-0.1, 0.0, 1.1))
	# (shut: forward under the card's lower edge and round behind it, out
	# of the camera's sight: the card is held between it and the fingers)
	tp.set_meta("shut", Vector3(1.6, 0.0, 0.15))
	root.add_child(tp)
	var tm := CapsuleMesh.new()
	tm.radius = 0.0076
	tm.height = 0.028
	var ti := MeshInstance3D.new()
	ti.mesh = tm
	ti.material_override = skin
	ti.position = Vector3(0.0, 0.01, 0.0)
	tp.add_child(ti)
	parts.append(ti)
	fingers.append(tp)
	root.set_meta("fingers", fingers)
	for mi in parts:
		(mi as MeshInstance3D).layers |= FILL_LAYER   # (the soft light on him, on it too)
	return root


## The card the small hand takes (15 November, evening, Gary: "we need to
## make it so the baby doesnt catch the white card let it be a normal card
## that lands in his hand then turns white", and, asked, that it turns white
## straight away, for a moment, as a sign of what's coming). One of the
## night's own Sigils (WhiteSky.sigil_card: the gold one, its painting the
## Gilded Sentinel, HELD_CARD), its painted face to the camera, a little of
## its own colour in the glow about it and the light it gives ("Card",
## "Glow", "Light"). Its white (_mote_white) is the card shader's white_k:
## the white climbs it from the small fingers to its top, and the glow and
## the light go from its colour to the white card's (LAST_CARD_COL).
## (Until then, that day: the white card itself, InnRooms.blank_card's look.)
const HELD_CARD := 2
func _make_held_card() -> Node3D:
	var root := Node3D.new()
	root.name = "LastLight"
	var col: Color = SIGIL_COLS[HELD_CARD]
	var card := sigil_card(col)
	card.name = "Card"
	card.scale = Vector3.ONE * LAST_CARD
	# (its painted face to the camera behind him: as it's held, the card's
	# back was the side the camera saw)
	card.rotation.y = PI
	card.set_instance_shader_parameter("white_k", 0.0)
	root.add_child(card)
	var glow := MeshInstance3D.new()
	glow.name = "Glow"
	var q := QuadMesh.new()
	q.size = Vector2(0.36, 0.36)
	glow.mesh = q
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.albedo_texture = ShardSet.soft_tex()
	m.albedo_color = Color(col.r * LAST_CARD_GLOW, col.g * LAST_CARD_GLOW, col.b * LAST_CARD_GLOW, 1.0)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	glow.material_override = m
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(glow)
	var l := OmniLight3D.new()
	l.name = "Light"
	l.light_color = col
	# (soft: at half a unit, a hand's width from it, the small hand was a
	# white blur with no fingers to it)
	l.light_energy = LAST_CARD_LIGHT
	l.omni_range = 0.9
	l.shadow_enabled = false
	# (6 December, the critic's sign-off review, 25: on the walk out its light
	# stood round him as a round glow in the air, the size of its reach, lit
	# in the snow's mist. None of it in the mist now (CARD_FOG), so it falls on
	# him and on the snow round his feet instead, a little further
	# (CARD_LIGHT_REACH) and a little warmer, brightest at his chest)
	if card_light_on_him:
		l.light_volumetric_fog_energy = CARD_FOG
		l.omni_range = CARD_LIGHT_REACH
		l.omni_attenuation = 1.6
		l.light_color = col.lerp(Color(1.0, 0.9, 0.74), 0.35)
	# (over the card's top and a little to the camera's side of it: at its
	# middle it stood a finger's length from the fingers closed on it, and
	# shone through them till they were one bright blur)
	l.position = Vector3(0.0, 0.09, -0.04)
	root.add_child(l)
	root.set_meta("col", col)
	return root


# --- the title (15 November) ----------------------------------------------------
## Gary's yes to "the title after the memory": after "Twenty years later, the
## debt came due.", the game's name comes up on the black under the mark, with
## his main theme (the title screen's, "menu_theme"); then the attic. Held
## TITLE_HOLD (a tap moves it on, once it's been up a moment).
## (18 November, Gary: the start of the game, "Covenant War", "can we make
## that look better". It was the whole card faded up at once in a second and
## a half: flat gold letters and a line. Now it comes in a part at a time
## (TitleCard): the painting up out of the black, a rule of gold drawn out
## from the middle, the name coming together out of wide-set letters over a
## soft light, lit gold along its tops and deeper at its feet, one sweep of
## bright gold across it, then "Throne of Ages" under the rule. TITLE_IN is
## how long all that takes; it was 1.4.)
const TITLE_IN := 3.7
const TITLE_HOLD := 4.6   # (19 November: was 3.9)
const TITLE_OUT := 1.3
## How long the painting takes to come up behind it.
const TITLE_PAINT := 1.8
var title_shown := false


## (15 November, evening, Gary: "When it shows the title after Bram show the
## background image aswell.") Behind the lettering now, the title screen's
## own painting of the Throne, alive as it is there (TitleScreen.Backdrop:
## its rivers of gold light, its rays, the eight lights, the cloud, the
## motes), coming up out of the black with the name, a soft shade over it
## so the gold lettering reads, and drifting slowly in towards the Throne
## while it's up. The mark stays where it was held, over the Throne's
## shaft of light. Without the painting (it isn't in the game yet) the
## black, as before.
const TITLE_PUSH := 0.12
var title_backdrop := false


func _title_card() -> void:
	var card_root := Control.new()
	card_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_root.modulate.a = 0.0
	_root.add_child(card_root)
	var back: TitleScreen.Backdrop = null
	if TitleScreen.has_art():
		back = TitleScreen.Backdrop.new()
		back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		card_root.add_child(back)
		card_root.add_child(_title_shade())
		title_backdrop = true
	var card := TitleCard.new()
	card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _seal != null and is_instance_valid(_seal):
		card.mark_at = _seal.at
		card.mark_size = _seal.size
	card_root.add_child(card)
	Music.play(["menu_theme"], 1.0)
	title_shown = true
	var tw := create_tween().set_parallel(true)
	# (the painting first; the card brings its own parts in after it: TitleCard)
	tw.tween_property(card_root, "modulate:a", 1.0, TITLE_PAINT).set_trans(Tween.TRANS_SINE)
	if back != null:
		# (a slow drift in towards the Throne while it's up)
		tw.tween_property(back, "push", TITLE_PUSH, TITLE_IN + TITLE_HOLD + TITLE_OUT).set_trans(Tween.TRANS_SINE)
	_tapped = false
	var el := 0.0
	while el < TITLE_IN + TITLE_HOLD:
		await get_tree().process_frame
		el += get_process_delta_time()
		if _tapped and el > TITLE_IN + 0.8:
			break
	var out := create_tween()
	out.tween_property(card_root, "modulate:a", 0.0, TITLE_OUT).set_trans(Tween.TRANS_SINE)
	await out.finished
	card_root.queue_free()


## The shade over the painting behind the title: deeper towards the foot,
## where the name stands, and at the edges.
func _title_shade() -> ColorRect:
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
void fragment() {
	float band = smoothstep(0.38, 0.62, UV.y) * (1.0 - smoothstep(0.86, 1.0, UV.y) * 0.3);
	float edge = smoothstep(0.32, 0.0, min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y)) * 2.0);
	COLOR = vec4(0.015, 0.012, 0.03, clamp(0.18 + band * 0.5 + edge * 0.35, 0.0, 0.85));
}"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	shade.material = sm
	return shade


## The game's name, in the middle of the screen under the held mark: the
## title screen's own lettering (TitleScreen.Logo), set centred, and brought
## in a part at a time (18 November; `t` is its own clock, from when it's
## put up):
##   DROP   (18 November, Gary's yes: "the glowing mark draws the gold line
##          under the name") a point of the mark's light leaves the foot of
##          the mark held over it (`mark_at`, `mark_size`: SealMark.Held's)
##          and falls to where the rule's middle will be, faster as it comes,
##          a thread of light after it, turning from the mark's pale blue to
##          gold on the way;
##   RULE   where it lands, a small flash and the diamond; then the rule of
##          gold is drawn out from there to both sides, a bright point
##          running at each end of it and going out as it gets there, the
##          rule's ends fading;
##   NAME   "THE" and "COVENANT WAR" over a soft warm light: the letters set
##          wide and coming together (NAME_WIDE to NAME_SET between them, of
##          the letters' height), rising a little as they come; lit gold
##          along their tops and deeper at their feet (the name's own
##          shader), and one sweep of bright gold across them (SWEEP);
##   SUB    "THRONE OF AGES" under the rule, the same way, smaller.
## Each: [when it starts, how long it takes] (s).
class TitleCard:
	extends Control
	const DROP := [0.3, 0.8]
	const RULE := [1.1, 1.1]
	const NAME := [1.4, 1.7]
	const SWEEP := [2.3, 2.2]
	const SUB := [2.7, 1.0]
	const NAME_WIDE := 0.34
	const NAME_SET := 0.07
	## Where the held mark is on the screen and how tall (shares of the
	## screen: SealMark.Held.at, .size).
	var mark_at := Vector2(0.5, 0.33)
	var mark_size := 0.12
	var t := 0.0
	var _name: Control
	var _mat: ShaderMaterial
	var _wide: FontVariation
	var _wide_small: FontVariation

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		# (fonts whose letters can be set apart)
		_wide = FontVariation.new()
		_wide.base_font = CardFace.font("display_bold")
		_wide_small = FontVariation.new()
		_wide_small.base_font = CardFace.font("display")
		# the name's own gold: lighter along the letters' tops, deeper at their
		# feet, and the one sweep of bright gold across it as it comes in
		var sh := Shader.new()
		sh.code = """shader_type canvas_item;
uniform float sweep = -5.0;
uniform vec2 band = vec2(0.5, 0.62);
void fragment() {
	float g = clamp((SCREEN_UV.y - band.x) / max(band.y - band.x, 0.001), 0.0, 1.0);
	COLOR.rgb *= mix(vec3(1.1, 1.08, 1.0), vec3(0.74, 0.56, 0.36), smoothstep(0.15, 1.0, g));
	float d = (SCREEN_UV.x * 1.4 + SCREEN_UV.y * 0.4) - sweep;
	float s = smoothstep(0.18, 0.0, abs(d));
	COLOR.rgb += COLOR.a * s * vec3(0.9, 0.75, 0.4);
}"""
		_mat = ShaderMaterial.new()
		_mat.shader = sh
		_name = Control.new()
		_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_name.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_name.material = _mat
		_name.draw.connect(_draw_name)
		add_child(_name)

	## (kept for whoever sets the sweep by hand: the tests' stills)
	func set_sweep(k: float) -> void:
		_mat.set_shader_parameter("sweep", k)

	func _process(delta: float) -> void:
		t += delta
		_mat.set_shader_parameter("sweep", lerpf(-0.6, 1.8, clampf((t - float(SWEEP[0])) / float(SWEEP[1]), 0.0, 1.0)))
		queue_redraw()
		_name.queue_redraw()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED:
			queue_redraw()

	## How far in a part is, 0..1, eased.
	func _in(part: Array) -> float:
		return smoothstep(0.0, 1.0, clampf((t - float(part[0])) / float(part[1]), 0.0, 1.0))

	## (sized by the screen's height, and narrowed to fit a tall phone held upright)
	func _k() -> float:
		return minf(size.y / 1080.0, size.x / 1500.0)

	func _draw() -> void:
		var gold := UITheme.GOLD
		var wd := size.x
		var k := _k()
		var y := size.y * 0.6
		var nk := _in(NAME)
		# the soft light the name stands in
		if nk > 0.0:
			var glow := Vector2(1500.0, 430.0) * k
			draw_texture_rect(SealMark._soft(), Rect2(Vector2(wd * 0.5, y - 24.0 * k) - glow * 0.5, glow), false, Color(1.0, 0.72, 0.34, 0.2 * nk))
			var core := Vector2(900.0, 210.0) * k
			draw_texture_rect(SealMark._soft(), Rect2(Vector2(wd * 0.5, y - 24.0 * k) - core * 0.5, core), false, Color(1.0, 0.85, 0.55, 0.12 * nk))
		# the rule, drawn out from the middle, its ends fading
		var rk := _in(RULE)
		var ly := y + 52.0 * k
		# the mark's light falling to where the rule begins
		var du := clampf((t - float(DROP[0])) / float(DROP[1]), 0.0, 1.0)
		if du > 0.0 and du < 1.0:
			var from := Vector2(size.x * mark_at.x, size.y * (mark_at.y + mark_size * 0.42))
			var to := Vector2(wd * 0.5, ly)
			var u := du * du
			var at := from.lerp(to, u)
			var col := Color(0.72, 0.78, 1.0).lerp(Color(1.0, 0.86, 0.55), u)
			# (bright enough to be seen against the Throne's own light, which
			# it falls across: a white heart, twice, in a wide soft light)
			var tail := from.lerp(to, maxf(0.0, u - 0.4 * (0.3 + du)))
			draw_polyline_colors(PackedVector2Array([tail, at]), PackedColorArray([Color(col, 0.0), Color(1.0, 0.96, 0.88, 0.9)]), maxf(1.5, 4.0 * k), true)
			var soft := SealMark._soft()
			var g := Vector2.ONE * 190.0 * k
			draw_texture_rect(soft, Rect2(at - g * 0.5, g), false, Color(col, 0.6))
			var g2 := Vector2.ONE * 58.0 * k
			draw_texture_rect(soft, Rect2(at - g2 * 0.5, g2), false, Color(1.0, 0.98, 0.93, 1.0))
			draw_texture_rect(soft, Rect2(at - g2 * 0.3, g2 * 0.6), false, Color(1.0, 1.0, 1.0, 1.0))
		# (and its small flash where it lands)
		var since := t - float(DROP[0]) - float(DROP[1])
		if since >= 0.0 and since < 0.7:
			var fk := 1.0 - since / 0.7
			var fg := Vector2(260.0, 120.0) * k * (1.0 + 0.6 * (1.0 - fk))
			draw_texture_rect(SealMark._soft(), Rect2(Vector2(wd * 0.5, ly) - fg * 0.5, fg), false, Color(1.0, 0.88, 0.6, 0.55 * fk * fk))
		if rk > 0.0:
			var half := 330.0 * k * rk
			var mid := Vector2(wd * 0.5, ly)
			var wdt := maxf(1.0, 2.0 * k)
			# (the bright point at each end of it while it's being drawn)
			var raw := clampf((t - float(RULE[0])) / float(RULE[1]), 0.0, 1.0)
			if raw < 1.0:
				var hg := Vector2.ONE * 70.0 * k
				for sgn: float in [-1.0, 1.0]:
					var hp := mid + Vector2(sgn * half, 0)
					draw_texture_rect(SealMark._soft(), Rect2(hp - hg * 0.5, hg), false, Color(1.0, 0.9, 0.62, 0.85 * (1.0 - raw * raw)))
			for sgn: float in [-1.0, 1.0]:
				draw_polyline_colors(PackedVector2Array([mid + Vector2(sgn * 14.0 * k, 0), mid + Vector2(sgn * half * 0.6, 0), mid + Vector2(sgn * half, 0)]),
					PackedColorArray([Color(gold, 0.75 * rk), Color(gold, 0.6 * rk), Color(gold, 0.0)]), wdt, true)
			var dm := 7.0 * k
			draw_colored_polygon(PackedVector2Array([mid + Vector2(0, -dm), mid + Vector2(dm, 0), mid + Vector2(0, dm), mid + Vector2(-dm, 0)]), Color(gold, 0.9 * rk))
		# "THE", over the name
		if nk > 0.0:
			var sz := int(40 * k)
			var sp := int(lerpf(NAME_WIDE, NAME_SET, nk) * 2.4 * sz)
			_wide_small.spacing_glyph = sp
			CardFace.text(self, _wide_small, Vector2(sp * 0.5, y - 92.0 * k + (1.0 - nk) * 10.0 * k), "THE", sz, Color(gold, 0.9 * nk), HORIZONTAL_ALIGNMENT_CENTER, wd, int(8 * k), Color(0, 0, 0, 0.85 * nk))
		# "THRONE OF AGES", under the rule
		var sk := _in(SUB)
		if sk > 0.0:
			var sz2 := int(44 * k)
			var sp2 := int(lerpf(0.3, 0.1, sk) * sz2)
			_wide_small.spacing_glyph = sp2
			CardFace.text(self, _wide_small, Vector2(sp2 * 0.5, ly + 62.0 * k), "THRONE  OF  AGES", sz2, Color(UITheme.TEXT, sk), HORIZONTAL_ALIGNMENT_CENTER, wd, int(8 * k), Color(0, 0, 0, 0.85 * sk))

	func _draw_name() -> void:
		var nk := _in(NAME)
		if nk <= 0.0:
			return
		var k := _k()
		var wd := size.x
		var y := size.y * 0.6
		var sz := int(112 * k)
		var sp := int(lerpf(NAME_WIDE, NAME_SET, nk) * sz)
		_wide.spacing_glyph = sp
		var base := y + 14.0 * k + (1.0 - nk) * 16.0 * k
		# (where the letters' tops and feet are down the screen, for their gold)
		var vh := maxf(1.0, get_viewport_rect().size.y)
		var top := (global_position.y + base - _wide.get_ascent(sz) * 0.8) / vh
		_mat.set_shader_parameter("band", Vector2(top, (global_position.y + base) / vh))
		# (set between every letter, the last one's is taken off the left so the name stays in the middle)
		CardFace.text(_name, _wide, Vector2(sp * 0.5, base), "COVENANT  WAR", sz, Color(UITheme.GOLD, nk), HORIZONTAL_ALIGNMENT_CENTER, wd, int(14 * k), Color(0.05, 0.03, 0.01, 0.9 * nk))


# --- 6. the end ---------------------------------------------------------------------
## The quiet on the mark before Morrowen's last line, and after it before the
## title (s; 19 November: there was none either side).
const DUE_BEFORE := 1.2
const DUE_AFTER := 1.4
## The quiet between Morrowen's interest line and her last (s).
const INTEREST_BEAT := 1.0

func _close() -> void:
	_hide_hint()
	_roam = false
	if _slowed or Engine.time_scale < 0.99:
		Engine.time_scale = 1.0   # (skipped in the middle of a blow's slow motion)
		_slowed = false
	_hushed_for_page = false
	_dir_f = null
	_asking = ""
	_drop_hand(0.0)
	_drop_ring()
	if _compass != null:
		_compass.show_compass(false, 0.3)
	_out = false
	_auto_on = false
	_hand_k = 0.0
	# (15 November) walked out, the memory is on black already, the mark up
	# on it (_walk_out); skipped, it goes by the white to black as before
	var dark := mark_held and _black.modulate.a > 0.99
	if not dark:
		if _white.modulate.a < 0.99:
			var wt := create_tween()
			wt.tween_property(_white, "modulate:a", 1.0, 0.5)
			await wt.finished
		await _wait(0.6)
	_end_screen(_screen)
	_end_screen(_prep)   # (skipped before the duel: never shown)
	if not dark:
		_black.modulate.a = 0.0
		_root.move_child(_black, _root.get_child_count() - 1)
		var bt := create_tween()
		bt.tween_property(_black, "modulate:a", 1.0, 1.4)
		if _wind != null:
			create_tween().tween_property(_wind, "volume_db", -60.0, 2.0)
		Music.stop(2.0)
		await bt.finished
	_skipping = false
	# (nothing of the Shardlands is drawn under the black from here)
	_vpc.visible = false
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	# the mark on the black (skipped before the walk out put it up: here)
	if _seal == null or not is_instance_valid(_seal):
		_seal = SealMark.hold(w if w != null else self, MARK_AT, MARK_SIZE)
		_seal.glow_to(1.0, 1.2)
		mark_held = true
	# (19 November, Gary: the last line "doesn't really make sense or blend well
	# with the title then coming up", and the whole of it "feels rushed".) A
	# breath on the mark alone first; then her last line, ending on the Age's
	# end; then the mark beats once, brighter, in the quiet, and the title
	# comes up out of that with the theme (_title_card).
	await _wait(DUE_BEFORE)
	# (19 November, afternoon) the interest first, a breath, then the Age's end
	# (2 December, Gary's "3 yes": the interest is said on Lantern Night now,
	# as Tam pays it, AshfordNight.INTEREST_*; `interest_at_end` true: here,
	# as it was)
	if interest_at_end:
		await _say(DEBT_INTEREST, true)
		await _wait(INTEREST_BEAT)
	await _say(DEBT_DUE, true)
	if _seal != null and is_instance_valid(_seal):
		var beat := _seal.glow_to(1.35, 0.5)
		beat.tween_property(_seal, "k", 1.0, 1.2).set_trans(Tween.TRANS_SINE)
	_snd("mark_wake", 0.85, -10.0)
	# (the theme rising out of the quiet, so the title comes up on it, not
	# with it cut in)
	if not _skipping:
		Music.play(["menu_theme"], DUE_AFTER + 1.2)
	await _wait(DUE_AFTER)
	await _title_card()
	# (whoever plays the memory lets the mark go: AshfordP1 as the hero wakes
	# under it; left alone, it goes by itself)
	if is_instance_valid(_seal):
		_seal.life = 20.0
	Game.settings["seen_white_sky"] = true
	Game.save_settings()
	_done = true
	_hush(false)
	finished.emit()


# ================================================================== the set ===

## The snow's height at (x, z): gentle drifts, and the crater (a bowl
## CRATER_DEPTH deep with a raised lip round it).
static func height(x: float, z: float) -> float:
	var d := Vector2(x - CRATER.x, z - CRATER.z).length()
	var h := 0.22 * sin(x * 0.21 + 1.3) * cos(z * 0.17 - 0.4) + 0.12 * sin(x * 0.53 + z * 0.41)
	var r := d / CRATER_R
	if r < 1.0:
		h -= CRATER_DEPTH * (1.0 - r * r) * (1.0 - r * r * 0.15)
	h += 0.75 * exp(-pow((d - CRATER_R) / 1.7, 2.0))
	# the drifts flatten into the bowl
	# (14 November: the field was all but level. Away from the crater, where
	# every shot of it was set, the snow lies in long dunes laid across the
	# wind; and far out, past where he can walk, ROAM_R, the land rises to
	# the hills the great shards stand on, so the snowfield has no edge)
	var out := smoothstep(13.0, 26.0, d)
	h += out * (0.55 * sin(x * 0.083 + 0.9 + 0.7 * sin(z * 0.05)) * cos(z * 0.071 - 1.1) + 0.32 * sin((x * 0.28 - z * 0.96) * 0.17 + 2.0))
	var hills := smoothstep(ROAM_R + 6.0, 190.0, d)
	h += hills * hills * (20.0 + 7.0 * sin(x * 0.031 + 1.7) * cos(z * 0.027 + 0.6))
	return h


func _build_set() -> void:
	_set = Node3D.new()
	_vp.add_child(_set)
	# (22 December: what's drawn in the snow keeps its shader once built)
	ShaderKeep.scope(_set)
	ice_sky(0.0)   # (the ice dark again: the sky isn't open yet)
	_env = Environment.new()
	var sky := Sky.new()
	_sky = ShaderMaterial.new()
	_sky.shader = load("res://assets/shaders/village/sky.gdshader")
	_sky.set_shader_parameter("zenith", Color(0.004, 0.007, 0.022))
	_sky.set_shader_parameter("horizon", ShardSet.HAZE_NIGHT)
	_sky.set_shader_parameter("tear_open", 0.0)
	_sky.set_shader_parameter("sky_dim", 0.9)
	_sky.set_shader_parameter("tear_a", Vector3(-0.55, 0.62, -0.56))
	_sky.set_shader_parameter("tear_b", Vector3(0.6, 0.35, -0.72))
	# (the moon where its light comes from: low ahead of him, off to the right)
	_sky.set_shader_parameter("moon_dir", -_light_dir(MOON_ROT))
	_sky.set_shader_parameter("village_glow", 0.0)
	_sky.set_shader_parameter("aurora", 0.0)
	sky.sky_material = _sky
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	# a cold night: little light but the moon's, the crater's and the Sigils'
	# (14 November: ShardSet.night. The fog no longer lights the sky, so it's
	# a dark sky with stars over a low haze, not one pale wash; and the light
	# comes from ahead of him, the moon's and then the tear's, so the drifts,
	# the ice and his shoulders are edged with it and their shadows fall
	# towards the camera)
	ShardSet.night(_env, quality)
	_fog_base = _env.fog_density
	var we := WorldEnvironment.new()
	we.environment = _env
	_set.add_child(we)
	_moon = DirectionalLight3D.new()
	_moon.rotation_degrees = MOON_ROT
	_moon.light_color = Color(0.6, 0.71, 1.0)
	_moon.light_energy = 0.95
	_moon.shadow_enabled = true
	_moon.directional_shadow_max_distance = 60.0
	_moon.shadow_blur = 1.6
	_moon.light_volumetric_fog_energy = 0.6
	_set.add_child(_moon)
	# the sky's own light from overhead once it's torn: a soft fill, no shadows
	_tear_light = DirectionalLight3D.new()
	_tear_light.rotation_degrees = Vector3(-62, 20, 0)
	_tear_light.light_color = Color(0.62, 0.62, 1.0)
	_tear_light.light_energy = 0.0
	_tear_light.light_volumetric_fog_energy = 0.0
	_set.add_child(_tear_light)
	_crater_light = OmniLight3D.new()
	_crater_light.position = CRATER + Vector3(0, -0.6, 0)
	_crater_light.light_color = Color(0.92, 0.95, 1.0)
	_crater_light.light_energy = 2.6
	_crater_light.omni_range = 15.0
	_crater_light.shadow_enabled = quality >= 2
	# (its light in the haze kept low: at full the bowl filled with white fog
	# and every close shot in it had a blank white behind it)
	_crater_light.light_volumetric_fog_energy = 0.12
	_crater_light.light_specular = 0.2   # (its own reflection lay in the black glass as a white blot)
	_set.add_child(_crater_light)
	_build_ground()
	_build_spires()
	_build_crater_shards()
	# the great shards round the horizon, dark until the sky opens
	_range_mat = ShardSet.far_range(_set, CRATER, quality, 91, 130.0, 225.0, height, 0.42)
	_range_mat.set_shader_parameter("haze", ShardSet.FAR_NIGHT)
	_range_mat.set_shader_parameter("lit_dir", -_light_dir(TEAR_ROT))
	# the storm (ShardSet.storm: _snow the flakes, _near_snow by the lens,
	# _blown along the ground, _mist the banks of blown snow)
	_storm = ShardSet.storm(_set, quality)
	_snow = _storm.fall
	_near_snow = _storm.near
	_blown = _storm.blown
	_mist = _storm.mist
	# the crater's light, standing up out of it into the sky: what he walks
	# towards, seen through the storm from his first step
	_shaft = ShardSet.shaft(46.0, 5.0, Color(0.42, 0.52, 0.86))
	_shaft.position = CRATER + Vector3(0, -CRATER_DEPTH + 0.2, 0)
	_set.add_child(_shaft)
	_halo = ShardSet.shaft(9.0, 26.0, Color(0.3, 0.38, 0.66))
	_halo.position = CRATER + Vector3(0, -1.0, 0)
	_set.add_child(_halo)
	_prints = ShardSet.Prints.new()
	_set.add_child(_prints)
	_cam = Camera3D.new()
	_cam.near = 0.05
	_cam.far = 420.0
	_set.add_child(_cam)
	_cam.current = true
	var who := "bram_coat" if Figure3D.has_model("bram_coat") else "bram"
	_bram = Figure3D.make(who, who)
	if _bram is Figure3D:
		(_bram as Figure3D).step_on = "snow"   # (12 November: his boots in the snow, the first sound the player makes)
		(_bram as Figure3D).footfall.connect(_on_footfall)
	_set.add_child(_bram)
	if _bram is Figure3D and (_bram as Figure3D)._skel != null:
		# (his mark isn't on him yet: this is the night it's put there,
		# _signed_dawn. Only where the coat's model is missing and he's
		# played by himself as he is twenty years on, who wears it.)
		var worn := (_bram as Figure3D)._skel.get_node_or_null("NameMark")
		if worn != null:
			worn.queue_free()
	if _bram is Figure3D:
		# (the same evening: his breath in the cold)
		var cold := Breath.new()
		cold.who = [_bram]
		cold.wind = Vector3(-1.1, 0.0, 0.3)   # (the way the snow is blown)
		_set.add_child(cold)
		_cold = cold
	_bram.position = WALK_FROM
	_face(_bram, Vector3.FORWARD)   # his back to us, from the first frame
	_dress_bram.call_deferred()
	_weather_bram.call_deferred()
	_slope_bram.call_deferred()
	# (14 November) lit from ahead of him he's a black cut-out from behind:
	# a soft light of the snow's own colour on him alone (FILL_LAYER: it
	# falls on nothing else, so no shadow on the snow is filled in by it)
	for g in _bram.find_children("*", "GeometryInstance3D", true, false):
		(g as GeometryInstance3D).layers |= FILL_LAYER
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-38.0, -12.0, 0.0)
	fill.light_color = Color(0.56, 0.66, 1.0)
	fill.light_energy = 0.42
	fill.light_cull_mask = FILL_LAYER
	fill.shadow_enabled = false
	fill.light_volumetric_fog_energy = 0.0
	_set.add_child(fill)
	_fill = fill
	_kick = _kick_snow()
	_set.add_child(_kick)
	_baby = _make_baby()
	_set.add_child(_baby)
	var bp := CRATER + Vector3(0.0, 0.0, 0.0)
	bp.y = height(bp.x, bp.z) + 0.1
	_baby.position = bp
	_baby.rotation.y = 0.6
	_hunter = Hunter.new()
	_hunter.visible = false
	_set.add_child(_hunter)
	# the light's bounce off the snow, baked (BAKED_LIGHT: off)
	if BAKED_LIGHT and quality >= 2:
		BakedLight.prepare(_set, "shards")


## The Shardlands' baked light (18 November, Gary: "also bake the
## shardlands at the beginning of the game"), off. It was baked
## (tools/bake/bake_shards.gd: the moon's and the crater's light off the snow
## and the ice as he walks, the torn sky's, swapped under the white as it
## opens, none at first light, at the full level only: Smooth stands fewer
## spires) and set beside the set without it: close to, the snow and the
## ice hardly changed (the sky's own light over the snow already does that
## job; a first side-by-side seemed to show the ice paler, but that was the
## blown mist, which drifts differently from run to run), and the night's
## bake came out with black and red blots. Not worth 16 MB, so not shipped;
## the live bounce (ShardSet.night: SSIL) does the job instead. True and
## `bake_rooms.sh shards` to have it.
const BAKED_LIGHT := false


## Where the moon's light comes from, and the tear's once the sky is open (a
## light's turn, degrees: both low ahead of him as he walks, so everything is
## lit from behind it), and the way a light so turned shines.
const FILL_LAYER := 1 << 4
const MOON_ROT := Vector3(-27.0, 148.0, 0.0)
const TEAR_ROT := Vector3(-27.0, 176.0, 0.0)
## The tear's light once the sky is open: its colour and strength, how much
## of it the haze catches, the fill from overhead and the ambient light.
const TEAR_COL := Color(0.74, 0.74, 1.0)
const TEAR_ENERGY := 1.3
const TEAR_HAZE := 0.6
const TEAR_FILL := 0.22
const TEAR_AMBIENT := 0.36

static func _light_dir(rot: Vector3) -> Vector3:
	return (Basis.from_euler(Vector3(deg_to_rad(rot.x), deg_to_rad(rot.y), deg_to_rad(rot.z))) * Vector3.FORWARD).normalized()


var _range_mat: ShaderMaterial
var _fill: DirectionalLight3D   # the soft light on him alone (turned for the walk out: _first_light)
var _storm := {}
var _mist: GPUParticles3D
var _shaft: MeshInstance3D
var _halo: MeshInstance3D
var _prints: ShardSet.Prints
var _kick: GPUParticles3D
var _sky_k := 0.0   # 0: night .. 1: the sky open (the far shards' light, the haze, the snow's glints)
## The crater's own light, as a share of what it was until 14 November (at
## full, a metre or two over the bowl's floor, it bleached the bowl white).
const CRATER_LIGHT := 0.55
var _shaft_k := 1.0  # the crater's column of light: 1 from afar, less from the rim, gone once the child is his


## How far open the sky is, 0..1, for everything that takes its light from
## it: the great shards on the horizon, the haze's colour (and the sky's own
## at the horizon, kept the same so no line shows between them), the glints
## in the snow, the colours hanging under the tear.
func _set_sky_k(k: float) -> void:
	_sky_k = k
	var haze := ShardSet.HAZE_NIGHT.lerp(ShardSet.HAZE_TORN, k)
	if _env != null:
		_env.fog_light_color = haze
	if _sky != null:
		_sky.set_shader_parameter("horizon", haze)
		_sky.set_shader_parameter("aurora", k)
	if _range_mat != null:
		_range_mat.set_shader_parameter("lit", k)
		_range_mat.set_shader_parameter("haze", ShardSet.FAR_NIGHT.lerp(ShardSet.FAR_TORN, k))
	if _ground_mat != null:
		_ground_mat.set_shader_parameter("sparkle", lerpf(0.3, 0.7, k))
	ice_sky(k)   # (the ice picks its colours up)


## The sky torn, all at once: what _sigilfall brings in over three seconds
## (the tests' close looks at the set).
func tear_now() -> void:
	_sky.set_shader_parameter("tear_open", 1.25)
	_moon.rotation_degrees = TEAR_ROT
	_moon.light_color = TEAR_COL
	_moon.light_energy = TEAR_ENERGY
	_moon.light_volumetric_fog_energy = TEAR_HAZE
	_tear_light.light_energy = TEAR_FILL
	_env.ambient_light_energy = TEAR_AMBIENT
	_set_sky_k(1.0)
	if BAKED_LIGHT:
		BakedLight.use(_set, "shards", "torn")


## Snow kicked up at his feet as he walks, blown off down the wind (on only
## while he's walking: _process).
func _kick_snow() -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = [14, 22, 34][clampi(quality, 0, 2)]
	p.lifetime = 0.9
	p.emitting = false
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(0.22, 0.04, 0.22)
	pm.direction = Vector3(-0.8, 0.5, 0.2)
	pm.spread = 35.0
	pm.initial_velocity_min = 0.5
	pm.initial_velocity_max = 1.6
	pm.gravity = Vector3(-1.6, -1.2, 0.4)
	pm.scale_min = 0.5
	pm.scale_max = 1.3
	var cr := Curve.new()
	cr.add_point(Vector2(0, 0.0))
	cr.add_point(Vector2(0.15, 1.0))
	cr.add_point(Vector2(1, 0.0))
	var ct := CurveTexture.new()
	ct.curve = cr
	pm.alpha_curve = ct
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.16, 0.16)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = ShardSet.soft_tex()
	m.albedo_color = Color(0.86, 0.9, 1.0, 0.3)
	m.vertex_color_use_as_albedo = true
	q.material = m
	p.draw_pass_1 = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p


## A footprint where his foot comes down (Figure3D.footfall), on the snow
## (not on the crater's glass).
func _on_footfall(side: String, _surface: String) -> void:
	if _prints == null or not is_instance_valid(_bram) or _bram.get_parent() != _set:
		return
	var fig := _bram as Figure3D
	var foot := fig.bone_pos("%sFoot" % side)
	if Vector2(foot.x - CRATER.x, foot.z - CRATER.z).length() < CRATER_R * 0.8:
		return
	var e := 0.25
	# (on the drifts at the crystals' feet too, where he crosses one: _walk_ground)
	var nrm := Vector3(_walk_ground(foot.x - e, foot.z) - _walk_ground(foot.x + e, foot.z), 2.0 * e, _walk_ground(foot.x, foot.z - e) - _walk_ground(foot.x, foot.z + e)).normalized()
	_prints.step(Vector3(foot.x, _walk_ground(foot.x, foot.z), foot.z), nrm, fig.facing())


func _build_ground() -> void:
	# (14 November: ShardSet's snow. The field is 380 m across, its squares
	# under half a metre over the crater and the way to it, where they were a
	# metre, and coarse out at the hills, in place of 150 m of even squares)
	var mi := MeshInstance3D.new()
	mi.name = "Ground"   # (BakedLight finds it by name)
	mi.mesh = ShardSet.ground_mesh(CRATER, 190.0, 186 if quality >= 1 else 120, 0.45 if quality >= 1 else 0.7, height)
	_ground_mat = ShardSet.ground_material(CRATER, CRATER_R)
	mi.material_override = _ground_mat
	mi.extra_cull_margin = 2.0
	_set.add_child(mi)


## The Shardlands: dark glass spires standing out of the snow, leaning, lit
## faintly from inside and rimmed with the sky's light, from great ones far
## off to shards no taller than a man about his way (4 November, Gary: "make
## the snow storm place look better": the 46 spires were all 26 m or more
## from the crater, in fog that hid them, so he walked an empty field). He
## walks round them (_spires).
##
## 6 November (Gary: "Can we make the whole scene like the shards of ice and
## the cards look much better"): the spires were plain four- and five-sided
## cones of near-black glass. Each is a cluster of ice crystals now
## (_crystal_mesh: a six-sided prism with a cut point, flat facets, a few
## smaller ones leaning out from its foot), in the ICE shader: deep blue ice
## you see into, cracks and veins of light inside it at depth (a few layers
## looked into along the refracted view, ICE_LAYERS by Gfx.level()), the
## facets' edges catching the light, a bright fresnel rim, the sky's light
## caught in the points, frost and drifted snow at the foot.
func _build_spires() -> void:
	var ice := ice_material(quality, false)
	var r := RandomNumberGenerator.new()
	r.seed = 77
	var feet: Array = []   # (29 November: for the drifts at their feet and the snow off their points)
	_plume_mats.clear()   # (a Night of the White Sky's own, not a last one's)
	_plume_boost = 1.0
	_plume_k = 1.0
	var n: int = [40, 64, 90][clampi(quality, 0, 2)]
	for i in n:
		var ang := r.randf() * TAU
		var big: bool = i % 3 == 0
		var dist := r.randf_range(24.0, 70.0) if big else r.randf_range(6.0, 40.0)
		var p := CRATER + Vector3(cos(ang), 0, sin(ang)) * dist
		if p.distance_to(WALK_FROM) < 4.0 or (absf(p.x) < 3.0 and p.z > -27.0 and p.z < 1.0):
			continue   # not on top of him at the start, nor straight across his way
		var hgt := r.randf_range(9.0, 22.0) if big else r.randf_range(1.4, 6.0)
		var rad := hgt * r.randf_range(0.07, 0.11)
		var mi := MeshInstance3D.new()
		mi.name = "Spire%d" % i   # (BakedLight finds it by name: the same spire at every level)
		var parts: Array = []
		mi.mesh = _crystal_mesh(r, hgt, rad, r.randi_range(2, 4) if big else r.randi_range(1, 3), parts)
		mi.material_override = ice
		mi.set_instance_shader_parameter("seed", r.randf() * 10.0)
		mi.set_instance_shader_parameter("glow", r.randf_range(0.7, 1.15))
		# its foot a little into the snow, leaning as the fall left it
		mi.position = p + Vector3(0, _low_ground(p, rad * 2.5) - 0.05, 0)
		mi.rotation = Vector3(r.randf_range(-0.22, 0.22), r.randf() * TAU, r.randf_range(-0.22, 0.22))
		# (14 November: the small ones too; lit from ahead of him, their shadows lie towards the camera)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		_set.add_child(mi)
		_spires.append([p.x, p.z, rad * 1.5 + 0.45])
		_ice_solid(mi.transform, parts)
		feet.append([p, rad, hgt, big, mi.transform])
		# a few small shards about its foot
		if not big and r.randf() < 0.5:
			for k in 3:
				var sp := p + Vector3(r.randf_range(-1.6, 1.6), 0, r.randf_range(-1.6, 1.6))
				var sh2 := r.randf_range(0.3, 0.95)
				var si := MeshInstance3D.new()
				si.name = "Spire%d_%d" % [i, k]
				var bits: Array = []
				si.mesh = _crystal_mesh(r, sh2, sh2 * 0.13, r.randi_range(0, 1), bits)
				si.material_override = ice
				si.set_instance_shader_parameter("seed", r.randf() * 10.0)
				si.set_instance_shader_parameter("glow", 0.9)
				si.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				si.position = sp + Vector3(0, _low_ground(sp, sh2 * 0.4) - 0.03, 0)
				si.rotation = Vector3(r.randf_range(-0.5, 0.5), r.randf() * TAU, r.randf_range(-0.5, 0.5))
				_set.add_child(si)
				_ice_solid(si.transform, bits)
	_drifts_and_spindrift(_set, feet, _ground_mat, func(x: float, z: float) -> float: return height(x, z), CRATER, true)


## Snow drifted against the feet of the crystals, and snow blowing off the
## points of the great ones (29 November, Gary's yes to "Add snow piled
## against the feet of the big ice crystals and snow blowing off their
## tips"). Each drift is heaped against the crystal's windward side and
## runs out in a tail on its lee (the wind, ShardSet.WIND), lying on the
## snow as it lies (`hf`), in the snow's own shader (`mat`), all of them one
## mesh; a little under the snow at its edges, so it rises out of it. Off
## the points of the SPINDRIFT biggest near `centre` (by Gfx.level()), a
## thin plume of snow torn off on the wind, sized to the crystal, as hushed
## as the storm is (_storm_to). `feet`: [foot, radius, height, big, its
## transform] each.
const SPINDRIFT := [3, 6, 10]
const DRIFT_RINGS := 9
const DRIFT_SEGS := 22
var _spindrift: Array = []        # the walk's (hushed with its storm, _storm_to)
var _duel_spindrift: Array = []   # the duel's (with the duel's, _duel_storm_to)
## The duel's drifts are bigger than the walk's: its crystals are seen from
## far off (26 to 50 m), and no one walks among them.
const DUEL_DRIFT_K := 1.25

func _drifts_and_spindrift(parent: Node3D, feet: Array, mat: Material, hf: Callable, centre: Vector3, walked := false, size_k := 1.0) -> void:
	if feet.is_empty():
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base := 0
	for ft in feet:
		var dd := _drift_of(ft, size_k)
		if walked:
			_walk_drifts.append(dd)
		var p: Vector3 = ft[0]
		var hh: float = dd[3]
		for ri in DRIFT_RINGS + 1:
			var u := float(ri) / float(DRIFT_RINGS)
			for si in DRIFT_SEGS:
				var a := TAU * float(si) / float(DRIFT_SEGS)
				var d := Vector2(cos(a), sin(a)) * _drift_out(dd, a) * u
				var bump := _drift_bump(dd, d, u)
				var x := p.x + d.x
				var z := p.z + d.y
				var y := float(hf.call(x, z)) + bump - 0.035
				# (how fresh: smooth and bright where it's heaped, the field's
				# own crust at its edges; ShardSet.GROUND's `fresh`)
				var fr := clampf(bump / maxf(0.05, hh * 0.4), 0.0, 1.0)
				st.set_color(Color(1.0, 1.0, 1.0, 1.0 - fr))
				st.add_vertex(Vector3(x, y, z))
		for ri in DRIFT_RINGS:
			for si in DRIFT_SEGS:
				var a0 := base + ri * DRIFT_SEGS + si
				var a1 := base + ri * DRIFT_SEGS + (si + 1) % DRIFT_SEGS
				var b0 := a0 + DRIFT_SEGS
				var b1 := a1 + DRIFT_SEGS
				st.add_index(a0)
				st.add_index(b0)
				st.add_index(a1)
				st.add_index(a1)
				st.add_index(b0)
				st.add_index(b1)
		base += (DRIFT_RINGS + 1) * DRIFT_SEGS
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = "Drifts"
	mi.mesh = st.commit()
	mi.material_override = mat
	# (their own shade on their lee, where the light lies low across the
	# snow: what shows a bank from far off)
	# (30 November: not the duel's: its light is low behind the pack, towards
	# the camera, and their shade lay towards every shot as dark pools)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if quality >= 1 and walked else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = 1.0
	parent.add_child(mi)
	drifts += feet.size()
	# the snow off the points of the great ones nearest
	var greats: Array = feet.filter(func(f2) -> bool: return bool(f2[3]))
	greats.sort_custom(func(a2, b2) -> bool: return (a2[0] as Vector3).distance_to(centre) < (b2[0] as Vector3).distance_to(centre))
	for k in mini(int(SPINDRIFT[clampi(quality, 0, 2)]), greats.size()):
		var g = greats[k]
		var xf: Transform3D = g[4]
		var tip := xf * Vector3(0.0, float(g[2]) * 0.96, 0.0)
		(_spindrift if walked else _duel_spindrift).append(_spindrift_at(parent, tip, float(g[2])))


func _spindrift_at(parent: Node3D, tip: Vector3, hgt: float) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.name = "Spindrift"
	p.amount = int([44, 68, 96][clampi(quality, 0, 2)])
	p.lifetime = 3.0
	p.preprocess = 3.0
	p.visibility_aabb = AABB(Vector3(-hgt, -hgt, -hgt), Vector3(hgt, hgt, hgt) * 2.0)
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.15 + hgt * 0.01
	var wd := Vector3(ShardSet.WIND.x, 0.0, ShardSet.WIND.z).normalized()
	pm.direction = (wd + Vector3(0.0, 0.15, 0.0)).normalized()
	pm.spread = 10.0
	pm.initial_velocity_min = 3.0
	pm.initial_velocity_max = 6.0
	pm.gravity = Vector3(0.0, -0.5, 0.0)
	pm.damping_min = 0.3
	pm.damping_max = 0.6
	# (no turbulence: it turns each wisp's way to the noise's, and the
	# plume curled up into a puff by the point instead of streaming off it)
	pm.angle_min = 0.0
	pm.angle_max = 360.0
	pm.scale_min = 0.8
	pm.scale_max = 1.4
	var cr := Curve.new()
	cr.add_point(Vector2(0.0, 0.0))
	cr.add_point(Vector2(0.12, 1.0))
	cr.add_point(Vector2(0.6, 0.7))
	cr.add_point(Vector2(1.0, 0.0))
	var ct := CurveTexture.new()
	ct.curve = cr
	pm.alpha_curve = ct
	# (each wisp spreading as it goes, so the plume opens out into a veil
	# down the wind rather than flying off as a clump of flakes)
	var sc := Curve.new()
	sc.add_point(Vector2(0.0, 0.25))
	sc.add_point(Vector2(0.3, 0.8))
	sc.add_point(Vector2(1.0, 1.8))
	var sct := CurveTexture.new()
	sct.curve = sc
	pm.scale_curve = sct
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2.ONE * (0.8 + hgt * 0.075)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = ShardSet.soft_tex()
	m.disable_receive_shadows = true
	# (30 November) lit by the torn sky once it's open (ice_sky): each plume
	# its own of the sky's colours, as each of the ice's facets is
	_plume_mats.append([m, PLUME_TINTS[_plume_mats.size() % PLUME_TINTS.size()]])
	_plume_lit(m, PLUME_TINTS[(_plume_mats.size() - 1) % PLUME_TINTS.size()], _ice_sky)
	q.material = m
	p.draw_pass_1 = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.position = tip
	parent.add_child(p)
	p.emitting = true
	return p


## The snow off the crystals' points lit by the torn sky (30 November,
## Gary's yes to "Let the blowing snow catch the light when the sky tears
## open, so it glows over the crystals"): night-pale until the tear, then,
## as the sky opens (ice_sky, with the ice), each plume takes one of the
## sky's colours (its violet, teal or gold, as the ice's facets do: ICE),
## washed with its light, and glows (PLUME_GLOW: over the picture's glow
## threshold at the heart of each wisp) and thickens a little.
const PLUME_NIGHT := Color(0.86, 0.9, 1.0, 0.16)
## (3 December, the critic's third review, 4: the gold one read as brown smoke
## against the night at Orlanthe's arrival: a pale gold light now)
const PLUME_TINTS := [Color(0.15, 0.85, 0.95), Color(0.55, 0.25, 1.0), Color(0.15, 0.85, 0.95), Color(1.0, 0.93, 0.72)]
const PLUME_GLOW := 1.3
const PLUME_TORN_A := 0.13
static var _plume_mats: Array = []   # [material, its tint]

static func _plume_lit(m: StandardMaterial3D, tint: Color, k: float) -> void:
	var c := Color(1, 1, 1).lerp(tint, 0.45) * PLUME_GLOW * _plume_boost
	var lit := Color(c.r, c.g, c.b, PLUME_TORN_A * minf(_plume_boost, 1.6))
	m.albedo_color = PLUME_NIGHT.lerp(lit, clampf(k, 0.0, 1.0))
	m.albedo_color.a *= _plume_k


## How much of the plumes shows (1 all; PLUME_HER from Orlanthe's arrival on).
const PLUME_HER := 0.06
static var _plume_k := 1.0

func _plume_fade(to: float, secs: float) -> void:
	create_tween().tween_method(func(v: float) -> void:
		_plume_k = v
		for pl in _plume_mats:
			_plume_lit(pl[0], pl[1], _ice_sky), _plume_k, to, maxf(secs, 0.01))


## The plumes flaring with the sky's answer to the Last Page's calling
## (30 November): up to `peak` times as bright for a moment, settling back
## over `secs`.
const PLUME_FLARE := 2.2
static var _plume_boost := 1.0
var plume_looks := 0
var plume_seen: Array = []

func _plume_flare(peak: float, secs: float) -> void:
	var tw := create_tween()
	tw.tween_method(_set_plume_boost, 1.0, peak, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_method(_set_plume_boost, peak, 1.0, maxf(0.5, secs - 0.5)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _set_plume_boost(v: float) -> void:
	_plume_boost = v
	for pl in _plume_mats:
		_plume_lit(pl[0], pl[1], _ice_sky)


## Where the camera at `pos`, looking up the light at `light`, looks so as to
## take in the nearest great crystal's plume with it: [what it looks at, its
## lens], or [] if none would fit (too far round from the light).
func _plume_up(pos: Vector3, light: Vector3) -> Array:
	var to_l := (light - pos).normalized()
	var best: Vector3 = Vector3.INF
	var best_a := 0.75   # (radians: further round than this and it's not with the light)
	for sd in _duel_spindrift:
		if not is_instance_valid(sd):
			continue
		var tip: Vector3 = (sd as Node3D).position
		# (the plume's own middle, a few metres down the wind from the point)
		var mid := tip + Vector3(ShardSet.WIND.x, 0.0, ShardSet.WIND.z).normalized() * 3.0
		var a := to_l.angle_to((mid - pos).normalized())
		if a < best_a:
			best_a = a
			best = mid
	if best == Vector3.INF:
		return []
	var look := pos + (to_l + (best - pos).normalized()).normalized() * 10.0
	var lens := clampf(rad_to_deg(best_a) * 1.25 + 26.0, 50.0, 70.0)
	return [look, lens, best]


## How many crystals have a drift at their feet (the tests read it).
var drifts := 0
## The walk's drifts (_drift_of each), for his footing on them (_walk_ground).
var _walk_drifts: Array = []


## A crystal's drift: [x, z, radius, how high it heaps (m), how far it runs
## into the wind and on its lee, its wobble]. A great crystal's is a
## knee-deep bank, a small one's a lip of snow round it.
static func _drift_of(ft: Array, k := 1.0) -> Array:
	var p: Vector3 = ft[0]
	var rad := float(ft[1])
	var big: bool = ft[3]
	var hh := (clampf(rad * 0.75, 0.2, 1.1) if big else clampf(rad * 0.6, 0.06, 0.3)) * k
	var reach := (rad * (3.0 if big else 2.4) + 0.35) * sqrt(k)
	var tail := reach * (2.1 if big else 1.4)
	return [p.x, p.z, rad * sqrt(k), hh, reach, tail, fmod(absf(p.x * 0.37 + p.z * 0.71), 6.28)]


static func _drift_wind() -> Vector2:
	return Vector2(ShardSet.WIND.x, ShardSet.WIND.z).normalized()


## How far a drift runs out along `a` (radians about its foot): further on
## its lee, downwind, than into the wind.
static func _drift_out(dd: Array, a: float) -> float:
	var down := Vector2(cos(a), sin(a)).dot(_drift_wind())
	return lerpf(float(dd[4]), float(dd[5]), clampf(down, 0.0, 1.0)) * (0.92 + 0.16 * sin(a * 3.0 + float(dd[6])))


## How high the drift stands over the snow at `d` from its foot, `u` of the
## way out to its edge: heaped against its foot all round, piled up on the
## windward side and drawn out in a tail behind.
static func _drift_bump(dd: Array, d: Vector2, u: float) -> float:
	var w := _drift_wind()
	var rad := float(dd[2])
	var tail := float(dd[5])
	var along := d.dot(w)
	var across := d.dot(Vector2(-w.y, w.x))
	var heap := exp(-pow(d.length() / maxf(0.05, rad * 1.2 + 0.3), 2.0))
	var lee := exp(-pow(across / maxf(0.05, rad * 1.1 + 0.25), 2.0)) * (exp(-maxf(along, 0.0) / maxf(0.1, tail * 0.45)) if along > 0.0 else exp(-pow(along / maxf(0.05, rad * 1.1 + 0.3), 2.0)))
	return float(dd[3]) * maxf(heap * 0.75, lee) * (1.0 - u * u)


## The snow under his feet on the walk: the ground (height) and the drifts at
## the crystals' feet over it, so he walks up over a drift as he crosses it,
## not through it.
func _walk_ground(x: float, z: float) -> float:
	var y := height(x, z)
	var top := 0.0
	for dd in _walk_drifts:
		var d := Vector2(x - float(dd[0]), z - float(dd[1]))
		var far := float(dd[5]) * 1.1
		if d.length_squared() >= far * far:
			continue
		var a := atan2(d.y, d.x)
		var u := d.length() / maxf(0.01, _drift_out(dd, a))
		if u < 1.0:
			top = maxf(top, _drift_bump(dd, d, u) - 0.035)
	return y + top


## The lowest the snow lies within `r` of `p` (a crystal's foot is set to
## it, so on a slope or a drift no side of it stands clear of the snow).
static func _low_ground(p: Vector3, r: float) -> float:
	var lo := height(p.x, p.z)
	for k in 8:
		var a := TAU * k / 8.0
		lo = minf(lo, height(p.x + cos(a) * r, p.z + sin(a) * r))
	return lo


## How many layers deep the ice is looked into, by Gfx.level() (the phone
## link, a phone, a Mac).
const ICE_LAYERS := [1, 2, 3]
static var _ice_mats := {}

## The ice's material: `fresh` for the shards thrown out of the crater (paler,
## lit from within by the fall); shared by every crystal of its kind.
static func ice_material(q: int, fresh: bool) -> ShaderMaterial:
	var key := "%d:%s" % [q, fresh]
	if _ice_mats.has(key):
		return _ice_mats[key]
	var sh := Shader.new()
	sh.code = ICE.replace("ICE_LAYERS", str(ICE_LAYERS[clampi(q, 0, 2)]))
	var m := ShaderMaterial.new()
	m.shader = sh
	if fresh:
		m.set_shader_parameter("deep", Color(0.05, 0.1, 0.18))
		m.set_shader_parameter("ice", Color(0.5, 0.72, 1.0))
		m.set_shader_parameter("inner_k", 1.6)
		m.set_shader_parameter("frost_k", 0.0)
	m.set_shader_parameter("sky_k", _ice_sky)
	_ice_mats[key] = m
	return m


## How much of the torn sky's colour the ice has in it, 0..1 (every crystal,
## the walk's and the duel's: _set_sky_k).
static var _ice_sky := 0.0

static func ice_sky(k: float) -> void:
	_ice_sky = k
	for key in _ice_mats:
		(_ice_mats[key] as ShaderMaterial).set_shader_parameter("sky_k", k)
	for pl in _plume_mats:
		_plume_lit(pl[0], pl[1], k)   # (30 November: the snow off their points with them)


## A cluster of ice crystals, its foot at the origin, `hgt` tall: a prism of
## five or six faces, a little uneven, narrowing a touch and cut to a point;
## and `extra` smaller ones growing out of its foot, leaning away. Flat
## facets (a normal a face). UV: x across a face (0..1), y up the crystal (0
## at its foot, 1 at the point); UV2.y how wide the face is there (1 on the
## prism, narrowing to 0 at the point: the shader's distance to a facet's
## edge), UV2.x the crystal's own random.
## `parts` (an Array, if given) is told each crystal of it: [where it stands
## in the cluster's own frame, how tall, how thick], for what can't be walked
## through (_ice_solid).
static func _crystal_mesh(r: RandomNumberGenerator, hgt: float, rad: float, extra: int, parts = null) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_crystal(st, r, Transform3D.IDENTITY, hgt, rad)
	if parts != null:
		(parts as Array).append([Transform3D.IDENTITY, hgt, rad])
	for k in extra:
		var a := r.randf() * TAU
		var d := Vector3(cos(a), 0.0, sin(a))
		var lean := r.randf_range(0.35, 0.85)
		var b := Basis(Vector3.UP.cross(d).normalized(), lean)
		var h2 := hgt * r.randf_range(0.28, 0.6)
		var o := d * rad * r.randf_range(0.5, 0.95) - Vector3(0, h2 * 0.15, 0)
		var rad2 := rad * r.randf_range(0.4, 0.7)
		_crystal(st, r, Transform3D(b, o), h2, rad2)
		if parts != null:
			(parts as Array).append([Transform3D(b, o), h2, rad2])
	return st.commit()


## The ice he can't walk through (18 November, Gary: "You can walk through the
## icicles at the beginning with Bram"). Until then only the middle crystal
## of each spire stopped him, as a ring round its foot (_spires): the smaller
## crystals leaning out of a spire's foot (as far as three metres out from a
## tall one), the knee-high shards about it and the crater's own had nothing
## to them, and he walked through them. Now every crystal of every cluster
## is solid where it stands, as it leans: on the plan, the line of it from
## its foot up to as high as he is (ICE_HEAD: higher than that he walks
## under it), as thick as it is and half his own width (ICE_BODY).
## Each: [ax, az, bx, bz, radius, middle x, middle z, reach].
const ICE_BODY := 0.3
const ICE_HEAD := 1.95
## How much of a crystal has to stand out of the snow to be in his way (m).
const ICE_SHOWS := 0.06
var _ice: Array = []


## A cluster's crystals (`parts`, _crystal_mesh's) made solid, where the
## cluster stands (`xf`): each one's own line, from under the snow to as high
## as he is, laid on the plan. A leaning one's foot is longer along its lean
## than across it (a round bar cut level is an oval): the line is run on that
## much at both ends. As thick as its widest corner (1.15 of its radius:
## _crystal) and half his width.
func _ice_solid(xf: Transform3D, parts: Array) -> void:
	for part: Array in parts:
		var t: Transform3D = xf * (part[0] as Transform3D)
		var h: float = part[1]
		var rad: float = part[2]
		var p0 := t * Vector3(0.0, -0.3 * h, 0.0)
		var p1 := t * Vector3(0.0, 0.88 * h, 0.0)
		if p1.y < p0.y:
			var sw := p0
			p0 = p1
			p1 = sw
		var g := height(t.origin.x, t.origin.z)
		var lo := g - 0.15
		var hi := g + ICE_HEAD
		if p1.y < lo or p0.y > hi:
			continue
		# (18 November, later: one whose point doesn't show above the snow
		# isn't there to walk into. 25 of them were solid all the same,
		# their lines taken from 15 cm under the snow: he was stopped by
		# nothing he could see.)
		var tip := t * Vector3(0.0, h, 0.0)
		if tip.y + rad * 0.5 < height(tip.x, tip.z) + ICE_SHOWS:
			continue
		var rise := p1.y - p0.y
		var a3 := p0 if rise < 0.0001 else p0.lerp(p1, clampf((lo - p0.y) / rise, 0.0, 1.0))
		var b3 := p1 if rise < 0.0001 else p0.lerp(p1, clampf((hi - p0.y) / rise, 0.0, 1.0))
		var a := Vector2(a3.x, a3.z)
		var b := Vector2(b3.x, b3.z)
		var up := absf((p1 - p0).normalized().y)
		var along := b - a
		if along.length() > 0.001 and up > 0.2:
			var more := along.normalized() * rad * (1.0 / up - 1.0)
			a -= more
			b += more
		var rr := rad * 1.15 + ICE_BODY
		# (and its own line and thickness, for the frost off it: _brush_ice)
		_ice.append([a.x, a.y, b.x, b.y, rr, (a.x + b.x) * 0.5, (a.y + b.y) * 0.5, a.distance_to(b) * 0.5 + rr, a3, b3, rad, p0, p1])


## A step from `from` to `to` (on the plan), kept out of the ice: stopped at
## a crystal's side, and so sliding round it. Stood inside one already (a
## scene put him there: the bowl's own shards lie where he kneels), he's
## never thrown out of it, only kept from going further in. Where two
## crystals stand together, being put out of one can put him into the other:
## it's done twice over, and if he'd still end further into any of them than
## he was, the step isn't taken (he stops, as at a wall; he was squeezed on
## through the corners between them a little a frame).
func _off_ice(from: Vector3, to: Vector3) -> Vector3:
	var p := _ice_pass(from, _ice_pass(from, to))
	for c: Array in _ice:
		var reach: float = c[7]
		if absf(p.x - float(c[5])) > reach or absf(p.z - float(c[6])) > reach:
			continue
		var d := _ice_off(c, p)
		if d < float(c[4]) - 0.002 and d < _ice_off(c, from) - 0.002:
			return from
	return p


## (18 November, Gary's yes: "Ice: a puff of frost when Bram brushes an
## icicle.") A step that the ice turned aside or stopped (`want` isn't where
## he `got` to) shakes the rime off the crystal he's against: a small puff
## of it from the crystal's side where his arm is, thrown out towards him
## and falling (_frost_puff), no oftener than FROST_EVERY while he keeps
## pushing along it. Nothing off ice he only walks near.
const FROST_EVERY := 0.32
## How bright a fleck of it is (the flecks are added to the picture).
const FROST_GLINT := 0.42
const FROST_TOUCH := 0.03
var _frost_wait := 0.0
## How many there have been, and where the last was (the tests read them).
var frost_puffs := 0
var frost_at := Vector3.ZERO

func _brush_ice(want: Vector3, got: Vector3, delta: float) -> void:
	_frost_wait = maxf(0.0, _frost_wait - delta)
	if _frost_wait > 0.0 or Vector2(want.x - got.x, want.z - got.z).length() < 0.003:
		return
	var best: Array = []
	var near := FROST_TOUCH
	for c: Array in _ice:
		var reach: float = c[7]
		if absf(got.x - float(c[5])) > reach + FROST_TOUCH or absf(got.z - float(c[6])) > reach + FROST_TOUCH:
			continue
		var d := _ice_off(c, got) - float(c[4])
		if d < near:
			near = d
			best = c
	if best.is_empty():
		return
	_frost_wait = FROST_EVERY
	# on the crystal at the height of his arm (or its tip, a short one), on
	# the side he's on
	var a3: Vector3 = best[8]
	var b3: Vector3 = best[9]
	var y := clampf(height(got.x, got.z) + _rng.randf_range(0.8, 1.25), a3.y + 0.05, maxf(a3.y + 0.05, b3.y))
	var on := a3.lerp(b3, clampf((y - a3.y) / maxf(0.001, b3.y - a3.y), 0.0, 1.0))
	var out := Vector3(got.x - on.x, 0.0, got.z - on.z)
	out = out.normalized() if out.length() > 0.001 else Vector3.RIGHT
	# (as thick as the crystal is there: a prism to seven tenths of its
	# height, then cut to its point; _crystal)
	var p0: Vector3 = best[11]
	var p1: Vector3 = best[12]
	var u := -0.3 + 1.18 * clampf((y - p0.y) / maxf(0.001, p1.y - p0.y), 0.0, 1.0)
	var thick := float(best[10]) * 0.9 * (1.0 if u <= 0.7 else maxf(0.0, (1.0 - u) / 0.3))
	frost_at = Vector3(on.x, y, on.z) + out * thick
	frost_puffs += 1
	_frost_puff(frost_at, out)


## A puff of rime: a couple of dozen soft flecks thrown out from `at` the
## way `out` and a little up, slowing in the air and falling, gone in a
## second. (One at a time is made and freed: three a second at most.)
func _frost_puff(at: Vector3, out: Vector3, warm := false) -> GPUParticles3D:
	if not is_instance_valid(_set):
		return null
	var sp := GPUParticles3D.new()
	sp.name = "Frost"
	sp.amount = [9, 14, 22][clampi(quality, 0, 2)]
	sp.lifetime = 1.1
	sp.one_shot = not warm
	sp.explosiveness = 0.85
	sp.randomness = 0.6
	var pm := ParticleProcessMaterial.new()
	# (fine flecks over a hand's breadth of the crystal, each faint: laid
	# one on another in one place they made a ball of light, FROST_GLINT)
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.16
	pm.direction = (out + Vector3(0, 0.5, 0)).normalized()
	pm.spread = 62.0
	pm.initial_velocity_min = 0.5
	pm.initial_velocity_max = 2.0
	pm.damping_min = 1.8
	pm.damping_max = 3.0
	pm.gravity = Vector3(0, -1.7, 0)
	pm.scale_min = 0.018
	pm.scale_max = 0.055
	pm.color = Color(0.62, 0.78, 1.0) * FROST_GLINT
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1))
	fade.set_color(1, Color(0, 0, 0))
	fade.add_point(0.35, Color(0.8, 0.8, 0.8))
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	pm.color_ramp = ramp
	sp.process_material = pm
	var q := QuadMesh.new()
	var qm := StandardMaterial3D.new()
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	qm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	qm.disable_fog = true   # (fog added over an added quad lights its whole square)
	qm.albedo_texture = _soft_dot()
	qm.vertex_color_use_as_albedo = true
	q.material = qm
	q.size = Vector2(0.6, 0.6)
	sp.draw_pass_1 = q
	_set.add_child(sp)
	sp.position = at
	sp.emitting = true
	if not warm:
		get_tree().create_timer(1.6, false).timeout.connect(func() -> void:
			if is_instance_valid(sp):
				sp.queue_free())
	return sp


## How far a place is from a crystal's line on the plan.
func _ice_off(c: Array, at: Vector3) -> float:
	var a := Vector2(c[0], c[1])
	var ab := Vector2(c[2], c[3]) - a
	var q := Vector2(at.x, at.z)
	return q.distance_to(a + ab * clampf((q - a).dot(ab) / maxf(ab.length_squared(), 0.000001), 0.0, 1.0))


## `to` put out of each crystal in turn (no further out of one than `from` was).
func _ice_pass(from: Vector3, to: Vector3) -> Vector3:
	for c: Array in _ice:
		var reach: float = c[7]
		if absf(to.x - float(c[5])) > reach or absf(to.z - float(c[6])) > reach:
			continue
		var a := Vector2(c[0], c[1])
		var ab := Vector2(c[2], c[3]) - a
		var l2 := maxf(ab.length_squared(), 0.000001)
		var q := Vector2(to.x, to.z)
		var near := a + ab * clampf((q - a).dot(ab) / l2, 0.0, 1.0)
		var d := q - near
		var keep: float = c[4]
		if d.length() >= keep:
			continue
		var f := Vector2(from.x, from.z)
		var was := f.distance_to(a + ab * clampf((f - a).dot(ab) / l2, 0.0, 1.0))
		if was < keep:
			keep = was
			if d.length() >= keep:
				continue
		if d.length() < 0.001:
			d = f - near
		if d.length() < 0.001:
			continue
		var out := near + d.normalized() * keep
		to.x = out.x
		to.z = out.y
	return to


static func _crystal(st: SurfaceTool, r: RandomNumberGenerator, xf: Transform3D, hgt: float, rad: float) -> void:
	var n := 6 if r.randf() < 0.7 else 5
	var body := hgt * r.randf_range(0.62, 0.8)
	var rnd := r.randf()
	var bot: Array = []
	var top: Array = []
	var a0 := r.randf() * TAU
	for i in n:
		var a := a0 + TAU * float(i) / n + r.randf_range(-0.12, 0.12)
		var rr := rad * r.randf_range(0.82, 1.15)
		# (its foot runs on below the snow, so a lean never lifts it clear)
		bot.append(Vector3(cos(a) * rr, -hgt * 0.3, sin(a) * rr))
		var rt := rr * r.randf_range(0.8, 0.95)
		top.append(Vector3(cos(a) * rt, body, sin(a) * rt))
	var apex := Vector3(r.randf_range(-0.2, 0.2) * rad, hgt, r.randf_range(-0.2, 0.2) * rad)
	var vt := body / hgt
	for i in n:
		var j := (i + 1) % n
		var mid := ((bot[i] as Vector3) + (bot[j] as Vector3)) * 0.5
		var out := Vector3(mid.x, 0.0, mid.z)
		_tri(st, xf, out, [bot[i], top[i], top[j]], [Vector2(0, 0), Vector2(0, vt), Vector2(1, vt)], [1.0, 1.0, 1.0], rnd)
		_tri(st, xf, out, [bot[i], top[j], bot[j]], [Vector2(0, 0), Vector2(1, vt), Vector2(1, 0)], [1.0, 1.0, 1.0], rnd)
		var tm := ((top[i] as Vector3) + (top[j] as Vector3)) * 0.5
		var out2 := Vector3(tm.x, (hgt - body) * 0.3, tm.z)
		_tri(st, xf, out2, [top[i], apex, top[j]], [Vector2(0, vt), Vector2(0.5, 1), Vector2(1, vt)], [1.0, 0.0, 1.0], rnd)


## One flat-shaded triangle, wound so its face points along `out` (Godot's
## front faces are clockwise).
static func _tri(st: SurfaceTool, xf: Transform3D, out: Vector3, p: Array, uv: Array, w: Array, rnd: float) -> void:
	var a: Vector3 = xf * (p[0] as Vector3)
	var b: Vector3 = xf * (p[1] as Vector3)
	var c: Vector3 = xf * (p[2] as Vector3)
	var nrm := (b - a).cross(c - a)
	var o := xf.basis * out
	# (counter-clockwise from outside makes this point out: turn it round)
	var order := [0, 2, 1] if nrm.dot(o) > 0.0 else [0, 1, 2]
	nrm = nrm.normalized() if nrm.dot(o) > 0.0 else -nrm.normalized()
	var pts := [a, b, c]
	for k in order:
		st.set_normal(nrm)
		st.set_uv(uv[k])
		st.set_uv2(Vector2(rnd, float(w[k])))
		st.add_vertex(pts[k])


## The storm's other layers (ShardSet.storm, made in _build_set): sheets of
## snow torn along the ground, and big soft flakes close to the camera.
var _blown: GPUParticles3D
var _near_snow: GPUParticles3D


## Light rising off the child in the crater, so it's seen from the rim: a
## soft beacon of light over it and a slow rise of sparks (on until he
## kneels to it).
## (6 December, the critic's sign-off review, 6: from the rim and on the way
## down it read as a stack of soft white balls, like cotton wool or steam,
## not a light. One soft glow now, and a few small motes lifting slowly off
## it: BEACON_MOTES of them, from 20/36/56, a third the size, half as fast.)
## (And its 5: in the look down from the rim, as Morrowen names the child,
## the child was a dark speck in a stack of white. The glow is let down to a
## soft pool for the look, BEACON_LOOK of itself, so the bundle and its face
## read, and comes back up as he walks down to it: _beacon_k.)
var _beacon: Node3D
const BEACON_SHAFT := Color(0.2, 0.24, 0.37, 1.0)
const BEACON_MOTES := [8, 12, 16]
## (the motes' sizes, of the half-metre quad: 5 to 11 cm, soft)
const BEACON_MOTE_SCALE := Vector2(0.1, 0.22)
const BEACON_LOOK := 0.3
var _beacon_shaft: StandardMaterial3D
var _beacon_sparks: GPUParticles3D
static var beacon_low_for_look := true
var _beacon_k := 1.0:
	set(v):
		_beacon_k = v
		if _beacon_shaft != null:
			_beacon_shaft.albedo_color = BEACON_SHAFT * Color(v, v, v, 1.0)
		if is_instance_valid(_beacon_sparks):
			_beacon_sparks.amount_ratio = clampf(v, 0.05, 1.0)

func _child_beacon(on: bool) -> void:
	if not on:
		if _beacon != null and is_instance_valid(_beacon):
			var tw := create_tween()
			tw.tween_property(_beacon, "scale", Vector3(0.01, 1.0, 0.01), 0.8)
			tw.tween_callback(_beacon.queue_free)
			_beacon = null
		return
	if _beacon != null:
		return
	_beacon = Node3D.new()
	_beacon.position = _baby.position
	_set.add_child(_beacon)
	# the shaft: a tall soft quad, drawn as light, turned to the camera
	var mi := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.8, 3.6)
	mi.mesh = qm
	var bm := StandardMaterial3D.new()
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	bm.disable_fog = true   # (fog added over an added quad lights its whole square)
	bm.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	bm.albedo_texture = _beam_tex()
	bm.albedo_color = BEACON_SHAFT
	mi.material_override = bm
	_beacon_shaft = bm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position.y = 1.7
	_beacon.add_child(mi)
	var sp := GPUParticles3D.new()
	sp.amount = BEACON_MOTES[clampi(quality, 0, 2)]
	sp.lifetime = 4.0
	sp.preprocess = 4.0
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.45
	pm.direction = Vector3.UP
	pm.spread = 18.0
	pm.initial_velocity_min = 0.25
	pm.initial_velocity_max = 0.6
	pm.gravity = Vector3.ZERO
	pm.scale_min = BEACON_MOTE_SCALE.x
	pm.scale_max = BEACON_MOTE_SCALE.y
	pm.color = Color(0.85, 0.9, 1.0, 0.8)
	var cr := Curve.new()
	cr.add_point(Vector2(0, 0.0))
	cr.add_point(Vector2(0.2, 1.0))
	cr.add_point(Vector2(1, 0.0))
	var ct := CurveTexture.new()
	ct.curve = cr
	pm.alpha_curve = ct
	sp.process_material = pm
	var q := QuadMesh.new()
	var qm2 := StandardMaterial3D.new()
	qm2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm2.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	# (6 December: without this a particle's scale is lost in the
	# billboarding, and every mote was drawn the quad's full half metre: the
	# critic's "stack of soft white balls" over the child was its motes.
	# The breath, the impact sparks and others are the same, drawn at their
	# quads' sizes, and look as Gary has seen them: left so.)
	qm2.billboard_keep_scale = true
	qm2.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	qm2.disable_fog = true   # (fog added over an added quad lights its whole square)
	qm2.albedo_texture = _soft_dot()
	qm2.vertex_color_use_as_albedo = true
	q.material = qm2
	q.size = Vector2(0.5, 0.5)
	sp.draw_pass_1 = q
	sp.position.y = 0.1
	_beacon.add_child(sp)
	sp.emitting = true
	_beacon_sparks = sp
	# a brighter glow on it than its mark gives by itself
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.8, 0.86, 1.0)
	glow.light_energy = 0.9
	glow.omni_range = 2.6
	glow.position.y = 0.6
	_beacon.add_child(glow)


static var _beam: GradientTexture2D

## A soft shaft of light: bright along the middle, fading out to its sides
## and off at its top.
static func _beam_tex() -> Texture2D:
	if _beam == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(0, 0, 0, 0))
		_beam = GradientTexture2D.new()
		_beam.gradient = g
		_beam.width = 64
		_beam.height = 128
		_beam.fill = GradientTexture2D.FILL_RADIAL
		_beam.fill_from = Vector2(0.5, 0.95)
		_beam.fill_to = Vector2(0.5, 0.1)
	return _beam


## Shards of white glass thrown out of the crater, pointing away from it.
## (6 November: crystals of the fresh ice, ice_material(fresh), lit from
## within by the fall, the nearer the middle the brighter; a few bigger ones
## round the lip. Kept clear of the child and of where Bram kneels.)
func _build_crater_shards() -> void:
	var m := ice_material(quality, true)
	var r := RandomNumberGenerator.new()
	r.seed = 5
	var n: int = [22, 30, 36][clampi(quality, 0, 2)]
	for i in n:
		var ang := r.randf() * TAU
		var d := r.randf_range(1.6, CRATER_R + 1.4)
		var p := CRATER + Vector3(cos(ang), 0, sin(ang)) * d
		var hgt := r.randf_range(0.25, 0.8) if d < CRATER_R - 1.0 else r.randf_range(0.5, 1.5)
		var mi := MeshInstance3D.new()
		mi.name = "CraterShard%d" % i
		var parts: Array = []
		mi.mesh = _crystal_mesh(r, hgt, hgt * r.randf_range(0.1, 0.15), r.randi_range(0, 2), parts)
		mi.material_override = m
		mi.set_instance_shader_parameter("seed", r.randf() * 10.0)
		mi.set_instance_shader_parameter("glow", lerpf(1.6, 0.8, d / (CRATER_R + 1.4)))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = p + Vector3(0, _low_ground(p, hgt * 0.4) - 0.04, 0)
		var out := Vector3(cos(ang), 0, sin(ang))
		# leaning out of the bowl, away from where it struck
		var up := (Vector3.UP * 0.75 + out * 0.65).normalized()
		var side := out.cross(Vector3.UP).normalized()
		mi.basis = Basis(side, up, side.cross(up)) * Basis(Vector3.UP, r.randf() * TAU)
		_set.add_child(mi)
		_ice_solid(mi.transform, parts)


## The child: a bundle of grey wool, a small face, and on the right side of
## its neck the ash-grey mark, glowing faintly through the wool (SealMark's
## painting). (28 November, Gary's "1 fix that": it was over the heart; the
## grown hero's is on the right side of his neck, and it's the same mark.)
static var wool_bundle := true
const WOOL_SHINE := 0.2

func _make_baby() -> Node3D:
	var root := Node3D.new()
	root.name = "Child"
	if ResourceLoader.exists(BABY_MODEL):
		# Gary's model (4 November, Tripo3D, slimmed and laid along z by
		# tools/slim_glb.py: head to -z, face up), about 0.5 m long, with the
		# mark laid on the blanket at the side of the neck (28 November; over the heart until then)
		# (30 November: his remake, Smart Mesh, one closed bundle of cream
		# wool tied with a leather cord, a knitted cap; slim_glb.py --keep)
		var m := (load(BABY_MODEL) as PackedScene).instantiate() as Node3D
		root.add_child(m)
		var aabb := DuelField3D._merged_aabb(m)
		# (30 November: no thicker than BABY_GIRTH across, as well as no
		# longer than half a metre. Gary's new bundle is plumper for its
		# length than the first, 0.29 by 0.28 m at half a metre long, and in
		# Bram's hands and arm it went 3 to 5 cm into his coat; at the first
		# one's girth it's 0.42 m long, still a newborn's)
		var k := minf(0.5 / maxf(0.01, maxf(aabb.size.z, maxf(aabb.size.x, aabb.size.y))),
			BABY_GIRTH / maxf(0.01, maxf(aabb.size.x, aabb.size.y)))
		m.scale = Vector3.ONE * k
		m.position = -aabb.get_center() * k
		# (6 December, Gary's yes to the critic's 33: on the ground by his boot
		# it read as a silver helmet. The model came from the 3D tool marked as
		# metal (metallic 1 over its map), so the child's cold light shone off
		# it as off steel. Wool: no metal, no shine)
		if wool_bundle:
			for mi_w in m.find_children("*", "MeshInstance3D", true, false):
				var mw := mi_w as MeshInstance3D
				for si in mw.mesh.get_surface_count():
					var mat_w := mw.get_active_material(si)
					if mat_w is BaseMaterial3D:
						var wl := (mat_w as BaseMaterial3D).duplicate() as BaseMaterial3D
						wl.metallic = 0.0
						wl.metallic_texture = null
						wl.metallic_specular = WOOL_SHINE
						wl.roughness = 1.0
						wl.roughness_texture = null   # (its map had glossy patches: shine off wool)
						mw.set_surface_override_material(si, wl)
		# (29 November, Gary: "Baby in grams hands looks all weird with lines
		# going through it". Tripo made the bundle as patches of cloth laid
		# edge to edge with hairline gaps between them, 11,619 open edges in
		# 30,000 triangles, and through every gap the dark behind it showed:
		# black cracks all over the blanket. A second copy of it a shade
		# smaller sits just inside it, so through a gap is the same wool, an
		# instant further in; and every face is drawn both sides.)
		if fill_cracks:
			var inner := (load(BABY_MODEL) as PackedScene).instantiate() as Node3D
			inner.name = "Lining"
			root.add_child(inner)
			inner.scale = Vector3.ONE * k * BABY_LINING
			inner.position = -aabb.get_center() * k * BABY_LINING
			for g in inner.find_children("*", "GeometryInstance3D", true, false):
				(g as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for mesh_i in m.find_children("*", "MeshInstance3D", true, false) + inner.find_children("*", "MeshInstance3D", true, false):
				var mi_b := mesh_i as MeshInstance3D
				for si in mi_b.mesh.get_surface_count():
					var mat := mi_b.get_active_material(si)
					if mat is BaseMaterial3D:
						var two := (mat as BaseMaterial3D).duplicate() as BaseMaterial3D
						two.cull_mode = BaseMaterial3D.CULL_DISABLED
						mi_b.set_surface_override_material(si, two)
		var mark := MeshInstance3D.new()
		mark.name = "Mark"
		var mm := StandardMaterial3D.new()
		mm.albedo_texture = SealMark.texture()
		mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mm.albedo_color = SealMark.ASH
		mm.emission_enabled = true
		mm.emission = Color(0.75, 0.75, 0.8)
		mm.emission_energy_multiplier = 0.8
		mm.emission_texture = SealMark.texture()
		mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mm.cull_mode = BaseMaterial3D.CULL_DISABLED
		mark.material_override = mm
		mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# on the top of the bundle, a little towards the head
		# (24 November, Gary: "the baby's sigil is floating above him rather
		# then on him". It was a flat square set 4 mm over the bundle's highest
		# point, wherever that was: the bundle is highest over its legs, and
		# where the mark is, over the heart, the wool is 2.4 cm lower and
		# falls away to either side, so it hung in the air over him. Now it's
		# a patch laid on the wool itself, MARK_LIFT over it, following its
		# folds: _mark_patch. `flat_mark`: the square, the tests' before.)
		if flat_mark:
			var mq := QuadMesh.new()
			mq.size = Vector2(MARK_ON, MARK_ON)
			mark.mesh = mq
			mark.rotation_degrees = Vector3(-90, 0, 0)
			mark.position = Vector3(MARK_X, aabb.size.y * k * 0.5 + 0.004, MARK_Z)
		else:
			mark.mesh = _mark_patch(m, root, Vector2(MARK_X, MARK_Z), MARK_ON, aabb.size.y * k * 0.5)
		root.add_child(mark)
		var glow := OmniLight3D.new()
		glow.light_color = Color(0.85, 0.85, 0.9)
		glow.light_energy = 0.5
		glow.omni_range = 0.9
		glow.position = Vector3(0, 0.2, -0.1)
		glow.name = "MarkGlow"
		root.add_child(glow)
		_lay_snow(root, _tops_of(m, root))
		return root
	var wool := StandardMaterial3D.new()
	var nt := NoiseTexture2D.new()
	nt.width = 128
	nt.height = 128
	nt.seamless = true
	var fn := FastNoiseLite.new()
	fn.frequency = 0.09
	nt.noise = fn
	var g := Gradient.new()
	g.set_color(0, Color(0.5, 0.47, 0.42))
	g.set_color(1, Color(0.74, 0.7, 0.62))
	nt.color_ramp = g
	wool.albedo_texture = nt
	wool.roughness = 1.0
	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.11
	cap.height = 0.5
	body.mesh = cap
	body.material_override = wool
	body.rotation_degrees = Vector3(90, 0, 0)
	root.add_child(body)
	var hood := MeshInstance3D.new()
	var hs := SphereMesh.new()
	hs.radius = 0.1
	hs.height = 0.2
	hood.mesh = hs
	hood.material_override = wool
	hood.position = Vector3(0, 0.02, -0.2)
	hood.scale = Vector3(1.05, 1.0, 0.9)
	root.add_child(hood)
	var face := MeshInstance3D.new()
	var fs := SphereMesh.new()
	fs.radius = 0.06
	fs.height = 0.12
	face.mesh = fs
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.86, 0.68, 0.6)
	skin.roughness = 0.7
	if quality >= 2:
		skin.subsurf_scatter_enabled = true
		skin.subsurf_scatter_strength = 0.4
	face.material_override = skin
	face.position = Vector3(0, 0.06, -0.19)
	root.add_child(face)
	var mark := MeshInstance3D.new()
	var mq := QuadMesh.new()
	mq.size = Vector2(MARK_ON, MARK_ON)
	mark.mesh = mq
	var mm := StandardMaterial3D.new()
	mm.albedo_texture = SealMark.texture()
	mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mm.albedo_color = SealMark.ASH
	mm.emission_enabled = true
	mm.emission = Color(0.75, 0.75, 0.8)
	mm.emission_energy_multiplier = 0.8
	mm.emission_texture = SealMark.texture()
	mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mark.material_override = mm
	mark.rotation_degrees = Vector3(-90, 0, 0)
	mark.position = Vector3(MARK_X, 0.1, -0.12)   # (the drawn face is further up: its neck)
	root.add_child(mark)
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.85, 0.85, 0.9)
	glow.light_energy = 0.5
	glow.omni_range = 0.9
	glow.position = Vector3(0, 0.2, -0.1)
	glow.name = "MarkGlow"
	root.add_child(glow)
	# (the drawn bundle's top: the capsule's, 11 cm over its axis, rounding
	# down at its ends)
	var tops := PackedVector3Array()
	for iz in 13:
		var z := -0.24 + iz * 0.04
		for ix in 5:
			var x := -0.08 + ix * 0.04
			var r2 := 0.11 * 0.11 - x * x
			var over := maxf(0.0, absf(z) - 0.14)
			tops.append(Vector3(x, sqrt(maxf(0.0, r2 - over * over)), z))
	_lay_snow(root, tops)
	return root


## The bundle's lining (29 November, _make_baby): a copy of it this much of
## its size, just inside it, so its hairline gaps show wool. `fill_cracks`
## false: as it was (the tests' before).
## (30 November: off. Gary's new bundle is one closed piece, and stills of
## it with the lining and without are the same; it would only draw the child
## twice. Kept for a model with open seams.)
const BABY_LINING := 0.975
## The most the child's bundle may be across (m): the first bundle's girth,
## which Bram's hands and arms are set to hold (_make_baby).
const BABY_GIRTH := 0.243
static var fill_cracks := false

## The mark on the child's blanket: how big (m), where on the bundle (its
## own frame: x across, -x the child's right as it lies face up, head to -z),
## and how far over the wool it's laid. (28 November: on the right side of
## the neck, just under the jaw, where the wool lies flat to within a
## centimetre; it was 6 cm across at (0, -0.09), seeking the flattest place
## down to the heart. A baby's neck is narrow: 3.6 cm.)
## (30 November, Gary's new bundle, one closed piece, sized by BABY_GIRTH:
## its chin is 9.5 cm from the middle, so at -0.07 the mark lay on the wool
## under the chin, on the chest; moved up to the side of the neck under the
## jaw, where the blanket's rolled edge comes round.)
const MARK_ON := 0.036
const MARK_X := -0.039
const MARK_Z := -0.084
const MARK_LIFT := 0.0022
static var flat_mark := false
## How far over the wool the mark's highest and lowest points lie (m; the
## tests read them: MARK_LIFT each when it's laid on it).
static var mark_gap := Vector2.ZERO

## A square patch `size` across laid on the top of the model `m` at `at`
## (x and z, in `root`'s frame), following its shape: a grid of MARK_GRID
## squares a side, each corner set on the highest of the model's own points
## about it (and smoothed once with its neighbours, so a stray point doesn't
## stand up as a spike), MARK_LIFT over it. The mark's picture is laid across
## it as it was across the flat square (its top towards the head, -z).
## `flat_y`: where a corner goes that has none of the model under it.
const MARK_GRID := 12
## How far from where it's asked for the flattest place is looked for (m),
## and where the mark was laid (x and z in the bundle's frame; the tests').
## (28 November: a centimetre each way now, so it stays on the neck; it was
## 8 cm, and went down to the heart)
const MARK_SEEK := 0.01
static var mark_at := Vector2.ZERO

static func _mark_patch(m: Node3D, root: Node3D, at: Vector2, size: float, flat_y: float) -> Mesh:
	var half := size * 0.5
	var cell := size / MARK_GRID
	var reach := half + cell * 2.0 + MARK_SEEK
	# the model's points under and about the patch, in root's frame
	var near := PackedVector3Array()
	for n in m.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		var xf := Transform3D.IDENTITY
		var q: Node = mi
		while q != null and q != root:
			if q is Node3D:
				xf = (q as Node3D).transform * xf
			q = q.get_parent()
		for si in mi.mesh.get_surface_count():
			var vs: PackedVector3Array = mi.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]
			for v in vs:
				var p := xf * v
				if absf(p.x - at.x) < reach and absf(p.z - at.y) < reach and p.y > 0.0:
					near.append(p)
	# the flattest place for it within MARK_SEEK of `at`: where it was first
	# asked for, over the heart, the hood's edge crossed under it on Gary's
	# bundle, a fold 1.5 cm deep, and a mark laid across that was bent in two
	# (on the neck now, 28 November, where the wool under the jaw is flat). The wool's height is
	# read off in centimetre squares, and each place is judged by how far its
	# highest square stands over its lowest, a place nearer `at` preferred.
	var sq := 0.01
	var bins := {}
	for p in near:
		var key := Vector2i(floori(p.x / sq), floori(p.z / sq))
		if not bins.has(key) or p.y > float(bins[key]):
			bins[key] = p.y
	var best := at
	var best_cost := INF
	var span := ceili(half / sq)
	var seek := roundi(MARK_SEEK / sq)
	for cz in range(-seek, seek + 1):
		for cx in range(-seek, seek + 1):
			var c := at + Vector2(cx, cz) * sq
			var lo_y := INF
			var hi_y := -INF
			var got := 0
			for dz in range(-span, span + 1):
				for dx in range(-span, span + 1):
					var key := Vector2i(floori(c.x / sq) + dx, floori(c.y / sq) + dz)
					if bins.has(key):
						got += 1
						lo_y = minf(lo_y, float(bins[key]))
						hi_y = maxf(hi_y, float(bins[key]))
			if got < (span * 2 + 1) * (span * 2 + 1):
				continue   # (off the bundle's edge)
			var cost := (hi_y - lo_y) + 0.12 * Vector2(cx, cz).length() * sq
			if cost < best_cost:
				best_cost = cost
				best = c
	at = best
	mark_at = at
	var n1 := MARK_GRID + 1
	var hs := PackedFloat32Array()
	hs.resize(n1 * n1)
	var r2 := (cell * 1.25) * (cell * 1.25)
	for iz in n1:
		for ix in n1:
			var x := at.x - half + cell * ix
			var z := at.y - half + cell * iz
			var top := -INF
			for p in near:
				var dx := p.x - x
				var dz := p.z - z
				if dx * dx + dz * dz < r2 and p.y > top:
					top = p.y
			hs[iz * n1 + ix] = top
	# a corner with nothing under it takes its neighbours' (or the flat height)
	for pass_i in 3:
		for i in hs.size():
			if hs[i] > -1000.0:
				continue
			var sum := 0.0
			var cnt := 0
			for d in [-1, 1, -n1, n1]:
				var j: int = i + d
				if j >= 0 and j < hs.size() and hs[j] > -1000.0 and (absi(d) != 1 or j / n1 == i / n1):
					sum += hs[j]
					cnt += 1
			if cnt > 0:
				hs[i] = sum / cnt
	for i in hs.size():
		if hs[i] <= -1000.0:
			hs[i] = flat_y
	# smoothed once: never under the wool it was measured on
	var sm := hs.duplicate()
	for iz in n1:
		for ix in n1:
			var sum := 0.0
			var cnt := 0
			for dz in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					var jx: int = ix + dx
					var jz: int = iz + dz
					if jx >= 0 and jx < n1 and jz >= 0 and jz < n1:
						sum += hs[jz * n1 + jx]
						cnt += 1
			sm[iz * n1 + ix] = maxf(hs[iz * n1 + ix], sum / cnt)
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	var lo := INF
	var hi := -INF
	for iz in n1:
		for ix in n1:
			verts.append(Vector3(at.x - half + cell * ix, sm[iz * n1 + ix] + MARK_LIFT, at.y - half + cell * iz))
			uvs.append(Vector2(float(ix) / MARK_GRID, float(iz) / MARK_GRID))
			lo = minf(lo, sm[iz * n1 + ix] - hs[iz * n1 + ix])
			hi = maxf(hi, sm[iz * n1 + ix] - hs[iz * n1 + ix])
	mark_gap = Vector2(lo + MARK_LIFT, hi + MARK_LIFT)
	for iz in MARK_GRID:
		for ix in MARK_GRID:
			var a := iz * n1 + ix
			idx.append_array([a, a + 1, a + n1, a + 1, a + n1 + 1, a + n1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


## The snow that's settled on the child while it lay there (12 November,
## Gary's yes to "Bram brushes the snow off the baby's blanket before lifting
## him"): a few flat drifts on the blanket's top, over the body and legs (the
## face and the mark on the neck left clear), each resting on the blanket
## where it is (tops: points on its top in the bundle's frame). Brushed off by
## his hand before he lifts it (_brush_snow).
## (a seeded scatter of small lumps, sunk a little into the wool so they read
## as snow lying in it rather than discs on it: SNOW_LUMPS of them between
## SNOW_FROM and SNOW_TO along it, the head's end left clear)
const SNOW_LUMPS := 12
const SNOW_FROM := -0.01
const SNOW_TO := 0.21
const SNOW_BUMP := 0.008
## (6 December, the critic's 33: twelve lumps in a row down its top read as
## white studs. `snow_dusting`: more and smaller, flatter, spread wider and
## not in a line, a dusting lying in the wool)
static var snow_dusting := true
const DUST_LUMPS := 30
const DUST_R := Vector2(0.006, 0.013)
const DUST_ACROSS := 0.075

func _lay_snow(root: Node3D, tops: PackedVector3Array) -> void:
	var cover := Node3D.new()
	cover.name = "SnowCover"
	root.add_child(cover)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.9, 0.92, 0.97)
	mat.roughness = 0.95
	var lump := SphereMesh.new()
	lump.radius = 1.0
	lump.height = 2.0
	lump.radial_segments = 12
	lump.rings = 6
	var rng := RandomNumberGenerator.new()
	rng.seed = 1211
	var lumps := DUST_LUMPS if snow_dusting else SNOW_LUMPS
	for i in lumps:
		var z := lerpf(SNOW_FROM, SNOW_TO, (i + rng.randf()) / lumps) if not snow_dusting else rng.randf_range(SNOW_FROM, SNOW_TO)
		var x := rng.randf_range(-DUST_ACROSS, DUST_ACROSS) if snow_dusting else rng.randf_range(-0.045, 0.045)
		var r := rng.randf_range(DUST_R.x, DUST_R.y) if snow_dusting else rng.randf_range(0.02, 0.034)
		# the highest point of the blanket under it
		# (30 November: Gary's new bundle has a leather cord tied in a bow
		# round its middle, standing up to 4 cm off the wool, and lumps laid
		# on its highest point sat on the bow's loops in the air. Snow doesn't
		# lie on a cord: where a few points stand well over the rest under
		# the lump, SNOW_BUMP over the ones a fifth of the way down, it's left)
		var under := PackedFloat32Array()
		var near_r := maxf(r * 0.8, 0.02) if snow_dusting else r * 0.8
		for t in tops:
			if t.y > 0.0 and Vector2(t.x - x, t.z - z).length() < near_r:
				under.append(t.y)   # (its upper half: tops has the underside too)
		if under.is_empty():
			continue
		under.sort()
		var y := under[under.size() - 1]
		if y - under[int((under.size() - 1) * 0.8)] > SNOW_BUMP:
			continue
		var mi := MeshInstance3D.new()
		mi.mesh = lump
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.scale = Vector3(r * rng.randf_range(0.8, 1.3), r * (rng.randf_range(0.22, 0.32) if snow_dusting else rng.randf_range(0.35, 0.5)), r * rng.randf_range(0.9, 1.5))
		mi.rotation.y = rng.randf() * TAU
		mi.position = Vector3(x, y - r * 0.25, z)
		cover.add_child(mi)


## Points on the top of a model, in root's frame (every few vertices).
static func _tops_of(m: Node3D, root: Node3D) -> PackedVector3Array:
	var pts := PackedVector3Array()
	var inv := root.global_transform.affine_inverse() if root.is_inside_tree() else Transform3D.IDENTITY
	for n in m.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		# (root isn't in the tree yet: each mesh's place in it by its parents)
		var xf := Transform3D.IDENTITY
		var q: Node = mi
		while q != null and q != root:
			if q is Node3D:
				xf = (q as Node3D).transform * xf
			q = q.get_parent()
		if root.is_inside_tree():
			xf = inv * mi.global_transform
		for si in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(si)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var step := maxi(1, vs.size() / 4000)
			for i in range(0, vs.size(), step):
				pts.append(xf * vs[i])
	return pts


## Twenty years ago he wasn't an innkeeper: a heavy travelling coat of dark
## wool over him, collar up, to the knee, open at the front (the child goes
## inside it). Worn on his upper back so it moves with him. Drawn here until
## Gary's Bram-in-his-coat model (assets/models/characters/bram_coat.glb,
## used whole in place of bram.glb when it exists) comes.
## His feet put on the snow where it slopes (SlopeFeet): made once he's in
## the scene, first among what's done to his bones after his posture.
## `slope_feet` false leaves his feet as his clip has them (the tests' before).
static var slope_feet := true
var _slope: SlopeFeet

func _slope_bram() -> void:
	if not slope_feet or not (_bram is Figure3D) or (_bram as Figure3D)._skel == null:
		return
	var sk := (_bram as Figure3D)._skel
	var sf := SlopeFeet.new()
	sf.name = "SlopeFeet"
	if not sf.setup(sk):
		sf.free()
		return
	sf.body = _bram
	sf.ground = _walk_ground
	sk.add_child(sf)
	var at := 1 if sk.has_node("Posture") else 0
	sk.move_child(sf, at)
	if sk.has_node("Posture"):
		sk.move_child(sk.get_node("Posture"), 0)
	_slope = sf


func _dress_bram() -> void:
	if not (_bram is Figure3D):
		return
	var fig := _bram as Figure3D
	if fig.model == null or String(fig._model_name) == "bram_coat":
		return
	var sk := fig.model.find_child("Skeleton3D", true, false) as Skeleton3D
	if sk == null:
		return
	var bone := ""
	for b in ["Spine2", "Spine1", "Spine"]:
		if sk.find_bone(b) >= 0:
			bone = b
			break
	if bone == "":
		return
	var at := BoneAttachment3D.new()
	at.bone_name = bone
	sk.add_child(at)
	var origin := sk.get_bone_global_rest(sk.find_bone(bone)).origin
	var top := fig._shoulder + 0.13
	var bottom := maxf(0.4, fig._hips * 0.42)
	var mi := MeshInstance3D.new()
	mi.mesh = _coat_mesh(top - origin.y, bottom - origin.y, origin)
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = COAT
	sm.shader = sh
	mi.material_override = sm
	mi.name = "Coat"
	at.add_child(mi)


## The coat: a ring open at the front, wider at the hem, flatter front to
## back, with a turned-up collar; in the model's own frame (it faces +z) less
## the bone's rest position.
func _coat_mesh(y_top: float, y_bot: float, origin: Vector3) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cols := 28
	var rows := 12
	var gap := deg_to_rad(30.0)            # the opening at the front, each side
	for r in rows + 1:
		var v := float(r) / rows
		var y := lerpf(y_top, y_bot, v)
		# over the shoulders and the tops of the arms (a mantle), then
		# falling straight to the knee and spreading a little at the hem
		var rad := lerpf(0.17, 0.31, smoothstep(0.0, 0.1, v)) + 0.15 * pow(v, 1.4)
		var wide := lerpf(1.38, 1.08, smoothstep(0.0, 0.35, v))
		for c in cols + 1:
			var u := float(c) / cols
			var a := lerpf(-PI + gap, PI - gap, u)   # 0 is his back
			var p := Vector3(sin(a) * rad * wide, y, -cos(a) * rad * 0.8)
			st.set_uv(Vector2(u, v))
			st.add_vertex(p - Vector3(origin.x, 0, origin.z))
	# the collar, turned up round the back of his neck
	var base := (rows + 1) * (cols + 1)
	for r in 2:
		var y := y_top + 0.085 * r
		for c in cols + 1:
			var u := float(c) / cols
			var a := lerpf(-PI * 0.6, PI * 0.6, u)
			var rad := 0.15 + 0.025 * r
			st.set_uv(Vector2(u, -0.1 * r))
			st.add_vertex(Vector3(sin(a) * rad, y, -cos(a) * rad * 0.85) - Vector3(origin.x, 0, origin.z))
	for r in rows:
		for c in cols:
			var a := r * (cols + 1) + c
			var b := a + 1
			var d := a + cols + 1
			var e := d + 1
			for k in [a, d, b, b, d, e]:
				st.add_index(k)
	for c in cols:
		var a := base + c
		var b := a + 1
		var d := a + cols + 1
		var e := d + 1
		for k in [a, b, d, b, e, d]:
			st.add_index(k)
	st.generate_normals()
	return st.commit()


const COAT := """
shader_type spatial;
render_mode cull_disabled;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n2(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y);
}
void vertex() {
	// the hem swings in the wind; the shoulders don't
	float k = clamp(UV.y, 0.0, 1.0);
	float wv = sin(TIME * 2.1 + UV.x * 9.0) * 0.6 + sin(TIME * 3.3 + UV.x * 4.0) * 0.4;
	VERTEX.x += k * k * (0.05 + wv * 0.025);
	VERTEX.z -= k * k * abs(wv) * 0.03;
}
void fragment() {
	float n = n2(UV * vec2(60.0, 40.0)) * 0.5 + n2(UV * vec2(9.0, 5.0)) * 0.5;
	vec3 wool = mix(vec3(0.17, 0.14, 0.11), vec3(0.32, 0.27, 0.21), n);
	// snow caught on the shoulders
	float snow = smoothstep(0.08, 0.0, UV.y) * step(0.0, UV.y) * smoothstep(0.35, 0.7, n2(UV * vec2(40.0, 30.0)));
	ALBEDO = mix(wool, vec3(0.8, 0.84, 0.92), snow * 0.8);
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;
}
"""


## The small hand's skin (_make_tiny_hand): a baby's, its vertex colour
## the model's (tools/make_small_hand.py): r how pink (the tips, the knuckles,
## the palm), g the nails, b the creases. The light wraps softly round it
## (diffuse_lambert_wrap) and comes through it from behind (the card's
## light behind the fingers glows red in them, as light does through a
## hand). (Not the engine's subsurface scattering: written in a shader of
## our own, SSS_STRENGTH stopped the picture dead on the test machine's
## Vulkan, the first frame the hand was drawn.)
const TINY_SKIN := """
shader_type spatial;
render_mode diffuse_lambert_wrap;
uniform vec3 skin : source_color = vec3(0.96, 0.78, 0.70);
uniform vec3 pink : source_color = vec3(0.95, 0.58, 0.55);
uniform vec3 nail : source_color = vec3(0.98, 0.88, 0.85);
void fragment() {
	vec3 c = mix(skin, pink, clamp(COLOR.r, 0.0, 1.0) * 0.6);
	c = mix(c, nail, clamp(COLOR.g, 0.0, 1.0) * 0.8);
	c *= 1.0 - 0.32 * clamp(COLOR.b, 0.0, 1.0);
	ALBEDO = c;
	ROUGHNESS = mix(0.52, 0.28, clamp(COLOR.g, 0.0, 1.0));
	SPECULAR = 0.35;
	BACKLIGHT = vec3(0.9, 0.38, 0.26) * 0.3;
	RIM = 0.15;
	RIM_TINT = 0.6;
}
"""
## The sleeve's wool: knitted in rows of V stitches round it (UV: u round the
## sleeve, v down it in 5 cm), its cuff ribbed (v under 0.5), soft at its
## edges; the blanket's cream.
const TINY_WOOL := """
shader_type spatial;
render_mode cull_disabled;
uniform vec3 wool : source_color = vec3(0.72, 0.65, 0.56);
// (19 November) the sleeve isn't drawn past where it goes into the child's
// blanket (cut_at, a place on the arm's line; cut_dir, up the arm): what's
// beyond is under the wool, and a straight sleeve turned with the arm stuck
// out of the bundle's far side. cut_on 0: all of it.
uniform vec3 cut_at = vec3(0.0);
uniform vec3 cut_dir = vec3(0.0, 1.0, 0.0);
uniform float cut_on = 0.0;
varying vec3 wpos;
void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n2(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y);
}
float knit(vec2 uv) {
	float cuff = step(uv.y, 0.5);
	vec2 k = vec2(uv.x * 60.0, uv.y * 24.0);
	float fu = fract(k.x);
	float fv = fract(k.y - abs(fu - 0.5) * 1.1);
	float v_st = sin(fu * 3.14159) * smoothstep(0.0, 0.3, fv) * smoothstep(1.0, 0.6, fv);
	float rib = 0.5 + 0.5 * cos(uv.x * 6.28318 * 18.0);
	return mix(v_st, rib * 0.8 + v_st * 0.2, cuff);
}
void fragment() {
	if (cut_on > 0.5 && dot(wpos - cut_at, cut_dir) < 0.0) { discard; }
	float h = knit(UV);
	float e = 0.004;
	float hx = knit(UV + vec2(e * 0.25, 0.0)) - h;
	float hy = knit(UV + vec2(0.0, e)) - h;
	NORMAL_MAP = normalize(vec3(-hx * 2.5, -hy * 0.6, 1.0)) * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 0.8;
	float n = n2(UV * vec2(80.0, 40.0)) * 0.5 + n2(UV * vec2(9.0, 4.0)) * 0.5;
	ALBEDO = wool * (0.74 + 0.26 * h) * (0.9 + 0.2 * n);
	ROUGHNESS = 1.0;
	SPECULAR = 0.15;
	RIM = 0.2;
	RIM_TINT = 0.8;
}
"""
static var _tiny_shaders := {}

static func _tiny_shader(which: String) -> Shader:
	if not _tiny_shaders.has(which):
		var sh := Shader.new()
		sh.code = TINY_SKIN if which == "skin" else TINY_WOOL
		_tiny_shaders[which] = sh
	return _tiny_shaders[which]


## He kneels to the child, his hands go under it where it lies, and he
## picks it up the way anyone picks up a baby (4 November, Gary: "he doesn't
## pick up the baby, it's just in his hands"; 5 November: "Bram picks up the
## baby weird, it more levitates into his arms rather than him picking him
## up"; 6 November: "Baby still levitates off ground into Bram's hands").
## Until 6 November his kneel bent his back only so far: on one knee his
## shoulders stayed 0.74 m up, his straight arms ended 15 cm over the
## bundle, and it rose off the snow to meet his hands. Now he kneels square
## on to it, the bundle lying across in front of his right knee
## (_kneel_dir, _kneel_spot), and bends right over it from the hips (Stoop,
## STOOP, laid over the kneel's own bend, LIFT_LEAN): his shoulders come
## down to 0.58 m and a hand goes to each end of it (on the snow, the palms
## on it: tests/white_sky_peek.gd "lift" prints the gap). The bundle stays
## where it lies until both hands are there (lift_gap, HANDS_ON, measured on
## the pose as drawn); then it comes up in his hands as his back comes up
## (carried by his chest bone, its turn as well as its place, so it swings
## up with him), drawn in to his chest as it comes (CRADLE), and he stands
## with it held there. The hands' marks hang from the bundle, so wherever
## it is the arms are bent to it.
## How far over it he bends to reach it on his knee, and how far once it's
## held; how long the kneel, the reach, the lift and the rise take (s).
const LIFT_LEAN := 0.8
## (6 December, Gary's yes to the critic's 32: "a kneel, not a lunge": down
## on one knee as at "Shh, little one. I've got you.", the duel's kneel
## (Figure3D.kneel's `upright`), not the low lunge with the knee far back and
## the shin out behind him, which from his side read as a leg kicked out.
## `lift_upright` false: the lunge.)
static var lift_upright := true
## (and the critic's 32 too: "something to stand on". On the black glass,
## lit only by the child's own pool of light, nothing put him or the bundle
## on the ground. A soft shadow under the two of them, darker in the pool's
## light, from when he reaches it till the duel takes the picture.)
static var lift_shadow := true
const LIFT_SHADOW_A := 0.6
const LIFT_SHADOW_SIZE := Vector2(1.0, 1.55)   # (across him, along the way he faces)
var _lift_shadow: MeshInstance3D

func _lay_lift_shadow() -> void:
	if is_instance_valid(_lift_shadow):
		_lift_shadow.queue_free()
	var q := QuadMesh.new()
	q.size = LIFT_SHADOW_SIZE
	q.orientation = PlaneMesh.FACE_Y
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.albedo_texture = ShardSet.soft_tex()
	sm.albedo_color = Color(0.0, 0.0, 0.01, LIFT_SHADOW_A)
	sm.disable_fog = true
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = sm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var c := _bottom.lerp(Vector3(_baby.position.x, _bottom.y, _baby.position.z), 0.5)
	c.y = height(c.x, c.z) + 0.012
	mi.position = c
	mi.rotation.y = atan2(_ad.x, _ad.z)
	_set.add_child(mi)
	_lift_shadow = mi
## (Less bent over it was tried, the child nearer his knee: at 0.7 of the
## stoop his hands stopped 17 to 28 cm short of it, so he lifted it from the
## air. The bend that reaches it is kept; the kneel is the duel's.)
const LIFT_LEAN_UP := 0.8
const LIFT_STOOP := 1.0
const CHILD_STOP_UP := 0.42
const HOLD_LEAN := 0.3
## (11 November, Gary: "Have Bram pick up baby quicker": from the tap to
## stood with the child was 4.9 s, each part unhurried; every movement is
## the same and brisker, about 3.3 s: a man who's found a child crying in the
## snow doesn't take his time. The walk down to it is quicker too, DOWN_SECS.)
const KNEEL_SECS := 0.8
const REACH_SECS := 0.45
const LIFT_SECS := 0.8
const RISE_SECS := 0.95
## The look down into the crater before he goes down (s; was 2.2), the walk
## down the slope (was 5.4: 8 m at a stroll; now he hurries to it) and the
## beat before the prompt (was 0.6).
const REVEAL_SECS := 2.4   # (19 November: the child seen from the rim longer; was 1.5)
## How long the walk's camera takes to rise to the rim's shot (s).
const REVEAL_RISE := 1.5
const DOWN_SECS := 4.0
## (7 December) his way down curves in to his place by the child, from this
## far behind it (m), so he arrives square on (_crater). `approach_curved`
## false: straight down, and turned on the spot (the tests' before).
const APPROACH_BACK := 1.8
static var approach_curved := true

static func _bezier(a: Vector3, c: Vector3, b: Vector3, u: float) -> Vector3:
	return a.lerp(c, u).lerp(c.lerp(b, u), u)
const PROMPT_BEAT := 0.3
## Where it's held against the chest once gathered: in his own frame, off
## the chest bone (level with it and ahead of it, out in front of his coat,
## where the left arm will cradle it: the place it's tucked, TUCK_AT, stood
## up. 16 November: it was 16 cm lower and 6 nearer, a third of it inside
## him as he said "Hush, now. I've got you."; 27 November, his Smart Mesh
## body: its chest bone sits 2 cm further back in him and his coat stands
## out further from it, so 2.8 cm further out, as his coat's front is:
## tests/held_child_probe.gd).
const CRADLE := Vector3(0.022, 0.0, 0.293)
## Hands this near their marks (m, the hand bone to the mark: the palm is a
## few centimetres on) are on it.
const HANDS_ON := 0.13
## The wrists (8 November, Gary: "Bram's hands twist when he picks up the
## baby": the reach put each hand's place and left its turn to the arm's own
## solution, so the hands came down edge-on to the bundle's ends, the palms
## facing sideways and the fingers down its ends, and standing with it his
## right palm faced away from it). Now each hand is turned as it comes down
## (Figure3D.palm, HandTurn): the palm up and in towards the bundle's middle,
## at 45 degrees, under its end (LIFT_PALM), the fingers on under it towards
## the middle (LIFT_FINGERS), the hand a little cupped (LIFT_FLAT); held so
## through the lift and the rise, and given back to the clip at _tuck. The
## left hand's, in his own frame (x to his left, y up, z ahead); the right's
## is its mirror.
const LIFT_PALM := Vector3(-0.7, 0.7, 0.0)
const LIFT_FINGERS := Vector3(-0.75, -0.5, 0.2)
const LIFT_FLAT := 0.2
## Where the hands take it (the bundle's own frame: z along it, y up, the
## origin its middle): the middle of each palm on the lower, inner part of
## its end, 10 cm under the axis and 15 cm out from the middle (PALM_AT; 7
## under until 18 November, the palms 2 to 4 cm into the wool: the body
## check's "his left hand is 4.4 cm inside ... baby_bundle"). The
## reach aims the forearm's line 7.5 cm past the wrist (Figure3D._reach),
## not the palm: with the hand turned, the palm's middle sits a hand's
## half-length on from the wrist along the fingers, so the mark each arm
## reaches for is set off from the palm's place by MARK_OFF (his way ahead,
## down, out along the bundle), where the forearm's line ends once the palm
## is on it.
## (27 November: 18 cm out, from 15: his Smart Mesh hand's wrist sits
## further back from the palm, and as the hands went under the ends the
## left wrist was 2.6 cm into the end of the bundle, the body check said;
## the palms are still 7 cm in from its ends, it being 50 cm long.)
const PALM_AT := Vector3(0.0, -0.1, 0.18)
## Held up at his chest (16 November): the left palm up and in under its end,
## the fingers level and in towards its middle (the right's the mirror).
const HOLD_PALM := Vector3(-0.35, 0.94, 0.0)
const HOLD_FINGERS := Vector3(-0.9, 0.0, 0.42)
const MARK_OFF := Vector3(0.04, -0.03, 0.03)
## (false leaves the wrists and elbows to the reach alone, and the marks
## where they were, 2 cm under the axis at the ends: the peek's before)
var turn_wrists := true
## (16 December, Gary: "When Bram picks up baby his hand is deformed in a
## weird way". The hands' places were measured for the first bundle, half a
## metre long and as thick at its ends as its middle. Since 30 November the
## child is Gary's closed bundle, 42 cm long and egg-shaped: it tapers to
## nothing at each end, where the hands still went. So his wrists were past
## its ends and his hands slanted down under them at nothing, the knuckles 5
## cm and the fingertips 10 cm clear of the wool (tests/lift_peek.tscn
## numbers old); from the side, where the lift is seen from, the bundle rode
## on his forearm and the hand hung from the wrist under it like a glove.
## Now: on the snow the palms go under the ends where there's room for them
## (PALM_AT_FIT, the fingers nearly level, LIFT_FINGERS_FIT: they pointed 30
## degrees down, 12 cm into the ground); and as it comes up in his hands they
## slide in under its belly, the fingers level and in towards each other
## across the middle of it (HOLD_AT_FIT, HOLD_FINGERS_FIT), where it's held
## as he stands. `fit_hands` false: as it was (the tests' before).
static var fit_hands := true
const PALM_AT_FIT := Vector3(0.0, -0.12, 0.165)
const HOLD_AT_FIT := Vector3(0.0, -0.088, 0.055)
const LIFT_PALM_FIT := Vector3(-0.5, 0.87, 0.0)
## (held: the palms flat up under its belly, where it's as thick as it gets,
## the fingers on ahead under it and a little in; under its ends, which taper
## away, a level hand had 4 cm of air over the wrist)
const HOLD_PALM_FIT := Vector3(0.0, 1.0, 0.0)
const LIFT_FINGERS_FIT := Vector3(-0.9, -0.5, 0.2)
const HOLD_FINGERS_FIT := Vector3(-0.25, 0.0, 0.97)
## (and held, his hands this much nearer him than under it on the snow (m),
## so the fingertips end under the far side of it and not out past it)
const HOLD_NEARER := 0.105
## (and his fingers bent up round the front of it, Figure3D.curl: straight,
## they stood out past it under its front edge)
const HOLD_CURL := 0.75
## Where the elbows bend towards while he reaches down and lifts (his own
## frame, scaled to his size): out to his sides and a little forward, low,
## as arms do reaching down in front of the knees (the usual hint, up and
## behind the shoulders, bent them back and swung the forearms in). The
## left's; the right's is its mirror.
const LIFT_ELBOW := Vector3(0.6, 0.5, 0.1)

static var lift_low := true
## (16 December, the tests': his hands slid in under the bundle as it came up)
var lift_slid := false
## (6 December, the critic's 15 too) where the pick-up is seen from: low at
## his right side, a little behind, so the knee and the bent back are seen
## side on as the duel's knee is (`lift_side` false: behind his right
## shoulder, 6 November's)
static var lift_side := true
## (and the critic's 32: from a little behind him, his kneeling leg's shin
## and boot came at the lens and read as a leg kicked out. From his right
## side and a little ahead of him the shin lies away behind him)
const LIFT_CAM := Vector3(2.05, 0.9, 0.2)   # (to his right, up, ahead: his own frame)
const LIFT_LOOK_UP := 0.25   # (over the bundle at his chest, as it comes up)

static func lift_cam(bottom: Vector3, ad: Vector3) -> Vector3:
	var rt := ad.cross(Vector3.UP)
	if not lift_side:
		return bottom - ad * 1.9 + rt * 1.45 + Vector3(0, 1.15, 0)
	return bottom + ad * LIFT_CAM.z + rt * LIFT_CAM.x + Vector3(0, LIFT_CAM.y, 0)

func _lift_child() -> void:
	if not (_bram is Figure3D):
		_baby.reparent(_bram, false)
		_baby.position = Vector3(0, 1.1, 0.25)
		await _wait(0.8)
		return
	var fig := _bram as Figure3D
	# his hands' places on the bundle: under its head end and its feet
	var l := Node3D.new()
	var r := Node3D.new()
	_baby.add_child(l)
	_baby.add_child(r)
	# (one under each end, each hand to the end on its own side of him; the
	# marks where the forearms' lines end with the palms on it, PALM_AT and
	# MARK_OFF: until 8 November they were 2 cm under the axis at the ends,
	# which with the hands turned put the palms on top of the bundle)
	var end_a := Vector3(0.0, -0.02, 0.19)
	var end_b := Vector3(0.0, -0.02, -0.18)
	# (16 December: and where they slide to under its belly as it comes up)
	var hold_a := end_a
	var hold_b := end_b
	var lift_fingers: Vector3 = LIFT_FINGERS_FIT if fit_hands else LIFT_FINGERS
	var hold_fingers: Vector3 = HOLD_FINGERS_FIT if fit_hands else HOLD_FINGERS
	var lift_palm: Vector3 = LIFT_PALM_FIT if fit_hands else LIFT_PALM
	var hold_palm: Vector3 = HOLD_PALM_FIT if fit_hands else HOLD_PALM
	if turn_wrists:
		var inv := _baby.global_basis.orthonormalized().inverse()
		var fwd := inv * fig.facing()   # (his way ahead, in the bundle's frame)
		fwd.y = 0.0
		fwd = fwd.normalized()
		var pa: Vector3 = PALM_AT_FIT if fit_hands else PALM_AT
		end_a = Vector3(0.0, pa.y + MARK_OFF.y, pa.z + MARK_OFF.z) + fwd * MARK_OFF.x
		end_b = Vector3(0.0, pa.y + MARK_OFF.y, -(pa.z + MARK_OFF.z)) + fwd * MARK_OFF.x
		hold_a = Vector3(0.0, HOLD_AT_FIT.y + MARK_OFF.y, HOLD_AT_FIT.z + MARK_OFF.z) + fwd * (MARK_OFF.x - HOLD_NEARER)
		hold_b = Vector3(0.0, HOLD_AT_FIT.y + MARK_OFF.y, -(HOLD_AT_FIT.z + MARK_OFF.z)) + fwd * (MARK_OFF.x - HOLD_NEARER)
	var left_way := fig.to_world(Vector3(1, 0, 0)) - fig.to_world(Vector3.ZERO)
	if (_baby.global_basis * end_a).dot(left_way) < 0.0:
		var sw := end_a
		end_a = end_b
		end_b = sw
		sw = hold_a
		hold_a = hold_b
		hold_b = sw
	l.position = end_a
	r.position = end_b
	# down on one knee and right over it, bent from the hips, the hands going
	# down to it
	var stoop := _stoop(fig)
	fig.kneel(KNEEL_SECS, LIFT_LEAN_UP if lift_upright else LIFT_LEAN, false, lift_upright)
	if stoop != null:
		create_tween().tween_property(stoop, "amount", LIFT_STOOP if lift_upright else 1.0, KNEEL_SECS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _wait(KNEEL_SECS * 0.45)
	# a hand over the blanket first, brushing the snow off it
	var brushed := 0.0   # (the time it took, which the kneel had as well)
	if brush_snow:
		brushed = await _brush_snow(fig, l, r)
	if _skipping:
		return
	var mirror := Vector3(-1, 1, 1)
	var s := fig.stature()
	if turn_wrists:
		fig.elbow("left", LIFT_ELBOW * s, REACH_SECS)
		fig.elbow("right", LIFT_ELBOW * mirror * s, REACH_SECS)
	fig.reach(l, r, REACH_SECS)
	if turn_wrists:
		fig.palm("left", lift_palm, REACH_SECS, LIFT_FLAT, true, lift_fingers)
		fig.palm("right", lift_palm * mirror, REACH_SECS, LIFT_FLAT, true, lift_fingers * mirror)
	# the bundle doesn't move till both hands are under it (their places as
	# the skeleton finishes each frame, the reach included)
	# (and the chest bone's, which the bundle is carried by: read between
	# frames a bone has only the clip's pose, without the stoop)
	var sk := fig._skel
	var chest_bone := "Spine2" if sk != null and sk.find_bone("Spine2") >= 0 else "Spine1"
	var ci := sk.find_bone(chest_bone) if sk != null else -1
	var hands := [Vector3.INF, Vector3.INF]
	var chest_now := [null]
	var watch := func() -> void:
		if is_instance_valid(fig) and fig._skel != null:
			var sk0 := fig._skel
			hands[0] = sk0.global_transform * sk0.get_bone_global_pose(sk0.find_bone("LeftHand")).origin
			hands[1] = sk0.global_transform * sk0.get_bone_global_pose(sk0.find_bone("RightHand")).origin
			chest_now[0] = sk0.global_transform * sk0.get_bone_global_pose(ci)
	if sk != null:
		sk.skeleton_updated.connect(watch)
	var el := 0.0
	while el < KNEEL_SECS + REACH_SECS + 1.0 and not _skipping:
		await get_tree().process_frame
		el += get_process_delta_time()
		lift_gaps = [(hands[0] as Vector3).distance_to(l.global_position), (hands[1] as Vector3).distance_to(r.global_position)]
		lift_gap = maxf(lift_gaps[0], lift_gaps[1])
		if el + brushed > KNEEL_SECS * 0.55 + REACH_SECS and lift_gap < HANDS_ON:
			break
	await _wait(0.1)   # (a breath, his hands under it)
	if _skipping:
		if sk != null and sk.skeleton_updated.is_connected(watch):
			sk.skeleton_updated.disconnect(watch)
		return
	if _cry != null:
		var ct := create_tween()
		ct.tween_property(_cry, "volume_db", -40.0, 2.0)
		ct.tween_callback(_cry.stop)
	# (2 December, night) and the music easing down under the crying as it
	# stops, so the child's tune comes in over it, not cut to: _tune_in
	_tune_under()
	# the camera rises from its low place behind his shoulder to high over it
	# as he lifts the child and stands, so the bundle coming in to his chest
	# is seen over his shoulder instead of lost behind his back
	var cam_to: Array = _held_shot()
	# (6 December, the critic's sign-off review, 15: rising all through the
	# lift, the camera was high over him while he was still bent double over
	# the child, and from straight above he looked to be pitching forward into
	# the snow. It stays low at his side through the lift, as the knee in the
	# duel is shot, and rises with him as he stands: `lift_low` false, as it was)
	if not lift_low:
		_drift(_cam_pos, cam_to[0], _cam_look, cam_to[1], LIFT_SECS + RISE_SECS + 0.3)
	var chest_xf := func() -> Transform3D:
		if chest_now[0] != null:
			return chest_now[0]
		return sk.global_transform * sk.get_bone_global_pose(ci)
	# where the bundle is in his hands, off his chest bone as it is now
	var in_hands: Transform3D = (chest_xf.call() as Transform3D).affine_inverse() * _baby.global_transform
	# across his chest, the end his left hand holds to his left (8 November:
	# it was always turned the one way, so coming at the child from the way
	# he walks the carry swung it half round in his hands, his arms crossed
	# as he rose and he stood with his right elbow across his chest)
	var b1 := Basis(Vector3.UP, PI * 0.5 if l.position.z > 0.0 else -PI * 0.5)
	# the held place against his chest, in the world (his own frame turned)
	var cradle_xf := func() -> Transform3D:
		var at := fig.to_world(fig.to_own((chest_xf.call() as Transform3D).origin) + CRADLE)
		return Transform3D(fig.global_basis * Basis(Vector3.UP, fig._yaw) * b1, at)
	var gather := [0.0]   # (how far it's drawn in, 0..1; an array so the lambda shares it)
	var carry := func() -> void:
		if not is_instance_valid(_baby) or not is_instance_valid(fig):
			return
		var held: Transform3D = (chest_xf.call() as Transform3D) * in_hands
		var k := smoothstep(0.0, 1.0, float(gather[0]))
		_baby.global_transform = held.interpolate_with(cradle_xf.call(), k)
	# up in his hands as his back comes up, drawn in to his chest as it comes
	fig.kneel(LIFT_SECS, HOLD_LEAN, false, lift_upright)
	if stoop != null:
		create_tween().tween_property(stoop, "amount", 0.0, LIFT_SECS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	el = 0.0
	# (16 December) and his hands slide in under its belly as it comes up,
	# the fingers coming level across the middle of it: fit_hands
	var own_now := func(v: Vector3) -> Vector3:
		return (fig.global_basis.orthonormalized() * Basis(Vector3.UP, fig._yaw) * v).normalized()
	if fit_hands and turn_wrists:
		create_tween().tween_method(func(u: float) -> void:
			if not is_instance_valid(fig) or not is_instance_valid(l) or not is_instance_valid(r):
				return
			l.position = end_a.lerp(hold_a, u)
			r.position = end_b.lerp(hold_b, u)
			fig.palm_to("left", own_now.call(lift_palm.lerp(hold_palm, u)), own_now.call(lift_fingers.lerp(hold_fingers, u)))
			fig.palm_to("right", own_now.call((lift_palm.lerp(hold_palm, u)) * mirror), own_now.call((lift_fingers.lerp(hold_fingers, u)) * mirror)),
			0.0, 1.0, LIFT_SECS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		fig.curl("left", HOLD_CURL, LIFT_SECS)
		fig.curl("right", HOLD_CURL, LIFT_SECS)
		lift_slid = true
	# (the low camera's eye goes up with the bundle as it comes up to his
	# chest, so as he stands he's in the picture and not cut off at the
	# shoulders while the camera rises: the stills of 6 December)
	var look0 := _cam_look
	while el < LIFT_SECS + 0.15 and not _skipping:
		await get_tree().process_frame
		el += get_process_delta_time()
		gather[0] = clampf((el / LIFT_SECS - 0.15) / 0.85, 0.0, 1.0)
		carry.call()
		if lift_low and _cam_mode == "fixed" and is_instance_valid(_baby):
			_cam_look = look0.lerp(_baby.global_position + Vector3(0, LIFT_LOOK_UP, 0), smoothstep(0.0, 1.0, el / (LIFT_SECS + 0.15)))
	if _skipping:
		if sk != null and sk.skeleton_updated.is_connected(watch):
			sk.skeleton_updated.disconnect(watch)
		return
	# and up off his knee with it held there, his fingers coming level under
	# its ends (16 November: they stayed turned down as they'd gone under it
	# on the snow, and held up at his chest the bundle sat over his hands
	# like something they didn't hold)
	gather[0] = 1.0
	fig.rise(RISE_SECS)
	if lift_low:
		_drift(_cam_pos, cam_to[0], _cam_look, cam_to[1], RISE_SECS + 0.5)
	if turn_wrists and fit_hands:
		# (level under it already, since the lift: held so as he stands and turns)
		create_tween().tween_method(func(_u: float) -> void:
			if not is_instance_valid(fig):
				return
			fig.palm_to("left", own_now.call(hold_palm), own_now.call(hold_fingers))
			fig.palm_to("right", own_now.call(hold_palm * mirror), own_now.call(hold_fingers * mirror)),
			0.0, 1.0, RISE_SECS)
	elif turn_wrists:
		var own0 := func(v: Vector3) -> Vector3:
			return (fig.global_basis.orthonormalized() * Basis(Vector3.UP, fig._yaw) * v).normalized()
		create_tween().tween_method(func(u: float) -> void:
			if not is_instance_valid(fig):
				return
			fig.palm_to("left", own0.call(LIFT_PALM.lerp(HOLD_PALM, u)), own0.call(LIFT_FINGERS.lerp(HOLD_FINGERS, u)))
			fig.palm_to("right", own0.call((LIFT_PALM.lerp(HOLD_PALM, u)) * mirror), own0.call((LIFT_FINGERS.lerp(HOLD_FINGERS, u)) * mirror)),
			0.0, 1.0, RISE_SECS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	el = 0.0
	while el < RISE_SECS + 0.2 and not _skipping:
		await get_tree().process_frame
		el += get_process_delta_time()
		carry.call()
	# carried in his own frame from here (where _tuck starts from), so it
	# turns with him
	_baby.reparent(fig._pivot, true)
	_baby.position = fig.to_own((chest_xf.call() as Transform3D).origin) + CRADLE
	_baby.basis = b1
	if sk != null and sk.skeleton_updated.is_connected(watch):
		sk.skeleton_updated.disconnect(watch)


## Before he takes the child up, one sweep of his hand along the blanket,
## from its middle to its feet, the snow on it going off the end in a puff
## (12 November, Gary's yes). The hand on the bundle's side of him, palm
## down, a few centimetres over the blanket (BRUSH_OVER: the reach puts the
## wrist's line there, the palm and fingers a little lower); each drift goes
## as the hand passes it. Brisk: about 0.6 s (Gary wanted the pickup quick).
const BRUSH_IN := 0.25
const BRUSH_SECS := 0.35
const BRUSH_OVER := 0.08
## (false: straight to lifting it, as before the 12 November brush)
var brush_snow := true
## How much quieter the crying goes as he brushes it (dB), and how much
## slower (its pitch scale): it stops once it's lifted, as before.
const CRY_EASE_DB := 9.0
const CRY_EASE_PITCH := 0.93

func _brush_snow(fig: Figure3D, l: Node3D, r: Node3D) -> float:
	var cover := _baby.get_node_or_null("SnowCover") as Node3D
	if cover == null or cover.get_child_count() == 0:
		return 0.0
	# the hand whose end of it is the feet's brushes, out along it to that
	# end; the other goes under the head's end, where it'll lift it from
	# (alone, bent over it, the other arm hung back from his shoulder)
	var side := "left" if l.position.z > 0.0 else "right"
	var other := "right" if side == "left" else "left"
	var s := fig.stature()
	fig.elbow(other, LIFT_ELBOW * (Vector3(-1, 1, 1) if other == "right" else Vector3.ONE) * s, BRUSH_IN)
	fig.palm(other, LIFT_PALM * (Vector3(-1, 1, 1) if other == "right" else Vector3.ONE), BRUSH_IN, LIFT_FLAT, true,
		LIFT_FINGERS * (Vector3(-1, 1, 1) if other == "right" else Vector3.ONE))
	# the blanket's top along its middle, in its own frame
	var top := 0.0
	for c in cover.get_children():
		top = maxf(top, (c as Node3D).position.y)
	# from the middle to the feet (+z), the fingers going off the end
	var from := Vector3(0.0, top + BRUSH_OVER, -0.03)
	var to := Vector3(0.0, top + BRUSH_OVER - 0.03, 0.2)
	var mark := Node3D.new()
	mark.name = "Brush"
	_baby.add_child(mark)
	mark.position = from
	if side == "left":
		fig.reach(mark, r, BRUSH_IN)
	else:
		fig.reach(l, mark, BRUSH_IN)
	# palm down, the fingers along the way it sweeps
	var along := _baby.global_basis.z.normalized()
	fig.palm(side, Vector3.DOWN, BRUSH_IN, 0.0, false, along)
	await _wait(BRUSH_IN)
	if _skipping:
		mark.queue_free()
		return 0.0
	# (12 November, Gary's yes: the crying eases at his first touch, the
	# sobs going quieter and slower as the snow's brushed off it, not only
	# once it's in his arms)
	if _cry != null and _cry.playing:
		var ct := create_tween().set_parallel(true)
		ct.tween_property(_cry, "volume_db", _cry.volume_db - CRY_EASE_DB, BRUSH_SECS + 0.5).set_trans(Tween.TRANS_SINE)
		ct.tween_property(_cry, "pitch_scale", CRY_EASE_PITCH, BRUSH_SECS + 0.5).set_trans(Tween.TRANS_SINE)
	var left := cover.get_children()
	var el := 0.0
	while el < BRUSH_SECS and not _skipping:
		await get_tree().process_frame
		el += get_process_delta_time()
		var k := smoothstep(0.0, 1.0, clampf(el / BRUSH_SECS, 0.0, 1.0))
		mark.position = from.lerp(to, k)
		for c in left.duplicate():
			var d := c as Node3D
			if d.position.z < mark.position.z + 0.02:
				left.erase(d)
				var tw := create_tween()
				tw.tween_property(d, "scale", d.scale * Vector3(0.3, 0.2, 0.3), 0.1)
				tw.tween_callback(d.queue_free)
	for c in left:
		(c as Node3D).queue_free()
	# off the end of the blanket in a puff
	var puff := _snow_puff()
	_set.add_child(puff)
	puff.global_position = _baby.global_transform * Vector3(0.0, top + 0.02, 0.24)
	(puff.process_material as ParticleProcessMaterial).direction = (along + Vector3.UP * 0.6).normalized()
	puff.emitting = true
	get_tree().create_timer(1.6, false).timeout.connect(puff.queue_free)
	_step_sound(-18.0)
	mark.queue_free()
	return BRUSH_IN + BRUSH_SECS


## A small puff of snow knocked off something: soft white flecks thrown out
## and falling back.
func _snow_puff() -> GPUParticles3D:
	var sp := GPUParticles3D.new()
	sp.amount = [12, 20, 30][clampi(quality, 0, 2)]
	sp.lifetime = 1.0
	sp.one_shot = true
	sp.explosiveness = 0.85
	sp.emitting = false
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.05
	pm.direction = Vector3.UP
	pm.spread = 35.0
	pm.initial_velocity_min = 0.5
	pm.initial_velocity_max = 1.4
	pm.gravity = Vector3(0, -3.5, 0)
	pm.damping_min = 0.5
	pm.damping_max = 1.2
	pm.scale_min = 0.5
	pm.scale_max = 1.0
	var fade := Gradient.new()
	fade.set_color(0, Color(0.95, 0.96, 1.0, 0.9))
	fade.set_color(1, Color(0.95, 0.96, 1.0, 0.0))
	var ft := GradientTexture1D.new()
	ft.gradient = fade
	pm.color_ramp = ft
	sp.process_material = pm
	var q := QuadMesh.new()
	var qm := StandardMaterial3D.new()
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	qm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.albedo_texture = _snow_dot()
	qm.vertex_color_use_as_albedo = true
	q.material = qm
	q.size = Vector2(0.035, 0.035)
	sp.draw_pass_1 = q
	return sp


## A soft round fleck, white all over and clear at its edge (_soft_dot is
## black at its edge for added sparks, which blended draws as a dark ring).
static var _sdot: GradientTexture2D

static func _snow_dot() -> Texture2D:
	if _sdot == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		_sdot = GradientTexture2D.new()
		_sdot.gradient = g
		_sdot.width = 32
		_sdot.height = 32
		_sdot.fill = GradientTexture2D.FILL_RADIAL
		_sdot.fill_from = Vector2(0.5, 0.5)
		_sdot.fill_to = Vector2(0.5, 0.0)
	return _sdot


## One of the soft snow steps, quietly (for the brush: a hand in snow).
func _step_sound(db: float) -> void:
	var p := "res://assets/sfx/step_snow_%d.wav" % _rng.randi_range(2, 4)
	if not ResourceLoader.exists(p):
		return
	var a := AudioStreamPlayer.new()
	a.stream = load(p)
	a.volume_db = db
	a.pitch_scale = 1.3
	add_child(a)
	a.play()
	a.finished.connect(a.queue_free)


## The bend from the hips over the child (Stoop), degrees about each bone
## at its full: the small of the back over, a little more above it, the
## neck back so he looks at the child rather than into his chest.
const STOOP := {"Spine": Vector3(55, 0, 0), "Spine1": Vector3(10, 0, 0), "Neck": Vector3(-20, 0, 0)}

func _stoop(fig: Figure3D) -> Stoop:
	return _bend(fig, "Stoop", STOOP)


## A bend laid over his clip (Stoop), named `nm`, its bones' turns at full
## from `table` (degrees about each bone): the stoop over the child, the lean
## into a gust.
func _bend(fig: Figure3D, nm: String, table: Dictionary) -> Stoop:
	var sk := fig._skel
	if sk == null:
		return null
	if sk.has_node(nm):
		return sk.get_node(nm) as Stoop
	var st := Stoop.new()
	st.name = nm
	for bone: String in table:
		var i := sk.find_bone(bone)
		if i >= 0:
			var e: Vector3 = table[bone]
			st.turns.append([i, Quaternion.from_euler(Vector3(deg_to_rad(e.x), deg_to_rad(e.y), deg_to_rad(e.z)))])
	sk.add_child(st)
	# after the posture, before the hands reach
	var at := 1 if sk.has_node("Posture") else 0
	for c in sk.get_children():
		if c is TwoBoneIK3D or c.name == "HandTurn" or c.name == "HandsOff" or c.name == "Carry":
			at = mini(at, c.get_index())
	sk.move_child(st, at)
	return st


## How far the farther hand was from its mark on the bundle when it was
## lifted (m; tests read it).
var lift_gap := INF
var lift_gaps := [INF, INF]


## Against his chest, held in his left arm alone (his right is for the
## cards), from "Hush, now. I've got you." to the end of the memory.
## (16 November, Gary: "When Bram says I got you to the baby the baby is
## halfway through his coat". It was held 10 cm ahead of the middle of
## him, where his coat's front is 13: the back half of the bundle, 24 cm
## through, was inside him, and on his knee in the duel, bent over it, more
## than a third of it. Now it's out in front of his coat, pressed to it,
## TUCK_AT in his own frame, and his hand is under it, TUCK_HAND in its own:
## tests/held_child_probe.gd measures how much of it is inside him.)
const TUCK_AT := Vector3(0.03, 1.33, 0.26)
## His left hand's mark under it, in his own frame from its middle (the
## forearm's line ends here: Figure3D._reach; the wrist is a little short of
## it, at its underside), its palm and fingers (his own frame), and where its
## elbow bends towards (out at his side and a little forward, low).
## (27 November: a centimetre lower, under his Smart Mesh body's thicker
## sleeve, which lay 3.2 cm into the wool)
const TUCK_HAND := Vector3(0.06, -0.15, 0.0)
const TUCK_PALM := Vector3(0.0, 1.0, -0.12)
const TUCK_FINGERS := Vector3(-0.92, -0.06, 0.38)
const TUCK_ELBOW := Vector3(0.45, 0.1, 0.05)
var _tuck_palm := Vector3.ZERO
var _tuck_fingers := Vector3.ZERO


## His left palm under the bundle, turned as the bundle is turned (each frame
## once it's tucked: _process).
func _hold_palm() -> void:
	if _tuck_palm == Vector3.ZERO or not is_instance_valid(_bram) or not (_bram is Figure3D) or not is_instance_valid(_baby) or not is_instance_valid(_tuck_hand):
		return
	var b := _baby.global_basis.orthonormalized()
	(_bram as Figure3D).palm_to("left", b * _tuck_palm, b * _tuck_fingers)
var _tuck_hand: Node3D

func _tuck() -> void:
	if _bram is Figure3D:
		var fig := _bram as Figure3D
		var tw := create_tween()
		tw.tween_property(_baby, "position", _tuck_point(fig), 0.9).set_trans(Tween.TRANS_SINE)
		await tw.finished
		hold_tucked(fig, 0.4)
	var glow := _baby.get_node_or_null("MarkGlow") as OmniLight3D
	if glow != null:
		create_tween().tween_property(glow, "light_energy", 0.15, 1.5)


## His left arm under the child where it's tucked (TUCK_HAND), its palm up
## under it (TUCK_PALM, TUCK_FINGERS, kept in the bundle's frame from here:
## _hold_palm), over `secs`; the right hand and the elbows' hints back to
## the clip's. (Also how the tests put it in his arms for the duel alone.)
func hold_tucked(fig: Figure3D, secs := 0.4) -> void:
	var l := Node3D.new()
	_baby.add_child(l)
	# (its place under the bundle, given in his own frame: the bundle lies
	# across him either way round)
	var inv := _baby.basis.orthonormalized().inverse()
	l.position = inv * TUCK_HAND
	_tuck_hand = l
	_tuck_hand_at = l.position
	_tuck_hand_down = inv * Vector3.DOWN
	fig.reach(l, null, secs)
	# his left palm up under it, its fingers forward and in under the
	# middle of it (16 November: given back to the clip, it hung under the
	# bundle with its fingers down); the right hand and the elbows' hints
	# back to the clip's (the lift's turn of them, LIFT_ELBOW, ends here)
	fig.palm("left", TUCK_PALM, secs, 0.15, true, TUCK_FINGERS)
	fig.palm("right", Vector3.ZERO, secs)
	# (16 December: the hold's bent fingers, fit_hands, given back too)
	fig.curl("left", 0.0, secs)
	fig.curl("right", 0.0, secs)
	fig.elbow("left", TUCK_ELBOW * fig.stature(), secs)
	fig.elbow("right", Vector3.INF, secs)
	_tuck_palm = inv * TUCK_PALM.normalized()
	_tuck_fingers = inv * TUCK_FINGERS.normalized()


## Down on his knee and bent over it, his left hand a little lower under the
## child (KNEE_HAND_DROP), and back as he rises (16 November: bent over it,
## his forearm came up into the blanket under it, 5 cm).
## (18 November, the body check on the walk out: "his left forearm is 7.8 cm
## inside ... baby_bundle", his hand the same. The mark's place was worked
## out again here from the bundle's turn at that moment, as if it were still
## upright: but from the duel on the bundle goes with his chest
## (_carry_child), and he's bent 30 degrees over it on his knee when he
## starts to rise, so the mark was put back a third of the way round the
## bundle, in front of it, and his hand held the child from inside it all
## the way out of the crater. The place under it is kept in the bundle's own
## frame from when it was tucked: _tuck_hand_at, and which way is down then.)
const KNEE_HAND_DROP := 0.05
var _tuck_hand_at := Vector3.ZERO
var _tuck_hand_down := Vector3.DOWN

func _knee_hand(down: bool, secs: float) -> void:
	if _tuck_hand == null or not is_instance_valid(_tuck_hand) or not is_instance_valid(_baby):
		return
	var at := _tuck_hand_at + _tuck_hand_down * (KNEE_HAND_DROP if down else 0.0)
	create_tween().tween_property(_tuck_hand, "position", at, secs).set_trans(Tween.TRANS_SINE)


## Where the child is held against his chest (his own frame: Bram's, as
## measured on him).
func _tuck_point(_fig: Figure3D) -> Vector3:
	return TUCK_AT


# ================================================================ effects ===

## Sigils falling out of the tear: a streak from the sky, a flash, sparks and
## a scorch in the snow, `n` of them over `secs`.
func _strike_burst(n: int, secs: float) -> void:
	for i in n:
		get_tree().create_timer(secs * i + _rng.randf() * 0.3, false).timeout.connect(_strike_random)


func _strike_random() -> void:
	if _done or not is_instance_valid(_set):
		return
	var base := _bram.position if is_instance_valid(_bram) and _bram.get_parent() == _set else WALK_FROM
	var ang := _rng.randf_range(-2.6, -0.5)
	var dist := _rng.randf_range(14.0, 60.0)
	var at := base + Vector3(cos(ang), 0, sin(ang)) * dist
	at.y = height(at.x, at.z)
	_strike(at, SIGIL_COLS[_rng.randi() % SIGIL_COLS.size()])


func _strike(at: Vector3, col: Color) -> void:
	var fall := Vector3(0.22, -1.0, 0.3).normalized()
	var start := at - fall * 80.0
	var mi := _streak_mesh(col)
	_set.add_child(mi)
	var length := 14.0
	var secs := _rng.randf_range(0.45, 0.7)
	var tw := create_tween()
	tw.tween_method(func(u: float) -> void:
		var head := start.lerp(at, u)
		mi.transform = Transform3D(Basis(Vector3(0.9, 0, 0), -fall * length, Vector3(0, 0, 1)), head - fall * length * 0.5), 0.0, 1.0, secs)
	tw.tween_callback(func() -> void:
		mi.queue_free()
		_impact(at, col))


func _impact(at: Vector3, col: Color) -> void:
	var l := OmniLight3D.new()
	l.light_color = col.lerp(Color.WHITE, 0.4)
	l.light_energy = 7.0
	l.omni_range = 16.0
	l.position = at + Vector3(0, 1.4, 0)
	_set.add_child(l)
	var lt := create_tween()
	lt.tween_property(l, "light_energy", 0.0, 1.1)
	lt.tween_callback(l.queue_free)
	var sp := _impact_sparks(col)
	sp.position = at + Vector3(0, 0.2, 0)
	_set.add_child(sp)
	sp.emitting = true
	get_tree().create_timer(2.0, false).timeout.connect(sp.queue_free)
	var card := _card_mesh(col)
	card.position = at
	_set.add_child(card)
	_card_lands(card, col)
	_play_strike()


## The streak of a Sigil falling out of the tear: a camera-facing ribbon in
## the streak shader (one material for all of them: the colour and the
## brightness are instance uniforms; until 8 November each strike made its
## own).
static var _streak: ShaderMaterial

static func _streak_mesh(col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = QuadMesh.new()
	if _streak == null:
		_streak = ShaderMaterial.new()
		_streak.shader = load("res://assets/shaders/village/streak.gdshader")
	mi.material_override = _streak
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_instance_shader_parameter("col", col)
	mi.set_instance_shader_parameter("intensity", 7.0)
	return mi


## The sparks thrown up where a Sigil strikes the snow (not yet emitting).
func _impact_sparks(col: Color) -> GPUParticles3D:
	var sp := GPUParticles3D.new()
	sp.amount = [20, 40, 70][clampi(quality, 0, 2)]
	sp.lifetime = 1.1
	sp.one_shot = true
	sp.explosiveness = 0.95
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3.UP
	pm.spread = 70.0
	pm.initial_velocity_min = 3.0
	pm.initial_velocity_max = 8.0
	pm.gravity = Vector3(0, -9.0, 0)
	pm.scale_min = 0.08
	pm.scale_max = 0.2
	pm.color = col.lerp(Color.WHITE, 0.35)
	sp.process_material = pm
	var q := QuadMesh.new()
	var qm := StandardMaterial3D.new()
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	qm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	qm.disable_fog = true   # (fog added over an added quad lights its whole square)
	qm.albedo_texture = _soft_dot()
	qm.vertex_color_use_as_albedo = true
	q.material = qm
	q.size = Vector2(0.6, 0.6)
	sp.draw_pass_1 = q
	return sp


const STRIKE_SFX := "res://assets/sfx/sigil_strike.ogg"

func _play_strike() -> void:
	var p := STRIKE_SFX
	if not ResourceLoader.exists(p):
		return
	var a := AudioStreamPlayer.new()
	a.stream = load(p)
	a.volume_db = -14.0 + _rng.randf_range(-4.0, 0.0)
	a.pitch_scale = _rng.randf_range(0.85, 1.1)
	add_child(a)
	a.play()
	a.finished.connect(a.queue_free)


static var _dot: GradientTexture2D


## A soft round spark.
static func _soft_dot() -> Texture2D:
	if _dot == null:
		var g := Gradient.new()
		# black at the edge as well as clear: the sparks are added, not blended
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(0, 0, 0, 0))
		_dot = GradientTexture2D.new()
		_dot.gradient = g
		_dot.width = 64
		_dot.height = 64
		_dot.fill = GradientTexture2D.FILL_RADIAL
		_dot.fill_from = Vector2(0.5, 0.5)
		_dot.fill_to = Vector2(0.5, 0.0)
	return _dot


## A Sigil: a card of light, a little bigger than a hand, with its back's
## painting on it and its colour burning through (4 November, Gary: the
## bits on the ground "look like confetti": they were a hand's size, lying
## flat, with no light of their own on the snow; now each stands tilted in
## the snow where it lands, glowing, with a pool of its light under it).
##
## 6 November (Gary: "...and the cards look much better"): each is a real card
## now (sigil_card): rounded corners and a thickness, the game's own card
## back on one face and on the other a painting from the cards of its
## colour in a frame, a rune ring burning over it in the Sigil's colour,
## pulsing; a line of that light round the edge of both faces and along the
## card's thin edge, so it blooms in the night. As it falls it flutters down
## like a leaf (_process), a ribbon of its light streaming behind it
## (TRAIL) and, on a Mac, a few sparks shed off it.
func _card_mesh(col: Color) -> MeshInstance3D:
	return sigil_card(col)


## Card paintings by Sigil colour (SIGIL_COLS' order), for the card's face.
const CARD_FACES := ["blazehound", "cinderpup", "gilded_sentinel", "riptide_serpent", "somnowl", "crystal_vein", "elderbark", "lantern_moth"]
const CARD_SIZE := Vector2(0.3, 0.42)
static var _card_shape: ArrayMesh
static var _card_mats := {}
## One Shader each for the cards and their pools, shared by every colour's
## material (8 November: each colour made its own copy of the same code, so
## the renderer compiled the card shader eight times over and the pool's
## eight more, one each time a new colour first fell, in the seconds after
## Morrowen's line).
static var _card_shader: Shader
static var _pool_shader: Shader


static func _shared_shader(which: String) -> Shader:
	if which == "card":
		if _card_shader == null:
			_card_shader = Shader.new()
			_card_shader.code = CARD
		return _card_shader
	if _pool_shader == null:
		_pool_shader = Shader.new()
		_pool_shader.code = POOL
	return _pool_shader


## A Sigil card of light in `col` (shared mesh; one material per colour).
static func sigil_card(col: Color, face := "") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _card_shape_mesh()
	var key := col.to_html() + face
	if not _card_mats.has(key):
		var m := ShaderMaterial.new()
		m.shader = _shared_shader("card")
		m.set_shader_parameter("col", col)
		m.set_shader_parameter("back_tex", DuelArt.card_back())
		var i := SIGIL_COLS.find(col)
		var fid: String = face if face != "" else (CARD_FACES[i] if i >= 0 else "")
		var fp := "res://assets/art/cards/%s.jpg" % fid
		if fid != "" and ResourceLoader.exists(fp):
			m.set_shader_parameter("face_tex", load(fp))
			m.set_shader_parameter("has_face", 1.0)
		var rp := "res://assets/art/fx/rune_ring.png"
		if ResourceLoader.exists(rp):
			m.set_shader_parameter("rune_tex", load(rp))
		m.set_shader_parameter("mark_tex", master_mark())
		_card_mats[key] = m
	mi.material_override = _card_mats[key]
	mi.set_instance_shader_parameter("phase", randf() * 10.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## (2 December, Gary's "4 yes" to "a sign of the hooded figure's master on
## its cards, with nothing said about it until that god is met".) Its god,
## Gary, 2 December, evening: a new one, "trying to get in Solmaris good
## graces" (docs/script/bram_debt.md: Claude's design, Vharos, the Upturned
## Crown, of the Void, the name proposed). The mark names nobody: a crown
## turned upside down, its three points hanging from a bar, a small ring
## above it (a crown offered up to the sun), burned dark into each card of
## its fan (the card shader's mark_k: Hunter.raise_cards); it's that god's
## sign wherever that god is shown. MASTER_MARK: its
## strokes in a box one by one (y up), straight lines.
## (Looked at close: three points hanging from a bar read as a letter W.
## Now a crown's band, two lines and its ends, the points hanging from its
## lower edge with a crown's round jewels on their tips, and the ring above.)
const MASTER_MARK := [
	[Vector2(0.17, 0.61), Vector2(0.83, 0.61), Vector2(0.83, 0.73), Vector2(0.17, 0.73), Vector2(0.17, 0.61)],
	[Vector2(0.19, 0.62), Vector2(0.31, 0.31), Vector2(0.41, 0.56), Vector2(0.50, 0.21), Vector2(0.59, 0.56), Vector2(0.69, 0.31), Vector2(0.81, 0.62)],
]
const MASTER_JEWELS := [Vector3(0.31, 0.26, 0.042), Vector3(0.50, 0.15, 0.048), Vector3(0.69, 0.26, 0.042)]
const MASTER_RING := Vector3(0.5, 0.86, 0.07)   # [x, y, radius]
static var _master_tex: ImageTexture
## `mark_hunter_cards` false: its cards plain light, as they were (the tests' before).
static var mark_hunter_cards := true

static func master_mark() -> ImageTexture:
	if _master_tex == null:
		var lines: Array = []
		for st: Array in MASTER_MARK:
			lines.append(PackedVector2Array(st))
		var ring := PackedVector2Array()
		for k in 33:
			var a := TAU * k / 32.0
			ring.append(Vector2(MASTER_RING.x + cos(a) * MASTER_RING.z, MASTER_RING.y + sin(a) * MASTER_RING.z))
		lines.append(ring)
		# (the jewels: filled, as rings drawn smaller and smaller to the middle)
		for j: Vector3 in MASTER_JEWELS:
			var rr := j.z
			while rr > 0.004:
				var dot := PackedVector2Array()
				for k in 17:
					var a := TAU * k / 16.0
					dot.append(Vector2(j.x + cos(a) * rr, j.y + sin(a) * rr))
				lines.append(dot)
				rr -= 0.02
		var px := 128
		var ink := NameSign._inked(lines, Vector2.ONE, px, px, Rect2(6, 6, px - 12, px - 12), 6.0)
		var img := Image.create_from_data(px, px, false, Image.FORMAT_L8, ink)
		img.generate_mipmaps()
		_master_tex = ImageTexture.create_from_image(img)
	return _master_tex


## The card's shape: a rounded rectangle CARD_SIZE, 6 mm thick. COLOR.r says
## which part: 1 the face, 0 the back, 0.5 the edge; UV across each face.
static func _card_shape_mesh() -> ArrayMesh:
	if _card_shape != null:
		return _card_shape
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := CARD_SIZE.x * 0.5
	var h := CARD_SIZE.y * 0.5
	var rc := 0.022
	var th := 0.003
	# the outline, round the corners
	var ring: Array = []
	var corners := [Vector2(w - rc, h - rc), Vector2(-w + rc, h - rc), Vector2(-w + rc, -h + rc), Vector2(w - rc, -h + rc)]
	for ci in 4:
		for k in 5:
			var a := PI * 0.5 * ci + PI * 0.5 * float(k) / 4.0
			ring.append((corners[ci] as Vector2) + Vector2(cos(a), sin(a)) * rc)
	var uv_of := func(p: Vector2, flip: bool) -> Vector2:
		var u := (p.x + w) / (2.0 * w)
		return Vector2(1.0 - u if flip else u, 1.0 - (p.y + h) / (2.0 * h))
	for side in [1.0, -1.0]:
		var z: float = th * side
		var nrm := Vector3(0, 0, side)
		var face_col := Color(1.0 if side > 0.0 else 0.0, 0, 0)
		for i in ring.size():
			var p0: Vector2 = ring[i]
			var p1: Vector2 = ring[(i + 1) % ring.size()]
			# a fan from the middle; wound clockwise as seen from its side
			var tri := [Vector2.ZERO, p1, p0] if side > 0.0 else [Vector2.ZERO, p0, p1]
			for p: Vector2 in tri:
				st.set_color(face_col)
				st.set_normal(nrm)
				st.set_uv(uv_of.call(p, side < 0.0))
				st.add_vertex(Vector3(p.x, p.y, z))
	for i in ring.size():
		var p0: Vector2 = ring[i]
		var p1: Vector2 = ring[(i + 1) % ring.size()]
		var mid := (p0 + p1) * 0.5
		var nrm := Vector3(mid.x, mid.y, 0).normalized()
		var q := [Vector3(p0.x, p0.y, th), Vector3(p0.x, p0.y, -th), Vector3(p1.x, p1.y, -th),
			Vector3(p0.x, p0.y, th), Vector3(p1.x, p1.y, -th), Vector3(p1.x, p1.y, th)]
		# (wound to face out; checked against the normal)
		var flip := ((q[1] as Vector3) - (q[0] as Vector3)).cross((q[2] as Vector3) - (q[0] as Vector3)).dot(nrm) > 0.0
		for t in 2:
			var tri: Array = [q[t * 3], q[t * 3 + 2], q[t * 3 + 1]] if flip else [q[t * 3], q[t * 3 + 1], q[t * 3 + 2]]
			for p: Vector3 in tri:
				st.set_color(Color(0.5, 0, 0))
				st.set_normal(nrm)
				st.set_uv(Vector2(0.5, 0.5))
				st.add_vertex(p)
	_card_shape = st.commit()
	return _card_shape


## A card stood in the snow where it fell: leaning, a little way in, with a
## pool of its light on the snow about it. The oldest go when there are too
## many.
func _card_lands(c: MeshInstance3D, col: Color) -> void:
	var at := c.position
	at.y = height(at.x, at.z)
	c.position = at + Vector3(0, 0.14, 0)
	c.rotation = Vector3(_rng.randf_range(-0.5, -0.2), _rng.randf() * TAU, _rng.randf_range(-0.25, 0.25))
	# it glows down a little once it's still (and flares as it lands)
	var heat := create_tween()
	heat.tween_method(func(k: float) -> void:
		if is_instance_valid(c):
			c.set_instance_shader_parameter("heat", k), 1.6, 0.8, 0.9).set_trans(Tween.TRANS_SINE)
	var pool := _pool_mesh(col)
	# laid on the slope of the snow, a little over it (flat, its far side
	# went under a drift and cut it off along a line)
	var e := 0.3
	var nrm := Vector3(height(at.x - e, at.z) - height(at.x + e, at.z), 2.0 * e, height(at.x, at.z - e) - height(at.x, at.z + e)).normalized()
	var side := nrm.cross(Vector3.BACK).normalized()
	pool.basis = Basis(side, nrm.cross(side), nrm)
	pool.position = at + nrm * 0.07
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_set.add_child(pool)
	_landed.append([c, pool])
	var most: int = [18, 30, 44][clampi(quality, 0, 2)]
	while _landed.size() > most:
		var old: Array = _landed.pop_front()
		for n in old:
			if is_instance_valid(n):
				(n as Node).queue_free()


## (6 December, the stills of the critic's sign-off pass) a card that had
## fallen and stood in the snow a step from the camera lay across the foot of
## the picture as a slab of green light, under the hunter's first sight on
## the rim (the cards fall round him, and the camera stands behind him: in
## one run two stood 1.6 m from it through the whole look up at the rim, and
## one 1.0 m from it as the duel's lead-in began). Each fallen card and its
## pool fade out as the camera comes within LENS_CLEAR (from the far
## distance, clear, to the near, gone), and back as it leaves: no pop.
const LENS_CLEAR := Vector2(2.6, 1.7)

static var head_clear := true
const HEAD_CLEAR := Vector2(9.0, 14.0)   # (faded out inside the first, back by the second, degrees: at 6 to 10 the card at his brow was only half gone)

func _clear_lens() -> void:
	if _landed.is_empty() or not is_instance_valid(_cam) or not _cam.is_inside_tree():
		return
	var at := _cam.global_position
	# (6 December, the critic's 39: from the pick-up's new place at his side,
	# a card standing on the far slope sat right behind his head as he rose,
	# its glow at his brow. A card that lines up behind his head from where
	# the camera is fades out, HEAD_CLEAR degrees round it)
	var head := Vector3.INF
	# (is_instance_valid: a test that skips the filmed duel frees Bram with the
	# film still running a frame, and "is" on a freed thing is an error)
	if head_clear and is_instance_valid(_bram) and _bram is Figure3D and _bram.is_inside_tree() and _bram.get_parent() == _set:
		head = (_bram as Figure3D).bone_pos("Head")
	var to_head := (head - at).normalized() if head != Vector3.INF else Vector3.ZERO
	var head_d := at.distance_to(head) if head != Vector3.INF else 0.0
	for pr: Array in _landed:
		var kh := 0.0
		if head != Vector3.INF:
			for n in pr:
				if is_instance_valid(n) and n is Node3D and (n as Node3D).is_inside_tree():
					var v := (n as Node3D).global_position - at
					if v.length() > head_d:
						var ang := rad_to_deg(v.normalized().angle_to(to_head))
						kh = 1.0 - smoothstep(HEAD_CLEAR.x, HEAD_CLEAR.y, ang)
					break
		for n in pr:
			if is_instance_valid(n) and n is GeometryInstance3D and (n as Node3D).is_inside_tree():
				var d := (n as Node3D).global_position.distance_to(at)
				var k := maxf(1.0 - smoothstep(LENS_CLEAR.y, LENS_CLEAR.x, d), kh)
				if absf((n as GeometryInstance3D).transparency - k) > 0.004:
					(n as GeometryInstance3D).transparency = k


## A pool of a card's light for the snow: a quad in the POOL shader, one
## material a colour (6 November: drawn round in its own shader: the
## soft-dot texture left the whole square faintly lit on the Compatibility
## renderer).
static func _pool_mesh(col: Color) -> MeshInstance3D:
	var pool := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(1.3, 1.3)
	pool.mesh = qm
	var key := "pool" + col.to_html()
	if not _card_mats.has(key):
		var pmat := ShaderMaterial.new()
		pmat.shader = _shared_shader("pool")
		pmat.set_shader_parameter("col", col * 0.45)
		_card_mats[key] = pmat
	pool.material_override = _card_mats[key]
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return pool


## Cards drifting down through the snow round him as Sigils (on: keep them
## coming through the walk).
func _rain_cards(on: bool) -> void:
	_raining = on


var _raining := false
var _rain_next := 0.0
var _strike_next := 0.0


## A gust: a sheet of snow blown through `at`, to hide or reveal the hunter.
func _gust(at: Vector3) -> void:
	var p := DuelField3D.snow_particles([150, 300, 500][clampi(quality, 0, 2)], Vector3(3, 2.5, 3), Vector3(-7.0, -0.6, 1.5))
	p.one_shot = true
	p.explosiveness = 0.6
	p.lifetime = 2.2
	p.preprocess = 0.0
	(p.draw_pass_1 as QuadMesh).size = Vector2(0.09, 0.09)
	p.position = at + Vector3(2.0, 2.0, 0)
	_set.add_child(p)
	p.emitting = true
	get_tree().create_timer(3.0, false).timeout.connect(p.queue_free)


# --- the wind fights him (14 November) -----------------------------------------
## Gary's yes to "the wind fights him: gusts that make him lean in and slow,
## snow thickening". Every so often on the walk a gust comes down the wind:
## the first GUST_FIRST after he first sets off (the walk to the crater is
## short: one that waited for the sky to open never came before the rim),
## then one every GUST_EVERY or so, and one as the storm comes back after
## the hunter is glimpsed (_glimpse: "the wind comes back with a gust").
## It's heard rising and the ice about him sings in it;
## a sheet of snow drives across him, the snow in the air and along the
## ground runs faster, the haze thickens and the picture is buffeted; his
## coat is torn at (ShardSet.weather), he leans into it (_lean: his back and
## head down, GUST_LEAN) and his pace drops to GUST_PACE of itself. Then it
## eases and he walks on. The walk stays his throughout: he goes where he's
## steered, only slower. It's worked frame by frame (_gust_step), so it lets
## go of him at once if the night hushes for the glimpse or the walk ends
## under it; none within GUST_CLEAR of the
## crater's lip, and none while he stands (but the one after the glimpse).
const GUST_FIRST := 3.5
const GUST_EVERY := [6.5, 10.5]
const GUST_RISE := 0.7
const GUST_HOLD := 1.5
const GUST_FALL := 1.2
const GUST_PACE := 0.55
const GUST_CLEAR := 3.0
const GUST_FOG := 0.6
const GUST_LEAN := {"Spine": Vector3(13, 0, 0), "Spine1": Vector3(7, 0, 0), "Neck": Vector3(9, 0, 0), "Head": Vector3(6, 0, 0)}
var _gust_k := 0.0        # how hard it's blowing now, 0..1
var _gust_t := -1.0       # how long this one has blown (under 0: none)
var _gust_next := INF
var _gust_eased := false
var _gust_force := false   # the next one comes wherever he is, walking or not
var _glimpsing := false    # the night hushed for the glimpse of the hunter
var _lean: Stoop
var _fog_base := 0.021
var _walk_storm := 1.0    # the walk's storm as _storm_to last left it (its driven snow, 0..1)
## How many have blown (the tests read it).
var gusts := 0


func _gust_step(delta: float) -> void:
	if _set == null or not is_instance_valid(_bram) or _bram.get_parent() != _set:
		_gust_k = 0.0
		return
	var ok := _roam and not _glimpsing and not _skipping and not _calm
	var want := 0.0
	if _gust_t >= 0.0:
		_gust_t += delta
		if not ok or _gust_t >= GUST_RISE + GUST_HOLD + GUST_FALL:
			_gust_t = -1.0
			_gust_next = _t + _rng.randf_range(float(GUST_EVERY[0]), float(GUST_EVERY[1]))
		elif _gust_t < GUST_RISE + GUST_HOLD:
			want = 1.0
		elif not _gust_eased:
			_gust_eased = true
			_wind_to(WIND_DB, GUST_FALL)
	elif ok and _gust_next == INF:
		if _vel.length() > 0.4:
			_gust_next = _t + GUST_FIRST   # (he's set off)
	elif ok and _t >= _gust_next and (_gust_force or (_vel.length() > 0.4 and _crater_dist() > RIM_AT + GUST_CLEAR)):
		_gust_force = false
		_gust_t = 0.0
		_gust_eased = false
		gusts += 1
		want = 1.0
		_wind_to(WIND_DB + 5.0, GUST_RISE)
		if _gust_quiet:
			_gust_quiet = false
		else:
			_snd("ice_ring", _rng.randf_range(0.82, 1.2), -8.0)
		_gust(_bram.position + _heading() * 1.5)
		if _lean == null and _bram is Figure3D:
			_lean = _bend(_bram as Figure3D, "Lean", GUST_LEAN)
	var was := _gust_k
	_gust_k = move_toward(_gust_k, want, delta / (GUST_RISE if want > _gust_k else GUST_FALL))
	if _gust_k == was and _gust_k <= 0.0:
		return
	var k := smoothstep(0.0, 1.0, _gust_k)
	if _lean != null and is_instance_valid(_lean):
		_lean.amount = k
	if _env != null:
		_env.fog_density = _fog_base * (1.0 + GUST_FOG * k)
	if _ground_mat != null:
		_ground_mat.set_shader_parameter("blow", 1.0 + 0.9 * k)
	if ok:
		for p in [_blown, _mist, _snow, _near_snow]:
			if p != null and is_instance_valid(p):
				(p as GPUParticles3D).speed_scale = 1.0 + 0.7 * k


## His coat's skirt and his hair in the wind, the snow lying on him
## (ShardSet.weather; 14 November, Gary's yes to "his coat and hair moving in
## the wind, snow settling on his shoulders"). The wind has hold of them as
## hard as the storm is blowing where he is: the walk's (all but still in the
## hush before the glimpse and on the rim), a gust's on top of it, the
## duel's. The snow gathers on him while he's out walking in it, SNOW_ON_SECS
## to its most (SNOW_ON_MAX), and stays.
const COAT_WIND := 0.42
const HUNTER_WIND := 0.85
## (30 November) the least the wind in its robe is while the Last Page's
## light is on it at the end of the duel (_hunter_burns): blown out behind it.
var _hunter_blast := 0.0
const SNOW_ON_SECS := 50.0
const SNOW_ON_MAX := 0.85
var _weather: ShaderMaterial
var _coat_wind := COAT_WIND
var _snow_on := 0.0


func _weather_bram() -> void:
	if _bram is Figure3D and (_bram as Figure3D).model != null:
		_weather = ShardSet.weather((_bram as Figure3D).model)


func _weather_step(delta: float) -> void:
	if _weather == null:
		return
	var storm := clampf(_storm_k, 0.1, 1.5) if _dir_f != null else _walk_storm
	_coat_wind = move_toward(_coat_wind, COAT_WIND * storm + 0.62 * _gust_k, delta * 1.4)
	_weather.set_shader_parameter("wind_k", clampf(_coat_wind, 0.0, 1.25))
	# (and the hunter's robe: as hard as his coat's, and never less than
	# HUNTER_WIND while it's stood up on the rim, in the open, where the
	# walk's own storm is all but still for the hush)
	if is_instance_valid(_hunter) and _hunter.visible:
		_hunter.wind(maxf(maxf(_coat_wind, HUNTER_WIND if _dir_f == null else 0.0), _hunter_blast))
	if _roam and _snow_on < SNOW_ON_MAX:
		_snow_on = minf(SNOW_ON_MAX, _snow_on + delta * SNOW_ON_MAX / SNOW_ON_SECS)
		_weather.set_shader_parameter("snow_k", _snow_on)


# ================================================================ camera ===

func _shot(pos: Vector3, look: Vector3, fov: float) -> void:
	_cam_mode = "fixed"
	_cam_pos = pos
	_cam_look = look
	_cam.fov = fov
	_cam_ease = 0.0
	_apply_cam()


func _drift(a: Vector3, b: Vector3, la: Vector3, lb: Vector3, secs: float) -> void:
	_cam_mode = "drift"
	# (2 December, evening: one drift at a time; a drift begun over another
	# takes the camera from it)
	_drift_n += 1
	var n := _drift_n
	var tw := create_tween().set_parallel(true)
	tw.tween_method(func(u: float) -> void:
		if _cam_mode != "drift" or n != _drift_n:
			return
		_cam_pos = a.lerp(b, u)
		_cam_look = la.lerp(lb, u)
		_apply_cam(), 0.0, 1.0, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Over his right shoulder as he walks, a little behind and above.
func _follow(p: Vector3) -> void:
	_cam_mode = "follow"
	_cam_want = p + Vector3(0.75, 1.85, 2.9)
	_look_want = p + Vector3(0.1, 1.35, -7.0)
	_cam.fov = 50.0


var _cam_mode := "fixed"
var _drift_n := 0
var _cam_want := Vector3.ZERO
var _look_want := Vector3.ZERO
## The roaming camera's springs (14 November): how long it takes to catch up
## with where it should be (s), and its heading with his; how far ahead of
## him it looks for every m/s he's walking (m).
const CAM_SMOOTH := 0.3
const CAM_TURN := 0.55
const CAM_LEAD := 0.5
var _cam_v := Vector3.ZERO
var _look_v := Vector3.ZERO
var _cam_yaw_v := 0.0


## (2 December, evening: brisk) a hit in the picture: how far it's thrown
## about (m), dying away by itself (CAM_SHAKE_DIE a second).
var _cam_shake := 0.0
const CAM_SHAKE_DIE := 7.0

func _apply_cam() -> void:
	if _cam == null:
		return
	var sway := Vector3(sin(_t * 0.7) * 0.02, sin(_t * 0.9) * 0.015, 0)
	# (a gust buffets it)
	sway += Vector3(sin(_t * 9.1) + sin(_t * 5.7), sin(_t * 7.3), 0) * 0.008 * _gust_k
	if _cam_shake > 0.0005:
		sway += Vector3(sin(_t * 53.0) + sin(_t * 31.0) * 0.6, sin(_t * 47.0) + sin(_t * 23.0) * 0.5, sin(_t * 37.0) * 0.4) * _cam_shake
	_cam.position = _cam_pos + sway
	if _cam_pos.distance_to(_cam_look) > 0.01:
		_cam.look_at(_cam_look, Vector3.UP)
	# the storm blows through wherever the camera is
	if not _storm.is_empty() and is_instance_valid(_snow) and _snow.get_parent() == _set:
		ShardSet.place_storm(_storm, _cam_pos, _cam_look - _cam_pos, height(_cam_pos.x, _cam_pos.z))


func _process(delta: float) -> void:
	_t += delta
	_clear_lens()
	_hint_clear_of_line()
	if _cam_shake > 0.0:
		_cam_shake = maxf(0.0, _cam_shake - _cam_shake * CAM_SHAKE_DIE * delta - 0.0005)
	if _ring != null:
		_place_ring()
	_gust_step(delta)
	if _roam:
		_roam_step(delta)
	elif _auto_on:
		_auto_step(delta)
	if _out:
		_track_step()
	if _hunter_watching and is_instance_valid(_hunter) and is_instance_valid(_bram):
		# (its hood after him as he goes, slowly)
		var to := _bram.position - _hunter.position
		if Vector2(to.x, to.z).length() > 0.1:
			var want := atan2(to.x, to.z)
			_hunter.rotation.y = lerp_angle(_hunter.rotation.y, want, minf(1.0, delta * 1.5))
	_hold_palm()
	_tiny_step()
	_weather_step(delta)
	# (his feet follow the snow's slope only on the walk's own ground: in the
	# duel he's stood on its floor)
	if _slope != null and is_instance_valid(_slope):
		var on_snow := is_instance_valid(_bram) and _bram.get_parent() == _set
		_slope.amount = move_toward(_slope.amount, 1.0, delta * 3.0) if on_snow else 0.0
		_slope.stride = _climb_k if (_roam or _auto_on) else 1.0
	if _cam_mode == "roam":
		# behind him, over his right shoulder, the camera's heading easing
		# round to his as he turns; with _sky_look up, its eyes lifted to the
		# tear over him (a touch lower and further back, the lens wider), him
		# still in the foot of the picture
		# (14 November, "smoother": the heading came round at a rate set by
		# the frame, starting and stopping at once, and the camera chased a
		# point by a fixed share a frame, so every start, stop and turn of his
		# was a jolt in the picture. Both are sprung now (DuelField3D._smooth:
		# they ease away and ease to rest, the same at any frame rate), the
		# camera looks a little ahead of the way he's walking, and it's kept
		# clear of the drifts.)
		var p := _bram.position
		var h := _heading()
		var want_yaw := _cam_yaw + wrapf(atan2(h.x, h.z) - _cam_yaw, -PI, PI)
		var ry: Array = DuelField3D._smooth(_cam_yaw, want_yaw, _cam_yaw_v, CAM_TURN, delta)
		_cam_yaw = ry[0]
		_cam_yaw_v = ry[1]
		var f := Vector3(sin(_cam_yaw), 0, cos(_cam_yaw))
		var r := f.cross(Vector3.UP)
		var up := smoothstep(0.0, 1.0, _sky_look)
		var lead := _vel * CAM_LEAD
		_cam_want = p - f * (3.0 + 0.7 * up) + r * 0.75 + Vector3(0, 1.85 - 0.45 * up, 0)
		# (the tear stands 20 to 40 degrees up the sky: tilted 25 degrees the
		# wider lens holds the tear and him both)
		_look_want = (p + lead + f * 7.0 + Vector3(0, 1.35, 0)).lerp(p + f * 9.0 + Vector3(0, 5.5, 0), up)
		# drawn off towards what's glimpsed in the snow (_glimpse), him kept
		# in the picture
		if _glimpse_look > 0.001 and _glimpse_at != Vector3.INF:
			_look_want = _look_want.lerp(_glimpse_at, smoothstep(0.0, 1.0, _glimpse_look) * GLIMPSE_EYES)
		_cam.fov = 50.0 + 10.0 * up
		if _hand_k > 0.001:
			# in over his left shoulder for the small hand (_small_hand)
			var hk := smoothstep(0.0, 1.0, _hand_k)
			# (24 November: higher and further over him while he takes the
			# card, TAKE_CAM, so the top of his chest is seen past his shoulder)
			var hc := HAND_CAM if old_take else HAND_CAM.lerp(TAKE_CAM, smoothstep(0.0, 1.0, _take_cam))
			_cam_want = _cam_want.lerp(p - f * hc.z - r * hc.x + Vector3(0, hc.y, 0), hk)
			_look_want = _look_want.lerp(_hand_point(), hk)
			_cam.fov = lerpf(_cam.fov, HAND_LENS, hk)
		if _open_k > 0.0:
			# the opening's wide shot, coming down to this picture (no
			# springs: the way down is its own easing)
			_open_step(delta)
			var e := smoothstep(0.0, 1.0, _open_k)
			var from := Vector3(WALK_FROM.x, height(WALK_FROM.x, WALK_FROM.z), WALK_FROM.z)
			_cam_pos = _cam_want.lerp(from + OPEN_FROM, e)
			_cam_look = _look_want.lerp(from + OPEN_LOOK, e)
			_cam.fov = lerpf(_cam.fov, OPEN_LENS, e)
			_cam_v = Vector3.ZERO
			_look_v = Vector3.ZERO
		if _signed_k > 0.0:
			# first light: on the mark on his hand, down to the page at his
			# feet, and out to this picture (_signed_dawn; no springs)
			_signed_step(delta)
			if _signed_k > 0.0:
				var sk := _signed_keys(p, f, r)
				if _signed_k > 1.0:
					var e2 := smoothstep(0.0, 1.0, _signed_k - 1.0)
					_cam_pos = (sk[3] as Vector3).lerp(sk[0], e2)
					_cam_look = (sk[4] as Vector3).lerp(sk[1], e2)
					_cam.fov = lerpf(float(sk[5]), float(sk[2]), e2)
				else:
					var e1 := smoothstep(0.0, 1.0, _signed_k)
					_cam_pos = _cam_want.lerp(sk[3], e1)
					_cam_look = _look_want.lerp(sk[4], e1)
					_cam.fov = lerpf(_cam.fov, float(sk[5]), e1)
				_cam_v = Vector3.ZERO
				_look_v = Vector3.ZERO
				if is_instance_valid(_signed_lamp):
					_signed_lamp.position = _cam_pos + Vector3(0, 0.12, 0) + r * 0.15
					_signed_lamp.light_energy = SIGNED_LAMP * smoothstep(0.0, 0.7, _signed_k)
				if dawn_behind_hand and _ground_mat != null:
					# (the bowl's glass catching the dawn, from first light on: it
					# went back to black as the picture left his hand, and the walk
					# out opened on a black slope under a peach sky, the critic's 31)
					# (as strong as behind his hand, the whole slope read as a wall
					# of tan sand: a little of it, DAWN_GLASS_OUT, once he's out of
					# the hand shot)
					_dawn_glass_k = maxf(DAWN_GLASS_OUT, smoothstep(1.0, 1.6, _signed_k))
					_ground_mat.set_shader_parameter("dawn_glass", DAWN_GLASS * _dawn_glass_k)
	if (_cam_mode == "follow" or _cam_mode == "roam") and not (_cam_mode == "roam" and (_open_k > 0.0 or _signed_k > 0.0)):
		if _cam_pos == Vector3.ZERO:
			_cam_pos = _cam_want
			_cam_look = _look_want
			_cam_v = Vector3.ZERO
			_look_v = Vector3.ZERO
		var cp: Array = DuelField3D._smooth3(_cam_pos, _cam_want, _cam_v, CAM_SMOOTH, delta)
		_cam_pos = cp[0]
		_cam_v = cp[1]
		var cl: Array = DuelField3D._smooth3(_cam_look, _look_want, _look_v, CAM_SMOOTH * 0.8, delta)
		_cam_look = cl[0]
		_look_v = cl[1]
		# (never down in a drift behind him)
		_cam_pos.y = maxf(_cam_pos.y, height(_cam_pos.x, _cam_pos.z) + 0.7)
	if _cam_mode != "drift":
		_apply_cam()
	# snow kicked up at his feet while he walks
	if _kick != null and is_instance_valid(_bram) and _bram.get_parent() == _set:
		_kick.position = _bram.position + Vector3(0, 0.06, 0)
		# (6 December, the critic's 6: not on the bowl's glass, where there's
		# no snow to kick, as there are no footprints there; lit by the child's
		# light down there the puffs read as a stack of soft white balls)
		var off_glass := Vector2(_bram.position.x - CRATER.x, _bram.position.z - CRATER.z).length() > CRATER_R * 0.8
		_kick.emitting = _vel.length() > 0.5 and (_roam or _auto_on) and off_glass
	# the Sigils keep falling while the sky is open
	if _raining and _vpc.visible:
		if _t >= _strike_next:
			_strike_random()
			_strike_next = _t + _rng.randf_range(0.7, 1.8)
		if _t >= _rain_next:
			_drop_card()
			_rain_next = _t + _rng.randf_range(0.5, 1.1)
	elif _last_rain and _out and _vpc.visible and _t >= _rain_next:
		# (and at first light the last of them, a few, slowly: _last_rain_begins)
		_drop_card(true)
		_rain_next = _t + _rng.randf_range(LAST_RAIN_EVERY.x, LAST_RAIN_EVERY.y)
	for i in range(_falling.size() - 1, -1, -1):
		var f: Array = _falling[i]
		var n: Node3D = f[0]
		if not is_instance_valid(n):
			_falling.remove_at(i)
			continue
		_flutter(f, delta)
		if n.position.y <= height(n.position.x, n.position.z) + 0.1:
			_falling.remove_at(i)
			_end_trail(f)
			_card_lands(n as MeshInstance3D, f[3])
	# the duel's storm blows through wherever its camera is
	if _dir_f != null and is_instance_valid(_dir_f) and _dir_f.cam != null and not _duel_storm.is_empty():
		ShardSet.place_storm(_duel_storm, _dir_f.cam.global_position, -_dir_f.cam.global_transform.basis.z, 0.0)
	# the crater's column of light, and the glow over its rim
	if _shaft != null and is_instance_valid(_shaft):
		# (seen from afar: by the rim it has sunk away, or it would stand
		# across the whole picture from in or over the bowl)
		if _roam:
			_shaft_k = move_toward(_shaft_k, smoothstep(RIM_AT + 1.0, 19.0, _crater_dist()), delta * 0.6)
		var sk := _shaft_k * _crater_k * (0.92 + 0.08 * sin(_t * 1.3))
		(_shaft.material_override as ShaderMaterial).set_shader_parameter("k", sk)
		(_halo.material_override as ShaderMaterial).set_shader_parameter("k", sk * 0.55)
	# the crater breathes its light
	if _crater_light != null:
		_crater_light.light_energy = (2.4 + sin(_t * 1.7) * 0.35 + sin(_t * 4.1) * 0.12) * _crater_k * CRATER_LIGHT
	if _ground_mat != null:
		_ground_mat.set_shader_parameter("glow", (0.6 + sin(_t * 1.7) * 0.1) * lerpf(0.4, 1.0, _crater_k))


## His walking, a frame of it: the pad or the keys (the way the camera
## looks is up), or on towards where the snow was tapped; kept out of the
## glass and within ROAM_R of the crater; his feet matched to the ground.
func _roam_step(delta: float) -> void:
	var v := Vector2.ZERO
	if _pad != null:
		v = _pad.vector
	var k := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if k.length() > v.length():
		v = k
	var dir := Vector3.ZERO
	if v.length() > 0.15:
		_move_target = Vector3.INF
		var f := Vector3(sin(_cam_yaw), 0, cos(_cam_yaw))
		var r := f.cross(Vector3.UP)
		dir = r * v.x - f * v.y
		if dir.length() > 1.0:
			dir = dir.normalized()
	elif _move_target != Vector3.INF:
		var to := _move_target - _flat
		to.y = 0.0
		if to.length() < 0.12:
			_move_target = Vector3.INF
		else:
			# (easing up to where the snow was tapped, not stopping dead on it)
			dir = to.normalized() * clampf(to.length() / WALK_SLOW_IN, 0.3, 1.0)
	# (14 November, "smoother": he was at full pace the frame a key went down
	# and stock still the frame it came up, and a new way was taken at once.
	# Now his pace is worked up to and let go of, WALK_ACCEL, and a turn is
	# walked round in an arc: what he's asked for is where his walking is
	# headed, not where it is)
	# (and a gust takes his pace down: _gust_step)
	# (and the walk out is a tired man's, a child in his coat: OUT_PACE)
	# (2 December, night: nothing of the hooded figure's slows him any more;
	# it goes if he comes near it, _figure_near)
	_vel = _vel.move_toward(dir * WALK_SPEED * (OUT_PACE if _out else 1.0) * (1.0 - (1.0 - GUST_PACE) * _gust_k) * _climb_pace(dir), WALK_ACCEL * delta)
	var speed := _vel.length()
	if speed > 0.05:
		_hide_hint()
		var nf := _flat + _vel * delta
		# round the ice: every crystal of it (_off_ice; until 18 November only
		# a ring round each spire's middle one, _spires)
		var want := nf
		nf = _off_ice(_flat, nf)
		_brush_ice(want, nf, delta)
		# nor up to the hunter, on the walk out (on the way in it goes if he
		# comes near it: _figure_near. 2 December, night, Gary: "Slowing Bram
		# down looks weird": his pace died away towards it, with a wall
		# behind that, since the afternoon)
		var keep := HUNTER_KEEP if _out else 0.0
		if keep > 0.0 and is_instance_valid(_hunter) and _hunter.visible:
			var dh := Vector2(nf.x - _hunter.position.x, nf.z - _hunter.position.z)
			if dh.length() < keep and dh.length() > 0.001:
				var clear := dh.normalized() * keep
				nf.x = _hunter.position.x + clear.x
				nf.z = _hunter.position.z + clear.y
		# and not away over the Shardlands
		var from_c := Vector2(nf.x - CRATER.x, nf.z - CRATER.z)
		if from_c.length() > ROAM_R:
			from_c = from_c.normalized() * ROAM_R
			nf.x = CRATER.x + from_c.x
			nf.z = CRATER.z + from_c.y
		if Vector2(nf.x - _flat.x, nf.z - _flat.z).length() < 0.0005:
			speed = 0.0
			_vel = Vector3.ZERO
			_move_target = Vector3.INF
		_flat = Vector3(nf.x, 0.0, nf.z)
		_bram.position = Vector3(_flat.x, _walk_ground(_flat.x, _flat.z), _flat.z)
		if _bram is PaperDoll and speed > 0.05:
			(_bram as PaperDoll).face(_vel.normalized(), _cam)
	_set_walking(_bram, speed > 0.12)
	# his look up at the tear (standing as the sky opened) gives way to the
	# walk the moment he sets off (8 November: a clip played with act() holds
	# until it ends, so he slid over the snow in the look-up pose for its
	# length before his legs began)
	if speed > 0.05 and _bram is Figure3D and (_bram as Figure3D)._action == "look_up":
		(_bram as Figure3D).release(0.3)
	if _bram is Figure3D:
		(_bram as Figure3D).pace = speed / _stride_now()


## (30 November, night) While the hooded figure stood in the snow on the
## way in, and Morrowen said her line over it, his pace towards the crater
## eased to nothing over the last GLIMPSE_STAY m before the lip (_glimpse_pace,
## gone 2 December, night, with the slowing towards the figure itself: Gary,
## "Slowing Bram down looks weird"). Now the figure goes when he's that near
## the lip (_figure_near), and on he walks; her line goes on over the bowl.
const GLIMPSE_STAY := 2.5


## His pace up a steep bank (30 November, evening: with his feet put on the
## slope, SlopeFeet): of his pace on the level, the way `dir` goes from
## where he stands. Nothing off it up to CLIMB_FROM (the snow's rise over
## its run: the drifts, the crater's lower wall), CLIMB_PACE of it at
## CLIMB_TO and steeper (the wall's top: 40 degrees), eased between. Level
## and downhill: his own pace.
const CLIMB_FROM := 0.3
const CLIMB_TO := 0.8
const CLIMB_PACE := 0.68

func _climb_pace(dir: Vector3) -> float:
	var d := Vector3(dir.x, 0.0, dir.z)
	_climb_k = 1.0
	if d.length() < 0.05:
		return 1.0
	d = d.normalized() * 0.4
	var rise := (_walk_ground(_flat.x + d.x, _flat.z + d.z) - _walk_ground(_flat.x - d.x, _flat.z - d.z)) / 0.8
	_climb_k = lerpf(1.0, CLIMB_PACE, smoothstep(CLIMB_FROM, CLIMB_TO, rise))
	return _climb_k


## His pace up the bank he's on now, of his own (the last _climb_pace): his
## steps are that much shorter (SlopeFeet.stride) and his clip is kept
## stepping at its own pace (Figure3D.pace is given his pace over this), so
## his feet don't slide.
var _climb_k := 1.0


## How fast his pace is worked up to and let go of (m/s a second: about a
## third of a second from standing to WALK_SPEED), how far short of a tapped
## spot he begins to slow (m), and his walking as it is now (m/s, flat).
const WALK_ACCEL := 6.5   # (24 November: was 4.2, a third of a second to his pace; now a fifth, so a key answers at once)
const WALK_SLOW_IN := 0.7
var _vel := Vector3.ZERO


## The last of the night's Sigils (2 December, Gary: "The card the baby
## catches just appears out of nowhere think we need to have after the
## battle there are still cards floating around just less of them and one
## ends up in the baby's hand"). First light had an empty sky: the Sigils
## stopped with the storm, and the one card that came to the small hand was
## made a step over his shoulder. Now a few are still coming down as the
## white lifts, with no wind to drive them: one every LAST_RAIN_EVERY s
## (the night's was one every 0.5 to 1.1), falling at half the night's pace
## and near straight down, no lightning with them, LAST_RAIN_FIRST of them
## already part of the way down when the walk out begins so the sky isn't
## empty on its first frame. About three are in the air at any time, where
## the night had seven or eight. And the child's is one of these: it's seen
## high ahead of him among the others and comes down to them
## (_card_in_small_hand: MOTE_FAR). `last_rain` false: the empty sky (the
## tests' before). `last_rained`: how many came down (the tests').
static var last_rain := true
const LAST_RAIN_EVERY := Vector2(2.2, 3.6)
const LAST_RAIN_FIRST := 4
var last_rained := 0
var _last_rain := false

func _last_rain_begins() -> void:
	_last_rain = last_rain
	if not _last_rain:
		return
	for k in LAST_RAIN_FIRST:
		_drop_card(true, _rng.randf_range(0.15, 0.75))
	_rain_next = _t + _rng.randf_range(1.2, 2.4)


## One card of light drifting down near him, tumbling. `last`: one of the
## last, at first light (slower, straighter); `down`: how far down its fall
## it begins (0..1 of the way to the snow).
func _drop_card(last := false, down := 0.0) -> void:
	if not is_instance_valid(_bram) or _bram.get_parent() != _set:
		return
	var col: Color = SIGIL_COLS[_rng.randi() % SIGIL_COLS.size()]
	var f := _heading()
	# where it starts and how it falls; never to land on the child or at his
	# feet (6 November: one stood up against the bundle as he knelt to it)
	var start := Vector3.INF
	var vel := Vector3.ZERO
	for k in 6:
		var around := _bram.position + f * _rng.randf_range(-3, 12) + f.cross(Vector3.UP) * _rng.randf_range(-7, 7)
		var p := around + Vector3(0, _rng.randf_range(7, 11), 0)
		var v := Vector3(_rng.randf_range(-1.2, -0.4), -_rng.randf_range(1.1, 1.8), _rng.randf_range(-0.2, 0.4))
		if last:
			# (ahead of him and to the sides, where the walk's picture looks)
			around = _bram.position + f * _rng.randf_range(1.5, 13) + f.cross(Vector3.UP) * _rng.randf_range(-7, 7)
			p = around + Vector3(0, _rng.randf_range(6.5, 9.5), 0)
			v = Vector3(_rng.randf_range(-0.3, 0.15), -_rng.randf_range(0.6, 0.9), _rng.randf_range(-0.15, 0.25))
			p += v * (down * (p.y - height(p.x, p.z) - 1.0) / -v.y)
		var land := p
		for it in 2:   # (the snow's height where it comes down, not where it starts)
			land = p + v * ((p.y - height(land.x, land.z)) / -v.y)
		if Vector2(land.x - CRATER.x, land.z - CRATER.z).length() > CARD_CLEAR_CHILD \
				and Vector2(land.x - _bram.position.x, land.z - _bram.position.z).length() > CARD_CLEAR_HIM:
			start = p
			vel = v
			break
	if start == Vector3.INF:
		return
	var c := _card_mesh(col)
	c.position = start
	_set.add_child(c)
	# its ribbon of light behind it, and on a Mac a few sparks shed off it
	var trail := _trail_mesh(col)
	trail.visible = false
	_set.add_child(trail)
	var sparks: GPUParticles3D = null
	if quality >= 1:
		sparks = _card_sparks(col)
		c.add_child(sparks)
	# [card, velocity, spin, colour, trail, phase, sparks, heading, last position]
	_falling.append([c, vel, _rng.randf_range(-1.0, 1.0), col, trail, _rng.randf() * TAU, sparks, _rng.randf() * TAU, c.position])
	if last:
		last_rained += 1
	# (they stand where they land, and go with the set)


## How far from the child, and from him, a falling card may come down (m).
const CARD_CLEAR_CHILD := 3.0
const CARD_CLEAR_HIM := 1.4

## How a card falls (6 November): like a leaf, not a tumbling brick: lying
## mostly flat to the air, rocking from side to side and gliding a little
## each way as it rocks, turning slowly; its ribbon of light streams back
## along the way it has really come.
const TRAIL_LEN := 0.55      # seconds of its path the ribbon covers
const TRAIL_GLOW := 2.2

func _flutter(f: Array, delta: float) -> void:
	var n: Node3D = f[0]
	var t := _t + float(f[5])
	var spin := float(f[2])
	var yaw := float(f[7]) + t * spin * 0.35
	var rock := sin(t * 2.3)
	var side := Vector3(cos(yaw), 0.0, -sin(yaw))
	var last: Vector3 = f[8]
	n.position += (f[1] as Vector3) * delta + side * cos(t * 2.3) * 0.75 * delta
	n.basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -1.25 + 0.2 * sin(t * 1.3)) * Basis(Vector3.BACK, rock * 0.55)
	var moved := n.position - last
	f[8] = n.position
	var trail := f[4] as MeshInstance3D
	if is_instance_valid(trail) and delta > 0.0 and moved.length() > 0.0001:
		var v := moved / delta
		var dir := v.normalized()
		var length := clampf(v.length() * TRAIL_LEN, 0.3, 1.2)
		trail.transform = Transform3D(Basis(Vector3(1.3, 0, 0), -dir * length, Vector3(0, 0, 1)), n.position - dir * length * 0.5)
		trail.visible = true


## A card has landed: its ribbon goes out, its sparks stop and go.
func _end_trail(f: Array) -> void:
	var trail := f[4] as MeshInstance3D
	if is_instance_valid(trail):
		var tw := create_tween()
		tw.tween_method(func(k: float) -> void:
			if is_instance_valid(trail):
				trail.set_instance_shader_parameter("intensity", k), TRAIL_GLOW, 0.0, 0.25)
		tw.tween_callback(trail.queue_free)
	var sp = f[6]
	if sp != null and is_instance_valid(sp):
		(sp as GPUParticles3D).emitting = false
		get_tree().create_timer(1.2, false).timeout.connect((sp as Node).queue_free)


static var _trail: ShaderMaterial

static func _trail_mat() -> ShaderMaterial:
	if _trail == null:
		_trail = ShaderMaterial.new()
		_trail.shader = load("res://assets/shaders/village/streak.gdshader")
		_trail.set_shader_parameter("width", 0.07)
	return _trail


## A falling card's ribbon of light, in `col` (laid along its path by _flutter).
static func _trail_mesh(col: Color) -> MeshInstance3D:
	var trail := MeshInstance3D.new()
	trail.mesh = QuadMesh.new()
	trail.material_override = _trail_mat()
	trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	trail.set_instance_shader_parameter("col", col)
	trail.set_instance_shader_parameter("intensity", TRAIL_GLOW)
	return trail


## A few sparks of its colour shed off a falling card, left behind in the air.
func _card_sparks(col: Color) -> GPUParticles3D:
	var key := "sparks" + col.to_html()
	if not _card_mats.has(key):
		var pm := ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pm.emission_box_extents = Vector3(0.15, 0.2, 0.01)
		pm.direction = Vector3.UP
		pm.spread = 180.0
		pm.initial_velocity_min = 0.05
		pm.initial_velocity_max = 0.3
		pm.gravity = Vector3(0, -0.25, 0)
		pm.scale_min = 0.5
		pm.scale_max = 1.0
		pm.color = col.lerp(Color.WHITE, 0.3)
		var cr := Curve.new()
		cr.add_point(Vector2(0, 1.0))
		cr.add_point(Vector2(1, 0.0))
		var ct := CurveTexture.new()
		ct.curve = cr
		pm.scale_curve = ct
		var q := QuadMesh.new()
		q.size = Vector2(0.07, 0.07)
		var qm := StandardMaterial3D.new()
		qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		qm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		qm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		qm.disable_fog = true   # (fog added over an added quad lights its whole square)
		qm.albedo_texture = _soft_dot()
		qm.vertex_color_use_as_albedo = true
		qm.albedo_color = Color(2.0, 2.0, 2.0)
		q.material = qm
		_card_mats[key] = [pm, q]
	var pair: Array = _card_mats[key]
	var p := GPUParticles3D.new()
	p.amount = 10 if quality < 2 else 16
	p.lifetime = 1.0
	p.local_coords = false
	p.process_material = pair[0]
	p.draw_pass_1 = pair[1]
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(Vector3(-4, -4, -4), Vector3(8, 8, 8))
	return p


# ================================================================== input ===

func _input(e: InputEvent) -> void:
	if _done or held:
		return   # (held: made ahead, under the title screen)
	if e is InputEventScreenTouch:
		_held = (e as InputEventScreenTouch).pressed
		if _held:
			_tapped = true
			_tap_at = (e as InputEventScreenTouch).position
		_last_input = ""
	elif e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_held = (e as InputEventMouseButton).pressed
		if _held:
			_tapped = true
			_tap_at = (e as InputEventMouseButton).position
		_last_input = ""
	elif e is InputEventJoypadButton or e is InputEventJoypadMotion:
		if (e is InputEventJoypadMotion and absf((e as InputEventJoypadMotion).axis_value) > 0.4) or e is InputEventJoypadButton:
			_last_input = "pad"
	elif e is InputEventKey and (e as InputEventKey).pressed:
		_last_input = "keys"
	if e.is_action_pressed("interact"):
		_tapped = true
		if not (e is InputEventScreenTouch or e is InputEventMouseButton):
			_tap_at = Vector2.INF   # (a key or a button: no place)


func _device() -> String:
	if _last_input == "pad":
		return "controller"
	var d := PauseMenu.device_kind()
	if _last_input == "keys" and d != "computer":
		return "computer"
	return d


## (6 December, the critic's sign-off review, 10: the walk's first hint
## came up under Morrowen's first subtitle, the two on top of each other.)
## While the walk is his and a subtitle is up, the hint sits clear above it
## (HINT_GAP over its top), and back in its own place once it's gone.
const HINT_GAP := 14.0
const HINT_TOP := -170.0
const HINT_BOTTOM := -110.0
var _hint_raised := false

func _hint_clear_of_line() -> void:
	if _hint == null or _ov == null or not is_instance_valid(_ov) or not _roam:
		return
	var line_up: bool = _ov._line.modulate.a > 0.05 and _hint.modulate.a > 0.01
	if line_up:
		var top := _ov._line.get_global_rect().position.y
		if _ov._who.visible and _ov._who.modulate.a > 0.05:
			top = minf(top, _ov._who.get_global_rect().position.y)
		var bottom := top - _root.get_global_rect().end.y - HINT_GAP
		if bottom < HINT_BOTTOM:
			_hint.offset_bottom = bottom
			_hint.offset_top = bottom - (HINT_BOTTOM - HINT_TOP)
			_hint_raised = true
	elif _hint_raised:
		_hint.offset_top = HINT_TOP
		_hint.offset_bottom = HINT_BOTTOM
		_hint_raised = false


## (16 December, Gary: "Click the hound doesn't disappear off screen". The
## instruction came up over half a second and went out over 0.4 s, each on a
## tween of its own that nothing stopped. Clicked within that half second (as
## anyone does who's made the move before: the ring is on the hound before
## the words are up), the two ran together: the fade out finished first, the
## fade in finished after it and left the words up for good; clicked in the
## very first frame, with nothing showing yet, it wasn't told to go at all.
## One tween now, the last one asked for (_hint_tw), and gone means gone
## whatever was showing. `hint_one_tween` false: as it was (the tests'
## before). `hint_shown`: is it up, or coming up (the tests').
static var hint_one_tween := true
var _hint_tw: Tween
var hint_shown := false

func _show_hint(how: Dictionary) -> void:
	_hint.text = String(how.get(_device(), how.phone))
	hint_shown = true
	if not hint_one_tween:
		create_tween().tween_property(_hint, "modulate:a", 1.0, 0.5)
		return
	if _hint_tw != null and _hint_tw.is_valid():
		_hint_tw.kill()
	_hint_tw = create_tween()
	_hint_tw.tween_property(_hint, "modulate:a", 1.0, 0.5)


func _hide_hint() -> void:
	hint_shown = false
	if not hint_one_tween:
		if _hint.modulate.a > 0.0:
			create_tween().tween_property(_hint, "modulate:a", 0.0, 0.4)
		return
	if _hint_tw != null and _hint_tw.is_valid():
		_hint_tw.kill()
	_hint_tw = null
	if _hint.modulate.a > 0.0:
		_hint_tw = create_tween()
		_hint_tw.tween_property(_hint, "modulate:a", 0.0, 0.4)


# ================================================================= helpers ===

func _say(line: Dictionary, always := false) -> void:
	if _skipping and not always:
		return
	var who := String(line.who)
	var host: Node = w if w != null else self
	var secs := VoiceLines.play(host, who, String(line.say), String(line.get("vo", "")))
	var nm: String = w._speaker(who) if w != null else who.capitalize()
	var text: String = w._fmt(String(line.say)) if w != null else String(line.say)
	_mouth(who, secs, text)
	# (24 November, Gary: "running slow when Morrowen is talking. Taking a while
	# to respond to movement": said while the walk is his, a line doesn't take
	# the screen from it, CineOverlay.say's `catch`; his first tap or drag to
	# walk was being spent on Morrowen's line)
	await _ov.say(nm, text, secs, secs > 0.0, not _roam, -1, CineOverlay.read_secs(text) if secs > 0.0 else 0.0, Callable(), true)
	_mouth(who, 0.0, "")
	if secs > 0.0:
		VoiceLines.stop(host)


## The speaker's mouth while their line is up (18 November, Gary's yes:
## mouths in time with the voices): Bram's, the one person here with a face
## to move (the hunter's is in its hood; Morrowen's is a voice). By the
## recording when there is one (`secs` its length), or the made-up pace of
## speech for the words' reading time; `secs` 0 and no text: shut.
func _mouth(who: String, secs: float, text: String) -> void:
	if who != "bram" or not (_bram is Figure3D) or not is_instance_valid(_bram):
		return
	var f := _bram as Figure3D
	if secs <= 0.0 and text == "":
		f.talk_mouth(false)
	elif secs > 0.0 and not VoiceLines.now.is_empty():
		f.talk_mouth(true, secs, VoiceLines.now)
	elif not text.strip_edges().begins_with("("):
		f.talk_mouth(true, clampf(text.length() / 15.0, 0.7, 6.0))


func _wait(secs: float) -> void:
	if _skipping:
		return
	await get_tree().create_timer(secs, false).timeout


func _fade(r: ColorRect, to: float, secs: float) -> void:
	create_tween().tween_property(r, "modulate:a", to, secs)


static func _face(f: Node3D, dir: Vector3) -> void:
	if f is PaperDoll:
		(f as PaperDoll).snap_face(dir)


static func _set_walking(f: Node3D, on: bool) -> void:
	if f is PaperDoll:
		(f as PaperDoll).walking = on


## Plays one of his clips if his model has it (borrowed if need be); false if not.
static func _act(f: Node3D, clip: String) -> bool:
	if f is Figure3D:
		var fig := f as Figure3D
		if fig.anim != null and fig._ensure(clip):
			fig.act(clip)
			return true
	return false


# ================================================================ shaders ===

## A pool of a card's light on the snow: round, soft, nothing at its edge.
const POOL := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, fog_disabled, shadows_disabled, cull_disabled;
uniform vec4 col : source_color = vec4(0.4, 0.3, 0.1, 1.0);
void fragment() {
	float d = clamp(length(UV - 0.5) * 2.0, 0.0, 1.0);
	float k = (1.0 - d) * (1.0 - d);
	ALBEDO = col.rgb * k;
}
"""


## A Sigil card (sigil_card): the face (COLOR.r 1) a painting in a frame of
## gold gone over to its colour, the rune ring burning over it and pulsing;
## the back (0) the game's card back, its gold lit in the colour; the thin
## edge (0.5) all light; a line of light round both faces. `heat` 1 as it
## falls, less once it stands in the snow.
const CARD := """
shader_type spatial;
render_mode cull_back, specular_schlick_ggx;
uniform vec4 col : source_color = vec4(1.0, 0.6, 0.2, 1.0);
uniform sampler2D back_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D face_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D rune_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float has_face = 0.0;
instance uniform float phase = 0.0;
instance uniform float heat = 1.0;
// (15 November, evening) the hunter's cards burning at the end of the duel:
// a flare, then charred from the edges in, eaten away with a glowing edge
instance uniform float burn_k = 0.0;
// (15 November, evening) the card in the child's hand turning white: the
// white climbs it from its lower edge (where the small fingers hold it) to
// its top, a line of light along the turning; 0 the card as it is, 1 white
instance uniform float white_k = 0.0;
// (2 December) the mark of whoever the card's holder serves, burned dark into
// the light: the hooded figure's cards (Hunter.raise_cards); 0 none
uniform sampler2D mark_tex : filter_linear_mipmap, repeat_disable;
instance uniform float mark_k = 0.0;
void fragment() {
	float part = COLOR.r;
	vec2 uv = UV;
	vec2 m = min(uv, 1.0 - uv) * vec2(0.3, 0.42);
	float edge = min(m.x, m.y);                       // to the card's edge (m)
	float line = 1.0 - smoothstep(0.0, 0.01, edge);
	float pulse = 0.72 + 0.28 * sin(TIME * 2.4 + phase);
	vec3 c = col.rgb;
	vec3 alb;
	vec3 em;
	if (part > 0.75) {
		vec2 auv = (uv - vec2(0.075, 0.06)) / vec2(0.85, 0.88);
		float win = step(0.0, auv.x) * step(auv.x, 1.0) * step(0.0, auv.y) * step(auv.y, 1.0);
		vec3 art = texture(face_tex, clamp(auv, 0.0, 1.0)).rgb;
		vec3 field = mix(vec3(0.04, 0.035, 0.07), art * 0.8, has_face);
		vec3 frame = mix(vec3(0.62, 0.46, 0.18), c, 0.4);
		alb = mix(frame, field, win);
		vec2 ruv = vec2((uv.x - 0.5) * 0.3, (uv.y - 0.56) * 0.42) / 0.25 + 0.5;
		vec4 rt = texture(rune_tex, clamp(ruv, 0.0, 1.0));
		float rune = rt.a * max(rt.r, max(rt.g, rt.b)) * step(abs(ruv.x - 0.5), 0.5) * step(abs(ruv.y - 0.5), 0.5) * (1.0 - mark_k);
		em = c * rune * 2.4 * pulse + field * win * 0.35 + frame * (1.0 - win) * 0.6 * c;
	} else if (part > 0.25) {
		alb = c;
		em = c * 2.4;
	} else {
		vec3 b = texture(back_tex, uv).rgb;
		alb = b * 0.6;
		em = b * mix(vec3(1.0), c * 1.4, 0.6) * (0.45 + 0.2 * pulse);
	}
	em += c * line * 2.6;
	if (mark_k > 0.0) {
		// on its face (dark, where the light's ring of runes was) the light
		// itself makes the mark, a little colder than the card's own; on its
		// back (the bright pattern) it's burned in dark, a cold faint edge
		// round it (its own picture blurred, outside the strokes)
		vec2 muv = vec2((uv.x - 0.5) * 0.3, (uv.y - 0.54) * 0.42) / 0.2 + 0.5;
		float inside = step(0.0, muv.x) * step(muv.x, 1.0) * step(0.0, muv.y) * step(muv.y, 1.0);
		vec2 cm = clamp(muv, 0.0, 1.0);
		float ink = texture(mark_tex, cm).r * inside * mark_k;
		float halo = textureLod(mark_tex, cm, 3.0).r * inside * mark_k;
		vec3 cold = mix(c, vec3(0.62, 0.6, 1.0), 0.45);
		if (part > 0.75) {
			alb = mix(alb, cold * 0.6, ink);
			em += cold * ink * 2.6 * pulse + cold * max(halo - ink, 0.0) * 0.6;
		} else if (part < 0.25) {
			alb = mix(alb, vec3(0.02, 0.016, 0.03), ink);
			em = em * (1.0 - ink * 0.97) + cold * max(halo - ink, 0.0) * 1.2;
		}
	}
	float glow = 0.0;
	if (white_k > 0.0) {
		float front = 1.08 - white_k * 1.22;
		float wh = smoothstep(front - 0.06, front + 0.06, uv.y);
		float band = (1.0 - smoothstep(0.0, 0.07, abs(uv.y - front))) * step(white_k, 0.999);
		alb = mix(alb, vec3(0.93, 0.94, 0.96), wh);
		em = mix(em, vec3(0.86, 0.9, 1.0) * 1.25, wh) + vec3(0.9, 0.94, 1.0) * band * 3.0;
	}
	if (burn_k > 0.0) {
		float n = fract(sin(dot(floor(uv * vec2(14.0, 20.0)), vec2(12.9898, 78.233))) * 43758.5453);
		float d = clamp(edge / 0.15, 0.0, 1.0) * 0.72 + n * 0.28;
		float cut = smoothstep(0.3, 1.0, burn_k) * 1.15;
		if (d < cut) { discard; }
		glow = 1.0 - smoothstep(0.0, 0.09, d - cut);
		float flare = burn_k < 0.25 ? burn_k / 0.25 : 1.0 - smoothstep(0.25, 0.55, burn_k);
		float chr = smoothstep(0.2, 0.6, burn_k);
		alb = mix(alb, vec3(0.03, 0.025, 0.025), chr * 0.9);
		em = em * (1.0 + flare * 2.5) * (1.0 - chr * 0.95);
	}
	ALBEDO = alb;
	ROUGHNESS = 0.32;
	SPECULAR = 0.6;
	EMISSION = em * heat + vec3(1.0, 0.62, 0.3) * glow * 5.0;
}
"""


## The Shardlands' ice (6 November; until then near-black glass cones):
## deep blue ice that's looked into. Under the polished facets (the moon's
## and the tear's glints in them) the view goes on into it, bent as ice bends
## it, and ICE_LAYERS layers of it are seen at depth, each fainter: the ice's
## own blue, and thin bright cracks and veins of white light drifting slowly
## inside. The facets' edges catch the light; a fresnel rim of the sky's
## blue at the silhouette; the points brighter, the light gathering in them;
## frost on upward faces and snow drifted up the foot. Opaque, so it costs
## the same on every renderer (the Compatibility one included) and sorts.
const ICE := """
shader_type spatial;
render_mode specular_schlick_ggx, cull_back;
instance uniform float seed = 0.0;
instance uniform float glow = 1.0;
uniform vec3 deep : source_color = vec3(0.025, 0.065, 0.12);
uniform vec3 ice : source_color = vec3(0.22, 0.5, 0.85);
uniform vec3 vein : source_color = vec3(0.75, 0.9, 1.0);
uniform vec3 rim_col : source_color = vec3(0.45, 0.7, 1.0);
uniform float inner_k = 1.0;
uniform float frost_k = 1.0;
uniform float sky_k = 0.0;
uniform float surface_k = 1.0;
uniform float sky_ref = 1.0;
uniform vec3 sky_top : source_color = vec3(0.02, 0.035, 0.08);
uniform vec3 sky_low : source_color = vec3(0.16, 0.2, 0.34);
varying vec3 wp;
varying vec3 lp;
float h3(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float n3(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; lp = VERTEX; }
void fragment() {
	// (29 November, Gary: "make the shard lands look more real"): no facet is
	// a perfect plane. A slow ripple in each face, as ice grows (and a finer
	// one), turns its light and its mirror a little across it; and the face
	// mirrors the sky (sky_ref), its zenith above and its haze at the
	// horizon, brightest at a grazing look.
	vec3 nw0 = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 bump = vec3(n3(lp * 6.0 + seed) - 0.5, n3(lp * 6.0 + seed + 17.0) - 0.5, n3(lp * 6.0 + seed + 31.0) - 0.5) * 0.16
		+ vec3(n3(lp * 23.0 + seed) - 0.5, n3(lp * 23.0 + seed + 5.0) - 0.5, n3(lp * 23.0 + seed + 9.0) - 0.5) * 0.05;
	bump -= nw0 * dot(bump, nw0);
	vec3 nw = normalize(nw0 + bump * surface_k);
	NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
	vec3 vw = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	float ndv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float fres = pow(1.0 - ndv, 3.0);
	// into the ice, bent at the face, and in the crystal's own frame so the
	// veins stay put as the camera moves
	vec3 rd = refract(-vw, nw, 0.77);
	vec3 inside = vec3(0.0);
	float s = seed + UV2.x * 7.0;
	// two planes of fracture, turned by the crystal's own random
	vec3 n1 = normalize(vec3(0.9, 0.35 + 0.3 * sin(s), 0.25 + 0.3 * cos(s * 1.7)));
	vec3 n2 = normalize(vec3(-0.3 + 0.4 * cos(s * 2.3), 0.85, 0.4 * sin(s * 3.1)));
	for (int i = 0; i < ICE_LAYERS; i++) {
		float d = 0.1 + 0.28 * float(i);
		vec3 p = lp * 1.2 + rd * d + vec3(s, s * 0.7, -s);
		float cloud = n3(p * 2.2 - vec3(0.0, TIME * 0.04, 0.0));
		// thin bright sheets where the ice has cracked, here and there
		float fr = pow(1.0 - abs(sin(dot(p, n1) * 2.7 + n3(p * 1.7) * 0.9)), 40.0) * smoothstep(0.45, 0.75, n3(p * 0.9 + 9.0));
		fr += pow(1.0 - abs(sin(dot(p, n2) * 1.7 + n3(p * 1.3 + 4.0) * 0.9)), 40.0) * smoothstep(0.5, 0.8, n3(p * 0.7 + 21.0));
		// motes of light caught in it (round, one in a few cells)
		vec3 cell = floor(p * 11.0);
		float mote = step(0.985, h3(cell)) * smoothstep(0.22, 0.05, length(fract(p * 11.0) - 0.5))
			* (0.6 + 0.4 * sin(TIME * 2.0 + h3(cell + 3.0) * 30.0));
		inside += (ice * (0.3 + 0.55 * cloud) + vein * (fr * 1.3 + mote * 1.6)) * exp(-d * 1.4);
	}
	// the points gather the light
	float tip = smoothstep(0.55, 1.0, UV.y);
	// how near a facet's edge: across the face, and the ring where the point begins
	float half_w = 0.5 * max(UV2.y, 0.001);
	float edge = min(half_w - abs(UV.x - 0.5), 0.5) / max(UV2.y, 0.05);
	float e = 1.0 - smoothstep(0.0, 0.06, edge);
	// frost on the upward faces and snow up the foot
	float upf = clamp(nw.y, 0.0, 1.0);
	float frost = frost_k * smoothstep(0.45, 0.85, upf) * smoothstep(0.4, 0.8, n3(wp * 5.0));
	float foot = frost_k * (1.0 - smoothstep(0.0, 0.18 + 0.2 * n3(wp * 2.5), lp.y));
	frost = max(frost, foot);
	ALBEDO = mix(deep, vec3(0.8, 0.85, 0.93), frost);
	ROUGHNESS = mix(0.04, 0.75, frost);
	METALLIC = 0.0;
	SPECULAR = mix(0.9, 0.3, frost);
	vec3 em = inside * inner_k * glow * (0.55 + 0.45 * ndv);
	em += rim_col * fres * 0.9;
	// the sky in its faces
	vec3 rv = reflect(-vw, nw);
	vec3 sky_c = mix(sky_low, sky_top, smoothstep(-0.05, 0.6, rv.y));
	em += sky_c * sky_ref * (0.25 + 0.75 * fres) * (1.0 - frost);
	em += vein * e * (0.35 + 0.65 * tip) * 0.9;
	em += vein * tip * tip * 0.35 * glow;
	// (14 November) the sky's colours in it once the tear is open (sky_k): its
	// violet, teal and gold, each facet its own by the way it faces and where
	// it stands, drifting slowly; in the rim, the points and the facets' edges
	if (sky_k > 0.001) {
		float hue = n3(wp * 0.06 + nw * 0.9 + vec3(s, 0.0, TIME * 0.045));
		vec3 sc = mix(vec3(0.55, 0.25, 1.0), vec3(0.15, 0.85, 0.95), smoothstep(0.3, 0.5, hue));
		sc = mix(sc, vec3(1.0, 0.75, 0.3), smoothstep(0.56, 0.74, hue));
		float caught = fres * 0.9 + tip * 0.5 + e * 0.4 + 0.1 * clamp(nw.y * 0.5 + 0.5, 0.0, 1.0);
		em += sc * caught * sky_k * 0.8 * glow;
	}
	EMISSION = em * (1.0 - frost * 0.85);
}
"""


# ================================================================== stoop ===

## One of Bram's cards as the player sees it in the snow: its painting in a
## plain frame, no name, cost or numbers (a card with no painting yet: its
## element's colours and sign, CardFace.draw_art). `lit`: the one to play,
## a light round it that breathes.
class PlayCard:
	extends Control
	var id := ""
	var element := ""
	var lit := false
	var _t := 0.0
	const RADIUS := 0.055   # the frame's corners, of the card's width

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var rad := int(size.x * RADIUS)
		var mask := Panel.new()
		mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color.WHITE
		sb.set_corner_radius_all(rad)
		mask.add_theme_stylebox_override("panel", sb)
		add_child(mask)
		var art := Painting.new()
		art.id = id
		art.element = element
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mask.add_child(art)
		var frame := Panel.new()
		frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var fb := StyleBoxFlat.new()
		fb.draw_center = false
		fb.set_corner_radius_all(rad)
		fb.set_border_width_all(maxi(2, int(size.x * 0.018)))
		fb.border_color = Color(0.93, 0.9, 0.78) if lit else Color(0.62, 0.6, 0.55)
		frame.add_theme_stylebox_override("panel", fb)
		add_child(frame)
		set_process(lit)

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		if not lit:
			return
		# the light round it, breathing
		var k := 0.5 + 0.5 * sin(_t * 3.6)
		var rad := int(size.x * RADIUS)
		for i in 6:
			var g := (4.0 + i * 6.0) * (0.8 + 0.4 * k) * size.x / 240.0
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.8, 0.92, 1.0, (0.2 - i * 0.03) * (0.55 + 0.45 * k))
			sb.set_corner_radius_all(rad + int(g))
			draw_style_box(sb, Rect2(Vector2.ZERO, size).grow(g))

	class Painting:
		extends Control
		var id := ""
		var element := ""

		func _draw() -> void:
			var r := Rect2(Vector2.ZERO, size)
			draw_rect(r, Color(0.05, 0.06, 0.09))
			CardFace.draw_art(self, r, id, element, 0.4)


## His name being written across the foot of the Last Page's card
## (WhiteSky._sign_page; NameSign has the stroke): `k` how much of it is
## written, the pen's point a spark of light where it's writing; flare(),
## signed: all of it white for a moment.
class PageSign:
	extends Control
	var k := 0.0
	var alpha := 1.0
	var _flare := 0.0
	var _t := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func flare() -> void:
		k = 1.0
		_flare = 1.0
		create_tween().tween_property(self, "_flare", 0.35, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		if k <= 0.001 or alpha <= 0.001:
			return
		var r := Rect2(size.x * 0.07, size.y * 0.615, size.x * 0.86, size.y * 0.27)
		# a shade behind where it's written: the painting's snow is pale
		var shown := minf(1.0, k * 5.0) * alpha
		for i in 5:
			var g := size.y * 0.012 * (5 - i)
			draw_rect(Rect2(size.x * 0.02, r.position.y - g, size.x * 0.96, r.size.y + g * 2.0), Color(0.02, 0.03, 0.08, 0.085 * shown))
		var lit := clampf(0.8 + 0.2 * sin(_t * 9.0) + _flare, 0.0, 1.6)
		var pen := NameSign.draw(self, r, k, WhiteSky.PAGE_PAPER, alpha, lit)
		if _flare > 0.36:
			# (signed: a wash of its light over the whole card)
			draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.96, 0.86, 0.5 * (_flare - 0.35) / 0.65 * alpha))
		if k < 1.0:
			var u := size.x * 0.012
			for i in 3:
				draw_circle(pen, u * (1.0 + i * 1.5), Color(1.0, 0.96, 0.82, (0.55 - i * 0.16) * alpha))


## The ring of light on the hound to strike: two arcs turning about it and a
## soft round of light, breathing.
class MoveRing:
	extends Control
	var centre := Vector2.ZERO
	var radius := 100.0
	var _t := 0.0

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var k := 0.5 + 0.5 * sin(_t * 3.6)
		var col := Color(0.8, 0.92, 1.0)
		var r := radius * (1.0 + 0.04 * k)
		for i in 5:
			draw_arc(centre, r + i * 3.0, 0.0, TAU, 72, Color(col, (0.16 - i * 0.03) * (0.5 + 0.5 * k)), 6.0, true)
		var wd := maxf(3.0, radius * 0.035)
		for i in 4:
			var a := _t * 0.9 + i * TAU / 4.0
			draw_arc(centre, r, a, a + TAU / 4.0 - 0.5, 20, Color(col, 0.95), wd, true)


## A bend at the small of the back laid over whatever the clip has (and
## before the hands' reach, so the arms reach from where it puts the
## shoulders): `amount` 0..1 of STOOP. Kneeling on one knee, Figure3D's kneel
## curls the back over (the shoulders stay a forearm's length over the
## snow); this tips the back over from the hips, flat, as a man bends to
## take something off the ground, so his hands get down to it.
## Something carried by one of his bones (the child, by his chest:
## WhiteSky._carry_child): kept where it was against that bone when this was
## put on him, each time his bones are posed. It stands in the order of the
## things done to them after every bend of his back and before his arms
## reach, so a hand reaching for a mark on what's carried reaches for where
## it is in this frame.
class Carry:
	extends SkeletonModifier3D
	var bone := -1
	var node: Node3D
	var held: Variant = null   # (Transform3D once taken)
	var nudge := Vector3.ZERO  # (how far it's drawn in to him, in the frame it's kept in: _hug_to)

	func _process_modification_with_delta(_delta: float) -> void:
		var sk := get_skeleton()
		if sk == null or bone < 0 or node == null or not is_instance_valid(node) or not node.is_inside_tree():
			return
		var at := sk.global_transform * sk.get_bone_global_pose(bone)
		var own := node.get_parent() as Node3D
		var by := own.global_basis * nudge if own != null else Vector3.ZERO
		if held == null:
			var g := node.global_transform
			g.origin -= by
			held = at.affine_inverse() * g
			return
		var to := at * (held as Transform3D)
		to.origin += by
		node.global_transform = to


## His feet on sloping ground (30 November, evening, Gary: "Brams foot goes
## through the ground when he's walking up the hill after the battle").
## A walk is made for level ground: he's set on the snow under his middle,
## and his clip puts each foot as far under his hips as it would be on a
## floor. On the crater's wall that floor cuts into the hill: the foot he
## puts forward going up is under the snow (to 15 cm at the bowl's steepest,
## measured: tests/slope_feet_probe), and the one behind hangs over it;
## coming down it's the other way about.
##
## This puts each foot on the ground where it is: every frame, after his
## clip has posed him, each ankle is lifted or let down by how much the snow
## under that foot stands over or under the snow under his middle (`ground`,
## asked at the foot's own place), keeping the height his clip has it off the
## floor (so a foot lifted in a step is still lifted). His hips come down
## for the lower foot to reach (eased slowly, HIPS_EASE: a climbing man's
## hips sit lower between his feet, they don't drop and rise a foot's length
## twice a stride; let follow the feet at once, they did), the knee bends as
## far as it must (the leg's two bones turned in the plane the clip bends
## them in), and the foot is pitched to lie along the slope under it
## (FOOT_PITCH of the slope, no more than FOOT_MOST). Where the foot behind
## him can't quite reach its snow, his hips not being all the way down, it
## goes up on its toe for the rest (TOE_MOST), as a foot pushing off uphill
## does. Level ground gives nothing to do and nothing is changed. Before his arms reach and his back
## bends (it stands first among the things done to his bones after his
## posture), so what he carries comes down with his hips.
## `amount` 0 leaves him as his clip has him (the duel: he's stood on its own
## floor); `under` is how far each foot's ankle and toe were under the snow
## this frame, before and after (the tests').
class SlopeFeet:
	extends SkeletonModifier3D
	const HIPS_EASE := 3.5        # how fast his hips find their height (1/s)
	const HIPS_MOST := 0.3        # the most they come down (m)
	const FOOT_PITCH := 0.85
	const FOOT_MOST := 0.6        # rad
	## (7 December) the slope under a foot measured this far ahead of its
	## ankle (m); `steady` false: as it was (the tests' before)
	const SLOPE_STEP := 0.16
	const SOFT_FROM := 0.93
	static var steady := true
	static var log_feet := false
	const TOE_MOST := 0.75        # rad: the most a foot goes up on its toe to reach
	## He leans into a hill: his back forward by LEAN of the slope ahead of
	## him going up (a third of that back, going down), no more than LEAN_MOST,
	## eased (LEAN_EASE, 1/s). Stood bolt upright on the crater's wall with
	## his knee coming up to his belt, he looked to be marching on the spot.
	const LEAN := 0.32
	const LEAN_MOST := 0.2        # rad
	const LEAN_EASE := 3.0
	var spine: Array = []
	var _lean := 0.0
	## His stride, of the clip's own (1: as it is): on a steep bank each foot
	## is put that share of the way out from under him, so he goes up it in
	## short steps (set by the walk, which slows him by as much and keeps his
	## clip stepping at its own pace: WhiteSky._climb_pace). With the clip's
	## whole stride on the crater's wall his knee came up to his belt at
	## every step. Eased (STRIDE_EASE, 1/s).
	const STRIDE_EASE := 6.0
	var stride := 1.0
	var _stride := 1.0
	var ground: Callable          # (x, z) -> the snow's height there, in the world
	var body: Node3D
	var amount := 1.0
	var hips := -1
	var legs: Array = []          # each [upper leg, lower leg, foot, toe]
	var _drop := 0.0
	var _primed := false
	## (the tests) each foot's [ankle, toe] this frame: how far over the snow
	## under it (m) with its floor's height taken off, as the clip had it and
	## as it's left
	var was: Array = [[0.0, 0.0], [0.0, 0.0]]
	var now: Array = [[0.0, 0.0], [0.0, 0.0]]

	func setup(sk: Skeleton3D) -> bool:
		hips = sk.find_bone("Hips")
		legs.clear()
		for side in ["Left", "Right"]:
			var leg := [sk.find_bone(side + "UpLeg"), sk.find_bone(side + "Leg"), sk.find_bone(side + "Foot"), sk.find_bone(side + "ToeBase")]
			if leg.min() < 0:
				return false
			legs.append(leg)
		spine.clear()
		for nm in ["Spine", "Spine1"]:
			if sk.find_bone(nm) >= 0:
				spine.append(sk.find_bone(nm))
		return hips >= 0

	func _process_modification_with_delta(delta: float) -> void:
		var sk := get_skeleton()
		if sk == null or body == null or not is_instance_valid(body) or not ground.is_valid() or amount <= 0.001 or legs.size() != 2:
			_primed = false
			return
		var xf := sk.global_transform
		var inv := xf.affine_inverse()
		var size := maxf(xf.basis.get_scale().y, 0.0001)
		var base_y := body.global_position.y
		# each foot as his clip has it, and the snow under it against the
		# snow under his middle
		var feet: Array = []
		var low := 0.0
		_stride = lerpf(_stride, clampf(stride, 0.5, 1.0), 1.0 - exp(-STRIDE_EASE * delta)) if _primed else clampf(stride, 0.5, 1.0)
		var mid := body.global_position
		for i in 2:
			var leg: Array = legs[i]
			var a := xf * sk.get_bone_global_pose(int(leg[2])).origin
			var t := xf * sk.get_bone_global_pose(int(leg[3])).origin
			# (a shorter stride: the foot that share of the way out from under him)
			var pull := Vector3(a.x - mid.x, 0.0, a.z - mid.z) * ((_stride - 1.0) * amount)
			a += pull
			t += pull
			var ga := float(ground.call(a.x, a.z)) - base_y
			var gt := float(ground.call(t.x, t.z)) - base_y
			feet.append([a, t, ga, gt, sk.get_bone_global_pose(int(leg[2])).basis])
			low = minf(low, ga)
			was[i] = [a.y - base_y - ga, t.y - base_y - gt]
		# his hips down for the lower foot (eased; at once the first frame)
		var want := clampf(low, -HIPS_MOST, 0.0) * amount
		_drop = want if not _primed else lerpf(_drop, want, 1.0 - exp(-HIPS_EASE * delta))
		_primed = true
		if absf(_drop) > 0.0005:
			var hg := sk.get_bone_global_pose(hips)
			hg.origin += inv.basis * Vector3(0.0, _drop, 0.0)
			sk.set_bone_global_pose(hips, hg)
		# his back into the hill (the way he faces: the skeleton's own +z)
		var ahead := (xf.basis * Vector3.BACK)
		ahead.y = 0.0
		if ahead.length() > 0.001 and not spine.is_empty():
			ahead = ahead.normalized() * 0.35
			var bp := body.global_position
			var rise := (float(ground.call(bp.x + ahead.x, bp.z + ahead.z)) - float(ground.call(bp.x - ahead.x, bp.z - ahead.z))) / 0.7
			var want_lean := clampf(atan(rise) * LEAN * (1.0 if rise > 0.0 else 0.33), -LEAN_MOST, LEAN_MOST) * amount
			_lean = lerpf(_lean, want_lean, 1.0 - exp(-LEAN_EASE * delta))
			if absf(_lean) > 0.002:
				var q := Quaternion(Vector3.RIGHT, _lean / float(spine.size()))
				for b: int in spine:
					sk.set_bone_pose_rotation(b, q * sk.get_bone_pose_rotation(b))
		var ahead_w := xf.basis * Vector3.BACK
		ahead_w.y = 0.0
		ahead_w = ahead_w.normalized() if ahead_w.length() > 0.001 else Vector3.ZERO
		for i in 2:
			var leg: Array = legs[i]
			var f: Array = feet[i]
			var a: Vector3 = f[0]
			var t: Vector3 = f[1]
			# where the ankle belongs: over its own snow as it was over the floor
			var to := inv * Vector3(a.x, a.y + float(f[2]) * amount, a.z)
			_leg_to(sk, int(leg[0]), int(leg[1]), int(leg[2]), to, Vector3.BACK)
			if log_feet:
				var hp := sk.get_bone_global_pose(int(leg[0])).origin
				var l1 := hp.distance_to(sk.get_bone_global_pose(int(leg[1])).origin)
				var l2 := sk.get_bone_global_pose(int(leg[1])).origin.distance_to(sk.get_bone_global_pose(int(leg[2])).origin)
				print("FEET %d ankle %s ground %.3f to %s knee %s drop %.3f stride %.2f reach %.3f" % [i, a, float(f[2]), xf * to, xf * sk.get_bone_global_pose(int(leg[1])).origin, _drop, _stride, hp.distance_to(to) / (l1 + l2)])
			# the foot as the clip turned it, pitched to the slope under it
			var fg := sk.get_bone_global_pose(int(leg[2]))
			var along := Vector3(t.x - a.x, 0.0, t.z - a.z)
			var basis: Basis = f[4]
			if steady and ahead_w.length() > 0.001:
				# (7 December: the slope a step ahead of the ankle the way he
				# faces, not from the ankle to the toe: as a foot pointed down
				# at the step's end, ankle and toe came within 2 cm across and
				# the pitch was dropped, or the slope measured over nothing:
				# the foot snapped 35 degrees in a frame, walking down to the
				# child. Gary: "Bram body glitches before you press something
				# to pick up the baby".)
				var gh := float(ground.call(a.x, a.z))
				var ga2 := float(ground.call(a.x + ahead_w.x * SLOPE_STEP, a.z + ahead_w.z * SLOPE_STEP))
				var pitch := clampf(atan2(ga2 - gh, SLOPE_STEP) * FOOT_PITCH * amount, -FOOT_MOST, FOOT_MOST)
				var short := (xf * fg.origin).y - (a.y + float(f[2]) * amount)
				if short > 0.0:
					pitch -= minf(TOE_MOST, asin(clampf(short * 0.85 / maxf(a.distance_to(t), 0.05), 0.0, 0.95)))
				var axis := (inv.basis * ahead_w.cross(Vector3.UP)).normalized()
				basis = Basis(axis, pitch) * basis
			elif along.length() > 0.02:
				var pitch := clampf(atan2(float(f[3]) - float(f[2]), along.length()) * FOOT_PITCH * amount, -FOOT_MOST, FOOT_MOST)
				# (short of its snow: down onto its toe by what's left)
				var short := (xf * fg.origin).y - (a.y + float(f[2]) * amount)
				if short > 0.004:
					pitch -= minf(TOE_MOST, asin(clampf(short * 0.85 / maxf(a.distance_to(t), 0.05), 0.0, 0.95)))
				var axis := (inv.basis * along.normalized().cross(Vector3.UP)).normalized()
				basis = Basis(axis, pitch) * basis
			sk.set_bone_global_pose(int(leg[2]), Transform3D(basis, fg.origin))
			var a2 := xf * sk.get_bone_global_pose(int(leg[2])).origin
			var t2 := xf * sk.get_bone_global_pose(int(leg[3])).origin
			now[i] = [a2.y - base_y - (float(ground.call(a2.x, a2.z)) - base_y), t2.y - base_y - (float(ground.call(t2.x, t2.z)) - base_y)]

	## A leg's two bones turned so its ankle is at `to` (the skeleton's own
	## frame), or as near as the leg reaches, the knee bending in the plane the
	## clip has it in (`fwd` if the clip has the leg straight).
	func _leg_to(sk: Skeleton3D, up: int, knee: int, foot: int, to: Vector3, fwd: Vector3) -> void:
		var g1 := sk.get_bone_global_pose(up)
		var a := g1.origin
		var b := sk.get_bone_global_pose(knee).origin
		var c := sk.get_bone_global_pose(foot).origin
		var l1 := a.distance_to(b)
		var l2 := b.distance_to(c)
		var reach := to - a
		if l1 < 0.001 or l2 < 0.001 or reach.length() < 0.001 or c.distance_to(a) < 0.001:
			return
		var d := clampf(reach.length(), absf(l1 - l2) + 0.002, (l1 + l2) * 0.999)
		if steady:
			# (7 December: a soft reach. Down the crater's wall the foot in
			# front is asked further down than the leg reaches; at full
			# stretch the knee goes straight in a frame and bends again the
			# next (a knee's place is the square root of what's left of the
			# leg's length), and the leg kicked 10 to 16 cm. Past SOFT_FROM of
			# its length it comes ever more slowly to straight, never quite,
			# the foot a little short of the snow there and its toe (TOE_MOST)
			# making up the rest.)
			var full := (l1 + l2) * 0.999
			var soft := full * SOFT_FROM
			var want_d := maxf(reach.length(), absf(l1 - l2) + 0.002)
			if want_d > soft:
				d = soft + (full - soft) * (1.0 - exp(-(want_d - soft) / (full - soft)))
		var dir := reach.normalized()
		var line := (c - a).normalized()
		var bend := (b - a) - line * (b - a).dot(line)
		var fb := fwd - line * fwd.dot(line)
		if steady:
			# (7 December: a leg all but straight has its knee's side from the
			# clip blended into `fwd`'s as it straightens, not swapped for it
			# under 4 mm: the knee's side flipped and the leg kicked 14 cm in a
			# frame, walking down to the child)
			# and never bent backwards: the clip's straight leg at the heel's
			# strike is a hair past straight, its "bend" behind the leg, and the
			# knee went behind it for a frame as the foot reached down the slope
			var cn := bend.normalized() if bend.length() > 0.0001 else Vector3.ZERO
			var fbn := fb.normalized() if fb.length() > 0.0001 else Vector3.ZERO
			var k := smoothstep(0.004, 0.03, bend.length()) * smoothstep(0.0, 0.4, cn.dot(fbn))
			if fbn != Vector3.ZERO:
				bend = cn * k + fbn * (1.0 - k)
		elif bend.length() < 0.004:
			bend = fb
		if bend.length() < 0.0001:
			return
		# (the knee's side carried round with the leg's line)
		bend = Quaternion(line, dir) * bend.normalized()
		bend = (bend - dir * bend.dot(dir)).normalized()
		var x := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
		var b2 := a + dir * x + bend * sqrt(maxf(0.0, l1 * l1 - x * x))
		sk.set_bone_global_pose(up, Transform3D(Basis(Quaternion((b - a).normalized(), (b2 - a).normalized())) * g1.basis, a))
		var g2 := sk.get_bone_global_pose(knee)
		var c2 := sk.get_bone_global_pose(foot).origin
		var end := a + dir * d
		sk.set_bone_global_pose(knee, Transform3D(Basis(Quaternion((c2 - g2.origin).normalized(), (end - g2.origin).normalized())) * g2.basis, g2.origin))


class Stoop:
	extends SkeletonModifier3D
	var turns: Array = []   # [bone index, Quaternion at full]
	var amount := 0.0

	func _process_modification_with_delta(_delta: float) -> void:
		var sk := get_skeleton()
		if sk == null or amount <= 0.001:
			return
		for t in turns:
			var b: int = t[0]
			sk.set_bone_pose_rotation(b, Quaternion.IDENTITY.slerp(t[1] as Quaternion, amount) * sk.get_bone_pose_rotation(b))


## Pages of light in the air (15 November: the Last Page). `mode`:
## "rise": turning up round `centre` in a spiral, drawn in as they climb to
## `top` and coming again from the snow; "fall": coming slowly down all over
## a round `radius` across, from `top`; "blast" (blast(from)): every one
## flung out from a point, tumbling, and gone. `n` of them, of `col`.
class PageSwirl:
	extends Node3D
	var mode := "rise"
	var centre := Vector3.ZERO
	var radius := 2.0
	var top := 7.0
	var n := 30
	var col := Color(1.0, 0.93, 0.78)
	## ("rise") each page goes up once and is gone, where it would come again from the snow
	var once := false
	var _bits: Array = []   # each [page, angle, r, y, speed, turn, tumble (Vector3), out (Vector3)]
	var _t := 0.0
	var _rng := RandomNumberGenerator.new()
	static var _mesh: QuadMesh
	static var _mats := {}

	## (3 December, Gary's yes to the story critic's 5: "pages of light, like
	## your film's". They were flat cards, beige with black ruled lines, and
	## read as notes or envelopes against the film's lit, curling parchment.)
	## Now each is parchment lit from within: curled a little along its
	## length, its middle brighter than its edges and its edges soft, the
	## writing on it in gold light, and fading as it turns edge-on. `lit_pages`
	## false: the cards, as before.
	static var lit_pages := true
	## (6 December) the leaf a glow fading out before its edges (PAGE_SHADER's light_k)
	static var pages_glow := true
	const PAGE_HALO := 1.4
	const PAGE_HALO_K := 0.3
	## (3 December, evening: at 2.1 every page burned out to a flat cream card,
	## so neither its writing nor the sky behind it showed through)
	const PAGE_GLOW := 1.15
	const PAGE_INK := Color(1.0, 0.68, 0.22)
	const PAGE_CURL := 0.035
	const PAGE_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D paper : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 col : source_color = vec4(1.0, 0.93, 0.78, 1.0);
uniform vec4 ink : source_color = vec4(1.0, 0.78, 0.36, 1.0);
uniform float glow = 1.25;
uniform float curl = 0.035;
// (6 December, the stills after it: added light over the dark sky looked all
// but the same as mixed, beige cards with the writing on them. light_k 1:
// the leaf warmer and brighter in its middle, fainter to its edges, so it's
// a page of light with gold writing in it, not a card. Faded out to nothing
// well before its edges, it was a fuzzy ball with no page's shape left)
uniform float light_k = 1.0;
// (6 December, Gary's yes to the critic's 35: its glow spilling a little past
// its edge into the dark, a soft halo. The quad drawn `halo` times as big,
// the page in its middle, and outside the page a warm glow falling off with
// the distance from its edge, halo_k strong)
uniform float halo = 1.0;
uniform float halo_k = 0.0;
void vertex() {
	// bowed along its length, as a page off a book's spine is
	float u = VERTEX.x / 0.125;
	VERTEX.z += curl * (u * u - 0.35);
	VERTEX.xy *= halo;
}
void fragment() {
	vec2 puv = (UV - 0.5) * halo + 0.5;
	vec2 out_by = max(abs(puv - 0.5) - 0.5, vec2(0.0));
	float inside = step(max(out_by.x, out_by.y), 0.0);
	vec4 p = texture(paper, clamp(puv, 0.0, 1.0)) * inside;
	float face = abs(dot(NORMAL, VIEW));
	float facing = smoothstep(0.05, 0.6, face);
	// (3 December, the critic's third review, 5: light, not paper) the
	// writing glows and fades: brightest as the page turns its face to you,
	// and breathing on its own clock, each page out of step with the next
	vec3 w = NODE_POSITION_WORLD;
	float breath = 0.5 + 0.5 * sin(TIME * 1.9 + w.x * 3.1 + w.y * 1.7 + w.z * 2.3 + UV.y * 2.5);
	float writ = p.g * facing * mix(0.35, 1.0, breath);
	// (4 December, the critic's fourth review, 2: far off, the pages read as
	// notepaper, dark ink on cream. The leaf fainter now and its runes a
	// gold-white light, so small and far away they read as light)
	vec3 lit0 = col.rgb * mix(0.55, 0.85, p.r);
	vec3 lit1 = col.rgb * vec3(1.0, 0.86, 0.62) * mix(0.6, 1.6, p.r * p.r);
	vec3 lit = mix(lit0, lit1, light_k);
	vec3 c = mix(lit, mix(ink.rgb, vec3(1.0), 0.45) * mix(2.8, 3.4, light_k), writ);
	ALBEDO = c * glow;
	// (a little see-through: the sky shows through the leaf; its writing less so)
	// (6 December, the critic's sign-off review, 20: still read as paper,
	// beige cards against the night, the leaf mixed over the dark sky to a
	// muddy cream. Added now, as light is: the leaf a soft warm glow, its
	// middle brightest, its deckled edges fading, the writing gold on it, and
	// nothing of it darker than the sky behind)
	float a0 = p.a * mix(0.12, 0.42, facing) * mix(0.55, 1.0, p.r);
	float a1 = p.a * mix(0.1, 0.5, facing) * mix(0.3, 1.0, p.r);
	float a = clamp(mix(a0, a1, light_k) + p.a * writ * 0.7, 0.0, 1.0);
	// the halo: round the page, outside it (and under its soft edge)
	// (falling to nothing at the quad's own edge, and filling in under the
	// page's soft edge where the page fades: drawn first with a ring of dark
	// between the two and a hard frame round the outside)
	float hd = length(out_by);
	float reach = max((halo - 1.0) * 0.5 * 0.9, 0.001);
	// (and dying away from the page's edge at once, no flat band: with a
	// smoothstep it held level for a while and then ended, a frame round it,
	// the critic's 40)
	float fall = exp(-hd * 5.0 / reach) * (1.0 - smoothstep(reach * 0.45, reach, hd));
	float h = halo_k * fall * mix(0.5, 1.0, facing) * (1.0 - p.a * 0.85);
	ALBEDO = mix(col.rgb * vec3(1.0, 0.84, 0.6) * glow, ALBEDO, clamp(a / max(a + h, 0.001), 0.0, 1.0));
	ALPHA = clamp(a + h, 0.0, 1.0);
}
"""

	func _ready() -> void:
		_rng.seed = 77 + n
		if _mesh == null:
			_mesh = QuadMesh.new()
			_mesh.size = Vector2(0.25, 0.35)
			_mesh.subdivide_width = 6
		var key := col.to_html() + ("_lit" if lit_pages else "") + ("_glow" if pages_glow else "")
		if not _mats.has(key):
			if lit_pages:
				var sh := Shader.new()
				sh.code = PAGE_SHADER
				var sm := ShaderMaterial.new()
				sm.shader = sh
				sm.set_shader_parameter("paper", _lit_paper())
				sm.set_shader_parameter("col", col)
				sm.set_shader_parameter("ink", PAGE_INK)
				sm.set_shader_parameter("glow", PAGE_GLOW)
				sm.set_shader_parameter("curl", PAGE_CURL)
				sm.set_shader_parameter("light_k", 1.0 if pages_glow else 0.0)
				sm.set_shader_parameter("halo", PAGE_HALO if pages_glow else 1.0)
				sm.set_shader_parameter("halo_k", PAGE_HALO_K if pages_glow else 0.0)
				_mats[key] = sm
			else:
				var m := StandardMaterial3D.new()
				m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				m.cull_mode = BaseMaterial3D.CULL_DISABLED
				m.albedo_texture = _paper()
				# (its own colour, no brighter: half as bright again they were
				# blank white cards, their writing burned out)
				m.albedo_color = Color(col.r * 0.96, col.g * 0.96, col.b * 0.96)
				_mats[key] = m
		for i in n:
			var mi := MeshInstance3D.new()
			mi.mesh = _mesh
			mi.material_override = _mats[key]
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.scale = Vector3.ONE * _rng.randf_range(0.7, 1.25)
			add_child(mi)
			var bit := [mi, _rng.randf() * TAU, 0.0, 0.0, 0.0, 0.0,
				Vector3(_rng.randf_range(-3.0, 3.0), _rng.randf_range(-4.0, 4.0), _rng.randf_range(-3.0, 3.0)), Vector3.ZERO]
			_spawn(bit, true)
			_bits.append(bit)
		_place()

	## A page set off again (`first`: anywhere on its way, as the picture opens).
	func _spawn(bit: Array, first := false) -> void:
		if mode == "rise":
			bit[2] = radius * _rng.randf_range(0.75, 1.15)
			bit[3] = (_rng.randf() * top * 0.45) if first else 0.05
			bit[4] = _rng.randf_range(1.3, 2.4)      # up, m/s
			bit[5] = _rng.randf_range(1.7, 2.9)      # round, rad/s
		else:
			bit[1] = _rng.randf() * TAU
			bit[2] = radius * sqrt(_rng.randf())
			bit[3] = (_rng.randf() * top) if first else top * _rng.randf_range(0.9, 1.1)
			bit[4] = _rng.randf_range(0.55, 1.15)    # down, m/s
			bit[5] = _rng.randf_range(-0.25, 0.25)

	## (30 November) Drawn in out of the air into a great wheel of pages,
	## turning: a ring `r` across its middle about `at`, standing up, square
	## on to `facing` (Orlanthe's halo as her seal is written). Each page
	## comes to its place on the ring over WHEEL_IN s and goes round with it.
	const WHEEL_IN := 0.8
	var _wheel_at := Vector3.ZERO
	var _wheel_x := Vector3.RIGHT
	var _wheel_r := 2.6
	var _wheel_k := 0.0
	var _wheel_from: Array = []

	func wheel(at: Vector3, facing: Vector3, r: float) -> void:
		mode = "wheel"
		_wheel_at = at
		facing.y = 0.0
		facing = facing.normalized() if facing.length() > 0.01 else Vector3.FORWARD
		_wheel_x = facing.cross(Vector3.UP).normalized()
		_wheel_r = r
		_wheel_k = 0.0
		_wheel_from.clear()
		for bit in _bits:
			_wheel_from.append((bit[0] as MeshInstance3D).position)
			bit[5] = _rng.randf_range(0.82, 1.18)   # (how far out on the ring it rides)

	## (30 November, evening: the Last Page closes) Every page drawn back to
	## one place (`to`: her book), each setting off in its own time over the
	## first GATHER_STAGGER of `secs`, round and in on a closing spiral, up
	## and over as it comes, smaller, and gone as it gets there. All in by
	## `secs`; `gathered` counts them in.
	const GATHER_STAGGER := 0.45
	var gathered := 0
	var _gather_to := Vector3.ZERO
	var _gather_secs := 1.0
	var _gather_t := 0.0
	var _gather_from: Array = []   # each [where it was, when it sets off, which way round, its size]

	func gather(to: Vector3, secs: float) -> void:
		mode = "gather"
		_gather_to = to
		_gather_secs = maxf(0.1, secs)
		_gather_t = 0.0
		gathered = 0
		_gather_from.clear()
		for bit in _bits:
			var mi: MeshInstance3D = bit[0]
			_gather_from.append([mi.position, _rng.randf() * GATHER_STAGGER, 1.0 if _rng.randf() < 0.5 else -1.0, mi.scale.x])

	## Pages rising (mode "rise") climb `k` times as fast from now on.
	func speed_up(k: float) -> void:
		for bit in _bits:
			bit[4] = float(bit[4]) * k

	func blast(from: Vector3) -> void:
		mode = "blast"
		for bit in _bits:
			var mi: MeshInstance3D = bit[0]
			var out := mi.global_position - from
			out.y = absf(out.y) * 0.3 + 0.6
			bit[7] = out.normalized() * _rng.randf_range(4.5, 10.0)
			bit[6] = (bit[6] as Vector3) * 3.0

	func _process(delta: float) -> void:
		_t += delta
		for bit in _bits:
			match mode:
				"rise":
					bit[3] = float(bit[3]) + float(bit[4]) * delta
					bit[1] = float(bit[1]) + float(bit[5]) * delta
					if float(bit[3]) > top:
						if once:
							(bit[0] as MeshInstance3D).visible = false   # (gone up: not coming again)
						else:
							_spawn(bit)
				"fall":
					bit[3] = float(bit[3]) - float(bit[4]) * delta
					bit[1] = float(bit[1]) + float(bit[5]) * delta
					if float(bit[3]) < 0.06:
						_spawn(bit)
				"blast":
					var mi: MeshInstance3D = bit[0]
					mi.position += (bit[7] as Vector3) * delta
					bit[7] = (bit[7] as Vector3) * (1.0 - 0.25 * delta) + Vector3(0, -0.8, 0) * delta
			var page: MeshInstance3D = bit[0]
			page.rotation += (bit[6] as Vector3) * delta
		if mode == "wheel":
			_wheel_k = minf(1.0, _wheel_k + delta / WHEEL_IN)
			var ease_k := _wheel_k * _wheel_k * (3.0 - 2.0 * _wheel_k)
			for i in _bits.size():
				var bit: Array = _bits[i]
				# (round faster as it closes up: 1.1 turning to 2.6 rad/s)
				bit[1] = float(bit[1]) + lerpf(1.1, 2.6, ease_k) * delta
				var a := float(bit[1])
				var on_ring := _wheel_at + (_wheel_x * cos(a) + Vector3.UP * sin(a)) * (_wheel_r * float(bit[5]))
				(bit[0] as MeshInstance3D).position = (_wheel_from[i] as Vector3).lerp(on_ring, ease_k)
		elif mode == "gather":
			_gather_t += delta
			for i in _bits.size():
				var mi: MeshInstance3D = _bits[i][0]
				if not mi.visible:
					continue
				var g: Array = _gather_from[i]
				var k := clampf((_gather_t / _gather_secs - float(g[1])) / (1.0 - GATHER_STAGGER), 0.0, 1.0)
				var e := k * k
				var rel := ((g[0] as Vector3) - _gather_to).rotated(Vector3.UP, e * 3.4 * float(g[2]))
				mi.position = _gather_to + rel * (1.0 - e) + Vector3(0.0, sin(e * PI) * 0.8, 0.0)
				mi.scale = Vector3.ONE * float(g[3]) * (1.0 - 0.75 * e)
				if k >= 1.0:
					mi.visible = false
					gathered += 1
		elif mode != "blast":
			_place()

	func _place() -> void:
		for bit in _bits:
			var page: MeshInstance3D = bit[0]
			var y := float(bit[3])
			var r := float(bit[2])
			if mode == "rise":
				# (drawn in towards the light as they climb)
				r = lerpf(r, 0.35, smoothstep(0.0, 1.0, y / top) * 0.85)
			var sway := Vector3(sin(_t * 0.9 + float(bit[1]) * 3.0), 0.0, cos(_t * 0.7 + float(bit[1]) * 2.0)) * (0.25 if mode == "fall" else 0.0)
			page.position = centre + Vector3(cos(float(bit[1])) * r, y, sin(float(bit[1])) * r) + sway

	## A sheet of paper: cream, a few lines of writing, its edges a little dark.
	static var _paper_tex: Texture2D

	## The lit page's picture: red, how lit the parchment is there (brighter
	## in its middle, mottled); green, its writing (lines of a fine hand,
	## ragged at their ends); alpha, its shape (soft, a little torn at the
	## edges).
	static var _lit_tex: Texture2D

	static func _lit_paper() -> Texture2D:
		if _lit_tex != null:
			return _lit_tex
		var w := 96
		var h := 128
		var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
		var nz := FastNoiseLite.new()
		nz.seed = 51
		nz.frequency = 0.09
		for y in h:
			for x in w:
				var cx := (x + 0.5) / w * 2.0 - 1.0
				var cy := (y + 0.5) / h * 2.0 - 1.0
				var lit := clampf(1.0 - 0.55 * (cx * cx + cy * cy) + 0.18 * nz.get_noise_2d(x, y), 0.0, 1.0)
				var edge := minf(minf(x, w - 1 - x), minf(y, h - 1 - y)) / 4.0
				var a := clampf(edge + 0.25 * nz.get_noise_2d(x * 3.0, y * 3.0), 0.0, 1.0)
				img.set_pixel(x, y, Color(lit, 0.0, 0.0, a))
		# (3 December, the critic's third review, 5: no ruled lines) the
		# writing as a hand of small runes, loops and strokes, along a few
		# wandering lines, broken into words, no two lines alike
		var rng := RandomNumberGenerator.new()
		rng.seed = 913
		var base_y := 20.0
		while base_y < h - 22:
			var x0 := 12.0 + rng.randf_range(0.0, 8.0)
			var x_end := w - 12.0 - rng.randf_range(0.0, 22.0)
			var tilt := rng.randf_range(-0.05, 0.05)
			var gx := x0
			while gx < x_end:
				var gy := base_y + tilt * (gx - x0) + 1.2 * sin(gx * 0.21 + base_y)
				_lit_glyph(img, Vector2(gx, gy), rng)
				gx += rng.randf_range(4.5, 6.5)
				if rng.randf() < 0.22:
					gx += rng.randf_range(4.0, 7.0)   # between words
			base_y += rng.randf_range(11.0, 16.0)
		img.generate_mipmaps()
		_lit_tex = ImageTexture.create_from_image(img)
		return _lit_tex

	## One rune of the lit pages' hand at `at` (its foot): a loop, a stroke
	## or a hook, drawn into the green (ink) channel.
	static func _lit_glyph(img: Image, at: Vector2, rng: RandomNumberGenerator) -> void:
		var kind := rng.randi() % 4
		var pts: Array[Vector2] = []
		var r := rng.randf_range(1.6, 2.4)
		match kind:
			0:   # a loop
				for i in 14:
					var t := TAU * i / 13.0
					pts.append(at + Vector2(cos(t) * r * 0.8, -r - sin(t) * r))
			1:   # an upright with a hook
				for i in 8:
					pts.append(at + Vector2(0.0, -i * 0.7))
				for i in 5:
					pts.append(at + Vector2(i * 0.6, -5.0 + i * 0.35))
			2:   # a slant and a cross-stroke
				for i in 8:
					pts.append(at + Vector2(i * 0.45, -i * 0.65))
				for i in 6:
					pts.append(at + Vector2(-0.5 + i * 0.7, -2.6))
			_:   # an arc open at the top
				for i in 10:
					var t := PI * i / 9.0
					pts.append(at + Vector2(-cos(t) * r, -r + sin(t) * r))
		for q in pts:
			var ix := int(round(q.x))
			var iy := int(round(q.y))
			for dy in 2:
				for dx in 2:
					var px := ix + dx
					var py := iy + dy
					if px < 0 or py < 0 or px >= img.get_width() or py >= img.get_height():
						continue
					var c := img.get_pixel(px, py)
					c.g = maxf(c.g, 1.0 if dx == 0 and dy == 0 else 0.55)
					img.set_pixel(px, py, c)

	static func _paper() -> Texture2D:
		if _paper_tex != null:
			return _paper_tex
		var w := 48
		var h := 64
		var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in h:
			for x in w:
				var edge := minf(minf(x, w - 1 - x), minf(y, h - 1 - y)) / 5.0
				var v := 0.8 + 0.2 * clampf(edge, 0.0, 1.0)
				# (lines of writing, ragged at their ends)
				var row := y % 7
				if y > 8 and y < h - 8 and row < 2 and x > 6 and x < w - 7 - ((y * 13) % 11):
					v *= 0.62
				img.set_pixel(x, y, Color(v, v, v, 1.0))
		_paper_tex = ImageTexture.create_from_image(img)
		return _paper_tex


## A limb turned to point at something, laid over whatever its clip has it
## doing: the bone `bone` turned so that the next one down (`tip`) lies on
## the line to `at` (a place in the world), by `amount` (0: the clip's own
## .. 1: straight at it). The hunter's arm put out at the child: its model
## has no clip for that.
class Aim:
	extends SkeletonModifier3D
	var bone := -1
	var tip := -1
	var at := Vector3.ZERO
	var amount := 0.0

	func _process_modification_with_delta(_delta: float) -> void:
		var sk := get_skeleton()
		if sk == null or bone < 0 or tip < 0 or amount <= 0.001:
			return
		var g := sk.get_bone_global_pose(bone)
		var now := sk.get_bone_global_pose(tip).origin - g.origin
		var want := sk.global_transform.affine_inverse() * at - g.origin
		if now.length() < 0.001 or want.length() < 0.001:
			return
		var q := Quaternion.IDENTITY.slerp(Quaternion(now.normalized(), want.normalized()), clampf(amount, 0.0, 1.0))
		sk.set_bone_global_pose(bone, Transform3D(Basis(q) * g.basis, g.origin))


## A hand held out for something (30 November, evening; Gary: "Shard hunter
## arms are still weird and deformed"). The hooded figure's arm is aimed at
## the child (Aim), but its hand was left however its clip had it: bent back
## at the wrist with its fingers in the air, a hand put up to stop someone.
## This turns the hand's bone, by `amount`, so the hand lies on down the
## forearm's line with its palm up and a little in towards its body: a hand
## held out to be given what it has come for.
## The hand's own frame is the one tools/hunter_arms.py built it in, found
## again here from the bones at rest: its fingers on down the forearm (y),
## its palm to the body (z), its thumb forward (x; a left hand is the right
## one in a mirror).
class Offer:
	extends SkeletonModifier3D
	var hand := -1
	var fore := -1
	var left := false
	var amount := 0.0
	## How far the palm is rolled in towards the body from flat up (radians).
	var roll := 0.85

	func _frame(y: Vector3, z_like: Vector3) -> Basis:
		var z := (z_like - y * z_like.dot(y)).normalized()
		var x := z.cross(y) if left else y.cross(z)
		return Basis(x, y, z)

	func _process_modification_with_delta(_delta: float) -> void:
		var sk := get_skeleton()
		if sk == null or hand < 0 or fore < 0 or amount <= 0.001:
			return
		var g := sk.get_bone_global_pose(hand)
		var y := g.origin - sk.get_bone_global_pose(fore).origin
		var rest := sk.get_bone_global_rest(hand)
		var yr := rest.origin - sk.get_bone_global_rest(fore).origin
		if y.length() < 0.001 or yr.length() < 0.001:
			return
		y = y.normalized()
		yr = yr.normalized()
		var lat := Vector3(-1.0 if left else 1.0, 0.0, 0.0)
		var up := (sk.global_transform.basis.inverse() * Vector3.UP).normalized()
		# (the palm up, rolled a little in towards its own middle)
		var want := _frame(y, up.rotated(y, roll * (1.0 if left else -1.0)))
		var was := _frame(yr, lat)
		var to := (want * was.inverse() * rest.basis.orthonormalized()).orthonormalized()
		var now := g.basis.orthonormalized()
		sk.set_bone_global_pose(hand, Transform3D(Basis(now.get_rotation_quaternion().slerp(to.get_rotation_quaternion(), clampf(amount, 0.0, 1.0))), g.origin))


# ================================================================= hunter ===

## The faceless hunter: taller than a man, a ragged cloak the colour of old
## ash, a hood with nothing in it, long arms, cards of white light in one hand,
## and the storm trailing off it like smoke. Drawn here until Gary's model
## (assets/models/characters/shard_hunter.glb) takes its place.
class Hunter:
	extends Node3D

	const MODEL := "res://assets/models/characters/shard_hunter.glb"
	## (29 November) how far its detail holds before the import's simpler
	## versions of it take over: never, in any shot it's in.
	const HUNTER_LOD_BIAS := 100.0
	var _cloth: ShaderMaterial
	var _cards: Array = []
	## (6 December) how strong and how far the warm light of each card
	## catching is: at 1 (2.4, 1.4 m) the five together lit its robe gold
	var card_light_k := 1.0
	var _yaw := 0.0
	var _t := 0.0
	var _hand: Node3D
	var _fade := 0.0
	## Gary's model's meshes, for the fade; empty with the drawn hunter.
	var _geometry: Array = []
	## Gary's model's clips (null with the drawn hunter).
	var _ap: AnimationPlayer
	## Gary's model's bones, and its arm put out (reach_for), its hand held
	## out at the end of it (WhiteSky.Offer).
	var _skel: Skeleton3D
	var _aims: Array = []
	var _offer: WhiteSky.Offer
	## How high the cards fan: by the hood of the drawn hunter (2.76 m) or
	## of Gary's (2.29 m; 28 November his Smart Mesh remake, tools/rig_person.sh
	## shard_hunter, the game's 30 clips carried across).
	var _card_top := 2.6

	func _ready() -> void:
		var body := Node3D.new()
		add_child(body)
		if ResourceLoader.exists(MODEL):
			# Gary's faceless hunter (4 November, Tripo3D, rigged and cut like
			# Hale: 2.29 m, facing +z), playing its own idle
			var m := (load(MODEL) as PackedScene).instantiate() as Node3D
			body.add_child(m)
			var ap := m.find_child("AnimationPlayer", true, false) as AnimationPlayer
			_ap = ap
			if ap != null and ap.has_animation("idle"):
				ap.get_animation("idle").loop_mode = Animation.LOOP_LINEAR
				ap.play("idle")
			if ap != null and ap.has_animation("walk"):
				ap.get_animation("walk").loop_mode = Animation.LOOP_LINEAR
			# (11 November, Gary: the hunter "before brams battle has deformed
			# right hand": his clips curl his long fingers and the skin
			# doesn't follow, Figure3D.FROZEN; kept as modelled. 28 November,
			# Gary's yes: the Smart Mesh remake's rig fits its hands, and its
			# fingers move with its moves now)
			_skel = m.find_child("Skeleton3D", true, false) as Skeleton3D
			# (29 November, Gary: "When hooded figure reaches out his hands
			# they are all distorted". Its Smart Mesh hand has three bones'
			# worth of skin on two finger joints, so its moves' finger curls
			# balled each hand into a lump. Its long fingers are kept as
			# modelled again, the hands moving whole from the wrist.)
			Figure3D.keep_fingers(_skel)
			# (18 November, Gary's yes: its "cloak moving in the wind on the
			# rim". The wind has its robe as it has Bram's coat: wind())
			# (and its robe's weave: the normal map made for it this
			# afternoon, as it wears in the village; weather() keeps it)
			Figure3D.dress_normal_map(m, "shard_hunter")
			_wind_mat = ShardSet.weather(m, true)
			if _wind_mat != null:
				_wind_mat.set_shader_parameter("wind_k", 0.0)
			for g in m.find_children("*", "GeometryInstance3D", true, false):
				_geometry.append(g)
				# (29 November, Gary: "everytime we see the hooded figure its
				# model looks broken with holes in it". Seen from the bowl or
				# down the hill it was drawn from the import's simpler
				# stand-ins of itself, and its open cloth of 9,549 edges came
				# apart in them. Always its whole self now: one figure.)
				(g as GeometryInstance3D).lod_bias = HUNTER_LOD_BIAS
			_card_top = 2.2
			_hand = Node3D.new()
			_hand.position = Vector3(0.45, 1.3, 0.35)
			add_child(_hand)
			_add_smoke()
			_set_fade(_fade)
			return
		_cloth = ShaderMaterial.new()
		var sh := Shader.new()
		sh.code = CLOTH
		_cloth.shader = sh
		# the cloak: wide at the hem, ragged, moving in the wind
		var cloak := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.24
		cm.bottom_radius = 0.78
		cm.height = 2.05
		cm.radial_segments = 22
		cm.rings = 10
		cloak.mesh = cm
		cloak.material_override = _cloth
		cloak.position.y = 1.02
		body.add_child(cloak)
		var shoulders := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.5
		sm.height = 0.62
		shoulders.mesh = sm
		shoulders.material_override = _cloth
		shoulders.position.y = 2.02
		shoulders.scale = Vector3(1.0, 0.42, 0.62)
		body.add_child(shoulders)
		# the hood: deep, peaked, its opening a hollow of darkness
		var hood := MeshInstance3D.new()
		var hm := CylinderMesh.new()
		hm.top_radius = 0.02
		hm.bottom_radius = 0.3
		hm.height = 0.72
		hm.radial_segments = 16
		hood.mesh = hm
		hood.material_override = _cloth
		hood.position = Vector3(0, 2.4, -0.05)
		hood.rotation_degrees = Vector3(-14, 0, 0)
		body.add_child(hood)
		var void_mi := MeshInstance3D.new()
		var vm := SphereMesh.new()
		vm.radius = 0.2
		vm.height = 0.4
		void_mi.mesh = vm
		var vmat := StandardMaterial3D.new()
		vmat.albedo_color = Color.BLACK
		vmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		void_mi.material_override = vmat
		void_mi.position = Vector3(0, 2.3, 0.1)
		void_mi.scale = Vector3(0.8, 1.05, 0.55)
		body.add_child(void_mi)
		for side in [-1.0, 1.0]:
			var arm := MeshInstance3D.new()
			var am := CapsuleMesh.new()
			am.radius = 0.075
			am.height = 1.25
			arm.mesh = am
			arm.material_override = _cloth
			arm.position = Vector3(0.5 * side, 1.5, 0.05)
			arm.rotation = Vector3(0.12, 0, 0.12 * side)
			body.add_child(arm)
		_hand = Node3D.new()
		_hand.position = Vector3(0.6, 0.95, 0.2)
		add_child(_hand)
		_add_smoke()
		_set_fade(_fade)

	func _add_smoke() -> void:
		var p := GPUParticles3D.new()
		p.amount = 60
		p.lifetime = 3.0
		p.preprocess = 3.0
		var pm := ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pm.emission_box_extents = Vector3(0.5, 1.1, 0.4)
		pm.direction = Vector3(-1, 0.15, 0.3)
		pm.spread = 20.0
		pm.initial_velocity_min = 0.6
		pm.initial_velocity_max = 1.6
		pm.gravity = Vector3.ZERO
		pm.scale_min = 0.6
		pm.scale_max = 1.6
		var cr := Curve.new()
		cr.add_point(Vector2(0, 0.0))
		cr.add_point(Vector2(0.25, 1.0))
		cr.add_point(Vector2(1, 0.0))
		var ct := CurveTexture.new()
		ct.curve = cr
		pm.alpha_curve = ct
		p.process_material = pm
		var q := QuadMesh.new()
		q.size = Vector2(0.7, 0.7)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_texture = DuelFX.dot_tex()
		m.albedo_color = Color(0.8, 0.84, 0.95, 0.22)
		m.vertex_color_use_as_albedo = true
		q.material = m
		p.draw_pass_1 = q
		p.position.y = 1.1
		p.name = "Smoke"
		add_child(p)

	## Walks to `to` (on the snow) over `secs` on its own walk clip, its feet
	## kept to the ground (the clip's pace, Figure3D.OWN_GAIT shard_hunter,
	## by how far it goes and how fast), then stands; the drawn hunter glides.
	func walk_to(to: Vector3, secs: float) -> void:
		var from := position
		var dist := Vector3(to.x - from.x, 0, to.z - from.z).length()
		if dist < 0.01:
			return
		look_at_dir(to - from)
		var pace: float = Figure3D.OWN_GAIT.get("shard_hunter", {}).get("walk", 2.41) * scale.x
		if _ap != null and _ap.has_animation("walk"):
			_ap.play("walk", 0.35, clampf(dist / maxf(0.1, secs) / pace, 0.3, 1.2))
		var tw := create_tween()
		tw.tween_property(self, "position", to, secs)
		await tw.finished
		if _ap != null and _ap.has_animation("idle"):
			_ap.play("idle", 0.45)

	func look_at_dir(dir: Vector3) -> void:
		dir.y = 0.0
		if dir.length() > 0.001:
			rotation.y = atan2(dir.x, dir.z)

	func fade_to(to: float, secs: float) -> void:
		# (2 December, night: one fade at a time. Sent off by Bram coming near
		# while it was still forming, its fading in went on under its going,
		# the two pulling it each way: _figure_near)
		stop_fade()
		var tw := create_tween()
		_fade_tw = tw
		tw.tween_method(_set_fade, _fade, to, secs)
		await tw.finished

	var _fade_tw: Tween

	## The fade it's in the middle of, stopped where it is.
	func stop_fade() -> void:
		if _fade_tw != null and _fade_tw.is_valid():
			_fade_tw.kill()
		_fade_tw = null

	## The wind in its robe: 0 hanging still .. 1 streaming (Gary's model
	## only; the drawn one's cloak moves in its own shader).
	var _wind_mat: ShaderMaterial
	var wind_now := 0.0

	func wind(k: float) -> void:
		wind_now = clampf(k, 0.0, 1.25)
		if _wind_mat != null:
			_wind_mat.set_shader_parameter("wind_k", wind_now)
			# (from in front of it, whichever way it stands: its robe is
			# modelled already streaming out behind it, and blown any other
			# way its tatters were pushed across the way they hang)
			if is_inside_tree():
				var back := -global_basis.z
				back.y = 0.0
				if back.length() > 0.01:
					_wind_mat.set_shader_parameter("wind_dir", back.normalized())

	func _set_fade(k: float) -> void:
		_fade = k
		if _cloth != null:
			_cloth.set_shader_parameter("fade", k)
		# Gary's model: faded as a whole (Forward+ and Mobile; the drawn one
		# fades in its own shader)
		for g in _geometry:
			if is_instance_valid(g):
				(g as GeometryInstance3D).transparency = clampf(1.0 - k, 0.0, 1.0)
		var sm := get_node_or_null("Smoke") as GPUParticles3D
		if sm != null:
			sm.emitting = k > 0.05

	## Its arm put out at `at` (a place in the world) over `secs`, and held
	## there: the upper arm turned to it, the forearm straightened after it
	## (WhiteSky.Aim, over its idle; only Gary's model has an arm to move).
	## `arm`: "Right" or "Left".
	func reach_for(at: Vector3, secs: float, arm := "Right") -> void:
		if _skel == null:
			return
		if _aims.is_empty():
			for pair in [[arm + "Arm", arm + "ForeArm", 1.0], [arm + "ForeArm", arm + "Hand", 0.8]]:
				var b := _skel.find_bone(String(pair[0]))
				var t := _skel.find_bone(String(pair[1]))
				if b < 0 or t < 0:
					continue
				var aim := WhiteSky.Aim.new()
				aim.bone = b
				aim.tip = t
				aim.set_meta("most", float(pair[2]))
				_skel.add_child(aim)
				_aims.append(aim)
			# (30 November, evening: and its hand held out, palm up, on down the
			# forearm's line: WhiteSky.Offer; after the arm is aimed)
			var hb := _skel.find_bone(arm + "Hand")
			var fb := _skel.find_bone(arm + "ForeArm")
			if hb >= 0 and fb >= 0:
				_offer = WhiteSky.Offer.new()
				_offer.name = "Offer"
				_offer.hand = hb
				_offer.fore = fb
				_offer.left = arm == "Left"
				_skel.add_child(_offer)
		for aim in _aims:
			(aim as WhiteSky.Aim).at = at
			create_tween().tween_property(aim, "amount", float((aim as Node).get_meta("most")), secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		if _offer != null and is_instance_valid(_offer):
			create_tween().tween_property(_offer, "amount", 1.0, secs * 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	## One of its moves, once, then its idle again (28 November, Gary's yes to
	## his own moves for it: "intimidate" as it raises its cards, and
	## "shard_cast" as it reaches for the child, both borrowed from his file by
	## tools/rig_character.py --borrow). An arm put out (reach_for) stays out
	## over it.
	func act(clip: String, blend := 0.35) -> void:
		if _ap == null or not _ap.has_animation(clip):
			return
		var anim := _ap.get_animation(clip)
		anim.loop_mode = Animation.LOOP_NONE
		_ap.play(clip, blend)
		acted.append(clip)
		get_tree().create_timer(maxf(0.1, anim.length - blend), false).timeout.connect(func() -> void:
			if is_instance_valid(_ap) and _ap.current_animation == clip:
				_ap.play("idle", blend))
	## (the tests: the moves it's made)
	var acted: Array = []

	## Driven back by a light in front of it (30 November, Gary: "Shadow
	## hunters form looks weird before he disappears": it threw one arm
	## straight up over its hood, a bare thin arm with its fist in the air,
	## like a hand put up, and held it there as it burned). Now its whole
	## body takes it: its back bowed away from the light, its hood turned
	## aside from it and ducked, over `secs`, by `k` of RECOIL (its
	## spine and neck turned over whatever clip it's playing; its arms and its
	## robe go with its body, nothing reaches). Its hood turns to its right,
	## which is towards the end of the duel's camera (WhiteSky.FIN_ON_HUNTER),
	## so the dark of the empty hood is seen as it goes. Held until
	## recoil(0, ...).
	const RECOIL := {"Spine": Vector3(-9, 0, 0), "Spine1": Vector3(-7, -5, 0), "Spine2": Vector3(-5, -8, 0),
		"Neck": Vector3(-1, -10, 0), "Head": Vector3(5, -14, 3)}
	var _recoil: WhiteSky.Stoop

	func recoil(k: float, secs: float) -> void:
		if _skel == null:
			return
		if _recoil == null or not is_instance_valid(_recoil):
			_recoil = WhiteSky.Stoop.new()
			_recoil.name = "Recoil"
			for bone: String in RECOIL:
				var i := _skel.find_bone(bone)
				if i >= 0:
					var e: Vector3 = RECOIL[bone]
					_recoil.turns.append([i, Quaternion.from_euler(Vector3(deg_to_rad(e.x), deg_to_rad(e.y), deg_to_rad(e.z)))])
			_skel.add_child(_recoil)
			_skel.move_child(_recoil, 0)
		create_tween().tween_property(_recoil, "amount", k, maxf(0.01, secs)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	## Leaning in after what it reaches for (30 November, evening): its back
	## and its hood bent a little forward and down, by `k` of LEAN_IN, over
	## `secs`, over whatever clip it's playing; lean_in(0, ...) straightens it.
	const LEAN_IN := {"Spine": Vector3(4, 0, 0), "Spine1": Vector3(3, 0, 0), "Neck": Vector3(3, 0, 0), "Head": Vector3(7, 0, 0)}
	var _lean_in: WhiteSky.Stoop

	func lean_in(k: float, secs: float) -> void:
		if _skel == null:
			return
		if _lean_in == null or not is_instance_valid(_lean_in):
			if k <= 0.0:
				return
			_lean_in = WhiteSky.Stoop.new()
			_lean_in.name = "LeanIn"
			for bone: String in LEAN_IN:
				var i := _skel.find_bone(bone)
				if i >= 0:
					var e: Vector3 = LEAN_IN[bone]
					_lean_in.turns.append([i, Quaternion.from_euler(Vector3(deg_to_rad(e.x), deg_to_rad(e.y), deg_to_rad(e.z)))])
			_skel.add_child(_lean_in)
			_skel.move_child(_lean_in, 0)
		create_tween().tween_property(_lean_in, "amount", k, maxf(0.01, secs)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	## And let fall again.
	func drop_arm(secs: float) -> void:
		for aim in _aims:
			if is_instance_valid(aim):
				create_tween().tween_property(aim, "amount", 0.0, secs).set_trans(Tween.TRANS_SINE)
		if _offer != null and is_instance_valid(_offer):
			create_tween().tween_property(_offer, "amount", 0.0, secs).set_trans(Tween.TRANS_SINE)

	## How far its arm is out, 0..1 (the tests read it).
	func reaching() -> float:
		return float((_aims[0] as WhiteSky.Aim).amount) if not _aims.is_empty() and is_instance_valid(_aims[0]) else 0.0

	## Cards of white light rise out of the snow and fan above its hand.
	func raise_cards() -> void:
		for i in 5:
			# (6 November: Sigil cards as the falling ones are, in white light)
			var c := WhiteSky.sigil_card(Color(0.86, 0.9, 1.0))
			# (2 December) its master's mark burned into each (WhiteSky.master_mark)
			if WhiteSky.mark_hunter_cards:
				c.set_instance_shader_parameter("mark_k", 1.0)
			add_child(c)
			var a := (float(i) - 2.0) * 0.32
			c.position = Vector3(sin(a) * 1.4, 0.05, 0.6 + cos(a) * 0.5)
			var tw := create_tween()
			tw.tween_interval(i * 0.12)
			tw.tween_property(c, "position", Vector3(sin(a) * 0.9, _card_top + absf(a) * -0.3, 0.7), 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(c, "rotation", Vector3(0, a, -a * 0.6), 1.1)
			_cards.append(c)

	## (30 November: its one line) its fan of cards sunk from in front of its
	## hood to its waist and opened wider (k 1), or back up where raise_cards
	## leaves them (k 0). Filmed from Bram's side the raised fan stands right
	## across its hood: it would speak from behind its cards.
	const CARDS_SINK := 1.35
	const CARDS_WIDE := 1.3
	func part_cards(k: float, secs: float) -> void:
		for i in _cards.size():
			var c := _cards[i] as Node3D
			if not is_instance_valid(c):
				continue
			var a := (float(i) - 2.0) * 0.32
			var up := Vector3(sin(a) * 0.9, _card_top + absf(a) * -0.3, 0.7)
			var down := Vector3(sin(a) * CARDS_WIDE, _card_top - CARDS_SINK + absf(a) * -0.15, 0.8)
			c.create_tween().tween_property(c, "position", up.lerp(down, k), maxf(0.01, secs)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	func lower_cards() -> void:
		for c in _cards:
			if is_instance_valid(c):
				(c as Node).queue_free()
		_cards.clear()

	## (15 November, evening: the end of the duel) its fan of cards torn out
	## of its hand by the light coming from `from` (a place in the world):
	## each thrown back and up, turning, flaring, and burned to nothing.
	func burn_cards(from: Vector3) -> void:
		var i := 0
		for c in _cards:
			if not is_instance_valid(c):
				continue
			var card := c as Node3D
			var away := card.global_position - from
			away.y = 0.0
			away = away.normalized() if away.length() > 0.01 else Vector3.BACK
			# (pushed back a little and up off the fan, turning, as they catch:
			# then they flare, blacken and crumble into embers on the wind)
			var to := card.position + (global_transform.basis.inverse() * away) * randf_range(0.4, 0.8) + Vector3(randf_range(-0.25, 0.25), randf_range(0.3, 0.6), 0.0)
			var lag := 0.07 * i
			var tw := card.create_tween()
			tw.tween_interval(lag)
			tw.tween_property(card, "position", to, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(card, "rotation", card.rotation + Vector3(randf_range(-1.6, 1.6), randf_range(-2.0, 2.0), randf_range(-1.6, 1.6)), 1.1)
			tw.parallel().tween_property(card, "scale", Vector3.ONE * 0.5, 0.6).set_delay(0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			tw.tween_callback(card.queue_free)
			_char(card, lag)
			_ember_puff(card, lag + 0.35)
			_ember_puff(card, lag + 0.8)
			i += 1
		_cards.clear()

	## A card of white light catching: brighter, then charred dark.
	func _char(card: Node3D, after: float) -> void:
		if card is GeometryInstance3D:
			var gi := card as GeometryInstance3D
			var tw := gi.create_tween()
			tw.tween_interval(after)
			tw.tween_method(func(k: float) -> void:
				if is_instance_valid(gi):
					gi.set_instance_shader_parameter("burn_k", k), 0.0, 1.0, 1.05)
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.75, 0.45)
		l.light_energy = 0.0
		l.omni_range = 1.4
		card.add_child(l)
		var lt := l.create_tween()
		lt.tween_interval(after)
		l.omni_range = 1.4 * clampf(card_light_k, 0.4, 1.0)
		l.light_volumetric_fog_energy = card_light_k
		lt.tween_property(l, "light_energy", 2.4 * card_light_k, 0.2)
		lt.tween_property(l, "light_energy", 0.0, 0.7)

	## A puff of embers where `n` is, `after` s on.
	func _ember_puff(n: Node3D, after: float) -> void:
		get_tree().create_timer(after, false).timeout.connect(func() -> void:
			if not is_instance_valid(n) or not n.is_inside_tree():
				return
			var p := _embers(18, 0.9, Vector3(0.12, 0.16, 0.05), Vector3(0, 1, 0), 1.5, 3.5, true)
			var at := n.global_position
			get_parent().add_child(p)
			p.global_position = at
			p.emitting = true
			get_tree().create_timer(1.6, false).timeout.connect(p.queue_free))

	## Burns away (15 November, evening: the end of the duel) from the hem up
	## over `secs`, the edge of the burning lit in `col`, ash and embers
	## streaming off it on the wind, the hood last: Gary's model's every
	## surface given a burn of its own (its own paint, cut away by a rising
	## ragged line, charred and glowing along it); the drawn hunter's cloak
	## burns in its own shader. It's left hidden.
	var burning := 0.0
	var _burn_mats: Array = []
	var _ash: GPUParticles3D
	var _ember_p: GPUParticles3D
	## The materials the burn took the place of ([mesh, surface, material]),
	## so it can be whole again (unburn).
	var _was_mats: Array = []

	## `cold`: its sparks blue-white, not the fire's (19 November, Gary's "4 yes":
	## as it comes apart in the gust on the walk out, so it isn't the duel's
	## burn again).
	var _cold_sparks := false
	## How bright the burning line is (ShardSet.cloak_code's burn_glow: its
	## light, times this; the picture's glow makes a soft thread of it, where
	## at twice this it was a white lump).
	const BURN_GLOW := 3.0

	func burn_away(secs: float, col: Color, cold := false) -> void:
		_cold_sparks = cold
		var y0 := global_position.y - 0.05
		var y1 := global_position.y + (_card_top + 0.25) * global_transform.basis.get_scale().y
		# (30 November, Gary: "Shadow hunters form looks weird before he
		# disappears") Gary's model burns in the cloth it wears now
		# (ShardSet.cloak_code): its robe goes on streaming, with its own
		# weave and sheen, and the burning is a thin ragged line of light
		# climbing it with the cloth charred above and nothing below. Hot (the
		# Last Page's light): from the hem up, the hood last. Cold (the gust
		# on the walk out): from its trailing tatters forward and up, as the
		# wind would take it, the hood last again.
		var worn := _wind_mat != null and _wind_mat.shader != null and _wind_mat.shader.code.contains("burn_wpos")
		if worn:
			var up := Vector3.UP
			var o := Vector3(global_position.x, y0, global_position.z)
			var span := y1 - y0
			if cold:
				var fwd := global_basis.z
				fwd.y = 0.0
				fwd = fwd.normalized() if fwd.length() > 0.01 else Vector3.BACK
				up = (Vector3.UP * 0.82 + fwd * 0.57).normalized()
				o = Vector3(global_position.x, y0, global_position.z) - fwd * 1.5
				span = (Vector3(global_position.x, y1, global_position.z) + fwd * 0.45 - o).dot(up)
			_wind_mat.set_shader_parameter("burn_o", o)
			_wind_mat.set_shader_parameter("burn_axis", up)
			_wind_mat.set_shader_parameter("burn_len", span)
			_wind_mat.set_shader_parameter("burn_col", col)
			_wind_mat.set_shader_parameter("ember_col", Color(0.5, 0.7, 1.0) if cold else Color(1.0, 0.45, 0.14))
			_wind_mat.set_shader_parameter("burn_glow", BURN_GLOW * (0.8 if cold else 1.0))
			_wind_mat.set_shader_parameter("burn", 0.0)
			for g in _geometry:
				if is_instance_valid(g):
					(g as GeometryInstance3D).transparency = 0.0
		if not worn and _burn_mats.is_empty():
			for g in _geometry:
				var mi := g as MeshInstance3D
				if mi == null or not is_instance_valid(mi) or mi.mesh == null:
					continue
				mi.transparency = 0.0
				for si in mi.mesh.get_surface_count():
					var was := mi.get_active_material(si)
					var bm := ShaderMaterial.new()
					bm.shader = WhiteSky.burn_shader()
					var tex: Texture2D = null
					var tint := Color.WHITE
					if was is BaseMaterial3D:
						tex = (was as BaseMaterial3D).albedo_texture
						tint = (was as BaseMaterial3D).albedo_color
					elif was is ShaderMaterial:
						for nm in ["albedo_tex", "albedo_texture", "tex", "texture_albedo"]:
							var v = (was as ShaderMaterial).get_shader_parameter(nm)
							if v is Texture2D:
								tex = v
								break
					bm.set_shader_parameter("has_tex", tex != null)
					if tex != null:
						bm.set_shader_parameter("albedo_tex", tex)
					bm.set_shader_parameter("tint", tint)
					_was_mats.append([mi, si, mi.get_surface_override_material(si)])
					mi.set_surface_override_material(si, bm)
					_burn_mats.append(bm)
		for m in _burn_mats:
			var sm := m as ShaderMaterial
			sm.set_shader_parameter("y0", y0)
			sm.set_shader_parameter("y1", y1)
			sm.set_shader_parameter("edge_col", col)
			sm.set_shader_parameter("burn", 0.0)
		if _cloth != null:
			_cloth.set_shader_parameter("y0", y0)
			_cloth.set_shader_parameter("y1", y1)
			_cloth.set_shader_parameter("edge_col", col)
		# ash and embers off the burning edge, blown back off it on the wind
		var tall := y1 - y0
		_ash = _embers(int(90 * DuelField3D.fx_scale()), 1.6, Vector3(0.55, 0.12, 0.4), Vector3(0.0, 0.7, -1.0), 1.2, 3.2, false)
		add_child(_ash)
		_ember_p = _embers(int(140 * DuelField3D.fx_scale()), 1.0, Vector3(0.5, 0.1, 0.38), Vector3(0.0, 0.9, -0.6), 1.5, 4.0, true)
		add_child(_ember_p)
		for p in [_ash, _ember_p]:
			(p as GPUParticles3D).position = Vector3(0, 0.1, 0)
			(p as GPUParticles3D).emitting = true
		var sm := get_node_or_null("Smoke") as GPUParticles3D
		var tw := create_tween()
		tw.tween_method(func(k: float) -> void:
			burning = k
			if worn:
				_wind_mat.set_shader_parameter("burn", k)
			for m in _burn_mats:
				(m as ShaderMaterial).set_shader_parameter("burn", k)
			if _cloth != null:
				_cloth.set_shader_parameter("burn", k)
			# the ash comes off where it's burning: the line climbs it
			var at_y := lerpf(0.05, tall / maxf(global_transform.basis.get_scale().y, 0.01), clampf(k * 1.08 - 0.04, 0.0, 1.0))
			for p in [_ash, _ember_p]:
				if is_instance_valid(p):
					(p as GPUParticles3D).position.y = at_y
			if sm != null and k > 0.1:
				sm.emitting = false, 0.0, 1.0, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await tw.finished
		for p in [_ash, _ember_p]:
			if is_instance_valid(p):
				(p as GPUParticles3D).emitting = false
		for g in _geometry:
			if is_instance_valid(g):
				(g as GeometryInstance3D).visible = false

	## Whole again after burn_away (19 November: it's seen on the rim watching
	## Bram walk away after it burned in the Last Page's light): its own
	## materials back, nothing burned, seen, and the ash it burned with gone.
	## burn_away can be done again after it.
	func unburn() -> void:
		burning = 0.0
		if _wind_mat != null:
			_wind_mat.set_shader_parameter("burn", 0.0)
			_wind_mat.set_shader_parameter("shade_k", 1.0)
		var smoke := get_node_or_null("Smoke") as GPUParticles3D
		if smoke != null:
			smoke.visible = true
		for e in _was_mats:
			var mi := e[0] as MeshInstance3D
			if mi != null and is_instance_valid(mi):
				mi.set_surface_override_material(int(e[1]), e[2] as Material)
		_was_mats.clear()
		_burn_mats.clear()
		if _cloth != null:
			_cloth.set_shader_parameter("burn", 0.0)
		for p in [_ash, _ember_p]:
			if p != null and is_instance_valid(p):
				(p as Node).queue_free()
		_ash = null
		_ember_p = null
		for g in _geometry:
			if is_instance_valid(g):
				(g as GeometryInstance3D).visible = true
		_set_fade(_fade)

	## A thin stream of ash off its hem on the wind (as it stands watching
	## after it burned: `on` false stops it).
	var _hem_ash: GPUParticles3D

	func hem_ash(on: bool) -> void:
		if on and (_hem_ash == null or not is_instance_valid(_hem_ash)):
			_hem_ash = _embers(int(26 * DuelField3D.fx_scale()), 2.2, Vector3(0.45, 0.08, 0.35), Vector3(0.0, 0.45, -1.0), 0.5, 1.4, false)
			_hem_ash.position = Vector3(0, 0.15, 0)
			add_child(_hem_ash)
		if _hem_ash != null and is_instance_valid(_hem_ash):
			_hem_ash.emitting = on

	## Ash (grey flakes) or embers (sparks, added as light), off a box
	## `box` about it, going `dir` (its own frame) at `v0`..`v1` m/s.
	func _embers(n: int, life: float, box: Vector3, dir: Vector3, v0: float, v1: float, hot: bool) -> GPUParticles3D:
		var p := GPUParticles3D.new()
		p.amount = maxi(6, n)
		p.lifetime = life
		p.emitting = false
		p.local_coords = false
		var pm := ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pm.emission_box_extents = box
		pm.direction = dir.normalized()
		pm.spread = 35.0
		pm.initial_velocity_min = v0
		pm.initial_velocity_max = v1
		pm.gravity = Vector3(0, 0.6 if hot else -0.4, 0)
		pm.damping_min = 0.4
		pm.damping_max = 1.2
		pm.turbulence_enabled = true
		pm.turbulence_noise_strength = 1.2
		pm.turbulence_noise_scale = 2.4
		pm.scale_min = 0.4
		pm.scale_max = 1.2
		var cr := Curve.new()
		cr.add_point(Vector2(0, 0.0))
		cr.add_point(Vector2(0.15, 1.0))
		cr.add_point(Vector2(1, 0.0))
		var ct := CurveTexture.new()
		ct.curve = cr
		pm.alpha_curve = ct
		var g := Gradient.new()
		if hot and _cold_sparks:
			g.set_color(0, Color(0.92, 0.97, 1.0))
			g.set_color(1, Color(0.42, 0.62, 1.0))
		elif hot:
			g.set_color(0, Color(1.0, 0.97, 0.88))
			g.set_color(1, Color(1.0, 0.55, 0.2))
		else:
			g.set_color(0, Color(0.32, 0.3, 0.3))
			g.set_color(1, Color(0.12, 0.12, 0.13))
		var gt := GradientTexture1D.new()
		gt.gradient = g
		pm.color_ramp = gt
		p.process_material = pm
		var q := QuadMesh.new()
		q.size = Vector2(0.035, 0.035) if hot else Vector2(0.09, 0.07)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		if hot:
			m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.albedo_texture = DuelFX.dot_tex()
		m.vertex_color_use_as_albedo = true
		m.albedo_color = (Color(1.7, 2.0, 2.4, 1.0) if _cold_sparks else Color(2.2, 2.0, 1.7, 1.0)) if hot else Color(1, 1, 1, 0.85)
		q.material = m
		p.draw_pass_1 = q
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		return p

	func _process(delta: float) -> void:
		_t += delta
		if _cloth != null:
			_cloth.set_shader_parameter("t", _t)
		for i in _cards.size():
			var c: Node3D = _cards[i]
			if is_instance_valid(c):
				c.position.y += sin(_t * 1.8 + i) * 0.0015

	const CLOTH := """
shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
uniform float t = 0.0;
uniform float fade = 1.0;
// (15 November, evening) burned away from the hem up, as Gary's model is (WhiteSky.burn_shader)
uniform float burn = 0.0;
uniform float y0 = 0.0;
uniform float y1 = 2.8;
uniform vec3 edge_col : source_color = vec3(1.0, 0.93, 0.78);
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n2(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y);
}
varying float hem;
varying vec3 wpos;
void vertex() {
	// the lower it is, the more the wind takes it
	hem = clamp(1.0 - (VERTEX.y + 1.0) / 2.0, 0.0, 1.0);
	float wv = sin(t * 2.3 + VERTEX.y * 3.0 + VERTEX.x * 2.0) * 0.5 + sin(t * 3.7 + VERTEX.z * 4.0) * 0.3;
	VERTEX.x -= hem * hem * (0.18 + wv * 0.08);
	VERTEX.z += hem * hem * wv * 0.05;
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float n = n2(UV * vec2(18.0, 7.0) + vec2(0.0, t * 0.05));
	// ragged at the hem
	if (hem > 0.78 && n2(vec2(UV.x * 42.0, 3.0)) * 0.22 + 0.8 < hem) { discard; }
	float hk = clamp((wpos.y - y0) / max(y1 - y0, 0.01), 0.0, 1.0);
	float v = hk * 0.78 + n2(wpos.xz * 5.0 + wpos.y * 3.0) * 0.22;
	float cut = burn * 1.3 - 0.12;
	if (burn > 0.0 && v < cut) { discard; }
	float edge = burn > 0.0 ? 1.0 - smoothstep(0.0, 0.07, v - cut) : 0.0;
	vec3 c = mix(vec3(0.035, 0.035, 0.04), vec3(0.11, 0.11, 0.12), n);
	ALBEDO = mix(c, vec3(0.01), edge);
	ROUGHNESS = 0.95;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = vec3(0.5, 0.58, 0.85) * rim * 0.35 + edge_col * edge * edge * 5.0;
	ALPHA = fade;
}
"""

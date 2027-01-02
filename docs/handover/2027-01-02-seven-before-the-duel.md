# 2 January 2027: seven things before the first duel

Gary, 07:05, of the list of seven he was sent at midnight (the critic's suggestions from
`docs/critic/reviews/2027-01-01-duel-first.md`, renumbered 1 to 7 for him):

> On the what can come Before the first duel yes for 1-7 the lanterns are seeing in the new year but bigger because
> it's the changing of the age

All seven are built on the branch **`duel-first`**, on top of what was there. Nothing is on `main`: he hasn't said yes
to `play-notes-1-jan` or `duel-first` going live. His yes was to the things. **The words of the new lines are his to
change.**

## What's built

| His number (the review's) | What | Where |
| --- | --- | --- |
| 1 (6) | The first tap on the duel screen sooner: the voice note, the die, then what the game is with the board up; the Sigils line after the first Totem; the banner says what this duel is; where the teaching's kept is said once, after | `Ashford.LESSON`, `LESSON_RULE`, `_corin_morning`, `_after_the_duel` |
| 2 (7) | Bram's card box on the counter at breakfast, lit. Tapped: a thought, a reach, "Hands.", the hand back. "Hands." again on the green as the box is held out, to a boy who reached | `AshfordP1._taproom`, `_box_hands`, `BAR_BOX_AT`; `Ashford._corin_morning` (`p1_box_hands`) |
| 3 (8) | The Hearth Salamander asleep in the taproom's fire. The coals shift by themselves as the room's handed over (the picture goes to the hearth for it); tapped, one eye opens in the coals and shuts. Owned up to when Bram gives it | `scripts/world/hearth_eye.gd`, `AshfordP1._fire_stirs`, `_fire_eye`; `Ashford._after_the_duel` (`p1_fire_eye`) |
| 4 (9) | The children's question on the way on to the green: two cards, one tap, and what they say to it; "He told me to play the moss." in the afternoon | `AshfordP1._kids_card`, `scripts/ui/card_pick.gd`, `Cine.pick_card`; `Ashford.OVERHEARD` (`kids_moss`) |
| 5 (10) | The bailiffs and Sterne asked about at Bram's stool in the evening, under "Every roof but ours."; two questions at breakfast | `AshfordP1.TAPROOM`, `Ashford._bram_hub`, `BRAM_BAILIFFS`, `BRAM_STERNE` |
| 6 (4) | Corin's line between the letter and his signed cards | `Ashford._corin` |
| 7 | What Lantern Night is for: it sees the new year in, and it's bigger tonight because an Age goes out with it | `Ashford.OVERHEARD` ("new_year"), `LorePages` (Ellowen). (`DuelScreen._ground_whose` has the words and nothing shows it) |

## The new words

- The duel: "Your Totems do the fighting. Bring the other duellist's Life down to nothing and you've won." (first,
  with the board up). Banner: "The Lantern Duel" / "A short game, for the green: ten Life each." After it, once:
  "(Everything you remembered of Bram's teaching is kept in the menu, under How to Duel.)"
- The box: "(Bram's card box, down off its shelf at breakfast. It never comes down before dark.)" / Bram: "Hands."
  (twice: at the counter, and on the green). It was "It's never down off its shelf." until the critic's read: untrue
  beside "a hundred evenings at the taproom table".
- The fire: "(Something in the coals opened one eye at me, and shut it. Bram would say it's the draught.)" / "It
  opened an eye at me this morning." / Bram: "Did it."
- The children: "Sprout! His Cinderpup's out. Which one?" / "(Tap the card she should play.)" / "That's cheating.
  He's Bram's." / "Water puts fire out. I knew that." / "Ha! Moss burns." / "You're meant to be good at this." /
  "Never. He told me to play the moss."
- The evening: "Ironvault's bailiffs were on the road early today." (it was "are on the road early today." at
  breakfast). Bram's four answers are the recorded takes, word for word.
- Corin: "Last Lantern Night before I'm off to the city, and I'm not going out on a loss to Bram's old Sparks."
- Lantern Night: "Lanterns up to see the new year in, same as ever." / "Same lanterns. Bigger night." / "It's not
  every new year an Age goes out with it." Ellowen's page: "Every year the village hangs lanterns on it to see the new
  year in. Its Great Lantern is lit only when an Age ends."

Voice sheet: new takes 0874 (the box thought), 0875 (Bram, "Hands.": one take serves both places, being the same
word; say if the second wants a reading of its own), 0876 (the fire thought), 0877 (Corin), 0878 ("It opened an
eye..."), 0879 (Bram, "Did it."). 0025, 0026, 0032 and 0033, recorded, are the evening's now and untouched. 0135 is
gone; 0143 is on the screen only. The children and the villagers are text only, as before.

## How the Salamander was made to sit in the fire

Its own model at 58 cm (`HearthEye.SIZE`), given a skin for the fire: its own picture darkened to coal, no shine, and
its glow map (what's hot on it) lit at a twentieth, breathing slowly with the coals. The bed is 980 broken lumps (one
twelve-cornered lump, turned and squashed a different way each, five lots: black, ash, three alight that breathe out
of step) on a low mound of embers, banked up round its flanks and kept low before its face. The eye is a gold almond
with a slit, set on the model's own left eye and hung on its head bone: the place was measured off the mesh
(`tests/hearth_eye_peek.tscn -- model` prints the side of its head as a map), because the bone named for the eye
moves no skin. Shut, it's flat and hidden. `open(toward)` parts it and slides the slit toward whoever's looking.

**Seen here** (stills, `tests/hearth_eye_peek.tscn -- room`): the hearth from across the room, the glance, the close
shot asleep and with the eye open, and the counter with the box on it. **Not seen here:** either scene as the game
plays it, or the children's run: the village drawn is too slow on this machine. They're played headless by the bot
and measured (hands, bodies, the order of things); the look of them is for the Mac.

## Things to know

- **The coals shift with a two-second cut to the hearth** as Bram's talk ends and before the room is the
  player's. Without it they'd shift off the side of the picture: the hearth is out of the room's shot from the
  counter, and on a straight walk to the crate it only just comes into it. Everyone sees the glance; only a player who
  taps the fire gets the eye.
- **The fire and the box are there until the crate's in his arms.** After that they're not lit.
- **A game saved before today** has none of the new flags: picked up in the taproom it gets the box and the fire; on
  the green before the duel, the children's question if he hasn't reached the Lantern; after the duel, nothing is
  missing that it would notice.
- `AshfordP1.finds_on` and `kids_ask` (tests only) turn them off.
- On this machine the Salamander's three pictures had their `.import` files completed by hand so the model would load
  (marked assume-unchanged in git, not committed), and two new class names were added to the class cache by hand.
  The build machines make both themselves.

## The critic's read

`docs/critic/reviews/2027-01-02-seven.md`. Six of the seven do what they were for; none should come out; Lantern
Night's meaning is true everywhere and said to almost nobody. Third lantern to the die: eleven boxes (twelve with
"Hands."). Waking to the first card of the duel: about 5.6 to 8.2 minutes (5.9 to 8.4 the night before). The first
card on screen is the children's, at about 3 to 5½ minutes.

- **Done without waiting** (faults in what had just been built, or documents behind the game): G1 (the box's
  thought made true), G2 and G3 (the lesson's Essence box before its Sigils box; "does the fighting" once), G4 (the
  duel screen's note, which nothing shows, off the three documents that counted it), G5 and G6 (the count and the
  box's pocket in the script and the code's notes), G7 (`AshfordP1.HUNG` and its three lines off the voice sheet), G8
  (the sheet in the order things are heard), G9, G10 (`docs/critic/facts.json`: two things that can't be said about
  the lanterns), G11 ("Lantern Festival" on Ellowen's and the Lantern Moth's cards is Lantern Night), G12 (the still
  of the cut to the hearth taken with the boy at the counter), G13, and its 3 (at Bram's stool a new question takes
  the place of the one that opened it: `follow_in_place` in `World._ask`).
- **Waiting for Gary's yes, none built:** 1 (drop "They hold paper on every roof in Ashford but this one." at the
  stool), 2 (the bailiffs question: "This morning you said the bailiffs don't wait for the sun."), 4 and 5 ("Hands."
  on the green: a take of its own, and his hands up on the word), 6 (does the boy know what's in the fire? A: "(Bram's
  salamander opened one eye at me, and shut it. All my life, and it's never done that either.)"; B: keep the line and
  hide the animal until the eye opens), 7 ("Did it." given a picture: the card stops half out of his apron, his eyes
  go to the boy's collar and back), 8 (a bigger shift of the coals, if it can't be seen with the sound off), 9 (his
  Cinderpup shown above her two cards), 10 (the title card: "The last day of the year, and of the Age."), 11 (the note
  after the duel: "(Bram's teaching is in the menu now, under How to Duel.)"), 12 (the hearth afterwards: a hollow the
  shape of what's gone), and three questions: does the boy know there's a salamander in the fire; is it winter on the
  green (every word says so, and the code has fireflies); and on a phone with the sound off, can he see the coals
  shift and tell what the box is.

## Checks

On the final code: compile check (152 scripts); lore check (61 pages, 0 problems); the bot's `prologue_day` ("P1 V7
TEST: ok": the box and the fire found, each answered on the green, the children answered), the same walked past both
(`nofinds`: no "Hands.", no "Did it.") and with the moss told (`moss`); `evening_order` (the roof, the bailiffs,
Sterne, in their order and each in its parent's place); `lantern_duel` (no problems, won on turn 7); `words` (6,000
looked at); `rules_said`; `talk_corin`; `talk_carts` (44 pictures); `deck_take`; `letter_late`; `saved_games`;
`jerks` (0); the story check. Hands: two, both old (Bram's forearm 4 cm for a tenth of a second at "Keep your collar
up"; the hero's thumb 1 cm in Corin's hand on the wall).

**`day_60`, the whole day at sixty frames a second, is not clean.** Two of its jerks were today's and are mended
(the hero's hand snatched back from the box; Bram's hand leaving the rag, on show while the picture glided to the
hearth: it's a cut now). The morning replayed at sixty after that has one left, the hero's left hand at his porridge,
which is there without today's work too (`before`, a new setting of `tests/p1_v7_test.gd`, plays the morning without
the box, the fire and the children). The rest of that run is older than today and was not mended: Bram's hands as the
wiping stops (hidden by the cut to the room, as it always was), Tilly's hands at three lines, the hero's elbow at
"You keep it. I'll come and visit it.", Nell's elbow at the loaf, one of Corin's at the carts, and a camera hop of 8
cm in the evening. They want a sitting of their own.

Seen once in one run, not chased: ten triangles of the hero's head stretched for most of a second after Bram's
riddle; the hero hidden by the well for a moment during a note at Nell's bench.

In this workspace the bot's parts end "Problems found" on creature pictures that don't load here; results are read
from each part's log.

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
| 7 | What Lantern Night is for: it sees the new year in, and it's bigger tonight because an Age goes out with it | `Ashford.OVERHEARD` ("new_year"), `LorePages` (Ellowen), `DuelScreen._ground_whose` |

## The new words

- The duel: "Your Totems do the fighting. Bring the other duellist's Life down to nothing and you've won." (first,
  with the board up). Banner: "The Lantern Duel" / "A short game, for the green: ten Life each." After it, once:
  "(Everything you remembered of Bram's teaching is kept in the menu, under How to Duel.)"
- The box: "(Bram's card box, down off its shelf. It's never down off its shelf.)" / Bram: "Hands." (twice: at the
  counter, and on the green).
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

- **The coals shift with a two-second glance at the hearth** as Bram's talk ends and before the room is the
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

## Checks

See the README ("Seven things before the first duel") and the section at the end of this file, filled in when the
bot's run and the critic's read are back.

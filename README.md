# The Covenant War: Throne of Ages

A story-led creature card-battle game. The god-throne of Veyl has come to the end
of its two-thousand-year reign, seven gods are fighting for it, and their power
has crystallised in the mortal world as **Sigils** — cards that let their bearers
summon **Totems** and duel in the gods' name.

Built with **Godot 4.7** for iPhone, iPad, Mac, PC and the web.

## Project layout

| Folder | What's in it |
| --- | --- |
| `scripts/core/` | The rules engine: elements, gods and attributes (`lore.gd`), every card and deck (`sigil_db.gd`), and the duel itself (`battle_game.gd`). No graphics code — it runs headless. |
| `scripts/ai/` | The computer opponent. |
| `tests/` | Headless tests. `sim.gd` plays thousands of AI-vs-AI duels and checks the rules never break. |
| `assets/art/` | The painted art, sized for the game: `cards/` (card paintings, 640 wide), `creatures/` (transparent battlefield cut-outs), `summons/` (Summon cut-outs and their sky scenes), `arenas/`, `gods/`, `card_back.jpg`, `icon.png`. Files are named by card id (see `scripts/duel_ui/duel_art.gd`); anything missing falls back to drawn placeholders. Prompts: `docs/card-prompts.md`. |
| `assets/sfx/` | Sound effects (`cry_<kind>.wav`, `cry_<summon>.wav`: the creatures' stand-in voices, `tools/make_cries.py`; `step_<ground>.wav`: footsteps, recordings fitted by `tools/fit_recorded_sounds.py` (water: `tools/make_steps.py`); `crate_*`, `box_*`, `door_open`, `gate_open`: knocks and doors, the same tool; `SOURCES.md`: where each recording came from; `amb_<name>.ogg`: each place's bed of sound, `tools/make_ambience.py`; Gary's own recordings, levelled by `tools/sfx_master.py`). |
| `docs/` | Art prompts and design notes. The full story and world guide lives in the project's Claude doc. |

## The game in chapters (27 December, 20:56, Gary: "stay with GitHub then and just do as different files")

The baked Mac and iPhone apps were both about 50 MB under GitHub's 2 GB limit
for a release file, a 4K creature is about 30 MB, and "its going to get bigger
and bigger as we add more of the game so we cant keep trimming". GitHub has no
limit on how many files there are, and Gary asked for them by chapter. So the
download is a small app, and it fetches its chapters itself.

- **Nothing about the game changes.** Godot exports the whole game in one pack,
  and it's baked and checked, exactly as before; `tools/game_files.py` then moves
  files out of that pack into smaller ones, byte for byte. Once they're loaded
  (before anything else is: `Packs` is the first autoload) the engine sees the
  same files it always has. The build reads every one back against its sum, and
  on a Mac the signed app itself is run to do the same (`tools/split_mac.sh`; and before it's
  published it fetches them from GitHub and does it again, `tools/fetch_back.sh`).
- **The chapters**: `shared` (the cards, creatures, Summons, arenas, and anyone
  who's in more than one chapter: over two thirds of it, which is why a chapter
  can't be only its own), `prologue`, `chapter1` (Solhaven, Hale, Ysa...). The
  app keeps the scripts, the shaders, the opening film, the title and the small
  sounds. **A new chapter** is a line in `CHAPTERS`, `PLACES`, `PEOPLE` and
  `MUSIC` there, and in `GameFiles.CHAPTER_OF`. Anything no rule places stays in
  the app, where it always works; the split prints what's large there.
- **Pieces**: a chapter is in pieces, one to a 4K creature or person, named by
  what's in them. One that hasn't changed keeps its name, so an update fetches
  only what's changed. They're on the `game-files` release
  (`tools/publish_game_files.py`: up before the app that asks for them, and taken
  off three weeks after nothing asks for them).
- **Fetching** (`scripts/game/game_files.gd`): from the moment the game opens,
  behind the notice and the opening film; the title waits for `shared` and
  `prologue`, with a bar; Chapter 1 comes behind the title. Three at a time, each
  checked against its sum, carried on from where it was if the connection drops
  or the game's closed. All here, no connection is needed again.
- **The films** go with their chapters too (all but the opening):
  `GameFiles.film()` finds one wherever it is.
- **Trials**: Run workflow on any other branch builds onto `mac-test` and
  `iphone-test`, never the real releases. (Until today a Mac run from a branch
  would have replaced the live one.)
- **Tested** by `tests/game_files_test.py` (a good connection, a bad one, none,
  closed part-way, damaged files), and by updating one creature: that one piece
  was fetched and nothing else.

## The new Blazehound (27 December, 15:39, Gary: "put blazehound into the game")

Built in Tripo from Kit's four views (standing square; the old one was made
from pictures of it mid-lunge, so it was rigged leaping), 4K, with Kit's 32
clips. How the file was put right on the way in (his hips off the root bone,
turned to face his opponent): `docs/handover/2026-12-27.md`, "Midday".

- **He leaps across the Circle** (`DuelField3D.LEAP_CLIPS`, `_leap_clip`). A
  strike's own clip is over by the time a Totem springs (`lunge`), and he
  stands square, so he crossed stiff-legged. His `pounce` plays for the
  crossing now, from the moment his feet leave the ground, timed to the flight
  so he's about to land as the blow does; less of the game's own hop under it
  (`LEAP_HOP`), or his head goes out of the picture. Any other model with a
  leap of its own can have a line in the table; the rest cross as they did.
- **The Night of the White Sky's third flash** (`WhiteSky.LEAP_*`): the hound
  in the air at Bram was the old model's fixed leap; the new one hung there
  standing. The same pounce, slowed to fill the flash, nose up and then
  dropping onto him. Nothing else in that sequence changed.
- **Looked at**: on the field, the strike, the three-shot attack, the three
  flashes (Compatibility stills here, not on a Mac or a phone).
- **He howls when he wins** (Gary's yes, 27 December; `DuelScreen.
  _winner_howls`, `DuelField3D.WIN_CLIPS` / `WIN_SOUND`). When the duel's last
  blow is done and he's back on his card, the hand and the bars fade, the camera
  goes round to his side and he throws his head back, flames up. Whichever side
  won: a rival's hound howls over you too. `_howl_shot` picks the angle: never
  with a lantern post or cart in front (`piece_between`), and without another
  Totem large at the edge if there's a way round it (`_looms`). With the attack
  shots off the camera stays put and he howls where he stands; at the quickest
  speeds it's skipped. The sound is the White Sky's `hunter_howl`; a recording
  saved as `cry_blazehound_win` plays instead. Any Totem with a line in
  `WIN_CLIPS` does the same.
- **Inferno Rush is a flat-out run** (`LEAP_CLIPS`, by move): he paws the ground,
  then gallops low across the Circle with fire along the ground behind him
  (`_rush_fire`) and bites at the end of it. Flame Fang keeps the pounce. Kit's
  `dash` clip is a shorter pounce, so the gallop is his `run`.
- **To see them**: `duel_cine_shot` with `howl`, or `staged only=hound_rush` /
  `only=hound_fang`.

## Dask stakes Krell's paper, not his deck (26 December, 23:34, Gary's "yes to all")

ChatGPT, reading the scripts for Gary on Jetpost, spotted that Dask's wager broke
a rule of his: winning makes a card, and the loser's cards are never taken. The
game gave the player all thirty of Dask's. Now:

- **What he stakes** is Krell's paper: "By the House of Ironvault, its Huntmaster.
  The bearer may bring in the innkeeper Holloway and the one who travels with him.
  On delivery, the House clears one note in full. Lent to the bearer until the
  work is done: one hound. S. Krell" (`LetterView.KRELL`). His first line ends "I
  stake her paper on this."
- **When he's beaten** he sets it at your feet with the hound's card on top
  (`Thornwood._paper_down`), and it comes up on screen to read (`Cine.read`, a
  `LetterView` over a film, as `Cine.reveal` is for cards).
- **The choice** is "Let him keep his hound." or "Take the paper and send him
  home." Sent home, he goes into the trees alone and the hound goes back down the
  road to the House. Both flags are as they were (`dask_kept_hound`,
  `dask_sent_home`), so what hangs on them in Interlude A does too.
- **Nothing goes into the collection**, either way. What he played in the duel
  is still seen in the Codex, as after any win. Items has "Krell's paper" where
  "Hunter Dask's deck" was, and the Ledger's lines say so. A save from before
  keeps the cards it was given.
- Bram at the ridge: "Go through your cards when we stop. Cut what didn't earn
  its keep. That's most of duelling." His lesson before the duel says "Some for
  coin." where it said "Some for cards." Neither line, nor Dask's, had a recording.
- **Seen on the way and mended.** Dask walked off hidden behind Bram's and the
  hero's backs, whichever way he was sent: the shot is from beside the road now
  (`DASK_GOES_CAM`), and sent home, the hound stands while he passes it, then
  turns back past the camera (`_hound_goes_back`). The glow in the Shieldhound's
  eyes was two balls hanging in front of its face; it lies on its own eyes now and
  moves with its head (`Cine._beast_eyes`, `BEAST_EYES`), so Krell's hound at the
  Reckoning has it too.
- `tests/film_test.gd` reads a page in a film and puts it down, and at the end of
  the road says whether any of Dask's cards are in the player's collection. Run
  it with `choice=0` and `choice=1`.

## Gary's two notes of 26 December, 21:03: the collar at the mirror, and the stairs

### "When player is looking in mirror and talking about collar he should Actually do up his collar"

"Do up my collar over the mark." has been a thing he does since 16 December,
and he did nothing: two thoughts over his face, his arms at his sides, his
shirt open and the mark bare. Now (`AshfordP1.collar_up`): both hands come up
to his shirt's front and go up it a button at a time, the shirt closing behind
them; the collar stands round his neck and the mark goes under it; his right
hand smooths it down there for the first thought and comes away for the second
(`collar_settle`). The glass's picture tips down to his hands and back. About
three seconds and a half.

- **It stays up** all day (the save's `collar_up`; `CollarUp.worn`), through
  every scene, until the mark next shows itself, at midnight:
  `SealMark.show_on` and `blaze` open it, as every scene the mark is seen in
  was made on his bare neck.
- **Left undone at the glass**, Bram's "Do your collar up." at the bar has him
  do it there (the scene `bar_collar_up`; the line was there, nothing came of it).
- **The cloth** is cut from Player A's own model by `tools/make_collar.py`
  (run it again if his model is remade) into `scripts/world/collar_data.gd`;
  `scripts/world/collar_up.gd` puts it on his skeleton;
  `assets/shaders/collar_up.gdshader` draws it across. Player A only.
- **Tests:** `p1_v7_test` (and with `nocollar`, the bar's way); stills:
  `tests/collar_peek.tscn`.

### "yes to both suggestions and push" (23:14): the cloth heard, and Corin notices

- **The cloth is heard**: the shirt's edges drawn together, each button through
  its hole, his hand smoothing the collar (`cloth_pull`, `cloth_button`,
  `cloth_smooth`, four takes each). Made by `tools/make_cloth.py`, not
  recorded; a recording saved under the same name plays instead.
- **Corin, on the mill-race wall**, between the button and the cart, puts the
  collar straight: "Hold still. You're crooked." What it's become is next.

### "in that image corins hand is deformed" / "hands are still deformed": Corin's new hands

It was the model, not the pose: his hands were made as lumps, four fingers
fused in a half curl. `tools/make_corin_hands.py` gives him a pair made from
Player A's right hand (fingers apart, bare to the elbow), turned over for the
left: set on his own wrists with no ring to see, at his own colouring and
going over into his freckles, his finger bones moved to lie along the new
fingers, so every clip he has bends them. New: `corin_hands.png` and
`corin_hands_mr.png`, and `corin.glb` with a third surface. Everywhere he's
seen, not only on the wall. Look: `tests/corin_hands_peek.tscn`.

With it, from looking at the same pictures:

- **The shards on his neck are gone**: his picture didn't agree with itself
  where its islands met, under his jaw. Painted out by
  `tools/mend_corin_neck.py` (`corin_atlas.png`).
- **Nobody hops on their seat as they talk.** Everyone sat went up 2.5 cm (at 60
  frames a second; 5 at 30) for a quarter of a second at both ends of every
  line they said: Godot's blend from one clip to the next comes to a little
  less than the whole, and what's missing is made up with the bones stood up.
  `Figure3D._play`, `sat_whole`; `tests/sat_talk_test.tscn` shows it before
  and after.
- **The hero's face goes with his head.** His rig gave the skin of his face to
  his neck too (a fifth of it at his eyes, half at his mouth, nearly all at his
  chin), so turning his head drew his face out of shape and left his eyelids
  beside his eyes. `tools/mend_face_weights.py`, `player_a.glb`;
  `tests/head_turn_peek.tscn`.
- **The hero's waistcoat stays on him as he pockets the button.** `close_hand`
  had it out in strings after his hand; `curl` closes his fingers now.

### "its clear they love each other but neither is going to act on it": his hand on the collar

Gary, the same night: "I want the underlying romance and love between them to be
real clear how its very much there and they want to act on it but dont". First
built as an almost-kiss; "dont do the lean in ... the leaning in is to obvious",
so there's none (`docs/critic/decisions.md`). In `Ashford._corin_evening`,
`AshfordDay.corin_collar`, `corin_hold` and `corin_collar_off`: he shuffles up
along the wall, puts the collar straight, and doesn't let go of it. They look at
each other and the grin goes off his face. "(The collar was straight. His hand
wasn't letting go.)" Then he sees where his hand is, takes it back and looks at the
water. "(I could have said it then. So could he.)" And: "There's room on the cart
when I go. I'm only saying it so I've said it."

- **The music holds its breath** ("we can add the tension through the music with
  his hand on the collar for the extra moment"). As he takes hold the evening's
  tune sinks; as his hand stays the river falls away, the tune stops, and the one
  chord it was resting on is held and swells for as long as the player leaves the
  words up; he lets go, it's gone, there's a breath of nothing, and the tune comes
  back where that chord goes home. `Music.hold_on` and `hold_off`,
  `Ambience.low_to`; the chord is `corin_held.ogg`, drawn out of Gary's own piece
  by `tools/make_corin_held.py`. **A piece of his called `corin_collar.ogg` plays
  instead once there is one.**
- **One picture** holds the two of them from "Hold still" till he lets go
  (`_pond_shot` leaves it alone).
- **`Figure3D.smile` goes below 0**: the grin Corin was made with comes off his face
  for it, and goes back on for "Course you will. I'm wonderful."
- **With the collar undone** he says "Twenty years old, and you still can't keep a
  collar flat." instead. **If he wasn't asked about the millpond**, he says it
  before the button (the flag `corin_ice`), so the hand on the collar has the hand
  under the ice behind it whichever way it's played.
- **The lines to record:** `docs/script/vo_new_2026-12-27.md`. **Tests:**
  `p1_v7_test`; `tests/corin_collar_peek.tscn` (stills; `button`: the button;
  `film`: the moment moving, with its sound).

### "Arm is still distorted" / "Arm is still twisted in a weird way": his far hand

Four times of asking, and it took measuring it to see. He'd been reaching with the
hand nearest the hero, and laid on the chest of the person beside you that hand has
its back to the front: his forearm was rolled 90 degrees further than one goes. No
new hand, no turn at the waist and no mended sleeve was going to put that right.

- **He reaches across with his far hand**, the thumb up, and takes hold of the
  collar (`AshfordDay.corin_collar`), as anyone would; and he keeps hold of it
  ("His hand wasn't letting go"). His near hand rests on his own leg.
  He turns 62 degrees at the waist and the hero 33 (`Figure3D.turn_in`, new).
- **`tests/arm_limits.gd`: could a person hold that arm?** The elbow's bend, how far
  the forearm's rolled, the wrist back and sideways, the upper arm in its socket,
  as drawn, and how far each is past what's easy. `corin_collar_peek ... joints`
  (headless, half a minute) reads all four of their arms every frame.
  **`p1_v7_test` fails** if either's arm goes past it on the wall, or a hand jumps.
- **The poses were searched for by it**, not placed by eye: the collar, the button
  given (his palm open to the picture, so it's seen), taken and closed on, the card
  in his lap, his hand on the wall and on his thigh (`WALL_REST`, `CARD_REST`,
  `BUTTON_GIVE`, `BUTTON_TAKE`, `BUTTON_OVER`, `COLLAR_*`). At worst before, 96
  degrees past; now 14, for a moment, mid-move, and 0 with his hand on the collar.
- **Hands travel and turn over.** A reach given a new target, and a palm given a new
  way, were there in one frame (his hand went 32 cm in one, to the button).
  `Figure3D.palm_round`, `AshfordDay._hand_to`, and `lap_hands`' `fingers`.
- **The card he turns over goes down on the wall first.** He holds one thing at a
  time (`Figure3D.attach`); the button in his other hand left the card hanging in
  the air beside him.
- **The torn edge at his cuffs is gone**: `tools/mend_corin_cuffs.py`
  (`corin_atlas.png`), both arms.

### "with the button bit the hands go through each other - didnt we create a bot that is suppose to check and fix all things like this"

There was one. The body check (`tests/body_check.gd`, 12 November) was made for
exactly this, and **the bot had never been told to run it**; and what the bot's own
glitch watch saw went in its report's margins and never failed a part. Both are put
right, and the first day of it found the same faults in scenes nobody had complained
of yet.

- **The button** (`AshfordDay._button_sat`): the hero turns to him and holds his hand
  out; Corin shuts his hand on the button, turns it over and lays it on the
  hero's, palm to palm with the button between, both close on it for a second, and he
  takes it away. Corin's hand had been 2.3 cm inside the hero's; it's 3 to 5 mm now,
  which is two hands touching. The hero's hands were in his own leg and stomach as
  well. Every pose looked for in the scene itself, by the skin.
- **`tests/touch_check.gd`: whose hand is in whom.** The skin of one against the skin
  of another, as drawn, and how deep.
- **`tests/hands_watch.gd`: that, and `arm_limits`, for everyone on screen, all
  through a play-through** (any run with `qa`; `nohands` leaves it out). Three lines,
  and **each one fails the bot's part** (`tools/playtest_bot.py`):
  `HANDS THROUGH` (a hand in somebody else, or in its owner), `ARM TWISTED` (an arm
  held 30 degrees or more past a person's for half a second) and `ON THE SPOT` (legs
  going on somebody who isn't). `handshots`, drawn, takes a picture of each.
- **The bot runs the body check too** (`body`), and fails on its arms and its hands in
  people; its knees and brushed posts are listed in the report.
- **What the first day of it found, all mended:**
  - his fingers 4.7 cm in his own neck as he rubs it on waking, at the glass, and
    smoothing his collar (`AshfordP1._neck_hand`);
  - Bram's hanging hand up to 7 cm in his own hip all through the talk over the
    counter: kept out of the counter, it was pushed into him (`Figure3D._off_self`);
  - **the hero ran on the spot through a whole conversation** if he was tapped into it
    while still jogging: Mr Hendry's, Corin's mam's, any scene (`World.cine`);
  - his palm 3 cm in Bram's as he takes the case, and his forearm rolled 79 degrees
    past a forearm's end for the four seconds he holds it (`CASE_*`, `GIVE_*`);
  - his wrist 42 degrees past a wrist's as he reads Tam's letter, which hung between
    two hands that weren't holding it (`LETTER_HOLD`);
  - everyone's hands into their thighs as they stop walking, let an arm down, or go
    from talking to resting sat down (`Figure3D._keep_clear_still`); a talking hand's
    wrist and forearm turned past what they do (`_limit_wrist`, `_limit_roll`: Bram,
    Corin's mam); Tilly's arm under her card (`steady`, `while_reaching`).
- **Lantern Night had 60**, never having been watched before, and has about fifteen
  left, nearly all under a second (counted part by part; the whole night hasn't been
  run end to end since the last of the mending, and the bot still fails it). Gone: his hands 9 cm in his own legs
  for the whole of the talk on the bed's edge, and all the while anyone knelt; Bram's
  in his long coat (the maps that keep a hand off its owner's clothes were of the
  model's corners, and a coat's flat panels hardly have any: `tools/body_clear.gd`
  measures the surfaces now, everyone's measured again); Bram's hands 10 cm in his
  stomach at his apron's buckle; Krell's forearm rolled 58 degrees too far for the
  twenty seconds she reads out the debt (`LEDGER_ELBOW`).
- **The hug against the cold is off** (`Figure3D.cold_hug`), until it's made again:
  its first frame turned both elbows round backwards, and the hands went through the
  hips and ended inside the other arm. At random, every cold morning since 3
  December. They still hunch.
- **Still open:** Lantern Night's last dozen and the camp's ten, all short: Bram's
  hands on their way to his buckle and as his coat goes on, the hero turning to him
  with it, the two of them going down before the Herald, Bram's left hand as the two
  of them stop at the camp and as the boxes are chosen, the hero's right hand as he
  comes round in bed (4 cm, two seconds); a wall or a stall's pole
  brushed on the green (the body check's notes).

### "button jumps from one hand to the other" / "holding tams letter hand goes through" / "why isnt the bot getting any of this"

Because it was only ever told to look at people. A hand in somebody else, yes; a hand
in a *letter*, or a button crossing 16 cm of air on its own, no. Now it looks at things
too, and he'd have found these for ever: there was one in nearly every scene where
somebody holds something.

- **`tests/things_watch.gd`** (every run with `qa`; `nothings` leaves it out). Each
  line fails the bot's part (`tools/playtest_bot.py`):
  - `HAND IN THING`: a hand's skin through anything it could pick up, as drawn;
  - `NOBODY'S CARRYING`: a thing that goes somewhere no hand is taking it;
  - `NOBODY'S HAND ON`: a thing hanging in the air in front of somebody.
- **Things are held in fingers and thumbs** (`Figure3D.pinch`, `unpinch`): the hand
  goes in open, shuts till each finger's *on* it, and goes with it. `grasp` is the
  same for something round: a rope, a pole, a rail, with the fingers bent round it
  joint by joint. Before this a held thing was put at a point and the hands reached
  for about there.
- **What it found in the Prologue's day, all mended:**
  - **Tam's letter**: fingers right through it both ways, and 30 cm of it moving by
    itself. Out of a pocket, read, handed over and back, never out of somebody's hand;
  - **the button**: in his fist, on theirs, and there when his hand lifts;
  - **Tilly's card**: given from her fingers to the hero's (it used to fly);
  - **the first deck**: Bram held it on his palm and the hero's came up *through* it.
    He holds it by its top now and sets it down on an open hand (`CASE_BY_TOP`);
  - **the card case** goes onto his belt in his hand (it flew the last 17 cm);
  - **the lanterns**: three hung in a row in front of him with his two hands in the
    middle one. He takes them out of the crate, one in each hand, hangs them on the
    two ends, and goes back for the last (`_from_crate`, `_hang_three`);
  - **hauling the line**: his hands went up and down in the air a foot from the rope.
    Hand over hand on it now, a step nearer (`_haul_hands`, `HAUL_STAND`);
  - **the porridge**: the spoon's in his fingers, not through them;
  - **Corin's painted card**: held up to look at, not lying on a palm with his thumb
    through it; his card boxes are on his coat while he sits, not in his wrist;
  - the hero's bread into his pocket, not his hip; his hand on his knee at the stake,
    not in his leg; Mr Hendry's hands on his knees, not in his belly.
- **Left out on purpose**: a hand inside its own owner on the side the picture can't
  see (`hands_watch._hidden`); cloth (`meta "cloth"`: Bram's rag); what's meant to fly
  (`meta "flies"`); glows. The merchant's and the trader's hands have no fingers to
  measure: look at those.
- **Held things move on the physics tick** (`AshfordP1.hand_tween`): moved by an
  ordinary tween, they're a frame ahead of the hand that has them.
- **He cut his name with no knife** (seen on the way; he has one since 28 December, below).

### "Make sure the bot really looks for anything that isn't right and flags anything that is out of place or glitchy" (28 December, 03:18)

- **The glitch watch fails a part now** (`tests/qa_monitor.gd`, `tools/playtest_bot.py`).
  It had only ever been counted: over a thousand notes a day, most of them people
  turning round at a person's pace, seen at the bot's 8 frames a second. They're
  speeds nobody goes at now, and one is enough: `pop` (jumps), `snap` (a hand or a
  head), `turn`, `slide` (moving without walking), `float`, `vis` (appears or goes
  while looked at), `lines`, `control`, `stuck`, `back`; and skin pulled out of shape,
  a thing left in the air, a body 2 cm or more inside something.
- **New: `tiny` and `hidden`**: the hero, his to walk about, under 8.5% of the picture
  high; or behind something that's drawn for a second and a half.
- **What that found, mended:**
  - **every moving shot began a frame late** (`Cine.drift_tween`): whoever had been put
    in their places for it was seen for that frame in the old picture. Bram crossed ten
    metres of green at dawn that way;
  - **the four dancers** glided round the green stood still, all day, once any of them
    had said a line or cheered;
  - **the stall's customers** were made, and went, in front of the camera. They walk in
    from outside the picture and out of it;
  - the hero stood upright through his bed for a frame as he started awake
    (`Figure3D.play_rooted`);
  - **a hand let go of and turned again straight after** had its new turn wiped out
    (`Figure3D.palm`): Corin's spare hand lay palm up on his knee.
- **Lantern Night, by the hands and things watch:**
  - **"Close your fist"**: Bram's hand came over palm up with the white card stood
    through it, and the hero's hand was open. Now the card lies in his palm, his
    fingers shut on it, Bram's hand comes down over them and the light goes out under
    it (`close_your_fist`, `FIST_*`). He says it with his mouth alone: talking moved his
    chest, and his hand with it;
  - **That Day's packing**: the loaf and the shirt lay out of his reach and flew; the
    bag's flap stood up between him and it and his arm went through. He takes each by
    its edge; the flap hangs down the back;
  - **Bram's old coat**: a slab of boxes, held out *through* the pair of them. It isn't
    drawn off its peg any more: his hand on its collar, then Bram's face close to as
    he's handed it. **A change to how that's shot, for Gary to see**;
  - his knife's put away before he undoes his apron; his hand's on its strap, not in the
    wall; he does his coat up from the front;
  - Krell's ledger on her palm; Tam's case falls when he does; the damp cloth's cloth.
- **The Thornwood's shelter**: Bram's hands are on the table, and the deck boxes in
  front of the hero, not on them; the hero's hand is on his coat over the card, not in
  his chest.
- **What it still flagged that morning** (about forty small things) was gone through the
  same day: the next section.

### "fix the bits that are Still not right" (28 December, 11:07)

What the bot was left flagging, one at a time; Solhaven under the same checks; a knife
for his name. The four long parts went from over a hundred flags to three: the
Prologue's day and Solhaven play through with none.

- **Two that would have stopped a player, found on the way:**
  - **after the Trial he was put back in the square forty metres up.** `Cine.place`
    keeps whatever height someone has when it's given none, and he had the Sunspire's
    roof's: an empty square, with nobody to walk. Every film in Solhaven ends in
    `Films._home` now, his feet on the ground, and `solhaven_test` checks them;
  - **a saved game came up wrong for the half second it fades in**: a morning
    or an afternoon on the green at dusk; in Solhaven's square Aldric, Hale, Wren, Liora and the
    gate warden, chapters early, gone in a blink. The place is as the story has it before
    it's seen (`Ashford.before_seen`, `World._build` calling an area's `people`).
    `tests/saved_game_test` picks up six games and watches them from the first frame.
- **Solhaven** (`chapter1`, `veyl_dawn`: they run with `qa` and `body` now): the camera
  follows him to both sides of the square, and what stands in front of him goes thin
  (trees, houses, stalls, the city wall, the gate); at the end of each film whoever's
  going goes behind the black; the climb up the Sunspire is on its stairs and walking;
  Tobin wakes and goes with Ysa; the chase starts behind Wren, goes round the fountain and
  not through crates; a note holds him till it's put away. **Wren, Dask and the hunters
  never had a map of their own bodies** (`tools/body_clear.gd`), so their hands went
  through them as they talked: they have.
- **The knife** (`AshfordDay._knife_out`): down on one knee, out of his belt, its point
  on each letter as it comes up. How he holds it was looked for among nine hundred ways,
  for one that's easy on every joint.
- **Hands** (`Figure3D.HandEase`): kept off their own bodies once and last, instead of by
  each part of it in turn; held to a side while he bends; off their laps by way of
  the lap. `tests/pose_change_probe` takes anybody through every change of pose.
- **People and things**: Tam, and the hero after him, walk round the stall's counter, not
  through it; Dask's crossbow is in both his hands; Tilly holds Corin's sleeve in front of
  her as the white light comes down (she turned right round to it, and her arm came out of
  her back); Bram's hand comes back off the bar before it drops, the hero's goes over its
  edge to the porridge; Corin's two decks hang in the small of his back (on his
  hip, his forearm was through them whenever he stood still); the skirted kneel on both
  knees; nobody sat spins on the seat.
- **The one look at Bram in his old coat** had the bar across his eyes, and the pair of
  them stood in the chest. His whole head's in it now.
- **He can't walk off the edge of the village** (`World._keep_in`), or be lost behind a
  cottage (`World.see_past_house`).
- **On a slow frame he lurched past sitting up** as he starts awake, and was held there.
  He stops at the same place however slow the frame.
- **Bram's forearms** (`bram_atlas.png`): a paler patch with a hard, ruled edge, over a
  brown smear, down the little finger's side of both. Blended out in the paint; nothing
  else on him's touched.
- **What the bot got wrong, put right**: with nothing drawn it couldn't tell where the
  field walls stand, so it passed over all of them and put one on the Great Lantern; a
  shoulder can't be measured with the arm over the head (a plain cheer read as 68
  degrees too far); it judged a first glance. It sees a hand up behind somebody's back
  now, from any distance.
- **Still flagged, and looked at close to: nothing to see.** Bram's elbow as his hand's on
  the hero's shoulder on the bed; the skin of the hero's left wrist there; Bram's
  wrist, inside his sleeve behind the pot, in the camp; and now and then a
  shoulder or an elbow for a tenth of a second as somebody turns.
- **Not done here**: the people in Solhaven who are still flat drawings (the courtiers,
  Aldric, the Hierarch, Liora, Morne, Maren) are waiting for Gary's models. None of it's
  been seen on a real Mac or iPhone.

### "When player goes down stairs it took ages then he walks out from between the counter and he's tiny"

One fault, there since the walk down the attic's stairs was made on 22
December. That walk goes on under the fade, and it was told to stop but only
looked before each frame's wait, not after: the taproom stood him at the foot
of its stairs, and a frame later the old walk put him back on the attic's, 28 m
west of the bar and 0.72 m under the floor. So the taproom came up without him,
he walked those 28 m (19 seconds), and came in through the wall and the counter
sunk to his thighs. Now he's at the foot of the stairs as the room comes up and
at the bar in 2.9 s. `p1_v7_test` watches both (it fails with the fault put
back: 28.0 m, 19.4 s); it had passed all week because it only waited for him to
get there. No other walk in the game has the same fault (all looked through).

## Gary's "a mac version that starts from waking in bed" (26 December, 14:15): the tester's start

"can you give me a mac version that starts from waking in bed as im happy
with the shard lands bit so dont need to check that anymore for errors or
improvments". The Night of the White Sky is signed off; he wants to be put
down at the waking each time he tests.

- **What it does.** On a device that has seen the Night of the White Sky
  through to its end (`Game.settings.seen_white_sky`, which the memory has
  set as it closes since November: his Mac and his iPhone have), **New Game
  opens on the hero waking in the attic**, the memory left out. On the title
  screen, down in the corner over the build's line, is **"New Game from the
  snow"**: the whole of it, as ever. A device that has never seen the snow
  gets the snow and one button, exactly as before: anyone he sends the
  download to still sees the opening.
- **It's for building the game, not for players** (theirs is the Skip once
  the Prologue's been finished, 3 December): `Game.TESTER_START`, a const in
  `scripts/game/game_state.gd`. **False before release**: New Game is the
  snow for everyone again and the corner's button is gone; nothing else
  changes. `Game.new_game_at_waking()` is the one question everything asks.
- **The waking is the game's own.** The memory isn't played or made
  (`Main._prepare_new_game` leaves `AshfordP1.prepare_memory` out, so the
  title is ready sooner and the first launch's bar is Ashford's alone). The
  game is told in its save (`AshfordP1.FROM_WAKING`, the flag
  `p1_from_waking`, set by `Main._on_new_game`), so a game closed in the
  attic and continued wakes the same way. `AshfordP1._attic` then puts up
  what the memory leaves, as it leaves it: the child's mark lit on the black
  (`SealMark.hold`, up over `WAKING_MARK_IN` 1.2 s, alone `WAKING_MARK_ALONE`
  1 s), the title's theme still playing under it (`TitleScreen._leave`
  doesn't stop it for this start; the memory's last moments bring the same
  theme up), the caption "Ashford / The last day of the Age.", the theme out
  over 1.6 s, and `_wake_on_the_mark` from there, not a line of it changed:
  his own mark under the child's, the child's tune, the draw back, the start
  up out of sleep. Morrowen's last line and the game's title on the mark
  belong to the memory's end and aren't played. From New Game to his own
  mark is about eight and a half seconds.
- **"New Game from the snow"** (`TitleScreen.new_game_snow`,
  `Main._on_new_game(true)`): the memory wasn't made under the title on such
  a device, so it's made then, behind "Into the Shardlands" (the words New
  Game pressed too soon has always had), all of it drawn once as under the
  title, and played. The button is outside the column (`SNOW_TEXT`,
  `SNOW_W`), so the title and its buttons sit exactly where they do for a
  player, with a save or without.
- **Checked.** `tests/waking_start_test.tscn` starts the game's own main
  scene and presses the title's real buttons: (nothing) New Game on a device
  that's seen the snow: no White Sky ever made, the mark lit before the
  caption, the theme under it and gone by the waking, woken on his mark with
  a start, the walk to the washbasin handed over, the save saying which
  start; `snow`: the corner's button, the memory made then and drawn;
  `fresh`: no corner button, the snow made ahead; `continue`: closed in the
  attic and continued. The corner's button is checked in the screen, wide
  enough for its words, and clear of the column and the build's line. The
  bot plays all four (`start_waking`, `start_snow`, `start_fresh`,
  `start_continue`). Stills: `title_shot -- <dir> seen|fresh [save]` (the
  title at a Mac's shape and a phone's, with a save and without) and
  `attic_peek -- <dir> fromwaking` (the mark, the caption, the attic coming
  up on his own mark, the draw back). `first_launch_test`, `mark_wake_test`
  (the memory skipped to its end, with the button and without),
  `white_sky_test` and `controls_test` pass as before.

```sh
godot --headless --fixed-fps 10 --path . res://tests/waking_start_test.tscn [-- snow | fresh | continue]
python3 tools/playtest_bot.py --only opening,start_waking,start_snow,start_fresh,start_continue,waking
```

## Gary's play-through notes of 22 December (the 21 December 18:32 build, on his Mac)

Thirteen notes from one play-through, and his Mac's speed log of the same
run (`user://perf_log.txt`, read off his Mac through TextEdit). What each
became:

### "Brams battle still running slow and glitches" / "Brams Battle seems to run a little slow"

His log, the build's first launch: Bram's duel 160 s at 104 frames a second,
but its slowest second at 3; 4.5 s to come up, 2.3 s stopped as Orlanthe was
called, two more of a third of a second; then 6.0 s stopped as the walk out
began. 73 shaders built in the duel and 47 at the walk out, after five weeks
of drawing things ahead. Three causes, found with two new tools
(`tests/pipe_watch.gd`, `tests/shader_watch.gd`: below):

- **What was built ahead didn't stay built.** Godot shares one shader
  between every built-in material set the same way (StandardMaterial3D, a
  particle material), and frees it, and every pipeline built for it, the
  moment the last such material is freed. Nearly all of this game's
  materials are made in code as they're wanted, so a strike's sparks made
  theirs, played a second and took their shader with them; the next strike
  built it again. The warm-up pits had the same fault: each drew its things
  once under the floor, was freed, and what it had built went with it. In
  one play of Bram's duel the watch counted 87 kinds brought back after
  they'd gone, the same sparks' eleven times. **`ShaderKeep`**
  (`scripts/game/shader_keep.gd`) now keeps one light copy of every kind of
  built-in material drawn in a duel's world or in the snow, for as long as
  the game runs: built once, kept. Every duel in the game has it
  (`DuelField3D._build`), and the White Sky's set.
- **A glowing Totem's light rebuilt its material every 3.7 seconds.** Its
  glow breathes; at the bottom of each breath `_tint_model` dropped the
  Totem's tinted copy of its material for a fifth of a second and made a new
  one on the way up: a new material, its shader and all its pipelines, for
  as long as the Unspent Hour stood in Bram's duel, and at every flash on
  any Totem in any duel. The copy is kept on the mesh and used again
  (`tint_copy_kept`). Two shaders written in code were made afresh on each
  use too (a shaft of light's, the Hour's sand): one of each now.
- **Things were first drawn in play that could have been drawn under the
  title.** (a) The walk out's small hand, its card and halo were "warmed"
  under the white as the walk out began: that warm-up was the 6 s stop. It
  runs while the memory is made ahead now (`_warm_out_ahead`); the white's
  own pass then finds everything built. (b) The duel's models were drawn in
  their pit only as a knockout leaves them (glowing, the crystal sheen
  over), never as they stand, so each one's own shader was built the moment
  it was called: now as it stands first (dressed as `_load_model` dresses
  it: the Hour in its glass with sand, bulb and the close-up's pass, the
  hunter's hounds in their smoke) and the frame after as a blow lights it
  (the glowing copy, the rim of light, the sheen): `warm_as_stood`,
  `_warm_struck`. (c) The duel's own warm-up goes by the decks, and the
  White Sky's hands and set board aren't laid when it asks: the Unspent Hour
  and the hunter's three standing Totems were read from disk and built as
  the duel began (the 4.5 s). `WhiteSky._prepare_duel` asks for them itself,
  with both of the Totems he can call first and Orlanthe, and their files
  are kept loaded (`warm_models`'s `hold_ids`). (d) Made ahead under the
  title, the duel's warm-up was cut off at ten seconds whether or not it had
  finished (Orlanthe is last on the list): sixty there now
  (`DUEL_WARM_MAX_AHEAD`), and it waits on every pit. (e) **`WarmKinds`**
  (`scripts/game/warm_kinds.gd`, `assets/baked/white_sky_kinds.res`): one
  small thing of each of the thirty kinds of built-in material that the duel
  and the walk out were still first drawing in play (sparks, ribbons, the
  pages' particles), drawn once in the snow's picture and once in the
  duel's as the memory is made. The list is written by the watch from a
  headless play-through (`white_sky_test ... ahead duel shaders kinds`, once
  for each Totem he can call); a scene that changes just builds its new
  thing when first wanted, as before, until the list is written again.

The count, one play of the duel and the walk out after the making-ahead
(`tests/shader_watch.gd`, headless, the Hour called):

| | before | after |
|---|---|---|
| shaders first used in play | 30 | 2 |
| a shader made again from the same text | 1 | 0 |
| kinds gone and brought back (rebuilt) | 87 | 0 |
| a built shader first put to a new kind of mesh | 10 | 1 |

What's left (once a session each): a river hound drawn flat at about 12 s,
not traced; Orlanthe's glowing copy, which the watch takes for new though
her model is drawn both ways in the pit; and the ice chips' shader on
particles. The blow's flash sprite, a page of light and his own page are
drawn ahead too now (`warm_fx`, `_warm_duellists`, `_warm_out_ahead`).

The shader library the builds bake from (`assets/baked/code_shaders.res`)
was re-run: 178 kinds, four new (the hoist's rope, and three of the 20
December models' materials).

**Not measured on a Mac.** This machine has no graphics card: the counts
above are what the game asks to be built, not how long his Mac takes to
build it. The next build's speed log is the proof: Bram's duel's "shaders
built" and "slowest second" lines, and the walk out's.

`tests/pipe_watch.gd` prints every frame a shader or pipeline is built in,
with what had just joined the picture (needs the picture drawn: on this
machine Bram's duel takes most of an hour, `white_sky_test ... ahead duel
tiny pipes keys`). `tests/shader_watch.gd` needs nothing drawn: it reads
the tree every frame and says what's first drawn with a shader the picture
hasn't used, a shader made again, a kind brought back after it had gone,
and a shader first put to a new kind of mesh; three minutes for the duel
(`... ahead duel shaders`; `nokeep noaheadout` for the before).

### "Serpent stand I don't like let's rerecord that"

Gary chose the story critic's 3 b (22 December, "going for number 3"):
the Weft Serpent's call is now one line, "Serpent. Hold them off."
(`WhiteSky.SHOUT_SERPENT`), and `CALL_LINES["weft_serpent"]` is empty, so
"Hold them off." is no longer said again after it. His take is in at
`assets/audio/vo/ashford/bram/9cac41fc.ogg` (levelled by `tools/vo_master.py`,
2.09 s; heard as "Serpent, hold them off.", 0.7 s between the name and the
order); his original is `assets/audio/source/vo/9cac41fc.mp3`. The two old
takes ("Serpent. Stand.", `cc72a1bf`; "Hold them off.", `69db4a98`) are out.
The same evening, asked what "Hour. Stand." could be (by machine it was
heard as "our stand"), three ways were put to him and he chose 1, with his
take: the Unspent Hour's call is one line too, "Hour. Buy me some time."
(`WhiteSky.SHOUT_HOUR`), and the first move has no line of its own now
(`MOVE_LINES["call"]` and `CALL_LINES` are gone). Both cards are called the
same way: the name, a beat, the order. The close-up of the child's face in
the glass comes 0.9 s into his call (`HOUR_FACE_AT`), where "Buy" begins in
his take, so the shot up the Totem has 0.78 s of its own now (the cut to it
comes 0.12 s into his call), where it had 1.3 s before "Buy me some time."
as a line. The close-up comes only while his call is still being said and
no card is asked for (`_hour_face_in`; the critic's G15: a tap in the call's
first 0.9 s cut it short, the strike was asked for, and the close-up came
anyway and hid the ring to tap, on a phone with nothing to tap past it).
`white_sky_test` takes "calltap=<s>" (taps that far into his call: no
close-up, the duel goes on) and "callskip=<s>" (Skip pressed in it): both
pass. His take is
`assets/audio/vo/ashford/bram/ec1e37a5.ogg` (2.03 s; heard as "Our. Buy me
some time.", "Hour" ending at 0.32 s); his original is
`assets/audio/source/vo/ec1e37a5.mp3`. The old takes ("Hour. Stand.",
`9c753499`; "Buy me some time.", `67bb762c`) are out.

### "Get back form him doesn't seem to flow how can we make that part better"

Asked as a question, so three ways were put to him; his answer the same
day: **"get back from him - 1 and 3 - push"**. Built (`WhiteSky.tap_says_it`;
false is as it was, the tests' `tap_late`):

- **Why it didn't flow.** Stills of the beat as it was (`white_sky_test --
  <dir> 1.5 duel keys only=shield`): the Warg strikes his back and is gone
  from the picture; he stands bowed; he turns; the line is said over his
  shoulder to a Warg that stops on the word; then the camera goes back
  behind him, his hand comes up, and the game waits. He told it to get back,
  it did, and only then was the player asked for the Totem that was meant to
  be the answer.
- **3: the line is "Get back."** (`BEAT_LINES` "charge"). The bundle and its
  lit mark are in the picture; "from him" was saying what's seen. Its voice
  is his own take of "Get back from him." cut after "back"
  (`assets/audio/vo/ashford/bram/327c1433.ogg`, 0.85 s; the old take
  `e12f55e3.ogg` is kept, not played). A take of its own is 22-10 on the
  Still to Make list.
- **1: the player's tap says it.** After the blow nothing is said. As he
  comes round the Warg leaves its ring for the child again and, 1.8 m out,
  sinks into its gather (`_warg_comes(..., gather)`, `COIL_LOW`), an ember
  kindling at its jaws, a growl, the child's mark lit on the bundle
  (`_shield_coil`). His hand comes up with the two cards at once: **4.6 s
  after the blow, where it was 6.4**. While the player chooses it holds
  there and growls again every two or three seconds (`_coil_growl`); it
  never comes nearer, so nothing can be lost by taking your time. The tap:
  the cut over his shoulder that the line always had, the Warg springing
  (slowed, `_warg_springs`), "Get back." 0.1 s in (`_tap_rescue`). As his
  word ends the Totem is called, and as its light comes up, 0.3 s on
  (`RESCUE_PILLAR`), a burst of it across the Warg's path, 3.2 m off its
  ring by then, and the Warg thrown back onto its ring in half a second
  (`_warg_backs(RESCUE_BACK, driven)`), not backed off slowly. The shot
  over his shoulder is held through that and 0.2 s more (`RESCUE_SEEN`)
  before the cut to the Totem rising: a second from the call to the cut.
  "Hour. Stand." is said 0.6 s later than at the other moves
  (`RESCUE_LINE_LATER`), over the throw, so the shot up the Totem keeps its
  1.3 s before "Buy me some time." cuts to the face in the glass. (Since
  that night his call is "Hour. Buy me some time.", the face 0.9 s into it:
  above.)
- **Tried and taken out the same evening: the Totem called into the middle
  place**, straight across from the Warg, so that it landed in the Warg's
  way (`WhiteSkyDuel.PLAY_CALL_SLOT`; `DuelHuman.Scripted`'s "call" step
  takes a place by its number now). The beat itself drew well (the low shot
  up the Totem with the Warg mid-spring behind the pillar of its light). But
  the Hour then stood between every later camera and the middle of the
  Circle: Orlanthe came down behind its glass, its upper bulb lay across a
  third of her close-up as she arrived, the hooded figure was half hidden
  behind it for "You'll not have him.", and the close-up of the child's face
  in the Hour ("Buy me some time.", 4 December) was silently dropped,
  because every one of its six camera places had Bram's face behind the
  glass. The Totem is back on his left, where it always was, and the Last
  Page is as it was. Kept from it: five lower camera places for the face
  close-up as a net (`HOUR_FACE_SHOTS`), and a test that fails if the
  close-up isn't shown (`hour_face_seen`), which nothing checked before.
- Gary's order of 8 December holds: he takes the blow, he says it, he calls.
- Checked: `white_sky_test ... duel ahead` headless, the new order's own
  checks (the Warg gathered 1.8 m out, a growl or two while the bot chose,
  the tap 4.3 s after the cards were asked for, his word 0.3 s after the
  tap, the Totem called 1.0 s after that with the Warg 3.1 m out, the face
  close-up shown), and again with the Serpent called (`serpent`); `tap_late`
  for the before (6.4 s from the blow to the cards, his word at 4.6);
  `white_sky_play_probe` with each of the two Totems (every step made, none
  skipped); the playtest bot's White Sky, whole, with each of the two
  Totems, and its skip (`/tmp/playtest/tap5`: all three passed, no errors,
  no problems; "Get back." voiced at 2:30, "Hour. Stand." at 2:32, or
  "Serpent. Hold them off." at 2:31); `white_sky_sounds_test`; `tests/load_all`:
  0 failed. Drawn and
  looked at: the beat, three times as it changed
  (`white_sky_test -- <dir> 99 duel keys small only=tapsays max=21`), and
  the Last Page with the Totem in the middle (`... 1.5 duel keys small page
  summon fast=4`), which is what took it out of the middle. The critic's
  review of the run: `docs/critic/reviews/2026-12-22b.md`.
- **The critic's review of the beat** (`docs/critic/reviews/2026-12-22b.md`:
  "It flows now"; five suggestions, 12 to 16, Gary's to answer) found
  glitches in it, mended the same evening: the duel screen's own lean
  towards a called Totem (`DuelScreen.fx_call`'s `cam_focus`) pulled the
  held shot 36 cm down and off Bram, his head and shoulder out of the
  picture for half of it (G9: the lean is begun before the film is told of
  the call, and every other call's shot ends it by cutting; here no lean
  is taken from the tap until the held shot is cut from,
  `DuelField3D.focus_held`. The test follows his head through the shot
  now: well out of the picture in 4 of its 11 frames before, `nopin`, none
  after); the Warg was thrown
  0.3 s before the Totem's light
  came up (G10: on the light now); the hold ran alongside the throw, so the
  cut came as the Warg arrived (G11: after it); the master script was a
  version behind for the beat (G12); the played card's white flare stood
  under "Get back." for the first third of its caption (G13: the card is
  gone in a third of the time at this move, `_play_hand(card, quick)`).
  And one the test's new measure of his head found in the bot's whole
  play-through: the shot over his shoulder is taken on "the child's side",
  which was whichever side of his head's line the bundle lay, and the
  bundle lies 0 to 6 cm left of it and sways across as he breathes. Cut at
  a fixed moment as he came round, it was always his left; cut at the
  player's tap, it was sometimes his right, his head half out of the
  picture's side and the bundle behind him. His left now, whenever he's
  holding the child (`_warn_shot`). Four whole play-throughs after it: his
  left each time, his head 8 to 11% in from the picture's side and still
  through the shot.
- **The Serpent's cry still answers its name.** The same evening another
  session put Gary's new call in ("Serpent. Hold them off.", above) with
  the Weft Serpent's cry timed to the gap after "Serpent,"
  (`SERPENT_CRY_LATE`). His call is said 0.6 s later at this move now, so
  the cry is put back by the same (`_tap_rescue`): in the test's record of
  what's heard it comes 1.4 s after the Totem's call sound, between the end
  of "Serpent," and the start of "hold", as it did.
- **A glitch found on the way, there since 6 December**: the cut to the
  child's face in the Hour's glass was drawn a frame late (it's made off a
  timer, after the field has placed its camera for the frame), and for that
  one frame the glass's clean face was already on in the shot before, so
  the Warg's mane showed its own orange through the Hour's upper bulb. The
  camera is put in place as the cut is made now (`_hour_face`). Drawn after
  the fix, every frame from 0.7 s before the cut to three after it
  (`white_sky_test ... only=facecut`): the frame of the cut is the close-up.

- **"all apart from 15"** (Gary, 22 December, 21:54, to the critic's five on
  the beat, 12 to 16). Built that night: 12, 13, 14 and 16. Not built: 15
  ("Get back!" asked for as a bark: the direction stays "low, hard", and
  22-10b is off the recording list) and 14 b (a turning-back in place of a
  blow, for the Hour only: it wasn't in what was put to him).
  - **12, the shot behind him waits for the Warg.** The picture went up to
    the cards while the Warg was still on its way in, so its crouch was
    made small and far off. Now the shot behind him is held until it has
    sunk into its gather and lit its ember (`coil_hold`, `COIL_SEEN`,
    `_coil_due`): gathered 0.4 s before the picture begins up. The cards
    are asked for 5.3 s after the blow (4.6 before; 6.4 before the tap said
    the line).
  - **13, it stays alive while the player chooses** (`coil_alive`). Its
    ember stays lit at its jaws with a warm light on the snow in front of
    it (`_ember_on`: the flash sprite's own kind of sprite and one small
    light, no shadow), seen from the high shot as well. On each growl it
    rocks 18 cm forward and back (`COIL_ROCK`), the ember flares
    (`_ember_flare`) and the phone gives a soft buzz (`COIL_BUZZ`). The
    first three growls come 2.2 to 3 s apart as before; after the third,
    every 4 to 6 s, lower and quieter (`COIL_GROWL_LATER`), so a player who
    takes a long time isn't nagged. It never comes nearer: the test fails
    if it's ever more than 1.8 m + its rock off its ring before the tap.
    A low growl held under the wait is wired (`coil_bed_sound`,
    `_coil_bed_tick`) and plays only if a sound called `warg_growl_low` is
    in the game: there isn't one, and it's on the Still to Make list as
    his to make or leave.
  - **14, the save has a second and a half of its own**, still in the shot
    over his shoulder. While he says "Get back." the shot eases 3.5 degrees
    towards the Totem's place and its lens opens 4 (`_warn_shot`'s `bring`,
    `RESCUE_PAN`, `RESCUE_LENS_OUT`), so that place stands 14% in from the
    picture's left edge with his head where it was (the critic asked for
    six to eight degrees and a fifth of the way in; past 3.5 his head began
    to leave the right edge). As his word ends the Totem is called; 0.3 s
    on, its light is up at its place and a blade of it crosses the snow to
    the Warg in 0.2 s, in the Totem's own colour, gold for the Hour
    (`_rescue_blade`: two sheets of light soft at both ends, a bright head
    running with it, a light on the snow). The Warg breaks against it
    (flash and sparks in that colour, a heavy buzz, the game's own hurt cry
    for it: a hound's whimper, the first one only, at the pitch the game
    gives a beast its size, `_warg_whine`) and is driven back onto its ring
    in half a second, ploughing: snow thrown up three times on the way and
    two ruts left in the snow, one under each side's paws, which stay for
    the rest of the duel (`_plough`). The shot holds half a second on that
    (`RESCUE_SEEN`), then cuts to the low shot up the Totem, and his call
    begins on the cut (`RESCUE_LINE_LATER`). The critic had "Hour." said
    over the hold, written when "Buy me some time." was a line of its own;
    with the two one recording, the face in the glass comes 0.9 s into it
    and the low shot between must have its time. From the tap to the next
    prompt: 4.7 s as the test plays it, which taps his call through 1.6 s
    in; about 5.3 s for a player who lets him finish it (by the code's
    numbers, not measured), 4.9 before tonight.
  - **16, an early tap is kept** (`keep_early_tap`). For about 1.2 s the
    first card is in the picture and lit while the second is still being
    drawn in. A tap on a lit card then lifts it at once, with its sound,
    and it's played the moment both are up; the instruction line isn't
    shown.
  - **Found on the way.** The furrow was first one trough down the line
    the Warg went back along. From the high shot that line lies exactly
    under the hooded figure's long shadow, and from the shot over his
    shoulder it couldn't be told from a shadow of the Warg's own: two
    ruts 36 cm either side of the line now (`FURROW_APART`). The blade was
    first the Totem's pillar picture laid on its side, which ends hard at
    its foot: that end stood at the Totem as a straight edge on the snow.
    It has a picture of its own, soft at both ends, in the same kind of
    material (`_blade_texture`). The fourth growl came as quickly as the
    first three (counted one late). His call's caption came up a frame
    before the cut to the Totem (the cut is drawn a frame late, as every
    cut made off a timer is: handover): the line is said 0.15 s later.
  - **Checked.** `white_sky_test ... duel ahead` headless: the Hour, the
    Serpent (`serpent`), a tap while the cards are coming up (`earlytap`,
    and with `serpent`), a 16 s wait (`dither=16`: five growls, at 2.5,
    5.0, 7.3, 12.3 and 17.7 s; it rocked five times, never past 1.96 m),
    his call tapped away (`calltap=0.3`), and with all four off for the
    before (`nohold noalive nosave noearly`). The whole memory (`4 mischief
    ahead`). The shader watch, each Totem (`shaders`): 2 new shaders and 1
    new pairing in play, the same three as before tonight: the ember, the
    blade and the ruts build nothing new. `white_sky_play_probe`,
    `white_sky_sounds_test`, `tests/load_all` (0 failed). The playtest
    bot's four parts of the White Sky (`/tmp/playtest/save1`: all passed,
    no errors, no problems). Drawn and looked at four times as it changed
    (`white_sky_test -- <dir> 99 duel keys dither=4 only=tapsays_gather_00,
    tapsays_ember_1,tapsays_rock_1,tapsays_blade,tapsays_landed_03,...`).
    The critic's review of it: `docs/critic/reviews/2026-12-22c.md`.
  - **The critic's second look** (`docs/critic/reviews/2026-12-22c.md`:
    12 and 16 "yes", 13 and 14 "mostly"; "the order is right") found
    these, mended the same night. The hooded figure stood behind its Warg
    for the last frame of the held shot (G19: it's sent home on the cut,
    and the cut was drawn a frame late, as every cut this film makes off a
    timer was; `_take` places the camera as it cuts now, which cures all of
    them). A tap in the first third of a second could land on the Serpent's
    card where it waits unseen, up and to the right of his hand, before it
    flies in (G20: an early tap is kept only on a card that's down in his
    hand, `_card_at`'s `landed`; the test's `earlyghost` taps there and
    fails if it's kept). "Get back." stayed on the screen across the Warg's
    forefeet as the light reached it (G21: taken down as the blade sets
    off). A skip while he's choosing left the ember and the growl bed to
    themselves (G26). The script still called the line "a bark" and had the
    Hour rise after the cut (G23), two of the test's printed lines misled
    (G24), and "4.7 s" had the test's own tap in it (G22, above). Drawn
    frame by frame after them (`only=savestrip`: every frame from the
    Totem's call to the face in the glass, a tenth of a second apart, G25):
    the pillar at its place, the light across to the Warg two frames
    later with his word already off the screen, the Warg struck and going
    back over the next four, the two ruts and the hooded figure standing
    clear of its Warg in every frame of the hold up to the cut, his call's
    caption on the frame after the cut. Every check above run again on
    the mended code, and the bot's four parts (`/tmp/playtest/save2`: all
    passed, no errors, no problems).
    **One thing it raised outside the four, not settled:** whether the
    child's face in the Hour's glass can touch the film's top bar. In the
    strip the face is well clear at the cut with the bars on (its eye a
    quarter of the way down the picture). But the Hour bobs 8 cm up and
    down every 3.5 s and the close-up is aimed where the face was at the
    cut, so the face rides about 45 px up and down a 720-line picture;
    by arithmetic, a cut made at the bottom of its bob could bring the brow
    to the bar (72 px at 16:9, half that on a phone) just before his line
    ends and the bars go. Not drawn, not changed (it's as it has been
    since 4 December): `_hour_face`, `DuelField3D`'s `hover`.
    **Its five new suggestions wait for Gary, none built**: 17 (the Warg
    still coming when the light hits it: a steady spring, the lens closing
    through his word, its ember put out by the Totem's light), 18 (a kept
    tap answered sooner and shown more plainly), 19 (the ruts drawn as
    ploughed snow: lighter, ragged, a pale rim), 20 (a bigger rock, and
    the buzz on the first three growls only), 21 (14 b, for the Hour only).
  - **Not checked.** Nothing was heard (no sound device here): the growls'
    spacing and levels, the whimper's pitch and length, and where "Get
    back." and his call fall against the picture are by the numbers. The
    buzzes haven't been felt on a phone. Nothing has run on a Mac or a
    phone.

- **"yes to all 5 and push"** (Gary, 23 December, 01:21, to the second
  look's 17 to 21). 12, 13, 14 and 16 were pushed at once (10134a0). The
  five, built that night, each behind a switch on `WhiteSky` with a test
  argument for its before (`no17` to `no21`):
  - **17, the Warg is still coming when it's answered.** (a) Its spring
    was quickest at first and all but spent by the time the Totem's light
    reached it. It's at one pace now (`spring_steady`, `SPRING_STRIKE`,
    `SPRING_AT_STRIKE`): 3.2 m off its ring and moving when the Serpent's
    blade reaches it, 3.0 when the Hour turns it (0.2 s sooner); never
    past 3.3, as before. (b) The shot over his shoulder eased round to
    the Totem's place and opened while he said "Get back.", which worked
    against the Warg's approach. It's taken already turned and opened
    (`rescue_composed`: the Totem's empty place 15% across the picture
    from the cut) and its lens closes 1.5 degrees through his word
    (`RESCUE_LENS_IN`; it opens 4.5 now, `RESCUE_LENS_OUT`, so his head is
    as far inside the picture's edge at the word's end as it was). (c)
    Its ember went out on the tap. It stays lit through the spring and
    flares as it leaves the snow (`ember_rides`); the Totem's light is
    what puts it out. And it's at its jaws now, carried on the last of
    its head's bones (`_ember_on`): it was 0.55 m ahead of its middle,
    which on a beast this long is its chest, and read so from the high
    shot.
  - **18, an early tap answered sooner and seen** (`early_quick`). It's
    played as the second card lands, not 0.45 s after (that wait is for
    the bracket and the instruction, which a kept tap doesn't show): 0.2
    to 0.7 s after the tap, where it was 1.3. The tapped card lifts twice
    as far (`EARLY_LIFT`), the other dims (`EARLY_DIM`, once it's down in
    his hand), and a second tap changes the choice.
  - **19, the ruts drawn as ploughed snow** (`ruts_as_snow`, `_plough`).
    About half as dark and towards the violet of the field's shadows;
    each mark its own breadth, length and turn; a pale mark of heaped snow
    along the outer side of each (`WargFurrowRim`: a second MultiMesh of
    the same kind, white); and a churned patch where it was struck, dark
    hollows and pale clods, laid first. The Serpent's side only now (21).
  - **20, a rock that can be seen and a buzz that stops** (`rock_big`).
    On a growl its weight goes back 14 cm, lower, and then forward 26,
    longer, over 0.9 s (`COIL_ROCK_BACK`, `COIL_ROCK_FWD`): 40 cm in all
    where 18 was about 12 px of the high shot. Never nearer when it's
    done. The buzz comes with its gather and its first three growls only.
  - **21, the Unspent Hour turns the Warg's spring back**
    (`hour_turns_back`, `_warg_turns_back`; the critic's 14 b). The Hour
    doesn't strike. As its light comes up a ring of it runs out over the
    snow from its foot, and the Warg goes back along its own path with
    its run played backwards: to where it gathered in 0.45 s, its ember
    still lit there, and on back onto its ring in 0.35, the ember going
    out. For half a second the falling snow in the whole picture rises
    (`_snow_turns`: a pull against the way the storm's flakes are blown,
    twice their speed's worth, and the same pull back; a number on a
    material the storm already has). The duel can't be drawn here fast
    enough to see it move, so it has a probe of its own, drawn at 30
    frames a second on black with the same two functions
    (`tests/snow_turn_probe.tscn`): the flakes by the lens drift 22 px
    left and 8 down a frame before; 26 right and 16 up turned, for 0.47 s;
    24 left and 10 down after. A tick of glass in place of the
    whimper (`_hour_tick`: the first snap of his ice crack pitched up,
    until there's an `hour_tick` of his own in `assets/sfx`; on the Still
    to Make list as optional). No blow, no cry, no ruts, and the shot
    holds as long as the blade's save does. **The Weft Serpent keeps the
    blade, the whimper and the ruts**, so the two cards differ in their
    first second.
  - **Found on the way.** The ember and the blade's head came up from
    black and went out to black, and a sprite is laid over the picture,
    not added to it: for a tenth or two of a second each was a dark smudge,
    seen on the Warg's face at the strike in the Serpent's strip. They
    fade by their alpha now, as the field's own flash does. (Last night's
    too: it's in what went up at 01:21.)
  - **Checked.** `white_sky_test ... duel ahead` headless, each of: the
    Hour, `serpent`, `earlytap`, `earlytap serpent`, `earlyghost`,
    `dither=16`, `calltap=0.3`, the five's before (`no17 no18 no19 no20
    no21`), the night before's before (`nohold noalive nosave noearly`),
    `serpent no19`. The whole memory. The shader watch for each Totem: 2
    new shaders and 1 new pairing, the same three as before (the pale
    rim, the ring and the snow's turning build nothing). The play probe,
    the sounds test, `load_all`. The playtest bot's four parts of the
    White Sky (`/tmp/playtest/five1`: all passed, no errors, no problems).
    Drawn frame by frame (`only=savestrip,rockstrip,earlystrip`): the
    Hour's turning-back; the Serpent's blade and ruts, and the high shot
    after; the rock from the high shot; an early tap on the Serpent's
    card (the Serpent lifted, the Hour dimmed, the cut over his shoulder
    on the next frame). The Hour's strip was drawn before the ember was
    moved to its jaws and its fade mended; the Serpent's after.
  - **The critic's third look** (`docs/critic/reviews/2026-12-23.md`:
    17, 18 and 20 "yes"; 19 "half": the painted bars are gone, but the
    pale rim and the churned patch can't be found at any enlargement, and
    from above the ruts run into the hooded figure's shadow; 21 "yes as
    built; the time of it unproven": not a blow and not a stutter, but
    the gold ring runs out like a shockwave, and the snow takes a quarter
    of a second to turn and turns for half a second while the Warg goes
    back for 0.8, so at each end of it the Warg goes back through snow
    falling forward). Mended from it the same night: the ember sat on the
    Warg's brow from over his shoulder (G28: 17 cm lower, in its jaws
    from there too); and **the Serpent's low shot had lost its head**
    (G31). The low shot of one of Bram's own Totems is the one from low
    behind it (`_behind_low`: from in front the picture would look back
    into his face), made for a Totem rising into it. Since the save is
    held over his shoulder first, the Serpent has risen by the cut: its
    head was above the picture for the whole 1.6 s, coils and a column of
    neck as he called it by name. This was 22 December night's doing (the
    critic's 14), not the five's. After the held shot, for a Totem with no
    close-up of its own to come, the shot is from further back and out,
    looking up past the top of its model (`hero_keeps_head`, `HEAD_SHOT`,
    `_model_top`): the top of the Serpent a fifth of the way down the
    picture all the way, the Warg across the Circle two thirds down. The
    Hour keeps its own low shot: its face is the close-up that follows.
    Not mended, on its say: the played card fading across the Warg's
    forelegs for a frame after an early tap (G30: "look on the Mac; don't
    mend blind"), and the rim that doesn't show (G29: its cure is its
    suggestion 24). **Its three new suggestions wait for Gary, none
    built**: 22 (the Warg hung an eighth of a second as the ring reaches
    it, then it and the snow going back together, the snow for as long as
    the Warg), 23 (the Warg's own snarl played backwards under the tick),
    24 (a rim on the ruts that shows, and the ruts turned off the line of
    the hooded figure's shadow).
  - **Two things the long waits turned up** (`dither=12`, `dither=16`).
    The hooded figure steps aside for the shot over Bram's shoulder until
    it's clear of its Warg, up to 1.6 m; from some of the places that shot
    is taken, as Bram's head moves, 1.6 left it a tenth of a degree short,
    and the test failed one wait in three. 1.75 now (`HUNTER_ASIDE`); it
    steps only as far as it needs. And a tap can land in the middle of a
    rock: the test allowed the Warg no nearer than its mark at the tap,
    which the rock itself now breaks by up to 26 cm (it springs from its
    mark all the same).
  - **Not checked.** Nothing heard: the tick (and whether the Hour's own
    chime covers it), the growls, the whimper. The buzzes not felt. The
    snow's turning seen only in the probe, not in the duel at full frame
    rate. Nothing on a Mac or a phone.

### "Light in brams hand at end should be back of his hand at the moment it's on the front"

His hand is lit twice at the end, and the note fits either: both changed.

- **First light, the close-up of his hand.** The mark on the back of his
  hand began to die as his hand came over, and was dark by the time the
  page lay open under his fingers with his name alight on it: the last
  light in the picture was in his palm. Now the light passes from the page
  to his hand (`mark_takes_light`): the mark is banked low while the card
  flares white and opens, comes up to its full glow as his name on the page
  dies to ink, is held while the page goes to his coat, and dies as the
  picture draws back.
- **The last picture, his mark answering the child's.** Measured
  (`white_sky_test` prints it now, and fails over 75): the back of his hand
  stood 36 to 51 degrees off the camera, half edge-on, so its glow read as
  coming from the side of his hand. His palm is turned away from where the
  camera stands (`answer_square`): 4 to 25 degrees.

### "When player says cold as ever he should be touching his neck or feel the mark first"

At the glass his hand goes up to the mark on his neck before the thought,
rests there through "Cold as ever." and comes down after it
(`AshfordP1._hand_on_mark`, `_hand_off_mark`): 0.6 s up, a second held.

### "Look around attic - he doesn't look"

The thought "Look round the attic" was said over him standing still. Now
the camera leaves the glass and turns round the room as he looks (the bed,
the eaves, the window), his head and eyes going with it, the two thoughts
over the turn and the third on the bed (`look_round`, `look_bed`,
`look_back`; the scenes `attic_look_round`, `attic_look_bed`,
`attic_look_back`).

### "Stairs down from attic don't look right"

The attic's way down was a flat dark plate on the floor that he walked onto
and faded. It's a stairwell now (`InnRooms._attic_stairs`): a hole cut in
the floorboards (the floor's own mesh cut, its baked light kept), nine
steps going down with worn treads, a rail and newel posts round three
sides, the trapdoor leant against the gable, and the taproom's lamplight
coming up the well. He walks to the stairhead and goes down them, seen from
across the well, and the fade comes as his head passes the floor
(`_to_stairs_head`, `_down_the_stairs`). Bram, at night, goes down the same
way. Built after `BakedLight.prepare`, so the room's baked light isn't
disturbed. `tests/stairs_peek` draws it (and the look round).

### "Beams arm changes as his wiping counter in the inn"

Bram's arm. Measured (`tests/wipe_probe`): while he wipes, his hand is held
to the rag by his arm's reach, and the reach starts from wherever his clip
has his arm; when he speaks his talking clip moves the arm under it, and the
forearm's roll jumped 110 degrees in one frame, back and forth, as he
talked. For as long as he wipes, that arm is held at its resting pose
before the reach is laid on (`Figure3D.steady`, the `SteadyArm` modifier):
the roll now moves half a degree.

### "Eating porridge make it a little bit faster"

A fifth quicker, each spoonful and the waits between (`EAT_QUICKER` 0.8).

### "Make walk to lantern with Bram a little bit quicker"

His walk 1.4 to 1.8 m/s, Bram's 1.6 to 2.05 (`GREEN_WALK`, `GREEN_WALK_BRAM`).

### "Putting lanterns on pole ... you can't see rope clearly or what's really happening with the lanterns and they are just stacked on top of each other"

The three lanterns hung one above the other on one hook, on a rope a
hair's width. Now a yoke hangs from the hoist's rope: a short bar with
three hooks, the outer two on short cords and the middle one lower, so the
lanterns hang side by side in a shallow V and none hides another. The rope
is thicker, twisted hemp (its own shader), running visibly from the cleat
on the post up over the pulley and down to the yoke, with turns round the
cleat. Each lantern is carried up in his hand and seen onto its hook, and
they swing a little as the yoke is hauled. The camera stands closer and a
little to one side so the rope doesn't cross his face
(`AshfordP1._yoke`, `_hang_on`, `_hang_three`, `rope_mat`; `tests/hoist_peek`).

### "Think there should be more diloige over corins letter"

In the morning, after "My way out of this mud-hole!", Corin takes the
letter out of his coat and shows it ("Look at that. Vellum. The House's own
seal, in red..."), and there are three things to ask while it's out: when
he goes, how he got the Guild to take him, and whether you can read it. If
you ask to read it he holds it out and doesn't let go, his thumb over the
foot of the page, and you notice; that evening on the wall, when he says
his mam's note falls due in the spring, you place it ("The foot of the
page. That's what was under his thumb."): the terms are the price. Eight
new lines (22-01 to 22-08), in `docs/script/v7_prologue.md`,
`vo_new_2026-12-22.md` and the "Still to Make" doc, shown as words until
they're recorded. Written without asking, since he asked for more: his to
change or cut.

### Checked

- The playtest bot on every part the day touched (the White Sky, waking,
  the Prologue's day, the Lantern Duel, the evening's order, Lantern Night,
  Dask's duel, Chapter 1's duels, the friendly games): nine parts, all
  passed, no errors, no problems (`/tmp/playtest/final`), and the White Sky
  and the day again after the last changes. `tests/load_all`: 0 failed.
- The bot plays the White Sky made ahead now (`ahead`, as New Game makes
  it), so the making-ahead's own checks run: 70 kinds of material kept
  built, the walk out's hand and card drawn, 12 of the duel's models drawn
  as they stand, every pit finished before it's left. The day's test checks
  the new staging ran (his hand to the mark 0.67 s before the thought, the
  look round, 0.72 m down the stairs, three lanterns on the yoke, the
  letter out), and the White Sky's that the mark took the page's light and
  how the back of his hand faces the camera as it answers.
- Drawn here and looked at: the attic's stairwell, the walk down it and the
  look round (`tests/stairs_peek`); the hoist, yoke and lanterns
  (`tests/hoist_peek`); the first light close-up of his hand and the walk
  out's last pictures (`tests/white_sky_look ... first handonly`, `out`);
  the shield beat (above).
- Measured, not drawn: Bram's wiping arm (`tests/wipe_probe`: five faults
  before, none after); the porridge (`tests/eat_probe`: three mouthfuls to
  within 2 cm, 10 s where it was 12; its one "jerk" is there at the old pace
  too); the mark at the glass, the look round and Corin's letter (the day's
  play-through: `felt_mark`, `looked_round`, `letter_out`).
- **Not seen at all**: the walk to the Lantern at its new pace and the
  lanterns hung in the village itself (the village can't be drawn on this
  machine: the hoist was drawn alone, with the two of them at it).
- The story critic's review of the run: `docs/critic/reviews/2026-12-22.md`
  (eleven suggestions, all Gary's to answer). Its glitches fixed the same
  day: the script still said "never once" at the glass; the re-record list
  in `decisions.md` went by sheet numbers that have since moved (named by
  words and ids now); Bram's breath hung on his back on the walk out (a
  breath leaves with the walker's own speed now, `Breath.carried`, and the
  storm's wind is off it at first light); the cap over the far end of the
  stairwell was blue-black (the well's own boards); the notes said the
  picture goes as his shoulders reach the boards (his hips).

### Worth knowing

- **Nothing here was seen on a Mac.** The speed work above is counted, not
  timed.
- `godot --headless --import` re-imports every picture on this machine
  (five hours, as the 21 December handover says): don't. A new
  `class_name` goes into `.godot/global_script_class_cache.cfg` by hand
  here; GitHub's builds make their own.
- The playtest bot's quick run (no mischief) stood by Nell until its wait
  ran out: it asked to talk while the world was still busy with Corin's
  button. It waits for the world now (`p1_v7_test._talk_to`).

## Gary's Mac, 21 December (15:29): "Getting game ready when you first load takes a long time then it just closed the app"

The first baked .dmg (the 08:11 build), opened once, on his Mac.

### What his Mac said

- **The crash report** (`~/Library/Logs/DiagnosticReports/The Covenant
  War-2026-12-21-152857.ips`): the app stopped itself (`EXC_BREAKPOINT`, a
  trap) on the main thread, 3 minutes 6 seconds after it was opened, inside
  Godot's own code. The app's program is Godot 4.7.2's export template
  unchanged (the same UUID), so the place could be read off the template:
  `CRASH_BAD_INDEX` in `ShaderRD::version_get_shader`, reached from
  `SceneShaderForwardClustered::ShaderData::get_vertex_input_mask`: an entry
  asked of an empty list of a shader's variants. Its path was under
  `/Volumes`: the game had been opened from inside the disk image, not from
  Applications.
- **The game's log** (`logs/godot.log`), the run's last lines, twice over and
  then the end:

      ERROR: Not enough bytes for uniform in shader container.
      ERROR: Failed to parse shader container from binary.
      ERROR: Condition "shader.is_null()" is true. Returning: false
         at: _load_from_cache (servers/rendering/renderer_rd/shader_rd.cpp:680)
      ERROR: Parameter "shader" is null.      (twice)
      ERROR: FATAL: Index p_index = 19 is out of bounds (size() = 0).

- **The speed log**: Ashford building from 28.4 s, ready at 150.0 s; 611
  shaders still built on the Mac; and two single frames of 18.5 and 19.5
  seconds "for a model loading" with one and five shaders in them: that's
  reading, not shaders.

### Why it closed: a fault in Godot 4.7.2's shader baker, in every Mac's copy of that build

Godot's baker aims at a Mac of the export preset's lowest macOS for Apple
chips, which was the default, 13.0 (Metal's language 3.0). A shader that uses
image atomics needs 3.1, macOS 14. For those the baker doesn't fail: it writes
an empty placeholder, marked invalid, "so the runtime recompiles for the
actual device" (`RenderingShaderContainerMetal::_set_code_from_spirv`). Three
things then go wrong in the app, all Godot's:

1. A placeholder is written with nothing after each uniform
   (`_to_bytes_reflection_binding_uniform_extra_data` returns 0 when invalid),
   but read as if it were there (`_from_bytes_...` always takes its 60 bytes):
   the reading runs off the end. "Not enough bytes for uniform".
2. `ShaderRD::_load_from_cache` then gives the group up, freeing the variants
   of it already read but leaving them on the list; the group is compiled
   on the Mac instead, and each of those, handed its freed entry to fill,
   fails. 'Parameter "shader" is null', once each.
3. `_compile_version_end` finds the group incomplete and empties the shader's
   whole list of variants, but the shader stays marked good, as its other
   group had loaded. The next thing drawn with it asks for an entry of the
   empty list: FATAL, and the app closes.

Every scene shader in the pack had it: the scene shader's "advanced" group
holds two depth passes for SDFGI that use an image atomic, the third and
sixth of the group, and the game turns that group on as soon as a room with
baked light (LightmapGI) is made. So did FSR2's two compute passes and the
volumetric fog. It was certain to close, on any Mac, on a build's first
launch and every one after.

**That day's packs, read by the new check:** the Mac's, 345 baked shader
files, 3,670 shaders, 240 placeholders in 121 files (118 scene shaders' advanced
groups with two each, FSR2's three, the fog's one). The iPhone's, 305 files,
2,619 shaders, none (the phone's renderer has no such passes).

### Why it was slow

Partly the same thing (every advanced group thrown away and made again on the
Mac), and partly where it was opened from. The disk image is packed with LZMA
to get the baked app under GitHub's 2 GB; run from inside it, every picture
and model is unpacked again as it's read.

### What's changed

1. **The bake is aimed at macOS 14**: `application/min_macos_version_arm64=
   "14.00"` in the macOS preset. The baker's target is then Metal 3.1 on an M1
   (Apple7), which those shaders fit (they want 3.1 and Apple6), so they're
   baked whole and no placeholder is written. All four use `r32ui` images
   (`geom_facing_grid`, FSR2's depth and counter, the fog's maps); a 64-bit
   one (`rg32ui`) would want Apple8, an M2, and still be a placeholder: Godot
   has none today. **The Mac app now needs macOS 14 or later on Apple chips**
   (Intel: 11, as before). Every Mac with an Apple chip can run 14.
2. **A bake with a shader the app can't read never goes out**:
   `tools/baked_shaders_check.py` reads every baked shader in a pack as the
   app would (Godot's "GDSC" files and the Metal containers in them, by the
   sizes of 4.7.2's structs; for another Godot's layout, only whether there's
   code inside, and it says so) and names the placeholders and the damaged.
   `tools/build_mac.sh` and `tools/build_ios.sh` run it on what they've
   baked and stop if it finds one: the baked job fails, nothing is put on the
   release, and the unbaked build the Linux job put there stays.
   `tests/baked_shaders_check_test.py` checks it against three real files of
   that day's Mac bake (`tests/baked_shaders`) and packs made on the spot (16
   checks).
3. **A game opened from inside its disk image says so**
   (`NoticeScreen.DISK_IMAGE_PAGE`, `NoticeScreen.disk_image()`): before
   Gary's note, a page, "Put the game in Applications first", with **Close the
   game** and, under it, **Play from here anyway**. It's known by the app
   being under `/Volumes` with an Applications folder beside it, which
   `tools/make_dmg.sh` puts there (a game copied to an outside drive has
   none, and is left alone). The launch's marks say "opened from its disk
   image" too, for the speed log and the Options page. `-- --from-disk-image`
   shows the page on any run; `tests/notice_shot` draws it; `tests/
   controls_test` presses it (10 more checks, 195 in all).
4. `docs/mac.md` says both.

### Worth knowing

- **Unproven until the next baked Mac job** says "the app can read them all"
  in its "Build the Mac app" step, and Gary's Mac opens it. If the check
  stops the job instead, its lines name the shaders: that's the place to
  start.
- **The first push after this takes the bad .dmg off the release** (the
  Linux job deletes the release and makes it again with its unbaked zip);
  the baked .dmg follows in about an hour, if it passes.
- **611 shaders were still built on his Mac with 345 baked.** With the
  advanced groups read whole that number should fall; what's left is the
  next thing to look at in his next speed log.
- **Godot should be told** (nobody has yet): the three faults above are in
  4.7.2 as released, and any game baked for macOS 13 that turns on the
  advanced group will close the same way.

## Gary's files of 20 December (23:30): the Ashford arena, its pieces, four models, Bram, two summon clips, voices

"HERE are some of the files you need" and "and these": everything from the
Still to Make jobs of that afternoon, put in.

### The Ashford arena repainted at 3840 x 2160

`arena_ashford.jpg` is Gary's new painting (his PNG, JPEG quality 92). The
duel's floor and its sky are cut from it again (no tool kept them before;
the scripts are below, worth keeping in mind for the other arenas):
- **The floor**, `assets/art/mats/mat_ashford.jpg`, now 2048 square (was
  1536): the painting unwarped so the circle is round, by the same
  perspective the old floor was cut with (found by matching the old floor to
  the old painting, SIFT then ECC, to 2 grey levels in 255) and the old
  floor's fade to the dark beyond (solved per texel from the old floor and
  the old painting, and laid over the new one). His new painting keeps the
  old layout to under a pixel (its circle where it was), so the old cut fits
  it as it is. Its normal and roughness maps again, `tools/derive_maps.py
  --size 2048`.
- **The sky behind the duel**, `back_ashford.jpg`, now 2880 x 243 (was 1920
  x 162): the top 14.9% of the painting, its bottom rows darkened as the old
  one's were (the ratio measured row by row on the old one).

### Ashford's arena pieces round the Circle

Gary's `lantern_post`, `fence_flowers` and `flower_cart` (Tripo Smart Mesh,
4K with PBR maps), slimmed with `tools/slim_glb.py --keep --size 2048` into
`assets/models/ashford/`. `DuelField3D._arena_pieces` (new, from `setup`)
stands fifteen copies in a ring round the Circle for the arena "ashford"
(`ARENA_PIECES`: where round it, how far out, a turn and a size off each):
the tall posts at the far side and the flanks, at 6.5 m; on the camera's
side only the low fences, at 7.4 to 7.6 m, so nothing comes between the
camera and the player's row. A post is 2.5 m high, a fence 1.75 m long, a
cart 1.5 m (`PIECE_SCALE`). Each post's paper lantern glows (a small bright
bead in it for the bloom) and from the stage's level 1 up lights the ground
round it (`PIECE_LAMP`, warm, 4.2 m; no shadow of its own). Every piece
dissolves (dithered) when the camera comes within 2.6 m of it, gone inside
1 m (`PIECE_FADE`), so the moving camera never sees the inside of one. Another
arena (a Terrain Rite's) takes them away; back to Ashford puts them back.

### The lantern crate, open-topped (4K remake)

`lantern_crate.glb`: Tripo made it lying on its side, open to the front, so
it was stood up (`slim_glb.py --rot x:-90`) and its base set at 0 and
centred (a small script, the positions only). `AshfordP1.crate` uses it at
0.6 (60 cm across, a centimetre narrower than the old one): no lid to cut off,
the lanterns packed in two layers inside its thin walls, the top layer's
tops just over the rim and a lower layer under it on the floor boards
(`PACKED_LAYER`), since the open crate shows its inside. The hands go to its
ends as before: `tests/crate_take_probe` gives the same 8.2 cm from the marks
as the old crate and nothing into the wood. The closed crates round the
village keep `crate.glb`. Stills: `tests/crate_model_peek.tscn` (new: the
crate alone, four ways, no village).

### Bram's shield and sword over the bar

`sword_and_shield.glb` hangs where the drawn shield did, 62 cm high, its back
flat to the west wall, 3.5 cm higher than the old one's middle so its
scabbard's tip clears the paper lantern folded flat on the shelf under it
(`InnRooms._shield_model`). The taproom's light is baked, and `BakedLight`
finds its things by the order the room was built, so the drawn shield's six
shapes are still built and only hidden, and the model is added after
`BakedLight.prepare` has named everything. For the same reason what went
through it is hidden, not moved or taken out (the critic's G3 and G4 of
that night): the dried hops end either side of it, and the top shelf's
pewter plates leant on the wall under it are left out. `InnRooms.shield_shapes` true:
the drawn one, for a before. Stills: `tests/shield_peek.tscn` (new: the
taproom built without the village, the wall, the shield close, Bram behind
the bar, Player A's hip).

### Player A's card case

`card_case.glb` (`slim_glb.py --keep --size 1024`; Gary didn't do its PBR
step, so colour only) on Player A's right hip from the moment Bram hands
him his first cards (`Figure3D.wear_case`, from `Ashford._first_deck` and
for any figure of the player made once the flag `first_deck` is set:
`Figure3D.wears_case`). On a BoneAttachment3D of the Hips bone, 10 cm high,
its top at his belt, on the front of the hip where it curves round, facing
out that way (`CASE_AT`, `CASE_TURN` 55 degrees round from his front). At
his side, where it was put first, his right hand hangs in the idle (its
wrist 3 cm behind the case's back) and swung through it walking;
`tests/shield_peek` prints the hand against the case through the idle, the
walk and talking. Player A only.

### Bram's Smart Mesh body

Gary's `Bram_New_TPose_Animated.glb` (Tripo Smart Mesh, 51,680 triangles,
T-pose with open hands, Tripo's own rig, 4096 maps). He keeps the 27 clips of
the Bram he replaces. Built (21 December, morning) with
`python3 tools/glb_arms_down.py Bram_New_TPose_Animated.glb bram_down.glb` then
`tools/rig_person.sh bram bram_down.glb --name Bram --height 1.84 --maps
"--eye=-0.035,1.725 --eye=0.025,1.7245"` (his eyes found off a still of his
face; the old Bram in place as the donor of the clips).
- **`tools/glb_arms_down.py`** (new): his T-pose brought to rest with his arms
  down, as the game's other people rest (Player A, the old Bram): the upper
  arms turned down to 16 degrees out, the forearms bent 12 forward, and the arm
  turned about its length until his palms face his thighs (in the T-pose they
  faced forward: 101 degrees, 61 of it at the shoulder and 41 in the forearm);
  the mesh skinned into that pose with its own weights, and the rig's rest
  and bind made the pose. Why: built from the T-pose itself, his clips played
  right (with `--roll-fit`, below), but wherever the game moves his hands
  itself (`Figure3D.reach`: a hand on the player's shoulder, the rag on the
  bar, the case held out) it works from the rest, and from arms straight out
  his hands came palm up and his arms twisted past what an arm does:
  `tests/body_check.gd` found nine twisted shoulders, elbows and wrists of
  his over the Prologue's day (the shoulder to 161 degrees, the most his own
  clips go 110), the old Bram none. Rested arms-down, the same reaches put
  his hands as the old Bram's (`tests/_tmp`'s stills, not kept). His
  pictures are the ones made from the T-pose on 20 December: the UVs are the
  same, and `clean_under_arms.py`, which paints out the body's colour Tripo
  leaves under arms made hanging, found "stains" on these that are his own
  paint (he was painted with his arms out).
- **`--roll-fit`** (`tools/rig_character.py`; `rig_person.sh --rig` passes
  it): the forearms and hands of a borrowed clip fitted by their whole frame,
  the bone's way and the line across the knuckles. It was what made his
  clips right from the T-pose; rested arms-down he doesn't need it (his
  hands lie as the donor's did), and it's left for a model that does. Off by
  default.
- `Figure3D`: `MOUTHS` (his lips 2.1 cm over the Head bone, 14.3 ahead: the
  Tripo rig's Head is at the base of the skull; checked open and shut with
  `tests/face_sheet.tscn`), `OPEN_FLAT` (his old thumb fix taken off: these
  hands are flat as made), `OWN_GAIT` (1.70 and 4.34 m/s), and
  `scripts/world/body_clear.gd` made again (`tools/body_clear.gd`: only his
  map changed).
- His name mark (`NameSign`, `BRAM_MARK_ALONG`) and every scene's own settings
  for him are as they were; the playtest's stills are where to look.

### Brookfin's and Cinderpup's summon clips, and their themes

Gary's two clips (Veo, 9 s, 1280 x 720, their own sound) are the full
clips; the 3-second cuts are the landing and the strike (Brookfin 3.95 to
7.05 s, Cinderpup 5.2 to 8.5 s). His two summon themes are laid under each
clip, quiet, 8 LU under the clip's own sound, then the whole at -16 LUFS:
Brookfin's from 68.5 s of its theme, so the theme's big hit lands with
Brookfin hitting the stones (4.3 s), Cinderpup's from 3.6 s, its first hit
on the eruption (2.4 s). The themes themselves are kept in
`assets/audio/source/` (`summon_brookfin_theme.mp3`,
`summon_cinderpup_theme.mp3`). The masters, `brookfin_full.mp4`,
`brookfin_short.mp4`, `cinderpup_full.mp4`, `cinderpup_short.mp4`, go on the
**films** release (the apps play them through the phone's own player);
the Theora copies are in `assets/movies/summons/`. `SummonVideo` needed
nothing: a card with a clip plays it.

### His voices

Twenty recordings in (`tools/vo_master.py --lines`, each named by its line's
id; his files kept in `assets/audio/source/vo/`), every one heard by machine
(faster-whisper) against its line first: 16-03 to 16-07, 17-14, 17-30 to
17-33 and Taproom-1 to 6 (Bram), 16-01, 17-13, 17-29 and the old Attic-2
(the hero). Not used: 17-01 (replaced by 17-30 and 17-31), 16-02 (replaced
by 17-13) and his 0017, the old Attic-1 wording ("Why do I hide this
mark?..."), replaced by 17-29.

## Gary's answers of 21 December (06:38): "1-7 yes 8 is fine 9 ill check 10 add to todolist 11 yes", the .dmg, "push all"

The critic's eleven (`docs/critic/reviews/2026-12-21.md`; what was decided:
`docs/critic/decisions.md`).
- **The Mac download** as a disk image: under "Both app downloads were at
  GitHub's 2 GB limit", below.
- **2. The case is what Bram hands over** (`Ashford.CARD_CASE_GIVEN`,
  `_case_box`, `_clip_case`): Gary's card case at the size it's worn (10 cm)
  stands on Bram's palm, its clasp to the player, in place of his oak box; the
  player takes it on the middle of his palm (`CASE_HELD_BOTTOM`,
  `CASE_HELD_AHEAD`: the box's set-back put it over his wrist), the reveal
  shows the deck (its flap is one piece with it as made, so it isn't opened),
  and in the two-shot after it his right hand takes it down to the front of
  his right hip, turning it to face out (0.7 s), the latch is heard and the
  worn one (`Figure3D.wear_case`) is there from then on. `p1_v7_test` now
  checks the latch and the case on his hip.
- **3. The posts on their painted twins** (`DuelField3D.ARENA_PIECES`): six
  lantern posts on the feet of the six painted on the floor's far side and
  flanks, measured off `mat_ashford.jpg` (5.5 to 5.75 m out, about ±15-20, ±47
  and ±78 degrees); they were five, at 6.5 to 6.7 m, 0, ±42 and ±90. The
  fences and carts stay on the painted fence line; nothing on the camera's side.
- **4. Ground under the pieces past the painting's edge** (`PIECE_GROUND`,
  `ground_ashford_patch.png`, made from the painting's own lawn, darkened to
  the night at the Circle's edge, round and ragged): a patch under each of the
  six fences and carts on the camera's side and the low flanks, where the
  painting has gone dark (measured: the floor's brightness at each foot), lit
  as the floor is.
- **1. Bram's new body where his hands meet things**: rested arms-down (under
  "Bram's Smart Mesh body", below). The body check (`tests/body_check.gd`,
  headless) over the Prologue's day went from nine twists of his arms to one
  (his right wrist, a quarter of a second while he talks in the taproom); over
  That Day's apron (`tests/things_shot.gd apron body`, new option) his left
  fingers went 3 cm into the old coat on the next peg while he unbuckled: his
  palms turn in to the buckle now (`AshfordNight._unbuckle`, `UNBUCKLE_IN`),
  and they don't. The case while the hero sits (Nell's bench, the race wall):
  nothing found. Drawn stills of these need a machine that can draw the
  village (the playtest's `stills_*` parts).
- **Tam's bread stall's posts solid** (`AshfordVillage.STALL_POSTS`): found
  by the same check, the stall solid only to its counter's depth left its four
  posts outside, and a child stood with her arm in one for twenty seconds,
  Corin's mother walked through one. Left: Tam's own hand 3 cm into a post
  for a second as he says "She said that?", and the player's forearm brushing
  one as he steps out.
- **7. 17-13** reworded ("All my life, and it's never done that.",
  `AshfordP1.MARK_BURNED`): its line id changed (a156fa6d), and until Gary
  re-takes it his take plays with "once" cut out of it (cut at the quiet
  before and the stop after, checked by transcribing it back).
- **11.** In the return's script (`docs/script/v8_return_to_ashford.md`, AR3).
- **5, 6, 7, 10** on the Still to Make list; **8** settled (fine as it is);
  **9** Gary checks on his Mac.

### The playtest and the critic (21 December)

The bot played every part but the drawn stills (this machine draws the
village far too slowly): 25 parts, all passed, the win rates in their bands.
The critic's review, `docs/critic/reviews/2026-12-21.md`, judged the stills
of what changed (`tests/crate_model_peek`, `tests/shield_peek`,
`tests/duel_look_shot ... arenas=ashford`, `tests/face_sheet ... open bram`).
Its glitches, fixed:
- **G1, G2** (the crate's lanterns went into each other and read as black
  tins): two layers of four, two by two, at `CRATE_PACKED` 0.45 (18 cm
  across), side by side inside its walls; `paper_lantern`'s dark cap scaled
  with the lantern (`size / 0.62`), so paper shows round it as on the
  bunting's.
- **G3, G4** (the dried hops and two pewter plates through the shield):
  hidden where they'd go through it (`SHIELD_HALF_WIDE`, `SHIELD_CLEAR`), the
  baked light's things left in place.
- **G5** (the arena's lanterns dark): `lantern_post_glow.png`, a mask of the
  post's red paper lantern made from its atlas, as the cottages' windows
  have, its emission (`PIECE_GLOW` 3, over the bloom's threshold); the bead
  that was hidden inside the paper is gone.
- **G6** (Bram's open mouth a pale bar): `MOUTH_LOOK` (new, for
  `jaw.gdshaderinc`'s `mouth_k` and its new `teeth_k`): his mouth's inside
  darker, the teeth a thin line; his reach 0.022. A thin fleck stays at one
  corner wide open: his moustache's paint, not the jaw (tried narrower and
  moved over).
- **G7** ("invalid UID" for the new models' pictures): their .import files
  and the models agree; the warning is this machine's borrowed import cache,
  which doesn't know the new ids. GitHub's builds import them.
- **G8**: the stale "copper plates" (a paper lantern folded flat) in the
  README and at `SHIELD_LIFT`.
Its eleven suggestions wait for Gary.

### Both app downloads were at GitHub's 2 GB limit

The **Mac app's baked build** (shaders baked in, 345 of them) came to 2.27
GB, over GitHub's 2 GB limit for a release file; `gh release upload
--clobber` took the Linux build off the release first and was then refused,
so since 16:09 on 20 December the mac release has had nothing on it. The
**iPhone** Xcode project was 2.139 GB, 9 MB under. So:
- `tools/release_swap.sh` (new): both workflows' baked step puts the new file
  up under its own name first and only then takes the old one off; a file
  over the limit isn't tried, and the one there stays. The Linux build's
  publish step won't take the release down for a file it can't put up.
- `tools/skip_theora.py` (new, from `build_mac.sh` and `build_ios.sh`): the
  Theora copies of the films an app carries whole (the opening, the three
  midnight films and the summon clips: about 120 MB) stay out of its pack;
  they were never played there. Only when the native player and that
  film's master were fetched.
- **The Mac app as a disk image** (21 December, Gary's "how do i get the
  baked version" and his yes to a .dmg): the baked build goes on the release
  as `CovenantWar-Mac.dmg` (`tools/make_dmg.sh`, new, on the Mac: the app
  unzipped with `ditto`, an Applications link beside it, `hdiutil create
  -format ULMO`, LZMA), in place of the Linux build's unbaked zip, which comes
  off once it's up; if the image can't be made or put up, the zip is tried as
  before, and the Linux one stays. `docs/mac.md` says how to open it.
  Measured: the unbaked zip (Linux) was 2.004 GB on 20 December and 1.929 GB
  now (the Theora copies out); the build on a Mac adds about 0.27 GB (the
  345 baked shaders and the Mac's zip), so a baked zip would still be about
  2.2 GB, over the limit: hence the image.
- The macOS preset's `texture_format/etc2_astc` is off (on as well as
  `s3tc_bptc` until now): every Mac reads the BPTC/S3TC pictures, which the
  `.import` files list first. It made the pack no smaller (the export had
  only put one set in), but says what the Mac uses. `build_mac.sh` prints
  how many of each the pack holds (`tools/pack_formats.py`, new) and warns if
  a BPTC/S3TC picture is missing: on 21 December, 133 BPTC (1,056 MB) and 124
  S3TC (302 MB), none missing.

## Gary's "Yes to all 1-4" / "1-5 I mean" (18 December, 23:27): the afternoon check's five

The critic's afternoon suggestions (`docs/critic/reviews/2026-12-18-afternoon.md`).

- **1. The hero hands Bram his coat**: while Bram starts to unbuckle his apron
  at the peg, one press, "Take down his coat." with the device's own words
  after it (`take_coat` in `world_coach.gd`); the hero walks to the next peg,
  takes the coat down and holds it open for him by its shoulders, its inside to
  him; over the hero's shoulder, Bram turns to it, his hands still at the
  buckle. Behind the cut to the apron (the two of them out of that close-up
  now: their backs filled it), it's on Bram (`AshfordNight._coat_handed`, `_hold_out`,
  `_coat_back`, `COAT_STAND`). No line. Until Gary's coat model is in, the
  held coat is the box-built one: it reads as a dark garment held up, not
  clearly a coat. A new drawn part, `stills_coat_hand`, draws the handover's
  shots.
- **2. His hand on the strap**: built this afternoon (about 1.5 s).
- **3, 4. The return draft**: his apron still on its peg in the burnt cellar,
  burnt to the bib, behind him as he comes up; Hob looks back at his own door,
  the House's grey now, not the rose cottage's.
- **5. The coat seen before it's taken down**: That Day opens on the old coat on
  its peg by the cask, unworn, for two seconds before the marks
  (`AshfordNight.that_day_shots`, `COAT_SEEN_CAM`); the stairs shot it set was
  replaced in the same frame, never seen. A new drawn part draws That Day's
  opening shots: `stills_barrel` (`things_shot ... barrel`).

Its three suggestions, Gary's "Yes 1-3 push" (19 December, 09:18):

- **1.** That Day's opening coat held 3 s, 2.2 of them at full light, with a
  slow push-in (`COAT_SEEN_PUSH`; it was 1 s at full light).
- **2.** The apron alone on its peg held about 1.5 s (it was 0.8 s).
- **3.** Bram turns to the coat over 0.8 s, his eyes on the coat first and then
  up to the hero, the shot held 2.2 s (`Figure3D.turn_slow`, `eyes_on`; the
  turn was 0.3 s, the shot 1.6 s).

The critic's morning check on them (the same review, "Check, 19 December,
morning"): 2 and 3 land; its glitches fixed:

- **G8** Bram's white shirt sat in the opening shot's corner: the shot is
  square on to the coat now and 12 cm away from him (`COAT_SEEN_CAM`).
- **G9** The push took both pegs off the top: it aims 10 cm higher
  (`COAT_SEEN_LOOK`) and goes about 15 cm, not 33 (`COAT_SEEN_PUSH`).
- **G10** The stills drew only the push's first frame: the barrel stills play
  it now (`AshfordNight.coat_seen`).
- **G11** "Bram lets go of the peg" in the README and a code note: his hands
  stay at the buckle.
- **G12** A false "cutting short a camera move" flag in every run: the push is
  2.9 s in the 3 s shot (`COAT_SEEN_SECS`).

Checked: lantern_night and thornwood (`h67`, passed), lantern_night again
after the fixes (`h69`, passed; the flag gone), the drawn stills_apron (`h66`)
and stills_barrel (`h70`: the coat with the empty peg beside it, nobody in
the frame, both pegs in at the push's end).

The critic's check on it (`docs/critic/reviews/2026-12-19-night-check.md`),
its glitches fixed:

- **G1** The press was the computer's words on every device: now `take_coat`
  in the coach, like the loaf and the card.
- **G2** Bram "hung" his apron and kept it on, his arm up at an empty peg
  through the press: now both hands go to its buckle and stay there as he
  turns to the coat (`_unbuckle`, `UNBUCKLE`); the apron is on its peg after
  the cut.
- **G3** The held coat sat at his chest over his apron, in its colour: raised
  15 cm toward his shoulders (25 put the hero's hands at his eyes), a hand's width to the hero's left, and the box coat
  darkened toward the coat he wears (on the peg in That Day's opening too).
- **G4** The coat's shoulders still shone and stood up in lumps where the snow
  was: `tools/coat_dry.py` now dries its roughness and normal maps too
  (`bram_coat_mr_dry.png`, `bram_coat_normal_dry.png`, put on by
  `Figure3D._dry_coat`). Where the snow was: roughness 170 → 222 (the wool
  round it about 229), normal tilt 21.6 → 3.5 (the wool about 3).
- **G5** "Dust on its shoulders" cut from the master script and the coat
  model's prompt: it would read as the snow again.
- **G6** The stills now stage That Day's opening as played (Bram kneeling at
  the marks, the hero by the steps) and the handover's close-up and side shot
  (the apron on its peg; Bram in the coat).
- **G7** This "Checked" line.

Checked: the bot's lantern_night and thornwood (`h61`, `h63`, both passed; the
press shows as "Take down his coat. (Click it, or press E.)" on a computer),
the drawn stills_apron (`h60`), stills_coat_hand and stills_barrel (`h62`),
the controls test (179 passed, 0 failed) and the puzzles test (passed); after
the coat's last move, lantern_night again (`h65`) and stills_coat_hand (`h64`).

## Gary's "1-4 yes and well build model of the coat and yes to all the eveing review suggestions" (18 December, 13:34)

The build check's four (`docs/critic/reviews/2026-12-18-build-check.md`) and the
evening review's eight still waiting (1, 2, 5, 7, 9, 10, 12, 13). "We'll build
model of the coat": Gary makes the hung coat in Tripo (its prompt is on the
Still to Make list); the apron is done in code.

- **Bram seen in the coat** (build check 1): after the apron goes on its peg,
  one look at him in the old coat as he does it up, a low warm lamp on him,
  over the hero's shoulder; about two seconds, no line
  (`AshfordNight._apron_off`, `_coat_done_up`).
- **His own apron on the peg** (2): its leather is cut from his own atlas
  (`assets/models/ashford/bram_apron_leather.png`, the pocket with it) on the
  bib and the three folds of the skirt, with his belt and a brass buckle; the
  shot is from the side, wider, his hand on its strap and leaving it (he's in
  the coat by then: in the apron he'd have worn two). The coat on its peg is
  Gary's model when `assets/models/ashford/bram_coat_hung.glb` is in
  (`_coat_model`: hung by its collar, 1.15 m), the one built in code till then.
- **The reel in the serving shot** (3): the serving look swings towards the
  dancing, so it shows over the counter beside whoever's come; the child comes
  to the counter's open end (`AshfordDay._kid_spot`), and he turns to her, Tam
  and Nell dancing behind her.
- **The README's clock** (4): said in the morning's section (a clock loss is now
  judged by the loser's last blow).
- **The name cut fresh** (evening 1): the bar under the last "CORIN", his letters
  coming up as it fills (`AshfordP1.name_slot`, `name_line_held`), pale and lit
  (`NAMES_FRESH`), pale for the rest of the Prologue; he stands and steps back
  after his thought, so his shadow's off the board.
- **A breath after "Lucky inn."** (2): a pause before Hendry gives his name.
- **Tam takes Nell's hand** (5): in the dance, his right and her free left meet
  between them for the clap's press, and let go after (`_hands_held`).
- **Tam's clock line** (7): won on the clock, "Slow gets there, Sprout. Ask my
  wheel." (18-01); won by blows, the Hound's line. The duel screen records how
  the game ended (`duel_end_clock`: the loser's last blow was the empty decks').
- **Ellen** (9): at the rose cottage's door behind Hendry in the return draft,
  and his "It's still her house. The House owns it, that's all."
- **On his knees** (10): 1.5 s held after "You were smaller then." (was 0.6).
- **The master script** (12): the shelter's blanket, the hero's one question,
  "Not that one... They'll not hide that." / "Ordinary cards.", That Day's
  basket, and today's stall, name and coat, in the scene bodies.
- **Directions** (2, 13): 17-46 "[catching himself, remembering his manners]",
  17-79 "[brisk and proud, swallowing a catch]". Tam's new line went in at sheet
  number 0091, so every sheet number after it moved up one: record and save by
  the label (18-01, 17-46...) and the file name, not the sheet number.

**The critic's check of it** (`docs/critic/reviews/2026-12-18-afternoon.md`):
- **G2** Both up off their knees before Bram walks to the peg (he walked there
  on them), and the change happens behind a moment's close-up on the apron (the
  coat's figure came on with its arms out for a frame in the wide shot).
- **G3** The collar gesture never reached his collar: he does the coat up
  instead, both hands at his chest and down it (`_coat_done_up`).
- **G4** The coat shot is a little lower, and the cellar's hanging lantern is
  turned low as it starts (it stays low for the evening): it was a blown-out
  box at the top of the picture.
- **G5** The child's shot is over his other shoulder, and Tam and Nell dance at
  the reel's near edge while he holds the stall, behind her
  (`_stall_dance_spots`): the awning's post and the reel's dancers hid them.
- **G6** The side shot on the apron is higher and wider (it cut his face), and
  his hand stays on its strap 1.5 s before it leaves (its suggestion 2).
- **G7** The hung apron darker, nearer the one he wore.
- **G8** Along the bank the camera's turned further out over the water. In the
  stills the river is still only a pale strip at the top right of the picture,
  so this one is only half mended: worth another look.
- **G9** The apron stills are staged on their knees, as the basket leaves them,
  and the bot draws That Day itself too.
- **G10** Two missing quote marks in the master script.
- **G11** `ladder_test` checks Tam's two lose lines and their flag.
- **G12** This "Checked" line, and the note on sheet numbers above.
- **G1**, the snow painted into the coat's texture (Gary, 16:38, "make the coat
  without the snow"): from That Day on Bram wears a dry copy of it,
  `assets/models/characters/bram_coat_atlas_dry.png` (`Figure3D._dry_coat`,
  the meta `dry_coat` set by `Figure3D.make`). The flecks are filled from the
  fabric round them only on the coat's own patches, found from the model
  (which part of him each patch sits on, `tools/coat_dry.py` and
  `tools/coat_dry_dump.gd`), so his white hair and beard are untouched. The
  White Sky keeps the snow. Drawn side by side, front and back, and in the
  cellar: no snow on the shoulders, the hair and beard as they were. Until the
  editor has imported the picture, the game reads it straight from the file,
  a second or so behind the black the first time.

Checked: the bot's full play-through, 14 parts, all passed with 0 errors (Tam
81%, Nell, Hob and Corin's rematch 82%, all in their bands); `puzzles_test`,
`ladder_test` (with the clock line) and `controls_test` (179 checks) pass;
drawn stills of the names cut fresh, the stall (the reel, the child, Tam and
Nell's hands meeting for the clap, Maudie's takeover), the apron and coat, That
Day, and the road.

## Gary's "Critics top changes - yes to all of them" (18 December, 09:47): the evening review's five

The critic's evening review (`docs/critic/reviews/2026-12-17-evening.md`) top
five, and his answers: "1 hound 2 b 3 yes 4 yes". (Its other eight wait.)

- **6. Tam's game is won by his Hound** ("1 hound"). It was lost to the clock
  and Tam's 100-Life start: of the player's losses two in three came with both
  decks empty, and the Hound held on in one game in fifteen. The count showed
  why: the player's Totems go for Tam's Life through his empty slot and leave
  her be, so calling her sooner or lowering his Life alone did nothing. Now she
  has 50 Health in his game (a duel spec's `hp_mods`, `DuelGame.hp_mods`), the
  player 40 Life to Tam's 55 (`my_life`), and Tam plays a little better (0.45):
  over the bot's 1,500 games (`rate_tam`, the full run) she holds on in 53%,
  the player wins 81% in about nine turns, and 167 of his 281 losses come to
  blows. The DUEL! banner says "Tam starts on 55 Life to your 40."
  `friendly_sim` now counts how the wins come too. A game "lost to the clock"
  is now judged by the loser's last blow (`DuelGame.last_life_source`: the
  empty deck's draw, not a Totem), not by both decks being empty as before, so
  the evening's figures for Nell and the others aren't counted the same way.
- **8. Bram's old coat** ("4 yes": it's the coat he came down off the Shards
  in). At That Day's end in the cellar he hangs his apron on a peg by the cask
  and takes the coat off the one beside it; no line, the camera holds on the
  apron (`AshfordNight._apron_off`, `_coat_pegs`). From then on he's
  `bram_coat` everywhere (`Figure3D.make`, `bram_in_coat()`; his mark on his
  hand as before; `World.swap_npc_look`). The stills showed a plain red slab
  on the wall: the apron now has a bib, a wider skirt hanging in three folds,
  a pocket, its ties loose and a darker hem, in worn leather
  (`leather.gdshader`), and the close shot is from a metre and a half.
- **11. The Thornwood road**: the walk now starts where the camp's path meets
  the river and goes along the bank to the thorn road's foot, then up it to
  the hound's prints: about fifty metres, half a minute at a walk, Bram six or
  seven ahead (`Thornwood.ROAD_WAY`, a painted bank path in
  `ThornwoodSet.build_paths`). The player walks it at a walk, not his jog
  (`World.pace`), and on the ground (G2). The stills showed the camera south of
  him eight metres up in the oaks, the picture mostly leaves: along the bank
  and up the thorn road it now stands on the river side and looks south (the
  two of them on the bank path, the wood behind; up the thorn
  road it comes down behind them under the boughs, about where the oath's
  shot is: `Thornwood.CAMERA_REACH`, whose entries can now carry an `offset`,
  `World._cam_off`), and the oaks are kept off the bank
  between the path and the water (`ThornwoodSet.bank_z`) and out of the thorn
  road itself below the prints. A tap on the prints (or on the road ahead)
  walked the player straight to them through the wood; now it goes the way
  Bram goes, by the bank and the road's foot (`World.move_guide`,
  `Thornwood.way_step`). A walk that ends a
  film without gliding the camera home (`AshfordP1.use`) now cuts straight to
  behind the player instead of swinging round to him (`World._was_cine`).
- **3. Mr Hendry stayed for the lighting** ("2 b"): text only. The return
  draft's line is "Unsworn. (beat) I was gone before the bell. I want you to
  know that. (beat) I've had no instructions about you." "3 yes": Ellen still
  lives behind the grey door (noted in `docs/script/v8_return_to_ashford.md`).
- **4. Tam's stall served from its own counter.** The bread stall is turned to
  face the green (yaw -20, it was 160: its panelled front had its back to the
  green), Tam stands behind its counter, and the festival loaf and the small
  loaves sit on the counter's bare half in front of him, not on a round table
  in front of the stall (`AshfordDay.loaf_table`, `COUNTER_AT`). Holding the
  stall, the hero stands behind the counter, whoever comes stands across it on
  the green's side, and the serving shot is over his shoulder with the reel
  beyond (`_serve_cams`). A stall's solid is its counter's depth, not its
  awning's, so someone can stand behind it; and a player who taps someone
  across a counter talks to them from as near as he gets
  (`World._physics_process`).

**The critic's build check** (`docs/critic/reviews/2026-12-18-build-check.md`):
its thirteen glitches, fixed.
- **G1, G2** At the stall, whoever came stood behind the stall model's own
  basket of loaves in the middle of the counter, so they seemed to be holding
  it, and the child was lost behind it. They stand 0.6 m along the counter now,
  in the gap by the apples (`AshfordDay.STALL_SPOT`), the serving shot is higher
  and further back, and the child's line has its own camera, higher over his
  shoulder looking down to her (`_serve_cams`, `_serve_look(child)`).
- **G3** Maudie's two lines when she takes the stall are shot from the green's
  side, both of them behind the counter face on.
- **G4, G5** The apron shot starts further back and higher (it opened on the two
  of them cut at the neck), and Bram faces the peg as he hangs it.
- **G6** The coat on its peg has a coat's shape (collar, shoulders, open fronts,
  sleeves, a hem not quite level) in `bram_coat`'s brown wool.
- **G7** Along the bank the camera is behind him, under three metres up and a
  little out over the water, looking along the bank: the river down the right
  of the picture, Bram ahead on the path.
- **G8** Below the prints the thorn trees stand a pace further back from the
  road, and none hang into it where the walking camera goes. Trees taken out
  for the walk are dropped after they're drawn, so every other tree in the
  wood stands where it always did.
- **G9** The master script's stall scene has the counter, and That Day has the
  apron and the coat.
- **G10, G11, G12** Comments: Mr Hendry stays for the lighting; `world.gd`'s
  `_follows_ground` has its comment back; Tam's figures are the full run's.
- **G13** Dask and his hound are made behind the Morning's black, out of sight
  down the road (`Thornwood._dask_made`, `_dask_out`), and the hunters' ways
  round are worked out behind the black before the tunnel, not under Krell's
  "The debt is settled."

Checked: the bot's full play-through, 14 parts in 14 minutes, all passed with
0 errors; Tam's game in its band, the player winning 81% (`rate_tam`), and
Nell, Hob and Corin's rematch at 82% and in their bands; `friendly_sim` on Tam's
game over 1,500 games (above); `puzzles_test`, `trial_puzzle_test` and
`ladder_test` pass (the ladder's Tam check brought up to 55 and 40 and the
Hound's 50 Health). Drawn stills of the stall held and served, the apron onto
its peg, and the road walk along the bank and up the thorn road.

## Gary's "yes to all 5 points - 1 yes 2 yes" (17 December, 15:27): the build check and the afternoon's twenty

The critic's check of the build (`docs/critic/reviews/2026-12-17-prologue-build.md`)
6 and 8 to 16, and, by his "1 yes", the afternoon review's twenty that were
still waiting (`reviews/2026-12-17-afternoon.md` 1 to 8, 10 to 14, 16, the rest
of 17, 19, 20). "2 yes": Maudie doesn't know why Corin is going, as built.

**The build check's**: Mr Hendry names himself (6); That Day's two questions
are both askable, the basket after (8); "Market day. Says midnight." (9); the
second riddle's banner names the Ward (10); Ned's verse on two lines (11);
"Ordinary cards." (12); Hendry's chair at the rose cottage, where "that door"
is overheard (13); the return draft's Hendry line (14); one place for Hendry
everywhere, and the shelter's biscuit (15). 16 (the freezes on Gary's Mac) is
on the Still to Make doc; "Inside!" is mended below.

**The afternoon review's**:

- **1 to 8, 10, 19** (the duels' and the evening's words): Showboat "A short
  game, for the green: ten Life each."; Lantern rules "Forty Life each: the
  proper game."; a learned skill asked in one box; Second Wind "half or less";
  Tilly's deck question after her answer, and her "I'm still coming to visit
  it. Every day." if he asked whether she was sure; the evening objective
  shortened; the stall's small loaves; the Favour for the Unsworn and the
  Continuous Rite's memory end with their taps in brackets.
- **11** Burned without "Dawn" (`DuelScreen.STATUS_SAID`): "Your Hearth
  Salamander's Burned: it loses twenty as each of your next two turns starts."
  Dawn's own memory now waits for a card that needs the word, as Rekindle's does.
- **12** `friendly_sim` also prints how often the rival's skill fired and how
  the player's losses came. Tam's game, 600 games: the Hound held on in 7% of
  games; of 104 losses, 9 to blows and 95 with both decks out (the friendly
  clock). His Life (100 to 70) is what decides the long games, not his blows.
- **13** The stall under "Inside! Everyone inside!" (1.3 s on the bot's
  machine) was the fourteen runs for the doors each finding its way round
  the green as it set off (`Cine.route`, Dijkstra over up to 260 points, up
  to 0.4 s a runner). Now the ways are worked out over the still shot of their
  faces under the Lantern, one runner a frame (`Ashford._plan_the_run`,
  `Cine.plan`; nobody moves between there and the run), and `Cine.route`
  takes the nearest-to-the-end point first (A*, the same shortest way): the
  worst frame there is 64 ms, and "If anyone interferes" went from 1.2 s to
  0.36 s.
- **14** A voiced line whose take is shorter than its reading time (at least a
  second) stays up the rest of it without holding the scene
  (`CineOverlay._linger`, `say_over`'s `min_up`); the next line (before its
  voice starts) or a choice waits for it, and the dialogue box takes it down.
  A film's line, kept to its picture, stays up the same way when there's room
  and takes a lingering line's place at once when there isn't. Nell's "Tam!"
  first. The glitch watch's "too quick to read" is by the game's clock and
  the line's reading time now (it was 20 frames, whatever the line): the
  midnight film has none.
- **16** The banners say who starts with more: Bram's Old Hand, Wren's Light
  Fingers, Fen's Patter and Pip's Scrapper (the words given); the friendly
  games' DUEL! banner has a line of its own, "Tam starts on 100 Life to your
  70." / "Nell starts on 75 to your 70." / "Hob starts on 45 to your 70.", and
  waits to be read (spec "start_line").
- **17** The master script's attic, taproom, Lantern Pole, mill and green are
  the game's (`docs/script/v7_prologue.md`); Hob's two afternoon lines are kept,
  as the game still says them.
- **20** The playtest bot draws the things stills into its run
  (`stills_names`, `stills_stall`, `stills_wall`, `stills_look_back`: a virtual
  screen, `runs/stills_*/`).

**Voices**: 17-46 and 17-74 reworded (no recording yet), 17-78 and 17-79 added
(Tilly, Maudie), in `docs/script/vo_new_2026-12-17.md` (every "Sheet no."
brought up to the regenerated sheet) and on the Still to Make doc. The sheet is
714 lines.

**Found on the way**: the green's place name read "The Last Night of the Age"
in daylight (a game saved on the green in the afternoon; the stills). It's
"The Last Day of the Age" until sundown now (`Ashford.subtitle()`), as the
attic's caption has been since 28 November.

**The critic's check of it** (`docs/critic/reviews/2026-12-17-evening.md`): 13
suggestions and 4 questions wait on Gary. Its glitches, mended the same
evening:

- **G1** `EVENING_CORIN` and `SUN_GOING` don't describe the pole any more.
- **G2** The Thornwood has no ground collider, and the player walking the thorn
  road himself kept the height he started at (0.85 m into the rise by the
  prints). A set with `FOLLOW_GROUND` keeps the player's feet on its
  `height()` as he walks (`World._physics_process`); the Thornwood says so.
- **G3** The picture's stops: Corin's farewell on the hill (0.45 s) was the
  hooded figure being built as it appeared; it's built behind the black at the
  look back's start and shown at its moment (`AshfordNight._collector_make`).
  "If anyone interferes" (0.33 s): the six hunters' ways are planned a frame
  apiece over Morrowen's words on Tam (`_plan_restraint`). Maudie's door
  (0.15 s) was the mill being built as the bot turned down the lane: it's
  built behind the Lantern Duel's black now (`Ashford.behind_duel`, called by
  `World._duel`), or with the village for a game picked up later.
- **G4** Mr Hendry's timing in the README, the master script, the voice list
  and the Still to Make doc: he passes once the lanterns are hauled up.
- **G5** The dark block on the names board's top edge was the hauling end's
  cleat, a 22 cm bar through the board; it's an iron horn cleat on the stake's
  west face now, clear above the board (`AshfordP1.CLEAT`).
- **G6** The drawn stills: the wall is staged as the game has it (down the lane
  to the race, `AshfordDay.to_mill`); the look back and the Thornwood shelter
  are drawn by `film_test` from the game's own state (`stills_look_back`,
  `stills_shelter`), and the lighting has a set too (`stills_light`). Every
  line and choice stays up until a still has it.

  Checked after them (`h23`, `h24`): the day, the Lantern Duel, the evening's
  order, Lantern Night, the Thornwood and Dask's duel all pass with no script
  errors; nobody stands off the ground; the farewell and "If anyone
  interferes" have no stop in the picture (the hunters' planning shows as two
  frames of 0.08 and 0.11 s over Morrowen's drift); the mill is built behind
  the Lantern Duel's black. The wall, the names and the lighting stills are
  drawn as the game has them.

**Checked**: the bot from the opening to the ridge, Dask's duel and the story
duels (`/tmp/playtest/h22`): all ten parts passed, no script errors; the
midnight and Thornwood films have no "too quick to read" lines. The win rates
(`h20`): Tam 83%, Nell 82%, Hob 82%, the rematch 82%. The four drawn stills
parts (`h21`) passed. `puzzles_test` and `ladder_test` pass.

## Gary's "Add all the critics suggestions" (17 December, 13:15): the whole Prologue's review built

All 34 of `docs/critic/reviews/2026-12-17-prologue.md` (25 and 32 were fixed
as glitches before). Gary's "add all" took the critic's two questions as yes:
Ned's verse may exist, and Mr Hendry is over the pass by dark. Maudie (11)
doesn't know why Corin is going, which keeps "She thinks I want to go." true;
the afternoon review's question 1 is still Gary's.

**Things added** (the words in `ashford.gd`'s block "the critic's Prologue
review, 17 December", where the voice sheet finds them):

- **1 Tam's wheel** (`AshfordDay.tam_wheel*`): "Can I help with it?" follows
  the wheel question; his River Hound (Gary's model) into the race, the wheel
  sticks, (Call Brookfin into the race.), and the midnight meter (`CartHeave`
  now takes its words: PUSH / LET GO). The wheel runs faster for the rest of
  the day (`MillTurn.k`, `MillSet.WHEEL_HELPED`); she sits on his boot; Tam's
  game's Hound line becomes "There she is. She knows you now."
- **2 The basket** (`AshfordNight._basket`, That Day, after the question): a
  knock, a loaf and Hob's Burrowmole (to the collection, `hob_basket`).
- **3 Overheard Ashford** (`AshfordDay.overhearing`, `Ashford.OVERHEARD`): eleven
  exchanges in the passing box, each once, 20 s apart, by whoever stands
  nearest (the children, the dancers, Maudie, Hob). Text only.
- **4 The cot blanket** (`ThornwoodShelter._cot_blanket`), at the shelves' foot.
- **5 Tam's copper** (`AshfordDay._stall_copper`, `AshfordNight._copper_found`):
  pocketed at the stall, found That Day; the Ledger's Tam ends "You still owe
  him a copper."
- **6 Ned's verse** (his evening hub) and Bram's fifth question at his stool
  (`Ashford._bram_hub`).
- **7 Mr Hendry** (`AshfordDay._hendry*`): on a kitchen chair outside the
  rose cottage just south-east of the inn, on the way to the green, in the
  afternoon (the cottage the return gives him; "merchant" stands in for
  him), and passing with his chair once the lanterns are hauled up to the top
  hook and the player has the green (`hendry_goes`). Standing and
  the Ledger know him.
- **8 Nell's warning**: once Corin's wall is done she sits the dance out on her
  bench, Tam by her (`AshfordDay._dancing`).
- **9 Bram's second riddle** "She Pays Her Way" (`Ashford.BRAM_RIDDLE2`, and on
  the title screen, `DuelPuzzles`): the critic's board needed the moth's Channel
  to pay for a blow, but Channel only gives back what she cost; so a Riptide
  Snare face down takes back the first Totem called, the moth is the bait (her
  Essence back), and the Emberwisp beside the Salamander wins it.
  `tests/puzzles_test.gd` plays its answer and a wrong try.
- **10 The Thornwood road**: the player walks up behind Bram and finds the
  prints (`Thornwood._hound_sign`, `ROAD_REACH`); "Bram."
- **11 Maudie at her door** (a thing to use, the afternoon).
- **12 Hob of Tilly's moth**: a new remark key, "my_calls:<card id>".

**Lines and code**: 13 to 17, 19, 21 to 24, 27, 29, 30 and 34 reworded; 18
Tilly's first line said, not chosen; 20 Echo off in Ashford's four free games
(spec "no_echo", `DuelGame.echoes`); 26 Tam's look at dawn; 28 the Thornwood
table reordered; 31 the hero's hand to his coat and the card's light through
it. 33 (four stalls on this machine) is for Gary's Mac.

**Voices**: 49 lines to record, 17-29 to 17-77, in
`docs/script/vo_new_2026-12-17.md` and on the Still to Make doc; the voice
sheet is 714 lines.

**The critic's check of the build** (`docs/critic/reviews/2026-12-17-prologue-build.md`,
16 suggestions): its 1 to 5 and 7 were slips in this build of what Gary said
yes to, mended the same afternoon: a passing exchange counts as heard only once
its last line is shown, and none starts within talking reach of someone; the
cot blanket comes before Bram warms the pot; "Eat something first..." is only
in the unlatched-shutter branch; Mr Hendry's goodbye comes after the haul to
the top hook, in the passing box, as he walks past with his chair; the
Thornwood walk starts at the thorn road's south end (about 16 m to the prints:
the set has no longer stretch of road); Tam's copper is found before the white
card. The rest (6, 8 to 16) and its two questions wait on Gary.

**Checked**: the bot from the opening to the ridge, 14 parts with the four
friendly games' win rates (`/tmp/playtest/h16`): every part passed; Tam 82%,
Nell 84%, Hob 83%, the rematch 81% (Echo off). The day test now plays the
wheel, Mr Hendry, Maudie, the second riddle, Ned's verse and Nell's warning;
the night test the basket; the Thornwood test walks to the prints.
`puzzles_test` and `ladder_test` pass.

## The critic's review of the whole Prologue (17 December, 12:24)

Gary asked for a review from the start of the game to the end of the Prologue,
for things to add (side quests) and for the story and talk to be better and
more real. The bot played the opening to Dask and the ridge (10 parts, all
passed, build 88ea2ee) and the critic wrote
`docs/critic/reviews/2026-12-17-prologue.md`: 34 numbered suggestions, all
waiting on Gary but two glitches fixed the same day:

- **25:** at dawn, once both questions to Bram are asked, the hero now says
  "We can't stay here. I'm putting everyone in danger." before Bram's "No. We
  can't." (`Cine.ask` has a `say_leave` argument, as `World._ask` has).
- **32:** the Ledger's "The Night Bram Came", and Bram's People line, wait for
  `nell_bram_night`, set when Nell's memory is heard (not `ash_nell`, set when
  any talk with her ends). Hob's "skimmed across the river" line is gone (v7
  has no river), and Nell's People line no longer says she was "the first
  through the Crooked Lantern's door", which the game never says.

Checked: the bot's day and Lantern Night parts passed, with the hero's line at
8:41 before Bram's answer.

## Gary's "yes to all" of 17 December (07:11, 08:51): the day's review and the evening's 6 to 12

Gary, to the critic's review of the play-through (`docs/critic/reviews/2026-12-17.md`,
21 numbered) and to yesterday evening's 6 to 12, still waiting: "Yes to all".
And to the three questions: "1 more life 2 a secret 3 whole village" (then,
asked: the rematch an ordinary game, three places).

### The duels

- **One memory of Bram between two chances to play** (15). `DuelTutor`
  keeps one memory to each turn of the player's, and never a second until the
  table has been handed to him since the last (`_box_round`, `_chance`,
  `_prompts`): what has just happened goes first, one that waited comes the
  second time the table is his. Dawn's own memory is now a turn's one memory,
  not a box in front of another (the one that used the word waits behind it).
  Tam's game had Guard, Dawn and Rekindle back to back, 78 words.
- **Fewer rules in Ashford's four free games** (16). Families are off there
  (`"synergy": ["side", "react"]`). **The Hearth Salamander is a plain
  one-Essence card**, Rekindle only: it was 2 with Channel, one straight
  back, the same Essence and a rule to explain on the first card of the first
  free game. Changed on the card, not for the four games, so the Deck page
  and the duel agree (it's in a Solhaven board and a riddle as a set piece,
  where the cost doesn't count). Channel is Tilly's moth's now. Rekindle's
  memory is said without "Dawn": "Your Hearth Salamander rekindles. Once a
  duel, at the start of your turn, it climbs back out of the discard at half
  strength. Put it down twice and it stays down."
- **Tam's game is longer** (17): the player on 70 Life in all three friendly
  games (`FRIENDLY_LIFE`, was 60), Tam on 100 (was 50) and playing at 0.3
  (was 0.65): 80 to 82%, a median of twelve turns (was nine). Nell 75 (82%,
  18 turns), Hob 45 (83%, eight turns).
- **Lantern rules are forty Life each** (Gary, "more life", and the evening's
  8): Corin's rematch is an ordinary game, three places, forty each, a second
  Emberwisp in his deck where a Firebrand was: 81% (1,500 games, twice), a
  median of eight turns (was four, and over on the player's second). The first
  Lantern Duel is the lesson's short game, ten each, and its banner no longer
  calls that Lantern rules (`SHOWBOAT`, `REMATCH_RULE`). (A one-Totem-in-the-
  middle rule was built and measured first, 81% in fourteen turns, and taken
  out at Gary's answer.)
- **Corin's and Hob's lines** (the evening's 9 and 11d, e): "Or best of three,
  here and now."; won, "Twice. In one day. That wind's following me about.",
  then "Stop counting. I have."; lost, "That's more like it. Tell Bram it was
  close..."; "Water again. You've one trick, Sprout."; Hob, "Beaten by the
  innkeeper's boy. Don't tell Corin." when there's no moth; "There go the
  lanterns. Mind my cider."
- **Bram's riddle** (2): his own hints ("Not quite. It doesn't have to stand
  where I put it." then "Shift it, Sprout. One Essence, and it can still strike
  after."), the Shift button says "place", and solving it files Shift in How
  to Duel (`DuelScreen.SHIFT_SAID`), so it isn't said again in Tam's game.
- **The hero's Gift** (20): the note at his naming says it ("...+1 to every
  attribute, and a Gift of your own, Unbound Will."); the first time he uses
  it the box is his own thought, his face and name on it ("(Unbound Will. Two
  more cards, once a duel. Bram never taught me this one.)", lesson
  `gift_own`); Bram's "bought with kneeling" waits for the first god's Gift.
  How to Duel says both (`DuelManual`). A memory box can now be someone
  else's (`DuelTutor.lesson`'s last argument, "player").
- **The later rivals with no god, measured** (18) (`tests/tail_sim`, which now
  sets the Gift as the screen does; `oldgift` measures it the old way; new
  `rivalx=`, `playerx=`). Without the Gift they'd lost, the player won 10 to 16
  in a hundred more (Bram's lesson 54 to 65%, Wren 63 to 69%, Fen 47 to 60%, Pip
  46 to 62%; the Sergeant and the Captain have a god and didn't move). Life
  barely moves these duels (their clocks end them), so the Gift's two cards
  come back another way: **a rival with no god in a duel that says so starts
  with more cards in hand** (`spec.godless_hand`, `DuelGame.extra_hand`): two
  for Wren, Fen and Pip, one for Bram. Now (600 games each, the four starting
  decks): Bram's lesson 55%, Wren 63%, Fen 42%, Pip 49%.

### The day

- **Counted presses** (1): "Hang the lanterns on the line. (1 of 3)", "Light your
  lanterns. (2 of 3)"; at the stall "Hand him two.", "Hand her a loaf.", "Hand
  Maudie her loaf."
- **The riddle and the cellar stay until midnight** (3).
- **The names** (4): the thought reads down the board ("Hob, the year it
  rained. Then Corin. Corin. Corin."), and the picture is closer.
- **Bram at his stool** (6): "Put the barrel back." then a breath, his eyes on
  the sky (scene `bram_sky`), then "That's the jobs done, all but one..." (14):
  "Corin came by while you had the taper. Watched you light all three and went
  off without a word..." Each only where it's true (`p1_hung`, `p1_lit`).
- **The green lights from his hand** (7): at sundown, if his three are up and
  dark, the village's lights wait (`AshfordVillage.lamp_hold`, `set_lamp_hold`:
  lanterns and stalls, bunting, windows), and each of his three presses brings
  up a part. Gary: the top hook is the whole village's custom, so this is the
  same custom.
- **The stall** (8, 9, 10): "Two, Sprout." and two rolls; the three come in from
  off the picture by the green's west side; Ned plays by the reel, off the
  serving shot, for the rest of the night (`NED_BY_REEL`; there's no
  fiddle-playing animation in his model, so he stands); Maudie comes round the
  table after her loaf, and after the clap takes the stall: "Go on. I'll mind
  it." / "And if you see my Corin, he's not too grand yet to carry a tray."
  She keeps it till midnight.
- **The objective names who's left** (11, and the evening's 11h): after Tam,
  "Tilly's by the well. Nell's on her bench beside it."; in the evening "Tell
  Tam that Nell's waiting." and "Optional: Hob's on the stall fence with three
  cards and nobody to play." (`AshfordDay.day_objective`, kept up to date while
  it's what's showing).
- **Corin's wall** (5, 12, 13, the evening's 11f): "And your name's on the stake
  already. Under mine. I looked." if it's there; "Corin will remember that."
  after either goodbye; the button reads "(Get up.)" and comes up three seconds
  after they sit; at twelve, still sitting, Corin: "They can't light it without
  you, you know."; the Items note waits until he's back on the green.
- **After the Lantern Duel** (the evening's 6): the Salamander's place and the
  skill asked together, each button saying what it does ("An Essence Flask: two
  more Essence for one turn. (You have four.)", "Second Wind: the first time
  your Life falls to half, each of your Totems heals 30."), and Bram's "Go on.
  Lose a game or two." the last thing before the player is free. Tilly's moth
  asks which card it replaces (`Ashford.ask_swap`), and Tam's and Nell's skills
  ask whether to take them up (`_skill_ask`).
- **Nell's bench** (the evening's 7): "He'll have made you promise something, I
  expect." before the choice; saying nothing: "Good. Then you keep it, love,
  and so shall I."
- **Small fixes** (the evening's 11a, b, g): "All my life, and it's never once
  done that."; Bram "Keep your collar up." if it's done up (`collar_done`);
  Tilly's Standing note follows her reply, for what he said.
- **The night** (19, 21): in the cellar, "You counted them yesterday." if the
  marks were found; at the look back the picture finds the Great Lantern lit
  and his three under it.
- **Gary's answers** (in `docs/critic/decisions.md`): Nell has carried a secret
  for twenty years, a plant; the top hook is the village's custom.

### The pages

- **The master script** (`docs/script/v7_prologue.md`, the evening's 12) is
  brought up to the game: the taproom's first line, the things to do, the whole
  festival evening from the code, Bram at the stool, and a section of the
  changes of 16 and 17 December.
- **Lines to record**: 16 new or reworded (17-13 to 17-28), in
  `docs/script/vo_new_2026-12-17.md` and the Still to Make doc; the voice
  sheet regenerated (683 lines). The three at the stall find their recordings
  under their sheet names (`VoiceLines.PERSON`).
- **Stills** (the critic's question 3): `tests/things_shot` also stages `wall`
  (Corin's evening, played through) and `look_back`.

### Checked, and what the critic found after it

- **The bot**, thirteen parts (`/tmp/playtest/h11` here): waking, the
  Prologue's day, the Lantern Duel, the evening's order, Lantern Night, Dask,
  the story duels, random taps and the five rates: **all passed**. Tam 82%,
  Nell 83%, Hob 82%, the rematch 81%. In the story duels test the four free
  games show one memory between chances to play (Tam's: the Circle, Guard,
  Rekindle, the empty deck; the rematch: Swift, then Dawn, then Burned).
- `ladder_test`, `evening_order_test` (its checks brought up to the new
  objective), `lantern_tutorial_test`, `road_duel_test`: pass. The headless
  stills harness runs every scene through, the wall and the look back too.
- **Drawn**: the lighting (the green dark, then lanterns, bunting and windows
  at his three presses), the stall (no Ned between them; Maudie at his
  side), the look back's push to the pole. The software renderer took 25
  minutes over the stall and the wall's run hadn't finished.
- **The critic, after it** (`docs/critic/reviews/2026-12-17-afternoon.md`):
  8.5, 8, 9.5, 9, 9.5. "Nearly all of it landed, and the day is now the best
  stretch in the game." Twenty suggestions and two questions, which wait on
  Gary. Fixed straight away, as glitches:
  - **No Favour fills for a seat with no Gift** (its 9): in Nell's twenty-turn
    game, the day before the Herald names him, Bram's memory told the hero
    "Your god's noticed you... Tap the Gift." (`DuelGame._add_favour`).
  - **Dask measured** (its 15, the rest of this morning's 18): without his
    Gift a plain player won 14%, with it 6%; one card more in his opening
    hand, 7% (`godless_hand` 1).
  - **The master script's Nell and Tam** (part of its 17): "Waiting for the
    lanterns, Nell?" with her new lines, and Tam's planted "Twenty years she's
    carried it". The rest of the morning and afternoon sweep waits.
  - **The sheet numbers** in `vo_new_2026-12-17.md` (its 18).

## Gary's "do all the suggestions" of 17 December (00:53): the night review built

Gary, to the critic's night review (`docs/critic/reviews/2026-12-16-night.md`,
23 numbered): "do all the suggestions". Its 6 to 11 (Corin's wall) and 22
(the child on the green) were already in. Built here: 1 to 5 and 23 (the
duels), and 12 to 21, the ten things for the player to do between waking and
the Great Lantern. The evening review's 6 to 12 are a different list and
still wait on him.

### The duels (1 to 5, 23)

- **No Divine Gift on the day before the Herald names him** (1, 23).
  `DuelGame.no_gift`, by seat, set by `gifts_from(spec, me, named)`:
  `"no_gifts"` on a spec takes it from both sides; and in any story duel the
  Unsworn's Gift is the hero's alone, his only once `named_unsworn` is set
  (midnight), so **a rival with no god has no Gift anywhere in the story**
  (`"rival_unsworn": true` on a spec gives one back). Before, every godless
  duellist was given the hero's Unbound Will and the computer used it: Hob
  on his first turn in most games. The Gift button isn't shown where there's
  no Gift.
- **All four free games measured again and retuned** (the rivals had been
  leaning on the Gift's two cards: without it the player won 88 to 93%).
  Tam: his Bulwark comes fifth, not eighth, and his Life is 50, not 70: 84%.
  Nell: Life 60, not 50: 84%. Hob: his mole comes sixth and his Mossling
  ninth, Life 35: 80 to 82%, in about six rounds (where the mole comes
  decides his game: a card sooner with the Mossling out and it's 70%, a
  card later and it's 90%). The rematch: Corin's two Totems are both dealt
  first (`REMATCH_FIXED`): 80 to 82%. Hob's and the rematch sit at the
  band's lower edge: a run of the bot can read 79. **Not measured:** the
  later godless rivals who lose the Gift (Bram's lesson, Dask, Wren, a side
  duel or two): each is a little easier than it was.
- **Tam's game thinned** (2 to 4): the Burrower memory ends "Only a Guardian
  stops it. Without one, knock the mole out first."; a condition is said in
  Bram's words (`DuelScreen.STATUS_SAID`: "Your Hearth Salamander's Rooted:
  it can't change places, and can only strike what's straight across from
  it. Two turns, then it's free."); Empowered isn't said again after the
  Circle's memory has said it; the Fate bands wait for a Fate move of the
  player's own (as his Totem that has one is called, or at his own first
  roll); a memory that waited its turn no longer uses up the turn's one.
  Tam's game shows six now, with no Gift and no Empowered box.
- **5**: "Waiting for the lanterns, Nell?"

### The ten things to do (12 to 21)

In the day's order. Each is a press on a glowing thing; none is asked for by
the objective except the lanterns, which are part of the morning.

| | What the player does | Where it is in the code |
|---|---|---|
| 20 | **Latches the attic shutter.** After Bram's call up the stairs ("The draught blew out the lamp") he's on his own feet: the stairs glow, and so does the shutter at the room's far end. Latched, Bram's first words are "Shutter's latched. First time this winter."; left, "You left the shutter unlatched again, Sprout." | `AshfordP1._leave_attic`, `_latch_shutter`; the shutter on its hinge, `InnRooms.attic` (`"shutter"`); flag `p1_shutter` |
| 12 | **Hangs three lanterns** from the crate on the Great Lantern's line, a press each, each hung under the last; before the third, Bram's "Top hook's yours. It always has been." (written long ago, never said); then he hauls all three to the top hook. Corin sets off across the green as they go up. | `AshfordP1._hang_three`, `_haul`, `own_lantern`; flag `p1_hung` |
| 13 | **Bram's riddle**: three cards on a barrel by his stool, the afternoon. One turn to win, with his own Brookfin: Shift to the open place, then Undertow. It can't be lost; solving it ticks "An Open Lane" on the title screen's Riddles. | `AshfordDay._riddle`; `Ashford.BRAM_RIDDLE`, `duel_spec("bram_riddle")`; `DuelPuzzles.spec_of`; flag `bram_riddle` |
| 18 | **Reads the winners' names** on the hoist's stake ("Corin. Corin. Corin. Hob, the year it rained. Not one of them is Bram's.") and, if he likes, **cuts his own under them** by pressing and holding the board. | `AshfordDay._names`, `AshfordP1.cut_name`, `_dress_names`; flags `pole_read`, `name_cut` |
| 17 | **Moves the barrel in the cellar** (the inn's door glows in the afternoon): press and hold, two seconds, and behind it the knife cuts in the timber. "Twenty-two." Nothing explains them; at his stool Bram says "Twenty-two. I know how many. Put the barrel back." | `AshfordDay.cellar_barrel` (the night's own cellar, `AshfordNight.cellar`); flags `cellar_marks`, `cellar_asked` |
| 19 | **Wakes Tilly's moth by pressing and holding** her card, two seconds, as Bram signed the Last Page. | `AshfordDay.moth_for_tilly` (`MOTH_HOLD`) |
| 21 | **Lights his three lanterns at sundown**: the line paid out, a press each from the lowest up with a taper, and hauled back lit. Bram: "You hung them. You light them." | `AshfordP1.light_three`, `light_own`, from `AshfordDay.sunset`; flag `p1_lit` |
| 15 | **Holds Tam's stall**: three come for a loaf, a press each: a villager ("Two, love. One's for the bailiffs, if they've the nerve."), a child ("Is Tam dancing? Tam can't dance."), and Maudie ("That's my loaf he gave you. I can tell by the crust."). Maudie is Corin's mam, the baker. | `AshfordDay.hold_stall`; `Ashford.STALL_SAY`; flag `held_stall` |
| 16 | **Claps first**: the picture finds Tam and Nell dancing; one press, he claps, and the green follows. An hour later Corin says "you at the rope, clapping first so the rest had to". | the end of `hold_stall`; flag `clapped_first` |
| 14 | **Gets up from the wall when he chooses**: after Corin's last line the two sit and the game waits on "Get up." His last thought ("sat there longer than I'd any reason to") is said only if he did: five seconds or more. | `AshfordDay.wall_sit`, `wall_up`; flag `wall_sat_long` |

What they're built on:

- **`AshfordP1.Use` learned two things**: `hold` (pressed and held for so
  long, the glow's ring closing as it's held: a finger, the mouse, E or A)
  and `only_free` (a thing left about: no press while a scene or a talk has
  the player).
- **`AshfordDay._things`** (from the day's watcher) keeps the three things
  left about the green there while their time holds: the riddle, the names,
  the inn's door. After a thing's scene the day's objective is put back.
- **`tests/things_shot`** stages each of the ten straight from its own
  routine, for stills in a minute or two (`hang`, `light`, `names`, `riddle`,
  `stall`, `shutter`, `cellar`); headless it says each finishes.
- **`tests/p1_v7_test`** (the bot's Prologue day) does all of them: the
  shutter and the stairs, the three lanterns, the riddle, the names and his
  own, the cellar, the moth held, the lighting, the stall and the clap, and
  "Get up."
- **Sounds**: `assets/sfx/clap.wav` and `clap_crowd.wav`, made by
  `tools/make_claps.py`. This machine can't import a new sound, so they
  were not heard here: the builds import them.

### What the stills found, and what was changed for it

Each of the ten was drawn (software renderer, `tests/things_shot`) and looked
at. Five were restaged:

- **The stall** was staged twice blind and was wrong both times: served
  eastwards, the three stood on Ned the fiddler's own spot and the camera
  stood in the middle of the reel, a dancer's back filling the picture; then
  southwards, with no camera that wasn't looking through the dancers or the
  stall's corner post. The place was then measured (`AshfordDay.STALL_HERO`
  and the note over it): the player is at the table where Tam served, the
  counter at his back; whoever's come stands across the table's corner on
  the green's side and comes and goes by the gap between Ned and the reel;
  the camera is south-west, both faces to it.
- **The cellar** was measured from the cask in the world's axes and took the
  room for bigger than it is: the camera stood outside the south wall, the
  cask was walked into that wall, and the player stood between the camera
  and the marks. It's in the cellar's own measure now: seen from the north
  along the wall as he shifts the cask into the corner, then the timber
  square on. His hands are on a holder that goes with the cask and doesn't
  turn with it (they had followed the cask round, one arm behind his back).
- **The names**: he stands beside the board, not in front of it (his back
  was the picture), and goes down on his heels to read (standing, his shadow
  lay over the names).
- **The riddle**: the camera is across the barrel from Bram, his face over
  the cards (it had looked down on the barrel's top, with Bram's knees).
- **The lighting**: Bram stands in the picture as he speaks (he was off its
  edge); his line's box closes before the line is paid out.
- **The shutter** stands wider open (0.75 rad, was 0.35), so pushing it to
  can be seen; its shot is tighter. **And it is the room's own box again,
  swung by sums** (`InnRooms.shutter_to`): the first way gave it a hinge
  node of its own, which moved every unnamed thing after it in the attic
  along by one, and the attic's baked light, which finds them by that order,
  was refused ("attic's n100 isn't what was baked"): the game's first room
  would have been drawn without it on the Mac and the iPhone. The day's
  play-through passed with that warning in its log, so **the bot now reports
  a room that has lost its baked light as a problem**.
- **Any press a scene waits on** hides the day's pointer ("Tam's mill, 36
  m"), which the controls had brought back with them.
- **The lanterns can't be hung twice** by a game shut between the hanging
  and the morning's save.

### Checked

- The bot, fourteen parts on the final code (`/tmp/playtest/h10` here):
  waking, the Prologue's day (all ten things done in it), the Lantern Duel,
  the evening's order, Lantern Night, Dask's duel, Chapter 1's duels, the
  story duels, duels by random taps and the five win rates: **all passed**.
  The win rates over three runs of 1,500: Tam 84, 84, 82; Nell 84, 84, 83;
  Hob 84, 84, 81; the rematch 82, 82, 81 (3,000 more: 81). **The rematch
  sits at the band's lower edge**: about one run in twenty-five will read 79.
- `ladder_test` (its figure for Tam's Life brought up to 50), `speed_log_test`,
  `menu_note_test`, `lantern_tutorial_test`: pass. `ashford_test` printed
  "Left operand of 'is' is a previously freed instance" two thousand times
  from the White Sky (`_clear_lens`, when a test skips the filmed duel and
  frees Bram): guarded; it prints none now.
- `p1_v7_test`'s own helper held a thing it had just used (a lambda's
  capture, freed): the bot counted its three warnings as errors in the game.
  It holds a weak reference now.
- **Not run**: the bot's other eleven parts (the opening, the White Sky,
  the Thornwood, the skips, Solhaven, the side stories, the films, the
  controls): nothing in them was changed, but the Gift's rule reaches
  Solhaven's godless rivals and only their duels were replayed, not their
  win rates.
- **Not seen in the Mac's renderer**: every picture here is the software
  renderer's. **Not heard**: the two claps (this machine can't import a new
  sound).

### The critic, after it

`docs/critic/reviews/2026-12-17.md`: the panel 8, 7.5, 9.5, 8.5, 9 (was 7.5,
7.5, 9, 8, 8.5). "The ten things work"; what's wrong is at the joins: two of
Bram's older lines are untrue now ("That's the jobs done, then." between two
jobs; "while they were lighting the lanterns" to the one who lit them),
Tam's game still shows seven memories in the player's five turns (three of
them back to back), the rematch is over on the player's second turn, and
the hero's Gift arrives at midnight unannounced. Twenty-one suggestions and
three questions, none built: they wait on Gary (`docs/critic/decisions.md`).

Not built, from the same suggestions: 18's later pay-offs ("frost at dawn,
wood by noon, burnt by morning": the name on the stake seen again in three
later scenes).

## Gary's answers of 16 December (21:55): the follow-up's five, Corin's evening, the lines to record

Gary: "1 yes 2 yes 3 yes 4 yes 5 yes 600 fine - add all the new lines to
record to the still to do list - also is there anything we could add for the
player to do in the game in that first bit between waking and lighting the
lanterns that would make the game more enjoyable to the critics - also the
evening scene with corin i want that to hit more emotionally really show
their friendship, bond and secret love for each other - and push". The
numbers are the evening follow-up's (`docs/critic/reviews/2026-12-16-evening.md`).

### The five, built

- **1, the Great Lantern is lit only tonight.** Corin's challenge ("Winner
  lights the Great Lantern at midnight: first hand on it in two thousand
  years."), Bram at "It's nearly midnight." ("Nobody living's seen it lit.")
  and the Lantern Duel's own line.
- **2, Tam's remark of his Hound**: "There she is. Told you to mind her."
  (`rival_loyal`, kept for her by `bark_of`). Written for the leap; said when
  she's called in the ordinary way too, which with his game as measured
  (held back till his third turn) is how she comes more often than not.
- **3, three memories that were missing.** Channel, as the Salamander is
  called in the first free duel; Burrow, where Hob says it first ("Goes
  under, that one. Did the same to my cabbages.", `rival_burrow`) and then
  Bram; and the Totem that looks after whoever stands beside it, now said of
  the rival's too (Nell's Shellguard), in one plain line for Shelter, Rally
  and Tend. **Face-down calls are off in Ashford's four free duels**
  (`"no_veils"` on the spec; `DuelGame.veils`, which the "Call it veiled"
  button, the computer, the rules themselves and `friendly_sim` all read):
  the ladder never listed them.
- **4, six memories reworded**: families, each by its own name and with no
  "Dawn" in it (`"plain"` and `"same"` on every family in
  `DuelSynergy.FAMILIES`, said by `DuelScreen._family_line`; the older
  wording a player met if the family's bonus added up first, "Shed Skin:
  that's Scaled Totems (Kinship)", is gone: it's the one line now); the
  Circle (and that a fire Totem mends twenty, which is true of Ashford's);
  Shift (it was 54 words); skills; a duellist's own Guard; Swift.
- **5, the Lantern lesson**: the two weakness boxes are one, and the
  straight-across line is shorter. About 600 words ("600 fine").

Measured after (the bot, 1,500 games each): the Lantern Duel 100%, Tam 82%,
Nell 80%, Hob 83%, the rematch 84%. `tests/ladder_test` passes.

### Corin's evening on the mill-race wall

`Ashford._corin_evening()`, with his answers in `_corin_wall()` and
`_corin_two_desks()`. Every line the critic had marked to protect is as it
was. What's added is what each has always done for the other and never
said: who clapped first ("you at the rope, clapping first so the rest had
to. Don't think I never saw."); who is told things ("You're the only one
I've told. You usually are."); whose hand it was under the ice ("Black
water, and then a hand, and it wasn't letting go." / "I'd do it again." / "I
know you would. Boots and all."). A fourth question, **only if he showed the
letter that morning** (`corin_letter`), pays off "I put your name down":
"You put my name down for it." / "I had a picture of it. Two desks." / "I
looked at that picture most of the winter. Then I looked at Bram, and wrote
your name anyway." / the hero, to himself: "(I'd have been good at the
sums.)" After the button: "That's off your new coat." / "It's got five. It
only needs four." / "There's room on the cart when I go. I'm only saying it
so I've said it." After "You'll hate the city." only: "Go on. Before I say
something we'd both have to pretend I didn't." And the hero's last thought,
still sitting: "(I turned the button over in my pocket, and sat there
longer than I'd any reason to.)" Neither says the thing itself. None of
these lines has a recording (Corin and the hero's spoken lines have none
yet).

The critic read the draft the same night
(`docs/critic/reviews/2026-12-16-night.md`, part B: "It hits."; the story
fan 8.5 to 9.5, the reviewer 8 to 9, the newcomer 7 to 7.5, the duellist 6.5
to 7, the script editor 9 and holding) and its notes on the new lines are
in, as the finishing of what Gary asked for, not as new suggestions (its 6
to 11). The one that mattered: the draft had Corin tell him to keep the
button in his boot, and **the button lives in the hero's coat pocket**:
Corin sees it in his hand on the hill at midnight ("Sell it, I said. Don't
you dare sell it.") and it comes out of that pocket in his return. Also: "It's
always just you" said the thing, and is now "You usually are.", ahead of
"Don't tell her. She thinks I want to go.", which keeps the last word; "Go
on. Before I say something" no longer follows "...Me too. Shut up.", which
had already said it; when the questions run out the hero says "I should
find Bram." before Corin's "Wait—" (`"say_leave"`). To protect from here
on, by the critic's list: clapping first, the hand, "wrote your name
anyway", room on the cart.

### The lines to record, in the Still to Make doc

Fifty-odd spoken lines came in or were reworded on 16 December. They are in
the doc ("Still to Make: The Covenant War"), a new job under each of 3 to 7
(the attic, the taproom, the Lantern, the afternoon, the festival evening),
each written out for ElevenLabs with its direction. Each has a **label**
(16-01 on) to save its take under, not the voice sheet's number: the sheet
is renumbered whenever a line is added and the doc's older jobs carry an
older sheet's numbers. `docs/script/vo_new_2026-12-16.md` has every label
with its line and the path its recording goes to. The game's own bracketed
notes aren't listed: nobody speaks them.

### The free duels' memories can now be read

`tests/story_duels_test` plays Tam's, Nell's and Hob's games and the rematch
with Bram's memories on and the computer in the player's seat
(`Game.settings["debug_autoplay_memories"]`; the player's deck Bram's
twelve with the Salamander in; whatever the Lantern Duel teaches already
learned), so the bot's `playthrough.md` lists, in order, every memory and
remark a first-time player is given there. Nobody had seen that list before:
the critic had judged the free duels from the rules and the source. It is
how the three new memories and Tam's remark were checked. It also showed
that **the Gift button is live in these four duels** ("A Gift. A god's
favour, bought with kneeling. Nobody gets many." in Tam's game, on the day
the hero has no god): not changed, put to the critic and to Gary.

### The critic's night review, and what waits on Gary

`docs/critic/reviews/2026-12-16-night.md` (on the run in `/tmp/playtest/late`:
eleven parts, the one failure the child above). All five landed. Its answer
to Gary's question, things to DO between waking and the Great Lantern,
ranked: hang the lanterns (agreed, 13), **Bram's riddle by his stool** (new:
a one-turn puzzle from the Riddles the game already has, after the Lantern
Duel), **getting up from the wall when the player chooses** (new, code
only), hold the stall (agreed, 22) and clap first, move the barrel in the
cellar, read the pole (agreed, 21) and cut his own name, wake the moth by
press and hold (agreed, 32), latch the attic shutter, light the three
lanterns at sundown. It would build the first three first. **None of it is
built**: he asked a question, and answers by number.

Also waiting, from the same review:

- **1 and 23, the Gift.** A real fault, and wider than asked: every
  duellist with no god is given the hero's own Gift, Unbound Will, and the
  computer uses it. Hob used it in 299 of the critic's 300 games, 260 times
  on his first turn; it draws him two cards, so his three Totems are out on
  turn two. The hero's banner reads "A Divine Gift from the Unsworn" hours
  before the Herald names him, and Bram's memory of a Gift ("bought with
  kneeling") is untrue of him. Its fix: no Gift for either side in the
  Lantern Duel or the four free duels, then all four measured again. Not
  done tonight: it changes the rules of four measured games.
- **2 to 5**: Tam's game is too full (eight memories in eight turns). The
  Burrower memory's last clause reads as "put a Guardian down" and wants
  rewording; Rooted and Burned in Bram's words; Empowered not said after
  the lanterns; Fate bands held until the player has a Fate move of his own;
  a memory of what has just happened ahead of any waiting; "Waiting for the
  lanterns, Nell?".
- Its questions: may the cellar's marks be seen before That Day; and did
  "that first bit" mean the whole day or only the morning (only hanging the
  lanterns and the shutter fall before the first duel).
- The evening follow-up's 6 to 12, as before.

### Fixed on the way

- **A child's run stopped 0.26 m, then 0.29 m, from the player's middle**
  (the bot's walking-at-people round, the evening green; two runs in five).
  `AshfordLife._give_way` looked only at the two ends of the next few frames
  of a run, and the player can stand between them: it looks at the whole
  stretch now (`_nearest_on`). And both are moving, so by the next look the
  room left can be gone at a slow frame rate (the bot plays at eight frames
  a second; a phone in a bad moment isn't far off): the room allowed is
  wider by what the two covered in the frame just gone. Three runs clean
  after.
- **`tests/menu_note_test` failed or passed by how busy the machine was**: a
  note is taken as read by the menu only after a quarter of a second of real
  time, and twenty frames with no screen can be less. The test waits.

## Gary's answers of 16 December (18:47 and 19:26): the freeze log read, the review built

Gary: "check freeze logs and push - 1 yes 2 yes 3 i still like detail on the
cards just want it to look and read better 4 no 5 no 6 yes 7 yes but what if
someone chooses to not battle tam or nell 8 fix 9 fix 12 yes", and forty
minutes on: "implement all of the suggestions from the reviewers", with his
answers to the review's five questions (`docs/critic/decisions.md` has
them). The morning's nine fixes were pushed first (`f8bae63`). The review is
`docs/critic/reviews/2026-12-16.md`; the numbers below are its.

### The freezes: what his Mac's log says

His speed log of the 02:17 build's first launch, read on the Mac (TextEdit,
the device bridge won't give that folder): 198 s to get ready, 108 s of it
under the title at 13 frames a second with frames of 23.0, 17.3, 15.4, 8.7
and 4.5 s and **783 shaders built**; then in play 2.4 s in the flashes, 2.8
s in Bram's duel, **9.5 s as the walk out begins** (under the white, 39
built), 2.4 and 1.7 s in the attic, 5.5 s for the taproom to come up and
1.8 s in it, 2.0 s in the street, 2.6 s in a duel and 4.0 s on the green,
every one with a few shaders built. The street ran at 30 frames a second,
the green at 38, a duel at 47.

- **Baking the Mac app's shaders (last night) barely helped, and why.** The
  bake ran (108 shaders, on GitHub's Mac, in Metal and Forward+), and the
  first launch took as long as the day before's. Frame for frame against
  the unbaked log: where the shaders are files (Ashford's 22) the long
  frames were a third shorter (22.7 to 17.3 s, 6.6 to 2.0 s); where they're
  written in the code (the White Sky's) no shorter at all (22.2 and 23.0
  s). Godot's baker only reaches materials that are in the project's
  files, and this game makes nearly all of its own as it goes: 234 places
  make a StandardMaterial3D, 49 write a shader as text, 39 make a particle
  material, and there isn't one material file in the project.
- **The code-made materials are in a file now, for the builds to bake.**
  `ShaderCensus` (off unless the game is started with `COVENANT_CENSUS=
  <folder>`) looks at every drawn thing as it joins the scene and keeps one
  of each kind of material that has no file (kinds differ by what's switched
  on in them, not by colours, numbers or which picture: those don't change
  the shader), its pictures swapped for a tiny stand-in.
  `tests/shader_census_merge.tscn -- <folder>` puts the runs together into
  `assets/baked/code_shaders.res` (`BakedShaders`; 46 KB). The playtest
  bot's whole game found **174 kinds**: 104 StandardMaterial3D, 21 particle
  materials, 47 shaders written in code, a sky and a flat one. The game
  never loads the file; the export reads it. **Not proven yet**: that the
  Mac's baker takes them (the bake job's log will say "Shaders baked into
  the app:" with more than 108) and that the first launch is shorter for
  it (his next log). If the bake fails the build is as before.
  `tests/baked_shaders_check.tscn` checks the file; drawn here on the
  software renderer it ran out of memory before it finished.
  Run the census again after adding anything that makes a material in
  code: `COVENANT_CENSUS=/tmp/census python3 tools/playtest_bot.py --quick`
  then the merge (`check` in place of writing fails if the runs found a
  kind the file hasn't got).
- **The speed log says what each catch was.** A catch gave "N shaders
  built" and nothing else. It now says which kind (Godot counts five
  apart; the ones built as a thing is drawn hold the frame, the ones built
  in the background don't) and names the drawn things that joined the
  picture or were shown in the second and a half before it, by the names
  the code gave them ("new: MeshInstance3D in TinyHand, OmniLight3D
  HearthGlow"). A place that takes over half a second to come up is listed
  too, and the catches are a line each. `tests/speed_log_test.tscn`
  (`old` fails).
- **Not found**: what each of the fifteen stops in play was. The next log
  names them.
- **The iPhone build failed on the push**, in "Download Godot": GitHub
  handed the Linux job the Mac job's cache (a cache key that starts with
  the one asked for is given when the exact one has gone), and unzip
  stopped to ask about a file that was already there. Both workflows
  clear the folder before downloading now (`2108a53`).

### The review, built

- **Two Totems a side from the first free duel (1, 2, 24, 31).** After
  "Not bad, Sprout" Bram hands over the Hearth Salamander, "out of the
  taproom hearth: twenty years asleep in my fire. One Totem's a lesson.
  Two's a duel.", and the player chooses which card it replaces (a Flask,
  a Draught or a Bulwark). Tam plays a Pebblit and keeps his River Hound in
  his hand (`DuelGame.holds`) for his first two turns: if the Pebblit falls
  in them Loyal brings her out by herself; from the duel's third turn, or
  under 45 Life, he calls her. He's on 70 Life, and Won't Let Go and his
  remarks about "her" are kept for the Hound (`skill_for`, `bark_of`: the
  evening's follow-up review found them landing on the stone). Nell
  has a Mossling as her ninth card. Tilly's moth goes into the deck in a
  Flask's place. The review's cards (a Mossling for Tam, a Pebblit for
  Nell) gave the player 96% and 23% against the Salamander Gary chose, so
  they're the other way round. Measured, `tests/friendly_sim`, 3,000 games
  each: Tam's 83% in nine rounds, Nell's 82% in fourteen. His skill is
  called Won't Let Go, so Loyal is one thing.
- **Fewer rules switched on in the friendly games (7).** The gods' grace,
  chains and Combos, and Rallying Light are off in Tam's, Nell's and Hob's
  (`synergy`, `no_comeback`); they're first met where each belongs
  (Solhaven, Bram's lesson in the shelter, Dask's duel). **A player who
  skips Tam or Nell loses no lesson**: each memory of Bram comes the first
  time its thing happens in any duel, one a turn.
- **Bram's missing memories (6, 11, 28).** One attack a turn; a Totem
  reaches the duellist only when the place straight across is empty; a
  weak Totem takes half as much again, in tens ("ten lands as twenty, and
  thirty as fifty"); the number added to the die; Guard on Life (the rules
  engine now tells the screen what a Guard took off a blow); spill-over;
  duel skills; the Circle joining in; Dawn (said before the first memory
  that uses the word); Swift, the first time one is called. A Ward is
  explained once by Bram and once by Nell. Both friendly games have the
  gentle empty deck (27).
- **The Lantern lesson put right (9, 33).** Turns two and three the other
  way round (Undertow on the fresh Totem and the Bulwark, both Essence
  spent; Splash to finish); the card up close in three boxes; Essence;
  the Bulwark's fifty damage "however many blows that is"; Corin prays for
  a twenty. On the last turn, six seconds with nothing pressed brings "(Tap
  Brookfin, choose a move, then tap Corin's Life.)". How to Duel said "A
  Totem fights the Totem standing across from it", which isn't the rule,
  and the Guardian's memory "Everything goes through it first": both put
  right.
- **The hero's own want (8).** At the glass: "Cold as ever, now. A minute
  ago it had me out of bed like a brand." / "Twenty years, and it's never
  once done that." In the taproom he can tell Bram; the rag stops; "Was
  it."; then there's a barrel wants moving.
- **Things to say (14, 15, 26).** An answer to Corin's apprenticeship, to
  Tilly's "Why does it only fly for you?", and at Nell's bench, once she's
  said she knows, whether to tell her what Tam made him promise. "Will
  remember that" follows only those (and Corin's goodbye): helping Tam,
  sitting with Nell and winning a duel that can't be lost still count, with
  no note (`Standing.FLAG_EFFECTS` "quiet").
- **The script's lines (12, 16 to 19, 25, 29, 30, 35).** Corin names the
  prize; the mirror's two choices are things he does; the nineteen lettered
  lines; why Bram hasn't read Tam's letter; "Every roof but ours." asked
  at Bram's stool in the evening, not in the taproom; Nell's knees "for a
  night like this"; the skill note, with a choice of Second Wind or Showman
  (the Deck page opens in the shelter); Bram's two hand-over lines
  shortened. None of the changed lines had a recording
  (`docs/script/vo_lines.md` is the new sheet: 43 lines new on it).
- **Two more games (20, 23).** Hob in the evening, his three cabbage Sparks
  arriving one by one, on 40 Life: the one place before midnight to play
  the moth (81%, eight rounds). Corin by the carts: "Or play me for
  it.", Lantern rules, his Showboat live and an Emberwisp beside his pup
  (about 84%, four rounds).
- `tests/ladder_test.tscn` checks the decks, the held Hound, the deck swap,
  the quiet notes and the lesson's order.

### The critic's follow-up, the same evening

`docs/critic/reviews/2026-12-16-evening.md`, on the play-through of the
above (`/tmp/playtest/final`: fourteen parts, all clean; Tam 82%, Nell 80%,
Hob 81%, the rematch 84%, the Lantern Duel 100%). Scores: newcomer 7 to 7.5,
duellist 6 to 7.5, story fan 8.5 to 9, reviewer 7.5 to 8, script editor 8 to
8.5. Fixed from it at once, as glitches of the day's own making: Tam's
skill and his "Steady, girl" were landing on his Pebblit (above; his game
measured again); "Keep your coppers." was the wrong way round ("I'll keep
my coppers."); the Standing page had Tam a farmer, Hob the miller and Tilly
Tam's daughter, and a cider barrel and an afternoon dance that aren't in
the game. Its twelve suggestions wait on Gary, the first
of them that nothing on the page yet says the Great Lantern is lit only
tonight.

### Not built

- **4 and 5**: turned down by Gary ("4 no 5 no"), taken as still standing
  after "implement all".
- **3, the cards reworded and laid out**: only the Codex's weakness line
  and "+20 Health". The faces need drawing and looking at; he should see
  before and after.
- **13** (hanging the lanterns), **21** (the pole to read), **22** (holding
  Tam's stall), **32** (the moth by press and hold): each is staging in 3D
  that wants stills.
- **34**: three things to look at on his Mac.

## Gary's fifteen notes of 16 December (10:28)

From a play-through on the Mac (the 16 December 02:17 build, shaders baked
in). Nine were faults and are mended, each with a test that fails on the old
code; one couldn't be looked at (the freezes: his Mac's speed log couldn't be
read, below); five were asked of the story critic, whose review is
`docs/critic/reviews/2026-12-16.md` (35 numbered suggestions: none built
until he says yes, except the wording of his own first-turn note).

- **"When Bram picks up baby his hand is deformed in a weird way."** The
  hands' places under the child were measured for the first bundle, half a
  metre long and as thick at its ends as its middle. Since 30 November the
  child is his closed bundle, 42 cm long and egg-shaped. His wrists were past
  its ends and his hands slanted down under them at nothing, the knuckles 5
  cm and the fingertips 10 cm clear of the wool; from the side, where the
  lift is seen from, the bundle rode on his forearm and the hand hung from
  the wrist under it. Now (`WhiteSky.fit_hands`, `PALM_AT_FIT`, `HOLD_AT_FIT`,
  `LIFT_PALM_FIT`, `HOLD_PALM_FIT`, `LIFT_FINGERS_FIT`, `HOLD_FINGERS_FIT`,
  `HOLD_NEARER`, `HOLD_CURL`): on the snow the palms go under its ends, less
  steeply; as it comes up they slide in under its belly, palms flat up, and
  his fingers bend up round the front of it (`Figure3D.curl`), which is how
  it's held as he stands. A palm tilted in towards the bundle can't have
  level fingers pointing in under it (the fingers lie in the palm's plane):
  that was the droop. `tests/lift_peek.tscn -- <dir> [close] [numbers] [old]`
  plays the pick-up from the memory's own cameras or close on his hands, or
  prints where each wrist, knuckle and fingertip is in the bundle's frame
  (headless; `old` the before). `held_child_probe carry arms` still passes
  (nothing of the child in him, his arms never in the bundle).
- **"Click the hound doesn't disappear off screen."** The instruction line
  ("(Click the hound, or press E, to strike it.)") came up over half a second
  and went out over 0.4 s, each on a tween of its own. Clicked within a
  tenth of a second of the words starting to come up (anyone who's made the
  move before clicks as the ring closes), the fade out finished first and
  the fade in finished after it, leaving the words up for good; clicked in
  the first frame, it wasn't told to go at all. One tween now
  (`WhiteSky._hint_tw`, `hint_one_tween`, `hint_shown`). `white_sky_test ...
  duel quick max=27` at `--fixed-fps 60` makes each move as its instruction
  comes up and fails if it's still there after (`hint_old`: fails, both
  moves' words left at full).
- **"Still freezes momentarily at parts."** Not found. The speed log on his
  Mac says what each catch was during, but the Mac dropped off the bridge
  three times while it was being read (screen capture refused, then no
  answer): nothing was read. Next time: the log, or which parts.
- **"When player is standing at window you can't see his head."** Not the
  window shot (his head is a quarter of the way across it and under the
  film's bar on his Mac's shape of screen). It was the room's own camera
  once the walk is handed to him there: since 2 December that's by the west
  gable, where the camera that comes along behind him has no room to, and
  stands a metre from him at head height looking at his belt. The top of his
  head was 46% of the picture's height above its top edge. A room's camera
  now looks at the shoulders of whoever is near it (`AshfordP1.near_look`,
  `NEAR_LOOK_UP`, `NEAR_LOOK_FROM`, `NEAR_LOOK_TO`, in `walk_room`, so the
  taproom's too), easing back to their middle from across the room: 19% down
  the picture. `mark_wake_test -- "" shape=2336x1510` measures both (the
  window shot, and three seconds stood there with the walk his) on any
  screen shape; `oldwindow` fails.
- **"player's mouth is trying to move when he looks in the mirror ... he's
  thinking then so his mouth shouldn't be moving."** His thoughts at the
  glass have recordings (his own voice, `narrator`), and a line with a
  recording moved its speaker's mouth. A thought is a whole line in italics:
  nobody's mouth or hands move for one now (`DialogueBox.is_said`, used by
  `World.run_steps`, the box's `spoken` and `Cine.say`).
- **"Bram talking his mouth starts moving but then stops for the rest of
  what he's saying."** In the dialogue box a line with its recording told the
  mouth to move for as long as its words take to come up (a second or so),
  not for the recording (nine seconds of "You left the shutter unlatched
  again, Sprout..."). The recording's length now (`DialogueBox.say`'s
  `spoken`). `talk_mouth_test` 6b and 6c (`oldmouth` fails 6b).
- **"Bram says no one attacks on first turn but it says cinderpub does."**
  The duel's banner said "Corin's Cinderpup always attacks the moment it
  can". Bram's line is now "Nobody attacks on a duel's first turn. After
  that, a Totem waits one turn from when it's called before it can strike,
  unless its card says it needn't."; the banner, "Lantern rules: ten Life
  each. Corin plays to the crowd: on any turn his Totem is able to attack, it
  must." (`Ashford.LESSON`, `SHOWBOAT`; the critic's wording, 10 and 11); and
  the How to Duel page has the exception (Swift).
- **"Sometimes when you click on enemy to attack it goes back to chose
  move."** A Totem's plate takes clicks round its feet; the creature stands
  up out of it (the Infernal Warg 232 px tall on the stage, its plate 198).
  A click on its head was the bare board's: nothing, or, a little further
  out, a change of mind, back to the moves. And a click on an enemy the move
  can't be aimed at, or on an empty place across the Circle, dropped the
  move too. Now a click anywhere on a creature is a click on its Totem
  (`DuelScreen._body_rect` by its own height, `_body_under`, `body_clicks`),
  one being aimed at before one that isn't; and a click on something that
  can't be the target says why and keeps the move (`_why_not_target`:
  Veiled, Rooted, Charmed, Terrified, Enraged, "Nothing stands there. Tap
  Corin's Life..."). `tests/duel_aim_test.tscn` (real clicks; `old` fails
  three of its four).
- **"Player takes letter off tam but there's nothing in their hands"** and
  **"hands are a bit deformed."** The letter was there: a folded note 14 cm
  across and 6 mm thick, held square to his own face, and the scene is seen
  from the side, so the camera had only its edge (0.05 of its face), between
  two stiff flat hands. Taken, it's opened out and turned towards whichever
  side the camera is on, its seal to it, the fingers eased
  (`AshfordP1.letter_shown`, `LETTER_OPEN`, `LETTER_TURN`, `LETTER_TILT`,
  `LETTER_FLAT`, `LETTER_CURL`); folded small again as it goes back to Tam.
  `tests/tam_letter_peek.tscn -- <dir> [short] [old]` plays his talk at the
  mill and measures it (`old` fails).
- **"I tried opening ledgee after talking with tam and you can't click
  anything and tams letter messis is still at bottom."** The game's note was
  up, waiting for its tap, and he did what it said with Esc. The film's
  layer is drawn over the menu's and a waiting line takes every press; with
  the game stopped for the menu, nothing was done with them. The layer is
  put away while the menu is up (`CineOverlay.menu_up`, told by
  `PauseMenu._set_paused`), and a note of the game's own that was waiting is
  taken as read. `tests/menu_note_test.tscn` (real clicks on the Ledger tab
  and Resume; `old` fails all three).
- **The story critic, from waking to the Lantern being lit**, with his card
  descriptions, battle explanations and one-Totem decks:
  `docs/critic/reviews/2026-12-16.md`. Its deck suggestion was measured
  (`tests/friendly_sim` takes `mine=`, `theirs=`, `d=` and `life=` now, for
  trying decks before any is written into the game): as it is, Tam's game is
  won 83% of the time and Nell's 84%; with the critic's Hearth Salamander for
  the player, a Mossling for Tam and a Pebblit for Nell, 91% and 19% (her
  water beats his fire); with a Mossling for the player instead, 99% and 73%
  (80% with Nell on 40 Life). Two Totems a side is right; these cards aren't
  yet. To be tuned into the band before any of it goes in, if he says yes.

## Gary's Mac, 16 December (01:08): "the game still keeps freezing and glitching"

His speed logs from the Mac (read there, in `~/Library/Application Support/
Godot/app_userdata/The Covenant War/`): the 15 December 19:17 build's first
launch spent 2½ minutes getting ready, the title at 8 frames a second with
**781 shaders built** there and single frames of 22.7, 22.2, 16.7, 9.3 and 6.6
seconds; the snow then ran at 90 to 95 frames a second, the flashes had two
catches of 2.3 s (14 shaders built) and Bram's duel one of 8.4 s (6 built).
The 14 December build's second launch had caught for 10.8 s under the title
with only 4 built. An M1 Max, Best picture on, 3D at 100%.

- **The Mac app's shaders baked in.** The iPhone's have been since 11
  December; the Mac built every one itself on each build's first launch. The
  Mac workflow (`.github/workflows/mac.yml`) now builds the app a second
  time on one of GitHub's Macs (`baked`), with a window and Forward+, the
  Mac's renderer, and the macOS preset's shader baker on, and puts that on
  the "mac" release in place of the Linux build, titled "shaders baked in".
  `tools/build_mac.sh` does it as `build_ios.sh` does for the phone (the
  same eight-minute watchdog, three tries, a crash closing down after a
  complete export kept), and also checks Godot really ran Forward+ for it:
  if not, what it baked is of no use to the Mac and it's done headless.
  Headless, or when it fails, the app is as before. Expect it a couple of
  hours after the Linux build (the iPhone's took about two).
- `tools/preset_option.py` sets one option of one named preset. `build_ios.sh`
  used to change the first `shader_baker/enabled` line in
  `export_presets.cfg`, which would have been the macOS preset's now.
- **The flashes' creatures loaded while the memory is made.** The flashes
  read six creature models from disk as each came (`_flash_model`). They're
  asked for in the background when the White Sky is made under the title,
  held (`_flash_scenes`), and drawn once under the duel's mat as the
  flashes draw them (smoke or not) with the duellists. `white_sky_test ...
  ahead` fails if any isn't held, or if one is left on the field.
- **The speed log says what each catch was during.** `PerfLog.busy(what)`
  names the work as it's done, and a catch ends "(during: ...)": the making
  of Ashford (building, each person, drawn once) and of the White Sky (drawn
  once, Bram's duel, the duellists and the flashes, any model read there),
  a Summon film opening and playing, a duel model read from disk, the
  flashes reading a model. The next log from the Mac will say what the 8.4 s
  in Bram's duel was.

## Gary's Mac, 14 and 15 December: "so slow it wont even start the game"

The 14 December build on his Mac: the first day "it ran real slow once it
started", the next "it just froze before loading new game". The 13 December
fix put the made-ahead White Sky's warm-up camera where it belongs, on the
opening's wide shot, and that made the warm-up draw all of the Shardlands
(nothing left out, `Gfx.draw_all`) every frame of the making. It had always
been drawn every frame of it, but from under the snow, where it drew next to
nothing. The making also covers the waiting duel's build (up to
`DUEL_WARM_MAX`, ten seconds), so for all of that time there were two whole 3D
pictures a frame, as well as the title. On the first launch of a build that's
behind the "Getting the game ready" bar; on every launch after, it's under the
live title screen, where New Game waits on it.

- **The made-ahead picture is drawn only while it's being built**: four frames
  at the least (its shaders and pipelines asked for), and on until the Sigils'
  warm-up pit is gone (eleven frames; `AHEAD_FRAMES_MOST` 30), then not again
  until New Game lets it go. The waiting duel is made after that, with the
  machine to itself, and the memory and the duel are never drawn together.
  Measured in `white_sky_test ... ahead`: the 14 December code drew the memory
  in 115 frames of the making and both pictures together in 105; now 12 and 0.
  The test fails on more than `AHEAD_FRAMES_MOST` + 2, or on any frame of both.
- Nothing else changed: the whole Night of the White Sky plays through as
  before (the same lines, moves and checks, two frames later), and both
  start-ups pass (`first_launch_test`, and `-- again`).
- `tests/start_census_probe.tscn` plays the real start (the title, the making
  under it, New Game, the walk with keys) and prints every half second each
  3D picture being drawn, its size and how it's drawn and, run with a
  renderer, what it drew (objects, primitives, draw calls, shadows), the real
  frame times, and anything still drawn whole (`draw_all`'s margin left on).
  Headless, its "whole=0" after the making and "never both" check that
  nothing is left behind.

## Gary's photo of 13 December (13:02): the game opened on a frozen picture

From his Mac (the 12 December 02:12 build): New Game came up on the
Shardlands seemingly upside down (crystals hanging from a strip of snow at
the top, black below), Morrowen's first line under it, "and doesn't go off
that screen". It wasn't upside down: it was the camera under the snow,
looking up at the underside of the ground and the buried ends of the
crystals, and the picture was frozen. Since 9 December the memory is made
under the title (`WhiteSky.prepare`), and two things in that went wrong:

- **Its picture was never drawn again after New Game.** Hiding the memory
  makes its picture's `SubViewportContainer` stop its view drawing; the way
  the view was drawing was read after that, so `release()` put back "not
  drawn". The game ran on underneath (the walk, the line, the taps all
  worked) behind the warm-up's last frame. It's read before hiding now.
- **The warm-up drew from under the snow.** The memory's `_process` ran its
  camera through the warm-up with no place set yet, so it sat at the
  world's middle, under the ground. It's held on the opening's wide shot
  now, with Bram where he starts.
- And **the waiting duel was drawn all through the walk**: showing the
  memory again turned the duel field's view on (it's a container too), a
  second 3D picture every frame under the walk in and the crater. It's off
  again until the cut, as before 9 December.

The iPhone app had the same fault (same code). `white_sky_test ... ahead`
and `first_launch_test` now fail if a memory let go isn't drawn, if the
waiting duel is, or if the camera is under the snow (checked: all three
fail on the 12 December code). Drawn in Forward+ here, the made-ahead
opening comes down from the wide shot behind Bram as it should.
`tests/opening_live_probe.tscn` plays the real start (the notice, the
movie skipped, New Game on the title) with real key presses and prints the
memory's state every half second.

## Gary's yes of 11 December (16:59): the iPhone app's shaders baked in

The iPhone build now has two jobs (`.github/workflows/iphone.yml`): the
Linux build as before, on the release about ten minutes after a push, then
the same app built again on one of GitHub's Macs (free, the repo is public)
with Godot's shader baker on, put on the release in its place when it's done
(the title ends "shaders baked in"). The baker compiles the phone's shaders
into the app so it doesn't build them the first time each thing is drawn;
it needs Godot running the Mobile renderer (not headless) and Apple's Metal
compiler, so only a Mac can do it. It covers Godot's own shaders and every
material in the project's files (models, scenes, materials); the ones the
game builds in its code aren't covered, and those are what the 9 December
warm-ups are for. The first good run baked 68 shader groups in seven
minutes (12 December, 00:59).

- **The Linux build is unchanged** (`tools/build_ios.sh` turns the baker off
  headless) and the Mac job can't fail the run: if no Mac is free (one wait
  was given up after fifteen minutes on 11 December) or the bake fails, the
  Linux build stays. A bake older than `main` never goes on the release.
- **Godot 4.7.2's baker is unreliable here**: twice of four runs it stopped
  dead at `characters/clips/shared.glb` with nothing moving, and once it
  crashed closing down after a complete export. The export is watched (a
  line every two minutes; stopped and tried again after eight minutes with
  nothing new, three tries) and judged by the pack it made, not by how Godot
  exited.
- The Mac reuses the Linux builds' imported pictures (GitHub's cache serves
  them to a Mac): a first import from scratch there took over an hour and
  was stopped.

## Gary's speed log of 9 December (00:11): the Shardlands' long wait, Bram's duel, the attic

From his iPhone (16 Pro Max, the 8 December 20:43 build, its first launch):
"it took ages to load the shard lands at the beginning", "the battle was
glitched", and "it froze when trying to move player" in the attic. His log:
20.8 s on black before the snow came up and a 15.6 s freeze under its
caption; catches of up to 2.3 s in the first fifteen seconds of Bram's duel;
6.6 s as the walk was handed to him in the attic and 2.5 s more by the
glass. Played here by the clock, none of it is the game's own work (the
Shardlands' set takes about a second, its duel a third of one, the attic
nothing): it's the phone building shaders and pipelines the first time each
thing is drawn, in each picture it's drawn in.

- **The Night of the White Sky is made under the title screen** with New
  Game's Ashford (`AshfordP1.prepare_memory`, `WhiteSky.prepare` and
  `release`): the set, its duel under it, the Sigils', the ice's sounds,
  and all of it drawn once, hidden and still; on a build's first launch it's
  behind the "Getting the game ready" bar. New Game lets it go and the
  caption comes up at once (pressed before it's ready, "Into the Shardlands"
  until it is). Drawn on the software renderer here: 239 shaders and
  pipelines built in the first two seconds after New Game before (a 41 s
  frame), 5 now.
- **Everything is drawn in a warm-up, not just the first shot**
  (`Gfx.draw_all`, `draw_all_end`): every visible piece's cull margin raised
  for those frames, so whatever's out of the camera's view, and its shadows,
  is built then too. Used for the Shardlands, the duel's ice and all of
  Ashford under the title (`AshfordP1.warm`).
- **Bram, the child and the hunter are drawn once on the duel's ice**
  (`WhiteSky._warm_duellists`): the duel's picture is drawn another way from
  the walk's (on a phone, smoothed edges; its own sky and haze), so they were
  built again as the flashes and the duel began.
- **The attic mirror's reflection is drawn in the warm-up** too (a second
  picture of the room, drawn without smoothed edges), and its shader is kept
  rather than made new each time (`MirrorGlass._shader`).
- **A hurt Totem's cracks and a shattering's chips** are in the duel's
  effects warm-up (`DuelField3D.warm_fx`).
- **The speed log says how many shaders were built** in each part and at each
  catch ("..., 12 shaders built"): a catch with none is the game's own work.

On a first launch of a build the bar will be up longer than before (the
Shardlands are built behind it now, not after New Game). `first_launch_test`
checks the snow comes from the one made ahead; `white_sky_test ... ahead`
plays the whole memory made ahead; `tests/snow_ready_probe.tscn` and
`tests/attic_ready_probe.tscn` count what's built after New Game (drawn
only; the attic's needs more memory than this machine has, so its fixes are
reasoned from the log and not yet counted). The playtest bot's opening,
White Sky and waking parts pass.

## Gary's note of 8 December (23:50): "Not yet. Not yet." on his knee, before "Write it in my name, then."

Gary: "put the lone not yet not yet just before put it in my name as it makes
no sense where it is at the moment".

- **At the blow nothing is said now** (`WhiteSky.not_yet_at_page`,
  `_shield_lands`, `_shield_back`): bowed over the child, from his side, the
  picture easing in and his back lifting with one breath (`NOT_YET_AFTER`,
  then `SHIELD_BREATH`, 1.0 s), he comes round to them as before, the Warg
  starts for the child again as he straightens, and the moment he's round
  (`NOT_YET_SETTLE`) the cut over his shoulder and "Get back from him." His
  first line in the duel. The player's first move is offered 0.9 s sooner
  (90.8 s into the memory's duel clock).
- **On his knee, after "The child is owed."** (`_decide`): the cut back to
  him where Morrowen's price was said over him, "Not yet. Not yet." low, his
  own take, `NOT_YET_PAGE_GAP` (0.6 s), then "Write it in my name, then.".
  The creep in on him runs under both lines at the pace it had under one
  (`DECIDE_PUSH` plus the take's length). Where the page's lines are said as
  it's called instead (`decide_before_sign` or `claim_before_sign` false, the
  tests' befores), it goes just before "Write it in my name, then." there
  (`_move_line`).
- `beat_order()` is "Get back from him.", "Shh, little one.", "Not yet.",
  "You'll not have him." `white_sky_test` fails if "Not yet." is said at the
  blow, twice, or anywhere but on his knee between the hooded figure's line
  and his name (`not_yet_page_at`, `not_yet_after_claim`); `not_yet_blow` is
  its before. Stills: `only=night_` (the turn back, `night_round_*`; on his
  knee, `night_page_*`).

## Gary's yes of 8 December (20:10): "Not yet." from under the blow, and the Warg comes again

Gary's answer to the critic's review of that evening: "1-2 yes rest no".

- **"Not yet. Not yet." begins while he's still bowed over the child**
  (`WhiteSky.not_yet_bowed`, `_shield_lands`, `_not_yet_line`): 0.6 s after
  the blow, his back to the pack, the shot from his side easing in and his
  back lifting with the breath. He turns round through the pause in the take
  (its first word ends 42% of the way through: `NOT_YET_FIRST`), the second
  "Not yet." is said as he straightens facing them, and the cut over his
  shoulder comes the moment the voice is done (the subtitle is taken down on
  the cut). Until then the line waited for him to be round and up and held a
  picture of his back for 4.6 s. The player's first move is offered 2.1 s
  sooner (91.7 s into the memory's duel clock, from 93.8).
- **The Warg comes for the child again** (`warg_comes_again`, `_warg_comes`,
  `_warg_backs`): a second before that cut it leaves its ring at a stalk (its
  run clip at 0.4 speed, the slot's own `lunge` and `lunge_pose`), is seen
  coming in the shot over his shoulder, and stops 1.8 m off its place on "Get
  back from him.", the child's mark lit on the bundle (`WARN_GLOW`). It stands
  there while the player chooses, and backs onto its ring as the Totem they
  call arrives (`_beat_call`). If its own side strikes or takes its turn first
  it goes home first.
- A line begun while an earlier one's subtitle is still up no longer has its
  speaker's mouth shut by the earlier one ending (`_say_passing`).
- The hooded figure's step clear of the Warg is sized by how broad the two
  are from the lens (`_hunter_clear`), since the Warg is now nearer in that
  shot.

`white_sky_test` checks all of it for both cards (`not_yet_late` and
`warg_stays` are its before). Strips: `only=eve_` at `--fixed-fps 20`.

## The playtest of 8 December (19:30): three glitches from the critic's stills, fixed

After Page Flood went in the bot played the whole game (23 parts passed) and
the critic reviewed it (`docs/critic/reviews/2026-12-08.md`; its seven
suggestions wait on Gary). From its list of glitches:

- **The film's bars come up with the picture.** Out of the Summon's film the
  black bars slid on in a quarter of a second over a screen still nearly
  white. Now they're brought up out of nothing over the 0.8 s the white takes
  to clear (`WhiteSky._film_bars(on, secs, extra, fade)`).
- **A hurt Totem's cracks are cracks in ice on the snow** (`DuelCracks.ice`,
  the White Sky's duel only): pale blue-white, not the dark red marks under
  the Blazehound that could be taken for blood.
- **The hooded figure stands clear of its Warg** in the two shots over Bram's
  shoulder (`WhiteSky._hunter_clear`): a step along its rim for those shots,
  back on the next cut.
- The master script's timings for the memory are this run's (4:57, 2:25).

The 3.2 s stall the bot logged in the shelter was this machine being busy:
played again alone, 265 ms. Not judged here: the child's light under Bram as
he shields (the Mac's renderer).

## Gary's yes of 8 December (16:11): the signed page held, a swell under the flood

To the two ideas after the build above: "yes to both ideas".

- **The signed page is held longer** (`SIGN_FLARE` 0.35 s to 0.95 s). The card was
  played while its flare was still washing over it (the wash takes half a second
  to go, `PageSign.flare`), so the finished signature was never seen whole. It
  stands in its own light for about half a second after the wash now. (It's the
  signature no name can be read out of, Gary's of 3 December: seen, not read.)
- **A swell under the flood of light: Gary's Page Flood** (`page_flood`,
  `FLOOD_PEAK`, `FLOOD_DB`, `_page_flood_sound`, `flood_heard`). He made it in AI
  Music Lab that evening from the title, style and prompt in
  `docs/card-prompts.md` (it wants those three boxes; every music or sound
  prompt for him is given as them now) and sent `f05220ea-Page_Flood.mp3`: 48.7 s
  of music, kept whole as `assets/audio/source/page_flood.mp3`. Nobody here can
  hear it, so it was read by its level, its bands and its notes
  (`tools/fit_page_flood.py` says what was found and done). The game's cut,
  `assets/sfx/page_flood.ogg`, is how the piece opens: one glassy note, the F
  above the staff, coming up out of silence twice, the second time stronger,
  1.17 s, its height 1.08 s in; what's under 300 Hz taken off, which is only the
  start of the boom that follows it. `_call_the_page` starts it 0.28 s before the
  light begins to rise, so its height is the screen going white, and it's gone a
  tenth of a second after. Chosen over the fuller swell at 13.4 s for its note:
  the duel music is in C minor (F is its fourth) and the film opens on a low E,
  a semitone under it; the other swell is a chord on B flat, a tritone from
  that E. `white_sky_test` fails if the file is in and it isn't played.
  Not judged by ear: Gary's to listen to on the build.

## Gary's notes of 8 December (14:29): his turns seen, his film out of the page's light

Gary, of the build of 8 December: "its almost perfect - when bram is attacked now
you seem him with his back to the creature but you never see him turn around to
shield the baby then turn back so looks like a mistake - when you sign the card
just before the summon movie starts can we create a better way to blend into the
movie so it feels more natural rather then a random cut scene starting".

- **Both turns are made in the picture** (`WhiteSky.shield_turns_seen`,
  `_turn_bram`; `turn_cuts`: the before). They were the cuts' own: facing the Warg
  in one shot, his back to it in the next, facing it again in the one after.
  - *From it* (`_shield_strike`): as it springs he turns the short way round,
    which is the far way from the side shot's camera and the child's side of him
    first, over 0.54 s (`SHIELD_TURN_SECS`), a pace from it (`SHIELD_TURN_STEP`),
    snow off his boots, bowing over the child as he comes round (the curl and his
    arm over the bundle come on through the turn, not at once). The first 0.14 s
    (`SHIELD_TURN_LEAD`) is seen over his shoulder in the gather's shot; the cut
    to his side comes on the move, 28 degrees round, so that shot opens on him
    side on and turning away, and he finishes the turn in it, round before the
    Warg is half way to him (later, 0.17 s, and the close shot over his shoulder
    had his face coming round to it). The shot is still picked for how he'll stand once turned.
  - *Back to them* (`_shield_back`): after the blow's hold he comes round the way
    he went over 1.05 s (`SHIELD_ROUND`), the child on the far side of him from
    the pack, straightening and stepping back to his place; 0.62 of the way
    through (`SHIELD_ROUND_CUT`, 105 degrees) the cut behind him, picked for how
    he'll stand when he's round, and he finishes it there; "Not yet. Not yet." as
    he does. That shot's creep in waits till he's round.
  - His face is never towards a camera in either; the side of it may show for a
    moment (Gary, 15 November). `white_sky_test` fails unless each turn is over
    120 degrees and partly made by its cut (at its ten frames a second the cuts
    come a frame late: 47 and 116 degrees round; at sixty, 28 and 109), and
    draws strips of both (`shield_turn_NN`, `shield_round_NN`: run it at
    `--fixed-fps 30` for those).
- **His film comes up out of the page's light, and goes back into it**
  (`WhiteSky.page_blend`, `_page_bloom_up`, `SummonVideo`'s `blend`; `page_cut`:
  the before). The calling ended looking up the page's thread of light, and then
  the film was simply there, another place, cut to; and cut back from.
  - Over the last 0.8 s of the look up (`PAGE_BLOOM_IN`) the page's light floods
    the whole screen (`PAGE_BLOOM`, a cold white; a rect over everything, the
    film's bars going under it), the storm dying away with it.
  - `SummonVideo.play(parent, id, blend)`: `blend` is `{colour, in, out, after}`
    (`DuelScreen` passes a film's `spec.film_summon_blend`; empty everywhere
    else, so every other Summon's film is cut to as before). It lays `colour`
    under the film; the film's picture and sound come up over `in` (0.9 s) once
    it's ready (the apps' player by `set_opacity`/`set_volume`, as the opening
    movie fades; the Theora one by its alpha and volume); its last `out` (0.5 s)
    goes back to the colour; play() returns, and the colour clears over `after`
    (0.8 s) off whatever the game is showing by then, which is the arrival: the
    film ends on a column of light and the arrival begins with one. A tap goes
    to the colour in 0.25 s (`SKIP_FADE`).
  - The game's own flood is put away the moment the film has laid the same
    colour under itself (`_duel`'s `clip_on`). If the film never starts, it
    clears when the arrival begins without it. With Summon videos Off there's no
    flood.
- **A wide of the board cut in on the calling, a second before the film**
  (found drawing the above; fixed under Gary's rule). The calling is five seconds
  in shots that are moved, not cut to, so `_duel`'s idle wide (3.8 s after the
  last cut) fired 0.7 s after the page took fire, over the look up the light.
  None while the page is being called now (`_calling_page`); the test fails if
  one does (`wides_in_calling`).
- Tests: `white_sky_test` (both cards) passes at 10 and at 60 frames a second;
  strips of the turns and stills of the flood, the film coming up and the light
  clearing drawn in gl_compatibility (`... duel keys small summon fast=4 blend
  only=blend_`: "blend" leaves two seconds of the film to play and draws through it).

## Gary's notes of 8 December (11:58): his arms as he stands, "Get back from him." after the blow

Gary: "Brams arms shake when player not moving / Get back from him still doesn't
work you were going to create that Bram has no totems out gets attacked by enemy
totem while protecting the baby from it then says get back and summons serpent or
hour glass".

Both were in the 7 December build (Mac and iPhone, stamped "7 Dec 2026, 11:13 GMT"
on the title screen and the pause menu; checked in its pack: `shield_first`,
`clear_still`, `_shield_gather` are in it). What he describes is the build before
it to the letter, so the first thing asked of him is that date. Then what was
still wrong in the build of the 7th, and what his words asked for that it didn't do:

- **His arms, stood still in the snow.** A new probe, `tests/white_sky_idle_probe.tscn`,
  plays the whole memory as a player who stops: he's left standing when the walk
  first becomes his, part way in, at the pick-up prompt, at each of the duel's three
  asks and twice on the walk out, and his arms' and trunk's bones are noted every
  frame as drawn, at 60 and at 120 frames a second. With the fixes of the 7th off
  (`before`) his left hand went one way and back 153 times in 20 s of standing on
  the walk in, up to 10 cm a frame: the shake Gary names. With them on, nothing
  shook, but twice in the walk in both hands jumped 3.5 to 4.5 cm in one frame: as
  he looks up at the tear (an action, so his arms are let go of over 0.3 s) the
  turn that keeps a hand off his coat, held since the 7th, was drawn whole until
  his arms were let go and then not at all, and laid back on whole when the look
  up ended. It's reckoned at its full size now and drawn as much as the arm is
  drawn in, so it goes and comes with it (`Figure3D.clear_fades`, `_keep_clear_still`;
  HandEase drops what's held once an arm is let go). The biggest step left is the
  look up's own first frame (1.7 cm, both hands, the clip's start); standing at the
  prompt, the asks and on the walk out: none. Everyone on `BodyClear`'s list gains
  by it (any gesture begun or ended standing).
- **"Get back from him." after the blow** (`WhiteSky.charge_after_blow`,
  `_shield_warn`). On the 7th it was shouted as the Warg gathered itself, before it
  had come. His words put it after: attacked while he shields the child, then he
  says it, then the Totem is called. The Warg gathers and springs with nothing
  said; he takes it on his back; straightening, "Not yet. Not yet."; then the cut
  over his shoulder on the child's side, lower and nearer than the gather's shot,
  the bundle in the foot of the picture, the Warg across the Circle with a growl
  low in its throat (`cry_hound`), his eyes on it: "Get back from him.", the
  lens creeping in (not the camera: he's 1.3 m from it, and a 2% move towards
  the Warg slid him out of the picture, `WARN_LENS_IN`); then the wide, his hand comes up with the card he draws,
  and the player calls. 2.1 s longer before the first move (his two takes are
  3.6 s and 1.5 s). `white_sky_test` fails if the line isn't said after the blow
  or comes after the call is asked for (`line_early`: as on the 7th); the lines'
  order is `BEAT_LINES`' own again (`beat_order`). The script and the critic's
  decisions file say the same; the voice sheet's numbers don't move.
- Tests: `white_sky_test` (both cards, `oldboard`, `line_early`), the play probe,
  `still_shake_probe` (standing: 0 or 1 frames over, as on the 7th; `nofade`: the
  before) all pass. Stills of the new beat drawn in gl_compatibility
  (`... duel keys small only=shield_warn max=19`).

## Gary's answers to the critic (7 December, 10:21)

Gary: "10 yes - 11-13 fine - 14-16 add to todo list 20 no 21 yes 22 yes 23
illcheck 25 ill look - questons 1 - mostly 2 i can make in elevenlabs - push to
github". The numbers are `docs/critic/reviews/2026-12-07.md`'s.

- **10, yes:** Solmaris's offer on screen says what her take says, "Ashford will
  stand again by the next new moon" (`solhaven/films.gd`; the voice sheet written
  again, `tools/vo_sheet.py`; `v3_chapter1.md` already had it).
- **21, yes: the child in the Warg's gather shot from its first frame.** From 1.8 m
  back and 0.85 out, the bundle was behind his back until the shot's push (12% of
  the way to what it looks at) carried the lens past his shoulder. Nearer and
  further out to the child's side now, pushing in less (`SHIELD_GATHER`,
  `SHIELD_GATHER_PUSH`), and the clutch that brings the bundle round is made on the
  cut instead of over the shot's first fifth of a second (`_clutch(on_cut)`;
  `white_sky_test` checks `clutched_on_cut`).
- **22, yes: the flash's breaking Totem is the Loomwarden** (`_flashes_run`,
  `flash_loom`; false is the Serpent): the Totem that stood on his side until that
  night, so it says why his side of the Circle is empty, and the Weft Serpent he
  draws isn't one just seen die. The script's flashes say the same.
- **14 to 16, on Still to Make:** Solmaris's first line (0402, in ElevenLabs now:
  her other eight are HeyGen's "Calm Chloe", so the closest voice, or all nine
  remade), Bram's 0024 (straight after 0023, same voice and settings) and the
  Herald breaking off mid-name ("Pyreholt, for—", `herald_stop`, Claude places
  it), each in its place in the game order with its words ready to paste.
- **11 to 13 not needed, 20 no** (the critic's decisions, "Turned down"); **23 and
  25** Gary checks on the Mac himself. The re-records 1 to 6 weren't answered: on
  the decisions file's "Waiting on Gary".

## Gary's notes of 7 December (02:00): the glitch before the pick-up, the Warg at the child, the shaking hand

Gary: "Bram body glitches before you press something to pick up the baby / Get
back from him is at a random spot and makes no sense why don't we have him have
no totems and so the enemy's totem goes to attack the baby and Bram shields him
and takes the blow then he draws the serpent or hour glass / Players hand also
shakes when not moving / Also check with the critics does the audio sound right".

- **The shaking hand** (everyone with their arms drawn in, Player A first). Measured
  by a new probe, `tests/still_shake_probe.tscn` (each model standing, every bone
  every frame as drawn; a shake is a bone turning one way and back from one frame to
  the next). Player A's right hand kicked on 89 of 178 frames, Bram's left on 103,
  Tam's on 96 (up to 56 degrees). Four causes, all in `Figure3D`'s hand corrections:
  the standing wrist's search (`_wrist_room`, every sixth frame) rolled the forearm
  with each try and never put it back (`wrist_room_keeps_fore`); the push that keeps
  a hand out of its clothes came and went as they breathed, and changed which way it
  pushed from frame to frame (`clear_still`: standing, it's held and eased, two
  easings in a row; walking it's eased quickly, `clear_walk_eased`); the forearm's
  turn in was the best of 37 tries 2.5 degrees apart (`arm_turn_exact`: worked out
  exactly, and as Bram stopped walking his arm rolled 90 degrees in a frame, from
  one side to the other: it keeps its side now, `FORE_STAY`, `FORE_RATE`); and the
  standing wrist was taken back at once when its room went (`wrist_back_eased`,
  `WRIST_BACK`). Standing, frames of 178 with a hand kicking, before and now: Player
  A 90 and 0, Bram (coat) 104 and 1, Bram 96 and 3, Hob 96 and 1, Tam 94 and 14 (at
  under a third of a degree), Corin 97 and 0, Nell 90 and 0; and their hands no
  longer flick as they walk.
- **Bram before the pick-up**: a new probe, `tests/white_sky_body_probe.tscn`, plays
  the memory to the prompt and watches his whole body. Walking down the crater wall
  his right arm rolled 90 degrees and back a dozen times (the arm's turn, above),
  his feet snapped up to 35 degrees as each pointed down (`SlopeFeet` measured the
  slope from ankle to toe and dropped it when they came within 2 cm across: a step
  ahead of the ankle now, `SLOPE_STEP`), his knees kicked 10 to 16 cm at full
  stretch reaching down the slope (a soft reach now, `SOFT_FROM`), and at the bottom
  he was turned square to the child on the spot in a quarter of a second, a leg flung
  out and an arm swinging over the bundle. His way down curves in to his place now
  (`WhiteSky.approach_curved`, `APPROACH_BACK`), facing the way he goes, so he comes
  to it square on and stops. All `SlopeFeet.steady`. Stills: the walk down and the
  arrival drawn in `gl_compatibility` (`white_sky_body_probe -- stills=<dir>`).
- **The Warg at the child** (`WhiteSkyDuel.shield_first`; the script's "Changes, 7
  December"): nothing of Bram's stands as the duel cuts in, the Unspent Hour his
  last card. The Warg's first charge is at him (`target: life`): "Get back from
  him." as it gathers, seen over his shoulder (`_shield_gather`, `SHIELD_GATHER`);
  as it springs, the cut to out at his side, his back turned to it at the cut and
  curled over the child (`SHIELD_CURL`), the Warg across the picture at his back,
  slowed; its jaws at his back (the field's new `life_at`: his Life's blows land on
  him); the punch, the snow off him, a step on (`_shield_lands`); behind him again,
  faced round, straightening: "Not yet. Not yet." (`_shield_back`). He draws the Weft
  Serpent as his turn comes, shown coming into his hand from his deck's side with a
  flash (`draw_shown`, `DRAW_AFTER`, `DRAW_SECS`; the Last Page's draw the same),
  and the player calls either. The pack answers on his Totem (the Warg's charge,
  which it holds) and past it on him (the Veilfox's Mirage, seen over his shoulder),
  and that blow puts him on his knee (`_bram_downed`). His face is never in it: he's
  turned at the cuts. `tests/white_sky_play_probe` plays both choices (`-- old` the
  board before); `white_sky_test` checks the shield was taken and filmed, both draws
  shown, the four blows staged, and his lines in their new order
  (`WhiteSky.beat_order`); `oldboard` is the before.
- **The voices** (`tools/vo_review.py`, new): every recording the game plays, heard
  by a speech model (faster-whisper) against its words, with its pace, pauses,
  pitch and loudness against the speaker's own, how much is voiced, and its
  stressed words: `docs/audio-checks/vo_review.md`. The critic's review of them is
  `docs/critic/reviews/2026-12-07.md`. Nine recordings in `assets/audio/vo` are
  said by nothing now (listed at its end).
- **The critic's catches, fixed under Gary's glitch rule** (its 7, 8, 9, 17, 18, 19,
  24): the Herald's two names levelled to his other lines (`herald_03` was 13.5 dB
  under, `herald_09` 10; now within a dB of the rest, peaks under -1.3 dBTP), and
  Morrowen's four lost-duel lines the same (2 to 5.5 dB under; "No. That isn't how
  it went." touched full scale); the Herald's film (`StoryFilm` "herald", when Gary
  makes it) has each shot as long as its line (her_06 17.5 s, her_07 9, her_11 23;
  the in-game Herald already waits for each line); the shield's pose: curled over,
  the child had stayed where it was and gone into him, and his free hand, reaching
  for its place, was clamped on the back of his head. The child goes down with his
  chest now (`_carry_child`, as on his knee), his hand over it, and its mark lights
  his coat from under him (`SHIELD_GLOW`); the shot after holds on him until "Not
  yet. Not yet." has been said (it cut to the wide half way), from lower and a step
  wider so he's seen straightening against the pack; two out-of-date notes tidied.

## The rest of the critics' suggestions for the opening (6 December, late morning)

Gary, 10:51: "update with anything the critics suggested that isnt done yet".
Everything open in `docs/critic/reviews/2026-12-06.md` and `2026-12-06b.md`,
except 13 (the note's ownership paragraph stays: Gary), 14 (a line in his own
opening film, his to re-cut) and 7 (the attic waking kept as it is). Each has
a static switch, so the before can be drawn beside the after.

- **5, the child seen from the rim**: the child's light (shaft and motes) is
  let down to `BEACON_LOOK` for the look down from the rim
  (`beacon_low_for_look`, `_beacon_k`), up again over the walk down.
- **6, the bowl as black glass, one light**: three things. The child's motes
  were drawn half a metre across: without `billboard_keep_scale` a
  particle's scale is lost in the billboarding, so its 2.5 to 6% scale did
  nothing. They keep their scale now, 5 to 11 cm (`BEACON_MOTE_SCALE`).
  The breath, the impact sparks and some others are drawn at their quads'
  sizes the same way and were left, as Gary has seen them. The snow kicked
  up at his feet is no longer kicked on the glass (it was lit by the child's
  light as soft white balls). The bowl's floor: the glass's edge was broken
  by the fine grain, which salted its walls with flecks (the "gravel"); it's
  a slow wavy edge now (`ShardSet.GROUND`'s `glass_wavy`, `glass_out`,
  `glass_in`), flat and darker (`glass_flat`, `glass_grain`). The pale sheet
  with a straight edge was the moon's shine on the glass, cut by the rim's
  shadow (found in `white_sky_look bowl bowlwhy`, which takes things away
  one at a time); polished to 0.05 (`glass_rough`) the shine is a small
  point and the floor dark round it.
- **15, the pick-up**: from low at his right side, a little behind
  (`WhiteSky.lift_cam`, `LIFT_CAM`, `lift_side`); the camera stays there
  through the lift, its eye going up with the bundle to his chest
  (`LIFT_LOOK_UP`, so he isn't cut off at the shoulders as he stands), and
  rises to the held shot only as he stands (`lift_low`).
- **9, the rim's eyes**: four pairs, narrow, a dull amber, each opening as a
  blink does (`RIM_EYES`, `RIM_EYES_COL`, `RIM_EYES_SQUINT`, `_eye_pair`'s
  `wake`).
- **10, the walk hint** rises clear of Morrowen's line and name while both
  are up (`_hint_clear_of_line`); white_sky_test measures any overlap.
- **11 and 12, the attic**: the memory's bars stay on through the waking and
  lift as the walk is given (`AshfordP1.bars_till_walk`); the phone's words
  are "(Drag anywhere, or tap the floor, to walk.)".
- **20, Orlanthe's pages**: added light, not blended paper (PageSwirl's
  shader). Added over the dark sky that alone looked all but the same, so
  the leaf is warmer and brighter in its middle and fades out well before
  its edges (`PageSwirl.pages_glow`, the shader's `light_k`): a glow with
  gold writing in it. `white_sky_look pages` draws them close, before and
  after.
- **21, the hooded figure's end**: its cards are held 0.8 m in front of its
  face, at its face's height, so from in front (low or high) they always
  covered the hood; its close is from well round to its side now, 66 degrees
  off its front (`FIN_ON_HUNTER`), where the hood shows beside the fan.
  The gold all over its robe was its five cards' own warm light as they
  caught: a quarter as strong now, reaching only round them
  (`Hunter.card_light_k`, `FIN_CARD_LIGHT`). A cold white light from behind
  it on each side, none of it in the mist (`FIN_RIM`, `FIN_RIM_BACK`,
  `FIN_RIM_SIDE`). It sinks as it burns (`FIN_SINK`); the burning's line is
  in the world, so it's moved down with it (sunk without it, the line
  climbed twice as fast and it was all but gone half way through).
- **22, the small hand**: an infant's reach, just over his collar (`TINY_AT`).
- **24, the cards that can't be played**: lower and darker in his hand
  (`HAND_UNLIT_UP`, `HAND_UNLIT`).
- **25, the light round him at the end**: the round glow in the air was the
  child's mark light (`MarkGlow`, raised to 2.6 over 3.4 m as the mark
  answers) lit up in the mist, with the halo over his chest. It puts none
  of itself in the mist now and is warmer (`MARK_GLOW_WARM`); the halo is a
  fifth as bright (`MARK_HALO_ON_HIM`); the card's and his mark's lights
  likewise (`card_light_on_him`, `CARD_FOG`, `CARD_LIGHT_REACH`).
- **26, "Get back from him."**: a step further out to his side, the lens a
  little wider, the look further on towards the blow (`CHARGE_SIDE` 1.15,
  `CHARGE_LENS` 50, `CHARGE_LOOK` 0.6): more of the Circle, him and the
  bundle still in it. The Warg still isn't seen: it comes at the loom from
  straight beyond it. Places a step to his left and up over him were tried
  for one it's seen from (`charge_sees_warg`, `CHARGE_OUT`,
  `DuelField3D.blocked`): from a little over him the loom still hid it, and
  from high enough he and the child were out of the picture and the loom
  hid it anyway. Off; it needs the Warg to come round the loom (asked).
- **30, first light**: what's behind his hand is the bowl's black glass; it
  catches the dawn while the picture is on his hand (`dawn_behind_hand`,
  `DAWN_GLASS`, GROUND's `dawn_glass`), so the blur behind it is peach-grey.
  A warm light on it was tried first: on polished glass it lit nothing but a
  hard point of shine.
- **23** (the coat's snow, checked: on the shoulders and upper back, thinning
  down the skirt) and **16, 29** (stills) needed nothing more.

The critic's check of all this (`docs/critic/reviews/2026-12-06c.md`): ready
to sign off. Three side effects of the fixes, fixed under Gary's glitch rule:

- **31, first light opened on black**: the glass went back to black as the
  picture left his hand, and the walk out began facing a black slope under a
  peach sky. The dawn stays in the glass now, a little of it
  (`DAWN_GLASS_OUT`), more up the bowl's sides (GROUND's `dawn_rim`); the
  snow's edge on the glass is crisper (`glass_in` 0.8, `glass_wobble` 0.8),
  where from the floor it hung like a cloud.
- **The moon's shine on the glass** was a bright white ball by his knee at
  0.05 rough; 0.09, and a little less shine (`glass_spec` 0.18).
- **34, the hooded figure went silver** in the Last Page's light: its cloth
  is darkened for its end (the cloak shader's `shade_k`, `FIN_SHADE`, back to
  1 when it stands whole on the rim), and the light behind it is further
  behind and fainter (`FIN_RIM_BACK` 1.5, `FIN_RIM_SIDE` 0.55, `FIN_RIM_E` 5).
- white_sky_test takes `only=<word>` to draw only the named stills with that
  in their names.

The critic's new ideas (32 to 38) were polish for Gary's yes. Gary, 17:18:
"32 - yes, 33 - yes - 35 yes ... and push to github":

- **32, the pick-up a kneel, not a lunge**: down on one knee as in the duel
  (`Figure3D.kneel`'s `upright`, `lift_upright`), filmed from his right side
  a little ahead of him (`LIFT_CAM`), so the kneeling leg's shin lies away
  behind him (from a little behind, its boot came at the lens and read as a
  leg kicked out). Less bend was tried (`LIFT_STOOP`, `LIFT_LEAN_UP`): at 0.7
  of the stoop his hands stopped 17 to 28 cm short of the bundle (measured in
  `white_sky_peek lift side`), so the bend that reaches it is kept. A soft
  shadow under him and the child on the glass from when he reaches it until
  first light (`lift_shadow`, `_lay_lift_shadow`).
- **33, the bundle in its wool**: the model came from the 3D tool marked as
  metal (metallic 1 over a map) with glossy patches in its roughness map, so
  the child's cold light shone off it like steel. Wool now: no metal, no
  shine maps, fully rough (`wool_bundle`, `WOOL_SHINE`). The snow on it is a
  fine dusting spread across it, not a row of lumps (`snow_dusting`,
  `DUST_LUMPS`, `DUST_R`, `DUST_ACROSS`).
- **35, a halo round each page**: the page's quad drawn `PAGE_HALO` times as
  big, the page in its middle, a warm glow outside it falling to nothing at
  the quad's edge and filling in under the page's soft edge
  (`PAGE_HALO_K`; the shader's `halo`, `halo_k`).

The critic's short check of these (its review's section 6): 32 and 33
landed. Its 39 and 40, fixed:

- **39, a card behind his head**: from the pick-up's new place, a card
  standing on the far slope sat right behind his head as he rose, its glow
  at his brow. A landed card that lines up behind his head from where the
  camera is now fades out, within `HEAD_CLEAR` degrees of it (`head_clear`,
  in `_clear_lens`, with the cards at the lens).
- **40, the pages' halo**: it held level and then ended, a frame round the
  page; it dies away from the page's edge at once now, no band.

Gary, 19:22: "26 - b37 no 38 - a machine that can draw it?". **26 (b)**:
"Get back from him." is said as the Warg gathers itself for its second
charge, over the shot of it coming (`charge_line_early`,
`CHARGE_EARLY_AFTER`, counted in `_beat_attack`), then the cut over his
shoulder to the loom taking the blow as before; white_sky_test fails if it
isn't. 37 turned down. 38: the attic still is waiting on a machine that can
draw the attic (this one runs out of memory there).

## The sign-off review of the opening (6 December), and what was fixed straight away

Gary, 5 December, 23:54: "have the critics go through the prologue up to
player waking up in the bed ... one last real in depth time before i sign
off on that bit". The playtest bot played the opening, the White Sky, the
waking and the skip (`/tmp/playtest/prologue_final`, all passed); 164 stills
of the whole White Sky were drawn in the Mac's look, with frames of the
opening movie; the critic's review is `docs/critic/reviews/2026-12-06.md`.
Its catches in work Gary had already said yes to, fixed without asking:

- **A fallen card at the camera's feet** (its 8): in the look up at the
  hunter on the rim, a card that had come down a step from the camera lay
  across the foot of the picture as a slab of green light. A probe found two
  standing 1.6 m from it through that whole shot, and one 1.0 m from it at
  the duel's lead-in. Fallen cards and their pools now fade out as the
  camera comes within 2.6 m (gone by 1.7), and back as it leaves
  (`WhiteSky._clear_lens`, `LENS_CLEAR`).
- **Square teeth at the edge of the snow on Bram** (its 3; his shoulder in
  the close of him with the child, and blocks in his hair at first light):
  the snow's big patches came from a noise over his texture's map, which is
  cut into pieces, so the edge jumped at every seam. The patches are
  measured on him at rest now, baked into how much he faces the sky
  (`ShardSet.SNOW_PATCH_K`, `_snow_patch`); the map's noise is only the fine
  grain, at a third of its weight. Checked in `white_sky_look`'s `close`.

Gary's answers (6 December, morning: "fixes- 1 yes 4 update so its current 17
yes 18 yes 19 yes - questions 1 only the mark 2 a quiet line 3 no just dont
want anyone trying to copy my idea - push to github"), all built:

- **1, his decision before the deed**: "Write it in my name, then." is said on
  his knee straight after "The child is owed.", the picture back on him in
  her price's framing (`WhiteSky._decide`, `decide_before_sign`); then the
  hold; then "You'll not have him." as he rises (`_move_line` no longer says
  it after). His take is a quiet line, used as it is. white_sky_test checks
  it comes before the player signs.
- **17, a signature with no letter in it** (`NameSign.NAME`): one tall
  leaning stroke, three falling humps, the line swept back under it. The
  card as it's held and the page at first light both draw it.
- **19, his hand at first light**: a probe found the child's bundle lying
  across his chest with its right end 7 cm off the look from his eye to his
  hand. The hand is held out in front of him now, lower and further ahead
  (`LOOK_AT_HAND`, `LOOK_ELBOW`, `LOOK_FOREARM`), the camera a little out
  from his eye (`LOOK_CAM`), lens 28 (`SIGNED_HAND_LENS`): the bundle is out
  of the picture. Checked in `white_sky_look first`.
- **18, the Hour's face** (Gary: "18 yes"): clean in its close-up. The ladder
  of pale diamonds by the mouth was the far side of the upper bulb and the
  mouth's hollow behind it, seen through the see-through face (drawing the
  glass in order didn't change it, and was taken out). For the close-up
  only, a depth-only copy of the upper bulb is drawn first
  (`DuelField3D.hour_face_clean`, `HOUR_DEPTH`, the snow's Hours alone), so
  nothing behind the face is drawn over it; it's taken off after
  `HOUR_FACE_HOLD` (`WhiteSky.hour_face_clean`). Checked in
  `tests/hour_face_peek.tscn` and the White Sky's stills.
  Found on the way, and fixed (Gary's yes on 4 December, review 4's 4): the
  snow's sheen on the glass (the edge light and the wings' veins) had never
  been drawn while the Hour stood on the Circle; the tint's copy of its
  material had the rim of light as its next pass in place of the sheen
  (`DuelField3D._hour_sheen_on`). Its cold edge light then washed the warm
  sand out of the lower bulb (the critic's follow-up, 28): in the lower bulb
  (below `low_y` in the model's own units) the edge is the sand's colour and
  fainter now (HOUR_SHEEN's `sand_col`, `low_k`).
- The critic's follow-up (`docs/critic/reviews/2026-12-06b.md`): 1, 4, 17
  and 19 landed; sign the opening off now with 18 to follow (since fixed). Its 27 (the
  script's "damp with the nightmare", against Gary's "only the mark") and 28
  done the same morning.
- **4**: `docs/script/v7_prologue.md` is current for the opening (its
  "Changes, 6 December 2026").
- Questions: the hero hasn't dreamt Bram's night (only the mark); the
  ownership paragraph on the opening note stays. In `docs/critic/decisions.md`.

## The critic's fifth review (4 December, afternoon), and what was fixed straight away

`docs/critic/reviews/2026-12-04b.md`, on `/tmp/playtest/all4` (all 23 parts
passed) and the stills listed in its `runs/NOTES.md`. Its catches in work
Gary had already said yes to, fixed without asking:

- A jagged band across the glass Hour's upper bulb in the face's close-up:
  the wing mark (`tools/glb_wing_mask.py`) reached the back of the bulbs,
  which are 0.2 out from the axis; it starts at 0.24 now. And the glass takes
  no shadow (`disable_receive_shadows`): the shadow map's steps showed on it
  close to.
- The crowns read as biscuits (a noise picture over every face): bright
  metal now, a few worn and a few dark with soot, the top coin of each stack
  showing a struck crown. Bram's mark wasn't seen: it glows on his hand now,
  as at first light (`CROWNS_MARK_EMBER`). (Turned flat, back up, his arm
  couldn't get his hand down to the stacks: he pushes with its side, as
  before.)
- `tests/summon_blow_shot` asked for the hand to go down for every Summon;
  the screen puts it aside only for a Summon with a blow of its own, and
  Dawnmane has none yet.
- `story_duels_test`'s "normal" really plays at Normal now
  (`debug_autoplay_speed`; the autoplay ran everything at 20).
- `white_sky_test` asked for Morrowen's line at the bowl in "duel", which
  starts after the bowl.

Its 13 suggestions and three questions wait for Gary.

## Gary's "put 17 in" (4 December, 16:36)

Review 4's 17, turned down this morning, now in: the longer story duels
tuned by the long tail, against each of the four starting decks, and a
clock for each from its own story. It also answers the fifth review's
biggest finding (its 11: "the deck chosen in the shelter decides the side
stories"), by setting each duel's Life by the player's starting deck. The
band for the sworn side duels is still its question 1; they're held in the
optional duels' (40 to 60% for a player, the test's 35 to 55).

- **The clocks** (`DuelGame.clock_bonus`, `clock_rings`, `_clock_turn`;
  story_rules `clock` = {from, step, name, sound}; the screen floats
  "<name>: every blow +N" over the field with its sound, and the rival's
  `clock` remark the first time it sounds): from the turn given, as each
  round begins, it sounds, and every Totem on both sides hits 10 harder for
  each time it has. Wren: **Lanterns**, the Sun Guard coming down the alley
  (14th turn); the Sergeant: **High Water** under the dyers' bridge (14th);
  Fen: the Sun Guard's **Whistles** (14th); Pip: **the Soup Bell** (14th); the
  Captain: **Noon**, the yard's bell (12th). Each one's words go on the end
  of its rule's (`SolhavenSide._rule`, `_story_rules`, `CLOCKS`;
  `Duels.WREN_CLOCK`), and its remark is in the master scripts. Bram's
  lesson has none: Old Hand ends it in time on its own.
- **Life by starting deck** (`SolhavenSide.BY_DECK`, `lives_for`;
  `Duels.WREN_LIVES`): [the player's, the rival's], read from `Game.starter`.
- **`tests/tail_sim`** (new) measures it: each duel set up as the screen
  sets it up, against each starting deck, with the win rate, the turns'
  middle, ninth in ten and longest, and how many run past 25. `grid=` tries
  Life pairs in one go; `life=`, `lives=`, `diff=`, `noclock` too.

  Now, 200 games a deck, a new player's plain play (Mercenary, Ferryman,
  Scrivener, Mummer):

  | Duel | Wins by deck | Middle | Nine in ten by | Past 25 |
  |---|---|---|---|---|
  | Wren | 66, 65, 71, 67% | 14 to 17 | 22 | 1% or less |
  | The Sergeant | 44, 40, 49, 40% | 16 to 18 | 24 | 0 to 6% |
  | Fen | 45, 47, 49, 45% | 13 to 18 | 22 | 1% or less |
  | Pip | 45, 49, 48, 48% | 15 to 19 | 23 | 1% or less |
  | The Captain | 42, 47, 43, 39% | 14 to 17 | 24 | 0 to 5% |

  Before: Wren 56 to 87% by deck; the Captain 26 to 53%, Fen 25 to 62%, Pip
  26 to 59%; one Sergeant's duel in six past 25 turns, the Captain's up to
  48 turns.
- **Tests**: `story_rules_test` checks the clock (nothing before its turn,
  10 more a round, both sides) and plays 120 whole duels under Discipline
  with Noon; `side_quests_test` checks each wager's duel has its rule and its
  clock.

## The cellar finished: the rest of the critic's fourth review, 10 (4 December, afternoon)

Gary, in a second session (10:20): "apply all the points the critics
mentioned". Everything but 17 was already in (below); 17 stays turned down
until he says otherwise. What was left of 10, "the cellar's finish", went in:

- **The walls in courses** (`stone.gdshader`'s new `coursed`, `mortar_m`,
  `rough`; walls only, the floor keeps its flags): rows `course` high, each
  stone `block` wide give or take, every row's joints staggered from the
  last, each stone's edge a little ragged and its face rough, the mortar a
  centimetre. The cellar's are 15 cm courses of 27 cm stones (`InnRooms.cellar`).
  It was Voronoi cells, "crazy paving".
- **The marked timber** (`AshfordNight.cellar`): five uprights in a dark,
  grained brown, each a shade of its own (`wood.gdshader`'s new `bump_k`, the
  grain cut into the face, and `grain_k`, how fine it runs; 0 and 1
  everywhere else, so nothing else changes); the marks' cuts with a normal
  map (`_mark_cut_normal`), so their walls catch the lamp before they glow,
  and their fresh-wood lip a little paler.
- **The satchel** soft: `_soft_box` takes `slump` (its belly bulging low and
  out, its top drawn in and sagging between its corners, its sides creased)
  and the leather's creases deeper.
- **The shirt** as linen: a weave in the cloth, a fold across it, a sleeve's
  end over the side with its cuff, a collar band with its points turned down,
  two bone buttons (a first try with three dark buttons and the points up
  looked back from the bench like a face).

Checked: `after_midnight_shot ... cellar` stills (gl_compatibility) through
the packing, the marks' breath and the choice; the playtest bot whole.
Fixed on the way: `tests/story_rules_test` asked v7's Run to Ground the v3
question (the weakest first) and failed three checks; it asks
`run_to_ground_v3` now.

## Gary's "yes to all apart from 17" (4 December, 10:08)

To the critic's fourth review. 17 (tuning by the long tail, a "Noon" clock
for the Captain) is turned down (`docs/critic/decisions.md`). His answers to
its question: the glass Hour's face is seen, and its sand runs the wrong way,
rising, as it does.

- **4, the glass Hour in the snow** (`DuelField3D._hour_glass`, `HOUR_SHEEN`,
  `_hour_bulb`; in the White Sky only, the daylight look as it was): a
  cool-white light round its edge; its wings a little less see-through, their
  veins drawn pale blue-white from its glow map; a small warm light, the
  sand's, in its lower bulb. Its model doesn't tell wings from glass (one
  mesh, one material), so `tools/glb_wing_mask.py` marks the wings in it, in
  the vertex colour's alpha (by where they are: out from the glass's upright
  axis and behind it, so not the arms or the face). Run it again on any new
  Hour model.
- **5, its face** (`WhiteSky._hour_face`): as Bram says "Buy me some time.",
  the picture cuts close to the child's face in the glass of the upper bulb,
  three-quarters on, the stars behind it, Bram out of it.
- **6, first light** (`PAGE_NAME_DARK`): his name goes to ink while the page
  is still on his hand in the picture (it was still dying as the page went
  to his coat); if he's walked on before, it goes quickly first. The test's
  "mark light" still was timed from the duel's end and caught an empty sky;
  the mark's own stills are `answer_a` to `answer_c`.
- **7, 13**: Bram's Essence lines true and building: "You get one more every
  turn, and it fills fresh each time. No sense hoarding it." / "Tonight you
  learn to wait. Essence you keep back on your turn is still there on theirs,
  to answer with."; "on ten and it still bites"; Essence first in the list of
  what each card is for; the Ascension memory in two boxes, without "half its
  Life".
- **14, the Mummer**: the fourth class deck (Veilwild's) is the Mummer, "Tricks
  and dreams and nothing anyone can pin down."; "Unsworn" is the hero's
  title alone. Bram's line after it was "I named this deck forty years before
  it did", which needed the old name; it's "I heard that word long before it
  did" now, the same thread.
- **15, Old Hand** (`DuelGame._rule_old_hand`, `Prologue.OLD_HAND`): Bram's
  lesson has a rule. Every blow his Totems land on one of the player's that
  isn't on Guard costs the player 10 Life as well, drawn as a blow going on
  into their Life; his line the first time ("Felt that? What lands on them
  lands on you. Guard what you can't afford to lose."). His Life and the
  player's set by deck (`BRAM_LIFE`, `PLAYER_LIFE`, `BRAM_STRENGTH`):
  `tests/fire_sim`, 300 games a deck, the player wins 55 to 62%, median 14 to
  16 turns, nine in ten done by 20 to 22, and his blows reach the player 5 to
  11 times a duel (it never moved before).
- **16**: a card in any memory is named by its name before the comma
  (`DuelTutor.short_names`): "That Thalassa's a Demigod".
- **11, the crowns paid** (`AshfordNight._crowns_flash`): a worn leather
  purse; the crowns in stacks of coins, the gold dark with soot; an Ironvault
  page under red wax pressed with a coin crossed with a key; Bram's hand,
  younger, his fresh mark on it, pushing the stacks across, and Aurex
  Sterne's, a gold signet on it, pressing the seal. Only hands and sleeves are
  seen. Gary's merchant model stands in for Aurex until he makes him.
- **12**: Krell's ledger is in her left hand, open on her palm, not hanging in
  the air.
- **21**: the stills and runs it asked for are this round's playtest.

## The critic's fourth review (4 December), and what was fixed straight away

`docs/critic/reviews/2026-12-04.md`, on `/tmp/playtest/all3` (every part
passed) and stills of everything its third review asked to see. All 28 of
review 3's points went in. Its catches that were glitches in work Gary had
already said yes to were fixed without asking:

- **1** Her seal still burned Orlanthe out: the charge's glow at her hands at
  a third (`SEAL_CHARGE_K`), its light 2.0 (`SEAL_FLASH`), the pillar behind
  her narrower and dimmer with its own light held to 1.5 (`DuelField3D.pillar`
  takes a `light` now), her own lamp 4.2 not 7.5 (`SEAL_LAMP`), and the cast's
  blink held down (`SEAL_CAST_LIGHT`, `_SPRITE`, `_WASH`, `_GLOW`).
- **2** The pages read as notepaper in the wides: the leaf fainter, its runes
  a gold-white light.
- **3** The White Sky's knockouts threw white diamonds past the lens: in film
  mode a Totem bursts as snow and fine light (`DuelField3D._snow_burst`). The
  seam and dashes on the snow in the phone's view: the duel mat's edge cast a
  shadow onto the snow 3 cm below it; it casts none now. And the dark squares
  by Bram's knee were his own boot prints: a multiply blend, white round each
  print, which the web's renderer (it scales colour down in its buffer) drew
  near black. `ShardSet.PRINT` is a soft premultiplied shadow now, with
  `depth` and `tint` as its settings.
- **8** The Great Lantern dark in the 3D after it's lit: its glass is lit
  from within (`great_lantern_lit`, `LANTERN_GLASS_E`), and the flame's glow
  in it brighter; its glass no longer shades the flame's own light.
- **9** Black blobs over the green at dawn were the burnt roofs' smoke, dark
  and unlit: pale thin wisps now; the char over the roofs darker from above.
- **10** Red squares on the cellar wall were the stairs: reddish blocks
  stepping up with nothing under them. Brown treads on two stringers now.
- **18** Words on words: floaters near one another stack upward
  (`DuelViews.float_text`); a Circle's rule and a god's word float up above
  the field (`NOTE_ABOVE_Y`), not across a Totem's plate; a card shown big
  moves clear of the rival's remark (`_clear_of_bark`).
- **19** A rival's plate showed his god's face: the face slot is the
  duellist's first letter ("The" skipped), the god's seal a small medallion
  at its edge.
- **20** The master scripts brought up to review 3's lines and the renames.

Its other suggestions (4 to 7, 11 to 17, 21) and its question wait for Gary.

## Gary's glass Unspent Hour (3 December, 22:20)

Gary's remake of the Unspent Hour as clear glass (`UnspentHour_Expanded.glb`,
Tripo3D: 110,000 vertices, 62 joints, 71 clips), with three pictures of the
look he wants (`docs/reference/unspent_hour/`: clear glass, a child's face in
the upper bulb, glass arms, pale veined wings, a little heap of bright sand in
the lower bulb).

- Readied as the others: `tools/glb_bake_turn.py`, `tools/glb_flatten_rig.py`,
  `tools/glb_rename_clips.py time_shield=guard`, `tools/split_creature.py`,
  `tools/glb_compact.py`; imported in the side project and the imports copied
  in (the `.import` files and their uids kept). A new glow map from its own
  colours (the glass at about half, the sand's specks and brightest
  highlights at full). It is no longer silvered: it came white.
- Drawn as glass in the duel (`DuelField3D._hour_glass`): Tripo marks it as
  glass (`KHR_materials_volume`), which Godot doesn't read, so it came in as
  white porcelain. Now see-through (`HOUR_ALPHA` 0.5, a depth pre-pass so its
  far side doesn't show through its near side), glossy (`HOUR_ROUGH` 0.08,
  `HOUR_SPECULAR`), a rim of light, both faces drawn (its wings are single
  sheets: from in front only their edges showed).
- The starlit sand still runs up through its neck, the wrong way, as its lore
  has it ("a glass spirit with the sand running the wrong way"), from the
  heap in the lower bulb: on the new rig's waist bone (`HOUR_NECK_BONE`
  bone_4, `HOUR_NECK`, `HOUR_NECK_R`). Gary's pictures show it falling; that
  is his to say.

## Gary's "Yes to all points - make the counts match - and rename" (3 December, 19:21)

To the critic's third review (`docs/critic/reviews/2026-12-03-3.md`): every
suggestion built, the counts made to match, the sound-alike names renamed.

- **Names**: the Ironvault banker Morne is **Caldus Sterne** (his father Aurex
  Sterne); Glyphmere's Aldrith is **Ulmeth, the Runeweaver**. Morrowen and
  Aldric stay (both recorded). The Herald's take that named Aldrith
  (`herald_09`) is cut to "Glyphmere: Magister Tobias Crane." until Gary
  records it with Ulmeth (voice 0177, on Still to Make). Speaker ids in the
  voice sheet (`morne`, `tamsin`, `corvin`) are unchanged.
- **The twenty-twos**: Bram's twenty-two marks, one for every roof; Krell
  holds notes on twenty-one, every roof but the inn's.
- **Duel lengths** (the critic's 21): every street and side duel tuned to 15
  to 20 turns (computer on both sides) by its starting Life (`life` in
  `SolhavenSide.DECKS`, `life_scale` in `SolhavenDuels`), measured with
  `tests/story_sim`; Bram's lesson on half Life both sides, and a Life of
  its own per element for Bram (`Prologue.BRAM_LIFE`, `life_scales`).
- **Bram's duel** (`scripts/story/white_sky.gd`):
  - 2: "Get back from him." plays over Bram (`_charge_shots`): close behind
    his shoulder on the child's side, the loom and the Warg past him; he draws
    the child in as he says it (`_clutch`), and the blow's landing shakes
    that shot instead of cutting away from it (`_on_him_until`).
  - 4: Orlanthe's arrival: the crystals' snow plumes thinned to a breath from
    her coming (`_plume_fade`, `PLUME_HER`); the seal's rings held down
    (`SEAL_GREAT_A`, `SEAL_SMALL_A`); the blow has two wides of its own ahead
    of `FIN_WIDE` (`BLOW_WIDE`): from well behind Bram's shoulder line and out
    to the side, 14 m off, so she stands whole and the fox breaks clear of
    her (`FIN_WIDE`'s flank wides always had Bram's face in them, so the
    close high one was taken). The pages glow less (`PAGE_GLOW` 1.15): at 2.1
    they burned out to cream cards.
  - 5: the flying pages are light (`PageSwirl`'s shader): runes, not ruled
    lines (`_lit_glyph`), see-through, the writing breathing and brightest
    face-on; the page at first light is an old vellum leaf, mottled, its
    edges worn ragged, a little bowed (`NameSign._paper`).
  - 6: the snow lumps on the bundle are taken off at first light
    (`_first_light`): a skipped night left them there.
  - 7: the child's mark answers his whisper at the knee: a small warm light
    by the mark (`MarkAnswer`, `MARK_ANSWER_*`) on its cheek and throat cloth.
- **That Day finished** (the critic's 13; `scripts/world/areas/ashford_night.gd`,
  `scripts/world/inn_rooms.gd`):
  - The packing: a soft-cornered leather satchel (`satchel()`, `_soft_box`,
    `_flap_mesh`) on a low bench by the steps (`BENCH_H`), the player
    kneeling upright at it (`PACK_LEAN` 0.4), the camera across the bench at
    their face (`PACK_CAM`); its flap thrown back towards them; Tam's loaf (Gary's festival loaf,
    small), a folded shirt, a flint and steel, the white card in a
    handkerchief. Each is tapped and the player's nearer hand goes to it and
    lifts it in (`_pack_one`); the card goes in under the coat. The
    objective counts: "Pack the satchel. (1 of 4)" (a key with a count,
    `"pack_satchel|1/4"`, `WorldCoach.text_for`). The flap comes down at the end.
  - The marks: twenty-two ward runes cut into the timber (`_mark_cut_tex`),
    always there, with their glow over them (`_mark_glow_tex`); a lantern on
    the cask's head lights the wood (`_hand_lamp`, That Day only). The last
    pressed, all twenty-two glow together for a breath (`_marks_breathe`).
    The player's mark is the one level with the lamp, the hand flat to it.
  - Bram cuts with a knife in his left hand (`_knife`, `_in_hand`); for the
    choice the two of them kneel turned to each other across the cask and its
    lamp, a two-shot from the room's side (`TALK_*`), Bram at a peg with his
    knife (`_whittle`); asked "Will they be all right?", the knife stops
    (`knife_stopped`).
  - The cellar's walls and floor laid close: the stone shader's new
    `mortar_w`, `bump_k`, `ao_min` (defaults as before elsewhere); the
    trapdoor five boards, two battens and an iron ring (the rug is gone).

## Gary's "apply all the critics suggestions" (3 December, 11:26)

Every open suggestion of the critic's first review (`docs/critic/reviews/2026-12-03.md`,
47 numbered; 1 and 3 were built that morning) is in, the "needs your say" ones as
the critic voted; what needs Gary (two recordings, his films, a glass Hour) is on
Still to Make. Settled lore and choices are in `docs/critic/decisions.md`. By number:

- **1** A note once, the first time Solhaven's reached ("That's the Prologue...
  tell Gary"), held till the first scene ends (`main.gd`, `World.held_notes`).
- **2** A Summon film that won't start in 4 s, or stops moving for 4 s, is let go
  (`summon_video.gd`). This also ends the headless White Sky's 11-minute wait.
- **4** "The Crooked Lantern / Bram's inn" caption as the player comes down to
  the taproom; Krell: "Start with the Crooked Lantern."
- **5, 11, 14, 18, 22, 25, 26, 27, 30, 32, 33, 36, 43** the script notes, word for
  word. Recorded lines kept their voices: "pilot" was cut out of Bram's 0022
  take (`/home/claude/work/cut_words.py`, at the quietest points, 12 ms
  crossfades; new id 5b7988cf) and "blood of the" out of the Herald's herald_21.
- **6-10** The Lantern Duel: about 450 words (was 791); stances and the Fate bands
  left for Bram's lesson (`"skip"` in the tutorial spec; `DuelTutor.lesson`
  returns without learning them); the stakes moved to Dask's duel (its spec's
  `tutorial.events.intro`); every instruction a bracket ("(Tap Splash, then the
  Cinderpup.)", repeated on each step of one bracket so the box stays); the
  second Rite box one line (`RITE_SHORT`); the last turn the player's: "You know
  the rest.", and Corin starts on 10 Life (`CORIN_LIFE`, spec `lives`) so either
  move wins; after the duel, one line per skill note, the mill directions gone,
  skills explained on the Deck page in the shelter (`pack_tour.gd`); Standing
  explained after Corin's yield, and one toast a person a moment (`world_hud.gd`).
  `lantern_tutorial_test` plays the free last turn.
- **12** `"say_leave": true` on an ask: the hero says the leave line when the
  questions run out (Tam's promise).
- **13, 15** "Nell Hayes" on her plate; "Forty years married...".
- **16** The player lights the Lantern: a `{"press": ...}` step in a film holds it
  on a still (`midnight_light.jpg`, Gary's frame at 4.4 s) for `CineOverlay.press`;
  the 3D midnight has the same press.
- **17** `Cine.note`: a bracketed note during a scene waits in `World.held_notes`
  (static, so it carries to the next area) until the player can move.
- **19** That Day: the bread, flint, shirt and white card tapped into the satchel
  (`_pack_satchel`), and the last Ward mark the player's, kneeling on the cask's
  other side (`MARK_MINE_*`); dawn: the player walks out onto the green from the
  inn's side (`_dawn_walk_out`), the villagers stepping back.
- **20** The one-answer choice is the hero's own line.
- **21** "Twenty-two marks. One for every roof in Ashford."
- **23** `AshfordVillage.char_roofs()`: three cottages' roofs charred from the
  eaves up (an overlay shader) with smoke, from dawn on; "No Roof Burns" film
  retitled "Nothing More Burns".
- **24** The gate and the crowns twenty years ago in the 3D Reckoning
  (`_crowns_flash`): a white memory, a trestle, stacks counted out, a page sealed.
- **28** One new memory of Bram a turn outside the Lantern Duel; the rest wait
  (`DuelTutor._later`, shown at the next turn's start).
- **29** Hale's test ends when his Guardian breaks (story rule `break_the_guard`).
- **31** Bram's reason to register: "From here you're either hunted, or you're entered."
- **34** "End of Chapter One" as the wagon leaves at dawn.
- **35** The ledger page held longer, Morne reads it (morne_09, to record).
- **37** Anselm: "Your Lantern Night was hers, once. Ellowen has it now."
- **38** "Don't. I'll find another way." now sends the player to walk to the lane
  off the square's east side (a way marker; hidden hub `dyers_bridge`).
- **39** Paying answers the purse can't cover are hidden, not greyed (`"hidden"`).
- **40** Mr Pell's note in the critic's words (the record now keeps a note's text).
- **41** Pip met again before the Trial: "Can't stop. Work."
- **42** A won side duel pays 5 Shards more than its quest, a lost one 5 fewer.
- **44** Wren on the wagon roof (0476 on the sheet since the evening's renames, to record).
- **45** Tamsin is Bess, Father Corvin is Father Aubrey, Tobin is Kit (on screen; ids unchanged).
- **46** The British spelling pass found only draught/realise/all right.
- **47** `tests/story_duels_test`: Tam's and Nell's games, Bram's lesson and the four
  side duels played out on the duel screen with their turn counts, now a bot part
  (`story_duels`). First counts: Tam 7, Nell 9, Bram's lesson 33, the Sergeant 44,
  Fen 34, Pip's runner 21, Hale's stand-in 33 (computer on both sides).

### The critic's third review (3 December, afternoon), and what was fixed straight away

`docs/critic/reviews/2026-12-03-3.md`, on the whole game played after the above
(`/tmp/playtest/all1`): 41 of review 1's 47 and 13 of review 2's 16 landed in
full. Its catches that were glitches in what Gary had already said yes to were
fixed without asking: its 1 (the fox across "The child is owed.": `_on_hunter`
looks from the hunter's other side when it stands out to its right), 3 (the
signature's opening read as a capital R: a lead-in and a tall narrow loop now),
11 (four notes still came mid-scene: Tam's letter, Corin's button, the Ledger
note, the writ, now `{"note": ...}` steps or `Cine.note`, said when the talk
or scene ends; a note held through a scene is said before the player's next tap,
`World.notes_now()` in `AshfordP1.use`, so the Unsworn note comes back at the
first thing packed), 17 (the stakes said again on every retry against Dask: an
event's line that teaches something learned isn't said again), 25 (Pip's duel
paid the same won or lost: a quest's sworn duel, `wager_<id>`, now decides it),
26 ("Tap" on a computer: `DuelTutor.said_here`), 28 (the master scripts brought
up to date). Its other suggestions wait for Gary.

## Gary's yes to all sixteen of the story critic's suggestions for Bram's duel (3 December, morning)

Gary, 10:24: "yes to all 16 points"; and to the critic's question whether
"Bram" is his real name: "lets have him do a signature that doesnt give away
what the name is". The review: `docs/critic/reviews/2026-12-03-2.md`. What
was built, by the review's numbers (all in `scripts/story/white_sky.gd`
unless said; each with a static switch off for the tests' before):

1. **Morrowen's price over Bram on his knee** (`_price_shot`, `price_on_him`):
   low behind him and out to his right, the hunter beyond his shoulder raising
   its cards, the lens creeping in through her whole line (12 s, 1.4 m nearer,
   6 degrees narrower), the child's mark lit up in his coat under it
   (`_mark_glow_to`). Then the hunter's claim as before, then the board for
   the hold.
2. **The hunter in plain view**: `HUNTER_AT` x 0 to 1.55, the gap between its
   Warg (`DuelField3D.RIVAL_X` 0) and its Veilfox (3.1). It was straight
   behind the Warg from every shot over Bram's shoulder. The two shots over
   his shoulder at it aim where it stands; its close shot as the light
   reaches it (`FIN_ON_HUNTER`) is taken from its side away from Orlanthe
   (from its left the camera stood in her robe).
3. **The blow seen landing** (`blow_wide`, `_flank_wide`): at the blow a cut
   to the wide from the Circle's flank she's turned towards, held
   `BLOW_WIDE_SECS` 1.2, then her seal as before.
4. **The child at the knee**: Gary's bundle lies with its head to Bram's left
   and its face up and forward, so from straight out at his left the camera
   saw the top of its cap. `TO_CHILD_CAM` is forward of him and higher now,
   looking down past his bowed head (the side of his face) into the child's;
   aimed just above the child (`TO_CHILD_LOOK` 0.12 from it towards his
   head), so the line sits under it; the mark's light and its patch come up
   as he speaks (`TO_CHILD_GLOW`, `TO_CHILD_MARK`). `tests/held_child_probe`
   takes the same shot.
5. **Pages of light** (`PageSwirl.lit_pages`, `PAGE_SHADER`, `_lit_paper`):
   parchment lit from within, bowed along its length, gold writing, fading
   edge-on. They were flat beige cards with black lines.
6. **Orlanthe pale, as in his film** (`_pale_orlanthe`, `pale_orlanthe`): on
   her copy of her materials only, her metal down to 15% (it gave back the
   night's blue and her gold lamp: the navy and mustard), her own colours
   glowing through her (0.32), her lamp warm white, a white light on her
   from the column.
7. **Her seal in runes**: `assets/art/fx/page_seal.png` (drawn by
   `tools/make_page_seal.py`: a ring of cut-letter runes, a second ring read
   the other way, a seven-pointed star),
   `DuelStrikeFX` texture "page_seal", `WhiteSky.SEAL_TEX`. It was the rune
   ring, a clock face of tick marks.
8. **Bram whole in the board view**: `BATTLE_WIDE(_L)` aimed 0.6 m under the
   snow, not 0.4 over it; his feet were under the film's bar.
9. **Clutter out**: in a film (`DuelField3D._in_film`, set by `film_mode`)
   no status badges, no status marks over the creatures (the Confused
   question marks, the Doomed eye) and no card lying face up on the floor
   under each Totem (a dark slab with its numbers at the Loomwarden's foot
   in the low shots); and the snow (`ShardSet.STREAK`) fades out within
   `near_fade` (0.5 to 1.8 m) of the lens, the lens layer fewer, smaller and
   fainter: they were big flat white discs.
10. **The signing alone, and a signature that hides the name**
    (`sign_alone`, `_sign_dim_to`, `_sink_others`): the world darkens under
    the card and the rest of his hand sinks away while it's held.
    `NameSign.NAME` is a ledger hand's signature now: a tall looped first
    stroke, hurried loops no letter can be read out of, a tall downstroke,
    the line swept back under (`NAME_WAS`: the "Bram" it was). The page in
    his hand at first light carries it too.
11. **The Hour like its card** (`DuelField3D._hour_glass`, `_hour_sand`,
    `hour_sand`): its colour picture and glow map silvered
    (`tools/silver_texture.py`; the glow map also holds its whole glass at
    half now, `GLOW_E0` 0.85), no metal, smooth; starlit sand rising through
    its neck the wrong way (its card's story), held on `bone_5`, drawn a
    glass's breadth nearer the camera so its own glass doesn't hide it. And
    the played painting flares white as it goes off his hand
    (`card_flare`), the Totem rising out of the call's light.
12. **"Buy me some time." and "Hold them off."**: cut from Gary's own takes
    in the silence after the first sentence (`tools/vo_master.py --lines`).
13. **"Get back from him." at the Warg's charge** (`BEAT_LINES` "charge",
    `CHARGE_BY`, `CHARGE_NTH`): the strike keeps its call alone.
14. Morrowen's last line: Gary's 0006 came the same morning, in.
15. The master script (`docs/script/v7_prologue.md`) and the debt notes
    (`docs/script/bram_debt.md`) say all of this.
16. The playtest's stills of the walk in, the walk out and the attic, and a
    run taking the Weft Serpent: in this run (`docs/handover/2026-12-03.md`).

## Gary's four sounds of 3 December, and what the playtest's stills of Bram's duel found

Gary sent, with "do the playtest just up to the attic ... does the battle look
ok": Bram's three calls in his duel (0623, 0624, 0625, on Still to Make since
2 December) and the hero's gasp as he wakes (`hero_gasp`).

- **The calls** (`tools/vo_master.py --lines`, each take heard word by word
  first by Whisper): his 0623 said "Hour" twice ("Hour... Hour... Stand."):
  the first is cut out in the silence before the second (at 1.37 s of his
  take), so the line keeps his own pause before "Stand". The two "Stand"
  takes came in loud and peaky: levelled by integrated loudness they lost 6 dB
  to the limiter over the whole word, so they're levelled by hand instead
  (+3.5 dB and +4.0 dB, at most 3.7 dB off the top of the shout), which puts
  the three calls' loudest moments within 2 dB of each other (momentary
  loudness -16.2, -15.5 and -14.5 LUFS). 0625 is as `vo_master` made it.
  His untouched takes: `assets/audio/source/vo/0623.mp3` to `0625.mp3`.
- **The gasp** (`tools/sfx_master.py`): 4.3 s once trimmed; the sharp breath
  0.2 s in, then a shaky breath out about 2.7 s later, under his heaving
  chest. `AshfordP1.JOLT_GASP` plays it as before (`mark_wake_test`: "the gasp
  1 time(s) (hero_gasp there: true)").
- **Imported without the editor's whole import** (none here; the Mac build's
  imports are borrowed): the five new files imported in a small project of
  their own at the same `res://` paths, and their `.import` files and imported
  files copied in.

Glitches found in the stills of Bram's duel (drawn in Forward+ on lavapipe,
`white_sky_test -- <dir> 2.0 duel keys`), all fixed:

- **The whole card, numbers and all, flew down onto the snow** as each Totem
  was called: `DuelScreen.fx_call`'s `_fly_card` (a flat card face, squashed,
  a screen wide in the low shot) under the White Sky's own hand of paintings,
  which has no words or numbers by Gary's rule. A film (`_filmed()`) keeps the
  beat and flies no card.
- **His call came up over his hand as it went**: "Hour. Stand." 0.1 s after
  the tap, over the card still rising off the hand and the instruction still
  fading. `WhiteSky.SHOUT_AT` 0.3 s: as the hand goes.
- **A line tapped on within a quarter of a second stayed up**: its fade in
  (0.25 s) was still running and brought it back after `_hide_line`. "Get
  back from him." stayed on for eight seconds, over the pack's whole turn and
  onto his knee. `CineOverlay._line_in` is stopped when a line goes. (Any
  quick double tap through the cutscenes' lines did the same.)
- **The play-through's record** marked the White Sky's voiced lines said
  over play (`say_over`) as unvoiced, and his calls as voiced when they
  weren't recorded: `say_over(..., voiced)` and `say(..., voiced)` tell it.

## Skipping the Prologue once it's been finished (3 December)

Gary's yes to the story critic's Revisit (suggestion 3 of its first
review): "The White Sky and the Prologue's films can't be skipped, even after
they've been seen. On a second save that's about four minutes in the snow and
ten on Lantern Night before the player can do anything new. Suggestion: they
become skippable only after the player has finished the Prologue once." (From
16 November none of it could be skipped, ever.)

- **Finished once** is `Game.prologue_finished()`, kept in the settings so it
  holds for every save after: set by `Main.go_world` the first time the game
  goes to Solhaven (`Game.mark_prologue_finished`). Until then nothing here
  changes.
- **The Night of the White Sky**: a held Skip, top right as the films have it
  (`WhiteSky._make_skip`, mouse or finger only: the keys are the walk's and
  the moves'), which runs `skip()`: the white, Morrowen's last line, the
  attic, exactly as a watched memory ends.
- **Gary's films of the Prologue** (`StoryFilm.never_skipped`): held to skip
  once seen, like any film.
- **The Prologue's cutscenes in the 3D** (until Gary's films replace them),
  in Ashford and the Thornwood: `scripts/world/cine_skip.gd`, a held Skip
  while a scene has the camera. It doesn't jump: the scene plays on behind
  black at twelve times speed with its sound off and its lines passing as
  they come up, so every flag, card and place is set as if watched, and it
  stops, the picture back, for anything that's the player's: a choice, the
  name or the deck asked (`CineOverlay.asking`), the walk handed back (the
  tunnel, a "use"), a duel (`World._duel`), one of Gary's films, or a screen
  in the player's hands (the cart heave, Tam's letter, the pack's tour, the
  deck, the mirror: `HANDS_ON`). Anything new that waits on the player in a
  Prologue scene needs adding there.
- Checked: `mark_wake_test -- <dir> button skipat=<s>` (the White Sky skipped
  by its button at 6, 60, 100, 150 and 300 s: the attic as ever; without
  `button`, no button at all); `film_test -- <dir> midnight 0 notap skipall`
  and `river`: Lantern Night skipped ends where a watched one does in 1,006
  frames of 8,138, the Thornwood in 332 of 4,830, with the same story flags
  and the same collection, card for card. The bot plays all three
  (`skip_white_sky`, `skip_lantern_night`, `skip_thornwood`).

## Gary's standing rule (3 December): the playtest whenever he sends files

"run the pay test everytime I give you files to upload to the game"
(3 December, 01:24). Whenever Gary hands over files for the game (models,
pictures, music, voice lines, films, sounds), once they're in: run the
playtest (`/playtest`, `.claude/commands/playtest.md`): the bot over the
whole game, every glitch it finds fixed, then the story critic's review of the
play-through, and the summary for Gary with the critic's numbered
suggestions. README, "The playtest bot and the story critic".

## Gary's standing rule (22 October): every update is built to the best look and flow

Every session leaves the game looking and playing as well as Godot can make
it, not just working. **Look**: Forward+ on iPhone and Mac is the target (the
phone link's compatibility renderer is the floor): baked lighting
(`LightmapGI`) for the villages, reflection probes on gold and metal, normal
and roughness maps derived from Gary's colour textures, soft filtered sun
shadows, one colour grade per place, depth of field for the dialogue
close-ups where it helps, animation blending and small idle motion on the
figures, with the phone's frame rate and the first-launch time kept. Ashford
first, as the showcase, then wherever the player goes next. **Flow**: nobody
floats, sinks, pops or waits on nothing; every cut and camera move is
deliberate; the gated steps always say what to do. After each update: the
play-through as Player A (`tools/play_all_looks.sh <dir>`, which is
`tests/p1_v7_test.tscn -- <dir> keys look=a` and `tests/solhaven_test.tscn`;
Gary, 25 November: "you only need to worry about player a dont add anything
for b,c or d well add the later once the game is done", so looks B, C and D
are neither tested nor worked on until he says; it was every look from 22
October) with its stills looked
at, and the body sweep over the parts it touched (12 November, below:
`tools/body_sweep.sh`, then `tools/body_report.py`, every finding looked at
in its stills; Gary: the model glitches he kept finding himself). And with
each build, a list of suggestions for him (12 November, Gary: "any time you
fix something or add something in the game do a check on each thing to work
out could it look, feel and play better or is there anything we should
add/change to make the overall game and story better then give me those
ideas as suggestions after each build"): suggestions, built only once he
says yes. **Updated 18 November** (Gary: "i want you to update the rule
after everytime you add or improve something in the game i want it to be
checked for any errors/glitches models not working correctly or going
throuh other objects - i want you to assess how could we make this look
visually better and more real - and give suggesions how we can improve that
part of the game"). So, after every thing added or improved: (1) check it
for errors and glitches, the models working as they should and nothing
passing through anything else (the play-through's stills, the body sweep,
and a probe of its own where it has one: `held_child_probe`,
`moth_touch_probe`, `eat_probe`, `notes_1106_shot`); (2) judge how it could
look better and more real; (3) give him suggestions for that part of the
game, numbered, built only once he says yes. (2 November, Gary: "don't worry about doing the phone link, just the
Mac version and the one for the phone through Xcode". The web build isn't
built or published any more; the Mac app and the iPhone app's Xcode project
rebuild themselves on every push to `main`, from the `mac` and `iphone`
releases, and are what he plays. `tools/build_web.sh` and
`tools/publish_web.sh` stay for when he wants the link again.) The look
pass started on 5 November (Gary: "Make the game look visually as amazing
as possible"), below; what's left of it is at its end.

### And all seven, every update (18 November)

Gary asked how to get the game looking like the newest Final Fantasy games,
was given seven things that make the difference, and then: "add a rule to
every game update to make all [of those] are done so that everything runs at
the best possible look". So every update, for every part of the game it
adds or touches, goes through all seven, and its handover says what was
done for each (or why nothing was needed):

1. **Lighting**: a deliberate key light, warm against cool, bounced light,
   and haze or beams wherever there's air for them; small shadows where
   things meet (SSAO).
2. **Materials**: nothing flat to the light. Colour, normal and roughness
   maps on every model and floor (`tools/derive_maps.py` for props and
   paintings, `tools/derive_creature_maps.py` for creatures, the maker's own
   for people), metal that is metal, and a reflection of the place for
   anything that shines.
3. **Animation**: no stiff, frozen or floating bodies; faces that act;
   clips blended into one another; small idle motion.
4. **Camera**: shot like a film. Chosen lenses, depth of field, deliberate
   moves and cuts, nothing in the lens.
5. **Effects**: light, particles and impact for whatever happens, the
   Summons most of all.
6. **Colour grade**: one for each place (and time of day), gentle.
7. **Consistency**: every model, painting and effect looking like the same
   game: the same light, the same kind of materials, the grade.

The Mac at its fullest; the iPhone as close to it as its frame rate allows
(`Gfx.level()`: what it can't have is said in the handover). The duel's
arena was the first done under it (18 November, below in the Duel Lab).

### The look pass (5 November)

Gary (5 November): "Make the game look visually as amazing as possible."
The first part of the look pass the standing rule asks for. Each change is
on a switch, and each was seen in stills before and after
(`tests/look_shot.tscn`, below).

- **Normal and roughness maps from Gary's own paint.** His prop and
  building models (the inn, the three cottages, the well, the stall, the
  Great Lantern, the hay cart, the merchant cart, the barrel, the crate, the
  sacks, the two oaks, the stone wall, the fence, the windmill's tower, the
  watermill and its wheel, the shelter's shelves) came with one painted
  colour atlas each and a flat roughness. `tools/derive_maps.py` reads the
  fine shape back out of the paint (the grain of the planks, the mortar
  between stones, the bark's ridges, the weave of the thatch and the
  sacks), with the broad painted shading taken off first so nothing comes
  out as a false slope (paint with very little in it kept a little
  shallower, `SPREAD_FLOOR`: the inn's whitewash has faint stone blocks
  painted in, which come out as whitewashed stone, not lumps), and
  writes `<id>_normal.png` and `<id>_mr.png`
  (how rough in green, how metal in blue) beside the model,
  VRAM-compressed (about 1 MB a 1024 map; the inn's is 2048). The iron of
  the barrel's hoops, the cart's tyres and the crate's corners is metal
  (`--metal`: the dark grey swatches; the cart's rust spots stay rust).
  `LevelKit.dress_models()` puts them on the models' own materials once,
  before a place is built (`World._build_environment`,
  `AshfordVillage._build`), so every copy of a model wherever it's loaded
  has them (the village, the films, the Thornwood, Solhaven's carts and
  sacks). Normal strength `LevelKit.MAP_NORMAL` 0.6: a touch, not plastic.
  On the Compatibility renderer only the normal map goes on: there a
  material with colour, normal, roughness and a glow map (the houses' lit
  windows) put out every sun shadow in the picture (Godot 4.7.2; each map
  alone with the glow is fine), `LevelKit._mr_ok`. Off:
  `LevelKit.maps = false`. A new model: `python3 tools/derive_maps.py
  assets/models/ashford/<id>.glb [--metal]`, then add its id to
  `LevelKit.MAPPED`. Not for characters: their atlases are thousands of
  small islands and would come out with a seam round each; a character's
  normal map comes from the maker's own file (`tools/add_normal_map.py`,
  as Player A's).
- **One colour grade per place and time.** A gentle grade over the
  finished picture (the environment's colour correction: a curve for each
  of red, green and blue, one lookup a pixel, on every renderer):
  Ashford's morning warm gold (the whitewash cream, not blue-white), the
  festival evening amber, midnight blue-white (blue in the shadows, the
  lanterns still warm), the morning after smoky rose, the night Ashford
  burns, the Thornwood green and cold, Solhaven white-gold in its
  highlights (its shadows left alone, so its night and vaults keep their
  blue). `AshfordVillage.GRADES`, blended with the sunset as
  `set_daylight` moves (`set_grade`), set by `set_time`; Solhaven's laid
  on its own set by `World._grade_place`. By day the glow takes only
  what's truly bright (`GLOW_DAY_THRESHOLD` 1.6: the sunlit whitewash had a
  haze round it), at night every lantern blooms (1.0 as built); the sun's
  shadow edges are softer by day on Forward+ (`SUN_ANGLE` 1.2 degrees, the
  moon's 0.6). Off: `AshfordVillage.grading = false` before the place is
  built.
- **Heads turn to whoever's talking.** A figure near someone talking
  (`talking`, set by every line in the world and in the films) turns its
  head to them, and the one talking to whoever's nearest in front of them:
  the neck and head sharing the turn (`LOOK_NECK`), at most 50 degrees
  aside and 16 up or down (Bram looks down at Tilly), eased in and out
  over a third of a second, only within 4.5 m and in front (no owl turns),
  laid over the clip so they still breathe and gesture. Never in a clip a
  scene asked for (act, hold, pose), lying down or sat up in bed
  (`Figure3D._free_to_look`). `Figure3D.HeadTurn`, a skeleton modifier.
  Off: `Figure3D.looking = false`.
- **A reflection probe in the inn's rooms** (`AshfordVillage._room_probe`:
  the taproom of the evening before and of the afternoon after, as
  InnRooms builds them): one box the size of the room, drawn once, so the
  pewter, copper and bottles reflect the room rather than the sky. Off:
  `AshfordVillage.room_probes = false`.

What it costs: the maps two texture reads on those models' pixels (one on
Compatibility), about 30 MB of pictures on disk and less in memory
(compressed); the grade one lookup a pixel; the head turn a few sums a
figure a frame; the probe one small cube of pictures when a room is built.
Frame times here weren't measurable (software rendering on two cores
shared with other jobs ran 1.2 to 6 s a frame whatever was on).

```sh
# stills for the look pass: Ashford by day, at sunset and at midnight (the inn's front, the well, the
# carts, the hay cart, a cottage, the green), the evening's taproom, the Thornwood, Solhaven's gate;
# each as <tag>_<name>.png. nomaps / nograde / noprobes turn each part off, for a before and after;
# only=inn,green picks views; people builds the whole world with its people (more memory).
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 960x540 --fixed-fps 30 \
    res://tests/look_shot.tscn -- <dir> <tag> [day] [dusk] [night] [taproom] [thornwood] [solhaven] [only=...] [nomaps] [nograde] [noprobes] [people]
```

Checked (5 November): `load_all` 0 failed; `duel_sim -- 200` 0 invariant
errors (rules untouched); `village_shot`, `attic_peek -- 14 2` and
`look_shot` (day, dusk, night, taproom, Thornwood, Solhaven, each with its
part off and on) on Compatibility, the stills looked at; Forward+ seen
through software Vulkan (Ashford by day and at dusk, the taproom with and
without its probe). On Forward+ the maps show most (the plank and barrel
grain, the inn's whitewashed stone); the probe's change is small.

Still to do in the look pass: baked light (`LightmapGI`) for Ashford (it
can't be baked from here: "People's surface detail", below); the 2K
characters' normal maps (Corin, Tam, Tilly and the rest AssetFurnace made:
when they're remade in Tripo3D at 4K, on Gary's list; the seven Tripo3D
people have theirs since 18 November, below); a reflection probe
on Solhaven's gold (its set is built in `solhaven_set.gd`); SSAO and
SDFGI on the Mac judged on the Mac itself (left as they were: SSAO 1.8 and
SDFGI on at the full level; worth trying SSAO about 1.0 and SDFGI off for
the frame rate if the Mac struggles). The 3D duel field: done 18 November
(its light, materials and grade: "The arena's look", in the Duel Lab).

### People's surface detail (18 November)

Gary's yes to "add surface detail to Bram and the other characters, then
baked lighting for Ashford". Bram's atlas is thousands of small islands,
which is why the people waited for their makers' maps; `tools/derive_creature_maps.py`
(made that morning for the duel's Totems) works island by island, and
`--people` now makes a person's (`assets/models/characters/<id>_normal.png`,
which `Figure3D.dress_normal_map` already wears through `character_nm.gdshader`):
the clothes, leather, belts and boots at `PEOPLE_STRENGTH` 1.6 (0.8 barely
showed on a painted 4K atlas), and whatever the rig's Head, Neck and Hand
bones move (face, hair, hands) at a tenth of it (`SKIN_K`), so a painted
eyebrow or lip never stands up as a ridge. Made for the seven made in
Tripo3D (a 4096 atlas, `PEOPLE_MIN_ATLAS`): Bram, Bram in his coat, Warden
Hale, Kaethis, Ysa, the enforcer and the shard hunter, at 2048. Not for the
2K AssetFurnace people (Corin, Tam, Tilly, Nell, Hob, Ned, Krell, looks B to
D, the crowd, the Sun Guard, the children): their atlases are cut into many
small pieces with patchy paint, and a map read from it tilted each piece as
a whole, so faces, bare arms and bodices came out faceted (the elder's cheek,
Corin's arm); taking only the finest detail instead made Bram's apron lumpy.
They get theirs when they're remade at 4K (Still to Make, "Making it all
4K"). Player A's and Tobin's are their makers' and are never written over
(a map this tool made says so in a PNG text field; `--force` only remakes
those). `dress_normal_map` now wears a model's map only on surfaces painted
from its own atlas (Corin's mended patch has a picture of its own).
`tests/cast_skin_shot.gd -- <dir> <ids> [flat]` takes each person whole,
close on the chest and belt, and close on the face, under a low side light,
and checks the map is worn where it should be.

**Tripo3D's own maps are kept now**: `tools/split_creature.py` writes a
creature's maker's normal map (`<id>_normal.png`, 2048) and roughness-metal
map (`<id>_mr.png`, 1024) beside it and puts them on its material
(`--flat` drops them, as it always did before: "a phone doesn't need
them" was the phone link's Compatibility). The duel leaves a model with its
maker's map alone, and `derive_creature_maps.py` never writes over one. The
ten made in Tripo3D already in the game (Cinderpup, Brookfin, the River
Hound, the Shellguard, the Scrivener, the Loomwarden, the Unspent Hour, the
Weft Serpent, the Glyph Warden, Orlanthe) lost theirs to the old way and
wear derived ones. Gary's Downloads (connected 18 November) held three of
the originals: `Brookfin.glb`, `Riverhound_Master_11_Animations (1).glb` and
`Cinderpup new model.glb`, the same meshes as the game's (vertex for vertex,
the UVs identical), so `tools/add_maker_maps.py <original> <game model>`
put their maps back (`<id>_normal.png` 2048 over the derived one, `<id>_mr.png`
1024, both on the material; it changes nothing if the UVs differ): sharper
scales on Brookfin, fur and ember cracks on the Cinderpup, and both catch
highlights (Tripo's roughness: Brookfin 0.47 and the River Hound 0.52 on
average, where all three were 0.9). The other seven's files weren't there
(on Still to Make). A person made in Tripo3D: `rig_character.py
--normal-map` keeps the maker's (check the face with `cast_skin_shot`).

**Baked light (`LightmapGI`) can be made here after all** (18 November,
later the same morning): `LightmapGI.bake()` isn't open to scripts and needs
a graphics card, but the editor runs here under xvfb on software Vulkan, and
`tools/bake/autobake` is an editor plugin that presses its Bake button
(`tools/bake/README.md`: a practice room baked right in 42 s). **Ashford isn't
baked**: its light changes as it's played (the sun sets live through the
festival day, then Lantern Night, the fires, the Sigilfall, dawn), baked
light is frozen at one moment, and the village is built by code as it loads.
It would take six or more bakes, with the sunset jumping between them. Put
to Gary as a choice: the inn's rooms, whose light holds while they're seen,
or the duel arenas once their 3D rings are built, suit it. The Mac has live
bounced light in Ashford (SDFGI at the full level); the iPhone on Smooth
has none.

**The inn's rooms and the Shardlands are baked** (18 November, the
afternoon; Gary: "1 yes 2 yes 3 yes" to the inn's rooms, each arena once its
3D ring is built and Ashford left as it is, then "also bake the shardlands
at the beginning of the game"). `BakedLight` (`scripts/world/baked_light.gd`)
lays the baked bounce on a set the code builds: `names()` names the nodes
the code left unnamed by their place, `prepare(root, room)` swaps each baked
thing's shape for its copy with a second set of UVs
(`assets/bake/<room>/s<k>.res`, `shapes.json`) and adds a `LightmapGI`,
`use()` changes the light state, `off()` takes it away. The lights stay live
(bake mode Dynamic: shadows move, candles flicker); only their bounce is
baked, and the sky's or the room's ambient light still comes on top of it
(measured: the baked attic with its old lights drew within 1% of the
unbaked). The Compatibility renderer gets none.

| Set | States (`assets/bake/`) | Swapped | What it adds |
| --- | --- | --- | --- |
| The attic (`InnRooms.attic`) | `attic/morning`, `attic/awakening` | `InnRooms.attic_awakening` | Little: its dark wood gives back so little light that even with the window's and candle's bounce lifted four and three times (`bake_rooms.gd`: `ATTIC_LIFT`) it stood in for under half of the room's two stand-in lights (`bounce=0` drew it half as bright), so they're kept (`InnRooms.baked_fill`, `baked_bounce` at 1) and the bake shapes the light on top |
| The taproom on the festival evening (`InnRooms.eve`) | `eve/evening` | | The hearth's and the lamps' warmth on the walls and beams (8× the attic's bounce) |
| The Shardlands, the Night of the White Sky's walk (`WhiteSky`) | baked, **not shipped** (`WhiteSky.BAKED_LIGHT` false) | would swap to the torn sky's under the white as it tears, off at first light | Set beside the set without it (`tests/white_sky_look`, `flat`), close to: the snow and the ice hardly changed (the sky's own light already does that job). A first side-by-side seemed to show the ice paler: it was the blown mist, which drifts differently from run to run, so compare stills close to, not whole. The night walk's bake also came out with black and red blots (the tear's light at nothing left in the bake, the likely cause: `bake_shards.gd` now leaves such a light out, not yet baked again). Live bounce does the job instead (below) |

If a room changes after it's baked (a thing added before another moves
every unnamed thing's name along), `prepare` finds a baked shape that isn't
the thing it would go on (`_same`: its parts, and its box within a
centimetre or 5%) and leaves the whole room without baked light, with a
warning, till it's baked again, rather than put a shape on the wrong thing
(checked after the evening's blanket change: both rooms still match).

The baked things are found by name: the Shardlands' `Ground`, `Spire<i>`
(and `Spire<i>_<k>`, the small shards at a spire's foot) and
`CraterShard<i>` are named in `WhiteSky` by their place in its seeded
build, and baked at the full level only (Smooth stands fewer). **Change a set and bake it again**: `tools/bake/bake_rooms.sh
[attic] [eve] [shards]` (`FORCE=1` to redo a state already baked; about 2
minutes a state for the attic, 4 for the taproom, half an hour for the
Shardlands on this machine's software Vulkan: the editor draws the set at
every step of the bake). It readies the sets
(`tools/bake/bake_rooms.gd`, `bake_shards.gd`: the shapes, and a scene a
state in `tools/bake/scenes/`, not shipped), then opens the editor on each
and presses Bake (`tools/bake/autobake`). Learnt on the way: the editor
ignores `override.cfg`, so the script switches the plugin on in
`project.godot` for the run and puts the file back (an editor killed
mid-run rewrites `project.godot` without the iOS and renderer settings:
`git checkout project.godot` after); everything is imported before the
editor opens, since an editor busy importing can't take the bake's light
picture ("reimport_files() recursively"), and the plugin bakes again (three
tries) when a texture first seen in 3D is re-imported mid-bake; the import
settings the editor changes on the way (VRAM compression for textures it
sees in 3D) are put back. Taking the sky out of a bake's scene is safe (the
bake leaves it out anyway). Stills before and after: `tests/room_bake_shot`
(`flat` the before, `phone` the iPhone's Smooth, `fill=`/`bounce=` the
attic's stand-ins; the taproom needs `--resolution 640x360` here, or the
software renderer runs out of memory) and `tests/white_sky_look`
(`BakedLight.enabled` off with `flat`).

**The Shardlands' light, live** (18 November, the evening; Gary's "1 yes 2
yes" to live bounced light there and the soft shade at the spires' feet on
the iPhone's Smooth): `ShardSet.night` (the walk's and the snow duel's
light) gives the full level SSIL, the snow's light thrown up onto what
stands near it, following the moon, the torn sky and dawn as they change
(`SNOW_BOUNCE_RADIUS` 4 m, `SNOW_BOUNCE` 1.6; the frame guard drops it first
when the frame rate falls), and SSAO from Smooth up, as the duel's arena has
it (`SNOW_AO_*`: 1.1 m, 2.4, power 1.6, and 0.3 of the moon's own light, or
it barely shows on moonlit snow). Close to (`tests/white_sky_look`, cropped):
the spires, the shards and Bram's boots sit in the snow where they stood on
it, the crater's lip has depth, Bram's coat is a touch lifted; the ice is
unchanged.

Not baked: Ashford (its light changes as it's played, above: Gary's "leave
as is"); each duel arena is baked once its 3D ring of pieces is built
(Still to Make, "Arena pieces"), Bram's duel in the snow with them.

Left for later in the look pass: the 2K people's
normal maps (above); a reflection probe on Solhaven's gold
(`solhaven_set.gd`); SSAO (1.8 now) and SDFGI judged on the Mac.

## The Duel Lab (duel rules v2)

The card battle is being rebuilt to the v1 rules (three Totem slots a side,
Life, Essence, Fate dice, Wards, Ascension). It lives in its own folders and
can be played from the title screen's **Duel Lab** button, or straight away with:

```sh
godot -- --lab
```

| Folder | What's in it |
| --- | --- |
| `scripts/duel/` | The rules engine: every tunable number (`duel_rules.gd`), the cards and starter decks (`duel_cards.gd`), the duel itself (`duel_game.gd`), the computer duellist (`duel_ai.gd`), the 24 conditions and 6 boons (`duel_conditions.gd`), the Kingdom Laws and Blessings (`duel_laws.gd`), and Resonance, Rank and Attunement (`duel_rewards.gd`). No graphics code. |
| `scripts/duel_ui/` | The Duel Lab set-up screen, the duel screen, card faces and the pieces they're built from. |
| `assets/models/creatures/` | The Totems' 3D models, `<card id>.glb` with `<card id>_atlas.png` beside it (`assets/models/PUT_MODELS_HERE.txt`). A Tripo3D creature (one material, 4K base colour, roughness-metal and normal maps embedded) is readied with `python3 tools/split_creature.py <in.glb> assets/models/creatures/<id>.glb --glow` (since 8 November after `tools/glb_bake_turn.py` and `tools/glb_flatten_rig.py`, see Kaethis below): the atlas out at 2048 (4096 since 2 November), the maker's normal and roughness-metal maps beside it since 18 November (dropped before; `--flat` still drops them), and with `--glow` the fire-coloured parts of the atlas as an emission map (`<id>_glow.png`), so a Cinderpup's flames shine through the bloom. Cinderpup is Gary's 26 October Tripo3D model, with its seven clips (idle, spawn, attack, hit, defeat, victory, run); under the duel's warm lights its orange coat reads red. Brookfin is his 27 October one (the blue fish-dragon with the pale belly and fins, an 89-joint rig with eleven clips: idle, walk, run, swim, attack, hit_react, defeat, victory, spawn, tail_swish, rest; `hit_react` is read as its hit, `DuelField3D.CLIP_ALIASES`); `tests/totem_peek.tscn -- <dir> <yours> <theirs>` stands chosen Totems on the field for a look. River Hound is Gary's 28 October model (the lean water hound with the white foam ruff, the same eleven clips as Brookfin), in Tam's friendly game, his Reckoning duel and any deck that has her; until then she was a Shieldhound washed blue. |

```sh
godot --headless --script res://tests/duel_sim.gd -- 2000            # balance: every deck vs every deck
godot --headless --script res://tests/duel_sim.gd -- 2000 --cards    # plus win rate when each card is played
godot --headless --script res://tests/duel_log.gd -- emberstorm veilwild 3   # the full log of one duel
godot --headless res://tests/duel_monkey.tscn -- 6                   # random taps through the duel screen
godot --headless --script res://tests/deck_rate.gd -- veilwild 100   # one deck against the field (+card/-card to swap)
godot --headless --script res://tests/condition_probe.gd -- 80       # how strong each condition and boon card is
godot --headless --script res://tests/law_sim.gd -- 400              # every Kingdom Law against every deck
godot --headless --script res://tests/patron_sim.gd -- 200           # each patron god, and each Blessing under its own Law
godot --headless --script res://tests/rewards_test.gd                # Resonance, Rank, Codex and Attunement
godot --headless --script res://tests/load_all.gd                    # every script loads
godot --headless res://tests/lantern_sim.tscn -- 0.3 0.25 200        # the Lantern Duel as the story plays it (always winnable)
xvfb-run -a godot --rendering-driver opengl3 res://tests/lantern_tutorial_test.tscn -- <dir>   # plays Bram's lesson tap by tap
godot --headless --script res://tests/phase_test.gd                  # the turn's phases, Stances, answers and chains (Phase A)
godot --headless --script res://tests/phase_b_test.gd                # Tributes, Echoes, Loyal, Rekindling, the discard Rites (Phase B)
godot --headless --script res://tests/phase_c_test.gd                # bonds, Relics, veiled calls, the second Ascension stage, Tempering (Phase C)
godot --headless --script res://tests/phase_d_test.gd                # arena rules, Terrain and Continuous Rites, Favour, Oaths (Phase D)
godot --headless --script res://tests/phase_e_test.gd                # the seven ways, their cards, the cards the story hands out (Phase E)
godot --headless --script res://tests/duel_sim.gd -- 980 --ways      # the seven ways' sample decks against each other
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 res://tests/phase_e_shot.tscn -- <dir>   # Phase E stills: the tinted stand-ins
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 res://tests/phase_d_shot.tscn -- <dir>   # Phase D stills, both fields
godot --headless --script res://tests/skills_test.gd                 # duel skills, Rallying Light, the Circle's events, the damage preview (27 October)
godot --headless --script res://tests/puzzles_test.gd                # Bram's Riddles: each answer wins, a wrong try doesn't
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 res://tests/battle_extras_shot.tscn -- <dir>   # their stills
```

### Skills, the comeback card, the Circle joining in, and Bram's Riddles (27 October)

Gary (27 October): "add all the go battles", the seven ideas sent him that
morning, with the phases gone. Each can be switched off in the Lab's tuning
list, and none of them is in a lesson (the Lantern Duel), on a set board (the
Trial, a riddle) or where a spec says no (`no_skills`, `no_comeback`,
`no_arena_events`).

- **Duel skills** (`scripts/duel/duel_skills.gd`, `DuelGame.has_skill` and
  `_use_skill`): one a side, on a ribbon across the top of the plate (gold;
  grey and struck through once used; tap it for its words), each working
  once a duel by itself. Second Wind (at half Life your Totems heal 30),
  Quick Start (+1 Essence on your first turn), Lucky Charm (the first Fate
  roll rolled twice, the better counts), Keen Eye (the rival's first Ward
  set face up), and three learned from their owners by beating them: Loyal
  Hound (Tam's: the first Totem to be knocked out holds on with 10 HP), Old
  Wards (Nell's: the first Ward is free) and Showman (Corin's: the first
  attack +20; learned from the Lantern Duel). The player chooses theirs in
  the menu under Deck (`DuelSkills.chosen`, Game setting `duel_skill`); a
  story duel gives its rival's as `spec.rival_skill`, the Lab picks each
  side's (Random, None or one) and `spec.skills` sets both. When one works,
  its name comes across the Circle (`fx_skill`). Notes after the Lantern
  Duel, Tam's and Nell's games say what was learned.
- **Rallying Light, the comeback card** (`DuelGame._after_life_loss`): the
  first time a duellist's Life falls to a quarter, their god sends them a
  free Rite, once a duel: every Totem heals 30 and is Empowered, and a card
  is drawn (`rallying_light`, "granted": never in a deck, the Codex, a cache
  or the rewards, and not counted among a duellist's own cards). Its
  painting is a stand-in drawn here until Gary's comes. There was a Ward
  called Last Stand already, so it has its own name.
- **The finishing blow** (`DuelScreen._finishing_start`, `_finishing_end`):
  the blow that empties a Life flies at a third of the speed
  (`Engine.time_scale`), the camera leans in to where it lands, the screen's
  edges darken and the one going down says their last line
  (`rival_falls`); time comes back up over half a second after, and is put
  back whatever ends the duel. Not at the tests' 20x autoplay.
- **Opponents speak up** (`DuelBarks`): Tam, Nell and Corin have more lines
  (their big hits, skills, Rallying Light, the Circle, the last blow), and a
  Lab rival, or any duel without its own lines, says one of the generic
  ones. Each event once a duel, as before.
- **Bram's Riddles** (`scripts/duel_ui/duel_puzzles.gd`, `PuzzleMenu`, the
  title screen's button): seven one-turn puzzles on set boards, each
  teaching a trick: an open lane (Shift), spill-over, a Guardian first,
  weakness, baiting a Ward, the order of Essence and power-ups, and
  Rallying Light. Bram's side only watches; a wrong try and he sets it again
  with his hint from the second try (the Trial's reset); solved ones are
  ticked (setting `riddles_solved`). The aiming preview shows only the
  damage there (what wins is the riddle). `tests/puzzles_test.gd` plays each
  answer and a wrong try. The rules engine took four puzzle keys for them:
  `wards` (set face down), `no_gift`, `attack_first` and `out_text`.
- **The Circle joins in** (`DuelGame.ARENA_EVENTS`, `_arena_event`): at turn
  5 and every 6 turns after, the arena does something to both sides
  (Ashford's lanterns flare: every Totem Empowered, Fire Totems heal 20; the
  tide surges; the forge roars; the stone wakes; the mists part; the noon
  bell), counted down in the corner under the turn for the last three turns
  (`fx_arena_event`).
- **The damage preview** (`DuelGame.preview_attack`, `DuelScreen.PreviewChips`):
  while a move is aimed, a chip over each target says what it would take
  (a range for a Fate move), KO (or its chance), and WINS (or its chance)
  if the blow, or its spill-over, would end the duel. Face-down Wards and
  answers aren't counted. **Speed** is one tap away at the top of the duel
  (Normal, Fast, Fastest: 1x, 2x, 4x), and in Options as Battle speed.

`friendly_sim` with the skills, Rallying Light and the lanterns: Tam 86% for
a new player's plain play (82% before), Nell 50% (53%). `duel_sim -- 300`
with a random skill each side: 0 invariant errors, 26.7 turns on average
(25.6 before), first player 49%.

### Longer duels (29 October)

Gary (29 October): "lets up the health points of characters and maybe the
totem cards so that battles last a little longer". Every duellist's Life is
100 more (`DuelRules.life_base` 250, was 150: about 425 for a starting
duellist, was 325); every Totem's HP is 30% more, to the nearest 10, in the
card list itself, so every card face and the Codex show it (40 became 50,
50 70, 60 80, 70 90, 80 100, 90 120, 100 130, 120 160, 130 170, 150 200);
the five Summons' blows 30% more too, so the biggest cards still do what
they're for (Sunfall 60, Tidal Embrace 70, Worldbreaker 180, Endless Dream
40, Dawn's Roar 70), and Flood 40. The friendly games are fought at 60 Life
(was 40); the Lantern Duel stays at 25 (it's the lesson, and plays as before:
Splash and Undertow still finish Corin's pup, now 70). Tried in
`duel_sim -- 600` before choosing (`--life-base=` sets it for a run):

| Life base | Totem HP | Average duel |
| --- | --- | --- |
| 150 | as it was | 21.5 turns |
| 200 | as it was | 22.7 |
| 150 | +25% | 23.5 |
| 250 | +30% (chosen) | 26.3 |
| 300 | +30% | 27.4 |
| 250 | +50% | 28.2 |

With the change, `duel_sim -- 1000`: 26.1 turns on average (21.5 before), 0
invariant errors, first player 51%, Emberstorm 58%, Tidegrove 53%,
Ironstone 40%, Veilwild 50%. `friendly_sim`: Tam 76%, Nell 52%, 8 turns
(was 6). `lantern_sim`: won every time, 6 turns. The riddles and the Trial
of Light are set boards, so their numbers were worked again: The Guardian
First (Ten Life, three Essence), Where It's Weak (a Bloomsprite where the
Mossling was), Steel Finds the Wound and Whose Ground (Twenty Life, two
Essence, Horn Bash after), Old Friends (Flood 40); the Trial's Tidegrove
mirrors 260 Life (was 240) and Veilwild's 110 (was 140); `puzzles_test` and
`trial_puzzle_test` play them.

### Gary's 29 October duel notes

Gary's five notes on the card battle (29 October), and what each became.

- **"animations added to each card or attacks effect"**: every blow and
  every card played has its own look on the 3D field, by its element and the
  kind of move it is. One table says which (`DuelFXStyle`,
  `scripts/duel_ui/duel_fx_style.gd`): each element's colours, how its blow
  travels, how it lands and its gem colour; the kind of move read from its
  name (a Scorch or a Pollen Spit is a breath, a Glint or a Lance a beam, a
  Rockfall or a Thunderhead comes from above, a Riptide a wave, a Howl or a
  Gaze rings out, a Water Lash lashes, the rest are blows); a few moves set
  by hand (`OVERRIDES`, "card id:move": the Ashen Drake's third move is a
  meteor, Stormcaller's first an arc); the Rites by what they do, the Wards
  set and springing, answers, Relics and the cards' own arrivals
  (`RITE_OPS`, `WARD_OPS`, `ANSWER_OPS`, `CARD_MOTIF`). Change a line there
  and the duel follows. The pieces are built in `DuelStrikeFX`
  (`scripts/duel_ui/duel_strike_fx.gd`): a fireball with a flame trail, a
  water jet, a wave, a fissure of stone spikes, an arc of lightning and a
  bolt from above, frost and venom breath, whirling leaves and a vine lash,
  spinning blades and a beam of metal light, a venom glob, psychic rings, a
  rune circle, spirit and dawn beams, shadow wisps and falling stars; each
  lands its own way (a burst of embers, a splash, stone chips, a crackle,
  frost shards, leaves, sparks), with a hit flash and a shake. A Rite is
  cast from a circle of runes on its caster's side; a Ward set is a circle
  of runes sinking into its owner's ground, and one springing flashes violet
  and then does its work where it does it (a shield round the Totem it
  guards, its blow on the attacker, a seal on the Rite it stops); Guard
  throws up a dome of light, Rest a gentle mending; a condition or boon
  rings the Totem in its colour. It's all CPU particles with shared
  materials, glows drawn as quads with their own material (a Sprite3D glow
  next to a particle trail vanished under Compatibility, the web build's
  renderer), at most two lights a blow, and every shader drawn once under
  the floor as the duel opens (`DuelField3D.warm_fx`), so the first blow
  doesn't stutter on a phone. The flat field (Options, "3D duel field" off)
  keeps its old effects.
- **"When a card dies ... turn to dust or diamonds rather then just fall
  over"**: a Totem knocked out stops still, turns to glass from its feet
  up, cracks with light, and bursts into diamonds of its element's gem
  colour that tumble, bounce on the ground and fade into sparkling dust; its
  plaque fades and the slot is empty (`DuelCrystal`,
  `scripts/duel_ui/duel_crystal.gd`; `DuelField3D.crystal_death`, about 1.5
  s at 1x). A 3D model gets a crystal coat over its own materials, a painted
  cut-out a glass shader of its own, and the flat field its card going to
  glass and shattering (`DuelCrystal.shatter_2d`). No blood. A Totem swept
  back to the hand (a bounce, Undertow) doesn't shatter: it shrinks back
  into its card, BACK TO HAND.
- **"if a person clicks on the card preview ... it makes it much bigger
  till you click off it"**: a tap on the card panel on the right (it has a
  magnifier on its corner now) opens the card out in the middle of the
  screen, as tall as the screen allows, with everything behind dimmed and
  its words written out beside it (under it on a screen taller than wide),
  sized to be read on a phone (`DuelScreen.CardZoom`). A tap anywhere, Esc,
  B, E, Space or Enter closes it, and that tap does nothing else: it isn't
  a tap on the board, so whatever the player had picked up stays picked
  up. It won't open while a line of Bram's lesson is waiting to be read,
  and a line coming up closes it.
- **"In the how to duel some of the text goes out of the text box"**: the
  element chart's HURT BY column was set at two thirds of a fixed width,
  and Tide, Verdant and Venom (each hurt by three) ran past the chart's
  right edge. The chart's columns are now as wide as the words in them
  (`ElementChart`), on the How to Duel page and at Bram's campfire.
  `tests/manual_shot.tscn` opens How to Duel with every chapter there is
  (45), takes a still of each screenful and checks that no line, page or
  chart row runs out of its box.
- **"The text in the battles goes by very quickly not enough to read what it
  says needs to be a fraction longer"**: one setting, **Reading time**
  (`DuelReading`, `scripts/duel_ui/duel_reading.gd`; Options and the duel's
  own Menu; setting `duel_reading`). **Normal**, the new default: every
  timed word in a duel stays up 1.6 times as long as it did, and never less
  than 0.9 s and 0.3 s a word (at most 5 s). **Slow**: 2.2 times, 1.3 s and
  0.42 s a word (at most 7.5 s). It covers the banners, a move's name, the
  damage and condition words, the toasts, the rival's barks, a Fate roll, a
  Rite or Ward held up in the middle (the rival's by its words; your own a
  little longer than before), the answers and notes. The pure animation
  waits (a lunge, a card flying) are as they were. A faster battle speed
  still shortens the words, but only by the square root of the speed, so
  they can be read even at 4x; the tests' 20x autoplay keeps the old holds.
  The turn banner counts only its title ("YOUR TURN"), not the line under it.

```sh
# the stills (attacks of every element mid-flight and landing, each kind of move, the rival's blows,
# Rites, Wards, an answer, a Relic, a stance, conditions, the knockout at four moments for a model and
# a cut-out, the card opened out, the reading times):
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 30 \
    res://tests/duel_notes_shot.tscn -- <dir> [attacks] [cards] [ko] [zoom] [reading]
# a blow frame by frame (a still every twentieth of a second), to time an effect:
#   ... duel_notes_shot.tscn -- <dir> flight=astral_fall,fire_meteor,r_tide_jet
# the card opened out on a phone (each way up):
xvfb-run -a -s "-screen 0 1280x900x24" godot --rendering-driver opengl3 --resolution 390x844 --fixed-fps 30 \
    res://tests/duel_notes_shot.tscn -- <dir> zoom
# How to Duel at a screen size (390x844, 844x390, 1280x720, 1920x1080; ui=1.3 for the Largest text size):
xvfb-run -a -s "-screen 0 2000x1200x24" godot --rendering-driver opengl3 --resolution 844x390 \
    res://tests/manual_shot.tscn -- <dir> [ui=1.3]
```

`--fixed-fps 30` makes every frame a thirtieth of a second of the duel
however slowly it's drawn, and `duel_notes_shot` draws nothing between its
stills, so each is caught at its moment even on a slow software renderer.
Tests with the changes: `load_all` 0 failed; `duel_sim -- 300` 0 invariant
errors, 26.1 turns on average, first player 53%; `duel_monkey -- 4` and
`-- 4 --3d` no script errors; `skills_test` and `synergy_test` pass;
`lantern_sim -- 0.3 0.25 100` won every time, 6 turns; `lantern_tutorial_test`
won, no problems; `manual_shot` ok at 390x844, 844x390, 1280x720 and
1920x1080, and at the Largest text size (`ui=1.3`) at the first three.

### Faster, more cinematic duels (4 November)

Gary (4 November): "Battle needs to go a little faster and can we make it
more cinematic and dramatic." Two things, then: the pure waiting in a turn
trimmed, and the 3D field given a camera and a clock that know a big moment
when they see one. The words' reading times (Reading time, above) are not
touched: nothing is on screen for less than it was.

**Faster.** Every wait below is in the duel's own seconds (at Normal the
duel runs 1.2 times that; Fast and Fastest divide again), each a named
constant at the top of the effects in `DuelScreen` ("the pace, and the
show") or in `DuelHuman.Paced`:

| What | Was | Now |
| --- | --- | --- |
| The turn banner ("YOUR TURN"): its words slide in and out in a fixed moment each (`BANNER_IN`, `BANNER_OUT` 0.14) and are fully up for their whole reading time, and the duel moves on as they slip away (`BANNER_TAIL` 0.06) | words up 1.09 s, 1.52 s a turn at Normal | words up 1.14 s, 1.31 s a turn |
| The rival thinking before a play (`THINK_ACTION`) | 0.5 | 0.25 |
| ...showing the card or target it chose (`AI_PREVIEW`) | 0.35 | 0.2 |
| ...before an answer on your turn (`THINK_RESPONSE`) | 0.6 | 0.35 |
| ...choosing cards, Totems, a slot or a reroll (`THINK_CARDS`, `THINK_SLOT`) | 0.4, 0.3 | 0.2, 0.15 |
| ...ending its turn (`THINK_END`: it chooses first now, and ending needs no thinking) | 0.5 | 0 |
| A called Totem watched arriving (`CALL_WAIT_MIN` to `CALL_WAIT_MAX`: a long spawn clip, Cinderpup's 2 s, plays on under the duel) | 0.5 to the whole clip | 0.4 to 0.6 |
| The beat after a blow lands on a Totem (`HIT_PAUSE`, one wait where there were two) | 0.44 | 0.25 |
| ...on Life (`LIFE_HIT_PAUSE`) | 0.5 | 0.3 |
| The roll-off dice held after they land (`ROLLOFF_PAUSE`) | 1.1 | 0.6 |
| The card drawn (`DRAW_PAUSE`) | 0.3 | 0.15 |
| An attacker gathering itself (`WINDUP_PAUSE`) | 0.26 | 0.15 |
| After a knockout's dust (`KO_TAIL`) | 0.12 | 0.08 |
| The camera going home: after the last blow of an attack (`CAM_HOME_AFTER` 0.4), not after each one, so it stops bouncing home between the blows of a multi-hit; and anyway 3.5 s after an attack that never lands (`CAM_HOME_FALLBACK`) | after every hit | once |

The same duel timed both ways (`tests/duel_film.tscn` headless, seed 3,
Emberstorm against Tidegrove, `--plain` so no freeze or slow motion counts):
15 turns in 236.7 s before, 189.8 s now, 20% shorter, 16.4 s a turn down to
13.1 (the rival's turns gain most: 11.0 s to 7.8, 13.1 to 10.5). What's
left of a turn is mostly words and blows.

**More cinematic and dramatic**, on the 3D field (the flat field keeps its
own look, but the freeze, the slow motion and the bars play there too). One
switch, `DuelRules.cinematic` (on; `DuelRules.set_value("cinematic",
false)` for a phone that struggles), and every number a named constant with
a line saying what it is (`DuelScreen`, and the camera's in `DuelField3D`,
"camera"):

- **The camera moves.** `DuelField3D.cam_shot(pos, look, dur, fov)` puts
  it anywhere, looking anywhere, the lens tweened too (`_cam_to` takes a
  fov now; `set_home` keeps a film's lens as `_home_fov`), the idle drift,
  shake and punch still laid over it. On an attack it pushes in low behind
  the attacker over 0.3 s (`SHOT_IN`; `shot_behind`: 5.4 m back, 2.5 to the
  side the middle of the field is on, 1.7 up, lens 40), looking across at
  the target, then whips to where the blow lands as it lands (`SHOT_WHIP`
  0.26, a lunge's 0.14; `shot_close`: 5.2 m short of it, 1.9 aside, 2.5
  up, lens 37; a blow on Life, which lands beyond the row, from 8.4 m back
  and 3.8 up so the row is in the frame), and goes home 0.4 s after the
  attack's last blow. The move's name keeps to its Totem as the camera
  moves (`MoveLabel.follow`), and a 2D nudge (the windup, the knockback)
  is read through the camera's own axes now (`px_per_unit`,
  `_cam_right`/`_cam_forward`): from behind a Totem a metre to +x used to
  come out as 1 px, and a 28 px step threw the model 28 m off the field.
  While the player chooses an answer the camera comes off the attacker's
  shoulder so the whole board can be read (`begin_respond`). Films (the
  White Sky, `spec.film`) keep their directed cameras: none of this runs in
  one (`_cine()`).
- **Hit-stop.** A blow of 50 or more (`HIT_STOP_DAMAGE`), one on a
  weakness, or a natural 20 (`fx_roll` leaves the roll on the strike) stops
  the clock at 0.08 (`HIT_STOP_SCALE`) for 85 ms of real time
  (`HIT_STOP_MS`), a frame or two after the impact so the sparks are out,
  then runs it back up over 130 ms (`HIT_STOP_RAMP_MS`), the finishing
  blow's own ramp (`_time_ramp`, shared now). Never above Fastest, in a
  film, or while the finishing blow or another freeze has the clock
  (`_may_slow`); the clock is set straight whatever ends the duel or the
  screen (`_time_gen`: a ramp still running leaves it alone from then on).
- **Knockouts.** A close-up (`shot_ko`: 3.4 m in front, short of the row
  across, 1.5 aside, at head height, lens 38) and the crystal's burst in
  slow motion, 0.4 for 400 ms real then back over 250 ms (`KO_SLOW`,
  `KO_SLOW_MS`, `KO_SLOW_RAMP_MS`); KNOCKED OUT sits higher, clear of the
  toasts in the middle.
- **Big calls.** A call of tier 3 and up (`HERO_TIER`) and every Ascension:
  as the card lands the camera cuts to the floor in front of the Totem
  (`shot_hero`: 3.3 m out, 1.3 aside, 0.45 up, lens 44; an Ascension from
  1.7 times as far, back from its pillar of light) and rises to its eye
  line over the wait, the lens punched.
- **Black bars** top and bottom, 8% of the screen each (`LETTERBOX`),
  eased in and out over 0.3 s of real time (`LETTERBOX_SECS`), for a Summon
  (up until the Demigod has landed) and the finishing blow
  (`DuelScreen.Letterbox`, on the overlay). The Life number of the
  finishing blow sits under the top bar.
- **The grade.** The glow spikes on an impact, 0.55 to 0.9 and back over
  0.4 s (`impact_glow`: `GLOW_SPIKE` 1.65 times `GLOW_BASE`,
  `GLOW_SPIKE_SECS`; half a spike on a small blow, more on a knockout, an
  Ascension and a Summon landing; a film's 0.8 is its own base), and the
  colour drains while the clock is slow, saturation 1.12 to 0.72
  (`slow_grade`, `SAT_BASE`, `SAT_SLOW`, in real time).
- **The far blur.** A `CameraAttributesPractical` on the field's camera,
  only at `Gfx.level()` 2 (Forward+ on a Mac, or a phone set to Full; the
  phone's Smooth and the Compatibility renderer never pay for it), with a
  gentle far blur (`DOF_AMOUNT` 0.055) that starts 2.6 m past a shot's
  subject (`DOF_MARGIN`) and comes in over 7 m (`DOF_TRANSITION`);
  `cam_shot` and a `cam_focus` of 0.3 or more turn it on, `cam_home` eases
  it off. A film has none.

```sh
# stills of all of it (the attack shots at four moments for your blow and the rival's, the knockout
# close-up at the crystal, the burst and the dust, the hero shots, a Summon's bars, the finishing
# blow; `flat` the flat field; `pace` prints the waits at Normal, old and new):
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 30 \
    res://tests/duel_cine_shot.tscn -- <dir> [attack] [ko] [call] [summon] [finish] [pace] [flat]
# the pace of a whole duel, headless (prints when each turn begins; --plain: no freezes or slow motion):
godot --headless --fixed-fps 30 res://tests/duel_film.tscn -- 1280x720 3 8 600 tidegrove 30 --plain
```

`duel_cine_shot` checks for itself that the camera pushed in and came home,
that the clock stopped and was set straight, that the bars came and went and
the knocked-out slot cleared. Tests with the changes: `load_all` 0 failed;
`duel_sim -- 300` 0 invariant errors, first player 53%; `duel_monkey -- 4`
and `-- 4 --3d` no script errors; `duel_cine_shot` (every part, and `flat`)
no problems; `duel_notes_shot -- ko reading` no problems. The Duel Lab's
tuning panel doesn't list `cinematic` yet (its rows are named in
`duel_lab.gd`'s `TUNE_LABELS`); `DuelRules.set_value` reaches it.

### A more dramatic duel (5 November)

Gary (5 November, having played the 4 November build): "Make the battle
look better. At the moment it looks boring. I want it more dramatic." The
camera and the clock were done the day before; this is the spectacle
itself, on the 3D field, with `DuelRules.cinematic` on (nothing of it
without, and nothing of it in a film: `DuelScreen._cine()`,
`tests/duel_film_check.tscn` plays Bram's filmed duel and checks none of
it creeps in). Every number is a named constant with a line saying what it
is: "the stage" at the top of `DuelField3D`, "the drama" in
`DuelStrikeFX`, and the screen's in `DuelScreen` ("the drama").

- **The arena is a stage** (`DuelField3D.dress_stage`, as the field is
  built; `_undress` for a film). The surround is darker and the Circle the
  lit thing in it: the ambient light down (`AMBIENT_ENERGY`), the contrast
  up, the warm key light over the Circle stronger (`HALL_ENERGY`) and the
  scenery painting dimmer (`BACKDROP_DIM`); a cool rim light from the far
  side edges every Totem (`RIM_COL`, `RIM_ENERGY`, `RIM_PITCH`); three
  shafts of light hang over the far half of the field and sway
  (`SHAFTS`, `SHAFT_*`; `DuelStrikeFX._shaft_tex`); embers of the arena's
  colour whirl up through the motes (`EMBERS`); the sigils breathe
  (`RING_BREATHE`) and the floor glow under a Totem pulses with its lamp
  (`GLOW_PULSE`); the screen's edges are shaded over the field, under the
  HUD (`DuelScreen.STAGE_SHADE`). A Totem that acts gets a flare of its
  sigil and a ring running out from its feet (`act_pulse`).
- **An attacker gathers its power** before the blow (`DuelStrikeFX.charge`,
  `DuelScreen.CHARGE_SECS`, under the windup and the Fate roll): motes of
  its element drawn in to its body out of the air, a glow swelling there,
  a ring of its light tightening on the floor under it, its lamp swelling,
  and the Totem itself swelling a little (`CHARGE_SWELL`); the blow ends
  it in a blink (`Charge.end`, `_end_charge`), or it ends by itself if the
  attack comes to nothing (`CHARGE_MAX_SECS`).
- **A heavy blow throws things out** on top of its element's own impact
  (`DuelStrikeFX.heavy`, from `DuelField3D.strike_impact` with `drama`): a
  white-hot core, a shockwave ring standing up at the point of impact,
  splinters of the element's light flung out and falling (`_shard_tex`),
  and the mark the blow leaves on the floor (`floor_mark`: a scorch for
  fire, earth, venom, metal and the dark elements, a pale pool of the
  element's light for the rest, lingering `HEAVY_MARK_SECS`). A small blow
  gets the core and a few splinters.
- **The whole picture takes the blow** (`DuelScreen._blow_lands`): the
  picture is punched from where it landed, a radial smear and a chromatic
  split for a few frames (`DuelField3D.impact_punch`,
  `assets/shaders/duel/impact_punch.gdshader`, the field container's own
  material, only at `Gfx.level()` 2: a Mac, or a phone set to Full), the
  camera kicked back and springing (`cam_kick`, `KICK_BIG`/`KICK_SMALL`,
  `KICK_SPRING`), and the screen's edges flaring in the blow's colour
  (`_vignette` with `k` under 1: `WASH_BIG`, `WASH_SMALL`, `WASH_KO`,
  `WASH_LIFE`; yours on your own Life stays the full red it was). A struck
  Totem flares white-hot (`HIT_FLASH_COL`; the number carries the red),
  squashes and springs back (`HIT_SQUASH`), and is thrown back away from
  whatever struck it, further the harder the blow (`KNOCKBACK_PX`,
  `KNOCKBACK_PER_DAMAGE`, `KNOCKBACK_MAX`).
- **Calls, Ascensions and the Demigod**: a called Totem arrives in a rune
  circle spinning up under it, halos of its light rising up its body and
  tightening, splinters thrown up (`DuelStrikeFX.arrival`; an Ascension's
  is gold, the picture punched and the edges in gold); the Demigod's
  landing stands a shockwave up, rolls dust out low across the floor,
  throws stones, and sends a second wave of its light a beat after the
  first (`DuelStrikeFX.landing`).
- **Low Life beats like a heart** (`DuelViews`: under `LOW_LIFE` of full
  Life the number and the bar pulse red, quicker the lower it falls).
- **By device**: particle counts are scaled by `DuelField3D.fx_scale()`
  (all at level 2, 0.7 on a phone's Smooth, under half on the phone link),
  the rim light and the shafts need level 1, the punch shader level 2;
  `DuelField3D.preview_level` lets a test dress the stage as a Mac would
  (software GL here is Compatibility).

```sh
# the stage at rest (both rows full, the shafts and embers), every part of the drama, dressed as a Mac would have it:
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 960x540 --fixed-fps 30 \
    res://tests/duel_cine_shot.tscn -- <dir> arena attack ko call summon finish preview    # `plain`: cinematic off
# the film guard: Bram's filmed duel, checked for any of the dressing or the drama having crept in:
xvfb-run -a ... res://tests/duel_film_check.tscn -- <dir> [seconds]
```

Checked (5 November): `load_all` 0 failed; `duel_sim -- 200` 0 invariant
errors, 25.8 turns, first player 52%; `duel_cine_shot` every part with
`preview`, problems none, the stills looked at; `duel_film_check` problems
none; `duel_monkey -- 1 --3d` no script errors. The impact punch and the
Forward+ look weren't seen here (software GL): worth a look on the Mac.

### The moving duel camera (8 November)

Gary (8 November): "During battle can we have the camera pan around the
playing board so we can watch whats happening from all angles and have a
button at the top if players would rather have it locked like it is now."

**Moving (the new default).** On the 3D field the camera's home stops being
one place and becomes a path (`DuelField3D`, "the moving camera"): it
travels slowly round the Circle, a lap in about 80 seconds
(`ROAM_SPEED` 4.5 degrees a second, a little quicker and slower as it goes,
`ROAM_SPEED_SWAY`), looking down from 28 to 40 degrees (`ROAM_PITCH`,
`ROAM_PITCH_SWAY`; never under `ROAM_PITCH_MIN` 20 on the path) and coming
in and out a little (`ROAM_DIST` 13.4 m, `ROAM_DIST_SWAY`), lens 34
(`ROAM_FOV`), looking a little short of the middle towards itself
(`ROAM_NEAR`) so the Circle sits up clear of the hand. Every side of the
board is seen in a lap, the rival's end included. What the duel does still
takes it where things happen: the attack shots, the knockout close-up, the
hero shot of a big call and a Summon's descent are the 4 November shots as
they were; a Totem called (below tier 3, which has the hero shot) is now
watched from round in front of it as it arrives (`roam_view`: as near its
front as `VIEW_ROUND` 70 degrees, never more of a swing than `VIEW_SWING` 60
from where the camera is, 21 degrees above it, about 9 to 10 m off, for
`VIEW_SECS` 2.6); and a lean (`cam_focus`: a Rite on a Totem, an answer
being chosen) leans in from the path rather than from home (`roam_lean`).
When a shot ends the camera flows on from wherever the shot left it
(`_roam_from_here`), not back to home.

**The player's choices are never harder.** Whenever the player has
something to choose on the field (their turn's choosing, a slot to pick,
an answer, a lesson from Bram's memory up: `DuelScreen._choosing()`, set on
the field every frame as `roam_hold`), the path is the true home view, and
once settled it is exactly home (`_at_home`; `roam_home()`), so every slot
and tap target is where the locked camera has it. It comes home in about
two seconds (`ROAM_HOLD_SMOOTH`); a Totem just called is watched at least
`VIEW_HELD` 1.1 s first. It moves on again as soon as the action plays out,
and all through the rival's turn. Fast and Fastest move it quicker
(`pace`).

**How it moves.** Nothing on the path is a tween: its turn round the
middle, its height, its distance, what it looks at and its lens each follow
their goal on a critically damped spring (`_smooth`, `_smooth3`;
`ROAM_SMOOTH` 1.5 s, quicker out of a shot but never quicker than
`ROAM_QUICKEST` 0.3 s, which is gentler than the locked camera's own
cubic way home), so it eases off and in and never jerks. Moving, the lens
is kept clear of every Totem's body and above the mat (`_clearance`:
`CLEAR_R`, `CLEAR_SOFT`, `CLEAR_ABOVE`, `MAT_CLEAR`), eased in as the path
takes over (`FOLLOW_IN`). The Totems' name plates keep the size their slot
looks from where the camera is (`depth_k`; 1 at home and when locked). The
idle drift, the shake, the kick and the punch are laid over it as before.
Cost: a few sums a frame.

**The button.** At the top, left of the Speed button: "Camera: Moving" /
"Camera: Locked" (`DuelScreen.cam_btn`, `_set_camera`), kept in
`Game.settings.duel_camera` ("moving" by default, or "locked") and saved at
once; Options has it too ("Duel camera", Moving / Locked, under Battle
speed). **Locked is exactly the camera as it was** (`roam_on` false: none of
the above runs, the plates keep their row sizes).

**Untouched:** a filmed duel (the White Sky's, `spec.film`) never moves on
its own (`set_roam` is never called for one, so its `set_home`/`cam_home`
work as before); the flat 2D field has no camera and no button; Summon
videos, puzzles and lesson duels play as before (a lesson up holds the
camera home).

```sh
# the moving camera: a lap of the path (stills every `every` s), the player's choosing (exactly home),
# a call on each side, an attack's shots and back onto the path, the button (locked and saved, moving again):
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 30 \
    res://tests/duel_camera_shot.tscn -- <dir> [path] [choose] [call] [attack] [button] [every=12] [nostills]
```
`tests/duel_cine_shot` now sets the camera to locked, since its checks are
the locked camera's.

### The arena's look (18 November)

Gary (18 November) asked how to make the game look like the newest Final
Fantasy games, said yes to a look pass on the duel's arena first, and made
the seven points a rule for every update (the standing rule, top). The
arena had a flat fill light, a painted floor as smooth as glass to the
light, Totems with their colour and nothing else, metal that reflected the
black beyond the Circle and no grade but contrast; and fourteen Totems'
bodies glowed with their own paint at 0.8 (their `coat_emission`,
`cream_emission` and `gold_emission` materials: the glow map was the colour
atlas), so no light, shadow or reflection could shape them and they read as
painted toys. Each part is a switch in `DuelField3D.LOOK` (`ao bounce haze
floor skin lit probe grade`); `look_on()` as the field is built,
`_look_arena()` for each arena (and a Terrain Rite's new ground: the floor's
maps fade in with it and the grade eases over), `look_off()` in a film.

| Part | What it is | Mac (2) | iPhone Smooth (1) |
| --- | --- | --- | --- |
| `ao` | the small shadows where things meet (SSAO `AO_*`): feet on the stone, under a belly | yes | yes |
| `bounce` | light bouncing off what it lands on (SSIL `BOUNCE_*`) | yes | no |
| `haze` | a thin haze over the Circle lit only by the lamps in it (volumetric fog `HAZE_*`): each Totem's lamp (`HAZE_LAMP` 1.6) and the key light (`HAZE_HALL` 0.6) light the air, a blow's, flash's, missile's or Summon's light only a touch (`HAZE_FLASH` 0.12: at the full 1 a blow landing lit the haze into a white fog over the whole Circle and its target was lost in it); the sun and the rim light don't (a veil), and the black beyond the scenery takes it too (`sky_affect` 1: the painting's top edge was a hard line) | yes | no |
| `floor` | the floor painting's normal and roughness maps (`tools/derive_maps.py`, which takes a painting now: `assets/art/mats/mat_<arena>_normal.png`, `_mr.png`, 1536), `FLOOR_NORMAL` 0.7 | yes | yes |
| `skin` | each Totem's and Summon's normal map from its own atlas (`tools/derive_creature_maps.py`, new: the islands found from the model's UVs, each island's paint filtered on its own and carried past its edges, so no ridge round an island; `<id>_normal.png`, 1024, all 41 made), `SKIN_NORMAL` 0.55; not on eyes, mouths, tongues, glossy bits or anything see-through | yes | yes |
| `lit` | the fourteen self-lit coats lit by the stage instead, keeping `LIT_GLOW` 0.22 of warmth (`LIT_NAMES`; a glow map of its own, eyes, fire, magma and the phoenix keep theirs); on the stage only, so a film's Totems are as they were | yes | yes |
| `probe` | the arena reflected (`ArenaProbe`, drawn once for each arena, `PROBE_*`): brass, gold and steel shine with the floor's gold rings and the scenery | yes | yes |
| `grade` | one colour grade for each arena (`ARENA_GRADES`, as `AshfordVillage.GRADES`): Emberforge ember gold, the Tidegrove teal shadows, the Veilwild violet, Ironstone warm stone and cool shade, Solhaven white gold, Ashford lantern-lit green | yes | yes |

Also: the Mac's frame-rate guard, at its last step (`Gfx.Guard._lean_now`),
drops the haze with the bounce light now (the village's too).

What it costs: SSAO a pass at half size (the village already has it on
both); SSIL and the haze on the Mac only; the normal maps one texture read
on each Totem's and the floor's pixels (about 36 MB of new pictures on disk,
1024 each, VRAM-compressed in the game; only the duel's six are loaded); the
reflection six small pictures once an arena; the grade one lookup a pixel.

Seen (Forward+ through lavapipe, `tests/duel_look_shot`): the biggest change
is close in, on the Totems (the Gilded Sentinel and the Ironhide have form
now: shaded sides, highlights and the floor's light in their metal, where
they were flat glow); the haze holds each Totem's light in the air round it
(the Blazehound's fire warms the air behind its head); from home, at the
size of a phone, the change is gentle (deeper shade, a little atmosphere,
each arena's grade). What wasn't seen: anything moving (the floor's maps
show most as the lamps and flashes move over it), the real frame rate.

```sh
# each arena from home and close on the brass, the fur and the gold; `before` all of it off,
# `only=a,b` just those parts, `phone` as an iPhone on Smooth (level 1):
VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a -s "-screen 0 1280x720x24" \
    godot --rendering-driver vulkan --resolution 960x540 --fixed-fps 30 \
    res://tests/duel_look_shot.tscn -- <dir> [before] [only=...] [phone] [arenas=a,b] [views=home,brass,fur,gold]
# a creature's normal map (or every one that hasn't one), and a floor's maps:
python3 tools/derive_creature_maps.py assets/models/creatures/<id>.glb     # or --all [--force]
python3 tools/derive_maps.py assets/art/mats/mat_<arena>.jpg --size 1536
```

A new Totem or Summon model needs its normal map made (`--all` makes every
one missing, but never over a maker's) and `godot --headless --import`.

Gary (18 November): **no** to making the flash smaller as a blow lands (on
the Mac it hides the Totem being hit for a moment). It stays as it is; don't
offer it again. Gary's own Tripo3D models
came with their maker's normal and roughness maps, which
`tools/split_creature.py` dropped until 18 November (it keeps them now:
"People's surface detail", in the look pass); his originals of the ten in
the game would give them truer ones than these (on Still to Make).

### Kaethis, the Hand Before: Bram's god and its cards (5 November)

Gary: "top tier totems that will be under his own god"; he said yes to Kaethis on 6 November (the name, Astral shared with Aster, and the faceless hunter being Kaethis's, kept secret until Interlude A or Part 3). Bram's old god, from the pantheon doc of 4 November: the god of fate and destiny, Astral (shared with Aster, as Pyrrhane and Ysolde share Fire), attribute Resolve, outside every bloc, with no Seat, so no Kingdom Law, no arena and no Blessing (`Lore.GODS.kaethis`; its Divine Gift `foreordained`: draw a card, and the card on top of the rival's deck goes to its bottom, two cards on full Favour; the doc's "look at the top five of both decks and order them" wants a picker, so the Gift's text says what it really does). It isn't in the Duel Lab's patron list or any pool, starter deck or Sigil Cache yet; a 14th god breaks nothing that walks the gods (`GREAT_GODS` stays seven; Standing, the Favour meter, the god seals and the Gift button all go by `Lore.GODS.has` and fall back to the drawn seal while `assets/art/gods/kaethis.jpg` is missing). Its name lives in `Lore.GODS` only: the cards' backstories take `{god}` and `{title}` from there (`DuelLore.backstory`). Eleven cards (`duel_cards.gd`, the KAETHIS section; `DuelSynergy.CARD_GOD` gives ten of them to Kaethis, the Glyph Warden is Aldrith's by its element): the Totems **The Scrivener** (Crystal, 3, 180 HP; Strike the Name pierces Guard), **Loomwarden** (Crystal, 4, 220, Guardian; Tangle Roots), **The Unspent Hour** (Relic tier, 4, 190, Swift; Turn the Glass Staggers), **The Weft Serpent** (Legend, 5, 240; Unravel Marks, Weave Shut +40 on the Marked, `bonus_if_status`) and Aldrith's **Glyph Warden** (Mystic, Relic tier, 3, 180, Guardian and Shelter; Binding Glyph Silences); the Summon **Orlanthe, the Last Page** (Demigod, 7: Final Entry, 140 to one foe through Guard, every other foe Doomed: the new `doom_others` op beside Grondmaw's `stun_others`, in `_summon_strike` and the AI's `_summon_score`); the Rites **Cut Thread** (Dooms a foe) and **Foreordained** (draw, and the new `rival_top_to_bottom` op, scored by the AI's `_rite_score`); the Ward **Already Written** (`foe_rite` → `cancel_rite`, so like the Counter Rune it stops a Summon too); the Relics **Hourglass With No Sand** (a move, The Fixed Hour, 2: 50 and Staggered) and **Knotted Cord** (+30 HP and a card when it falls: `relic_text` now joins a Relic's parts, so one Relic can give two things). Until Gary's paintings and models come each Totem stands as a tinted stand-in (`stand_in` + `stand_in_tint`): the Scrivener a parchment Gilded Sentinel, the Loomwarden a pale Mirewidow, the Unspent Hour a pale-blue Somnowl, the Weft Serpent a parchment Riptide Serpent, the Glyph Warden an indigo Quarry Golem; Orlanthe with no cut-out, scene, model or `summon_orlanthe` stinger falls back as any Summon does (the drawn card in the Summon cinematic, the landing's starlight, the "summon" sound under the duel's music). `DuelGame.demigod_of` now skips a Summon `CARD_GOD` gives to another god, so Aster's sworn aren't offered Orlanthe at full Favour (Aster has no Demigod, as before). Prompts: `docs/card-prompts.md` "Round 9: Kaethis, the Hand Before" (the god's painting, every card, Orlanthe's sky scene, the 3D model lines and the stinger's music prompt). Later, not in this round: the doc's small Kaethis cards (Thread Moth, Spindle Cat, the Written Hound, the Knot-Warden).

The Totem plate's HP figure is fitted to its box since the same day (`DuelViews`: 220 was cut to "22").

**8 November (Gary's files for Round 9):** the Scrivener, Loomwarden, the Unspent Hour and the Weft Serpent are his own now: each has its card painting (`assets/art/cards/<id>.jpg`, at the size he painted it), a battlefield cut-out (`assets/art/creatures/<id>.webp`, cut from the painting with rembg's isnet, 560 px like the others) and his Tripo3D model (`assets/models/creatures/<id>.glb`, readied by `tools/glb_bake_turn.py`, the new `tools/glb_flatten_rig.py` and `tools/split_creature.py`, with its 4096 colour picture beside it, VRAM-compressed), so their `stand_in`s are gone from `duel_cards.gd`; the Glyph Warden is still the indigo Quarry Golem. Tripo's clips came under its own names, so `tools/glb_rename_clips.py` renames them to what `DuelField3D.CLIP_ALIASES` reads before the split: the Loomwarden's `thread_shield`, the Unspent Hour's `time_shield` and the Weft Serpent's `thread_shield` are their `guard`, the Serpent's `attack_strike` its `attack` and its `slither` its `run`; the Scrivener came on the humanoid library (idle, walk, run, punch, sword_swing, fight_stance, hit_react, death, cheer...), so its `sword_swing` is its `attack` (the quill stroke of Strike the Name) and `fight_stance` its `guard`; `death` and `cheer` are read as its ko and victory by the aliases, and it has no spawn clip (the call's light covers it). The Unspent Hour floats (`DuelArt.FLYERS`): a winged hourglass spirit with no feet. **Why the flatten step:** these Tripo exports keep the mesh centred on the origin and lift it onto its feet through the bones, under two quarter-turned nodes (node_0, Armature); Godot draws it where the bones put it but `DuelField3D._merged_aabb` measures the mesh's own bounds through those nodes, so on the field each Totem was lifted half its height into the air (the first render had the Unspent Hour in the sky and the Weft Serpent's head off the top). `glb_bake_turn.py` puts the rest pose into the mesh and `glb_flatten_rig.py` folds the nodes' turns into the root joint (its clip keys turned with it), so measure and picture agree; `tests/creature_peek.tscn -- <dir> creatures/<id> [clips]` renders a model alone (front, three-quarter, back, each clip) and prints its floor and which duel clip each alias finds, and `tests/tree_peek.gd` prints the scene Godot built. Orlanthe's stinger is in (`summon_orlanthe`, his 19.7 s piece as `assets/audio/music/summon_orlanthe.ogg`, the original in `audio/source/`): the duel's music dips under it when the Last Page is called, and in the Night of the White Sky it rings on through the white (`Music.stop` leaves a stinger playing). Kaethis's own painting is `assets/art/gods/kaethis.jpg`, the back view from his set of four Tripo reference pictures (the god is only ever seen from behind; the hooded head sits in the upper third for the seal), so its seal (the medallion `DuelArt.god_medallion` cuts from the hood, on a Totem plate's patron mark and the Favour meter) is cut from the painting now instead of drawn; and his Tripo3D model of the god is rigged as a story character like Warden Hale (`assets/models/characters/kaethis.glb`, `tools/glb_bake_turn.py` then `tools/rig_character.py` with the shared clips, 2.30 m tall, `Figure3D.OWN_GAIT` kaethis), ready for the scenes that will show it; no scene calls it yet. His map of Veyl came too: `assets/art/map/veyl.jpg`, with where each place sits on it noted in `docs/veyl-map-prompt.md` for the "Choose a kingdom" code (drawn by the game since 25 November: `VeylMap`). Details and what was checked: `docs/handover/2026-11-08-files.md`. Still to come for Round 9: the Glyph Warden's painting, cut-out and model; Orlanthe's painting, Summon cut-out, sky scene and model; the five small card paintings (Cut Thread, Foreordained, Already Written, Hourglass With No Sand, Knotted Cord).

**12 November (more of Round 9):** the Glyph Warden is his own now: its card painting (`assets/art/cards/glyph_warden.jpg`, 1254 square as painted), its battlefield cut-out (`assets/art/creatures/glyph_warden.webp`, 560 high, framed as the others; rembg's isnet alone read the inlays' glow as see-through and took a door hinge from behind it, so its outline is isnet's and its inside u2net's solid figure, filled) and his Tripo3D model (`assets/models/creatures/glyph_warden.glb` + `_atlas.png` at 4096; its `ward_hold` renamed `guard`, its `dash` is read as run; bake, flatten, split as the others), so its `stand_in` is gone. Orlanthe has its card painting (`cards/orlanthe.jpg`, 1060 × 1484, the 5:7 of a Summon card) and his Tripo3D model (`assets/models/summons/orlanthe.glb` + `_atlas.png`, the same three steps, `ward_hold` as guard): `DuelField3D.summon_descend` brings it down the beam onto the field on its `spawn` clip, as the four Demigods'. Foreordained and Already Written have their paintings (`cards/foreordained.jpg`, `cards/already_written.jpg`). He sent Orlanthe's summon clip too (10 s, 1280 × 720 at 24 fps, with its own choir and sound): the first Summon clip in the game, as `assets/movies/summons/orlanthe_full.ogv` (all of it) and `orlanthe_short.ogv` (4.6 to 7.4 s of it: the book opening, the column of light, the figure in the Circle among the pages; a quarter-second fade at the end), Theora at 24 fps as made (his master and the short cut as .mp4 on the "films" release, for the apps). Since then a Summon whose clip plays doesn't start its stinger under it (`DuelScreen.fx_summon`): the clip's own sound and the stinger were two pieces of music at once; with Summon videos Off, or a Summon with no clip, the stinger plays as before. A filmed duel (`spec.film`, the Night of the White Sky) plays no clips at all (`fx_summon`, `fx_call`): its overlay is hidden, so before this Orlanthe's clip would have played unseen, its sound over the film for ten seconds and the card marked as seen; the memory keeps its own Summon and the stinger ringing into the white. Orlanthe's Summon cut-out and sky scene are still to come (both are needed for the drawn Summon scene, `SummonCine.has_art`, seen only with Summon videos Off; until both come that falls back to the drawn card). Still to come for Round 9: those two, and the paintings of Cut Thread, the Hourglass With No Sand (`hourglass_no_sand`) and the Knotted Cord. Details: `docs/handover/2026-11-12.md`.

**12 November (afternoon), Gary's yeses:** the Glyph Warden "barely moves" (a stone slab), so its purple and gold markings glow: `tools/split_creature.py --glow=rune` makes its emission map (`creatures/glyph_warden_glow.png`, 1024: the saturated violet inlays lifted towards a bright glow of their own hue, and the gold trim; 11% of the atlas) and `DuelField3D.FLARE` (`{"glyph_warden": 2.0}`) breathes it a little at rest and blazes it up over each strike (`_flare` from `play_clip(..., "attack")`, through `Slot.glow_boost` in `_tint_model`). Only its front carries the markings, so it stands in a ring of its own glyphs on the ground (yes from Gary the same afternoon: `assets/art/fx/glyph_ring.png`, drawn by `tools/make_glyph_ring.py`, violet diamonds edged in gold and the arches of its inlays; `DuelField3D._glyph_ring`, `GLYPH_RING` 2.5 m inside the 3.1 m rune circle): it breathes with the markings, turns slowly against the rune circle, blazes up and out a tenth as it strikes, throws up violet sparks (`rise` from `_flare`) and goes out as it turns to glass, so the glow shows from behind too; `tests/totem_peek.tscn -- <dir> <yours> <theirs> [arena] strike|strike_theirs` takes stills through a strike. In the Night of the White Sky the Last Page's camera moved (Gary: "we want to see it"; `WhiteSky.CLIMAX`): Orlanthe came down behind Bram's middle Totem, seen from low behind him; now the camera is behind him and to his right, above his head and back far enough that all 4.8 m of Orlanthe stands in the picture once it lands (from (2.0, 2.4, 12.0), lens 42; the descent ends 0.4 m higher and 0.6 m further back, looking at (0, 2.0, −0.8)), his back low on the left, the Unspent Hour beside him, the hunter's pack to the right. (A nearer camera between his Totems, tried first on the watched duel, cut it off at the waist once the duel was played and the Loomwarden had fallen.)

**12 November (late afternoon): every effect on the one it's on** (Gary: "Show the silence - let's add that every effect shows on the person affected somehow - and yes to glow on other creatures"). While a condition, a boon or a shield lasts, the Totem carrying it shows it (`DuelStatusMarks`, `scripts/duel_ui/duel_status_marks.gd`, kept up by `DuelField3D._sync_marks`): a badge over its head with the effect's sign on a dark disc in its colour (`BADGES`, signs from `tools/make_status_icons.py` in `assets/art/fx/status/`), all its badges in one row facing the camera and popping in as each lands; a turning ring of its colour on the ground; and a sign on the body (flames, bubbles, ice, roots, a stone tint, rain, a trembling, a halo, a bubble of shield thinning as it wears, and so on; Asleep, Stunned, Confused, Charmed, Blessed and Possessed show at its head in their own way instead of a badge). The Silence shows as the Glyph Warden's ring of glyphs leaping from under it onto the Totem it silences (`glyph_leap`, from `DuelScreen.fx_status`) and staying round its feet and head while it lasts. The Scrivener, Loomwarden, Unspent Hour and Weft Serpent glow too (`tools/add_glow.py` writes a glow map into a model already in the game; `FLARE`, `GLOW_TINT`: each in a colour of its own, with a rim of that light round the body, faint at rest and blazing as it strikes). `tests/status_marks_peek.tscn -- <dir> [arena]` takes them all. **That evening** (Gary: yes to three more): a dot under each badge for each turn the effect has left (lit, then faint as they're spent; none for one that lasts until cured), every effect with a badge now; tapping a badge opens what that Totem's effects do (`DuelEffectTip`: each one's badge, name, kind, how long it lasts and what it does, the tapped one first); and the creatures from the other gods that barely move when they strike (measured from their attack clips by `tests/motion_probe.gd`: the Hearth Salamander, River Hound, Veilfox, Elderbark, Ashen Drake, Quarry Golem, Somnowl, Emberwisp, and the Lantern Moth, which has no attack clip) get the rim of light in their element's colour, blazing as they strike (`DuelField3D.RIM_GLOW`). **And that night** (Gary: "do 3 only"): a badge on one of your own Totems glows gold when you have something that would cure that condition (a Rite in hand that clears it, an Ascension for that Totem, or your Divine Gift if it's Dawn's Mercy or, for Body conditions, Regrowth), breathing bright when you could do it now and faint while you can't yet (`DuelScreen._cures`); the tap panel names the card.

### Synergy: families, side by side, reactions, bonds, chains and the gods (28 October)

Gary (28 October): "to add synergy to the card game how would i go about
doing that", then of the five ideas sent back "i like all of that lets add it
all just make sure we put the training throughout the game so the player
fully understands the game", and "i also want all cards linked to a god it
doesnt have to be one of the main 7 but that means each will work for or
against depending where your battling and where standings are with
different gods". The data and words are in `scripts/duel/duel_synergy.gd`
(`DuelSynergy`); `DuelGame` applies them (its "synergy (28 October)"
section). `DuelGame.synergy` says which are on in a duel: all, as
`DuelRules.synergy` (the Lab's tuning list has it); none in the Lantern
lesson (`spec.tutorial`) or on a set board unless it names the ones it's
about (`puzzle.synergy`); `spec.synergy` names them for any other duel.

- **Families** (`DuelSynergy.FAMILIES`, `FAMILY_OF`): seven kinds across the
  elements, printed on the card after BASIC TOTEM. With another of its
  family on its side, each has its family's Kinship: Hounds (Pack: 10 more
  for each other Hound), Foxes (Trickery: +3 on Fate rolls), Cats (Prowl:
  Swift), Winged (Flight: Life over the Totem opposite, never past a
  Guardian), Scaled (Shed Skin: heals 10 a Dawn for each other), Shells
  (Hardened: 10 less from every attack) and Stoneborn (Rockslide: the free
  Strike 20 more). Two new Rites: Pack Howl (Hounds 20 more this turn; in
  Dask's deck) and Call of Kin (search a Totem of a family you have out); both
  in the Codex pool, both with stand-in paintings until Gary's.
- **Side by side**: two Totems of one element in neighbouring slots each deal
  10 more; Shelter (Shellguard, Gilded Sentinel: the Totems beside it take 10
  less from attacks), Rally (Emberwisp, Dawnling, Shieldhound: 10 more) and
  Tend (Lantern Moth, Bloomsprite: 10 at Dawn) are keywords
  (`DuelCards.KEYWORDS`). The computer places Totems for it
  (`DuelAI._beside_value`).
- **Reactions** (`DuelSynergy.REACTIONS`): a hit of one element on a Totem
  with a certain condition: Melt (Fire on Frozen: 20 more, Soaked), Shatter
  (Earth or Metal on Frozen: double), Steam (Tide on Burned: 10 more,
  Blinded), Flare (Fire on Poisoned: 20 more, the poison gone), Conduct
  (Storm on Soaked: 20 to each Totem beside it), Freeze (Frost on Soaked:
  Frozen), Overgrow (Verdant on Soaked: Rooted), Firestorm (Storm on Burned:
  20 more, the Totems beside it Burn), Rend (Metal on Bleeding: 20 more),
  Nightmare (Psychic on Asleep: 20 more, and it stays asleep). Attacks and
  damaging Rites both react; the aiming chip names the reaction.
- **Bonds**: four more (Flood, River Hound and Brookfin: 40 to every Totem
  across and Soaked; Lantern Watch, Hallowed Hound and Lantern Moth; Rime
  Runes, Rimecub and Runeowl; Night Sky, Starling and Duskstalker). A Totem
  can be in more than one now (`DuelCards.bonds_of`; Brookfin's other is
  Riverwall with Shellguard).
- **Chains** (`DuelPlayer.cards_played`): every card played on your own turn
  counts; the third costs 1 less (`DuelGame.chain_discount`), and a Combo card
  played third or later does more (a Totem comes in Empowered; a Rite deals
  or gives 20 more): Sparkkit, Mirewidow, Burrowmole, Runeowl, Firebrand,
  Thunderclap, Jagged Shards, Siphon Rune, Rejuvenate, Bulwark, Forge Edge.
  The turn line counts the chain.
- **The gods** (`DuelSynergy.god_of`): every card answers to one, printed at
  its foot: its element's god, or (`CARD_GOD`) Ysolde for the fire that
  unveils and a god for each card of no element. Two lesser gods are new:
  Ellowen, the Lantern Keeper (spirit; Ashford's Lantern Festival is hers)
  and Orrun, the Stone Warden (earth). Each Circle is a god's ground
  (`ARENA_GOD`: Ashford Ellowen's, Solhaven Solmaris's...; a Law's god's
  ground under a Law; `spec.place_god` says otherwise, "-" for nobody's: the
  Thornwood campfire and the road). A card is Graced on its god's ground or
  when its god is Pleased with you (Standing 2 and up), Shunned on its god's
  rival's ground (`RIVALS`) or when it's Displeased (-2 and down); both cancel.
  A Graced Totem hits 10 harder, any other Graced card costs 1 less; Shunned,
  10 less or 1 more. The player's standing comes from `Standing.value`
  (`DuelScreen._player_standing`); a rival's from their patron. A ribbon on a
  hand card and a tag on a plaque say which; the corner says whose ground.

Where it's taught, each the first time it matters (`DuelTutor.lesson`, kept
for How to Duel's new chapters: Working together, Families, Side by side,
Reactions, Chains and Combos, The gods' grace; and its own riddle):

| Where | What | How |
| --- | --- | --- |
| Tam's friendly game | chains, Combo | a memory of Bram as the player's second card goes down (2 November; until then Tam said it in his own words, `spec.teach`, `teach_lines`, gone); a note after a win |
| Nell's friendly game | whose ground, Graced | a memory of Bram at the first turn, four lines: Ashford's Circle is Ellowen's (2 November; until then Nell's own lesson); a note after a win |
| Bram's campfire, Dask on the road | families, side by side, Shelter/Rally/Tend, reactions | Bram, the first time each happens (`lessons`); Dask's pack and his steel (Pack Howl, Rend) bark it |
| Hale at the gate | Shells, Shelter, Solmaris's ground | his Gate Watch stands shoulder to shoulder |
| Wren | chains | "Quick hands" |
| Ser Aldric | the gods | Solmaris keeps her own on the Sunspire |
| Bram's Riddles | one each | The Pack, Side by Side, Steel Finds the Wound, Third Time, Old Friends, Whose Ground |

Checked: `tests/synergy_test.gd` (every family, reaction, the chain and
Combo, the gods' grace by ground and standing, the bonds, every card has a
god), `puzzles_test` (all thirteen riddles), `duel_sim -- 1000`: 0
invariant errors, first player 51%, the decks within a few points of where
they were (Emberstorm 59%, Tidegrove 52-56%, Ironstone 41-44%, Veilwild 45%;
before, 58/56/43/44), duels about four turns shorter; `--synergy=kin,side`
turns only some on. `friendly_sim`: Tam 80% (82% before), Nell 54% (50%).
`fire_sim` now sets the campfire up as the screen does.
`tests/synergy_shot.tscn -- <dir>` takes stills.

### The turn, Stances and answers (Phase A of the deeper duel, 23 October)

**Since 27 October the turn's phases are off** (`DuelRules.phases`, false;
Gary: "I don't like the different stages of the fight, let's go back to how
we used to have it"): the whole turn is one free Main, calls, Rites, Wards,
Stances, Shifts and attacks in any order, the big button says END TURN all
turn, no band is built, and the start-of-turn and end-of-turn work happens
as before. Everything else from Phases A to E stays (Stances, answers and
chains, the Oaths Gary likes, and the rest). The Duel Lab's "Turn phases"
row turns them back on; `tests/phase_test.gd` checks the phase rules with
them on and the rest both ways. What follows describes them on.

Gary (23 October): "I want all of those added to the duels ... more like
Yu-Gi-Oh", built in phases A to E, each merged as it passes. Phase A is the
shape of a turn and answering on the rival's turn.

- **The turn has phases** (`DuelGame.phase`, `PHASES`): Dawn (conditions, the
  Law) · Draw · Main (calls, Ascension, Wards, Summons, Stances, Rites,
  Shifts) · Clash (attacks) · Main II (a Rite or a Shift) · Dusk. A band under
  the rival's plate names the one the turn is in (`DuelViews.PhaseBand`); the
  big button says where the turn goes next (TO CLASH, MAIN II, END TURN) and
  sends `{type: "next"}`, while "end" ends the turn from anywhere; a phase with
  nothing to do in it is skipped (`next_phase`, `clash_worth`, `main2_worth`).
  `phase_problem(kind)` is why an action can't be done now, and the screen
  says so on the card or the move ("Attacks come in the Clash"). The
  computer only offers what its phase allows (`DuelAI._candidates`) and asks
  for "next" when nothing's worth doing. The Lantern Duel's lessons were
  written before the phases: when Bram asks for an attack in the Main, the
  Clash comes by itself (`DuelHuman.choose_action`), and Corin's script moves
  the phase on for a step that needs a later one (`DuelHuman.Scripted`).
- **Stances** (`DuelTotem.stance`, `{type: "stance", totem, stance}`, free,
  in the Main, only for a Totem that could attack this turn): Strike;
  **Guard**, half of every blow turned aside until its owner's next turn and
  no attack; **Rest**, mended `DuelRules.rest_heal` now and `rest_essence`
  Essence held over to the owner's next turn, no attack or Shift, and it
  stays put. A stance is what a ready Totem does with its turn instead of
  striking, so a Totem called this turn (or asleep, stunned, frozen) has none
  to take; Rest's Essence comes at the next turn so a rest can't be turned
  into a call the same turn (with it paid at once the computer rested every
  Totem that couldn't attack and duels ran to the turn limit). The badge is
  on the nameplate, the pose on the model (`DuelField3D.set_stance`: a
  guard or rest clip when the model has one, else a held pose). The computer
  weighs Guard by the biggest blow that could land on the Totem (halved, and
  how likely it is to be the one hit) and Rest by the mending, against the
  Totem's best attack (`DuelAI._candidates`).
- **Answers** (Counter Rites, `"answer": true` with `"answers"` naming the
  events: attack, rite, call, ward, ward_spring): played only on the rival's
  turn, in the **response window** (`DuelGame._window`) that opens after an
  action is declared and before it lands. The rival of whoever acted is
  asked first (`choose_response(game, pi, event, cards)`); an answer can be
  answered by the other side, up to `DuelRules.chain_max` deep, and the chain
  resolves last in, first out: a cancelled answer does nothing, and the
  action stands or falls by what's left (`_resolve_answer`). Eight across the
  elements: Null Sigil (cancel an attack), Ashen Shroud (half its damage),
  Shieldwall Call (a Guardian takes it), Undertow Glyph (a Rite back to its
  hand, undone), Quicksilver Step (the Totem attacked swaps slots and the
  blow lands on what's there now), Root Toll (Essence when they call),
  Whisper of Pages (a card when they set a Ward), Rune Break (a Ward spent
  for nothing as it springs). Two Wards play from the hand too, once each a
  duel (`"from_hand"`, `DuelPlayer.hand_wards_used`): Lightning Reflex and
  Hushed Counter. Wards in their slots still spring by themselves, and a
  spring can be answered. An answer on the chain still counts among its
  owner's cards (`DuelPlayer.answering`, for the sim's card count). Essence
  left over from a turn is lost at the next Dawn anyway, so keeping some back
  for an answer is the real cost of answering. The screen's Respond strip
  (`DuelScreen.begin_respond`, `RespondStrip`): what's coming, the answers in
  hand (greyed when they can't be paid for), a countdown bar
  (`DuelRules.respond_secs`, stopped by the pause menu with the tree) and
  "Let it be"; a tap away from it lets it be. Options: "Ask me to respond:
  Always / Only when I can / Never" (`Game.settings.respond`). An answer is
  a link of light from the answerer's plate to what it answers
  (`fx_answer`); the computer's answers are previewed like its plays. The
  computer answers when the harm prevented (the blow's damage, a knockout,
  a Rite's worth) outweighs the card (`DuelAI.choose_response`).
- One answer card went into each starter deck in its own element (Quicksilver
  Step, Undertow Glyph, Shieldwall Call, Whisper of Pages) and Rune Break into
  Dask's; the ten cards' prompts are in `docs/card-prompts.md` (round 4),
  drawn placeholders until Gary paints them. Bram's one-off lessons the first
  time each matters: `phases`, `stance`, `answer`, `answered` (on the How to
  Duel page). Lab rows: Rest mends, Rest gives Essence, Answers in a chain,
  Seconds to answer. After Phase A `duel_sim 2000` plays 28.1 turns a duel on
  average (27.6 before), 2 draws in 2000, the decks between 47% and 54%, no
  invariant errors.

### Calling the big cards, and the discard (Phase B, 23 October)

- **Tribute calls** (`DuelGame.tributes_needed`, `DuelRules.tribute_tier` 3,
  `tribute_two_tier` 5): a Basic Totem of tier 3 and up costs one of its
  caller's Totems on the field as well as its Essence (tier 5 and up, two).
  The call carries them (`{type: "call", card, slot, tributes}`); they go
  to the discard and the new Totem may take one of their slots. The screen
  offers "Call it with a Tribute", then a picker for who steps down
  (`DuelScreen._begin_tribute`, with Cancel), then the slot; the step-down is
  a rise of light (`fx_tribute`). The computer gives up its least valuable
  Totems when the Legend is worth more (`DuelAI._candidates`). A story rule's
  own call (Wren's theft) pays none. **Hour of Need** calls a Legend free and
  without a Tribute while your Life is lower than your opponent's.
- **The discard as a resource**: **Second Dawn** (a Basic Totem back to the
  hand), **Rekindle** (one of tier 2 or lower back to the field with half its
  HP, `DuelRules.revive_hp`), **Rite of Ashes** (40 to every enemy Totem, only
  with three Totem cards of one element in your discard, `needs_ashes`).
  **Echo** (`"echo"` on the card): once a duel, when another of your Totems
  falls, a Totem card in your discard acts: Cinderpup deals 10 to the Totem
  that felled it, Brookfin heals your most hurt Totem 20, Pebblit gives you
  an Essence at your next turn (a shield, first tried, spoiled the Trial of
  Light's Tidegrove board, whose mirrors are two Pebblits and a Brassback),
  Blightrat poisons the one that felled it
  (`DuelGame._after_fall`). The discard is a pill on each plate; a tap opens
  it to read (`PlayerPanel.discard_rect`, `CardPicker.look_only`).
- **Special calls** (keywords): **Loyal** (Shieldhound calls itself from the
  hand into the empty slot, free, when a Totem of yours falls), **Rekindling**
  (Hearth Salamander climbs back from the discard at its owner's Dawn with
  half its HP, once a duel), **Riposte** (Veilfox: hit and still standing,
  the attacker is Confused), **Galvanise** (Stormcaller: hit and still
  standing, it becomes Empowered) (`_on_hit`, `_dawn_rekindle`).
- **Searches**: **Kindred Seek** (a Totem of an element you have on the
  field, the deck fanning out, `fx_search`), **Memory Thread** (a card from
  the discard on top of the deck); Traveller's Pack still draws two.
- Each starter deck has one Phase B card (Rite of Ashes, Second Dawn,
  Rekindle, Kindred Seek); Hour of Need and Memory Thread are in the pool.
  Prompts: `docs/card-prompts.md`, round 5. Bram's lessons: `tribute`,
  `echo`, `loyal`, `rekindle`, `search`. Lab rows: Tribute from tier, Two
  tributes from tier, Revived with HP share. A knockout resolved inside
  another (a Loyal call, an Echo's blow) is never counted twice
  (`_resolve_knockouts` skips a Totem already off the field).

### What Totems are, and building round them (Phase C, 23 October)

- **Bonds** (`DuelCards.BONDS`, twelve pairs by their Basic, so an Ascended
  form keeps its bond): while both stand on the same side, both gain a bond
  move (a move with "Bond with ..." under it) or a stat (+20 HP or +10
  damage). `DuelGame.refresh_bonds` keeps them current (every
  `state_changed`); a bond move is checked again as it's used. A BOND pill
  on the nameplate, a thread of light when one forms (`fx_bond`), the
  partner and what the bond does in the Codex (`DuelCards.bond_text`).
- **Relics** (a new card kind, `"relic"`): given to a Totem of yours in the
  Main (`{type: "relic", card, target}`, one each), they stay until it falls
  (then to the discard; swept back with it to the hand). Ten: Ember Collar
  (+10 damage), Tide Pearl (+30 HP), Iron Brace (shielded 20 at Dawn), Thorn
  Crown (Thorns), Storm Feather (Galvanise), Veil Charm (Riposte), Sun
  Medallion (heals 20 at Dawn), Hunter's Fang (a Rend move), Stone Heart
  (Guardian), Spirit Lantern (draw two when it falls); Relic Hunt fetches one
  from the discard. The Relic's band under the nameplate; an amber RELIC
  band on the card (`DuelCardFace.spell_look`); a Relics filter in the Codex.
- **Veiled calls** (`{type: "call", ..., veiled: true}`, +1 Essence): face
  down until it attacks, is attacked, or its owner's Dawn
  (`DuelGame._reveal`). The rival sees a card back in the circle (2D and on
  the 3D field, `DuelField3D.sync`, `CardFaceDraw.veiled`) and a VEILED
  plaque; the call flies in as a card back with no clip, the log says only
  that a Totem was called face down, and tapping it gives nothing away. Six
  Totems have a **Reveal**: Dreamfox (the Totem across falls asleep),
  Mirewidow (poisons it), Emberwisp and Burrowmole (20 damage to it),
  Somnowl (draw one), Bloomsprite (your Totems heal 20). The computer veils
  when a Reveal is worth the Essence (`DuelAI._reveal_value`), and weighs a
  blow on a veiled Totem of yours by the blow alone, not knowing what's
  under the card (`DuelAI._hit_value_plain`).
- **The second Ascension stage**: Deepmaw was the only one; seven more
  (Infernal Warg, Tempest Lynx, Briar Colossus, Cragmaul, Ironclad Behemoth,
  Ninefold Fox, Blight Wyrm), each a turn after the first stage. Until
  Gary's paintings and models come they're shown as their line's first
  stage, bigger (`"stand_in"`, `DuelField3D.model_path`,
  `DuelArt.creature_or_stand_in`); the card shows the drawn placeholder.
- **Tempering** (Gary's rule): each spare copy re-absorbed in the Codex
  (`Game.reabsorb`) marks its card for good, three times at most
  (`Game.temper_of`): +20 Life, then the best Fate band on its first Fate
  move starts two lower, then a Tempered move (its strongest, +20 damage, one
  more Essence). The marks ride into the player's duels on a copy of their
  profile (`DuelScreen._start`, `DuelTotem.temper`, by the line's Basic) and
  show as ✦ on the nameplate and in the Codex. Bram's campfire deck tour
  has one more line about it (`PackTour.CAMP_DECK`).
- Each starter deck has a Relic (Ember Collar, Tide Pearl, Iron Brace, Veil
  Charm) and Emberstorm, Ironstone and Veilwild a second stage (Tidegrove has
  Deepmaw). Prompts: `docs/card-prompts.md`, round 6 (the seven second
  stages need a painting, a cut-out and a model each). Bram's lessons:
  `bond`, `relic`, `veiled`, `revealed`.

### The ground, the gods and the stakes (Phase D, 23 October)

- **Arena rules** (`DuelGame.ARENA_RULES`, `arena_now`): every Circle has a
  rule for both duellists, all duel long. Ashford's green: none (the
  beginner's Circle). The tidegrove Soaks a Totem at each Dawn; the
  emberforge Burns the Totem a springing Ward catches; at ironstone both
  Guards are 5 higher (`DuelRules.arena_guard`); the veilwild veils each
  duellist's first call, free; at Solhaven, whoever has fewer Totems at
  their Dawn gains 1 Essence. The screen sets `game.arena` from the duel's
  arena, except in a story duel with its own rule (its rule stands in the
  arena's place) and on the Trial's board. The rule is written under the
  turn count, and a ripple and a line of text show it acting
  (`fx_arena_rule`).
- **Terrain Rites** (op `"terrain"`): Flooded Circle, Forge Ground, Iron
  Ground, Veilwild Mist and Sunlit Court turn the Circle into that arena,
  its rule with it, for three turns (`DuelRules.terrain_turns`, counted at
  each Dusk, `_terrain_tick`); another Terrain Rite takes its place. The
  field's look changes with it (`fx_terrain`): on the 3D field the new
  floor and scenery fade in over the old, a wave of its colour runs across
  the Circle and the hall light and haze take its tint while it holds
  (`DuelField3D.change_arena`); on the flat field the painting cross-fades
  (`Arena.fade_to`).
- **Continuous Rites** (`"continuous": true`, a `"standing"` effect): they
  stand beside the Wards (STANDING, tap one to read it), two a side
  (`DuelRules.continuous_slots`); a third sends the oldest to the discard,
  and **Unbind** sends one of the rival's there. Six: Kindled Banner (Fire
  Totems +10 damage), Tidewell (heals 10 from each Totem at Dawn), Iron
  Tithe (the rival's Wards and Rites cost 1 more), Thorn Hedge (an attacker takes 10),
  Storm Spire (Storm Totems attack the turn they're called), Shadow Veil
  (the first call each turn veiled at no extra cost). A green STANDING RITE
  band on the card, TERRAIN RITE on the five.
- **Favour** (`DuelPlayer.favour2`, in half points, 0 to 10): it fills as
  you play your god's element (calls, Rites, attacks with its Totems) and
  follow its way, by the god's attribute (`DuelGame.WAYS`: presence calls,
  might attacks, resolve stances and Wards, swiftness shifts, cunning Wards
  and Rites, insight Rites and Ascensions, intellect Rites and Relics),
  twice as fast under the god's own Law; the Unsworn fill it from anything
  at half pace. Full, it opens the Gift again, or brings the god's Demigod
  (the Summon of its element: Dawnmane, Pyraxis, Thalassa, Somnyx) down from
  no card, free (`{type: "demigod"}`); either empties it. The Unsworn's
  second Unbound Will draws three and gives an Essence. A ring round each
  god's seal on the plates and round the Gift button; tap the Gift to
  choose.
- **Oaths** (`DuelGame.OATHS`, `{type: "oath", oath}`): sworn on your first
  turn (a Swear an Oath button in the turn's choices) and once more
  mid-duel (the Menu): the Swift End (win by your eighth turn), the
  Faithful (win with a Totem of your god's element on the field; not for
  the Unsworn), the Unbowed (never let your Life fall under half). Sworn,
  Favour fills 3; broken, it costs 30 Life (`DuelRules.oath_life_cost`);
  kept, the win's Resonance is a quarter more (`DuelRewards.OATH_MULT`). A
  ribbon across the foot of the god's seal (UNBOWED, OATH KEPT, BROKEN).
  The computer swears sometimes at the start (not in story duels,
  `game.ai_oaths`). A story rival's line for it can be added to a duel's
  `bark_on` as "my_oath", "my_oath_broken" or "rival_oath_broken" (none is
  written yet: that's the story's).
- The starter decks have Phase D cards (Emberstorm: Forge Ground, Kindled
  Banner; Tidegrove: Flooded Circle, Thorn Hedge; Ironstone: Iron Tithe;
  Veilwild: Veilwild Mist, Shadow Veil). Iron Ground was tried in Ironstone
  and left out: the computer had little use for it, and the deck did 6
  points better with a Healing Draught in its place. The Duel Lab picks the Circle (its rule under the buttons) and has
  rows for the new numbers. Prompts: `docs/card-prompts.md`, round 7.
  Bram's lessons: `arena_rule`, `terrain`, `continuous`, `favour`,
  `favour_rival`, `oath`.

### Decks that play differently (Phase E, 23 October)

- **Seven ways of playing** (`scripts/duel/duel_archetypes.gd`,
  `DuelArchetypes.ARCHETYPES`), one for each pair of elements: Burn and
  Gamble (Fire, Storm: the Emberstorm starter's), Outlast and Heal (Tide,
  Verdant: Tidegrove's), Guard and Counter (Earth, Metal: Ironstone's), Veil
  and Reveal (Psychic, Venom: Veilwild's), and three for elements with no
  deck: Dawn and Blessing (Radiant, Spirit), Frost and Stillness (Frost,
  Mystic), Stars and Shadow (Astral, Umbral). A deck's way is the one its
  Totems' elements lean to (`DuelArchetypes.of_cards`); the deck builder
  shows it.
- **Each way's three cards** (`"archetype"` on the card): they work only
  while a Totem of the way's elements stands on your side (`DuelGame.archetype_problem`;
  the card says so first). Burn and Gamble: Stoke the Coals (each Burned
  enemy takes 20), Loaded Dice (Fate +3 this turn, draw), Wildfire Pact
  (standing: Burn deals 10 more). Outlast and Heal: Deep Roots (heal 20 each,
  shield the unhurt), Tidal Reserve (standing: 5 Life per heal), Still Waters
  (a card per unhurt Totem). Guard and Counter: Counterweight (an answer: the
  blow lands 20 lighter and the attacker takes 20), Stone Patience (damage
  twice your Guard), Bastion Banner (standing: Guarding Totems take 10 less).
  Veil and Reveal: Unmasking (your veiled Totems turn up, each Reveal twice),
  Whispering Shroud (standing: a reveal draws a card), Venom Mask (call a
  small Basic veiled and free). Dawn and Blessing: Sunward Vow (all Blessed,
  heal 10), Lantern Vigil (standing: a fall gives 20 Life and a card), Kindled
  Soul (a tier 3 or lower Totem back from the discard). Frost and Stillness:
  Deep Winter (standing: Frozen enemies take 20 more), Shatter (50 to a Frozen
  enemy), Glacial Ward (Freezes an attacker). Stars and Shadow: Constellation
  (one of your top three to the hand), Eclipse (standing: the rival's Fate 2
  lower), Shadow Step (Blind and draw).
- **Six new Totems** for the three new ways: Dawnling, Hallowed Hound
  (Loyal), Rimecub, Runeowl, Starling, Duskstalker. Until Gary's paintings
  and models come they're drawn as another creature in their own element's
  colour (`"stand_in"`, `"stand_in_tint"`: on the 3D field the stand-in
  keeps its own paint, washed a little towards that colour,
  `DuelField3D._tint_model`, `DuelArt.soft_tint`; the flat field's cut-out
  takes the same wash. Until 27 October its solid surfaces went plain in the
  colour, and Tam's River Hound, a Shieldhound stand-in, stood on the field
  as a glowing blue lump: Gary, "blue for some reason"; since 28 October
  she's Gary's own model).
- **No new starter decks.** The seven ways have sample decks
  (`DuelArchetypes.DECKS`: the four starters with their way's three cards,
  and a deck for each new way) in the Duel Lab's deck list and for the
  balance tests (`duel_sim -- N --ways`). The new cards reach the player as
  the story goes: after a won story duel one card they haven't met comes
  into their Codex, from the pools the chapter has opened
  (`DuelArchetypes.POOLS` by Seals won: every deeper-duel card no starter
  carries first, the Radiant, Spirit, Frost and Mystic cards after the first
  Seal, the Astral and Umbral after the second), and Resonance can then
  build it (`Game.record_win`, "New in your Codex" on the result). Tamsin's
  stall (Still to Make, crowns) can sell from the same pools when it's built.
- **The computer's plan** (`DuelAI._plan_for`, `_apply_plan`): it reads its
  deck's way and plays to it: Burn and Gamble attacks harder and likes Burns
  and Fate moves, Outlast and Heal heals gladly and Guards, Guard and
  Counter Guards and keeps Essence back for an answer it holds, Veil and
  Reveal veils and prizes Poison and Sleep, Dawn and Blessing prizes boons
  and calling the fallen back, Frost and Stillness prizes Freezing and
  Silence and holds its answers, Stars and Shadow leans on Fate and Blinds.
- Prompts: `docs/card-prompts.md`, round 8. Bram's lesson: `way`.

The Lantern Duel is a gated tutorial (`scripts/duel_ui/duel_tutor.gd`, lines in
`LESSON` in `scripts/world/areas/ashford.gd`): each explanation waits for a tap and
each instruction locks everything but the one thing to tap (including the tap on
the die for who goes first, and the card panel on the right). Both decks are dealt
in order, the player goes first, Corin follows a script (`DuelHuman.Scripted`) and
the player's Life and Totem can't drop to zero. It teaches only what's on the table
that night; everything else is taught the first time it matters, in the same gated
way, by Bram, at any duel he's at (Master Script v3: the practice round and Dask's
road duel): the first condition or boon to land on either side (`fx_status`,
which also gives it a Codex entry under *Conditions*), the first Ward set or
sprung, the first hit on a weakness, a Guardian, a Gift, a Summon, and the first
time an Ascension can be played. A duel with `spec.lessons = true` gets a tutor
just for these one-off lessons (`DuelTutor.lesson()`); each is taught once ever
(`Game.learn()`), and every line Bram has given is kept, in order
(`Game.lessons()`). Since 25 October the pause menu's **How to Duel** page is a
manual rather than that list (Gary: "it needs to be a proper easy-to-read
manual of everything you have been shown or learned"): `scripts/ui/duel_manual.gd`
(`DuelManual.sections()`) writes a chapter for each thing in plain words, with
the real numbers from `DuelRules` (the aim, the cards, the hand and the deck,
Essence, the Circle, a turn step by step, attacking, knockouts, stakes, Rites;
then the elements with the chart, Fate, Wards, Stances, Answers, Shift, tiers,
Tributes, veiled calls, Relics, Summons, Ascension, ways, Bonds, Guardians, the
ground, Continuous Rites, Favour, Gifts, Oaths, the discard, searches, the
pack, and the conditions met), the basics from the moment the player has a
deck and the rest as each lesson id is learned. Bram's own lines still go into
`Game.lessons()` as before (the tests and the pack tour read them).

### A Rite's own picture on the field (25 October)

Every Rite plays a picture of what it does on the 3D field, where it lands
(Gary: "when you use the Bulwark card have it actually animate putting a wall
around the Totem, then fades; same for others"): `DuelField3D.rite_motif(card,
at, ahead, col)`, called from `DuelScreen.fx_rite` for the Totem it's aimed
at, for every Totem across the Circle for an `all_foes` Rite, or in front of
the caster's row for a Rite on nobody (`plate_world`); the screen waits for
it. The motif comes from the card's effects and element, so each card fits:
a shield is a half-ring of stone slabs rising round the Totem on its enemy's
side, standing a moment and sinking (`wall_ring`; another element's shield
is the same wall in its light); healing a warm ring and a green column
(`mend`); a buff a ring of light climbing the body (`aura`); a draw or a
search cards rising and fanning (`cards_fan`); Essence motes gathering out
of the air (`essence_motes`); a bounce, a drain or a push a wave sweeping
over (`wave`: a body of translucent water with a rolling white crest); a
condition its own thing (`status_motif`: Frozen a block of ice that closes
round the Totem and shatters, Burned flames, Poisoned and Corroded a low
cloud, Soaked rain, Rooted roots, Petrified a rockfall, Shocked and Stunned a
bolt from above, Blinded a white flash, Bleeding a red burst, the mind and
soul conditions a swirl of light in their colour); and plain damage by
element (`strike_motif`: fire flares, storm strikes down, tide sweeps, frost
and verdant spike up, metal flies, venom rolls low, wind whirls, earth falls,
the gods' elements come down as light). The pieces are `wall_ring`, `spikes`,
`ice_block`, `flames`, `wave`, `rain_sheet`, `cloud`, `swirl`, `rockfall`,
`mend`, `aura`, `cards_fan` and `essence_motes`, on top of the field's older
`pillar`, `floor_wave`, `burst`, `rise`, `flash_light`, `flash_sprite`, `bolt`
and `lightning` (which can now strike straight down: a vertical bolt had no
side against UP and drew nothing). `tests/rite_shot.tscn -- <dir>` takes a
still of each part-way through (Brookfin and Cinderpup across the Circle).

Story duels (Master Script v3) each have a rule of their own that says who the
opponent is, as a real rule in the engine: `spec.story_rules = {rule id: side}`
(`DuelGame.story_rules`, one `_rule_<id>()` each) and `spec.rule = [name, text]`
for its banner, shown after "DUEL!" and held until it's tapped (or E, Space,
Enter, a pad's A; 23 October, Gary: "you don't have long to read it"), as the
Law's banner is; both are on the duel's Menu (☰) for the rest of the duel.
A test driving the screen taps a waiting banner with `ds.tap_banner()` (it
never waits when the computer plays the player's side). Every model a duel
could call (both decks' Totems and Summons) is loaded in the background and
drawn once under the Circle's floor as the duel opens
(`DuelField3D.warm_models`), so no summon reads its model from disk or
compiles its shaders on the spot (Gary: "the battle's a bit glitchy when you
load a Totem"). The Prologue's: Dask's Run to Ground (his
hounds always attack the Totem with the least Life left). Chapter 1's
(`scripts/world/solhaven/duels.gd`): Warden Hale's Hold the Gate (while his
Guardian stands his Totems never go for your Life; the duel is at half Life,
`spec.life_scale`), Wren's Light Fingers (once a duel, from her second turn,
she takes the best card she can play out of your hand and plays it as hers),
Ser Aldric's Sunspire's Mirror (at half Life his Radiant cards cost one less and
Dawnmane, kept off his deck in `spec.kept_back`, comes to his hand and is called
down the moment he can pay; the crowd names it, `spec.crowd_on`; the first time
your Life drops below a third the blank card shows the seal, `spec.blank_eye`)
and the Trial of Light's `mirror_trial` (a set board, `spec.puzzle`: the
mirrors only watch, your Essence is the Summon's cost every turn, and you have
three turns; a mistake is `spec.trial`, Liora's line and the board set again).
Their barks are tied to what happens on the board, once each per duel
(`spec.bark_on`, `DuelScreen.story_bark()`: the rival's first Fate roll, a
Poisoning, a Ward springing, your lethal, a weakness hit, one of theirs or yours
knocked out, their Guardian hit or falling, their Gift, their steal, their
Summon, your Summon, your 60-or-more hit, their Life under a third, you pulling
ahead), said by `spec.bark_who` if it isn't the rival; a duel can name its music
(`spec.music`). Losing a main story
duel (`spec.retry`) plays the opponent's line for winning (`spec.win_line`), then
Morrowen takes the story back with one line, never the same one twice running,
then a page turning back and **Again** / **Change deck first**; after a second
loss only the page (`scripts/duel_ui/story_loss.gd`; her voice is
`assets/audio/vo/morrowen_loss_01.ogg` ... `_04` and the page `assets/sfx/page_turn.wav`,
Gary's recordings since 20 October). From the night of the Sigilfall on, the blank card
sits in its own slot beside the deck in every story duel and flickers when Life
runs low (`scripts/duel_ui/blank_card_slot.gd`).

```sh
godot --headless --script res://tests/story_rules_test.gd          # every story duel's rule, and 120 duels under each
godot --headless --script res://tests/trial_puzzle_test.gd -- 4000 # each Trial board's answer wins; no line without the Summon on turn 1 does
xvfb-run -a godot --rendering-driver opengl3 --resolution 1280x720 res://tests/road_duel_test.tscn -- <dir>   # Dask's duel lost twice, then won
xvfb-run -a godot --rendering-driver opengl3 --resolution 1280x720 res://tests/solhaven_duels_test.tscn -- <dir> [hale|wren|trial|aldric] [2d]
    # Chapter 1's duels: played by the computer under each rule, lost (the Trial reset three times), then won (2d: the flat field)
```

```sh
xvfb-run -a godot --rendering-driver opengl3 --resolution 1280x720 res://tests/creature_shot.tscn -- <dir> blazehound   # a duel with a given Totem on the field
```

The rules are written up in the "Duel Rules v2" Claude doc
(https://claude.ai/artifact/P1gUzZ7eRcTEe175qadyCd: its page title still says
v1; "The deeper duel" section has Phases A to E, and "A turn" the new turn),
and the story in the "Master Script" doc. The Duel Lab's Kingdom Law picker plays any duel under a
god's Law.

**Play it on a phone:** https://fg29cw8knf-wq.github.io/covenant-war/ (turn the phone sideways; in
Safari use Share > Add to Home Screen for a full-screen app icon). Rebuild it with `tools/build_web.sh`
and push `build/web` to the `gh-pages` branch.

**Edge to edge on a phone.** The game fills any screen shape (an iPhone 16 Pro Max
held sideways is 2.17:1): the 1920 x 1080 base stretches sideways (`canvas_items` +
`expand`), the opening movie's paintings and shot clips fill the screen (cropping a
little top and bottom, `OpeningMovie.frame_rect()`; Gary's finished cut is
shown whole, `cut_rect()`), and the duel's 3D field
covers the whole screen on any shape, the iPad's 4:3 included
(`DuelField3D.fit_to_stage()` widens the lens to match). The buttons and words
keep clear of the Dynamic Island, the rounded corners and the home bar through
one helper, `SafeArea` (`scripts/ui/safe_area.gd`): `SafeArea.fit(control)` keeps
a full-screen control inside the safe area, `SafeArea.rect()` / `insets()` give
the margins. It reads `DisplayServer.get_display_safe_area()` in the apps and the
page's CSS `env(safe-area-inset-*)` on the phone link (`tools/build_web.sh` adds
`viewport-fit=cover` to the page so Safari doesn't leave bars beside the island;
the Home Screen app is full screen, `progressive_web_app/display`). The iPhone
app hides the status bar and the home bar and holds back the edge swipes
(`display/window/ios/*` in `project.godot`). Check every screen at a phone's
shape with a pretend safe area:

```sh
xvfb-run -a -s "-screen 0 2900x2200x24" godot --rendering-driver opengl3 --resolution 1434x660 \
    res://tests/screen_fit_test.tscn -- /tmp/fit --safe-area=93,0,93,32 mark   # an iPhone 16 Pro Max at half size
```

`--safe-area=L,T,R,B` (window pixels) works on any run of the game; `mark` draws
the island and home bar on the screenshots, and the test lists any button
outside the safe area. The phone link's page is checked in Chromium dressed as
the iPhone held sideways, with its safe area:

```sh
tools/build_web.sh && python3 tests/web_fit_check.py build/web /tmp/webfit   # viewport-fit, full-screen app, canvas, safe area; screenshots
```

Options also has **Text and buttons size** (Normal, Larger, Largest,
`SafeArea.ui_scale()`), which draws the world's buttons, the conversation box,
the pause menu, a card's detail and the films' words bigger for a small phone
(add `ui=1.3` to the screen-fit test to see it); also the title screen's
buttons (the title above them shrinks a little if they need its room), the
opening notice (as big as fits), the campfire's deck card and objective,
Bram's pack tour box, and in a duel Bram's lesson box, the rival's barks and
the result box. The rest of the duel (its board is one fixed layout) and
the Duel Lab (a test bench) keep their size.

A phone browser runs out of memory if it loads the whole game at once, so the web
build comes in parts (`tools/web_packs.py` says what's in each, and `build_web.sh`
keeps the export presets in step with it): a main pack (title, menus, Ashford,
Thornwood), then `packs/movie.pck` (the opening movie), `packs/duel.pck` (the duel
Totems and Summons; the moth and the hounds the films need stay in the main pack)
and `packs/solhaven.pck` (Solhaven's script and anything in a `solhaven/` folder),
each downloaded the first time it's needed, with a loading bar (the movie's has a
Skip button too (about 78 MB for Gary's finished cut), since nobody should sit through its download to skip it:
`Packs.need("movie", true)` returns false if it's pressed, and New Game goes
straight on to Ashford; if the movie's over before Ashford is ready a
"Lighting the lanterns in Ashford" bar holds the screen, `Packs.hold()`). Code
that needs one awaits it first: `await Packs.need("duel")` (`scripts/game/packs.gd`; it
returns at once in the apps, the editor and the tests, where everything is in one
pack). `docs/`, `tools/`, `tests/`, `lookdev/` and `assets/audio/source/` are
never exported. `python3 tools/pck_list.py build/web/index.pck` shows what's in a pack.

The title screen and the pause menu's Options page show **Early build** followed by
the date and time (UK) the build was made: `tools/build_web.sh` and
`tools/build_ios.sh` write it into `build_info.cfg` for that build only. A game run
from the editor shows the version number instead.

**Play it on a Mac:** download
https://github.com/fg29cw8knf-wq/covenant-war/releases/download/mac/CovenantWar-Mac.zip,
unzip it and open The Covenant War (the first time: System Settings > Privacy &
Security > Open Anyway; `docs/mac.md`). `.github/workflows/mac.yml` rebuilds it with
`tools/build_mac.sh` every time `main` changes. Full quality, one pack, and
Gary's opening film at 4K through the Mac's own player (the native video
player, below).

**Play it on an iPhone as an app:** download
https://github.com/fg29cw8knf-wq/covenant-war/releases/download/iphone/CovenantWar-iOS.zip
on a Mac, open `CovenantWar.xcodeproj` in Xcode, choose your Apple ID as the team
and press Run. `docs/iphone.md` has the steps, including for a free Apple ID.
`.github/workflows/iphone.yml` rebuilds it with `tools/build_ios.sh` every time
`main` changes. The app has everything in one pack at full quality: Forward+ (as on
the Mac; Android keeps the Mobile renderer) and ASTC textures, and Gary's
opening film at 4K 60 fps through the phone's own player (the native video
player, below).

Every story duel is on the v2 duel now; the older rules below (`scripts/core/`, `BattleScreen`) are only what `Main.run_duel` falls back to for a spec without decks. While a duel is on, the place it was started from is hidden and stopped still (`Main.run_duel` sets the world's `process_mode` to disabled and puts it back after): until 27 October Ashford's whole festival kept running under the first duel, every villager's animation and every script, and on the phone it ran slow and kept freezing (Gary). An empty slot's lamp on the Circle is switched off, not just turned down to nothing (each light costs the phone another pass over the floor).

## Story mode

**5 November, Gary's files (`docs/handover/2026-11-05-pm.md`):** Dask's heavy
crossbow (`ashford/crossbow.glb`, 0.65 m, `split_glb.py`) in his hands on the
Thornwood road, held low in both (`Thornwood._crossbow`: the butt by his right hip,
`Figure3D.carry` and `reach` keep both hands on it; the drawn one stands in if the
file is missing). The second merchant cart (`ashford/merchant_cart_b.glb`) in its
place by the first (`AshfordVillage` already looked for it), thrown over at midnight
with it (`shatter_carts`). The Thornwood shelter's stone doorway
(`ashford/shelter_door.glb`, 3.45 x 2.41 m) where the drawn door stood
(`ThornwoodShelter`): its oak-and-iron door is cut out of the model and hung on its
hinge as "Leaf" (`DOORWAY_HINGE`), so Bram pushes it in (`DOOR_OPEN`), the dark of
the way in behind it; the drawn door and roots stand in if it's missing. Krell's
warhorse (`ashford/warhorse.glb`, Tripo's rig and clips: idle, walk, trot, canter,
run, gallop, rear, paw_ground, tail_swish, attack_kick, hit_react, victory, defeat,
summon; made in a unit box, scaled to 1.75 m at the withers): `AshfordNight.Warhorse`,
a Cine extra (`"warhorse"`), canters up the road with her bailiffs, walks onto the
green (`HORSE_WALK_IN`) and halts; Krell sits astride (`Figure3D.ride`: `ASTRIDE_THIGH`,
`ASTRIDE_SHIN`), her body put on the saddle every frame (`Warhorse.saddle`), her
ledger held over the withers (`LEDGER_RIDING`), and her lines shot from beside the
horse's head (`_krell_cam`); with no model she walks in as before. Tobin
(`characters/tobin.glb`, `tools/rig_villager.sh tobin`: Gary's Blender export, 1.30 m,
his own normal map) at the Golden Gate and in the side story (`Figure3D.MODELS`,
walk 1.28 / run 3.24); the sleeping child further back at the gate (`ref_3`) is
`child_b` now, not a second Tobin. Bram's White Sky lines (0002, 0003) and Nell's
"Tam!" (0218) are mastered by `vo_master.py --lines` into
`assets/audio/vo/ashford/bram/b3db9878.ogg`, `cb5440f1.ogg` and
`assets/audio/vo/ashford/nell/fad059d8.ogg` (`VoiceLines` finds them by the words,
in the 3D and in the Reckoning film's step). Nell's crying (5.9 s as recorded) is
`assets/audio/sfx/nell_crying.ogg`: `tools/far_off.sh <rec> <out.wav> nofade` (far
off and down the hill, no fades), then `tools/sfx_loop.py --pad 3 --fade 2` (a pause
between the bouts and the start crossfaded out of the quiet: a 7.2 s loop), looped
by `_nell_crying` under the bell. Tilly's music `tilly_moth` (Gary's 134 s,
scouted in three-time, looping 15.372 to 96.4 s; `Music.LOOP_START`) plays by the
well and when she gives her moth (the hooks were in since 2 November).

**5 November, scripts for Gary's yes (nothing built from them yet):**
`docs/script/v8_interlude_a.md` (Interlude A, The Hunters: between Solhaven and the
first kingdom, Krell's ambush at the Wend Ford, Dask warning you off it or leading
it by `dask_kept_hound` / `dask_sent_home`, duels with Dask and Krell, Wren saying
the name Kaethis), `docs/script/v8_corins_return.md` (Corin as a Notary of the
House at Gildersgate, the button, "Sprout", and the page you sign or don't) and
`docs/script/v8_return_to_ashford.md` (Ashford half a year on: Nell's mill, Tilly's
moth, Tam's stone, the Lantern). Each ends with its Writers' notes, the new things
it needs and numbered questions (Gary reads them as Claude docs, linked from Still
to Make 18); Interlude A's placement changes two small lines
in Pyreholt v1 (listed in its notes). The map of Veyl's painting prompt, with
where each kingdom lies and the label positions for the code, is
`docs/veyl-map-prompt.md`.

**2 November, later (Gary's files; `docs/handover/2026-11-02-pm.md`):**
Warden Hale (`characters/hale.glb`) and the Sun Guard (`sun_guard.glb`, every
guard in Chapter 1 and the gate warden) are Gary's Tripo3D models, rigged by
`tools/rig_villager.sh hale|sun_guard`, their portraits rendered from them;
Ironvault's second enforcer, the woman in grey (`enforcer.glb`, Hale's clips
fitted to her: `HALE=<his master> tools/rig_villager.sh enforcer`), is one
bailiff at the Reckoning (`h2`) and one grey coat in the look back (`g2`)
(`Figure3D.MODELS`). Tripo's Mixamo-rigged exports turn the figure a quarter
round in a node matrix above the armature: `tools/glb_bake_turn.py` bakes it
in first (and `tools/glb_trs.py` reads matrices as TRS). The Shellguard is
Gary's coral turtle, rigged by Tripo but without clips: `tools/creature_clips.py
--kind turtle` makes its eight from its own bones (idle, attack, hit, defeat,
spawn, run, victory, and guard, its stance: head and legs drawn in under the
shell). The Thornwood shelter has his shelves and iron pot
(`ashford/shelter_shelves.glb`, `iron_pot.glb`; `ThornwoodShelter._model`).
`corin_evening` and `solhaven_town` are in, looped (`Music.LOOP_START`);
Solmaris's lines 2 to 9 play in the Sun Court (Gary's files 02 and 08 held
each other's words; his 01 is a copy of 06, so line 1 stays a subtitle).
**Talk music:** Bram (`bram_theme`, the deck hand-over and his evening on the
green), Tam (`tam_mill`), Nell (`nell_waltz`) and Tilly (`tilly_moth`) each
ask for their own track while you talk to them (`{"theme": [...]}` /
`"back"`), and nothing changes until Gary's tracks come. Nell's crying loops
under the bell at the look back; `tools/far_off.sh` makes his close recording
sound far off when it comes. (Size: the Golden Gate's atlas and four props'
were shrunk for the phone link's 1 GB that night, then put back to full size
when Gary dropped the link: the gate at 4096, VRAM-compressed, the props at
2048.)
**4K pictures (2 November, Gary: yes to sharper people and creatures):** the
models Gary made in Tripo3D came with 4096 colour pictures, cut to 2048 by
the rig tools; Player A, Bram, Hale, the enforcer, Cinderpup, Brookfin, the
River Hound and the Shellguard have their 4096 back (`tools/atlas_4k.py
<master.glb> <atlas.png>`: the master's picture, with anything painted on
the game's copy kept, Bram's open eyes), VRAM-compressed at high quality
(ASTC 4x4 on iPhone, BPTC on Mac): in memory that's about what a lossy 2048
was, so the phone holds as many at once. Everyone AssetFurnace made (Corin,
Tam, Tilly, Nell, Hob, Ned, Krell, looks B to D, the crowd, the Sun Guard)
came at 2048 and stays so; remade in Tripo3D they'd come in at 4096.
`rig_character.py` (`--texture-size` 4096) and `split_creature.py` now keep a
Tripo picture's full size and import it that way. The Mac and iPhone builds
keep `.godot/imported` between runs (actions/cache), since the 4096 VRAM
pictures are slow to make.
**Full-size art and scenery (2 November, Gary: "can we make the scenery and
assets 4k?"):** the inn's atlas is back at 4096 (`atlas_4k.py`, its master
`crooked_lantern.glb`); the other buildings and props were made at 2048 (the
small ones 1024) and stay so until they're remade. Gary's painted art went
in at the size he painted it, matched to the game's files by what they show
(`tools/art_full.py <game dir> <his dir>`, his "Covenant Art" folder): 58
card paintings at 1536 (they were 640), the seven gods at 1536x2048 (512x682),
five arenas at 3840x2160 (2560x1440) and the four Summons' scenes at
3840x2160 (1920x1080), all VRAM-compressed at high quality, which on the
phone costs about what the smaller lossy ones did. Twelve more cards came
from his "card game folder" (`cards:<id>.png`, 1254) and Cinderpup's from
`cinderpup_3d_test 4/reference_card.png` (1536): 71 of the 72 at full size.
Left as they were: Rallying Light (a stand-in painting), the Ashford arena
(its original is the game's size) and the Summons' cut-outs (their
transparency was made in the game).

**2 November (Gary's playtest notes; `docs/handover/2026-11-02.md` has the
whole list):** every lesson in every story duel is **a memory of Bram**
(`DuelTutor`: a box headed A MEMORY OF BRAM with his face, faded a little;
Bram's hand-over says "all the years I've been teaching you about duels, you
know how to do them, just remember what I taught you", with no offer to
coach, and the Lantern Duel's gated steps are reworded as what he taught over
the years; Tam's and Nell's own lessons are gone, their games teach as the
rest do (`spec.lessons`, `skills_on` keeps their skills); the first draw from
an empty deck brings a memory on it (`DuelScreen._fatigue_lesson`, the number
tagged EMPTY DECK); the first-time lines are fuller). Getting out of bed: the
blanket hand keeps within the arm's reach (`AshfordP1._hand_can`), the seat
rises as the legs swing round so the feet clear the rail (`SWING_LIFT`), the
lift onto the mattress comes in over the blend, and the stretch is a clip of
its own built from the idle (`Figure3D.stretch`, `STRETCH`), not two IK
targets. The taproom: "You left the shutter unlatched again, Sprout."; the
slate prices in coppers; the settle is on the north wall under the notice
board, not in front of the fire (`InnRooms.EVE_SETTLE_X`); the porridge can
be eaten first (`AshfordP1._eat`, objective `crate_or_eat`, flag `p1_ate`);
the kitchen's and the passage's doorways turn the player back with a word
(`walk_room` "stray_zones", `DOORS_LATER`, `DOORS_FIRST`). The green's life
starts as the player steps out of the inn, not when the crate's down
(`AshfordLife` from `_street`). The lanterns are packed inside the crate's
thick walls (`PACKED_SCALE`, `paper_lantern(size)`). The card box sits on a
flat hand (`Figure3D.palm(..., flat 1.0)`), and the player takes it in both
hands from underneath, palms up, the right hand's mark hanging from the box
(`_first_deck`); `palm()` takes a `fingers` direction, so a hand on the side
of a thing points its fingers forward or up instead of folding at the wrist
(Tam's letter, flat fingers up). A talk that opens with questions shows who's
being talked to over them, not the last line said by whoever was last
(`DialogueBox.plate`, `close` clears). Normal battle speed is 1.2x
(`DuelScreen.NORMAL_RATE`). `tests/bed_probe.tscn` prints the rise's numbers;
`tests/box_hands_peek.gd` and `tests/crate_peek.tscn` take the close-ups;
`tests/pose_try.gd` tries bone turns.

**1 November (Gary's playtest notes; `docs/handover/2026-11-01.md` has the
whole list):** Ashford's people never stand frozen (`AshfordLife`, new: Corin
and the children move about, the adults turn, shift and chat; the old circle
of four walkers is two couples dancing); the taproom's crate waits on a side
table and is lifted with the knees and set down from a crouch
(`AshfordP1._crate_stand`, `_take_crate`, `CROUCH`); the inn has rooms behind
the taproom (`InnRooms._eve_tavern`) and the attic is dressed as his room
(`_attic_dressing`); standing figures carry themselves upright
(`Figure3D` `Posture` modifier, first in the chain); Corin's evening, the
awakening and the Herald are staged as films (`AshfordDay._corin_pond_film`,
`AshfordNight.awakening`, `Ashford._herald_3d`), midnight opens on the taper;
a talk can set its own music (`{"theme": [...]}` in a talk tree, `"back"` to
return; Corin's evening asks for `corin_evening`); a staged walk's turns are
moved off anything solid (`Cine.off_blockers`); friendly games (Tam's, Nell's)
deal no fatigue until both decks are empty and a Totem can't Guard two turns
running (`DuelGame.friendly`, `guard_turn`); the duel's text goes by a little
quicker at each reading speed (`DuelReading.LEVELS`).

**Since 24 October the Prologue follows Gary's Master Script v7**
(`docs/script/v7_prologue.md`, made from his v6 PDF beside it; the Claude doc
"Master Script v7" is the master). Where the code below still describes v3,
v7 wins; the parts it changed:

- **P1, the morning** (`ashford_p1.gd`): the attic on a frosty morning, Walk to
  the washbasin, the fogged mirror wiped clear, the name written in the frost
  (`ask_name`, the only name prompt now), the reflection hub, the mark
  (`SealMark`: ash-grey on the collarbone, on the Neck bone), Bram's taproom
  hub, the crate from the corner, the menu at the door, the crate down at the
  Lantern. The whole day is lit as day (`AshfordVillage.set_daylight(1)`).
  Since 25 October (Gary's notes from playing it): the shots from the glass
  are cuts, not glides through the player's head, and the picture is masked
  to the mirror's oval (`AshfordP1.mirror_mask`, a canvas layer under the
  dialogue box) so it reads as the reflection, not a wide shot up his chin;
  the taproom's bar stands forward of the west wall with a walkway behind
  it and a raised lift-up flap at its south end (`InnRooms.BAR_X`,
  `BAR_BEHIND`, `BAR_FLAP_Z`: Bram had stood inside the counter with his
  back in the shelves, and had no way out); Corin's strapped card boxes hang
  at his hip (`HIP_BOXES`, on the Hips bone) and his clerkship letter is
  tucked into his vest (`COAT_LETTER`: inside its right panel, the top
  corner showing; `tests/corin_props_shot.tscn -- <dir>` takes stills of
  both), where they had sat on his hand bones and stuck out of his arms.
  Since 27 October (Gary: wiping the glass showed "an outline of the body"
  and his face looked deformed) the glass holds a live reflection
  (`MirrorGlass`: a second camera on the far side of the glass, cut to its
  edges, drawn on a sheet over it; only while he's at it), the
  over-the-shoulder shot stands back off his head and to one side (the
  camera's near edge had cut into his hair), and the close-up in the oval is
  taken from about a metre away on the far side of the glass with a long lens
  and turned left for right (`AshfordP1._glass_shot`; the mask's `Flip`). It
  had been a hand's width from his face with a wide lens, his nose cut off.
  `tests/mirror_shot.tscn -- <dir>` takes stills of the shots.
- **The Lantern Duel first** (Gary): Corin comes over the moment the crate's
  down; his hub; "I would, but I don't have a deck."; Bram's hand on the
  shoulder, "You do now.", the box held out with Gary's "I've always told
  you..." line, the player takes it and the deck fans out, then "You've seen
  enough duels..." and his offer to talk you through it (a choice), the duel
  (no experience: spec `practice`), Corin yields, Gary's Bram lines and the
  two objectives. Bram's lesson says "one afternoon's worth. Today, just the
  basics." (it was "tonight"; the duel is in the afternoon) and names the
  stakes before the roll ("This one's a friendly: nothing to win or lose but
  your pride"), and the turn's six steps are taught in four short lines with
  the phase band lit (`DuelScreen.fx_phase`, lesson ids `phases`..`phases_4`,
  focus `band`) in place of one long one (they only play with the turn's
  phases on, which they aren't since 27 October). After the duel Corin sags,
  beaten, head down and shoulders gone (`Figure3D.slump`, held while he
  yields; `tests/slump_peek.gd` takes stills), instead of cheering his own
  loss (`AshfordDay.after_lantern`; 27 October: the flinch and the
  near-standing `defeat` clip that replaced the cheer looked "more scared
  than defeated").
- **The afternoon** (`ashford_day.gd`, `AshfordDay`): Tam at his watermill
  down the lane (`MillSet`, a set of its own at x 700, reached by the lane
  off the green's east side, out between two cottages to a field gate where
  the village ends: `AshfordDay.LANE_MOUTH`, `LANE`, `lane_gate`; since 27
  October, when Gary said the way there "doesn't make sense ... it's right
  next to houses": it was a glowing spot by a cottage wall with the old
  track running in under two roofs; back from the mill the gate won't take
  you again until you've walked off from it, and with nobody new to see down
  there it asks first, `_lane_go_again`, where walking back towards the
  houses had replayed Tam's scene; `tests/lane_shot.tscn -- <dir>` takes
  stills and a plan of it; since the evening of 25 October Gary's own
  mill house and waterwheel, `assets/models/ashford/watermill.glb` and
  `waterwheel.glb`, the house on a stone footing so the axle hole in its
  east wall meets the wheel's axle, its windows lit in the evening;
  `tests/mill_shot.tscn` takes its stills), his hub, the letter on screen,
  the Ledger note; Tilly's moth by the well (it circles her head) and the Standing note;
  Nell's hub; friendly games with Tam (River Hound) and Nell (Wards), no
  experience, repeatable (`ashford.gd FRIENDLY`). When all three are seen,
  talking to Bram makes the sun go down (`AshfordDay.sunset`).
- **The evening**: Tilly's thanks and her card, Tam's bread (since 27 October
  Gary's `festival_loaf.glb` on a bread board on its own little round table
  beside Tam all evening, `AshfordDay.festival_loaf` (the stall's counter is
  full of the stall model's own bowls and jars, and hid it), and his
  `loaf_piece.glb`, steam and all, the piece Tam reaches over and tears off
  it and hands across; `tests/new_cast_shot.tscn -- <dir> [stall]` takes
  stills), Nell's dance
  (tell Tam and he dances with her), Corin on the mill-race wall and his
  button (Items; since 26 October Gary's `assets/models/ashford/corin_button.glb`
  passes from his hand to the player's, the drawn disc if it's missing), Bram
  by the Lantern ("It's nearly midnight." starts it).
- **The merchant carts** (26 October): Gary's `merchant_cart_a.glb` twice,
  west of the blue stall where Corin sells his signed cards in the afternoon
  (`AshfordVillage.merchant_carts`; his `merchant_cart_b.glb` takes the second
  place when it comes), thrown over by the shockwave at midnight
  (`shatter_carts`, from `_midnight_3d`).
- **Midnight**: no mill fire; Find Corin; the cart heaved off him with a QTE
  (`CartHeave`: HEAVE/E/A again and again, PULL/F/X in the gold; it can't be
  failed); the white light, the mark blazing on the collarbone, Bram's coat,
  the collapse.
- **After midnight** (`ashford_night.gd`, `AshfordNight`; `ashford.gd
  FILM_PARTS`): the awakening in the attic before sunrise (how you take it:
  `temper_angry`/`afraid`/`resolved`), the dawn and the v7 Herald (heavy grey
  burial cloth torn at every hem, rusted chains, an empty hood:
  `PaleHerald.form = "shroud"`, its cloth `PaleHerald.CLOTH_SHADER`, its look
  checked with `tests/herald_shot.tscn`; it names you the Unsworn, no name
  prompt), That Day in the cellar (22 Ward marks), the Reckoning at dusk
  (Krell early, Tam's challenge, the cellar, the tunnel walked, Tam's duel to
  the death, the restraint magic; nothing burns, no blood), and the look back
  from the hill (walked; he steps down on his own; Bram's hand; Corin limping
  up with his farewell).
- **The Thornwood** (`thornwood_shelter.gd`, `ThornwoodShelter`): the shelter
  in the hillside, the four class boxes (Mercenary, Scrivener, Ferryman,
  Unsworn), the tour, Bram's lesson (no experience; his two glimpses are the
  duel's lines `rival_ward_springs` and `my_ascends`), the morning, Dask by
  day (Player B, a crossbow; Run to Ground is +10 a round,
  `DuelGame.run_to_ground_bonus`; the first experience) and the ridge.

### The body sweep's first finds (12 November)

- **Tilly in the hay cart.** After the heave, from "I'm all right" and all
  through the white light, Tilly stood 18 to 30 cm inside the hay cart lying
  on its side: her place a step along the cart from Corin, then "behind
  Corin, out of the camera's way", both in its spilt hay. Both now take the
  first of a few places round Corin that's clear of the cart
  (`Ashford._clear_of_cart`: each of its meshes' bounds in its own frame, a
  body's half-width round them, at a child's hips and chest).

### Gary's eight yeses after the body check (12 November, later)

Suggested after the body check went in, and all eight said yes to ("1 yes 2
yes 3 yes 4 yes 5 yes 6 yes 7 yes 8 yes"):

1. **The natural elbow is on** (`Figure3D.pole_hinge`, now true): every
   reaching arm bends at its own hinge. The Prologue swept again with it
   (look A, everyone): Ashford's joint findings 5 to 2 (the two left are the
   sitting clip's own ankles in the attic), the Thornwood's 1 to 0, nothing
   new; the snow and P1 as before.
2. **Tilly holds Corin's sleeve as the white light comes down**
   (`Ashford._sleeve_hold`, `_sleeve_let_go`): placed half a metre from him,
   on the side away from you (the first place clear of the cart), her nearer
   hand on his forearm just above the wrist, by a mark on his forearm bone so
   it stays on his sleeve as he moves; she lets go after the flash. Which arm
   and which hand go by where the bones are, not `facing()` (Corin's lags a
   turn still under way: the first try had her reaching 79 cm across him).
3. **Bram brushes the snow off the baby's blanket before lifting him**
   (`WhiteSky._brush_snow`): twelve small drifts sunk into the blanket's top
   over the body and legs (`_lay_snow`, `SNOW_LUMPS`; the face and the mark
   left clear), one sweep of the hand on the feet's side, palm down, from the
   middle off the end (`BRUSH_IN` 0.25 s, `BRUSH_SECS` 0.35 s), each drift
   going as the hand passes, a puff of snow off the end (`_snow_puff`, its
   flecks `_snow_dot`: white to clear, not the sparks' black-edged dot) and a
   soft snow step under it; his other hand goes under the head's end
   meanwhile (alone, bent over, it hung back from his shoulder). The lift
   starts as soon as both hands are on, so from the prompt to the child in
   his arms is 4.6 s in the test (4.5 before). `brush_snow = false` leaves it out.
4. **The tunnel mouth and the thorn bushes** (`AshfordNight._hillside`): hooks
   for Gary's models, `assets/models/ashford/tunnel_mouth.glb` (fitted to the
   drawn bank's place and size, `MOUTH_SIZE`) and `thorn_bush.glb` (one at each
   of the six bushes' places, sized and turned each its own way), each falling
   back to the drawn one on its own (`_fitted`). Prompts in Still to Make,
   "13. The look back". Corin now comes **up the hill from the village** to
   them (until now from 3 m behind the mouth: through the bank, his knees 17
   to 28 cm in it, and before that through the dry-stone wall that runs down
   the hill 3 m west of it), filmed from up the hill beside them with the
   village's lights behind him.
5. **A gentler waking stretch** (`Figure3D.STRETCH`): the arms 135 degrees up
   and a little out, the elbows bent and the hands coming in over the head,
   the back arching, the face lifting (it was 165 degrees, dead straight,
   and the shoulders twisted 150 to 175 degrees on all four looks).
   `tests/stretch_probe.tscn` tries shapes on a model and photographs them;
   this one is clean on all four.
6. **Bram's lines at the three moves in the snow duel** (`WhiteSky.MOVE_LINES`,
   `_move_line`): "One more hour. That's all I need." (the Unspent Hour), "Get
   back from him." (the hound), "Write it in my name, then." (the Last Page).
   Said over the move and gone by themselves (a line elsewhere waits for a
   tap; these mustn't hold the duel); the next move waits for the line.
   Their ids are on the voice sheet (`docs/script/vo_lines.md`, lines 5 to
   7: the sheet's numbers after them moved up three).
7. **Damage numbers in the blow's colour, and the stone cracking under a hurt
   Totem**: see the duel's "12 November, later" below.
8. **Press and hold to skip the opening movie**: see Opening movie.

### And six more yeses (12 to 13 November)

The suggestions after the eight, all six said yes to:

1. **Tilly hides her face in Corin's arm** as the white light comes down to
   you (`Ashford.TILLY_HIDES`: the last quarter of its fall): turned to his
   elbow, her head down against it (`eyes_on` under it); after the flash she
   lets go and looks up at you.
2. **The crying eases at Bram's first touch** (`WhiteSky.CRY_EASE_DB`,
   `CRY_EASE_PITCH`): as his hand sweeps the snow off, the sobs go 9 dB
   quieter and a little slower, then stop once he lifts the child, as before.
3. **A knockout splits the stone** (`DuelCracks.split`, from
   `DuelField3D.crystal_death` as it bursts): its cracks run out to the edge
   at once and blaze in its colour, 26 chips of stone fly up and fall back
   (`SPLIT_CHIPS`), and the broken stone stays 1.6 s after the slot is
   cleared, fading over the last 0.8 (`AFTER_KO`), instead of mending at once.
4. **Critical hits** (a natural 20 on the strike's roll): the number gold
   (`DuelScreen.CRIT_GOLD`), bigger (`CRIT_SIZE`), a dark gold edge round it,
   and "CRITICAL" under it (`hit_tag`: with "WEAK! ×1.5" when it's both); a
   critical on Life the same.
5. **Hold to skip everywhere** (`scripts/ui/hold_skip.gd`, `HoldSkip.attach`):
   (16 November: not the Prologue's films any more, which is all of them so
   far; below) the story films get a "Hold to skip" button once they've been seen
   (`StoryFilm.seen`, `Game.settings.seen_films`; the first time through,
   none, as the Night of the White Sky), on a layer over the subtitles, and
   the device's player's own label when it covers the view. Skipped, the
   rest of the film goes at once, but every choice still in it is asked,
   over black or its held frame, so the story keeps its picks; a part after
   a skip isn't played. The Night of the White Sky's Skip holds too (not E or
   A there: they make the moves). `tests/story_film_test.tscn` checks a tap
   doesn't skip, a hold does, the choice is still asked and kept, and there's
   no Skip the first time. (Also: skipping the snow early read its duel
   screen after it was freed; it stops waiting for it now.)
6. **The attic sitting fixed** (after the white light): sat up in bed, the
   knees come up a little (`Figure3D.LONG_KNEE`, the shins back down to the
   heels) and the feet stay square to the shins, lolling a little
   (`LONG_FOOT_DROP`): the knees were 3 cm into the mattress and the ankles
   bent 84 to 85 degrees. The palms rest on the mattress beside the hips
   (`AshfordNight._hands_on_bed`, `_hands_up`: flat in bed, the arm's own
   turn on the edge, held at the mattress's height by `Figure3D.press`), off
   for the moment they look at their hands, and the mattress is a solid for
   the hands (`InnRooms` attic `hand_solids`, `hands_off`): the arms hung
   4 to 17 cm into it. The night's whole run now shows one body finding, the
   hand gripping the hay cart in the heave.

### Three more (13 November)

From the suggestions after the six, Gary said yes to 1, 3 and 4:

- **KNOCKED OUT no longer lands on the health strip**: the knocked-out
  Totem's Health strip (still up from the blow that broke it, saying
  BROKEN) fades as the words come (`DuelScreen._strip_away`). On the rival's
  row the strip's own clamp kept it inside the picture right under the words.
- **Badly hurt Totems look it** (`DuelField3D.WOUNDED`, a third of its
  Health): the model sits lower (`WOUNDED_SQUASH`, 0.9) and leans to one side
  (`WOUNDED_LEAN`), eased in slowly; its breathing slower and deeper
  (`WOUNDED_BREATH`); its idle clip at 0.7 speed (`WOUNDED_IDLE`,
  `_wounded_idle`: only the idle, never an attack or a hit). Healed above a
  third, it straightens and its idle comes back to speed. A painted cut-out
  sits lower and breathes slower the same way.
- **A critical's gold ring** (`DuelField3D.crit_ring`, from
  `DuelScreen.fx_totem_hit` on a natural 20): two gold rings racing out
  across the floor from under the struck Totem, a gold flash and gold
  sparks round its feet, slowed with everything else by the slow-motion
  that follows.

`tests/crack_shot.tscn` checks the wounded stance (and that a Totem above a
third isn't), the slowed idle, and the strip gone at the knockout, with a
still of the gold ring.

The body check names a mesh made in code by its shape and size
("ArrayMesh 2.00 x 0.12 x 0.84 m at ..."), so a finding can be told from its
neighbours.

Also: the voice sheet (`tools/vo_sheet.py`) read a dictionary of lines
(`MOVE_LINES`) as one more line, its last, said twice; a dictionary as a
value is stepped over whole now. The body check sees the walls and other
things drawn many at a time (`MultiMeshInstance3D`: the dry-stone walls,
the fences), which it couldn't before.

### The Shardlands' look and the duel's drama (14 November)

Gary (14 November): "Can we make the bram bit at the beginning look visually
better and smoother - I want best looking graphics and scenery - also how
could we make the battle more dramatic". The Night of the White Sky was
rendered as a Mac draws it first (stills, `docs/handover/2026-11-14.md`), and
what follows is what those showed and what was done about each. The shared
parts are in `scripts/story/shard_set.gd` (`ShardSet`, new).

**The walk's look**

- **It was never night.** The picture was one pale lilac wash from edge to
  edge: the fog lit the whole sky. `ShardSet.night` gives the fog nothing of
  the sky's (`fog_sky_affect` and `volumetric_fog_sky_affect` 0, no ambient
  light in it), so it's a dark sky with stars and a moon over a low haze.
  The sky's horizon is kept the haze's own colour (`_set_sky_k`), so no line
  shows between them.
- **Lit from ahead of him.** The moon stands low ahead on his right
  (`MOON_ROT`, the sky's own moon moved to where its light comes from); when
  the sky tears the light changes hands to the tear (`TEAR_ROT`, `TEAR_COL`,
  `TEAR_ENERGY`), under the white that washes over the screen as it opens.
  Every drift, crystal and his own shoulders are edged with it, and the
  shadows lie towards the camera (every spire casts one now). A soft light
  on him alone (`FILL_LAYER`, a light that falls on nothing else) keeps him
  a man and not a cut-out from behind.
- **The snow** (`ShardSet.ground_material`, `GROUND`): long ridges laid
  along the wind with their shape in the light, snow snaking across the
  surface on the wind, glints that come and go as the camera moves, the
  crater's glass dark. All read from one tiling texture made once
  (`snow_tex`: drifts, grain, ridges, glints): a dozen texture reads a pixel
  where the old shader worked eleven layers of noise out by hand for every
  pixel, so it's lighter on the Mac than what it replaces, and it can't
  shimmer in the distance (the texture has mipmaps; sums of sines haven't).
- **The land** (`WhiteSky.height`, `_build_ground`): away from the crater,
  where every shot of it was set, the snow lies in long dunes; far out,
  past where he can walk, it rises to hills. The field is 380 m across
  (`ShardSet.ground_mesh`), its squares under half a metre over the crater
  and the way to it where they were a metre, coarse at the hills.
- **The Shardlands on the horizon** (`ShardSet.far_range`): three dozen
  shards as big as hills in a ring 130 to 225 m out, dark against the night
  until the sky opens, then lit on the faces turned to the tear. Drawn in
  their own shader with no fog on them (`RANGE`: they stand in a far haze of
  their own, `FAR_NIGHT` to `FAR_TORN`).
- **The crater's light is what he walks to** (`_shaft`, `_halo`,
  `ShardSet.shaft`): a column of pale light standing out of it into the sky
  and a glow over its rim, seen through the storm from his first step. They
  sink as he nears the rim (from in or over the bowl they'd lie across the
  whole picture) and are gone by the rim's shot, where the child's own
  small light is what's seen.
- **The storm** (`ShardSet.storm`): small flakes drawn as short streaks
  along the wind, a few soft ones by the lens, sheets torn along the
  ground, and banks of blown snow drifting through that give it depth. The
  old "sheets along the ground" stood upright like rain: a standard
  particle billboard stands every particle upright on the screen whichever
  way it's going. `ShardSet.STREAK` turns each along its own way.
- **The torn sky**: colours hanging under the tear in folds, wavering
  (`sky.gdshader`'s new `aurora`; `village_glow` 0 takes Ashford's warm
  horizon glow off out here; both default to what Ashford had).
- **The crater**: its bowl was a white dish and every close shot in it had
  a blank white behind it. Three things did it: the light at its floor
  lying bright three metres out, the crater's lamp a metre or two over
  near-white fog and pale glass, and the glass mirroring the whole torn
  sky. Now it's black glass with a pool of light under the child
  (`GROUND`'s glass, `CRATER_LIGHT`, the lamp's share of the fog).
- **The shot before the hunter comes** was taken from under the bowl's lip,
  through the back of the snow, so the picture's bottom corner was a hole
  into the sky. It stands on the slope now, aimed between him and the rim
  on a wider lens: he's whole and small in the foot of the bowl with the
  empty rim over him.
- His footprints (`ShardSet.Prints`, at each `Figure3D.footfall`), filling
  in behind him; snow kicked up at his feet as he walks (`_kick`); the
  picture's corners drawn down a little (`ShardSet.vignette`).

**Smoother**

- **His walk**: he was at full pace the frame a key went down and stock
  still the frame it came up, and a new way was taken at once. His pace is
  worked up to and let go of now (`WALK_ACCEL`, a third of a second from
  standing), a turn is walked round in an arc, and a tap on the snow is
  eased up to (`WALK_SLOW_IN`).
- **The camera behind him**: its heading came round at a rate set by the
  frame, and it chased its place by a fixed share a frame, so every start,
  stop and turn of his was a jolt in the picture. Both are on springs
  (`CAM_SMOOTH`, `CAM_TURN`: they ease away and ease to rest, the same at
  any frame rate), it looks a little ahead of the way he's walking
  (`CAM_LEAD`), and it's kept out of the drifts.
- **At the rim** the walk's camera rises to the shot down into the bowl
  (`REVEAL_RISE`) where it used to cut.
- The frame rate itself can't be measured here (no graphics card). The
  snow costs less than it did and nothing heavy was added to the walk.

**The duel's set** (`WhiteSky._dress_duel`)

The duel stood on a set of its own that had nothing to do with the walk: a
flat dark blue floor that read as sea, under a black sky
(`DuelField3D.film_mode`). It stands in the walk's Shardlands now: the same
snow, level under the Circle and in dunes beyond it (`duel_height`), the
great shards on the horizon, the same storm about the camera, and the torn
sky across the picture behind the hunter with its colours hanging under it
(`DUEL_TEAR`). The light comes from it, low and from behind the pack
(`DUEL_KEY_ROT`), so every Totem is edged with it and throws a long shadow
towards Bram, and the pale hounds stand out on the shadowed snow. Out in
the dark behind the hunter are the eyes of the rest of its pack
(`_pack_eyes`), blinking. A film's own flashes are turned down for white
snow (`DuelField3D.flash_k`, 1 everywhere else): made for a dark floor,
every call and knockout burned the whole picture white.

**The duel's drama** (at the film's own beats, `WhiteSky._on_beat`)

A film had none of what an ordinary duel has had since 5 November (no
freeze, no slow motion, no punch: `DuelScreen._filmed`).

- *A big blow*: time stops for a blink (`_slow`), the picture is punched
  from where it landed, its edges flare (`_wash`) and the snow jumps in a
  ring.
- *A Totem broken*: slow motion as it bursts; the sky flares and a bolt
  comes down out on the Shardlands, thunder a moment after (`_sky_flare`,
  `ShardSet.SkyBolt`, Gary's `thunder_far`). One of Bram's: the child cries
  out in his coat, he staggers, the hunter comes a pace nearer, more eyes
  open in the dark and the storm rises (`_bram_loses_one`).
- *The Last Page* is waited for in a hush, as the rim was before the hunter
  came: the wind drops, the snow hangs, the music dips, and across the
  Circle the hunter raises its cards for the end. Played, the storm comes
  back at once, harder. As Orlanthe's blow lands the sky splits wide, three
  bolts fall, a wave of light and a wall of snow run out from the Circle,
  the ice all round it blazes (`_last_page_lands`), and the white follows.

None of it changes what happens in the duel, its order, or how long the
player has to choose (`WhiteSkyDuel` is untouched), and the clock is never
left slow: skipped or left in the middle of a blow it's put straight
(`_close`, `_exit_tree`; `white_sky_test` fails if it isn't).

**Checked** (14 November): `tests/white_sky_look.tscn` (new: stills of the
set without playing it) as a Mac draws it and as a phone's Smooth does
(`-- --phone`); `white_sky_test` drawn as a Mac draws it, whole and the duel
alone, every still looked at; headless PASS whole, the duel alone, and
skipped at 20, 58, 65, 76 and 79 s; `white_sky_play_probe` ok;
`white_sky_world -- <dir> play` to "done"; `first_launch_test` and
`-- again` ok; `load_all` 0 failed; `duel_sim -- 100` 0 invariant errors;
`puzzles_test` PASS; `ambience_test` ok. **Not checked:** anything on a real
Mac or iPhone (the frame rate above all); the phone link's picture; the
body sweep (no pose of his was changed).

### The Shardlands, second pass: Gary's eight yeses (14 November, later)

Gary said yes to eight of the suggestions that went with the look pass above
("1 yes 4 yes", then "5 yes 6 yes 7 yes 8 yes 9 yes 10 yes 11 yes"), and
while they were being built: "make sure you're running the prologue and the
best possible graphics and visuals". All eight are in the Night of the White
Sky (`scripts/story/white_sky.gd`), with the shared look in
`scripts/story/shard_set.gd`. **Number 10 (choosing which hound to strike)
was not built**, see the end.

- **1. Driven to one knee** (`_to_knee`, `_rise_to_play`). When his second
  Totem falls (the Loomwarden: `KNEE_AT`) he staggers as before and, as the
  slow motion on the Totem runs out, the picture cuts to low behind him and
  he goes down on his right knee in the snow, bent over the child, the snow
  jumping where the knee lands; past his shoulder the hunter comes its pace
  nearer. He stays down through the hush in which the Last Page is waited
  for and comes up off the knee as it's played, his arm going up with the
  card (the Last Page's own shot starts low over his shoulder, so it rises
  with him). `Figure3D.kneel(..., upright)`, the one-knee kneel at its right
  height. Three things had to follow him down: the child (`_carry_child`: it
  was held at a fixed place in front of where his chest *stands*, so it
  would have hung in the air over him; it's carried by his chest bone from
  the fall on), the shots placed by his head (`_over_bram`) and the check
  that keeps his face out of every shot (`_face_seen`), which take his head
  from `_bram_head` (`HEAD_KNELT`, measured: `white_sky_test` fails if his
  head on his knee is more than 22 cm from it).
- **4. The phone shaking in the hand** (`scripts/ui/haptics.gd`, `Haptics`,
  new): a short buzz of the phone's own motor on a big blow, a blow on a
  duellist, a Totem broken, his knee landing, and a long one as the Last
  Page lands. `Input.vibrate_handheld`; nothing happens on a Mac. Settings
  has a **Vibration** switch where there's a motor (`Game.settings
  ["vibration"]`, on by default). Every duel shakes it too now (below).
- **5. The opening's wide shot** (`_open_k`, `OPEN_FROM`, `OPEN_LOOK`). The
  black lifts on the Shardlands from high and far behind him, him small in
  the foot of the picture and the crater's column of light ahead; it hangs
  there a moment (`OPEN_HANG`) and comes down behind his shoulder
  (`OPEN_SECS`), where how to walk is shown. Gary's rule of 5 November
  ("nothing should take the walk from him") stands: the walk is his from
  the first frame, and steered (the pad, a key, a tap on the snow) he sets
  off at once and the camera hurries in after him (`OPEN_HURRY`). Where it
  starts was looked for among the shards: from behind his right one of the
  great ones stood square in the middle of the picture with the crater's
  light behind it, and from higher and further back two of them walled the
  picture in. Morrowen's line waits until the camera is half way down
  (`OPEN_LINE_AT`): spoken at once, its words lay across the foot of the
  picture, over him.
- **6. His coat and hair in the wind, snow on his shoulders**
  (`ShardSet.weather`, `WEATHER`). His model is one skin over a walking
  skeleton, so nothing in it moved but what the bones move. He wears a
  shader of his own in this memory (his model's own textures, lit as
  before), and where the wind can take hold is painted into his mesh's
  vertex colours once, worked out from the model at rest
  (`_weather_mesh`): the coat's skirt from nothing at the belt to all of it
  at the hem (what stands clear of his legs; not his arms), and the hair
  tied back behind his head. The skirt is pushed down the wind: pressed in
  a little on the side the wind comes from, blown out and flapping on the
  other, the hem lifting in a gust. Snow lies across his shoulders and
  shoulder blades and dusts his hair, soft-edged, with a little driven onto
  his windward side; it gathers as he walks (`SNOW_ON_SECS`) and stays on
  him through the duel. Where it lies is painted in too (the vertex
  colours' alpha: how each part of him faces the sky as he stands, and
  across his back as a man bent into the wind): taken from the way he faced
  the sky each frame, his whole back went white the moment he bent over the
  child. **His hair is tied back tight in the model**, so there is only a
  knot of it to stir: it moves, but it is small.
- **7. The wind fights him** (`_gust_step`). Gusts on the walk: the first
  three and a half seconds after he first sets off, then one every seven to
  ten seconds, and one as the storm comes back after the hunter is
  glimpsed. Each is heard rising, a sheet of snow drives across him, the
  snow in the air and along the ground runs faster, the haze thickens, the
  picture is buffeted, his coat is torn at, he leans into it (`_lean`) and
  his pace drops to a little over half (`GUST_PACE`); then it eases. He
  still goes where he's steered. (A gust that waited for the sky to open
  never came: the walk to the crater is too short.)
- **8. A bigger arrival for the hunter** (`_rim_flash`, `_rim_pack`).
  Before the gust it forms in: a bolt comes down out beyond the rim, the
  sky and the haze behind the rim are lit by it, twice, as lightning
  flickers, the light from ahead flares so every shard's shadow is thrown
  down the bowl at him, and for that moment the hunter stands on the rim, a
  black shape against it. Then the dark, and the rim is empty; the gust and
  the forming follow as before. After "Not this one." the picture goes wide
  from behind him and the eyes of its pack open in the dark along the lip to
  either side of it, one pair after another, a low growl among them; then
  its cards rise. (`_eye_pair` is shared with the duel's pack.)
- **9. The ice joins in.** The ice takes the torn sky's colours once it's
  open (`ICE`'s `sky_k`, `ice_sky`: violet, teal and gold in the rims, the
  points and the facets' edges, each facet its own). And as the Last Page
  lands the nearest crystals across the Circle burst one after another as
  the blow runs out to them (`_shatter_ice`: a flash at the heart, splinters
  thrown up and out point-first, a puff of frost, a stump left standing);
  four, six or eight of them by `Gfx.level()`.
- **11. The ice's sounds.** `ice_ring` (a shard singing: in each gust on
  the walk, and in the hush before the Last Page), `ice_crack` (at each
  bolt: the rim's, and every time the duel's sky flares) and `ice_shatter`
  (the crystals bursting). **They are stand-ins made by the game**
  (`Sfx._synth`, `_ring`, `_pings`) until Gary's recordings are saved as
  `assets/sfx/ice_ring.ogg` (and `_2`, `_3`), `ice_crack.ogg` (and `_2`)
  and `ice_shatter.ogg`; his are used the moment they're there. The
  stand-ins are made once, under the opening's black (`_warm_ice_sounds`).

**10 was not built.** "Choose which hound to strike" contradicts Gary's own
film brief (`docs/script/films_plan.md`): his shot of that move
(`white_sky_move_2_4k.mp4`) and the whole duel shown later on the Thornwood
road have the Unspent Hour bursting the Blazehound. He was told, and asked
to say "10 anyway" if he still wants it (it would then be built so his clip
plays only when the Blazehound is the one picked).

**Checked** (14 November, later): the whole prologue played with the picture
drawn as a Mac draws it at its full settings (`white_sky_test ... keys`: 42
stills, PASS), the duel alone the same way, and its opening seconds again
after the wide shot was moved, every still looked at; the new views of
`white_sky_look` (`open`, `flash`, `eyes`, `close`), as a Mac draws them and
as an iPhone's Smooth picture does (`-- --phone`). `white_sky_test` checks
the eight itself now and fails without them (the wide shot starting high and
coming down in time, steered or not: `hurry`; a gust that slows him; snow on
him by the rim; the lightning and the eight pairs of eyes; the knee down and
up and the child going down with him; the ice breaking; the buzzes asked
for; the three sounds). Headless: PASS whole, `hurry` and `duel`; skipped at
13 and 14 (the wide shot), 20.5 (a gust), 51.2 (the lightning), 61 (the eyes), 69.6
(a blow's slow motion), 86.3 (going down on the knee), 90 (on it), 92.6
(rising) and 95.4 s (the ice breaking), PASS each; `body`: eleven findings,
eight his hands in the blanket at the lift as before and three on the knee
(his left hand and his chest a few centimetres into the bundle held against
it, which no shot sees: every shot of him is from behind).
`white_sky_play_probe` ok; `white_sky_world -- <dir> play` to "done";
`first_launch_test` and `-- again` ok; `options_shot -- <dir> -- --phone`
(the Vibration switch is there); `load_all` 0 failed; `duel_sim -- 100` 0
invariant errors; `puzzles_test` PASS; `ambience_test` ok. **Not checked:**
anything on a real Mac or iPhone; the frame rate; whether the phone
actually buzzes (there is no motor here: the test counts what was asked
for); how the cloth and the gusts look moving (stills only); the phone's
Smooth picture beyond those few stills; how the stand-in sounds sound.

### The phone's shake in every duel, and "Best picture" on a Mac (14 November, evening)

Gary's "1 yes 4 yes" to the suggestions that went with the second pass.

**The phone shakes in every duel** (`DuelScreen._buzz`, `Haptics`). It did
only in the opening memory. In any duel played on a phone it's shaken by a
big blow on a Totem (one that stops time: `HIT_STOP_DAMAGE` or more, a
weakness struck, a critical) and on a duellist (`Haptics.BLOW`), harder as a
Totem breaks (`HEAVY`), and long on the blow that ends the duel (`LONG`,
`_finishing_start`). Not a small blow, a burn or a poison's tick; not in a
duel run at a watcher's speed; not in the filmed duel, which shakes it at
its own moments (`WhiteSky`). The **Vibration** switch on the Options page
turns all of it off. `tests/haptics_test.tscn` (new) checks each of those
by what was asked of the phone; nothing here can feel it.

**"Best picture"** (`Gfx.Best`, new; Options, on a Mac or PC only, off by
default: `Game.settings.best_picture`). On, everything drawn in 3D is drawn
the sharpest the game can:

- *edges*: four samples a pixel where a view had two (4x MSAA: the world,
  a duel's field, the Night of the White Sky);
- *shadows*: the sun's, the moon's and the tear's shadow map twice as fine
  each way (8192 for 4096), each lamp's the same, and the softer filter
  (Soft High for Soft Low);
- the small shadows where things meet (SSAO) worked out more finely;
- snow, grass and stone seen at a slant stay sharp into the distance (16x
  anisotropic filtering for 4x);
- models keep their full shape however far off (no simpler copies);
- skies and haze shade without bands (debanding).

It costs frame rate, most of it the edges and the shadow maps, and **how
much can't be measured here** (no graphics card), which is why it's a switch
and off until asked for. While it's on the frame-rate guard of 11 November
stands down (`Gfx.Guard.on`): the guard's whole job is to draw the 3D
smaller when the Mac can't keep up, which would undo what was asked for.
Off puts every view back exactly as it was made (each keeps its own
settings on it, `gfx_was`) and the guard back. A view made while it's on is
dressed as it's made (`Gfx.apply`; `DuelField3D` sets its own lamps' shadow
map before that call now, so it's doubled too). A phone has its own two
settings (Smooth and Full) and none of this.

**A bright dot that wasn't the moon** (found by this; `ShardSet.SHAFT`).
With four samples a pixel the first still had a row of blown-out white
dashes across the sky over the crater. They were on the top edge of the
glow that stands over the crater's rim (`_halo`, a sheet of light): along a
sheet's own edge the edge-smoothing works a pixel out from just outside
it, and there the shader raised a number under nothing to a power, which
isn't a number at all; such a pixel is black and the picture's glow
spreads it into a white blot. With two samples a pixel it had been
happening since the look pass that morning, one pixel now and then on that
line, each a small glowing dot that came and went: it is in that pass's
stills, and it was taken for the moon. The shader keeps inside its sheet
now, and there is none (counted in the stills: 172 such pixels with Best
picture on before, 1 with it off, 0 either way after).

**Checked:** `tests/best_picture_test.tscn` (new: off, on, a view made while
on, a duel's field, off again, and `-- --phone`); `haptics_test`; stills of
the Shardlands with it off and on (`white_sky_look ... -- --best`, the
software renderer); `options_shot` (the switch is on the page);
`white_sky_test` whole and `duel`; `load_all`; `duel_sim -- 100`;
`duel_monkey`. **Not checked:** the frame rate with it on, on any real Mac;
the phone's buzz in the hand.

### Before "Not this one.", into the duel, and the Summon's video (14 November, night)

Gary, having played the second pass: "need something before bram says not
this one otherwise whole thing doesn't make much sense and maybe something
that leads into the battle - as well as something that shows we are now
seeing the end of the battle and when bram plays the summon we need to see
the summons video". Four things, all in `WhiteSky`; the script
(`docs/script/v7_prologue.md`) has them written in.

- **What it has come for** (`_the_demand`). The hunter has no face and no
  voice, so what it wants is shown. On the rim it puts out its long arm,
  the hand open, at the child (`Hunter.reach_for`, `WhiteSky.Aim`: its model
  has no clip for it, so its upper arm and forearm are turned to point at
  the child over its idle). That is seen from beside it on the rim, close
  against the sky: from Bram's side the arm comes straight at the camera
  and is lost against its cloak. Then, from behind Bram: the mark over the
  child's heart answers, its light spilling out round him through his coat
  (`_mark_halo`, the child's own lamp raised), motes of it lifting off
  towards the open hand (`_drawn_light`), and the child crying out. He
  turns the child away, his back bent and both arms round it
  (`SHIELD_TURN`), and the light is shut in. Then "Not this one." He turns
  to his left, away from the camera behind his right shoulder, and isn't in
  the shot of the arm at all: his face is still never seen.
  **The motes going to the hunter's hand are new to the story**: nothing in
  the script said the hunter draws at the mark. Gary has been told.
- **The lead-in** (`_to_the_duel`). After his line and the pack's eyes, from
  behind and above him: the hunter's cards rise as before; he squares to it
  and his own come up in answer, a fan of gold light by his free hand
  (`_raise_bram_cards`); and a Circle of light draws itself in the snow and
  the glass between them, round from his feet both ways until it closes
  under the rim. The snow's own shader draws it (`ShardSet.GROUND`'s
  `ring`), so it lies on the bowl as the bowl lies.
- **We join the duel at its end** (`_late_caption`, `LATER`). The white of
  the cards goes to black and a caption stands on it as the opening's does:
  "The end of the duel" / "Bram is down to his last cards." Then the black
  lifts on the Circle. Cut to straight from the raised cards, the duel's
  last three moves read as its beginning. **The words are mine**; Gary has
  been asked whether he wants others.
- **The Summon's video** (`spec.film_summon_clip`, `DuelScreen.fx_summon`,
  `summon_clip_on`). A filmed duel played no Summon video (12 November: the
  film directed its own Summon). This one asks for it: when the Last Page
  is played, Orlanthe's video plays (the full one the first time, as in any
  duel; "Summon videos: Off" in Options still means none). Because the video
  is the whole screen from the moment the card is down, what was seen as
  the card went down comes first now (`_before_summon_clip`,
  `LAST_PAGE_FIRST`): low over his shoulder he comes up off his knee, the
  card going down as he rises, his line with it; then the move is made and
  the video begins. While it plays the film's clock stands (`FILM_MAX`, the
  ten seconds the Last Page is given), the film's bars and the picture's
  shaded corners are off it, the storm is out from under it, and a tap
  skips it; when it ends the Last Page's own shot begins, Orlanthe comes
  down on the field, and the white follows the blow as before.

The first card is played about a minute and a half in now (it was 75
seconds): the three new passages are about fourteen seconds between them.

Two sounds of their own, stand-ins until Gary's are saved in `assets/sfx/`
(`Sfx._synth`): `mark_wake` (the mark answering, about 3 s) and
`circle_draw` (the Circle drawing itself and closing, about 3 s).

Two things found by looking, not by the tests. **The video played unseen**:
a filmed duel puts its `overlay` away with the rest of the HUD, and the
Summon's video was put on the overlay, so the first drawn run held the shot
of his shoulder for ten seconds while the test passed. In a film it goes on
the duel's screen itself now (`fx_summon`). **The light round him**
(`_mark_halo`): `Color * MARK_HALO` multiplied the alpha as well, squaring
the number (2.6 was a hard white disc over him, 0.55 nothing); the alpha is
kept at 1 and the number is 1.5.

**Checked:** `white_sky_look ... demand` (the pick-up played, then the arm,
the mark, the turn, the cards and the Circle), every still looked at, and
changed by them (the arm couldn't be seen from his side; the first Circle
was a string of blown-out beads; the shot of him turning cut him off at the
neck; the light round him, above); the whole prologue drawn at a Mac's full
settings, and the duel drawn again once the video could be seen (Orlanthe's
video fills the screen from the card going down, then the Last Page lands
and the ice bursts as before); `white_sky_test` checks all four (the arm
out, the turn, his four cards and the Circle drawn, the caption, the video
wanted and begun) and passes whole, `hurry`, `duel` and `body`, and skipped
at each new moment (60, 62.5, 70, 76, 107, 109 s); `haptics_test`,
`best_picture_test`, `summon_video_test`, `white_sky_play_probe`,
`first_launch_test` (and `again`), `white_sky_world ... play`,
`duel_sim -- 100`, `duel_monkey`: ok. **Not checked:** anything on a real
Mac or iPhone (the apps play Gary's masters through their own player; here
it was the small Theora copy); how the arm, the turn and the Circle look
moving; the two stand-in sounds were measured, not heard.

### Flashes of the fight, the walk out, the mark, the title and the child's tune (15 November)

Gary, having played the build with the four changes above: "i still feel
something more is missing from the prologue any ideas?" He was given six
ideas and then five more, and said yes to six of them: **2** the walk out,
**4** the mark links the two times, **5** the title after the memory, **6** a
tune for the child, **8** a small hand, **11** three flashes of the fight.
(Not asked for, still his to say yes to: showing the price in Morrowen's
book; the player shielding the child; where "Sprout" begins; snow filling
his prints; one card left glowing in the snow.) All in `WhiteSky` but the
attic's half of the mark; the script (`docs/script/v7_prologue.md`) has them
written in. The opening is about 40 seconds longer.

- **Three flashes of the fight** (`_flashes`, before `_late_caption`). The
  Circle closes and the picture goes white, as before; then three cuts of the
  duel, `FLASH_SECS` each with a white flash between: the pack coming at him
  from low behind his shoulder; one of his Totems, a Weft Serpent, struck by
  a bolt from the hunter's cards and gone into light; a hound in the air at
  him and the blow landing at his feet, the child crying out. They're played
  on the duel's own field, which has been built and waiting since the
  opening's black, with creatures of their own (`_flash_model`: the duel's
  models, dressed as the duel dresses them, the hunter's as white smoke),
  taken away before the duel's set board is drawn. He and the hunter are
  stood on the field for them (`_stage_duellists`, which `_duel` uses too).
- **The walk out** (`_walk_out`, after `_duel`). The memory ended on the Last
  Page's white and went to black. Now the white lifts on first light
  (`_first_light`: the tear closed, the sky's own `dawn` turned part way up
  with its sun under the horizon the way he came, the light low and warm from
  there, the storm down to a few slow flakes). He's in the bowl with the child,
  his back to the hunter's rim, and the walk is the player's again
  (`OUT_PACE` of his pace), his prints the one line in the snow
  (`ShardSet.Prints.long_lived`). The hunter stands on its rim behind,
  turning to watch him; he can't walk up to it (`HUNTER_KEEP`). Past `OUT_AT`
  the walk is over: from behind the hunter on a long lens, him small beyond
  the far lip, walking on (`_auto_step`), his line of prints up out of the
  bowl (`_track_step`: a soft dark furrow, because prints are a few pixels
  from there; the side of the hunter the shot is taken from is the one whose
  way to him is clearest of the ice, `_sight_clear`); a gust, and the hunter
  isn't there. **It's now seen that Bram got away** (the script said "nobody
  sees who won"); what became of the hunter still isn't.
- **A small hand** (`_small_hand`, on the walk out, once he's over the lip:
  `HAND_AT`). One of the last of the night's lights comes down to them; the
  walk's own camera comes in over his left shoulder (`_hand_k`: the walk
  stays his under it); a small hand in a bunched woollen sleeve comes up by
  his shoulder, open, and closes on the light (`_make_tiny_hand`: a wrist, a
  palm, four fingers and a thumb on knuckles of their own, a third bigger
  than life so it reads); the child's tune; it goes back down into his coat.
- **The mark links the two times.** The last picture of the memory: behind
  him, stopped, his head down to the child; the mark's light comes up round
  him (`_mark_halo`), the picture closes to black about it and a picture of
  the mark is left up alone (`SealMark.hold`: a layer of its own over the
  subtitles and captions, belonging to the world so it outlives the memory).
  It stays through Morrowen's line, the title and the attic's caption. Then
  the attic's first picture (`AshfordP1._wake_on_the_mark`): the camera is
  set square on the sleeping hero's own mark at the held mark's place on the
  screen and its size (`SealMark.frame`), his mark lit and seen through his
  shirt (`SealMark.through`: his collar lies over it; a film's bars on this
  one shot), the attic comes up
  round it and the held picture lets go; then the camera draws a little way
  back as his mark goes out (`SealMark.go_out`) and the picture goes through
  the dark to the bed's own shot, where he wakes as before (the walk is his
  about four seconds later than it was). Skipped, the mark still comes up on
  the black (`_close`).
- **The title after the memory** (`_title_card`). After "Twenty years later,
  the debt came due.", under the mark: THE / COVENANT WAR / THRONE OF AGES in
  the title screen's lettering and gold, with the title screen's theme
  (`menu_theme`); `TITLE_HOLD` seconds, or a tap. The theme goes out under the
  attic's caption and the village's music comes in as he wakes.
- **A tune for the child** (Sfx `child_tune`). A few soft notes, three
  times: as the child goes quiet in his arms (the walk's music dipped under
  it), as the small hand closes on its light, and as the attic comes up on
  the hero's mark. A stand-in like a music box (`Sfx._chime`, ten notes,
  about seven seconds) until Gary's own is saved as
  `assets/sfx/child_tune.ogg`.

Found by looking, not by the tests. **The sky went black** on the walk out,
with a white glow round everything that stood against it: the moon had been
put "straight down", and the sky's shader takes a cross product of the
moon's direction with "up", so every pixel of the sky was not-a-number.
**The small hand** was first a pale dot on a grey post, then, lit, a candle:
it's bigger than life, its sleeve is bunched folds, its light is small, and
it happens on level snow (on the bowl's steep side the camera, a spring
behind him, hung low and the hand stood in the top of the picture). **The
mark came up on Bram's back** as if it were his while he could still be
seen: it comes as the last of the light goes. **The hero's mark couldn't be
seen** in bed (his shirt is over it): it's drawn through the cloth for that
shot, and goes out rather than fading to ash. **The camera's way back from
the mark** was one move round to the bed's shot: it passed close over him
where his hands and waistcoat come through the blanket (too small to see
from the bed's shot), so it draws back a little and goes through the dark
instead. **The second flash's Totem**, the Glyph
Warden, read as the hunter from behind; squashed flat as it broke, it lay
there like a dropped cloak. **The third flash's hound** was hidden behind
him.

**Checked:** `white_sky_look ... out` and `... fight` (new: the pick-up
played, then the walk out to the title, and the three flashes), every still
looked at, six and three times over as they were changed; the whole
prologue drawn at a Mac's full settings (75 stills: the flashes, the walk
out, the hand, the hunter gone, the mark, the line, the title, in their
places); `tests/mark_wake_test.tscn` (new: the memory skipped to its end in
a new game, the mark, the title and the caption, the attic opening on his
own mark at the held one's place and size, and the walk his at the
washbasin) headless and drawn; `white_sky_test` checks the new parts
(three flashes; the walk out walked past `OUT_AT` and never within
`HUNTER_KEEP` of the hunter; the small hand; the hunter gone; the mark left
up; the tune asked for twice; the title) and passes whole, `hurry`, `duel`
and `body` (the body check's only findings are his arm against the bundle
he's carrying, as at the pick-up), skipped at 60, 77 (in the flashes), 81,
100.5 and 109 s and 1, 6, 10, 16 and 21 s into the walk out (`skip_out=`);
`haptics_test`, `best_picture_test`, `summon_video_test`,
`white_sky_play_probe`, `first_launch_test` (and `again`),
`white_sky_world ... play`, `duel_sim -- 100`, `duel_monkey`: ok.
**Not passing, and not from this:** `ashford_test ... opening` run headless
times out waiting for the mirror, on the code of the 14th as well (run both
ways to be sure); not looked into. **Not checked:** anything on a real Mac
or iPhone; anything moving (stills only: the pace of the flashes, the walk
out, the small hand and the title are judged from stills and timings); the
stand-in tune was measured, not heard; whether the title's theme and the
tune sit well against Gary's music.

### A choice of card in Bram's duel, and the Last Page made more magical (15 November, later)

Gary, to the review of the prologue he'd asked for: "14 yes" (one real
choice in Bram's duel: two glowing cards, and either works) and "can we make
the whole summon process look more magical and better". (12, a Skip the
first time: no. His "2 yes" matched nothing in the list he was answering and
was asked about, not built. He asked how showing the price could keep the
story's secret, and whether lines during the duel were worth having: both
answered in the conversation, neither built; `docs/handover/2026-11-15.md`.)

- **The choice** (`WhiteSkyDuel.PLAY_CHOICE`). At the first of the player's
  three moves both cards in Bram's hand are lifted and glowing, the Unspent
  Hour and the Weft Serpent, and whichever is tapped is the one called
  (`WhiteSky._ask_move` hands the card back to the duel's `Staged` side,
  whose step has "choices"; `_card_at`, `_choose_card`: left and right
  choose for a key or a controller). The duel is still written out and
  played by the real rules, and the rest of it is the same either way: the
  Totem called strikes the Blazehound that turn and breaks it (the second
  step's attacker is "@called": Turn the Glass, or Weave Shut, 5 to call and
  4 to strike, the 9 Essence he has that turn). For the Serpent to strike
  the turn it's called there's a story rule, `champion_swift`
  (`DuelGame`: "a god's champion's Totems strike the turn they're called"),
  beside `free_call`. His line at the call is the Hour's ("One more hour.
  That's all I need.") or, for the Serpent, one of Claude's (`CALL_LINES`:
  "Hold them off. Just a little longer."). **Gary's own shots of the first
  two moves (`white_sky_move_1`, `_2`) are of the Unspent Hour: they play
  only when the Hour is called.**
- **The Last Page** (`WhiteSky._before_summon_clip`, `_call_the_page`,
  `_page_arrives`, `_last_page_lands`; `PageSwirl`). It was a second and a
  half of his back, his video, and then a wide shot in which a wave of light
  came from nowhere: Orlanthe came down and went back up again before its
  blow landed. Now three parts. *The calling*, before the video: the card
  leaves his hand as a page of light (`sigil_card` with Orlanthe's
  painting) and climbs over his head, turning; a ring of runes writes itself
  in the snow round his feet (the ground's `ring`, on the duel's snow now
  too); pages of light with writing on them turn up round him in a rising
  spiral; the page takes fire and a thread of light goes up into the tear,
  the sky answering, as the camera draws back low behind him and lifts its
  eyes up the light; the video comes in on that. *The arrival*, after it: a
  great ring of runes on the Circle, a column of light from the sky
  (`ShardSet.shaft`), pages coming slowly down all over the Circle, and
  Orlanthe coming down the light at three quarters of a duel's pace and
  **staying** (`DuelField3D.summon_descend(..., stay)`,
  `spec.film_summon_speed`, `film_summon_stays`), seen from low behind him
  (`CLIMAX_LOW`). *The blow*: it lands with Orlanthe standing there, every
  page in the air flung out over the pack (`PageSwirl.blast`), the hounds
  thrown back. With Summon videos Off the calling and the arrival are still
  played, one after the other. About two seconds longer than it was.

Found by looking. The pages were blank white cards until their colour was
brought down to paper's (half as bright again, their writing burned out).
The column of light was a white wall across the middle of the picture until
it was narrowed and dimmed (`PAGE_BEAM`). A ring of rising motes as wide as
the runes put great soft discs across the lens, which stands a pace behind
him. The card turned its back to the camera at the end of its turn.

**Checked:** `white_sky_play_probe` plays the duel with each of the two
cards (every step made, the Blazehound broken on his first turn, the Last
Page called on turn 4): ok; `white_sky_test` checks the choice (two cards
offered, the one picked called, the hound broken) and the Last Page (called,
arrived, the pages flung out, Orlanthe standing at the blow) and passes
whole, `duel`, `duel serpent` (the other card, by a tap on it), `body`,
`page novideo` (Summon videos Off) and skipped during the calling and the
video (110.5, 113.5 s); the duel drawn to the Last Page's white at a Mac's
full settings twice (`page`, new: every still of the choice, the calling,
the arrival and the blow looked at); `mark_wake_test`, `haptics_test`,
`best_picture_test`, `summon_video_test`, `first_launch_test`,
`white_sky_world ... play`, `duel_sim -- 100`, `duel_monkey`: ok.
**Not checked:** anything on a real Mac or iPhone; anything moving (the
turn of the page, the spiral, the descent are judged from stills); how the
calling's last picture cuts to the first of Gary's video and his last to the
arrival's first (his video here is the small Theora copy, and in a stills
run it goes by between stills).

### "Come on then, Sprout." (15 November, later still)

Gary: "7 yes I mean" (what his "2 yes" had meant: suggestion 7 of the
morning's list, "Where 'Sprout' begins: 'Come on then, Sprout.' as he walks
out").

- **The line** (`WhiteSky.COME_ON`, Bram's): to the child on the walk out.
  It's the first time the name is heard; twenty years on the hero's first
  thought in the attic is "Bram still calls me Sprout." (First built at the
  walk's very start, as the white lifted; moved the same afternoon to after
  the small hand: the next section.)
- **It holds nothing** (`WhiteSky._say_passing`, `CineOverlay.say_over`,
  new). Every other line waits for a tap, or with a recording for its length,
  and a tap puts it out; a press on the screen is also how the walk is
  walked, so this one neither waits for a tap nor takes one: it's up for its
  recording's length, or with none its reading time (2.7 s), and goes by
  itself. He can be walked on under it, or stood there through it. "How to
  walk" isn't shown while it's up (the two lie in the same place). A Skip
  takes it down, and its voice (`CineOverlay.end_over`).
- **His voice.** No recording yet: it shows as words only. Its file is
  `assets/audio/vo/ashford/bram/f11e5498.ogg` (line 0005 of
  `docs/script/vo_lines.md`, written again by `tools/vo_sheet.py`, which
  also has the Weft Serpent's line now, 0009, `40c7b305`).

### The white card in the small hand, "Sprout" after it, and three lines in the duel (15 November, afternoon)

Gary, to the suggestions after the last build: "1 no 13 no 16 yes 17 yes
18 yes 19 no 20 no player will have his own call for summons 21 in game
created is fine 22 - yes but we want to clearly see the hand take the card -
23 we can see the side of the face it will be clear who he is anyway"; and,
shown the hand with one of the night's Sigils in it: "card in hand should be
the white card".

- **The small hand takes the white card** (`WhiteSky._small_hand`,
  `_tiny_step`, `_make_last_card`). What comes down to them on the walk out
  is the white card now: the blank card that comes down to the hero at
  midnight twenty years on (`InnRooms.blank_card`'s own look, on a card's
  shape with rounded corners; `LAST_CARD_SHINE` brighter than the game's
  0.6, which in this dawn was the grey of the snow behind it). It flutters
  down turning over, beyond the open hand, whose back is to the camera, and
  settles upright against its palm, so the hand is seen against the white of
  it; the fingers come together onto the card's near face (`"shut"` 0.4:
  their ends rest on it) and the thumb goes forward under its lower edge and
  round behind it. It stands up over the hand, a little brighter as it's
  taken (`_mote_heat`), is held there 2.8 s (`HAND_HOLD`), then taken down
  into his coat. The card's own light stands over its top, not at its middle
  (there it shone through the fingers till they were one bright blur).
  **Nothing of the hand goes into the card** (Gary, of the first picture of
  it: the "child's fingers are going through white card". It was held the
  other way round then, palm to the camera with the fingers curled over the
  card's edge: the fingers are single joints, so they went in at its face).
- **"Come on then, Sprout." after it** (22). 1.1 s after the take
  (`HAND_LINE_AFTER`), the card still held up in the fist. Bram's head comes
  round to it (`_hand_look`, `eyes_on(_hand_point())`).
- **The side of his face is seen there** (23). Until now nothing showed his
  face; his answer to the edge of his cheek showing in the walk out's last
  picture was that the side of his face may be seen. So his head turns to
  the child's hand the natural way, and from behind his left shoulder that's
  his profile. His face from the front still isn't shown anywhere (the
  duel's `_face_seen` check is as it was).
- **Three lines of his in the duel** (16, 17, 18; `WhiteSky.BEAT_LINES`).
  "Not yet. Not yet." as the first of his Totems breaks
  (`_bram_loses_one`); "I've got you. I've got you." down on his knee, bent
  over the child (`_to_knee`); "You'll not have him." coming up off it, to
  the hunter, before the Last Page is called. The first two are said over
  the film as it runs (`_beat_line`, `_say_passing` brisk: they hold nothing
  and take no tap), and the next move's hand of cards doesn't come up till
  they're said (`_ask_move`: it lies where the words are). The third is the
  first of two at the Last Page (`_move_line`): he's up off his knee first
  with his word for the hunter, and `RISE_WORD` (1.4 s) later his arm goes
  up with the card and the page is called, with "Write it in my name, then."
  over the calling (`_before_summon_clip`, `_rise_to_play(card_after)`; the
  calling's places are still taken from his head on his knee, as they were
  when it was looked at). With the three moves' lines the duel has six of
  his, in this order: Not yet. / One more hour. / Get back from him. / I've
  got you. / You'll not have him. / Write it in my name, then.
- **Not built, by his answer:** 1 (the price shown), 13 (a short Summon
  video in the memory), 19 (Morrowen's "He had one page left."). 20: the
  opening's calling and arrival stay the opening's alone ("player will have
  his own call for summons": the hero's own way of calling a Summon is still
  to be designed). 21: no films of the Weft Serpent's moves are wanted from
  him ("in game created is fine": the game's own filming is what's seen).
- **Recordings his opening wants now** (Bram, in
  `assets/audio/vo/ashford/bram/`): `c9b22f07` "Not yet. Not yet.",
  `fe9d582d` "One more hour. That's all I need.", `40c7b305` "Hold them off.
  Just a little longer.", `e12f55e3` "Get back from him.", `81601230` "I've
  got you. I've got you.", `a625aa10` "You'll not have him.", `e021abca`
  "Write it in my name, then.", `f11e5498` "Come on then, Sprout."

**Checked:** `white_sky_test` whole, `duel` and `duel serpent`: PASS
("his lines at the duel's beats: said ["first_loss", "knee", "rise"]; seen:
first_loss at 4.8 s, knee at 22.0 s, rise at 27.9 s; a prompt up under one
false"; "Come on then, Sprout." said once the hand has its card, up 3.0 s
through a press on the screen, no tap waited for or taken); `body`, `page
novideo`: PASS; skipped under each of the three new lines and under "Write
it in my name, then." (`duel skip_at=` 5.5, 22.8, 28.5, 30.5) and on the
walk out with the hand up and with the line up (`duel skip_out=` 8, 10):
PASS. The duel drawn to the Last Page's white at a Mac's full settings
(`page`): each new line's still looked at (none lies over a prompt; "You'll
not have him." is over his shoulder at the hunter with its cards raised; the
calling's four stills are as they were). The walk out drawn the same way
(`white_sky_look -- <dir> out`, eighteen stills, and `hand`, new: as far as
the hand going down): the card coming down, the open hand, the take, the
line and the going down looked at close to, and the rest as before.
`voice_lines_test`, `mark_wake_test`, `first_launch_test`, `haptics_test`,
`summon_video_test`, `best_picture_test`, `story_film_test`,
`white_sky_play_probe` (both cards), `white_sky_world ... play`,
`duel_sim -- 100`, `duel_monkey`: ok. **Not checked:** on a real Mac or
iPhone; anything moving (the card's flutter, the fingers closing, his head
coming round, his rise before the page are judged from stills, and the
thumb's way round the card's corner as it closes isn't seen in any); any of
the eight lines with a recording (there are none); the cuts into and out of
his Summon video.

### His word to the child, the end of the duel, the title's painting, the mark on his neck (15 November, evening)

Gary (15 November, evening): "When Bram talks to baby during duel we need to
make it clearer it's the baby he's talking to. When the summon happens can we
animate it anymore after the video and make the finish of the battle look more
dramatic and powerful that wipes out the rest of the cards and makes the hooded
figure disappear. When it shows the title after Bram show the background image
aswell. When we first see player lying in bed have camera draw back to show all
of him also the glowing mark is meant to be on his neck not chest." And, while
it was being built: "we need to make it so the baby doesnt catch the white card
let it be a normal card that lands in his hand then turns white" (asked, he
chose: it turns white straight away, in the small hand, for a moment).

- **His word to the child** (`WhiteSky._to_the_child`, `TO_CHILD_*`,
  `_hush_child`). 0.55 s after his knee lands the picture cuts in at his left
  side, 1.6 m off: the old man bowed over the bundle in his arm, the child's
  face in its hood under his, and he says it ("I've got you. I've got you.").
  The fight falls away for it (wind, music and snow down); the child, crying
  since his Totem fell (`_bram_loses_one` now leaves the crying going when he
  goes down), quietens under his words; its mark answers with a soft light
  (`TO_CHILD_GLOW`). The side of his face is seen, as Gary allowed for the walk
  out; from behind or above, his shoulders hid the child (seven places were
  tried and looked at). The storm comes back only if the hush before the Last
  Page hasn't come in meanwhile (in this duel it follows at once).
- **The end of the duel** (`WhiteSky._finale`, `_wipe_pack`, `_wipe_one`,
  `_put_out_eyes`, `_hunter_burns`, `_page_departs`; `Hunter.burn_cards`,
  `burn_away`, `_embers`; `WhiteSky.burn_shader()`; the card shader's
  `burn_k`). After the blow (`_last_page_lands`, which calls it): FIN_HOLD on
  Orlanthe; a cut to the wide over the Circle (`FIN_WIDE`) as a wall of its
  light rolls out from its feet (`FIN_WAVE_SPEED`), each of the hunter's
  Totems still standing breaking in the game's own way as it passes
  (`DuelField3D.crystal_death`, tinted; one the duel has already knocked out
  is left to the screen), the pack's eyes in the dark going out; a cut to the
  hunter close (`FIN_ON_HUNTER`): its fan of cards catches, chars from the
  edges in and crumbles to embers, it puts an arm up against the light and is
  driven back a step, and it burns away from the hem up (its own paint cut
  away by a ragged glowing line, ash and embers streaming off it on the wind,
  the hood last), a last flare where the hood was; then wide behind Bram
  (`FIN_END`): the Circle empty, Orlanthe goes back up its column of light and
  the white comes down out of it. About 7 s; the duel's loop waits for
  `finale_done` (at most `FINALE_MAX`). Nothing of the rules changes: Bram's
  side holds after the Last Page and the hunter never moves again.
- **The hunter is gone on the walk out.** It isn't put back on its rim: a
  scorch in the snow where it stood with a thread of ash off it (`_scorch`),
  and the shot from the rim (the same place, the same long lens) has a gust
  take the last of the ash (`_ash_off`). HUNTER_KEEP no longer applies (the
  check is on its being seen).
- **The title's painting** (`_title_card`, `_title_shade`). The title screen's
  own living painting of the Throne (`TitleScreen.Backdrop`) comes up behind
  the name with it, under a soft shade so the gold reads, drifting in towards
  the Throne (`TITLE_PUSH`); the mark stays where it's held, over the Throne's
  shaft of light. Without the painting, black as before.
- **The attic's first shot draws back to all of him** (`AshfordP1._wake_on_the_mark`,
  `_whole_shot`, `MARK_WAKE_*`, `WHOLE_*`). From his mark the camera goes
  straight back off his neck and then out and up over the room's side of the
  bed in one move (a curve, its eyes going from the mark to the middle of him,
  the picture turning upright), 3.4 s, to a shot of him head to foot
  (`WHOLE_FILL` of the picture's width, from `WHOLE_TILT` up, under the collar
  beams), held 0.9 s; then, as he stirs, it glides round to the bed's own shot
  (`Cine.move`), where he gets up as before. No more cut through the dark.
- **The blanket a little higher over his middle** (`InnRooms.BLANKET_BELLY`):
  the point of his waistcoat and his belt buckle came through it, seen now.
- **The mark is on his neck** (`SealMark.AT`, `ROT`, `AT_BY`, `SIZE`; `mark_on`,
  `where`, `close_shot`). On the right side of his neck, under the jaw, above
  the collar (his right: asleep he lies on his back, head to the west, and his
  right side is the one to the room; his left is to the wall). Each look's
  own place (`AT_BY`): Player B's a little higher, above his turned-up collar;
  C's further forward, clear of her braid; D's at the front of the throat,
  clear of his beard and scarf (`tests/mark_neck_look.gd`). The close shots of
  it (the midnight blaze, `Ashford`; the bed's edge the morning after,
  `AshfordNight`) look at it where it is (`close_shot`), not under the Neck
  bone; at Solhaven's gate the right hand draws the collar down from it
  (`Films._raise_mark`). Every word that said "collarbone" says "neck": the
  narration at the gate ("The mark on your neck glows white."), the Ledger,
  the Last Seal's description, Fen's painted mark, the films' shot list, the
  master script; the player's "But my chest was on fire." is "But the mark
  burned like fire." The recording sheet is written again (0280 and 0290 have
  new ids; neither was recorded).
- **The card in the small hand** (`_make_held_card`, `HELD_CARD`,
  `_mote_white`, `HAND_WHITE_*`; the card shader's `white_k`). What comes down
  is one of the night's own Sigils, the gold one (the Gilded Sentinel's
  painting), its painted face to the camera. Once the hand has it the white
  climbs it from the fingers to its top (a line of light along the turning),
  its glow and light going from gold to the white card's; it's white while he
  says "Come on then, Sprout." (`HAND_LINE_AFTER` 1.9 s, `HAND_HOLD` 3.9 s),
  and as the hand takes it down into his coat the white goes out of it. The
  white card itself still first comes at midnight.

**Checked:** `load_all`: 0 failed. `white_sky_test` whole, headless: PASS (the
shot of him and the child true, the child crying as it began true; 2 of the
pack wiped out, the cards burned, the hunter burned away, Orlanthe gone back
up, done; the walk out with the hunter gone; the mark and the title; new
checks: the card turned white and wasn't still white going into his coat; the
title had the painting behind it). Drawn (Forward+ through lavapipe):
`white_sky_test ... duel keys` (the whole duel, the finale, the walk out, the
mark and the title: PASS, 62 stills), `page keys` again after the first look
(the wide moved out, the cards' burn slowed and made visible, smaller embers),
`page keys knee_only` three times for his word to the child (and once with
seven camera places tried), `white_sky_look ... hand` (the gold card coming
down, taken, turning white, white under his line, gold again going down).
`mark_neck_look` (new) for all four looks, with and without the mark drawn
through what's over it. `mark_wake_test` drawn (compatibility: Forward+ was
killed for memory loading Ashford on this machine) and headless as looks b, c
and d: PASS, "the whole of him in the picture when it had drawn back: 1.00".
`white_sky_test ... body`: PASS (its findings are Bram's hands in the bundle
as he lifts and carries it, as before). `voice_lines_test`,
`first_launch_test`, `summon_video_test`, `best_picture_test`,
`story_film_test`, `haptics_test`, `white_sky_play_probe`, `duel_sim -- 100`,
`duel_monkey`: ok. `after_midnight_shot ... bed mark` (new `mark`: stills
while the mark is shown): the morning-after close shot has the mark on the
side of his neck under his jaw. **Not checked:** a real Mac or iPhone;
anything moving (judged from stills and timings); the midnight blaze's close
shot of the mark (its framing comes from the mark's own place now); the gate
at Solhaven (his right hand to his collar).

### His hand to his neck as he wakes (15 November, late)

Gary, "31 yes" ("When he wakes, his hand goes to his neck where the mark
was"). `AshfordP1._hand_to_neck`, `NECK_HAND_*`, `hand_to_neck`; called from
`_attic` when he's woken on the mark, before the camera goes round to the bed.
With the camera held on the whole of him (easing in a little towards his
head), his **left** hand comes up across his chest to the right side of his
neck, where the mark was glowing, rests there 1.2 s and goes back down; then
the rise as before. The right hand was tried first: lying on his back the
place is a hand's width from that shoulder, the arm couldn't fold that tight
and stood up off the bed instead. The elbow is put low on his chest towards
his feet (`elbow_to`) and given back after.

**Checked:** `load_all`: 0 failed. `mark_wake_test` drawn (compatibility):
PASS, stills 7b (the hand going up) and 7c (on his neck); drawn as looks c and
d too (her hand clear of the braid; his at the front of the throat, where his
mark is); headless as all four looks: PASS. (Its bones are read before the
arm's reach is put on them, so where the hand got to is judged from the
stills, not measured.)

### The child out of Bram's coat, no Skip, the small hand made real, his hand off the pillow (16 November)

Gary (16 November), four notes: "When Bram says I got you to the baby the
baby is halfway through his coat"; "Remove the able to skip the prologue";
"When baby hand reaches for card hand doesn't look very real also hand goes
through bram"; "When player puts hand to neck in bed his hand goes through
the bed".

- **The child in his arms, not in his coat** (`WhiteSky.TUCK_AT`,
  `TUCK_HAND`, `TUCK_PALM`, `TUCK_FINGERS`, `TUCK_ELBOW`, `hold_tucked`,
  `_hold_palm`, `_knee_hand`, `CRADLE`, `HOLD_PALM`, `HOLD_FINGERS`). It was
  held 10 cm ahead of the middle of him, where the front of his coat is 13
  cm ahead: the bundle is 24 cm through, so half of it was inside him.
  Measured (`tests/held_child_probe.gd`, new: Bram skinned as drawn, every
  reach in it, and the child's points tested against him): at "Hush, now.
  I've got you." a quarter of the bundle was inside him, 8 cm deep; tucked,
  a third, 16 cm; on his knee in the duel at "I've got you. I've got you.",
  37%, 16 cm. Now it's held out in front of his coat at chest height (his
  frame: 26 cm ahead, 1.33 m up; the place found by a scan of where it's
  clear of him and his hand still under it: his arms reach 50 cm from
  shoulders 11 cm behind his middle, so there's no further out for it to
  go), pressed to the coat: 0.7, 0.5 and 1.9 cm (wool against wool). His
  hands hold it: rising from the pick-up his fingers come level under its
  ends (they stayed turned down as they'd gone under it on the snow, and
  at his chest the bundle sat over them); tucked, his left palm is up under
  it, its fingers along it, and kept so in the bundle's own frame
  (`_hold_palm`) so it stays under it when he bends over it on his knee,
  where it drops 5 cm (`KNEE_HAND_DROP`: bent over it, his forearm came up
  into the blanket 5 cm). His arm is in the wool 2 to 3 cm at most. The
  duel's shot of him and the child looks further down (`TO_CHILD_LOOK`
  0.62 to 0.74): held out in front of him the child sat behind his words.
  `white_sky_test`'s duel-alone `_carry` uses the game's own hold.
- **No Skip in the prologue** (`WhiteSky`: the button is gone; `skip()`
  is the tests' alone). Since 12 November a Skip came up once the memory
  had been seen. Gary's own shots of Bram's three moves, when he makes
  them, are never skipped either (`StoryFilm.never_skipped`:
  `white_sky_move_*`). The opening movie before the title screen, and the
  Prologue's other films once seen, still can be. The script says so
  (`docs/script/v7_prologue.md`).
- **The small hand made real** (`assets/models/whitesky/small_hand.glb`,
  made by `tools/make_small_hand.py`, new; `WhiteSky._make_tiny_hand`,
  `TINY_SKIN`, `TINY_WOOL`, `_pose_tiny`, `_digit_line`, `_tiny_grip`,
  `TINY_*`). It was round shapes put together in the game: a ball for a
  palm and one stiff capsule for each finger. Now it's one smooth skin over a
  skeleton of its own: a plump palm with a baby's pads, the fat crease
  round the wrist, dimples for knuckles, short soft fingers that bend at all
  three joints and a thumb at its three, little nails, pinker tips and
  knuckles and darker creases (in its vertex colour), coming out of a
  sleeve of the blanket's cream wool with a rolled cuff, knitted and ribbed
  by its shader. About 37,000 triangles; seen for a few seconds, close.
  Open, reaching, the fingers spread a little and bent back; shut on the
  card, how far each finger curls is worked out from where the card is held
  (`_tiny_grip`: each finger's pad comes to rest on the card's near face,
  the little finger, too short to reach it, curls in; the thumb goes under
  its lower edge and round behind it). The card is held 1 cm further from
  the palm (`LAST_CARD_HELD`) so the fingers visibly curl round onto it.
  The skin's light wraps round it and comes through it from behind
  (`diffuse_lambert_wrap`, `BACKLIGHT`), not the engine's subsurface
  scattering: written in a shader of ours, `SSS_STRENGTH` stopped the
  picture dead on the test machine's Vulkan the first frame the hand was
  drawn (the engine's own material with it didn't, which is why it wasn't
  seen before).
- **And it doesn't go through Bram** (`TINY_AT`, `TINY_TURN`, `TINY_DOWN`,
  `_tiny_xf`, `HAND_CAM`, `HAND_LENS`). It was 5 cm ahead of his shoulder
  joint, leaning in over it, and its sleeve ran down through his shoulder
  and his collar. Now it comes up out of the blanket in his arm, out in
  front of his left shoulder, rising along its own forearm (so it comes up
  out of the bundle, not up through him), and the camera for it is closer
  and higher over his shoulder, looking down past it (it was set for the
  hand by his shoulder, 1.1 m back, and saw this one small and half behind
  his head). Measured through the whole of it, open, taking the card,
  white, going down: none of it inside him, none of it inside the card,
  the fingers' pads half a millimetre off its face.
- **His hand off the pillow** (`AshfordP1._hand_to_neck`,
  `NECK_HAND_UP_BY`). Its palm went to the side of his neck at the mark,
  its fingers hanging down the side of it into the pillow and the mattress
  under his head. It rests 4 cm higher up the side of his neck now
  (along the skin, as much as the mark faces sideways: Player D's, at the
  front of his throat, isn't lifted), the fingertips on the side of his
  head, clear of the pillow; seen as all four looks. (Turning the hand
  to lie up along his neck instead twisted his wrist round; the gesture
  as it was looks natural.) And the blanket is lifted over his arm
  wherever it's under it (`BlanketTent`, new; `BlanketThrow.start` takes
  the cloth from where it lies, `reset` puts it away), so the forearm
  slides out under its hem rather than lying through it, until the blanket
  is thrown back as he gets up. Measured: the arm's bones were never above
  the blanket where it covers him (the forearm 5 to 6 cm under it); the
  cloth comes up at most 5 cm.

Found by looking, not by the tests. **The hand stopped the picture**: the
first drawn run of the walk out stood still, every thread waiting; drawn
alone, the hand did the same, and the shader's `SSS_STRENGTH` was it. **The
hand was small and behind his head** in the game's own view, and the sleeve
glowed white: its wool was the blanket's colour at full brightness, lit from
behind, and the skin's light from behind was twice what reads as skin.
**The fingers lay flat on the card**: 1.9 cm from the palm, the fingers only
tipped forward to reach it.

**Later on 16 November, Gary's yes to two of the suggestions** ("1 yes 2 yes
3 no 4 no"):

- **None of the Prologue's films can be skipped** either, seen or not
  (`StoryFilm.PROLOGUE`, `never_skipped`): midnight, the white light, the
  Herald, the Reckoning, Tam's hand, no roof, the White Sky duel, Bram's
  moves and the ridge, which is every film there is. Hold to skip stays for
  any film of a later chapter (`story_film_test` tries it on midnight with
  `StoryFilm.allow_skip`, and checks every one of the Prologue's has none).
  The opening movie before the title screen can still be skipped.
- **The small hand's fingers open and close as it reaches** (`_pose_tiny`'s
  grasping, `TINY_GRASP*`, `grasping`): closing on the air and opening again,
  each finger a little behind the one before, the thumb with the first,
  until the card's nearly there. To give it the time, the hand starts up
  sooner (`HAND_UP_AT` 0.6 s, was 1.2) and the card takes longer to come
  down (`HAND_CARD_FALL` 3.8 s, was 2.5): about 1.8 s of grasping, two
  closings. `held_child_probe ... hand` checks it and that no finger touches
  the card while it does; stills of it looked at.

**And three more yeses** ("123 yrs"), the same evening:

- **A soft coo from the child** as its fingers first close on the air
  (Sfx `baby_coo`, `HAND_COO_AT`, `HAND_COO_DB`, `coo_played`): silent until
  Gary's own is saved as `assets/sfx/baby_coo.ogg` (or .wav/.mp3; `_2`,
  `_3` takes are picked at random). Not a stand-in beep: there it would be
  wrong.
- **The grasping slows as the card comes close**, as if the child is
  watching it come (`TINY_GRASP_SLOW`, `TINY_GRASP_SLOWING`; the fingers on
  a clock of their own, `_grasp_ph`, so slowing doesn't jump them): from
  1.3 closings a second to about half that.
- **Bram draws the blanket over** the place the small hand went in, as it
  goes down with the card (`_tuck_over`, `TUCK_OVER_*`, `tucking`,
  `_tuck_look`): his right hand comes over to the top of the bundle, palm
  down, elbow up and out to his right (so the forearm comes down onto the
  bundle, not across through the top of it), in from up and out past the
  bundle's end and back out the same way (`TUCK_OVER_WIDE`: straight from
  his side, at some points of his walk's arm swing, his hand went through
  the bundle's end, 6 cm; the probe caught it one run in four), draws it 6
  cm towards his left and goes back; his sleeve rests on the blanket's top
  (2 cm into the wool); his eyes stay on it, and the camera looks down to it and
  stays over his shoulder till it's done (the hand's camera used to go back
  behind him as the hand went down). `held_child_probe ... hand` measures
  the bundle against his hand every frame of it.

**Checked:** `load_all`: 0 failed. `held_child_probe` (new) `carry`,
`knee`, `hand`: PASS, drawn (Forward+ through lavapipe) and headless, every
still looked at (the pick-up's hold from over his shoulder, from his side
and from in front; tucked; on his knee; the hand open, taking the card, the
card white, going down, from the game's camera and from his side and in
front). `white_sky_test` whole, `duel` and `body`: PASS (headless);
`white_sky_test ... page keys knee_only` drawn: his word to the child, the
child in front of him in his arms, his words under it. `mark_wake_test`
(new: `arm` dumps where his arm is against the mattress and the blanket,
`views` close stills of his neck, `notent` the blanket as it was; it checks
the blanket was lifted) drawn as looks a, c and d and headless as a and b:
PASS. `first_launch_test` (and `again`), `story_film_test`,
`white_sky_play_probe`: ok. **Not checked:** a real Mac or iPhone; anything
moving (the hand's rise, its fingers closing, the blanket lifting are judged
from stills); the hand's skin on a phone's picture (compatibility drew it in
the stills of the hand alone only).

### Gary's 18 November play-through notes (the snow, the title, the attic, the inn, the green, the evening, the frame rate)

Thirteen notes from playing; `docs/handover/2026-11-18-notes.md` has each as he
wrote it, what was measured before and after, and what's his to change.

- **The ice is solid** (`WhiteSky._ice`, `_ice_solid`, `_off_ice`,
  `_ice_pass`, `ICE_BODY`, `ICE_HEAD`; `_crystal_mesh` tells its parts).
  Only the middle crystal of each spire stopped him, as a ring round its
  foot: the crystals leaning out of a spire's foot (up to three metres out
  from a tall one), the knee-high shards about it and the crater's own had
  nothing to them. Now every crystal of every cluster is solid where it
  stands, as it leans: its own line on the plan from under the snow to as
  high as he is (higher, he walks under it), as thick as it is plus half
  his width. Where two stand together he's stopped, as at a wall (put out
  of one into the other, he was squeezed on through a little a frame).
  `tests/ice_walk_probe.tscn` (new) walks him at it, 416 walks: 279 m of
  5.4 km were through ice as it was (`-- old`), none now. He walks on by
  himself round it too (`_auto_step`).
- **The hooded figure stays** (`_rim_flash`, `_hunter_cold_light`,
  `RIM_STAYS`, `_the_hunter`). The lightning showed it on the rim, it went
  with the flash, the rim stood empty 0.9 s, and it formed again in a gust:
  there, gone, there. Now what the lightning showed is still stood there
  when the flash dies, a cold light just finding it; the gust and the close
  shot are of the thing already seen. (The glimpse of it off to the side on
  the walk in, his own ask of 8 November, is as it was.)
- **Bram takes the card** (`_take_card`, `_take_step`, `_on_take`,
  `_take_done`, `TAKE_*`, `TINY_GIVE`; `_tiny_step` split into
  `_card_in_small_hand` and `_card_light`). The small hand took the card
  back down into the blanket while his right hand came over to draw the
  blanket up: his hand was seen going for the card, and the card was gone
  from under it. Now the small hand brings it in towards him, his right
  hand comes round the bundle's end and across to it, takes it by its near
  edge (his palm's middle 9.5 cm from the card's, level with it, at its
  face: `take_palm_at`), the small fingers open, and the card goes where
  his hand goes (read as his hand is drawn, in the skeleton's pass), turned
  flat under his palm as he brings it down onto the bundle, slid in under
  the blanket's edge and the blanket drawn over. `held_child_probe ... hand`
  checks all of it (the card never more than 9.7 cm from his palm; the
  bundle at most 0.9 cm into his arm).
- **The walk out's first things are made under the white** (`_warm_out`,
  `warm_out`, `warmed_out`, `WARM_OUT_FRAMES`), and the white clears sooner
  (`OUT_WHITE` 1.9 s for 2.4, held 0.3 s for 0.5). The small hand's model,
  its two shaders, its card's light and the mark's halo were made the
  moment they were first shown, a few steps over the lip; the title's
  painting was read as the title came up (asked for in the background
  now). Not reproduced here: headless, no frame of the walk out takes over
  20 ms either way (`white_sky_test` prints them; `nowarmout` for the
  before), and what a Mac spends compiling shaders can't be seen without
  one.
- **The title comes in a part at a time** (`WhiteSky.TitleCard`, `TITLE_IN`
  3.3 s for 1.4, `TITLE_PAINT`): the painting up out of the black, a rule
  of gold drawn out from the middle with a diamond at its heart, "THE
  COVENANT WAR" coming together out of wide-set letters over a soft warm
  light, lit gold along the letters' tops and deeper at their feet (its own
  shader), one sweep of bright gold across it, then "THRONE OF AGES" under
  the rule. (Read from his note, "Switch the start of game covenant war can
  we make that look better", as the title that comes up after the memory:
  it stands in his list between the walk out and the attic.)
- **The blanket takes his arm at its real thickness** (`BlanketTent.radii_of`,
  `RADII_MOST`, `RADII_SHARE`). The cloth was lifted over a bare arm's
  guessed thickness (5, 4.2, 3.6 cm from the bone); Player A's arm is in a
  loose shirt rolled above the elbow: 9.0, 7.5 and 8.5 cm, measured off his
  own skin (each point a part's bone moves most, from that bone's line; the
  thickness that takes in 95% of them). So his sleeve and his fingers came
  up through the cloth all the way to the hem. Measured once a model.
- **The mark is out when it's out, and lies on his skin** (`SealMark`:
  `emission_operator`, `_lay_on_skin`, `SKIN_ASH`, `on_skin`). Two things in
  the mirror. Its material's own light was its colour *added* to its
  picture's, and its picture is white: with its light set to black it still
  shone white, always. Multiplied now: black is out. And it was a flat disc
  carried on the Neck bone: on Player A the back half stood up to a
  centimetre off his neck and the front half was 2 to 6 mm inside it. Now
  it's 32 triangles of his own skin under the disc, copied with the bones
  that move them, the mark laid on them as it falls from in front: it lies
  on him, bends with him and is lit as he is, an old ash-grey mark in the
  skin until it wakes. The disc is kept as where the mark is (the cameras,
  his hand), not drawn. `mark_neck_look` (`flat` for the before),
  `mirror_shot` (now shows the mark).
- **His mouth moves as he eats** (`Figure3D.jaw`, `jaw_now`, `_set_jaw`;
  `assets/shaders/character_nm.gdshader`: `jaw_open`, `jaw_frame`,
  `jaw_way`, `jaw_drop`; `AshfordP1._eat`, `JAW_*`, `mouthfuls`,
  `jaw_most`). The models have no jaw bone and no face shapes, so the skin
  below the lips' line is moved in the hero's own shader: down the face
  and a little back, fading out along the jaw, at the cheeks and under the
  chin. It opens for each spoonful, closes on the spoon, and chews while
  the spoon goes down for the next (about 2.3 times a second), a few more
  after the last and a swallow. Only a model wearing that shader has a jaw
  (Player A, who is the hero in every scene; the others' arms still eat,
  mouths shut). `eat_probe ... face` for stills of it.
- **They kneel to Tilly's card and touch it** (`AshfordDay.moth_for_tilly`,
  `MOTH_*`). They went down where they stood, up to 1.5 m from her, in the
  "lift" clip held part-way (a stoop, the shoulders still 1.3 m up) and put
  a hand out: the palm stopped 82 cm from the card, and the card lit all
  the same. Now they step up to it (35 cm from it, a little to their own
  left so the planted foot goes down beside her), go down on one knee
  (`Figure3D.kneel`), put the hand out to its near edge and the card wakes
  as the fingers get there: 5.3 cm from the card's middle, on its edge.
  `tests/moth_touch_probe.tscn` (new; `old` for the before).
- **The button's passed over their laps** (`AshfordDay.corin_button`,
  `BUTTON_OVER_LAP`): sat on the wall his hand was held out 0.95 of his
  height above where he sits, at his chest; now 19 cm over his hip joint.
- **No voices on the festival night** (`tools/make_ambience.py`
  `bed_festival`, `assets/sfx/amb_festival.ogg` made again): crickets, the
  leaves, a breeze. It was sixteen made-up voices and mugs.
- **Corin isn't spoken of until Bram speaks of him** (`AshfordDay.lane_pointed`):
  the evening's Objective, its arrow and the light at the lane's gate were
  all Corin's from the moment the sun went down. Until Bram's said it
  (`bram_sent_corin`) they're Bram's, by the Great Lantern. The lane's open
  either way (`lane_wanted`).
- **The frame rate** (`Gfx.Guard.judge`, `FAR_LOW`, `FAR_AFTER`, `STEP_KEY`,
  `_keep`, `BEST_LOW`, `Gfx.Told`; the meter says "Best picture on" or
  "smoothing off"). Not found, and can't be here (no graphics card): what
  was done is to the guard. It came down one step every 4.5 s and began
  from the full size every time the game was opened, so a Mac that needs
  the smallest size spent the first half minute of every session at the
  rate it started with: well under (26) for two windows running it now
  comes down two steps at once (17 fps is at the smallest size in 9 s, not
  22), and the step it came to is kept with the Options for next time.
  Under "Best picture" the guard stands down by design: under 24 for six
  seconds a line now says so, once, with where to turn it off.
  `tests/guard_test.tscn` (new) plays the judging; `tests/frame_cost_probe.tscn`
  (new) times what a frame costs the processor with nothing drawn: 1.0 ms
  on the evening green, 0.2 ms in the snow. So the frame rate is the
  picture's cost (bounce light, SSIL, SSAO, fog, 2x MSAA, 41 lights on the
  evening green), not the game's scripts.

### Gary's files of 18 November: Bram's voice, the snow's sounds, the bank and the thorns, seven Tripo originals

Gary (18 November, with three folders, six paintings and nine models):
"here are some of the things you need also - 81601230 - says I got you 3
times need to cut out the last one / a625aa10 - repeats twice remove the
second one".

- **Bram's eight lines** (`assets/audio/vo/ashford/bram/<id>.ogg`; his
  recordings kept as they came in `assets/audio/source/vo/`): "Come on then,
  Sprout." `f11e5498`, "One more hour. That's all I need." `fe9d582d`, "Hold
  them off. Just a little longer." `40c7b305`, "Get back from him."
  `e12f55e3`, "Not yet. Not yet." `c9b22f07`, "I've got you. I've got you."
  `81601230`, "You'll not have him." `a625aa10`, "Write it in my name, then."
  `e021abca`. His two cuts first: `81601230` said "I've got you" three times
  (0.24 to 1.18 s, 1.90 to 2.70 s, 3.44 to 4.24 s) and is cut in the quiet at
  3.10 s; `a625aa10` said its line twice (to 1.70 s, and from 2.34 s) and is
  cut at 2.05 s. Then `tools/vo_master.py --lines` as ever. `tools/vo_sheet.py`
  run again: 26 of the 568 lines recorded.
- **His fifteen sounds**, readied by `tools/sfx_master.py` (new: the nothing
  cut off each end, his stereo kept, each set as loud as the game's own
  effects, its loudest fifth of a second at 0.16 and no peak over 0.7, the
  way `tools/make_cries.py` judges a voice; his recordings ran from -6 LUFS
  and clipping to -33) into `assets/sfx/<name>.ogg`, his own kept in
  `assets/audio/source/sfx/`. The game was already asking for most by name
  (`Sfx`: the made-up stand-ins step aside for a file):

  | Sound | Where it's heard | Note |
  | --- | --- | --- |
  | `baby_coo`, `_2`, `_3` | the small hand reaching for its card | one of the three at random |
  | `child_tune` | Bram picks the child up; the small hand closes on its card; the hero wakes | 6.7 s; the music dips under it for `TUNE_SECS` 6.6 |
  | `mark_wake` | the mark answering the hunter's hand; the mark on the walk out | |
  | `circle_draw` | the Circle drawing itself in the snow | |
  | `ice_ring`, `_2`, `_3` | a shard singing in each gust and in the hush before the Last Page | very high (6 to 12 kHz): set a little under the rest (0.10); `_3` came 20 dB quieter than the others with its two sides against each other (a phone's one speaker would cancel it): its sides brought together |
  | `ice_crack`, `_2` | each bolt of lightning | held to its peak |
  | `ice_shatter` | a Totem breaking in the light; the hunter's hood | |
  | `hunter_burn` | the hunter burning away (`WhiteSky._hunter_burns`) | new by name: for the stand-ins `cast_fire` and `storm_wind` (`HUNTER_BURN_DB`) |
  | `light_wave` | Orlanthe's light rolling out (`WhiteSky._finale`) | new by name: for the stand-in boom, `summon_boom`; nearly all of it is under 100 Hz, which a phone's speaker hardly gives, so the rush (`cast_wind`) stays over it (`LIGHT_WAVE_DB`) |

- **His end music**, `white_sky_end` (`assets/audio/music/`, 7.3 s, as loud
  as he made it; `tools/sfx_master.py --music`). It starts at the Last Page's
  blow (`WhiteSky._finale`: `Music.stinger("white_sky_end", false)`) and the
  climax looping under the duel goes out under its first swell
  (`END_MUSIC_IN` 0.6 s): it swells as the light takes the pack and the
  hunter and has died away before the white (the end of the duel is 8.5 s).
  Without the file the climax runs to the white and stops dead, as before.
  `Music.end_stinger` (new) ends it when a test skips the memory.
- **Six card paintings** at the size he painted them
  (`assets/art/cards/`): Cut Thread, Hourglass With No Sand, Knotted Cord
  (Kaethis's last three), Heart Lure, Dread Howl and the Infernal Warg. And
  **the Warg's cut-out** (`assets/art/creatures/infernal_warg.webp`), cut
  from the three-quarter view of his four (the other three are for making
  its model: front, side and back). Its model isn't made yet: the bigger
  Blazehound still stands in on the 3D field.
- **The tunnel mouth and the thorn bush** (`assets/models/ashford/
  tunnel_mouth.glb`, `thorn_bush.glb`: the look back's hooks of 12 November).
  Each came as two million triangles with its paint in thousands of small
  islands, so a decimation that keeps the paint's seams tore it open:
  `tools/rebake_glb.py` (new) makes a low mesh by shape alone (60,000
  triangles for the bank, 40,000 for the bush; low `--quality` and no
  `--optimal`, or the ferns melt), unwraps it afresh, and bakes Tripo3D's
  colour, roughness-metal and normal pictures across from the nearest point
  of his own surface (the low mesh lit with the two million's shape; 4K
  colour, 2K maps). The bush came with a second, small bush hanging in the
  air beside it: dropped (`--keep-main`). `tests/prop_peek.tscn` (new)
  photographs a prop from four sides, his file or the game's.
  On the hill (`AshfordNight._hillside`):
  - **The bank is seated in the slope** (`_seat_bank`). The hill falls a
    metre in three there, and not straight at the village: level and facing
    the village, as the drawn box was, its downhill corner hung a hand over
    the grass and the scrap of path at its foot lay in the air. It's turned
    to face down the fall of the ground (12 degrees) and its foot put on the
    grass under the end of its path: the hill rises round its sides and
    over its back.
  - **Six bushes in places of their own** (`THORNS`): behind the bank and to
    its left, one leaning over its back, a small one against its right side.
    The drawn bushes' places put three through the dry-stone wall and the
    biggest (two and a half metres high as a real bush) round the first
    shot's lens. Each stands on the ground where it is.
  - **The first shot restaged** (`first_shot`). As first staged it looked
    down the hill from behind the mouth: inside the drawn box, as it turned
    out, which is where the real bank's shoulder and ferns are (the bank a
    dark shape over a third of the picture). Now from over the mouth itself,
    the bank behind the camera: him from the thighs up as he comes out and
    turns, Ashford's lights behind him; Bram just out of it.
  - **Solid** to the look back's own walk (`hill` meta `solid`, the room's
    `blocks`): the player can't walk into the bank or a bush.
  With either model missing, the drawn one and the old shot, as before.
- **The seven Tripo3D originals** (`tools/add_maker_maps.py`, as the
  morning's three): the Scrivener, the Loomwarden, the Unspent Hour, the
  Weft Serpent, the Glyph Warden, the Shellguard and Orlanthe have their
  maker's normal and roughness-metal maps back (each checked to be the same
  mesh as the game's). **The Unspent Hour keeps 15% of its metal**
  (`--metal 0.15`, new): Tripo3D painted its pale glass as polished metal,
  and under an arena's night sky it stood as black chrome, nothing like its
  painting; at 0.15 it's glass, pale, with its maker's shine.
- **Found on the way: Bram's coat and the snow.** The whole memory's test
  failed ("no snow gathered on him"): since the morning's surface detail for
  people, `ShardSet.weather` didn't know the people's shader and gave up.
  The same evening's other build ("Gary's eight yeses", below) mended it
  the same way; its version is the one kept.

Tests: `tests/white_sky_sounds_test.tscn` (new: every line and sound found,
loads, the right length; `list` prints each beside its stand-in's
loudness); `white_sky_test` listens for his `light_wave` and `hunter_burn`
and that the end music began; `tests/hillside_shot.tscn` (new: the hillside
at night from the film's three cameras and by day from close, and measured:
nothing of a model in either of the first two pictures within 1.6 m, the
bank's foot nowhere over the grass, every bush on the ground, the walk kept
out of all seven).

### His five yeses, and the tunnel dug into the hill (18 November, evening)

Gary, to the suggestions after his files went in: "1 yes 2 yes 3 yes 4 yes
5 yes"; then, seeing the hillside: "that tunnel needs to blend into the
scenery, it looks wrong just being a random tunnel sitting with nothing
around it".

1. **`light_wave` heard on a phone.** His boom is nearly all under 100 Hz.
   `tools/sfx_lift.py` (new) keeps it and adds its own overtones (the low
   end through a soft saturator, kept from 150 Hz up) and a rush of air that
   rises and falls with it, left to right; above 200 Hz it went from -26 dB
   of the whole to -11. `cast_wind` no longer plays over it.
2. **The tunnel dark inside** (`AshfordNight._dress_hillside`, `DOOR_MID`,
   `DOOR_SIZE`) and **a cold mist breathing out of it at night**
   (`MOUTH_MIST`, `mouth_mist.gdshader`, softened against the ground).
3. **The bushes and the bank's ferns move in the wind** (`sway.gdshader`;
   `tools/add_sway.py` paints how far each part moves into UV2: the bush from
   a still trunk to its outer twigs, the bank's ferns and bracken only, not
   its earth, roots or timbers).
4. **A moonlit edge** on the bank and bushes at night (`RIM_NIGHT`,
   `hill_light(hill, day)`).
5. **The grey coats** stop at each end, stand (`PACE_STAND`) and turn over
   most of a second (`_turn_to`, `PACE_TURN`).

**The tunnel dug into the hill** (`_dig_in`, `mound`, `hill_ground`). The
ground out there is in 2.5 m squares, too coarse to shape, so a finer skin
(0.2 m, the terrain's own material) is laid over it: a rise round the bank's
back and sides (`MOUND_H` 1.15 m, nothing before its face), grass over it as
on the rest of the hill, stones at the bank's foot and in the rise, and the
bank's moss toned to the hill's green (`BANK_TINT`, `BANK_DESAT`). The
bushes and the look back's walk stand on it. `hillside_shot` measures it.

### The children's things in the doorway, and boot prints (18 November, late)

Gary: "1 yes 2 yes 3 no" (3, frost on the bracken and moss at night: not
wanted, don't offer again).

1. **Things the children left just inside the doorway** (`_left_behind`,
   `TOY_AT`, `CANDLE_AT`): a little carved wooden horse with a faded red
   saddle, the size of a hand, and a burnt-down candle stub with wax run
   over its foot. Corin's "Found your rabbit-hole when we were ten" now has
   something to point at. They're seen when the doorway's glow comes up.
2. **Boot prints in the path's earth** leading out of the tunnel and down
   the slope (`_footprints`, `PRINTS`, `PRINTS_LONG`,
   `assets/shaders/village/footprint.gdshader`): two trails, the hero's and
   Bram's (a larger print, a longer stride), left and right by turns,
   fainter as they go.

Found on the way, and mended: **the rise behind the bank ran into the
tunnel** and filled its doorway (`mound`'s `DOOR_CUT` now keeps it out), and
**the hill itself climbs through the back of the doorway** (a metre in three;
the bank is seated by its front), so the doorway's floor seen from outside
is the hill's ground: the toy and the candle stand on whichever is higher
(`_on_floor`). Before that both were buried, and the glow lit nothing. The
path was also darkened and fades in at the tunnel's foot rather than
starting in a straight line.

`hillside_shot` measures the doorway clear of the rise and counts the prints
(and that they lie on the path); `daymouth` takes the doorway by day with
and without the path, and close and low with the glow up.

### A path, bracken, a glow in the doorway, moss on the wall (18 November, night)

Gary: "you have permission to push to github - 1 yes 2 yes 3 yes 4 yes", to
the four suggestions after the tunnel was dug in (`AshfordNight`):

1. **A worn path from the tunnel down the slope** (`WORN_PATH`,
   `_path_and_bracken`, `assets/shaders/village/worn_path.gdshader`): a strip
   draped over the hill, bare earth down its middle, its edges breaking into
   the grass, tufts left in it, gone after eight metres. It lies `PATH_LIFT`
   over the higher of the ground as drawn and as the land runs (they part
   by a few cm between the terrain's 2.5 m points; at 3 cm its first metres
   went under).
2. **Dead bracken at the bank's foot** (`BRACKEN`, `_bracken_clump`,
   `frond.gdshader`): five clumps of curled fronds, built here (a stalk that
   rises, arches and curls under, leaflets hanging from it), in browns, each
   stirring in the wind from its root.
3. **A cold glow in the doorway as Corin comes up the hill** (`_door_light`,
   `door_glow`, `DOOR_GLOW_*`, `DOOR_DEEP`): a light a hand inside it, off
   until then, and the dark inside paling to a cold light deep in, over
   2.5 s. (A glow sprite was tried first: it showed as a white panel inside
   the doorway by day.)
4. **Moss and grass along the top of the dry-stone wall** beside the tunnel
   (`_wall_moss`, `WALL_MOSS_REACH` 10 m each way): dark moss cushions and
   short grass along each length's top, from `AshfordVillage.wall_sections`.

Found on the way: the rise's skin (`_dig_in`) and the path were wound the
wrong way for Godot (its front faces run clockwise seen from above, as
`build_terrain`'s do), so the rise was seen only through its grass and
stones. Mended: it now shows as the hill rising behind the bank.

`hillside_shot` checks the path's laid, at most 12 cm over the ground, the
five clumps, the moss, and the glow off until it's brought up (its third
still, Corin's shot, is taken with it up).

### Seven more yeses: the bread, the small glitches, voices, a jaw, his fingers, the blanket, Tilly (18 November, night)

Gary's answer to the evening's eight suggestions: "1 yes 2 yes 3 yes 4 yes 5
yes 6 yes 7 no 8 yes" (7, frost left on Bram's sleeve, is his no).
`docs/handover/2026-11-18-night.md` has what was measured.

- **1. Tam's bread in the palm** (`Figure3D.in_palm`, `palm_local`;
  `AshfordDay.tam_bread`, `tam_bread_away`, `BREAD_*`; the conversation's
  `{"scene": "tam_bread_away"}`). It was put on the hand bone, whose place
  is the wrist: round his wrist like a bracelet. Now it lies on his palm,
  on its side, a hand-sized piece, and he holds it in front of him on his
  open hand while Tam talks (in a hand hanging at his side, turned in to his
  leg, it went into the leg), fingers cupped round it; when Tam's done it
  goes into the pocket at his hip. Tam holds it on his palm too.
  `tests/bread_probe.tscn` (new).
- **2. The small glitches.** *The cart* (`Ashford.HEAVE_FLAT`): his palms
  flat on the tail board's face as he heaves; curled round a slat, his
  fingertips came through between the slats inside the cart. *The crate*
  (`AshfordP1.CRATE_HAND_OFF`): the hands' marks 4 cm off its sides, not 2
  (his fingers 1.9 cm into it as he walked). *Bram struck with the child*
  (`WhiteSky._shield_flinch`, `FLINCH_*`; `Figure3D._reach_target`): the
  hit clip swung his free arm through the bundle, 10 cm; now as he's hit
  his free hand comes over the child and holds it to him through the
  flinch. Not changed: his hands sink 3 cm into the soft bundle for under a
  second as he lifts it off the snow (pushing them further under made the
  pick-up worse: the test's pick-up failed). *The body check* now puts
  what's near a figure where it is before reading that figure (a frame
  late, a carried thing read as through the arms carrying it).
- **3. Mouths with the voices** (`tools/vo_envelopes.py`, new;
  `assets/audio/vo/envelopes.json`; `VoiceLines.now`, `envelope`,
  `level_of`, `stub_env`; `Figure3D.talk_mouth(on, secs, voice)`,
  `TALK_OPEN_VOICE`; `Cine.say`, `World._on_spoken`, `WhiteSky._mouth`).
  How loud each recording is, sixty times a second, in the speech band,
  each syllable stood out from the voice round it; while a recorded line
  plays the speaker's jaw follows it (wider on the louder words, shut
  between them, shut at its end). `tools/vo_master.py` writes it when it
  puts recordings in place. Bram in the snow talks now too: his coat's
  wind-and-snow shader moves his jaw (the jaw is shared:
  `assets/shaders/jaw.gdshaderinc`), and his lips are measured on his coat
  model (`MOUTHS["bram_coat"]`).
- **4. A proper mouth** (`jaw.gdshaderinc`: `mouth_shade`, `mouth_h`,
  `jaw_h`). The models have no inside to their mouths, so it's drawn: the
  skin the jaw draws out between the lips goes to the dark of a mouth,
  widest in the middle and shut at the corners, with the edge of the upper
  teeth under the upper lip when it's wide. All twenty-two speaking faces,
  not one model. The hero's lips were a centimetre too high and Tilly's
  real model (`child_c`) too low; both moved, and `child_b`'s. A model
  remade with a jaw and teeth is still the way to a real one.
- **5. The hero's fingers** (`Figure3D.HANDS`, `close_hand`, `hand_closed`,
  `HAND_MOST`, `_set_hands`; `jaw.gdshaderinc`'s `hand_curl`). His model's
  finger bones are in a heap at his knuckles (the rig is wrong there), so
  bending them can't work. Instead each hand's knuckle line was measured
  off his skin and the shader curls everything beyond it towards the palm,
  more the further out: his hand closes. On the button under Corin's hand
  (`BUTTON_FIST`), cupped round the bread (`BREAD_CUP`). The fingers bend
  as one (no joints of their own): past 0.8 their tips fold into the palm.
  `tests/hand_close_shot.tscn` (new).
- **6. The blanket's wool, fringe and breathing** (`tools/make_wool_texture.py`,
  new: `assets/art/blanket/wool_weave.png`, a tile of 2/2 twill; 
  `blanket.gdshader`'s `weave`, `breath_m`, `breath_secs`;
  `BlanketDrape._fringe`, `FRINGE_*`, `BREATH_*`, `breath_of`). The wool is
  woven (threads that catch the light, each a shade of its own); its two
  ends are fringed (tassels that hang over the mattress's end at the foot
  and lie on the turned-back hem); the cloth over his chest and middle
  rises and falls with a sleeper's breathing. Kept through the arm's lift
  and the throw.
- **8. Tilly's whole body** (`Figure3D.Tiptoe`, `tiptoe`, `tiptoe_now`;
  `AshfordDay._tilly_thrilled`, `TILLY_*`): up on her toes with the gasp
  and both hands to her mouth; then down a little onto her heels with her
  hands together under her chin while she watches it go round her head.

### The Dreamfox's glow, and its own move for each of its moves (30 November)

Gary: "1 yes 2 no 3 yes" (the Dreamfox a fainter version of the Veilfox's
glow; the baby's eyes left open; a bite for Psy Nip and its sleep spell for
Hypnotic Gaze).

- **1. Its glow**: `tools/add_glow.py ... veil --factor 0.3` (the Veilfox's
  is 0.5): the lilac tips and edges of its two tails, 10% of it, nothing on
  its body or face. `DuelField3D.FLARE` 1.0 (the Veilfox 1.8): it breathes
  faintly at rest and lights up as it strikes, with pale pink-lilac
  `FLARE_SPARKS`. No lit outline (no `GLOW_TINT`, the Veilfox has one) and no
  flare sound, so it stays the fainter of the two.
- **3. A clip for each move** (`DuelField3D.MOVE_CLIPS`, `move_clip`;
  `play_clip`'s new `own`; `DuelScreen._clip` and `fx_attack` pass the move's
  name): Psy Nip plays its own `bite` (it draws its head back, then snaps it
  forward 5 cm at half a second), Hypnotic Gaze its `sleep_spell` (its tails
  rise and curl over its back and hold, 2.5 s). Both kept from his 76 in
  the model (now eleven clips); anything else, and any card standing in on
  its model, plays `attack` as before. An attack's flare goes with either.
  `totem_peek ... strike move:<i>` films a move's own clip.

Checked: the glow map laid on the model (tails only); `totem_peek
strike_theirs move:0` and `move:1` (the bite and the spell on the field,
facing the camera, the tips flaring); each move finds its clip in the model;
`white_sky_test` headless (PASS), `phase_c_test` (PASS).

### Gary's files of 30 November: the Dreamfox remade, the child's bundle remade, Morrowen's 0005

Gary: "here are some of the files needed": `Dreamfox_new_model.glb`,
`Baby_Model.glb` and `0005.mp3`, with the four pictures he made the Dreamfox
from (front, both sides, back) and `Dreamfox_card.png`.

- **The Dreamfox** (`assets/models/creatures/dreamfox.glb`, Still to Make's
  "Remakes as Smart Mesh with PBR"): Tripo Smart Mesh, 35,548 triangles, a
  4096 colour picture with its roughness-metal and normal maps, an 82-bone
  four-legged rig and 76 clips of his own (through ChatGPT). Nine kept
  (`glb_rename_clips.py`): idle; `dream_pounce` as attack (it rears onto its
  hind legs and springs 14 cm forward, then lands back); `hit_react` as
  hit; defeat; spawn; victory; run; `dream_shield` as guard (its tails curl
  round it); rest (it lies down). Then `glb_bake_turn.py`,
  `glb_flatten_rig.py`, `plant_clips.py --fix` (new), `glb_weld.py` (75,100
  vertices to 37,912), `split_creature.py`, `glb_compact.py`: 29 MB to
  2.8 MB beside its maps. Its atlas `.import` set to VRAM at high quality, as
  every 4096 one is (it was the old 2048 picture's lossy one). No glow yet
  (offered: a fainter one than the Veilfox's).
- **`glb_flatten_rig.py`: keys on a node above the skeleton.** The fox's
  clips key `tripo::Root`, a plain node over its skeleton (the joints start
  at `Spine_0`), for the rise of a pounce, the drop of a fall, the turn of
  its spawn. Squared off with the nodes above, those keys still turned it as
  under the old Armature (a quarter turn about X), and in every such clip
  the fox lay on its side. A node above with keys of its own now gets keys
  that do what they did, about the squared-off frame (A X(t) X0^-1 A^-1, A
  the turn above it, X0 its rest; its moves read with its turn at that time).
- **`tools/plant_clips.py` (new)**: how far below the floor each clip puts the
  skin (glTF's own skinning, 30 frames a second and every key), and with
  `--fix` the creature lifted by that much on `tripo::Root`, frame by frame.
  `creature_clips.py`'s `plant` for the clips that come with a model. The
  Dreamfox's run went 2.1 cm under, its hit 0.1; both lifted.
- **Its card**: Gary's new painting, `assets/art/cards/dreamfox.jpg`, 1254
  square as painted (the fox close, two tails, bubbles over the floating
  isles: it was a smaller fox far off). Its battlefield cut-out
  (`creatures/dreamfox.webp`, seen on the flat field only) is kept: rembg
  couldn't cut the new painting's wispy tails out of its clouds (isnet
  ghosted them, u2net took a waterfall with them).
- **The child's bundle** (`assets/models/ashford/baby_bundle.glb`): his
  remake, one closed piece (438 open edges, round the cap and the cord's
  ends, against 11,619), cream wool tied with a brown leather cord in a bow,
  a knitted cap, the face's eyes open and pale grey. `slim_glb.py --keep
  --size 4096 --rot x:-90`: new `--keep`, the Smart Mesh as made (55,409
  triangles, no decimation, no pymeshlab), and the normal map Tripo leaves
  off the material put on it. In `WhiteSky._make_baby`:
  - **Sized by `BABY_GIRTH`** (0.243 m, the first bundle's) as well as half
    a metre long: it's plumper for its length, and at 0.5 m it went 3 to
    5 cm into Bram's coat held, tucked and on his knee
    (`held_child_probe` FAIL); 0.42 m long now.
  - **The lining off** (`fill_cracks` false): stills with it and without are
    the same on a closed bundle; `white_sky_look ... lining` puts it back.
  - **The mark moved up** (`MARK_X` -0.039, `MARK_Z` -0.084; laid at
    (-0.029, -0.074)): at -0.07 it lay on the chest of this bundle, whose
    chin is 9.5 cm from the middle; now beside the jaw on the child's right,
    where the blanket's edge comes round.
  - **No snow on the cord** (`SNOW_BUMP`): a lump laid on the highest point
    under it sat on the bow's loops in the air; where a few points stand
    0.8 cm over the rest under it, there's none.
- **Morrowen's 0005**, his re-take in the new words (transcribed: "But a
  borrowed death is never paid in full. It gathers interest."): through
  `vo_master.master_one` (the sheet marks it recorded, so `--lines` leaves
  it), 5.6 s, -16.5 LUFS; the splice of his two old takes is gone. His take
  untouched in `assets/audio/source/vo/59cbbd59.mp3`.
- Tests: `creature_peek.tscn ... [clips] [frames]` (a number takes that many
  stills across each clip, and a clip asked for by its own name is found);
  `white_sky_look ... lining`.

Checked: `creature_peek` (every clip, four to eight stills each: upright and
on the floor in all of them), `totem_peek ... where strike_theirs` (stands on
its card, rears and springs), `held_child_probe` carry knee arms (PASS) and
hand (PASS; run after the other three in one go, the card once came 16.2 cm
from his palm against 16, 13.1 alone), the drawn knee (PASS),
`white_sky_look mark bowl lining`, `white_sky_test` headless (PASS, the
seal and every sound as before), `phase_c_test` (PASS), `voice_lines_test`
(ok), and the card sheet.

### Gary's eleven notes of 29 November (the opening film, the hooded figure, Bram's duel, the child, the Shardlands, the card, the mark, Player A)

Gary, playing the Prologue through: "Play the opening movie when you load
the game as an intro which can be skipped then goes to the title screen";
"When the hooded creature appears for the first time I don't like the sound
effect change it to something better"; "When hooded figure reaches out his
hands they are all distorted in fact everytime we see the hooded figure its
model looks broken with holes in it"; "Middle card in the duel is up in the
air. Can you put it standing on the ground"; "Battle doesn't look very good
at the beginning. Make it look better"; "Baby in grams hands looks all weird
with lines going through it"; "When the summon appears in brams battle it
doesn't actually do anything?"; "Can we make the shard lands look more real
of better graphics"; "When Bram takes the card from sprout he pushes it into
the baby's head he should put it in his pocket"; "When we see the player
wake in bed the mark is on his cheek not his neck"; "Player a seems to have
a humped back". All eleven are in:

- **1. The opening film on every launch** (`main.gd`): after the notice, every
  time, skippable as before (hold Skip, or Esc), then the title. It was the
  first launch only (12 November). `-- --no-opening` still leaves it out.
  `tests/first_launch_test.tscn [-- again]` expects the film both times.
- **2. The hooded figure's sound** (`WhiteSky._glimpse`, `_rim_flash`): it came
  in silent on the walk and went with the ice's high ring; on the rim it was
  the ice's crack and the far thunder. Now three real recordings, CC0, found
  on Freesound (`tools/fit_hunter_sounds.py`, `assets/sfx/SOURCES_hunter.md`):
  `hunter_whisper` (a spectral whisper on the wind) as it forms in the snow,
  `hunter_reveal` (a dark rush into a deep, hollow hit) as it's whole
  (`GLIMPSE_HIT_AT` 1.05 s, its hit 0.34 s into the file), the whisper again
  lower as it goes in the gust (and that gust's ice ring left out,
  `_gust_quiet`); on the rim a close lightning strike, crack and roll
  (`hunter_thunder`), with the same dark hit under it as it's seen. The old
  two still play if the file is ever missing.
- **3. The hooded figure's model** (`WhiteSky.Hunter`, `ShardSet.weather`,
  `tools/sleeve_weights.py`, `tests/hunter_peek.tscn`): its robe, hood and
  tatters are open sheets of cloth one face thick (9,549 open edges; Bram
  has 46), and drawn one side only, every sheet seen from behind was a hole.
  The cloak's wind shader is drawn both sides now (`_weather_sh_cloak`,
  `cull_disabled`). It's always drawn whole (`HUNTER_LOD_BIAS`: the import's
  simpler versions of it, used far off, tore its cloth apart). Its hands:
  its fingers are kept as modelled again (`Figure3D.keep_fingers`; its moves'
  finger curls balled each Smart Mesh hand into a lump), and the 36 loose
  scraps of robe that Tripo had tied to its hands and arms (they hung in the
  air beside the arm as it reached for the child) are put back on the robe
  (`sleeve_weights.py --fix`: a whole scrap given to the body bones it was
  already partly on, so nothing in it stretches). Tried and not kept:
  taking the hands' share off the robe round them, or keeping the arm's
  share to a sleeve's width (both tore the cuff into a funnel, or pinned
  the fingertips to the hips). The arm itself still comes out gaunt and
  bare from the robe as it reaches: its sleeve is part of the robe in the
  model.
- **4. The middle card up in the air** (`assets/models/creatures/infernal_warg.glb`):
  the Infernal Warg, the pack's middle Totem, stood 1.4 m over its card.
  Its file had Tripo's turned nodes over the skeleton (node_0 and Armature,
  a quarter turn each), so `DuelField3D._merged_aabb` measured it on its
  side and lifted it by half its length. `tools/glb_flatten_rig.py` (the
  8 November fix for the same fault) folds them in; it stands on its card.
  Every other creature and Summon checked (`tests/totem_peek.tscn ... where`
  prints each model's place against its slot): only the Cinderpup and the
  Shellguard have such nodes, and both stand on the floor.
- **5. The start of Bram's duel** (`WhiteSky._duel`, `_dress_duel`,
  `_ice_round_duel`, `DuelField3D.SPECTRAL`): an establishing shot first,
  high and far back over him (`DUEL_OPEN_FROM`), the Circle igniting below,
  the pack across it, the hunter beyond, and the camera comes down out of
  the storm to the first wide over `DUEL_OPEN_SECS` 3.2 s (the director's
  first cut waits for it). Graded: darker snow under the Circle with more of
  its crust and glitter (`DUEL_SNOW_TONE` 0.6, `_RELIEF` 0.42, `_SPARKLE`
  1.0), less haze (`DUEL_FOG` 0.019), less flat ambient (0.26), more
  contrast and colour (1.2, 1.04), and the brightest light kept from burning
  white (`DUEL_WHITE` 2.1). The pack's pale light: a core of cold smoke, the
  light at its edges and running through it in threads of Sigil light, so
  each hound has a shape (it was near white through and through, and
  burned to flat white blobs on the snow). More ice round the Circle (20,
  30, 42 crystals by `Gfx.level()`; 14, 20, 28).
- **6. Lines through the child** (`WhiteSky._make_baby`): Tripo made the
  bundle as patches of cloth edge to edge with hairline gaps (11,619 open
  edges in 30,000 triangles), and through every gap the dark behind showed:
  black cracks all over the blanket. A copy of it a shade smaller
  (`BABY_LINING` 0.975) now sits just inside it, so a gap shows the same
  wool, and both are drawn both sides (`fill_cracks`).
- **7. The Summon in Bram's duel does something** (`WhiteSky._orlanthe_casts`):
  before the light rolls out, Orlanthe turns on the pack and rises half a
  metre off the snow, her seal gathering (her own `seal_charge`, a glyph of
  light flaring under her, the light drawn into her hands, `FIN_CHARGE`
  0.8 s), and casts it (`seal_cast`): at its moment a beam of her light to
  each hound still standing, one after another (`FIN_BEAM_EVERY`), and a
  seal closing over each; then she settles and the wave goes out from her
  and breaks them, as before. The wide over the Circle is held for it
  (`FIN_CAST_SECS`). The tests read `orlanthe_moves` and `orlanthe_sealed`.
- **8. The Shardlands more real** (`ShardSet.GROUND`, `WhiteSky.ICE`): the
  snow has wind ripples on its crust now (sastrugi: fine ridges across the
  wind, wandering, lying in the troughs of the drifts, their lee a touch
  bluer; `ripple`), less of the fine grain that made it read as a speckled
  carpet (`grain` 0.3), its glints fewer and sharper, the light coming
  through its crests where it's lit from behind (`BACKLIGHT`,
  `glow_through`), and the crater's walls smoother (the child's light lay
  low across them and the grain stood out as a blotched crust). The ice: no
  facet is a perfect plane (a slow ripple in each face, as ice grows, and a
  finer one, `surface_k`), and its faces mirror the sky, the zenith above
  and the haze at the horizon, brightest at a grazing look (`sky_ref`,
  `sky_top`, `sky_low`).
- **9. The card into his pocket** (`WhiteSky._pocket_card`, `pocket_take`):
  he took it from the small hand and brought it down onto the top of the
  bundle, in under the blanket by the child's head. Now his hand comes to
  the top of his chest, just under his collar on his right of the coat's
  opening (`POCKET_OUT`), the card turning to hang along his fingers, his
  palm to his chest, in at the opening and down to the inside pocket
  (`POCKET_IN`), the card sliding out of sight into the coat (a soft sound
  of cloth), a pat on the coat over it, and his hand back to his side; the
  camera stays over his left shoulder, its eyes going with his hand
  (`_pocket_look`). From there the card goes from the small hand to the
  front of his coat at his collar and is gone, his arm up to his chest; his
  hand going in is in front of him (`held_child_probe ... hand`'s front
  stills show it). Tried and not kept: lower, over his ribs; a camera
  brought round to his right to see his hand go in (it showed his face);
  one higher over his shoulder (his head still in the way). `card_pocketed`
  for the tests.
- **10. The mark on his neck as he wakes** (`SealMark.AT`, `ROT`): it was
  tuned on Player A's old model; his Smart Mesh body's Neck bone is 7 cm
  lower, at its root, so the same place from it was up on his jaw under the
  ear. Now half way down the side of his neck, between the jaw and the
  collar, turned out to his right and a little forward
  (`tests/mark_neck_look.tscn -- <dir> a`; the waking close-up aims at it,
  `SealMark.close_shot`).
- **11. Player A's humped back** (`Figure3D.POSTURE`): his Smart Mesh body
  kept the 1 November turns made for the AssetFurnace body. The game's idle,
  carried across to the new rig, rolls his upper back 17 degrees forward
  (Spine2), his shoulders 25 (the shoulder blades swing out behind him), and
  leans the lower back 5 and 7 back: belly out and a hump between his
  shoulders, the walk the same. Measured off the clips against his rest
  pose; now the upper back is drawn up nearly straight (Spine2 -13), the
  lower back over his hips (Spine 3, Spine1 4), the shoulders rolled back 16
  with the arms turned forward by as much at the shoulder so they hang where
  they did, and the face kept level (Neck -2, Head 8):
  `tests/stance_peek.gd -- <dir> player_a`.

Checked: see the handover (`docs/handover/2026-11-29.md`).

**29 November, the next yeses ("1 and 2 add to todo list 3 yes 4 yes 5 yes"):**

- **1 and 2, on the to-do list** (Still to Make, "Before the..." at the
  top): the hooded figure remade from a picture of it in a T-pose, its
  sleeves their own cloth, so its arms can reach out without tearing (the
  fix above is a patch on a model made with its arms down); and the baby's
  bundle remade as one closed piece (the lining above hides the open
  sheets). The prompts for both are there.
- **3. Orlanthe's seal has its own sound** (`_orlanthe_casts`,
  `assets/sfx/orlanthe_seal.ogg`): until Gary makes one, Magic Spell - Whir,
  and Boom by CVLTIV8R (Freesound 847621, CC0), fitted by
  `tools/fit_hunter_sounds.py` (`SOURCES_hunter.md`) so its boom is
  `SEAL_BOOM_AT` (1.0 s) in; started that long before the seal leaves her
  hands (`FIN_CHARGE` + 45% of her `seal_cast` clip), so the whir is her
  gathering it and the boom its release. Without the file, the old
  `cast_astral` pair as before. Its prompt is on the Sounds tab.
  `seal_heard` for the tests.
- **4. The pack's eyes along the ridge in the duel's opening** (`_ridge_eyes`,
  from `_duel` when the crane opens it): 6/8/10 pairs (by `Gfx.level()`) on
  the crests behind the hunter, 15.5 to 20 m out over 62 degrees, opening
  from the middle outwards between 0.7 and 2.6 s into the crane's 3.2, with
  two low growls; they stay open with the rest of the pack's (`_eyes`).
  `ridge_eyes` for the tests.
- **5. Drifts at the crystals' feet and snow off their points**
  (`_drifts_and_spindrift`, from `_build_spires` and `_ice_round_duel`):
  every crystal has snow heaped against its foot, piled on its windward
  side and drawn out in a tail on its lee (`ShardSet.WIND`; the shape is
  `_drift_of`, `_drift_out`, `_drift_bump`), one mesh for each set, lying on
  the ground as it lies (`height`, `duel_height`), a little under it at the
  edges so it rises out of it; a great crystal's a bank up to 1.1 m, a small
  one's a lip up to 0.3. It's in the snow's own shader: `ShardSet.GROUND`
  has a `fresh` varying (1 - the vertex colour's alpha, so none on anything
  without vertex colours) that makes the drifts smooth, bright, wind-packed
  snow without the field's ripples; they cast their own shade at Smooth and
  up. On the walk Bram walks up over a drift as he crosses one, his prints
  too (`_walk_ground`). The duel's crystals are seen from 26 to 50 m off and
  no one walks among them: theirs are `DUEL_DRIFT_K` (1.6) times as big.
  Off the points of the 3/6/10 great crystals nearest the crater, and as
  many nearest the duel's centre, a plume of soft wisps streaming off on
  the wind and opening out (`_spindrift_at`; no turbulence: it curled each
  plume into a puff by the point), thinned (not slowed) as each storm is
  hushed (`_storm_to` the walk's `_spindrift`, `_duel_storm_to` the duel's
  `_duel_spindrift`). `drifts` for the tests; `tests/white_sky_look.tscn --
  <dir> drift` looks at one close to.

`tests/white_sky_test.gd` now checks all three (eyes, drifts and plumes,
the seal heard).

**30 November, the next yeses ("1-4 yes"):**

- **1. A ridge behind the hunter** (`duel_ridge`, part of `duel_height`): a
  long bank of snow curving round the back of the Circle, its crest about
  `RIDGE_R` (23 m) out from the middle of the pack's side and about
  `RIDGE_H` (3.4 m) high, lower and higher along it (`ridge_crest`,
  `ridge_top`), rising over `RIDGE_FRONT` (11 m) on the Circle's side and
  falling away behind, fading out round the sides. Every shot of the duel
  looks the hunter's way, so it's the skyline behind the pack. The pack's
  eyes in the opening now open along its crest (`ridge_point`). The duel's
  snow casts no shadow of its own now: the duel's light is low behind the
  pack, and the ridge laid its whole face in a black pool of its own shade.
- **2. Three great crystals nearer the Circle** (`NEAR_ICE`, in
  `_ice_round_duel`): 13 to 17 m tall, on the ridge's slope behind the
  pack's flanks, in the opening shot's picture and framing the hunter in the
  low shots, with their drifts and plumes. The duel's drifts are now
  `DUEL_DRIFT_K` 1.25 times the walk's and cast no shade (theirs lay towards
  every shot as dark pools); the snow shader turns a drift's light softly
  round it (`fresh` leans its normal up), so its far side isn't dark like a
  rock.
- **3. The pack's tracks** (`_pack_tracks`, from `_dress_duel`): a line of
  pawprints from the ridge's crest down to each of the pack's three places,
  a hound's trot (one before the other, a little to either side, `PAW_STEP`
  apart), bowed, round the hunter, stopping short of where each stands; each
  print a dent in the snow (`_paw_texture`: heel pad, four toes, the trodden
  dimple), on the Circle's floor or the snow round it (`_duel_snow_at`), one
  MultiMesh. `pack_prints` for the tests.
- **4. The blowing snow lit by the torn sky** (`_plume_mats`, `_plume_lit`,
  from `ice_sky`): night-pale until the tear, then each plume takes one of
  the sky's colours (`PLUME_TINTS`: teal, violet, teal, gold, as the ice's
  facets do), washed with its light and just over the glow threshold
  (`PLUME_GLOW`), on the walk as the sky opens and in the duel from the
  start. The wisps are bigger and more of them, so the lit plume is a veil,
  not a string of beads.

`tests/white_sky_test.gd` checks the ridge, the prints and the lit plumes.

**30 November, later ("1-4 yes" again):**

- **1. A hound along the ridge now and then** (`_prowl`, from `_duel`):
  `PROWL_FIRST` (9 s) into the duel, then every `PROWL_EVERY` (24 to 36 s),
  a hound comes up over the crest from behind, walks a stretch of it
  (`PROWL_ARC`, at `PROWL_SPEED`) and goes back down behind
  (`_ridge_walk_at`): the River Hound's own walk (`PROWL_MODEL`), as dark as
  the night (`PROWL_COL`), `PROWL_TALL` high, against the torn sky. Its walk
  plays only while it's up there (`_prowler_walks`), and it's freed when the
  duel's end is done with it (`_prowler_gone`: left playing, it left things
  behind at exit). Not once the end has begun; if it's up there then, it
  stops and stands, and the Last Page's light takes it to smoke.
- **2. The ridge's eyes go out one after another** (`_put_out_eyes`): when
  the Last Page's light reaches the crest, its eyes (`_ridge_eyes`, tagged
  `ridge_ang`) go out in turn from the middle outwards (`RIDGE_OUT_STEP`
  apart), each opening wide against the light for a blink first, three of
  them whimpering far off. `ridge_out` for the tests.
- **3. The look up at the lit snow at the calling** (`_call_the_page`): as
  the page's light goes up and the sky answers, the plumes off the great
  crystals flare in the sky's colours (`_plume_flare`, `PLUME_FLARE`, through
  `_plume_boost`), and the camera's look up the light swings to take in the
  nearest plume with it (`_plume_up`: the light and the plume both in the
  picture, the lens widened to hold them). `plume_looks`, `plume_seen` for
  the tests.
- **4. Bram's own tracks into the Circle** (`_bram_tracks`, from
  `_dress_duel`): one line of his boot prints (the walk's `ShardSet.PRINT`,
  deeper here) from far back behind him (`BRAM_TRACK_FROM`, out of every
  shot) in a long easy curve to a step behind where he stands, at a tired
  man's stride (`BRAM_STRIDE`). `bram_prints` for the tests.

`tests/white_sky_test.gd` checks all four (the look up's plume and light
both in its picture).

### Gary's six notes of 30 November (the howl, no eyes in the duel, the hunter's end and its one line, the Summon)

Gary, 30 November, on the Night of the White Sky: "The sound after Bram picks
up the baby as shard hunter appears is weird change it for something better /
The white eyes dotted around during the battle look weird. Remove them / Maybe
we could have the shadow hunter announce something like the child will be mine
just before Bram says his line and then uses the summon - how would that work
for the story / Shadow hunters form looks weird before he dissapears / Can we
do something about the summon animation I want it still more dramatic / For
lore need to work out how a borrowed death adds interest exactly is it someone
a would has to pay in servitude to a god from the other side or something?"

Five are built. Of the two story questions, the hooded figure's line was
answered with three wordings and he chose one that afternoon ("1 the child
is owed"): built too, below. How a borrowed death gathers interest was
written up as a proposal, and he decided it that afternoon, with changes:
years of life first, then servitude to a particular god after your earthly
life; the hooded figure is one who owes a debt and is working for a god (he
kept that from the proposal), and Bram doesn't become one; Bram has served
once already, for Kaethis, was
given life for it, and loses it again twenty years on (a later reveal). He
then gave the rule for all the dead (essence drawn back into the whole;
debts served to a god; the strong or in good standing keep themselves and
progress; the rest become the force that forms the cards and gives the
earth its magic), and said how Bram came by his life: a debt to Kaethis from
a previous life, served; then sent to collect and look after the baby, with
life and a clean slate as his payment; then tied to another god by his own
choice, his name for the child's. And the hooded figure works for another
god, who is trying to stop the child being able to be a champion, where
Kaethis is trying to make sure he becomes one. It's all in
`docs/script/bram_debt.md`; the older notes it overturns (that Bram defied
Kaethis that night, that the hunter was Kaethis's) are corrected where they
stood; no line in the game changed for it.

- **The sound on the rim** (`_far_howl`, was `_far_whine`). In the hush after
  the child is tucked into his coat, before the lightning shows the hooded
  figure, the game played his `hound_whine` (a hurt hound's whimper) at 0.72
  of its speed: slowed, it was neither a hound nor anything else. Now one
  wolf's howl, a real recording (`assets/sfx/hunter_howl.ogg`: Freesound
  500646, CC0, a solitary wolf across an ice-filled creek in Alaska, its own
  echo off the ice; fitted by `tools/fit_hunter_sounds.py <folder> --only
  hunter_howl`, which is new: it fits one sound and leaves the others'
  bytes alone). At its own pitch, `RIM_HOWL_DB` (-4). `RIM_SOUND` is 2.6 s
  (was 1.3): the howl rises, his head comes up `RIM_HEAD_UP` (0.9 s) in, and
  the lightning breaks over it; it dies away under the thunder. Everything
  else there is as it was: the thunder (`hunter_thunder`) and the dark hit
  (`hunter_reveal`) as the flash shows it. If it's one of those two he meant,
  they're the next to change.
- **No eyes in the duel.** `_pack_eyes` (4 pairs in the dark round the
  Circle, 6 more at each of Bram's Totems to fall), `_ridge_eyes` (6 to 10
  pairs along the ridge, 29 November) and `_put_out_eyes` are gone, with the
  two low growls that came with the ridge's. What's left of the pack out
  there: its tracks down off the ridge, the hound that walks the crest
  (`_light_takes_prowler` still turns it to smoke at the end), the howl. The
  eyes along the crater's rim before the duel (`_rim_pack`, his yes of 14
  November) are untouched: he said "during the battle". `_eye_pair` puts each
  pair in the group `pack_eyes`, and the test fails if one is in the duel.
- **The hooded figure's end** (`_hunter_burns`, `Hunter.burn_away`,
  `Hunter.recoil`, `ShardSet.cloak_code`). Seen drawn for the first time in
  stills from the finale's own camera (`tests/hunter_peek.tscn -- <dir> <tag>
  burn`, and `gust` for the walk out, `poses` for ways it might take the
  light): it threw its left arm straight up over its hood, bare and thin, its
  fist in the air, and held it there as it burned; and the burn was a shader
  of its own swapped in for the cloth it wears, so its robe stopped
  streaming, lost its weave and went flat grey, and the burning edge was a
  band of white blots a third of its height that the glow blew out into one
  lump. Now:
  - **No arm** (`FIN_ARM_UP` false). `Hunter.recoil(k, secs)`: its spine,
    neck and head turned over its idle (`RECOIL`), its back bowed away from
    the light and its hood turned aside to its right, which is towards
    `FIN_ON_HUNTER`'s camera, so the dark of the empty hood is seen as it
    goes. Its robe is blown out behind it (`_hunter_blast`, the least the
    wind in it is from then on) and the smoke it trails is put away under the
    flash (close on the long lens its soft puffs were pale discs in front of
    it).
  - **It burns in the cloth it wears.** The cloak's variant of
    `ShardSet.WEATHER` (`cloak_code()`) has the burn in it now (`burn`,
    `burn_o`, `burn_axis`, `burn_len`, `burn_col`, `ember_col`, `burn_glow`):
    a thin ragged line of light climbing it (0.02 of the way wide, three
    scales of noise), the cloth charred for a hand's breadth above it with
    embers in the char, nothing below, and the inside of the robe dark where
    it shows. Nothing changes as it starts: the wind, the weave and the
    sheen stay. `Hunter.BURN_GLOW` 3.0 (the old edge was 6.0 over a band
    three times as wide). Hot, the Last Page's light: from the hem up. Cold,
    the gust on the walk out: from its trailing tatters forward and up. The
    hood is last both ways. `WhiteSky.burn_shader` is kept for a model with
    no wind material; `unburn` puts `burn` back to 0 and the smoke back.
  - **No slowed whine as it's driven back.** `_hunter_burns` played his
    `hound_whine` at 0.55 of its speed, loud, as the hooded figure's own
    cry: the same slowed whimper as on the rim, from a thing with no voice.
    Gone; his `hunter_burn` follows as before.
- **The Summon, still more dramatic.** Seen drawn for the first time
  (`tests/white_sky_test.tscn -- <dir> 0.3 duel keys page summon`: "summon"
  is new, no still until Bram comes up off his knee, and the Summon's own
  video tapped away). What it showed: Orlanthe came down and stood in the
  shot from behind Bram, a figure in the middle distance; and her seal, the
  29 November addition, was played in `FIN_WIDE`'s first shot, which looked
  on from behind Bram's line at her back, the dark side of her filling the
  middle of the picture with her seal's light and the pack hidden behind
  her. Now:
  - **Her landing** (`_page_landed`, from `_duel`'s loop as
    `summon_standing` is set): a cut close and low under her from Bram's
    side (`_orlanthe_close`), looking up, creeping in until the blow; a ring
    of light and thrown snow out from her feet, a bolt.
  - **Her seal** (`_orlanthe_casts(f, wide)`, `FIN_CAST_SECS` 4.3, was
    2.2), in three parts. The hush (`FIN_HUSH`): close on her from straight
    in front, level with her heart, from just over the hunter's hood
    (`SEAL_AXIS`, `seal_axis`: her empty hood, the book held to her, her
    hand raised, the great seal behind her), as she turns on the hunter and
    rises `FIN_CAST_LIFT` (1.1 m). She turns on the hunter, straight down
    the middle of the Circle, not on the middle of what's left of the pack:
    with two hounds left on one side she stood half turned away from every
    camera. That shot looks Bram's way, so it's used only while he's wholly
    behind her (`_behind_page`); failing that, `_seal_close`: low on the
    snow where a hound has fallen, or a gap in their row (tried first, and
    no good as the main shot: from down there her hood is hidden behind her
    own chest, and once it stood under the Warg). The
    wind and the snow drop, the sky's light and the air's sink to
    `SEAL_DIM`, her lamp climbs to `SEAL_LAMP`; the pages flung out at the
    blow are drawn back in behind her into a wheel (`PageSwirl.wheel`,
    `SEAL_WHEEL`). The seal written (`FIN_CHARGE`): a ring of runes
    `SEAL_GREAT` across behind her and one `SEAL_SMALL` between her hands,
    turning opposite ways, the glyph on the snow out to 9.5 m, light down
    out of the sky behind her through the middle of her seal, five bolts each sooner than the last with the picture
    shaking more at each (`seal_bolts`). The cast: a freeze (`_slow_now`
    0.08), the cut to the wide, the small seal thrown out flat over the pack
    and spread, thin rings of light from her hands (`_seal_ring`: the
    duel's own `_ring_pulse` scaled to this size is a white tube a metre
    thick), the wheel flung after it, a thicker beam to each hound and a
    seal on each.
  - **The wide** is from over the hunter's hood now (`FIN_OVER`, placed
    from where the hunter stands: `wide_over`): its hood and cards at the
    foot of the picture, the pack across the middle, Orlanthe beyond,
    facing the camera with her seal behind her, casting straight at it, and
    the wall of light rolling towards it. It looks Bram's way, which no
    other shot does: it's used only if he's wholly behind her from there
    (`_behind_page`: the lines to his head, his shoulders and his feet all
    pass through the middle of her). Failing that, a flank of the Circle
    (`FIN_WIDE`'s two new first shots: level with the gap between her and
    the pack, the two sides in profile), the one she's turned towards, so
    it's the gold of her and not her dark back; then the old ones.
  - **Gary's end music** (`white_sky_end`) starts `END_MUSIC_AFTER` (2.1 s)
    after the blow now, so its swell still lands on the light taking the
    pack; `FINALE_MAX` is longer by the same.
  - **She turns back to Bram** as the hunter burns, so the last picture
    (`FIN_END`) has her face and the gold of her as she goes, where it had
    her back.

- **The hooded figure's one line** (`CLAIM`, `_hunter_claims`, `claimed`):
  "The child is owed." When the Last Page is tapped the hush holds
  (`_storm_back` is put off), the picture cuts to the film's own shot of the
  hunter (`_on_hunter`) and creeps in, it lowers its fan of cards
  (`Hunter.part_cards`: raised, the fan stood right across its hood from
  Bram's side, and it spoke from behind its cards; they go back up after),
  and its words come up with no name over them (it has none), for its
  recording's length or `CLAIM_MIN` (2.6 s) without one. `tests/hunter_peek`
  has a `claim` look at it (under a minute). Then the storm comes back, Bram comes up off his knee with
  "You'll not have him.", and "Write it in my name, then." over the calling,
  as before (`_before_summon_clip` starts `_move_line` for those two itself
  now, after the claim). **Its recording is in** (Gary's, the same
  afternoon: `83cc7b20-0620.mp3`, kept as `assets/audio/source/vo/0620.mp3`;
  2.55 s once trimmed, "The child... is owed." with a pause after "child"):
  the picture rests on its hood `CLAIM_AFTER` (0.5 s) after its last word
  before its cards go back up, and the test fails if the line is shown
  without its voice (`claim_voice`). Bringing it in: his upload's name began
  with eight hex characters, which `vo_master.py --lines` takes for a line's
  id and finds no line for, so it was copied to a folder as `0620.mp3`
  first. Nobody here can hear it: its shape was measured (two bursts of
  speech with 0.45 s between), and `pocketsphinx` (pip; its small English
  model comes with it) heard "the child is code", near enough to say the
  words are the right ones. Speaker `hunter`,
  id `6f23cd4a`, **0620** on the sheet. It's written in the script as two
  plain strings (`CLAIM_WHO`, `CLAIM_SAY`) and listed by `tools/vo_sheet.py`
  from its new `LATE` list, at the end of the sheet, so that no number
  before it moved: Gary's to-do list and his saved takes go by number. Any
  line added from now on should go the same way.

`tests/white_sky_test.gd` checks the howl, that no eyes are in the duel, the
hooded figure's line, the landing's close shot, the seal's close shot, the
wheel and the bolts.

### Gary's five notes of 30 November, evening (the hooded figure's arms, the stand-off's pace, the Last Page's ending, his feet on the hill, the opening reviewed)

Gary, 30 November, 17:52, on the Night of the White Sky: "Shard hunter arms
are still weird and deformed / Lead up to the battle is a little slow when
Bram and shard hunter are standing in the snow together. Make that but a tiny
bit faster / When the summon is finished give it a better ending with better
sound effects / Brams foot goes through the ground when he's walking up the
hill after the battle / Looking at the part upto the title screen is there
anything that could make that part of the game/story even better". The first
four are built; the fifth was answered with suggestions (the handover has
them), nothing built.

- **The hooded figure's arms** (`tools/hunter_arms.py`, `ShardSet.SLEEVE_HANG`,
  `WhiteSky.Offer`, `Hunter.reach_for`, `Hunter.lean_in`). Seen in the game's
  own shot for the first time with a cold eye (`white_sky_look ... demand`):
  its arm, put out for the child, was a bare grey stick as thick as a broom
  handle with a lump on the end, and its other hand hung out of the robe at
  its hip the same. Each arm turned out to be a piece of its own in his
  model, about 700 corners for all of it (the right 744, the left 692), its
  fingers one mass; the robe has no sleeve for it. 29 November's fix put the
  loose scraps back on the robe and left the arm as it was. Now the two bare
  pieces are out of the model and each arm has, on the same bones:
  - **A sleeve**: a dark lining round the arm (as dark as the inside of the
    hood) and 18 long ragged strips of the robe's own cloth laid down it in
    three layers, as the robe itself is made, each painted from a clean
    stretch of one of nine of the robe's panels (`CLOTH`), curled, its edges
    torn. Only the strips behind the arm as it stands run on past the cuff
    (held out, that's the underside), so the hand comes out clear.
  - **Its hang.** Every corner of the sleeve carries how far it hangs
    (`TEXCOORD_1.x`, m: nothing at the shoulder, 15 to 31 cm at the cuff and
    its tatters). The cloak's shader lets that much fall straight down
    whichever way the arm is held (`SLEEVE_HANG`: the underside all of it,
    the sides a third, the top none; the wind takes it a little). Held out,
    the arm has a deep torn sleeve hanging under it; at its side the cuff is
    down over the hand, and standing it looks as it did (the sleeves are more
    rags among its rags). A shader that doesn't know of it shows a plain
    sleeve.
  - **A hand**: long, gaunt, half open, four fingers in three joints and a
    thumb, one smooth skin (a distance field polygonised, as the child's
    hand is; thinned to 5,200 triangles), as dark as the hood's inside.
  - **How it's held out.** `reach_for` now turns the hand as well as the arm
    (`WhiteSky.Offer`): on down the forearm's line, palm up and rolled in a
    little towards its body (towards the rim's camera), a hand held out to
    be given something. It was left as its clip had it: bent back at the
    wrist, fingers in the air.
  - **One slow move, not "shard_cast".** A third of a second at a time
    (`hunter_peek ... arms cast`), that clip brings both hands up to the hood
    and throws both arms out wide, one before it and one behind, for most of
    a second before the one arm settles. With twigs for arms it went by; with
    sleeves it stood there like a scarecrow. The reach is now the arm coming
    up and out and the hand opening, over `DEMAND_REACH`, and the figure
    leaning in after it, hood down towards him (`Hunter.lean_in`). Its
    "intimidate", as its cards rise, is as it was (its sleeves flung wide
    suit it there).
  The model: 78,553 corners and 98,255 triangles (67,317 and 77,429), 9.1 MB
  (7.6). `tools/hunter_arms.py IN.glb OUT.glb` then `glb_compact.py`; it
  marks what it makes (`TEXCOORD_1.y`), so it can be run on its own output.
  **After `rig_person.sh shard_hunter` on a new file of Gary's, run it
  again**, unless the new model has sleeves of its own (his T-pose remake,
  on Still to Make, is still the better answer: a real sculpted sleeve).
  `tests/hunter_peek.tscn -- <dir> <tag> arms [cast]` (with `--fixed-fps
  10`): at rest from four sides, the reach as the rim films it a third of a
  second at a time, the hand close, its cards.

- **The stand-off, a seventh shorter** (`STANDOFF`, the note over
  `RIM_HUSH`). From the hooded figure whole on the rim to the white is about
  20 s with his line, where it was 23.5: nothing is cut, each wait is a
  little shorter. It forms in 2.45 s (2.9) and is at the edge 0.4 s before
  its arm comes out (0.6); its reach 2.0 s and held 1.9 (2.3 and 2.3); the
  pack's eyes one every 0.25 s (0.3), 0.45 s before them and 0.65 after (0.6,
  0.9); its cards 1.0 s (1.2), his 0.85 (1.0), the Circle drawn in 1.3 s and
  held 1.8 (1.5, 2.2). The hush, the howl and the lightning before it's seen
  are as they were (19 November's "less rushed" stands everywhere else).

- **The Last Page closes** (`WhiteSky._page_closes`, `_page_departs`,
  `PageSwirl.gather`, `END_*`; `tools/fit_page_sounds.py`,
  `assets/sfx/SOURCES_page.md`). The end of the Summon was a second and a
  quarter (`FIN_LAST`): a cut to behind Bram and Orlanthe gone up her light
  under a white already coming, with one made sound (`ascend`). The pack and
  the hunter each had an end; she had none. Now, 5.6 s (`END_SECS`), from
  behind Bram, her turned to him:
  - **The still** (0.6 s): the storm drops; the Circle empty but for her; the
    pages her blow threw out drift back down all over it.
  - **The gathering** (1.6 s): she opens her hand (her `hand_open`) and every
    page is drawn back to her book on a closing spiral, smaller as it comes,
    and gone into it (`PageSwirl.gather`; 26, 40 or 56 pages by
    `Gfx.level()`); the ring of runes on the snow draws in to her feet; her
    lamp climbs. Heard: a book's pages riffled (`page_gather`), and a second
    riffle over it twice, higher and lower (`page_flutter`).
  - **The book shut** (0.75 s): a flash at her hands; the thud of it
    (`book_thud`) over a deep round boom (`book_shut`); a ring of light out
    across the snow and the snow lifted off it; the runes gone; the ice round
    the Circle takes the light as it passes, rings once (`ice_ring`) and goes
    dark; the picture knocked once. Her free hand goes up to the sky with
    it (her `victory`: seen from behind Bram her `gaze_up` is a nod).
  - **Her going** (2.2 s): her hand still raised, her column narrows
    and burns brighter, and she goes up it slowly and then very fast (to 34 m;
    it was 14 m at one pace), her last pages turning up the light after her,
    the camera lifting its eyes with her. Heard: `page_ascend`, a slow bright
    shimmer that comes to its height as she's gone and dies away under the
    white and into first light. Where she goes into the tear the sky's
    colours flare and it closes a little; her light goes out from the top;
    thunder a long way off (`hunter_thunder`, low and quiet). The pillar she
    goes up stands 1.4 m behind her from the camera, as at her charge: stood
    at her feet its two sheets cut through her figure as a hard white bar
    (seen in the first stills of it).
  - A breath (0.45 s); then the white, as before.
  The five sounds are real recordings from Freesound, CC0, found and
  downloaded by Claude (Gary's 25 November "find them online and use them"):
  pages riffled and let fall shut (Hephaestus, 232167), a cinematic boom
  (rhapsodize, 255111) and "Ethereal Teleport" (Breviceps, 466829).
  `book_shut` alone has something added: the boom is nearly all under
  150 Hz, which a phone doesn't give, so `sfx_lift.py` adds its overtones and
  a soft rush of air first (as for his `light_wave`). Each has a prompt on
  the Sounds tab of Still to Make, for his own. `FINALE_MAX` is longer by
  the same 4.35 s. His end music (`white_sky_end`, 7.3 s from 2.1 s after the
  blow) has finished about a second before the hunter has burned, as before:
  the whole of this ending plays on its sounds and the wind. A short piece
  for it is offered to him (the handover).

- **His feet on the hill** (`WhiteSky.SlopeFeet`, `_slope_bram`,
  `_climb_pace`; `tests/slope_feet_probe.tscn`). A walk is made for level
  ground: he was set on the snow under his middle and his clip put each foot
  where a floor would be. The crater's wall is 26 degrees at its middle and
  40 at its top: measured going up it, the foot he put forward was under the
  snow by up to 27 cm at the ankle and 32 at the toe (and the one behind
  hung 14 cm over it). Now each foot is put on the snow where it is, after
  his clip has posed him (`SlopeFeet`, a `SkeletonModifier3D`, first among
  what's done to his bones after his posture): the ankle lifted or let down
  by how much the snow under that foot stands over or under the snow under
  his middle, keeping the height his clip has it off a floor; his hips down
  for the lower foot (eased slowly, `HIPS_EASE`: let follow the feet at once
  they dropped and rose a foot's length twice a stride); the knee bent as
  far as it must in the plane the clip bends it; the foot pitched to the
  slope; and the foot behind up on its toe for whatever its leg can't reach
  (`TOE_MOST`). He leans into the hill a little (`LEAN`), and his pace up a
  steep bank comes down to 0.68 of itself at the wall's top (`_climb_pace`),
  in shorter steps, not slower ones: each foot is put that share of the way
  out from under him (`SlopeFeet.stride`) and his clip keeps stepping at its
  own pace (`_stride_now`), so his feet don't slide and his knee doesn't
  come up to his belt at every step, as it did with the clip's whole stride
  on a 40 degree bank.
  Measured after: no ankle under the snow, a toe 2 cm at the most (pressed in
  as he pushes off), and the foot he stands on never more than 5.4 cm off it
  (5.3 on the level). On for the whole of the walk's own ground, in and out
  (coming down, the same the other way about); off in the duel (he's stood
  on its floor). `WhiteSky.slope_feet` false is the before.

`tests/white_sky_test.gd` checks the ending (the pages drawn back, the book
shut, her going heard in its own sound; stills `fin_close_*` and
`fin_depart_*`), `tests/white_sky_sounds_test.gd` the five sounds, and
`tests/slope_feet_probe.tscn` his feet (it fails if a foot is more than 4 cm
under the snow; `oldfeet` shows the before).

### Gary's five yeses of 30 November, night (the Last Page signed, the mark on Bram's hand, Morrowen's line over the walk in, music for the quiet after, one page left in the snow)

Gary, 30 November, 21:34, to the five suggestions for the opening made that
evening: "1 yes 2 yes 3 yes 4 yes 5 yes". All five are built; two wait on
him (a recording of the line, and the music).

- **The Last Page is signed, not tapped** (`WhiteSky._sign_page`,
  `PageSign`, `NameSign`; `hold_to_sign` false is the tap it was). His third
  move was a tap like the two before it, and "Write it in my name, then."
  was only said. Now the glowing card is pressed and held: it comes up out
  of his hand to the middle of the picture, half as big again (clear of the
  thumb that's holding it), and his name is written across the foot of it in
  light, "Bram" in a running hand with a line swept back under it, a quill
  heard on the page (`quill_write`: Nickh69's "Quill and Parchment",
  Freesound 507864, CC0; `tools/fit_page_sounds.py`), the phone ticking
  under the thumb. `SIGN_SECS` (1.9 s) writes all of it. Let go of sooner,
  the writing fades (`SIGN_BACK`), the card goes back to his hand, and the
  hint says to keep holding. Written to its end, the whole name flares and
  the move is made as it was. A finger or the mouse (anywhere, once it's
  begun on the card), E or Enter, or A on a controller, held. The tests'
  `play_move()` holds it down for them.
  - **The name** is one stroke through fifty points (`NameSign.NAME`, drawn
    and looked at before it went in: it reads as "Bram"). `NameSign.draw`
    writes it as far along its length as asked on anything that draws;
    `NameSign.leaf` is a page of Orlanthe's book with it on, for the snow.
- **The mark on his hand** (`NameSign.mark`, `WhiteSky._signed_dawn`,
  `Figure3D._ready`). A coil struck through, 3.4 cm across, on the back of
  his right hand, where his name was taken. A `Decal` on a
  `BoneAttachment3D`, so it lies on the skin's own shape and takes the
  light the skin takes; turned over in the palm's frame to look at the back
  of the hand from outside it, and no deeper than the hand, so it isn't on
  his palm too. (Decals are Forward+'s and Mobile's: the Mac and the iPhone.
  The phone link's renderer has none.) At first light it's fresh, a coal's
  glow in it that dies over `EMBER_SECS`; **Bram as he is twenty years on
  wears it dark wherever he's made** (`_model_name == "bram"`): his sleeves
  are rolled to the elbow, so it's there for anyone who looks at his hands.
  The suggestion said "under his cuff": he has no cuff, so it's simply on
  his hand.
- **One page left** (`WhiteSky._leaf_falls`, `_signed_dawn`). As Orlanthe
  goes up her light, one page of her book comes down out of it towards
  Bram, swaying, his name on it still alight, and on down out of the picture
  as the white comes. At first light it lies in the snow a step ahead of
  him, to his right (`LEAF_AT`), laid to the snow's own slope, and stays
  there for as long as he's in the bowl: he walks past it on his way out.
- **First light, as it was seen that night** (`_signed_k`, `_signed_keys`,
  `_signed_step`; since 1 December he raises his hand and looks at it: the
  next section). As the white lifts the picture is close on the back of
  his hand, from behind his right side (the mark, its glow dying); held
  `SIGNED_HANG`, it comes down to the page at his feet, where his name goes
  dark as it's looked at; held there, it draws back and up to the walk's own
  picture behind him. About seven and a half seconds, all from behind him,
  so the last of it is the camera rising to the way out. **The walk is his
  from the first frame**, as at the opening: steered, each move is done in
  `SIGNED_HURRY` (0.6 s). His eyes are on the page until the picture leaves
  it. The hint how to walk waits for it. Two things are done for the
  picture on his hand and undone as it leaves: his palm is turned in to his
  leg (`SIGNED_PALM`: as his clip has it, the back of his hand is to the way
  he's going and the camera behind him saw his palm), and a small lamp
  stands by the camera (`SIGNED_LAMP`: first light is behind his hand from
  there, and the mark is dark on skin in shade once its glow has died).
- **Morrowen's line over the walk in** (`SENT_SAY`, `_say_sent`; the voice
  sheet's 0621, `ced0a123`, listed at the end so no number moves): "He had
  been sent for what fell that night. He was not the only one sent." Said
  over the glimpse of the hooded figure in the snow, 1.9 s after it begins
  to form, the walk still his under it; the figure stands until she's said
  it (up to `SENT_STAY_MAX` longer) and goes with the gust on her last
  words. With no recording it's up for its reading time. Two things changed
  to give it room: the glimpse begins 22.5 m from the crater (was 19), and
  **while the figure stands he doesn't go over the crater's lip**
  (`_glimpse_pace`: his pace towards the crater eases to nothing over the
  last 2.5 m before it; any other way, his own pace). If he got to the
  crater without the glimpse, it's said over the first sight of the bowl.
  (Its recording came in on 2 December: see "Gary's two files of 2
  December" below.)
- **Music for the quiet after** (`after_music`): `Music.stinger(
  "white_sky_after", false)` at the book's shutting. Nothing until Gary had
  made it (about 12 s; its prompt was on Still to Make): it plays through
  her going and the white into first light. (In since 2 December: below.)

`tests/white_sky_test.gd` checks: the Last Page signed by being held, a page
came down and lies in the snow, the mark is on his hand, her line was said
(walked normally and with `hurry`); stills `sign_*`, `fin_leaf_*`, `dawn_*`,
`sent_*`. `tests/white_sky_look.tscn -- <dir> first` draws first light alone,
him left standing.

### Gary's three yeses of 1 December (the sky tears at a place, Bram looks at his mark, his mark answers the boy's)

Gary, 1 December, 00:45, to three of the four suggestions made after the
night's build: "1 yes 2 yes 3 yes". (The fourth, the signed page found in
the chest twenty years on, wasn't taken.)

- **The sky tears at a place on the walk, not at a time** (`TEAR_AT`,
  `WhiteSky._open`). It tore when Morrowen's first line had ended, thirteen
  and a half seconds in. A man who walked from the first second was at the
  crater's lip by then: the sky opened over the bowl, and the hooded figure
  in the snow, 22.5 m out, was never seen (nor, since the night before, her
  second line over it). Now it tears as he comes within `TEAR_AT` (24 m) of
  the crater, her line going on over it; standing, at her line's end as
  before. The tear's own three seconds bring him to the glimpse.
  - **Her two lines can't overlap**, so the second (`SENT_SAY`) waits for
    the first to end and a breath after it (`SENT_GAP`); the hooded figure
    stays on past its own hold only for a line that has begun
    (`_sent_saying`). For the man who never stops, the order is: her first
    line begins, the sky tears under it, the figure is seen under it and
    goes, he comes to the lip, and her second line is said over the first
    sight of the bowl ("what fell that night", on the child). For one who
    stands and listens, it's as it was the night before: her second line
    over the figure.
  - `tests/white_sky_test.tscn -- <dir> 4 hurry listen`: walks from the
    first frame with her first line heard out, not tapped past (the test
    taps every line after 1.6 s otherwise, which ends it early and tears
    the sky by the clock). It fails if the sky didn't tear for where he was
    or the figure wasn't glimpsed.
- **He turns his hand over and looks at the mark** (`look_at_mark`,
  `_signed_begin`, `_signed_step`, `_look_over`; `LOOK_*`). First light was
  a picture of his hand hanging at his side with its palm turned in. Now,
  as the white lifts, he brings his right hand up in front of him palm up,
  the hand that held the page (`LOOK_UP`: his arm's reach to a mark carried
  in front of his ribs, `Figure3D.carry`, `_reach`, his elbow's hint at his
  side); turns it over (`LOOK_TURN`: `palm_to` each frame, his palm round
  from up, in towards him, to down and a little away); and looks at the
  back of it while the mark's glow dies (`LOOK_HOLD`), his head down to it.
  Then his hand goes back to his side, his eyes go to the page ahead of
  him, and the picture comes down to it as before. The picture is from by
  his right eye, down on his hand, as he sees it (`LOOK_CAM`), his fingers
  away up the picture. Steered, his hand goes down at once.
  - **Where the camera looks is worked out, not asked of his bones**: a
    bone asked after between frames is where its clip has it (his hand at
    his side); the arm's reach is laid on only while the skeleton's being
    posed. The first try looked at his hip, his hand at the foot of the
    picture. `_look_k` follows the reach's own easing instead.
  - From over his shoulder behind him (the first place tried) his own
    upper arm was all there was to see.
- **His mark answers the boy's** (`_mark_answers`, `_answer_now`;
  `ANSWER_*`). In the last picture, behind him as he stands with the child
  and the light of the child's mark comes up round him, Morrowen says "He
  walked out of the Shardlands with the child in his coat, and the child's
  death in his own name." 4.2 s into that, as she comes to whose name it's
  in, the mark on his hand takes a coal's glow again, with a small lamp on
  the same bone that throws a little of it on his coat and the snow; holds;
  and dies back. His head goes to his hand for the length of it and back to
  the child. His palm is turned to the way he faces from the start of the
  picture, so the back of his hand is to the camera. If her line is tapped
  past before then, it answers as her line goes and the picture waits for
  it to come up before it closes to black (the first try came under the
  black). The child's light is cold; his is an ember's.

`tests/white_sky_test.gd` checks all three (stills `tear_*`, `dawn_*`,
`answer_*`); `tests/white_sky_look.tscn -- <dir> first` and `... out` draw
first light and the last picture.

### Gary's two files of 2 December (Morrowen's 0621, and his music for the quiet after)

Gary, 2 December, 00:46: two uploads with no words, the two things of his
left on Still to Make for the Night of the White Sky (he had ticked both).

- **Morrowen's line over the walk in, 0621** (`3623f822-0621.mp3`, 5.7 s,
  mono, 44.1 kHz; kept as `assets/audio/source/vo/0621.mp3`, the hex at
  the front of his file's name taken off first, as for 0620). Whisper
  (`faster-whisper`, small.en; pip, its model from Hugging Face) heard every
  word right: "He had been sent for what fell that night." 0.00 to 2.46 s,
  a pause of a second, "He was not the only one sent." 3.50 to 5.38 s: the
  pause his script's "[a pause; lower, a warning]" asked for. It came in
  quiet (about -30 LUFS): `vo_master.py --lines` lifted it 14.4 dB to
  -16.3 LUFS, -1.9 dBTP, as her other lines (-16.0 to -16.8); the room
  under the pause comes up to about -40 dB with it, as in two of her
  others, and the storm's wind is over it there. 5.51 s once trimmed
  (`assets/audio/vo/ashford/morrowen/ced0a123.ogg`); its reading time
  without it was 5.7 s, so nothing round it moves: said 1.9 s after the
  figure begins to form, its last word ends 7.4 s in and the line is up to
  7.8 s (`VoiceLines.TAIL`), inside the figure's longest stay
  (`GLIMPSE_FORM + GLIMPSE_HOLD + SENT_STAY_MAX`, 8.0 s), and the music's
  dip under the glimpse (9.6 s from the hush) covers it. `_say_passing`
  now returns its recording's length, kept as `sent_voice`, and the test
  fails if her words are shown without her voice (as `claim_voice` for
  0620). The voice sheet marks 0621 recorded (`tools/vo_sheet.py`).
- **His music for the quiet after, `white_sky_after`** (his
  `22bb30b4-white_sky_after.mp3`, 98.6 s, 48 kHz stereo, kept whole as
  `assets/audio/source/white_sky_after.mp3`; the game's cut is
  `assets/audio/music/white_sky_after.ogg`). AI Music Lab made seven
  phrases of 10 to 20 s, each opening on a deep stroke on D; nobody here
  can hear it, so each was read by its notes (the strongest peaks of each
  second) and its level band by band. The cut is his second phrase, 11.955
  to 27.0 s: 15.0 s, a quarter-second's swell into a deep bell-like stroke
  on D (D2 with its own A and D above: the open fifth), ringing away under
  her going and the white; the low D held under it; then five high struck
  notes, D5, A5, B-flat5 (the step up), G5, E5 (falling back), 7.5 to
  12.4 s in, which is when the white clears on his hand turning over and
  the picture goes down to the page; then a cosine fade from 13.2 s to
  silence at 15.0 s as the walk becomes his (the phrase after it begins at
  27.05 s, so the cut ends before it). Left at his level (-16.3 LUFS, peak
  -3.4 dBFS; `white_sky_end`, the climax before it, is -12.4): it's the
  quiet after. Ogg Vorbis q6, 44.1 kHz, as `sfx_master.py --music` makes.
  Not his last phrase (88 to 98.6 s, the piece's own ending into silence),
  though it ends on the open fifth by itself: its stroke is nearly all
  under 100 Hz (a sub-bass cluster), which a phone's speaker hardly gives,
  and it has no high notes.
  - **How it falls on the scene** (from the book's shutting, by the
    constants): her going ends 3.4 s in (`END_SHUT`, `END_RISE`,
    `END_AFTER`), the white is whole at 4.9 s, the walk out begins under it
    at 5.2 s and it clears by 7.2 s (`OUT_WHITE`), his hand is up and
    turned by 7.2 s and held to 8.9 s, the picture is on the page to 11.7 s
    and back with him by 13.8 s. `Music.stop` at the white leaves a piece
    playing alone; the next `Music.play` fades it out (`_solo_out`), so a
    man who walks straight out to the end of the walk only shortens its
    tail.
  - **What was run** (this session had no import cache, and a whole import
    here goes at about 7 files a minute: hours for the textures and
    models): the three new files imported on their own in a copy of
    `project.godot`, Godot 4.7.2 (their `.import` files are those);
    `white_sky.gd` and `white_sky_test.gd` compiled with the game's
    autoloads; `Music.has("white_sky_after")` true and its stream 15.04 s;
    `VoiceLines.file_for` finds `ced0a123.ogg` for `SENT_SAY` and `play`
    gives 5.86 s. The night's play-through (`tests/white_sky_test`) wasn't
    run: run it where the import cache is.

### Gary's two yeses of 2 December (the wind kept down under his music, the five notes once more)

Gary, 2 December, 01:14, to two of the three suggestions made after his
files went in: "1 yes 3 yes add to game". (The second, the snow settling
with the music, wasn't taken.)

- **The wind waits for his music** (`after_wind_held`, `after_wind_rose`).
  The walk out brought the wind up from the hush (-32 dB) to -27 over
  1.5 s as the white began to clear, just as the piece's five high notes
  came. Now, while `white_sky_after` is playing, it stays at
  `WIND_HUSH_DB` and rises to `OUT_WIND_DB` (-27) over `AFTER_WIND_RISE`
  (2.4 s) from the moment the piece begins its fade (`AFTER_FADE`, 1.8 s
  before its end): about 13 s after the book shuts, as the walk becomes
  his. It's timed by where the piece has got to (`Music.stinger_left`, new:
  what's left of the piece playing on its own, -1 when it isn't, or on the
  web), on a timer that ignores the clock's slowing, so a slow motion before
  it can't put it out of step. First light has calmed the storm by then
  (`_calm`: no gusts on the walk out), so nothing else moves the wind until
  the walk is over; the rise is let go if it is (`_roam`). Without the
  piece, as before. **Headless, a piece's place never moves** (no sound
  device: `get_playback_position` stays 0), so there the wind comes up 13 s
  into the walk out instead.
- **The five notes once more** (`MOTIF`, `motif_played`): as his mark
  answers the boy's (`_answer_now`), `Music.stinger("white_sky_motif",
  false)`. `assets/audio/music/white_sky_motif.ogg` is cut from the same
  phrase of his piece (19.49 to 26.9 s of `audio/source/white_sky_after.mp3`:
  D, A, B-flat, G, E, from 19.51, 20.5, 21.85, 23.25 and 24.24 s), a
  gentle high-pass at 260 Hz thinning the drone under them so it isn't the
  whole piece again, faded over its last 1.5 s: 7.4 s at its own soft level
  (-26 LUFS, peak -10 dBFS; nothing was added: it came out of the piece at
  -25.7). It plays alone under Morrowen's line and rings into the black; the
  title's music (`Music.play`, after her last two lines) would fade it if it
  were still sounding.

`tests/white_sky_test.gd` prints both, and fails if his mark answered with
the motif there and it wasn't begun. Run here: the scripts compile with the
autoloads; `Music.stinger_left` is -1 before a piece and for another one,
and the motif plays (7.41 s). Not the night's play-through (no import
cache: see above).

### Gary's "4 yes" of 2 December (Bram's five notes as the hero wakes)

Gary, 2 December, 01:19, to the suggestion made after the two yeses: "The
five notes a third time, very faintly, when the boy wakes in the attic
twenty years on with his own mark."

- As the hero's hand comes to his neck where the mark was
  (`AshfordP1._hand_to_neck`, `NECK_MOTIF_AT` 0.8 of its 0.7 s up), the same
  `white_sky_motif` that played as Bram's mark answered the child's, very
  faint: `Music.faint` (new) plays a piece on its own player, `under_db`
  (3 dB) under the music's level, and dips the music `dip_db` (6 dB) for its
  length; it takes nothing from a stinger and makes no music make way. The
  file is already soft (-26 LUFS against the music's -12 to -16). By then
  the child's tune of the waking (6.7 s, from the first picture of the mark)
  is all but over and the attic's music has come up under the drawing back
  (`Music.play(w.music, 5.0)` at `MARK_WAKE_HOLD`).
- `AshfordP1.neck_motif` counts it; `tests/mark_wake_test` prints it and
  fails if the hand went to his neck with the motif there and it wasn't
  begun. Run here: the scripts compile; `Music.faint` over `menu_theme`
  plays at the level less 3 dB and the music went down 6 dB under it. Not
  the attic's play-through (no import cache).

### Gary's nine notes of 2 December (the hooded figure walked through, old Bram's hands, his name after "The child is owed.", the hand with the mark, cards left in the air, Morrowen's last line, a quicker rise from bed)

Gary, 2 December, 11:38, from a play-through on his Mac: nine notes in one
message. Two were questions (a way of playing the game through that finds
these for him: "Playing it through to find them", below; a review of the
Shardlands opening: given in the chat, its suggestions waiting for his yes).
The other seven are built.

- **The hooded figure can't be walked through** (`WhiteSky._figure_pace`,
  `_roam_step`; `FIGURE_KEEP` 3.4 m, `FIGURE_SLOW`, `FIGURE_WALL` 2.6 m;
  `figure_off` false is the before). His "you can now walk through shadow
  hunter before he disappears" is the glimpse on the walk in: since 30
  November it stands three seconds longer, for Morrowen's line, which is
  time enough to walk the twelve metres to it, and nothing kept him off it
  (the walk out's `HUNTER_KEEP` only ever counted there). Now his pace
  towards it dies away over the last three metres before 3.4 m from it,
  the more the straighter at it he's headed: he comes to a stand a few
  steps off, it watches him, and it's gone. Across its front or away from
  it, his own pace. Behind that, a wall at 2.6 m for a way past it.
  - The test never tried it: it only ever walked on up the way. Now, the
    moment the figure is seen, `tests/white_sky_test.gd` sends him straight
    at it (a tap on the snow at its feet, every frame, until it's gone) and
    fails if he gets inside its wall; then back to the crater by a tap
    there (turned to the figure, "up" was no longer the way in: the first
    run walked off across the Shardlands for ever). Run both ways: 3.84 m
    from it at the nearest now; 0.10 m with `walkthrough` (the before, and
    the test fails). `nofigure` walks on past, as it did.
- **Old Bram's hands as he walks** (`Figure3D.HandEase`, `_ease_hand`,
  `_ease_wanted`; `HAND_EASE`, `EASE_*`; `hand_ease` false is the before).
  Looked at in stills of his walk (`tests/bram_walk_peek.tscn`, new: eight
  moments of a stride from the front, the side and behind, with his hands'
  numbers): his walking clip swings his forearms out from his sides, and
  on the end of each his hand was cocked out again at the wrist (7 to 19
  degrees off his forearm's line), its palm to the back, its fingers spread
  and half hooked. Stood still he's right; the walk's arms don't suit the
  hands. So while he walks, each hand that's doing nothing else is laid
  along his forearm's own line (bent 1 to 3 degrees now), its palm turned
  in to his leg and a little back, the turn shared with the forearm as any
  turn of a hand is (`_natural_wrist`), and its fingers let fall into a
  loose curl (`_curl_fingers`, below). Eased in and out over 0.3 s as he
  sets off and stops. Not a hand that's reaching, turned, holding or
  gripping, or with a thing fixed to it; not sitting, lying, or in a clip
  of his own. Only `bram` is on the list. His arms' own swing is the
  clip's still: a new walking clip is the rest of the answer, and is his
  to make if he wants it.
- **"The child is owed." before his name** (`WhiteSky._ask_move`,
  `_hunter_claims`, `_before_summon_clip`; `claim_before_sign` false is the
  before). I read "Brand name needs to probably come after shard hunter
  said the bits about the child is owed" as Bram's name, the signing: it
  was Morrowen's price, his name written, then the figure's line; he
  signed and was then told what he'd signed for. Now, in the same hush:
  Morrowen says what the page costs; the picture cuts across the Circle
  and the figure says the child is owed; back behind him, the film's bars
  come off, his hand comes up and the page is held down and signed; then
  the storm, "You'll not have him.", "Write it in my name, then." and the
  calling, as before. The bars stay on from the last blow through both
  lines now. The test fails if his name was begun before it had spoken.
- **His hand, when the mark is looked at** (`WhiteSky._look_palm`,
  `LOOK_ROLL`, `LOOK_FOREARM`, `LOOK_CURL`; `Figure3D.curl`,
  `_curl_fingers`, `CURL`, `CURL_TOGETHER`; `old_look` true is the before).
  "When we see the mark on Bram's hand it's deformed". The mark was looked
  at first: drawn on its own it's as designed, and aimed straight down the
  camera it's the same shape as in the game, 3 degrees off square. It was
  his hand. Its fingers stood out stiff and spread, as his standing clip
  has them; it was asked to come up palm flat to the sky, which his wrist
  can't do from there, so it came up edge on to the camera, a flipper with
  a thumb; and turned over it was held level on a rising forearm.
  Now his fingers fall into a hand's loose curl as it comes up (each bent
  at its three joints, the little finger most, and drawn in beside the
  middle one); it comes up palm in and up to him, as far round as a
  forearm rolls (110 degrees short of where it ends), the mark's glow
  seen on the back of it as it comes; and turned over it lies on along
  his forearm, only rolled about it until the back of it faces the camera
  (3 degrees off, was 13).
  `tests/white_sky_look.tscn -- <dir> first handonly` draws it and prints
  those numbers.
- **Cards still in the air at first light, and the child's is one of them**
  (`WhiteSky._last_rain_begins`, `_drop_card(last)`, `LAST_RAIN_*`;
  `_card_in_small_hand`, `MOTE_FAR*`; `last_rain` and `mote_from_afar`
  false are the before). "The card the baby catches just appears out of
  nowhere think we need to have after the battle there are still cards
  floating around just less of them and one ends up in the baby's hand".
  First light had an empty sky, and the one card was made a step over his
  shoulder. Now the last of the night's Sigils are still coming down as
  the white lifts: one every 2.2 to 3.6 s (the night's was every 0.5 to
  1.1), at half the night's pace and near straight down, no lightning with
  them, four already part of the way down on the first frame; about three
  in the air at a time where the night had seven or eight. The child's is
  first seen 3 m higher and 3.4 m further on than it used to begin, just
  over the top of the walk's own picture, with a ribbon behind it like the
  others; it comes down to them over 3.4 s, slowing all the way, the
  picture starting in over his shoulder as it nears, and goes on into the
  small hand as before. The small hand's part is 3.4 s longer.
- **Morrowen's last line** (`WhiteSky.DEBT_DUE`): "Twenty years later, the
  Age came to its end... and this debt came due." His words: "every
  borrowed death came due" read as everyone with a borrowed death dying at
  once. **Its recording, 0006, was of the old words**: taken out of the
  game (`b2e3e083.ogg`; his file is still in `assets/audio/source/vo`),
  and until he records the new one the line shows without her voice and
  waits for a tap. Its id is `3da26519`; the sheet has it (`vo_sheet.py`),
  and Still to Make has the line written for ElevenLabs.
- **Getting out of bed** (`AshfordP1.RISE_PACES`, `RISE_EDGE_PACE`,
  `RISE_STIR`, `BLANKET_SECS`, `STRETCH_SECS`, `RISE_STEP`,
  `RISE_ARMS_SECS`). "Getting out of bed takes a while make it quicker".
  The getting up is about 7 s where it was 10: the clip itself 3.2 s, was
  4.7, and the walk is the player's 15.8 s after the attic's first picture,
  was 18.8 (`tests/mark_wake_test.tscn` prints both, run before and after).
  Every movement of 19 November's is kept, in the same order; what's gone
  is the waiting between them: he stirs after 0.7 s (1.2), sits up and
  brings his legs round in a second and a half (it was two), sits on the
  edge two thirds of a second (it was a second and a half), stands in under
  a second, takes his step on from the bed at 1.1 m/s (0.8), and stretches
  for 1.7 s (2.5). **The first 8.7 s of those 15.8 are his waking on the
  mark and his hand going to his neck**, which weren't touched: if "a
  while" was those too, they're the next thing to shorten, and the child's
  tune and Bram's five notes are timed to them.

#### Playing it through to find them

His question: "Is there anyway you can play through the game or fine
something that can play through the game and look for these errors as every
time I play through there are new ones". What there is, and why it missed
today's:

- **What plays it now.** `tools/play_all_looks.sh` plays the Prologue and
  Chapter 1 by script with a still on every line; the body check
  (`tests/body_check.gd`) watches every figure for twisted joints,
  stretched skin, and hands or bodies inside things. Both do what a
  careful player does and nothing else, and neither judges how a thing
  looks in motion or whether a moment makes sense.
- **Why each of today's got past.** The hooded figure: the script never
  walks at anything. Old Bram's hands and the hand with the mark: both are
  the clip's and the model's own poses, which the body check leaves alone
  on purpose (it's for what the staging does to a body), and nobody had
  looked at old Bram's walk frame by frame. The card from nowhere, the
  order of the name and the line, the last line's sense, the bed's
  length: none is a fault a rule can find; they're a viewer's judgement.
- **Added today.** The play-through now walks at the hooded figure
  (above); `tests/bram_walk_peek.tscn -- <dir> <tag> model=<name>` puts any
  character's walk on a sheet to be looked at.
- **Suggested to Gary, for his yes** (in the chat): a "mischief" pass over
  every stretch where the player has the controls (walk at every person
  and every solid thing, try to leave by every side, stand and do nothing,
  tap everything but what's asked), failing on anything walked into or
  through; a walk-and-stand sheet for the whole cast, looked at by Claude
  whenever a model or clip changes; and every cutscene drawn as a strip of
  frames, a few a second, and read through as a viewer would. And people:
  the five-player test is already on Still to Make, and a paid Apple
  developer account would put the game on TestFlight for testers.
- No program plays an unreleased game and reports what looks wrong the way
  a person does; these three would catch the kinds he has been finding,
  not everything.

#### What was run

This machine had no import cache (a whole import takes hours here). The
Mac build's own imported files were used instead: the `mac` release's
`.pck` unpacked (its `.godot/imported`, class cache and uid cache put in
the project's `.godot`; a few lines of Python read the pack, format 4), so
the game ran here as built at `d3859f6` with no import. Worth doing again:
six minutes, not hours. (`godot --script` leaves the autoloads out, so a
script run that way sees every `static var` at its type's default, `false`
for `Figure3D.wrist_natural`; the new peek is a scene for that reason.)

### Gary's answers of 2 December, 17:26 (the hooded figure's god, Ashford burning, Dask's oath)

"1 new god - who is trying to get in Solmaris good graces 2 ashford does burn
now when the sky breaks open which youll see once i finish the video 3 yes 4
not yet 5 not yet".

- **1. A new god** serves as the hooded figure's master: one trying to get
  into Solmaris's good graces. Claude's design, for Gary's yes, is in
  `docs/script/bram_debt.md` ("The hooded figure's god") and the writers'
  notes: **Vharos, the Upturned Crown** (the name proposed), of the Void (the
  one divine element with no god, and Astral's opposite: Kaethis's), with no
  Seat and no bloc, who sent his collector for the child as a gift for
  Solmaris. The mark on the hunter's cards is his sign (`WhiteSky.master_mark`:
  only its comment changed). Like Kaethis before Gary's yes, he isn't in
  `Lore.GODS` yet.
- **2. Ashford burns** when the sky breaks open at midnight, in Gary's film
  of it, still to come; Solmaris's "I watched your village burn" stands (the
  note below that called it a mismatch was wrong). The script says so; the
  game is unchanged until the film comes.
- **3. Dask's oath on the road** (`Thornwood._oath`): from under the
  boughs, back down the road the way Bram and the hero came (1.8 m up, 7.4 m
  off), not 9 m up in the canopy, where the leaves hid two thirds of the
  picture. (Up the road past Dask, and higher or to either side, the boughs
  hang into it: tried and looked at in the road's strips.)
- 4 and 5 (the side stories played misbehaving, Chapter 1's strips): not
  yet.

### Gary's 0622, and his "2 yes 3 yes" (Chapter 1 played misbehaving, every Prologue cutscene read as strips; 2 December, evening)

Gary, 15:23: "2 yes 3 yes 4 did we not decide what god was against if not
looking at the story which god would fit best one we have already or a new
one we need to create?", and his recording of Morrowen's errand line.

- **0622 in.** `1ca132d1-0622.mp3` (8.7 s; whisper hears the line word for
  word), kept as `assets/audio/source/vo/0622.mp3`, levelled by
  `vo_master.py --lines` into `assets/audio/vo/ashford/morrowen/35845bfc.ogg`
  (+15.4 dB to -16.6 LUFS). Its `.import` is written by hand from a
  sibling's (no import here: the cache has no `.md5` files, so an import
  would redo everything; the builds import it themselves). `white_sky_test`:
  said, in her own voice, 8.72 s. The sheet: 37 recorded, 585 to record.
- **2. Chapter 1, misbehaving.** The round is its own node now,
  `tests/mischief.gd` (loaded by path, no class name), for any
  play-through: stand still, walk at the nearest people and solid things,
  off four ways; fails on walking into someone or through anything solid,
  or a body that stops at nothing; a film or talk set going ends the round
  and the story is left to it. `solhaven_test.tscn -- <dir> mischief` plays
  one on arrival and before every talk (before Wren's chase, nothing north
  of the fountain, which would start the chase ahead of the talks): 14
  rounds, 148 things walked at, PASS.
  - **It found**: the player walked straight through the crowd round Fen
    in the square (their middles 0.05 to 0.2 m apart). Solhaven's extras
    were bare figures with nothing to stop the player. `SolhavenSide._extra`
    now gives each one `AshfordLife.solid` (0.28 m, a child's 0.21), as
    Ashford's extras have had since 8 November. Side stories
    (`side_quests_test`) and the duels (`solhaven_duels_test`) still pass.
  - And, from the side stories' run: `Figure3D._look_round` handed someone
    already gone from the scene to `_still_there` (typed `Figure3D`: a
    script error); now checked as valid first.
- **3. Every Prologue cutscene as strips.** `film_test` with `<n> keys
  only` (a still at every line and every 50 frames) for midnight, the
  awakening, dawn, That Day, the Reckoning, the look back, the shelter, the
  morning, the road and the ridge, then `tools/strips.py`; one at a time
  (three at once ran this machine out of memory). Read through; mended:
  - **Midnight**, Corin's shaking hands after "I'm all right": the shot was
    set before his hands came up, on where his right hand hung: his hips,
    no face. Now his face and hands, 2.1 m off, once the pose is in.
  - **The awakening**, "The inn was a lie...": the lens was in the hero's
    hair (black strands down the left); now 0.85 m behind him, not 0.5.
    "We're out of time": his head was over Bram's face; now from beside
    the pair, square to the line between their faces.
  - **The look back**: while he has the walk, the camera looked at his
    middle from just behind, so his head was out of the top. `walk_room`
    takes a room's `look_off` now; the hill's looks past his head, 4 m down
    the hill. And the shot over his shoulder is over his other one, away
    from Bram, who stood beside the lens as a blur down the right.
  - **The shelter**: as Bram sets out the four boxes (three lines) and on
    "That one.", his head was out of the top; `_boxes_and_bram` frames his
    face with the boxes.
  - Left as they are, for Gary: as Dask's duel begins on the road the first
    shot looks down through the treetops, which hide two thirds of it.

**4, the god** (answered in the chat, nothing changed): not decided. 30
November settled only that the hooded figure serves another god, one who
wants the child stopped, and that which god stays unsaid until late.
Claude's suggestion, for Gary's choice: Solmaris (her own lines in Chapter
1 already give her the motive: "Something I have spent two thousand years
making sure nobody found."), or a new god, the one she took the throne
from.

### Gary's yeses of 2 December, afternoon (Bram's last errand, "It gathers interest" at Tam's fall, the master's mark, and the game playing itself)

Gary, 13:47, to the six suggestions after his nine notes: "1 yes 2 yes 3yes
4 yes 5 i need to check 6 i need to check and update the script so its
current". 5 (old Bram's walk) and 6 (the attic's rise from bed) are his to
look at; nothing was changed for them.

- **1. The game plays itself, misbehaving.**
  - **`p1_v7_test` mended at the mirror.** A Use node arms 300 ms of
    wall-clock time after it's shown (`AshfordP1`, `_armed`); headless, the
    test got there first and its one tap was ignored. `_use` now waits out
    400 ms of wall time, then taps up to 12 times, 0.8 s apart, until the
    thing is used. The whole Prologue plays again: "P1 V7 TEST: ok", about
    30 s headless.
  - **The mischief pass**, `p1_v7_test.tscn -- <dir> mischief` and
    `white_sky_test.tscn -- <dir> ... mischief`. In the Prologue, before
    every conversation, a round where the player has the controls: stand
    still 6 s (`MIS_IDLE`; fails if nothing says what to do next: no
    objective, way arrow or marker), walk for up to 5 s (`MIS_WALK`) at
    each of the 6 nearest people and 8 nearest solid things within 12 m,
    and off 30 m in four directions outdoors, put back where the round
    began after each; it fails on walking into a person (middles nearer
    than `MIS_PERSON`, 0.42 m) or through anything solid (walls included
    while steering). In the White Sky, 6 things walked at on the walk in
    and 6 on the walk out, steered back by tap after each, failing if Bram
    ever ends up inside the ice. Both pass: the Prologue in about 25 s, the
    White Sky with 16 things walked at.
  - **The bug it found** (fixed): after Corin's scene on the mill-race
    wall, the hero walked through houses, crates and posts for the rest of
    the evening. `sit_down` turns the player's collision off
    (`_solid(false)`) and nothing turned it back on; `controls_on` now
    does, unless he's still sitting.
  - **Walk sheets**: `tools/cast_sheets.sh <dir> [models]` runs
    `bram_walk_peek` for each model (by default the 24 who walk as Player A
    plays it), then `tools/cast_sheets.py` lays out one sheet each,
    `<dir>/sheets/<model>.png`: standing, and four moments of a stride from
    the front, the side and behind. Two to three minutes a model here.
    First look: Player A, Bram in his apron, Corin, his mam, Tam, Tilly,
    Ned and Nell walk cleanly (Corin's mam's skirt parts a little at the
    front mid-stride; Nell's walk is barely a step, from the side). **Old
    Bram in his coat** (`bram_coat`) still holds his arms out wide from his
    body with his hands flat (Gary's to check, his 5), and **Hob** walks
    the same way, hands flat and held out.
  - **Strips**: `tools/strips.py <dir> [--match f]` lays a play-through's
    stills out as pages of frames, `<dir>/strips/page_01.png` and on
    (film_test's `every_n` frames, p1_v7_test's `every=`, white_sky_test's
    `every_s`).
  - **The hooded figure's cards close to**: `tests/hunter_cards_peek.tscn --
    <dir> [plain]`.
- **2. Bram's last errand** (`WhiteSky.ERRAND_SAY`, `_say_errand`):
  Morrowen, "It was the last thing asked of him. Bring the child out of the
  Shardlands, and his own name would come out of my book.", over the first
  sight of the child in the bowl, once "He was not the only one sent." is
  done and 0.5 s (`ERRAND_GAP`) has passed. It waits for nothing; the
  pick-up prompt waits for it. 0622 on the voice sheet (added at the end,
  so no number moved), to record. `errand_line` false leaves it out.
- **3. "It gathers interest" at Tam's fall** (`AshfordNight._tam_paid`,
  `interest_here`): after Krell's "The debt is settled.", the picture
  drifts slowly past Nell's shoulder to Tam on the grass (7.5 s), 0.6 s
  (`INTEREST_BEFORE`), Morrowen's line in her recording as it is (0005: its
  "But" now answers Krell), 1 s (`INTEREST_AFTER`), and back to Krell for
  her second line. Where Gary's film of Tam's hand plays (`tams_hand`), its
  last shot runs 19 s, not 13: Krell at 0.4 s, Morrowen at 7.0, Krell
  again at 13.0. The end of the memory loses it (`WhiteSky.interest_at_end`
  false): "He walked out of the Shardlands..." then, after the breath,
  "Twenty years later...". `vo_sheet.py`'s new `MOVED` notes where 0005 is
  said now. Tried and dropped: cutting "But" off the recording (cuts at
  0.225, 0.235 and 0.245 s all left "But a" or "The borrowed").
  **The shot over him, mended the same afternoon**: the strips of the
  Reckoning showed its first place (fixed, behind Nell) with a villager's
  bare arm filling a third of the frame. `_tam_cam` now takes the first
  bearing round Tam (`INTEREST_BEARINGS`, from Nell's side) whose line to
  the middle of him (where he stood to his head, `Cine.head`) passes nobody
  standing by less than 0.55 m (`INTEREST_CLEAR`) and no house, 3.8 m off
  and 1.3 m up, 1.5 m clear of Nell; it looks a little below his middle so
  his face sits above the words. `film_test` prints where it looked from
  and the nearest anyone stood to its line (1.07 m in the Reckoning).
- **4. The master's mark on the hunter's cards** (`WhiteSky.master_mark`,
  `MASTER_MARK`, `MASTER_JEWELS`, `MASTER_RING`; `mark_hunter_cards`): an
  upside-down crown, its band at the top and three points hanging from it
  with a jewel on each tip, a small ring above, drawn into a 128 px
  texture. The card shader (`mark_tex`, a per-card `mark_k`) lights it cold
  on the face, where dark ink didn't show, and burns it dark with a cold
  halo on the back; `Hunter.raise_cards` sets it on every card. Its first
  drawing read as a W and was redrawn. Nothing is said of it, and whose
  god's sign it is Gary hasn't said yet.
- **"Update the script so it's current."** The Master Script v7 Claude doc
  had fallen a month behind `docs/script/v7_prologue.md`. Its text is now
  the file's, sent a section at a time (the old text is in the doc's
  history). The file itself gained, in the White Sky's scene text, the
  changes of 30 November to 2 December it lacked (the walk from the first
  moment, "He was not the only one sent.", the page left, the mark on
  Bram's hand, the music after) and a change note for them.

Checked: `p1_v7_test` plain and with mischief ("P1 V7 TEST: ok");
`white_sky_test` with mischief (PASS: the figure kept 3.8 m off, the
hunter's line before the name, the errand line said, Bram never inside the
ice); `film_test` reckoning (Morrowen's line said over Tam);
`mark_wake_test` (PASS); the hooded figure's cards seen close to from
Bram's side, far off and from behind; the cast's walk sheets read by eye.

### Gary's six notes of 2 December, evening (the stand-off quicker and harder, the duel seen whole, his page in his hand, the child keeps its card, Bram's arms by his sides, the mark in bed)

Gary, 17:38: "Shard hunter takes a while to appear then a while before the
battle starts make both faster - make it all more dramatic and excited like
the player was watching a Pokémon battle on tv - do you think it would be good
to have Bram call out the moves or not?"; "Battle thing we need a more zoomed
out few so I he player can actually understand what's happening"; "Rather then
having the paper on the ground after the battle have the card he used to
summon turn into the paper in his hand with his name on it and him put it
away"; "Then have the card stay in the baby's hand as Bram walks away"; "Bram
still walks with his hands out rather then by his side"; "When we see the mark
on players neck in bed it still moves to a different spot". All six built; the
question (Bram calling the moves) answered in the chat, nothing built for it.

- **The stand-off, quicker and harder** (`WhiteSky.brisk`, `_bk`; every
  `*_B` constant beside the one it shortens; false is the before). Nothing
  cut, every beat quicker: the child in his coat to the hooded figure seen in
  the lightning 6.4 s (was 11.2: `HUSH_*_B`, `TUCK_WAIT_B`, `RIM_*_B`,
  `RIM_FLASH_DARK` untouched), and from there to the duel beginning 21.8 s
  (was 33.2: its forming and walk to the edge, `DEMAND_*_B`, the pack's eyes
  one every 0.1 s, the cards and the Circle `LEAD_*_B`, the white, the flashes
  of the fight `FLASH_SLOW_B` 0.8 and `FLASH_GAP_B`, the caption
  `LATER_SECS_B` 2.5, the duel's opening shot `DUEL_OPEN_SECS_B` 2.2). The
  hunter's first turn now comes 85.1 s into the memory (99.3). Harder: a crash
  zoom on it as the lightning shows it (`RIM_ZOOM_FROM` 40 to `RIM_LENS` in
  `RIM_ZOOM_SECS`, `rim_zoomed`), a shake in the snow's camera
  (`_cam_shake`, `CAM_SHAKE_DIE`, in `_apply_cam`), a push in on his back for
  "Not this one." (`NOT_THIS_PUSH`), and the Circle closing as a battle starts
  (`_circle_closes`: a flash off the snow, a shake, the duel's own opening
  sting `duel_start`, the ring flaring, the phone's knock; `circle_closed`).
  `_drift` now takes the camera from any drift already running (`_drift_n`).
- **The duel seen whole** (`WhiteSky.wide_view`; `BATTLE_WIDE`,
  `BATTLE_WIDE_L`, `ASK_WIDE`, `_battle_wide`, `_wide_after`,
  `_gather_from_wide`, `WIDE_AFTER_HIT`, `TURN_HOLD_W`, `GATHER_LENS`,
  `GATHER_ZOOM`; false is the before). The stills showed the choosing from
  straight behind him down the Circle's middle (each of his Totems in front of
  the hound across from it, the Loomwarden over the Warg), and the film
  between close shots one after another, the Warg's gathering so close it was
  all fur. Now a battle's wide, high and round to his right, three-quarters
  on: both rows on a slant, every hound seen between his Totems, him low on
  the left, the hunter up on the right (worked out with a projection of the
  field's places first, then rendered). Every turn begins on it, the picture
  comes back to it a second after a blow lands and after a Totem breaks, the
  idle wide is it, the choosing is from it with everything lifted clear of his
  hand of cards, and a hound gathering for a blow is seen from it with the lens
  closing hard on that hound (who's striking at whom, then the strike's own
  shots). His own Totems gather seen from behind them across at what they go
  for. `wides_taken`, `gathers_from_wide` for the tests.
- **His page in his hand** (`WhiteSky.page_in_hand`, `_make_held_page`,
  `_page_begin`, `_page_to_coat`, `_page_away`, `_page_xf`, `_on_page`,
  `PAGE_*`; `NameSign.leaf(size, held)`; false is the page in the snow). No
  page falls as Orlanthe goes (`_leaf_falls` not started) and none lies in the
  snow. As the white lifts his hand comes up and turns over as on 1 December
  (the mark on its back, still glowing), and held out from his fingers is the
  Last Page's own card, face up to him; its light comes up white and it opens
  into a page of her book with his name across it, which dies to ink with the
  mark; then his hand goes down to his coat's pocket at his right hip and the
  page goes in, as the picture draws back behind him. Three rounds of
  stills to get there: lying on his palm the card was edge on to his eye (his
  palm is 70 degrees off it); held from the end of his turned-over hand it
  faces him; the first page was burned white by its own lamp (`PAGE_FLARE`,
  `PAGE_LIT` now), and his name stood at its foot under his fingers (the held
  page has it higher, `held`); the pocket up under his collar (the child's
  card's) put his hand at his face seen from behind, so it's at his hip.
  `page_carded`, `page_opened`, `page_stowed`.
- **The child keeps its card** (`WhiteSky.child_keeps_card`, `_keep_card`,
  `KEEP_RISE`, `KEEP_HEAT`, `card_kept`; false: he takes it into his coat, as
  since 18 November). After "Come on then, Sprout." the white goes out of it,
  the small fist settles a little lower with it, and it's held up in front of
  his shoulder all the way out.
- **Bram's arms by his sides** (`Figure3D.arm_ease`, `ARM_EASE`,
  `ARM_OUT_MAX`, `FORE_OUT_MAX`, `FORE_IN_MAX`, `ARM_TURN_MAX`, `_ease_arm`,
  `_turn_global`; in `HandEase`; `bram` and now `bram_coat` on `HAND_EASE`
  too). Measured (`tests/bram_walk_peek.tscn`, which now prints each arm's
  angle out from his side): his walking clip carries his upper arms 12 to 20
  degrees out through the whole stride and swings his forearms out again,
  so his wrists went by 5 to 10 cm outside his shoulders (young Bram's coat
  model, on the same clip, 13 to 17). Now each free arm's upper arm is drawn
  in to 8 degrees (its swing forward and back kept) and its forearm turned in
  about the upper arm's own line (a shoulder's turn, not a sideways bend at
  the elbow) to between 4 in and 3 out: wrists 2 to 5 cm outside the shoulder.
  A first try at 6 and 2 brought his hands across the front of his apron and
  its pouch; hence `FORE_IN_MAX`. `noarms` on the peek is the before.
- **The mark in bed** (`AshfordP1.settle_mark`, `mark_out_first`,
  `MARK_OUT_*`, `MARK_DEPTH_AT`). Found by measuring the mark against the
  waking's fixed camera (`tests/mark_wake_test`: `_wander`): it jumped 2.2 cm
  in the first tenth of a second, 7% of the screen. The mark is made the first
  time it's asked for, in `_wake_on_the_mark`, on a bone attachment, and an
  attachment isn't where its bone is until the skeleton's next pass: the
  picture was framed on where his neck would be stood up, the mark then went
  to his neck as he lies, and as the child's mark let go his own was seen
  somewhere else. Now two frames under the black for it to settle first: it
  moves 0.3 cm (his breathing) where it moved 2.4. And it goes out while the
  picture is still square on to it, its depth test back early in the way back,
  so it can't be drawn over his jaw as the camera swings round (measured: 6
  degrees off its face at the most while seen through, was 12). Tried and
  dropped: working out where the mark lies on the skin piece by its own
  weights (`_lay_on_skin`) came out a constant 2 cm off what's drawn, and
  framing on the disc in a still put the glow on the mark exactly, so the disc
  was right and the timing wrong. `BoneAttachment3D.on_skeleton_update()`
  alone didn't settle it either.

#### Bram calling the moves (his question)

Answered in the chat: yes, but short: the Totem's name and one word, low and
hard ("Scrivener. Hold." / "Hour. Now."), not the move's name shouted, which
in this scene (a man protecting a child in the dark, a hunter with no face)
would read as a cartoon against his "adult, never cheesy" rule. Each would be
a new line of Bram's for Gary to record in ElevenLabs. The hero calling his
moves in his own duels later is where the full Pokémon call belongs (a young
man, an audience, a rival who answers back).

#### What was run

The Mac build's imported files again (the `mac` release's `.pck`, 951 files
into `.godot`), no import. **Drawing here: use Forward+ on lavapipe, not the
compatibility renderer.** The Mac's textures are BPTC/S3TC; under
`opengl3`/`gl_compatibility` on llvmpipe every frame crawled (the duel at a
still a minute, the walk peek not one still in ten minutes), while
`VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json ... --rendering-driver vulkan
--rendering-method forward_plus` drew the walk peek's 25 stills in a minute
and a half. Ashford drawn (the attic) is killed for memory even with
`--phone` (7 GB): the mark in bed was measured headless, not drawn.
`tests/attic_peek.tscn ... woken` (new) wakes him on the mark without playing
the memory (`AshfordP1.test_no_snow`), for a machine that can draw Ashford.

- `white_sky_test` headless: PASS (it now checks his page and the kept card).
- `white_sky_look ... first` drawn three times (the page, above), `... out`.
- `white_sky_test ... 2.0 duel keys page` drawn to the second move (the wide).
- `bram_walk_peek` for `bram` and `bram_coat`, before and after, drawn.
- `mark_wake_test` headless, `oldmark` and now: FAIL before (wandered
  0.069), PASS after (0.010).

### Gary's "1 yes 2 no 3yes 4 yes" of 2 December, night (Bram calls his moves, the cast's arms, Bram's arms standing)

To the suggestions after his six notes of the evening. 2 (the page seen going
into his coat) is not wanted.

- **1. Bram calls his moves** (`WhiteSky.move_calls`, `SHOUT_HOUR`,
  `SHOUT_SERPENT`, `SHOUT_ATTACK`, `SHOUT_SECS`, in `_move_line`;
  `calls_said` for the tests; false is the before). The moment the card goes
  down: "Hour. Stand." (or "Serpent. Stand." if the Weft Serpent is the one
  picked), and as his Totem goes for the hound, "Break it."; then the move's
  own line as before. Low and hard, a command, not the move's name shouted
  (his question of the evening, answered in the chat). Kept as plain strings
  so they go on the end of the voice sheet (`tools/vo_sheet.py`, `LATE`):
  0623, 0624, 0625, written for ElevenLabs on Still to Make. Until his
  recordings are in each shows for `SHOUT_SECS` and goes.
- **3. The cast's arms** (`Figure3D.ARM_EASE`, now a limit in degrees by model;
  `HAND_EASE` has `hob` too). Every model's walk measured headless with
  `bram_walk_peek` (its numbers only, `noarms` for the before): nearly the
  whole cast walks with upper arms 15 to 25 degrees out (Tobin 34; Player A
  9, the least). Each is drawn in to what its build allows: 9 to 10 for slim
  folk and children, 11 broader, 12 Krell, 13 to 14 armour and heavy coats.
  Hob 10, and his hands eased as Bram's are (his clip's hands were flat and
  flapping as Bram's were). Player looks B, C and D and Dask (in Player B's
  body) are left alone, by Gary's rule of 25 November.
- **4. Bram's arms standing** (`ARM_STAND`, `_arm_wanted`, `_hand_free`,
  `arm_stand`; `HandEase.ka`). In his standing clip, doing nothing with his
  hands, not talking, sitting or lying: his upper arms drawn in from 15.5 to
  8 degrees, his wrists 2 cm outside his shoulders (were 6 to 8), eased in and
  out with the walk's so stopping doesn't jerk. Young Bram in his coat too.

`bram_walk_peek` gained `quick` (four moments, from the front),
`nostand`, and waits long enough at the standing shot for what's eased in
(run it with `--fixed-fps 30`).

### Gary's five notes of 2 December, night (the figure on the walk, the cry, the tune, the last line, the waking)

"Shard hunter should Disappear if Bram gets to close. Slowing Bram down looks
weird / Need half a second pause before morrowone says her line after we hear
the baby cry for first time / can we blend the music and the baby music better
rather then it just cutting one to the other / When morroween says last line
have camera zoom right back as Bram walks off / Players eyes are already open
when he is in bed - what if instead of sitting up slowly he jumps up in bed
with his neck burning". All five built.

- **The hooded figure on the walk in goes if he comes near it**
  (`WhiteSky._figure_near`, `FIGURE_GONE_AT` 5 m, `FIGURE_GONE_SECS` 0.6,
  `figure_goes`, `figure_fled`, `_end_glimpse`, `_glimpse_n`). The afternoon's
  `_figure_pace` (his pace dying away towards it), its wall (`FIGURE_WALL`) and
  `_glimpse_pace` (his pace dying away near the crater's lip under it) are
  gone: nothing slows him. Within 5 m of it, or 2.5 m of the lip, it goes at
  once in its gust and whisper, the storm and the music back with it.
  Morrowen's 0621 is still said over the walk if it went before her line
  began. `Hunter.fade_to` now stops the fade before it (`stop_fade`): sent off
  while still forming, its fading in fought its going. The walk's end
  finishes a glimpse still going (the rim's figure is the same node).
- **Half a second of the child's cry alone** before Morrowen's line at the
  bowl (`CRY_BEAT`; `_say_errand(after)`, `_say_sent(after)`;
  `errand_after_cry` for the tests).
- **The child's tune blended with the music** (`_tune_under`, `_tune_in`,
  `TUNE_DIP` 11 dB, `TUNE_DOWN`, `TUNE_SWELL`, `TUNE_RISE_AT`, `TUNE_UP`,
  `tune_blend`). It was the music dropped 15 dB in a fifth of a second on the
  tune's first note. Now the music eases down over 2 s as his hands go under
  the child, the tune swells in over 0.45 s (`Sfx.play_swell`, new), and the
  music comes back under its last notes (from 4 s in, over 2.8 s). The rim's
  hush after it eases down too, not a cut (`Music.ease_under`, new: a dip
  with its own down, hold and up, on sines).
- **On her last line he walks off and the picture pulls right back**
  (`_walk_off`, `walk_off`, `OFF_BACK` 15 m, `OFF_UP` 3.6 m, `OFF_LENS`,
  `OFF_AFTER`, `OFF_SECS`, `ANSWER_STOOD`; `walked_off`, `off_back`,
  `off_from`, `off_walked`, `off_mark_at` for the tests). His mark now
  answers the child's while he's stood and close (1.5 s after he stops), his
  eyes go back to the child, and with her first words he walks on into the
  light; the camera goes back and up from where he stood over her line and on
  into the black, its eyes on him, him held where the mark is left
  (`MARK_AT`), the child's light going with him. Where it goes back to is the
  clearest of the ice of fifteen (back, and to either side). The push-in now
  ends as he sets off.
- **The attic: his eyes shut asleep, and he wakes with a start**
  (`AshfordP1._jolt_awake`, `jolt_wake`, `eyes_shut_asleep`, `JOLT_*`,
  `jolted`, `jolt_sat`; `Figure3D.EYES`, `eyes_shut`, `has_lids`,
  `lids_now`; `jaw.gdshaderinc`: `lids`, `lid_one`, `lid_cover`,
  `lid_shade`). The faces have no lids, so they're drawn: over the eye's own
  paint inside an almond round each eye, the lid's skin, the lash line where
  its edge has come down to, the lower lid meeting it when shut, the normal
  map's eye flattened under it. Player A only (`EYES`), measured off his skin
  and set right on his drawn face (`face_sheet ... lids player_a`). Then: the
  picture draws back to the whole of him asleep; 0.7 s; the mark burns
  (`status_burn`, `mark_wake` low, a buzz), his eyes snap open, his right
  hand flings the blanket off (`throw_blanket` with a quick grab, its hand let
  go the moment it's thrown: held out to the wall as he sat, it turned his
  shoulder round), he comes bolt upright (`get_out_of_bed`, its lying part
  gone by at 8 times its pace and its sitting up at 3.6) and his left hand claps to his neck (on the mark's own bone, so it goes
  where his neck is going); held 1.6 s with the clip stopped, the mark's fire
  going out under his palm, Bram's five notes faint; his hand down, the
  picture round to the bed, and the clip on from there.

#### What was run

The Mac build's imported files again (952 into `.godot`), Godot 4.7.2.

- `white_sky_test` headless: PASS; `nofigure listen` PASS (it goes for the
  lip); `walkthrough` FAILS as it should (0.10 m from it, slowed to 0).
  Walked at, it went at 4.2 m; his slowest walking at it 1.30 m/s (his
  full pace); her line 0.6 s after the cry; on the last line he walked
  6.1 m, the camera back 8.4 m (the test taps her line), him at (0.50, 0.33)
  of the picture as the black began.
- `white_sky_look ... out` drawn (Forward+, lavapipe): the stills
  `off_1_setting_off` to `off_4_black_coming`, then the mark on black.
- `face_sheet ... lids player_a` drawn, Forward+ and the phone's renderer.
- `mark_wake_test` headless: PASS; `oldwake` PASS; `body` (with the body
  check, `body` new to it) at 10 and 30 frames a second: nothing of the
  waking's own. The blanket's points inside his body as he comes up (new
  check): 2 at most at 30 fps (94 when he came up before the cloth had gone:
  he now starts up 0.22 s after the burn, the fling 0.32 s). One left knee
  3.7 cm into the bed's frame (`n69`) for 4 frames as he stands: there before
  (4.5 cm for 12 frames on the old rise).
- `p1_v7_test stop=street body` headless: ok (one hand 2.2 cm into the
  taproom's table for 4 frames walking: not today's).

### Gary's "1 yes 2 yes" of 2 December, night (the cast's arms standing, the cast's hands)

To the two suggestions after his "1 yes 2 no 3yes 4 yes".

- **1. The cast's arms standing** (`Figure3D._arm_wanted`: every model on
  `ARM_EASE` now, not just Bram on `ARM_STAND`). In their standing clip, doing
  nothing with their hands, not talking, sitting or lying, the upper arms are
  drawn in to the same limit as their walk, eased in and out with it.
  Measured headless with `bram_walk_peek ... model=<m> quick` (and
  `nostand` for the before): Tam 19 and 23 degrees out to 10, Ysa's left 23
  (her clip holds it well out) to 10, the Sun Guard 17 and 18 to 13. Player
  looks B, C and D and Dask are left alone (Gary's rule of 25 November).
- **2. The cast's hands** (`HAND_ALL`: every model on `ARM_EASE` has its
  hands eased walking, as Bram's and Hob's are: wrist on along the forearm,
  palm in to the leg, fingers loosely curled). Standing too (`_hand_wanted`,
  `hand_stand`; false is the before), but standing the fingers alone curl:
  the wrist turn put Bram's hands into his coat and behind his apron
  (`_ease_hand(side, w, wrist)`; `HandEase.kw` eases the wrist in as they set
  off).
- **Nell's stick hand is left as her clip has it**, walking and standing
  (`_hand_free`: the right hand of a model on `STICKS`). Drawn in, the stick
  (part of her model, fixed to that hand) ran into her skirt.

`tests/cast_arms_peek.tscn` (drawn with Forward+ on lavapipe) takes stills of
any models standing (whole and close on the hands) and walking, before and
after; `nohandstand` among the models turns the standing hands off.

### Gary's "1 yes 2 yes 3 yes 4 yes" of 2 December, night (the neck rubbed, the gasp, the knee, the dawn)

To the suggestions after his five notes. And a standing rule from him: "always
fix glitches you find automatically" (found ones are fixed in the same round,
without asking).

- **1. He rubs his neck, not a stretch** (`AshfordP1._rub_neck`, `RUB_UP`,
  `RUB_SECS`, `RUB_TURNS`, `RUB_R`, `RUB_DOWN`, `RUB_DOWN_BY`, `rubbed`).
  Stood by the bed after the start: his right hand comes up his side to the
  right side of his neck (the hand's way is steered, a curve up past his
  shoulder: the reach's own blend turned the arm's bones half way and the
  hand went across in front of his mouth), rubs it round and round on the
  mark's own bone, his eyes on the window's light, and down the way it came.
  The stretch stays for the old waking (`jolt_wake` false). Drawn on his own
  (`tests/rub_neck_peek.tscn`, new: Ashford can't be drawn on 7 GB).
- **2. The gasp** (`JOLT_GASP` "hero_gasp", `JOLT_GASP_AT` 0.12 s after the
  burn, `JOLT_GASP_DB`, `gasped`). Gary's to make in ElevenLabs' Sound Effects
  (the prompt is on Still to Make); silent until it's saved in `assets/sfx`.
- **3. The knee in the mattress, and a frame he leapt up** (both fixed, the
  second found on the way). The clip's legs lie lower than his hips (made on
  a lower bed): his knees went 3.7 cm into the mattress as he sat up
  (`JOLT_KNEES`, 4 cm more lift while he sits up and sits there). And the
  clip's first frame drew him a third of a metre up for one frame, then a
  rest-pose frame when begun part way in by a seek: the clip now cuts straight
  in from his lying pose (`JOLT_BLEND` 0), its lying part gone by at
  `JOLT_SKIP` (8x), and the throw's timing moved to keep the cloth clear
  (`JOLT_TORSO_AT` 0.28, `JOLT_THROW` 0.32). `mark_wake_test` now checks the
  hips' biggest jump in a frame (3 cm; it was 50).
- **4. More of the dawn in the last picture** (`OFF_UP` 1.9 m, was 3.6;
  `OFF_LENS` 52, was 44; `OFF_AT_Y` 0.41: he goes from a third of the way down
  the picture to two fifths as the camera comes back, the most the mark may be
  left at; `OFF_ROOM`: the camera stops 3 m clear of any crystal).

#### What was run

- `mark_wake_test` headless at 30 and 10 frames a second, with the body
  check: PASS, the body check finding nothing; his hips at most 3 cm a frame.
- `rub_neck_peek` drawn: front, three-quarters, his side, the attic's height.
- `white_sky_test` headless: PASS; `white_sky_look ... out` drawn for the end.

### Gary's "1 yes 2 yes 3 yes" of 2 December, late night (hands kept off their clothes, Krell's whip, Bram's wrists standing)

To the three suggestions after his "1 yes 2 yes": hands brushing their
clothes as they walk (Tam's apron, the merchant's pouch, Ned's pocket);
Krell's hand on her whip as she stands; Bram's wrists bent out standing in
his coat.

- **A map of each model's body and clothes** (`tools/body_clear.gd` writes
  `scripts/world/body_clear.gd`, which Figure3D preloads as `BodyClear`).
  Read from each model's mesh in its bind pose, arms and hands left out, for
  every model on `ARM_EASE`: at each height and each distance out to a side,
  how far forward and back the body and its clothes reach. The body (hips,
  spine and what hangs from them: belts, pouches, a coat's skirt) is mapped
  about the hips; each thigh (and what moves with it: an apron's side,
  Krell's whip) about that thigh's top, so the legs' spread in the bind pose
  doesn't count and the map moves with the leg as they walk. Rerun the tool
  (Forward+ on lavapipe, about 20 seconds) whenever a model on `ARM_EASE` is
  remade or added.
- **Hands kept off them** (`Figure3D._clear_need`, `_keep_clear`,
  `hand_clear`; false is the before). Wherever the arms are drawn in,
  walking and standing: the wrist, knuckles and middle fingertip are checked
  against the map, and if any is inside (2 cm to the side, 2 cm forward and
  back), the arm turns at the shoulder the least way out of it: out to the
  side (behind an apron's edge, into a hip, on a whip), forward (a hand
  swinging across a jerkin's front) or back. No more than 10 degrees in all.
  Krell's right hand now hangs outside her whip; the merchant's clears his
  jerkin and pouch.
- **Wrists turned in standing** (`STAND_WRIST`, `_wrist_room`,
  `stand_wrist`; false is the before). Standing, the wrist turns in 0.6 of
  the way the walk's does (palm toward the leg, not facing back with the
  hand bent out), but only as far as keeps the hand off the clothes: Bram's
  stops short of his coat and his apron. The search is redone every sixth
  frame (`WRIST_EVERY`).
- **Cost**: one hand's check about 9 microseconds here, a standing wrist's
  search about 44 (`tests/clear_bench.tscn`); a dozen figures add well under
  a millisecond a frame.

`tests/cast_arms_peek.tscn` takes `noclear` (the before) and `side` (the
camera three quarters round on their left); `tests/clear_debug.tscn --
<model> [walk] [frames=N]` logs each hand point found inside and the turn
it gets.

### Gary's "1 yes 2 yes 3 yes" of 2 December, late (his breathing, the sunrise, the walk to the window)

- **1. Breathing hard as he sits holding his neck** (`Figure3D.pant`,
  `Heave`, `HEAVE`, `pant_now`; `AshfordP1.JOLT_PANT_*`). A modifier of its
  own clock (a held clip still breathes): each breath in lifts the chest and
  upper back and raises the shoulders a little (`LeftShoulder` +z,
  `RightShoulder` -z lift the arm on his rig), the neck easing forward so the
  face stays put; in quicker than out. 1.25 breaths a second, hard, slowing to
  0.6 and easing to 0.4 over the hold, gone as he gets up. His neck rises and
  falls 1.2 cm over his hips (`mark_wake_test` checks it); drawn by
  `rub_neck_peek ... pant` (a breath in and out, side and front).
- **2. The sun comes up ahead of him on the walk off** (`WhiteSky._sunrise`,
  `sunrise`, `SUN_UP` 6.6 degrees, `SUN_DAWN`, `SUN_HAZE`; `sun_up` for the
  tests). From just under the horizon to clear of the far hills (20 m high,
  190 m out: about 6 degrees), straight ahead of him, over the walk off and
  into the black, on the line from where the camera stops to where he'll be,
  so it stands over him as the picture comes to rest; the sky's own sun disc
  blooms past the glow's threshold, with a warm halo round it (the sky
  shader's new `sun_glow`, 0 everywhere else, `SUN_GLOW` here: drawn without
  it the sun was a small bright spot, easy to miss), the sky warms (`dawn`
  0.4 to 0.72), the haze with it.
- **3. Over to the window, the camera with him** (`AshfordP1._to_the_window`,
  `to_window`, `WIN_SPOT`, `WIN_CAM`, `WIN_LOOK`, `WIN_LENS`, `WIN_PACE`;
  `at_window`). Up out of bed he walks the two metres to the window (where he
  stands beside Bram at midnight); the camera goes with him in one move from
  the bed's shot, on a curve a little out over the room, its eyes on his head
  and coming round to the window, settling over his right shoulder; he rubs
  his neck there, and the washbasin's walk is handed over from there (its own
  camera eases over from this one).

`mark_wake_test` headless at 30 fps with the body check: PASS, nothing found.
`white_sky_test` headless: PASS (the sun to 6.6 degrees).

### Gary's "1 yes 2 yes 3 yes" of 3 December (hands clear as they talk, hands resting as they sit, weight shifts and glances)

To the three suggestions after the hands were kept off the clothes.

- **1. Hands clear as they talk** (`Figure3D._talk_clear_wanted`;
  `HandEase.kt`). Talking, standing or sitting, with nothing in a hand, the
  hand is kept off their body and clothes as when they walk (`_keep_clear`
  and the BodyClear map): the talk clip's hands on the hips no longer sink
  into Krell's whip, the merchant's jerkin or Hob's trousers. The gestures
  are otherwise as the clip has them.
- **2. Hands resting as they sit** (`_rest_wanted`, `_rest_hand`,
  `REST_ALONG`, `REST_OUT`, `REST_TURN`, `REST_LIFT`, `REST_PALM`,
  `REST_SECS`, `sit_rest`; `HandEase.kr`). Sitting, they kept their standing
  clip's arms, hanging straight down past the seat (on a bench, into it).
  Now, sitting still on an ordinary seat with nothing in a hand, it rests on
  the thigh, palm down, 0.55 of the way from hip to knee, on top of their
  clothes as the map has them, fingers turned in a little and loosely curled,
  the elbow out and back; eased in over 0.6 s as they settle. Talking seated,
  the clip's hands move with the words (kept clear). Not astride, sat up in
  bed or lying. `_two_bone` (from `_move_wrist`) now takes a hint for the way
  the middle joint bends.
- **3. Weight shifts and glances** (`Shift`, `_shift_step`, `_lay_shift`,
  `SHIFT_SIDE`, `SHIFT_DROP`, `SHIFT_ROLL`, `SHIFT_SECS`, `SHIFT_HOLD`,
  `SHIFT_REST`, `idle_shift`; `_glance_ok`, `_pick_glance`, `GLANCE_EVERY`,
  `GLANCE_HOLD`, `GLANCE_YAW`, `idle_glance`). Standing still in their
  standing clip, now and then they shift their weight onto one leg (the hips
  2.5 cm over it and a centimetre down, the other hip dropped 3 degrees and
  the back tipped the other way a little past it; each leg turned so its
  foot stays where the clip has it), hold it 3 to 7 s, stand square 5 to 11,
  and sometimes go straight over onto the other leg. Every 5 to 12 s,
  standing or sitting idle with nobody near talking, they glance for 1 to
  2.4 s at someone near or off to one side, a little up or down, through the
  head turn that looks at whoever's talking. Only the cast on `ARM_EASE` (not
  Player looks B, C and D).
- **Found and fixed on the way**: the hand easing (walking, standing,
  sitting) wanted an index and a little finger to tell which way a palm
  faces, so models rigged with only a middle finger and a thumb (Hob, Tam,
  the merchant, the Sun Guard, Tobin) or no finger bones (Nell) were never
  eased: Hob's hands, eased "as Bram's" on 2 December, never were.
  `_palm_rest` now takes the palm from the rest pose every rig shares (arms
  hanging, palm in, thumb forward) where the fingers can't say.

`tests/idle_life_test.tscn` (headless): half a minute of six of the cast
standing about; PASS needs the feet within a centimetre of the clip's (0.7
mm), the weight fully shifted, the hip over the standing leg lifted in every
frame, and six glances or more. `tests/shift_peek.tscn` draws the cast
square and shifted; `cast_arms_peek` takes `sit` and `talk`.

### Gary's "2 yes 3 yes" of 3 December, night (a drop down his face, his fringe wet)

To "a drop running down: one bead slides from his temple down his cheek
while he sits holding his neck" and "wet hair: the front of his hair darker
and stuck to his forehead with sweat, drying with the rest".

- **Measured off his mesh** (`tests/face_probe.tscn` writes each vertex near
  his head in the mouth's frame, skinned as he stands, with its number,
  normal, Head weight and its colour in the atlas; `tools/wet_hair.py` reads
  it and writes `scripts/world/wet_hair.gd`, which Figure3D preloads as
  `WetHair`). A smooth forehead fitted to the skin was out by more than a
  centimetre in places, so it's done point by point: under each front hair
  vertex, the skin there (its 12 nearest skin points) and that skin's normal.
  Rerun both whenever Player A's model is remade.
- **The fringe stuck down** (`jaw.gdshaderinc`'s `wet_hair`, `wet_hair_tex`,
  `wet_hair_row`, `wet_hair_k`; `Figure3D._wet_hair_on`). Each front hair
  vertex in front of the forehead and temples (below the hairline's top,
  with skin near under it) is pressed down onto the skin behind it along
  that skin's normal, to 4 mm off it, 85% of the way (`WET_GAP`,
  `WET_FLAT`), its normal turned 45% of the way to the skin's; 2,549 of
  them, the most 39 mm. All the front hair (6,090 vertices) wet: darker
  (45%) and shinier (roughness to 0.36). Read in the vertex shader by
  `VERTEX_ID` from a texture of two texels a vertex (pressing and wetness,
  then the normal and its turn); as wet as the sweat, `smoothstep(0, 0.5,
  sweat)`, so it dries with it. Nothing on any other model.
- **The drop** (`sweat_drip`, `drip`, `drip_left`, `drip_p`, `drip_n`;
  `Figure3D.drip(side, secs)`, `drip_now`, `face_side_to`, `DRIP_FITS`,
  `DRIP_DRY`). A path down each side of his face, measured on the skin: from
  under the temple's hair to the jaw, just in front of the ear (first drawn
  beside the eye, where it read as a tear). The drop a teardrop dome (round
  below, drawn out above, every way's slope in it so somewhere on it catches
  the light; roughness 0.1), a thin wet line left behind it that dries over
  `DRIP_DRY` 5 s; down in fits and starts (three near-stops, never back);
  growing out from under the hair at the start, gone off the jaw at the end;
  on the skin only. Drawn only where a pixel is smaller than it.
- **In the attic** (`AshfordP1.drips`, false the before; `DRIP_SECS` 2.4,
  `DRIP_CLOSE` 0.95, `dripped`). As he sits holding his neck, the picture
  comes in slowly from the wide shot to 0.95 m off his head along its own
  line to him (clear by being the line it sees him on), and the drop runs
  down the side of his face it sees; the picture goes back to the bed's shot
  as his hand comes down, as before. Drawn from the wide shot the drop would
  have been under a pixel.
- No beads over his upper lip any more: drawn that small they read as spots.
- Drawn by `rub_neck_peek ... sweat` (now with the drop at a third, two
  thirds and nearly off his jaw; `mask` paints the wet hair blue and the drop
  red; `nohair` leaves the hair dry); Forward+ and the compatibility
  renderer both. `mark_wake_test` checks the drop ran once, all the way,
  with the camera within 1.3 m of his head (0.95).

`mark_wake_test` headless at 30 fps with the body check: PASS, nothing
found; at 10 fps: PASS. `p1_v7_test stop=street`: ok. `white_sky_test`: PASS.

### Gary's "3" of 3 December, night (sweat on his face and neck as he wakes)

Gary: "3 is that possible are the graphics good enough?" (to "his face and
neck look damp just after he wakes, drying over a few seconds"). Yes: drawn
in the skin's own shader, nothing modelled.

- **The sweat** (`jaw.gdshaderinc`: `sweat`, `sweat_here`,
  `sweat_beads_here`, `sweat_bead`, `SWEAT_CELL`; applied in
  `character_nm.gdshader`). Where: the face, brow and neck in the mouth's
  frame (as the lids), on the skin's own colour only (warm, neither as dark
  as hair and brows nor as pale as the eyes' whites; not the shirt), wettest
  on the brow, the upper lip and down the neck. What: the skin's roughness
  down to 0.24 (the shine), the skin 12% darker as wet skin is, and on the
  brow, the temples, over the upper lip and down the neck, beads: low domes
  about 3 mm across, one to a 6 mm cell at most, each a highlight of its own
  (roughness 0.1) whose slopes bend the light (a bump from the bead's height
  as it changes across the pixels, Mikkelsen's way: no tangents). The beads
  are drawn only where a pixel is smaller than a bead, so they don't flicker
  further off: there it's the shine. `sweat` 0 (everyone else, always) is
  dry and costs nothing. `sweat_debug` paints it green (the tests).
- **`Figure3D.sweat(k, secs)`**, `sweat_now`: on a face `MOUTHS` knows,
  keeping the mouth's frame up to date while it's on (`_set_jaw`).
- **In the attic** (`AshfordP1.sweats`, false the before; `SWEAT_*`): 0.5
  as he lies there (the nightmare on him), 0.9 over 0.4 s as he starts up,
  drying to 0.3 over 9 s from when he gets up (over the window and the rub),
  gone over 20 s once he's walking.
- Drawn by `rub_neck_peek ... sweat` (dry, damp and soaked: close,
  front, the neck, and at the attic's distance, in a low warm light from one
  side; `sweat mask` the green); Forward+ and the compatibility renderer
  both. `mark_wake_test` checks it's on him asleep (0.5), sat up (0.9) and
  drying as he sets off walking (0.34).

`mark_wake_test` headless at 30 fps with the body check: PASS, nothing
found; at 10 fps: PASS. `p1_v7_test stop=street`: ok.

### Gary's "1 yes 2 yes 3 yes" of 3 December, later (seated life, the hero watched, talkers turning to each other)

To the three suggestions after the hands resting as they sit.

- **1. Seated life** (`_sit_life_wanted`, `_sit_life_step`, `_lay_lean`,
  `_lay_ankles`, `SIT_REST`, `SIT_HOLD`, `SIT_SECS`, `LEAN_BACK`,
  `ANKLE_OVER`, `ANKLE_UP`, `ANKLE_IN`, `REST_ALONG_LEANT`, `RUB_*`,
  `sit_life`). Sitting still on an ordinary seat, every 6 to 13 s they do
  something for 4 to 8 s, eased in and out: lean back (the back tipped back
  13.5 degrees, the neck and head forward 7 to keep the eyes nearly level,
  the hands coming back up the thighs with it), cross their ankles (one foot
  lifted 7.5 cm over the other at the ankle, the other drawn in 3 cm, each
  leg turned to its foot with `_two_bone`), or, with both hands free, rub
  their hands together over their lap (palms facing, sliding 2 cm either way
  1.6 times a second). Run from the Shift modifier, before the hands.
- **2. The hero watched** (`_hero_passing`, `HERO_WATCH`, `HERO_LINGER`,
  `hero_watch`; `_hero` is the figure whose id is "player"). Anyone of the
  cast standing or sitting about, with nobody near talking, turns their head
  to the hero while he walks within 3.5 m and in front of them, and stays on
  him a second after. Not while they walk themselves.
- **3. Talkers turn to each other** (`_body_turn_step`, `BODY_TURN_SHARE`,
  `BODY_TURN_MAX`, `BODY_TURN_SECS`, `talk_turn`; `_look_talk`). Standing in
  a talk, with nothing in their hands and their eyes not put anywhere by the
  scene, a body turns 0.45 of the way to whoever it's looking at in the talk,
  22 degrees at most, on a spring of half a second; the head takes the rest.
  The facing itself turns (on top of the way the scene faced them), so
  everything that goes by `facing()` and `_yaw` stays in line; it comes back
  when the talk ends or a scene asks anything else of them. A scene keeping
  a face to its camera (`look_turn`) keeps the body as much. Not sitting
  (turning would swing their legs through the seat).

`tests/idle_life_test.tscn` now also walks the hero past a villager (watched
in every close frame, let go after) and has two stand side by side while one
talks (each turned about 22 degrees to the other, back after);
`tests/sit_life_peek.tscn` draws the cast sitting at rest, leaning back,
ankles crossed and rubbing their hands.

### Gary's "1 yes 2 yes 3 yes" of 3 December, night (nods in passing, children fidgeting, a greeting nod)

To the three suggestions after the seated life.

- **A nod** (`Figure3D.nod()`, `_nod_pitch`, `NOD_DEG`, `NOD_SECS`,
  `NOD_AGAIN`, `nods`): the head dips 12 degrees and comes back over 0.7 s,
  laid on the head turn. Each of the cast nods to the same one once in 20 s.
- **1. Passing each other** (`_passer`, `PASS_RANGE`, `PASS_FIELD`,
  `PASS_NOD_NEAR`, `PASS_LINGER`). Two of the cast walking towards each other
  close, in front of each other, look at each other and, within 2.6 m, nod.
  The hero walking close past someone (the hero-watching of the day before)
  gets a nod too.
- **2. The children fidget more** (`CHILDREN`: Tilly, the two village
  children, Tobin and the girl in the crowd; `GLANCE_*_CHILD`,
  `SHIFT_*_CHILD`, `ROCK_*`). A child glances about every 2.5 to 6 s (a
  grown-up 5 to 12), further and more briefly, shifts its weight sooner and
  quicker, and now and then rocks on its heels for 2 to 4.5 s: the hips 3 cm
  forward and back over its planted feet, a little over once a second.
- **3. A greeting nod** (`_hero_before_me`, `GREET_NEAR`, `GREET_FACING`,
  `GREET_LINGER`, `GREET_FRESH`, `greet()`; `World._talk`). Anyone the hero
  stops in front of, within 2.4 m and facing them, looks at him and nods,
  before a word is said. A talk begun with no nod yet opens with one. The
  first line isn't held for it: held half a second, starting a talk felt
  slow, and the controls test's talk checks failed on it.

`tests/idle_life_test.tscn` now also checks the nod to the hero walking past,
the greeting as he stops in front (and no second nod as the talk opens), two
walking past each other looking and nodding, and a child glancing more than
a grown man beside it and rocking; `tests/shift_peek.tscn` draws a nod at its
lowest and a child rocking forward and back. The controls test passes all
185 checks run as its notes say (headless, no fixed frame rate; with
`--fixed-fps 30` 19 of its talk and lesson checks fail before and after
this).

### Gary's "yes to all 3" of 3 December, morning (the hero nods back, the older folk slower, the cold)

To the three suggestions after the nods in passing.

- **1. The hero nods back** (`_nod_back`, `NOD_BACK_AFTER`, `NOD_BACK_LOOK`,
  `_life_tick`). Whoever nods to the hero (walking past him, or as he stops
  in front of them, or as a talk opens), he nods back 0.35 s later, his head
  turned to them for a moment as he does. Player look A only (ARM_EASE).
- **2. The older folk** (`ELDERS`: Nell, the elder, Corin's mam;
  `ELDER_SLOW`, `GLANCE_*_ELDER`, `SHIFT_*_ELDER`, `SIT_*_ELDER`). They
  glance about every 9 to 17 s (a grown-up 5 to 12), less far, for longer;
  their head turns, nods, turns to whoever they're talking with and weight
  shifts all go 1.6 times slower; they shift less often and hold it longer,
  and do something sitting less often and for longer.
- **3. The cold** (`cold_left`, `_cold_wanted`, `_cold_step`, `_lay_hunch`,
  `_lay_hug`, `COLD_*`, `HUNCH_*`, `HUG_*`, `cold_life`; Breath tops up
  `cold_left` for everyone under it). Wherever everyone's breath shows (the
  misty mornings in Ashford), the cast standing or sitting about now and
  then hunch against it for 3 to 6.5 s (the collarbones up 9 degrees and
  forward 7, the neck down 7), or, standing with both hands free, hug
  themselves and rub their arms: each hand on the front and outside of the
  other upper arm, rubbing up and down it, the forearms crossed in front of
  the chest, the right over the left (each arm turned to its grip with
  `_two_bone`, twice round as each moves the other's). Not Bram in his
  memory of the snow: his breath there is his alone (Breath with `who`) and
  every moment of his is staged.

`tests/idle_life_test.tscn` now also checks the hero nodding back, Nell
glancing less than a man beside her, three in the cold hunching and hugging
themselves, and the misty morning's breath making the village cold where
Bram's own breath doesn't; `tests/shift_peek.tscn` draws the cold's hug and
hunch, from the side and the front.

### The Veilfox's veils are heard (29 November)

Gary: "1 yes" (to "a soft shimmer sound when the Veilfox's veils flare as it
casts"). `veil_shimmer` in `DuelField3D.FLARE_SOUND`, -5 dB, over its
psychic cast: a stand-in by the new `tools/make_veil_shimmer.py` (a breath
of high air drawn in, glassy glints rising one after another, E6 to E7, a
little out of tune and trembling, left and right in turn, a soft low hum
under them; 1.1 s, two takes), levelled by `sfx_master.py`. The Sounds tab
has the prompt for Gary's own. `FIRE_FLARE` became `FLARE_SOUND` (a sound
and a pitch for each).

### The fire creatures' flare is heard (29 November)

Gary: "2 yes" (to "a short fire whoosh under the flare when a fire creature
strikes"). `DuelField3D._flare` plays `fire_flare` for the cards in
`FLARE_SOUND` (the Blazehound at 1.0, the Infernal Warg lower at 0.84, the
Cinderpup higher at 1.16, each moved a little every time), -4 dB under the
blow (`FLARE_SOUND_DB`), through `Sfx.shared()`. The sound is a stand-in made by
the new `tools/make_fire_flare.py` (a soft ignition thump, a rush of flame
climbing to 1.8 kHz and falling away, a low roar, embers crackling off; two
takes) and levelled by `sfx_master.py`; the Sounds tab of Still to Make has
the prompt for Gary to make his own and save it under the same name.
Checked: a strike by each on the field (`totem_peek ... strike` with the
sound list on): one `fire_flare` each at its pitch, none for the Veilfox.

### Two more: the Blazehound's fire flares, and the models' files repacked (28 November, late)

Gary: "1 yes 2 yes".

- **The Blazehound's fire flares as it strikes**: `DuelField3D.FLARE`
  `"blazehound": 1.5` (its glow map, the mane, tail and cracks from
  `split_creature.py --glow`, breathes at rest and blazes on its lunge) and
  ember-orange `FLARE_SPARKS`. No `GLOW_TINT`: its glow is its own fire.
  Then (Gary, "1 and 2 yes") the Infernal Warg (1.6, white-hot sparks) and
  the Cinderpup (1.3) the same way, from their own glow maps, so the fire
  line and the hunter's pair match.
- **Every model's file checked for leftover data** (`tools/glb_compact.py
  --dry` on all of `assets/models`): only three had any, and are repacked:
  Cinderpup 3.5 to 2.2 MB, Bram 5.1 to 4.1, the River Hound 2.3 to 1.8.
  Each checked against the old file mesh by mesh, clip by clip and picture
  by picture (the same bytes). The Kaethis creatures, which Claude had
  guessed carried the same leftovers, didn't. `glb_compact.py` now leaves
  alone a file whose data is reached any other way (sparse accessors,
  compressed meshes).

### Three more yeses: the Veilfox's veils glow, the Warg's file smaller, the box's sides (28 November, night)

Gary: "1 yes 2 yes 3 yes".

- **1. The Veilfox's four veils glow, as on its card**: `tools/add_glow.py`
  has a `veil` mode (pale lilac to violet, hue 278 to 318, faintly coloured
  and bright), its glow a deeper violet than the paint so it doesn't go
  white; 23% of it shines, `emissiveFactor` 0.5. `DuelField3D.FLARE` 1.8
  (it breathes at rest and blazes as it casts), `GLOW_TINT` and
  `FLARE_SPARKS` lilac. `RIM_GLOW` keeps it for the cards that stand in on
  its model.
- **2. The Infernal Warg's file** through `tools/glb_compact.py`: 11.1 MB to
  4.1 MB, its eight clips and four maps the same.
- **3. The marks on the box's sides** where the roller's knobs stood:
  `tools/card_box_sides.py` covers each with wood from 13 cm further along
  the same panel (found by where each texel sits on the model, wood only,
  feathered), and the texels just outside the faces along a seam take the
  nearest covered colour so the seam doesn't draw a dotted line. A faint
  line of grain is left where the left one was, side-on and close only.

### Gary's files of the evening: voices, cast sounds, Bram's box, the hunter's Blazehound and Veilfox (28 November)

Gary: "here are some of the files you needed", with his changed words for
0017, 0019 and 0021 ("I", not "you"). From his folders: Player voices
(0016 to 0021), brams voices (0022, 0023), brams new audios (0002, 0009,
0014), Morroweens voices (0004 to 0007); and as uploads `Brams_card_box.glb`,
`Updated_Blazehound_model.glb`, `Veilfox_Modelglb.glb` and
`cast_sound_effects.zip`. The two card paintings he attached are the ones
already in the game.

**Voices** (`tools/vo_master.py --lines`, each take checked word by word
against the sheet by a transcription first): Bram's 0002, 0009, 0014, 0022,
0023; Morrowen's 0004, 0006, 0007; the hero's 0016, 0019 (his take starts by
saying the question, "How long have I lived under Bram's roof?": cut, as the
player has just picked it), 0020, 0021 (the line now reads as he said it,
"with unexplained gold", in `AshfordP1.REFLECTION` and the script).
**0005** was recorded before the review changed "a death that is moved" to
"a borrowed death": it's in as a splice of his own takes, "But a" (0005) +
"borrowed death" (0006) + "is never paid in full. It gathers interest."
(0005), cut at the stops before the b and after the th with 40 ms between;
a re-take replaces it. **0017 and 0018 are not in**: his takes are the
mirror before the review ("It's because I'm unbound...", "In a world where
every king and kingdom..."), and the review's answer 8 took the hero's
knowing he's unbound out. Gary chose the review's (19:52: "that is better"): the two lines stay as
they are in `AshfordP1.REFLECTION`, and he records them as 0017 and 0018
(Still to Make has them written for ElevenLabs); until then they wait for a
tap. His untouched takes are in `assets/audio/source/vo/<id>.mp3`.

**Cast sounds**: `cast_astral`, `cast_radiant`, `cast_spirit`,
`cast_umbral` (`tools/sfx_master.py`), every element now has its own. His are
3.5 s swells; a cast plays as the blow leaves and lands in about 0.6 s, so
each is its first 1.2 s, faded over the last 0.5 (the Sounds tab asked for about 0.7 s; his swell peaks at 0.5 to 0.8) (the whole takes in
`assets/audio/source/sfx/`). Spirit borrowed Mystic's in
`DuelScreen` (`"cast_mystic" if el == "spirit"`): it plays its own now.

**Bram's card box** (`tools/card_box_lid.py`, `tools/card_box_maps.py`):
Tripo made it open, as one mesh, with the two ends of a scroll roller
standing out of its sides as knobbed handles. Laid out as his first box
was: the body, and the lid on a node of its own (`Hinged_Lid`, its origin
on the hinge along the back rim, 0.336 up) turned 92.6 degrees shut, so
`open_box_lid`'s -105 opens it (he made it leaning back 2.6 past upright).
Shut, the lid's frame comes down on the walls' tops (cross-sections at four
places across it); the jewel under it and the roller inside sit lower, hidden
shut. The handles' ends are off: the hands take the box by its sides,
where they stood. 16 cm wide as before, 10 cm tall shut (the first was
6.3) and 13 cm deep. Its own cards stand inside on edge, so no drawn deck is
laid in it (`Ashford.CARD_BOX_OWN_CARDS`). Normal and roughness maps from its
paint (`derive_maps.py`); its brass is metal and its stones glossy
(`card_box_maps.py`: the blue of `card_box_mr.png`); `card_box` is in
`LevelKit.MAPPED` and `IRON`. The crescent on the lid's top edge, shut, is
the clasp at the front.

**The Blazehound and the Veilfox** (Smart Mesh with Tripo's maps, and his
own clips this time: 63 and 48): `glb_rename_clips.py` (kept: idle, run,
`flame_lunge` / `third_eye_cast` as attack, `hit_react` as hit, defeat,
spawn, victory, `fire_shield` / `veil_shield` as guard, rest; the rest
dropped), `glb_bake_turn.py`, `glb_flatten_rig.py` (without it they measure
standing on their noses, as the 8 November Totems did), `glb_weld.py`,
`split_creature.py` (the Blazehound with `--glow`: 23% of it, its mane, tail
and the cracks), and the new `tools/glb_compact.py` (13.8 and 10.5 MB to
4.8 and 3.4: what the renames and the weld left behind). **The Blazehound's
pose:** all four of his pictures for it were mid-lunge, so Tripo rigged it
leaping, and its clips move round that pose: it idles, runs and wins with
its legs spread fore and aft (its idle stirs only the tail, 4 degrees).
It's in, looking as its card does; a remake from a standing picture (as
the Veilfox's front picture was) is on Still to Make. The Veilfox stands and
moves well.

### The Summon does its own blow on the field (28 November, night)

Gary: "i want when you do a summon in the battle as well as playing the movie
that the summoned deity actually does something". Until now a Summon came
down after its film, roared, went straight back up its beam, and only then
did the damage land on its targets, as if from nowhere. Now it stays and does
the blow itself (`scripts/duel_ui/summon_blow.gd`, `SummonBlow`):

- It lands in the middle of the Circle as before (its roar is now its
  victory clip), then **crosses to the side of the Circle**, off the end of
  the rows between them (`SummonBlow.STAND`), rising if it flies and striding
  if it doesn't, so it hides none of the Totems and is seen side-on rather
  than from behind. It turns on its targets; the camera pulls back to hold
  it and them (`DuelField3D.summon_frame`).
- Its power gathers in front of it (a charge of its colour), it throws its
  move, and the blow goes **at each target in turn**, each landing as that
  Totem's damage does:
  - **Pyraxis, Sunfall**: a ball of fire from its breast onto each Totem
    across, flames where it lands (then their Burn).
  - **Thalassa, Tidal Embrace**: a jet of the sea and a wave breaking over each
    of them; then the camera turns to her own side and rain falls on it (the
    healing).
  - **Somnyx, Endless Dream**: rings of sleep drifting onto each of them under a
    mist of dream (then their Sleep).
  - **Grondmaw, Worldbreaker**: fists down onto the ground, a fissure of stone
    spikes running to its target and rocks bursting up under it; the shock
    rolls on under the rest (their Stun).
  - **Orlanthe, Final Entry**: her seal gathering (`seal_charge`, `seal_cast`), a
    beam of light onto the target and a seal closing over it; smaller seals
    on the rest (their Doom).
  - **Dawnmane, Dawn's Roar** has no 3D model yet (it's on Still to Make), so
    its light stays where it came down and roars rings of sunlight onto each
    of them, then light comes down on its own side (the Blessing). Once its
    model is in it does the blow in person like the rest.
- Only then does it go back up its column of light, and the bars come down.

How: `DuelGame._summon_strike` asks the screen for each part
(`fx_summon(pi, card, true)` keeps it standing, then `fx_summon_cast`,
`fx_summon_reach` before each target's damage, `fx_summon_after` before the
statuses on the rest and the heals, and `fx_summon_away`); the rules are
unchanged, and a duel with no screen (the simulations) skips them all. The
field keeps the standing Summon in `summon_now` (`summon_descend`'s `keep`,
`summon_move`, `summon_face`, `summon_clip`, `summon_point`, `summon_away`).
The Night of the White Sky still keeps Orlanthe standing for its own staged
blow (`film_summon_stays`), unchanged; the old stills tests (`duel_shot`
summon, `duel_cine_shot` summon) call `fx_summon` alone and get the old
descend-and-go. A Summon takes about 6 to 7 seconds after its film at Normal
(it was about 4).

Test: `tests/summon_blow_shot.tscn` plays each Summon through the rules with
both rows full, yours and the rival's, and checks it was standing on the
field as each blow landed, that its blow came at every Totem it struck, and
that it, the bars and the hint were all back afterwards (`noshots` runs it
headless; `shortclip` uses Orlanthe's short film).

**29 November, Gary's four yeses ("1 yes 2 yes 3 yes 4 yes"):**

1. **Bigger moves.** Pyraxis, Thalassa, Somnyx and Grondmaw have a clip of
   their own for the blow, `blow` (1.9 s: a big wind-up, the power thrown at
   0.95 s), and the first three a quicker `blow_again` (0.9 s, thrown at
   0.36 s) for each target after the first, made by
   `tools/creature_clips.py --kind golem|phoenix|sea_goddess|moth` (the
   `summon_blow` clip set: their other clips are untouched). Grondmaw raises
   both fists over its head, arching back, and brings them down on the
   ground in front of it, bent into the blow (the shock, the rocks and the
   landing's ring go off where its fists come down, `SummonBlow.fists_down`,
   and its fissure starts there). Pyraxis rises on wings raised high,
   rearing, then a downbeat throws it forward, neck out, beak open.
   Thalassa lifts her arms and the whirlpool she cradles over her head, then
   thrusts them out before her; the whirlpool goes with the throw and
   gathers again in her arms. Somnyx opens wings and arms wide and floats up,
   then sweeps her wings forward round the throw. The power gathers through
   the wind-up and leaves at its moment. Orlanthe keeps her `seal_charge` and
   `seal_cast`.
2. **The close-up.** As its power gathers the camera pushes in on it, head
   and shoulders from in front and round a little towards your side, a
   touch below its eyes so it looms (`DuelField3D.summon_closeup`), then cuts
   out wide as it throws (`summon_frame`'s `cut`). Only with the duel's
   cinematic touches on (`DuelRules.cinematic`).
3. **Sounds.** Each Summon's blow plays `cry_<id>_attack` as it's thrown,
   when there is one (`Sfx.cry_of` looks for it first; until then its own
   cry stands in). Prompts for the six are on Still to Make (Chapter 1, Ser
   Aldric's list), for ElevenLabs Sound Effects; they go in `assets/sfx/`.
4. **The rocks.** Every thrown stone in a duel (`DuelStrikeFX.rocks`: a
   Summon's slam and landing, an earth blow's impact) is a chipped,
   flat-faced lump now (`rock_mesh`: five icosahedra with their corners
   pushed in and out and squashed a little, darker underneath) in a grained
   stone (`rock_material`: a noise picture laid on from all three sides, the
   colour a third darker so a flash doesn't wash it out), with a puff of dust
   where each lands. They were pale boxes.

**29 November, the next three yeses ("1 yes 2 yes 3 yes"):**

1. **Your hand out of the way.** While a Summon comes down and throws its
   blow, your hand of cards slides down below the screen's edge
   (`DuelScreen._hand_aside`, `HAND_ASIDE`, laid out by `_layout_hand`), so
   it hides neither the Summon nor your row; it comes back up as the Summon
   goes (`_summon_done`). Not in the Night of the White Sky (its Orlanthe is
   the film's).
2. **Each close-up to its own shape.** The close-up is framed on the
   Summon's own head (its `Head` bone, `DuelField3D.summon_head`; Orlanthe's
   is `mixamorig:Head`): looking a little below it (`SUMMON_CLOSE_BELOW`) from
   `SUMMON_CLOSE_OUT` of its height off. Somnyx sat low and part behind the
   cards when it was a guess at where heads are. A Summon can have its own
   `close_out` and `close_below` in `SummonBlow.BLOWS` if it needs them. With
   the hand away, the wide shots look less far below their middle
   (`SUMMON_FRAME_DROP` 0.3).
3. **A knockout slows time.** A Summon's blow that knocks a Totem out slows
   time right down as it lands (`SUMMON_KO_SLOW` 0.2 for `SUMMON_KO_MS`, then
   back up to speed over `SUMMON_KO_RAMP_MS`), the colour draining, in place
   of the blink a big blow gets. Only with the cinematic touches on, as with
   the other slow motions (`_may_slow`). The test's `ko` checks it, and the
   test now checks the hand went down and came back too.

**29 November, afternoon ("yes to all 3"):**

1. **The close-up clear of the Totems.** `DuelField3D.summon_closeup` tries
   the ways round from in front of the Summon (towards your side first, the
   other way after, never round to its back: `SUMMON_CLOSE_ROUNDS`), then the
   same from nearer and from higher (`SUMMON_CLOSE_WAYS`), and takes the
   first with no Totem standing in the shot, the least if none is clear
   (`in_shot`: each Totem a column from its feet to a little over its height,
   for ears, horns and flames, `SHOT_UP`; counted between the camera and the
   Summon, in frame at the home lens between the black bars). Grondmaw's had
   the ears of one of the far row in its corner. Most now come from nearer,
   about 5 to 6.5 m: tighter on the head and shoulders.
2. **Thalassa's face under the whirlpool.** Her `blow` lifts the whirlpool
   well clear over her head (it was at her head and hid her face), and her
   close-up's camera sits lower, looking up (`close_low` in
   `SummonBlow.BLOWS`).
3. **A tap hurries it along.** Once a Summon's blow has been seen in this save
   (`Game.v2.summon_blow_seen`, marked as it goes, `DuelScreen.blow_seen`), a
   tap after its film (the film's own tap skips the film) runs the rest at
   `SUMMON_HURRY` (3) times the speed to the end, no slow motion meanwhile;
   "(Tap to hurry it along)" shows in the lower black bar until then
   (`Letterbox.note`). The clock is back to normal as it goes. The test's
   `hurry` plays each Summon twice and taps both times: the first must do
   nothing, the second must hurry it, and the clock must be left at normal.

### Bram's new speech, the hunter's own moves, old scenes out (28 November, late)

Gary: "brams new speech yes 1 yes 2 yes 3 yes 4 yes".

- **Bram's speech as the hero wakes** (`AshfordNight`, the attic at dawn): "Listen
  to me. I meant to tell you this a bit at a time, a winter at a time. Last
  night spent all the winters at once." / "Twenty years I've told you I found
  you in the snow. That's true. It just isn't all of it." / "The collar. The
  cellar. Keep your head down. None of that was manners, Sprout. It was so
  nobody would ever come looking for you."; the hero's answer starts "Looking
  for me? Who?".
- **1. The hunter's own moves.** Two of the 79 in Gary's file, brought onto
  the game's model by `rig_character.py --borrow <his file, turn baked>:intimidate,shard_cast`
  (the other 30 from the model as it was; the pictures kept as rig_person.sh
  left them). `WhiteSky.Hunter.act(clip)` plays one once and goes back to its
  idle: "intimidate" with `raise_cards()` (the lead into the duel, and the
  hush before the Last Page), "shard_cast" with the reach for the child (its
  arm, `reach_for`, stays aimed over it). Gary's yes was to "summon" for the
  reach, but "summon" (and "banish") lift both arms over the head and the
  robe, skinned to the arms, pulls the hood out of shape (seen close in
  `white_sky_look demand`); "shard_cast" keeps it whole.
- **2. Its fingers move**: off `Figure3D.FROZEN` (now empty) and no
  `keep_fingers` in `Hunter._ready`.
- **3 and 4. Old scenes out.** thornwood.gd's `_river`, `_camp`, `_camp_duel`,
  `_camp_night`, `_morning` and their helpers (`_corin_holds_tilly`, `_skim`,
  `_camp_sack`, `_log_spot`, `_boxes_on_log`, `_choose_deck`, `_boxes_to_sack`,
  `_hold_box`, `_drop_box`, `_cards_on_log`, `DECK_LINES`); ashford.gd's v3
  `_burning`, `_gardens`, `_cellar` and theirs (`_yaw_of`, `_char_mill`,
  `_cut_later`, `_turn_page`, `_cap_in_hands`, `_drop_cap`, `_throw_torch`,
  `_woodpile`, `_sack`, `_tunnel_timbers`, `GARDENS`, `BACK_DOOR`). Found by
  following every call from what's played (a script, kept in the handover);
  `Ashford.OLD_PARTS` already sent their old saves to v7's scenes. 1,100 lines
  gone; `vo_sheet.py`'s `NOT_PLAYED` is empty again. The sheet: 619 lines.

**Checked:** `load_all`: 0 failed. `film_test` headless for the awakening, the
Reckoning, the look back, the shelter, the road and the ridge: no errors, the
new speech heard. `white_sky_test`: PASS. `held_child_probe -- <dir> carry knee
hand arms`: PASS. `voice_lines_test`: ok. `white_sky_look demand` drawn, the
hood whole through the reach. Still to Make's Voices jobs renumbered again.

### The hooded figure remade, and the voice sheet made whole (28 November, evening)

**The shard hunter.** Gary's `ShardHunter_Animated.glb` ("here is the
updated shard hunter to go in the game"): Tripo Smart Mesh, 77,433
triangles, a Mixamo rig of Tripo's own (65 joints), a colour, a
roughness-metal and a normal picture, and 79 moves of his own. Built as the
people are now:

    tools/rig_person.sh shard_hunter ShardHunter_Animated.glb --name "Shard Hunter" --height 2.29

so it keeps the game's own 30 clips (the hunter uses its idle and walk; its
arm for the reach is posed by the game), and his 79 are left out. It
stands hunched, its hood further forward than the first one's; the cloak is
darker and its hem shorter. Its fingers stay as modelled
(`Figure3D.FROZEN`, `Hunter._ready`: `tests/hand_freeze_peek.gd` showed
them as good with the clips' finger moves as without, so nothing gained by
letting them move). The inside of its hood was looked at closely (it reads
grey against a pale background in a plain light): measured, its paint is
already near black (about 34 of 255) and it renders 25 to 30 of 255, so it
was left as Gary made it. Looked at in the White Sky (`white_sky_look ...
flash demand`: on the rim in the lightning, the arm put out for the child,
the cards raised) and at the look back (`hillside_shot -- collector`).

**The voice sheet** (`tools/vo_sheet.py`) didn't read `ashford_night.gd` or
`thornwood_shelter.gd`, which stage v7's waking, that day, the Reckoning, the
look back and the whole of Bram's shelter: 82 lines the game says weren't
on it. It reads both now, in their place in the story, and leaves out what
the game no longer plays (`NOT_PLAYED`: thornwood.gd's v3 riverbank,
campfire and second morning, whose lines were on Still to Make as the
shelter's). The hero's three vows on the ridge are each written out in
`_ridge_vow` so they're listed. 641 lines now; every number from the
waking on moved, and Still to Make's Voices jobs were renumbered to match
(and its two jobs whose words changed today, Morrowen's 0005 and the
mirror's 0017 to 0021, unticked).

### Gary's answers to the Prologue review (28 November)

Claude reviewed the whole Prologue (the script and the game) and offered
twelve changes; Gary: "1 fix that 2 give me what you do instead to make it
better 3 do that 4 do that 5 do that 6 do that 7 do that 8. I like that guy
we can't have player as only one or he would of known he was always unique
which doesn't really work 9 fix all that 10 do that 11 do that 12 do that".
Every line is in `docs/script/v7_prologue.md` (its "Changes, 28 November").

- **1. The child's mark on its neck** (`WhiteSky._make_baby`): on the right
  side of its neck under the jaw (`MARK_X`, `MARK_Z`: -0.042, -0.07 in the
  bundle's frame, -x the child's right), 3.6 cm across (`MARK_ON`; it was 6
  cm over the heart), still laid on the wool (`_mark_patch`), which may only
  move it a centimetre now to find flat wool (`MARK_SEEK` 0.01; it was 8 cm,
  and went down to the heart). The grown hero's is on the right of his neck.
- **2. Bram's waking speech** isn't changed: a new version went to Gary to
  approve first.
- **3. The hero puts it off himself** (`ThornwoodShelter.after_lesson`): he
  starts to ask, the picture goes close on Bram (head down, his hands not
  steady: Thornwood `_tremble`), a line in italics says he hasn't slept since
  the festival, and the hero says "...Not tonight, then."; Bram: "Not
  tonight." / "Thank you, Sprout." It was Bram's fourth "not yet".
- **4. The shelter** (`ThornwoodShelter.night`): "I keep hearing that bell."
  for "I keep seeing him fall." (he was in the tunnel when Tam fell), Bram's
  "I heard it too."; Bram's line for Tam from the old campfire ("Tam ground my
  flour..."); "instead of in here" for "instead of a cellar".
- **5. The vow on the ridge** (`Thornwood._ridge_vow`, after "There she is.
  Solhaven." and, if Gary's ridge film plays, after it, in the game): the hero
  looks back the way they came and says what he wants by `temper_now` (new:
  the latest of the attic's and the shelter's answers; a save from before
  takes resolved, then angry, then afraid, whichever was chosen), and Bram:
  "We'll come back, Sprout. I swear it on the Lantern." (the old riverbank's).
- **6. The hound's prints** (`Thornwood._hound_sign`, in `_road_meeting`
  before Dask): Bram stops at a hound's prints (`_paw_prints`: a print every
  34 cm left and right of `HOUND_TRACK`, pads and claws pressed into the mud
  by a multiply shader, `PAW`), kneels, a hound gives tongue a long way off
  (`cry_hound`, -15 dB), and his "A hound that's chasing gets braver with
  every step." is Dask's rule before the player meets it.
- **7. Dask's "...Why?"** gets an answer, "Corin's mam has a note too." or
  "Tam would have." (`dask_why`), and Bram answers it before his "Morne.".
- **8. The mirror** (`AshfordP1.REFLECTION`): the hero no longer knows he's
  unbound ("we can't have player as only one"); "Because Bram's told me to..."
  and "He's never once told me what the answer is...". His thoughts are "I"
  (the mirror, and Tilly's moth in `Ashford`).
- **9.** "The last day of the Age." over the attic; "go to waste." without its
  "!"; Morrowen's "But a borrowed death is never paid in full."
- **10. Tam's page in Morrowen's Ledger** (`LedgerEntries.PEOPLE`) after the
  Reckoning ends "Seventy crowns borrowed. Paid in full."
- **11. The hooded figure at the look back** (`AshfordNight._collector_glimpse`):
  the White Sky's hunter (`WhiteSky.Hunter`), down the hill off to the side
  of Corin's way (`COLLECTOR_DOWN`, `COLLECTOR_SIDE`), its hood turned up the
  hill, a cold light just on it, for `COLLECTOR_STANDS`; then a soft gust and
  it burns away cold, as on the walk out. Nobody looks at it.
- **12.** `docs/script/v7_prologue.md` brought up to date (the turn's six
  parts out of Bram's lesson, Kaethis and Orlanthe in the writers' notes,
  Gary's three move films not to be made), and the voice sheet remade
  (`tools/vo_sheet.py`).

**Checked:** `load_all`: 0 failed. `white_sky_test` whole, headless: PASS.
`white_sky_look ... mark` drawn: the mark laid at (-0.052, -0.070) of the
bundle, 2.2 to 5.2 mm over the wool, beside the jaw on the child's right.
`white_sky_sounds_test`, `voice_lines_test`: ok. `film_test` headless, with
`storyboard`: the look back (the gust heard), the shelter (`choice=1`: the
bell, "I heard it too.", Tam's line, "...Not tonight, then."), the road
(`choice=0` and `choice=1`: the prints, the hound, the answer to "Why?" and
Bram's to it; and sent home) and the ridge (the vow by `temper_now`'s
fallback); drawn (`keys`, the phone link's renderer) at each new line.
`hillside_shot -- collector` (new): the hooded figure from the last shot of
the look back, standing and burning. The prints were first a multiply
shader, which the phone link's renderer drew as black squares, and laid on
the smooth height, under the drawn ground where it dips: now a picture with
see-through edges on `ground_y`. Bram's close shot was reframed twice to have
his bowed head and hands in it (`eyes_on`, down at the table).
`p1_v7_test stop=street` and `story_rules_test` fail as they did before
these changes (the first still waits for the attic the old way, before the
snow; the second, three duel-target rules): not touched here.

### Young Bram's Smart Mesh body (27 November)

Gary's `younger_bram.glb`, "heres the younger bram made with smartmesh and
with animations": Bram in his heavy coat for the Night of the White Sky,
remade in Tripo's Smart Mesh (Quad), 50,044 triangles, a Mixamo rig of
Tripo's own (65 joints), a 4096 colour picture with Tripo's normal and
roughness-metal maps at 4096. Standing in an A-pose with open hands; grey
hair tied back, a grey beard, snow on his shoulders. It has **no clips in
it** (Tripo's moves never reach the file Gary downloads), which for a person
doesn't matter: he keeps the 30 moves the game's Bram-in-his-coat had.

**Built** with `tools/rig_person.sh` (new: Player A's build, for anyone):

    tools/rig_person.sh bram_coat younger_bram.glb --name Bram --height 1.84 \
        --maps "--eye=-0.0646,1.7143 --eye=0.0020,1.7112"

the turn baked, the vertices welded, the standard skeleton at 1.84 m with
every clip of the model it replaces carried across, the maps kept at full
size, the paint of his coat on the underside of his sleeves taken off
(`clean_under_arms.py`: a dark smear about 400 cm² on each), and the maps
put right (`maps_follow_paint.py`, which gained three things here):
- `--eye X,Y` for eyes the finder can't tell from grey hair, and an eye the
  maker painted (not repainted by us) is made wet over its open almond;
- hair: Tripo gave his hair and beard roughness 0.08 (wet glass), every
  strand's edge a white glint; on the head what isn't skin or an eye is
  brought up to 0.65 (`--hair-roughness`), and anywhere what isn't metal or
  an eye to 0.35 (`--floor`: the snow on his shoulders was 0.06);
- hands: his are painted darker than his face, so they weren't taken for
  skin and kept their gloss (0.35, wet clay); on the hands the skin's hue is
  enough. Player A's maps are unchanged by these (his hair was 0.83, his
  hands 0.74).

**Fitted to him** (`Figure3D`): his fingers move with the clips now (off
`FROZEN`: Tripo's own rig fits the hands, `tests/hand_freeze_peek.gd`); his
mouth (`MOUTHS`) found by its paint, the beard hiding his lips from the
profile, 2 cm over the Head bone and 1.1 cm to his right; his arms
(`POSTURE`): the idle hung his right hand into the flare of his coat, now
both hang 16 degrees out. In the White Sky (`WhiteSky`): the child held
2.8 cm further out (`CRADLE`, his coat stands further from his chest bone),
his left hand a centimetre lower under it (`TUCK_HAND`), his palms 3 cm
further out along it as he picks it up (`PALM_AT`: the body check found his
left wrist 2.6 cm into its end), and his right
elbow higher as he takes the card and draws the blanket over it
(`TAKE_ELBOW`, `TUCK_OVER_ELBOW`): his wide sleeve went 4 cm into the bundle.

**Checked:** `tests/held_child_probe.tscn -- carry knee hand arms` PASS;
"WHITE SKY PLAY: ok"; "STEPS: ok"; "CLIPS CHECK: 0 missing or wrong";
`tests/gait_probe.gd`, `tests/stance_peek.gd`, `tests/face_sheet.tscn open`,
`tests/white_sky_look.tscn`, and the whole night played through with the
body check (`tests/white_sky_test.tscn -- <dir> 4 body`, headless: PASS,
nothing through anything).

### The Infernal Warg's model (27 November)

Gary's `infernal_warg_Model.glb`, the job on Still to Make since 18
November (its painting and cut-out were in; a bigger Blazehound stood in for
it): Tripo Smart Mesh, 53,740 triangles, a 4096 colour picture with its
roughness-metal and normal maps, and Tripo's four-legged rig of 33 bones,
but **no clips**. A creature of brown stone with a mane and a tail of white-hot
flame, molten drool, its right forefoot raised mid-stalk; 1.0 m nose to tail
and 0.68 m high as made (the duel sizes it by that: `creature_h` 2.6, a
second stage).

**Built:** `tools/glb_bake_turn.py` (facing +Z), `tools/creature_clips.py
--kind warg` (new kind; its eight clips, below), `tools/glb_weld.py` (115,727
vertices to 62,501), `tools/split_creature.py --glow` (the atlas at 4096,
the maker's normal map at 2048 and roughness at 1024, and the flames as the
glow map: 17% of the atlas). `infernal_warg` loses its `stand_in` in
`DuelCards`, so it stands as itself everywhere: the duel field, its 2D
art, the White Sky's first flash (`WhiteSky._flash_model`, where it gallops
at Bram, spectral).

**Its clips, made by hand from its bones** (`creature_clips.hound_clips`,
the `"hound"` set, any four-legged creature with the bones named in
`KINDS`): idle (deep slow breaths, the head weaving, the jaw panting open,
once a cycle a snap of the head toward something), attack (gathers on its
haunches, then a pounce off the hind legs with the forelegs reaching and the
jaws wide, snapping shut at the end of it), hit, defeat (staggers, goes down
on its right side, the head last), spawn (rises out of a crouch, a shake, a
roar), run (a gallop, forelegs one after the other, then the hind pair),
victory (rears, paws the air and howls) and guard (crouched, a growl in the
jaw). Which way a joint lifts or drops a paw was measured on the model (its
forelegs stand angled forward, so a foreleg's lower bone turned forward lifts
the paw). **`plant`** (new, on for the warg): after each frame's turns, the
whole creature is lifted by however far any part of it went under the
ground (the skin worked through, on every low vertex and one in six of the
rest), so a crouch or a fall never puts a foot or a flank through the floor.

**Its tail has no bones** (Tripo's rig put none there), so it moves with the
body only. The Root bone carries the hindquarters and tail; Head_0 the chest
and both forelegs; Head_2 the head and mane; Head_3 the lower jaw.

**Checked:** close stills in the game's light (`tests/creature_peek.tscn`,
each clip); the White Sky's flashes (`tests/white_sky_look.tscn ... fight`:
it charges at Bram in the first, galloping, as smoke); the played duel
headless ("WHITE SKY PLAY: ok"); the card test ("PHASE C TEST: PASS", now
checking the Warg has its own model); a duel built to call it
(`tests/creature_shot.tscn ... infernal_warg`, which now reaches a
second-stage Ascension by putting its whole line in the deck).

### Player A's Smart Mesh body (26 November)

Gary, 25 November, after asking what Tripo's "Model" and "Mesh" are: "ill
create player a again with mesh and add animations through chatgpt like i
did before and you let me know which is better", then his `PlayerA.glb`, and
to the comparison: "yes then pop him in the game and give me the updated to
do list for the other characters".

**What his file is.** Tripo3D's Smart Mesh (not its High Detail Model, which
every person in the game was made with until now): quads, 27,393 places on
the body (54,386 triangles; the model he replaces had 19,225), a Mixamo rig
of Tripo's own, 65 joints, the library's 22 clips, one 4096 colour picture
and no other maps. Made from the same front picture, standing arms down.

**Which was better** (measured before anything was changed; the renders are
this session's own, a plain z-buffer over both files):
- The body: a real nose, mouth and ears, hair in locks, five separate
  fingers. The old one's face and hands were a lump under their paint.
- The bend: with both bodies playing the same sixteen clips, the share of
  the surface stretched to half again its length or crushed to half was
  0.21 % on the new against 0.84 % on the old in the walk, 1.66 against 2.57
  in the cheer, 0.52 against 0.95 in the wave, and so through the list. Arms
  up, the old one's sleeves tore open at the armpits; the new one's stay
  whole.
- The rig: it fits him (every joint's rest skin matrix the same turn and
  lift, the finger joints 3.5, 2.5 and 2.3 cm apart along each finger). The
  26 October file's stood a quarter turn off its mesh and was thrown away.
- Against it: its eyes were one glassy pale blue, no white and no pupil; a
  dark patch of the waistcoat's paint lay on the underside of each sleeve
  (where the arm had hung against him in the picture); its own clips were
  stiffer than the ones he had (the arms hardly swing in its walk, its wave
  stops at the chest: the hand 16 cm under the head's joint against 5); no
  freckles and no card case on his hip (the freckles and his scar painted
  back the same evening, below; the card case to come as a prop of Gary's);
  no normal or roughness map (Tripo's, from Gary that evening, below).

**How he's built** (`tools/rig_player_a.sh <PlayerA.glb>`, one command;
built twice here, the second from the first, to the same vertex in nine
clips):
- `tools/glb_bake_turn.py`, as for Hale: Tripo's quarter turn on the nodes.
- `tools/glb_weld.py` (new): every quad came with its own four corners,
  113,956 vertices; the ones alike in every way are made one, 60,303.
  `--drop-clips` leaves the library's clips out.
- `tools/rig_character.py --borrow <the Player A in the game>:<all 30>`:
  he keeps the clips he had (the motion-captured 21, the game's, Bram's lift,
  get_out_of_bed), fitted to the new skeleton. Other models borrow his by
  name at run time (`Figure3D.DONORS`), so the set had to stay whole.
- `tools/paint_eyeballs.py` (new; `tools/atlas_paint.py` under it): each
  eyeball found by its paint (cool where skin is warm), the opening between
  the lids measured (17.7 mm of paint wide, 7.7 open), and a white, an iris
  and a pupil drawn front-on in the model's own metres: pale silver-grey
  with a dark rim, as his sheet on the Cast tab says ("unusually pale
  silver-grey eyes"), six tenths of the paint's width so the upper lid
  covers 2 mm of its top and the lower lid its foot, the pupil 42 % of the
  iris (at half the width and a small pupil he stared out of his portrait).
  The lids are the model's own and aren't touched. (`paint_eyes.py` is for
  the other case, Bram's: no eyeball and the lids painted shut.)
- `tools/clean_under_arms.py` (new): each arm read as a sleeve round its
  bones; a texel on the half facing the body is a stain when it's far from
  the arm's own colour at that length and nearer the torso's beside it, or
  under half as bright; each takes the paint of the sleeve's outer side
  straight across the bone, toned and feathered in. 29 and 37 square
  centimetres, 10 to 18 cm down from each shoulder.
- `tools/paint_face_marks.py` (new, the evening of the 26th: Gary's "2 yes"
  to painting them back): the light freckles over his nose and cheeks and
  the old scar through his left eyebrow that his sheet gives him. Placed
  from the eyes (found on Tripo's untouched picture, `--eyes-from`, kept
  aside by the build before the eyes are painted) and worked on the face in
  metres. 170 freckles and 130 smaller, fainter ones, thickest over the
  bridge of the nose and the tops of the cheeks, none on the lids or under
  the nose, each darkening and warming the skin's own paint; a texel's
  chance goes by the skin it covers, or the ridge of the nose, which the
  atlas gives few texels, comes out bare. The scar is found from the brow's
  own dark paint (46 mm long, 4.4 thick where it crosses, six tenths of the
  way out): 9 mm, slanting out at the top, pale, bowed a quarter of a
  millimetre. A face texel covers 0.65 mm, so this is as fine as his
  picture can carry: a freckle is two to four texels. Seeded (`--seed 7`),
  so a rebuild paints the same face.
- **No normal or roughness map.** The 26 October model's maker's maps
  (`player_a_normal.png`, `player_a_mr.png`) were laid out for that mesh and
  are gone, and his new file came without any. One made from his colour
  picture (`tools/derive_creature_maps.py --person`) was tried and taken
  out: a Smart Mesh atlas is 5,796 islands a few texels across (a High
  Detail Model's is about a hundred), the slopes worked out inside one
  don't agree with the next, and his face came out in blocks in his
  portrait. Don't derive one for a Smart Mesh model.
- **His maps, Tripo's own (the evening of the 26th).** Gary put the same
  model through Tripo's PBR (`new_player_a_model-2.glb`: the same vertices,
  UVs and colour picture, plus a 4096 normal map and roughness-metal map).
  `tools/rig_player_a.sh` builds from it: `rig_character.py --normal-map
  --mr-size 4096` (the roughness kept at the atlas's size: at the usual 1024
  one tiny island's runs into the next; VRAM-compressed, a 4096 takes what a
  2048 does), then `tools/maps_follow_paint.py` (new) after the paint:
  - where Claude repainted, the maps follow: the sleeves' patches had the
    waistcoat's roughness (0.96 and 0.87 against the sleeve's 0.64) and get
    the sleeve's, their bump eased flat; the eyeballs flat and wet (0.22);
  - Tripo's PBR makes its maps from the colour, which on skin was wrong two
    ways. His skin came glossy (0.50 in the middle; Bram's is 0.80, Hale's
    0.69) and in the portrait he looked oiled: lifted to 0.76, which parts
    are shinier kept, and nothing on the front of the face under 0.70 (the
    dark tail of his left brow, not taken for skin, was a wet spot). And
    every hard edge in the paint stood up as a ridge (brows, hairline,
    painted strands, the collar), white slashes in a low light: each
    texel's tilt eased under 0.10 on his head and on skin, 0.40 elsewhere.
  Seen in his portrait and the attic mirror before and after.

**What changed in the game for him:**
- `Figure3D.FROZEN`: he's off it. His fingers move with his clips.
- `Figure3D.HANDS` (the shader's finger curl): measured again off his finger
  joints and skin.
- `Figure3D.OPEN_FLAT`: `{"fingers": 15, "thumb": -30}`. His hands hang in a
  loose curl; opened 15 degrees the fingers come up to the card box's
  bottom as the heel of the thumb does.
- `Ashford.BOX_FIT`: `{"bottom": 0.023, "carry": "right", "one_hand": true}`.
  The tilt, the level, `lid_over` and `lid_back` were for the old hands
  (a fist and a claw) and are gone.
- `Figure3D.MOUTHS` and `AshfordP1.MOUTH`: Tripo's Head bone is at the base
  of the skull, 6.6 cm higher than the fitted one it replaces, so his lips
  are 3.4 cm under it. The face scale is 0.75: his face is shorter, and at
  1.0 the jaw's drop drew the skin under his chin down through his neck (a
  grey scribble under the jaw in `tests/face_sheet.tscn -- <dir> open
  player_a`).
- `Figure3D.OWN_GAIT`: 1.69, 4.27, 0.86 (his hips are 1.4 % lower).
- `Figure3D.POSTURE` is kept as it was: without it his head rides forward
  of his shoulders in the same clips, as the old body's did.
- `tools/render_portraits.gd` `RAISE`: -0.016 for him (the same 6.6 cm), and
  his portrait re-rendered.

**Checked:** `tests/clips_check.gd` (0 missing or wrong, 69 models);
`tests/model_sheet.gd` (him among the cast, and eight clips);
`tests/hand_freeze_peek.gd` (idle and walk: fingers whole);
`tests/face_sheet.tscn` (shut, open, gasp, wide, smile);
`tests/hand_close_shot.tscn`; `tests/box_hold_probe.gd -- <dir> a` ("BOX
HOLD: ok"); `tests/box_open_probe.tscn` (Bram's hand-over, the lid lifted,
the deck); `tests/crate_take_probe.tscn` (a hand at most 8.2 and 9.7 cm from
its mark as it's taken up, nothing through anything in 281 frames). Then
the play-through as Player A, `tools/play_all_looks.sh <dir>`: the Prologue
to midnight "P1 V7 TEST: ok" (166 stills, no problem lines) and Chapter 1
"SOLHAVEN TEST: PASS" (232 stills, no problem lines), the stills looked
through.

### Gary's 25 November yeses (Morrowen's line, every attack in three shots, a model for the shield)

Gary (24 November, 23:54 and 23:55, to the five suggestions after the build):
"Models: - can tripo3d not do that for us?" and "1 yes 2 yes 5 yes".
`docs/handover/2026-11-25.md` has the whole of it.

- **1, Morrowen's line.** `WhiteSky.DEBT_DUE` is "Twenty years later, the Age
  came to its end... and every borrowed death came due." (it was "...and
  every debt in my book came due.": her first line says every soul in her
  book starts with a debt, so every debt falling due was everyone dying). It
  had no recording, so none is lost: it's line 0006 on the voice sheet, id
  `b2e3e083` now (`docs/script/vo_lines.md`, rewritten by `tools/vo_sheet.py`).
- **2, every attack in three shots, in every duel** (`DuelScreen.staged_strikes`,
  `_staged`, `_gather_shot`, `_deliver_staged`, `_land_shot`). A played duel's
  attack was a push in behind the striker, its back to the lens and what it
  was going for hidden beyond it, then a whip to where the blow landed, and a
  melee blow was a tenth of a second's nudge of the striker's picture, so
  nothing was ever seen to cross the Circle. Now, on the 3D field with the
  cinematic touches on, at Normal and Fast (`STAGE_MAX_SPEED`; Fastest keeps
  the quick way, as does `DuelRules.cinematic` off):
  1. **it gathers its power**: a cut to a close-up from its front quarter,
     low, looking up at it, a slow push in, a key light on it from beside the
     lens (`DuelField3D.key_light`; seen from the front your own Totems have
     the arena's light behind them), held `STAGE_GATHER` (0.55 of the duel's
     seconds) and through its Fate roll; further off through a wider lens the
     bigger it stands, from its other front quarter every other attack;
  2. **it crosses**: a cut to the two of them in one picture
     (`DuelField3D.crossing_shot`), always from your half of the Circle, so
     your Totems are the near ones and the rival's the far whoever strikes; a
     melee striker really goes (`DuelField3D.lunge`, from the film: back on
     its haunches, a leap across, `STAGE_LUNGE` 0.58), a cast blow leaves it as
     it leans in and takes 1.6 times as long to cross (`STAGE_FLIGHT_K`). The
     crossing of a blow that matters (50 or more, a weakness, a critical, one
     that breaks its Totem) is slowed to half for a moment (`_cross_slow`),
     back to speed before it lands so the freeze on the blow still comes;
  3. **it lands**: the cut to the blow comes as it arrives. A melee blow is
     seen from out to the side of the two (`LAND_MELEE_*`): from behind the
     striker, where `shot_close` stands, its back hid what it struck now that
     it's really there.
  Then home as before (`_cam_home_soon`), or straight to the next attack's
  close-up if one follows. A blow on every Totem across is one shot from
  behind the striker with all of them in it, a leap at each in turn, not cut
  to one by one; the later blows of a flurry keep the shot the first left; a
  blow on Life leaps to the rival's line (`_lunge_end`: a stride past it if
  nothing of theirs stands in the way) and is seen from further back; the
  blow that ends the duel cuts home first and has its lean and slow motion
  as it always did, the leap itself now in that slow motion (the clock is
  held slow about a second longer than it was).
  **Which place the crossing is filmed from** (`crossing_shot`,
  `_cross_mark`): three Totems a side stand in each other's way, and the
  film's "first clear place of four" left a neighbour's back across a third
  of the picture. Every place is tried and marked now: over the near one's
  shoulder from four places either hand, and from out to the side three
  quarters on, each low and at three heights above (`CROSS_HEIGHTS`); marked
  down for one of the two behind the lens, under the hand of cards, at the
  picture's edge, too small or cropped, one standing over the other, another
  Totem standing over either or across the foreground, the lens in anything,
  or looking back down the Circle where nothing is painted; the lowest and
  nearest clean one wins. The film (WhiteSky) keeps its own chooser; its
  `_two_shot` and `_hidden` are the field's `two_shot` and `blocked` now.
  **What it costs in time:** about 0.7 s more an attack at Normal (0.4 at
  Fast); a duel between two computers has 37 attacks on average (120 duels,
  most 79), so about 25 s on a duel.
- **A glitch it showed up** (`DuelField3D._tint_model`): a slot's rim-light
  material was given its colour once, by the first glowing Totem to stand
  there, so whatever stood there after it struck in that one's colour: an
  Ashen Drake called where an Elderbark fell gathered its fire in pale green.
  The colour is set every time now. And `_end_charge` asked `is` of a charge
  that had freed itself (a script error on an attack held past the charge's
  whole time, which the longer gather made likely): valid first now.
- **5, the shield.** The prompt is on Still to Make ("4. The taproom"),
  Tripo3D text-to-3D, no rig. When the model comes: the taproom at dusk
  ("eve") is a baked room (`BakedLight`, matched node for node), so the model
  goes in as the shield's replacement and the room is baked again, not as an
  extra node.
- **Models, "can tripo3d not do that for us?"** Mostly, and it already does:
  Hale, the Sun Guard and the hunter came rigged from Tripo with its library
  clips and haven't had these troubles. Player A and Bram are the two that have: Player A's Tripo
  skeleton came turned a quarter round to his mesh and Bram's model came with
  no skin weights at all (26 October, above), so both were fitted by hand to
  the game's skeleton, and their hands and arms have been patched ever since.
  Remade in Tripo in a T-pose with open hands, rigged there and exported with
  its animations, they'd move as the others do. What Tripo doesn't give:
  faces (its rigs have no face bones or expressions), and the one-off moves
  (taking the card, opening the box), which aren't in its library.

**Checked:** `load_all` 0 failed; `duel_cine_shot -- <dir> attack ko call
summon finish staged` problems none (and `staged moving`, the moving camera,
which is the game's default); `duel_monkey -- 4 --3d --speed=1` and `-- 3 --3d
--speed=2` (new: whole duels on the 3D field at a watched speed, headless with
`--fixed-fps 30`) no script errors, no stall, the clock and every striker back
in place, 8 to 38 attacks staged a duel; `duel_monkey -- 4` ok;
`lantern_duel_test -- --checks --speed=1|2|4` (new: no stills, taps the
banners and Continue itself) won at each; `white_sky_test` whole and `duel`
PASS (4 blows gathered, 4 seen across); `white_sky_sounds_test`,
`road_duel_test`, `solhaven_duels_test` ok. No rule, deck or rival was
touched, so no duel's win rate has moved. **Not checked:** anything moving,
or on a Mac or a phone: stills and headless runs only, on the Compatibility
renderer here. The player's four looks don't come into it (nobody of the
player's stands in a duel).

    xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 30 \
        res://tests/duel_cine_shot.tscn -- <dir> staged [only=<case>] [moving] [oldstrikes]   # an attack's three shots; also crossings, gathers
    godot --headless --fixed-fps 30 res://tests/duel_monkey.tscn -- 3 --3d --speed=2          # whole duels, staged
    godot --headless --fixed-fps 30 res://tests/lantern_duel_test.tscn -- --checks --speed=1  # the Lantern Duel, staged

#### Later that day: the switch for the attack shots, the Tripo remake, real footsteps

Gary (25 November, 11:15, to the next five suggestions): "3 yes 4 can you find
them online and use them 5 yes". (3: remake Player A and Bram in Tripo, Claude
writing the prompts and steps; 4: real footsteps; 5: a switch in the duel's
options to turn the attack shots off.)

- **5, "Attack shots"** (`DuelScreen.attack_shots`, `set_attack_shots`,
  `Game.settings["duel_attack_shots"]`: "on", the default, or "off"). In the
  pack's Options (a row under "Duel camera") and in the duel's own Menu. Off,
  the camera stays where it is through an attack at any battle speed: no
  three shots, and none of the older push in and whip either. The striker
  still gathers and leaps across (`_strike.shots` false: `_deliver_staged`
  runs the leap and cuts nothing), which from the usual view is all there is
  to see of whose blow it is; a Totem breaking, a call and a Summon keep
  their own shots.
- **The duel's Menu fits the screen now** (`_build_lab`, `_fit_lab`). It had
  grown to some 1,150 px from 96 down a 1,080 px stage, so its last two rows,
  "Restart this duel" and "Leave the duel", were below the bottom of the
  screen, and the hand's last card was drawn across its lower rows. Now:
  "Duel log" and "Swear an Oath" share a row, as do "Restart duel" and "Leave
  duel"; it is sized to what's in it as it opens and scrolls if a story
  duel's rule and Law make it taller than the stage; and it is drawn and
  tapped over the hand (`z_index` 45, moved to the front).
- **3, the remake.** The steps and prompts are at the bottom of Still to
  Make's Cast tab, and on its list under "3. The attic": a T-pose picture with
  open, separate fingers and open eyes (Tripo's T Pose template on the same
  front picture, or the re-pose prompt in ChatGPT), image to 3D, rigged in
  Tripo's Animate panel and tried there with a walk and a wave before
  exporting, GLB with the skeleton and its animations. When a file comes:
  `tools/rig_villager.sh`, as Hale's and the hunter's were; `reskin.py` and
  `reweight.py` are for a rig that's no good, which is what this is to get
  away from. Then every hand move is fitted again to the new hands
  (`held_child_probe`, `crate_take_probe`, `box_open_probe`, `box_hold_probe`).
- **4, real footsteps: found, not fetched.** The set to use is Kenney's two
  public-domain (CC0) packs, Impact Sounds (single footfalls on grass, snow,
  wood, concrete and carpet) and RPG Audio (ten more): one maker, made for
  games, no credit or fee owed. But kenney.nl refuses this workspace outright
  (403 on every address, its robots.txt included), OpenGameArt's robots.txt
  turns AI agents away by name, and other people's GitHub repositories can't
  be attached to this session; fetching a mirror instead would be going round
  a site that said no. So Gary downloads the two zips himself (on Still to
  Make, "3. The attic") and Claude fits them: `step_<ground>.wav` and `_2` to
  `_4`, 44.1 kHz mono 16-bit, levelled as `tools/make_steps.py` levels its
  own (`LOUD`, `PEAK`), a recording under the same name being used in place
  of the made one. Until then the made ones stand. Looked at and left: the
  npm package `@netforge/asset-library-files` (CC0, but one footstep in it,
  and Kenney's), `com.mavrodiev.asset-library` (four long walks, mixed
  licences), Mixkit (its own licence, long walks to be cut up unheard, no
  wood), the Internet Archive (no Kenney sound packs) and Wikimedia Commons
  (its API refused the workspace: 429).

**Checked:** `duel_cine_shot -- <dir> attack ko call summon finish staged`
problems none (`staged` now ends with `noshots`: the camera 0.00 m from home
through yours and the rival's attack, the striker 3.2 m across, the Menu's
switch, its bottom at 1,064 of 1,080 and in front of the hand);
`duel_monkey -- 2 --3d --speed=2 --noshots` (new flag): 13 and 38 attacks, no
crossing shot, every leap, no script error; the same without it; `duel_monkey
-- 3 --3d --noshots` ok; `lantern_duel_test -- --checks --speed=1` won;
`white_sky_test -- duel` PASS; `menu_test` ok (the Options' new row);
`load_all` 0 failed. **Not checked:** on a Mac or a phone, or moving.

#### The afternoon: the Options in two columns, and the knocks

Gary (25 November, 12:52, to the list after the switch): "3 yes 4 yes". (3:
"Put the Options page in two columns so nothing needs scrolling." 4: "Use the
wood and metal knocks in the Impact Sounds pack for the crate, the box lid
and doors.")

- **3, the Options in two columns** (`PauseMenu._options`, `OPT_TWO_ROOM`).
  It was one column of some 25 rows, two screens tall: at 1600 x 900 it ended
  half way down "Attack shots", with the reading time, the 3D field, both
  speed buttons and the saving below the fold. Now, where the panel is at
  least 1,760 of the menu's units wide (a Mac, or a phone held sideways, at
  the Normal text size), it's two columns and ends on the screen: sound,
  text, the picture and the speed buttons on the left, the duel's rows and
  the saving on the right. What it took to fit:
  - names 264 wide for 300, choices 176 for 200, sliders as wide as the
    column leaves them and 56 high for 64, switches 60 for 72, the plain
    buttons 64 for 96 (the height the choices always were);
  - a row's note under its buttons and not beside them; a long switch as a
    short name with its bracket as small words under it (`_check_noted`);
    "Summon videos" on a line over its four buttons; "Text and buttons size"
    is "Text size";
  - the two speed buttons side by side ("Test speed (about a minute)",
    "Copy the speed log"), which is the row that lets it end on the screen;
  - the small print split to the columns' feet, and the last launch one
    faint line the page's width.
  It measures 836 of the menu's units tall, in 903 on a 16:9 Mac, 1,023 on a
  16:10 one and 868 on an iPhone held sideways (the home bar takes the rest).
  At Larger and Largest there isn't the width or the height for two, so it
  stays one column that scrolls, the same rows in the same order. A phone's
  rows are a little lower than they were at Normal for it; Larger gives the
  roomier one-column page back.
- **Found doing it, and put right:**
  - *The menu ran off the right of the screen at Larger and Largest, on every
    page*: Resume cut short, every switch's knob off the edge.
    `SafeArea.fit` asked for the right width while the tabs were still full
    size, so the panel was held wider by them; `_fit_tabs` then made the tabs
    smaller, and nothing brought the panel back in (a Control doesn't shrink
    by itself). `_refit_panel` does, at the end of `_fit_tabs` and after a
    page is put up; `_clear` hides the page it frees, so a wide page (the
    Deck's) can't hold the panel wide under the page after it for a frame.
  - *Picking a text size left the page as it was laid out*: two columns at
    Larger would have run off the side and the foot. The page watches the
    screen (`SafeArea.watch`) and lays itself out again when the number of
    columns changes, the same for a window pulled to another shape.
  - *At Larger on a Mac the one-column page scrolled sideways* by the length
    of "Keep the frame rate smooth (draws fewer ...)": under `OPT_LONG_ROOM`
    the long switches take the short name and the note there too.
- **Found, and not put right (they're pages of their own):** at Largest the
  Deck and Codex pages are wider than the screen (the Deck 255 of the menu's
  units over on a Mac, 130 on a phone; the Codex 216 and 91), the Deck 7 over
  at Larger on a Mac. `screen_fit_test ... ui=1.3` says the same of the Codex
  on the code as it was. Offered to Gary as a suggestion.
- **4, the knocks: waiting on the two packs**, with the footsteps. The Mac
  wasn't connected when looked for (twice), and nothing was in reach of this
  workspace. Nothing built for it yet.

Checked: `tests/options_page_test` (new: presses the page's own text size
buttons Normal, Larger, Largest, Normal; every row there; in two columns
nothing off the page or over anything else; never a sideways scroll; the
panel on the screen on the Options and, bar the two above, every other page)
at 1600 x 900, 1440 x 900 and 1278 x 590 with `--phone
--safe-area=88,0,88,32`: ok. `menu_test` ok. `screen_fit_test only=world` on
a phone's shape: ok at Normal; at `ui=1.3` the same two Codex lines as
before the change, no others. `load_all` 0 failed. Stills are the
Compatibility renderer's; not seen on a Mac or a phone.

#### Mid-afternoon: the Deck and Codex at the big text sizes, small hits in two shots, a phone starts on Larger

Gary (25 November, 14:26, to the list after the Options): "1 yes 3 yes 4 yes
- also is the still to make list upto date?" (1: "Make the Deck and Codex
pages fit at the Largest text size. They run off the right edge now." 3:
"Show small hits in two shots and keep the close-up for big ones." 4: "Start
iPhones on the Larger text size, since Normal is small for thumbs.")

- **1, the Deck and the Codex at Larger and Largest.** Three things held the
  menu's panel wider than the screen there:
  - *The card grid's columns were a ratchet* (`Codex.Grid`). Its
    ScrollContainer had the sideways scroll DISABLED, and a ScrollContainer
    like that is at least as wide as what's in it; the grid's columns are
    counted from the scroller's width (`_fit_columns`), so once it had been
    eight columns wide it held the panel eight columns wide for good,
    whatever the text size became. It's `SCROLL_MODE_SHOW_NEVER` now (no bar,
    and no minimum handed up), and the columns follow the panel down.
  - *The Deck's top row* (title, the deck's make-up, "Add cards from the
    Codex") was 1,592 wide whatever the panel was: the make-up line wraps
    (two lines fit the row's height), in `_deck` and `_first_deck`.
  - *The Codex's filter row* (the filters and the count) is an
    HFlowContainer: at Larger the count drops to a line of its own, and with
    every filter showing the buttons wrap too.
  Measured after: every page's panel is the width `SafeArea.fit` asks for at
  Normal, Larger and Largest, on a 16:9 Mac, a 16:10 one and an iPhone held
  sideways (`tests/options_page_test`, which now walks every page at every
  size, shoots the Deck and the Codex, and checks no card runs off the
  grid's side; its `WIDE_PAGES` list of known faults is gone).
- **3, small hits in two shots** (`DuelScreen.small_two_shots`,
  `_big_coming`, `STAGE_SMALL_GATHER`). The close-up of the striker gathering
  (shot one of three) is kept for an attack that could matter: it rolls the
  die, strikes a weakness, could do `HIT_STOP_DAMAGE` (50) or more, could
  break its Totem or end the duel (`DuelGame.preview_attack`, what it does if
  nothing answers it), or falls on every Totem across. That's the test
  `fx_totem_hit` makes as the blow lands ("big"), asked beforehand, since
  the close-up comes before the blow is known. Anything else is a small hit,
  in two shots: the cut to the two of them as it begins (`_cross_place`,
  the camera held on them, creeping in, while it gathers for 0.3 s of the
  duel's time in place of the close-up's 0.55), the leap across the same
  shot with the push in and the look round (`_cross_push`), then the cut to
  where it lands. One cut fewer and about a fifth of a second sooner.
  `_deliver_staged` keeps the early shot unless the blow goes somewhere it
  wasn't aimed (a Guardian stepped in: `crossed3`) or something has had the
  camera since (an answer's own shot: `cross_moves`), when it cuts again as
  it always did. "Attack shots" off is unchanged (no cuts at all); Fastest
  is unchanged (not staged); the films and the Night of the White Sky stage
  their own. `small_two_shots` false, the tests' `oldsmall`, is every staged
  attack with its close-up, as it was.
  - *Found doing it:* **a move's name ran off the side of the screen** in
    any shot that has your own Totem at the picture's edge (the two of
    them, from your side): it's set 330 out to your Totem's side.
    `MoveLabel._keep_on` keeps it wholly on the screen, in the three-shot
    crossing as well.
- **4, a phone starts on Larger** (`SafeArea.default_ui_scale`,
  `PHONE_UI_SCALE` 1.15). Only a pick from the Options writes
  `Game.settings.ui_scale`, so the default is what a phone that has never
  picked gets: Larger, from its next launch (one that picked Normal keeps
  it). A tablet keeps Normal (a screen of 7.5 inches or more, by
  `DisplayServer.screen_get_dpi`; not checked on a real iPad, and the game
  isn't built for one); a test's `--phone` is a phone. At Larger on a phone
  the Options are the one column that scrolls, with the taller rows. Every
  screen at Larger on an iPhone's shape: `screen_fit_test ... --phone
  --safe-area=93,0,93,32 ui=1.15`, ok, 34 stills.
- **The Still to Make list, checked against the game** (his question). Not
  up to date in these, all put right in the doc the same hour:
  - *every voice job's line numbers from the attic on were three behind the
    voice sheet*: three lines went in at the Night of the White Sky on 19
    November and the sheet renumbers. Shifted by three, every job's count and
    speakers match the sheet exactly (549 to record, 22 in; the list said
    550 and 18);
  - *Heart Lure and Dread Howl were still down as cards to paint*: their
    paintings came on 18 November;
  - *the map of Veyl was ticked by him and still on the list*: it came on 8
    November (1,672 x 941, so a 3,840 x 2,160 one is on the 4K list now);
  - *the frame-rate question* asked for what he answered on the 24th (a Mac,
    60 to 120 fps, 64 GB): it asks for the speed log now;
  - *the second merchant cart* was "when you make it" and has been in since
    October; five models at 2K weren't on the 4K list (Tobin, the baby's
    bundle, the shelter's door, Dask's crossbow, Tamsin's stall);
  - *eight scenes said "Nothing left to do"* lower down while the list at
    the top has voices and 4K remakes for them; the White Sky's section said
    nothing was left to record.
  The Done tab had nothing after 18 November: 19, 24 and 25 November are in.
  What was checked: every model, card painting, voice line, film, music
  track and arena piece the list names against the files in the game (the
  cards by `DuelCards.CARDS` and each deck's list; the voices by
  `docs/script/vo_lines.csv`; the 4K lists by each model's own texture
  size). What wasn't: whether a painting he was asked to repaint has been
  (Rook, Maelis, Eiran), and his answers still owed.
- **Found, and for the next session:** `tools/play_all_looks.sh` (his
  standing rule, every update played as looks A to D) ran `ashford_test
  ... opening` for its first half, which has timed out waiting for the
  mirror since the walk to the washbasin became the player's in
  mid-November (the README of the 15th says so and nobody mended it): four
  of its eight runs failed every time. It runs `tests/p1_v7_test` now, the
  Prologue from New Game as a player plays it, `STOP=` to end it early.
  And two per-frame checks in the White Sky (`_tiny_step`, `_hold_palm`)
  asked `_bram is Figure3D` of a freed figure once the memory was skipped
  to its end, an error a frame until the scene went (a test's skip only:
  the game's can't be skipped): `is_instance_valid` first.
- **Also found, older than today:** a shield's bubble round a Totem that's
  behind the camera for a frame (a cut close in on another) was drawn
  millions of pixels off the screen, where the engine can't fill it
  ("Invalid polygon data, triangulation failed", a few times a duel, with
  the old staging as well): `DuelViews.ellipse` skips it.
- **Checked** (the final code unless said): `load_all` 0 failed.
  `options_page_test` at 1600 x 900, 1440 x 900 and an iPhone's shape: ok
  (every page's panel on the screen at Normal, Larger and Largest; the Deck's
  and the Codex's stills looked at). `screen_fit_test only=world ui=1.3` on a
  phone's shape: ok, where it had two Codex faults this morning; the whole
  of it at `ui=1.15 --phone`: ok, 34 stills (before the Deck and Codex
  change). `menu_test` ok. `duel_cine_shot attack ko call summon finish
  staged`, `staged moving` and `staged` again at the end: problems none
  (which attacks are two shots and which keep the close-up is pinned in
  `_staged_all`). `duel_monkey -- 2 --3d --speed=1` headless: two whole
  duels, 13 and 38 attacks, 7 and 25 with the close-up, 6 and 13 in two
  shots, no script error, the clock and every striker back in place; the
  first of them drawn at Fast, the same counts; `--noshots`: no shot taken.
  The first duel is 38 frames shorter than with `--oldsmall` (1.3 s over six
  small hits). `lantern_duel_test --checks --speed=1`: won. `road_duel_test`,
  `solhaven_duels_test`: PASS. `white_sky_test ... duel` headless: PASS (the
  drawn run didn't finish in its 25 minutes here; 28 s of the duel with no
  error). `white_sky_sounds_test` ok. The Prologue to the street as Player
  A (and, before he said not to, as B, C and D): ok, the stills looked at;
  Chapter 1 as A (before the two guards in the White Sky and the bubble's)
  and as B: PASS. Not checked: a real Mac or iPhone; anything moving (the
  two-shot hit is judged from stills and timings); a drawn duel at Normal
  from end to end (one frame a second here).
- **Player A only from now on.** Gary, 17:37, seeing the game being played
  as looks B, C and D: "you only need to worry about player a dont add
  anything for b,c or d well add the later once the game is done". His
  22 October rule (every update played as all four looks) is Player A's
  alone now: `tools/play_all_looks.sh` plays look A unless looks are named,
  and nothing is to be built, fitted or listed for B, C or D. (Dask, Wren
  and Ironvault's hunters wear those three models as people in the story;
  they aren't the player's looks, and their jobs on Still to Make stand.)
  The runs as C and D were stopped when he said it.
- **The two Kenney packs came that evening** (he shared the two folders
  with the chat): the next section.

#### The evening: real footsteps, and the knocks (Kenney's Impact Sounds and RPG Audio)

Gary's two yeses from earlier in the day ("4 can you find them online and
use them": real footsteps; "4 yes": wood and metal knocks for the crate, the
box's lid and the doors) waited on two free packs this machine couldn't
fetch (kenney.nl turns AI agents away, and that isn't gone round). He
downloaded them and shared the two folders; both are public domain (CC0:
free in a game that's sold, no credit owed). `assets/sfx/SOURCES.md` lists
every file that is now a recording and the recording it came from.

- **`tools/fit_recorded_sounds.py <Impact Sounds folder> <RPG Audio folder>`**
  fits them: one recording per file, summed to mono, trimmed, its tail cut
  where it falls 46 dB under its peak, the rumble under 50 Hz taken off,
  levelled to the loudness of the made sound it replaces (so the mix is as
  it was), saved as 44.1 kHz mono 16-bit WAV. `--list` says what would be
  written; its `FIT` table is which recording is which sound. Nothing is
  mixed or layered. (The packs are Ogg; ffmpeg here can't write Ogg, so they
  are saved as WAV over the made ones, which `Sfx` plays the same.)
- **Footsteps: six grounds are recordings now**, four takes each: grass,
  snow, wood, stone (the pack's "concrete"), the dirt road (RPG Audio's
  footsteps, the only ones on loose ground) and the stairs (the wood steps
  played a tenth faster, so a stair doesn't sound like the floor). Water is
  still the made one: neither pack has a splash. `tools/make_steps.py` now
  makes only the grounds that aren't recorded (`RECORDED`), so running it
  can't write over a recording.
- **The knocks** (`Sfx.prop(sound, gain_db, pitch)`: one of the sound's
  takes, a little quieter than a footstep is loud, pitched a hair up or down
  each time; false, and silent, when the game has no such sound):
  - the crate in the street: `crate_lift` as the hands take it (a wooden
    knock), `crate_set` as it settles on the cart (`ashford_p1.gd`);
  - the card box Bram hands over: `box_latch` (a light metal tick) as the
    lid starts up, `box_open` (light wood) as it comes back on its hinge,
    `box_close` as it shuts (`ashford.gd`, `open_box_lid`);
  - the inn's door as you step out: `door_open` (RPG Audio's own door, a
    real latch and creak, not a knock);
  - Solhaven's Golden Gate: `gate_open`, that door slowed to 0.62 (deeper,
    longer: a bigger door), from `SolSet.open_gate` itself, so every scene
    that swings the gate is heard (it was one made sound in one film).
- **Left silent, on purpose:** doors closing (the pack's "close" is a short
  click that read as a tick here), the attic's trapdoor, the chest's lid,
  the shelter's stone door. Each wants a sound of its own; offered to Gary.
  (26 November: he said yes. Doors shutting and the shelter's door are in;
  the trapdoor and the chest turned out not to be in the game. See below.)
- **Chosen by measurement, not by ear.** Nothing here can listen: each
  recording was picked by its length, where its energy sits and how hard it
  starts, against the made sound it replaces. Gary was sent two clips to
  judge (`footsteps_before_after.m4a`: each ground's old steps, then its
  new; `new_knocks_and_doors.m4a`).
- **Checked:** `steps_test` ("STEPS: ok"), `sfx_test` ("SFX: ok": the seven
  new sounds load and play through `Sfx.prop`, the six recorded grounds have
  four takes of 0.45 s or less); `p1_v7_test` now listens (`Sfx.listen`,
  `_heard`) and fails if the crate is lifted or set down, the inn's door
  opens or the box's lid comes up without its sound; the Prologue to "Tam at
  the mill" and all of Chapter 1 as Player A (`tools/play_all_looks.sh`):
  ok and PASS. Not checked: how any of it sounds.

#### Late evening: the end of Chapter 1 on the map of Veyl

Gary, 22:57: "3 yes" to "Build the end of Chapter 1 on your map of Veyl:
Bram's "Pyreholt's nearest", then choose a kingdom." The script's last beat
of the chapter (v3: "Next time the game opens: dawn. The wagon rolls out of
Solhaven, Turnip in front, Bram at the reins, you beside him, Wren on the
roof. The map of Veyl opens on six kingdoms, a Champion's banner flying over
each." / Bram: "Pyreholt's nearest." / Objective: "Choose a kingdom. (Tap a
banner on the map.)") is in the game.

- **When it plays** (`Solhaven.resume`, `Films.dawn_due`): the first time
  Solhaven is opened from a save once "End of Chapter One" has been seen
  (flag `ch1_done`, and `veyl_dawn` not yet). That is "next time the game
  opens": Continue on the title. After the caption the game still goes back
  to the square, as before. `veyl_dawn` is set, and the game saved, as Bram
  finishes his line, so the dawn is seen once; closed before that, it plays
  again. It starts on black with no place-name card (`starts_black`).
- **The dawn** (`Films.dawn`, `SolSet.set_scene("dawn")`): one shot from
  inside the Golden Gate, the doors open, the wagon already through and
  rolling away south into the sunrise at a mule's walk, the bed rocking a
  little. Wren sits on the canvas's top by its back hoop with her legs over
  the tail, facing the city; Bram and the player sit on the seat at the bed's
  front, two backs seen through the canvas's open ends. All three are
  carried (the spot they sat on moves with the wagon, `Figure3D._seat_at`,
  or the first metre of road stands them up). The warden at the gate turns
  to watch. **It's from behind on purpose:** the wagon is one mesh (its
  wheels can't turn) and Turnip is still grey boxes, and from here the wagon
  hides its wheels' faces and the mule. The Lantern's lamp is out for the
  shot (lit, its glow is a flat white ball against the sunrise). The camera
  starts tilted up a little: level, the strip of bare ground under the
  gate's threshold shows at the foot of the frame.
- **The map** (`scripts/ui/veyl_map.gd`, `VeylMap`): Gary's painting
  (`assets/art/map/veyl.jpg`), always whole on the screen; on a screen that
  isn't its shape (a phone, a 16:10 Mac) the gap is the painting again,
  blurred and dark (made once when the map opens, by shrinking it and
  growing it: a blur drawn every frame was the slowest thing on the screen),
  and the painting's edge fades into it. Over it, drawn by the game:
  - **six banners**, one beside each kingdom whose Seat is still to win
    (Pyreholt, Hrimmark, Glyphmere, Somnara, Stormreach, Umbravel): a pole,
    a swallow-tailed cloth that moves in the wind, the kingdom's name and
    its Champion's on a dark plate under the pole. `KINGDOMS` says where
    each pole stands and which way its cloth flies (read off the painting,
    each on clear ground beside its city, none over another at any text
    size);
  - **the names** of Solhaven (a ring of gold light: the wagon is here),
    Ashford, the Thornwood and the Shardlands (`PLACES`);
  - **the objective**, top left where the world shows it, and **"Back to
    Solhaven"**, bottom middle.
  Until `offer()` it's the painting and the banners alone, so a film's line
  is read over it; `stir(id)` lifts one banner in the wind (Pyreholt's, as
  Bram names it). A banner is a button (a tap, or the arrows and Enter, or a
  pad; the keys start on Pyreholt) and is pressed only where something of it
  is drawn (`_has_point`: its plate, its pole and cloth), since the box
  round one banner can lie over a neighbour's name.
- **A banner opens the kingdom's card**: the Champion's portrait (Gary's,
  `assets/art/champions`), "For <god>, <title>", the kingdom, "Champion ·
  <name>", its Kingdom Law in the duel rules' own words, and, as no
  kingdom's road is built (`VeylMap.BUILT` is empty), "The road to <kingdom>
  isn't in the game yet." and "Back to the map". A built kingdom gets "Set
  out for <kingdom>" there, and the map closes with its id. Esc (a pad's B)
  closes the card, then the map.
- **Decided here, for Gary to change** (the script doesn't say):
  1. *The five other banners.* Only Pyreholt's is in a script ("the red
     banner with a crown of flame": red cloth, `Glyphs` `flame_crown`, new).
     The other five carry the sign of their Seat's god on that sign's colour
     (snowflake on ice blue, the rune circle on indigo, the eye on rose, the
     bolt on gold, the moon on violet), as the Herald's lantern does for a
     Champion with no portrait.
  2. *"Somnara".* The map brief says Oriel's kingdom's name is still to
     decide; the Seat roll on the square's notice board and the Kingdom Laws
     already call it Somnara, so the map does.
  3. *The way back in.* With no kingdom to go to, "Back to Solhaven" hands
     back the square by day (the wagon in the stable yard again), the story
     light stands over the wagon, the objective stays up, and "The map of
     Veyl" heads Bram's list there (`_bram_menu_with_map`; a list item, not
     a line: nothing is said). It opens the map with no dawn and no line
     (`Films.map`).
  4. *Umbravel is last* (the map brief) isn't enforced yet: nothing can be
     set out for. It comes with the first kingdom.
- **The line is on the voice sheet**: row 0431, Bram, "Pyreholt's nearest."
  (`tools/vo_sheet.py`: 572 lines, 550 to record). Every row from the old
  0431 on is one higher.
- **All seven** (his 18 November rule). Lighting: a dawn of its own for
  Solhaven (the sun 6.5° up over the road, rose and gold at the sky's foot,
  mist on the plain, the city in its own shadow). Materials: none new; the
  banners' cloth is shaded fold by fold. Animation: the wagon's rock, the
  three riders carried, the cloths' wave, Pyreholt's lifting as it's named.
  Camera: one slow push toward the gate as the wagon leaves. Effects: the
  blurred surround, the ring of light on Solhaven, the glow behind a banner
  under the pointer. Colour grade: the dawn's (a little more saturation and
  contrast than the plain day). Consistency: the map's words use the game's
  own (the Seat roll's kingdoms, the Convocation's Champions, the duel
  rules' Laws; `veyl_map_test` fails if they drift), the objective is drawn
  where and how the world draws it, the card is the menus' panel.
- **Tests.** `veyl_map_test` ("VEYL MAP TEST: ok"; run once a screen shape):
  the names match the game's, nothing off the screen or over anything else
  at the three text sizes, no banner pressed before the offer, the keys on
  Pyreholt, every banner opening its own card and the card closing two ways,
  Esc. `veyl_dawn_test` ("VEYL DAWN TEST: PASS"; headless for the checks,
  `keys` for stills): opens Solhaven from a save at the chapter's end and
  checks the dawn plays by itself, the riders are carried, no place-name
  card, the map opens, Bram says the script's line and only that, the
  objective, real mouse clicks on a banner, "Back to the map" and "Back to
  Solhaven", the square by day after (wagon home and level, everyone on
  their feet, the light over the wagon), Bram's list, and that a second
  opening goes straight to the square.
- **Not done.** No dust; Turnip isn't seen. (Wheels and hooves came on
  26 November: `wagon_roll`, below.) No kingdom can be set out for.
  Player A only, as he asked.

#### 26 November, just after midnight: doors shutting, the shelter's door, and what the wagon waits for

Gary, 00:42: "2 yes 3 yes" to "Add wheels and hooves to the dawn (needs one
more free download from you)" and "Give sounds to doors closing, the attic
trapdoor, the chest lid and the shelter's stone door (also needs a
download)".

- **3 needed no download** for the parts of it that are in the game: the
  two Kenney packs he gave already hold them (`tools/fit_recorded_sounds.py`,
  `assets/sfx/SOURCES.md`).
  - **`door_close`** (two takes: RPG Audio's `doorClose_4`, the deepest of
    its four, and `_3`, the longest; `_1` is a handle's rattle and `_2` a
    latch's click, which is what made "the pack's close" read as a tick on
    25 November) and **`door_latch`** (`metalLatch`).
  - **The shelter's door in the Thornwood** (`thornwood_shelter.gd`): its
    hinges as Bram pushes it in (`door_open` a little lower: oak bound in
    iron); the door shut and the latch tried as the dark inside comes up
    (the line there says "Bram shuts the door behind them and tests the
    latch."); in the morning the hook lifted, then the door.
  - **The inn's door** shuts behind you in the black as you step out to the
    street (`ashford_p1.gd`): it's shut when the street comes up.
- **The chest's lid and the trapdoor aren't in the game.** They were on the
  list of silent things by mistake: both move only in `Ashford._cellar`
  (v3's P4: Bram's chest, the rug, the trapdoor), and nothing has called
  that since the v7 Prologue (the old part name "cellar" plays the
  Reckoning: `OLD_PARTS`). Their recordings were fitted and wired, then
  taken out again when the film test showed the scene never plays; the
  picks are noted in the tool for the day a lid or a hatch is seen to move.
  The door is oak, too, not stone: the script calls it "a low stone door"
  and Gary's model is an oak door in a stone doorway.
- **A beep where hooves were meant, found and silenced.** The Reckoning
  opens in the cellar with riders pulling up overhead (`_sfx(w, "hooves")`,
  then Bram's "She's early."). The game has never had a sound of that name,
  and no stand-in for it, so `Sfx` played its "no such sound" tone there:
  a twentieth of a second of 880 Hz. It's `Sfx.prop("hooves")` now: silent
  until the recording is in, then heard. (Every sound name the scripts ask
  for was checked against the files, the stand-ins and the made sounds:
  this was the only one with nothing behind it. `crowd_roar` and `lash`
  have no file either, and each already checks and plays something else.)
- **2 waited on two recordings** neither pack has, and **he sent them that
  morning** (10:05, attached in the chat). Both are public domain (CC0),
  Craig Smith's transfers of the USC film school's old optical sound-effect
  library, on Freesound (a free account to download; this machine can't
  fetch from it, and a login isn't gone round). `SOURCES.md` has them.
  - **`wagon_roll`**, the dawn's wheels and hooves: "G52-07-Horse Drawn
    Carriage.wav", https://freesound.org/s/437076. Measured: one
    four-second stretch of wheels and horses on a hard road, repeated (its
    loudness repeats every 3.99 s), nothing over 2 kHz, its first 7 s a
    bump and leader. Cut to the shot: 13.0 to 21.6 s, up over the first
    0.9 s as the picture comes up, 4 dB quieter by 6.6 s as the wagon draws
    away, gone by the black. `Films.dawn` plays it as the roll starts, about
    as loud as a place's own sound.
  - **`hooves`**, the riders over the cellar before "She's early.":
    "R13-27-Horse Gallops and Stops on Stone.wav",
    https://freesound.org/people/craigsmith/sounds/479699/. Measured: one
    horse at a gallop on stone that slows and stops, quiet behind it (30 dB
    under the hooves), its last beats at 7.5, 8.0 and 8.1 s. Cut 3.0 to
    8.6 s: in over half a second (the film shakes the cellar as it starts),
    two and a half seconds of gallop, three of slowing, the stop. **Its top
    is taken off above 1.2 kHz**, as through the taproom's floor: the one
    sound in the game's recordings with any tone-shaping, because as
    recorded it's a horse in the room. Gary has both versions to compare.
  - `tools/fit_recorded_sounds.py ... --extra <the folder they're in>` fits
    them (its `LONG` table: the stretch, the fades, the level, the top cut);
    without `--extra` it leaves them as they are. They're saved as Ogg, a
    tenth of a WAV's size at their length (ffmpeg here writes Ogg now; the
    short ones stay WAV).
  - Not known: how they sound. They're 1930s to 1960s optical recordings;
    the wagon's has nothing above 2 kHz, so it may sound boxy beside the
    game's cleaner sounds. If Gary says so, his sound maker's prompts for
    both are on the Sounds tab.
- **Checked:** `sfx_test` ("SFX: ok": `door_close` and `door_latch` load and
  play); `film_test` now lists the props' and doors' sounds a part played
  ("FILM: heard ..."): `camp only` heard `door_open, door_close,
  door_latch`, `morning only` `door_latch, door_open`, `reckoning only`
  `hooves` once the recording was in (nothing before); `p1_v7_test` fails
  if the inn's door doesn't shut behind you; `veyl_dawn_test` PASS, and it
  fails if the wagon isn't heard; `sfx_test` loads and plays both long
  sounds; the Prologue to "Tam at the mill" as Player A. Not checked: how
  any of it sounds (Gary has two clips:
  `doors_shutting_and_the_shelter_door.m4a` and `wagon_and_riders.m4a`).

### Gary's 24 November play-through notes (the slow spells, Bram's duel, the mark, the card, the crate, the box, the grass)

Gary (24 November, on his Mac): "Game taking a very long time to start /
Game is running slow when morrowen is talking. Taking a while to respond to
movement / Game is really glitchy through brams battle / In brams battle can
we actually see the totems attacking better so it's clearer what is going on.
Add dramatic cinematic to make it look really good battle / When bram takes
card from baby his hand motion is still a little weird and the baby's sigil is
floating above him rather then on him / Every debt in my book came due - is
that possible? / Game even rubbish sluggish and slow to respond to movement
after brams bit / When Bram isn't the bar there is a big glowing something in
the top left that looks weird / Player arm goes through crate before he picks
it up / When you step outside there is a shuffling sound which sounds out of
place / Opening box bram give you players hand distorts in a weird way to open
it / What can we do with the models so all moving actually looks real". Asked
what the frame rate was and how much memory the Mac has: "game ran at 60-120
fps throughout", "64 gb". So the Mac isn't short of anything, and none of the
slowness is the picture's cost as such. `docs/handover/2026-11-24.md` has what
was measured, what was only reasoned out, and what wasn't seen.

- **The slow spells: the frame-rate guard, rebuilt** (`Gfx.Guard`: `place`,
  `_key_of`, `PLACES_KEY`, `LIGHT`, `_fit`, `ceiling`, `_learn`,
  `_smallest_kept`, `UNDO_WITHIN`; `UP_AFTER` 20, was 10). The guard had one
  size for the whole game's 3D and found it by trying: fifteen seconds at the
  screen's own rate, anywhere, and it drew the 3D a step bigger. A title
  screen, a caption on black and a film all hold the screen's rate whatever
  the size, so every light screen talked it back up towards the full
  picture, and the heavy place after it (the snow as Morrowen speaks, the
  duel, the attic after the title card) then ran at the full picture's rate,
  15 to 19 on his Mac, for the nine or ten seconds it took to come down again
  three windows a step; and every try up inside a heavy place that didn't
  hold cost four and a half seconds under 41 before it was undone. Those are
  his three "slow" notes, each straight after a light screen. Now:
  - each place has its own size, kept with the Options (`gfx_places`: the
    snow's walk one place, its duel another, every duel one, the attic, the
    taproom, the street and the green each their own: `PerfLog.at` names
    them) and taken up as the place begins, under its fade;
  - a light place (the title, the start) is never judged, so it can't talk
    the size up;
  - a place far under comes down in one go to the size its frame rate says
    it needs (`_fit`: to 47 frames a second if the cost is the pixels), not
    two steps and wait again: 17 frames a second is at the right size in two
    windows (3 s), where it took six (9 s);
  - a place never seen begins at the smallest size any place has needed and
    works up, rather than at whatever the last place left;
  - a try up waits thirty seconds at the screen's rate (was fifteen), and
    if the next windows are under 41 it's undone at once (1.5 s, was 4.5)
    and not tried again in that place for three days (its ceiling).
  The kept sizes are for the picture as it's being drawn: a window resized
  a good deal, or "Best picture" switched, and they're found afresh.
  `tests/guard_test.tscn` plays all of it with made-up frame rates
  (cases 7 to 9 are new). **Not seen on a Mac**: nothing here has a graphics
  card. `tools/guard_model.py` plays the old rules and the new over a made-up
  ten minutes (title, snow, duel, title card, attic, taproom, street) on a
  machine that draws the full picture at about 18: 25 s under 41 as it was
  (7.5 of them in the snow's opening, 9 in the attic), 6 s in the first
  session with the new rules while the attic is first found, none in the
  session after.
- **The speed log** (`PerfLog`, `scripts/game/perf_log.gd`, new; Options,
  "Copy the speed log"). The frame rate on his Mac has never been seen from
  here, and the one-minute speed test has to be gone and run. This needs
  nothing run: every part of the game says where it is (`PerfLog.at`: each
  part of the snow, the attic, the taproom, the street, the green, a duel,
  each place), and for each the log keeps how long was spent there, the frame
  rate over it and its slowest second, every catch (a frame over 120 ms) with
  where and when, the size the guard had the 3D at, and how long the place
  took to come up; with the machine (its chip, graphics, memory and how much
  was free, the screen and window, what the picture's set to, how much
  picture memory is held) and the launch's marks. Written to
  `user://speed_log.txt` every fifteen seconds and on closing, the session
  before kept as `speed_log_last.txt`. Pasted to a session it says which part
  was slow, how slow, and on what.
- **Morrowen's line no longer takes the walk's taps** (`CineOverlay.say`'s
  `catch`, `waiting`, `line_rect`, `tap`; `WhiteSky._say`, `_tap_snow`). A
  line takes every press on the screen while it's up, so a tap anywhere moves
  it on. Morrowen's opening line is said over a walk that's the player's, and
  isn't recorded yet, so it waits for a tap: until it was tapped away no tap
  or drag reached the walk at all, and the first tap to walk was spent on the
  line. Said while the walk is his, a line now leaves the screen to the walk:
  a tap on the line itself (or E, Space, Enter, a pad's A) moves it on, a tap
  or drag anywhere else walks. Keys always did walk under it. And steered
  during the opening's wide shot, the camera comes down behind him in a
  second (`OPEN_HURRY` 1.0, was 1.6: he was a speck under a camera still a
  second and a half off, which read as the walk not answering); his pace is
  reached in a fifth of a second (`WALK_ACCEL` 6.5, was 4.2, a third).
- **Bram's duel: every blow staged to be seen**
  (`DuelScreen._film_strikes`, `FILM_GATHER`, `FILM_LUNGE`, `FILM_LUNGE_BACK`,
  `FILM_FLIGHT_K`, `strike_goes`, `strike_lands`, spec `film_strikes`;
  `DuelField3D.lunge`, `Slot.lunge`, `lunge_pose`, `LUNGE_*`;
  `WhiteSky.staged_strikes`, `_beat_attack`, `_two_shot`, `_crossing_shot`,
  `_hidden`, `_on_strike_goes`, `_on_strike_lands`, `_slow_now`, `CROSS_*`).
  A film ran every blow at the film's speed, 2.2 times, with a played duel's
  touches off: nothing gathered, a melee blow was a nudge of the striker's
  picture across the screen (from the film's low shot behind it, a jab of a
  metre over in a twentieth of a second), a cast blow crossed the Circle in a
  seventh of a second, an attack's own shot was dropped if the shot before it
  was still being held, and the cut to what was struck came as the blow set
  off, so nothing was ever seen to cross. Now each of the duel's four blows
  is three shots, in the game's own seconds whatever the film's speed:
  1. **it gathers**: close on the striker, low, from its front quarter (Bram's
     own from its side), a slow push in, its power gathering for 0.85 s (the
     charge's motes and glow and its sigil flaring under it, as a played duel
     has);
  2. **it crosses**: cut to the two of them in one picture, from beside
     whichever stands on Bram's half looking into the hunter's (so his face is
     behind the lens), the first place tried from which both are seen clear
     of every other Totem (`_hidden`). A melee striker goes back on its
     haunches, springs and crosses the Circle itself in the field's own space
     (`lunge`: a low leap, squashed and stretched, stopping short of what it
     strikes, and back afterwards); a cast blow leaves it as it leans in and
     takes 1.9 times its usual flight. The camera goes in with the blow and
     time is slowed for the crossing (0.42 for 0.4 s);
  3. **it lands**: the cut to the blow, the freeze, the shake, as before, but
     as it arrives.
  A knockout's slow motion now takes over from the blow's freeze (it was
  passed over while the freeze ran, and most broke at full speed), and once
  the glass has fallen the picture goes wide (`_wide_after_ko`: it sat on the
  empty snow until the next beat). About six seconds more duel in all.
- **"Really glitchy through Bram's battle": cuts, not sweeps**
  (`FILM_SWEEP` 0; `LIFE_CUT_AFTER`). Besides the guard's spells: a new shot
  was flown to over a third of a second from wherever the last one stood,
  across the Circle and through any Totem in the way (the stills caught the
  camera inside the Loomwarden's frame), at every attack, Rite and Doom, and
  a wide shot over 2.4 s. A change of shot is a cut now; only a move within
  a shot glides. And what spills past a Totem onto Bram lands a fifth of a
  second after the blow's own cut: no second cut then, the blow's shot is
  kept and shaken.
- **The child's mark lies on him** (`WhiteSky._mark_patch`, `MARK_ON`,
  `MARK_Z`, `MARK_LIFT`, `MARK_SEEK`, `MARK_GRID`, `mark_at`, `mark_gap`;
  `flat_mark` the before). It was a flat square set 4 mm over the bundle's
  highest point, wherever that was: the bundle is highest over its legs, and
  where the mark is, over the heart, the wool is 2.4 cm lower and falls away
  to either side, so it hung in the air over him. Now it's a patch laid on
  the wool itself, 2.2 mm over it, following its folds (a grid of twelve
  squares a side, each corner on the model's own surface), at the flattest
  place within 8 cm of the heart (the hood's edge crosses under the heart on
  his bundle, a fold 1.5 cm deep, and a mark laid across that was bent in
  two): it lies 2.2 to 4.5 mm over the wool. `white_sky_look ... mark` for
  stills of it, `flatmark` the before.
- **Bram takes the card lower, his palm to his chest** (`WhiteSky.old_take`
  the before; `TINY_GIVE_NEW`, `TAKE_CARRY_PALM`, `TAKE_CARRY_FINGERS`,
  `TAKE_CARRY_ELBOW`, `TAKE_FLAT_NEW`, `TUCK_OVER_WIDE_NEW`, `TAKE_CAM`,
  `_take_cam`). Looked at still by still: the card
  was taken at the height of his chin, so his hand came up in front of his
  beard; he then turned his palm to the ground and carried the card down
  under a flat hand held level in the air, the card out of sight beneath it;
  and his hand left by way of a mark out at his side at chest height, his
  forearm stuck out level. Now the small hand brings the card down to the top
  of his chest (20 cm, was 10.5); his hand keeps its palm to his own chest all
  the way down, its fingers sloping down across him, as a hand does putting
  something inside a coat; the card rides out past his fingertips where it
  can be seen; his hand leaves low, past the bundle's end; and the camera
  rises over him while he takes it (`TAKE_CAM`), since the top of his chest
  is behind his own shoulder from where it stood, which also leaves his
  raised elbow out of the picture (brought down by his ribs,
  `TAKE_CARRY_ELBOW`, his forearm lay 1.6 cm through the end of the bundle:
  `held_child_probe` failed it, so it's kept up).
- **His hands come up as he steps to the crate** (`AshfordP1._take_crate`,
  `_crate_ready`, `_ready_hands_on_the_way`, `CRATE_READY_*`; `crate_ready`
  false the before). He walked right up to it, his front a hand's width from
  its side, his arms swinging as a walk's do: on the last step the hand
  swinging forward went into the crate, and from his sides his hands then
  went straight to its ends through its near corners. Now, over the last
  quarter of a metre, his hands come up just clear of its two ends, so no
  arm is swinging when he gets there, and they come in onto its ends from
  outside. `crate_take_probe ... shot=<dir> view=front|top` photographs the
  reach every third frame.
- **The box's lid is lifted, not followed, and filmed from the box's side**
  (`Ashford._first_deck`, `LID_TAKE_*`, `LID_CLEAR_*`, `_into_box_shot`;
  `lid_follows` and `box_shot_side` the before). The close shot into the box
  was from the player's left whichever hand the box sat on. Player A's sits
  on his right (`BOX_FIT` `carry`) and his left lifts the lid: from his left
  that forearm stood up across the whole picture, a hand's width from the
  lens, its hand cocked over at a right angle, the box behind it. The shot's
  from the box's own side now: the box in front, the hand coming over to it
  from behind. And the hand lay on the
  lid and went up with it the whole of its swing, turning to keep its palm to
  the lid's face: a hundred and five degrees, about a wrist that bends sixty,
  on a hand weighted partly to its forearm. However the elbow was placed, it
  wrung. Now the fingertips take the lid's front edge up and back a hand's
  breadth with the first of the swing, the palm and fingers as they came,
  and the hand comes away above and to its own side as the lid goes on up by
  itself. `tests/box_open_probe.tscn` (new) plays the scene and photographs
  it every other frame from the game's own close shot (`oldlid`: the before).
- **The shield over the bar no longer shines** (`InnRooms._eve_dressing`,
  `bright_rim` the before). The "big glowing something in the top left" with
  Bram away from the bar: his old round shield on the wall over the shelves.
  Its rim was bright new copper, as smooth as the measures', on a wall
  otherwise in shadow: as a Mac draws the room (Forward+, the room's
  reflection probe) it mirrored the windows' daylight and stood out as a
  ring of orange light with nothing round it to say what it was. It's dark
  bronze now, and rough, so it takes the room's light as the leather beside
  it does. Its material only: the room's baked light is matched to its
  things one for one (`BakedLight`), so nothing was added or taken away, and
  the bake stands. `room_bake_shot ... eve` (Forward+) is the still of it.
- **A footfall on the grass, not a swish** (`tools/make_steps.py` `grass`,
  `assets/sfx/step_grass*.wav` made again). The shuffle: the first steps out
  of the inn's door are off its boards onto grass, and the grass's step was a
  swish, 98% of it noise over 1.5 kHz with a sixth of a thump under it; a walk
  across the green was a run of hisses. Now the weight landing and a soft low
  body carry it (half of it under 700 Hz, a few per cent over 3 kHz) with a
  short quiet brush of the blades after. `tests/street_sound_probe.tscn`
  (new) lists everything heard in the first seconds outside and whose steps
  they are: four on grass and five on dirt, the player's and Bram's, and the
  day's bed. Stand-ins all the same: his own recordings would be better.

### What Bram's debt is (19 November, afternoon)

Gary asked "what debt exactly is he taking?", then, of seven ideas, chose
"1,3 and 7": a life for a life, the debt that grows, and Bram's last duel.
`docs/script/bram_debt.md` has the whole of it and where it goes next; only
the Prologue's lines are in the game.

- **Before the Last Page** (`WhiteSky.PAGE_PRICE`): Morrowen, "The child's death
  was already written in my book. The Last Page could save him... but only by
  writing another name in its place." "Write it in my name, then." answers it.
- **Over him with the child** (`OUT_DEBT`): "He walked out of the Shardlands with
  the child in his coat, and the child's death in his own name."
- **On the black, before the last line** (`DEBT_INTEREST`, `INTEREST_BEAT`): "But
  a death that is moved is never paid in full. It gathers interest." It answers
  her opening line ("paying interest on a life they never asked for").
- All four of Morrowen's are to record (0004 to 0007), and Bram's three (0002,
  0009, 0014). Still for Gary: when Bram dies (Claude suggested the end of
  Part 2).

### Three yeses on the White Sky and the bed (19 November, morning)

Gary (19 November, 10:14), to the night's suggestions: "1 yes 2 add to the
still to make list 3 yes if it looks better 4 yes 5 im still not getting what
det exactly is he taking?"

- **1. The Hour's line** (`WhiteSky.MOVE_LINES["call"]`): "Buy me some time.
  That's all I need." for "One more hour. That's all I need.", which only made
  sense knowing the card's name. To record (0008, `63aa6e27`).
- **2.** On Still to Make ("3. The attic"): film himself getting out of a bed,
  put it through Rokoko Vision, send the FBX for Player A. The three Bram
  lines to record are on it too ("Before the attic").
- **3. His arms as he stands** (`AshfordP1.RISE_ARMS_AT` 4.15, `RISE_ARMS_SECS`
  0.75, `rise_arms_down`). The clip stood him with his arms held out from his
  sides; the idle now takes him over as he straightens (at 4.15 s of the
  clip, over 0.75 s), so they come down to hang as he comes up. The clip
  takes 4.7 s now (5.4 without it). `mark_wake_test` takes `9f_coming_up` and
  `9g_stood`; `oldrise` draws the clip to its end.
- **4. Cold sparks** (`Hunter.burn_away`'s `cold`, `_cold_sparks`): as the
  hooded figure comes apart in the gust on the walk out its sparks are
  blue-white, not the fire's orange, so it isn't the duel's burn again.
- **5.** Not built: what Bram's debt is was never said, and it's Gary's to
  pick. Morrowen's three new lines (0004 to 0006) wait on it.

### Gary's notes on the Night of the White Sky, and getting out of bed (19 November)

Gary (19 November), after playing it: "Some of Bram's dialogue at the
beginning makes no sense like he says write it in my name then for no
reason and when he talks to the baby it's not clear he's talking to the
baby"; "Baby's arm goes through its body when it takes card and goes funny
when Bram goes to take the card"; "I like to be able to see the hooded
figure as Bram walks away it adds to the prologue"; "20 years later the debt
came due doesn't really make sense or blend well with the title then coming
up we need to make the whole thing more dramatic whereas the whole prologue
feels rushed"; "With player getting out of bed can you find a video online
you can model it on so it looks more natural". `docs/handover/2026-11-19.md`
has what was measured.

- **"Write it in my name, then." answers something now** (`WhiteSky.PAGE_PRICE`,
  `PRICE_BEAT`, `price_said`; `_ask_move`'s last gate). In the hush before the
  Last Page, Morrowen says what it costs: "His last card was the Last Page.
  It would save the child... but its price is always written in my book,
  under someone's name." Bram's line (his recording, unchanged) is then him
  taking that price on himself. The film's clock stands while she speaks.
- **His words to the baby say who they're to** (`WhiteSky.HUSH`,
  `BEAT_LINES["knee"]`, `HUSH_BEFORE`, `HUSH_AFTER`): "Hush now, little one.
  I've got you." in the crater (a breath on the child first), "Shh, little
  one. I've got you." on his knee (the shot of the two of them held through
  it, 4.6 s); the child coos back after each (`baby_coo`, Gary's three takes).
  Both need recording again: the old words' recordings no longer match.
- **The small arm comes out of the child, not through it** (`WhiteSky._tiny_xf`,
  `_tiny_base`, `TINY_FROM`, `TINY_HIDE`, `TINY_MIN_UP`, `tiny_from_child`,
  `_tiny_cut`; the wool shader's `cut_at`, `cut_dir`, `cut_on`). The hand was
  set off Bram's shoulder and rose along a line of its own: its 23 cm sleeve
  went straight down through the bundle by the child's head, and as it gave
  the card towards him it slid 7 cm sideways and 10 down through the wool
  (measured: where it went into the wool moved 8.2 cm). Now its forearm runs
  from the child's outer shoulder (on the bundle, away from his coat: the
  near one is in the crook of his arm) to the wrist, turns about there as
  the hand moves, never lies flatter than `TINY_MIN_UP`, and the sleeve isn't
  drawn past where it goes into the wool (a straight sleeve turned with the
  arm stuck out of the bundle's far side). `held_child_probe ... hand` now
  measures the arm against the child's own bundle (through it and out again,
  the hand under the wool while it's up, and how far its way in moves:
  2.9 cm, under the 4 cm allowed); `oldarm` draws the old way.
- **The hooded figure watches him go** (`WhiteSky._hunter_watches`,
  `watch_out`, `hunter_watched`, `_hunter_watching`; `Hunter.unburn`,
  `hem_ash`, `_was_mats`; `OUT_WATCH` 4.6, `OUT_GONE` 2.4). From the evening
  of 15 November it burned away at the end of the duel and the rim stayed
  empty. Now, at the shot from behind the rim as he walks away, it's
  standing there again on its own scorch, whole, ash coming off its hem on
  the wind, its hood turned after him; then the gust, and it comes apart
  into ash (its own burn, in a cold light). It isn't finished, which is what
  the ending's line goes on from.
- **The ending** (`WhiteSky.OUT_DEBT`, `DEBT_DUE`, `DUE_BEFORE`, `DUE_AFTER`;
  `_walk_out`, `_close`). Morrowen over him stopped with the child as the
  mark's light comes up: "He walked out of the Shardlands with the child in
  his coat, and a debt in his own name." Then black, the mark alone a breath,
  and her last line: "Twenty years later, the Age came to its end... and
  every debt in my book came due." It ends on the Age ending, which the title
  (Throne of Ages) and the attic's caption ("The last night of the Age.") go
  on from. The mark beats once in the quiet after it, the main theme rises
  out of that (`Music.play` over `DUE_AFTER` + 1.2 s) and the title comes up
  on it rather than cutting in. Both lines are new to record.
- **Less rushed** (19 November): the opening's caption held 3.4 s (2.6), the
  black lifting over 2.2 s (1.4), the wide shot hanging 2.8 s and coming down
  over 5.8 (1.9, 4.6; hurried by steering over 1.6, was 0.9); the look up at
  the tear 1.4 s and held 2.7 (1.0, 1.9); the child seen from the rim 2.4 s
  (1.5); the flash's dark on the rim 1.4 s (0.9); the hunter's reach for the
  child 2.3 s and held 2.3 (1.8, 1.5); the Circle's lead-in held 2.2 s (1.5);
  the three flashes of the fight in slow motion (`FLASH_SLOW` 0.55, with the
  blows' own slow-motion grade) and 0.26 s between them (0.16); "Near dawn /
  Bram is down to his last cards." for "The end of the duel" (it said the
  fight was skipped), held 3.3 s; him on his knee 2.8 s (2.3); the black over
  the mark 2.6 s (1.9); the title held 4.6 s (3.9). The duel's end isn't
  slower: it's timed to Gary's end music.
- **Getting out of bed at a person's pace** (`AshfordP1.rise_pace`,
  `RISE_PACES`, `RISE_EDGE_PACE`, `RISE_PACE_EASE`; `RISE_SPEED` 1.0, was 1.6;
  `RISE_STIR` 1.2, `BLANKET_SECS` 0.75, `STRETCH_SECS` 2.5). The clip (Hob's,
  Tripo3D's library: lying to 1.0 s, sits up and swings the legs round to
  2.8, on the edge to 3.2, stands to 4.5) was played whole at 1.6 times its
  speed: sat up in 1.1 s, on the edge a quarter of a second, up off it in
  0.8. Nothing could be watched from here, so it was set against how people
  are measured getting up: from lying, onto an elbow, then a hand, then
  sitting (a 2023 Scientific Reports study of twelve young adults,
  s41598-023-38779-2); healthy young adults' whole sit to stand 3.3 s
  (Abdolrahmani and Yonetsu, 2016, fifteen young adults on force plates).
  The clip's own stand, 1.3 s, was kept near its own speed rather than
  slowed to that. Now each part has its own pace,
  eased between: the lying still hurried past (2.4x), the sit up and legs
  round at the clip's own speed (0.9x, about 2 s), a real moment on the edge
  (0.28x, about 1.4 s), the stand a touch slower than the clip (0.85x, about
  1.5 s), the last half second (stood, his arms held out from his sides)
  quicker (1.5x) with the idle taking over over 0.5 s (`RISE_LET_GO`). The
  clip now takes 5.6 s from lying to stood (it was 3.1). `tests/bed_probe.gd`
  times it; `tests/mark_wake_test.gd` now takes a still at each part
  (`9a_sitting_up` to `9f_stood`) and prints the clip's time.

### Gary's eight yeses and the frame rate on his Mac (18 November, evening)

Gary's answer to the morning's ten suggestions: "Frame rate: - was on mac -
1 yes 2 yes 3 no 4 yes 5 yes 6 yes 7 yes 8 yes 9 no i want it to run smoothly
while looking the best 10 yes". `docs/handover/2026-11-18-evening.md` has what
was measured and what wasn't. (3, a close-up of the card being taken, and 9,
a "Smooth" picture setting, are his noes.)

- **The frame rate, without a lesser picture** (`Gfx.Guard.on`, `_size`,
  `rebuild_least`, `Guard.last_fps`, `play_fps`; `Gfx.Best`). He was on his
  Mac (an M1) at 15 to 19. Under "Best picture" the guard stood down and the
  Mac drew every pixel of a Retina screen with all the light on. Now the
  guard works under "Best picture" too, and what it does is what the iPhone
  build has always done: fewer of the 3D's pixels are drawn and the rest are
  rebuilt (MetalFX Temporal, Apple's own, from the size it allows upwards;
  MetalFX Spatial below that). Nothing of the light is taken away under
  "Best picture" (the bounce light, the haze and the small shadows stay
  whatever the rate). With the guard off and the rate under 24, a line says
  where to turn it on.
- **"Test this computer's speed"** (Options; `SpeedTest`,
  `scripts/game/speed_test.gd`; the result is also in `user://speed_test.txt`).
  Nothing here has a graphics card, so the frame rate can't be measured
  here. The test stops the game where he is, times the picture as it is and
  then with one thing off at a time (half size, no MSAA, no bounce light, no
  SSAO, no haze, no glow, no shadows, no lamps, no grass, no people, no
  particles, all of them, and each way of rebuilding), puts each back, and
  shows the list with a Copy button. About a minute. His to run where it's
  slow and send back: that says what the Mac is slow at.
- **1. Frost off the ice** (`WhiteSky._brush_ice`, `_frost_puff`,
  `FROST_EVERY`, `FROST_TOUCH`, `FROST_GLINT`, `frost_puffs`): walking along
  a crystal, a few flecks of frost come off it where his coat brushes it,
  out and down, catching the light; warm by the crater's sigils. From the
  crystal's own side as it tapers. (And 25 crystals buried in the snow were
  solid since the morning: `ICE_SHOWS`, a crystal that doesn't show above
  the snow isn't in the way.)
- **2. The hooded figure's cloak in the wind** (`ShardSet.weather(model,
  cloak)`, `CLOAK_REACH`, `reach_k`, `billow_k`; `Hunter.wind`,
  `HUNTER_WIND`): its robe takes the wind as Bram's coat does, all of it
  under the shoulders that hangs clear of the body, more the lower it
  hangs, with a slow heave under the flapping; the wind from in front of
  it, so its tatters stream behind. It wears the normal map made for it
  this afternoon under that, as Bram's coat does (`weather()` keeps a
  model's own normal map now; before, a coat with one lost its wind and
  its snow).
- **4. The title: the mark draws the line** (`TitleCard.DROP`, `RULE`,
  `NAME`, `SWEEP`, `SUB`, `mark_at`, `mark_size`, `TITLE_IN`): a light
  leaves the held mark, falls to where the gold rule begins, lands, and the
  rule is drawn out both ways from it with a bright head on each end; then
  the name.
- **5. A soft blanket that folds over him** (`BlanketDrape`,
  `scripts/world/blanket_drape.gd`; `assets/shaders/village/blanket.gdshader`;
  `AshfordP1.asleep` lays it). The attic blanket was a sheet laid by rule:
  flat across a body's width, high over a chest, whoever lay there. Now,
  once he's lying still, it's laid over him as he is: his shape is read off
  his own skin, the cloth lies 2 cm clear of him and hangs between whatever
  holds it up (little between his legs, tauter down the bed, off his sides
  to the mattress in a curve that eases out onto it), with long folds and
  small rumples where it lies loose, its hem turned back a little askew on
  his chest and its sides hung over the mattress's edge. Twice the squares
  each way (52 by 32). Its wool has a nap and small creases in its surface,
  woven stripes, and darker hollows. About 60 ms to lay, once for a way of
  lying, under the black. `BlanketTent` lifts it from where it would lie
  without his left arm (`rows_free`), only near the arm, and not at all
  while the arm is still; `BlanketThrow` works each point's fixed parts out
  once, and the heap by the wall is the blanket as it was (laid over him it
  would have his legs in it). `tests/blanket_look.tscn` (new).
- **6. Mouths, and steam on the porridge** (`Figure3D.MOUTHS`, `jaw`,
  `smile`, `talk_mouth`, `_mouth_step`, `TALK_OPEN`, `_own_skin`,
  `plain_skin`; `DialogueBox.spoken`; `World._on_spoken`; `Cine.say`;
  `character_nm.gdshader`'s `smile`, `mouth_half`, `mouth_size`;
  `AshfordP1.porridge_steam`, `STEAM_THICK`). Whoever's name is on a line
  moves their mouth while it's shown: open and shut at the pace of speech,
  for as long as the line takes to read, shut when it's tapped on. Twenty-two
  models have their lips measured (where between the lips, how wide, how
  big a face). The models have no jaw, no face shapes and nothing inside
  the mouth, so it's the lower lip and chin moving on the painted face: it
  reads as talking at the game's distances, not in a close-up. A figure
  wears the people's shader the first time its mouth moves (it draws the
  same as its own material: measured, a pixel's 1/255th apart). Steam
  rises off the bowl until it's eaten.
- **7. Tilly gasps and smiles** (`AshfordDay.TILLY_GASP`, `tilly_gasped`):
  as the moth comes off her card her mouth opens, her eyes follow it, and
  she smiles as it flies; the smile goes as it's gone.
- **8. Corin closes your hand on the button** (`BUTTON_CLASP`,
  `BUTTON_CLASP_GAP`, `BUTTON_CLASP_SETTLE`, `BUTTON_PRESS`,
  `BUTTON_CLASP_HOLD`, `button_clasped`, `button_hands`): the button in
  your palm, his other hand comes over it, down onto it, presses, holds,
  lets go. The hero's fingers can't bend (`Figure3D.FROZEN`: his skin
  doesn't follow those bones), so it's Corin's hand that closes over his.
  His hand is brought onto the palm by what's seen of the two hands as
  they're drawn: a hand's mark is on the line of its forearm, and a palm
  turned down lies 4 cm off it.
- **10. Three older glitches.** *The crate* (`AshfordP1._take_crate`,
  `_on_free_floor`, `CRATE_BEND`, `CRATE_OVER`, `CRATE_STAND_OFF`;
  `Figure3D.bend_over`, `Bend`): he steps to the crate's long side, bends
  over it, and takes it by its two ends; from its end one hand was 46 cm
  from its place and went through the wood. *Corin's arm after his duel*
  (`Figure3D._keep_targets`, `reach_ghosts`): a hand reaching for a thing
  that's taken away mid-reach now reaches on for where it was while the
  arm comes down (`tests/reach_gone_test.tscn`: the hand jumped 44 cm in
  a frame, 16 now).
  *The child in Bram's arms* (`WhiteSky.Carry`, `_tuck_hand_at`,
  `_shield_arm`, `SHIELD_*`, `PALM_AT`): his left hand held the child from
  inside the bundle all the way out of the crater (its place was worked
  out again each frame from the bundle's tilt); the child is put in his
  arms in his bones' own pass, not a frame behind them; and his shielding
  hand lies over the top of the bundle, not into its middle.
- **The body check read carried things a frame late** (`tests/body_check.gd`
  `_move_solids(moving, by)`): it put its copies of the set's things in
  place at the start of a frame and read the bones later in it, so a thing
  carried at a walk stood a step behind the arms holding it, and the arms
  read as inside it ("7.4 cm inside the bundle", "fingers 1.7 cm inside the
  crate"). Each figure's check now first puts what's moving, or near it,
  where it is.

### Gary's 11 November play-through notes, and the opening rebuilt (12 November)

Gary's thirteen notes from playing the Mac build on 11 November, and the
change to the game's opening he sent the next morning
(`docs/handover/2026-11-12-opening.md`). Every look plays as Player A in the game.

**The opening rebuilt (12 November)**

His list, and what each line became:

- *Keep* the snow walk first; the baby, the hunter, "Not this one", Bram's
  face unseen, the white, "Twenty years later, the debt came due."; the quiet
  day in Ashford; Bram's memories teaching one thing at a time, gated steps,
  a first duel that can't be lost; Tilly's Lantern Moth. All as they were.
- **"Bram's duel becomes played, not watched ... three gated moves as Bram
  (call a Totem, attack, play the Last Page), with no costs or numbers, and
  it can't be lost."** `WhiteSky._duel` plays a duel written out move by move
  (`WhiteSkyDuel.PLAY_TURNS`, `play_board`) on the real rules, cut into
  already joined and going badly (`DuelGame.puzzle.damage`: Totems already
  hurt). The hunter strikes first and the Warg breaks the Scrivener. Then
  the player's three moves, each waited for (`WhiteSky._ask_move`, called by
  Bram's side of the duel, `WhiteSkyDuel.Staged.ask`):
  1. *call*: his hand comes up as paintings alone (`WhiteSky.PlayCard`: no
     names, costs or numbers), the Unspent Hour lifted and glowing.
     "(Tap the glowing card to call a Totem.)"
  2. *attack*: a ring of light on the Blazehound (`MoveRing`).
     "(Tap the hound to strike it.)" The Unspent Hour is Swift, so it
     strikes the turn it's called, and breaks the hound.
  3. *last_page*: after the pack's answer has brought the Loomwarden down,
     the card he has just drawn glows. "(Tap the glowing card: the Last
     Page.)" Orlanthe's blow lands and the screen burns white.
  Each prompt is in brackets and worded for the device (`HOW_MOVE`: tap,
  click or E, A on a controller). A tap anywhere else does nothing
  (`_on_move`, `MOVE_NEAR`). Nothing in it is chance and nothing can lose
  it: both sides are `Staged` players that only make the moves written; no
  Wards are set and nobody holds an answer. Between the moves it's filmed
  by its beats as the watched duel was (`_on_beat`), the bars off while the
  player chooses, the choosing done from high behind Bram (`PLAY_SHOT`).
  `DuelScreen` takes its players from the spec now (`spec.controllers`).
  `tests/white_sky_play_probe.gd` plays the written duel headless and
  checks every step; `tests/white_sky_test.tscn` plays the whole memory,
  taps off the mark first to see nothing happens, and reports when the
  first card is played (60 s in with the test's quick hands; about a minute
  and a half to two minutes for a person).
- **"The opening movie moves to before the title screen on first launch,
  skippable. New Game then goes straight to the snow."** `Main._ready` plays
  it once after the notice, the first time the game is opened on a device
  (`Game.settings.seen_opening`), then the title; `_on_new_game` no longer
  plays it. Watch the Opening on the title is unchanged. `-- --no-opening`
  leaves it out.
- **"The mirror's crater answer should add something new, since the player
  has just lived it."** `AshfordP1.REFLECTION`, the second question: it told
  the crater again. Now: "Twenty years. Bram tells it in one breath: he
  found you in the snow, out in the Shardlands, and carried you home inside
  his coat." / "Ask what he was doing out there, or what else was there
  that night, and he finds a barrel that needs moving." / (v6's last
  sentence, unchanged) "He bought this inn with unexplained gold, gave you a
  bed, and taught you to keep your head down." Gary said yes to the words on
  12 November ("1 yes").
- **"Remove the 68-second watched duel from the opening"**: gone
  (`WhiteSky._duel_film` and the two-computer duel; `WhiteSkyDuel.board()`
  and its seed stay for `tests/white_sky_probe.gd`).
- **"Remove the never-skip rule after the first play-through"**: the Skip
  button is back once the memory has been seen (`WhiteSky._skip_btn`,
  `seen()`); the first time nothing can be skipped, as he asked on 8
  November.
- **"Your film's shots as the payoff after each of the player's three
  moves, with the full film shown later once they know the rules."** Three
  short films, `white_sky_move_1`, `_2`, `_3` (`StoryFilm.FILMS`), play over
  the duel as it plays each move out (`WhiteSky._move_film`) once Gary has
  made them; until then the game's own shots are the payoff. His whole
  film, `white_sky_duel`, plays on the Thornwood road once it exists: after
  Bram's lesson, the player under the blanket and Bram awake by the door
  (`ThornwoodShelter.after_lesson`). The brief is in
  `docs/script/films_plan.md`, section 8.
- **"A test: watch five people who have never seen the game play the first
  ten minutes without help."** Gary's to run; the one-page sheet for it is
  `docs/playtest_first_ten_minutes.md`.

**The thirteen notes (11 November)**

- **1, 4. "Bram's left hand is deformed"; the hunter's right hand**: both
  models' fingers were being bent by clips made for another hand
  (auto-rigged fingers, poor weights). Their fingers stay as modelled now
  (`Figure3D.FROZEN` `"*fingers"` for `bram_coat` and `shard_hunter`,
  `finger_rests`, `keep_fingers`).
- **2. "Whole game running slow, keeps freezing, especially when Bram goes
  to pick up baby"**: the duel was being built behind the picture as the
  pick-up prompt came up. It's built under the opening's black now
  (`WhiteSky.prep_early`, `_open`), and not drawn again until the cut. On
  computers a frame-rate guard draws the 3D a little smaller only while the
  machine can't keep up (`Gfx.Guard`; Options: "Keep the frame rate
  smooth"). Not measurable here: it needs his Mac.
- **3. "Have Bram pick up baby quicker"**: the kneel, reach, lift and rise
  are about 40% shorter (`KNEEL_SECS` 0.8, `REACH_SECS` 0.45, `LIFT_SECS`
  0.8, `RISE_SECS` 0.95); prompt to child in his arms 4.5 s.
- **5. "It makes no sense just watching them fight"**: the played duel,
  above.
- **6, 7, 11, 12. Arms and hands twisting** (the porridge, Bram's box,
  Corin's button, Bram at the marks): a hand asked to face somewhere was
  turned at the wrist alone, however far. `Figure3D._natural_wrist`: the
  forearm takes most of a roll (`FORE_SHARE` 0.7, up to 125 degrees), the
  wrist rolls no more than 50 and bends no more than 72; past that the hand
  stops short instead of wringing. On top of that, each scene's own cause:
  - *Porridge*: the palm was turned out over the bowl, so the forearm
    rolled half a turn every mouthful. The palm stays down-and-in and
    squares up only near the lips (`AshfordP1.SPOON_PALM_BOWL`). Forearm
    roll through the eating: 2 to 50 degrees (`tests/eat_probe`).
  - *The box*: over the lid the fingers pointed straight ahead on a forearm
    coming in across the body, and the elbow stayed up while the hand
    followed the lid up. The fingers lie the way the forearm comes
    (`Ashford.LID_FINGERS`) and the elbow drops as the lid lifts
    (`LID_ELBOW`); no wrist is asked past its range (`Figure3D.wrist_over`,
    printed by `notes_1106_shot deck`).
  - *Corin's button*: the natural wrist; and the button goes to his pocket
    in his hand instead of hanging in the air (`AshfordDay.BUTTON_POCKET`).
    His head eases between speakers and lingers on the last one
    (`Figure3D.LOOK_SMOOTH`, `LOOK_LINGER`).
  - *Bram at the marks*: his palm was laid flat on the timber from a
    shoulder a forearm away, the hand bent back like a hand held up to stop
    someone. His fingers go to each mark now, wrist straight, the arm worked
    out each frame from his shoulder (`AshfordNight._aim_hand`,
    `_marks_glide`; `Figure3D.elbow_to`, `palm_to`), starting from and going
    back to where his hand hangs; the marks he presses are the easy ones
    (`_marks_for`), and he kneels 6 cm further from the cask.
    `after_midnight_shot cellar`: ok (no hand in the timber or the cask).
- **8. "After first battle with Corin we have 2 different music playing at
  same time"**: the 12-second victory stinger played on over the village
  reel. `Music` fades a stinger that isn't ducking the music out when the
  music changes (`_solo_out`), and every fade is its own tween now
  (`_fade`, `_dip`). `tests/music_overlap_test`.
- **9. "I like it turning during battle but don't like it keeps getting
  pulled back all the time"**: while the player chooses, the moving camera
  swings gently on their side of the board instead of going home
  (`DuelField3D.roam_near`, `NEAR_ARC`), slower still while a slot or an
  answer is being picked (`roam_still`); only a lesson holds it home.
- **10. "Hard to know how much health is left or how much damage is being
  done"**: every blow shows a strip under the Totem for 1.7 s
  (`DuelViews.HitStrip`): what the shield took and what's left of it, the
  health bar draining from before to after with the numbers, "BLOCKED" when
  a shield stops a whole blow. The plaques' health bars are deeper, with the
  shield as a pale band and "SHIELD n".
  **12 November, later (Gary's yes):** the damage number is in the blow's own
  colour, its element's light a little towards white
  (`DuelScreen.hit_number_colour`; it was always red, orange for a weakness,
  which still says so under it in gold), a Rite's in its element's. And the
  stone under a hurt Totem cracks (`DuelCracks`, the 3D field only): dark
  cracks with pale chipped lips running out from under its card as far as
  it has lost of its Health, spreading over a moment after each blow, their
  newest ends lit in its own colour as they run, a faint light in them
  after; healed, they close; a new Totem starts on whole stone. One picture
  for every slot (`assets/art/fx/base_cracks.png`, imported lossless:
  `tools/make_base_cracks.gd` remakes it), turned its own way in each.
  `tests/crack_shot.tscn` checks the reach against the Health, the spreading
  and the closing, with stills.
- **13. "After, his body goes through the stairs"** (the Reckoning's cellar
  scenes): Bram stood inside the flight and the player ran into its second
  tread. Everyone stands and walks clear of it (`AshfordNight.RK_*`,
  `STAIRS_FOOT`, `STAIRS_CAM`); the cellar probe checks every spot and the
  ways between against the treads and the walls. Placed by measurement,
  not yet seen rendered: worth a look on the Mac.

**What was checked** (12 November): `load_all` 0 failed;
`white_sky_play_probe` ok; `white_sky_test` headless PASS (the three moves
asked in order, a stray tap ignored, the Last Page called, the memory
finished), and with Skip pressed at four moments in the duel;
`white_sky_world -- <dir> play` (the memory inside the Ashford world, as New
Game plays it): the duel played, the attic reached, rendered and headless;
`first_launch_test` ok both ways (first launch: notice, movie, title, New
Game, the snow; later: notice, title, New Game, the snow); the played duel
rendered and looked at; `eat_probe` ok; `notes_1106_shot deck` ok as Player
A, `wall` ok; `after_midnight_shot cellar` ok (the Reckoning's spots 25 cm
clear of the steps and walls); `music_overlap_test` ok; `hit_strip_shot` ok;
`duel_camera_shot choose attack` no problems; `duel_sim -- 100` 0 invariant
errors; `puzzles_test` PASS. Not checked here: the frame-rate guard and the
slowness on a real Mac. Left as found: as Player D the right hand's skin goes
2.4 cm into the box's underside for half a second as he takes it (the same
with the wrist as it was: not from this change).

### Sounds for the taps, the cards and the creatures; the grass and the wood in patches (12 November, later)

Gary, 12 November, after the opening's build: "adding the sound effect to the
game and cards and creatures is good implement that" (his yes to "a sound on
each tap: the card going down, the hound's cry, a page turning"), "m1 chip"
(his Mac), and, to "I'll lighten it where it's too much": "dont lighten it as
i want the game to be able to run on other peoples computers and they likely
have that". So nothing in the look was lowered and no setting was changed for
his Mac: what follows makes the same picture cheaper to draw, for everyone.
Details: `docs/handover/2026-11-12-sounds.md`.

**Sounds**

- **The three taps in the snow** (`WhiteSky._move_sound`, `_snd`): Bram's
  hand comes up with `card_draw`; the tap on the glowing card is `card_lift`
  (the duel's own `card_fly`, `call_totem` and the Unspent Hour's voice
  follow); the mark closing on the hound is a high `ward_set`, and the tap on
  it is the hound's snarl (its voice, below), with its whine as the blow
  lands and it breaks; the tap on the Last Page is `page_turn`.
- **Creatures have voices** (`Sfx.cry`, `cry_of`; `DuelScreen._cry`): each
  Totem is heard as it's called (`CRY_AFTER_CALL` after its card lands), as it
  attacks, under a blow of `CRY_HURT_DAMAGE` or more that it lives through,
  as it falls, and as it Ascends (the new form's voice). A voice is looked
  for in turn: `assets/sfx/cry_<id>_<when>` (`call`, `attack`, `hurt`, `ko`),
  `cry_<id>`, `cry_<kind>_<when>`, `cry_<kind>`. The kinds are the families'
  (`Sfx.VOICE_OF_FAMILY`: Hounds bark, Foxes yip, Cats snarl, the Winged
  chime, the Scaled hiss, Shells clack, the Stoneborn grind) and those of
  `Sfx.VOICE_OF` for a creature with no family or not like its family (the
  owls hoot, the heron squawks, the drakes roar, the rats squeak, the tree
  folk creak, the ram and the cub grunt, Kaethis's Totems sing like glass).
  **The fourteen `cry_<kind>.wav` files are stand-ins built from nothing by
  `tools/make_cries.py`** (tones through mouth-shaped filters, shaped noise:
  the same sort of sound as the game's other effects), levelled against each
  other and checked by their spectrograms, not by ear: nobody has heard them
  yet. One cry serves every creature of its kind, so it's pitched by the
  creature's Health (`Sfx.SIZE_PITCH`: a Cinderpup high, a Warg low), by a
  per-creature nudge (`VOICE_OF`), and by the moment (`CRY_WHEN`: an attack a
  little higher and quieter, a fall lower). A Hound that's hurt or falls
  whines (`CRY_ALIAS`: Gary's `hound_whine`). Each of the six Summons has a
  cry of its own (below).
  Gary's own recording replaces a stand-in by being saved under the same
  name (`.ogg`, `.wav` or `.mp3`); `cry_<creature id>` gives one creature
  its own voice. The list of what to make is in the Still to Make doc
  ("Creature voices" tab). A duel loads its decks' voices as it starts
  (`Sfx.warm_cries`).
- **A voice for each Summon** (Gary, later the same day: "Do the footsteps
  and and the voice for each summon in the todo list"): `cry_dawnmane` (a
  great lion's roar, the dawn ringing in it), `cry_grondmaw` (a groan from
  under the ground, rock grinding and splitting), `cry_pyraxis` (a
  firebird's scream over a dragon's roar), `cry_somnara` (three voices on
  one soft dark chord, moth wings), `cry_thalassa` (a long rising call, a
  second answering above it, a wave drawing back), `cry_orlanthe` (one deep
  bell, glass singing after it, pages turning). Two to three seconds each,
  made by `tools/make_cries.py` as the kinds' are, and as unheard. Played
  `CRY_AFTER_LANDING` after the landing's boom (`DuelScreen.fx_summon`), in
  Bram's filmed duel too, and in the Codex at a tap on a Summon's picture.
- **Footsteps** (`Figure3D._footfalls`, `Sfx.step`, `World.surface_at`): a
  figure walking, running or sneaking is heard each time a foot comes down.
  The two foot bones are watched (a foot `STEP_LIFT` above where it rests is
  up; back within `STEP_DOWN` of it is a footfall), so the sound lands with
  the picture whatever the model, clip or pace: the player's run is 3.8
  steps a second, a walk 1.8, Bram's trudge in his coat 1.0. The ground is
  the figure's `step_on` when set (Bram in the memory: "snow"; "none" for
  never), else what its world says is there (`World.surface_at`, asked by
  walking up from the figure to the nearest node that has one): the area's
  own answer first (`Ashford.surface_at`: the cellar "stone", the smugglers'
  tunnel "dirt", the mill "wood"; `Thornwood.surface_at`: Bram's shelter
  "dirt"), then boards for anything below `INDOORS_BELOW` (the rooms all sit
  40 m under the ground), dirt on a village's or a wood's paths
  (`AshfordVillage.path_at` over `PATH_FROM`) and grass off them, stone
  anywhere else (Solhaven). A world behind the title screen, or waiting
  under it, is silent. Five grounds, four takes each
  (`assets/sfx/step_<ground>.wav`, `_2`, `_3`, `_4`, made by
  `tools/make_steps.py`: shaped noise, a thump, a knock; unheard, as the
  voices are), a take picked at random, its pitch and loudness moved a
  little every time; played on a player of their own (`Sfx.steps()`, which
  doesn't count as a press's sound, so a button still clicks while you run)
  at `STEP_DB`, a run a touch harder, quieter the further the walker is from
  the camera (full within `STEP_NEAR`, the world camera's own distance from
  the player; unheard past `STEP_FAR_DB`), and anyone but the player (or a
  figure with its own `step_on`) `STEP_OTHERS_DB` under that. The stand-ins
  are levelled by what an ear and a phone's speaker get of them (above
  `HEARD_FROM` 180 Hz: the voices were levelled again the same way).
  `tests/steps_test.tscn` checks the rates, left then right, stillness,
  "none", distance, the grounds, and the player run across the green by a
  tap; `white_sky_test` wants `step_snow` on the walk (29 on the walk to the
  crater) and `cry_orlanthe` at the landing.
- **A quiet bed of sound for each place** (Gary, the same afternoon: "Yes
  re sound effects", to "a quiet background sound for each place under its
  music: the taproom's fire, birds and voices on the green, the Thornwood at
  night" and "a splash at the river's edge, and a different sound for the
  inn's stairs"). `Ambience` (`scripts/ui/ambience.gd`, made by
  `Game._ready`) asks whichever world is showing, every `CHECK` seconds,
  what its place sounds like (`World.ambience()`, which asks the area's
  static `ambience_at(w, at)`, `at` the spot of ground the camera is looking
  at: `World.cam_ground`), and eases to that bed over `FADE`, or to silence.
  Nothing starts or stops one: a duel (the world hidden behind it), the
  title screen, a world still waiting, a black screen (`CineOverlay.is_black`),
  a film (`StoryFilm` counts itself into `Ambience.hush`) and Bram's memory
  (`WhiteSky._hush`: its storm is its own) are all quiet by that. Eleven
  loops of 24 s (`assets/sfx/amb_<name>.ogg`, about 240 KB each, made by
  `tools/make_ambience.py` from layers: a breeze, leaves, birds, crickets,
  an owl, far voices, a hearth, a house on fire, a river, a drip; each made
  to join its own start; as unheard as the rest), played at `Ambience.DB`
  under the sound-effects volume:
  `amb_fire` both taprooms; `amb_cellar` the cellar and the smugglers'
  tunnel; `amb_river` the mill and the Thornwood within `RIVER_HEARD` of its
  river; on Ashford's green `amb_burning` while a house burns, else by the
  hour: `amb_green_day` (`daylight` over 0.6), `amb_dusk`, `amb_festival`
  (the festival night), `amb_night` (the dark night after), silence on the
  dawn after the fires (the attic has had `amb_attic` since the weather,
  below); in the Thornwood by
  `ThornwoodSet.scene_kind`: `amb_camp`, `amb_wood_day` (morning, the
  ridge), `amb_night` (the road), silence in Bram's shelter; `amb_city` all
  through Solhaven. A new place: give its area an `ambience_at`.
  `tests/ambience_test.tscn` checks every one, the easing between two, and
  each kind of silence; `white_sky_world` that no bed plays under the
  memory.
- **A slider for the places, Summon videos' choices, and weather** (Gary,
  16:34: "Yes re the slider. Also a button in the game setting for summons
  play full video or 3 second intro and yes re weather"):
  - Options, **"Background sounds"** (`Game.settings.ambience`,
    `Ambience.SETTING`): how loud the places' beds are, apart from Sound
    effects (which they followed before); all the way down is off.
  - Options and the duel's Menu, **"Summon videos"**: *Full video* (the new
    `always`: a Summon's whole clip every time), *3-second intro* (`short`,
    was "Short"), *Full once* (`full`, was "Full", and still what a save has
    until one is chosen: the whole clip the first time each is summoned, the
    intro after), *Off*; what the choice does in a line under the buttons
    (`SummonVideo.MODE_WORDS`). `tests/summon_video_test.tscn` has the new
    choice; `tests/options_shot.tscn` pictures the page.
  - **Weather** (`scripts/world/weather.gd`, a `Weather` node on the
    village, `Weather.of(w)`): a light shower over Ashford's green for
    about a minute (`LAST`), first after `FIRST` (150 to 300 s) of a day
    spent free on the green and again after `GAP` (6 to 11 minutes): thin
    streaks falling where the camera looks (`DROPS` by `Gfx.level()`, a
    particle box that follows `World.cam_ground`), and the green's bed
    changing to `amb_rain` (`Ashford.ambience_at`, once `raining()`). Only
    by full day, out of doors, with the player free: a staged scene
    (`cine`), a film, the sun going down, a house on fire or going indoors
    sees it off in `EASE_OUT` seconds, and its clock only runs while one
    could fall. The sky, light and ground are untouched (a sun shower), so
    nothing changes when it's dry, and a film that follows it shows no
    seam beyond the rain having stopped. The attic has `amb_attic`, the
    wind under its eaves (it was silent), made quieter than the other beds
    (`QUIETER` in `tools/make_ambience.py`). `tests/ambience_test.tscn`
    runs a day's weather a second at a time (the first shower, its length,
    the gap) and everything that sees one off; `tests/rain_shot.tscn`
    pictures the green dry and in the rain (looked at: thin pale streaks,
    light, the green otherwise as it was).
- **Rain on the roof, a rainbow, and mist at dawn** (Gary, 16:51: "Yes to
  all 3 suggestions"), all in `Weather`:
  - **A shower heard from inside the inn.** Going indoors no longer sees a
    shower off: it isn't drawn in there, but it carries on (`may_rain`:
    out on the green with the player free, *or* indoors), and
    `Ashford.ambience_at` gives the taprooms `amb_fire_rain` (the hearth,
    rain overhead with its edge taken off) and the attic `amb_attic_rain`
    (the roof just above); the cellar and the tunnel are too far under the
    ground. Its clock still only runs out on the green.
  - **A rainbow** as some showers end by themselves (`BOW_CHANCE` 0.6): one
    end of a great arc (`BOW_RADIUS` 90 m, `BOW_WIDTH` 4.2 m, a ring of
    colour added to what's behind it, thinning into the grass at its foot)
    comes down `BOW_AT` from the spot on screen, square to the camera, for
    `BOW_HOLD` seconds. The walking camera never sees the sky, so what it
    shows is the foot, a soft band of colour standing in the grass a few
    steps off; a camera down among the people sees it go up and over the
    village. What sees a shower off sees it off.
  - **Mist on the morning after the fires** (`time_kind` "dawn"): flat
    soft sheets a hand to a yard off the grass (what's seen from above) and
    low banks standing up off it that turn to the camera (what's seen from
    among the people), barely drifting, there from the morning's first
    frame. It lies under the Pale Herald's own mist, which still rolls down
    the road against the wind over it: it is thin and still so that the
    Herald's reads as the one that moves. Where Gary's film of the Herald
    plays instead of the 3D, the mist is only seen in Bram's talk after it:
    if that doesn't match the film, `_tick_mist` is the one place to turn
    it off.
  `tests/rain_shot.tscn -- <dir> bow | mist` pictures each (looked at: the
  foot in the walking view faint but there, the arc from the ground soft
  and whole; the mist a pale low band across the green from the dawn's own
  low camera, soft patches from above); `ambience_test` has the shower
  indoors, the rainbow's coming, standing and being seen off, and the mist
  only at dawn.
- **Thunder, puddles and breath** (Gary, 17:29: "Yes to all 3"):
  - **Thunder**: `THUNDER_CHANCE` (0.3) of showers have one roll of it a
    long way off, `THUNDER_AFTER` seconds in (`thunder_far.wav` and a second
    take, 9 s, no crack, made by `tools/make_ambience.py`'s `ONCE`), played
    once on the shared player, quieter through a roof.
  - **Puddles**: `PUDDLES` small pools (40 on a Mac) in fixed places on the
    green's paths (`Weather._make_puddles`: well onto a path, on level drawn
    ground, clear of buildings and each other), flat soft-edged shapes a
    centimetre off the ground and as smooth as glass, so they show the sky.
    `wet` fills over `PUDDLE_FILL` of rain and dries over `PUDDLE_DRY` after
    it; what sees a shower off dries them in `EASE_OUT`.
  - **Breath in the cold** (`scripts/world/breath.gd`, `Figure3D.mouth()`):
    every few seconds (`EVERY`; `HARD` when running) each figure looked
    after lets out a few small soft shapes at the mouth, which drift the
    way the head faces, rise, swell and go. Bram in his memory (`who`, with
    the storm's `wind` to carry it aside); everyone on the green on the
    morning after the fires (`under` the world, switched `on` with the
    mist). The hunter has none. A pool of ten small emitters taken in turn;
    figures further than `REACH` from the camera are left out.
  `rain_shot -- <dir> puddles | breath` pictures them (looked at: the
  puddles slate-blue pools on the paths; the breath a pale wisp at the
  player's mouth in a close shot. In the snow walk, seen from behind against
  the snow, Bram's is all but invisible: it's there for the shots that see
  him from the side). `ambience_test` has the thunder (once), the puddles
  (on paths, filling, drying, seen off) and the breath's switch;
  `steps_test` the mouth and the breaths' rate; `white_sky_test` wants
  three of Bram's breaths on the walk (11 in the whole memory).
- **Splashes, fireflies and leaves** (Gary, 18:28: "yes to all 3"), all in
  `Weather`:
  - **A puddle splashes underfoot**: `Weather.in_puddle(at)` (the puddles'
    middles and reaches are kept as they're laid; only once `wet` is over
    `SPLASH_FROM`) makes `Ashford.surface_at` answer "water", so the step is
    `step_water`; and `Figure3D._step` now asks about the spot under the
    foot itself and then tells the world (`World.stepped_at`, the area's
    `stepped_at`), which sends up `Weather.splash`: a dozen drops and a ring
    that widens and goes in half a second (a pool of four). Anyone's feet,
    not only the player's.
  - **Fireflies on the festival night**: `FIREFLIES` (140 on a Mac) soft
    green-gold lights that wander and wink, over the green's own ground
    (`_firefly_spots`: 512 places clear of every wall, handed to the
    particles as a picture). On while the village is dressed for the
    festival, it's night, the sky hasn't torn (`sigil_on`) and no house
    burns; never behind the title screen.
  - **Leaves**: by day, while the player is free to walk, every
    `LEAF_EVERY` seconds half a dozen small leaves come down across the spot
    on screen and drift the way the air goes (`leaf_wind`: away from the
    nearest oak). The oaks themselves stand behind the houses, 28 to 53 m
    from the middle of the green, where the walking camera never looks: a
    fall from their own crowns was built first and couldn't be seen.
  `rain_shot -- <dir> splash | flies | leaves` pictures them (looked at:
  the ring and drops round the player's boots; soft lights of different
  strengths across the dark grass and between the houses, none on a roof;
  small ochre and brown ovals over the grass by the stalls).
  `ambience_test` has water underfoot only while a puddle is full, the
  splash where the foot came down, the fireflies' nights and their spots,
  and the leaves by day only and from the oak's side; `steps_test` puts
  the player's foot down in the widest puddle, full and dry.
- **Birds on the green** (Gary, 19:20: "3 only", to "birds that fly up from
  the grass when you run near them"): `Birds` (`scripts/world/birds.gd`),
  built by Ashford beside its `Weather`. By day up to three flocks
  (`FLOCKS`, by `Gfx.level()`) of three to five doves stand on the green's
  paths, pecking, hopping, turning. `_look_round` (every `CHECK` seconds)
  works out how fast everyone in the world is going and sends a flock up
  (`send_up`) when someone comes within `reach_for(speed)`: 4.6 m for a
  runner, 2.1 m for a walker, 0.6 m for someone stood still. They go the
  way away from whoever it was, the nearest first, wings beating, and are
  out of the top of the walking view in about a second (`_rise`), with
  `birds_up` (three takes, made by `tools/make_ambience.py birds_up`) as
  loud as the flock is near. `BACK` seconds later they come down again
  (`_descend`) at a spot `_spot` finds: level path, near the spot on screen,
  clear of walls, of anything solid (asked of the world's colliders), of
  the player, of everyone else and of the other flocks. Rain and the
  evening send them up and keep them up; none on the morning after the
  fires, under the torn sky, or coming down into a staged scene; a scene
  set down on top of a flock, or anything under a black screen, makes it
  vanish unseen. There is no bird model: they are drawn in code (`_mesh`),
  a dozen or so pixels long from the walking camera. **They stand on the
  paths, not in the grass**: the first stills had them in the grass, which
  is taller than they are, and they couldn't be seen. `tests/birds_test`
  ("BIRDS: ok") runs the player at a flock and has the rest above;
  `rain_shot -- <dir> birds` pictures them down, going up and coming down.
- **Fireflies by day, fixed** (found in the birds' first stills): the
  village is built as the festival night and dressed for the real hour a
  frame or two later, so the fireflies of the build before came out in
  that first moment and took six seconds to go: white dots over the green
  each time it was loaded by day. Now none in the village's first
  half-second (`FIREFLY_SETTLE`), and any still out are hidden at once
  when it is day or the camera goes indoors (`ambience_test` has both).
- **Two more grounds for the footsteps**: `step_stairs` (a tread rings
  higher than the floor and creaks: anywhere indoors more than
  `World.STAIR_RISE` above a room's floor, so the cellar's stairs and the
  attic's) and `step_water` (a splash: where the Thornwood's ground is under
  its river, `Thornwood.surface_at`).
- **The Codex** (`Codex.Detail`): a card opened turns over (`card_flip`); a
  creature of yours is heard as its card opens and again at a tap on its
  picture ("(Tap its picture to hear its voice.)" under Your Collection);
  Add to deck is `card_fly`, Take out `card_lift`; forging, re-absorbing and
  the pool have `essence_gain`, or `gift` when a card is made.
- **Every button clicks** (`Sfx.watch_buttons`, from `Game._ready`): a
  button that plays nothing of its own on a press plays `ui_tap` through one
  shared player (`Sfx.shared()`, which also plays the Codex's sounds and is
  heard while the game is paused). The click comes after the press's own
  handlers and stays silent if anything was played in that moment, so the
  duel's buttons keep their own sounds; a button with the meta `quiet` never
  clicks.
- **No more test beep on four elements**: Astral, Radiant, Spirit and Umbral
  attacks had no `cast_` file and played a placeholder tone; they borrow
  `cast_mystic` (Umbral `cast_psychic`) until they have their own
  (`Sfx.FALLBACK`).
- `tests/sfx_test.tscn` checks all of it (every Totem a voice for every
  moment and the file loads, no stand-in on a Summon, Hounds whine, small
  cries higher than big, the button click and its two exceptions, the Codex);
  `white_sky_test` now fails if any of the three taps' sounds, or the
  Totems' voices, isn't played.

**The M1, without lightening** (measured with `tests/mem_probe.tscn -- full`
and the new `tests/tri_probe.tscn`, both building the place as a Mac does,
`Gfx.force_level`):

- What the village held and drew: 858 MB of textures (1,075 MB with a duel
  over it), and **4.3 million triangles standing, of which 2.0 million were
  grass**: one piece of 42,000 clumps, each 48 triangles written as 144
  separate points, so the graphics card placed, bent in the wind and shaded
  six million points a pass, twice a frame (depth, then colour), wherever
  the camera looked. A piece like that is drawn whole or not at all.
- **The grass in patches** (`AshfordVillage.grass_field`, `in_cells`,
  `GRASS_CELL` 12 m): the same clumps in the same places with the same
  colours, sorted into squares; a square out of sight isn't sent. And a
  clump's shared corners are kept once (`blade_clump` ends `st.index()`: 64
  points, not 144). From the green a frame went from 4.9 to 3.1 million
  triangles. Two stills of the same frame, before and after, differ only
  where the people breathe: the grass is the same to the pixel.
- **The Thornwood's trees in squares** (`multimesh_cells`, `TREE_CELL` 28 m)
  and its grass in patches: the wood was eight pieces a quarter of a mile
  long, every tree drawn every frame and again for each of the sun's shadow
  maps. From over the camp a frame went from 9.0 to 2.7 million triangles;
  the two stills are identical (largest difference 0).
- Solhaven's gate is light (0.3 million triangles) and so is a duel (0.2
  million, 580 draw calls): what a duel costs a Mac is its pixels (the bounce
  light, fog and soft shadows at a Retina screen's size), which is what the
  frame-rate guard of 11 November watches (`Gfx.Guard`: unchanged; Options,
  "Keep the frame rate smooth", off holds the full picture whatever).
- **Not done, offered to Gary:** the models' pictures are held unpacked in
  the graphics memory (a 4096 square is 85 MB). Stored the way graphics
  cards read them they'd take a quarter of that, load without a decode and
  look the same, for about 470 MB more download per app and 11 minutes more
  build. It changes how every texture is stored, so it waits for his yes.
- Still not measured: the frame rate on a real M1 (nothing here has a
  graphics card). Options, "Show frame rate" gives the number, and "3D at
  N%" when the guard has stepped in.

**What was checked:** `load_all` 0 failed; `sfx_test` ok; `white_sky_play_probe`
ok; `white_sky_test` headless PASS, whole and the duel alone (the sounds
heard listed); `first_launch_test` ok; `duel_sim -- 100` 0 invariant errors;
`puzzles_test` PASS; `mem_probe -- full duel` a duel played over the village
with every voice hooked in, no errors; `tri_probe` in Ashford, the Thornwood
and Solhaven. Later the same day, with the footsteps and the Summons'
voices: `steps_test` ok; `sfx_test` ok; `white_sky_test` headless PASS (29
footsteps on the walk, Orlanthe's voice at its landing); `load_all`,
`first_launch_test`, `white_sky_play_probe`, `duel_sim -- 100` as before.
With the beds: `ambience_test` ok; `white_sky_world -- <dir> play` headless
(no bed under the memory, none left hushed after it); the rest again.
Not checked: how any of the sounds sound.

### Gary's 8 November evening notes (the memory, the morning, the green, the evening)

Gary's notes from playing the Mac build on the evening of 8 November, and
what each became (`docs/handover/2026-11-08-eve.md`). The moving duel
camera he asked for the same evening is in the Duel Lab ("The moving duel
camera"); his Weft Serpent file that evening was the same file as the
morning's (the colour picture identical pixel for pixel), so nothing
changed there. Morrowen's opening line is to be recorded again (Still to
Make, before the attic). Every look plays as Player A in the game.

**The Night of the White Sky**

- **"Make it so you can't skip Bram's bit at the beginning"**: a tap skipped
  the filmed duel, and once the memory had been seen
  (`Game.settings.seen_white_sky`) a Skip button at the top right skipped
  the lot. Both are gone (`WhiteSky._ready`, `play`, `_duel`, `_close`):
  nothing in the memory can be skipped now, first time or any time after;
  taps still move the lines on as everywhere else. `WhiteSky.skip()` stays
  for the tests (`white_sky_test ... skip`), with nothing in the game
  calling it.

- **"Think there needs to be more of a pause or action before hooded figure
  shows up"**: both times it appears.
  - *On the walk* (`_glimpse`): it used to fade in the moment he came
    within `GLIMPSE_AT` of the crater, with nothing to say anything was
    there. Now the storm drops first: the wind falls away (`_wind_to`,
    `WIND_HUSH_DB`) and the music dips under it (`Music.duck`), the Sigils
    stop coming down and the snow thins and slows (`_storm_to`, the snow's
    `amount_ratio` and `speed_scale`) over `GLIMPSE_HUSH` 1.6 s; the
    camera's eyes are drawn off to the side of the way ahead
    (`_glimpse_look`, `GLIMPSE_EYES` 0.5 of the way to it, the roaming
    camera still following him) and his head turns with them
    (`Figure3D.eyes_on`); a gust lifts the snow there and it takes form in
    it (`GLIMPSE_FORM` 1.8 s), watching him (`GLIMPSE_HOLD` 3 s); then the
    wind comes back with a gust and it's gone, his eyes and the camera's
    back to the way ahead, the Sigils falling again. The walk stays his the
    whole time (his 5 November note: nothing takes it from him).
  - *On the rim* (`_the_hunter`): a heartbeat after the child was tucked in
    his coat it was simply on the rim. Now the night goes still first: his
    eyes on the child in his coat, the wind falls away to almost nothing,
    the Sigils stop and the snow all but hangs in the air, the crater's
    light sinks (`_crater_k` to 0.32) and the music dips; cut wide and low
    behind him, small in the bottom of the bowl under the empty rim, the
    camera creeping in (`RIM_HUSH` 3.4 s). Then a sound up there in the
    dark, a hound's whine, low and far off (`_far_whine`: Gary's
    `hound_whine` pitched down, the hunter's pack); his head comes up to
    the rim (`RIM_SOUND`). Snow lifts off the lip in a gust and the shape of
    something stands in it, half there (`RIM_FORM_HALF`, faded to 0.4),
    then whole (`RIM_FORM`), and it walks the last `RIM_BACK` 1.6 m to the
    edge on its own walk clip (`Hunter.walk_to`, `RIM_STEP` 1.2 s, the
    clip's pace from `Figure3D.OWN_GAIT` shard_hunter, so its feet don't
    slide) and stops, looking down at him. As it forms a cold light finds
    it (`RIM_LIGHT`: dark on the dark sky it was all but lost), and it's
    seen on a long lens over his shoulder (`RIM_LENS` 26 degrees, the
    camera more nearly behind him than before so no edge of his cheek shows
    past his hair as his head comes up). Coming up over the lip from behind
    it, its feet are hidden by the lip until it walks to the edge. "Not this
    one." The cards rise and the white comes as before. From the tuck to the
    white is about 11 seconds now (was about 5). Every shot is from behind
    him.

- **"Can we make the battle more movie like or give me images and prompt
  and I'll make it a movie"**: both.
  - *More like a film* (`WhiteSky._duel`, `_on_beat`): the camera used to
    cycle through five fixed wide shots every 6.5 s while the duel played
    in the middle distance. Now every beat the duel's presenter is told of
    chooses the shot (`DuelGame.beat`, a new signal sent with each `fx_`
    call, connected deferred so the film's shot comes after the duel
    screen's own camera calls and stands). A Totem called rises in a low
    hero shot (`_beat_call`); an attack is seen from behind the attacker
    across at what it's going for (`_beat_attack`), and a big blow cuts to
    where it lands with the camera shaken by it (`_beat_hit`, `BIG_BLOW`
    60; a small one just shakes the shot that's up); a Totem broken is held
    close (`_beat_ko`); a blow on Bram is seen over his shoulder as he takes
    it, and he flinches (`_beat_life`, his `hit_react`); the hunter's Doom
    on the Scrivener is held close (`_beat_close`); each turn opens on
    whoever's turn it is, over his shoulder or the hunter across the Circle
    on a long lens, creeping in (`_beat_turn`, `_creep`); a Rite or a Ward
    shows who cast it (`_beat_rite`); when nothing's happened for
    `IDLE_WIDE` 3.8 s, one of the wide shots drifts into place (`WIDES`).
    Black bars of a widescreen film over it all (`_film_bars`:
    `FILM_ASPECT` 2.35 where the screen's narrower, each bar 4 to 10% of
    the height, a little deeper for the Last Page). No ordinary cut sooner
    than `MIN_HOLD` 1.3 s after the last. Called down, the Last Page has the
    picture to itself: tight over his shoulder looking up, then out to
    `CLIMAX` as it comes down (`_climax_shot`; since 12 November behind him
    to his right, high and back enough for the whole of it), the camera shaken as its
    blow lands, and held a second on it (`CLIMAX_HOLD` 1.0, was 0.5) before
    the white comes over 1.5 s (was 1.2). The Totems' cards lying on the
    field under them, with their names and numbers, are kept out of the film
    (`_hide_plates`; the rune rings still mark the Circle's places). The
    hunter's hounds lost the white rectangles that stood off them: the smoke
    (`DuelField3D.spectral`) was laid over each model's whole mesh, and the
    Blazehound's flames and the foxes' glows are flat cards with a picture
    cut out of them, so each card showed as a white sheet; a creature of
    smoke has no flames, so those parts are taken out of a spectral model's
    mesh (`DuelField3D._drop_see_through`; only the hunter's side in the
    White Sky is ever spectral). The duel plays a little slower so each beat has its moment
    (`WhiteSkyDuel.FILM_SPEED` 2.2, was 3.0; the same duel, beat for beat:
    the seed decides it, not the speed).
    *Bram's face is never seen*: every shot is checked first
    (`_face_seen`: his head in the picture, with room to spare for the
    duel's widened picture and its drift, with the camera anywhere but
    behind his shoulders; side-on counts), and a shot that fails gives way
    to the next of its kind. That check threw out two of the old five wide
    shots (from out at the sides of the Circle, his face three-quarters on
    in the corner of the picture), so the wides are `WIDES` now. His own
    Totems' hero shots come from low behind them (from in front the picture
    looked back into his face); the hunter's attacks are seen from behind
    what they're going for (from behind the hounds it looked into his face,
    and stood the camera inside the hunter, `_in_the_way`).
    *The duel's own camera in a film*: the duel screen still sends the
    field's camera home, and leans it at what's happening, in a film (only
    its cinematic shots, the bars and the slow motion are off,
    `DuelScreen._filmed`), so each film shot is made the field's home as
    it's taken (`_home_on`: `DuelField3D.set_home` with the camera left
    where it is), and the screen's home and leans keep to it. The film
    relies on `DuelField3D.cam_shot`, `set_home`, `cam_home`, `cam_shake`,
    `shot_hero`, `shot_behind`, `shot_close`, `shot_ko`, `body_world`,
    `foot_world`, `life_world`, `ahead_of` and `cam_moves`, and on no other
    camera motion being added to a field in film mode (the new moving duel
    camera must stay off when `spec.film`).
  - *Gary's own film of it* (`StoryFilm.FILMS["white_sky_duel"]`,
    `WhiteSky._duel_film`): sixteen shots, `wsd_01` to `wsd_16`, 61 s, each
    a beat of the duel in its order (the shot list below), no lines over
    it, Bram's face never in it, no Player A. When his film is there
    (`white_sky_duel_4k.mp4` through the device's own player, from the
    films release as the others; else `assets/movies/white_sky_duel.ogv`;
    else a clip or painting for every shot, `tools/movie_clips.py --film
    white_sky_duel`) it plays in the duel's place: the hunter's white flash
    as before, then his film, then the white again and the close to black
    and Morrowen's last line, as after the 3D duel. So his film should open
    out of white (the hunter's cards) and end on white (the book opening).
    If it can't play after all (`"played": false`), the 3D duel plays.
    Until it comes, nothing changes: the 3D duel, filmed as above.

`tests/white_sky_film_peek.tscn -- <dir> duel|rim|glimpse|refs [every=s]
[nostills]`: `duel` stills a moment into every film shot, named for the beat
that chose it, and counts the frames with Bram's head in the real camera's
picture from in front (fails nothing; prints it); `rim` and `glimpse` a still
every `every` s through the build-ups; `refs` reference pictures (Bram from
behind, the hunter full length, the bundle, the ice field).

**What was checked** (8 November): `load_all` 0 failed; `white_sky_test`
headless PASS (filmed, Orlanthe called, no script errors; the whole memory
121 s of game time, was about 95: the two build-ups and the slower duel);
`white_sky_film_peek duel` headless and rendered: the same duel beat for
beat as at the old speed (its log compared line by line), 68.5 s, 37 cuts
(one every 1.9 s on average; 58 before the cutting was calmed), **Bram's
head in the real camera's picture from in front of his shoulders: 0
frames**; `rim` and `glimpse` stills looked at (the hush, the eyes drawn,
the figure in the gust; the wide in the bowl, the whine, the head coming
up, the figure rising over the lip and walking to the edge on the long
lens); `white_sky_world -- --story-films` (the memory in the world with the
film path forced on, its animatic cards): `story film: white_sky_duel
(shots)`, the white back after it and the close to Morrowen's line.

**Left / worth knowing**
- Orlanthe has no model in the game yet (Gary's Round 9 list), so the Last
  Page shows as its column of light; the climax shot is framed for the
  figure coming down and will show it once it's in. The Glyph Warden is
  still the drawn stand-in (a purple block).
- The film relies on the new moving duel camera staying off in film mode
  (`spec.film` / `DuelScreen._filmed()`), and on `DuelField3D.set_home`,
  `cam_shot`, `cam_home` and `cam_moves` working as they did.
- `tests/white_sky_world.gd`: `_shot` now returns at once when headless
  (it waited for ever on a frame that never comes).

**Gary's film of the duel: the shot list** (`StoryFilm.FILMS["white_sky_duel"]`,
63 s; the moment is when it happens in the game's own filmed duel, seconds
from the cut out of the white; the still
of each, rendered from the game by `tests/white_sky_film_peek.tscn -- <dir> duel`,
is under its shot in Gary's doc "Films for Player A: Your Step-by-Step",
Film 8 (https://claude.ai/artifact/4YMbd8HD1gBzrCDM7437ie), with every shot's
picture and movement prompts)

| Shot | Length | What's seen | Moment in the duel | Still |
|---|---|---|---|---|
| wsd_01 | 4.5 s | Out of the white: the Circle in the Shardlands, a ring of trampled snow among towering crystals of blue ice, the torn sky white overhead, snow driving across it. From high behind him: Bram, the child a bulge in his coat under his left arm, cards in his right hand; across the Circle the hunter, its hood empty; on his side the Scrivener and the Loomwarden, on its side the pack (a Blazehound, the Infernal Warg and a Veilfox) made of pale smoke and Sigil light. | 0 to 2 s | wsd_01.png |
| wsd_02 | 3.5 s | The hunter, close, on a long lens from Bram's side: one long grey hand turns over a card of white light (the Doom Sigil). | 2 to 3.5 s | wsd_02.png |
| wsd_03 | 4.0 s | The Scrivener (a tall faceless scribe in parchment robes, quill of starlight raised): a black sigil of doom closes round it like a noose of ink; it looks up from its writing. | 3.5 to 5.7 s | wsd_03.png (from behind it: the game never looks back towards Bram) |
| wsd_04 | 3.5 s | Bram from behind, his right hand up with a card: the Unspent Hour, a winged hourglass of glass and starlit sand, darts out of the light over his shoulder. | 7.3 s | wsd_04.png |
| wsd_05 | 4.0 s | The Unspent Hour turns its glass on the Infernal Warg and the Warg reels; but a trap springs in the snow under it and green poison mist clings to its glass. | 8 to 11.5 s | wsd_05.png |
| wsd_06 | 4.0 s | The Scrivener writes a line of silver script at the Blazehound; the Loomwarden (a many-armed weaver of grey thread in a loom of bone-white wood) pulls its silver threads taut through it: the hound bursts into smoke. | 12.3 to 14.1 s | wsd_06.png (the hound breaking) |
| wsd_07 | 2.5 s | Where it stood, a River Hound of white smoke comes up out of the snow. | 15.0 s | wsd_07.png |
| wsd_08 | 4.5 s | The pack turns on the Scrivener: the Veilfox's mirage, the Warg's charge of pale fire, the River Hound's bite; steam bursts off it, and it staggers, blinded. | 17.3 to 24.5 s | wsd_08.png |
| wsd_09 | 3.5 s | The hunter's hand lifts to call more of its kin; Bram's face-down Ward flips at his feet and lines of silver script close over the hunter's card. It comes to nothing. | 25 to 31.7 s | wsd_09.png (over his shoulder as it springs) |
| wsd_10 | 4.0 s | The Unspent Hour and the Loomwarden break the Infernal Warg: it bursts into smoke and white sparks. A Shieldhound rises in its place. | 33.3 to 36.2 s | wsd_10.png |
| wsd_11 | 4.0 s | The River Hound's bite takes the Scrivener: it comes apart into pages that blow away, and the blow carries on into Bram; over his shoulder he staggers, his arm going round the child. | 43.8 to 46.3 s | wsd_11.png (the game breaks its Totems into crystal) |
| wsd_12 | 3.0 s | The hounds drag the Unspent Hour down; its glass cracks and its sand pours out. | 47.5 to 49.2 s | wsd_12.png |
| wsd_13 | 4.5 s | The Weft Serpent rises out of the snow into the gap, a vast serpent woven of grey and silver thread, rearing over the pack; the Glyph Warden takes the other gap, runes lighting across it. | 51.5 and 53.5 s | wsd_13.png, wsd_13b.png (the Glyph Warden is still the drawn stand-in) |
| wsd_14 | 3.5 s | Wide, high over Bram's back: the hunter's poison mist rolls over his side of the Circle and his Totems sicken in it. The Circle nearly lost. | 60.3 to 63 s | wsd_14.png |
| wsd_15 | 6.0 s | The Last Page: the stars draw together into a closed book and Orlanthe comes down out of it, a hooded figure the size of a hill in robes of folded parchment, faceless, the book in one hand. Low behind Bram, up past the hunter at it. | 65.0 s | wsd_15.png (only its column of light: no Orlanthe model yet) |
| wsd_16 | 4.0 s | The clasp comes undone; the book opens and white light pours out over the Circle, the pack and the hunter, until there is nothing but white. (End on the white: the game takes it to black.) | 66 to 68.5 s | wsd_16.png |

References (`white_sky_film_peek refs`): Bram in his coat from behind, the
hunter full length and with its white cards raised, the child's bundle, the
crater, the Shardlands' ice under the torn sky; four of them are in the doc.

Things Gary's film must keep, for the brief: Bram's face never seen (always
from behind or beside-behind); no words or numbers on screen; open out of
white, end on white; nobody sees who won. The game's music for it is his own
`white_sky_duel` (the hush, then the climax) and `summon_orlanthe` for the
Last Page, if he wants them in the film.

Files: `scripts/story/white_sky.gd`, `scripts/story/white_sky_duel.gd`
(`FILM_SPEED`), `scripts/story/story_film.gd` (the film and its header),
`scripts/duel/duel_game.gd` (`signal beat`, sent from `_fx`),
`scripts/duel_ui/duel_field3d.gd` (`spectral`, `_drop_see_through`),
`tests/white_sky_film_peek.gd/.tscn` (new), `tests/white_sky_world.gd`.

**The morning**

- **"When eating porridge hand moves in an unnatural way"**: measured on the
  8 November eating (`tests/eat_probe`, which now prints the arm: how far the
  wrist bends off the line of the forearm, past the bend the hand is modelled
  with, how bent the elbow is, and how the hand's speed changes frame to
  frame, while the hand's on the spoon): reaching to the bowl the arm went
  out dead straight (elbow 0 to 1 degrees: the bowl was 22 cm in from the
  counter's edge and he stood 24 cm off it, 52 cm from his shoulder for an
  arm of 45); at the mouth the wrist was folded 134 to 141 degrees, the fist
  under his chin with the spoon standing near upright (`SPOON_UP` 118
  degrees) like a lolly stick; the palm was turned from facing down to
  facing in and up whatever the forearm did; the rise took 0.42 s; and the
  correction for the fist's shortfall was learnt only at the two ends, 60%
  a frame, so the hand lurched at the top of each rise as it caught up (its
  speed changing by up to 2.3 m/s from one frame to the next, 30 frames
  over half a metre a second).
  Now (`AshfordP1._eat`): the bowl's rim is a hand's width in from the
  counter's edge (`BOWL_IN`, its middle 15 cm in) and he stands up to the
  edge (`EAT_STAND`, 16 cm off it); he takes the spoon by its handle's end
  off the bowl's rim (`SPOON_PICK_LIFT`), the handle lying in the curl of
  his fingers (`SPOON_GRIP`: held 1.2 cm over the palm's middle it hung
  under his open hand and read as nothing held), and each mouthful goes as one
  does: the spoon dips into the oats and draws through them towards him
  (`SPOON_SCOOP`), lifts straight up off the bowl and comes up in an arc to
  the mouth (`_bezier`, `SPOON_ARC_UP`, `SPOON_ARC_IN`), carried near level
  and coming in at the lips from in front and to his right
  (`SPOON_DIR_BOWL` to `SPOON_DIR_MOUTH`: the fist out by the side of his
  chin), the elbow lifting out as it rises (`SPOON_ELBOW_BOWL`,
  `SPOON_ELBOW_MOUTH`), the lips take it (in a centimetre, the bowl end
  tipping up 16 degrees, back out: `SPOON_TAKE`), and down the way it came;
  2.7 s a mouthful (`SPOON_SECS`). The hand is always turned square to the
  forearm as drawn round the handle (the hammer grip a hand modelled as a
  loose fist has: a straight wrist, the spoon out past the thumb;
  `SpoonHold.fore`), and the shortfall is corrected every frame against what
  was asked the frame before, a third of it a frame, at most 10 cm, and not
  while the arm's at full stretch (`SPOON_FEEDBACK`, `SPOON_CORR_MOST`). At
  the end the spoon goes back on the bowl's rim where it was, instead of
  jumping there. The spoon's hold (`SpoonHold`) is put after the arm's reach
  and the hand's turn in the skeleton's list (before them it read the arm as
  the clip had it, the hand by his hip).
  After (`eat_probe`, Player A, 10 frames a second): the wrist bent at most
  16 degrees (was 141), the elbow 54 to 115 degrees, never straight (was
  locked at 0 reaching for the bowl), the spoon's bowl 2.6 to 2.7 cm from the
  lips at each of the three mouthfuls (it stops 2 cm in front of them by
  design, `SPOON_AT_MOUTH`), the hand's speed changing by at most 0.9 m/s
  from one frame to the next (was 2.3; 0 frames over the probe's 1.0, was
  30 over 0.5). Stills looked at: the handle through his fingers, the bowl
  down in the oats, the hand by the side of his mouth as it goes in.
  `tests/eat_probe.gd` now measures and fails on a wrist past 70 degrees, a
  locked elbow and a jerk, while the hand's on the spoon, and counts the
  lips' in and out as one mouthful.

**The green**

- **"I like Corin walking over while you put lantern down but then he
  disappears and walks over again"**: the walk itself was right; it was
  undone afterwards, and only on a New Game. There World plays the opening
  through `Ashford.intro()` and then calls `Ashford.resume()`, and resume
  staged the green for the time of day (`AshfordDay.stage`); by then the
  opening had set `ash_started`, so `_to_spot` put Corin straight back on
  his morning spot by the drum, 8.9 m away, the moment the opening ended,
  and his talk (`corin_calls`) walked him all the way over again (his
  first line 17.2 s into the green instead of 13.3). `pose()` there could
  also have sat Bram down onto his stool from wherever he was. The probes
  came in through a saved game, where resume runs before the opening and
  moves nobody, so they never saw it. Now the opening marks the world
  (`p1_opened`) and resume, straight after it, neither poses nor moves
  anyone (`AshfordDay.stage(w, place)`); a game loaded later is staged as
  before. `tests/notes_1106_shot.tscn -- <dir> walk newgame` comes in as a
  New Game does; `restage` puts the old behaviour back for the probe's
  own check. Before (restage): Corin jumped 8.87 m in a frame at the
  opening's end and walked away from the player and back, first line at
  17.2 s. After: 0 jumps, never hidden, one walk, at his mark at 9.9 s, the
  crate down at 10.8 s, his first line at 13.3 s, both ways in (New Game
  and from a save).
- **"Talking with Corin can't have 'enough, let's settle this with a
  duel' as the player knows he doesn't have any cards"**: the player's
  last pick in Corin's hub was "Enough talking. Let's settle the Lantern
  Duel.", straight before "I would, but I don't have a deck." Now the
  player only asks, "You were serious about the Lantern Duel?", and it's
  Corin who throws it down: "Last Lantern Night before I'm off to the
  city, and I'm not going out on a win over Hob and his cabbage-patch
  Sparks. You and me, in front of the whole green. Deck out, Sprout."
  (worded to stand on its own, since the hub ends by itself when the
  questions run out). Then "I would, but I don't have a deck." and Bram's
  "You do now." as before (`Ashford._corin_morning`; the Master Script v7
  doc, `docs/script/v7_prologue.md`, and the voice sheet, `vo_lines.csv`,
  where it's a new line for Corin to record).
- **"Corin's letter has moved from his pocket to his chest"**: since 25
  October the clerkship letter, full size (14 x 9.5 cm), stood inside the
  vest's neck, a big white sheet up by his collar (`COAT_LETTER` on
  Spine2). His vest has two patch pockets on its right side, painted in his
  picture; the upper one stands a little proud of the vest at its top edge.
  The letter is folded small now (`COAT_LETTER_SCALE` 0.45: 6.3 x 4.3 cm)
  and stands on end in that pocket (`COAT_LETTER_BONE` Spine1, nearer the
  pocket than Spine2, so it moves with it), its top two centimetres out of
  the pocket and leant 17 degrees out from him at the top, the rest down
  in the pocket (`COAT_LETTER`, `COAT_LETTER_ROT`). The question about it
  stays "What's that letter tucked into your coat?". After, through his
  idle, walk, talking, cheer, fight stance and the slump: only the
  letter's top shows (its top fifth in every frame, a little more in a
  tenth of the cheer's, the rest never), it stands at most 1.4 cm off his
  vest, and no arm or hand touches it (in the old place the top two
  fifths stood out over his collar, up to 5.3 cm off him, and his arm went
  0.4 cm into it in the fight stance).
  `tests/corin_letter_probe.tscn` (new) finds the two pockets in his
  picture by where they're painted, measures the letter against his skin
  each frame (rays from the letter out through his coat's triangles, and
  his arms' vertices against it), `fit` searches a placement, `stills=`
  takes close-ups; `tests/corin_props_shot.tscn`'s chest still now looks
  at the pocket.

Checked: `load_all` 0 failed; `notes_1106_shot walk newgame` and `walk`
(from a save) ok, 0 jumps, never hidden, first line at 13.3 s both ways;
`walk newgame restage` fails as it should (the 8.87 m jump);
`corin_letter_probe` ok; stills of the pocket (`corin_letter_probe
stills=`, `corin_props_shot`) looked at. The voice sheet was regenerated
for Corin's new line (`tools/vo_sheet.py`); rerun it once everyone's lines
are in, since it reads every script.

- **"Players hand distort really bad when Bram hands you box"**: since 8
  November (Gary: "Left hand still goes through box...") a flat hand asked of
  Player A opened his fingers 70 degrees at their roots and turned his thumb
  60 degrees (`Figure3D.OPEN_FLAT`), and his rig can't take it: Tripo3D put
  his finger joints 3 to 4 cm back in the palm from his knuckles, weighted
  his palm to his thumb's bones and his thumb to his fingers'. Measured on
  the mesh (`tools/hand_weights.py`, which simulates the opening on the bind
  pose): the left hand's skin stretched to 3.7 times its length, 132 of its
  1214 triangles over 1.6 times (the right 2.9, 50), the palm twisted with
  the thumb's turn and the wristband's charm torn. Re-weighting the fingers
  as one block opened about the true knuckle line (tried at 30 to 90
  degrees) still tore them where the curled fingers meet the thumb (2.5
  times at the 99th percentile), since the modelled fist joins them. So his
  hands are kept as he modelled them (`OPEN_FLAT` has no Player A now) and
  the hold suits them: his left hand is a loose claw (fingers standing 10 to
  12 cm up off the palm, the thumb across it), his right near flat (its
  fingers curl 4 cm up at most). The box goes on his right hand
  (`Ashford.BOX_FIT` `carry`, `carry_side`, `other_side`, `_box_mirror`:
  every mark of the hold mirrored), resting on the thumb's mound and the
  curl of his fingers, a cupped hold (`bottom` 3.5 cm, `heel` 3 cm forward);
  only that hand goes in under it as Bram holds it out (`one_hand`), and his
  left, with its curled fingers, comes up round the box's side to the lid's
  edge and lifts it (the path the right hand took, mirrored); after the
  reveal the box stays on his right hand at the waist. Looks B, C and D keep
  the two-handed hold on the left hand as tuned on 8 November.
  `_box_left_at`/`_box_right_at` are `_box_carry_at`/`_box_other_at`;
  `tests/box_hold_probe.gd` follows the carrying hand. The right palm is
  cupped (its middle 2.4 cm up, the thumb's ridge 3.2, the curled fingertips
  3.7), so a box laid flat on the highest of it stood 1 to 3 cm clear of the
  palm and looked to float: it's tipped 6 degrees front up on the hand
  (`Figure3D.attach`'s new `tilt`; `BOX_FIT` `tilt`, `_box_tilt`,
  `_box_lift`), resting along the thumb's ridge and the fingers' curl, the
  fingertips up in front of it; held level in Bram's hand it's clear of the
  thumb (`level`, `_box_level_bottom`) and settles to the tip as it's brought
  in. The left hand lifts the lid with its palm held 13 cm over it and 6 cm
  in from the far edge (`lid_over`, `lid_back`), so the curled fingers come
  down onto the lid, not through it (at the bottom's height they went 2.1 cm
  into the box).
  After: `box_hold_probe a`: no skin of either hand in the box or the lid
  at any stage (taken, centred, on the one hand, lid up). In the game
  (`notes_1106_shot deck look=a`, 92 frames): the right hand clear of box and
  lid every frame; the left at the lid: its curled fingertips over the lid's
  far edge 1.1 cm deep for 6 frames as it swings up, and 0.7 cm into the
  box's far rim for 2 frames as it starts (was 2.1 cm with the palm at the
  bottom's height; raising it and moving it in from the edge didn't shift
  these: they're the fingertips wrapped on the edge doing the lifting, which
  reads right in the stills). No hand stretched or twisted in any still.
  Still open: a box on a cupped palm has a hollow under its middle, seen from
  the little finger's side at the box's own height; looks B, C and D weren't
  re-run (their hold is unchanged).
- Tam's letter (found on the way): the player's hands at its sides were
  opened by `OPEN_FLAT` too (flat 1.0), with the same stretching (the left
  hand twisted and its charm torn in the stills); with it gone his hands are
  as modelled there, curled, no skin in the letter before or after
  (`tests/letter_hold_peek.gd`, gone since 27 December: `tam_letter_peek`
  and `things_watch` do it). Left as it was: his palms sit 3 to 4 cm
  out from the letter's edges, not on them (the palm frame is offset from
  Player A's mesh), both before and after.

**The afternoon and the evening**

- **"You can miss talk with Corin by talking to Bram first in the evening. I
  don't want that to be possible: if you talk to Bram first have him say Corin
  was looking for you over by the mill"**: Bram's evening talk
  (`Ashford._bram_evening`) only offers "It's nearly midnight." once Corin's
  evening on the mill-race wall is done (`corin_pond`). Before that, after his
  "Look at them" lines the first time, he says: "Corin came looking for you
  while they were lighting the lanterns. Wouldn't say what for. He's gone off
  down by the mill, sat on the race wall on his own." / "Go and find him,
  Sprout. He's leaving soon enough, and he's too proud to come looking
  twice." (`bram_sent_corin`), and any time after that before Corin: "He's
  still down at the mill race, Sprout. Go on. Midnight'll keep." The evening's
  words put Corin first from the moment the sun's down
  (`AshfordDay.EVENING_CORIN`: "Enjoy the festival. Corin's gone off on his
  own, down by the mill race: find him. (Follow the arrow...) Then, before
  midnight, find Bram..."; `sunset` set the old Bram-only line, and Corin
  only came into it after a reload), and the arrow points down the lane to
  "Corin, at the mill race" until he's seen, then to Bram. Master Script v7
  (`docs/script/v7_prologue.md`) has the new lines and the rule. The rest of
  the evening: Tilly's thanks can't be missed (she runs up the moment the
  player's near her, and the sunset leaves them 2.4 m from her); Tam's bread
  and Nell's dance can, as the script has them (optional; nothing later
  depends on them but Tam dancing at midnight). `tests/evening_order_test.tscn`
  talks to Bram before Corin (twice) and after, and checks the words, the
  arrow and that midnight starts only after Corin.
- **"You can run through the villagers next to Ned"**: the dancers by Ned's
  fiddle, the children round Corin and his mam at the bakery door were
  extras with no body at all (`Cine.spawn` stands them in a bare node), so
  the player ran straight through them; the talking villagers (Ned, Hob,
  Bram, Tam...) had World's own and were solid already. Each has one now,
  `AshfordLife.solid` (an upright cylinder under their feet, 0.28 m across
  the shoulders, a child's 0.21, in the node they stand in, so it goes where
  they go), made with them in `AshfordP1.crowd`. Only the player is stopped by
  it: staged walks set positions and already go round people
  (`Cine.route`), and `Cine.blockers` leaves an extra's body out (it's a
  person, not a thing in the set; `tests/p1_v7_test`'s solids check too).
  So nobody dances or runs into a player who's standing still, the reel
  makes way (`AshfordP1._dance`: when a step in the next `DANCE_LOOK` 0.35 s
  would bring a dancer into the player, the couples' turning eases to a stop,
  `DANCE_EASE`, and they dance on the spot until the player moves on; the two
  couples keep their places opposite each other), a child's run or a
  shuffle, and Corin's step about, never ends where the player stands
  (`AshfordLife._on_player`). `tests/green_bodies_test.tscn` runs at each of
  them from eight sides: before, straight through every one of them; now
  the player stops at their body (0.0 cm in, every one) and is never left
  stuck (0 of 55 runs), stands in the reel's way without a dancer coming into
  them (the reel stops and starts again when they walk off), and Bram's walk
  past the dancers to Ned and the player's staged walk past the children
  aren't held up.
- **(found on the way) the player's hands in the race wall**: sat beside
  Corin on the mill-race wall the player's hanging arms went 9.6 cm into the
  stone (56 frames of the quick wall run), as Corin's had before 6 November.
  The pond film sits them with their hands in their lap (below) and the wall
  solid to their hands (`Figure3D.hands_off`, as Corin's), and the button's
  hand-over takes only the hand it needs and puts it back on the thigh after
  (`AshfordDay.corin_button`): 0 frames in the wall, the two palms still not
  into each other (`tests/notes_1106_shot.tscn wall`, which now watches the
  player's hands too).
- **"Hand goes through bench when you sit down with Nell"**: a sat figure's
  arms are its standing clip's, hanging at its sides, and on the bench that's
  straight down through the seat beside the hips: the player's hands went
  right through the boards (3.5 cm, the seat's whole depth to its middle)
  sitting down, sat and talking (14, 51 and 47 frames), and Nell's free left
  hand the same all the time she sat there (and her pat on the seat beside
  her went 1.5 cm under its top). Now the hands have somewhere to rest
  (`AshfordP1.lap_hands`, `LapMarks`): the player's on their thighs, a little
  over half way to the knee, palm down, fingers on towards the knee (each
  hand's mark rides its own thigh, read off the thigh's bones as they're
  posed each frame, so as they sit down the hands go onto the thighs as the
  thighs come forward, and stay there through the talk; standing up they push
  off the thighs as the legs straighten, then go back to the clip by
  themselves, `LAP_LET_GO`); Nell's free hand over the other on her stick (her
  skirt stands well off her thighs, so a hand "on the thigh" was inside the
  cloth and down on the seat; an old woman's two hands on her stick), back
  there after her pat, which now lays her palm flat on the boards and stops
  at their top (`PAT_REST`, `PAT_LIFT`). `sit_down(..., lap)` asks for it;
  `sit_with_nell` and the mill-race wall use it. Measured on the hands' skin
  (every vertex) against the bench as built (the seat, the backrest, the two
  legs, the lantern post) every frame (`tests/bench_hands_probe.tscn`, `nolap`
  for before): the player's hands 0 frames in it (was through it), Nell's 0
  (was every frame she sat), her pat 0. Left as it was: sat, the hips and
  thighs press up to 3.5 cm into the seat's top (both of them, before and
  after: `Figure3D.SEAT_PAD`), under the thighs where it isn't seen.
  `lap_rest = false` turns it all off.

- **(found on the way) a child running through Nell's bench**: the
  New Game walk-through (`p1_v7_test`) caught the third child running
  through the bench as Corin's talk began. With Corin met nearer the crate
  now, that child's place behind him (`AshfordP1`, "the children gather
  behind him") fell on the bench, and a walk that ends on a thing goes
  straight through it: the places are moved off anything solid now
  (`Cine.off_blockers`). And since a staged walk that starts inside a
  thing's circle is let through it (`Cine._keep_off`; a long thin bench's
  circle reaches well past its seat), the children's own runs and shuffles
  check the straight line against the set's real solids first
  (`AshfordLife._clear_run`: rays at a child's knee and chest, a body's
  width either side; people and the ground don't count) and hop on the spot
  instead when it's blocked.
- **(found on the way) the voice sheet's scenes**: a line after a lambda
  (`func(...)`) was filed under the scene "("; `tools/vo_sheet.py` skips
  those now.

### Gary's 8 November play-through notes (the memory, the morning, the green, the waking, the dawn, the cellar)

Thirteen notes from playing the Mac build, 8 November, and what each became
(`docs/handover/2026-11-08-pm.md`). Every look plays as Player A in the game
(`DollArt.player_look()`), so the game's stills check A.

**The Night of the White Sky**

- **"After Morrowen speaks at the beginning it glitches for a bit"**: the
  moment her line ended, `_sigilfall` made everything the tear and the Sigils
  are drawn with for the first time, spread over the next seconds: each
  colour's card read its painting off disk and compiled its own copy of the
  `CARD` shader (eight compiles of the same code), each colour's pool its own
  `POOL`, every strike its own streak material, the first ribbon, the first
  sparks and the first strike's sparks their particle shaders, and each landed
  as a hitch (the first card frame took up to 0.9 s more than its neighbours,
  the first impact frame up to 0.6 s). The picture itself never jumped. Now
  `WhiteSky._warm_sigils` builds it all under the caption, on black (a pit
  `"Warm"` at `WARM_AT`, in the camera's view behind his back: a ribbon, a
  streak, a strike's sparks, a small light, then one colour a frame — its card,
  its sparks, its pool — the hunter faded and whole, the look-up clip and the
  strike sound; freed two frames later; `warm_sigils = false` turns it off),
  and there is one `Shader` per kind shared by every colour (`_shared_shader`,
  `_streak`, `_pool_mesh`, `_streak_mesh`, `_impact_sparks`, `_trail_mesh`).
  After: no frame after the line stands out from its neighbours. Found on
  the way: if he stood still as the sky opened, the look-up clip held and
  setting off he slid over the snow in it for two seconds before his legs
  began; `_roam_step` releases it the moment he moves.
  `tests/white_sky_hitch.tscn -- <dir> [nowarm|stand|stills]` prints the
  frame times round the end of her line.
- **"Bram's hands twist when he picks up the baby"**: `reach()` fixed each
  hand's place and left its turn to the arm's IK: on the way down both palms
  faced away from the bundle (112 and 129 degrees off it), on it the hands
  were edge-on with the fingers across its ends, and standing with it the
  right palm faced away the whole hold; the marks were under the bundle's
  axis, which with any palm-up turn put the palm on top of it; and the carry
  turned the bundle to one fixed yaw, so coming at the child the way he walks
  it swung half round in his hands and his arms crossed. Now `_lift_child`
  turns each hand as it reaches (`Figure3D.palm`: palm up and in towards the
  bundle's middle, `LIFT_PALM`; fingers on under it, `LIFT_FINGERS`; a little
  cupped, `LIFT_FLAT`), the elbows out to his sides and low (`LIFT_ELBOW`),
  the marks set from where the palms should lie (`PALM_AT`, `MARK_OFF`), the
  cradle's yaw so the end his left hand holds stays on his left, and wrists
  and elbows given back at `_tuck`. After: no frame with a palm turned away
  (was 31 of 102), the palms 4 to 9 cm under the axis, elbows never in past a
  shoulder, hands uncrossed standing. `tests/white_sky_peek.tscn -- <dir>
  lift [side] [nowrists]` measures the wrists and elbows each frame.

**The morning**

- **"Bed scene looks much better, can we now make it slightly faster"**:
  nothing was wrong with it, it was long: from the fade-up to standing still
  after the stretch took 9.5 s (the get-out-of-bed clip 4.8 s at 1.15x, the
  stretch 2.8 s). Each movement is kept and brisker (`AshfordP1`, by
  `SWING_LIFT`): `RISE_STIR` 0.9 s from the fade-up to the hand going to the
  hem (was 1.4), `BLANKET_SECS` 0.6 for the morning's throw (was 0.8; the
  hand finding the hem inside `throw_blanket` is quicker for the midnight
  waking too, which keeps its own 0.7), `RISE_SPEED` 1.6 for the clip (was
  1.15) with the lift onto the mattress on its own `LIFT_IN` 0.28 s (timed off
  the blend at the new speed the hips dipped 4 cm), `STRETCH_SECS` 2.0 (was
  2.8), the step off the bed at 0.8 m/s. After: 6.7 s to standing, 6.9 s to
  the controls (was 9.8) — 29% shorter, the hips never dipping, no jump over
  the blend's 3 cm. `tests/bed_probe.tscn -- from=0 to=16` prints the
  timeline; `tests/attic_peek.tscn -- <dir> seconds=14.5 every=0.5 tap` takes
  the game's stills.
- **"When eating the porridge the spoon doesn't go all the way to the mouth,
  it only gets to about chest level"**: three things. The hand's target was a
  fixed point already under and in front of the lips (on Player A the lips are
  4.5 cm above and 17 cm ahead of the Head bone, measured off the mesh by
  `tests/mouth_find.gd`); the arm's IK puts the end of the hand bone on its
  target and the turn of the hand to hold the spoon swung the palm 7 to 14 cm
  short of even that; and the spoon lay centred along the fingers, entirely
  inside the cupped hand, so no still showed a spoon at all. Now `_eat` reads
  the lips as drawn (`mouth_of`, `MOUTH`), a `SpoonHold` modifier last in the
  skeleton's list holds the spoon by its handle's end in the fist and points
  it (`SPOON_LIFT`), its pitch going from `SPOON_DIP` down into the bowl up
  and over to `SPOON_UP` at the lips, the fist under the chin and the wrist
  turning with it (`SPOON_PALM_BOWL`, `SPOON_PALM`), the drawn fist read back
  each frame and the target corrected by what it fell short
  (`SPOON_FEEDBACK`, `SPOON_CORR_MOST`), the bowl end stopping at
  `SPOON_AT_MOUTH` (a centimetre right of and under the lips, 2 cm in front),
  his eyes on the bowl so the head dips to meet it; the spoon has a flat oval
  bowl, and the camera is over the counter's north end looking back at his
  face. After: the bowl end comes to 2.3, 1.5 and 1.3 cm from the lips on the
  three mouthfuls, pauses, and goes back to the bowl. `tests/eat_probe.tscn --
  <dir>` measures it and takes the stills.
- **"Door passes through player when it opens before leaving inn"**: the leaf
  (1.15 m, hinged on the east jamb, opening into the room to 100 degrees) was
  right; the player stood in its swing, the walk ending anywhere within
  0.85 m of `door_in`, 0.9 m from the hinge, and stepping off 0.4 s into the
  0.7 s swing, with the crate reaching 0.6 m further. `InnRooms.eve` has a
  `door_stand` now, the leaf's width and 0.7 m back from the wall (2 m from
  the hinge, the crate's near corner 1.29 m from it); `_taproom`'s walk ends
  at the stand or at the door as before, the camera glides to `DOOR_CAM` (the
  door's side of the table, player and door in frame) as they take the last
  step, the menu, then the leaf swings (`DOOR_SWING` 0.7) and they step off
  at `DOOR_STEP_OFF` 0.55 s, once it's past square, reaching the doorway with
  it fully open. After: the leaf into the player's capsule 0 cm and into the
  crate 0 cm every frame, through the doorway at 2.0 s with the leaf at 100
  degrees. `tests/door_swing_test.tscn -- <dir>` checks it every frame;
  `tests/taproom_walk_test.tscn` takes the crate itself now (it waited on an
  objective that no longer exists).

**The green**

- **"Corin is back to taking ages to walk over to you instead of as soon as
  you put crates down"**: his walk was one walk and did start, but late and
  out of sight. The player stood at the Lantern holding the crate for four
  seconds while Bram's wide swing round was waited for, Corin was only sent
  as the crouch began, his 10.6 m round the Lantern's foot took 5.3 s at
  `CORIN_WALK` 1.7, and from the crate's low shot (held 3.5 s for
  `bram_to_stool` and `home`) he was behind the player and then the Lantern
  the whole way; his first line came 4.8 s after the crate touched the grass,
  most of it spent looking at the crate. Now `_green` sends him
  (`corin_sets_off`) the moment the player stops at the Lantern, in the wide
  shot where he's seen setting off by the drum, and waits for Bram after;
  `CORIN_WALK` is 2.0 (his own clip at 1.18x, no slide); once the crate's
  down `bram_to_stool` runs un-awaited, the player looks up to Corin and
  `home` glides the camera up behind them at once; if he arrives before his
  talk begins he stands waiting with his eyes on the player
  (`_corin_comes` keeps `life_busy`) instead of the green's life shuffling
  him; `corin_calls` glides straight into the talk's own framing
  (`two_shot_cam`) with no cut, and when he's already there it glides round
  from behind the player. After: sent at 5.0 s, at his mark at 9.8 s, the
  crate down at 10.8 s, his first line at 13.3 s — 2.5 s after the crate
  touched (was 4.8), one walk, no jump, no cut back. `tests/notes_1106_shot.tscn
  -- <dir> walk` times the moments and fails if he's sent more than half a
  second after the crate touches or speaks while still walking.
- **"Left hand still goes through box as you're holding it when you open it
  to reveal cards"**: three things the 6 November bone checks couldn't see,
  found by checking the hands' skin (`tests/hand_skin.gd`). Gary's box model
  isn't `CARD_BOX_SIZE`: `_card_box` sized it by its width alone, and it's
  16 x 6.3 x 12.4 cm, not 16 x 11 x 9.5, so every hand placement had its
  bottom 2.3 cm lower than meant and its back 1.4 cm further over the wrist
  (`Ashford.box_size` reads the model's own size now, and `_box_back`,
  `_box_lift`, `_box_right_at`, the grip marks, the lid edge, the right hand's
  way round and Bram's palm hold all use it). The palms are thicker than a
  skin's width (2 to 3 cm of heel and thumb mound over `palm_frame`), so the
  palms sat 1.3 to 2.3 cm inside the box: `BOX_FIT` now has each look's
  `bottom` from its skin profile (A 2.8, B 3.2, C 2.5, D 2.2, Bram 2.7 cm) and
  the rigged thumbs' `thumb` aside, `sink` is gone (`_box_bottom`), and the
  right palm's mark sits `BOX_RIGHT_UNDER` further under. And Player A's hands
  are modelled as loose fists (`FROZEN`): his fingers stand 10 cm up from the
  knuckles and his thumb 6 to 9 cm, so a 12.4 cm box on a 6.6 cm palm had the
  fingers up through its front half and the thumb through its side whatever
  was done with it — the open-box view Gary saw. `Figure3D.OPEN_FLAT`: when a
  flat hand is asked for (`palm(..., flat)`) a hand modelled closed opens, A's
  fingers turned 70 degrees out of the curl at their roots about the knuckle
  line, the thumb 60 degrees down along the hand's side (`_turn_hands`,
  `_turn_bone_about`). In `_first_deck` the right hand is laid flat over the
  lid with its fingers kept pointing ahead as it turns, and as the lid swings
  open the hand turns with it, palm to the lid's face (`lid_follow`). After:
  in the game (`notes_1106_shot deck look=a`, 92 frames from the hand-over
  through the reveal to the box going down) no hand's skin in the box or the
  lid, no bone either (before: 200 to 223 left-hand vertices in the box, 3 cm
  deep, 63 to 77 in the lid); `box_hold_probe` A, C and D clear, B's skin
  clear with the bone test's extrapolated right-pinky tip 0.9 cm at the box's
  front edge (probe only). `tests/box_hold_probe.gd -- <dir> <look>
  [open=<deg> thumb=<deg>]` measures the skin and prints the palm profiles
  `BOX_FIT` comes from.

**The waking, the dawn and the cellar**

One cause under three of these (8, 9 and 13): a per-frame "palm correction"
that read `Figure3D._palm_point()` between frames, where a bone has only the
clip's pose (white_sky.gd notes the same), so it saw Bram's hand at his knee
and drove the target away to its clamp. The palm and the shoulder joint are
read at `skeleton_updated` now (`Ashford._palm_watch`, `_palm_unwatch`), the
target is capped at `SHOULDER_REACH` (0.96 of the arm) so an out-of-reach
point can't wind it up, and a hand comes to a shoulder from above and outside
and leaves the same way (`SHOULDER_FROM`, `SHOULDER_GLIDE`,
`_shoulder_leave`).

- **"When Bram puts his hand on player shoulder it goes through it when you're
  both sitting on the bed"**: his hand was 11.4 cm into the player in 105 of
  107 reaching frames, the target 7 cm over the Arm joint where Player A's
  shoulder top is 10 cm over it, the elbow in front so the hand came up on
  its edge from the side. Now `_shoulder_point` (`side`, `reacher`, `hand`)
  puts the palm's middle `SHOULDER_TOP` 12 cm over the joint and
  `SHOULDER_OUT` 2 cm outboard, rolled `WAKE_ROLL` 25 degrees in towards the
  neck with the fingers forward over the front, the elbow round behind them
  (`WAKE_ELBOW`), his thumb (modelled folded 7 cm under his palm) opened by
  `Figure3D.OPEN_FLAT["bram"]`; the elbow 57 to 123 degrees, never locked,
  the two bodies never overlapping. Left: the index and little fingertips
  drape 2.6 to 3.4 cm inside the test's 10 cm sphere round the joint (the
  real shoulder is flatter than a sphere there) and a frame or two of
  transients as the hand arrives and leaves.
- **"After it mentions about the Herald, Bram's arm distorts"**: the shoulder
  was picked before either had turned — the far one, 0.90 m from his own
  shoulder against an arm of 0.56 — so the arm locked straight and twisted to
  point at it. Face to face the near shoulders are 12 cm further apart than
  the hips (both idles hold the shoulders back), so the two now stand
  `WIN_APART` 0.46 at the window, and as he turns Bram steps in `WIN_STEP`
  0.12 and turns `WIN_OPEN` 30 degrees past them so his right shoulder swings
  forward (`eyes_on` keeps his eyes on their face), waits for the turn, then
  his right hand goes to their left shoulder (`WIN_ELBOW`, palm down), and
  comes off (`_bram_hand_back`) before the walk to the hatch. After: the
  target 0.48 m, elbow 93 to 137 degrees, never locked, settled frames 0 to
  0.9 cm. Left: as the hand comes in (half a second) the forearm passes 5 to
  9 cm through the player's upper arm on its way up.
- **"Dawn, after Hob's line, it takes a while to load"**: the Herald was built
  after his line, and the frame that first drew it compiled its burial
  cloth's shader, its mist's and the visions' (a 3.6 s frame with 176 nodes
  built). `Ashford._warm_herald` builds the Herald, its mist and a vision with
  every Champion's name while the screen is black at the start of `_dawn`,
  before the caption (checked: the black at alpha 1.0, every warm-up still's
  brightest pixel 0), `_herald_ready` takes it from there, `PaleHerald.shader_for`
  shares one compiled shader per kind, the Champions' pictures are held
  (`_faces`). After: nothing built after Hob's line, the longest frame there
  1.6 times an ordinary one (the close two-shot of the kneel, rendering load).
- **"After the Herald, when it cuts to Bram he is crouched and distorted
  while talking"**: the village knelt in the way down of the sit clip (a
  squat with the back bent), and Bram's arm reached straight out of it to the
  shoulder tracker, which was left alive to the hub's end. `_kneel` is the
  one-knee kneel now (`Figure3D.kneel(..., upright)`, `KNEEL_LEAN`), the
  tracker is freed as soon as his hand is off. Measuring everyone's kneel
  found `Figure3D._kneel_pose` itself wrong: the Hips offset the wrong way
  (hips 12 cm low, the kneeling knee 2 to 5 cm under the grass, the planted
  foot's ankle 6 to 16 cm under and its toes pointing on down), so `upright`
  is the one-knee kneel at its right height, the planted shin from the
  figure's own lengths, feet flat (`KNEEL_TOES`); the default kneel is left as
  it was because the White Sky's lift has his stoop and hands tuned to it.
  After: from the Herald's going to his hub line, 126 frames, crouched while
  walking 0, arm still reaching 0; knee joints 6 to 9 cm up, toes on the
  grass, everyone.
- **"Then in the next scene his body is going through the stairs"**: the
  cellar's `stairs` point is the staircase's middle, and the player packed
  half a metre west of it, stood in its bottom two steps (the left foot 16.6
  cm in for 197 frames). They kneel on both knees now (`Figure3D.kneel` with
  `both`) 1.5 m west of it, palms flat on the satchel's flap (`PACK_AT`,
  `SATCHEL_AT`, `PACK_HANDS`, `PACK_FLAP`, `Figure3D.press`); 0 frames in the
  steps, knees and toes on the floor. And Bram's marks (note 13, found while
  there): he knelt a metre off the marks with the cask between and reached
  for them through it, arm locked straight 64 frames, hand through the cask.
  Now on both knees 0.26 m off the timber (`MARKS_KNEEL`, `MARKS_LEAN`), palm
  tipped 30 degrees off it (`MARKS_TIP`), one point glided mark to mark
  (`_press_mark`, `MARKS_IN`, `_marks_done`), the three nearest then the last
  (`MARKS_PRESSED`), turned 45 degrees not square to the player for the line;
  palm 0.30 to 0.44 m from his shoulder, never locked, feet clear of the
  timber (left: the wrist 1.2 cm in for two frames at the lowest mark).

`tests/after_midnight_shot.tscn -- <dir> bed|dawn|cellar|warmonly [every=N]
[choice=N] [nomesh]` measures all of it: Bram's hand bones and skin against
the player's mesh (skinned on the CPU), the reach against his arm, the elbow,
the frame times through the dawn, everyone's kneel, both figures against the
steps, the timber and the cask.

### Gary's 6 November play-through notes (the memory, the first day, midnight)

Twelve notes from playing the Mac build, 6 November, and what each became
(`docs/handover/2026-11-08.md`). Since Master Script v7 every look plays as
Player A in the game (`DollArt.player_look()`), so the four-look stills
check A in the game and the others only in the plain-stage probes.

**The Night of the White Sky**

- **"Bram still walks very weird at start of game"**: the 5 November posture
  had gone too far: walking, his back leant 7 degrees behind upright and his
  face was turned 14 degrees up at the sky, and the coat model's own walk put
  each foot down on the line of the other, swung the left arm out wide and
  slid his feet a quarter of his pace. He walks on the taproom Bram's own walk
  now (`Figure3D.OWN_CLIPS`, `OWN_GAIT` 1.76), and `POSTURE`'s `bram_coat`
  entry brings his back a little forward over the hips, keeps his face level
  and his arms hanging: 3 degrees forward, arms 16 degrees out, feet a hip's
  width apart and still on the snow. `tests/gait_probe.gd -- <model> [pace]`
  measures it on the pose as drawn; `tests/coat_walk_peek.gd` takes stills.
- **"Can we make the whole scene like the shards of ice and the cards look
  much better"**: the spires were plain cones of near-black glass. They're
  clusters of six-sided ice crystals now, pointed, faceted, their feet sunk in
  the snow (`WhiteSky._crystal_mesh`, `_low_ground`), in the `ICE` shader:
  deep blue ice you see into, thin cracks and drifting specks of light inside
  (`ICE_LAYERS` by Gfx level), the edges and points catching the light, frost
  on top and snow at the foot; the crater's are paler and lit from within, and
  the filmed duel has a ring of them (`_ice_round_duel`). The Sigils are real
  cards (`sigil_card`, the `CARD` shader): rounded corners, the card back one
  side, a painting of their colour (`CARD_FACES`) with a pulsing rune ring the
  other, a line of light round the edge; they flutter down (`_flutter`) with a
  ribbon of light (`TRAIL_LEN`) and on a Mac sparks, flare as they land with a
  round pool of light on the snow (`POOL`), never on the child or at Bram's
  feet (`CARD_CLEAR_CHILD`, `CARD_CLEAR_HIM`). `tests/white_sky_peek.tscn --
  <dir> ice|cards`.
- **"Baby still levitates off ground into Bram's hands"**: on one knee his
  straight arms ended 15 cm over the bundle, so it rose to meet them. He
  kneels square on to it (`_kneel_dir`, `_kneel_spot`) and bends right over it
  from the hips (`Stoop`, `STOOP`); it doesn't move until both hands are on it
  (`lift_gap`, `HANDS_ON`, measured on the pose as drawn), then comes up with
  his back (`LIFT_SECS`). Filmed low on his right; "Hush, now" over his left
  shoulder (`_held_shot`). `tests/white_sky_peek.tscn -- <dir> lift [side]`.
- **"When Bram's battle happens in the beginning it stays on a white screen
  for ages"**: the whole duel was built and drawn for the first time in the
  white. It's built behind the memory while the pick-up prompt waits now
  (`WhiteSky._prepare_duel`, `DuelScreen` `spec.hold` and `go()`), warmed and
  then not drawn until the cut (`DUEL_WARM_SECS`, `DUEL_WARM_MAX`); the white is
  a short flash (`WHITE_HOLD`); the duel is ended before its screen goes
  (`_end_screen`). Nothing of the inn was found showing or playing behind it.

**The first day**

- **"Corin starts walking up when you put down lanterns but then it cuts to
  him back where he was and walks up again"**: his talk started a second walk
  while the first was under way, and the green's life could take him back to
  his old spot. One walk now (`AshfordP1.corin_sets_off` keeps `corin_meet`;
  `corin_calls` lets it finish, walks only the rest if he was stopped short,
  and the camera glides instead of cutting); `AshfordLife` leaves him alone
  while he's `corin_coming`. `tests/notes_1106_shot.tscn -- <dir> walk`.
- **"Bram's card box now goes through player's arm while he's holding it"**:
  Player C's hands have no middle or little finger bones, so they never turned
  palm up (`Figure3D._knuckle_rest` now); Player A's kept thumbs came up
  through the box's side and lid; Player D's box floated 3 cm over the palm
  (`Ashford.BOX_FIT`, `_box_lift`, `_box_aside`). The box sits halfway between
  the hands as it's taken (`BOX_ASIDE`, `Figure3D.attach`'s `aside`), the left
  hand slides under its middle with the box kept still, the right drops away
  below it. `tests/box_hold_probe.gd -- <dir> <look>`; `tests/notes_1106_shot.tscn
  -- <dir> deck look=<a|b|c|d>`.
- **"When you meet Corin in evening his hands look through the wall he is
  sitting on; his legs also go through the wall when he turns to you"**: he
  sits towards the wall's meadow edge so his shins hang clear
  (`AshfordDay.RACE_WALL`, `CORIN_SEAT`), one hand flat on the wall top, the
  other in his lap, the wall solid to his hands (`_corin_rests`; `_corin_up`
  undoes it), and he turns his head alone (`_corin_eyes`, `_corin_beat`,
  `Figure3D.eyes_on`). `tests/notes_1106_shot.tscn -- <dir> pond|wall` checks
  legs and hands against the wall every frame.
- **"When Corin hands you something your hand goes through his"**: the
  player's hand comes in under the edge of his, palm up, beside and a little
  lower (`BUTTON_ACROSS`, `BUTTON_UNDER`); he tips his hand and the button
  slides into their palm; a close shot of the hands.

**Midnight and the waking**

- **"When you're doing the heave pull with the cart the players aren't doing
  anything"**: the player crouches at the cart's tail and takes the tail board
  in both hands (`HEAVE_GRIPS` on the slats, `HEAVE_STAND`); each HEAVE is a
  strain up out of the crouch with the cart coming up in their hands
  (`HEAVE_TIP`); on the PULL they stand with it (`HEAVE_PULL`) and Tilly, by
  Corin's head (`TILLY_AT_HEAD`), drops down (`TILLY_CROUCH`), takes him under
  the arms and drags him clear; the player comes round the tail to him
  (`HEAVE_TO`). `tests/night_close.tscn -- <dir> heave`.
- **"The hay cart that falls on Corin seems really big"**: it was 2.5 m across
  the wheels and 2.46 m to the top of the hay. `AshfordVillage.HAY_CART_SCALE`
  everywhere it's used (Ashford, the mill, Solhaven): 1.9 m across, 2 m high;
  Corin lies at `Ashford.CART_PIN`; `set_cart_tip` turns before it scales so it
  doesn't skew.
- **"When you wake up in bed after the white card you're not under the
  covers, your body is half way through them"**: his own hand throws the
  blanket back before he sits up, after the white light as in the morning
  (`AshfordP1.throw_blanket`); the attic bed is `InnRooms.BED_FOOT` longer at
  the foot and the blanket (`BLANKET_L`, `_blanket_points`) covers him to his
  boots, where they had stuck out through its end.
- **"When Bram sits down on the bed his arm goes through the player and his
  eyes are weird"**: he sits `AshfordNight.WAKE_BESIDE` along from them, his
  near hand palm-down on their shoulder (`WAKE_ELBOW`, `palm`), back to his
  knee as they look at their hands (`_bram_hand_back`); he only glances their
  way (`look_turn`, `WAKE_LOOK_TURN`) and the shots keep his face to the
  camera. His eyes are painted on the texture, so side-on they still look odd:
  a Bram model with modelled open eyes would settle it.

### Gary's 5 November play-through notes (the memory, the opening, the green)

Eleven notes from playing the Mac build, 5 November, and what each became
(the duel's, "Make the battle look better, at the moment it looks boring, I
want it more dramatic", is under "A more dramatic duel (5 November)" in the
Duel Lab section):

- **"Why does Bram pause after Morrowen finishes talking?"** He was being
  stopped: once her line ended the walk was taken off him for four seconds,
  the camera cut to the sky over his shoulder, and he stood looking up as it
  tore, which read as the game hanging. Nothing stops him now
  (`WhiteSky._sigilfall`): the sky tears over him as he walks, the roaming
  camera behind him lifts its eyes to the tear for a couple of seconds and
  comes back down with him still in the foot of the picture (`_sky_look`,
  `SKY_LOOK_UP`/`HOLD`/`DOWN`), he looks up himself only if he happens to be
  standing, and the arrow comes up after `COMPASS_AT`.
- **"Compass should be more of an arrow"**: `WorldHUD.Compass` is one big
  gold arrow now, a broad head on a tapered shaft with a dark edge and a
  soft glow, nudging forward along its own line, on a faint dark disc so it
  reads over snow or sun; the dial's four points and tick marks are gone.
  Still `Compass` by name, with the same calls, so the map can grow from it.
- **"Bram looks hunched over. Have him stand up straight"**: his coat
  model's clips round his back from the hips up and carry his head a hand's
  width ahead of him. `Figure3D.POSTURE` has a `bram_coat` entry now (the
  three spine bones drawn up, the neck up and back, the face kept level, the
  shoulders back); `tests/stance_peek.gd -- <dir> [model] [tag]` shows any
  model standing and walking against a plumb line. The taproom's own Bram
  (`bram`) stands well enough as he is.
- **"Bram picks up the baby weird, it more levitates into his arms rather
  than him picking him up"**: the bundle rose on a path of its own while he
  stood, the hands chasing it. `_lift_child` picks it up the way anyone
  picks up a baby: on his knee he gathers it in to his chest first
  (`GATHER_SECS`), then stands with it held there (`RISE_SECS`), the bundle
  carried relative to his chest bone every frame (`CRADLE`) so it comes up
  with him and the hands stay under it.
- **"When you write player's name on mirror can we make that look better,
  at the moment it looks like they just wave their hand in front"**: the
  hand had slid once across the glass while the whole name faded up at
  once. `AshfordP1._write_in_frost`: the hand is turned so its fingers point
  at the glass, palm in and down, the knuckles on the frost
  (`_finger_to_frost`, `WRITE_FINGER`); each letter comes up in turn under
  the hand as it travels along the line, rising and dipping over each the
  way a hand writing does; a letter is the frost cleared dark with a bright
  rim of pushed frost round it (`WRITE_INK`, `WRITE_RIM`; one Label3D a
  letter, the name's own label taking over once it's written); a faint
  squeak of skin on cold glass with each letter (`Sfx` "frost_write").
  `tests/mirror_shot.tscn -- <dir> a write` takes stills through it. (Player
  A's hand is a loose fist, his fingers kept as he modelled them, so it's
  the knuckle that writes; an extended finger waits on his 4K remake.)
- **"Bram doesn't try and stop you when you approach the second door to the
  right of the fireplace"**: the taproom's two doorway zones shared one
  six-second clock, so going from the kitchen's doorway to the passage's (a
  two-second walk) met silence at the second. Each zone keeps its own clock
  now (`AshfordP1.walk_room`, `STRAY_AGAIN` 3 s), the zones reach a stride
  further into the room, and the passage's turns the player back
  north-west, clear of the trestle bench (`InnRooms.eve`'s `stray_zones`).
- **"Kids around Corin when you first walk out of the inn take a while to
  come to life and they keep stopping and staring at player"**: life on the
  green (`AshfordLife`) began only once the walk out of the inn had ended,
  and nobody acted for up to four seconds after that; between runs the
  children stood for three or four seconds and one time in five turned to
  stare at the player for as long. Now it starts as the inn's door opens
  (`AshfordP1._street`), the green's people may move through the opening's
  own shots, which never have them in (`life_through_cine`, taken off when
  Corin's scene begins), everyone's first move comes within a second
  (`FIRST_MOVE`), and the children are hardly ever still: a run, then a
  hop, a cheer or a shuffle inside two seconds, their eyes on Corin, a
  glance at the player now and then no longer than a glance (`KID_GLANCE`,
  `KID_GLANCE_CHANCE`). Corin's own look at a passing player goes back to
  his audience after a second or so.
- **"Can Corin start walking over as we're putting planters down so we're
  not waiting so long for him to get to player"**: he sets off across the
  green the moment the crate starts down (`AshfordP1.corin_sets_off`,
  `CORIN_MEET`, `CORIN_WALK`), so by the time the camera's home he's there
  or nearly; `corin_calls` finds him where he is (or picks up his walk) and
  gathers the children behind where he'll stand.
- **"Players fingers still go through box when we see player holding box
  when Bram hands it over"**: Player A's fingers are kept as he modelled
  them, in a relaxed curl, so a box centred on his palm had its front half
  under the curl and the fingers came up through it. `Figure3D.attach` takes
  an `ahead` now, and the box sits back on the palms (`Ashford.BOX_BACK`,
  4.5 cm towards the wrists; the grip marks, the right hand's mark under the
  box and the left hand's place under its middle all moved with it): it
  rests from the heel of the hand to the finger roots and the fingers curl
  up in front of it, a cupped hold. `tests/box_hands_peek.gd` and
  `tests/hands_shot.tscn -- <dir> box` show it.
- **"When you go to sit next to old Nell your legs go through the bench"**:
  anyone more than a step off the seat glided standing to the seat's middle,
  straight legs through the boards, and sat there. `AshfordP1.sit_down`
  sits the way anyone sits now: standing where the feet will be once sat
  (`Figure3D.seat_feet_ahead`), the hips go back and down onto the seat as
  the knees bend, the feet staying put, the sit and the shift one move (the
  spot taken for the seat moving with them); `sit_with_nell` and
  `bram_to_stool` walk to that spot. `tests/bench_shot.tscn` checks the legs
  against the bench sitting down as well as getting up.

### Gary's 4 November play-through notes (the opening, the village, the menu)

Sixteen notes from playing the Mac build, 4 November, and what each became
(the Night of the White Sky's six are under Story mode, the duel's under
"Faster, more cinematic duels"):

- **The title screen** ("can we animate it or make it look better"): the
  painting itself moves (`TitleScreen.ArtLayer`'s shader: the rivers of
  gold light run down the mountain, the brightest stars twinkle on their own
  clocks, the sea of cloud roils under a slow warp), a shaft of light stands
  and breathes over the Throne, a shooting star crosses the sky every six to
  thirteen seconds, and on opening the title rises in with a sweep of gold
  across its letters and the buttons come in after it one by one
  (`TitleScreen.Lights`, `Logo.set_sweep`). `tests/title_shot.tscn` still
  takes its three stills.
- **The attic's decorations** ("flowers coming out of ceiling", "broken items
  on the side", "picture on side look like drawn by a 2 year old"): the
  bunch of lavender hung from a collar beam is gone; the shirt and breeches
  draped over the chest with a sleeve and a leg hanging (the broken-looking
  boxes) are two neat folded piles on its lid; the three scribbles pinned
  by the mirror are two of Gary's card paintings (the Lantern Moth and
  Brookfin) in plain oak frames and a proper ink map of the valley on
  parchment (`InnRooms._sketch`, 256 pixels, soft-edged: the river, the
  road, the green's ring of houses with the inn in red, the mill, hills,
  trees, a compass rose); the rag rug is one picture on a flat oval
  (`InnRooms._rug_texture`: braided rings, a plait across each) in place of
  six stacked discs that read as a target.
- **Player A's little finger** ("the baby finger looks deformed"): his
  Tripo3D rig put every finger joint within a centimetre or two of the
  knuckles, jumbled, with nothing of them along the fingers, so the idle's
  curl of the fingers turned the skin about the wrong pivots (the right
  hand's little finger worst, the left with its wristband too). His finger
  bones are kept at rest now (`Figure3D.FROZEN`, in the Posture modifier):
  the hands as he modelled them, moving whole from the wrist.
  `tests/hand_peek.gd -- <dir> [look] [idle|walk|rest]` takes close-ups of
  both hands.
- **Walking to the mirror** ("it cuts player out due to stairs leading up"):
  the camera for that walk was up in the south-west corner by the roof, and
  the collar beams stepping away across the room came between it and him;
  it comes along behind him now, under the beams (`cam_follow` on the attic
  for that walk, at 1.62 m).
- **Eating the porridge** ("his arm goes through himself"): the palm had been
  sent to the mouth itself with the spoon hanging from it, and the elbow's
  usual hint (out and back) folded the arm back past the shoulder so the
  forearm came forward through the chest. Now the hand stops a spoon's
  length short of the mouth, off to his right, the spoon lies in the palm
  with its bowl end towards him (`Figure3D.attach`), and the elbow is kept
  down in front of the ribs: `Figure3D.elbow(side, at)` puts the hint a
  reaching arm's elbow bends towards where it should be (their own frame;
  `Vector3.INF` gives the usual one back); the targets are in his own frame
  (`Figure3D.to_own`) so they go with him.
- **Taking the card box from Bram** ("arms go into body"): with the hands side
  by side under the box in front of the belly, the same elbow hint bent the
  elbows back past the flanks and the forearms ran in through the sides of
  the body. The elbows are held out to the sides and a touch forward at the
  ribs for as long as the box is held (`elbow`, given back in `_drop_box`),
  and the low hold after the reveal is out from the belly (`hold_point(0.52,
  0.78)`, was `(0.36, 0.8)`).
- **The taproom door showing night** ("it shows it as night outside but then
  you walk out into day"): the doorway's view is a picture of the village
  taken once (`InnRooms.view_of`), and under the title screen it was taken
  before the opening turned the day on. `AshfordP1.warm` sets the daylight
  first now (the attic's window view too).
- **Going back to Tam's** ("you go through the floor"): the second time at the
  field gate the game asks whether to go down to the mill, and the question
  didn't take the controls, so a held key or the pad walked the player on
  past the gate, where the lane climbs and the village has no ground to
  stand on. The question stands them still (`AshfordDay._lane_go_again`:
  `busy`, the controls hidden), and a solid wall just past the gate stops
  free walking down the lane at all (the way to the mill is `to_mill`'s own
  walk, which isn't stopped by it).
- **The Deck in the menu** ("give each totem a proper back story, why that
  shard took that form"): every one of the 49 Totems has its story
  (`scripts/duel/duel_lore.gd`, `DuelLore.BACKSTORY`: what the Shard found
  when it fell, and why it kept that shape), shown under the card as "WHY
  THE SHARD TOOK THIS FORM" in the Deck's and the Codex's card view
  (`Codex.Detail`) once the card is owned (a card seen but not owned says
  its story is told once it's yours); the duel's quick card view keeps to
  the short words.

### Gary's 29 October notes on the opening

- **Bram wiping the counter** ("he is waving his hand above it ... he needs a
  cloth in his hand"): a striped linen rag lies on the oak under his palm and
  goes where his hand goes (`AshfordP1._rag`, `_wipe`), long strokes from side
  to side; his palm is held down in the cloth's wad (`Figure3D.press`, after
  everything else: the reach alone left the turned hand a hand's depth over
  it), the fingers half curled round it (`Figure3D.palm(..., flat)`). He
  stands a step nearer the counter (`InnRooms.BAR_BEHIND`).
- **The counter is solid to hands** ("when he is talking to player his hands
  are still going onto the wood of the bar"): `Figure3D.hands_off(boxes)`, a
  modifier after the clip, the reaches and the hand turns: a hand (wrist,
  palm, every knuckle and the fingertips) found inside a box is moved out of
  it the shortest way (up onto the top when the wrist is at its height, else
  out of a side), the arm bending to put it there (`_move_wrist`, two bones).
  `InnRooms.eve()` gives the counter and its raised flap as `hand_solids`.
- **The taproom's walls**: windows at last (Bram's first line is about the
  shutter): one in the west wall behind the bar, two in the north wall west
  of the door, leaded diamond panes of old glass with the frosty morning
  behind them (`assets/shaders/village/pane.gdshader`), frames, deep sills,
  shutters folded back inside, and the one he means swung half open and
  knocking in the draught; cold daylight through each onto the floor
  (`InnRooms._eve_windows`, the walls round them `_wall_with_holes`). Behind
  the bar (`_eve_dressing`): two shelves of stoneware jugs, green and brown
  bottles, pewter plates on edge, crocks, a candle and a paper lantern folded
  for tonight; copper measures on the hooks; the inn's painted board, The
  Crooked Lantern; Bram's round shield from the Shards with a short sword
  behind it; dried hops along the beam. The counter's top and flap are
  polished honey oak (`InnRooms.counter_oak`), not the beams' near-black.
- **Bram's card box, in his hand for real** ("can't you add mechanics so it
  actually fixes it"): `Figure3D.attach(node, "palm"|"between", ...)` puts a
  held thing where the hands are, every frame, after the hands are solved:
  on one palm (its up the palm's way out, its front the way they face), or
  between both palms (`gap`: the arms bend to put each palm on its side). It
  can't hang in the air: it's where the hand is. `Figure3D.grip(node, gap)`
  puts the palms on a thing's two sides without moving it (taking it from
  someone). `palm_frame(side)` is a palm's place and turn as drawn. Bram no
  longer carries it over: it comes out of his apron pocket on "You do now."
  on the flat of his right hand and goes out to the player on it; their
  hands come to its sides and it's theirs, between their palms; then
  ("his hands are in the way when he opens it") it's set on the flat of
  their left hand, the right goes to the front of the lid and lifts it as it
  swings up, and the shot cuts to a close one from beside and above, looking
  into it (`Ashford._into_box_shot`). The deck in Gary's box shows the card
  back on its top card. `tests/hands_shot.tscn -- <dir> box` checks the palms
  are the box's width apart while it's between them.
- **Corin's back** ("still a hole in the back of Corin at the top when he
  turns around"): a pit in the model at his left shoulder blade, 23 cm deep
  through his body (the 23 October fixes only recoloured it).
  `tools/patch_hole.py MODEL --at X,Y --radius R --mirror --bake` lays a patch
  of new triangles over it on the back's own surface (its depth filled in
  smoothly from round it), skinned like the back round it, with its own
  little texture (`corin_patch.png`, `corin_patch_mr.png`): the vest as it is
  at its rim, blending to the other shoulder blade's, mirrored, at its
  middle. `tests/back_peek.tscn -- <out.png> <id> [clips]` takes a character
  from behind, three-quarters and above in clips.
- **Player A's nose** ("face still look weird around the nose area"; then,
  29 October 17:06, "take the original of that model and put the old head
  on it"): his mesh, UVs and colours were Gary's own all along (the same
  points as his "New Player a.glb", 25 October; the atlas is his colour map
  at 2048); what was missing was its **normal map**, the fine shape painted
  into the light (the bridge and nostrils, the eyelids, the folds in his
  shirt), which `rig_character.py` leaves out. Put back on the rigged model
  with StandardMaterial3D it lit him in patches: on the Compatibility
  renderer (the phone link) Godot 4.7's skinning pass decodes a rigged
  mesh's tangents the other way from how it encoded them, so each island of
  the atlas was lit from a different side (the unskinned mesh was fine; the
  same tangents written into the file came out the same). So a model with
  `<model>_normal.png` beside it wears `assets/shaders/character_nm.gdshader`
  (`Figure3D.dress_normal_map`, also in the portraits): his own colour and
  metal-roughness, and the normal map read through a frame worked out per
  pixel from the screen derivatives of the surface and its UVs (signed by
  the UVs' winding, so the same on GL and on Vulkan/Metal), needing no
  tangents. `tests/nm_check.gd` measures it against StandardMaterial3D on the
  unskinned mesh (a mean difference of 5 in 255, the rigged model the same).
  `tools/add_normal_map.py MODEL.glb <maker's.glb|normal.png>` puts a normal
  map beside a model; `player_a_normal.png` is his, at its own 2048. His
  portrait is re-rendered. (`tools/heal_face.py`, painting over the nose
  from the front, was tried that morning and taken back the same afternoon.)
- **Nell's stick** ("goes through the bench before you sit with her"): sat,
  her stick stands on the ground by her right knee, clear of the seat
  (`Figure3D.plant_stick(foot)`: the hand turned so the stick hangs straight
  from it and the arm bent to put its foot there; `STICKS` has where its foot
  is in her hand's frame); standing lets it go. People sit a few cm forward
  on her bench (`AshfordP1.BENCH_SIT_FWD`: her shawl showed through its back).
- **Getting up off the bench** ("your legs go through the bench as you get
  up"): `AshfordP1.stand_up` brings them up onto their feet where their feet
  were, in front of the seat (`Figure3D.seat_feet_ahead`), the body coming
  forward as they rise; it had straightened the legs up through the seat.
  `tests/bench_shot.tscn -- <dir>` stages Nell and the player on it, and
  checks the player's shins and feet and Nell's stick against it every frame.
- **Nell's face in her duel** ("the image for her is different then her
  model"): the friendly duels named their teacher's stand-in look (Nell's
  `elder` is Old Maren's face, Tam's `farmer` the crowd's); now `nell` and
  `tam`, the portraits rendered from their own models (`DuelTutor._show_box`
  takes a rendered portrait first).
- **The way to Tam's mill** ("It's not clear for players how to get to
  Tam's mill"): Bram says where it is after the Lantern Duel ("Take the lane
  by the signpost, off the east side of the green, and on through the field
  gate"); the objective names it until Tam's been seen (`FESTIVAL_TAM`;
  `EVENING_CORIN` for Corin by the race in the evening); an arrow on the
  screen points the way, at the screen's edge when it's off it and over the
  place when it's on it, with how far (`WorldHUD.set_way`, `WayMarker`; to
  the signpost from the green, to the gate once they're in the lane:
  `AshfordDay.show_way`); a soft pillar of light stands over the gate
  (`AshfordDay._beacon`). Above all, the camera now follows them up the lane:
  it stopped at the green's edge (`CAMERA_X_LIMIT`) and they walked off the
  screen behind a cottage. `Ashford.CAMERA_REACH` lets it follow there and
  turns it to look along the lane between the cottages
  (`World._cam_yaw`, eased; the pad and the keys turn with it, so up is
  always into the screen). `tests/way_shot.tscn -- <dir> [phone]` checks the
  way and takes stills from the game's camera with the HUD up.

`tests/p1_v7_test.tscn` plays P1 New Game to midnight as a player would (taps,
answers, the name, both friendly games, the sunset, the evening; `stop=<words>`
stops once the wait those words describe is reached, e.g. `stop="the street"`
for the attic and the taproom only);
`tests/film_test.tscn -- <dir> midnight` plays on from there to the Thornwood.

The Prologue's first part (P1: Ashford, before midnight) followed Gary's "Master
Script v3" Claude doc word for word (`docs/script/v3_prologue_p1.md` is a copy;
the doc is the master); the parts after it still follow the older "Spoken
Script" until they're rebuilt to v3. The words and talk trees are in
`scripts/world/areas/ashford.gd` (above the films), the staging in
`scripts/world/areas/ashford_p1.gd`.

**The Night of the White Sky** (3 November, Gary: "add that to the story and
build it"; "Bram should face a faceless hunter"): New Game's memory, twenty
years before the attic, in place of the dream's five seconds of stars
(`scripts/story/white_sky.gd`, `WhiteSky`, played by `AshfordP1._attic` while
`AshfordP1.MEMORY` is true). Its own 3D set in a SubViewport of its own (the
Shardlands at night: snow drifts and the crater from `WhiteSky.height()`, the
village's sky shader with its tear opening, dark glass spires, white shards
round the crater's lip, driven snow from `DuelField3D.snow_particles`): the
caption "The Shardlands / Twenty years ago.", Morrowen's `morrowen_attic` over
the sky (moved from the attic; recorded afresh 12 November, 13.5 s with its
soft hall, `docs/handover/2026-11-12.md`), the sky tearing and Sigils falling (streaks,
flashes, cards of light settling in the snow), then the player walks as Bram,
from behind, his face never in a shot (hold to walk, gated, the bracketed
instruction by device), the hunter glimpsed off to the side and gone in a gust,
down into the crater, the child (a wool bundle with SealMark's painting glowing
on it; Gary's `baby_bundle.glb` to come) picked up on a tap, "Hush, now. I've
got you.", tucked into his coat, the hunter on the rim ("Not this one.").
Bram wears a drawn travelling coat over his model (`_dress_bram`, on his
Spine2 bone) until Gary's `bram_coat.glb` is used whole in its place; the
hunter is drawn (`WhiteSky.Hunter`: a ragged ash-coloured cloak, a hood with a
void for a face, smoke off it) until `shard_hunter.glb` comes. **Bram's duel**
is the real duel filmed: `DuelScreen` with `spec.film` (no stage, overlay or
arena overlay; no Circle rule, skills, comeback, events, Oaths or ground god)
and `DuelField3D.film_mode()` (snow for the mat, the torn sky, cold light,
driven snow) with `spectral_side` 1, the hunter's Totems drawn as pale Sigil
light over their own shapes (`DuelField3D.spectral`, a `material_overlay`).
Bram plays as the god's man he was for many years (4 November, Gary: "a very
powerful distinguished player", "high tier cards, nothing low tier"; the god
stays hidden, no patron or Gift in it): the film cuts in with the duel already
joined, on a set board (`spec.puzzle`, as the Trial of Light; `WhiteSkyDuel.board()`).
**Since 5 November his deck is his god's**, Kaethis, the Hand Before (Duel Lab,
"Kaethis"): the Scrivener and the Loomwarden standing from the first frame (no
stacks), Last Stand set, the Unspent Hour, Cut Thread, the Hourglass With No Sand
and the Knotted Cord in hand, and a deck of Already Written, Glyph Warden, the
Weft Serpent, Orlanthe, Doom Sigil, Foreordained, Cut Thread, Counter Rune,
Hushed Counter, the Scrivener, Knotted Cord, Glyph Warden, Foreordained, Null
Sigil (nothing under Crystal among his Totems, nothing under Glimmer at all), six
Essence a turn, every attribute at 10, and the story rule `free_call` (a Crystal
costs him no tribute, `DuelGame.tributes_needed`); the hunter's pack of Hounds and
Foxes already standing and Ascended (`HUNTER_BOARD`), the hunter striking first
with Doom Sigil. The Summon is `WhiteSkyDuel.SUMMON` (`orlanthe`, `SUMMON_AT` 3
cards down; the film, its test and the probe watch the log for
`WhiteSkyDuel.summon_name()`). `tests/white_sky_probe.gd` found seed 13: the
hunter Dooms the Scrivener at once; the Unspent Hour and the Loomwarden break the
Blazehound and the Infernal Warg; the Scrivener and the Unspent Hour fall on the
hunter's third turn; Bram calls the Weft Serpent and the Glyph Warden into the
gaps (so all five of his Totems are seen) and calls down Orlanthe on turn 8
(`FILM_SPEED` 3). The probe's `[pos]` argument now goes into the set board's deck.
Both sides are the computer;
Bram and the hunter stand at the ends of the field, Bram with the child in his
left arm, the play-card clip on each of his plays; the camera cuts between
`WhiteSky.SHOTS` (all on Bram's side of him or looking away from him). When
Orlanthe's blow lands the screen burns white; black; Morrowen: "Twenty years
later, the debt came due." (line 0004 on the voice sheet, recorded 4 November);
then the attic caption, and the player wakes with the mark under
his collar glowing and fading (`SealMark.blaze`). The filmed duel always has a
Skip button; once the memory has been seen (`Game.settings.seen_white_sky`)
all of it has. Its music is Gary's `white_sky` and `white_sky_duel`, its
sounds `assets/sfx/storm_wind` and `baby_cry` (all in since 4 November, below). The
gate at dawn and the clerk counting the crowns are the Reckoning film's shot
`rk_02b`. `tests/white_sky_test.tscn -- <dir> [every s] [skip]` plays it as a
player would and takes stills.

**4 November: Gary's White Sky files, and Bram as a god's champion.** Everything
the memory played a stand-in for is now his: the faceless hunter
(`characters/shard_hunter.glb`, a Tripo3D Mixamo rig with the 22 library clips,
baked and cut like Hale's by `tools/rig_villager.sh shard_hunter`, 2.29 m;
`WhiteSky.Hunter` plays its idle, fades it through
`GeometryInstance3D.transparency` and fans the cards by its hood), Bram in his
heavy coat (`characters/bram_coat.glb`, `rig_villager.sh bram_coat`, 1.84 m
with Bram's lift; `Figure3D.make("bram_coat")` plays the whole memory, so the
drawn coat is never put on him), the child (`ashford/baby_bundle.glb`:
Tripo's 1.95-million-triangle, 8192-pixel bundle slimmed to 30,000 and 2048 by
`tools/slim_glb.py` and laid along z face up; the mark is painted on the
blanket over its heart as it was on the drawn one), the storm and the crying
(`assets/sfx/storm_wind.ogg`, 41 s, and `baby_cry.ogg`, both looped without a
join by `tools/sfx_loop.py`, the recordings kept in `assets/audio/source/sfx/`)
and Morrowen's line 0004 (`vo/ashford/morrowen/6ec01c26.ogg`, mastered by
`vo_master.py --lines`). His one piece of music is cut in two (Music loops,
below): `white_sky` for the walk and `white_sky_duel` for the duel, which the
duel's spec names first and which stops dead with the white (`Music.stop(0.12)`
as the white lands; `Music.FROM_START` makes both begin from their start every
time the memory plays). Bram's deck in the duel is the champion's set board
of the same night (the paragraph above: Cragmaul and the Ironclad Behemoth
standing from the first frame, every card Crystal tier or above, no tribute
for his calls; built in Gary's other chat and merged here). Bram's own model
keeps its painted-open eyes (Gary, 4 November: "the one we have at the moment
seems to be alright with the painted eyes"), so no new Bram is waited for.

**4 November, later: Gary's play-through notes on the memory.** Six of his
notes were about it, and it plays differently now. *He walks about freely
from the first moment*, while Morrowen speaks over him (Gary: "have him able
to walk around as Morrowen is talking"): the pad (a drag is a joystick, a
tap on the snow walks there, `WhiteSky._tap_snow` marching the tap's ray
down onto the snow), the keys or a stick, the way the camera looks being up
(`_roam_step`), kept out of the glass spires and within `ROAM_R` of the
crater, the camera easing round behind him as he turns (`_cam_mode` "roam")
and his feet matched to the ground (`Figure3D.pace`: until then the clip
ran at its own 1.62 m/s over a 1.25 m/s walk, and "Bram walks very weird").
Her line ends on its own or a tap; then the sky tears over him as he walks
on (5 November: he used to be stopped for it, and "Why does Bram pause after
Morrowen finishes talking?"; the camera lifts its eyes to the tear and comes
back), and *an arrow comes up in the bottom left corner* pointing the way
to the light ("The light · 27 m"; `WorldHUD.Compass`, one big gold arrow
since 5 November that turns to its `target` as the camera turns, made for
the world to use as the map later, as Gary asked), gone at the crater's lip
(`RIM_AT`). The hunter is glimpsed ahead and to his left on the way
(`GLIMPSE_AT`). *The Shardlands look like a storm*: the spires come in close
about his way now, from shards no taller than a man to spires of 22 m, in a
glass shader of their own (`GLASS`: near black, the sky's cold light along
their edges, a faint light moving inside, frost caught on their upper faces),
with small shards about their feet; sheets of snow blown low along the
ground in the wind (`_build_storm`: streaks aligned with their flight) and
big soft flakes close to the camera over the snowfall; the snow's own shape
in the light (the ground shader works a normal out of its drifts and the
wind's ripples) and the fog thinned (0.034 to 0.026) so the spires are seen
at all. *The Sigils on the ground are cards*, not confetti: a little bigger
than a hand, each stands tilted in the snow where it lands with a pool of
its light under it (`_card_lands`), the oldest going when there are more
than `[18, 30, 44]` by quality. *The child is seen from the rim*: on the lip
the camera holds over his shoulder for two seconds on the bowl, the bundle
at the bottom in a beacon of light with sparks rising off it
(`_child_beacon`), then comes down the slope with him keeping the child in
the middle of the picture (his walk and the camera's drift on the same
frame clock). *He picks the child up*: on the tap he goes down on one knee
over it (`Figure3D.kneel`: the right knee to the ground, the shin along it,
the left foot planted ahead, the back bent over it; a clip built from the
idle as the seated ones are), his hands go under it (`reach`), and it rises
with his hands into his arms as he stands (`rise`, the bundle carried in his
own frame from then on), the beacon gone and the crying fading. The test
drives him with the up key now (`white_sky_test`, `ashford_test`);
`tests/kneel_peek.gd -- <dir> [model]` shows the kneel and the lift on a
plain stage.

Before the memory (and with `AshfordP1.MEMORY` false) New Game opened on black and the caption "Ashford / The last night of the Age."
in the inn's attic, then the dream the player is about to tell Bram about
(`CineOverlay.dream_sky()`, `AshfordP1.DREAM_SECS`, 0 turns it off): the night
sky as it's seen from the bed through the attic window, full of stars with a
thin moon, held about two seconds, then an even fade to white over about 2.5 s
and a beat of pure white (the Sigilfall, before it happens; since 22 October:
the front of white that rose from the bottom read as black going white on a
phone), cut to black on the drum. Since 28 October Morrowen speaks over it
(Gary: "the speech at the beginning of the game happen while we see the sky
and it turning white"; it had been spoken once he was out of bed): the sky
comes up (`CineOverlay.dream_begin`), her recording plays with her words as
a subtitle over the stars (`AshfordP1._dream`, the line `ATTIC`), the white
starts coming over the sky `DREAM_WHITE` seconds before she finishes so it's
full white as her last words end (`CineOverlay.dream_whiten`), a beat of
white (`DREAM_HOLD`), then black; a tap skips her and the white comes at
once, and without her recording the line waits for a tap with the sky held
under it. The player
wakes in the bed (since 22 October an oak frame with
turned posts, a slatted headboard and a footboard, a straw mattress in striped
ticking that sags where a body lies, a plump pillow with a head's dent in it
and a rumpled wool blanket with its hem turned back, `InnRooms._bed()`; the
sleeper lies and sits up in the mattress's dip, `lie_top`, and sits on its edge
at the edge's height, `edge_top`; Gary's own model takes its place from
`assets/models/ashford/bed.glb` or `attic_bed.glb` when it exists), lying on top of the
mattress with his head up on the pillow (`Figure3D.lie_on()`: the body tipped
up a little at the head end, `LIE_HEAD_UP`, the feet lolling, `LIE_FOOT_DROP`),
puts a hand down on the mattress and pushes himself up on it, slowly, the
blanket sliding back, swings his legs over the side and turns to sit on the
edge, sits a moment and stands (`sit_long()`, `sit()` with `shift_seat()`,
`stand()`, and `reach()` for the hand: poses built on the model's own idle,
blended one into the next; `tests/bed_check.tscn` takes stills of it from the
side and the foot of the bed), goes to the cracked mirror and chooses their
look (`scripts/ui/mirror_picker.gd`: since 22 October a tap on a face puts
that look in the glass, the real model in front of the mirror with the camera
looking back at it from the glass, and "That's me." keeps it; left and right
show each look with the keys or a pad and Enter / E / Space / A keeps the one
in the glass; four looks since 20 October, A Gary's first
young man, B his second, C the young woman in green, D the bearded man;
`assets/models/characters/player_<letter>.glb`, `tools/rig_player.sh`, and
the look chosen is the `look` flag, which `Figure3D.model_file("player")`
and `DollArt.portrait("player")` read, so the player and their dialogue
face are that look from then on; a look whose model isn't there yet would
show as coming soon). In the taproom Bram is
stacking paper lanterns into a crate from the pile on the table beside it
(while he talks he wipes the counter, his right hand in front of his right
shoulder on its near edge, `AshfordP1.WIPE_AT` in his own frame; until 28
October it worked half a metre ahead and well to his left, out of the right
arm's reach, so the arm ran across his chest, twisted, and the hand went
through the counter: "his arm twists in a weird way ... and his hand passed
through the bar"), his hand turned flat on the oak (`Figure3D.palm(side,
dir)`: a `HandTurn` modifier after the arms' IK turns the hand so its palm
faces `dir`, the fingers on along the forearm; the IK alone leaves the hand
turned as the clip has it, and his talking clip held it palm up)
(seen from the player's side of the room, so every lantern is seen taken
from the pile: 23 October), the shelves behind the bar bare; he hands
the crate over, the player carries it out of the inn and across to the green
with Bram following (indoors he walks round the table and the stools, as the
player must; the stairs are solid, and anyone carrying the crate back towards
them is stopped, turned back a step and told "Wrong way, Sprout. The green's
out the door, not up the stairs.": `stairs_zone` in `InnRooms.eve()`,
`AshfordP1.walk_room()`), and hangs the last lantern on the Great Lantern's top
hook with its hoist. (The inn's rooms had drifting dust motes until 20 October;
on a phone they read as little lights floating about, so they're gone.)

New Game's Ashford is built before it's needed: the moment the title screen is
up, `Main._prepare_new_game()` builds it underneath, a piece a frame
(`World.prepare()`, `AshfordVillage.build_spread()`), builds the attic and the
taproom and shows the attic's first shot to the camera so their shaders
compile there (`Ashford.warm()`), then hides it and stops it. New Game plays
the movie over it and `World.release()` starts the story the moment the movie
ends or is skipped; Continue or the Duel Lab throw it away and put the game
state back. `tests/start_time_probe.tscn` times the whole thing, title to
attic. The movie's own loading (its pack, on the web) is as it was. Bram teaches
walking, stopping, using and talking in his own words while the Objective line
names the button for the device in hand (`scripts/ui/world_coach.gd`: phone,
tablet, computer or controller, and it changes if a pad or a keyboard is picked
up; an instruction in brackets inside a spoken line, Bram's "(Tap the three
lines at the top right of the screen to open the menu.)" from `{menu}`, is
drawn in the Objective's gold italics so it reads as the game's note, not the
speaker's words: `DialogueBox.mark_instructions`), and every step is gated: the pause square only appears when he mentions
stopping, a thing to use lights up and only it answers (`AshfordP1.use`), and
until the player has talked to Tam nobody but Tam and Bram answers. The attic and
the taproom are built below the village (`attic()` and `eve()` in
`scripts/world/inn_rooms.gd`), with the real village seen through the attic window
and the taproom door. The opening's progress is saved in the flag `p1_stage`, so
a game closed during it picks up at the start of the part it was in; older saves
past the arrival skip it. (The flight over Ashford that New Game used to open
with is gone: v3 cuts from the movie's title to black and the attic, and the
village is seen as the player steps out of the inn.)

On the green: Tam's barrel and the letter from Ironvault he can't read (read on
screen, `scripts/ui/letter_view.gd`; whether the player tells him it says tonight
is kept as `tam_told`), Nell on her bench by the well (the player sits with her),
Tilly running up with her Lantern Moth (it circles the player and settles on the
back of their hand), Ned the fiddler, Hob, dancers and children with paper
lanterns, and Corin, whose mam (extra `corin_mam`) watches from the bakery door.
Corin calls out when the player comes near; Bram gets up off his stool with the
card box and hands over the first deck when Corin says there isn't one. (Bram on
his stool, Nell on her bench and the player beside her sit with
`Figure3D.sit()`, through `AshfordP1.sit_down`.) Every staged camera
on the green is checked for anything solid or anyone standing in the way
(`AshfordP1.clear_cam`). The
Lantern Duel has Corin's own rule, Showboat: his Cinderpup attacks the moment it
can, whatever's in its way (`story_rules` in `DuelGame`, `_rule_showboat`; named
as the duel starts from `spec.rule`), and his barks are tied to its moments
(`spec.bark_on`). It can't be lost: coached by Bram it's gated step by step; if
the player says they've watched enough duels, Corin still plays his script and
Bram keeps quiet (`tutorial = {"quiet": true}`). Then, uncoached, Corin offers a
rematch that can be lost (shuffled, a roll for who goes first, no floor, and the
result stands: `spec.once`; flag `lantern_rematch` = "won" or "lost"), and the
loser carries the drum. Tilly runs over with her moth, which passes into the
player's hands on her words "You keep it", and midnight begins. A dialogue line
can play a scene while it's up: `{"say": ..., "during": "<scene>", "at":
"<words>"}` starts the scene as the line types out as far as those words.

Bram, Corin, Tam, Tilly, Old Nell, Hob and the player are their 3D models
everywhere (`scripts/world/figure_3d.gd`; Tam and Tilly since 16 October,
Nell since 18 October (her new look, the Cast tab's Nell Hayes, since 25
October), Hob since 19 October, and Bram Gary's own AssetFurnace
model, in place of the 11 October stand-in, since 20 October); the crowd's farmer,
merchant and trader are Gary's 22 October models (`farmer.glb`, `merchant.glb`,
`trader.glb`: the Lantern Night crowd and the P1 dancers with those looks are
3D figures); the elder and the two children are his 23 October models
(`elder.glb`, `child_b.glb`, `child_c.glb`: Old Nell's and Old Maren's look,
the children of the green, the Lantern Night and Solhaven's gate; the third
child look, `child`, the blonde cut-out that was Pip's and the third child's on
the green, plays the boy's model too, `Figure3D.MODELS`, until Pip's own comes);
the other villagers (Ned, the refugee, the courtier) stay cut-outs until their
models exist, and a model dropped into `assets/models/characters/<id>.glb` is picked
up by itself. A cut-out always
shows the camera its painted front, turned left or right (its back picture
read as a blank white card in a film), and kneels by crouching onto its feet
rather than sinking into the ground. The models share
one skeleton's bone names, so a clip one lacks is borrowed from another and
fitted to their height (Tilly is a child, Nell small and stooped);
`reach()` puts hands on things: Tam and the player carry the barrel by its
ends, Tilly holds her moth's card out in both hands, Corin leads her up the
lane by the hand and holds it on the riverbank, Tam levels his pitchfork.
`sit(height)` sits someone on a bench that high where they stand (Nell on
hers, the player beside her): hips on the seat, thighs along it, feet on
the ground (Tilly's swing); whatever they do sitting (talking, a wave, a
held pose) stays sitting until `stand()` or they walk off.

(Since 26 November the player's model is Gary's Tripo3D Smart Mesh file of 25
November, with a rig of Tripo's own that fits him: "Player A's Smart Mesh
body" above says how it's built and what changed. What follows is how he and
Bram were built until then; it still holds for Bram.)

The player (look A) is Gary's young man: since 26 October his new look from
the Cast tab (about 20, lean, freckles, a scar through his left eyebrow,
wavy dark brown hair, cream shirt and moss-green waistcoat), a Tripo3D model
(`New_Player_A_Master_22_Animations.glb`) whose own rig couldn't be used (its
skeleton stood turned 90 degrees to the mesh, so every clip mangled him):
`tools/reskin.py` put the new mesh onto the game's skeleton instead, fitted
from his 17 October model's, with fresh bone-distance weights, and
`rig_character.py` then gave him every clip of the model he replaced (the
AssetFurnace 21, the game's and Bram's lift) and a `get_out_of_bed` clip
fitted from Hob's new model (played in the attic since 27 October). Bram was
remade the same way the same day (Gary's `Bram_new_model.glb`, a Tripo3D
model with no skin weights at all), with his 20 October model's clips. The
bone-distance weights deformed them both (Gary, 27 October: the main
character "looks deformed", his face in the mirror and the text box; Bram's
"arm is passing through his body"), so both now carry weights copied from
the models they replaced (`tools/reweight.py CUR.glb REF.glb OUT.glb
--refit-joints`: each vertex takes the weights of the nearest flesh of the
old model's same bone, and the joints are fitted again from them; the old
models are in git, `9ee55f7~1`), Bram's apron is freed from his arms
(`tools/free_arms.py MODEL.glb "0.263,0.15,0.092:0.16"`, the leather's
colour, as `rig_character.py --free-of-arms` does: it had flapped after his
hands), and his eyes, which the model has painted shut, are painted open
(`tools/paint_eyes.py`, drawn front-on and projected into the texture; a
remade Bram with his eyes open is the real fix). Their portraits are
re-rendered. **Player A's head** (28 October, Gary: "Player A's face still
looks deformed, it's not like the model I gave you"): his clips are the ones
made for the AssetFurnace faces, which are sculpted looking down about 12
degrees at rest, so the clips lift the head (`--head-up 10` in
`rig_player.sh`, and the walk tips it back itself); his Tripo3D face is level
at rest, so in every clip his chin was up, his neck stretched long under it
and his face seen from below, in the mirror and the text box most of all.
`tools/head_level.py MODEL DEG` turns every clip's neck and head by DEG
(two fifths and three fifths, as `--head-up`); Player A has -11 (all but
`get_out_of_bed`, which leaves the head at rest). `tests/head_peek.gd -- <dir>
<ids> [clips]` takes the head from the side and the front, at rest and in
clips, for comparing models (`player_a,player_b`). His portrait is
re-rendered. From 17 to 25 October look A was
his AssetFurnace master with 21 motion-captured clips. `tools/rig_character.py` turns a rigged
AssetFurnace model into a game character: the shared skeleton's bone names
(AssetFurnace numbers them), every bone's rest square to the world, a set
height (the player stands 1.76 m), walking clips cut to one step cycle that
stays on the spot (their natural pace goes in `Figure3D.OWN_GAIT`), the
game's other clips fitted to his body from `characters/clips/shared.glb`
(the first player model's clips, which everyone else still borrows) and
Bram's lift, and the textures beside the model. AssetFurnace's normal map
splits the face into a light and a dark half, so it's left out. To rebuild
him from Gary's master file:

```sh
tools/rig_player_a.sh <PlayerA.glb>        # since 26 November: Gary's Tripo3D Smart Mesh file, rigged by Tripo; it keeps the clips of the Player A in the game
# (until then, for a model whose rig is no good: the mesh onto the game's skeleton, then the clips)
python3 tools/reskin.py <tripo_model.glb> assets/models/characters/player_a.glb /tmp/pa.glb --height 1.76
python3 tools/rig_character.py /tmp/pa.glb assets/models/characters/player_a.glb --name "Player A" --height 1.76 \
    --borrow "assets/models/characters/player_a.glb:<every clip of the old model>" --borrow <hob_new.glb>:get_out_of_bed
godot --headless --import
xvfb-run -a -s "-screen 0 1024x1024x24" godot --rendering-driver opengl3 --resolution 1024x1024 res://tools/render_portraits.tscn -- player
godot --headless --script res://tests/clips_check.gd          # everyone can play every clip the story uses, and sit
python3 tools/arm_weights.py assets/models/characters/player_d.glb [--fix]   # cloth skinned to a hand or finger (it rises with the hand); --fix walks it back onto the body
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 960x540 \
    res://tests/carry_check.tscn -- /tmp/carry [a,b,c,d]        # every look carrying the lantern crate, side and front
xvfb-run -a -s "-screen 0 800x800x24" godot --rendering-driver opengl3 --resolution 640x640 \
    --script res://tests/model_sheet.gd -- /tmp/sheet player_a  # the model by the cast, in every clip, the cast on a bench
```

His own clips besides the game's: sneak, strafe_left, jump, sit,
fight_stance, punch, punch_combo, kick, roundhouse, flying_kick,
sword_swing, kata, hit_react, death, dance, wave and roll (the roll, the
flying kick, the punch combo, the strafe and the death travel as made, so
whoever plays one moves the figure to where it ends). The `sit` clips
(everyone's) sit down on the ground; a bench is `Figure3D.sit()`.

Looks B, C and D are Gary's 20 October masters (`Player_B_New_21_Animations.glb`,
`Player_C_Master_21_Animations.glb`, `Player_D_Master_21_Animations.glb`, the
same 21 clips as look A's, retargeted from a library), built by
`tools/rig_player.sh b|c|d <master.glb>` the way look A is: B stands 1.76 m
(52 joints), C 1.68 m (40 joints, three fingers a hand), D 1.82 m (52 joints).
`Figure3D.OWN_GAIT` has their paces.

Corin, Tam and Tilly are Gary's 18 October AssetFurnace models (Old Nell was
too, until her 25 October one, below),
Hob his 26 October one (`Hob_new_model.glb`, his new look: South Asian,
broad and bald, a red neckerchief; a 34-joint rig with 22 library clips,
`rig_villager.sh hob`), Ned the fiddler his 26 October one too (sent as
`Hob_3d_model.glb`: a 52-joint rig with one clip, his idle; the rest fitted
from the player and the shared clips, `rig_villager.sh ned`; `ned.glb`, where
the cut-out "fiddler" stood), Bram his 26 October Tripo3D one (above) and the crowd's farmer,
merchant and trader his 22 October ones (21 clips each, the farmer and the
trader 52-joint rigs with Player B's clips retargeted, the merchant a 34-joint
rig on Tam's library; farmer 1.78 m, merchant 1.72 m, trader 1.80 m; their
paces in `OWN_GAIT`), and the elder and the children are his 23 October ones
(New Characters 04, 05 and 06, 52-joint rigs with the player's 21 clips; the
masters come 0.9 m tall whatever the figure, so `rig_villager.sh` sets them:
the elder 1.62 m, the boy 1.34 m, the girl 1.30 m, a child of ten or so where
Tilly, at 1.25 m, is seven), built the same way by
`tools/rig_villager.sh <who> <master.glb>` (then the import, their portrait
and the checks above, with their id): Corin stands 1.72 m, Tam 1.88 m, Tilly
1.25 m, Nell 1.50 m, Bram 1.84 m (his own idle, walk, run, strafe, jump, roll,
sit, wave, dance and fighting clips; his lift, which everyone borrows, and his
cheer came over from the stand-in, `git show 3c521d9:assets/models/characters/bram.glb`)
and Hob 1.80 m (his own idle, walk, run, jump, sit, wave,
cheer and death). Corin's own walk, run, sit and wave came on 20 October as
single-clip AssetFurnace files (one clip each, the same rig, no idle among
them): `rig_villager.sh corin <folder>` takes the walk file as his body and
his idle, jump, cheer, dance, punch, death and fighting clips from the 18
October model (`git show 0afe166:assets/models/characters/corin.glb`). Each
keeps its own clips besides the game's: Corin cheer, dance, death,
fight_stance, flying_kick, hit_react, jump, kata, kick, punch and punch_combo;
Tam and Tilly jump,
sit, wave, cheer, dance, kick, punch and death. Their rigs are smaller than
the player's: Tam's hands are a thumb and the fingers as one, Tilly's a thumb
and two groups. **Old Nell** is Gary's 25 October model (`Nell_model.glb`,
her new look from the Cast tab: Nell Hayes, the faded blue headscarf, the
cream knitted shawl, the plum dress, the carved stick in her right hand; it
replaced his 18 October one, `git show 9cd9cdc:assets/models/characters/nell.glb`):
a 21-joint rig with no fingers, 0.9 m tall as made and set to 1.50 m, with 22
clips retargeted from a library (the player's 21 and a `get_out_of_bed`).
Her walking stick is part of her mesh, in her right hand; the library's
clips hang that hand loose at her side, which would point the stick back
through her skirt, so that arm stays as it is in her rest pose (hand on the
stick) in her idle, walk, run, talk, cheer, dance, look_up and duel clips
(`--hold-arm Right:rest:...`); her wave lifts the stick (it reads as her
waving it) and her fall takes it down with her. The stick itself is bound to
her right hand alone (`tools/stick_weights.py`, 23 October: AssetFurnace
ties a stick's top to the fingers and its foot to the toes, and it bent as
she danced), so she pats the bench with her left hand. Tilly's leather satchel hangs by her left hand, so
AssetFurnace bound part of it (and of its strap over her right shoulder) to
her arms, and it stretched after her hand when she held her card out:
`--free-of-arms R,G,B:TOL` gives the big patches of the leather's colour the
body's weights instead (a few shaded spots of skin of about that colour on a
forearm stay with the arm), and leaves out the few triangles that fused her
hand to the bag where it rests on it (a triangle that's all arm at one corner
and no arm at another). AssetFurnace's walk and run tip the head back, so
it's levelled for the four of them. Tam's master file was 47 MB because it
carried every source file's mesh and textures, unused; his game model, like
the others, has only what it uses (about 2.5 MB, with a 2048 colour atlas).

**Corin's mam, Huntmaster Krell and the refugee woman** are Gary's 27 October
models (`Cornis_mam.glb`, `Huntmaster_Krel.glb` and
`Travel_Worn_Woman_Master_21_Animations.glb`: 52-joint rigs with the 21 clips,
the first two with a `get_out_of_bed` too), built by `tools/rig_villager.sh
corin_mam|krell|refugee <master.glb>` like the elder's: Corin's mam 1.66 m (an
older woman, silver hair, the blue dress and green bodice; at the bakery door
on the green and on the riverbank), Krell 1.80 m (Ironvault's huntmaster, black
leather and its key; the Reckoning and the Solhaven film) and the refugee 1.64
m (the travel-worn woman: Solhaven's gate and square; Corin's mam stood in her
look until her own came). Their paces are in `Figure3D.OWN_GAIT`;
`tests/clips_check.gd` checks them; `tests/new_cast_shot.tscn` takes Corin's
mam at her door (`-- <dir> krell`: Krell on the green at dusk, from the
Reckoning's camera), `tests/new_cast_solhaven.tscn -- <dir>` the refugee and
Krell at Solhaven's gate. Their dialogue portraits stay the painted ones from Gary's
sheets (Corin's mam doesn't speak; hers from his sheet shows the red-haired
look the Cast tab first had).

Everything after the Lantern Duel is a film in the game's own 3D, line for line
from Master Script v3 (a copy is in `docs/script/v3_prologue_films.md`): midnight,
the Sigilfall, the run, the cart, the white light, the Pale Herald at dawn (its
lantern shows the Champions it doesn't read out), the taproom, Ashford burning
(Krell's terms, Tam's lie), the cellar and the tunnel (`ashford.gd`, parts saved
in the `pro_part` flag so a closed game picks up where it was), then the
Thornwood (`scripts/world/areas/thornwood.gd` on `scripts/world/thornwood_set.gd`):
the riverbank, the campfire (Bram's four decks on a log, tap a box to see it and
again to choose, `scripts/world/deck_boxes.gd`, then his walk round the deck
screen, `PackTour.CAMP_DECK`, which since 23 October also explains the two bars under a card, Resonance towards a second copy and Attunement towards its Ascension, and what a spare copy is for), Bram's duel by the fire straight after it (23 October, Gary: "he should do a duel with you and teach you more"; the practice round, moved from the second morning and no longer offered: he puts the other three boxes away and keeps out the deck that shows the player's its weakness by the element chart, `Prologue.BRAM_PICKS`, says why, and plays it at `Prologue.BRAM_STRENGTH`; it can be lost and the night goes on either way; closed mid-duel the game comes straight back into it, `practice_on`; the second gated lesson duel, `spec.lessons`, teaching once each the tiers, Rites, Shift and the Fate bands as well as conditions, Wards, Guardians, Gifts, Summons and Ascension; `tests/fire_sim.tscn` plays a learner against him for balance), the second morning (one caption and one line until the walk out of the Thornwood is staged: its words are in `docs/script/v3_prologue_films.md` for Gary to read first), Dask's
road duel and dawn over Solhaven. A staged walk (`Cine.path`, `Cine.walk`) goes round whatever solid and small stands in its straight line (23 October: the player and Bram walked straight through Nell's bench on the way to the Lantern, and Tilly ran through it after the duel): the set's static bodies (every `solid_box` and `solid_round`: the bench, the well, a stool, a barrel, the Lantern's foot, a cart; not houses, walls or fences, and never people) are read as circles on the ground (`Cine.blockers`, cached a second at a time), and a leg that crosses one is replaced by the shortest way through the points round each thing in the way over legs that cross nothing (`Cine.route`; the bench against the well is passed by the bench's far end, not squeezed between). A walk that starts or ends on a thing (sitting down on the bench, standing up from it) ignores it. Since 28 October (Gary: "Bram outside walks through the bench again") a long thing (a bench, a cart) is a row of circles along it rather than one round its whole length, so a walk from a stride off its end is no longer taken as starting on it (that one circle reached a metre past the bench's ends); and what stands along the inn's front, part of Gary's one-mesh inn (the bench under the bay window, the crates and barrels by the door), is solid on its own (`AshfordVillage.INN_FRONT_PROPS`, in the model's own x/z): the inn's own box takes in its whole front and is too big a thing to walk round, so Bram following the player out of the door cut through the bench. Bram following the player on foot slides round them too (`AshfordP1._round_props`). `godot --headless res://tests/route_test.tscn` checks walks across the green (since 28 October also with someone standing in the gap the way round the bench takes, the real `_green` scene with the morning's crowd from five ways onto the green, and Bram following the player along the inn's front both ways). `tests/p1_v7_test` checks every frame that nobody standing walks through anything solid and small (by its real shape; sitting down on it and standing up off it don't count). Since the afternoon of 23 October a walk named for its walker (every `Cine.path`) goes round the people standing about as well (`Cine.people`: the player, the villagers and the extras, a body's width each; a walk still ends on its mark whoever stands beside it; the way to each point is found as that leg starts), Bram leaves for the Lantern a beat after the player and swings wide on his own side (Gary: "Bram walks straight through the player"), and Bram following the player on foot steps back when walked into (`AshfordP1.FOLLOW_SPACE`). **Every line waits for a tap** (Gary, 23 October: "all text you need to have to click"): a subtitle and a narration line stay up until E, Space, Enter, a pad's A or a tap (`CineOverlay.auto` is false; the "TAP ▸" hint after a moment, in words since 25 October: a lone arrow wasn't understood); only a line with a voice recording playing (`Cine.say(..., hold, timed)`: the Herald's, Solmaris's, Morne's, `films.gd _voice`) and a story film's subtitles and cards over its picture keep their timing, and a tap skips those. **A title card** ("Ashford / The last night of the Age.", "Dawn") is the exception since 25 October (Gary: it "stays on till you click but nobody would know they are supposed to click"): it holds its seconds once it's faded in, then goes on by itself, and a tap goes on sooner (`CineOverlay.caption`). Every test that plays through lines taps them (`ov._waiting` then `ov._next.emit()`, as the film tests do). **Getting out of bed** (`AshfordP1._attic`; since 25 October about seven seconds from the fade-up to standing, where it was twelve: Gary, "a little bit faster"): the sleeper's right hand takes the blanket's hem and throws it back across him to the wall, the cloth following the hand (`BlanketThrow`: the blanket keeps its grid of points, the near edge moving first and the far edge last, the corner on the hand), then pushes up on the mattress; he slides to the bed's edge with his legs still out along the mattress and swings them down only once he's over the edge (`Figure3D.shift_seat` then `sit`), so nothing goes through the bed; `tests/bed_check.tscn` takes its stills. Since 27 October (Gary: "weird getting out of bed") he gets up with the real clip instead, Hob's `get_out_of_bed` (lying, sits up, legs over the side, sits, stands), mirrored so it's the open side of the bed, its root motion given to the body that carries him so he ends where it ends (`Figure3D.play_rooted`, `AshfordP1._rise_from_bed`: lifted onto this taller bed while he lies, slid to its edge as his legs come round); the pose-built rise is kept for a model without the clip (`_rise_by_poses`). Player A's copy of the clip had its root motion 7.6 times too big (he lay three metres under the attic): `tools/fix_clip_root.py` takes it from the clip's own source. **Bram's card box** is held in both hands in front of his chest and passed into the player's (`Ashford._hold_box`, `_box_out`, `_card_box`). Since 27 October it's Gary's `assets/models/ashford/card_box.glb` (a worn oak box with brass corners and clasp and the sigil on its lid, made with its lid on a hinge, `Hinged_Oak_Lid`, opening -105 degrees about its X): sized by its width, the lid named "Lid" so `open_box_lid` swings it, and the Spark deck laid inside; `tests/box_peek.gd` takes it shut and open. Since 27 October (Gary: it "still looks not very good when he hands it to you") the built one is a small oak case with brass at its rim and corners, a clasp, the sigil on its lid and the Spark deck inside (`tests/box_peek.gd` takes stills); it comes up out of his apron pocket into his hands, crosses to the player's on a little rise turning as it goes (it slid across and spun round at the end), and its lid opens (`open_box_lid`) before the deck fans out. Since 25 October the hand-over is its own beat (Gary): Bram says "You do now.", his hand comes off the player's shoulder and the box comes out held in both hands (scene `box_out`), he says Gary's line ("I've always told you, when you were ready, I'd let you start using cards..."), the player reaches out and takes it and the Spark deck fans out (scene `first_deck`), and only then "You've seen enough duels to know how it works..." and his offer to coach. A box given to someone already holding one replaces it (`_clear_boxes`; until then the first stayed floating at his chest while he handed over another: "it duplicates"). Since 28 October (Gary: "Bram's card box is just floating, it's not in his hands, and the player's hand is deformed when he reached to take it") it's held where each one's arms reach: `Figure3D.hold_point()`, a little under the shoulders and about half an arm ahead, from the model's own shoulder height and arm length (`_box_hold`; the fixed `BOX_HOLD` at a grown-up's waist was a hand's length beyond Bram's short arms, and held out 0.2 m further it floated a quarter of a metre clear of his hands), held out a little (`BOX_OUT`); Bram stops beside the player, facing Corin as they do (`BRAM_BESIDE`, 0.8 m; he had stood 1.5 m off and turned to them, his arm stretched out at nothing), his near hand on their near shoulder (`_shoulder_point`'s `from`), and they turn to each other for the box; the player steps in to `BOX_GIVE_GAP` (0.64 m) and takes it (`_step_to_take`), within reach. The box is a little bigger (`CARD_BOX_SIZE` 0.16 m wide) so it reads in the hands. `tests/hands_shot.tscn -- <dir> wipe|box [look]` stages Bram wiping the counter and the box hand-over for real, takes stills from the scene's camera and a close one, and checks each reaching hand is at what it holds. **The Sigilfall's falls** ease in over a longer blend (`act("fall", 1.0, 0.4)`, Tam's `death` 0.35), and a camera shake comes in over a few frames rather than in the frame it's asked for (`World.shake`), so a strike's burst, flash and fall no longer land in one frame. **Tilly's gift** crosses on an eased arc with the player's hands coming up to meet it, and the deck reveal has a soft breathing glow behind it instead of turning rays. **Corin's back** had a patch of triangles mapped onto the shirt and the skin of the atlas, seen as a hole from behind: `tools/mend_winding.py` turns a model's inside-out triangles round (every character had some; `rig_character.py` runs it on each new rig) and `tools/mend_corin_back.py` maps that patch onto the vest; a faint mark remains until his model is remade. **A film's look** (23 October, Gary: the cutscenes "don't look very good yet"; the first of the look pass, and the parts that run on every renderer): every shot a film takes (`Cine.shot`, `move`, `drift`) sets a soft warm key light beside the camera on whoever it looks at (`Cine.light_shot`, `FILL_NIGHT` 0.55 in Ashford's nights, `FILL_DAY` 0.25 elsewhere), so faces read in the dark instead of flattening into the moonlight; a close shot (fov 40 or tighter) gets depth of field focused on its subject, on a phone too (the walkable world leaves it off there for its frame rate); the movie bars bring a vignette with them (`CineOverlay.VIGNETTE`); both go when the film ends (`Cine.end_light`). The sky's tear at the Sigilfall opens into a rift as it tears (`tear_open` widens the crack and spills its colours below it, `sky.gdshader`), and the rift lights the village from above as it opens (`tear_light`). The stand-in cut-outs (`PaperDoll`, the children, Ned, the elder, the refugee until their models come) are lit by the scene like the figures beside them (`shaded`) and have lost their white sticker border. What's still to do for these two films is the look pass proper (baked lighting, normal and roughness maps, animation blending) and, above all, Gary's models for the children, Ned, the elder and the refugee woman, who are cartoon stand-ins in a painted scene (the refugee woman's came on 27 October, with Krell's and Corin's mam's). Films are staged with `scripts/world/cine.gd` (shots, walks, spawns, reveals,
and `Cine.ask` for a film's questions that can all be asked, as a
conversation's `{"ask": ...}` step can) and `scripts/world/cine_overlay.gd` (letterbox,
subtitles, choices, the name prompt). The Herald's voice plays from
`assets/audio/vo/herald_NN.ogg` (01, 02, 03, 09, 10, 12, 13, Gary's recordings
since 20 October, and 21 and 22, "The Age is turned..." and "The Covenant
updates...", since 27 October, mastered by `tools/vo_master.py --lines` from
his WAVs named by their sheet numbers, 0152 and 0155, the WAVs kept as FLAC in
`assets/audio/source/vo/`; .wav or .mp3 work too; a story film's voice waits
for the one before it to finish, `StoryFilm._say`, so herald_21, a second
longer than its shot, isn't cut off by herald_03) and the Champions' faces from
`assets/art/champions/<id>.png` or `.jpg` (aldric, vorn, eiran, rook, silk,
maelis, crane; all seven are Gary's paintings: Vorn, Eiran and Rook since
20 October, Silk, Maelis and Crane since that night, Aldric since 22 October)
once they exist; until then the lines are subtitles and each face is its
Seat's sign.

**Voices** (Gary, 23 October: "what if we used actual voices instead of just
text? Then people wouldn't have to click through unless they wanted to
skip"): every line the game speaks can have a recording, found by the line's
id (`VoiceLines`, `scripts/story/voice_lines.gd`: the first eight hex digits
of the sha1 of the words as written in the script, before `{name}` is filled
in) at `assets/audio/vo/<area>/<speaker>/<id>.ogg` (ashford, thornwood or
solhaven; a film's stand-in such as `film_wren` uses the person's folder,
`VoiceLines.PERSON`). A film's subtitle (`Cine.say`), a conversation step
(`World.run_steps`, `DialogueBox.say`), a side story's line
(`SolhavenSide._say`) and a story film's line (`StoryFilm._say`) all look one
up: with a recording the line plays it, holds for its length and a breath
(`VoiceLines.TAIL`) and moves on by itself, a tap skipping it; without one it
waits for a tap as before. The Herald's, Solmaris's and Morne's named
recordings (`"vo": "herald_01"`, `films.gd _voice`) stay as they are.
`tools/vo_sheet.py` writes every line in play order, numbered, with its
speaker and id, to `docs/script/vo_lines.md` (the sheet to read from) and
`.csv` (the tools' key): 483 lines, 29 of them recorded already; `python3
tools/vo_master.py --lines <folder>` takes recordings named by sheet number
or id, levels each and puts it in place; then `godot --headless --import`.
On the web, Ashford's and Thornwood's voices come as a `voices` pack fetched
quietly as the world starts (`Packs.want`, `VoiceLines.warm`; the main pack
is near GitHub's 100 MB) and Solhaven's ride in Solhaven's pack
(`tools/web_packs.py`, which now adds a preset for a pack that has none).
`godot --headless res://tests/voice_lines_test.tscn` checks the ids and the
holds. Nothing is recorded yet: who is voiced (everyone, or the cutscenes
first) is Gary's call.

Chapter 1, The Sun's Court, is Solhaven, line for line from Master Script v3 (a
copy is in `docs/script/v3_chapter1.md`). `scripts/world/areas/solhaven.gd` is
the Sun Square as a hub (who is there as the story goes on, and what they say:
Bram's wagon menu, Tamsin and her once-a-day crier, Pip, Old Maren, the notice
board, Wren, Liora, Aldric, Hale or the gate warden), with the places that start
each film: north past the fountain (Wren), the temple's doors (the Sun Court,
then the Trial of Light) and the Sunspire's door in the west wall; a pillar of
light marks the next one. The films are in `scripts/world/solhaven/films.gd`
(the Golden Gate and Hale's duel, the wagon and Turnip, Wren and the alley duel,
the Sun Court where Solmaris stops time, the Trial in the Hall of Mirrors, Ser
Aldric on the Sunspire, and after the Trial, back at the wagon, Gold in the Dark
and Morne's vault), saved by part in the `sol_film` flag, a duel resumed by its
own flag; Wren's chase is `chase.gd` (tap each glowing ledge to vault or slide);
the place is `solhaven_set.gd`, stand-ins that give way to Gary's Solhaven models
(`assets/models/solhaven/<name>.glb`, the names in "Solhaven: Your
Step-by-Step") (the Golden Gate is his since 22 October: `golden_gate.glb` with its 4096
atlas beside it, VRAM-compressed, at its real 24 m, the way in under its 5.7 m
arch, the doors hung in the arch and the city wall starting where its wings
end; the doors are his since 23 October, `solhaven_gate_door.glb`, one leaf
made to the arch at its real size, 2.8 m wide and 5 m tall at the hinge rising
to 7 m where the two meet, hung hinge edge on the hinge and mirrored for the
other, swinging into the square; `tests/gate_shot.tscn -- <dir>` takes stills
of it from the road, under the arch and from the square, shut and open; Bram's
wagon is his `covered_wagon.glb` of the same day, at its real size, turned
about so its shafts, down on the ground, point the set's way with Turnip
between them, its let-down tailboard the seat Bram takes in the campfire film
(`SolSet.tailboard`), and `tests/wagon_shot.tscn -- <dir>` takes stills of it
in the stable yard by day and with the lamp lit; the atlases of both sit
beside them, VRAM-compressed, split out by `tools/split_glb.py`) and his people (`assets/models/characters/<id>.glb`: hale,
sun_guard, ysa, tobin, refugee_b, refugee_c, horse_trader, turnip, tamsin, pip,
maren, wren, courtier, hierarch, aldric, liora, morne) as each arrives. Ysa came on 12 November
(`characters/ysa.glb`, Gary's Tripo3D model, `tools/glb_bake_turn.py` then
`tools/rig_villager.sh ysa`, 1.64 m, `Figure3D.OWN_GAIT` ysa, her portrait
rendered from it): she sits on a bedroll on the verge at the gate, legs out,
facing where the player stops, with Tobin asleep on his back along it at her
right, his head against her lap and her right hand on his hair
(`Films._ysa_and_tobin`, `YSA_FACES`, `TOBIN_HEAD`, `TOBIN_LIES`; `sit_long`,
`lie_on`, `AshfordP1.lap_hands`; she no longer turns, which would swing her legs
out from under him), and plays her side story; and Tamsin's stall
(`solhaven/card_stall.glb`, made at its real size, so it stands at it: 2.35 m
to the awning, its rack of cards facing the square), SIGIL CACHES painted in
gold on its little hanging tin board (`SolSet._stall_sign`, `STALL_BOARD`).
The gate's guards: the outer two (`Films.GUARDS`) stood at z 26.6, inside
the towers' faces (27.45) of his 4.9 m-deep gate, so they read as a guard with
a leg lifted; they stand in front at 28.0, and when Hale opens the gate all
four step aside (`GUARDS_ASIDE`, `_aside`) rather than back 1.6 m, into the
towers and the doors' swing. `tests/ysa_stall_peek.tscn -- <dir> [gate]`. Voices
play from `assets/audio/vo/` (`herald_14`..`16`, `solmaris_01`..`09`,
`morne_01`..`08`), the square's music is `solhaven_town`. The side stories come
in through `scripts/world/areas/solhaven/solhaven_side.gd` (`setup(world)`).

```sh
godot --headless --fixed-fps 10 res://tests/solhaven_test.tscn -- <dir> [choice=1]    # the whole chapter, every line tapped on, its checks
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 960x540 --fixed-fps 10 \
    res://tests/solhaven_test.tscn -- <dir> keys [from=court]    # a still on every line (from= starts at a film part)
```

Dialogue portraits for the 3D characters are rendered from their models into
`assets/art/characters/<id>_portrait.png` (the dialogue box, and the Ledger's
People page, use someone's own portrait when there is one, else the face for
their costume). Ned the fiddler's, Krell's and Corin's mam's are head-and-
shoulders crops of Gary's 20 October pictures of them (`lookdev/refs/ned_sheet.jpg`,
`krell_sheet.jpg`, `corin_mam_sheet.jpg`, the sources for their models) on the
frame's dark blue, until their models exist and can be rendered; Warden Hale's
(`hale_portrait.png`) and the Sun Guard's (`gate_warden_portrait.png`, the
gate warden who speaks in his place after the Trial) are the same from his 23
October sheets (`hale_sheet.jpg`, `sun_guard_sheet.jpg`), the studio grey
behind them keyed to the blue:

```sh
xvfb-run -a -s "-screen 0 1024x1024x24" godot --rendering-driver opengl3 --resolution 1024x1024 res://tools/render_portraits.tscn
```

Since 5 November the portraits are 1024 square (`tools/render_portraits.gd`
`SIZE`; run it with `--resolution 1024x1024` in a 1024x1024 screen), twice
what they were: the dialogue box's 220-point frame is 660 pixels on a 3x
phone. The framing is unchanged (same `CLOSER` and `RAISE`; compared side by
side). The tool also knows the costume faces it had rendered before by hand
(`child_b`, `child_c`, `elder`), Tobin (`tobin.glb`, for the Ledger's People
page), and three people whose figures were Gary's models but whose faces
were blank in the box and the Ledger: Wren and Dask (Player C and B, as
`Figure3D.MODELS` dresses them) and Pip (the boy, `child_b`). The refugee's,
Krell's, Corin's mam's and Aldric's stay the painted ones from Gary's sheets
(512). Tamsin has no face yet: the merchant model she stands in is a bearded
man, so she needs a model of her own. Tilly's is now rendered as the tool frames her
(`CLOSER` 0.88: her face the size of everyone else's); the old file was a copy
of `child_c`'s, framed wider. Every place that shows a face (the dialogue box,
the Hero page, Standing, the Ledger's People page, the swear screen, the pack
tour, the duel tutor, the mirror, the old battle screen) draws it with the
mipmapped filter (`TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`; the portraits import
with mipmaps on and no size limit), so a 1024 face stays smooth in a small frame.

To watch a film part by itself, tapping through every line (`corin`, `midnight`,
`dawn`, `taproom`, `burning`, `cellar`, `river`, `camp`, `morning`, `road`, `ridge`;
`choice=1` answers every choice the other way, `flag=tam_told` sets a story flag
first, `box=2` picks another of Bram's decks):

```sh
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 960x540 --fixed-fps 10 \
    res://tests/film_test.tscn -- /tmp/film midnight 30 keys     # a still every 3 s and one per line
godot --headless --fixed-fps 10 res://tests/film_test.tscn -- /tmp/film river   # just run it
godot --headless --fixed-fps 10 res://tests/film_test.tscn -- /tmp/film corin 0 only read=25 trace   # lines left up as a player reads them, with where Bram is
```

Tam's barrel is carried to the stall and Tilly's Lantern Moth flies (its wings
beat through `scripts/world/wing_flap.gd`, which also flaps the moth in duels);
the Great Lantern (Gary's model) is lit at midnight. The lantern crate the player
carries is Gary's model (`make_crate()` in `ashford_village.gd`) at half size,
its lid left off so the lanterns show.

The village itself (`scripts/world/ashford_village.gd`) is built from the look
test in `lookdev/ashford`, with lighter settings on the phone and web renderers.
Its shaders live in `assets/shaders/village/`.

```sh
# P1 played as a player would (taps, keys, wrong taps to check the gating), a still at every line and step:
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 8 \
    res://tests/ashford_test.tscn -- /tmp/ash                 # the attic to midnight
#   ... -- /tmp/ash opening          the attic to "Find Tam"
#   ... -- /tmp/ash green alt        Tam, Nell, Tilly, Ned and Hob, giving the other answers
#   ... -- /tmp/ash duel lose        Corin to Tilly's gift, losing the rematch (coach: let Bram coach, no rematch)
#   ... -- /tmp/ash midnight         straight to Corin, then on into the film
godot --headless --fixed-fps 8 res://tests/taproom_walk_test.tscn        # the crate walk: the stairs, "Wrong way", the door (5 s)
godot --headless res://tests/lantern_sim.tscn -- 0.3 0.25 200            # Lantern Duel balance, as the story plays it
godot --headless res://tests/lantern_sim.tscn -- 0.3 x 300 rematch       # the rematch you can lose
```

## Menus, standing, items and adverts

- **Opening notice** (`scripts/ui/notice_screen.gd`): one page at launch, before the title: who made and owns the game, and Gary's note, "I made this game on my own, and I want it free for everyone, so there are a few adverts. Each one helps keep new chapters coming. Thank you for playing." (3 December, his yes to the story critic's note; from 23 October to then a second page, "A one-man job", asked for reports, which the Options page still does: "Found something that doesn't work or look right? Tell Gary".) The title screen carries "Made by Gary Mannion" and the copyright line. Each page stays up until Continue is pressed (or Enter, Space, E, Esc or a pad's A), and Continue isn't there to press for its first 1.2 s, so a thumb still down from the splash, a tap before it can be read or a key held since before can't move it on (22 October; `tests/controls_test.gd` checks it).
- **First launch** (`Main.first_launch()`, `scripts/game/launch_log.gd`): the first run of a build on a phone or a Mac compiles every shader the opening draws the first time it's drawn, and on an iPhone that held the screen for a long moment with nothing to say why (Gary, 22 October: "the first time launching the game it sticks"). On that first launch Ashford is built and warmed under the title behind a "Getting the game ready" loading bar (`Packs.hold`), and every launch after finds the shaders in the cache. Each launch marks where it got to (the notice, the title, Ashford building, ready, and the slowest frame on the way) in the settings as it goes, and the pause menu's Options page shows the last launch's marks under the build line, so a phone that stuck can say where. `-- --first-launch` makes any run behave as a first one.
- **Pause menu** (`scripts/ui/pause_menu.gd`, ☰ or Esc in the world): Hero (Sigil Rank, Seals, the seven attributes with their 7+ perks and points to place), Standing, Deck (edit it; only a legal deck is kept), Codex, Items, Controls (phone, tablet, computer, controller; opens on the device in use) and Options (volumes, text speed, camera zoom and its reset, text and buttons size, 3D field, advert previews, save, quit). **The game stops while it's open** (23 October; until then a film, a walk or a voice line carried on behind it): the menu pauses the scene tree (`PauseMenu._set_paused`) and runs on its own (`PROCESS_MODE_ALWAYS`), as do the pack tour over it, the music and the loading screens; the world's own waits are timers that stop with the tree (`create_timer(secs, false)` throughout `scripts/world/`), and a tween made from a world node stops with it. Anything new that must keep going while the menu is up needs `PROCESS_MODE_ALWAYS`.
- **Camera zoom** (`World.zoom_by()`, saved as `cam_zoom` in the settings): in the world on foot, pinch with two fingers, the mouse wheel or a trackpad, the + and - keys, a pad's right stick, or the small + and - buttons at the right edge. The camera glides closer or further along its usual line (`World.ZOOM_MIN` to `ZOOM_MAX`) and stops in front of any wall, roof or tree it would otherwise end up inside (`World._clear_way()`). Films own the camera: no zooming while one runs, and the player's zoom is back when it ends. In a duel, the wheel or a pinch zooms the 3D field a little (`DuelField3D.VIEW_MIN` to `VIEW_MAX`, saved as `duel_view`).
- **New Game starts with no cards.** Deck and Codex aren't in the pack until the story opens them: `Game.give_first_deck(cards)` hands over Bram's 12-card Spark deck (shown on the Deck tab, not editable), `Game.unlock("deck")` / `Game.unlock("codex")` add the tabs (the world toasts "New in your pack: Deck and Codex"), and `await hud.pack_tour()` runs a gated tour of the pack (`scripts/ui/pack_tour.gd`, lines in `PackTour.FIRST_DECK`, styled like the duel's tutor; kept on How to Duel under *Your pack*). Master Script v3 opens the deck screen first at the campfire, where the player chooses a deck, so the Lantern Duel doesn't play the tour or open the tabs: Bram hands over the Spark deck (its twelve cards fanned out on screen) and Deck and Codex stay shut in Ashford. Bram's 30-card deck, chosen at the campfire on the Thornwood road (flag `bram_deck`), is the first one the player can edit; old saves past Ashford have everything open. The deck screen's stall when it first opened at the campfire was its paintings loading on the first draw (seventeen at once; `tests/deck_open_probe.tscn` measures it: the first frame cost over a second here, a normal frame once they're loaded): `CardFace.warm_art` loads them ahead while Bram nods, on another thread in the apps and, since 23 October, one painting a frame on the phone link (web, no threads), where it had done nothing.
- **Codex** (`scripts/ui/codex.gd`): every card the player has found (their own, and cards seen played, greyed out until owned; nothing else is listed), with a detail view: the painting, description, attacks with their Fate bands, how to get it (Resonance), and the Attunement bar towards its Ascended form, with Re-absorb and Pour buttons.
- **Standing** (`scripts/game/standing.gd`): how each god and person sees the player, -10 to +10. Story choices already recorded as flags count through `FLAG_EFFECTS`; a dialogue step `{"standing": {"tilly": 1}, "why": "..."}` nudges it directly, and `{"if": "standing:solmaris>=2"}` branches on it. A toast says "Tilly will remember that."
- **Items** (`scripts/game/items.gd`): story items shown from flags, and equipment in three slots (charm, ring, deck case) that adds to attributes in every duel. A dialogue step `{"item": "<id>"}` gives one.
- **Morrowen's Ledger** (`scripts/ui/ledger.gd`, the Ledger tab after Hero): the quest log in Morrowen's voice, as the Keeper of the Dead's record of the Age (Master Script v3, Side Quests). *Accounts* lists the main story and the side stories, those still open first, then the settled ones, newest first, a sentence or two each in the past tense; *People* has everyone met, by place, with their face (`assets/art/characters/<id>_portrait.png`, or their cut-out's until it exists), one line on what's known of them and, where it's kept, how they stand with you. The words, and the flags that pick between them, are in `scripts/story/ledger_entries.gd`, from the Prologue on.
- **Sworn wagers** (`scripts/ui/swear_screen.gd`): before a one-shot wager duel, the swear screen says who's across the Circle and with what deck, what each side stakes, the opponent's duel rule, and "A sworn wager. Win or lose, it stands.", with **Not yet** and **Swear now** (armed after a moment, so a thumb tapping through talk can't swear by accident). The oath is saved (`wager_<id>`, `wagers_sworn`); the duel has no Try again (`spec.once`), and a game closed in the middle of one goes straight back into it.
- **Shards** (3 November, Gary: shards to collect as well as cards won in
  duels, "spending shards you should be able to do yourself", and "make sure
  cards aren't got too quickly"): a Shard is crystallised Resonance (one
  Shard, one Resonance) that the player keeps in a wallet (`Game.v2.shards`,
  `Game.shards()`; old saves start with none) and spends themselves, any time,
  from a card's detail in the Codex: **Forge with N Shards** pours only what
  the card still needs into its bank (`v2.banked`, the same bank a win's
  Resonance fills), a full bank crystallises a copy, and the rest stays in the
  wallet (`Game.forge()`). Only the cards a win could build towards can be
  forged (`DuelRewards.eligible()`: seen in a duel, answering at the player's
  Rank, a Relic only once a Champion or boss has played one, never a Summon or
  an Ascension), and a card marked `pvp_only` (PvP prizes; none yet) never.
  Forging gives no Rank experience: that comes from duels. Where they come
  from, all of it small (`DuelRewards`):
  - a won story duel spills a tenth of its Resonance as Shards
    (`SHARD_SPILL` 0.1, at least 1; on the result screen, "+8 Shards spill
    over"), and the advert that doubles a win doubles them too;
  - **Sigilfall shards** (`scripts/world/sigil_shards.gd`, `SigilShards`):
    little glowing crystals of Sigil glass (DuelCrystal's cut glass) at six
    spots round Solhaven's square, 2 or 3 each; walking onto one picks it up
    ("+2 Shards"), it's gone for the day and back the next by the device's
    calendar, and a day gives at most `SIGILFALL_DAILY_CAP` (12). None in
    the Prologue (`Ads.in_prologue()`), none before the Codex opens, and they
    hide while a film has the camera. `World._build` places them
    (`SigilShards.place`); another area gets them by adding its spots to
    `SigilShards.SPOTS`;
  - each of Chapter 1's side stories, once, when it's finished
    (`QUEST_SHARDS`: Mercy 20, Fen 15, Pip 15, the Sundial 20, Hale 25; paid
    from `Game.set_flag` when a `side_*` flag reaches an ending, so every
    branch pays; the HUD says "+20 Shards");
  - a spare copy of a Basic Totem with nothing left to manifest and already
    Tempered three times turns into Shards, a tenth of its cost
    (`Game.spare_is_shards`, `DuelRewards.copy_shards`: a Spark's spare is
    3), from the Codex ("Turn a spare into 3 Shards"); such a Totem not yet
    fully Tempered can still be Re-absorbed to Temper it (the button had only
    shown while an Ascension was filling).
  The Hero page's Resonance line says how many Shards are held. The Codex
  detail's buttons wrap onto a second row (an `HFlowContainer`); at 1600x900
  the row had run off the panel and the Close button was off screen.
  `godot --headless --script res://tests/shards_test.gd` checks it all and
  prints the pacing; `godot --headless res://tests/sigilfall_test.tscn` the
  crystals in Solhaven; `menu_test` forges a Cinderpup (`detail_forged`).
- **Adverts** (`scripts/game/ads.gd`, autoload `Ads`): one full-screen advert at most every 3 story duels and 5 minutes (never in the Prologue, never mid-duel), retries always free, and an optional advert after a story win that doubles its Resonance (3 a day; never offered in the Prologue either, `Ads.in_prologue()`). Until the AdMob plugin (poingstudios/godot-admob-plugin) is added to the iOS and Android exports, a labelled placeholder shows where each would play; Options turns previews off.

Ashford's cottages, the Crooked Lantern, the windmill (its sails turn until the thatch catches at midnight) and the oaks round the village are Gary's models (`assets/models/ashford/`; an `oak_b.glb`, `oak_c.glb`... is used alongside `oak_a` as soon as it's there); each has a `<id>_glow.png` window mask made from its colour atlas, so the windows light up at night. Missing models fall back to the drawn stand-ins.

So are the dry-stone walls round the fields, the fence along the inn's yard, the grain sacks and the crates (since 18 October; each model's texture is beside it, `tools/split_glb.py`, 1024 pixels). The walls are Gary's 4.2 m length laid end to end along the field lines (`FIELD_WALLS` in `ashford_village.gd`), each fitted to its stretch, set into the ground and leaning with the slope, some turned round; they're drawn in batches of about 32 m so far ones use simpler versions, and the phones leave out those past 85 m. Gateways are left where the riders and hounds come down the east road (`WALL_GAPS`). The fence is laid from Gary's model split into its bays and one post, so every join has a single post; its gap is where Bram and the player go through to the gardens (`INN_FENCE`). Sacks stand by the mill door, behind Tam's cart and by the blue stall; crates by the inn's door and the blue stall (`build_props()`). `make_crate()` gives the lantern crate on its own for carrying (origin at the middle of its base). The cider barrels (Tam's, the taproom's, the cellar's) are Gary's barrel since 20 October (`barrel.glb`, 0.96 m as made, scaled to the game's 0.8 m in `make_barrel()`, origin at its middle), and his second oak (`oak_b.glb`, the leaning one) is planted in turn with the first.

```sh
xvfb-run -a -s "-screen 0 2560x1600x24" godot --rendering-driver opengl3 res://tests/menu_test.tscn -- /tmp/menu 1600x900   # every menu tab, card detail, notice, advert
xvfb-run -a -s "-screen 0 2560x1600x24" godot --rendering-driver opengl3 res://tests/pack_tour_test.tscn -- /tmp/tour 1600x900   # Bram's pack tour, tap by tap
xvfb-run -a -s "-screen 0 1600x900x24" godot --rendering-driver opengl3 --resolution 1600x900 res://tests/deck_open_probe.tscn   # what opening the Deck tab costs: cold, cached, after warm_art, the web's one-a-frame way
xvfb-run -a -s "-screen 0 1600x900x24" godot --rendering-driver opengl3 res://tests/village_shot.tscn -- /tmp/village       # Ashford's buildings and the roof fire
xvfb-run -a -s "-screen 0 1280x720x24" godot --resolution 1280x720 res://tests/props_shot.tscn -- /tmp/props [thornwood]   # the windmill (turning, then burning) and the oaks
xvfb-run -a -s "-screen 0 1280x720x24" godot --resolution 1280x720 res://tests/walls_shot.tscn -- /tmp/walls   # the walls, fence, sacks and crates, and what each view draws
godot --headless --fixed-fps 10 res://tests/props_clear_test.tscn -- /tmp/clear burning 0 only   # nobody in the film walks through them (corin, midnight, dawn, burning)
godot --headless res://tests/controls_test.tscn          # every line of the Controls page, pressed for real (keys, pad, mouse, wheel, fingers); also runs under xvfb-run
```

- **Crowns and Tamsin's stall** (5 November). The player has a purse: crowns,
kept in the save beside Shards (`Game.crowns()`, `add_crowns(n, why)`,
`spend_crowns(n)`; `v2.crowns`, an old save starts with none), shown on the
Hero page after the Shards ("Purse: 23 crowns."), with a "+N crowns" toast in
the world when they come from anywhere but a duel (`Game.crowns_gained`,
`WorldHUD._on_crowns`). A won story duel pays crowns by its kind
(`DuelRewards.CROWNS`: a lesson 0, early story 3 to 5, normal 6 to 10, big
moments 15 to 25; the least for a plain win, half the gap more for a Clean win
and half for a Quick one; a spec names its kind as `"rewards": {"crowns": ...}`,
else `CROWN_KIND` goes by the opponent), and the result screen says "+N crowns
(N in your purse)". Nothing in the Prologue (as with Shards), nothing from a
day's Sigilfall, and the advert that doubles a win doesn't double its crowns.
Chapter 1: Hale at the gate is early story, Wren in the alley, the Trial of
Light and the four sworn wagers are normal, Ser Aldric is a big moment; by the
Golden Knight's duel the main story has paid 19 to 25 crowns, beating him
makes it 34 to 50. Pip's two crowns a run are his own money: nothing pays the
player there, but losing his wager ("Two crowns, to Pip") takes two from the
purse. The two forty-crown choices (the Temple healer's price for Tobin, the
Sergeant's fine) are offered only with forty in the purse; otherwise they
read "I'll pay it. (40 crowns — you have 12)" greyed and can't be picked
(`DialogueBox.choose` takes `{"text", "off": true}` for an answer that can't be
given yet; `solhaven_side.gd _pay_option`), and paying takes the forty. The
old flags (`paid_temple`, `paid_fine`) are unchanged.
  **Tamsin's stall** sells sealed caches: talking to her, after her lines (and
"(Tamsin's stall sells sealed caches for crowns.)" once, the first time), "What've
you got?" opens the stall (`scripts/ui/stall_sheet.gd`, `StallSheet.open`):
three caches on the counter a day, each one card face down with a wax seal,
from exactly the cards a won duel's "New in your Codex" draws from
(`DuelArchetypes.in_reach`: the pools the chapter has opened, cards that
answer the Rank; `sealed_caches` puts cards not yet met first), never a Summon,
an Ascension, a PvP prize or the comeback card, and no Relic before the first
Seal (`DuelRewards.cache_ok`). Prices by tier (`CACHE_PRICE`: Spark 8, Glimmer
15, Crystal 30, Relic 60), half as much again after the Trial (Tamsin's
"Everything's dearer today": Spark 12, Glimmer 23, Crystal 45). Buying turns
the card over with the Codex's card face and it's owned, in the collection and
the Codex ("New in your Codex: Root Toll"; `Game.buy_cache`). The counter is
stocked afresh each calendar day (`Game.stall_caches`, by
`Game.calendar_day()`, which the Sigilfall shards use too) and kept in the
save. The crier's advert is now one free cache off the same counter (the
stall opens with "Take it" on each; a counter sold out that day gets one more
first, `Game.stall_one_more`), where it was three random cards.
`tests/crowns_test.gd` checks all of it headless (and prints the numbers);
`menu_test` takes the Hero page and the stall (`menu_stall.png`,
`menu_stall_bought.png`).

## Solhaven's side stories

Chapter 1's five side stories (Master Script v3, Side Quests; the lines are copied
into `docs/script/v3_side_quests.md`) live in `scripts/world/areas/solhaven/`:
`solhaven_side.gd` (the stories, their people, their wagers and their decks) and
`side_places.gd` (their places). Solhaven calls `setup(world)` once its square is
built, and `event(world, name)` when the main story starts one of them
("pips_errands", "sundial_scar", "hales_orders"); the square's spots fit either
Solhaven square (`Places.square()`).

- **The Price of Mercy** (Ysa, after the gate; in the square if she got in, at the gate if not): swear, pay the Temple's forty crowns, leave it to her, or find Brother Anselm under the dyers' bridge, and the Sergeant of the Dawn Watch (rule *Licensed*: his Rites cost nothing while you have more Totems).
- **The Second Unsworn** (Fen on the fountain's rim): his soup line behind the fountain, then the truth, carry on, or a wager (rule *Patter*: his Wards lie face up and he swaps one each turn).
- **Pip's Errands** (once Pip's gone to work on the counting-house steps): follow him, then a wager for one note (rule *Scrapper*: his Totems hit 10 harder while he's behind), or Wren lifts one; the note on screen, and what you do with it; then a place for him.
- **The Sundial's Scar** (after Old Maren's talk): the oldest steps at dawn, Father Corvin, and Maren's forty pages.
- **Hale's Orders** (only if Hale opened the gate to everyone, once you know he's been stripped of his command): the barracks yard at noon; stand with him, or a wager with the Captain of the Sun Guard (rule *Discipline*: her Totems can't be Burned, Poisoned or Frozen). The lashing is seen on faces (Hale's, then yours) and heard, never the lash landing. There's no blood anywhere in the game (Gary, 24 October: "blood off"): a knocked-out Totem bursts into crystal and light, and the Options' old Full violence switch is gone (`Game.settings.violence` stays, at "full", for the lashing's shots).

Each place loads Gary's model by its name in "Solhaven: Your Step-by-Step" the
moment it's there (`assets/models/solhaven/anselm_room.glb`, `shrine_lantern.glb`,
`sundial_steps.glb`, `barracks_yard.glb`; people from `assets/models/characters/`:
`ysa`, `tobin`, `temple_healer`, `anselm`, `sergeant`, `sun_guard`, `fen`, `pell`,
`corvin`, `captain`, `hale`), and is a drawn stand-in until then.

```sh
godot --headless --script res://tests/story_rules_test.gd          # the four wager rules, and 30 duels under each
godot --headless res://tests/side_quests_test.tscn -- /tmp/side    # all five, each branch, wagers won and lost: just the checks
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 15 \
    res://tests/side_quests_test.tscn -- /tmp/side mercy_won      # with screenshots (scenarios: hub mercy_won mercy_lost
#   mercy_swore fen_won fen_lost resume pip_aldric pip_lost pip_wren scar_told scar_nothing hale_won hale_lost hale_stood noon ledger)
```

## The playtest bot and the story critic (3 December)

Gary, 2 December, late: asked whether an AI tester (Aura Autopilot) could find
bugs better than Claude, then "do the bot"; and "i also want you to create a
bot who has all the knowledge about these types of games and stories and every
playthrough i want it to look at what is working in the story whats not
working - if the game is perfect to them or what would of made that part of
the game/story better", and "proficient in script so it knows if the dialogue
works or if different dialogue would work much better".

**The bot** (`tools/playtest_bot.py`) plays the whole game in story order, one
Godot run a part (a crash or a hang in one loses nothing else): the opening,
the White Sky, the waking, the Prologue's day, the Lantern Duel on the duel
screen, the evening's order, Lantern Night, the Thornwood, Dask's duel,
Chapter 1, its duels, the side stories, the Veyl dawn, the story films, the
controls, duels with random taps, and the early duels' win rates against
Gary's bands (`--list` for the names). Each part is the play-through test
that already knows it, with the mischief round where the walk is the
player's and the glitch watch (QA) over the films. It writes, in `--out`
(default `/tmp/playtest/<date>`):

- `report.md`: what went wrong, part by part, worst first: the tests' own
  failures, every script error (once each, with a count and where), parts
  that got stuck (and the last thing the player was shown there), the glitch
  watch's flags, the mischief round, the win rates against their bands.
- `playthrough.md`: the game as the player was shown it, every line,
  subtitle, title card, choice and answer, objective, hint, letter, talk,
  film and duel, in order, with game time. The critic's reading copy.
- `logs/<part>.txt` and `record/<part>.jsonl`.

```sh
python3 tools/playtest_bot.py --out /tmp/playtest/run          # the whole game: about half an hour here
python3 tools/playtest_bot.py --only white_sky,prologue_day    # some parts
python3 tools/playtest_bot.py --quick                          # no mischief, no sims, no random taps
python3 tools/playtest_bot.py --godot "/Applications/Godot.app/Contents/MacOS/Godot"   # on a Mac
```

**The recorder** (`scripts/game/play_record.gd`, `PlayRecord`) is what writes
the play-through down: off unless `COVENANT_RECORD=<file>` is in the
environment (the bot sets it; `COVENANT_RECORD_FPS` gives game time with
`--fixed-fps`). Its calls are in the dialogue box (lines, passing remarks,
choices and the answer), the film overlay (subtitles, title cards, choices,
the name and the deck chosen), the HUD (objectives, hints, toasts, place
names, cards given, the player free to move), the duel tutor (Bram's lessons),
the duel screen (rivals' remarks), the loss screen, letters, the notice,
and World (talks, cutscenes starting and ending, every duel and how it
ended). With recording off each is one check and nothing else. **A
`class_name` added since the Mac build** (PlayRecord is one) must be put in
`.godot/global_script_class_cache.cfg` by hand when running on the Mac build's
imports, or every script that names it fails to compile. Anything new that
shows the player words should call `PlayRecord.note(kind, who, text)`.

**The critic** (`.claude/agents/story-critic.md`) is a Claude agent that
reads a run's `playthrough.md` and judges every part of the story, the duels
and the dialogue as a panel of five (a newcomer to card games, a Yu-Gi-Oh
veteran, a Final Fantasy story fan, a games reviewer and a script editor):
what works, what doesn't, whether it's perfect to each, what would have made
it better, and a table of lines that don't work with better ones written out
in full for ElevenLabs. Its standard is `docs/critic/knowledge.md` (the
genre, story and script craft, teaching, duels, Gary's goals and rules);
`docs/critic/decisions.md` holds what Gary has settled or turned down, so it
isn't offered again (add to "Turned down" whenever he says no). Its reviews
go in `docs/critic/reviews/`, suggestions numbered for "1 yes 2 no".

`/playtest` (`.claude/commands/playtest.md`) does the lot: the bot, the
glitches it finds fixed (Gary's standing rule), the critic, and the summary
for Gary. (`.claude/` was ignored whole for worktrees; `.gitignore` now keeps
`agents/` and `commands/`.)

## Running the tests

```sh
godot --headless --import                                   # first time only
godot --headless --script res://tests/sim.gd -- 2000        # every deck vs every deck
godot --headless --script res://tests/sim.gd -- 900 emberstorm tidegrove ironstone
godot --headless --script res://tests/duel_sim.gd -- 1000       # the v2 duel: decks, synergy by deck
godot --headless --script res://tests/synergy_test.gd           # families, reactions, chains, the gods
godot --headless --script res://tests/puzzles_test.gd           # every riddle's answer and a wrong try
godot --headless --script res://tests/white_sky_play_probe.gd   # Bram's duel in the snow, every move as written
godot --headless --fixed-fps 10 res://tests/white_sky_test.tscn -- /tmp/ws 4      # the whole snow opening, the three moves made
# ... res://tests/white_sky_look.tscn -- <dir> [night torn mid wide back rim bowl held] [--phone]   (under xvfb) the snow's set in stills, without playing it
godot --headless --fixed-fps 10 res://tests/first_launch_test.tscn [-- again]     # notice, movie (first time only), title, New Game, the snow
godot --headless res://tests/sfx_test.tscn [-- list]            # the creatures' voices, the button click, the Codex's sounds
godot --headless res://tests/white_sky_sounds_test.tscn [-- list]   # Gary's lines, sounds and end music for the snow: found, loaded, the right length
godot --headless res://tests/hillside_shot.tscn -- <dir> nostills   # the look back's bank and bushes, measured (under xvfb without nostills: its stills)
# ... res://tests/prop_peek.tscn -- <out prefix> <model> [yaws] [pitch] [flat]   (under xvfb) a prop from four sides: Gary's file as it came, or the game's
godot --headless --fixed-fps 30 res://tests/steps_test.tscn [-- list]   # footsteps: the rates, the grounds, a run across the green
godot --headless --fixed-fps 10 res://tests/veyl_dawn_test.tscn -- <dir>   # Chapter 1's last beat: the dawn, the map of Veyl, Bram's line, choosing, the way back (under xvfb with `keys`: its stills)
# ... res://tests/veyl_map_test.tscn -- <dir> [WxH] [--phone --safe-area=L,T,R,B]   (under xvfb) the map at the three text sizes on that screen: nothing off it or over anything, every banner's card
godot --headless --fixed-fps 30 res://tests/ambience_test.tscn [-- list] # each place's bed of sound, the easing, every kind of silence, the weather
godot --headless res://tests/summon_video_test.tscn             # which Summon clip plays under each choice
# ... res://tests/crack_shot.tscn -- <dir>      (under xvfb) the stone cracking under hurt Totems, a critical, a knockout's split, checked, with stills
godot --headless --fixed-fps 30 res://tests/story_film_test.tscn  # the story films through the device's player, their choices, hold to skip
# ... res://tests/stretch_probe.tscn -- <dir> [model] [shapes=a,b]   (under xvfb) waking stretches tried, measured, photographed
# stills (under xvfb, as the others): ... res://tests/rain_shot.tscn -- <dir> [phone]   the green dry and in a shower
#                                     ... res://tests/options_shot.tscn -- <dir>         the Options page
# 18 November: Bram walked at the Shardlands' ice (`old`: as it was); the hand to Tilly's card (`old`); the
# frame-rate guard's judging; what a frame costs the processor with nothing drawn:
godot --headless --path . res://tests/ice_walk_probe.tscn [-- old]
godot --headless --fixed-fps 20 --path . res://tests/moth_touch_probe.tscn -- [<dir>] [from=1.6] [old]   # (stills under xvfb)
godot --headless --path . res://tests/guard_test.tscn
godot --headless --fixed-fps 60 --path . res://tests/frame_cost_probe.tscn -- [morning|afternoon|evening|snow]
# 18 November, evening: the speed test's own check; mouths at a line; a reach whose target is taken away; the
# crate taken up; the attic blanket laid over him (stills under xvfb: -- <dir> [look] [plain]):
godot --headless --path . res://tests/speed_test_test.tscn
godot --headless --fixed-fps 30 --path . res://tests/talk_mouth_test.tscn
godot --headless --fixed-fps 12 --path . res://tests/reach_gone_test.tscn
godot --headless --fixed-fps 30 --path . res://tests/crate_take_probe.tscn -- body_every=1
godot --headless --path . res://tests/blanket_look.tscn
# 24 November: what's heard stepping out of the inn; Bram's box taken and opened, still by still (under
# xvfb, <dir> [every=2] [oldlid]); the frame-rate guard's old rules and new over a made-up session:
godot --headless --fixed-fps 30 --path . res://tests/street_sound_probe.tscn [-- secs=10]
#   ... res://tests/box_open_probe.tscn -- <dir> [every=2] [look=a|b|c|d] [oldlid]
#   ... res://tests/white_sky_test.tscn -- <dir> 0.15 duel keys small strikes [oldstrikes]   the duel's blows, a still every 0.15 s of each
#   ... res://tests/white_sky_look.tscn -- <dir> mark [flatmark]                             the child's mark close to
#   ... res://tests/crate_take_probe.tscn -- shot=<dir> [view=front|top]                     the reach to the crate, every third frame
python3 tools/guard_model.py
# (night) the bread handed over and held; the hero's hands closing (stills under xvfb: -- <dir>):
godot --headless --fixed-fps 30 --path . res://tests/bread_probe.tscn
godot --headless --path . res://tests/hand_close_shot.tscn
# what a place holds and draws, built as a Mac builds it (under xvfb, as the stills):
#   ... res://tests/mem_probe.tscn -- full [duel] [list]         textures, meshes, triangles and draw calls
#   ... res://tests/tri_probe.tscn -- [ashford green | thornwood river | solhaven gate] [cam=x,y,z,x,y,z] [shot=<file.png>]
python3 tools/make_cries.py [kind or Summon ...]                # the stand-in creature voices (assets/sfx/cry_<kind>.wav, cry_<summon>.wav)
python3 tools/make_steps.py [ground ...]                        # the stand-in footsteps (assets/sfx/step_<ground>.wav and its takes)
python3 tools/make_ambience.py [bed ...]                        # the places' beds of sound (assets/sfx/amb_<name>.ogg; needs ffmpeg)
```

The summary line must report `0 invariant errors`.

### The body check (12 November)

Gary (12 November): "we seem to have a lot of model glitches that I'm having
to keep go through and ask you to fix". Nearly all of them were the same
handful of things (a hand through a box, an arm twisted, a body through the
stairs), each found by him in a play-through. The body check finds them
first.

`tests/body_check.gd` watches every 3D figure while a play-through runs,
reading each body as drawn (inside `skeleton_updated`, after every modifier:
the reaches, the natural wrist, the look round), every fourth frame, for
figures within 9 m of the camera, and prints `BODY:` lines:

- **joint**: a joint past a body's limits (`LIMITS`): a wrist or an arm
  twisted round, an elbow or a knee bent the wrong way or out of its hinge,
  the head turned too far. The limit is never under the furthest the
  model's own clips take that joint (learnt from the clips' tracks, the game's
  borrowed clips with them), plus `CLIP_MARGIN` (15 degrees): a clip's own pose
  isn't the staging's fault. A hinge's way (which way the elbow folds, the
  knee bends) is learnt from the clips too.
- **skin**: the mesh pulled out of shape: a sample of each model's triangles
  (1,500, most where the weights blend) skinned on the CPU the way the renderer
  does, each against how far it stretches, crushes or turns inside out in
  the model's own clips (armpits and groins do in every clip). Eight in one
  region, four of them badly, count.
- **through**: a part of a body (hips, chest, head, upper arms, elbows,
  forearms, wrists, hands, knuckles, fingertips, knees) inside a solid
  thing: the set's own meshes as drawn, made into closed surfaces in a
  physics space of the check's own (nothing in the game sees them) and
  tested with rays six ways (`_inside`). Glows, beams and haze
  (see-through, added or drawn without depth: `_is_light`) and flat cards
  are left out; what a figure wears isn't in its own way. Things drawn
  many at a time count too (12 November: the dry-stone walls, the fences),
  each copy at least `MM_BIG` across and `MM_THICK` through a solid of its own.
- **person**: a hand inside someone else's body, by that body's own
  thickness round each bone.
- **hangs**: something let go of that stays in the air, out of every hand
  and on nothing.

A finding has to last two checks (or be gross) and is shown once as it
starts (`BODY:`), again only if it comes back much later or worse, and
summed up as it ends (`BODY-END:`). When the run draws, each finding gets
three stills in `<out>/body/`: the game's picture, a close look along the
camera's line and one from the side (`glitch_NNN_<who>_<kind>.png`,
`_close`, `_side`). `BODY SUMMARY` gives the counts and the time each test took.

```sh
tools/body_sweep.sh /tmp/sweep                     # the Prologue: A drawn, everyone (about an hour); B, C, D the player
                                                   # (P1 to the street drawn, after midnight and the Thornwood headless)
tools/body_sweep.sh /tmp/sweep "p1" "a"            # parts: snow p1 ashford thorn; looks
python3 tools/body_report.py /tmp/sweep            # report.md and contact sheets of every finding
godot --headless --path . res://tests/body_probe.tscn -- [model ...] [clips=a,b] [n=6]   # every model through its clips
```

The play-throughs take `body` (`p1_v7_test`, `film_test`, `white_sky_test`,
`notes_1106_shot`, `after_midnight_shot`; with `qa` it rides on the QA
monitor), and `look=<b|c|d>` plays the player as another look from the start
(`DollArt.test_look`). Options: `body_every=<n>`, `body_only=player`,
`body_shots=<n>`, `body_skin=<n>`. `tests/draw_hold.gd` lets the play-throughs'
stills and the body check's share the drawing in `keys` mode.
`tests/body_probe.tscn` takes every model through its clips and checks the
same things on the clips themselves (the rest pose must come out with no
bad triangles: the skinning sum checked); `tests/elbow_probe.tscn` reaches a
model's hands to set places with the elbow's IK pole free and on the hinge
(`Figure3D.pole_hinge`, below).

The first sweep (12 November, `docs/handover/2026-11-12-body.md`) found
Tilly standing in the hay cart after the heave (fixed: below) and a moment
of Bram's elbow bent the wrong way as his hand goes onto the player's
shoulder at dawn (`Figure3D.pole_hinge` takes it away: on since the
second sweep); the rest it reported were meant or can't be seen.

**`Figure3D.pole_hinge`** (true since 12 November, Gary's yes; the second
sweep with it found nothing new and lost Bram's wrong-way elbows): a reaching arm's IK (`TwoBoneIK3D`) turns
the back of the elbow to the elbow's hint (`set_pole_direction`, the way
away from where the forearm folds in the model's own clips:
`Figure3D._elbow_back`), so the arm bends at its hinge. Left free, the
forearm bends towards the hint however the upper arm is rolled.

Not everything it finds is wrong to look at. Things it reports that are
meant: legs under the blanket in bed, a hand pressing into a mattress, a hand
sunk a little into the baby's blanket. Each finding is looked at in its
stills before anything is changed.

### Texture sizes for the store build (5 November)

`tools/texture_sizes.py` sets every texture's import size under assets/ by
what it's for, from one table and a named profile: `full` (no limits, every
texture at the size it was made: the repo's state, as Gary wants his 4K models
in) or `launch` (people and the star creatures 2048, props and scenery 1024;
a still-lossless model texture to VRAM compression; card paintings and the UI
left alone). Dry run by default (a table of what would change, and the
megapixels per class before and after); `--apply` writes the `.import` files.
Before the store build, if it needs to be smaller: `python3
tools/texture_sizes.py --profile launch --apply`, then reimport
(`godot --headless --import`); `--profile full --apply` puts it all back (the
source pictures are never touched). Today `launch` would take the models from
608 to 378 megapixels. ASTC on iPhone: `project.godot` has
`textures/vram_compression/import_etc2_astc=true`, and the iOS preset in
`export_presets.cfg` keeps it (`texture_format/etc2_astc=true`,
`s3tc_bptc=false`); nothing overrides it.

## Rules in brief

- 40-card decks; 4 Prize cards (knocking out a Legend-tier or higher Totem takes 2).
- One Energy per turn. The duellist who goes first can't attack or call an Ally on turn 1.
- Twelve core elements plus four divine ones; hitting a weakness deals ×1.5 damage.
- Seven card tiers, from Spark (common) to Divine (one of a kind).
- Each duellist has seven attributes. A card becomes **Attuned** — and gains its
  bonus — when its duellist's matching attribute is high enough.
- Swearing to a god gives +3 to that god's attribute and a once-per-duel Divine Gift.
  Staying Unsworn gives +1 to every attribute and the gift *Unbound Will*.

## Music loops

Gary's tracks are delivered as whole pieces; the game plays a cut that loops
without a join you can hear. `Music` (`scripts/ui/music.gd`) plays each track's
intro once, then loops from `LOOP_START[name]` back to the file's end, which has
the music leading into the loop point baked over it. The two duel themes take
turns (`Music.duel_theme()`), and a track that was faded out (the village reel
when a duel starts) carries on from where it was when it comes back
(`World.resume_music()`), never from the top.

```sh
python3 tools/music_loop.py assets/audio/source/<name>.mp3 assets/audio/music/<name>.ogg \
    --start 35.03 --end 86.85 --fade 2.15 --check docs/audio-checks/<name>_loop_seam.mp3
godot --headless --script res://tests/loop_probe.gd -- <name>      # where Godot's loop really lands, and the jump at the join
```

`--start` and `--end` are a bar-aligned pair (the tool nudges `--end` onto the
beat and adds the crossfade); put the start in `LOOP_START`. Gary's 4 November
tracks: `bram_theme` (14.698 to 145.090), `tam_mill` (4.946 to 88.921),
`nell_waltz` (5.828 to 159.086, scouted in three-time: `--beats-per-bar 3`),
and the Night of the White Sky's one piece, `white_sky.mp3` (224 s), cut in
two: `white_sky` is its first 122 s (24.613 to 121.974, the walk's loop, rarely
reached since the walk takes 60 to 90 s) and `white_sky_duel` is the piece from
149.5 s (the hush before the storm) with its climax looping (8.870 to 50.759 of
that cut) until the white cuts it dead; the tail after the climax is never
played. A piece in `Music.FROM_START` always begins at its start. The seam-check mp3
is the join as the game plays it, three times, for listening to.

`midnight_choice` (5 November): Gary's 24 s continuation of the Midnight
film's soundtrack (`Midnight_Choice_Menu_Music_24s_Continuation.wav`),
played from its first sample (it carries straight on from part 1) and
looping 5.745 to 20.744 s (16 bars of its 0.9375 s bar; the end refined by
`tools/music_loop.py`'s `refine_end`, a one-bar crossfade baked in by its
`bake`), +4.2 dB so that at the default music volume it sits where Gary's
own preview mix has it under the film, Vorbis q6. Picked from the loop
scout's candidates by measuring each join against the piece's own
moments: its join's onset jump (1.75) and change of sound (0.108) are
below the piece's own typical moments (2.29 and 0.138), so it shouldn't be
heard. Its last 2 s fade out in Gary's file, so the whole 24 s can't loop.
It's in `Music.FROM_START` (always from its beginning). Gary's file is kept
as `assets/audio/source/midnight_choice.wav`; to cut it again,
`python3 tools/music_loop.py assets/audio/source/midnight_choice.wav <out.ogg> --start 5.745 --end 20.745 --fade 0.9375 --bar 0.9375 --search 0.06`
makes the same join (that tool writes q4 with no gain: the shipped file
is the same samples +4.2 dB, written at q6).
`tools/music_scout.py <mp3>` suggests the pair for a new track: the tempo and
bar grid, the first downbeat where the intro has settled, and the latest
bar-aligned end in the body of the piece whose run-in sounds like the run-in to
the start (beats, timbre and harmony); it prints the `music_loop.py` arguments
to use. `music_loop.py` ends with "rhythm through the join", the beats either
side of the join against the track's own flow into the start (1 is perfect;
the loops in the game are 0.5 to 0.96).

On the web (phones), Godot's own audio can only loop a track by stopping at its
end and starting again from the top, so the web build plays the music through
the page instead: `tools/build_web.sh` leaves the music out of the pack, makes
an MP3 of each track in `build/web/music/` (with the real length of each, the
loop's end, in `manifest.json`) and puts `scripts/ui/music_web.js` into
`index.html`; `Music` hands it the tracks, fades and loop points, and the
browser loops them sample-accurately. Check it in a real browser with:

```sh
tools/build_web.sh && python3 tests/web_music_check.py build/web   # records the join, the crossfades, the volume
```

## Opening movie

**When it plays (12 November):** once, before the title screen, the first
time the game is opened on a device (`Main._ready`,
`Game.settings.seen_opening`), skippable; after that from the title's Watch
the Opening.

**Hold to skip (12 November, later, Gary's yes):** a tap no longer skips it.
The Skip button reads "Hold to skip" and fills with gold while it's held
(or E, A, a click held); a second's hold skips (`OpeningMovie.HOLD_SECS`).
In the apps the native player's own label does the same
(`is_skip_held`, `set_skip_progress` in `addons/native_video`; a player built
before this skips on a tap, as it did). Esc, Tab or Start still skip at once.
`tests/native_movie_test.tscn` and `tests/controls_test.tscn` check a tap
doesn't skip and a hold does. New Game no longer plays it: New Game opens on the snow
(`WhiteSky`). Before 12 November it played on every New Game.

Since 22 October the opening is Gary's one finished film: his animated clips,
Morrowen's narration, the music, the title and the words on screen all in the
picture. His master is 4K (3840x2160 at 60 fps, H.264, 3:14.6, 417 MB; since
23 October the joined cut of his three parts, "updated 4k opening movie"), and
the game carries it two ways:

- **At 4K, through the device's own player**, in the iPhone and Mac apps. The
  master is `opening_4k.mp4` on the repository's **films** release, the app
  workflows put it loose in the app bundle, and `OpeningMovie` plays it
  through the native video player (below) when both are there: AVPlayer over
  the game's view, decoded by the hardware, shown whole, with its own Skip.
- **As Ogg Theora**, `assets/movies/opening.ogv`: the same film at 1280x720
  and 30 fps (76.7 MB, Theora at 3000 kb/s with Vorbis sound, made from the
  master with ffmpeg, 23 October), which the phone link plays and the apps
  fall back to. It must stay under GitHub's 100 MB limit. To remake it:

  ```sh
  ffmpeg -i opening_4k.mp4 -vf "scale=1280:720:flags=lanczos,fps=30" -c:v libtheora -b:v 3000k -c:a libvorbis -q:a 5 assets/movies/opening.ogv
  ```

- **At 4K on the phone link, streamed** (24 October): through the browser's
  own video player (`scripts/ui/film_web.js`, put into the page by
  `tools/build_web.sh`; `WebVideoPlayer` drives it with the native player's
  API). Safari plays the HLS stream itself; other browsers through hls.js
  (`tools/web/hls.light.min.js`, Apache-2.0). The stream is on the site at
  `films/opening/`: `tools/make_hls.sh <master.mp4> <dir>` makes it (the 4K
  copied untouched, 1080p60 and 540p60 cut at the same keyframes, about 600
  MB), and `tools/publish_web.sh "<message>" --film opening <dir>` publishes
  the site with it (later publishes keep `films/` without uploading or
  downloading it, its sizes kept in `films/sizes.txt`; it refuses a site over
  980 MB, GitHub Pages' limit is 1 GB). The web build's
  Theora fallback, for a browser that can't stream, is a 360p copy
  (`build/opening_360.ogv`, made by `build_web.sh`; the apps keep the 720p
  one). With the opening's streams the site is about 950 MB: **there's no
  room on GitHub Pages for another 4K film**, so the story films will need
  somewhere else to stream from on the phone link (the apps carry them from
  the films release as they do the opening). `build/` has a `.gdignore`
  (`build_web.sh` makes it), so nothing put there goes into a pack: until 24
  October the opening's two spare copies there added 133 MB to the main pack.

`OpeningMovie` plays either whole, with nothing of the engine's over it (no
subtitles, voice, music or title), shown whole: as big as fits the screen with
nothing cropped, centred, black either side on a wide phone (`cut_rect()`;
until 23 October it was enlarged to fill the phone's width and a fifth of its
height went off the top: "you can't see it all, some of it is off screen on
phone"). A tap shows Skip; Esc, Tab or a pad's Start skip at once, and E,
Space, Enter or A show Skip and skip on the second press. On the phone link
the Theora copy is the whole `movie` pack (the paintings, voice lines and theme
below stay out of the web build while the cut exists, or the pack would pass
GitHub's 100 MB limit); the apps keep both. Check the Theora copy with
`tests/movie_shot.tscn -- <dir> cut 0:20 1:30 3:04` (stills at those times;
it checks nothing of the engine's goes over it and that it runs to its end).
If it ever stutters on a phone, re-encoding the .ogv again is lossy: convert
from Gary's master instead.

### The native video player (iPhone and Mac)

Godot's own player only does Theora, and a 4K 60 fps Theora would neither fit
in git nor play on a phone, so the apps play Gary's masters through the
device's own player instead: `addons/native_video` is a small GDExtension,
`NativeVideoPlayer` (`src/native_video_player.h`, `.mm`: AVPlayer in a view
laid over the game's view, with a Skip label and a subtitle line of its own,
taps reported to `poll()` once a frame, `set_opacity`/`set_volume` for the
fade), built for macOS (universal) and iOS (arm64) with godot-cpp at API 4.7
by `.github/workflows/native-video.yml` on a Mac runner whenever its source
changes on `main` or a `wip/` branch (or from the Actions tab), and put on
the **native-video** release as `native-video.zip` with its sum. Nothing built
is committed: `tools/fetch_native.sh`, run by `iphone.yml` and `mac.yml`
before they import and export, downloads the libraries into
`addons/native_video/bin/` with the `.gdextension` beside them (copied from
`native_video.gdextension.in`: the file isn't live in the repository, so Godot
never complains of a missing library here or on the web), and every `.mp4` on
the **films** release into `addons/native_video/films/`, where the export
plugin (`films_export.gd`, enabled in `project.godot`) ships them loose in
the bundle: the bundle's root on an iPhone, `Contents/Resources` on a Mac.
Without either release the apps play the Theora copy, and nothing fails.

`OpeningMovie` asks for the player only where it exists
(`ClassDB.class_exists("NativeVideoPlayer")`) and the film is in the bundle
(`find_file("opening_4k.mp4")`), gives it up to 8 s to read the file, and
falls back to the Theora copy if it can't be opened or read (a failure in the
middle of the film ends the movie instead). While it plays the engine's own
Skip button is under the native view, so a tap shows the player's own Skip
and the next tap on it skips; the keys still work, since the Mac view passes
them on. The fade-out takes the native picture and its sound down with the
engine's black, and `stop()` clears the view. The phone's own player pauses
when the app is put away and goes on when it's back. All of this runs
headless against a stand-in player, since the real one exists only in the apps:

```sh
godot --headless --fixed-fps 30 res://tests/native_movie_test.tscn   # prefers it, tap/Skip, keys, fade, its end, the fallbacks
```

**Putting a film on the films release** (midnight and dawn, when Gary makes
them in 4K): on a `wip/` branch, commit it to `incoming/films/` as
`<name>.mp4.part0`, `.part1`... (`split -b 90m <name>.mp4 <name>.mp4.part`)
with `<name>.mp4.sha256` beside them, push, and `.github/workflows/films.yml`
joins the parts, checks the sum and uploads `<name>.mp4` (its tag stays on
`main`); then delete the parts from the branch and keep that commit out of
`main`'s history (GitHub takes no file over 100 MB, and 400 MB of film would
be in every clone for good). The opening went up this way on 23 October.
Not yet seen on a real iPhone or Mac: the first build with it should be
watched from the title to the attic (`docs/iphone.md`). A simulator build
has no library and plays the Theora copy.

Without the file, the engine plays the movie shot by shot
(`tests/movie_shot.tscn` without `cut` checks that path, whether or not the
cut exists): `scripts/story/opening_movie.gd` follows the "Opening movie"
table of the Master Script v3: 21 shots in 2:24, cut in time with
`opening_theme` (the title rises at 2:14.5 to meet its last chord). Morrowen
narrates fifteen lines (`assets/audio/vo/`); shot 10 is music only. Each line
starts `vo_at` seconds after its shot's cut, and its subtitle is the words as
recorded. Some lines are longer than their shots, so they run on past the cut and
the next one follows a breath later, still inside its own shot (09b runs straight
on from 09a, on the cut to the card); none overlaps another, and all end before
the title. Two effects follow her words, timed in seconds into the line: shot
13's white streak sets off on "over a village" and lands on Ashford on "anyway",
just before the cut (`streak`), and the eighth light round the Throne ignites on
"marked" (`white_word`).

The lines are made from Gary's recordings, kept as he sent them in
`assets/audio/source/vo/` with his line sheet and voice notes. `tools/vo_master.py`
trims each to its words, levels it (about -16 LUFS, peaks under -1 dBTP) and
writes the game's Ogg files. After a line is re-recorded, run it again, then the
check, and move the `vo_at`s if it reports a problem:

```sh
python3 tools/vo_master.py assets/audio/source/vo             # -> assets/audio/vo/vo_<n>.ogg
godot --headless --fixed-fps 20 res://tests/movie_shot.tscn   # every line against the shots, and the checks
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 20 \
    res://tests/movie_shot.tscn -- /tmp/movie 2:05.6 2:07.7   # plus stills: half a second into each line, and at these times
```

Each shot plays its painting with a slow camera move, or a video clip where one
exists. To add clips made with an image-to-video tool, name them after their
shots (`shot_08.mp4`) and run:

```sh
python3 tools/movie_clips.py <folder of clips>     # -> assets/movies/shots/<shot>.ogv, trimmed to each shot
```

### Summon videos (Gary's clips in a duel)

Since 23 October (Gary: "a video that plays when you summon; the first time a
longer one, after that a brief one, or a toggle") a card's own clip plays when
it's summoned or called (`scripts/duel_ui/summon_video.gd`, from
`DuelScreen.fx_summon` and `fx_call`): `assets/movies/summons/<card id>_full.ogv`
(8 to 12 s) and `<card id>_short.ogv` (2 to 3 s), Theora for the phone link and
the editor, made with the ffmpeg line above; the apps also carry his masters
as `<card id>_full.mp4` / `_short.mp4` from the "films" release
(`tools/fetch_native.sh` fetches every .mp4 there, the export plugin ships
them) and play those through the native player. The first time a card is
summoned in a save its full clip plays, every time after the short one
(`Game.v2.summon_seen`); Options and the duel's Menu set "Summon videos:
Full / Short / Off" (`Game.settings.summon_videos`); a tap skips; the music
dips under it (`Music.duck`); the landing effects follow it. A card with no
clip keeps the drawn `SummonCine`. On the web each card's clips are their own
pack (`tools/web_packs.py` makes `summon_<id>` for every card with clips),
fetched the first time that card is summoned, with a loading bar that can be
skipped. `docs/script/summon_clips.md` lists the cards to make, lengths and
what each should show (the four Demigod Summons first, then every starter
Totem). `godot --headless res://tests/summon_video_test.tscn` checks the rule.

The first clip came on 12 November, Orlanthe's (`orlanthe_full.ogv`, 10 s;
`orlanthe_short.ogv`, 2.9 s cut from it); his master and the short cut
from it are on the "films" release as `orlanthe_full.mp4` and
`orlanthe_short.mp4` (through `wip/orlanthe-clip`, as the films go), so the
apps play those natively. A clip with its own sound plays without its stinger (`fx_summon`), and a
filmed duel (`spec.film`) plays no clips.

## Story films: the Prologue's cutscenes as Gary's own films

Since 23 October a stretch of a 3D cutscene can play as one of Gary's own
films instead, as the finished opening replaced its shot-by-shot version
(Gary: "the cut scene after all the lanterns go up: can we make a proper
movie from that like we did for the opening movie?"; 24 October, v7: the
cutscenes as videos built round one hero, Player A). Master Script v7 has
seven, in the Still to Make doc's "Films for Player A" tab:

| film | where | in place of |
|---|---|---|
| `midnight` | the bell to Bram's answer to the player's choice (Gary's film, in parts; part 3, the lanterns to the cart, still to make) | `Ashford._midnight_3d` up to the lanterns (`_midnight_to_answer`); the 3D plays on from the lanterns until part 3 comes |
| `white_light` | after the cart, to black | `Ashford._the_white_light` |
| `herald` | dawn, to Bram stepping between | `Ashford._herald_3d` |
| `reckoning` | Krell's arrival to her stakes | `AshfordNight._krell_arrives` |
| `tams_hand` | Tam's duel, his fall, Nell, Krell's orders | `AshfordNight._tam_falls` and her two lines |
| `no_roof` | the wide shot from the ridge | `AshfordNight._restraint` |
| `ridge` | the Thornwood's last ridge, Solhaven below | `Thornwood._ridge`'s 3D |
| `white_sky_duel` | Bram's duel in the Night of the White Sky (8 November: Gary's choice to film it himself; 16 shots, no Player A) | `WhiteSky._duel`'s filmed 3D duel (`WhiteSky._duel_film`) |

What the player does stays in the game between them (the cart heave, the
tunnel, the look back, the conversations). `scripts/story/story_film.gd`
(`StoryFilm`) holds each film as its steps (`FILMS`): shots with their
length, what's seen (Gary's brief, and the animatic's card), whether Player
A is in it, and the lines said over them at their moments (the 3D scene's
own lines, word for word); between them what a film can't carry on its own
(Bram's midnight question, the music cues). A film plays, best first: Gary's
4K film `<film>_4k.mp4` through the device's own player (the apps: from the
films release, as the opening; the phone link: streamed from `films/<film>/`
if the site has it, `films/sizes.txt` saying so), its lines as the player's
own subtitles and the choice pausing it with the picture stepped aside for
the game's buttons; else the whole cut `assets/movies/<film>.ogv`; else its
shots (`assets/movies/<film>/<shot>.ogv`, or a painting
`assets/art/movie/<film>/<shot>.png`). Each scene asks `StoryFilm.available`
first and plays its 3D when the film isn't there, or when `StoryFilm.play`
says it couldn't play (`"played": false`); after a film the scene sets the
world as its 3D would have left it (`_midnight_film`, `_white_light_film`,
`_herald_film`, `_krell_film`, `_tam_film`), so any mix of films and 3D
plays on. `-- --story-films` forces every film on, as animatic cards.
When a film comes in, its shot lengths in `FILMS` are set to match it, so
its lines land at their moments. On the phone link each film's Theora copy
would be its own pack (`tools/web_packs.py`), built only once it has
something in it; GitHub Pages has no room left for more 4K streams (the
opening's take 632 MB of its 1 GB). Gary's step-by-step, with every film's
shots, where each line falls and which shots show Player A, is
`docs/script/films_plan.md` (made from `FILMS`).

**Films in parts (midnight, 5 November).** Gary made Midnight in pieces cut
at the player's choice, so a film in `FILMS` can be a list of `"parts"`
instead of `"steps"`. Midnight's are: part 1 (`midnight_1`, 34.08 s: the
bell to Bram's "Wonder who'll be sitting up there tomorrow."; shots
mid_01 to mid_06, their lengths his film's own cuts, each line set where
it's spoken); the choice (`"hold": "midnight_choice"`,
`"music": "midnight_choice"`); Bram's answer for the pick
(`"file": {0: "midnight_2a", 1: "midnight_2b"}, "by": "mid_choice"`, 3.42 s,
shot mid_07, `"keep_music": true`); and part 3 (`midnight_3`, mid_08 to
mid_15, `"optional": true`, not made yet). Each part plays by the usual
ladder (`<part>_4k.mp4` through the device's player, then
`assets/movies/<part>.ogv`, then its shots; a later part with none of them
plays its animatic so the story still goes on), on one native player for
the whole film. A part's last frame stays up when it ends: the device's
player pauses on it, the Theora player's picture is copied into a
`TextureRect` (`_freeze_frame`). At the choice the game shows Gary's own
last frame (`assets/art/movie/midnight/midnight_choice.jpg`, his PNG at
1280x720) and only then hides the native player, so nothing changes on
screen; the menu music starts the moment part 1 ends and loops for as long
as the player takes; the game's own choice buttons come up as everywhere
else (`CineOverlay.choose`: tap, keys, pad). On the pick, 2A or 2B opens on
the same player hidden and is shown only once its first picture is there
(Theora: the held frame stays over it until its first frame is drawn), so
it cuts straight in with no black; the music plays on at the same place
(`"keep_music"`), and the parts' own voices are in the film (`"voiced"`:
no recordings are played over them). Part 3 isn't there, so the film stops
before it: `StoryFilm.play` returns `"stopped_at": "midnight_3"` and
`"film"`, the film still up on 2A/2B's last frame; `Ashford._midnight_film`
then runs `_midnight_3d(w, "lanterns", r)`, which stages the green as the
3D has it at Bram's answer (`_at_the_lanterns`: the Lantern lit and
settled, Tam and Nell dancing, the player on their mark), puts the camera
on the lanterns shot, and lets the film go (`StoryFilm.let_go`, a 0.4 s
dissolve from the film's last frame into the 3D as the lanterns start to
rise); from there it is the 3D as before (the wind stops, "Bram. Is it
meant to do that?", the tear, the carts, the run, the cart). The menu
music carries on under the lanterns and stops where the 3D's own music
stops (`Music.stop(3.0)` as they freeze). When part 3 comes it plays after
2A/2B with no code change, and fades the menu music out over its first
second. On the phone link the parts' Theora copies go in the film's pack
(`tools/web_packs.py`: `assets/movies/<film>_*.ogv`), and the held frames
(`assets/art/movie/<film>/<film>_*`) stay in the main pack, since the
streamed film fetches no pack. (`MOVIE_FALLBACK` there now names the
opening's paintings as `assets/art/movie/shot_*`: its old
`assets/art/movie/*` also swept every story film's paintings and held
frames out of the web build once `opening.ogv` existed.)

**The films release** now has `midnight_1_4k.mp4`, `midnight_2a_4k.mp4`
and `midnight_2b_4k.mp4` (Gary's 1280x720 files; the `_4k` is only the
name the native player looks for), each with its `.sha256`, published
through the work branch `wip/midnight-films` and the Films release
workflow (the session can't upload to a release directly; the branch's
second commit took the files off it again). **To add part 3:** put
`midnight_3_4k.mp4` (and its `.sha256`) on the films release the same way,
and its Theora copy at `assets/movies/midnight_3.ogv` (ffmpeg, libtheora
`-q:v 8`, 1280x720, Vorbis `-q:a 6`, 48 kHz); set mid_08 to mid_15's
lengths in `FILMS` to his cuts. Nothing else changes.

A Theora quirk found on the way: with no sound device (the container's
runs) the Theora player never says it has finished and runs on past its
end on its last frame; with one, its clock goes back to 0 the moment it
finishes. `StoryFilm._play_cut` now ends a cut by its own clock as well as
the player's word, and a shot's line clock counts a finished player as the
shot's end (before, a cut ending a moment before its shots' total waited
for ever).

```sh
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 640x360 \
    --fixed-fps 4 --path . res://tests/midnight_parts_test.tscn -- /tmp/mid 0 every=4 wait=3 after=6
godot --headless --fixed-fps 4 --path . res://tests/midnight_parts_test.tscn -- /tmp/mid 1 every=0   # quick, no stills
```
(`tests/midnight_parts_test`: the Theora way through part 1, the held frame
and buttons with the music, the pick, 2A or 2B, and into the 3D at the
lanterns; measures every frame's brightness at the three joins and fails
on a black frame; stills every `every` frames. About 10 minutes rendered.)

```sh
python3 tools/movie_clips.py <folder of clips> --film midnight    # -> assets/movies/midnight/<shot>.ogv
godot --headless --fixed-fps 10 res://tests/film_test.tscn -- /tmp/film midnight only 0 --story-films   # the films as animatic cards
godot --headless --fixed-fps 30 --path . res://tests/story_film_test.tscn   # the 4K path, with a stand-in player
```

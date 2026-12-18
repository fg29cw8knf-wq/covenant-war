# The Covenant War: build check of the evening review's top five (18 December 2026)

**What this is.** A check of what was built for Gary's "Critics top changes - yes to all of them. - questions 1 hound 2 b 3 yes 4 yes" (09:47). These are the evening review's 6, 8, 11, 3 and 4 (`2026-12-17-evening.md`). It covers:
- whether each landed in the game, the script and the README;
- what else broke;
- the glitches (G1 to G13), to be fixed without asking;
- new suggestions (1 to 4), numbered from 1 again.

The evening review's still-waiting items (1, 2, 5, 7, 9, 10, 12, 13) aren't repeated, except where this build changes them (7 and 12, in section 4).

**The runs.**
- `/tmp/h33`: the full play-through, build c160abd plus this morning's working tree. 14 parts, all passed, 0 errors. Rates: Tam 81%, Nell 83%, Hob 82%, the rematch 82%, 1,500 games each.
- `/tmp/h38`: the Thornwood and Dask's duel again, after the road's route-finding (`World.move_guide`). Both passed.

**The stills.**
- The stall: `/tmp/h28/runs/stills_stall` (31).
- The apron: `/tmp/h36/runs/stills_apron` (15).
- The road: `/tmp/h37/runs/stills_road` (11).
- I looked at every one on contact sheets, and about ten at full size.
- I didn't judge the road from h34 and h36. Their road stills are the same frames, byte for byte: both were drawn before the camera change.

**Judged from.**
- The records and logs above.
- The working tree's diff: `ashford.gd`, `ashford_day.gd`, `ashford_night.gd`, `thornwood.gd`, `thornwood_set.gd`, `world.gd`, `figure_3d.gd`, `ashford_village.gd`, `duel_game.gd`, `friendly_sim.gd`.
- The README's new top section, `v7_prologue.md`, `v8_return_to_ashford.md` and `decisions.md`.

**Not seen.**
- **Bram in the coat at Dusk, on the hill, in the shelter and on the Sun Court road.** No `stills_that_day` or `stills_look_back` were drawn with the coat. The road stills show him in it (`road_008`, `road_011`), and it reads well: a long, worn traveller's coat.
- **The crowns memory's hand,** where the same coat's cuff may now rhyme (see 2.2).
- **Sound.**

---

## 1. The verdict

**All five landed in the code, and three landed on screen as meant.**

- **Tam's game is now decided by Tam.** His Hound holds on in 53% of 1,500 games, against one in fifteen before. Most of the player's losses come to blows (167 of 281). The player still wins 81%, in about nine turns. When Bram's memory offers Won't Let Go, the player has now usually seen it work.
- **Mr Hendry, B,** is right as text. It also makes him something better than an innocent: a careful player sees the clerk who was "to be over the pass by dark" still on the green under the lit lanterns, and has a suspect for how Ironvault knew. The return clears him: "I was gone before the bell." Keep that open until then.
- **The stall is served from its own counter.** `stall_009` is the warmest frame of the festival: the striped awning overhead, lit cottages, a villager across the counter, "Two, Sprout. One's for the bailiffs, if they've the nerve."

**Two landed in the code but not yet in the picture.**
- **The apron and the coat.** Bram faces away from the peg (`apron_009`). The coat on the peg is a flat brown slab. The hung apron is a red box shape that isn't the apron he wore all day. And the player never sees the coat on him before the fade.
  - The idea is better than I knew when I asked for it. `bram_coat` is the coat from the White Sky (`white_sky.gd` dresses him in it): the coat he carried the child out in, as Morrowen, the hero and Nell have each said. So That Day's beat pays off the opening.
  - It has to be seen.
- **The road** is a real walk now: 27 seconds in h38, against 3 before, at a walk, by the bank and up the thorn road. But:
  - along the bank the camera is high, the river isn't in the picture and Bram is ahead, out of it;
  - up the thorn road it goes through the boughs twice;
  - the prints' shot has a black bough over a third of it.

**Two smaller problems at the stall.** The child who asks "Is Tam dancing?" can't be seen. Maudie's last two lines are said off frame, then from behind.

### The panel's scores (the Prologue overall)

| | Evening | Now | Why |
|---|---|---|---|
| Newcomer | 9 | **9** | I walked to the prints myself for half a minute, and it felt like morning after a bad night. But I was looking down at dark grass, and I never saw the river or Bram ahead of me. |
| Duellist | 9 | **9.5** | Tam beats me with his Hound now, and her skill is something I've watched work before I'm offered it. My Life is 40 in his game and 70 in Nell's, which is odd but said on the banner. |
| RPG story fan | 9.5 | **9.5** | The coat off the peg is the coat from the snow. That's the best idea of the build, and I didn't get to see it on him. |
| Reviewer | 9 | **9** | The stall shot is the frame I'd put in the review. The apron close-up, a red box on a brick wall, is the frame I'd knock. |
| Script editor | 9.5 | **9.5** | No new lines. "I was gone before the bell." makes Hendry's return true, and the bell is planted ("The chapel bell counts twelve"). |

### Is it perfect to them?

- **Newcomer: no.** The one thing: the bank walk framed so the river and Bram are in it (G7).
- **Duellist: yes,** for this build's part. Tam's game is what it was meant to be.
- **RPG story fan: no.** The one thing: Bram seen in the coat before the fade (1).
- **Reviewer: no.** The one thing: an apron that looks like his apron (2).
- **Script editor: yes,** for this build's part.

### The five changes that matter most

1. **1.** One medium shot of Bram in the old coat, settling its collar in the lamplight, before That Day fades: the coat from the White Sky, seen.
2. **G1 to G3.** Everyone who speaks at the stall is seen: the child, a clear counter between the hero and the customer, and Maudie's face for "Go on. I'll mind it."
3. **G7 and G8.** The road's camera: low on the river side along the bank, with Bram in frame, and clear of the boughs up the thorn road and at the prints.
4. **2.** An apron on the peg that matches the one on Bram's model (your model, or his own apron's look in code, seen wider).
5. **3.** The serving shot keeps the reel in it, so "Is Tam dancing? Tam can't dance." is said with Tam dancing behind the child.

---

## 2. Part by part (what changed)

### 2.1 Tam's friendly game (the evening's 6)

*What's working.*
- **The count.** `friendly_sim` on h33, 1,500 games:
  - the player wins 81%, with a median of 9 turns;
  - the Hound's Won't Let Go fires in 53%;
  - the player's losses: 167 to blows, 114 to the clock;
  - the player's wins: 1,147 to blows, 72 to the clock.

  That's what the evening asked for: she holds on in about half his games, and most losses come to blows.
- **In the play-through, she does her job and Tam says so.** "There she is. Told you to mind her." / "Told you. She doesn't let go." / "Steady, girl. Back you come." Three barks, one game, each about her.
- **The banner:** "Tam starts on 55 Life to your 40." It's honest, and it's on its own line.
- **Her lower Health is already in the story.** At the wheel Tam says "Not enough on her own. Not since the Shards went bad." A 50-Health Hound is a dog off her best. (On the field the card shows what she has left, so nothing on screen contradicts it.)
- **The script and the ladder test agree:** `v7_prologue.md` has "55 Life to the player's 40"; `ladder_test` checks 55, 40 and the Hound's 50.

*What's not working.*
- **Nothing in play.** The papers disagree on the numbers (G12).
- **A note for the duellist.** The player's Life is 10 against Corin, 40 against Tam, 70 against Nell and Hob, and 40 in the rematch. Every banner says so, and story modes in the genre do this. I'd leave it.

*Perfect to them?*
- Newcomer: yes.
- Duellist: yes.
- RPG story fan: yes.
- Reviewer: yes.
- Script editor: yes.

### 2.2 That Day's end: the apron and the coat (the evening's 8)

*What's working.*
- **Where it sits.** It comes after the basket: "Nobody saw anybody. Understand?", then Hob's card, then Bram goes to the peg. The village has just quietly taken his side, and he takes off the innkeeper. No line. Right.
- **Who he's dressed as from then on.** `Figure3D.bram_in_coat()` covers the hill, the Thornwood (`road_008`, `road_011`: a long, worn coat, right for a road and a Sun Court) and later chapters. A save picked up at the Reckoning starts him in it, and the pegs show the right one.
- **What it pays.** The coat is `bram_coat`: the White Sky's coat and the crowns memory's.
  - "He walked out of the Shardlands with the child in his coat" (Morrowen).
  - "carried me home inside his coat" (the hero).
  - "He walked in off the Shards with you tucked inside his coat" (Nell).
  - Then "Innkeeping was a coat I put on."

  Four lines. Twenty minutes later the coat itself comes off a peg in the cellar. In the Prologue, only the white card is set up better.
- **No stop at the change.** The coat figure is made behind the black before "That day". (The black before "Dusk" is longer than it was, 1.39 s against 0.52 in h22, but it's behind black and nobody sees it.)

*What's not working (the stills, `/tmp/h36/runs/stills_apron`).*
- **It opens on two headless bodies.** In `apron_007` and `apron_008` the cellar shot cuts both Bram and the hero off at the neck, either side of a barrel with a lantern (G4).
- **Bram faces the camera, his back to the peg** (`apron_009`), so he reaches behind himself to hang it (G5).
- **The coat on the far peg is a flat dark-brown slab** with stepped edges beside his shoulder. It reads as a board, not a coat (G6).
- **The close-up** (`apron_013`, `apron_015`) is a red-brown bib-and-skirt of boxes with a black square pocket. It reads as an apron at a stretch, more like a red bag. It's redder and plainer than the apron on Bram's model, which has a belt and a buckle (2).
- **The coat is never seen going on, or on him, in the cellar.** The swap happens behind the close-up, then the fade. The player's first sight of him in it is at Dusk, in the dark, while Krell rides in. The payoff is the coat, and the coat isn't shown (1).

*Perfect to them?*
- Newcomer: yes. They won't miss what they weren't shown.
- Duellist: yes.
- RPG story fan: no (1).
- Reviewer: no (2).
- Script editor: yes. No line was right.

*What would have made it better.*

**1. The coat seen on him.** *Code only.* After the close-up on the apron (1.8 s), cut to a medium shot:
- Bram in the old coat, turning up its collar (or shrugging it straight on his shoulders), the lamp low on him.
- The hero at the edge of the frame, looking at it.
- Hold about 2 s, then the fade.

No line. Why: the player saw this coat in the snow twenty minutes ago, with a child inside it. One clear look at him in it is enough for them to connect the two. Two things to check:
- If the crowns memory at Dusk shows the young hand's cuff, it's the same coat's cuff five minutes later. Check it shows.
- Keep "Innkeeping was a coat I put on." exactly where it is.

**2. An apron that's his apron.** *Your model (best), or code.*
- **(a)** A small model of the leather apron Bram wears (`bram.glb`'s, belt and buckle and pocket), hung by its neck strap.
- **(b)** In code: the prop takes its colour and grain from the apron region of `bram_atlas.png`, not a red-brown leather shader. And the shot moves wider and to the side, so the apron is read with his hand leaving the strap, not studied at a metre and a half.

Why: if the hung apron doesn't match the one he wore all day, the player doesn't know it's his. The shot exists to say "that was the innkeeper".

### 2.3 The stall served from its counter (the evening's 4)

*What's working.*
- **It reads as a stall now.** The stall is turned to face the green. The hero serves from behind the counter under the striped awning, and customers come across it from the green with the lit cottages behind them (`stall_009`, `stall_019`). The clap's wide shot (`stall_025`) shows the whole stall, apples and bread on the counter, the hero and Maudie behind it. That's the picture "Hold the stall." asks for.
- **The pacing is tighter.** Three customers, a copper and the clap in 1:24 (h22: 1:41), with a press for each.
- **Tam stands behind his own counter** in the evening, and the player talks to him across it. The talk now starts from as near as he can get, so the player doesn't stop short of it.

*What's not working.*
- **The child can't be seen** (`stall_015` to `stall_018`). "Is Tam dancing? Tam can't dance." and "(Hand her a loaf.)" play over a counter with nobody across it. She's behind the festival loaf and the hero's head. "Her" has no one on screen to point to (G1).
- **The festival loaf is in the middle of the counter,** between the hero and the customer. At this camera height every grown-up who comes seems to be holding it already: in `stall_009` the villager appears to hug a loaf the size of his chest while asking for two (G2).
- **Maudie's takeover.** "Go on. I'll mind it." is said with the hero in profile and no Maudie in the frame (`stall_027`). "And if you see my Corin, he's not too grand yet to carry a tray." is said over the back of her head (`stall_029` to `stall_031`). The serving camera is used again once she has taken his place (G3).
- **The reel is hardly in the serving shot.** The dancers are at its left edge, half behind the awning post. Tam can't be seen in any serving still, so the child's question gets no picture (3).

*Perfect to them?*
- Newcomer: nearly (G1).
- Duellist: yes.
- RPG story fan: yes.
- Reviewer: nearly (G2, 3).
- Script editor: nearly (G3). Maudie's two best lines need her face.

*What would have made it better.*

**3. The reel in the serving shot, and Tam behind the child.** *Code only.*
- The customer's spot moves a step to the right of the counter's middle, so the reel's lanterns and dancers show over the counter between them.
- For the child's line, frame her (she's a head shorter) with Tam and Nell dancing behind her. Use the second camera, over the other shoulder (`_serve_cams[1]`), or a lower one.

The joke is "Tam can't dance" said over Tam dancing.

### 2.4 Mr Hendry stayed for the lighting (the evening's 3, B)

*What's working.*
- **The return draft:** "Unsworn. (beat) I was gone before the bell. I want you to know that. (beat) I've had no instructions about you."
  - "The bell" is midnight's: the bell is planted ("Midnight. The chapel bell counts twelve, and all of Ashford counts with it.").
  - It keeps him clear of the card, which came after the bell.
- **The master script and the decisions** say he stayed against his orders. The draft notes Ellen still lives behind the grey door ("3 yes").
- **In the game, nothing needs to change.** His afternoon line "I'm to count by daylight and be over the pass by dark." is his orders, and the player then sees him break them: "Happy Lantern Night." / "I mean it." under the lit lanterns at 13:18.

  That makes him a fair suspect until the return. Don't add anything that explains him sooner.

*What's not working.* Only papers: code comments still say he's over the pass by dark (G10).

*Perfect to them?* Yes, all five.

### 2.5 The Thornwood road (the evening's 11)

*What's working.*
- **It's a walk.**
  - h38: "Follow Bram up the road." at 5:13, the prints at 5:40. That's 27 seconds, against 3 at the bot's run before.
  - The player walks at Bram's pace, not his jog, with the walk animation, on the ground (G2 of the evening, mended).
  - A tap ahead now follows Bram's way, along the bank and up the thorn road. It doesn't cut through the wood.
- **The thorn road's first shot is good** (`road_008`). The camera is low behind the hero, the trunks in rows either side, Bram's back far ahead in the light. It's the picture the walk was for.
- **Bram is in the coat** on the road (`road_008`, `road_011`).

*What's not working (`/tmp/h37/runs/stills_road`).*
- **Along the bank** (`road_001` to `road_007`, most of the walk):
  - The camera is about eight metres up, looking down at the hero on a dirt path in dark grass.
  - The river, the reason for the bank, isn't in any of them.
  - Bram, 6.5 m ahead, is out of the frame until a dark shape at its top edge in `road_006`.
  - It's the README's picture ("the two of them on the bank path") with neither the river nor Bram in it (G7).
- **Up the thorn road** (`road_009`, `road_010`):
  - The camera passes through a bough: in 009 the hero is a pair of legs under leaves; in 010 leaves cross the top third.
  - The prints' shot (`road_011`, letterboxed, "Bram." as he turns back) has a black near-bough over the right third of the frame (G8).

*Perfect to them?*
- Newcomer: nearly (G7). A slow walk over dark grass on a phone can read as "nothing's happening". Put the river and Bram in it and it reads as a morning.
- Duellist: yes.
- RPG story fan: yes.
- Reviewer: nearly (G7, G8).
- Script editor: yes. The silence is right. Don't add a line.

---

## 3. Across the Prologue (what changed)

### Pacing

| Part | Evening (h22) | Now (h33) | Note |
|---|---|---|---|
| The day | 22:26; 199 lines (2,564 words); 45 choices | 21:34; 199 (2,564); 45 | The stall is 17 s quicker. |
| Lantern Night | 15:02; 89 (1,317); 7 | 15:06; 89 (1,317); 7 | The apron: about 10 s, no line, before "Dusk". |
| The Thornwood | 7:46; 59 (775); 3 | 8:01 (h38: 8:11); 59 (775); 3 | The road: 22 to 27 s of walking, against 3. |

- **The longest stretch without the player acting** is still the last press That Day to "Follow Bram through the tunnel": 10:35 to 13:25, 2:50 (2:47 before: the apron's few seconds). It's right where it is: it's the Reckoning.
- **The Thornwood's half-minute walk now breaks** its five minutes of talk and two duels in the right place, between the shelter and Dask.

### Teaching

Nothing new taught, and nothing used before it's taught. The Won't Let Go box now follows a game where the player has usually seen it (2.1).

### Characters

- **Bram's dress now follows Bram's story**, in the code. On screen it waits on 1.
- **Hendry is better as a suspect than as a cleared man.** The return clears him.
- **No new lines this build.** Every voice is as it was.

### Mysteries planted and paid (the rows that moved)

| Planted | Paid? |
|---|---|
| "Innkeeping was a coat I put on." | **Paid in the code** at That Day's end. To be paid on screen (1). |
| The coat he carried the child in (Morrowen, the hero, Nell) | **Newly linked:** it's the coat on the peg. Seen on him: 1. |
| Hendry "over the pass by dark" | **Now a plant.** He stayed. The return: "I was gone before the bell." |
| How Ironvault knew | Open. Hendry is now a fair suspect, cleared in the return. |
| Ellen behind the grey door | "Still lives there" (Gary). How she's seen: the evening's 9, waiting. |
| Tam's Hound, "Not enough on her own" | Now also her Health in his game. |

### Consistency

- **The master script.** The stall's body still has "behind the loaf table where Tam stood" and "comes round the table". That Day's body has no apron. Both are only in the change list (G9).
- **The README's numbers** for Tam disagree with the code's and with this run's (G12).
- **The code comments** on Hendry contradict B (G10).
- **The friendly sim's measure changed.** It now tells a clock loss by its last blow, not by "both decks out". So the evening's Nell figures (0 of 256 losses to blows) and today's (111 of 242) aren't comparable.
  - Her line "There. Now you know what a long life's for." is still right. Her games are still the long ones (a median of 18 turns), and it was protected for that.
  - But say which measure is used in the README, so nobody reads a change into it.

### Tone

Unchanged: adult, warm, dry. The stall at night is the warmest image in the game, and the apron is the quietest beat. Nothing near 18+.

### Gary's rules

- **Instructions in brackets:** kept.
- **Bram's past held back:** kept. A coat, no word.
- **The love unsaid:** untouched.
- **The Great Lantern dark in living memory:** kept.

---

## 4. Since the evening review

| No. | What | Landed? |
|---|---|---|
| 6 | Tam wins by his Hound | **Yes.** 53% hold on; 167 of 281 losses to blows; 81%. |
| 8 | Bram's old coat from That Day | **In the code, yes. On screen, half.** The apron goes on its peg; the coat is never seen on him in the cellar, and both props read badly (1, 2, G4 to G6). |
| 11 | The Thornwood road | **The walk, yes** (27 s, at a walk, Bram's way). **The picture, not yet:** no river on the bank, the boughs up the road (G7, G8). |
| 3 | Hendry, B | **Yes**, in the draft, the master script and the decisions. Only code comments lag (G10). |
| 4 | Tam's stall from its counter | **Yes,** and it's the best frame of the festival. The child, the loaf's place and Maudie's last lines need staging (G1 to G3). |

**Changed by this build:**
- **The evening's 7 (Tam's line for a clock win)** matters less now. Two of his wins in five come on the clock (114 of 281), against four in five before. "Forty years of mornings with that hound" now fits most of them. Still worth it if you like the line; it's no longer urgent.
- **The evening's 12 (the master script's bodies)** has two more entries waiting: the counter and the apron (G9).

**Better.**
- Tam's game.
- The stall.
- The road is walked.
- Hendry is now a mystery for a careful player, not a contradiction.

**Worse.** Nothing that worked is broken. The road's new bank camera shows less than the old one meant to.

**Still open.**
- **Yours:** Nell's secret. The name on the stake's later pay-offs. Ned's fiddle clip.
- **The evening's 1, 2, 5, 7, 9, 10, 12 and 13.**

---

## 5. Glitches (fixed without asking)

**G1. The child at the stall is hidden.**
- "Is Tam dancing? Tam can't dance." and "(Hand her a loaf.)" play to an empty counter (`stall_015` to `stall_018`). She's behind the festival loaf and the hero's head.
- Fix: stand her at the counter's open end, or shoot her line from the second, lower camera.

**G2. The festival loaf hides the customers.**
- The loaf and its board sit in the middle of the counter, between the hero and whoever has come. In the serving shot every customer seems to be holding it (`stall_009`).
- Fix: move the board to the counter's left half, by the jars, and keep the gap over the counter clear.

**G3. Maudie's last two lines at the stall: she's off frame, then has her back to us.**
- "Go on. I'll mind it." (`stall_027`, no Maudie). "And if you see my Corin..." (`stall_029` to `stall_031`, the back of her head).
- The serving camera (`_serve_cams[0]`) is reused once she's in the hero's place.
- Fix: use the green-side camera (`_serve_cams[3]`) for her takeover, so her face and the stall are in it.

**G4. The apron shot opens on two headless bodies** (`apron_007`, `apron_008`).
- The cellar camera (`APRON_CAM`, 1.55 m up) is too close and too low while Bram walks to the wall.
- Fix: start it once he's at the peg, or set it back and higher.

**G5. Bram faces away from the peg as he hangs the apron** (`apron_009`).
- `_apron_off` looks him at `Vector3(stand.x, stand.y, peg.z + 1.0)`: a world-space step "into the wall" in a cellar that's turned round, so it points into the room.
- Fix: look at the peg itself, or at `root.to_global(PEG_APRON + Vector3(0, 0, 1.0))`.

**G6. The coat on its peg is a flat dark slab with stepped edges** (`apron_009`).
- Either give it a coat's shape (collar, shoulders, sleeves hanging forward, a slanted hem, the same brown as `bram_coat`), or keep the far peg out of the shot until the coat is on him.
- If it stays in shot, it should be seen on its peg once before That Day, in the morning's barrel shot, so its going is noticed.

**G7. Along the bank, the road's camera shows neither the river nor Bram** (`road_001` to `road_007`).
- The README's picture is "the two of them on the bank path, the river in front".
- Fix: bring the camera down to about 2.5 to 3 m on the water side, looking along the bank in the direction of the walk. The river then runs down one side of the frame and Bram's back is ahead in it. A longer lens helps.

**G8. Up the thorn road the camera passes through boughs** (`road_009`, `road_010`), **and the prints' shot has a black bough over its right third** (`road_011`).
- Fix: keep the low follow camera's path clear of foliage as well as trunks (the set already clears the road's oaks below z 33; the canopies reach over it). Move the prints' film camera (`r + (1.8, 1.4, 4.0)`) out of the bough, or clear that bough.

**G9. The master script's bodies lag the two new beats.**
- "Nell's dance, the stall and the clap" still has "behind the loaf table where Tam stood" and "Maudie comes round the table".
- "P3b · That Day" has no apron.
- Put the counter and the apron (no line) in the bodies. They're built and Gary said yes.

**G10. Code comments still say Mr Hendry is "over the pass by dark":**
- `ashford.gd`, above `HENDRY`;
- `ashford_day.gd`, above `hendry_goes`;
- `ashford_p1.gd`, where it's called.

`HENDRY_GOES` is still described "as the third lantern's lit". With "2 b" he stayed. Comments only.

**G11. `world.gd`: a comment moved onto the wrong variable.**
- `var pace := 1.0` carries `_follows_ground`'s old comment ("the area's FOLLOW_GROUND: the player walks on its height()").
- `_follows_ground` has lost its comment.

**G12. Tam's numbers disagree.**

| Where | Win rate | Losses to blows |
|---|---|---|
| README | 82% | 145 of 266 |
| The code's comment in `ashford.gd` | 81% of 600 | (none given) |
| This run, `rate_tam`, 1,500 games | 81% | 167 of 281 |

Use one set: h33's. Also say in the README that "to the clock" is now judged by the last blow.

**G13. Two stops in the picture, on the bot's machine.**
- **"Keep walking. Don't run.":** 0.25 s (+20 nodes, +70 objects, +35 resources), as Dask and his hound are built when they're needed. It was 0.14 s in h24, and is 0.24 to 0.25 s in h33 and h38. Build them behind the "Morning" black.
- **"The debt is settled. Search every building.":** four frames of 95, 150, 100 and 75 ms (0.42 s). The README says the hunters' planning shows as two short frames over Morrowen's drift. It's under Krell's line, and longer. Spread it over more frames, or start it behind the tunnel's black.

---

## 6. New voice lines this build needs

**None in the game.** Every change this build is a picture, a duel's numbers or a draft.

- The return's changed line, Mr Hendry, "Unsworn. *(beat)* I was gone before the bell. I want you to know that. *(beat)* I've had no instructions about you.", is recorded with the return chapter, not now. Direction when you do: "[quiet, wanting to be believed]".
- If you take the evening's 7 (still waiting), Tam's "Slow gets there, Sprout. Ask my wheel." is one recording.

| Who | Line now | Better line | Why |
|---|---|---|---|
| Mr Hendry (the return draft) | "Unsworn. *(beat)* I was gone before the bell. I want you to know that. *(beat)* I've had no instructions about you." | **Keep. Protect.** | True to what the player saw, and the bell is planted. |
| Maudie | "Go on. I'll mind it." / "And if you see my Corin, he's not too grand yet to carry a tray." | **Keep. Protect.** They need her face (G3). | |
| A villager / a child | "Two, Sprout. One's for the bailiffs, if they've the nerve." / "Is Tam dancing? Tam can't dance." | **Keep.** The child's needs the child, and Tam behind her (G1, 3). | |

---

## 7. Questions for Gary

1. **2, the apron on the peg.** Would you like to make a small model of Bram's leather apron (and, if you like, his coat hanging by its collar) for the cellar pegs? Or should it be done in code from his own apron's look, and shot wider? Your model would be better. The code version will do.

---

## 8. Every suggestion

1. Bram seen in the old coat before That Day fades: a medium shot, collar up, the lamp low, the hero at the edge of the frame. No line.
2. The apron on the peg matches his apron: your model, or his atlas's apron in code with a wider, side-on shot (question 1).
3. The serving shot keeps the reel in it: the customer a step right of centre, and the child's line framed with Tam and Nell dancing behind her.
4. In the README, say which measure `friendly_sim` now uses for a clock loss (the last blow), so the evening's Nell figures aren't read as a change.

**What needs you.**
- The answer to question 1 (and the apron model, if you'd rather make it).
- The evening's 7 recording, if you take it.

Everything else is code, text or the stills. Glitches G1 to G13 need nothing from you.

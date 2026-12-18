# The Covenant War: build check of Gary's "1-4 yes ... and yes to all the evening review suggestions" (18 December 2026, afternoon)

**What this is.** A check of what was built for Gary's "1-4 yes and well build model of the coat and yes to all the eveing review suggestions" (13:34). That's twelve things:
- this morning's build check 1 to 4 (`2026-12-18-build-check.md`);
- the evening review's 1, 2, 5, 7, 9, 10, 12 and 13 (`2026-12-17-evening.md`).

It covers whether each one landed in the game, the master script, the return draft and the voice lists, and what else broke. Glitches are G1 to G12, to be fixed without asking. New suggestions are numbered 1 to 5.

**The runs.**
- `/tmp/h44`: the full play-through, build 955c14d plus this afternoon's working tree. 14 parts, all passed, 0 errors. Rates: Tam 82%, Nell 82%, Hob 83%, the rematch 81%.
- Stills:
  - the names: `/tmp/h43/runs/stills_names` (10);
  - the stall: `/tmp/h43/runs/stills_stall` (31);
  - the apron and coat: `/tmp/h43/runs/stills_apron` (18, complete), against `/tmp/h42/runs/stills_apron` (an hour older);
  - the road: `/tmp/h39/runs/stills_road` (16).
- I looked at all of them on contact sheets, and about twenty at full size. `stall_024` (the hands not meeting) isn't counted, as asked.

**Judged from.**
- The record and logs above. The Lantern Night log, frame by frame, for the apron beat.
- The working tree's diff: `ashford.gd`, `ashford_day.gd`, `ashford_night.gd`, `ashford_p1.gd`, `thornwood_shelter.gd`, `duel_screen.gd`.
- The README's new top section, the master script (bodies and "Changes, 18 December 2026, afternoon"), the return draft, `vo_new_2026-12-18.md`, `vo_new_2026-12-17.md`, `vo_lines.md`/`.csv` and `decisions.md`.

**Not seen.**
- Tam taking Nell's hand (being redrawn).
- His letters coming up as the bar fills. The bot waited about nine seconds before holding, so no still is mid-hold.
- Bram's hand on the apron's strap. No still caught it.
- **The apron beat as the game plays it.** The stills test stands Bram up first; in the game he's on his knees (G2).
- The coat on its peg in the afternoon's barrel shot.
- Bram in the coat at Dusk, on the hill and in the shelter.
- Tam's clock line in play: the bot won his game.
- Sound.

---

## 1. The verdict

**Eight of the twelve landed as meant, and one (Tam taking Nell's hand) is being redrawn. The other three are all pictures, and each half landed: the coat, the apron and the stall. The one that matters most, the coat, is a good shot that needs four fixes.**

**What landed:**
- **The name cut fresh.** Pale "ROWAN" under the three dark "CORIN"s is the best-landed change. It reads at a glance (`names_008`, `names_010`), the hero steps out of its light, and "Somebody's cut the innkeeper's lad under Corin." now has a picture to point at.
- **Hendry's breath.** There are now two seconds between "Lucky inn." and his name, against one.
- **The child.** She has a face at last: red braids over the counter between a honey jar and the bread (`stall_015` to `017`).
- **Tam's clock line.** It's in, decided by the same measure as the simulation (the loser's last blow).
- **The shelter.** The hero stays on his knees 0.8 s longer (measured).
- **Ellen in the return.** She shakes a cloth over the step and says nothing. Right.
- **The papers.** The master script's bodies, the two new directions and the README's note about the clock measure are all done.

**The coat (this morning's 1 and 2).** The new collar shot (`apron_012` to `018`) is the best frame of That Day: the old man's face in lamplight, in the coat he carried the child home in, the hero's curls at the edge. But:
- **There's snow on the coat** (G1). It's baked into the texture of Gary's White Sky coat, so it's on his shoulders in a warm cellar, and on the road in a green wood (`road_016`).
- **In the game he goes to the peg on his knees, and pops up standing in the coat for a frame before the cut** (G2). The log shows it. The stills can't, because the test stands him up first.
- **His hands never reach his collar** (G3).
- **The cellar's lamp is a blown-out white box beside his head** (G4).

**The stall (this morning's 3).**
- **Half landed.** The village's reel is now over the counter in the serving shot.
- **The joke still has no picture.** In the child's shot, Tam and Nell are exactly where the awning's post and its lantern stand (G5). "Is Tam dancing? Tam can't dance." is said with Tam behind a post.

### The panel's scores (the Prologue overall)

| | This morning | Now | Why |
|---|---|---|---|
| Newcomer | 9 | **9** | I can read my own name from the green, and the little girl has a face. Then Bram puts on a coat with snow on it, indoors, and I wonder what I missed. |
| Duellist | 9.5 | **9.5** | If Tam beats me on the clock, his line is about his slow wheel, not a Hound that did nothing. A rival line that knows how I lost. |
| RPG story fan | 9.5 | **9.5** | I saw him in the coat at last, the one he carried me home in. I knew it was that coat because it still had the snow on it, twenty years later. |
| Reviewer | 9 | **9** | The collar shot is the frame I'd use. I'd knock it for the snow and the blown lamp, and for a one-frame pop of a man in a different costume. |
| Script editor | 9.5 | **9.5** | One new line, and it's right. "Lucky inn." finally gets its breath. The return's Ellen says nothing, which is right. |

### Is it perfect to them?

- **Newcomer: no.** The one thing: no snow on the coat indoors (G1).
- **Duellist: yes,** for this build's part.
- **RPG story fan: no.** The one thing: the coat clean, with him standing when he walks to it (G1, G2). Of the suggestions: the hero hands it to him (1).
- **Reviewer: no.** The one thing: the coat beat without its pop and its blown lamp (G2, G4).
- **Script editor: yes,** for the game. In the return draft, two men glance at the same grey door in five lines (4).

### The five changes that matter most

1. **G1.** Take the snow off Bram's coat from That Day on. Keep it for the White Sky.
2. **G2.** Stand Bram up before he walks to the peg, and cut to the side shot before he's swapped into the coat. That ends the knee-slide and the one-frame pop.
3. **G3 and G4.** Bring his hands up to the collar, and get the lamp out of the top of the shot.
4. **G5.** Move the camera off the awning's post, so the child asks "Is Tam dancing?" with Tam dancing behind her.
5. **1.** The hero takes the coat off its peg and hands it to him: one press, no line.

---

## 2. Part by part (what changed)

### 2.1 The names on the stake (the evening's 1)

*What's working.*
- **"ROWAN" is pale, warm and lit** (`NAMES_FRESH`, shaded). The four old names are dark cuts.
  - From the board's distance it's the first thing you read (`names_008`).
  - It stays pale for the rest of the Prologue (`_dress_names` passes `fresh`).
- **The bar sits under the last "CORIN"** (`names_006`, `names_007`), where his name goes, not across the names he's reading.
- **He steps back after his thought** (`Cine.path` 0.9 s). By `names_010` the board is clear of him and his shadow.
- **No stop.** There's no hitch at the cut in the log.

*What's not working.* Nothing seen.
- One check for the next stills: a frame mid-hold, to see that the letters show through the glowing ring as they come up. The ring sits on their line.

*Perfect to them?* Yes, all five. **Protect the look.**

### 2.2 Mr Hendry's breath (the evening's 2)

*What's working.*
- In the record: "Lucky inn." at 5:56, "Hendry, clerk to the House." at 5:58. This morning it was one second.
- 17-46's direction is now "[catching himself, remembering his manners]", in `vo_new_2026-12-17.md`, the master's change list and the README.

*Perfect to them?* Yes, all five.

### 2.3 Tam's game: his clock line (the evening's 7)

*What's working.*
- **The flag tells it truly.** `duel_screen.gd` sets `duel_end_clock` from the loser's last blow at every decided end, the same measure `friendly_sim` uses. Tam's "lose" branch reads it.
- **The line is on the sheet:** 0091, with its direction in `vo_new_2026-12-18.md`.
- **It lands on something the player has just been taught.** Bram's memory "Deck's empty... it takes ten Life from each of you, every turn" comes the first time the decks run out, which is the game that line is for.
- **About 2 in 5 of the player's losses come on the clock** (this morning's count: 114 of 281). So the Hound line is now said only when the Hound did it.

*What's not working.*
- It can't be seen in a run: the bot won his game.
- Nothing tests it (G11).

*Perfect to them?* Yes, all five.

### 2.4 The stall (this morning's 3)

*What's working.*
- **The child is in the picture** (`stall_015` to `017`): at the counter's open end, braids, a blue dress. The bread goes to her from his hand. This morning's G1 is mended.
- **The reel is in the serving shot.** The village's dancers move between the awning's posts, over the honey jars, beside whoever's come (`stall_009`, `012`). This morning they were at the edge, half behind a post.
- **Maudie's face for both her lines** (`stall_027`, `030`). Smaller than I'd like (the counter's front boards take the bottom third of the frame), but it's her.
- **No stop at the stall on the bot's machine.**

*What's not working.*
- **Tam and Nell can't be seen behind the child** (G5).
  - They dance at their midnight place, east of the green, about 17 m from the child's camera.
  - By the code's numbers they're about 12° right of the shot's middle. That's exactly where the awning's post and its hanging lantern are (`stall_015` to `017`). A grey trouser-leg shows beside the post.
  - They're also outside every serving shot, by about 6° past its left edge. So the dancers the player does see are the village, not Tam.
  - The README and the master script both say "Tam and Nell dancing behind her". The picture doesn't have it yet.

*Perfect to them?*
- Newcomer: yes.
- Duellist: yes.
- RPG story fan: yes.
- Reviewer: nearly (G5).
- Script editor: nearly (G5). The line is a joke about a picture.

### 2.5 That Day's end: the apron and the coat (this morning's 1 and 2)

*What's working.*
- **The collar shot** (`apron_012` to `018`) is a real medium shot: Bram's face in warm light, the coat's collar and belt, the hero's back at the left edge, the barrels and the curtained door behind. He looks at the hero as the fade comes. **Protect the framing.**
- **The order is right:**
  1. "Nobody saw anybody. Understand?"
  2. Hob's card.
  3. The apron onto the peg.
  4. One look at him in the coat.
  5. Dusk.

  No line. And "Innkeeping was a coat I put on." comes about seven minutes earlier, at the inn after midnight.
- **The apron is his own now:** his atlas's leather, a belt and a brass buckle, the ties hanging, seen from the side (`apron_011`). It no longer reads as a red bag.
- **Gary's hung coat has its place ready:** `_coat_model` will hang `bram_coat_hung.glb` by its collar when it's in.

*What's not working.*
- **Snow on the coat** (G1). Gary's coat texture (`bram_coat_atlas.png`) has the White Sky's snow painted into it: white patches at the shoulders.
  - So Bram has snow on his shoulders in a lamplit cellar That Day (`apron_010` to `018`) and on the Thornwood road in a green wood (`road_016`).
  - In the shelter, "Bram reaches into his coat" is said of a coat with snow on it.
  - It ties the coat to the opening, but by a slip. Twenty years on, indoors, a player reads it as a mistake.
- **He goes to the peg on his knees** (G2). In the game he kneels at the cask for the questions and the basket. Then `_apron_off` cuts to the peg and walks him there. The Lantern Night log:
  - `f6491`: the cut to the peg;
  - `f6497`, `f6498`: "bram turns 57 deg in one frame (clip kneel2_25)", twice, still in his kneeling clip;
  - nothing more until `f6510`: "bram's Head jumps 0.47 m (clip idle)";
  - `f6511`: the cut to the side shot.

  0.47 m is a kneel to a stand. So he slides on his knees to the peg, reaches up from his knees, and is swapped into the coat standing for one frame on the old shot before the cut. The stills' `apron_010` is that frame (the test stood him up first): the coat figure, its back to us, both arms out stiff.
- **The collar gesture doesn't show** (G3).
  - Across `apron_012` to `016`, his hands are never at his collar. In `013` one is at his belt.
  - An hour earlier (`h42 apron_012`) they met at mid-chest, which read as doing up a button.
- **The cellar's hanging lamp** is a blown-out white box at the top of the collar shot, a hand's width from his head (G4). It's the brightest thing in the picture.
- **The side shot cuts his face at the top edge** (`apron_011`): beard and nose, no eyes. And no still shows his hand on the strap (G6).
- **The hung apron is still redder, with bigger, brighter grain, than the one he wore** (`011` against `009`) (G7).

*Perfect to them?*
- Newcomer: no (G1).
- Duellist: yes.
- RPG story fan: no (G1, G2).
- Reviewer: no (G2, G4).
- Script editor: yes. No line, rightly.

*What would have made it better.*

**1. The hero hands him his coat.** *Code. Gary's hung coat makes it better, but the code's will do.*
- After Bram's hand leaves the apron's strap, give the player the coat: "(Take down his coat. Click it, or press E.)"
- The hero lifts it off the far peg and holds it out. Cut. Bram in it, the collar, the look, Dusk.
- No line.

Why:
- It's the one beat in That Day the player watches that is about the player.
- The boy carried home "inside his coat" hands it back to the man, without knowing what it is. The player knows, from the opening.
- It also moves the last press about 15 seconds later, so the longest stretch without the player acting (2:55 now: see section 3) comes down to about 2:40.

The case against: watching is purer, and it's Bram's private moment. I'd still take it: the apron is his private moment, and the coat is theirs.

**2. His hand on the strap held longer.** *Code only.*
- Hold his hand on the apron's strap about 1.5 s before it leaves (`_apron_off`: 0.8 s now). It's the same reason as the hero's knees in the shelter: the one moment that's his own, and on a phone 0.8 s goes by before it's seen.
- Frame it with his face in, or out entirely (G6).

*Script notes.* No line was right, and none is added. **Keep it wordless.**

### 2.6 The shelter (the evening's 10)

*What's working.*
- "First thing I put on that shelf. You were smaller then." at 61.8 s; "You can do that?" at 70.9 s. This morning it was 70.1 s: the 0.9 s is in.
- The master's body now has the blanket, and "(The protagonist stays on his knees with it a breath longer before he gets up.)"

*Perfect to them?* Yes, all five. (No shelter stills this run.)

### 2.7 The return draft: Ellen (the evening's 9)

*What's working.*
- "a woman of fifty, Ellen, shakes a cloth out over the step, sees the wagon, and goes back in without a word." Right: the player looks for her and finds her, and she gives them nothing.
- Hendry's "It's still her house. The House owns it, that's all." comes after "Then sit down, lad. You'll get some." He has sat, so he's off his guard.

*What's not working.*
- **Four lines earlier, Hob "looks at the grey door behind him" before "Neither of them's mine."**
  - On the page it's the same grey door Hendry glances at, and the same point (the House owns it) made twice in five lines.
  - Hob's line is about his barley and his roof. If his own door is House grey now, say so. Then the grey doors become the village's, and Ellen's is one of them (4).
- **The burnt cellar** (AR3) has Bram come back up "with nothing in his hands". The apron he left on its peg That Day is down there (3).

**3. The apron, still on its peg.** *Text, the return draft.* In AR3, after "He comes back up with nothing in his hands and ash on his knees.": "(Behind him, at the foot of the stone steps, his apron still hangs on its peg, burnt to the bib.)" Then "They were thorough." Why: the innkeeper stays dead. He left it, and he leaves it again. That Day's beat gets its payoff without a word.

**4. Hob's glance.** *Text, the return draft.* "(He looks at the grey door behind him.)" becomes "(He looks back at his own door, the House's grey now.)" Hendry's glance at Ellen's is then a second door, not the same one again.

*Script notes.*

| Who | Line now | Better line | Why |
|---|---|---|---|
| Hob (AR2 direction) | _(He looks at the grey door behind him.)_ Neither of them's mine. | _(He looks back at his own door, the House's grey now.)_ Neither of them's mine. | 4. Two men glancing at the one door in five lines blunts the second. |
| Mr Hendry (AR2) | "It's still her house. The House owns it, that's all." | **Keep. Protect.** For the take: "[quiet and flat, a clerk's distinction; he hears it as he says it]" | The draft's two directions ("He hears what he's said. Flat...") as one take. |
| Bram (AR3, direction) | _(He comes back up with nothing in his hands and ash on his knees.)_ | _(He comes back up with nothing in his hands and ash on his knees. Behind him, at the foot of the stone steps, his apron still hangs on its peg, burnt to the bib.)_ | 3. |

### 2.8 The papers (this morning's 4; the evening's 12 and 13)

*What's working.*
- **The README** says, in the morning's section, that a clock loss is now judged by the loser's last blow, so the evening's Nell figures aren't read as a change.
- **The master script's night and Thornwood bodies are the game's now:** the blanket, "Bram... what happened to Tam?" then "And a tunnel...", "Not that one... They'll not hide that." / "Ordinary cards.", That Day's two questions, the basket, the apron and the coat, the counter, the bar under "CORIN".
- **17-79** is "[brisk and proud, swallowing a catch]".

*What's not working.* Two old slips in the bodies, both where a dated note was dropped into the middle of a speech, losing the next opening quote:
- Bram's dawn answer ("...for themselves." _(note)_ It doesn't judge...");
- the shelter's ("...take it." _(note)_ The rest of what I know...").

When Gary reads them to record, the note sits in the speech (G10).

---

## 3. Across the Prologue (what changed)

### Pacing

| Part | This morning (h33) | Now (h44) | Note |
|---|---|---|---|
| The day | 21:34; 199 lines (2,564 words); 45 choices | 21:04; 199 (2,564); 45 | The same words. The time is the bot's walking. |
| Lantern Night | 15:06; 89 (1,317); 7 | 15:10; 89 (1,317); 7 | The collar shot: Hob's card to Dusk is 15 s, against 11. |
| The Thornwood | 8:01; 59 (775); 3 | 8:11; 59 (775); 3 | 0.9 s of it is the knees. |

- **The longest stretch without the player acting** is still the last press That Day (the card, 10:35) to "Follow Bram through the tunnel" (13:30): 2:55, against 2:50. It's at the edge of the three minutes a phone can hold. It's worth it (it's the Reckoning), but suggestion 1 would bring its start 15 seconds later.
- Nothing else moved.

### Teaching

Nothing new taught, and nothing used before it's taught. Tam's clock line follows the memory that teaches the clock.

### Characters

- **Bram** is seen to stop being the innkeeper, with no word. Fixes G1 to G4 and it's the Prologue's quietest strong beat.
- **Tam** has one more line in his own voice. It's a joke against himself, about the wheel that's about to cost him the mill.
- **Hendry** catches himself.
- **Ellen** is seen once, and that's enough.
- **Cover the names** on 18-01 and it's still Tam's.

### Mysteries planted and paid (the rows that moved)

| Planted | Paid? |
|---|---|
| "Innkeeping was a coat I put on." | **Paid on screen** (the collar shot), once G1 to G4 are mended. |
| The coat he carried the child in (Morrowen, the hero, Nell) | **Seen on him.** It's linked to the opening by its look. Today that includes the snow, which has to go (G1). Is it seen hanging, unworn, in the afternoon's barrel shot? By the code's numbers the pegs are at the top of that shot; a still would tell (5). |
| The apron on its peg | **New plant.** Pay it in the return's burnt cellar (3). |
| The fresh name on the stake | Pale for the rest of the Prologue. Its later pay-offs are still Gary's (the night review's 18). |
| Ellen behind the grey door | **Seen** in the return, without a word. |
| Hendry "over the pass by dark" / "gone before the bell" | Unchanged: a fair suspect till the return clears him. |
| Nell's twenty-year secret | Gary's. |

### Consistency

- **Snow on a coat indoors and in a green wood** (G1).
- **The README and the master script say things the picture doesn't do yet:**
  - "both hands turning up its collar" (G3);
  - "Tam and Nell dancing behind her" (G5).
- **The master's two quote slips** (G10).
- **The voice sheet's numbers all moved by one after 0091**, with the column headed "(18 December)". If Gary is part-way through recording by sheet number, he should go by label. `vo_new_2026-12-18.md` says to; the evening's list should say the same.

### Tone

Unchanged: adult, warm, dry. The collar shot is the right register: an old man getting ready for the road, and a boy watching him become someone he hasn't met. Nothing near 18+.

### Gary's rules

- **Instructions in brackets:** kept. Suggestion 1's press is bracketed.
- **Bram's past held back:** kept. A coat, no word.
- **The love unsaid:** untouched.
- **The Great Lantern dark in living memory:** untouched.

---

## 4. Since this morning: how the twelve landed

| No. | What | Landed? |
|---|---|---|
| Build check 1 | Bram seen in the coat | **The shot, yes, and it's good.** The coat has snow on it; he gets there on his knees; the collar gesture doesn't show; the lamp blows out (G1 to G4). |
| Build check 2 | His own apron on the peg, seen from the side | **Mostly.** His leather, belt and buckle, from the side. Redder than the worn one; the side shot cuts his face; his hand on the strap isn't seen (G6, G7). |
| Build check 3 | The reel in the serving shot; the child with Tam behind her | **Half.** The reel and the child, yes. Tam and Nell are behind a post (G5). |
| Build check 4 | The README's clock measure | **Yes.** |
| Evening 1 | The name cut fresh | **Yes.** The best-landed of the twelve. |
| Evening 2 | A breath after "Lucky inn." | **Yes** (2 s). |
| Evening 5 | Tam takes Nell's hand | **In the code.** Being redrawn; not judged. |
| Evening 7 | Tam's clock line | **Yes**, in the code and on the sheet. Not seen in play; no test (G11). |
| Evening 9 | Ellen in the return | **Yes.** Hob's glance doubles Hendry's (4). |
| Evening 10 | 1.5 s on his knees | **Yes** (+0.9 s measured). |
| Evening 12 | The master's bodies | **Yes.** Two old quote slips (G10). |
| Evening 13 | Maudie's 17-79 direction | **Yes.** |

**This morning's glitches, seen for the first time in pictures.**
- **G1 to G3 (the stall):** mended. The child is seen, the customer stands clear of the basket, and Maudie's face is in both her lines.
- **G7 (the bank's camera):** half. Bram is ahead in the picture now (`road_001` to `006`), low behind the hero, which is what the walk needed. But the river is a pale curve in the top-right corner that reads as a second path (G8).
- **G8 (the boughs):** mended. The thorn road is clear (`road_008` to `011`).
- **G13 (the hunters' ways):** mended. The four long frames are now behind the tunnel's black (f8093 to 8096, "screen black").
- **My G4 this morning ("two headless bodies") was mostly the stills test's own staging.** The test stands both men in the That Day two-shot; in the game they're on their knees in it. It led to the wider apron camera, which is fine. But it means the apron stills have never shown the beat as the game plays it (G9).

**Better.**
- The name on the stake.
- The child's face.
- Hendry's breath.
- Tam's loss line tells the truth.
- Bram's coat is seen.

**Worse.**
- The snow on the coat was there this morning too (the road), but I didn't catch it. Now it's in the payoff shot.
- The knee-slide to the peg was probably there this morning as well. The log shows it now.

**Still open.**
- **Gary's:** Nell's secret; the name on the stake's later pay-offs; Ned's fiddle clip; the hung coat model (Still to Make).
- **From the 16 December review:** 3 (the cards) and 34.

---

## 5. Glitches (fixed without asking)

**G1. Snow on Bram's coat from That Day on.**
- `bram_coat_atlas.png` has the White Sky's snow painted into it: white patches on the shoulders.
- It shows in the cellar (`apron_010` to `018`) and on the road (`road_016`). It will show at Dusk, on the hill, in the shelter and at Solhaven too.
- Fix: keep the snowy texture for the White Sky. From That Day on, use a clean copy: in the coat's own UV islands, recolour the near-white, low-colour texels to the wool around them, leaving the hair and beard islands alone. Or do the same with a mask on its material.
- If it can't be made clean in code, it goes on the Still to Make list beside the hung coat: the same coat's texture with no snow (see the question).

**G2. Bram goes to the peg on his knees, and is swapped into the coat for one frame on the old shot.**
- The log (Lantern Night, h44):
  - the cut to the peg, `f6491`;
  - two 57° one-frame turns in his kneeling clip `kneel2_25`, `f6497` and `f6498`;
  - "Head jumps 0.47 m (clip idle)", `f6510`;
  - the cut to the side, `f6511`.
- `apron_010` is that frame: the coat figure, back to us, both arms out stiff.
- Fix:
  - stand him (`Figure3D.stand`) behind the cut to the peg, or as the first thing in it, before `Cine.path`;
  - make the cut to `APRON_SIDE_CAM` before `swap_npc_look`, `snap_face` and the reach, not after;
  - don't show the new figure until it has its pose.

**G3. The collar gesture never reaches the collar** (`apron_012` to `016`; one hand at the belt in `013`).
- Put `_collar_up`'s targets at the collar's points: about 0.12 to 0.15 m ahead, at the base of the neck. Hold them there about 0.5 s at the top, so it reads on a phone.
- If the mid-chest version (`h42 apron_012`) reads better as doing up a button, keep that, and say "does up his coat" in the README and the master. Either way, one or the other.

**G4. The cellar's hanging lamp is a blown-out white box at the top of the collar shot,** beside his head (`apron_012` to `018`). Tilt the shot down so it's out of the picture, or bring the lamp's glow down for this shot. Cine.light's low warm lamp should be the light on his face, not the bulb in the frame.

**G5. Tam and Nell are hidden behind the awning's post and its lantern in the child's shot** (`stall_015` to `017`), and outside every serving shot.
- By the code's numbers they dance at `_dance_spot` (5.0, 3.4) and (5.8, 3.9), about 17 m from the child's camera and 12° right of its middle: where the post and lantern are. In the serving shot they're about 33° left of the middle, past its 27° edge.
- Fix (one, checked with a still):
  - put the child's camera over his other shoulder (`- sk * 0.55`), so the line to them clears the post; or
  - while he holds the stall, have Tam and Nell dance at the reel's near edge, where the serving shots already look. The clap's shot can stay where it is.

**G6. The side shot cuts Bram's face at the top edge** (`apron_011`): beard and nose, no eyes. Lower the look so it's his hand and the apron (his head out), or lift it so his face is in. And draw a still with his hand on the strap; none of the eighteen catches it.

**G7. The hung apron is still redder, with bigger and brighter grain, than the one he wore** (`apron_011` against `009`). Bring `_apron_face`'s colour down (about 0.5 from 0.7), and check the grain's scale against his model's apron under the same lamp.

**G8. The river along the bank reads as a path** (`road_001` to `004`: a pale pink curve in the top-right corner). This morning's G7 asked for it "down the right of the picture". Darken it to water with a glint of the sky, and bring the camera a little to the river side, so it runs down the right third.

**G9. Stage the apron stills as the game plays it, and draw the coat where it's still unseen.**
- `things_shot` "apron" stands both men at the That Day two-shot (`apron_007`, `008`); in the game they're on their knees. Start it from the basket's end, Bram kneeling, so G2 can be seen mended.
- Add:
  - the afternoon's barrel shot (is the coat hanging, unworn, in it?);
  - Dusk;
  - the hill;
  - the shelter's boxes "out of his coat".

**G10. The master script's two quote slips.**
- Dawn, Q1: "...the rules they wrote for themselves." _(17 December, the critic's Prologue 24)_ It doesn't judge...
- The shelter: "...don't let anyone take it." _(17 December, the critic's Prologue 29: ...)_ The rest of what I know...

Move each note after the whole speech, so each speech reads as one quotation.

**G11. Tam's clock line has no test.** Add a check to `ladder_test` (or a small one of its own): a Tam game ended by the empty decks gives "Slow gets there, Sprout. Ask my wheel."; one ended by a blow gives "Forty years of mornings with that hound...".

**G12. The README's new top section has no "Checked" line.** Add one: the h44 run, the h43 stills, and that Tam's clock line wasn't seen in play. Also say in `vo_new_2026-12-17.md`, as the 18th's list does, that the sheet numbers moved by one after 0091, so Gary records by label.

---

## 6. New voice lines this build needs

**One, already listed.**

| Label | Who | Paste this | Sheet no. | Save as |
|---|---|---|---|---|
| 18-01 | Tam | [warm, pleased with himself, the sadness under it unplayed] Slow gets there, Sprout. Ask my wheel. | 0091 | `assets/audio/vo/ashford/tam/723f9c68.ogg` |

- **Two new directions, same words:** 17-46 (Hendry) and 17-79 (Maudie), in `vo_new_2026-12-17.md`. If either was recorded under its old direction, it's the new direction that's wanted.
- **Recorded with the return, not now:**
  - Mr Hendry: "It's still her house. The House owns it, that's all." ("[quiet and flat, a clerk's distinction; he hears it as he says it]")
  - Mr Hendry: "Unsworn. (beat) I was gone before the bell..." ("[quiet, wanting to be believed]")
- **Suggestions 1 to 5 add no spoken line.**

| Who | Line now | Better line | Why |
|---|---|---|---|
| Tam (18-01) | "Slow gets there, Sprout. Ask my wheel." | **Keep. Protect.** | Said only when the clock won it. His wheel is the thing about to cost him the mill. |
| Mr Hendry | "Lucky inn." *(two seconds)* "Hendry, clerk to the House..." | **Keep. Protect the breath.** | |
| A child | "Is Tam dancing? Tam can't dance." | **Keep.** Needs Tam in the picture (G5). | |

---

## 7. Questions for Gary

1. **G1, the snow on the coat.** If it can't be taken off cleanly in code (the hair and beard share the coat's texture), could you make a version of the coat's texture without the snow in Tripo, along with the hung coat? The snowy one stays for the White Sky.

---

## 8. Every suggestion

1. The hero takes Bram's coat off its peg and hands it to him: one press, "(Take down his coat. Click it, or press E.)", then the collar look. No line.
2. Bram's hand stays on the apron's strap about 1.5 s before it leaves (0.8 s now). Frame it with his face fully in, or fully out.
3. The return draft: in the burnt cellar, his apron still hangs on its peg, burnt to the bib, behind him as he comes up with nothing in his hands.
4. The return draft: Hob looks back at his own door, "the House's grey now", not the grey door Hendry glances at.
5. A drawn still of the afternoon's barrel shot. If the old coat isn't seen hanging there, unworn, bring it into the frame, so That Day takes down a coat the player has seen.

**What needs you.**
- Yes or no to 1 to 5.
- The answer to question 1.
- 18-01 to record.
- The hung coat model (already on the Still to Make list).

Everything else is code, text or the stills. Glitches G1 to G12 need nothing from you, unless G1 can't be done in code.

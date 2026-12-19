# The Covenant War: build check of Gary's "Yes to all 1-4" / "1-5 I mean" (18 December 2026, night)

**What this is.** A short check of what was built for Gary's yes to the afternoon check's five suggestions (`2026-12-18-afternoon.md`, section 8). For each one: did it land as meant? It also lists what's off. Glitches are G1 to G7, to be fixed without asking. New suggestions are 1 to 3.

**The runs.**
- `/tmp/h61`: Lantern Night and the Thornwood, headless, build 2635f0d plus tonight's working tree. Both passed, 0 errors.
- Stills:
  - `/tmp/h60/runs/stills_apron`: the cellar beat in order, `apron_007` to `023`. These are drawn after the last code change, so they're the ones I judged by.
  - `/tmp/h59/runs/stills_coat_hand`: the handover's shots.
  - `/tmp/h53/runs/stills_barrel`: That Day's opening. These were drawn at 23:46, before the last code change (00:34).
- I looked at all of them on contact sheets, and at `apron_009`, `010`, `013` to `016` and `018` at full size.

**Judged from.** The record and the Lantern Night log, frame by frame from `f5469` to `f6727`. Also:
- the working tree's `ashford_night.gd` (`that_day`, `_apron_off`, `_coat_handed`, `_hold_out`, `that_day_shots`);
- `things_shot.gd`, `figure_3d.gd` (`_dry_coat`) and `world_coach.gd`;
- the README's new section, the master script (That Day's body and "Changes, 18 December 2026, night") and the return draft (AR2 and AR3).

**Not seen.**
- That Day's opening as the game plays it (G6).
- Sound.
- A real player's wait at the coat press: the bot pressed within a second.

---

## The verdict

**All five are in. Three of them landed cleanly:**
- **His hand on the strap.** His face is in the shot now, so it's his own moment.
- **The burnt apron.**
- **Hob's own door.**

**The two that matter most are in the code but only half on screen.**
- **The handover** (the afternoon's 1) has the right shot: over the hero's shoulder onto Bram's face in the lamplight, as he looks up at what the boy is holding (`apron_014`). **Protect that framing.** But four things are wrong:
  - The press tells a phone player to "Click it, or press E" (G1).
  - Bram "hangs" his apron on an empty peg and keeps wearing it (G2).
  - The coat is held at his chest, right over his apron, in the apron's red, so it reads as the hero's hands on Bram's apron (G3).
  - His turn to it is over in a blink (suggestion 3).
- **The opening on the coat** (the afternoon's 5) is in: 2.0 s from the cut (`f5516` to `f5536`), the first second of it fading in. But nobody has seen it as the game plays it (G6). And what's on the peg is still the box-built garment, the apron's red-brown. On Bram minutes later is Gary's dark coat with its fur at the shoulders. So the link "that's the coat from the peg" is made by the press, not by the picture. Gary's hung-coat model is still the real fix. G3 makes it do until then.

**From the afternoon's glitches, seen mended:**
- The knee-slide to the peg is gone (no head jump in the log).
- The lamp in the done-up shot is a dim orange shade now, not a blown-out white box (`apron_018`).
- The side shot has his face (`apron_016`).
- The white snow is off the coat's colour, but not off its shine and its lumps (G4).

**Pacing.** The last press That Day is now the coat (10:53), so the longest stretch without the player acting is 10:53 to "Follow Bram through the tunnel" (13:39): **2:46**, against 2:55. It's not the 2:40 I guessed, because the beat itself grew by about eight seconds. From the press to "Dusk" is 13 seconds with no line, which is right.

### The panel (the Prologue overall)

| | Afternoon | Now | Why |
|---|---|---|---|
| Newcomer | 9 | **9** | I was told to take his coat down, so I did, and he looked at me. On my phone it said "Click it, or press E." |
| Duellist | 9.5 | **9.5** | Nothing of mine changed. |
| RPG story fan | 9.5 | **9.5** | I handed back the coat he carried me home in. But I held it like a tray against his apron, and on him it's a different colour. |
| Reviewer | 9 | **9** | `apron_014` is the frame for the review: the old man's face as the boy brings him his coat. Knocked for the slab in the boy's hands and the glossy wet patches on the coat's shoulders. |
| Script editor | 9.5 | **9.5** | Still no line, rightly. The return's "He doesn't look back at it." is better than what I asked for. |

**Is it perfect to them?**
- **Newcomer: no.** The one thing: the press in their own device's words (G1).
- **Duellist: yes,** for this build's part.
- **RPG story fan: no.** The one thing: Gary's hung coat, the same coat he then wears. Until then, G3.
- **Reviewer: no.** The one thing: the coat held up at his shoulders, not over his apron (G3).
- **Script editor: nearly.** The master says he hangs the apron before the press. The game doesn't (G2).

---

## The five, one by one

| No. | What | Landed? |
|---|---|---|
| 5 | That Day opens on the coat on its peg | **In the code, yes: 2.0 s.** It's the right first image: an unworn coat before a word is said. **Protect it.** Not drawn as played (G6). One second at full light is a glimpse (suggestion 1). The master's "dust on its shoulders" isn't built and shouldn't be (G5). |
| 1 | The hero hands him the coat | **The shot, yes, and it's good** (`apron_014`). The press is computer-only (G1). He reaches to an empty peg and keeps the apron on (G2). The coat is a slab over his apron (G3). His turn to it is the engine's quick turn (suggestion 3). |
| 2 | His hand on the strap, about 1.5 s | **Yes.** The side shot holds 2.9 s, with his hand at the strap and his face in (`apron_016`, `017`): the afternoon's G6 mended. The hung apron's red is now near the worn one's, and it reads as his apron in the close-up (`apron_015`). That close-up is only 0.8 s now (suggestion 2). |
| 3 | The return: the apron burnt to the bib | **Yes.** It's in AR3, with "He doesn't look back at it.", which is better than what I asked for. **Protect.** A note for when the burnt inn is built: the player stays upstairs ("Wait here"), so the peg must be in the line down the stone steps, or the shot goes to the top of the steps as he comes up. |
| 4 | The return: Hob's own door | **Yes.** Now there are two doors: Hob's, as he says "Neither of them's mine.", and the rose cottage's, which Hendry glances at. The House's grey is the village's now, not one door's. |

---

## Glitches (fixed without asking)

**G1. The coat's press is computer-only, and in a different form from its neighbours.**
- `_coat_handed` calls `ThornwoodShelter._use(w, at, "(Take down his coat. Click it, or press E.)")`. That's a fixed string, so a phone, tablet or controller player is told to click or press E.
- The two presses just before it go through the coach's device table: "Take the loaf." / "Take the card." with "(Tap it.)", "(Click it, or press E.)" or "(Press A.)" after.
- The bracketed wording was mine, from the afternoon's suggestion 1. That was my slip.
- Fix:
  - Add `"take_coat": ["Take down his coat.", {"phone": "(Tap it.)", "tablet": "(Tap it.)", "computer": "(Click it, or press E.)", "controller": "(Press A.)"}]` to `world_coach.gd`.
  - Call `AshfordP1.use(w, at, "take_coat", ...)`, as the loaf and card do.
  - In the master script, "[GAME] Take down his coat." (like "[GAME] Take the loaf."). Do the same in the README and the night's change list.
  - "Take the loaf. / Take the card. / Take down his coat." is a good run of three. Keep the words.

**G2. Bram "hangs" his apron and goes on wearing it.**
- At the peg he reaches up to the empty apron peg (`apron_010`) and holds his arm there through the press and the hero's walk (`011` to `013`). That's about 5 s in the bot's run, and as long as a real player takes to find the coat.
- Then he turns to the coat still in his apron (`014`).
- The master ("Before they go, Bram hangs his leather apron on the peg by the cask.") and the README ("while Bram hangs his apron") say he's done it. On screen it isn't done until the cut to the apron on its peg.
- His model wears the apron, so it can only come off behind a cut. The reach should therefore start the job, not seem to finish it.
- Fix:
  - At the peg, have his hands go to the apron's buckle at his waist, or up behind his neck to its strap, and stay there while the player finds the coat.
  - In the two-shot, his hands leave it and he turns to the coat.
  - The cut to the apron on its peg then finishes what he started.
  - In the master: "(Before they go, Bram goes to the peg by the cask and starts to unbuckle his leather apron.)"

**G3. The held coat sits over his apron, in its colour** (`apron_014`; the other way round, `h59 coat_hand_011` to `014`).
- The coat's top edge is at Bram's mid-chest and it hangs past the bottom of the frame, right over his apron's bib.
- It's the same red-brown as the apron, so the hero's hand on its edge reads as a hand on Bram's apron.
- From Bram's side, it reads as a lectern.
- Fix, until Gary's model is in:
  - Lift it about 0.25 m (`_hold_out`'s `hold_point`), so the collar is level with Bram's shoulders. That's what "by its shoulders" means, and the sleeves then hang free below the hero's hands.
  - Hold it a hand's width to the hero's left, so the wall and Bram's shirt are behind its edge, not his apron.
  - Bring the box coat's wool down from the apron's red towards the dark brown he's wearing a few seconds later (`apron_018`). The opening and the handover then show the same coat he puts on.

**G4. The snow is off the coat's colour but not off its shine or its shape** (`apron_016`, `018` to `023`).
- `Figure3D._dry_coat` swaps only the colour texture. `bram_coat_mr.png` and `bram_coat_normal.png` still have the snow in them. Where the flecks were filled:
  - the roughness is lower, so it's shinier (177 against 200 over the rest of the atlas);
  - the normal map tilts about five times as much as the rest (22.8 against 4.1): those are the snow's lumps.
- So in the side shot his shoulder is a glossy, lumpy patch, unlike the wool beside it, like wet leather. In the done-up shot, a few bright flecks catch along the top of his left shoulder.
- Fix:
  - Use `coat_dry.py`'s mask to make dry copies of both maps: the roughness filled from the fabric round it, the normals filled flat or from round it.
  - Use them in `_dry_coat` with the colour.
  - The White Sky keeps all three snowy.
- (This came in with 2635f0d, not tonight's five, but it shows in their stills.)

**G5. The master script's opening has "dust on its shoulders".**
- It isn't built, and it shouldn't be: pale on the hung coat's shoulders would read as the snow just taken off the worn one.
- Cut it from That Day's body.
- If the hung-coat prompt on Gary's Still to Make list asks for dust, cut it there too. I can't see that list from here.

**G6. The stills don't show That Day's opening, or the end of the handover, as the game plays them.**
- **The opening:** `things_shot`'s "barrel" kneels Bram at the talk place (`TALK_BRAM`), so in `h53 barrel_007` to `010` he's large in the right of the frame, in his apron, beside the coat.
  - In the game he's at the marks (`MARKS_KNEEL`), and the code says this camera keeps him out.
  - The h53 stills were also drawn before the last code change.
  - Fix: place him at `wall + MARKS_KNEEL`, facing the timber, as `that_day()` does, and redraw. One still should be at the end of the fade, to see whether the coat reads at the light the player gets.
- **The handover:** `coat_hand`'s close-up and side shot (`h59 015` to `024`) aren't the game's. The close-up is an empty wall, because the apron isn't shown on its peg. In the side shot Bram is still in his apron.
  - The h60 apron stills are the true ones.
  - Either show the apron and swap him into the coat for those two, or draw only the two two-shots in `coat_hand`.

**G7. The README's new section has no "Checked" line.**
- Add one: the h61 run; the h60 apron, h59 coat-hand and h53 barrel stills; and that the opening as played hasn't been drawn (G6).

---

## Suggestions

**1. Let the opening coat be seen, not glimpsed.** *Code.*
- Now: 2.0 s from the cut, the first second under the fade-in, so it's at full light for one second.
- Make it about 3 s, with 2 at full light and a slow push-in of a few centimetres towards it.
- Why: nothing moves in the shot and nothing points at it. It has to be held long enough to be remembered a minute and a half later, when the player is asked to take it down. It adds one second.

**2. Hold the apron alone about 1.5 s** (0.8 now: `f6588` to `f6596`). *Code.*
- It's the picture that says "the innkeeper's done", and it's now the shortest shot of the beat.
- In its first version (the morning's build check) it was 1.8 s. At 0.8 s on a phone it's a flash between two shots of people.

**3. Give Bram's turn to the coat its own time.** *Code.*
- Now: `Cine.look` turns him at the engine's rate, 110° in about 0.3 s (two 57° frames at the bot's 10 fps, `f6573`, `f6574`). Then the two-shot holds 1.6 s.
- Turn him over about 0.8 s, his eyes on the coat first and then up to the hero. Hold the two-shot about 2.2 s.
- Why: this is the moment the boy hands back the coat he was carried home in, and only Bram knows it. A man doesn't snap round to that.
- About a second more.

The three together add about 2.5 s to a stretch now 2:46 long. That's worth it.

---

## New voice lines

**None.** No line was added, and none should be.

| Who | Line now | Better line | Why |
|---|---|---|---|
| (the press) | (Take down his coat. Click it, or press E.) | Take down his coat. *(then the device's own words: "(Tap it.)" on a phone)* | G1. |
| Bram (return AR3, direction) | _(... burnt to the bib. He doesn't look back at it.)_ | **Keep. Protect.** | He left it once. He leaves it again without a look. |
| Hob (return AR2, direction) | _(He looks back at his own door, the House's grey now.)_ Neither of them's mine. | **Keep.** | Two doors, two men, one village. |

---

## What needs Gary

- Yes or no to 1 to 3.
- The hung coat model, already on the Still to Make list. G3 makes the box one do until then.

Everything else is code, text or the stills. Glitches G1 to G7 need nothing from him.

---

## Check, 19 December, morning (Gary's "Yes 1-3 push")

**Judged from:**
- The `h67` run (Lantern Night and the Thornwood, both passed, 0 errors) and its Lantern Night log, `f5516` to `f6751`.
- The `h66` stills, `apron_009` to `020`, drawn after the last code change (09:18). I looked at them on a contact sheet, and at `013` to `016` and `018` at full size.
- That Day's opening, which nobody had drawn since the push-in and the darker coat. The last drawing was `h62` at 01:05. I drew it this morning without changing any code: `/tmp/critic_check/barrel/runs/stills_barrel`, `barrel_007` to `010`.
- `that_day`, `_apron_off`, `_coat_handed`, `_hold_out` and `Figure3D.turn_slow`.
- The README's top section, and the master's That Day: its opening, "Take down his coat." and "Changes, 18 December 2026, night".

**Still not seen:**
- The end of the push-in. No still draws it. G9 and G10 are worked out from the constants.
- Sound.

### The three

| No. | What | Landed? |
|---|---|---|
| 3 | Bram's turn to the coat | **Yes, and it's the best of the three. Protect it.** The log has no snap turn between `f6570` and `f6606`; before, there were two 57° frames. In `apron_014` he's half round, three-quarter to us, his eyes down on the coat. In `apron_015` he's square to the hero, looking up into his face. The shot holds 2.4 s (`f6582` to `f6606`). He's still in his apron with his hands at the buckle, so it's a man stopped mid-job by what he's being handed. The held coat is near-black against the apron's red now, and its top is at his chin, so it no longer reads as the hero's hands on his apron (the night's G3 is mended). |
| 2 | The apron alone on its peg | **Yes.** It holds 1.4 s (`f6606` to `f6620`), with the empty coat peg beside it (`apron_016`). It reads as "the innkeeper's done" now, not a flash. |
| 1 | That Day's opening coat | **The timing, yes. The picture, half.** It's 3.0 s from the cut (`f5516` to `f5546`), 2.2 s of it at full light, as asked. But Bram's white shirt is in the bottom-right corner for most of that time (G8), and in the last half-second the push takes both pegs off the top of the frame (G9). |

**Pacing.** The longest stretch without the player acting is now 10:55 to "Follow Bram through the tunnel" (13:42): 2:47, against 2:46. In frames, the cellar beat from the walk to the peg to the cut away grew 1.4 s (`f6526` to `f6751`, against `f6516` to `f6727`). That's worth it.

**The night's G1 to G7, seen mended:**
- **G1:** the record shows "Take down his coat. (Click it, or press E.)", coming from the coach now, like the loaf and the card.
- **G2:** at the peg his hands are in front of him at the buckle, not up at an empty peg (`apron_011` to `013`).
- **G3:** see 3 in the table.
- **G4:** the coat's shoulder is matte wool in `apron_018`, with no shine or lumps.
- **G5:** the master's opening has no dust.
- **G6:** the opening's stills now have Bram kneeling at the marks.
- **G7:** the README has its "Checked" line.

### Glitches (fixed without asking)

These are numbered on from the night's G1 to G7.

**G8. Bram's white shirt is in the opening's bottom-right corner, and it's the brightest thing in the frame** (`barrel_007` to `010`).
- The note on `COAT_SEEN_PUSH` says Bram at the marks is out of the shot. At the shot's start he isn't: his shirt and arm fill the corner, beside a dark coat in shadow.
- By the constants, the push carries the shirt's edge out of frame only about 2.3 s in. So it's there for most of the 2.2 s at full light, sliding out of the corner, and that draws the eye away from the coat.
- Fix: centre the shot on the coat and away from him. Move the camera's and the look's x from -0.3 and -0.2 to about 0 (`COAT_SEEN_CAM`, `that_day_shots`), then draw it to check.

**G9. The push takes both pegs off the top of the frame for its last half-second or so.**
- The look is 0.5 m below the peg, and the push goes 0.33 m: 20% of 1.66 m, more than the "few centimetres" I asked for.
- At the start, the peg is about 40 px from the top (`barrel_008`). By the constants it reaches the edge about 2.35 s in.
- So at the cut, the coat's collar is cut off by the frame and the empty peg beside it is gone. The script's "hanging on a peg ... an empty peg beside it" is lost just as the shot ends.
- Fix: aim the shot about 10 cm higher (the look at the peg less 0.4 m, not 0.5). That keeps both pegs in to the cut, with the push as it is.

**G10. No still shows the push, and the README's "Checked" line doesn't list the opening.**
- `things_shot`'s barrel draws only the shot's first frame. The push is in `that_day()`, not in `that_day_shots`, so neither G8's exit nor G9 can be seen in any still.
- The three's "Checked" line lists `stills_apron` (`h66`) only, and the opening hadn't been drawn since `h62`.
- Fix:
  - Have the barrel case draw the opening's end frame too: the camera at `COAT_SEEN_PUSH` of the way in.
  - After G8 and G9, redraw and add `stills_barrel` to the "Checked" line.

**G11. Stale words: "Bram lets go of the peg".**
- README, the afternoon's 1: "over the hero's shoulder, Bram lets go of the peg and turns to it". The note in `_coat_handed` has the same: "he lets go of the peg and turns to it".
- Since the night's G2, his hands are at the buckle, not on the peg.
- Make both: "Bram turns to it, his hands still at the buckle." The master already has it right.

**G12. The bot flags the cut out of the opening: "cutting short a camera move with 0.1 s to go"** (`f5546`).
- The drift is 3.0 s and the wait is 3.0 s, so the cut wins by a frame.
- You can't see it, but it's now a false flag in every run's QA list.
- Fix: make the drift 2.9 s.

**No new suggestions.** Once G8 and G9 are done, the opening is what I asked for.

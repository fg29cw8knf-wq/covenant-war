# The Covenant War: the Prologue's 34, as built (17 December 2026, late afternoon)

**What this is.** A check of the build of Gary's "Add all the critics suggestions": all 34 from this afternoon's review of the whole Prologue (`2026-12-17-prologue.md`). For each one: did it land in play, and does it read right? Also: what's broken, and what new thing is now worse. It's shorter than a full review on purpose. Suggestions are numbered from 1 again (1 to 16), listed at the end.

**The run.** `/tmp/playtest/h16`: 14 parts, the opening to the ridge, all passed. The four friendly games are in their test band (80 to 85%): Tam 82%, Nell 84%, Hob 83%, the rematch 81%. The record's header says build 632b9b9, but it has Hendry, the wheel and the basket in it, so it was played from the working copy that became 0dd141c.

**Judged from.**
- `playthrough.md`, `report.md` and the logs.
- The code, for the branches the bot didn't take: `ashford.gd`, `ashford_day.gd`, `ashford_night.gd`, `ashford_p1.gd`, `thornwood.gd`, `thornwood_shelter.gd`, `ledger_entries.gd`.
- The README's map of the 34, and `v7_prologue.md`'s new last section.
- `v8_return_to_ashford.md`, `decisions.md`, and this afternoon's review.

**Not seen.**
- **Any picture.** The `runs/` folders are empty again, so I haven't seen the wheel and the River Hound, Tam's look at dawn, the blanket at the shelves' foot, Hendry's stand-in, or the hand going to the coat.
- **Tam's copper on That Day.** The night test starts at midnight with fresh flags.
- **Branches the bot didn't take**, read in the code only:
  - Hob's moth remark;
  - Tam's "She knows you now.";
  - Bram's short reminder;
  - the "that door" exchange;
  - the second riddle's misses and hints.
- **Sound.**

---

## 1. The verdict

**The build is faithful, and it reads well.** Of the 34:
- **26 read as I wrote them, or better.** Two of them, 12 and 17, I could read only in the code.
- **Six landed with something to mend:** 3 (a glitch), 4, 5, 7, 10 and 14.
- **Two (26, 33) I can't judge from this record.**

**The best new thing comes from two lines meeting.** Maudie, at her door in the afternoon, says "Off to the city, my Corin. Warm rooms and a desk." Hours later, on the wall, Corin says "That's the clerkship, Sprout. Not the warm rooms." Her pride and his secret meet in three words. Elsewhere:
- **Tam's wheel** gives him the afternoon in play that the night needed. His "She bites the hand that calls her, some mornings." becomes "She likes you. She doesn't like anybody."
- **The village talks** as you pass.
- **The basket** shows the village keeping him before Corin says "We all swore to keep you hidden."
- **Ned's verse** is paid at dawn by the Herald's eighth Seat.
- **The Thornwood's table talk** is Bram's own again.

**What's wrong is mostly one kind of slip.** A new beat was dropped into an old scene, and the line that belonged next to the old beat wasn't moved with it. It happens in four places:
- Bram asks "You sickening for something?" and then talks over the answer.
- "First thing I put on that shelf. You were smaller then." is answered by "You can do that? You never used magic at the inn.", about magic shown before the blanket.
- The copper is found after "The white card last".
- Mr Hendry's goodbye cuts into the lanterns' haul to the top hook, the Prologue's best picture.

**Two other problems:**
- **One glitch.** If a talk starts in the middle of an overheard exchange, its end is lost for good. "She doesn't mind." never came.
- **10 was built as about three metres of walking**, so the Thornwood is still a film.

### The panel's scores (the Prologue overall)

| | Last review | Now | With 1 to 16 | Why |
|---|---|---|---|---|
| Newcomer | 8.5 | **9** | 9.5 | The day gives me more to do with my own hands: the wheel, the copper, Maudie's door, the riddle. The midnight meter is no longer new in a crisis if I've helped Tam. The Thornwood is still nearly eight minutes of mostly watching. And I don't know who the man on the chair is. |
| Duellist | 8 | **8.5** | 8.5 (9 with the afternoon's 16) | Echo's gone from Ashford, Dask says he starts with a card more, and the second riddle is a real bait-the-trap puzzle. Bram, Wren, Fen and Pip still start with an extra card they don't announce. |
| RPG story fan | 9.5 | **9.5** | 9.5 (10 with Nell's secret) | The village is seen keeping him, Tam is worked beside, and a song knew about the eighth Seat. The last half point is still yours. |
| Reviewer | 9 | **9** | 9.5 | Overheard Ashford is exactly what I'd quote. I'd still knock it for the Thornwood as a film, and for two stops of more than a second on the bot's machine. |
| Script editor | 9 | **9.5** | 9.5 | The dozen recaps in the night and the Thornwood are gone. The new slips are where lines sit, not what they say, apart from "Tuesday" and an unnamed Hendry. |

### Is it perfect to them?

- **Newcomer: no.** The one thing: the Thornwood road walked for real (5).
- **Duellist: no.** The one thing: every rival who starts with more cards says so (the afternoon's 16, still waiting).
- **RPG story fan: no.** The one thing: Nell's secret, and where it's paid (yours).
- **Reviewer: no.** The one thing: the road (5), and the two long stops checked on your Mac (16).
- **Script editor: no.** The one thing: the four slips of order (2, 3, 4, 7).

### The five changes that matter most

1. **1.** An overheard exchange counts as heard only once its last line has been shown, so a talk that cuts one off doesn't lose its end for good (glitch).
2. **2.** The cot blanket comes before Bram warms the pot, so "You can do that?" answers the magic, not "You were smaller then."
3. **3.** "Eat something first..." comes out of the latched-shutter branch, so "You sickening for something?" waits for "The mark woke me. It was burning."
4. **4.** Mr Hendry's goodbye moves after the haul to the top hook, into the passing box, so the camera never leaves the lit green for him.
5. **5.** The Thornwood road is walked for thirty to forty seconds, from the shelter door, as 10 asked, not three metres.

---

## 2. How the 34 landed

| No. | What | Landed? | In play |
|---|---|---|---|
| 1 | Tam's wheel | **Yes** | "You can watch." then "Not enough on her own. Not since the Shards went bad.", the press, the meter (in the code: PUSH / LET GO), "Till midnight, anyway." It took 26 seconds in the run. **Protect** "She likes you. She doesn't like anybody." with his earlier "She bites the hand that calls her, some mornings." |
| 2 | The basket | **Yes** | Two knocks, Bram's eyes up, a fade while he goes. Two presses, the two thoughts, then "Nobody saw anybody. Understand?" (**protect**). It's best straight after "They'll be frightened. They'll be all right.", which only one of That Day's two questions gets (8). |
| 3 | Overheard Ashford | **Yes, one glitch** | 10 of 11 fired, about one every seventy-five seconds, and none stopped the walk. Hob's "Bell-rope's mended. It'll do for twelve.", adapted to be said alone, is pure Hob, and better in the evening, nearer the bell. (The other adaptation, "on that door", didn't fire in this run.) The children's "About time." is a good laugh. The dancers' "Forty years..." was cut off by Ned's talk, and "She doesn't mind." never came (1). "Tuesday" is my slip (9). |
| 4 | The cot blanket | **Lines yes, order no** | The thought and "First thing I put on that shelf. You were smaller then." are as written. They're followed straight away by "You can do that? You never used magic at the inn.", about the warmth Bram made ten seconds earlier (2). |
| 5 | Tam's copper | **Yes, order to mend** | "Pocket the copper." is the right verb: it's why he still has it. That Day, in the code, it's found after "The white card last..." (7). The Ledger's "You still owe him a copper." is in. |
| 6 | Ned's verse | **Yes** | "Bad luck, she said. Never said for who." and Bram's "I know it." / "Don't ask him to sing it." are both **protect**. The verse is in one run-on box (11). |
| 7 | Mr Hendry | **Yes, two faults** | "Lucky inn." is the best of his lines. But nobody, Hendry included, says his name or whose clerk he is, yet the box says "Mr Hendry" (6). And his goodbye stops the lighting before the haul: the camera turns from the lanterns to him, three metres off, with no chair under his arm (4). |
| 8 | Nell's warning | **Yes** | It comes after the wall, the last thing before Bram's stool, and "Go on, love. Mind what I said." if asked again. Right where it should be. |
| 9 | The second riddle | **Yes, rebuilt, and better than mine** | See below. |
| 10 | The Thornwood road | **Under-built** | The player starts 10.4 m down the road and the prints fire at 2.2 m: about three metres, two seconds in the run. "Leave the shelter..." still clears in two seconds (5). |
| 11 | Maudie at her door | **Yes, the best of the 34** | Her shout about the coat, then "Off to the city, my Corin. Warm rooms and a desk. I'll not stand in his way." **Protect.** (The report's "up for 6 frames" here is the bot tapping, as at the stall.) |
| 12 | Hob of Tilly's moth | In the code | Not called in this run. |
| 13 | The collar | **Yes** | |
| 14 | The latched shutter | **Words yes, order no** | "You sickening for something?" is followed by "Eat something first. I'm not having you walking down to the green on an empty stomach." before the player can answer. 14 was there to make "Was it." land, and this undoes it (3). |
| 15 | Sterne in winters | **Yes** | "Three winters on, it's cost you the roof.", then "three winters' interest" on Tam's letter six minutes later. **Protect.** |
| 16 | Nell's prompt | **Yes** | "You were here the night Bram came, weren't you?" / "I was." |
| 17 | Bram's reminder | In the code | "Tam, Sprout. The mill. Down the lane, past the sign. Go on." |
| 18 | Tilly said | **Yes** | |
| 19 | Hob's roof | **Yes** | It came up in his game. |
| 20 | Echo off | **Yes** | The rematch: Swift, Dawn, Burned. Three memories, not four. |
| 21 | Dask's banner | **Yes** | |
| 22 | The voice at dawn | **Yes** | It's Hob's, and Hob's dawn line comes thirty seconds later: he's the one who came to the door. Better than I asked. |
| 23 | Bram's dreams | **Yes** | |
| 24 | The dawn hub | **Yes** | |
| 25 | The leave line | **Yes** | |
| 26 | Tam's look at dawn | In the code | Head down, then his eyes on the hero for 1.8 s, over the hero's shoulder. A breath is right. I'd need a still to judge it. |
| 27 | "It fell due at midnight." | **Yes** | |
| 28 | The table reordered | **Yes** | The anger now comes out of the grief. |
| 29 | Bram's recap cut | **Yes** | |
| 30 | "I lived by a deck once" | **Yes** | |
| 31 | "Not that one." | **Yes** | The hand to the coat is unseen. "Ordinary cards tonight." sits next to "Tonight you learn to wait." (12). |
| 32 | The Ledger's flags | **Yes** | Done this afternoon. |
| 33 | The freezes | For your Mac | On the bot's machine: "Inside!" 1.04 s (was 0.87), "If anyone interferes" 1.48 s (was 1.35). The shelter's 1.7 s stop is gone. The two black-screen stops at dusk shrank from 2.4 and 2.8 s to 0.54 and 0.74. The cut to midnight isn't measured (16). |
| 34 | The stone's first line | **Yes** | In the return draft. |

### The second riddle: does it still do what I wanted? Yes, and more.

You asked me to judge this one, because my board couldn't work: the moth's Channel gives back only what she cost. As built:
- The Salamander stands in an open lane, with one Essence.
- The moth and the Emberwisp are in hand.
- A Riptide Snare lies face down, waiting to take back the first Totem called.

**What I wanted it to do:**
- give the duellist a minute of real thought with the day's cards;
- meet the moth's rule in a puzzle before Hob's game;
- make "She pays her way" true.

**All three hold.** Better still, it now teaches the oldest satisfying trick in this genre: throw your cheapest card at the trap. The moth is the cheapest card there is *because* of her Channel. She costs nothing, so she pays her way. Bram's hints ("The moth's not for show, Sprout." then "Call her first. She pays her way.") still fit word for word. A Yu-Gi-Oh player will grin at it.

**Two small costs:**
- **The Emberwisp isn't one of the player's cards.** The Salamander and the moth still make it the day's puzzle, so I wouldn't change it.
- **The face-down card is explained only to players who sat with Nell.** As far as I can read the code, Bram's Ward memory comes when a Ward is laid during a duel. This one is on the board before the riddle opens. A player who skipped Nell's game meets a face-down card with nothing to read it by but "Something waits face down on their side." (10).

---

## 3. What reads wrong or is broken now

**1. (Glitch) An overheard exchange is lost if a talk cuts it off.** *Code only.*
- **What happens.** `overhearing` marks an exchange heard before its first line, and `_overhear` stops if a talk begins. So walking up to someone mid-exchange loses the rest for good. In this run, "Forty years, and he still can't find the beat." fired as the bot reached Ned, and "She doesn't mind." never came. The dancers stand by the reel, so this will happen to people.
- **Fix:**
  - Add the id to "overheard" only after the last line.
  - Don't start an exchange while the player is within reach of someone who can be talked to.

**2. The cot blanket before the warmth.** *Code only (`thornwood_shelter.gd`: `_cot_blanket` moves above the pot).*
- **Now.** The player lifts the provisions. Bram warms the pot. The player kneels to the blanket, and Bram says "You were smaller then." Then the hero turns: "You can do that? You never used magic at the inn." On the page, he answers the most affecting line in the Thornwood with a question about cooking.
- **Better:**
  - Bram goes to the pot, his back turned.
  - The player lifts the provisions and finds the blanket and the cup.
  - The thought, then "First thing I put on that shelf. You were smaller then."
  - A held beat, the hero still on his knees.
  - Only then Bram's hand passes over the pot and the warmth comes up, and the hero turns: "You can do that?"
- **Why.** Each line then answers what's just happened, and the silence after the blanket is the hero's.

**3. The latched shutter: Bram's question gets its answer.** *Text only.*
- **The problem.** "Eat something first. I'm not having you walking down to the green on an empty stomach." sits between "You sickening for something?" and the choice.
- **Fix.** Take it out of the latched branch and keep it for the unlatched one. The porridge isn't lost:
  - he's said from the stairs that it's "getting cold";
  - "Finish your porridge." closes his hub.

**4. Mr Hendry's goodbye, after the haul and in passing.** *Code only.*
- **Now.** `hendry_goes` runs between the third lantern and the haul to the top hook. The camera turns from the lanterns to a man three metres off on the green.
- **Fix.**
  - Run it once the haul is done and the player can walk, in the passing box ("said in passing").
  - Hendry walks the ring road at the green's edge, his chair under his arm, and doesn't stop.
- **Why.** He's leaving; he shouldn't be given the moment, and he shouldn't take the green's.

**5. The Thornwood road, walked.** *Code only (`Thornwood._road`).*
- **Fix.**
  - Start the player at the shelter door, or about thirty metres down the road.
  - Bram walks six to eight metres ahead.
  - The prints lie where the road bends out of the trees.
  - "Leave the shelter and follow Bram..." becomes the walk itself: thirty to forty seconds of the morning wood.
- **Why.** As built, it's three metres and two seconds, so the Thornwood still has no stretch of the player's own feet. The bot also saw his feet 0.28 m off the road as the walk began; worth a look when it's longer.

**6. Mr Hendry says who he is.** *Text only; one line.*
- **The problem.** The box calls him "Mr Hendry", but nobody has told the player that, or that he's the House's.
- **Fix.** Put his name and his master into the line he already has (see the table).
- **Why.** A careful reader works it out from "The inn's paid." and Bram's bailiffs. A newcomer on a bus sees a stranger on a chair.

**7. The copper before the white card.** *Code only (`AshfordNight`, the packing).*
- **The problem.** "The white card last, wrapped in a handkerchief, buttoned into the inside pocket." is followed by a fifth thing.
- **Fix.** Find the copper as the last of the bench's things is packed, before the white card's line, so the white card is last.

**8. That Day's two questions, both askable.** *Code only (a `Cine.ask`, the knock after the second).*
- **The problem.** "Where does it come out?" and "Will they be all right?" are a choice of one. Your rule is that questions come back.
- **Why it matters more now.** The basket is the village's answer to "Will they be all right?", and "They'll be frightened. They'll be all right." is a protected line. A player who asks about the tunnel first never hears it.
- **Fix.** Make both askable, and put the knock after the second question.

**9. "Tuesday" out.** *Text only.* It's the only weekday in the game, and in a world with its own gods it's the one word that belongs to ours. My slip.

**10. The second riddle says what the face-down card waits for.** *Text only (`BRAM_RIDDLE2.riddle`).*
- **What the change does.** It names the trigger, not the effect.
- **What the player still has to find.** That the free moth should take the hit.

**11. Ned's verse on two lines in the box.** *Text only.* A rhyme read as one sentence loses its rhyme.

**12. "Ordinary cards tonight." becomes "Ordinary cards."** *Text only.* Bram's next line is "Corin taught you to swing. Tonight you learn to wait."

**13. Hendry's chair outside the grey door.** *Code only (the door's colour, and which cottage).*
- **The tie.** The return gives him "a cottage on the green with a grey door and a brass plate", and Hob looks at that door and says "Neither of them's mine." Sit him outside that same cottage in the Prologue. Let "Twenty years we've paid on that door." / "Not today, Ellen." be heard near it, by whoever stands nearest.
- **Why.** In the return, the player sees the clerk living behind the door he sat outside counting, and nobody has to say whose it was.

**14. The return draft: Hendry remembers.** *Text only (a draft); your call.*
- **The line.** If met, his first line becomes "Unsworn. *(beat)* I was over the pass by dark. I want you to know that. *(beat)* I've had no instructions about you."
- **Why.** It keeps him innocent, as you chose. It also shows he knows the village thinks he told, which makes him a person and not a clerk.

**15. One Hendry, one shelf, in the papers.** *Text only.*
- **Hendry's place.** Four different places are written down for him:
  - the README: "north-east of the inn";
  - the master script: "south-east of the green";
  - the code's comments: "south of the green" and "by the chapel".

  Make them one.
- **The shelf.** The master script's "bread wrapped in waxed cloth", on a shelf kept twenty years, wants to be "biscuit" (the morning review's note under 4).

**16. The freezes, on your Mac (33, with this run's numbers).** Measure these:
- "Inside!": 1.04 s.
- "If anyone interferes, subdue them.": 1.48 s.
- The cut to midnight: not measured here.

Three others got better on the bot's machine (see 33 above).

---

## 4. Script notes

| Who | Where | Line now | Better line | Why |
|---|---|---|---|---|
| Bram | `ashford_p1.gd`, `TAPROOM`, latched | "Shutter's latched. First time this winter." / "You sickening for something?" / "Eat something first. I'm not having you walking down to the green on an empty stomach." | "Shutter's latched. First time this winter." / "You sickening for something?" *(then the choice)* | 3. The question waits for "The mark woke me. It was burning.", and "Was it." lands. |
| A villager | `Ashford.OVERHEARD`, `same_hand` | "Tuesday. Says midnight." | "Market day. Says midnight." | 9. |
| Mr Hendry | `Ashford.HENDRY` | "I'm to count by daylight and be over the pass by dark." | "Hendry, clerk to the House. I'm to count by daylight and be over the pass by dark." | 6. 17 words. His name and his master, said the way a nervous young official says them. |
| Ned | `Ashford.NED_VERSE` | "Seven at the table when the old sky's done, and a chair at the bottom for the one who owes none." | "Seven at the table when the old sky's done,<br>and a chair at the bottom for the one who owes none." | 11. The same words, broken as verse. |
| Bram | `thornwood_shelter.gd`, after the deck | "Ordinary cards tonight." | "Ordinary cards." | 12. |
| The riddle's banner | `Ashford.BRAM_RIDDLE2` | "Forty Life to take, your Salamander in an open lane, and one Essence. Something waits face down on their side." | "Forty Life to take, your Salamander in an open lane, and one Essence. A Ward waits face down on their side, for the first Totem you call." | 10. 27 words. |
| Mr Hendry | `v8_return_to_ashford.md`, the green | "Unsworn. *(beat)* I've had no instructions about you." | "Unsworn. *(beat)* I was over the pass by dark. I want you to know that. *(beat)* I've had no instructions about you." | 14. If met. Bram's "Then sit down, lad. You'll get some." stays. |

**Protect (new in this build):**
- Maudie: "Off to the city, my Corin. Warm rooms and a desk. I'll not stand in his way."
- Tam: "She likes you. She doesn't like anybody."
- Bram: "Nobody saw anybody. Understand?"
- Ned: "Bad luck, she said. Never said for who."
- Bram: "I know it." / "Don't ask him to sing it."
- Mr Hendry: "Lucky inn."
- "Who clapped first?" / "Who d'you think?"
- Hob: "Bell-rope's mended. It'll do for twelve."
- Hob: "Bram! Bram, get out here. There's something stood in the mist."
- Bram: "Three winters on, it's cost you the roof."

---

## 5. Across the Prologue (what changed)

**Pacing.**

| Part | Last run | This run | Note |
|---|---|---|---|
| The day | 17:59; 156 lines (2,292 words); 41 choices | 21:42; 202 lines (2,599 words); 45 choices | About 34 things done by hand, up from 25. The morning is untouched: the first duel is still at 4:34. |
| Lantern Night | 14:25; 82 (1,261) | 14:49; 87 (1,292) | That Day has nine presses in ninety seconds. |
| The Thornwood | 7:47; 58 (810) | 7:40; 58 (786) | Tighter talk, no more doing (5). |

The longest stretch without acting is still dusk to the tunnel, 2:24, and it's right where it is.

**Teaching.**
- The midnight meter is met in calm first, for players who help Tam.
- Echo is gone from Ashford.
- The only thing that may come before it's taught is the Ward in the second riddle, for players who skipped Nell (10).

**Characters.**
- **Tam** now has hands-on time with the player.
- **Maudie** is in the day.
- **Hob** is the village's quiet giver, and the first at Bram's door.
- **Ned** has somewhere to go.
- **Hendry** is a person, once he says who he is (6).
- Cover the names and every line is still its speaker's.

**Mysteries, the rows that moved.**

| Planted | Paid? |
|---|---|
| "Ironvault's bailiffs ... on the road early" | **Paid** by Hendry. |
| "A blank space at the bottom of the Covenant" | Now planted twice, by Ned's verse and in the attic. Paid at dawn. Who wrote the song: open. |
| "We all swore to keep you hidden" | Shown by the basket first. |
| Tam's copper | That Day, then the Ledger. The return: open. |
| The cot blanket | Bram's last duel: open. |
| "Stay near Bram tonight." | Planted. Nell's secret: yours. |
| How Ironvault knew | Still open. Hendry was gone by dark, as you chose. |

**Consistency.**
- Hendry is a "clerk" in the Prologue and a "factor" in the return. That works as a promotion, and 14 lets him own it.
- His place in the papers (15).
- "Tuesday" (9).

**Your rules.**
- **Questions come back:** broken at That Day's two questions (8). Kept everywhere else, the dawn now included.
- **Instructions in brackets:** kept.
- **No Gift before the Herald:** kept.
- **The Great Lantern dark in living memory:** kept. "Two thousand years since anyone lit that" is written round it.
- **The love unsaid:** kept.
- **Bram's past held back:** kept. The dreams line ties his master to the finding without a name.

---

## 6. Since this afternoon's review

**Better.**
- **The night and the Thornwood read clean:** the Herald unnamed until Bram names him, the dreams said plainly, the table reordered, the recaps gone.
- **The village is shown keeping him:** the basket, overheard Ashford, Maudie.
- **Tam is worked beside** (the wheel).
- **Echo is off and Dask's card is said.**
- **Freezes:** three of the bot's long stops shrank or went (the shelter's 1.7 s; dusk's 2.4 and 2.8 s black stops, now 0.5 and 0.7).

**Worse.**
- The four slips of order (2, 3, 4, 7).
- The overheard glitch (1).
- "Inside!" and "If anyone interferes" are a little longer on the bot's machine (16), within what I'd call that machine's noise.

**Still open.**
- **From this afternoon's earlier review:** its 1 to 8, 10 to 14, 16, the rest of 17, 19 and 20. Three are visible in this record:
  - "A first duel's short game: ten Life each." on the banner;
  - Second Wind's two wordings ("falls to half" / "half or less");
  - Tilly's deck question in the middle of her gift.

  Also its question 2: where is Nell's secret paid?
- **From older reviews:** the 16 December review's 3 and 34, the night review's 18, Ned's fiddle clip, and the list in `decisions.md`.
- **Recordings:** the 49 new lines (17-29 to 17-77) wait on you.

---

## 7. Questions for Gary

1. **Did "Add all" mean this afternoon's earlier review too** (its 20 suggestions)? They're still waiting, and three show in this record (above).
2. **Maudie: settle it as built?** The afternoon's question 1 is still open. As built, she doesn't know why Corin is going, and it now pays twice:
   - her "Warm rooms" against his "Not the warm rooms";
   - her "I'll not stand in his way" against his "She thinks I want to go."

   I'd keep it.

---

## 8. Every suggestion

1. (Glitch) An overheard exchange counts as heard only once its last line is shown, and none starts while the player is within talking reach of someone.
2. The cot blanket comes before Bram warms the pot. "You can do that?" follows the warmth.
3. The latched shutter: "Eat something first..." comes out of that branch, so "You sickening for something?" waits for the player.
4. Mr Hendry's goodbye comes after the haul to the top hook, in the passing box, on the ring road, with his chair.
5. The Thornwood road is walked for thirty to forty seconds from the shelter door. The prints are at a bend.
6. Hendry: "Hendry, clerk to the House. I'm to count by daylight and be over the pass by dark."
7. Tam's copper is found before the white card's line, so the white card is last.
8. That Day's two questions are both askable, and the knock comes after the second.
9. "Tuesday. Says midnight." becomes "Market day. Says midnight."
10. The second riddle's banner: "A Ward waits face down on their side, for the first Totem you call."
11. Ned's verse goes on two lines in the box.
12. "Ordinary cards tonight." becomes "Ordinary cards."
13. Hendry's chair is outside the grey door the return gives him, and the "that door" exchange is heard there.
14. The return draft: Hendry, if met: "Unsworn. I was over the pass by dark. I want you to know that. I've had no instructions about you." (Your call.)
15. Hendry has one place in the README, the master script and the code. The shelter's "bread wrapped in waxed cloth" becomes "biscuit".
16. The freezes, on your Mac: "Inside!" 1.04 s, "If anyone interferes" 1.48 s, the cut to midnight.

**What needs you.**
- Answers to questions 1 and 2.
- Your call on 14.
- 16, on your Mac.
- The recordings.

Everything else is code or text, and none of the lines in 3, 6, 9, 10, 11 and 12 is recorded yet.

# The Covenant War: the play-through of 17 December 2026, afternoon

**The run.** `/tmp/playtest/h11`, build e372a87 with the working tree's changes on top (Gary's "yes to all" of this morning). Waking, the Prologue's whole day, the Lantern Duel, the evening's order, Lantern Night, Dask's duel, Tam's, Nell's and Hob's games, Corin's rematch, Bram's lesson and four side duels from the player's seat, random taps, five win rates. All thirteen parts passed.

**Judged from.** `playthrough.md`, `report.md`, the duel record (`record/story_duels.jsonl`) and the rates' logs; the README's top section; `vo_new_2026-12-17.md` (17-13 to 17-28); the new lines in `ashford.gd` and `ashford_day.gd`, the Favour rules in `duel_game.gd` and `duel_screen.gd`, the godless rivals' specs in `prologue.gd`, `duels.gd` and `solhaven_side.gd`; `v7_prologue.md` and its new "Changes, 16 and 17 December" section; `decisions.md`; this morning's review and yesterday evening's.

**Stills.** The software renderer's runs in `/tmp/shots`, drawn while I worked: all 23 of `t_light` (the lighting at sundown) and 22 of `t_stall` (the stall up to the first customer). `t_look_back` was empty, and `t_wall` hadn't started. The names stills predate this morning's closer picture. I've used them for staging only. They aren't the Mac's look.

**Not seen.** Bram's riddle hints (the bot solved it first time). Corin's nudge on the wall (the bot got up at once). "You counted them yesterday." and the lanterns at the look back (the night's test starts from a fresh save, without the flags). Hob's game and the rematch in the walk itself, so none of Corin's rematch lines or Hob's ending lines were heard; I judged them from the code and the recording sheet. Any sound, music or acting.

Suggestions are numbered 1 to 20 where they arise, and listed again at the end.

---

## 1. The verdict

**Nearly all of it landed, and the day is now the best stretch in the game.** Every line I said this morning had become untrue is true again: Bram's "all but one", "Corin came by while you had the taper", the names read down the board, "Two, Sprout." The green lights from his hand: in the stills, the stalls' and the line's lanterns come up with his first press, the bunting's with his second, and the cottage windows with his third. Then his three go up under the dark Great Lantern. Maudie has a name and a son. Corin noticed the stake. Tam's game puts one memory in front of the player between chances to play, four in twelve turns where it was seven in ten. The rematch is a game now, about eight turns at forty Life. What didn't land: **Dask wasn't measured**, though my 18 named him, and he lost his Gift with the others. **The master script is only half brought up to date.** Its evening is current, but its morning and afternoon still have Nell's "Are you waiting for the lantern lighting, Nell?", which your rule forbids, and not one word of Tam's line that you've just made a plant. And one thing is new and wrong, because the friendly games are now longer: **the Favour meter fills.** In Nell's game in this run, a day before the Herald names him, Bram's memory told the player "Your god's noticed you... Tap the Gift." He has no god, and there's no Gift button to tap. The duel's log names Unbound Will. That breaks two of your rules, and it's a small fix.

### The panel's scores, for everything played

| | This morning | Now | Why |
|---|---|---|---|
| Newcomer | 8 | **8.5** | Every press is counted, the objective names who's next, the buttons after the Lantern Duel say what the cards do, and Tam's game gives me one thing at a time. Then in Nell's long game Bram tells me to tap a Gift I can't see, and talks about my god. |
| Duellist | 7.5 | **8** | The rematch is a game: Showboat can be baited, Swift bites, it lasts about eight turns. Tam's Hound is on the table long enough to matter. Knocked for rivals in Solhaven who start with two extra cards and no word said, and a Favour ring filling for a boy with no Gift. |
| RPG story fan | 9.5 | **9.5** | Maudie is a person. Corin looked at the stake. The night remembers the marks, and the hill finds my lanterns. It holds at 9.5, not up, because what's left is yours: the name's later pay-offs, and Nell's secret. One line from Maudie (6) is the only thing I can add. |
| Reviewer | 8.5 | **9** | The green lit from the hero's hand is the image I'd put at the top of a review. Knocked for a 1.4-second freeze on the bot's machine at the moment the sky breaks (13), and for cards that still read as they did (waiting on you). |
| Script editor | 9 | **9.5** | Every new line is good, and four are among the best in the Prologue. The one bad line is new: the Favour memory, untrue of him, with an instruction in Bram's mouth (10). |

### Is it perfect to them?

- **Newcomer: no.** No Favour box in a game where I have no Gift (9).
- **Duellist: no.** A rival who starts with more cards says so (16), and Dask is measured (15).
- **RPG story fan: no.** The name's pay-offs and Nell's secret, both yours to write; of mine, Maudie after the wall (6).
- **Reviewer: no.** The freeze at the sky (13); the cards (waiting on you).
- **Script editor: no.** The Favour line (10), and a master script that agrees with the game (17).

### The five changes that matter most

1. **9 and 10.** No Favour fills in any duel where the player has no Gift, and the first time his own does fill (after midnight), the box is his thought, not Bram's "Your god's noticed you".
2. **17.** The master script's morning and afternoon are brought up to the game, starting with Tam's "Twenty years she's carried it" and Nell's "Waiting for the lanterns, Nell?".
3. **15 and 16.** Dask's duel is measured without his Gift, and every rival who starts with more than the player (cards or Life) says so on their banner, in a few words that sound like them.
4. **3.** Tilly's moth asks which card it replaces after the player has answered her, not between her holding it out and his reply.
5. **13.** The game stops for 1.4 seconds on the bot's machine under "Inside! Everyone inside!", worse than this morning's 0.8. Find out why before the night's sound is laid over it.

---

## 2. Part by part

### 2.1 Waking in the attic

*What's working.* Unchanged: one line of Morrowen's, the mark, and the walk is his in 43 seconds.

*What's not working.* Nothing new. The bed exit's jumps are still in the bot's report (the 16 December review's 34, waiting on you).

*Perfect to them?* As this morning: yes for all five once the bed exit is clean.

*What would have made it better.* Nothing new.

*Script notes.* None.

---

### 2.2 The morning: the mirror, the shutter, the taproom, the three lanterns

*What's working.*
- **"All my life, and it's never once done that."** It no longer says "twenty years" three times in six boxes.
- **"Keep your collar up."** To a player who has just done it up. Bram's day is consistent from his first line.
- **"Hang the lanterns on the line. (1 of 3)"** through "(3 of 3)". The press is heard.
- "Top hook's yours. It always has been." now means what you said it means: the whole village's custom, said by the man who gives it. Protected.

*What's not working.* Nothing.

*Perfect to them?* Yes, all five.

*What would have made it better.* Nothing new.

*Script notes.* None new.

---

### 2.3 Corin at the Lantern, Bram's deck, the Lantern Duel and after

*What's working.*
- **The stretch after the duel is now a conversation with two decisions in it.** Five boxes, then "(A deck is twelve cards. The Hearth Salamander takes the place of one of yours. Which?)" with buttons that say what each card does. Then the skill, with buttons that say what each skill does. Then four of Bram's lines, ending on "Go on. Lose a game or two. It's cheaper today than it'll ever be again." This morning it was nine boxes, three notes and two blind choices.
- **The Salamander as a plain one-Essence card** (not asked for) is the right fix, and better than what I asked. Channel was a rule to explain on the first card of the first free game, and it gave back the Essence it cost. Changing the card itself means the Deck page and the duel agree. "Twenty years asleep in my fire" now sits on a card whose one rule is that it climbs back out.
- The first duel's banner no longer calls it Lantern rules, as you decided.

*What's not working.*
- **The banner talks about the player, not the green.** "A first duel's short game: ten Life each." "A first duel" is the game describing the player's progress. Everything else on the green is in the village's terms, and the village has a reason to keep a duel short: it's played in front of a crowd. Said that way, it also gives "Lantern rules, then." something to mean at the carts an hour later: the proper game, not the show.
- **The rematch's banner says its own heading twice:** "Lantern rules" over "Lantern rules: forty Life each."

*Perfect to them?*
- Newcomer: yes. I know what every button does before I press it.
- Duellist: yes, as a lesson.
- RPG story fan: yes.
- Reviewer: yes.
- Script editor: nearly (1).

*What would have made it better.*

**1.** Both banners say it in the village's terms: the Lantern Duel's "A short game, for the green: ten Life each.", and the rematch's "Forty Life each: the proper game." *Text only.* Why: above. It costs nothing, and it gives "Lantern rules" a meaning before the strongroom in Corin's return leans on it.

*Script notes.*

| Who | Line now | Better line | Why |
|---|---|---|---|
| The game, the Lantern Duel's banner | "A first duel's short game: ten Life each. Corin plays to the crowd: whenever one of his Totems is able to attack, it must." | "A short game, for the green: ten Life each. Corin plays to the crowd: whenever one of his Totems is able to attack, it must." | 1. |
| The game, the rematch's banner (heading "Lantern rules") | "Lantern rules: forty Life each. Corin plays to the crowd: whenever one of his Totems is able to attack, it must." | "Forty Life each: the proper game. Corin plays to the crowd: whenever one of his Totems is able to attack, it must." | 1. |
| Bram | "One Totem's a lesson. Two's a duel." | Keep. | On a card that's now simple enough to be the second Totem of a first deck. |
| The game, the skill | "(Every duellist has one skill. It works once a duel, by itself. You know two. Which will you duel with today? You can change it once the Deck page opens.)" | Keep. | 31 words, and the facts are on the buttons. |

---

### 2.4 The afternoon: the riddle, the names, the cellar, Tam, Tilly, Nell

*What's working.*
- **The names read down the board:** "Hob, the year it rained. Then Corin. Corin. Corin." Then "(Rowan. Under Corin's three.)" follows Corin's three. (I couldn't see the closer picture: the names stills are from before it.)
- **The objective names who's left:** "Tilly's by the well. Nell's on her bench beside it.", then "Nell's on her bench by the well." The afternoon no longer ends on a question only Bram can answer.
- **Bram at the stool.** "There are marks cut behind the barrel." / "Twenty-two. I know how many. Put the barrel back." Then three seconds with his eyes on the sky, then "That's the jobs done, all but one." The caught-out moment has room, and the next line is true.
- **Tam's "Nell's carried enough. Twenty years she's carried it, since the night the sky went white."** It's now a plant, by your answer, and it reads as one: "carried it" is a thing, not a mood. Protect.
- **Nell's bench asks first.** "He'll have made you promise something, I expect." Then the choice answers her, and both answers get something back. "Good. Then you keep it, love, and so shall I." now does double work. She's keeping Tam's secret, and since you've told me she has carried one of her own for twenty years, "so shall I" is the most she ever says about it. Protect.
- **Tilly's "You do know. You're just not saying."** (the other answer) is exactly what a seven-year-old says to a grown-up who's hiding something. And "Tilly will remember that." now comes straight after her reply.
- Tam's losing line, "Forty years of mornings with that hound, Sprout. You'll get there.", and Nell's skill remark, "Old Wards, love. They don't cost what new ones do.", are both good, and new to me in the record.

*What's not working.*
- **A learned skill takes two boxes to say once.** After Tam's game: "(You've learned Tam's duel skill, Won't Let Go: the first time one of your Totems would be knocked out, it holds on.)" then "(Which will you duel with?)". The button under it then says the same thing again, word for word. The same after Nell's. That's 26 words read twice in each of the afternoon's two wins.
- **Two words the player meets nowhere else.** The Won't Let Go button ends "it holds on with 10 HP." The lesson calls it Health, and so does every other card. The duel's banner says the same ("Pebblit holds on with 10 HP"). And Second Wind reads "falls to half" after the Lantern Duel and "falls to half or less" ten minutes later.

*Perfect to them?*
- Newcomer: yes, bar the double box.
- Duellist: yes.
- RPG story fan: yes. Tam's line is now the mystery it should be.
- Reviewer: yes.
- Script editor: nearly (2).

*What would have made it better.*

**2.** A learned skill is one box: "(You've learned Tam's skill, Won't Let Go. Which will you duel with?)", and the same for Nell. Won't Let Go says "ten Health", on its button and its banner. Second Wind reads "half or less" in both places. *Text only.*

*Script notes.*

| Who | Line now | Better line | Why |
|---|---|---|---|
| The game, after Tam's game | "(You've learned Tam's duel skill, Won't Let Go: the first time one of your Totems would be knocked out, it holds on.)" then "(Which will you duel with?)" | "(You've learned Tam's skill, Won't Let Go. Which will you duel with?)" | 2. The button says what it does. |
| The game, after Nell's | "(You've learned Nell's duel skill, Old Wards: your first Ward costs no Essence.)" then "(Which will you duel with?)" | "(You've learned Nell's skill, Old Wards. Which will you duel with?)" | 2. |
| The Won't Let Go button | "...it holds on with 10 HP." | "...it holds on with ten Health." | 2. |
| The Second Wind button, after the Lantern Duel | "...the first time your Life falls to half, each of your Totems heals 30." | "...the first time your Life falls to half or less, each of your Totems heals 30." | 2. |
| Tam | "Nell's carried enough. Twenty years she's carried it, since the night the sky went white." | **Keep. Protect.** | Your plant. |
| Nell | "He'll have made you promise something, I expect." / "Good. Then you keep it, love, and so shall I." | **Keep. Protect the second.** | Above. |
| Tilly | "You do know. You're just not saying." | **Keep. Protect.** | Above. |
| Tam, if he wins | "Forty years of mornings with that hound, Sprout. You'll get there." | Keep. | |

---

### 2.5 Sundown and the evening: the lighting, Tilly, Nell, the stall, the clap, Corin's wall, Bram

*What's working.*
- **The green lights from his hand.** In the stills, his first press lights the lowest of his three, and with it the lanterns on the lines overhead. His second brings up the bunting's bulbs, and his third the cottage windows. Then his three are hauled up into a stack under the Great Lantern, which stays dark. Three identical presses have become the sundown itself, and the clap's shape: he goes first and the village follows. This is the best new picture in the game.
- **"Hand him two." / "Hand her a loaf." / "Hand Maudie her loaf."** Three presses, three people.
- **Maudie.** "Go on. I'll mind it." / "And if you see my Corin, he's not too grand yet to carry a tray." Two minutes later Corin says "Don't tell her. She thinks I want to go." The player has met her, she's named him, and "not too grand yet" is exactly what a mother who thinks her son wants to go would say. And it releases the player from Tam's "Hold the stall." Protect the second line.
- **A rhyme I don't think anyone planned, and should be kept.** Tam's "Don't tell Maudie, she thinks it's hers." and Corin's "Don't tell her. She thinks I want to go." are the same sentence, about the same woman, an hour apart. The first is a joke and the second isn't. With Maudie at the stall between them saying "I can tell by the crust", the player hears both and sees that she isn't easily fooled. Don't change either line.
- **Corin on the wall:** "And your name's on the stake already. Under mine. I looked." The last two words are him, and the player's own act is answered.
- **"(Get up.)"** in brackets, three to four seconds after they sit, with the Items note waiting until he's back on the green. The scene ends on the two of them.
- **Ned is out of the serving shot.** In the stills the villager walks in from the side of the picture and stands across the table from the hero, with nobody between them.
- **"Optional: Hob's on the stall fence with three cards and nobody to play."** It's in his voice and sends the duellist somewhere.

*What's not working.*
- **Tilly's gift is interrupted by the deck.** She says "You keep it. I'll come and visit it." Then, before the player can answer her, the game asks "(A deck is twelve cards. Tilly's Lantern Moth takes the place of one of yours. Which?)" with four buttons. Only after that comes "I'll look after it." / "Are you sure, Tilly?". The most tender thing a child says in the Prologue is followed by stock-taking. The order should be: her line, his answer, her reply, then the deck.
- **And her next line can be untrue.** Spoken to again, she says "Every day. You promised." That's right if he said "I'll look after it." If he said "Are you sure, Tilly?", he promised nothing.
- **Nobody sees Corin come by.** Bram's line now says Corin "watched you light all three and went off without a word", and that's true by the script. But in all 23 lighting stills Corin isn't in the picture. A player who saw him at the edge of the light, and then heard Bram say it, would feel the line land twice.
- **The stall doesn't read as a stall** (from the stills, and the Mac may differ). It's one round pedestal table with one big loaf on it, the hero beside it, and an empty dark green behind him between customers. The two rolls that cross the table are pale crumb with no crust showing, and at phone size they read as two white lumps, not bread. "Hold the stall." wants a trestle with loaves on it, and the festival somewhere behind.
- **Maudie can't be spoken to.** She keeps the stall till midnight, a few steps from the wall where the player has just promised her son not to tell her. Walking past her, the player has nothing to say, and nor has she. One line from her would put the player inside "Don't tell her" (6).
- **The evening's objective is four lines long:** "Enjoy the festival. Before midnight, find Bram on his stool by the Great Lantern (the tall lantern pole in the middle of the green)." / "Tell Tam that Nell's waiting." / "Optional: Hob's...". In the stills it covers the top of the picture down to the place name. By sundown he has hung lanterns on that pole and lit them at it: he doesn't need to be told what it is.
- **The evening-order test starts with no lanterns lit**, so its record shows Bram's old line, "Corin came looking for you while they were lighting the lanterns", which a real player can't hear. The game's own logic is right; the record isn't.

*Perfect to them?*
- Newcomer: nearly. Tilly's deck question in the middle of her gift (3).
- Duellist: yes. Hob is offered.
- RPG story fan: nearly. Maudie after the wall (6).
- Reviewer: yes. The lighting is the thing I'd write about.
- Script editor: nearly. Tilly's revisit line (3).

*What would have made it better.*

**3.** Tilly's moth asks which card it replaces after "Every day. You promised. Everyone heard." (or "No. Take it quick before I'm sure."), not before the player answers her. If he asked "Are you sure, Tilly?", her line when spoken to again is "I'm still coming to visit it. Every day." *Code; one new recording.*

**4.** During the lighting, Corin stands at the edge of the light by the carts, watching, and walks off towards the mill as the third lantern catches. *Code only. Only if you like it.* Why: Bram's line then tells the player what he half-saw, which is better than telling him something he couldn't have.

**5.** The stall reads as a stall: loaves on the trestle, not one on a pedestal; the two rolls handed over with their crust showing; the reel's light or the dancers' movement somewhere behind the serving shot. *Code. Check it on the Mac first: these are the software renderer's stills.*

**6.** After the wall, Maudie answers if she's spoken to at the stall (the line is in the table; before the wall, "Go on. I'll mind it." again). *Needs Gary: one recording. Only if you like it; see question 1.* Why: the player has just been told "Don't tell her." Here he stands in front of her and doesn't. He's going for her note; she's pushing him to go, and neither knows. The player knows both. And "don't you dare" is where Corin got "Don't you dare sell it" on the hill.

**7.** From sundown, the objective stops describing the pole: "Enjoy the festival. Before midnight, find Bram on his stool by the Great Lantern." *Code only.*

**8.** The evening-order test starts as a real evening does, with the lanterns hung and lit, so the record shows the line a player hears. *Test only.*

*Script notes.*

| Who | Line now | Better line | Why |
|---|---|---|---|
| Maudie | "Go on. I'll mind it." / "And if you see my Corin, he's not too grand yet to carry a tray." | **Keep. Protect the second.** | Above. |
| Maudie, after the wall, if spoken to (new) | (nothing) | "Found you, did he? Good. I've told him: go, and don't you dare look back." | 6. 15 words. Direct it brisk and proud, not sad: she believes it. |
| Tilly, spoken to again, if he asked "Are you sure, Tilly?" | "Every day. You promised." | "I'm still coming to visit it. Every day." | 3. Keep "Every day. You promised." for the other answer. |
| Tilly | "Every day. You promised. Everyone heard." | **Keep. Protect.** | "Everyone heard" is a child making a promise binding. |
| Corin | "And your name's on the stake already. Under mine. I looked." | **Keep. Protect.** | |
| Corin, if he's still sitting (17-26) | "They can't light it without you, you know." | Keep. | True, and it's the nearest he comes to "stay". |
| A villager | "Two, Sprout. One's for the bailiffs, if they've the nerve." | Keep. | |
| Bram (17-27) | "Corin came by while you had the taper. Watched you light all three and went off without a word..." | Keep. | 4 shows it. |
| Tam / Corin | "Don't tell Maudie, she thinks it's hers." / "Don't tell her. She thinks I want to go." | **Keep both exactly. Protect.** | The rhyme, above. |
| The objective, from sundown | "...find Bram on his stool by the Great Lantern (the tall lantern pole in the middle of the green)." | "...find Bram on his stool by the Great Lantern." | 7. |

---

### 2.6 Tam's, Nell's and Hob's games and the rematch

From the duel tests, played from the player's seat with Bram's memories showing, and the rates' logs (1,500 games each).

| Game | Player wins | Median turns | This run | Bram's memories (words) | Verdict |
|---|---|---|---|---|---|
| Tam | 82% | **12** (was 9) | 12, lost | **4 (129)** (was 7, 204) | Right. One a chance, each about something that has just happened. |
| Nell | 83% | 18 | 20 | 5 (134), **one of them false** | Right, but for the Favour box (9, 10). |
| Hob | 82% | 8 | 9 | 2 (57) | Right. |
| The rematch | 81% | **8** (was 4) | 7 | 3 (59) | A game now. One box too many (11). |

*What's working.*
- **One memory between two chances to play.** In all four games, every memory stands on its own, and each comes after the thing it's about. The "three at once" I caused last night is gone.
- **Tam's game teaches the four things I asked for, one at a time:** the lanterns, Guard on Life, Rekindle (said without "Dawn", as written), and the empty deck. The Hound came out early, by the duel's third turn ("There she is. Told you to mind her." was the first thing said), so she's on the table for most of a twelve-turn game.
- **The rematch at forty Life is a game.** Three memories in seven turns, spaced apart (Swift, Dawn, Burned). It lasts about four of the player's turns: enough to bait Showboat onto a wall, or to lose to a Swift pup and learn why. For a side game by the carts that's right. I wouldn't push it longer.
- **Corin's lines** (from the code). "Or best of three, here and now." makes the Lantern Duel game one of three, so "Twice. In one day. That wind's following me about." means he's lost the series, and his excuse calls back "It was the WIND!" "Stop counting. I have." is four words of wounded vanity. "That's more like it. Tell Bram it was close. It wasn't, but tell him." Protect the second and third. "Water again. You've one trick, Sprout." was heard in the record. Keep.
- **Hob**: "There go the lanterns. Mind my cider." in the record, and "Beaten by the innkeeper's boy. Don't tell Corin." in the code when there's no moth. Keep both.

*What's not working.*
- **The Favour fills in the free games, and Bram says something untrue and unusable about it.** Your rule since last night: no Gift before the Herald names him, for him or any godless rival. The Gift was switched off (`no_gifts`), but the Favour meter wasn't. The hero has no god, so it fills slowly, a little for every card and every attack. In a twelve- to twenty-turn game at 70 Life it can now fill, and in Nell's twenty-turn game in this run it did: "Feel that? Your god's noticed you. Favour fills as you play your god's element and follow its way; full, it opens your Gift again, or brings your god's Demigod down for nothing. Tap the Gift."
  - Every clause is wrong for him. He has no god, no Gift to open "again", and no Demigod.
  - The Gift button is hidden in that duel, so "Tap the Gift" points at nothing.
  - The duel's log names what full Favour gives the Unsworn: Unbound Will, a day before the Herald names him.
  - Nell has no god either, so if hers fills, Bram's other memory will say "Their god's noticed them... That's a second Gift coming."
  - "Tap the Gift." is also an instruction in Bram's voice, outside brackets.

  This is new since this morning, and it comes from the longer games, not from the words. Even after midnight, "Your god's noticed you" can never be true of this hero. So the memory needs an Unsworn version as well as switching off.
- **The rematch's Dawn box is a word lesson with nothing happening.** Dawn's memory ("Dawn's the start of your turn, before you draw...") now arrives on its own turn, as built, because the Burned memory behind it uses the word: "it takes twenty at each of your Dawns". This morning Rekindle was reworded so that Dawn could wait for a card that needs it. Burned is the last Ashford memory that still says it.
- **The rate doesn't show whether Tam's game does what it's for.** 17 was for "the Hound on the table long enough to hold on once". In this run the player lost, the Hound was never knocked out, and "Told you. She doesn't let go." wasn't said. One game proves nothing. But nothing measures how often she holds on. Nor does anything measure how the player's losses come. He's on 70 and Tam on 100, so a game that reaches the empty deck ("ten Life from each of you, every turn") is lost on the starting gap, not on play.
- From the code, not the record: a person meets one more memory than the bot did in Tam's game. That's stances, the first time he taps a Totem that can take one. The bot's seat never opens that menu. That's still one per chance, and it comes before Guard on Life, which mentions "the stance".

*Perfect to them?*
- Newcomer: no. "Tap the Gift" with no Gift (9, 10).
- Duellist: nearly. The Favour, and one more measure of Tam's game (12).
- RPG story fan: yes for the voices.
- Reviewer: yes, once 9 is in.
- Script editor: no. The Favour line (10).

*What would have made it better.*

**9.** No Favour in a duel where the player has no Gift. In the four free games nothing fills for either side, nothing is said, and Unbound Will isn't named. *Code only (`no_gift` stops `_add_favour` for that seat).* Why: your rule, and a box pointing at a button that isn't there.

**10.** The first time the hero's own Favour fills, after midnight, the box is his thought, like his Gift's: "(The ring round my seal has filled. No god did that. Unbound Will again: three cards and an Essence.)" Then "(Tap the Gift.)", in brackets. Bram's "Their god's noticed them" stays for rivals with a god. How to Duel says both. *Text and code.* Why: "Your god" is never true of the Unsworn. And "No god did that." is a small mystery that's true: the world favours him ("magic wants you").

**11.** Burned is said without "Dawn": "Your Hearth Salamander's Burned: it loses twenty as each of your next two turns starts." Then Dawn's own box waits, as Rekindle's now lets it, for a card that needs the word. *Text only.* Why: the rematch drops to two memories, both about something that just happened.

**12.** `friendly_sim` reports two more things for Tam's game: how often the Hound holds on (Won't Let Go fires), and how the player's losses come (blows, or the empty deck). *The simulation only.* Why: the first is what 17 was for. The second tells you whether the thirty-Life gap is deciding games that run long. If either is off, it's his Life or his deck order, not the words.

*Script notes.*

| Who | Line now | Better line | Why |
|---|---|---|---|
| Bram's memory, the player's Favour full | "Feel that? Your god's noticed you. Favour fills as you play your god's element and follow its way; full, it opens your Gift again, or brings your god's Demigod down for nothing. Tap the Gift." | Rowan: "(The ring round my seal has filled. No god did that. Unbound Will again: three cards and an Essence.)" then "(Tap the Gift.)" | 10. 18 words. |
| Bram's memory, Burned | "Your Hearth Salamander's Burned: it takes twenty at each of your Dawns, for two turns." | "Your Hearth Salamander's Burned: it loses twenty as each of your next two turns starts." | 11. |
| Bram's memory, Rekindle | "Your Hearth Salamander rekindles. Once a duel, at the start of your turn..." | Keep. | As written. |
| Corin (17-18) | "Signed cards, a copper each. For you, two. You know why. Or best of three, here and now." | Keep. | |
| Corin (17-19, 17-20) | "Twice. In one day. That wind's following me about." / "Stop counting. I have." | **Keep. Protect both.** | Above. |
| Corin (17-21) | "That's more like it. Tell Bram it was close. It wasn't, but tell him." | Keep. | |
| Corin | "Water again. You've one trick, Sprout." | Keep. | |
| Hob (17-22) | "Beaten by the innkeeper's boy. Don't tell Corin." | Keep. | |
| Hob | "There go the lanterns. Mind my cider." | Keep. | |
| Nell | "Old Wards, love. They don't cost what new ones do." | **Keep. Protect.** | Her skill, her word, and an old woman's dry boast. |

---

### 2.7 Lantern Night

*What's working.* As this morning, and now:
- **"(You are the Unsworn: bound to no god. +1 to every attribute, and a Gift of your own, Unbound Will. See Hero in the menu.)"** The Gift is announced.
- In the code, as asked: "You counted them yesterday." before "Twenty-two marks..." if he found them; the look back drifting up to the pole to find the Great Lantern lit and his three under it; and the hero's own thought the first time he uses the Gift: "(Unbound Will. Two more cards, once a duel. Bram never taught me this one.)" None was in this record (each test starts fresh), and the look back's stills weren't drawn yet.

*What's not working.*
- **The freeze at the sky has got worse.** On the bot's machine the game stops for 1,406 ms under "Inside! Everyone inside! Sprout, the inn. Now!"; this morning it was 787 ms. It's the one moment in the Prologue where a stall would be felt as the game breaking, not the scene pausing. It may not happen on the Mac. It needs finding before the sound is laid over it.
- **"Tam!" is up for 13 frames**, about a fifth of a second (the report, and this morning's run too, which I missed). It's Nell's cry as he falls, the one word the night turns on. With the sound off, on a bus, nobody reads it. If the bot's tap cut it short, ignore this. If it's timed to the take, it isn't long enough.

*Perfect to them?*
- Newcomer: yes, if the subtitle stays up.
- Duellist: yes. The Gift is announced and his own.
- RPG story fan: yes.
- Reviewer: no, until 13.
- Script editor: yes.

*What would have made it better.*

**13.** Find the 1.4-second stall at "Inside! Everyone inside!" (+65 objects, by the report) and move whatever is built there to before midnight. *Code only.*

**14.** Every subtitle in a cutscene stays up for at least about a second, or as long as its words need at reading speed, whichever is longer, even when the take is shorter. "Tam!" first. *Code only.*

*Script notes.*

| Who | Line now | Better line | Why |
|---|---|---|---|
| Bram (17-28) | "You counted them yesterday." | **Keep. Protect.** | Four words, and the question he shut the door on at sunset he now answers unasked. The direction, "[quiet, a door opening]", is right. |
| The game, at his naming | "(You are the Unsworn: bound to no god. +1 to every attribute, and a Gift of your own, Unbound Will. See Hero in the menu.)" | Keep. | |

---

### 2.8 Dask's duel, Bram's lesson, the side duels

*What's working.* The rivals still sound like themselves in a line each. The three with no god were measured, as asked.

*What's not working.*
- **Dask wasn't measured.** My 18 named him. He has no god (his profile has none), so he lost his Gift with the others. Of the four tuned, none is his. His is the first duel with something at stake, a big moment (55 to 65% first try), and it's likely easier than it was.
- **Extra cards nobody mentions** (`godless_hand`, built without being asked for). Wren, Fen and Pip now start with two cards more than the player, and Bram with one, in place of the Gift's two. It's measured and it works. But it's invisible. Players read the opponent's hand, and a duellist will see Fen holding seven on his first turn and feel cheated, because nothing said so. Each of these rivals has a named rule on a banner already: Light Fingers, Patter, Scrapper, Old Hand. And each is a pickpocket, a card sharp, a street kid or an old soldier, so two cards up the sleeve is them. Said, it's character. Unsaid, it's the game cheating.
- **Wren is at 63%.** Without the cards she was 69%. If her band is the normal story band (the bot's 65 to 75%), the cards have put her just under it. That band is still your open question from the fifth review, so I only note it.

*Perfect to them?*
- Newcomer: as before.
- Duellist: no, until 15 and 16.
- RPG story fan: as before.
- Reviewer: no, until 16. "The AI cheats" is the review's worst sentence.
- Script editor: yes.

*What would have made it better.*

**15.** Dask's duel is measured against its band now that he has no Gift. If he's gone easy, he gets his card or two in the opening hand like the others, named on his banner as in 16. *The simulation; code.*

**16.** Every rival who starts with more than the player says so on the banner, in a few words of who they are (the table). (a) The godless four's cards. (b) Only if you like it: the friendly games' Life, Tam's 100, Nell's 75 and Hob's 45 to the player's 70, on their own banner line. *Text only.* Why: above. A rule the player can read is a rival's character; a rule he can't is a grievance.

*Script notes.*

| Who | Line now | Better line | Why |
|---|---|---|---|
| Bram's banner, Old Hand | "Every blow Bram's Totems land on one of yours that isn't on Guard costs you 10 Life as well." | "Bram starts with a card more than you. Every blow his Totems land on one of yours that isn't on Guard costs you 10 Life as well." | 16a. |
| Wren's banner, Light Fingers | "Once per duel, Wren takes a card from your hand and plays it as her own." | "Wren starts with two cards more than you, and once a duel she takes one of yours and plays it as her own." | 16a. It's the same joke twice, and it's hers. |
| Fen's banner, Patter | "Fen's Wards are face up, but once a turn he can swap one for a card in his hand: he talks too much to keep a secret." | "Fen deals himself two cards more than you. His Wards are face up, but once a turn he can swap one for a card in his hand: he talks too much to keep a secret." | 16a. "Deals himself" is a card sharp. 35 words: at the limit, but it's a banner. |
| Pip's banner, Scrapper | "Pip's Totems hit 10 harder while he's behind." | "Pip starts with two cards more than you: he's been saving them. His Totems hit 10 harder while he's behind." | 16a. |
| The friendly games' line | "A friendly game: no experience is won or lost." | Tam: "...Tam starts on 100 Life to your 70." Nell: "...Nell starts on 75 to your 70." Hob: "...Hob starts on 45 to your 70." | 16b. Plain; the numbers are already on screen, and this says they're meant. |

---

## 3. Across the game

### Pacing: playing against watching and reading

- **The day:** 156 lines and 2,292 words (150 and 2,250 this morning), 41 choices, four duels in the walk, and about twenty-five things done by hand.
- **After the Lantern Duel**, the longest run of boxes without a decision is now five. The stretch I've flagged for three reviews is fixed.
- **The evening**, from sundown to midnight (6:40 on the bot's clock), has a press, a hold or a choice about every twenty seconds. That's the densest stretch in the Prologue, and it earns the night.
- **The longest stretch without acting** is still the night's: Krell and Tam, about two and a half minutes on the bot's clock. Right for what it is.

### Teaching

- **One memory between chances to play: kept in all four free games.**
- Tam's: the lanterns, Guard on Life, Rekindle, the empty deck (and stances, for a person). Nell's: the Guardian, the Ward, a neighbour's shelter, spill-over, and the false Favour box (9, 10). Hob's: the Burrower, a Shift. The rematch: Swift, Dawn, Burned (two with 11).
- **Used before it was taught: the Favour**, in Nell's game, by a memory that misdescribes it. Nothing else.
- The riddle files Shift, so Bram's Shift memory won't come up again in Hob's game for a player who solved it. The test shows it only because it starts fresh.

### Characters

- **Maudie** is the new one, and two lines made her. She's a woman who sees through kindness ("I can tell by the crust"). In the return to Ashford she says "He says you signed something. I'll not ask what.", which is the same woman.
- **The women of Ashford know.** Nell knows about the letter before Tam tells her; Maudie knows her crust; Tilly knows he's "just not saying". The men keep their kind secrets from people who mostly see through them. I don't think it was planned. It's the best kind of pattern, and it makes Nell's twenty-year secret feel like it belongs to this village.
- **Corin**: "I looked." and "Stop counting. I have." are both vanity that gives away how much he minds. He's the most consistent voice in the game now.
- **Distinct voices.** Cover the names on today's sixteen new lines and you can tell who said every one.

### The theme

The Prologue's theme is debts and what's owed. The day has now added a second strand that serves it: **secrets kept for someone else's sake.** Tam keeps the letter from Nell, and Corin keeps the reason from his mam. Bram keeps everything from the boy. The village keeps the boy ("We all swore to keep you hidden"). And Nell has carried something for twenty years. Each is a debt carried for someone, which is what Bram's is. On the night, when Tam steps between Krell's hounds and the inn, the player has spent a day watching people pay for each other quietly. 6 would put the player's own hands on one such secret. Nothing else is needed.

### Mysteries planted and paid off (the running list)

| Planted | Where | Paid? |
|---|---|---|
| The mark burned, for the first time | the glass; "Was it." | Midnight, in part. Open. |
| The barrel that always "needs moving" | the mirror; the taproom | The afternoon, by the player's hand. |
| The twenty-two cuts | the cellar, by day | That Day: **"You counted them yesterday."** (in the code) |
| Bram's name never on the stake | the names | In part at dawn ("So's the name."). Open. |
| The hero's name: frost, then wood | the glass; the stake | **Corin noticed it** ("I looked."). Burnt by morning: waiting on you. |
| "Top hook's yours. It always has been." | the hanging | **The village's custom** (your answer); the green lights from his hand. |
| Maudie is Corin's mam | the stall; Corin glances at the bakery door in the morning | **Paid at the stall.** Her side of "She thinks I want to go": 6. |
| **"Twenty years she's carried it, since the night the sky went white."** | Tam, of Nell | **A secret, by your answer. What, and where it's paid: open** (question 2). Nell's "I've never asked him where he found you." and "so shall I" sit beside it. |
| Sparks wake for him | Tilly's moth | Midnight: "magic wants you." **"No god did that." (10) would add one.** |
| Gold "that smelled of ash"; four thousand crowns, "Gold I bled for" | Nell; Bram's stool | The clerk at dusk pays the roof. Where it came from: open. |
| The Sigilfall a fortnight back | Tam; Bram | Midnight. |
| The apprenticeship | Corin, morning | The two desks; Corin's return. |
| The button | the wall | The hill (not in this record: the night's test starts without it). |
| Bram's old master; "the powers I served burned kingdoms" | dawn | Open. |
| The Last Seal | dawn | Open. |
| "She's hours early." How Ironvault knew | dusk | Open. |
| What else was there that night; Bram's debt | Morrowen; the mirror | Open. |

### Consistency

- **The Favour box** says "your god" and "your Gift" to the godless boy, before he has a Gift (9, 10).
- **The master script** (`v7_prologue.md`) has its evening and the things to do as the game has them, and a summary of the changes. But its morning and afternoon scenes are still older versions:
  - The attic's hub has none of the mirror's choices.
  - The taproom's hub has no "The mark woke me." / "Was it." / "Keep your collar up." It still has "Why is this inn the only roof Ironvault doesn't own?", which has been the evening's "Every roof but ours." since 16 December.
  - The Lantern Pole has "Well, look who finally came down!", "Cards out, Sprout." with no Great Lantern, and "I would, but I don't have a deck."
  - The mill has Tam's old "Nell's carried enough weight in this valley since the night the sky tore open twenty years back", not the line you've made a plant.
  - The green has **"Are you waiting for the lantern lighting, Nell?"**. That implies a yearly lighting, which breaks your rule, and the game changed it last night. Hob's two afternoon lines are there too, and the game no longer has them.

  When you record, or when a later scene is written from the script, these are what will be read (17).
- **The new lines' sheet numbers.** The voice sheet was regenerated (683 lines), so the "Sheet no. on the day" column for 17-01 to 17-12 in `vo_new_2026-12-17.md` is out of date. Maudie's 17-12 says 0203, and 0203 on the sheet is now Corin's "They can't light it without you, you know." If you ever find a line by its number, you'll paste the wrong one (18).
- **"HP" and "half"** (2). **Tilly's "You promised."** after no promise (3).
- Everything else holds. "Lantern rules" now means forty Life, the strongroom in Corin's return can use it, and the first duel isn't called it. Krell's twenty-one against Bram's twenty-two. The Great Lantern is dark in every still until midnight.

### Tone

Adult, warm and dry, and nothing out of place. "Old Wards, love. They don't cost what new ones do." and "Stop counting. I have." are the register at its best. Nothing near 18+.

### Your rules

- **No Gift before the Herald names him:** broken by the Favour in a long free game. Bram says "Tap the Gift", and the log names Unbound Will (9).
- **Instructions in brackets:** broken in two memories. The Favour's "Tap the Gift." (10), and, not in this record, the Continuous Rite's "Tap it to read it." (19). The skills and Echo memories already do it right: "(Tap a ribbon to read it.)".
- **The Great Lantern lit only tonight:** kept in the game; broken in the master script by Nell's old question (17).
- **One new memory a turn:** kept, everywhere.
- **Two-way choices:** Nell's bench now asks first. Kept.
- **The love unsaid:** kept. The nudge is the nearest anyone comes, and it's about a lantern.

### What would have made it better, across the game

**17.** The master script's morning and afternoon scenes (the attic's hub, the taproom, the Lantern Pole, the mill, the green) are brought up to the game, as its evening already is. Tam's planted line and Nell's "Waiting for the lanterns, Nell?" go first. *Text only.* Why: it's the document you record from and write the later chapters from, and as it stands it breaks your Lantern rule and hasn't got your plant.

**18.** The "Sheet no. on the day" column for 17-01 to 17-12 in `vo_new_2026-12-17.md` is brought up to the regenerated sheet, or dropped (the label and the "Save as" path are what matter). *Text only.*

**19.** The Continuous Rite's memory ends "(Tap it to read it.)", in brackets, as the skills and Echo memories do. *Text only.*

**20.** The playtest run saves the things-shot stills of the names, the wall, the stall and the clap, and the look back into its own folder, so the review that follows can see them. *Tests only.*

---

## 4. Since the last review

### This morning's 21, and yesterday evening's 6 to 12, as built

| No. | What | Landed? |
|---|---|---|
| 1 | Counted presses | **Yes.** |
| 2 | The riddle's hints in Bram's voice; "place"; Shift filed | **Yes**, in the code (the bot solved it first time, so no hint was heard). |
| 3 | The riddle and the cellar until midnight | **Yes.** |
| 4 | The names read down; the picture closer | **The line, yes. The picture: not seen** (the stills predate it). |
| 5 | Corin: "I looked." | **Yes.** |
| 6 | The held breath; "all but one" | **Yes.** |
| 7 | The green lights from his hand | **Yes, and it's the best of the build** (the stills). |
| 8 | "Two, Sprout."; two rolls; "Hand him two." | **Yes.** The rolls don't read as bread in the stills (5). |
| 9 | Maudie takes the stall and names Corin | **Yes.** She can't be spoken to after (6). |
| 10 | Ned by the reel; the first villager walks in | **Yes** for the walk-in. Ned: not seen. He stands, as the waiting list says. |
| 11 | The objective names who's left | **Yes**, both. |
| 12 | "(Get up.)" at three seconds; the Items note after | **Yes.** |
| 13 | Corin's nudge at twelve seconds | **Yes**, in the code. Not heard. |
| 14 | "Corin came by while you had the taper" | **Yes**, where it's true. The evening test's record shows the old line, because it starts unlit (8). |
| 15 | One box a turn means one | **Yes**, in all four. |
| 16 | Fewer rules in the free games | **Yes.** Families off; the Salamander plain (better than I asked); Rekindle without "Dawn". Burned still says it (11). |
| 17 | Tam's game longer | **Yes**: a median of twelve, 82%. Whether the Hound holds on: not measured (12). |
| 18 | The later godless rivals measured | **Half.** Bram's lesson, Wren, Fen and Pip measured, with their Gift's cards given back in the opening hand. **Dask: not measured** (15). The cards are unannounced (16). |
| 19 | "You counted them yesterday." | **Yes**, in the code. |
| 20 | The Gift announced; his own thought at first use | **Yes.** Its twin, the Favour box, is now the problem (9, 10). |
| 21 | The look back finds his lanterns | **Yes**, in the code. Not seen. |
| Eve. 6 | The choices after the Lantern Duel; Tilly's and the skills asked the same way | **Yes.** Tilly's comes at the wrong moment (3). |
| Eve. 7 | Nell's bench | **Yes.** |
| Eve. 8 | The rematch | **Yes, as you answered it**: forty Life, three places, a median of eight turns. |
| Eve. 9 | Corin's six lines | **Yes**, all six. |
| Eve. 10 | The Standing page's facts | **Yes.** |
| Eve. 11 | The small fixes, a to h | **Yes**, all eight. The banner repeats its heading (1). |
| Eve. 12 | The bot from the player's seat; the master script | **The bot, yes. The script, half** (17). |

Not asked for, and judged: the player on 70 in all three friendly games, with Tam on 100, is right, and measured. The Salamander plain on the card is right. `godless_hand` is right as a lever and wrong unannounced (16). Maudie keeping the stall till midnight is right, and wants one line (6).

### Better

Every score but the RPG fan's, which was already where only your own writing can lift it. Tam's game, the rematch, the stretch after the Lantern Duel, the lighting, Maudie, every joint I flagged this morning.

### Worse

The Favour in the longer free games (9, 10). The freeze at the sky, 787 ms to 1,406 (13).

### Still waiting on you (not repeated here)

- **The 16 December review's 3** (the cards reworded and laid out to read better, with before-and-after pictures for you) **and 34** (the bed exit, and two of the midnight crowd, on your Mac).
- **The night review's 18, the later half:** the name on the stake at the burning and after.
- **What Nell's secret is**, and where it's paid (question 2 asks only where).
- **Ned's fiddle-playing clip.** He stands by the reel while the green dances.
- Wren's band: the fifth review's question 1.
- The older list in `decisions.md` (Old Bram's walk, the hooded figure's god, the re-records).

---

## 5. Questions for Gary

1. **Does Maudie know why Corin is going?** It decides 6. If she doesn't, her line is the one in the table ("I've told him: go, and don't you dare look back."), and the player stands between two people each sacrificing for the other. If she does, it's "Found you, did he? Good. He thinks I don't know why he's going.", which matches Nell's "He thinks I don't know about the bank's letter" and her "I'll not ask what" in the return. Both are good; they're different women.
2. **Where is Nell's secret paid: in the return to Ashford, or later?** If it's in the return, Tam's line, "I've never asked him where he found you." and "so shall I" are enough. If it's much later, the Prologue may want one more plant, from Nell herself, so it isn't forgotten. I'd write it once I know which.
3. **For the next run, could the stills of the names, the wall, the stall with Maudie and the clap, and the look back be saved into the run's own folder** (20)? The software renderer draws about one a minute, and four of those six weren't there while I worked.

---

## 6. Every suggestion

1. The Lantern Duel's banner reads "A short game, for the green: ten Life each.", and the rematch's "Forty Life each: the proper game." (not "Lantern rules" twice).
2. A learned skill is one box ("(You've learned Tam's skill, Won't Let Go. Which will you duel with?)", the same for Nell); Won't Let Go says "ten Health", not "10 HP"; Second Wind reads "half or less" in both places.
3. Tilly's moth asks which card it replaces after the player has answered her, not before; and if he asked "Are you sure, Tilly?", her later line is "I'm still coming to visit it. Every day." (one recording).
4. During the lighting, Corin stands at the edge of the light watching and walks off towards the mill as the third lantern catches. Only if you like it.
5. The stall reads as a stall (loaves on a trestle, the rolls with their crust showing, the festival somewhere behind the serving shot), checked on the Mac first.
6. After the wall, Maudie answers if spoken to at the stall: "Found you, did he? Good. I've told him: go, and don't you dare look back." (one recording; question 1). Only if you like it.
7. From sundown, the objective stops describing the pole: "...find Bram on his stool by the Great Lantern."
8. The evening-order test starts with the lanterns hung and lit, so its record shows Bram's true line.
9. No Favour fills, for either side, in any duel where the player has no Gift (the four free games), so nothing is said and Unbound Will isn't named.
10. The first time the hero's own Favour fills (after midnight), the box is his thought, "(The ring round my seal has filled. No god did that. Unbound Will again: three cards and an Essence.)", then "(Tap the Gift.)", with Bram's memory kept for rivals with a god.
11. Burned is said without "Dawn": "Your Hearth Salamander's Burned: it loses twenty as each of your next two turns starts."
12. `friendly_sim` reports, for Tam's game, how often the Hound holds on and how the player's losses come (blows, or the empty deck).
13. The 1.4-second stall under "Inside! Everyone inside!" is found and whatever is built there moved to before midnight.
14. Every cutscene subtitle stays up for at least about a second, or its reading time, "Tam!" first.
15. Dask's duel is measured against its band now he has no Gift, and given his opening card or two like the others if he needs them.
16. Every rival who starts with more than the player says so on the banner (a: Bram's, Wren's, Fen's and Pip's extra cards, in the words given; b, only if you like it: the friendly games' Life).
17. The master script's morning and afternoon (the attic's hub, the taproom, the Lantern Pole, the mill, the green) are brought up to the game, Tam's planted line and Nell's "Waiting for the lanterns, Nell?" first.
18. The "Sheet no." column for 17-01 to 17-12 in `vo_new_2026-12-17.md` is brought up to the regenerated sheet, or dropped.
19. The Continuous Rite's memory ends "(Tap it to read it.)", in brackets.
20. The things-shot stills of the names, the wall, the stall and the clap, and the look back are saved into the playtest run's folder.

**What needs you:** two recordings (3, 6), and your answers to questions 1 and 2. Everything else is code, text, the simulation or the tests.

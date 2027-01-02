# The lines, for recording

Every line the game speaks, in the order it's played: 773 lines, 59 of them recorded already, and 19 not to record (the game's own instructions, and lines with the player's name in them). A line's number never moves, so they don't run in order. A line marked "to record, as <name>.wav" is looked for by that name. Written by `tools/vo_sheet.py` from the scripts as of 2027-01-02 (4770532); run it again after the words change.

**How to record.** One file a line, named by its number here (`0042.wav`) or its id (`c5ab712b.wav`): any format. Then `python3 tools/vo_master.py --lines <folder>` levels them and puts each in its place (`assets/audio/vo/<area>/<speaker>/<id>.ogg`). A line with a recording plays it and moves on by itself when it ends; a tap skips it. A line without one waits for a tap, as now. Narrator lines are the words in italics on screen with nobody speaking. `{name}` is whatever the player called themselves, so those lines aren't recorded. Who to voice is Gary's call: everyone, or the cutscenes first (the films' lines are marked by scene).


## The Night of the White Sky (the memory before the attic)

### Lines

| No. | Who | Line | Id |
|---|---|---|---|
| 0001 | Morrowen | Every soul in my book starts with a debt. Most spend a lifetime paying interest on a life they never asked for, trying to balance an account that was written before they were born. *(recorded already: morrowen_attic)* *(said in 2 places: one recording)* | `morrowen_attic` |
| 0002 | Bram | Hush now, little one. I've got you. *(recorded already)* | `f6dabd70` |
| 0003 | Bram | Not this one. *(recorded already)* | `cb5440f1` |
| 0004 | Morrowen | He walked out of the Shardlands with the child in his coat, and the child's death in his own name. *(recorded already)* | `93fb5096` |
| 0005 | Morrowen | But a borrowed death is never paid in full. It gathers interest. *(recorded already; since 2 December said on Lantern Night, after Krell's "The debt is settled.", not at the end of the White Sky; the same recording)* *(said in 2 places: one recording)* | `59cbbd59` |
| 0006 | Morrowen | Twenty years later, the Age came to its end... and this debt came due. *(recorded already)* | `3da26519` |
| 0007 | Morrowen | The child's death was already written in my book. The Last Page could save him... but only by writing another name in its place. *(recorded already)* | `e03ce2d4` |
| 0008 | Bram | Come on then, Sprout. *(recorded already)* | `f11e5498` |
| 0010 | Bram | Write it in my name, then. *(recorded already)* | `e021abca` |
| 0012 | Bram | Not yet. Not yet. *(recorded already)* | `c9b22f07` |
| 0013 | Bram | Get back. *(recorded already)* | `327c1433` |
| 0014 | Bram | Shh, little one. I've got you. *(recorded already)* | `f5cba33f` |
| 0015 | Bram | You'll not have him. *(recorded already)* | `a625aa10` |

## Ashford: the last morning (the opening)

### Bram and the player, walking

| No. | Who | Line | Id |
|---|---|---|---|
| 0016 | Narrator | {name}. Same as every winter. Bram still calls me Sprout. *({name} is the player's name; recorded already)* | `3ce37a3b` |
| 0714 | Narrator | Cold as ever, now. A minute ago it had me out of bed like a brand. *(recorded already)* | `a2de383e` |
| 0715 | Narrator | All my life, and it's never done that. *(recorded already)* | `a156fa6d` |
| 0017 | Narrator | Every morning since I could manage the buttons, Bram's had me do this. "Folk ask questions about marks," he says. *(recorded already)* | `77713fac` |
| 0018 | Narrator | He's never once told me what the answer is. I stopped asking about the time I stopped growing. *(recorded already)* | `7aef8e13` |
| 0019 | Narrator | Twenty years. Bram tells it in one breath: he found me in the snow, out in the Shardlands, and carried me home inside his coat. *(recorded already)* | `4f722975` |
| 0020 | Narrator | Ask what he was doing out there, or what else was there that night, and he finds a barrel that needs moving. *(recorded already)* | `438f5f9a` |
| 0021 | Narrator | He bought this inn with unexplained gold, gave me a bed, and taught me to keep my head down. *(recorded already)* | `eabe2aea` |
| 0022 | Bram | You coming down, Sprout? The draught blew out the lamp, the porridge is getting cold, and Ironvault's bailiffs don't wait for the sun to clear the pass. *(recorded already)* | `5b7988cf` |
| 0747 | Bram | Shutter's latched. First time this winter. *(recorded already)* | `bf6eeebb` |
| 0772 | Bram | You sickening for something? *(recorded already)* | `15987288` |
| 0023 | Bram | You left the shutter unlatched again, Sprout. Cold air costs firewood, wood costs coin, and coin is the one thing nobody in Ashford has enough of today. *(recorded already)* | `e30ac8a9` |
| 0024 | Bram | Eat something first. I'm not having you walking down to the green on an empty stomach. *(recorded already)* | `08f62a89` |
| 0716 | Bram | Was it. *(recorded already)* | `c902e1ba` |
| 0760 | Bram | Keep your collar up. And when the lanterns are hung, there's a barrel in the cellar wants moving. *(recorded already)* | `9ca6ba2b` |
| 0717 | Bram | Do your collar up. And when the lanterns are hung, there's a barrel in the cellar wants moving. *(recorded already)* | `8af795cc` |
| 0027 | Bram | Tam's down there right now counting flour sacks he hasn't even ground yet. *(recorded already)* | `168b75fa` |
| 0028 | Bram | Poor bastard can't read the letter in his own pocket, and he's too proud to ask Nell. *(recorded already)* | `78ec13b9` |
| 0718 | Bram | He'd not show it to me: I'm the one man here who owes them nothing. *(recorded already)* | `fedacf72` |
| 0029 | Bram | Look in on him once Corin's had his duel. He won't ask, so you'll have to. *(recorded already)* | `c970c105` |
| 0034 | Bram | Finish your porridge. Then the lantern crate, from the corner: take it down to the green. *(recorded already)* | `a05d43a2` |
| 0035 | Narrator | (The menu stops the game and saves it, whenever you like. The gods are in there now; the people you meet, your cards and How to Duel fill up as you go.) *(on the screen only: don't record)* | `edbb57a9` |
| 0036 | Bram | Oi! Not that way, Sprout. Tam's mill can wait. | `51aa516a` |
| 0037 | Bram | Lanterns first. The green: the big pole in the middle of it. Then you can go where you like. | `1d7e5bda` |
| 0038 | Bram | Top hook's yours, Sprout. No one's hung a light up there in two thousand years. | `cf781489` |
| 0748 | Bram | You hung them. You light them. | `d57bc2ff` |
| 0039 | Bram | Good. Now go and be useful. | `4bbb52a1` |
| 0040 | Bram | Tam first. He's been carrying a letter round all day like it's hot. | `1b832fce` |
| 0041 | Bram | Nell's on the bench by the well, if you've time. Then Corin, and get the Lantern Duel over with. | `e08df0f2` |
| 0042 | Narrator | He glances up at the stars the way he'd watch a stranger's hands. | `f613fec0` |
| 0043 | Bram | Go on. | `c78e14b7` |

### The taproom

| No. | Who | Line | Id |
|---|---|---|---|
| 0874 | Narrator | (Bram's card box, down off its shelf. It's never down off its shelf.) | `f262b9e3` |
| 0875 | Bram | Hands. *(said in 2 places: one recording)* | `089fe371` |
| 0876 | Narrator | (Something in the coals opened one eye at me, and shut it. Bram would say it's the draught.) | `69a0a751` |

### Eat

| No. | Who | Line | Id |
|---|---|---|---|
| 0044 | Bram | That's more like it. Now the crate. *(recorded already)* | `5686e855` |

## Ashford: the village, the Lantern Night, the dawn

### Talking to Bram

| No. | Who | Line | Id |
|---|---|---|---|
| 0749 | Narrator | There are marks cut behind the barrel. | `83ac87dd` |
| 0750 | Bram | Twenty-two. I know how many. Put the barrel back. | `480c141c` |
| 0045 | Bram | Tam, Sprout. The mill. Down the lane, past the sign. Go on. | `c49d5611` |
| 0873 | Bram | Corin, Sprout. The carts. He's fit to burst. Tam'll keep. | `bd918904` |
| 0046 | Bram | Tilly's been sat by the well with a face like a wet week. Go and see what's wrong. | `ad8cf963` |
| 0047 | Bram | Nell's on her bench by the well. Sit with her a minute. She'll not ask twice. | `0b24ee7d` |
| 0761 | Bram | That's the jobs done, all but one. Look at that sky. Last sunset of the Age. | `b66f8626` |
| 0048 | Bram | That's the jobs done, then. Look at that sky. Last sunset of the Age. | `b2e17b0d` |

### Bram evening

| No. | Who | Line | Id |
|---|---|---|---|
| 0049 | Bram | Look at them. | `ab7a3c0f` |
| 0050 | Bram | Every roof on this green is written down in Sterne's book, and not one soul here is thinking about it tonight. | `3edb1929` |
| 0051 | Bram | That's what a festival's for. One night a year when nobody owes anybody anything. | `04ba1e1e` |
| 0056 | Bram | He's still down at the mill race, Sprout. Go on. Midnight'll keep. | `b5f6827c` |
| 0762 | Bram | Corin came by while you had the taper. Watched you light all three and went off without a word. He's down by the mill, sat on the race wall on his own. | `7c8c14c8` |
| 0057 | Bram | Corin came looking for you while they were lighting the lanterns. Wouldn't say what for. He's gone off down by the mill, sat on the race wall on his own. | `0d5914ee` |
| 0058 | Bram | Go and find him, Sprout. He's leaving soon enough, and he'll not come looking twice. | `7cce0f45` |

### Bram hub

| No. | Who | Line | Id |
|---|---|---|---|
| 0025 | Bram | They're always early when a note falls due. Caldus Sterne doesn't let his clerks sleep when there's interest compounding in the valley. *(recorded already)* | `56e857d3` |
| 0026 | Bram | They hold paper on every roof in Ashford but this one. *(recorded already)* | `2b6367fa` |
| 0032 | Bram | Sterne doesn't raise a sword. He takes off his reading glasses, looks at your page, and names a price that sounds fair. *(recorded already)* | `1a6523e7` |
| 0033 | Bram | Three winters on, it's cost you the roof. *(recorded already)* | `28d82deb` |
| 0052 | Bram | I'm old, Sprout. Old men go quiet at parties. It's not a mood. It's a hobby. | `2a0c5621` |
| 0053 | Bram | Habit. | `553b5059` |
| 0054 | Bram | The Shards had a bad night two weeks back. I like to know where the weather is. | `c2fbd7f6` |
| 0030 | Bram | I paid Aurex Sterne in full the week I came down off the Shards. Four thousand gold crowns, signed and sealed on a single page, before the son took the desk. | `450a5de3` |
| 0031 | Bram | Gold I bled for. Some debts you pay off in coin, Sprout. Some you carry around in your ribs until your knees give out. | `e9280b07` |
| 0055 | Bram | So it is. Go on, then. Winner lights the Lantern. Nobody living's seen it lit. Make it a good one. | `a4a2ae25` |

### Talking to Tam

| No. | Who | Line | Id |
|---|---|---|---|
| 0059 | Tam | Back again? She's still keen if you are. | `36035ed3` |

### Tam mill

| No. | Who | Line | Id |
|---|---|---|---|
| 0060 | Tam | Ah, Sprout. Mind your boots, there's flour on everything. Wind's coming straight through the boards today. | `131f8615` |
| 0061 | Tam | I was just... checking the alignment on the lower stone. Making sure we get a fine grind for the festival loaves before the sun drops. | `d467d584` |
| 0062 | Tam | Nell's carried enough. Twenty years she's carried it, since the night the sky went white. | `325dc466` |
| 0063 | Tam | If she knows the mill is gone at midnight, she won't dance on the green tonight. I just want her to have one warm evening before the bailiffs come. | `5a446300` |
| 0064 | Tam | Aye. Handed it to me without a word. You know how it is for me with the ink, Sprout. | `b58513b4` |
| 0065 | Tam | Can you... tell me what the House has written down under my name? | `faaecf97` |
| 0067 | Narrator | It says four hundred crowns by midnight, Tam. Or the wheel and the water go to Ironvault. | `312fc586` |
| 0068 | Tam | Four hundred? I took seventy. For seed. | `81929de8` |
| 0069 | Tam | How in the Seven Courts does seventy turn into four hundred in three winters? | `2ab97ea7` |
| 0070 | Tam | The stream's been running cold and dark ever since the Sigilfall up in the Shardlands two weeks back. | `f12c2dd1` |
| 0071 | Tam | Waterwheel grinds slow when the river magic goes sour. | `140b1f95` |
| 0072 | Tam | Aye. Go on, then. Take my mind off it. | `e9b9bc69` |
| 0073 | Tam | Mind my River Hound. She bites the hand that calls her, some mornings. | `f0f9a387` |
| 0074 | Tam | Thank you, Sprout. You're a good lad. | `aba7efe4` |
| 0075 | Tam | Go on back up to the green. I hear you put Corin on his backside. He'll be telling everyone it was the wind. | `91d2ecaf` |
| 0712 | Tam | Aye. Go on, then. I'll be here. | `496aa6de` |

### Tam game

| No. | Who | Line | Id |
|---|---|---|---|
| 0077 | Tam | Ha! Bram's been teaching you more than sums down there. | `85997f50` |
| 0079 | Narrator | (You've learned about chains: the third card you play in a turn costs 1 less, and a Combo card does more as the third card or later. It's in How to Duel, in the menu.) *(on the screen only: don't record)* | `b16e8a50` |
| 0808 | Tam | Slow gets there, Sprout. Ask my wheel. | `723f9c68` |
| 0080 | Tam | Forty years of mornings with that hound, Sprout. You'll get there. | `f5565d81` |

### Tam evening

| No. | Who | Line | Id |
|---|---|---|---|
| 0081 | Tam | Not now, Sprout. I'm concentrating. | `6ad18487` |
| 0082 | Tam | Here. First loaf off the stone. Don't tell Maudie, she thinks it's hers. | `089b47a3` |
| 0083 | Tam | I used to carry you round this green on my shoulders, festival nights. You'd pull my ears to steer. Left for the cider, right for the cakes. | `84f3481f` |
| 0084 | Tam | Bram never let me take you near the fiddler. Said you'd get ideas. | `7710762f` |
| 0085 | Tam | She said that? | `a340a561` |
| 0086 | Tam | Hold the stall. | `820c0641` |
| 0087 | Tam | Go on. Enjoy it. Nights like this are what the rest of the year's for. | `7dde94cd` |

### Tam letter no

| No. | Who | Line | Id |
|---|---|---|---|
| 0088 | Tam | Not tonight. You promised. | `dff37d6a` |
| 0089 | Tam | Look at her. Not tonight. | `a5b07067` |

### Talking to Nell Hayes

| No. | Who | Line | Id |
|---|---|---|---|
| 0773 | Nell Hayes | Go on, love. Mind what I said. | `41d168f6` |
| 0774 | Nell Hayes | Stay near Bram tonight. I don't know why I'm saying it. Old women get notions. | `6cced4d1` |
| 0090 | Nell Hayes | Hush. He's nearly in time. | `25f4213b` |
| 0091 | Nell Hayes | Forty years married, and that man still pretends he can't dance. Tell him my knees have one more in them for a night like this, and I've no intention of waiting long. | `fd4d9a7c` |
| 0092 | Nell Hayes | Bench is still here. So am I. | `7a4e6fea` |
| 0093 | Nell Hayes | I was. He walked in off the Shards with you tucked inside his coat. | `ebba3def` |
| 0094 | Nell Hayes | The sky was burning white, and he paid for the inn with gold that smelled of ash. I've never asked him where he found you. | `e8d9c6f9` |
| 0095 | Nell Hayes | I'm waiting for Tam to come up from the mill. He thinks I don't know about the bank's letter. | `053046e2` |
| 0096 | Nell Hayes | A man's pride is a heavy thing to carry on festival night. | `4536e15d` |
| 0763 | Nell Hayes | He'll have made you promise something, I expect. | `a530daf6` |
| 0719 | Nell Hayes | Then you've kept it, love. I knew before he did. | `6e147dc2` |
| 0116 | Narrator | (What people think of you is kept in the menu: Standing, then People.) *(on the screen only: don't record)* *(said in 2 places: one recording)* | `3e67620e` |
| 0764 | Nell Hayes | Good. Then you keep it, love, and so shall I. | `659c171b` |
| 0097 | Nell Hayes | My knees gave up dancing years ago. My hands never did. | `592c969f` |
| 0098 | Nell Hayes | Sit down, love. Let's see what that old fox has been teaching you in his cellar. | `17e82ca1` |

### Nell game

| No. | Who | Line | Id |
|---|---|---|---|
| 0099 | Nell Hayes | Hm. Tam owes me a ribbon. I told him you would. | `22357710` |
| 0101 | Narrator | (You've learned about the gods' grace: every card answers to a god. On its god's ground, or when that god is Pleased with you, it's Graced; on its rival's, or when it's Displeased with you, Shunned. It's in How to Duel, in the menu.) *(on the screen only: don't record)* | `5dde6085` |
| 0102 | Nell Hayes | There. Now you know what a long life's for. | `4a9b0fb0` |

### Talking to Tilly

| No. | Who | Line | Id |
|---|---|---|---|
| 0806 | Tilly | I'm still coming to visit it. Every day. | `9f2df7f7` |
| 0103 | Tilly | Every day. You promised. | `1d39d161` |
| 0104 | Tilly | It flew for you this afternoon! I told everyone, and nobody believed me. | `336e266b` |
| 0105 | Tilly | So I tried and tried to make it fly again, and it wouldn't. Not even a flutter. | `cc41383b` |
| 0106 | Tilly | Father says a Spark goes grey for good if it's kept away from the one it likes. So. | `f7cb0849` |
| 0107 | Tilly | You keep it. I'll come and visit it. | `6617816f` |
| 0108 | Tilly | Every day. You promised. Everyone heard. | `936f6d1c` |
| 0109 | Tilly | No. Take it quick before I'm sure. | `c908a489` |
| 0110 | Tilly | It's gone grey again. It always goes grey again. | `8ed39146` |
| 0775 | Narrator | What's the matter with your moth, Tilly? | `0af43aa0` |
| 0111 | Tilly | It won't wake up. Father bought it from a merchant last winter, but the wings just stay flat. | `685759c3` |
| 0112 | Tilly | Even Tam couldn't wake it, and he calls down a River Hound every morning! | `dbc55105` |
| 0113 | Tilly | It flew! Why does it only fly for you? | `2cb47969` |
| 0720 | Tilly | It was not asleep. I shook it. | `bd6dc372` |
| 0721 | Tilly | You do know. You're just not saying. | `4ca471b2` |
| 0114 | Narrator | (Anyone can wake a Spark with some life left in it. That one had none, and it woke for me anyway.) | `f3f10750` |
| 0115 | Narrator | (They always have. Bram taught me to laugh it off before anyone looked twice.) | `a2c99143` |

### Talking to Ned

| No. | Who | Line | Id |
|---|---|---|---|
| 0117 | Ned | This reel's as old as the Age, they say. Somebody stood on this green and played it the last time the sky changed hands. | `060ec4b3` |
| 0118 | Ned | I do wonder how his night went. | `d3b99d86` |

### Talking to Hob

| No. | Who | Line | Id |
|---|---|---|---|
| 0119 | Hob | Barley's in. Roof's patched. If the Age wants to end, it can end tonight. | `72a90f31` |
| 0120 | Hob | Ploughed these three up with the cabbages. Can't think why. | `124cff96` |
| 0722 | Hob | Corin won't play me any more. Says my Sparks smell of cabbage. They do. | `ea641f68` |

### Hob game

| No. | Who | Line | Id |
|---|---|---|---|
| 0723 | Hob | Beaten by the innkeeper's boy and a moth. Don't tell Corin. | `2082127d` |
| 0765 | Hob | Beaten by the innkeeper's boy. Don't tell Corin. | `587ac80a` |
| 0724 | Hob | There. Cabbage wins. | `71aa9158` |

### Corin rematch

| No. | Who | Line | Id |
|---|---|---|---|
| 0766 | Corin | Stop counting. I have. | `4ccfd3d9` |
| 0725 | Corin | Twice. In one day. That wind's following me about. | `528222a5` |
| 0726 | Corin | That's more like it. Tell Bram it was close. It wasn't, but tell him. | `c425fd4a` |

### Talking to Corin

| No. | Who | Line | Id |
|---|---|---|---|
| 0877 | Corin | Last Lantern Night before I'm off to the city, and I'm not going out on a loss to Bram's old Sparks. | `769822da` |
| 0121 | Corin | Signed cards, a copper each. For you, two. You know why. Or best of three, here and now. | `0e808b66` |
| 0122 | Corin | Deck in hand and everything. Come on, before you think better of it. | `8a6a5d9a` |

### Corin morning

| No. | Who | Line | Id |
|---|---|---|---|
| 0123 | Corin | Look who's finally down! I'd started to think Bram had locked you in the attic to spare you the Lantern Duel. | `cd49f216` |
| 0869 | Corin | I've had it out of Bram. He's giving you a deck of your own today. About time. | `c9b1618b` |
| 0870 | Corin | So your first duel's mine. Nobody else gets you first. | `70601d29` |
| 0729 | Corin | You and me, in front of the whole green. Winner lights the Great Lantern at midnight: first hand on it since the last Age. Cards out, Sprout. | `9390273f` |
| 0130 | Narrator | A deck? Bram's never let me have a deck. | `96314e35` |
| 0131 | Bram | You do now. | `758ed7f2` |
| 0132 | Bram | I always said: when you're ready. I suppose the end of an Age is as good a time as any. Start with this lot. | `e4335481` |
| 0133 | Bram | You know how this goes, Sprout. You've sat at my elbow through more duels than Corin's had hot dinners. | `467be746` |
| 0134 | Bram | Just remember what I taught you. It'll come back to you when you need it. | `d64a5368` |

### Corin carts

| No. | Who | Line | Id |
|---|---|---|---|
| 0871 | Corin | Beaten by a deck you've owned an hour. Ask me why I'm still smiling. | `16812690` |
| 0128 | Corin | The Turning year starts at midnight. Every Seat in Veyl falls open. I'm not watching that from a village dying on credit. *(said in 2 places: one recording)* | `585cefba` |
| 0835 | Corin | Not yet, you don't. Ask me about the letter first, or I'll burst. | `930fe0be` |
| 0836 | Narrator | What's that letter sticking out of your waistcoat? | `58b92c9e` |

### Corin letter talk

| No. | Who | Line | Id |
|---|---|---|---|
| 0126 | Corin | My way out of this mud-hole! | `d6ed84d7` |
| 0809 | Corin | Vellum. 'The Guild is pleased to offer.' Pleased, Sprout. | `e9cb9a88` |
| 0837 | Corin | You're looking at a Notary. Well. A Notary's clerk, to start. | `3c31e7c9` |
| 0838 | Corin | Guild of Notaries, Ironvault. Board, a desk, and the coat's mine already. | `de870020` |
| 0839 | Narrator | Ironvault. | `290a795c` |
| 0840 | Corin | You needn't say it like it's a smell. | `a64fae66` |
| 0841 | Corin | I'd be copying deeds. | `481c2696` |
| 0842 | Narrator | They'll have Tam's mill off him, Corin. Will the next one be in your handwriting? | `d364b6df` |
| 0843 | Corin | I know what they do. | `bd11c841` |
| 0844 | Narrator | Then why go? | `a22cdc6e` |
| 0845 | Corin | Because somebody gets the warm room, Sprout. I'd like it to be me, for once. | `94b1f891` |
| 0812 | Corin | I didn't think they'd have me. Once a month for a year I wrote, and eleven times, nothing. | `3ec56c3d` |
| 0813 | Corin | The twelfth I wrote in a temper. That's the one they answered. | `33e17794` |
| 0846 | Narrator | A year. You come and find me when you've got a splinter. | `9152abf2` |
| 0847 | Corin | You're good with a needle. | `73b52573` |
| 0848 | Narrator | Corin. | `1aacc42d` |
| 0849 | Corin | I knew what you'd ask me. | `66b122ef` |
| 0850 | Narrator | What? | `be65b9e3` |
| 0851 | Corin | Don't ask it now. | `b1e42871` |
| 0852 | Corin | Go on, then. Mind the seal. | `781e935e` |
| 0815 | Narrator | Where's the second sheet? | `94c98114` |
| 0814 | Corin | Terms. Dull as ditch-water, terms. | `54a7cd87` |
| 0853 | Narrator | Then bore me. | `c3cf171f` |
| 0854 | Corin | There's a line on it I'd sooner say than have you read. Ask me tonight. | `cfe21c3f` |
| 0810 | Corin | Spring. First cart out after the thaw. | `8df59c64` |
| 0855 | Narrator | You've picked the cart. | `ff738762` |
| 0811 | Corin | Months yet. You'll be sick of the sight of me long before. | `8eefaec5` |
| 0856 | Corin | It's a good coat. | `20464c7b` |
| 0857 | Corin | ...Leave it there, will you? Just for today. | `68d9c15d` |
| 0858 | Corin | No. | `b8b9f136` |
| 0859 | Corin | That's what I was afraid of. | `f55d215a` |
| 0127 | Corin | One more thing, and you can hit me for it. I put your name down as well. | `79cfed8f` |
| 0727 | Corin | You'd have said no. You always say no. Then Bram says it again, in case you've changed your mind. | `487a84ca` |
| 0728 | Corin | No. You're not. That's why I wrote it for you. | `e00b6a3e` |

### The duel

| No. | Who | Line | Id |
|---|---|---|---|
| 0136 | Morrowen | No. That isn't how it went. *(recorded already: morrowen_loss_01)* | `morrowen_loss_01` |

### After the duel

| No. | Who | Line | Id |
|---|---|---|---|
| 0137 | Corin | All right, all right! Your year, Sprout. Signed cards by the merchant carts, everyone, while I'm still cheap! | `63a8b3e3` |
| 0872 | Corin | And you. Carts, when Bram's done fussing. I've something to show you, and it won't keep. | `d978ad5e` |
| 0138 | Bram | Not bad, Sprout. You've remembered more of what I taught you than I expected. | `9ee6ce66` |
| 0143 | Narrator | (Everything you remembered of Bram's teaching is kept in the menu, under How to Duel.) *(on the screen only: don't record)* | `e83bb17b` |
| 0730 | Bram | One more for the box. The salamander out of the taproom hearth: twenty years asleep in my fire. | `3a3b7056` |
| 0878 | Narrator | It opened an eye at me this morning. | `f0d27cc5` |
| 0879 | Bram | Did it. | `a2fc873b` |
| 0731 | Bram | One Totem's a lesson. Two's a duel. | `419547f6` |
| 0860 | Narrator | (Bram's starter box holds twelve cards. A full deck is sixty, and you'll have one before long.) *(on the screen only: don't record)* | `57a90e28` |
| 0732 | Narrator | (The Hearth Salamander takes the place of one of these. Which?) *(on the screen only: don't record)* | `5689e34d` |
| 0861 | Narrator | (Every duellist has one skill, and it works by itself, once a duel.) *(on the screen only: don't record)* | `aadf6bde` |
| 0733 | Narrator | (You know two. Which will you duel with today?) *(on the screen only: don't record)* | `b1d9fccb` |
| 0139 | Bram | Now you've got a deck in your hands, you might find a few folk around the village willing to give you a friendly game. | `c25289ad` |
| 0140 | Bram | Tam's always up for a duel when the mill isn't keeping him busy. And don't underestimate old Nell. She's been playing cards since before I knew which end of a deck to hold. | `d9c77e16` |
| 0141 | Bram | Tam'll be down at the mill this time of day. You can't miss the wheel. | `5336ded8` |
| 0701 | Bram | Go on. Lose a game or two. It's cheaper today than it'll ever be again. | `d3b6ca17` |

### Corin evening

| No. | Who | Line | Id |
|---|---|---|---|
| 0145 | Corin | Go on. Bram'll be looking for you. | `f840fa3d` |
| 0146 | Corin | Don't. I'm not sulking. I'm resting my pride. | `e8ffe097` |
| 0147 | Corin | You know the worst bit? You didn't even look surprised when you won. | `18dbf404` |
| 0767 | Corin | And your name's on the stake already. Under mine. I looked. | `59d5aa42` |
| 0155 | Corin | Wait— | `6bfca28c` |
| 0862 | Corin | You never asked. About the second sheet. | `ba900348` |
| 0149 | Corin | Mam's note falls due in the spring. Two years clerking for the House and they write it off. *(said in 2 places: one recording)* | `fb6bf37d` |
| 0863 | Corin | That's all it says. Don't tell her. She thinks I want to go. | `b23cc01a` |
| 0820 | Corin | When we were eight I went through the ice, and you came in after me, boots and all. All I remember is your hand, not letting go. I never said thank you. | `1b047df7` |
| 0156 | Corin | Here. Best button in Ashford. When I'm rich and horrible in the city, you can sell it and buy a cow. | `d1a34606` |
| 0734 | Narrator | That's off your new coat. | `7ea80480` |
| 0735 | Corin | It's got five. It only needs four. | `78c11e11` |
| 0817 | Corin | Hold still. You're crooked. | `fdf222e5` |
| 0818 | Corin | Done up to the chin, every day I've known you. You'll have noticed I never ask. | `39a2e4f1` |
| 0821 | Corin | Twenty years old, and you still can't keep a collar flat. | `f67ece4a` |
| 0822 | Narrator | (The collar was straight. His hand wasn't letting go.) | `1ccda52b` |
| 0827 | Narrator | (I could have said it then. So could he.) | `fad20d5f` |
| 0736 | Corin | There's room on the cart when I go. I'm only saying it so I've said it. | `9ee58f36` |
| 0158 | Corin | Course you will. I'm wonderful. | `0e19a7f4` |
| 0159 | Corin | ...Me too. Shut up. | `5145c976` |
| 0160 | Corin | I'll hate it in a warm room, with dinner. You'll hate it here, in the cold, with Bram. | `0d07e079` |
| 0737 | Corin | Go on. Before I say something we'd both have to pretend I didn't. | `c70445b0` |
| 0738 | Narrator | (I turned the button over in my pocket, and sat there longer than I'd any reason to.) | `a9198cbd` |

### Corin wall

| No. | Who | Line | Id |
|---|---|---|---|
| 0148 | Corin | I was showing off for the crowd beautifully. There's a difference. You'll understand when you're famous. | `d72ec0c8` |
| 0739 | Corin | Every year. Me bowing like an idiot, and you at the rope, clapping first so the rest had to. Don't think I never saw. | `bf711776` |
| 0150 | Corin | That's the clerkship, Sprout. Not the warm rooms. | `d483dd33` |
| 0864 | Corin | That's the clerkship, Sprout. All of it. | `b1f3375e` |
| 0740 | Corin | You're the only one I've told. Late, I know. | `4122d13f` |
| 0151 | Corin | Don't tell her. She thinks I want to go. | `b5f99702` |
| 0152 | Corin | We were eight. I went through the ice and you came in after me without even taking your boots off. Bram tanned you for ruining them. | `97f06d29` |
| 0741 | Corin | All I remember is your hand. Black water, and then a hand, and it wasn't letting go. | `6b85ac98` |
| 0742 | Narrator | I'd do it again. | `854aaedc` |
| 0743 | Corin | I know you would. Boots and all. | `eef98071` |
| 0153 | Corin | Never said thank you. So. There. | `0afaf3e0` |
| 0154 | Corin | Don't go on about it. | `03d1bba0` |

### Corin two desks

| No. | Who | Line | Id |
|---|---|---|---|
| 0744 | Corin | I had a picture of it. Two desks. You doing the sums, because you can. Me doing the talking, because you can't. | `00e017dd` |
| 0745 | Corin | I looked at that picture most of the winter. Then I looked at Bram, and wrote your name anyway. | `e01bbf34` |
| 0746 | Narrator | (I'd have been good at the sums.) | `7bd6ddfe` |

### Rematch spec

| No. | Who | Line | Id |
|---|---|---|---|
| 0776 | Tam | You can watch. She does this every morning. | `af08b225` |
| 0777 | Tam | Not enough on her own. Not since the Shards went bad. | `7f226d39` |
| 0778 | Tam | There. Hear that? That's a mill that's paying. | `fd88d20f` |
| 0779 | Tam | Till midnight, anyway. | `d20cc093` |
| 0780 | Tam | She likes you. She doesn't like anybody. | `d7e89349` |
| 0781 | Narrator | (Maudie's. I can tell by the crust.) | `7110456a` |
| 0782 | Narrator | (Dirt still on it. One of Hob's nine.) | `c66b60ce` |
| 0783 | Bram | Nobody saw anybody. Understand? | `accb3b70` |
| 0784 | Narrator | (Hob's Burrowmole is with your cards. You'll see it when the Deck page opens.) *(on the screen only: don't record)* | `c17523f0` |
| 0785 | Narrator | (Tam's copper, from the stall. I meant to give it him after the dancing.) | `791c7f6c` |
| 0786 | Ned | It did. Nobody sings the last verse now. My gran wouldn't have it sung on a night like this. | `00e8787d` |
| 0787 | Ned | Seven at the table when the old sky's done, and a chair at the bottom for the one who owes none. | `07c49ce2` |
| 0788 | Ned | Bad luck, she said. Never said for who. | `1c3b36eb` |
| 0789 | Bram | I know it. | `cb93e0f6` |
| 0790 | Bram | Don't ask him to sing it. | `112f0c60` |
| 0791 | Mr Hendry | Twenty-one. I make it twenty-one roofs. Is that right? | `e5dfacdb` |
| 0792 | Mr Hendry | The inn's paid. I'm not to count it. | `b09ae989` |
| 0793 | Mr Hendry | Lucky inn. | `85ada891` |
| 0794 | Mr Hendry | Thank you. Nobody else would say. | `cb52c4e4` |
| 0795 | Mr Hendry | Hendry, clerk to the House. I'm to count by daylight and be over the pass by dark. | `0e27bbbc` |
| 0796 | Mr Hendry | They told me Ashford would be quiet. | `9f142ae9` |
| 0797 | Mr Hendry | Happy Lantern Night. | `430c5deb` |
| 0798 | Mr Hendry | I mean it. | `a2c62187` |
| 0799 | Narrator | (Another riddle on the barrel. He's never left two in a day.) | `da6b1400` |
| 0800 | Bram | Last festival of the Age. No sense saving it. | `9c917239` |
| 0801 | Maudie | Off to the city, my Corin. Warm rooms and a desk. I'll not stand in his way. | `994dd1a2` |
| 0807 | Maudie | Found you, did he? Good. I've told him: go, and don't you dare look back. | `669a62d2` |
| 0751 | Narrator | (Three cards on the barrel by his stool, laid out like the end of a game. He's left me one every festival. One turn wins it.) | `1a86c106` |
| 0768 | Corin | They can't light it without you, you know. | `9dc7c4b1` |
| 0752 | Bram | The open place. Took me a winter to see that, the first time. | `99b6e393` |
| 0753 | Narrator | (More of Bram's Riddles are on the title screen: each is one turn to win.) *(on the screen only: don't record)* | `bac0f2d1` |
| 0754 | Narrator | (Every winner's name, cut in with a knife. Hob, the year it rained. Then Corin. Corin. Corin. Not one of them is Bram's.) | `1cc21172` |
| 0755 | Narrator | ({name}. Under Corin's three.) *({name} is the player's name; don't record)* | `368260a7` |
| 0756 | Narrator | (Knife cuts in the timber behind it, small and neat, in rows. Twenty-two. I've moved this barrel a hundred times and never once looked.) | `48490d0e` |
| 0769 | Bram | You counted them yesterday. | `b1903f90` |
| 0770 | Maudie | Go on. I'll mind it. | `c158f895` |
| 0771 | Maudie | And if you see my Corin, he's not too grand yet to carry a tray. | `c1d0acf7` |
| 0757 | A villager (at Tam's stall) | Two, Sprout. One's for the bailiffs, if they've the nerve. | `c227d22e` |
| 0758 | A child (at Tam's stall) | Is Tam dancing? Tam can't dance. | `37431778` |
| 0759 | Maudie | That's my loaf he gave you. I can tell by the crust. | `ba10ae5e` |

### Midnight to answer

| No. | Who | Line | Id |
|---|---|---|---|
| 0162 | Narrator | Midnight. The chapel bell counts twelve, and all of Ashford counts with it. *(said in 2 places: one recording)* | `af524e86` |
| 0163 | Corin | It's a good village, this. Don't tell anyone I said so. *(said in 2 places: one recording)* | `6cc63cca` |
| 0164 | Bram | Folk think we send them up for the gods. We don't. A lantern's for whoever's out in the dark, so they know which way is home. *(said in 2 places: one recording)* | `100ed536` |
| 0165 | Bram | Two thousand years. Wonder who'll be sitting up there tomorrow. *(said in 2 places: one recording)* | `88e93062` |
| 0166 | Bram | It shouldn't. It always seems to. *(said in 2 places: one recording)* | `588a58d0` |
| 0167 | Bram | Write and tell them. See who writes back. *(said in 2 places: one recording)* | `98cd5e76` |

### Midnight lanterns on

| No. | Who | Line | Id |
|---|---|---|---|
| 0168 | Corin | Bram. Is it meant to do that? | `2ad141ae` |
| 0169 | Narrator | Screams finally break the silence. | `e0f0b9dd` |
| 0170 | Bram | Inside! Everyone inside! Sprout, the inn. Now! *(said in 2 places: one recording)* | `addc9d9d` |

### The cart falls

| No. | Who | Line | Id |
|---|---|---|---|
| 0171 | Tilly | Corin! CORIN! | `8770f0ae` |

### The heave

| No. | Who | Line | Id |
|---|---|---|---|
| 0172 | Corin | Sprout! My leg— it's under the axle— I can't— | `fb737bd8` |
| 0173 | Corin | I'm all right. I'm all right. | `0d09f0e8` |

### The white light

| No. | Who | Line | Id |
|---|---|---|---|
| 0174 | Corin | It came to you. *(said in 2 places: one recording)* | `7cb44f85` |
| 0175 | Corin | It just came to you. *(said in 2 places: one recording)* | `b4910e41` |

### Close your fist

| No. | Who | Line | Id |
|---|---|---|---|
| 0176 | Bram | Close your fist. Don't look at it. Hide it. Now. *(said in 2 places: one recording)* | `d2444625` |

### Herald 3d

| No. | Who | Line | Id |
|---|---|---|---|
| 0177 | Hob | Lost half the barley. Found nine cards in the cabbages. Can't tell if that's a good trade. *(said in 2 places: one recording)* | `301a2d70` |
| 0178 | Bram | A Pale Herald. Morrowen's own. Head down. Hand in your pocket. *(said in 2 places: one recording)* | `e6ff291c` |
| 0179 | The Pale Herald | The Age is turned. The Turning year begins. I am the witness. I record the current holders of the seven Dominion Seats, subject to open challenge. Let the contenders be counted. *(recorded already: herald_21)* *(said in 2 places: one recording)* | `herald_21` |
| 0180 | The Pale Herald | Solhaven, for Solmaris: Ser Aldric Vane. *(recorded already: herald_03)* *(said in 2 places: one recording)* | `herald_03` |
| 0181 | The Pale Herald | Glyphmere: Magister Tobias Crane. *(recorded already: herald_09)* *(said in 2 places: one recording)* | `herald_09` |
| 0182 | The Pale Herald | The Covenant updates. An eighth Seat is forged. The holder of the Last Seal claims this position. Unmarked by any god, until challenged and broken... they are witnessed. I name the Unsworn. *(recorded already: herald_22)* *(said in 2 places: one recording)* | `herald_22` |

### Dawn hub

| No. | Who | Line | Id |
|---|---|---|---|
| 0184 | Bram | The Covenant's shadow. The gods send it to keep the rules they wrote for themselves. | `f82c4685` |
| 0185 | Bram | It doesn't judge, and it doesn't fight. It just records who dies, who owes what, and who holds a Champion's mark. | `a97c0b5c` |
| 0186 | Bram | Because a Champion's mark brings duels, armies, and gods to your doorstep. And Ashford doesn't even have a wall. | `143607de` |
| 0187 | Bram | And they never knew. Twenty years I kept it from them, and that thing's told all of Veyl before breakfast. | `6275a85c` |
| 0188 | Bram | No. We can't. Come back inside. We have to pack. | `f528c5bc` |
| 0189 | Bram | Not in daylight, though. That thing tore through every Ward I've laid on this valley in twenty years. Anything with the Sight could pick you out from the ridge right now. | `c0957fc1` |
| 0190 | Bram | I need the day to put them back over the tunnel. We go after dark. | `c6c8babd` |

### The taproom

| No. | Who | Line | Id |
|---|---|---|---|
| 0191 | Bram | Thirty years with cards, and I never saw one with nothing on it. | `e0d21e5d` |
| 0192 | Bram | Nothing I can see. That's what frightens me. | `7009ca5c` |
| 0193 | Bram | I know I'm frightened of it. That'll have to do for today. | `18817d05` |
| 0194 | Bram | Solhaven, then. Before the new moon. | `71ffcbbd` |
| 0195 | Bram | You always wanted the Sun Court. I'd have given a lot for you to want something else. | `fa64fa42` |
| 0196 | Bram | You never wanted Solhaven. Seems Solhaven wants you. | `66fc8bcb` |
| 0197 | Bram | As if you'd get past the end of the lane without me. | `dcfd403b` |
| 0198 | Bram | No. *(said in 2 places: one recording)* | `b8b9f136` |
| 0199 | Bram | We go in the morning. Eat something. | `48094fe6` |

## Ashford: the midnight and dawn films

### Lines

| No. | Who | Line | Id |
|---|---|---|---|
| 0830 | Tilly | Every day. | `acae2b1b` |
| 0831 | Corin | Is it meant to do that? | `ea2e7b3d` |
| 0832 | Bram | Not yet. | `c524cdf0` |
| 0833 | Corin | Go. | `0e2e83a3` |
| 0834 | Corin | Tilly. Give us your hand. | `c22943de` |
| 0200 | Krell | Good evening. I hold the foreclosure notes for twenty-one properties in this valley. *(said in 2 places: one recording)* | `4547bec0` |
| 0201 | Krell | By the authority of Caldus Sterne and the House of Ironvault, the terms are as follows. Every roof but the inn's is forfeit tonight. *(said in 2 places: one recording)* | `3859602f` |
| 0202 | Krell | Alternatively, you may surrender one card, the white one, and the notes are burned. I will wait five minutes. *(said in 2 places: one recording)* | `297bbf7f` |
| 0203 | Sterne's clerk | Four thousand crowns. Paid in full, and sealed. *(said in 2 places: one recording)* | `814c7e8d` |
| 0204 | Tam | It fell due at midnight. Take the mill, Huntmaster. It's yours. But you leave the people out of this. *(said in 2 places: one recording)* | `6be23f6b` |
| 0205 | Tam | The one you're looking for, the Unsworn, they fled over the northern ridge hours ago. *(said in 2 places: one recording)* | `ea1e04d2` |
| 0206 | Krell | A brave lie, Miller. But you're a terrible card player. *(said in 2 places: one recording)* | `1dff3e7e` |
| 0207 | Krell | You put your body between my hounds and the inn before you even opened your mouth. *(said in 2 places: one recording)* | `b237f879` |
| 0208 | Krell | Guards, search every building. Collect every note. If they don't have the coin, take the property. *(said in 2 places: one recording)* | `2fd7ff64` |
| 0209 | Tam | I challenge the debt, Huntmaster! Under the Covenant, you cannot refuse a drawn hand. *(said in 2 places: one recording)* | `d7ac63d9` |
| 0210 | Krell | Fair enough, Miller. I can't refuse you. But the stakes are mine to set. *(said in 2 places: one recording)* | `a3d7f9a9` |
| 0211 | Krell | And I'd rather nobody else in this valley tried it. So: your life. Draw your Essence. *(said in 2 places: one recording)* | `0501a6b6` |
| 0212 | Nell Hayes | Tam! *(recorded already)* *(said in 2 places: one recording)* | `fad059d8` |
| 0213 | Krell | The debt is settled. Search every building. Start with the Crooked Lantern. Whatever's still standing stays standing; it's worth more that way. *(said in 2 places: one recording)* | `ff59788c` |
| 0214 | Krell | If anyone interferes, subdue them. I want the white card, not a heap of ashes. *(said in 2 places: one recording)* | `23e6dd63` |
| 0215 | Bram | Go through your cards when we stop. Cut what didn't earn its keep. That's most of duelling. *(said in 2 places: one recording)* | `64ebd85f` |
| 0216 | Bram | There she is. Solhaven. *(said in 2 places: one recording)* | `ddc69d86` |

## Ashford: the waking, the dawn, that day, the Reckoning, the tunnel, the look back

### Awakening

| No. | Who | Line | Id |
|---|---|---|---|
| 0217 | Bram | Thank the Courts. I've sat here counting your breaths since midnight. | `9b8503be` |
| 0218 | Bram | Listen to me. I meant to tell you this a bit at a time, a winter at a time. Last night spent all the winters at once. | `3ff13c82` |
| 0219 | Bram | Twenty years I've told you I found you in the snow. That's true. It just isn't all of it. | `cb6a8d57` |
| 0220 | Bram | The collar. The cellar. Keep your head down. None of that was manners, Sprout. It was so nobody would ever come looking for you. | `b6fae424` |
| 0221 | Bram | Every day of them. Be as angry as you like. Just be angry and listening. | `e7ee91fd` |
| 0222 | Bram | Nothing I'll let finish you. Breathe. | `7d4dd544` |
| 0223 | Bram | Twenty years I've waited to hear you say something like that. I'd hoped it'd be about the inn. | `332d552c` |
| 0224 | Narrator | Looking for me. Who'd come looking for me? | `27ea38d3` |
| 0226 | Bram | Innkeeping was a coat I put on. So's the name. But keeping you safe... that was the truest thing I've ever done. | `6de4e8af` |
| 0227 | Bram | I can't tell you all of it yet. The powers I served burned kingdoms. I wanted to stop. And I wanted you to just be a boy. | `adecfd32` |
| 0228 | Bram | I kept you away from magic because magic wants you. A deck in the cellar, Sparks so spent they'd barely answer, and my hand over yours. Never the deep draw. | `1c8bd1b1` |
| 0229 | Bram | Channelling Essence properly would wake you up and light a beacon for every god in Veyl. | `0d4f2cc5` |
| 0230 | Bram | Then the dreams came back. A master I'd not heard from since the night I found you. I meant to teach you slowly. That card didn't wait. | `37347187` |
| 0702 | Narrator | What exactly did I catch out there? What is that card? | `27f6b4e6` |
| 0231 | Bram | The most dangerous thing in Veyl. A blank space at the bottom of the Covenant. The Last Seal. | `b1347e5c` |
| 0232 | Bram | The gods didn't make this world. They borrowed it. The Covenant's the loan. | `4212b1ef` |
| 0233 | Bram | Enough that every god in Veyl will want it, and every bank that lends to them. That's all you need tonight. | `fec5548e` |
| 0235 | Narrator | But the mark burned like fire. I thought it was going to kill me. *(said in 2 places: one recording)* | `6593ef9c` |
| 0236 | Bram | I thought so too. That card should have stopped your heart, but it didn't. Tell me, how do you feel now? Is the mark burning? | `80cf7a48` |
| 0237 | Narrator | No... I feel fine. Actually... I feel better than I ever have. | `f4918c63` |
| 0238 | Bram | I was afraid of that. The seal isn't just a piece of paper, Sprout. It's a lock. And last night something turned the key. | `2b930894` |
| 0802 | Hob | Bram! Bram, get out here. There's something stood in the mist. | `f4573c31` |
| 0240 | Bram | We're out of time. Keep your head down, and whatever happens out there, do not draw your deck. | `b1f7b68f` |

### That day

| No. | Who | Line | Id |
|---|---|---|---|
| 0241 | Narrator | The white card last, wrapped in a handkerchief, buttoned into the inside pocket. | `fc266666` |
| 0242 | Bram | Twenty-two marks. One for every roof in Ashford. I cut them the year we came, and I've never once had to use them. | `5e980860` |
| 0243 | Bram | Sundown. We go at sundown. | `fdbec03b` |
| 0244 | Bram | The far side of the hill, under the thorn trees. Nobody's walked that bank in a generation. | `a1246ccc` |
| 0245 | Bram | Ironvault wants roofs and a card. It doesn't want a village full of corpses: corpses don't pay interest. | `992516e2` |
| 0246 | Bram | They'll be frightened. They'll be all right. | `3eacce9b` |

### Reckoning

| No. | Who | Line | Id |
|---|---|---|---|
| 0247 | Bram | She's early. | `4c812a1a` |
| 0248 | Bram | She's hours early. | `990dfab9` |
| 0703 | Narrator | Bram, he can't win that. He knows he can't win that. Let me go. | `93779877` |
| 0250 | Bram | I know, Sprout. And Tam knows what he's sacrificing, and why. | `045dd4ef` |
| 0251 | Bram | If you go out there, you won't save him. You'll give Krell exactly what she came for, and his sacrifice will mean nothing. | `7aa0a391` |
| 0252 | Bram | He's buying us time. We honour that by using it. | `c393dcde` |
| 0253 | Bram | Through the tunnel, now. I dug it the year we came to Ashford. Don't let Tam's hand go to waste. | `859baa2c` |

### Look back

| No. | Who | Line | Id |
|---|---|---|---|
| 0254 | Corin | Found your rabbit-hole when we were ten. Never told him I knew. | `2b1d1ef0` |
| 0255 | Corin | I'm staying, Sprout. My mam's still down there. Nell and Tilly need someone too. We all swore to keep you hidden, and I'm not walking away now. | `d5cb6a3f` |
| 0256 | Corin | And I'd only slow you down on that. Mam's patched it. It'll mend. Just not by tonight. | `dca14b47` |
| 0257 | Corin | That clerkship Ironvault offered me... maybe I can use it to find out how to make the House answer for this. You get clear. I'll see you in the city. | `c6c4773a` |
| 0258 | Corin | ...Keep that. Sell it, I said. Don't you dare sell it. | `5ecd8960` |

## Thornwood: Bram's shelter, his lesson, the morning

### Night

| No. | Who | Line | Id |
|---|---|---|---|
| 0259 | Narrator | What is this place? I thought we were going to keep moving. | `64d09fa5` |
| 0260 | Bram | An old shelter. Built into the hillside; you'd never find it from the path. I made sure of that. | `baaf9de0` |
| 0261 | Bram | We should be safe here for tonight. We won't stay long, just enough time to eat, sleep and get our strength back. Then we're on our way again. There are provisions inside. | `909c6154` |
| 0262 | Narrator | Bram shuts the door behind them and tests the latch. There is no fire, no lantern, and no window for an enemy to watch. | `1ee2468d` |
| 0263 | Narrator | You can do that? You never used magic at the inn. | `7771ae8d` |
| 0264 | Bram | A little heat, kept where it belongs. No flame, no smoke, no glow for a tracker to follow. | `b2be0a38` |
| 0265 | Bram | And at the inn I had good reason not to draw attention. Eat before it goes cold. | `a2e5c2b0` |
| 0266 | Narrator | Bram... what happened to Tam? | `46044df8` |
| 0268 | Bram | I don't know what happened to Tam after we went below. I won't pretend otherwise. | `16821a07` |
| 0269 | Bram | Tam ground my flour from the day I opened the inn. Never once weighed it in his own favour. | `b78bec74` |
| 0267 | Narrator | And a tunnel. And this place, stocked and waiting. What else haven't you told me? | `91eb1131` |
| 0270 | Bram | Aye. I prepared a way out. I hoped it would never be needed. | `9153ad9b` |
| 0271 | Bram | As for the rest... you deserve answers, Sprout. You do. But answers won't stop Krell's hounds when they find our trail. | `abc7537a` |
| 0272 | Bram | Maybe. And then she'd have known exactly what I am, and you'd be in a cage tonight instead of in here. | `0317a761` |
| 0273 | Bram | I chose. Hate me for it if you need to. Just eat while you do. | `4a0b2bc4` |
| 0274 | Bram | I heard it too. | `9df60db4` |
| 0275 | Bram | You'll hear it for a long while. | `bc16e0bf` |
| 0276 | Bram | It gets quieter. It never goes. | `33a5f0ec` |
| 0277 | Bram | That I can do. That's the one thing I'm sure I can do. | `ebf9da70` |
| 0278 | Narrator | Then tell me what I need to know. Just that much. | `25333cd9` |
| 0280 | Bram | That card's no duelling card. Keep it hidden. Don't play it, don't show it, and don't let anyone take it. | `0500755d` |
| 0281 | Bram | The rest of what I know has waited twenty years. It can wait one more night. | `18c21f16` |
| 0282 | Bram | I lived by a deck once, up and down the kingdoms. I'm not proud of all of it. | `ca54f44b` |
| 0283 | Bram | The one I gave you on the green was only a start. Now you need a hand you can trust when I'm not there to tell you what to do. | `89cba161` |
| 0284 | Bram | Sixty cards in each: a proper deck. Choose one, and I'll teach you what matters. | `36bd2725` |
| 0285 | Bram | Not that one. These walls will hide a practice hand. They'll not hide that. | `9b5424db` |
| 0286 | Bram | Ordinary cards. | `6dbc9757` |
| 0287 | Bram | Corin taught you to swing. Tonight you learn to wait. Essence you keep back on your turn is still there on theirs, to answer with. | `5c65ad8e` |

### Choose

| No. | Who | Line | Id |
|---|---|---|---|
| 0288 | Bram | And yes. I know what that thing on the green called you. I heard that word long before it did. | `3926c820` |
| 0289 | Bram | That one. | `6f90dc6b` |
| 0290 | Bram | Yes. That suits you. | `f337bcce` |

### Lesson

| No. | Who | Line | Id |
|---|---|---|---|
| 0291 | Bram | Hm. | `888f0f7d` |
| 0292 | Bram | Not bad. | `cea452e2` |
| 0293 | Bram | I said I'd teach you. I never said I'd be soft about it. | `6a7302e4` |
| 0294 | Bram | Essence keeps you moving. Totems hold the field. Rites change a moment. Wards punish an opening. Remember what each is for. | `89dfb08d` |
| 0295 | Bram | And power means very little if you don't know when to hold it back. | `3cc39afd` |

### After lesson

| No. | Who | Line | Id |
|---|---|---|---|
| 0296 | Narrator | And the other things? Who you really are, and where I... | `375d5a9d` |
| 0297 | Narrator | Bram's hands aren't steady. He hasn't slept since the festival. | `f4c462a8` |
| 0298 | Narrator | ...Not tonight, then. | `551fd19b` |
| 0299 | Bram | Not tonight. | `8ad1c785` |
| 0300 | Bram | Thank you, Sprout. | `768385f9` |
| 0301 | Bram | You've learned enough to make it through a fight without me. Get some sleep. At first light, we move. | `2f4e60b4` |

### Morning

| No. | Who | Line | Id |
|---|---|---|---|
| 0302 | Bram | Stay close. The city is our best chance of finding someone who understands the old Covenant, and of getting lost in a crowd before Ironvault catches up. | `a78b8c35` |

### Cot blanket

| No. | Who | Line | Id |
|---|---|---|---|
| 0803 | Narrator | (A cot blanket, folded small, and a tin cup no bigger than my fist. Older than anything else on these shelves.) | `c6ea6047` |
| 0804 | Bram | First thing I put on that shelf. You were smaller then. | `cb5008e1` |

## Thornwood: the road, the ridge

### The road

| No. | Who | Line | Id |
|---|---|---|---|
| 0303 | Dask | No. | `b8b9f136` |
| 0304 | Dask | No, that was it. That was all of it. | `2f03f4f4` |
| 0305 | Dask | Eleven years Mam's been paying it. You were the whole note. | `3728e996` |
| 0306 | Dask | Caldus Sterne wants that card. Do you understand? Everyone on this road's going to know your face. | `6f609fed` |
| 0307 | Dask | ...Why? | `6eaf9ca0` |
| 0308 | Dask | Home. | `d861c1a4` |
| 0309 | Dask | Right. | `fbc63d40` |
| 0310 | Bram | Ironvault holds a note on half the mothers in Veyl, Sprout. You can't let them all off. | `6264a657` |
| 0311 | Bram | ...Doesn't make you wrong. | `08f39741` |
| 0312 | Bram | He would. | `fe9fa518` |
| 0313 | Bram | He'd have sent him off with a loaf as well. | `d8be38eb` |
| 0314 | Bram | Sterne. | `742ee239` |

### Hound sign

| No. | Who | Line | Id |
|---|---|---|---|
| 0805 | Narrator | Bram. | `b9ddc4bc` |
| 0316 | Bram | One hound. Young, by the size of it. | `b3b2eab0` |
| 0317 | Bram | It's been up and down this road since first light. Someone's let it off the lead to find us. | `0236c5af` |
| 0318 | Bram | Keep walking. Don't run. A hound that's chasing gets braver with every step. | `ae79d424` |

### Ridge vow

| No. | Who | Line | Id |
|---|---|---|---|
| 0319 | Narrator | Krell's going to answer for Tam. Her, and whoever sent her. | `d9f3165f` |
| 0320 | Narrator | I just want to be somewhere she can't follow. And then I want to go home. | `e58807f1` |
| 0321 | Narrator | I want to know what this mark is. All of it. Then I'm going back for them. | `f2718222` |
| 0322 | Bram | We'll come back, Sprout. I swear it on the Lantern. | `a93fc45d` |

### Meeting Dask

| No. | Who | Line | Id |
|---|---|---|---|
| 0323 | Dask | Stay there! Krell's put a price on the pair of you. I stake her paper on this. | `a6073df8` |
| 0324 | Dask | Bring you in and she clears my mam's note. And I'm not going home to Mam without trying. | `c6033890` |

## Solhaven: the films

### At the gate

| No. | Who | Line | Id |
|---|---|---|---|
| 0325 | Narrator | Three days after the fire, you reach Solhaven with the smoke still in your clothes. So does everyone else on the road. | `d4d6c56d` |
| 0326 | Ysa | Two days we've waited at this gate. They let the pilgrims through. Not us. | `59b6ddea` |
| 0327 | Another refugee | We pray to the Rootmother where we're from. Seems that's the wrong god this year. | `83c9a0b6` |
| 0328 | Warden Hale | Gate's closed. During the Turning, by the Hierarch's order, Solhaven admits sun-marked pilgrims and nobody else. | `d18fcd14` |
| 0329 | Bram | We're not pilgrims. | `7875a3f0` |
| 0704 | Bram | Collar, Sprout. I know what I've always said. Show him. | `38b3d18e` |
| 0330 | Narrator | You pull your collar aside. The mark on your neck glows white. | `224da3e3` |
| 0331 | Warden Hale | They sell those in the Shardlands. Paint and a pinch of Spark-dust. Crown a dozen. | `f4fa0b76` |
| 0332 | Bram | A Pale Herald called this one by name. In front of a whole village. | `5c587b61` |
| 0333 | Warden Hale | Then it won't mind being tested. | `197b479b` |
| 0334 | Warden Hale | Circle's there. | `738d20da` |
| 0335 | Warden Hale | Because a god's as strong as the people praying to her, and this is the year she needs every one. | `3d4769db` |
| 0336 | Warden Hale | That's the Hierarch's arithmetic. Not mine. Circle's there. | `fb834773` |

### Through the gate

| No. | Who | Line | Id |
|---|---|---|---|
| 0337 | Warden Hale | Not paint. | `8316161e` |
| 0338 | Warden Hale | The gate's open to you, and whoever's with you. | `99c2e1d9` |
| 0339 | Warden Hale | The Hierarch's orders are — | `95120507` |
| 0340 | Narrator | You hold his eye. He's just opened his gate for a mark on your neck. | `1078b674` |
| 0341 | Narrator | Behind you are people whose homes burned the same night yours did. | `2f90e30e` |
| 0342 | Warden Hale | Open it. All the way. | `90a98852` |
| 0343 | Warden Hale | Get them off the road before His Grace is up. | `cd93875a` |
| 0344 | Ysa | What's your name? | `c88dda5d` |
| 0345 | Ysa | I'll teach it to the boy. | `e614b352` |
| 0346 | Warden Hale | Children, and one grown-up with each. That's my limit, and it's past the Hierarch's. | `e03f2d08` |
| 0347 | A refugee | That's my sister's girl. Go on, love. Go on. | `9f797736` |
| 0348 | Warden Hale | Don't thank me. Thank whatever chose you. | `849af090` |
| 0349 | Warden Hale | I've my orders. | `bca4cf5b` |

### The wagon

| No. | Who | Line | Id |
|---|---|---|---|
| 0350 | The horse-trader | Wagon, lamp hook, one mule. Mule's called Turnip. He bites. | `af3c0fe3` |
| 0351 | Bram | Hard? | `a419541a` |
| 0352 | The horse-trader | Not hard. | `f80f80a3` |
| 0353 | Bram | The Crooked Lantern. | `7ad2c463` |
| 0354 | Bram | That's the last of my money. We sleep here, we eat here, and you sort your cards on the tailboard. | `660934e6` |
| 0355 | Narrator | Turnip bites your sleeve. Not hard. | `84f502e1` |
| 0356 | Bram | In the morning, the Sun Court. | `680e60de` |
| 0357 | Bram | Hiding's done, Sprout. I saw to that at the gate. From here you're either hunted, or you're entered. | `8968c043` |
| 0705 | Bram | Entered, nobody can touch you but in a Circle, with a Herald watching. Hunted, anybody can, anywhere. | `f7002bc5` |
| 0359 | Bram | So we go up the hill, you show them your collar, and you let the Hierarch talk. | `4cb7e7b9` |

### The thief

| No. | Who | Line | Id |
|---|---|---|---|
| 0360 | Wren | Sorry. Busy day. | `e5f979a3` |
| 0361 | Narrator | She's gone. A beat. Your pocket is empty. | `753f29b4` |
| 0362 | Bram | Your pocket! Go! I'll come round! | `87dbb2c1` |

### The alley

| No. | Who | Line | Id |
|---|---|---|---|
| 0363 | Wren | Right. Let's see what all the fuss is — | `eb58ab68` |
| 0364 | Narrator | The card flares white. Wren yelps and drops it, and it flies back through the air into your hand. | `51bd439a` |
| 0365 | Wren | Nobody said it bites. | `0eeed288` |
| 0366 | Wren | So I see. | `bf42975f` |
| 0367 | Wren | Nobody sends me. I go where the money is, and you're carrying more of it than I've ever seen. | `fd08c652` |
| 0368 | Wren | Here's a deal. Beat me, and I'll tell you what you're worth, and how many people know it. | `8a553e37` |
| 0369 | Wren | Lose, and you buy me dinner. | `19c84de7` |

### After the alley

| No. | Who | Line | Id |
|---|---|---|---|
| 0370 | Wren | All right. All right. A deal's a deal. | `09890724` |
| 0371 | Wren | Ten thousand crowns. Posted this morning in every black market from here to the Shards, for a blank Sigil and the hand that holds it. | `0a5ff485` |
| 0372 | Wren | Sealed with this. | `de04f08f` |
| 0866 | Narrator | She flicks you a wax seal: a coin crossed with a key. The same seal as on Tam's letter, and on Corin's. | `d01df3e1` |
| 0373 | Narrator | She flicks you a wax seal: a coin crossed with a key. The same seal as on Tam's letter. | `6cba0ce8` |
| 0374 | Bram | Ironvault. | `290a795c` |
| 0375 | Wren | Ironvault. And now everyone who can count to ten thousand is a hunter. | `8a23bfb5` |
| 0376 | Wren | I've just told you, which my fence won't love. | `86fe4c92` |
| 0377 | Wren | He doesn't pay for failures. He collects on them. | `3f990f0f` |
| 0378 | Wren | So. You need someone who knows where hunters drink. | `116baa85` |
| 0379 | Wren | I need someone they're more interested in than me. | `15f8b28f` |
| 0706 | Narrator | She tosses you a tin tag on a cord: her name, stamped, under a Shardlands fence's mark. | `dd477ab3` |
| 0380 | Wren | Keep it if you like. I've another. | `34acc66d` |
| 0381 | Wren | You shouldn't. That's what makes me useful. | `ea516a45` |
| 0382 | Wren | I know exactly how people like me think. | `9e02941c` |
| 0383 | Wren | I'm Wren. | `32e95706` |
| 0384 | Bram | I don't like it. | `b0ef678d` |
| 0385 | Bram | Your call, Sprout. | `400b1b51` |
| 0386 | Wren | Good. Board, and a tenth of whatever you win. | `f83c9ea5` |
| 0387 | Wren | I'll keep the accounts. | `d2011c79` |
| 0388 | Wren | Fair. | `0be4ef51` |

### The Sun Court

| No. | Who | Line | Id |
|---|---|---|---|
| 0389 | A courtier | That's the Unsworn? From one of the Shardland villages, I heard. | `fb658978` |
| 0390 | Another courtier | They pray to whatever falls on them, out there. | `56752371` |
| 0391 | The Hierarch | The Goddess welcomes every pilgrim, child. Even the ones she didn't send for. | `34b20506` |
| 0392 | The Hierarch | You'll present your mark, as the law requires. | `fe8bf25b` |
| 0393 | Narrator | You pull your collar aside; the mark glows white. | `6fa0141b` |
| 0394 | The Hierarch | Thank you. And you'll give that card into the Goddess's keeping, as any loyal subject of the Throne would. | `742b8aa8` |
| 0395 | The Hierarch | A blank Sigil in a farmhand's pocket is a danger to us all. | `2acbd7f3` |
| 0396 | The Pale Herald | The Covenant forbids it. *(to record, as herald_14.wav)* | `herald_14` |
| 0397 | Narrator | The hall goes silent. | `24a5be14` |
| 0398 | The Hierarch | Of course. I only meant to offer. | `0d306c5b` |
| 0399 | Ser Aldric Vane | Then let the Unsworn be tested, honestly. No challenger enters the Turning without the Sun Court's Trial. | `5ea88576` |
| 0400 | Ser Aldric Vane | I'll give it myself, before the whole city. Your Grace? | `f0863327` |
| 0401 | The Hierarch | As you wish, Ser Aldric. After the Trial of Light, as every pilgrim must. | `3b302efd` |
| 0402 | The Hierarch | If they pass it, the Court will enter their name. | `82c74743` |
| 0403 | Ser Aldric Vane | The Goddess spoke to you. I saw your eyes change. | `3843988e` |
| 0404 | Ser Aldric Vane | She hasn't spoken to me in a month. | `25324e1a` |
| 0405 | Narrator | He walks away before you can answer. | `2d75a24e` |

### Solmaris

| No. | Who | Line | Id |
|---|---|---|---|
| 0406 | Solmaris | Don't be frightened. Nobody else can hear us. *(to record, as solmaris_01.wav)* | `solmaris_01` |
| 0407 | Solmaris | I watched your village burn. Nobody there was praying to me, and I can't answer a prayer nobody says. *(recorded already: solmaris_02)* | `solmaris_02` |
| 0408 | Solmaris | And what I want from you, I can't take. The Covenant lets me ask. Nothing more. *(recorded already: solmaris_03)* | `solmaris_03` |
| 0409 | Solmaris | So I will offer. Give me that card, freely, and Ashford will stand again by the next new moon. Every roof. Every note paid. The mill turning. *(recorded already: solmaris_04)* | `solmaris_04` |
| 0410 | Solmaris | I can't give you back the miller. Morrowen keeps what she keeps. Everything else, I can. *(recorded already: solmaris_05)* | `solmaris_05` |
| 0411 | Solmaris | Nobody says yes the first time. *(recorded already: solmaris_06)* | `solmaris_06` |
| 0412 | Solmaris | Then keep my offer. It doesn't spoil. *(recorded already: solmaris_07)* | `solmaris_07` |
| 0413 | Solmaris | Something I have spent two thousand years making sure nobody found. And then it found you. *(recorded already: solmaris_08)* | `solmaris_08` |
| 0414 | Solmaris | I'll ask again, when you've seen what that card costs the people around you. *(recorded already: solmaris_09)* | `solmaris_09` |
| 0415 | Narrator | The light folds away and time comes back. Nobody else seems to have seen a thing. | `d301ad2d` |

### The trial

| No. | Who | Line | Id |
|---|---|---|---|
| 0416 | Liora | You're the Unsworn. I'm Liora. | `fcc20398` |
| 0417 | Liora | I keep the Trial. | `373dc9ec` |
| 0418 | Liora | I've kept it two years and never been nervous. I don't know why I am now. | `43131d9f` |
| 0419 | Liora | The mirrors set the board, and you must win within three turns. | `ca5d8361` |
| 0420 | Liora | If you get it wrong, they begin again. They're patient. | `59f4b07e` |
| 0421 | Liora | Your deck carries a Summon: a Demigod asleep in one card. | `87e64999` |
| 0422 | Liora | The mirrors have put it in your hand. It costs everything you have. | `95721366` |
| 0423 | Liora | You've passed. You may challenge the Sun's Champion. | `5d39e408` |
| 0424 | Liora | Every pilgrim who passes is given one. It has carried more than one Totem back from the dark. | `f9ae39d2` |
| 0425 | Liora | Can I tell you something? I'm not meant to. | `65aded28` |
| 0426 | Liora | The mirrors showed you twice. | `97822cb5` |
| 0427 | Liora | They've never done that. Not in any book I've read, and I've read all of them. | `64f45ccd` |
| 0428 | Liora | I don't know. | `acedd23e` |
| 0429 | Liora | I don't want to. | `2e665956` |
| 0430 | Liora | Nobody listens to acolytes. Tonight I'm glad of it. | `73b21303` |

### Twice

| No. | Who | Line | Id |
|---|---|---|---|
| 0431 | Liora | Once as you are. And once all in white. *(said in 2 places: one recording)* | `e04a76ea` |

### The spire

| No. | Who | Line | Id |
|---|---|---|---|
| 0432 | The crowd | ALDRIC! ALDRIC! ALDRIC! | `715199f4` |
| 0433 | Ser Aldric Vane | They say the sky fell on your village, and men with torches came after it. | `aec78a11` |
| 0434 | Ser Aldric Vane | I'm sorry. Nobody in this city will say so to you, so I will. | `2d1f5d46` |
| 0435 | Ser Aldric Vane | Whatever you are, I'll fight you fairly. It's the only promise anyone can make in this circle. | `a727676b` |
| 0436 | Ser Aldric Vane | Then she'll judge us both. | `376fecba` |
| 0437 | Ser Aldric Vane | Then she's speaking to someone. | `3eb6dfee` |
| 0438 | Ser Aldric Vane | I'm glad. | `764837fa` |
| 0439 | The Pale Herald | The Sun Court's Trial, by the Covenant. If the Unsworn wins, they may challenge for any Seat in Veyl until the Turning closes. Begin. *(to record, as herald_15.wav)* | `herald_15` |

### After the spire

| No. | Who | Line | Id |
|---|---|---|---|
| 0440 | The Pale Herald | The Unsworn is tested and found worthy. Challenge whom you will. *(to record, as herald_16.wav)* | `herald_16` |
| 0441 | Narrator | The light his fallen Totems shed gathers in your open hand and cools into a card: a lion of your own. | `7b591fe6` |
| 0442 | Ser Aldric Vane | My Lion's light, made yours. Treat it well. | `3b69bebc` |
| 0443 | The refugees | {name}! *({name} is the player's name; don't record)* | `b39d5bd6` |
| 0444 | The refugees | {name}! {name}! *({name} is the player's name; don't record)* | `cd9a39a5` |
| 0445 | The children | {name}! {name}! *({name} is the player's name; don't record)* | `cd9a39a5` |
| 0446 | Ser Aldric Vane | Who taught you? | `f6b2d777` |
| 0447 | Ser Aldric Vane | Then I'd like to meet him. | `c7320fbd` |
| 0448 | Ser Aldric Vane | Twenty years, I've trained. | `f72b9fa5` |
| 0449 | Ser Aldric Vane | She'll know of this before the sun sets. | `f838a18f` |
| 0450 | Ser Aldric Vane | Not from me. She'd have to ask. | `553a480b` |

### The writ

| No. | Who | Line | Id |
|---|---|---|---|
| 0451 | Ser Aldric Vane | He's gone without entering you. Until your name's in that book, Ironvault can take you in the street. He knows that. | `0b7549e5` |
| 0452 | Ser Aldric Vane | A Champion of the Court can enter a name as well as a Hierarch can. | `a11bd6b4` |
| 0453 | Narrator | He unpins a gold seal on a strip of white silk from his belt, turns it over once, and presses it into your hand. | `00d47193` |
| 0454 | Ser Aldric Vane | The Court's writ. Your name's in the book now, beside your mark, whatever His Grace thinks of it. Keep it close. They'll ask for it at the Throne. | `bc7480d2` |

### The vault

| No. | Who | Line | Id |
|---|---|---|---|
| 0456 | Narrator | That night, she's asleep under the wagon. Turnip hasn't bitten her. | `389ac2f6` |
| 0707 | Narrator | By the lamp, Bram has your white card out of your coat. On its blank face, faint, an eye in a ring of runes. | `5fe54376` |
| 0457 | Bram | I burned every word about you. Every word. | `1f72f21f` |
| 0458 | Narrator | He tucks the card back into your coat and stares into the dark for a long time. | `87a01251` |
| 0459 | Narrator | In the shadow of the wagon wheel, Wren is awake. | `3bf11743` |
| 0460 | Narrator | She heard. She says nothing. | `f7040f29` |

### Sterne

| No. | Who | Line | Id |
|---|---|---|---|
| 0461 | Krell | The Unsworn beat the Sun's knight. On the Sunspire, in front of the whole city. | `2915ecd5` |
| 0713 | Krell | And Ser Aldric entered them himself, with his own writ. | `d51f0b8b` |
| 0462 | Sterne | Good. *(to record, as morne_01.wav)* | `morne_01` |
| 0463 | Krell | Sir? | `d979b707` |
| 0464 | Sterne | Every Champion they beat is one we needn't. Let them do the work. What else? *(to record, as morne_02.wav)* | `morne_02` |
| 0465 | Krell | Ashford's closed. Nobody pointed. | `c92e65b5` |
| 0466 | Krell | We took the mill and the farms under the terms. The inn we burned. | `ac5bb9a2` |
| 0467 | Sterne | And the miller? *(to record, as morne_03.wav)* | `morne_03` |
| 0468 | Krell | He lied to me. | `cadae231` |
| 0469 | Sterne | Give his widow back the mill, with the note marked paid. Profit from a death looks like exactly what it is. *(to record, as morne_04.wav)* | `morne_04` |
| 0470 | Krell | There's an old man travelling with the Unsworn. Sixty or more. | `17d22745` |
| 0471 | Krell | Calls himself Bram. | `76931687` |
| 0472 | Krell | His was the only roof in Ashford we never held paper on. He paid for it in gold, twenty years back. | `82d92d77` |
| 0473 | Sterne | Holloway. *(to record, as morne_05.wav)* | `morne_05` |
| 0474 | Krell | You know him, sir? | `3437f945` |
| 0475 | Sterne | He has an account with us. *(to record, as morne_06.wav)* | `morne_06` |
| 0708 | Sterne | Holloway, B. Four thousand. Outstanding. *(to record, as morne_09.wav)* | `morne_09` |
| 0476 | Sterne | Take the price off the Unsworn. Let them win. *(to record, as morne_07.wav)* | `morne_07` |
| 0477 | Sterne | Put it on Holloway. Alive. *(to record, as morne_08.wav)* | `morne_08` |

### Dawn

| No. | Who | Line | Id |
|---|---|---|---|
| 0709 | Wren | So. Six kingdoms, six Champions, one mule. Which are we losing to first? | `e7407a97` |
| 0478 | Bram | Pyreholt's nearest. | `bfe60403` |

## Solhaven: the Sun Square

### Talking to Bram

| No. | Who | Line | Id |
|---|---|---|---|
| 0479 | Bram | You beat their champion in front of the whole city. By nightfall half of Veyl will know your name. | `9e26827c` |
| 0480 | Bram | I liked it better when nobody did. | `3b2cceac` |
| 0481 | Bram | Sun Court's up the hill. It's the gold one. *(said in 2 places: one recording)* | `6ba1f7d6` |

### Bram menu

| No. | Who | Line | Id |
|---|---|---|---|
| 0482 | Bram | What do you need? | `2ef875b9` |
| 0483 | Bram | Read the sign on a Totem's card before anything else. That's its element, and what it fears. | `e409e23e` |
| 0484 | Bram | Then read yourself. Some cards want a strong arm, some a cool head. Give a card what it wants and it'll wake for you properly. | `eabdfd80` |
| 0485 | Bram | Get some sleep. I'll keep the lamp lit. (Game saved.) | `5f9827c8` |
| 0486 | Bram | Tailboard's yours. Turnip's been told. | `859e0561` |
| 0487 | Bram | Hundreds of them up there, and seven with a real claim on the Throne. Every one of them will want you in their colours before the year's out. | `ff101411` |
| 0488 | Bram | Swear to one and you get a blessing for it, and a leash. Stay Unsworn and you get a bit of everything and nobody's hand on your collar. | `9f1d5cb2` |
| 0489 | Bram | Your choice, when it comes. Don't let anyone hurry it. Least of all a god. | `4c272b4d` |
| 0490 | Bram | Caldus Sterne. Owns Ironvault, and the note on half of everything that isn't Ironvault. | `ed820d41` |
| 0491 | Bram | Men like that don't want a thing. They want it owed to them. | `0b7f6fbf` |
| 0492 | Bram | I don't. I knew his father. Get some sleep. | `127cd75d` |

### Tamsin

| No. | Who | Line | Id |
|---|---|---|---|
| 0493 | Bess | The Unsworn, at my stall. Everything's dearer today. Fame has a price, and I've just set it. | `d3252cf2` |
| 0494 | Bess | Sigil caches! Fresh out of the Shardlands, sealed and certified! Sealed, anyway. | `a98da889` |
| 0495 | Bess | Crowns for caches. Win, and you'll be back. Lose, and you'll be back sooner. | `d1fc97b1` |
| 0496 | Bess | Hrimmark caravan's a week late. Snow, at harvest. They say the boy-king's goddess has stopped minding the calendar. | `b3ee61ab` |
| 0497 | Narrator | (Bess's stall sells sealed caches for crowns.) *(on the screen only: don't record)* | `97a2c82b` |
| 0498 | Bess | There's a crier pays me to let him talk at my customers. Stand and hear him out, and there's a cache in it for you. | `bfbf0792` |

### Pip

| No. | Who | Line | Id |
|---|---|---|---|
| 0499 | Pip | You beat him. | `e95628ab` |
| 0500 | Pip | He's still the best. You just beat him, that's all. | `56921c6e` |
| 0710 | Pip | Can't stop. Work. | `d7d61aa6` |
| 0501 | Pip | You're the Unsworn. Everyone says. | `26132c3a` |
| 0502 | Pip | Doesn't look like much. | `af7f5477` |
| 0503 | Pip | Ser Aldric's never lost a Trial. His Sentinel won't let anything past. You'd have to go round it. | `49fd3434` |
| 0504 | Pip | You can't go round it. | `ac491aa8` |
| 0505 | Pip | I'm going to carry his shield one day. He doesn't know yet. | `78e9b5cb` |
| 0506 | Pip | Got to go. Work. | `6f3a2cd8` |

### Maren

| No. | Who | Line | Id |
|---|---|---|---|
| 0507 | Old Maren | The Sun's own knight, beaten in the Sun's own city. The priests will be smiling at you now. Count their teeth. | `8365b2cd` |
| 0508 | Old Maren | Sit, sit. You've the look of someone who's walked a long way to be lied to. | `7af9d394` |
| 0509 | Old Maren | Two thousand years of sun on these stones. Not one bad harvest in Solhaven. Lovely weather. | `39a1c69f` |
| 0510 | Old Maren | I was a scribe in that Temple thirty years. I copied the Great Sundial's reading every noon. | `3846b0a2` |
| 0511 | Old Maren | Every single noon. | `5df23c5c` |
| 0512 | Old Maren | Then I found the old books. The readings from the last Turning. | `52106a84` |
| 0513 | Old Maren | The shadows are nine days wrong. | `db83d6d3` |
| 0514 | Old Maren | Somebody slowed the sun, child. Nine days of it. Long enough for the right Champion to catch up. | `b68aa0b5` |
| 0515 | Old Maren | They threw me out for asking which one. | `f476280f` |
| 0516 | Old Maren | Because you're the first person in two thousand years the priests can't tell to hush. They'll try, mind. | `5944882d` |
| 0517 | Old Maren | Go and look at the Sundial at dawn. The oldest stone, under the steps. Then come and tell me I'm mad. | `73e5094e` |

### The notice board

| No. | Who | Line | Id |
|---|---|---|---|
| 0518 | Narrator | The Seat roll, in gold leaf: seven kingdoms, and the Champion who holds each. | `d2321325` |
| 0519 | Narrator | Underneath, in fresh black ink: {name}, the Unsworn, challenger. Someone has scratched a small coin beside it, crossed with a key. *({name} is the player's name; don't record)* | `79ac041e` |
| 0867 | Narrator | Underneath, in chalk: {name}, the Unsworn. Someone has scratched a small coin beside it, crossed with a key. *({name} is the player's name; don't record)* | `8ff348ce` |

### Wren

| No. | Who | Line | Id |
|---|---|---|---|
| 0520 | Wren | Half the city's seen your face now. Mind your pocket. | `1c1ef1cd` |
| 0868 | Wren | Half the city's seen your face now. Check that pocket all you like. | `28169ec7` |
| 0521 | Wren | You check that pocket every time someone passes. Stop it. It tells people where to look. | `d794760b` |
| 0522 | Wren | One for free, and I don't do free. Aldric's deck has a Legend in it: Sunlance Seraph. | `3caed72a` |
| 0523 | Wren | And he keeps something bigger back for when he's losing. Everyone in Solhaven knows its name. | `f97d1e14` |
| 0524 | Wren | Nobody's seen it, because nobody's ever had him losing. | `6559e0bb` |

### Liora

| No. | Who | Line | Id |
|---|---|---|---|
| 0525 | Liora | I haven't told anyone about the mirrors. I've been praying about it. | `5bd3c165` |
| 0526 | Liora | She doesn't answer me either. | `c45e5935` |

### Aldric

| No. | Who | Line | Id |
|---|---|---|---|
| 0527 | Ser Aldric Vane | Go carefully. The Hierarch won't forgive this as easily as I do. | `bd528ed2` |

### Hale

| No. | Who | Line | Id |
|---|---|---|---|
| 0528 | Warden Hale | Half a day's pay docked for every child. Cheapest thing I've bought in years. | `547c5270` |
| 0529 | Warden Hale | {name}. The people outside the walls. *({name} is the player's name; don't record)* | `965afb02` |
| 0530 | Warden Hale | If you ever have the ear of somebody who matters, remember them. I can't. | `5ac9c20b` |

### Gate warden

| No. | Who | Line | Id |
|---|---|---|---|
| 0531 | The gate warden | Hale? Stripped of his command this morning, Hierarch's orders. | `c98a10c2` |
| 0532 | The gate warden | He's in the barracks yard, if you want him. | `225af250` |

## Solhaven: the side stories

### Talk ysa

| No. | Who | Line | Id |
|---|---|---|---|
| 0533 | The healer | Forty crowns, or swear to the Goddess and it's a copper. I don't set the price. | `c34d4741` |
| 0534 | Ysa | You're the Unsworn. You don't kneel to anyone. So tell me. Should I? | `00f7d395` |
| 0535 | Ysa | Yes. Course. | `8cba3a0b` |
| 0536 | Ysa | That's what I thought you'd say. | `08c4654f` |
| 0537 | Ysa | Then I've decided. | `5a82e175` |
| 0538 | Ysa | I can't pay you back. | `2818dad4` |
| 0539 | Ysa | I'll not forget it. | `64d1e3fe` |
| 0540 | Ysa | There isn't one. | `5e89eeea` |
| 0541 | Ysa | Is there? | `874fec2c` |

### Anselm

| No. | Who | Line | Id |
|---|---|---|---|
| 0542 | Anselm | If you're the Guard, I'm nearly done. If you're not, sit down, you're in my light. | `f04c4147` |
| 0865 | Anselm | I keep Ilvane. You won't have heard of her. | `15f45b72` |
| 0543 | Anselm | She was the god of people on the road at night: carters, travellers, the lost. Four hundred years ago she had a shrine in every town. | `440ec8a8` |
| 0711 | Anselm | Your Lantern Night was hers, once. Ellowen has it now. | `0402dceb` |
| 0544 | Anselm | Now she has me, and about three hundred people who still say her name. When nobody says it, she's gone. | `e6653022` |
| 0545 | Anselm | So I heal for free, and all I ask is that they say her name once. It keeps her alive another day. | `17d299d9` |
| 0546 | Anselm | Everyone in this city is buying faith. The Temple charges forty crowns for it. I charge one word. | `106fea18` |
| 0547 | Anselm | Bring him. Quickly; the Guard come at dusk. | `89adbc26` |
| 0548 | Ysa | One name. | `09b4f0b7` |
| 0549 | Ysa | The Rootmother won't mind. She's not here. | `972efd11` |
| 0550 | Ysa | So she knows who's asking. | `088f29e3` |

### Sergeant arrives

| No. | Who | Line | Id |
|---|---|---|---|
| 0551 | The sergeant | Unlicensed healing during the Turning. In the Goddess's own city. You know what that is, Brother. | `df2a1ebb` |
| 0552 | Anselm | A boy who'll live. | `9e5828a0` |
| 0553 | The sergeant | It's heresy. | `af696885` |
| 0554 | The sergeant | And you'll be the Unsworn. Step aside. *(said in 2 places: one recording)* | `a103ce69` |

### Sergeant choice

| No. | Who | Line | Id |
|---|---|---|---|
| 0555 | The sergeant | Forty crowns. | `f7c4ebd1` |
| 0556 | The sergeant | That's what it costs, then. | `d0e9af1b` |

### Mercy after

| No. | Who | Line | Id |
|---|---|---|---|
| 0557 | The sergeant | I didn't see a shrine. I didn't see a boy. | `100a17ba` |
| 0558 | The sergeant | That's the Covenant, Unsworn. | `85b49710` |
| 0559 | The sergeant | The boy can stay. | `e7d5ed26` |

### Anselm last

| No. | Who | Line | Id |
|---|---|---|---|
| 0560 | Anselm | She's a little brighter. Can you see? | `d947329e` |
| 0561 | Anselm | You don't owe her anything for it. That's rather the point of her. | `1dadcc49` |

### Talk fen

| No. | Who | Line | Id |
|---|---|---|---|
| 0562 | Fen | In the Circle, then. If you win, the paint comes off. If I win, I keep the name. *(said in 2 places: one recording)* | `b9578d14` |
| 0563 | Fen | Owe nothing! Kneel to nobody! The Unsworn's blessing, a copper a time, and nobody's hand on your collar after! | `d8c67725` |
| 0564 | Fen | Ah. | `cab61f9a` |
| 0565 | Fen | My apprentice! | `6699b133` |
| 0566 | Fen | All right, all right. | `869b9ce4` |
| 0567 | Fen | Before you finish me off, come and see where the coppers go. | `265babb4` |
| 0568 | Fen | Thank you. Come and see where the coppers go. | `15890bc5` |
| 0569 | Fen | Soup's dear. | `b5ea1fdd` |
| 0570 | The debtor | When he touched my forehead, I felt like nobody owned me. Just for a minute. | `483f53e8` |
| 0571 | The debtor | I'd pay a copper for that again. | `d28e2e55` |
| 0572 | Fen | Owe nobody. | `d2158ec6` |
| 0573 | Fen | Owe nobody. No copper. | `370034bf` |
| 0574 | Fen | It's a worse business. It's a better sermon. | `19bfab52` |
| 0575 | Fen | Bless you. | `12ceeaff` |
| 0576 | Fen | See? It comes naturally. | `87f040e6` |

### Fen after

| No. | Who | Line | Id |
|---|---|---|---|
| 0577 | Fen | There. Just Fen. | `2dbd99f2` |
| 0578 | Fen | You'll find there are others. There's always others. | `0b62f056` |
| 0579 | Fen | The Unsworn's own blessing! Witnessed! | `1b605473` |

### Pip errand

| No. | Who | Line | Id |
|---|---|---|---|
| 0580 | Pip | You following me? | `0052981f` |
| 0581 | Pip | Two crowns a run. Most I've ever earned. You're not spoiling it. | `ba588503` |
| 0582 | Pip | And I don't open them. Open one and you don't get paid. Everyone knows that. | `612d8c2b` |
| 0583 | Pip | Mr Pell. From the counting house. He's all right. Pays on time. | `045aaedb` |
| 0584 | Pip | You're on. | `af542eb1` |
| 0585 | Pip | Bet you didn't think I had one. | `2905e5d3` |

### Pip after

| No. | Who | Line | Id |
|---|---|---|---|
| 0586 | Pip | Two crowns. | `f4ed65ab` |
| 0587 | Pip | Told you. | `2551f0f9` |

### Pip note

| No. | Who | Line | Id |
|---|---|---|---|
| 0588 | Wren | The Bread of Dawn. That's the loaf they give out at dawn prayers. | `6bdbab1a` |
| 0589 | Pip | What's that mean? | `a9dc2496` |
| 0590 | Pip | Thanks. Don't follow me again. | `1ab45b25` |
| 0591 | Pip | That's two crowns! And Mr Pell'll know! | `0934e2bc` |
| 0592 | Ser Aldric Vane | The Bread of Dawn feeds three thousand people a morning. His Grace would never put the Temple in that man's debt. | `4b74e2c5` |
| 0593 | Ser Aldric Vane | I'll ask him. | `830a1a1d` |

### Pip place

| No. | Who | Line | Id |
|---|---|---|---|
| 0594 | Pip | What's the pay? | `697bfd36` |
| 0595 | Pip | ...Does Ser Aldric go past the stables? | `4a0b300d` |

### Talk sundial

| No. | Who | Line | Id |
|---|---|---|---|
| 0596 | Aubrey | Up early for a pilgrim. The Sundial's beautiful at dawn, isn't it? People come from all over. | `4afb2427` |
| 0597 | Aubrey | Old Maren sent you, I expect. She's had a hard life. It would be such a shame to make it harder. | `8a4b4206` |
| 0598 | Aubrey | Good. | `bdc919c5` |
| 0599 | Aubrey | Two thousand years of pilgrims' feet. Stone wears. | `20c264a3` |
| 0600 | Aubrey | Go and tell Maren that. | `222af945` |
| 0601 | Old Maren | He came, didn't he. Smiling. | `3e88f288` |
| 0602 | Old Maren | Well. You've got sense. More than I had. | `cd356ae9` |
| 0603 | Old Maren | He came, didn't he. And you said it to his face. | `07f3e155` |
| 0604 | Old Maren | Wait there. | `4633aa2a` |
| 0605 | Old Maren | The old readings. I copied them the week before they threw me out. Twenty years they've been in my bread tin. | `d370d1f1` |
| 0606 | Old Maren | I'm too old to be brave on my own. Take them, and send for me when it's time. | `1a32db33` |

### Talk barracks

| No. | Who | Line | Id |
|---|---|---|---|
| 0607 | The captain | Ten lashes, for opening the Goddess's gate against the Hierarch's order. At noon. | `31f58d80` |
| 0608 | Warden Hale | Don't. | `46f9d37c` |
| 0609 | Warden Hale | I opened it. Nobody made me. It's mine to pay. | `90c43a65` |
| 0610 | The captain | A sworn duel over a Sun Guard sentence? | `0af772e0` |
| 0611 | The captain | If you win, it's his rank and no lash. If you lose, he takes twenty. Still want it? | `c30995e2` |
| 0612 | The captain | Still want it? | `7794de3c` |

### Hale stand

| No. | Who | Line | Id |
|---|---|---|---|
| 0613 | Warden Hale | Suit yourself. | `cc094582` |
| 0614 | Warden Hale | You stood there. | `a5c371c8` |
| 0615 | Warden Hale | Most don't. | `429a68dd` |

### Hale after

| No. | Who | Line | Id |
|---|---|---|---|
| 0616 | Warden Hale | You don't let a man pay his own way, do you. | `48d110bd` |
| 0617 | Warden Hale | Thank you. | `174534c6` |
| 0618 | Warden Hale | Twenty, then. | `80216cf0` |
| 0619 | Warden Hale | Stand where I can see you. | `508fd66a` |

## Added later (kept at the end, so no earlier number moves)

### The Night of the White Sky: the hooded figure's one line, before "You'll not have him." (30 November)

| No. | Who | Line | Id |
|---|---|---|---|
| 0620 | The hooded figure | The child is owed. *(recorded already)* | `6f23cd4a` |

### The Night of the White Sky: over the walk in, as the hooded figure is first glimpsed in the snow (30 November, night)

| No. | Who | Line | Id |
|---|---|---|---|
| 0621 | Morrowen | He had been sent for what fell that night. He was not the only one sent. *(recorded already)* | `ced0a123` |

### The Night of the White Sky: over the first sight of the child in the bowl and the walk down to it (2 December)

| No. | Who | Line | Id |
|---|---|---|---|
| 0622 | Morrowen | It was the last thing asked of him. Bring the child out of the Shardlands, and his own name would come out of my book. *(recorded already)* | `35845bfc` |

### The Night of the White Sky, Bram's duel: as he calls the Unspent Hour, if it's the one chosen (low and hard; the name thrown, a beat, then the order) (22 December: was "Hour. Stand.", then "Buy me some time.")

| No. | Who | Line | Id |
|---|---|---|---|
| 0009 | Bram | Hour. Buy me some time. *(recorded already)* | `ec1e37a5` |

### The Night of the White Sky, Bram's duel: as he calls the Weft Serpent, if it's the one chosen (low and hard; the name thrown, the order under his breath) (22 December: was "Serpent. Stand.", then "Hold them off.")

| No. | Who | Line | Id |
|---|---|---|---|
| 0624 | Bram | Serpent. Hold them off. *(recorded already)* | `9cac41fc` |

### The Night of the White Sky, Bram's duel: as his Totem goes for the hound (low and hard, through his teeth) (2 December)

| No. | Who | Line | Id |
|---|---|---|---|
| 0625 | Bram | Break it. *(recorded already)* | `d3553f27` |

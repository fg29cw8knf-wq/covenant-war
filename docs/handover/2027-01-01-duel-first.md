# 1 January 2027, night: the duel first

Gary answered the critic's numbered list (`docs/critic/reviews/2027-01-01.md`) and asked one more thing:

> 1 lets have the duel first corin comes over and now says something along the lines of Brams finally giving you your
> first deck I want to be your first duel - then bram can say his bit about deck and how the learning will come up -
> then after the duel we can have the normal talk about the letter etc - 12 yes - also what else could we put into the
> game between waking up in the attic and first duel that could make the game more fun if anything and something that
> actually improves the game not grinding in the game for the sake of it

Built on the branch **`duel-first`**, on top of `play-notes-1-jan`. Nothing is on `main`: he hasn't said yes to either
going live. None of the critic's other suggestions (2 to 11) has a yes, and none is built.

## What's built

| Asked | Done | Where |
| --- | --- | --- |
| The duel first, Corin claiming it | The green's talk is Corin's four lines, the hero's one, Bram's deck as it was, the duel | `Ashford._corin_morning` |
| "then after the duel ... the normal talk about the letter" | Every word of it at the merchant carts, the first time Corin's spoken to there; then his cards and the rematch | `Ashford._corin_carts`, `_corin`, `_corin_letter_talk` (untouched) |
| "12 yes" (show where a free game is) | The objective after the duel names Corin at the carts and his game; the arrow's on him | `AshfordDay.CORIN_FIRST`, `day_objective`, `show_way` |
| (so it can't be missed or spoiled) | Corin's "And you. Carts, when Bram's done fussing..." as he goes; the lane to the mill waits, with a thought at its gate; Maudie's door line waits | `_after_the_duel`, `lane_wanted`, `_corin_first`, `_things` |
| (a glitch, found by the forearm watch) | The hero's forearm was 8 cm inside his own side for 1.75 s taking the deck; 3.5 cm at most now, 21 degrees past an easy turn of the forearm | `Ashford.CASE_ELBOW_TAKE`, `tests/deck_take_peek.gd`, the bot's `deck_take` |

New words, all Gary's to change (as they stand after the critic's read, below): Corin's "I've had it out of Bram.
He's giving you a deck of your own today. About time." and "So your first duel's mine. Nobody else gets you first.";
the hero's "A deck? Bram's never let me have a deck."; Corin's "And you. Carts, when Bram's done fussing. I've
something to show you, and it won't keep."; at the carts, "Beaten by a deck you've owned an hour. Ask me why I'm
still smiling.", the way out "I'll leave you to your signing.", "Not yet, you don't. Ask me about the letter first, or
I'll burst."; Bram on his stool, "Corin, Sprout. The carts. He's fit to burst. Tam'll keep."; the objective ("Corin
first, by the merchant carts: he's bursting to tell you something. (Follow the arrow.)" / "Then Tam, at his mill." /
"Optional: Corin will give you a proper game there, once he's said his piece."); and the thoughts at the lane,
"(Corin said it won't keep. The mill will. Him first.)" and "(Corin first.)". Voice sheet numbers 0869 to 0873 (new),
0130 and 0835 (reworded); 0129 is gone.

## The critic's read, the same night

`docs/critic/reviews/2027-01-01-duel-first.md`. Its verdict: it works; waking to the first card was 7½ to 11¾ minutes
and is about 6 to 8½; the long run with nothing to do was 27 to 47 boxes and is 14; the letter lands better at the
carts. `docs/critic/decisions.md` has what was done and what waits, as it has for each review.

- **Done without waiting** (each was a fault in what had just been built, or a trim to a line Gary hadn't seen): its
  1 (the objective), 2 (Bram on his stool), 3 (the lane's hold at its mouth, once, shorter), 5 (three trims), and its
  glitches G1 to G8.
- **Waiting for Gary's yes, none built:** 4 (Corin, after the letter: "Last Lantern Night before I'm off to the city,
  and I'm not going out on a loss to Bram's old Sparks."), 6 (the first tap on the duel screen sooner: about 35
  seconds off everyone's wait), 7 (Bram's card box on the bar, "Hands.", and "Hands." again at "You do now."), 8 (the
  eye in the fire, paid off when Bram gives the Salamander), 9 (the children's game, "Which one, Sprout?"), 10 (the
  banker talk moved from breakfast to the evening), and its question: what is Lantern Night for?
- **Withdrawn by the critic:** its card on the bar at breakfast (the morning's 3). In the game's chart stone beats
  fire as well as water, so its "wrong" card wasn't wrong.

## Old saves

A game saved after the old morning has `corin_letter` already: no carts line, no hold on the lane, the rematch offered
at once. A game saved on the green before the duel plays the new morning.

## Checks

See the README ("The duel first") for each. In this workspace the bot's parts end "Problems found" on six creature
pictures that don't load here; results are read from each part's log.

## Open

1. **Gary's yes or no**: on `duel-first` and `play-notes-1-jan` going into the live game; on the new lines; and on the
   list of things that could go between the attic and the first duel (the reply to him, and the critic's review of the
   rebuilt morning, `docs/critic/reviews/`).
2. **Still old, still there**: Bram's right forearm 4 cm into his side for a tenth of a second at the bar ("Shutter's
   latched", "Keep your collar up"); the hero's thumb 1.8 cm into his own shoulder doing up his collar at the glass
   (seen in one run of three); Corin turning 102 degrees in one frame out on the green while the player's indoors at
   the menu (one run); Corin's hand brushing the Great Lantern's pole by 1.2 cm as Bram hands over the deck (one run
   of five); a nick or two on the hero's left lapel with his collar up, close to.
3. **The carts talk on a real screen.** Here it's measured (`talk_carts`), not seen: three of the hero's short lines
   are heard over Corin's face because a cart stands where the camera would, and nobody's looked at whether villagers
   stand about the carts while he tells it. The deck hand-over's new elbow is measured, not seen, too: a drawn run of
   it stalled here.
4. The critic's lore items 24 to 40 and its two questions, as before.

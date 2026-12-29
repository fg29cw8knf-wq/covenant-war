---
description: Play The Covenant War through with the playtest bot, fix what it finds, then have the story critic review the play-through. Run it every time Gary hands over files for the game (once they are in), and whenever he asks.
---

**When to run it** (Gary, 3 December: "run the pay test everytime I give you
files to upload to the game"): every time Gary hands over files for the game
(models, pictures, music, voices, films, sounds), once they're in, and
whenever he asks.

Gary's standing rules for every update apply (README, handovers): fix every
glitch found without asking him; only Player A matters for now; every new or
changed duel tested to its win-rate band.

1. **Ready to run.** If `.godot/imported` is missing, don't import from
   nothing (hours here): unpack the `mac` release's `.pck` into `.godot`
   (`imported`, `global_script_class_cache.cfg`, `uid_cache.bin`; the pack
   format is in docs/handover/2026-12-02.md). Any `class_name` added since that
   build must be added to `.godot/global_script_class_cache.cfg` by hand, or
   every script that names it fails to compile.
2. **Play it through.** `python3 tools/playtest_bot.py --out /tmp/playtest/<name>`
   (the whole game, about an hour here; `--only <parts>` for the parts this
   update touched, `--list` for the names). It writes `report.md` (what broke)
   and `playthrough.md` (what the player was shown).
   Since 27 December (Gary: "didnt we create a bot that is suppose to check and
   fix all things like this") a part **fails** on `HANDS THROUGH`, `ARM TWISTED`
   and `ON THE SPOT` (`tests/hands_watch.gd`), on `HAND IN THING`, `NOBODY'S
   CARRYING` and `NOBODY'S HAND ON` (`tests/things_watch.gd`: "why isnt the bot
   getting any of this") and on the body check's arms and hands in people. Since 28
   December ("Make sure the bot really looks for anything that isn't right and
   flags anything that is out of place or glitchy") it also **fails** on the glitch
   watch's `pop`, `snap`, `turn`, `slide`, `float`, `vis`, `lines`, `control`,
   `stuck`, `back`, `tiny` and `hidden`, on skin out of shape, on a thing left in
   the air and on a body 2 cm inside something. These are the faults he sees first. None is waved through as
   small, and none is made to pass by moving its limit: see it (`handshots`, or a
   still), and mend the pose. If a part he plays doesn't run with `qa`, that's
   the next thing to give it. (Solhaven, its dawn and the evening have had it since
   28 December; `saved_games` picks up a saved game at six places in the story.)
   And look at the bot's own pictures: it only measures. That day the hand it
   flagged for a fifth of a second had been out through her back for five, and
   Bram's eyes were behind the picture's top bar.
   Since 29 December (Gary: "Redo the bot so it really covers everything") it also
   reads: every word on every screen, every rule taught, what's hanging, where the
   camera is in a talk, every pose at sixty frames a second, what a newcomer's been
   told, and whether the story follows (`tools/story_check.py`; add to
   `docs/critic/facts.json` whenever Gary says something isn't so). Read
   `not_tried.txt` out to him too: those answers haven't been passed, they haven't
   been played.
3. **Fix what it found.** Go through `report.md`, worst first. Fix every real
   glitch in the game. Where the fault is in the play-through test rather than
   the game, mend the test and say so. Play the affected parts again until
   they pass.
4. **The critic.** Run the `story-critic` agent on the run's folder (give it
   the path; it reads `playthrough.md` and the report, and writes
   `docs/critic/reviews/<date>.md`). If that agent isn't listed in the
   session (a repo attached mid-session doesn't load it), run a
   general-purpose agent told to read `.claude/agents/story-critic.md` and
   follow it as its instructions: the same critic.
   When Gary asks how something looks (3 December: "does the battle look
   ok"), the headless run has no pictures: draw stills of that part first
   (Forward+ on lavapipe, its test's `keys` mode; Bram's duel:
   `white_sky_test -- <dir> 2.0 duel keys`, about an hour here), put them in
   `<run>/runs/<part>/`, look at them yourself for glitches (fix those, as
   in 3), and tell the critic where they are and what's already fixed.
5. **Tell Gary.** In plain words: what the bot found and what was fixed; then
   the critic's verdict, the panel's scores and its numbered suggestions
   (he answers "1 yes 2 no..."). Nothing the critic suggests is built until
   he says yes. When he turns one down, add it to `docs/critic/decisions.md`
   under "Turned down".

$ARGUMENTS

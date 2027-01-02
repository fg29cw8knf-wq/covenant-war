#!/usr/bin/env python3
"""The playtest bot: plays The Covenant War through, in story order, and
writes up everything that went wrong and everything the player was shown.

(2 December 2026, Gary: "do the bot", after asking whether an AI tester like
Aura Autopilot could find bugs better: a bot that plays from New Game through
the Night of the White Sky, the attic, the taproom, Bram's lessons and every
duel as Player A, tries every way of misbehaving, and flags errors, getting
stuck, people and things going through each other, gates that can be got
round and duels that can't be won. And: "every playthrough i want it to look
at what is working in the story whats not working" — the story critic,
.claude/agents/story-critic.md, reads what this writes.)

Each part of the game is played by the play-through that already knows it
(tests/*.tscn: they tap through every line as a player does, walk where
they're sent, make the choices, play the duels), one Godot run each so a
crash or a hang in one part doesn't lose the rest, with:
  - the mischief round wherever the walk is the player's (tests/mischief.gd:
    stands about, walks into everyone and everything, wanders off four ways);
  - the glitch watch over the films (tests/qa_monitor.gd: jumps, pops,
    sliding, floating, two lines up at once, the player able to walk in a
    film, stuck with nothing on, music cutting, hitches);
  - the game's own recorder on (scripts/game/play_record.gd), so every line,
    subtitle, title card, choice, objective, hint, letter, talk, film and
    duel is written down in the order the player met it.

What it writes, in <out>:
  report.md        what went wrong, part by part, worst first, in plain words
  playthrough.md   the game as the player was shown it: the story critic's
                   reading copy (every line, choice and duel, with the time)
  summary.json     the same as report.md, for a program
  logs/<part>.txt  each run's full output; record/<part>.jsonl its record

  python3 tools/playtest_bot.py                       # the whole game (about an hour here)
  python3 tools/playtest_bot.py --only white_sky,prologue_day
  python3 tools/playtest_bot.py --quick               # no mischief rounds, no sims
  python3 tools/playtest_bot.py --list                # the parts, in order
  python3 tools/playtest_bot.py --godot /Applications/Godot.app/Contents/MacOS/Godot   # on a Mac

Exit code 0 when every part passed, 1 when something didn't.
"""
import argparse
import datetime
import json
import os
import re
import shlex
import shutil
import subprocess
import sys
import time

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# ------------------------------------------------------------------ parts ---
# In the order a player meets them. `args` go after the run's own folder;
# `ok` is the line that means it passed; `bad` lines that mean it didn't
# (besides script errors, which always count). `quick` False: left out by
# --quick. `fps`: the run's --fixed-fps (game seconds a frame = 1/fps).

# (29 December, Gary: "There are a lot of issues here the bit is suppose to be
# finding and notifying you to fix. Redo the bot so it really covers everything
# consult with the other ais how they think the bot could be made perfect".
# Everything he'd found, the bot had played straight past, because it only
# watched bodies. The first five below are what it was blind to: words, rules,
# hanging things, faces, and somebody who's never played; and after everything
# is played, tools/story_check.py reads what was shown, in order, for whatever
# doesn't follow. Archie's rule, kept by each: `plant` puts faults in on purpose,
# and a watcher that misses its own fails.)
PARTS = [
    dict(name="words", title="Every word on every screen: five screens, three text sizes, every answer, line, letter and menu page",
         scene="text_sweep_test", args=["plant"], fps=60, timeout=900,
         ok=r"TEXT SWEEP: ok", bad=[r"TEXT SWEEP: \d+ faults", r"^\s+FAULT "], outdir=False, record=False),
    dict(name="rules_said", title="Every rule anyone teaches, held to the engine that plays the duels",
         scene="rules_said_test", args=["plant"], fps=30, timeout=300,
         ok=r"RULES SAID: ok", bad=[r"RULES SAID: \d+ faults", r"^\s+FAULT "], outdir=False, record=False),
    dict(name="card_numbers", title="Every card's Health drawn whole, at every size of card",
         scene="card_numbers_test", args=["plant"], fps=30, timeout=300,
         ok=r"CARD NUMBERS: ok", bad=[r"CARD NUMBERS: \d+ faults", r"^\s+FAULT "], outdir=False, record=False),
    dict(name="hangs", title="Everything that hangs has something it hangs from (the Great Lantern, the strings across the green)",
         scene="hangs_test", args=["plant"], fps=30, timeout=600,
         ok=r"HANGS: ok", bad=[r"HANGS: \d+ hang", r"^\s+FAULT "], outdir=False, record=False),
    # (1 January 2027, Gary: "Corins arm distorts when he takes letter out of his
    # pocket", "When you click on the barrel beams arms go into his body". The bot
    # watches hands against bodies, by the skin, and never a forearm: both were a
    # forearm through a chest. These two measure what was wrong, so it can't come
    # back unseen; the watch itself has forearms now as well, tests/hands_watch.gd.)
    dict(name="sit_rub", title="Everyone who can sit: nobody rubs their hands through their own body",
         scene="sit_rub_peek", args=["all"], fps=30, timeout=900,
         ok=r"SIT RUB ALL: ok", bad=[r"SIT RUB ALL: these"], record=False),
    dict(name="pocket_reach", title="Corin's letter out of his pocket: his forearm across his front, not through it",
         scene="pocket_reach_peek", args=[], fps=60, timeout=300,
         ok=r"POCKET REACH: ok", bad=[r"POCKET REACH: \d+ fault", r"^\s+FAULT "], record=False),
    # (1 January 2027, the forearm watch's own finding: 8 cm of the hero's forearm
    # in his side as he took the deck from Bram)
    dict(name="deck_take", title="Bram's deck taken: the hero's forearm clear of his own side, and no further over than an arm goes",
         scene="deck_take_peek", args=["quiet"], fps=30, timeout=600,
         ok=r"DECK TAKE: ok", bad=[r"DECK TAKE: (his|Bram)"], record=False, outdir=False),
    dict(name="talk_corin", title="How a talk's filmed: Corin, the morning, his challenge and Bram's deck (every face on the screen, clear of the words, big enough to read)",
         scene="talk_look", args=["corin", "max=60", "order=0"], fps=20, timeout=900,
         ok=r"TALK LOOK: ok", bad=[r"TALK LOOK: \d+ faults", r"^\s+FAULT "], record=False),
    # (1 January 2027, Gary: the duel first, "then after the duel we can have the
    # normal talk about the letter etc": Corin's letter is told at the merchant
    # carts, and it's filmed there as any talk is)
    dict(name="talk_carts", title="How a talk's filmed: Corin at the merchant carts after the Lantern Duel, his letter and all",
         scene="talk_look", args=["corin", "max=70", "order=0", "flags=corin_met,first_deck,ash_won_lantern,ash_afternoon,ash_day"], fps=20, timeout=900,
         ok=r"TALK LOOK: ok", bad=[r"TALK LOOK: \d+ faults", r"^\s+FAULT "], record=False),
    dict(name="talk_afternoon", title="How a talk's filmed: Bram, Tam, Tilly, Nell, Ned and Hob in the afternoon",
         scene="talk_look", args=["bram", "ned", "hob", "nell", "max=20", "flags=corin_met,ash_won_lantern,ash_afternoon,ash_day"], fps=20, timeout=900,
         ok=r"TALK LOOK: ok", bad=[r"TALK LOOK: \d+ faults", r"^\s+FAULT "], record=False),
    dict(name="jerks", title="The challenge, the Lantern Duel and Corin's letter at the carts at sixty frames a second: nobody's hands, head or body jump as poses change, whichever question's asked first",
         scene="p1_v7_test", args=["from=green", "pose", "read=90", "order=0", "stop=riddle there"], fps=60, timeout=2400,
         ok=r"pose watch: \d+ frames, 0 jerks", bad=[r"^\s*JERK"], record=False),
    dict(name="jerks_leave", title="The same, with the letter read first and \"When do you go?\" straight after",
         scene="p1_v7_test", args=["from=green", "pose", "read=90", "order=0,2,leave,1", "stop=riddle there"], fps=60, timeout=2400,
         ok=r"pose watch: \d+ frames, 0 jerks", bad=[r"^\s*JERK"], record=False),
    dict(name="letter_late", title="Corin's talk at the carts with its last answer picked first: the letter comes up all the same",
         # (29 December, the critic's 22: one tap on the other answer and the whole of
         # Corin's news went by; every other run picks the first)
         scene="p1_v7_test", args=["from=green", "qa", "body", "order=leave", "stop=riddle there"], fps=15, timeout=1200,
         ok=r"P1 V7 TEST: ok", bad=[r"P1 V7 TEST: \d+ problems"], record=False),
    dict(name="opening", title="Opening: the notice, the opening movie, the title, New Game",
         scene="first_launch_test", args=[], fps=10, timeout=600,
         ok=r"FIRST LAUNCH: ok", bad=[r"FIRST LAUNCH: \d+ problems"], outdir=False),
    # (26 December, Gary: "a mac version that starts from waking in bed as im
    # happy with the shard lands bit": the tester's start,
    # Game.new_game_at_waking. Where the snow's been seen through, New Game
    # opens on the waking; "New Game from the snow" is in the title's corner;
    # a device that's never seen it gets the snow; a game from the waking
    # closed in the attic and continued wakes the same way.)
    dict(name="start_waking", title="New Game from the waking (the tester's start): the title's corner button, the mark on the black, the caption, the waking",
         scene="waking_start_test", args=[], fps=10, timeout=900,
         ok=r"WAKING START \(waking\): ok", bad=[r"WAKING START \(\w+\): \d+ problems"], outdir=False),
    dict(name="start_snow", title="\"New Game from the snow\" where New Game opens on the waking: the memory made then, and played",
         scene="waking_start_test", args=["snow"], fps=10, timeout=900,
         ok=r"WAKING START \(snow\): ok", bad=[r"WAKING START \(\w+\): \d+ problems"], outdir=False, record=False),
    dict(name="start_fresh", title="New Game on a device that has never seen the snow: one button, the snow, made ahead",
         scene="waking_start_test", args=["fresh"], fps=10, timeout=900,
         ok=r"WAKING START \(fresh\): ok", bad=[r"WAKING START \(\w+\): \d+ problems"], outdir=False, record=False),
    dict(name="start_continue", title="A game from the waking closed in the attic and continued",
         scene="waking_start_test", args=["continue"], fps=10, timeout=900,
         ok=r"WAKING START \(continue\): ok", bad=[r"WAKING START \(\w+\): \d+ problems"], outdir=False, record=False),
    dict(name="white_sky", title="The Night of the White Sky (the memory, Bram's duel, the walk out)",
         # ("ahead", 22 December: made ahead and let go, as New Game makes it,
         # so the making-ahead's own checks run: what's kept built, the walk
         # out's first things, the duel's models drawn as they stand)
         scene="white_sky_test", args=["4", "mischief", "ahead"], fps=10, timeout=1800,
         ok=r"white_sky_test: PASS", bad=[r"white_sky_test: FAIL"]),
    dict(name="white_sky_60", title="The Night of the White Sky at sixty frames a second: nobody's arms shake, and the child stays in his arm",
         scene="white_sky_test", args=["pose"], fps=60, timeout=1800,
         ok=r"white_sky_test: PASS", bad=[r"white_sky_test: FAIL", r"^JERK: .*shaking", r"^JERK: the child"]),
    dict(name="white_sky_serpent", title="The Night of the White Sky with the Weft Serpent picked (Bram's duel, the other card)",
         # (22 December: the first move's other card, which the part above
         # never takes; its call is "Serpent. Hold them off." since Gary's
         # take that day)
         scene="white_sky_test", args=["4", "mischief", "ahead", "serpent"], fps=10, timeout=1800,
         ok=r"white_sky_test: PASS", bad=[r"white_sky_test: FAIL"]),
    dict(name="white_sky_calltap", title="The Night of the White Sky with his call of the Hour tapped away 0.3 s in",
         # (22 December, night, the critic's G15: the face close-up came after
         # an early tap and hid the ring to tap)
         scene="white_sky_test", args=["4", "mischief", "ahead", "calltap=0.3"], fps=10, timeout=1800,
         ok=r"white_sky_test: PASS", bad=[r"white_sky_test: FAIL"]),
    dict(name="waking", title="Waking in the attic (the mark, the title, the bed)",
         scene="mark_wake_test", args=[], fps=10, timeout=1200,
         ok=r"mark_wake_test: PASS", bad=[r"mark_wake_test: FAIL"]),
    dict(name="prologue_day", title="Ashford, the Prologue's day: attic, mirror, taproom, the Lantern, Corin, Bram's deck, the Lantern Duel, the afternoon, the evening",
         scene="p1_v7_test", args=["qa", "body", "mischief", "newcomer"], fps=15, timeout=7200,
         ok=r"P1 V7 TEST: ok", bad=[r"P1 V7 TEST: \d+ problems"]),
    # (29 December: at fifteen frames a second an elbow going to and fro every
    # frame can't be seen, and Corin's did, by 15 cm, for as long as he had the
    # letter out; his forearm turned right over and back every three seconds all
    # evening. The whole day, then, at the rate it's played at)
    dict(name="day_60", title="The whole of the Prologue's day at sixty frames a second: nobody's hands, elbows, head or body jump, shake or stop dead",
         scene="p1_v7_test", args=["pose", "read=60"], fps=60, timeout=3600,
         ok=r"pose watch: \d+ frames, 0 jerks", bad=[r"^\s*JERK"], record=False),
    dict(name="lantern_duel", title="The Lantern Duel on the real duel screen (Bram's lessons, gated)",
         scene="lantern_tutorial_test", args=["nofilm"], fps=0, timeout=1200,
         ok=r"PROBLEMS: none", bad=[r"PROBLEMS: \[", r"^TIMEOUT"]),
    # (28 December: people chapters early in Solhaven's square, and a morning on
    # the green at dusk, for the half second a saved game takes to fade up)
    dict(name="saved_games", title="Saved games picked up on the green and in Solhaven's square, from their first frame",
         scene="saved_game_test", args=[], fps=30, timeout=600,
         ok=r"SAVED GAMES: ok", bad=[r"SAVED GAMES: \d+ wrong"], outdir=False),
    dict(name="evening_order", title="The evening's order (Corin can't be missed)",
         scene="evening_order_test", args=["qa"], fps=30, timeout=900,
         ok=r"EVENING ORDER: ok", bad=[r"EVENING ORDER: \d+ problems"], outdir=False),
    # (the films with "notap": each subtitle left up for its reading time, as
    # for a player who just watches, so the glitch watch's "too quick to
    # read" is about the game, not the bot's quick taps)
    # (17 December, the afternoon review's 20: stills of the day's things to
    # do, drawn (a virtual screen, `drawn`), into the run's own folder, so
    # the review that follows can see them: runs/stills_<which>/)
    dict(name="stills_names", title="Stills: the names on the stake (drawn)",
         scene="things_shot", args=["names", "every=12"], fps=4, timeout=2400, drawn=True,
         ok=r"THINGS SHOT names: done, [1-9]", bad=[], record=False),
    dict(name="stills_stall", title="Stills: holding Tam's stall, and the clap (drawn)",
         scene="things_shot", args=["stall", "every=12"], fps=4, timeout=2400, drawn=True,
         ok=r"THINGS SHOT stall: done, [1-9]", bad=[], record=False),
    dict(name="stills_wall", title="Stills: the wall (drawn)",
         scene="things_shot", args=["wall", "every=12"], fps=4, timeout=2400, drawn=True,
         ok=r"THINGS SHOT wall: done, [1-9]", bad=[], record=False),
    # (the evening review's G6: the look back from the night's own state,
    # as the game resumes it after the tunnel, and two more sets: the
    # lighting, and the Thornwood shelter)
    dict(name="stills_light", title="Stills: the lanterns lit at sundown (drawn)",
         scene="things_shot", args=["light", "every=12"], fps=4, timeout=2400, drawn=True,
         ok=r"THINGS SHOT light: done, [1-9]", bad=[], record=False),
    dict(name="stills_look_back", title="Stills: the look back, after the tunnel (drawn)",
         scene="film_test", args=["look_back", "12", "only", "notap"], fps=4, timeout=2400, drawn=True,
         ok=r"FILM: (done|story_next)", bad=[], record=False),
    # (18 December: That Day's end, the apron onto its peg and the old coat
    # on; and the road along the bank to the prints)
    dict(name="stills_apron", title="Stills: That Day's end, the apron onto its peg and the old coat (drawn)",
         scene="things_shot", args=["apron", "every=6"], fps=4, timeout=2400, drawn=True,
         ok=r"THINGS SHOT apron: done, [1-9]", bad=[], record=False),
    dict(name="stills_barrel", title="Stills: That Day's cellar as it opens, the old coat on its peg (drawn)",
         scene="things_shot", args=["barrel", "every=6"], fps=4, timeout=2400, drawn=True,
         ok=r"THINGS SHOT barrel: done, [1-9]", bad=[], record=False),
    dict(name="stills_coat_hand", title="Stills: the hero holding out Bram's coat, and the shots after (drawn)",
         scene="things_shot", args=["coat_hand", "every=6"], fps=4, timeout=2400, drawn=True,
         ok=r"THINGS SHOT coat_hand: done, [1-9]", bad=[], record=False),
    dict(name="stills_that_day", title="Stills: That Day, the cellar, the apron and the coat (drawn)",
         scene="film_test", args=["that_day", "12", "only", "notap"], fps=4, timeout=2400, drawn=True,
         ok=r"FILM: (done|story_next|part over)", bad=[], record=False),
    dict(name="stills_road", title="Stills: the morning road to the hound's prints (drawn)",
         scene="film_test", args=["road", "12", "only", "notap"], fps=4, timeout=2400, drawn=True,
         ok=r"FILM: (done|story_next|part over)", bad=[], record=False),
    dict(name="stills_shelter", title="Stills: the Thornwood shelter, the blanket and the warmth (drawn)",
         scene="film_test", args=["shelter", "12", "only", "notap"], fps=4, timeout=2400, drawn=True,
         ok=r"FILM: (done|story_next)", bad=[], record=False),
    dict(name="lantern_night", title="Lantern Night: midnight, the Reckoning, the tunnel, dawn, the burning, the cellar",
         scene="film_test", args=["midnight", "0", "qa", "body", "notap"], fps=10, timeout=5400,
         ok=r"FILM: (done|story_next thornwood)", bad=[]),
    dict(name="thornwood", title="The Thornwood: the river, the camp, the morning, the road (Dask) and the ridge",
         scene="film_test", args=["river", "0", "qa", "body", "notap"], fps=10, timeout=5400,
         ok=r"FILM: (done|story_next solhaven)", bad=[]),
    # (3 December, Gary's yes to the critic: once the Prologue's been finished
    # in any save, the White Sky and its cutscenes can be held to skip; these
    # play them skipped, and must end where a watched play-through does)
    dict(name="skip_white_sky", title="Skipping the White Sky (a player who has finished the Prologue, Skip held on the walk in, 100 s in)",
         scene="mark_wake_test", args=["button", "skipat=100"], fps=10, timeout=1200,
         ok=r"mark_wake_test: PASS", bad=[r"mark_wake_test: FAIL"], quick=False),
    dict(name="skip_lantern_night", title="Skipping Lantern Night's cutscenes (Skip held whenever it's offered)",
         scene="film_test", args=["midnight", "0", "notap", "skipall"], fps=10, timeout=2400,
         ok=r"FILM: story_next thornwood .*pro_part=look_back", bad=[], quick=False, record=False),
    dict(name="skip_thornwood", title="Skipping the Thornwood's cutscenes (Skip held whenever it's offered)",
         scene="film_test", args=["river", "0", "notap", "skipall"], fps=10, timeout=2400,
         ok=r"FILM: story_next solhaven .*thorn_part=ridge", bad=[], quick=False, record=False),
    dict(name="road_duel", title="Dask's duel on the road (lost twice on purpose, then won)",
         scene="road_duel_test", args=[], fps=0, timeout=1800,
         ok=r"ROAD DUEL: PASS", bad=[r"ROAD DUEL: \d+ FAILED", r"ROAD DUEL FAIL"]),
    dict(name="chapter1", title="Chapter 1: Solhaven (the gate, Hale, the square, Wren, the Sun Court, the Trial, the Sunspire)",
         scene="solhaven_test", args=["mischief", "qa", "body"], fps=10, timeout=5400,
         ok=r"SOLHAVEN TEST: PASS", bad=[r"SOLHAVEN TEST: \d+ FAILED", r"SOLHAVEN FAIL"]),
    dict(name="chapter1_duels", title="Chapter 1's duels on the real duel screen (Hale, Wren, the Trial, Ser Aldric)",
         scene="solhaven_duels_test", args=[], fps=0, timeout=2700,
         ok=r"SOLHAVEN DUELS: PASS", bad=[r"SOLHAVEN DUELS: \d+ FAILED", r"SOLHAVEN DUELS FAIL"]),
    dict(name="side_stories", title="Solhaven's five side stories, every branch",
         scene="side_quests_test", args=[], fps=0, timeout=2700,
         ok=r"SIDE QUESTS: PASS", bad=[r"SIDE QUESTS: \d+ FAILED", r"SIDE QUESTS FAIL"]),
    # (3 December, the story critic's 47, Gary's "apply all": the duels the
    # play-through used to settle by itself, played out on the duel screen,
    # each with its turn count, so the critic can judge them too)
    dict(name="story_duels", title="Tam's, Nell's and Hob's games, Corin's rematch, Bram's lesson and the four side duels, played out on the duel screen (turns counted)",
         scene="story_duels_test", args=[], fps=0, timeout=3600,
         ok=r"STORY DUELS: PASS", bad=[r"STORY DUELS: \d+ FAILED", r"STORY DUELS FAIL"]),
    dict(name="veyl_dawn", title="The end of Chapter 1: the dawn and the map of Veyl",
         scene="veyl_dawn_test", args=["qa", "body"], fps=10, timeout=900,
         ok=r"VEYL DAWN TEST: PASS", bad=[r"VEYL DAWN TEST: \d+ FAILED", r"VEYL DAWN FAIL"]),
    dict(name="story_films", title="The story films (skipping, choices, the join to the 3D)",
         scene="story_film_test", args=[], fps=30, timeout=900,
         ok=r"STORY FILM TEST: PASS", bad=[r"STORY FILM TEST: FAIL"], outdir=False),
    dict(name="controls", title="Every control on the Controls page, pressed for real",
         scene="controls_test", args=[], fps=0, timeout=600,
         ok=r"CONTROLS TEST: ok", bad=[r"CONTROLS TEST: \d+ FAILED", r"^FAIL "], outdir=False),
    dict(name="duel_taps", title="Duels played with random taps (anything a player can press, pressed)",
         scene="duel_monkey", args=["6"], fps=0, timeout=2700,
         ok=None, bad=[r"STALLED", r"PROBLEM:"], outdir=False, quick=False, record=False),
    # How hard the early duels are, against the bands Gary set (3 November):
    # a lesson can't be lost; early story 85-90% for players, so 80-85% for
    # the computer stand-in (kept about 5 points lower: it plays worse than
    # people do). Under the band is too hard; over it, too easy. (600 games
    # a duel: at 200 the same duel moved four points between two runs, most
    # of a band's width.)
    dict(name="rate_lantern", title="Win rate: the Lantern Duel (a lesson: must be 100%)",
         scene="lantern_sim", args=["0.3", "x", "200"], fps=0, timeout=1800,
         rate=(100, 100), outdir=False, quick=False, record=False),
    # (no rematch with Corin: v7 took it out of the story, and lantern_sim's
    # "rematch" only plays the Lantern Duel again, which can't be lost; the
    # first run's "100%, easier than its band" was that, not the game)
    # (16 December: 1,500 games each, not 600. The player's deck is shuffled
    # by an unseeded generator, and 600 games of the same thing gave 78% and
    # 84%. And two more games to measure: Hob's, with the evening's deck, the
    # moth in it, and Corin's rematch by the carts.)
    dict(name="rate_tam", title="Win rate: Tam's friendly game (early story: test band 80-85%)",
         scene="friendly_sim", args=["tam_friendly", "0.3", "1500"], fps=0, timeout=2400,
         rate=(80, 85), outdir=False, quick=False, record=False),
    dict(name="rate_nell", title="Win rate: Nell's friendly game (early story: test band 80-85%)",
         scene="friendly_sim", args=["nell_friendly", "0.3", "1500"], fps=0, timeout=2400,
         rate=(80, 85), outdir=False, quick=False, record=False),
    dict(name="rate_hob", title="Win rate: Hob's evening game (early story: test band 80-85%)",
         scene="friendly_sim", args=["hob_friendly", "0.3", "1500", "second_wind",
              "mine=brookfin,hearth_salamander,lantern_moth,bulwark,healing_draught,healing_draught,bulwark,essence_flask,healing_draught,essence_flask,bulwark,travellers_pack"],
         fps=0, timeout=2400, rate=(80, 85), outdir=False, quick=False, record=False),
    dict(name="rate_rematch", title="Win rate: Corin's rematch by the carts (early story: test band 80-85%)",
         scene="friendly_sim", args=["corin_rematch", "0.3", "1500"], fps=0, timeout=2400,
         rate=(80, 85), outdir=False, quick=False, record=False),
]

# Lines the engine prints that aren't the game's fault (leaks at exit, the
# headless audio driver) and aren't worth Gary's time.
NOISE = [
    r"ObjectDB instances were leaked",
    r"Resources still in use at exit",
    r"^\s+at: cleanup",
    r"--verbose",
    r"Leaked instance",
    r"RID allocations",
    # (a drawn part, on a virtual screen with no sound card: ALSA can't open,
    # and Godot falls back to the dummy audio driver, as headless does)
    r'Condition "status < 0" is true\. Returning: ERR_CANT_OPEN',
    r"^ALSA lib",
    r"Orphan StringName",
    r"Pages in use exist at exit",
]
# (the films' own player is built for the Mac and the iPhone; with their imports
# borrowed on a Linux machine, the engine looks for it and says it isn't there)
if sys.platform.startswith("linux"):
    NOISE.append(r"native_video.*gdextension|GDExtension dynamic library not found")


def run_part(part, out, godot, extra_env):
    name = part["name"]
    logs = os.path.join(out, "logs")
    rec_dir = os.path.join(out, "record")
    run_dir = os.path.join(out, "runs", name)
    for d in (logs, rec_dir, run_dir):
        os.makedirs(d, exist_ok=True)
    rec = os.path.join(rec_dir, name + ".jsonl")
    if os.path.exists(rec):
        os.remove(rec)
    cmd = [godot, "--headless"]
    if part.get("drawn"):
        # (drawn on a virtual screen: the stills need a picture)
        # (no graphics card on the bot's machine: drawn in software at 960 by
        # 540, four frames a second of game, a still every three seconds)
        cmd = ["xvfb-run", "-a", "-s", "-screen 0 960x540x24", godot, "--rendering-driver", "opengl3", "--resolution", "960x540"]
    if part.get("fps"):
        cmd += ["--fixed-fps", str(part["fps"])]
    cmd += ["--path", REPO, "res://tests/%s.tscn" % part["scene"], "--"]
    if part.get("outdir", True):
        cmd.append(run_dir)
    cmd += part.get("args", [])
    # the recorder's settings go in the environment, not the arguments: the
    # tests read their arguments by position, and an extra one was taken as
    # "play only the duel called --record=..." (solhaven_duels_test)
    env = dict(extra_env)
    env.pop("COVENANT_RECORD", None)
    env.pop("COVENANT_RECORD_FPS", None)
    if part.get("record", True):
        env["COVENANT_RECORD"] = rec
        if part.get("fps"):
            env["COVENANT_RECORD_FPS"] = str(part["fps"])
    log_path = os.path.join(logs, name + ".txt")
    timed_out = False
    # (through `script`, so the output comes line by line: a run killed for
    # taking too long still leaves everything it printed up to then)
    shell = "timeout --signal=KILL %d %s" % (part["timeout"], " ".join(shlex.quote(c) for c in cmd))
    wrapped = ["script", "-q", "-e", "-c", shell, "/dev/null"] if shutil.which("script") else ["bash", "-c", shell]
    # (29 December: two parts said "Got stuck" that had been killed at 33 seconds
    # and at seven minutes, the machine being out of memory. It's played again,
    # and if it's killed again that's what's said)
    killed = False
    for go in (1, 2):
        t0 = time.time()
        with open(log_path, "w") as log:
            log.write("$ " + " ".join(shlex.quote(c) for c in cmd) + "\n")
            log.flush()
            p = subprocess.run(wrapped, stdout=log, stderr=subprocess.STDOUT, cwd=REPO, env=env)
        secs = time.time() - t0
        code = p.returncode
        killed = code in (137, -9) and secs < part["timeout"] - 5
        if not killed:
            break
    if not killed and (code == 137 or secs >= part["timeout"] - 1):
        timed_out = True
    with open(log_path, errors="replace") as f:
        text = f.read().replace("\r\n", "\n").replace("\r", "\n")
    r = judge(part, text, secs, timed_out, code, rec)
    if killed:
        r["result"] = "stuck"
        r["notes"].append("the machine killed it, twice, after %d s (out of memory, most likely): not played, and not the game's fault. Run it on its own" % secs)
    seed = re.search(r"^seed=(\d+)", text, re.M)
    if seed and r["result"] != "pass":
        r["notes"].append("the same run again, to the frame: add seed=%s" % seed.group(1))
    return r


ANSI = re.compile(r"\x1b\[[0-9;?]*[A-Za-z]")


def judge(part, text, secs, timed_out, code, rec):
    lines = ANSI.sub("", text).split("\n")
    noise = [re.compile(n, re.I) for n in NOISE]
    errors = {}     # message -> [count, first "at:" line]
    problems = []
    qa = {}
    mischief = []
    passed = False
    rate = None
    i = 0
    while i < len(lines):
        ln = lines[i].rstrip()
        if any(n.search(ln) for n in noise):
            i += 1
            continue
        if ln.startswith("SCRIPT ERROR") or ln.startswith("ERROR:") or ln.startswith("USER SCRIPT ERROR") or ln.startswith("USER ERROR"):
            where = ""
            if i + 1 < len(lines) and lines[i + 1].strip().startswith("at:"):
                where = lines[i + 1].strip()[3:].strip()
            if "rendering/dummy" in where:
                # (the headless runs draw nothing: the stand-in renderer
                # complains about materials it doesn't keep, never the game)
                i += 1
                continue
            key = re.sub(r"\s+", " ", ln)[:300]
            if key not in errors:
                errors[key] = [0, where]
            errors[key][0] += 1
            i += 1
            continue
        if ln.startswith("WARNING:") and "Lambda capture" in ln:
            key = re.sub(r"\s+", " ", ln)[:300]
            errors.setdefault(key, [0, ""])[0] += 1
        # (17 December: a room that's changed since its light was baked draws
        # without it, and says so only in a warning. A hinge added to the
        # attic's shutter did that, and the day passed with the warning in
        # its log: it's a problem, once for each room)
        if ln.startswith("WARNING:") and "isn't what was baked" in ln:
            room = re.search(r"BakedLight: (\w+)'s", ln)
            said = "PROBLEM: %s has lost its baked light (the room was changed: bake it again, or build it the way it was baked)" % (room.group(1) if room else "a room")
            if said not in problems:
                problems.append(said)
        if part.get("ok") and re.search(part["ok"], ln):
            passed = True
        for b in part.get("bad", []):
            if re.search(b, ln):
                problems.append(ln.strip())
        if (re.search(r"\bFAIL\b|FAILED|PROBLEM|STALLED|timed out waiting", ln) and ln.strip() not in problems
                and not (part.get("ok") and re.search(part["ok"], ln)) and not re.search(r"PROBLEMS: none|\b0 FAILED|\b0 problems", ln)):
            problems.append(ln.strip())
        # (27 December, Gary: "the hands go through each other - didnt we create
        # a bot that is suppose to check and fix all things like this". It had
        # a body check since 12 November and was never told to run it, and the
        # glitch watch's own notes only ever went in the report's margins.
        # What tests/hands_watch.gd finds (a hand inside somebody, an arm held
        # as no arm goes, legs going on the spot) is a problem: it fails the
        # part. So is what the body check finds of an arm, or of a hand in
        # somebody else; the rest of what it finds, a knee a few degrees out as
        # someone sits, an elbow brushing a post, is in the report's notes)
        if re.match(r"\s*(HANDS THROUGH|ARM TWISTED|ON THE SPOT|HAND IN THING|NOBODY'S CARRYING|NOBODY'S HAND ON): ", ln) and ln.strip() not in problems:
            problems.append(ln.strip())
        # (28 December, Gary: "Make sure the bot really looks for anything that
        # isn't right and flags anything that is out of place or glitchy". The
        # glitch watch had only ever been counted. Somebody jumping, sliding,
        # snapping, floating, appearing or going while they're looked at, two
        # lines at once, the hero stuck, tiny or out of sight: each fails its
        # part now. So does skin pulled out of shape, a body well inside
        # something, and a thing left hanging in the air.)
        g = re.match(r"\s*QA:\s*(pop|snap|turn|slide|float|vis|lines|control|stuck|tiny|hidden|back)\s", ln)
        if g and len([x for x in problems if x.startswith("QA: " + g.group(1))]) < 12:
            problems.append(re.sub(r"\s+", " ", ln.strip()))
        if ln.startswith("BODY-END:"):
            if re.match(r"BODY-END: (person|skin|hangs|joint .*(shoulder|elbow|wrist))", ln) or (
                    re.match(r"BODY-END: through", ln) and float((re.search(r"is ([\d.]+) cm inside", ln) or [0, 0])[1]) >= 2.0):
                problems.append(ln.strip())
            else:
                qa.setdefault("body", []).append(ln.strip())
        m = re.match(r"\s*QA:\s*(\w+)", ln)
        if m:
            qa.setdefault(m.group(1), []).append(ln.strip())
        if "MISCHIEF" in ln:
            mischief.append(ln.strip())
        m = re.search(r"player wins (\d+)%", ln)
        if m:
            rate = int(m.group(1))
        i += 1
    result = "pass"
    notes = []
    if "rate" in part:
        lo, hi = part["rate"]
        if rate is None:
            result = "fail"
            notes.append("no win rate came out")
        elif rate < lo:
            result = "fail"
            notes.append("too hard: the player won %d%%, the band is %d-%d%%" % (rate, lo, hi))
        elif rate > hi:
            result = "warn"
            notes.append("easier than its band: the player won %d%%, the band is %d-%d%%" % (rate, lo, hi))
        else:
            notes.append("in its band: the player won %d%% (band %d-%d%%)" % (rate, lo, hi))
    elif part.get("ok"):
        if not passed:
            result = "fail"
    if problems:
        result = "fail"
    if errors and result == "pass":
        result = "fail"
    if timed_out:
        result = "stuck"
        notes.append("still going after %d minutes: the bot got stuck here (or the game did)" % (part["timeout"] // 60))
    elif code not in (0, None) and not passed and "rate" not in part and part.get("ok"):
        notes.append("the run ended with code %d" % code)
    # QA: "cut" is a camera cut, listed only to read the rest against; the
    # music lines are the music doing as asked unless it cut off
    qa_shown = {k: v for k, v in qa.items() if k not in ("cut",)}
    last_seen = last_record(rec)
    return dict(name=part["name"], title=part["title"], result=result, secs=round(secs),
                errors=[dict(message=k, count=v[0], where=v[1]) for k, v in errors.items()],
                problems=problems[:60], notes=notes, qa={k: len(v) for k, v in qa_shown.items()},
                qa_examples={k: v[:4] for k, v in qa_shown.items()}, mischief=mischief[:40],
                last_seen=last_seen, rate=rate)


def last_record(rec):
    if not os.path.exists(rec):
        return None
    last = None
    with open(rec, errors="replace") as f:
        for ln in f:
            ln = ln.strip()
            if ln:
                last = ln
    try:
        return json.loads(last) if last else None
    except ValueError:
        return None


def read_record(rec):
    out = []
    if not os.path.exists(rec):
        return out
    with open(rec, errors="replace") as f:
        for ln in f:
            ln = ln.strip()
            if not ln:
                continue
            try:
                out.append(json.loads(ln))
            except ValueError:
                pass
    return out


# ------------------------------------------------------------- write-ups ---

def clock(t):
    t = int(t or 0)
    return "%d:%02d" % (t // 60, t % 60)


def playthrough_md(parts, out, started):
    """The game as the player was shown it, part by part: the critic's copy."""
    w = []
    w.append("# The Covenant War: a play-through, as the player saw it\n")
    w.append("Played by the playtest bot on %s (game build %s). Every line, subtitle, "
             "title card, choice, objective, hint, letter, talk, film and duel, in the "
             "order the player met them. Times are game time from the start of each "
             "part (m:ss). The bot taps on through lines quickly, and headless runs "
             "have no sound device, so gaps are a rough guide to pacing, not a "
             "player's exact reading time. A line marked (voiced) has a recording.\n"
             % (started, git_rev()))
    w.append("Choices: the bot takes the first answer unless a part says otherwise, so "
             "the other answers appear only as options.\n")
    for part in parts:
        rec = read_record(os.path.join(out, "record", part["name"] + ".jsonl"))
        w.append("\n## %s\n" % part["title"])
        if not rec:
            w.append("_(nothing shown to the player was recorded in this part: it plays "
                     "only checks or duels on their own)_\n")
            continue
        stats = record_stats(rec)
        w.append("_%s_\n" % stats)
        for e in rec:
            w.append(fmt_event(e))
    with open(os.path.join(out, "playthrough.md"), "w") as f:
        f.write("\n".join(w) + "\n")


def record_stats(rec):
    lines = [e for e in rec if e["kind"] in ("line", "subtitle", "passing", "duel lesson", "loss line", "duel remark")]
    words = sum(len(str(e.get("text", "")).split()) for e in lines)
    choices = sum(1 for e in rec if e["kind"] == "choice")
    duels = [e for e in rec if e["kind"] == "duel ends"]
    span = rec[-1]["t"] - rec[0]["t"] if len(rec) > 1 else 0
    # the longest the player went without being free to walk, within the part
    free = [e["t"] for e in rec if e["kind"] == "free to move"]
    return ("%d lines (%d words to read), %d choices, %d duels (%s), %s of game time"
            % (len(lines), words, choices, len(duels),
               ", ".join("%s %s" % (d.get("who", "?"), d.get("text")) for d in duels) or "none",
               clock(span)))


def fmt_event(e):
    k = e["kind"]
    t = clock(e.get("t"))
    who = e.get("who", "")
    text = e.get("text", "")
    voiced = " (voiced)" if e.get("voiced") else ""
    if k in ("line", "subtitle"):
        if who:
            return "- `%s` **%s:** %s%s" % (t, who, text, voiced)
        return "- `%s` _%s_%s" % (t, text, voiced)
    if k == "passing":
        return "- `%s` **%s** (said in passing, the player walking): %s" % (t, who, text)
    if k == "title card":
        return "- `%s` [TITLE CARD] %s" % (t, text)
    if k == "choice":
        return "- `%s` [CHOICE%s] %s" % (t, " for " + who if who else "", " | ".join(e.get("options", [])))
    if k == "picked":
        return "- `%s` [PICKED] %s" % (t, text)
    if k == "objective":
        return "- `%s` [OBJECTIVE] %s" % (t, text)
    if k == "hint":
        return "- `%s` [HINT] %s" % (t, text)
    if k == "toast":
        return "- `%s` [TOAST] %s" % (t, text)
    if k == "stand-in":
        return "- `%s` [NOT IN THE GAME] %s" % (t, text)
    if k == "place":
        return "- `%s` [PLACE NAME] %s" % (t, text)
    if k == "letter":
        return "- `%s` [LETTER] %s" % (t, text.replace("\n", " / "))
    if k == "talk":
        return "- `%s` [TALKS TO] %s" % (t, who)
    if k == "cutscene":
        return "- `%s` [CUTSCENE BEGINS]" % t
    if k == "cutscene ends":
        return "- `%s` [CUTSCENE ENDS]" % t
    if k == "free to move":
        return "- `%s` [PLAYER FREE TO MOVE]%s" % (t, " objective: " + text if text else "")
    if k == "duel":
        return "- `%s` [DUEL BEGINS] against %s: %s%s" % (t, who or "?", text, (" (rule: %s)" % e["rule"]) if e.get("rule") else "")
    if k == "duel ends":
        return "- `%s` [DUEL ENDS] %s against %s (%s of game time)" % (t, text, who or "?", clock(e.get("secs")))
    if k == "duel lesson":
        return "- `%s` [BRAM'S LESSON IN THE DUEL%s] %s" % (t, "" if who in ("", "Bram") else ", " + who, text)
    if k == "duel remark":
        return "- `%s` [RIVAL'S REMARK, %s] %s" % (t, e.get("when", ""), text)
    if k == "loss line":
        return "- `%s` [AFTER A LOSS] **%s:** %s" % (t, who, text)
    if k == "card given":
        return "- `%s` [CARD GIVEN] %s" % (t, text)
    if k == "name asked":
        return "- `%s` [NAME ASKED] %s -> %s" % (t, text, e.get("answer", ""))
    if k == "deck chosen":
        return "- `%s` [DECK CHOSEN] %s -> %s" % (t, text, e.get("answer", ""))
    if k == "notice":
        return "- `%s` [NOTICE] %s: %s" % (t, who, text.replace("\n", " "))
    return "- `%s` [%s] %s %s" % (t, k.upper(), who, text)


RESULT_WORDS = {"pass": "Passed", "warn": "Passed, with a note", "fail": "Problems found", "stuck": "Got stuck"}


def report_md(results, out, started, total_secs):
    order = {"stuck": 0, "fail": 1, "warn": 2, "pass": 3}
    bad = [r for r in results if r["result"] in ("stuck", "fail")]
    w = []
    w.append("# Playtest bot report\n")
    w.append("Played %s, game build %s, %d parts in %s.\n"
             % (started, git_rev(), len(results), clock(total_secs).replace(":", " min ", 1) + " s"))
    if not bad:
        w.append("**Every part played through cleanly.**\n")
    else:
        w.append("**%d of %d parts need looking at.**\n" % (len(bad), len(results)))
    w.append("| Part | Result | Time | Errors | Problems |")
    w.append("|---|---|---|---|---|")
    for r in results:
        w.append("| %s | %s | %s | %d | %d |" % (r["title"], RESULT_WORDS[r["result"]], clock(r["secs"]),
                                                sum(e["count"] for e in r["errors"]), len(r["problems"])))
    w.append("")
    for r in sorted(results, key=lambda r: order[r["result"]]):
        if r["result"] == "pass" and not r["qa"] and not r["notes"]:
            continue
        w.append("## %s: %s\n" % (r["title"], RESULT_WORDS[r["result"]]))
        for n in r["notes"]:
            w.append("- %s" % n)
        if r["result"] == "stuck" and r["last_seen"]:
            ls = r["last_seen"]
            w.append("- The last thing the player was shown: %s %s%s" % (
                ls.get("kind", ""), (ls.get("who", "") + ": ") if ls.get("who") else "", ls.get("text", "")))
        if r["problems"]:
            w.append("\nWhat the play-through flagged:\n")
            for p in r["problems"][:30]:
                w.append("- `%s`" % p[:400])
        if r["errors"]:
            w.append("\nErrors in the game's code (each once, with how often it happened):\n")
            for e in sorted(r["errors"], key=lambda e: -e["count"])[:25]:
                w.append("- %dx `%s`%s" % (e["count"], e["message"][:300], ("  (at %s)" % e["where"]) if e["where"] else ""))
        if r["qa"]:
            w.append("\nThe glitch watch (QA): " + ", ".join("%s %d" % (k, v) for k, v in sorted(r["qa"].items())))
            for k, ex in sorted(r["qa_examples"].items()):
                for x in ex[:2]:
                    w.append("  - `%s`" % x[:300])
        if r["mischief"]:
            w.append("\nThe mischief round:\n")
            for m in r["mischief"][:12]:
                w.append("- `%s`" % m[:300])
        w.append("")
    w.append("\nFull output of each part: logs/<part>.txt. What the player was shown: playthrough.md.\n")
    with open(os.path.join(out, "report.md"), "w") as f:
        f.write("\n".join(w) + "\n")


def story_part(rec, out):
    """tools/story_check.py over every record of the run, as a part of its own."""
    r = subprocess.run([sys.executable, os.path.join(REPO, "tools", "story_check.py"), "--plant", rec], capture_output=True, text=True)
    n = subprocess.run([sys.executable, os.path.join(REPO, "tools", "not_tried.py"), rec], capture_output=True, text=True)
    os.makedirs(os.path.join(out, "logs"), exist_ok=True)
    with open(os.path.join(out, "logs", "story.txt"), "w") as f:
        f.write(r.stdout + r.stderr)
    with open(os.path.join(out, "not_tried.txt"), "w") as f:
        f.write(n.stdout + n.stderr)
    faults = [ln.strip() for ln in r.stdout.splitlines() if ln.startswith("  FAULT")] + [ln for ln in r.stdout.splitlines() if ln.startswith("PLANTED and missed")]
    if r.returncode not in (0, 1):
        faults.append("story_check.py stopped: " + r.stderr[-200:])
    head = n.stdout.splitlines()[0] if n.stdout else "NOT TRIED: couldn't be worked out"
    print("[story] what was shown, read through for what doesn't follow: %s\n        %s (not_tried.txt)" % ("ok" if not faults else "%d faults" % len(faults), head), flush=True)
    return dict(name="story", title="What the player was shown, read in order for what doesn't follow (words said before they're known, letters never shown, answers nobody answers, things that aren't so)",
                result="pass" if not faults else "fail", secs=0, problems=faults, errors=[], qa={}, qa_examples={}, mischief=[], notes=[head], last_seen=None, rate=None)


def git_rev():
    try:
        return subprocess.check_output(["git", "-C", REPO, "rev-parse", "--short", "HEAD"], text=True).strip()
    except Exception:
        return "?"


# ------------------------------------------------------------------ main ---

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--out", default="")
    ap.add_argument("--only", default="", help="parts to play, by name, comma separated")
    ap.add_argument("--skip", default="", help="parts to leave out")
    ap.add_argument("--quick", action="store_true", help="no mischief rounds, no random-tap duels or win rates")
    ap.add_argument("--godot", default=os.environ.get("GODOT", "godot"))
    ap.add_argument("--list", action="store_true")
    ap.add_argument("--write-only", action="store_true", help="write the report again from an earlier run's logs (with --out)")
    a = ap.parse_args()
    if a.list:
        for p in PARTS:
            print("%-22s %s" % (p["name"], p["title"]))
        return 0
    parts = PARTS
    if a.only:
        want = [x.strip() for x in a.only.split(",") if x.strip()]
        unknown = [x for x in want if x not in [p["name"] for p in PARTS]]
        if unknown:
            print("no such part: %s (see --list)" % ", ".join(unknown))
            return 2
        parts = [p for p in PARTS if p["name"] in want]
    if a.skip:
        skip = set(x.strip() for x in a.skip.split(","))
        parts = [p for p in parts if p["name"] not in skip]
    if a.quick:
        parts = [p for p in parts if p.get("quick", True)]
        for p in parts:
            p["args"] = [x for x in p.get("args", []) if x != "mischief"]
    started = datetime.datetime.now().strftime("%d %B %Y, %H:%M")
    out = a.out or os.path.join("/tmp", "playtest", datetime.datetime.now().strftime("%Y-%m-%d_%H%M"))
    os.makedirs(out, exist_ok=True)
    env = dict(os.environ)
    results = []
    t0 = time.time()
    if a.write_only:
        was = {}
        try:
            was = {r["name"]: r for r in json.load(open(os.path.join(out, "summary.json")))["parts"]}
        except (OSError, ValueError, KeyError):
            pass
        for p in parts:
            log = os.path.join(out, "logs", p["name"] + ".txt")
            if os.path.exists(log):
                text = open(log, errors="replace").read().replace("\r\n", "\n").replace("\r", "\n")
                old = was.get(p["name"], {})
                results.append(judge(p, text, old.get("secs", 0), old.get("result") == "stuck", 0,
                                     os.path.join(out, "record", p["name"] + ".jsonl")))
        total_was = sum(r["secs"] for r in results)
    else:
        for n, p in enumerate(parts):
            print("[%d/%d] %s ..." % (n + 1, len(parts), p["title"]), flush=True)
            r = run_part(p, out, a.godot, env)
            results.append(r)
            print("      %s in %s%s" % (RESULT_WORDS[r["result"]], clock(r["secs"]),
                                         (": " + "; ".join(r["notes"])) if r["notes"] else ""), flush=True)
            # write as it goes, so a long run can be read before it ends
            report_md(results, out, started, time.time() - t0)
            playthrough_md([q for q in parts if q["name"] in [x["name"] for x in results]], out, started)
    # (29 December) the whole of what was shown read through for what doesn't
    # follow, and what nobody tried said out loud
    rec = os.path.join(out, "record")
    if os.path.isdir(rec):
        results.append(story_part(rec, out))
    total = time.time() - t0 if not a.write_only else total_was
    report_md(results, out, started, total)
    playthrough_md(parts, out, started)
    with open(os.path.join(out, "summary.json"), "w") as f:
        json.dump(dict(started=started, build=git_rev(), secs=round(total), parts=results), f, indent=1)
    print("\nReport: %s\nWhat the player saw: %s" % (os.path.join(out, "report.md"), os.path.join(out, "playthrough.md")))
    return 0 if all(r["result"] in ("pass", "warn") for r in results) else 1


if __name__ == "__main__":
    sys.exit(main())

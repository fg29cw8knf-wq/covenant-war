#!/usr/bin/env python3
"""The sounds of the Last Page's ending in Bram's duel (30 November, Gary:
"When the summon is finished give it a better ending with better sound
effects"). Orlanthe's going was one made sound (`ascend`, a rising tone) in
the second and a quarter before the white. Now her pages come back to her
book, the book shuts, and she goes up her light (WhiteSky._page_closes), and
each has a sound of its own, from real recordings where a recording can be
had.

Three recordings from Freesound, each public domain under Creative Commons
Zero (CC0): free to use in a game that's sold, with no credit owed. Claude
found and downloaded them (Gary's 25 November "can you find them online and
use them"), as Freesound's high-quality previews (192 kbps MP3).

    page_gather   two riffles of a book's pages, one after the other: every
                  page in the air drawn back to her book
    page_flutter  one more riffle, quicker and finer: played over the first,
                  a little after it, so it's many pages and not one book
    book_thud     the same book's pages let fall shut: the body of the book
                  shutting
    book_shut     a deep, round boom with a long tail, under the thud: a
                  god's book shutting. It's nearly all under 150 Hz, which a
                  phone's speaker doesn't give, so tools/sfx_lift.py adds its
                  own overtones and a soft rush of air to it first (as it did
                  for Gary's light_wave): that's the one sound here that's
                  more than a stretch of a recording.
    page_ascend   a slow, bright, breathy shimmer rising and dying away: her
                  going up the light into the tear, and on under the white
    quill_write   a quill on parchment: his name written on the Last Page
                  while the player holds it down (added the same night)

    python3 -I tools/fit_page_sounds.py <folder they were downloaded to>
    python3 -I tools/fit_page_sounds.py <folder> --out /tmp/fitted
    python3 -I tools/fit_page_sounds.py <folder> --only book_shut

Each is treated as tools/fit_recorded_sounds.py treats its long ones
(fit_long: levelled, its fades written in), saved as Ogg, and listed in
assets/sfx/SOURCES_page.md. The pages' recording was made right against the
microphone: its thump under 250 Hz is taken off the riffles (kept in the
thud, which is what the thud is).
"""
import glob
import os
import subprocess
import sys
import tempfile

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fit_recorded_sounds as fr  # noqa: E402

# name: (number, page, title, author, from s, to s, how, lifted). `how` as LONG
# in fit_recorded_sounds.py; `lifted`: sfx_lift.py's --harm and --rush, for a
# boom a phone couldn't give.
PAGE = {
    "page_gather": ("232167", "https://freesound.org/s/232167/", "Pages- Turning and Riffling", "Hephaestus",
        40.5, 42.05, {"highpass": 250.0, "loud": 0.2, "in": 0.03, "out": 0.25}, None),
    "page_flutter": ("232167", "https://freesound.org/s/232167/", "Pages- Turning and Riffling", "Hephaestus",
        18.38, 19.1, {"highpass": 250.0, "loud": 0.18, "in": 0.02, "out": 0.15}, None),
    "book_thud": ("232167", "https://freesound.org/s/232167/", "Pages- Turning and Riffling", "Hephaestus",
        38.52, 39.0, {"loud": 0.3, "in": 0.004, "out": 0.15}, None),
    "book_shut": ("255111", "https://freesound.org/s/255111/", "Cinematic_Boom_Rhapsodize", "rhapsodize",
        0.0, 4.6, {"loud": 0.26, "in": 0.004, "out": 2.0}, (0.7, 0.3)),
    "page_ascend": ("466829", "https://freesound.org/s/466829/", "Ethereal Teleport", "Breviceps",
        2.3, 8.3, {"loud": 0.2, "in": 0.5, "out": 2.2}, None),
    # (30 November, night: the Last Page is signed, held down: a quill on
    # parchment while his name is written, WhiteSky._sign_page. A very quiet
    # recording: this is its busiest two and a half seconds, brought up.)
    "quill_write": ("507864", "https://freesound.org/s/507864/", "Quill and Parchment", "Nickh69",
        30.9, 33.4, {"highpass": 300.0, "loud": 0.17, "in": 0.04, "out": 0.2}, None),
}
WHERE = {
    "page_gather": "every page in the air drawn back to Orlanthe's book, at the end of Bram's duel (`WhiteSky._page_closes`)",
    "page_flutter": "over it, a little after: more pages",
    "book_thud": "her book shutting: the body of it",
    "book_shut": "under the thud: the deep boom of it, and its light going out across the snow",
    "page_ascend": "her going up the light into the tear, and on under the white (the made `ascend` was there)",
    "quill_write": "his name written on the Last Page while it's held down (`WhiteSky._sign_page`)",
}


def main():
    args = sys.argv[1:]
    out_dir = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "sfx")
    if "--out" in args:
        i = args.index("--out")
        out_dir = args[i + 1]
        del args[i:i + 2]
    only = ""
    if "--only" in args:
        i = args.index("--only")
        only = args[i + 1]
        del args[i:i + 2]
        if only not in PAGE:
            sys.exit("--only: one of %s" % ", ".join(PAGE))
    if len(args) != 1:
        sys.exit(__doc__)
    src = args[0]
    os.makedirs(out_dir, exist_ok=True)
    notes = ["# The Last Page: its recorded sounds", "",
        "Written by `tools/fit_page_sounds.py` (30 November 2026). Each is from one",
        "recording on Freesound, public domain under Creative Commons Zero (CC0): free",
        "to use in a game that's sold, with no credit owed. Claude found and downloaded",
        "them (Freesound's high-quality previews). Each is one stretch of one",
        "recording, levelled, with its fades written into the file, saved as Ogg.",
        "`book_shut` alone has something added: its own overtones and a soft rush of",
        "air (`tools/sfx_lift.py`), so a phone's small speaker gives it.", "",
        "| File | Recording | Stretch | Where it's heard |", "| --- | --- | --- | --- |"]
    lift = os.path.join(os.path.dirname(os.path.abspath(__file__)), "sfx_lift.py")
    for name, (num, page, title, author, start, end, how, lifted) in PAGE.items():
        fname = name + ".ogg"
        if not only or only == name:
            found = sorted(f for f in glob.glob(os.path.join(src, "*%s*" % num)) if os.path.isfile(f) and os.path.getsize(f) > 0
                           and f.lower().endswith((".mp3", ".flac", ".wav", ".ogg")))
            if not found:
                sys.exit("missing: a file with %s in its name in %s (%s)" % (num, src, page))
            source = found[0]
            with tempfile.TemporaryDirectory() as tmp:
                if lifted:
                    up = os.path.join(tmp, "lifted.wav")
                    subprocess.run([sys.executable, "-I", lift, source, up, "--harm", str(lifted[0]), "--rush", str(lifted[1])], check=True)
                    source = up
                x, gain = fr.fit_long(fr.decode(source), start, end, how)
            fname = fr.save_long(out_dir, name, x)
            print("%-18s Freesound %-7s %.2f s  gain %+5.1f dB  loud %.3f  peak %.2f" % (
                fname, num, len(x) / fr.SR, 20 * np.log10(gain), fr.loudest(x), float(abs(x).max())))
        notes.append("| `%s` | [%s](%s), by %s | %.2f to %.2f s | %s |" % (fname, title, page, author, start, end, WHERE[name]))
    if os.path.abspath(out_dir).endswith(os.path.join("assets", "sfx")):
        with open(os.path.join(out_dir, "SOURCES_page.md"), "w") as f:
            f.write("\n".join(notes) + "\n")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""The hooded figure's own sounds (29 November, Gary: "When the hooded
creature appears for the first time I don't like the sound effect change it
to something better"), and Orlanthe's seal in Bram's duel (the same day,
his yes to "Give Orlanthe's seal its own sound": this one until he makes
his own, its prompt on the Sounds tab of Still to Make).

Three real recordings from Freesound, each public domain under Creative
Commons Zero (CC0): free to use in a game that's sold, with no credit owed.
They were found and downloaded by Claude (Gary's 25 November "can you find
them online and use them", for real sounds over made ones), as Freesound's
high-quality previews (192 kbps MP3).

    hunter_whisper  a spectral whisper on a breeze: it forming in the snow on
                    the walk, and going again in the gust
    hunter_reveal   a deep, dark ghostly whoosh into a hit: it being whole
                    (the glimpse), and seen on the rim in the lightning
    hunter_thunder  a close lightning strike, its crack and roll: the bolt
                    behind it on the rim (the ice cracking was there before)
    orlanthe_seal   a magical whir rising into a boom: Orlanthe's seal
                    gathering in her hands and cast on the pack
                    (WhiteSky._orlanthe_casts; its boom SEAL_BOOM_AT 1.0 s in)
    hunter_howl     (30 November, Gary: "The sound after Bram picks up the
                    baby as shard hunter appears is weird change it for
                    something better": it was his hound_whine slowed to 0.72)
                    one wolf's howl, far off across a frozen valley, in the
                    hush before the lightning shows the hooded figure on the
                    rim (WhiteSky._far_howl)

    python3 -I tools/fit_hunter_sounds.py <folder they were downloaded to>
    python3 -I tools/fit_hunter_sounds.py <folder> --out /tmp/fitted
    python3 -I tools/fit_hunter_sounds.py <folder> --only hunter_howl

(--only: fit just that one, from its one download; the others are left as
they are in assets/sfx, and SOURCES_hunter.md is still written in full.)

Each is one stretch of one recording, treated exactly as
tools/fit_recorded_sounds.py treats its long ones (fit_long: rumble under
50 Hz off, levelled, its fades written in, nothing mixed in), saved as Ogg,
and listed in assets/sfx/SOURCES_hunter.md.
"""
import glob
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fit_recorded_sounds as fr  # noqa: E402

# name: (number, page, title, author, from s, to s, how), as LONG in
# fit_recorded_sounds.py ("loud": its loudest twelfth of a second; "in",
# "out": the fades written into the file, s)
HUNTER = {
    # It forms in the lifted snow (WhiteSky._glimpse): a breath of whisper
    # rising out of the hush and falling away, its loudest 1.1 s in, about
    # where it's half there. Breathy and mid-band (1.5 to 1.9 kHz at its
    # heart), so a phone's speaker gives all of it.
    "hunter_whisper": ("856169", "https://freesound.org/s/856169/", "Spectral Ghost Whisper Breeze Whoosh",
        "brktkrgll", 0.0, 2.6, {"loud": 0.16, "in": 0.2, "out": 0.6}),
    # It's whole: a dark rush that lands as a deep, hollow hit 0.34 s in and
    # dies over five seconds. Most of it is low, but the hit's own body is
    # 300 to 800 Hz, which a phone gives.
    "hunter_reveal": ("522691", "https://freesound.org/s/522691/", "Woosh, Dark, Impact, Deep, Ghost",
        "julianmateo_", 0.44, 6.3, {"loud": 0.24, "in": 0.02, "out": 2.2}),
    # The bolt behind it on the rim: a close strike, the crack 0.1 s in, then
    # its roll for six seconds.
    "hunter_thunder": ("840628", "https://freesound.org/s/840628/", "Closeup Thunder Strike 01",
        "loganzsound", 0.54, 7.6, {"loud": 0.26, "in": 0.01, "out": 2.6}),
    # Orlanthe's seal: a whir rising out of nothing for a second, then a
    # boom with a long bright ring; cut so the boom is 1.0 s in.
    "orlanthe_seal": ("847621", "https://freesound.org/s/847621/", "Magic Spell - Whir, and Boom",
        "CVLTIV8R", 0.1, 4.9, {"loud": 0.24, "in": 0.1, "out": 1.6}),
    # The howl before it's seen on the rim: a solitary wolf recorded across
    # an ice-filled creek in Alaska (its own long echo off the ice), the
    # fourth howl of the recording, the clearest: it rises over the first
    # half second, holds near 390 Hz with its overtones to 1.1 kHz (a phone
    # gives it), and is faded away under the thunder that follows 2.6 s in.
    "hunter_howl": ("500646", "https://freesound.org/s/500646/", "Cooper Creek 20160313_014852 solitary wolf howl very clear",
        "betchkal", 40.35, 45.6, {"loud": 0.14, "in": 0.25, "out": 2.4}),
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
        if only not in HUNTER:
            sys.exit("--only: one of %s" % ", ".join(HUNTER))
    if len(args) != 1:
        sys.exit(__doc__)
    src = args[0]
    os.makedirs(out_dir, exist_ok=True)
    notes = ["# The hooded figure's recorded sounds, and Orlanthe's seal", "",
        "Written by `tools/fit_hunter_sounds.py` (29 and 30 November 2026). Each is one",
        "recording from Freesound, public domain under Creative Commons Zero (CC0):",
        "free to use in a game that's sold, with no credit owed. Claude found and",
        "downloaded them (Freesound's high-quality previews). Each is one stretch of",
        "one recording, levelled, with its fades written into the file, saved as Ogg;",
        "nothing is mixed in.", "",
        "| File | Recording | Stretch | Where it's heard |", "| --- | --- | --- | --- |"]
    where = {
        "hunter_whisper": "it forming in the snow on the walk (`WhiteSky._glimpse`), and going in the gust",
        "hunter_reveal": "it whole on the walk, and seen on the rim in the lightning (`_rim_flash`)",
        "hunter_thunder": "the bolt behind it on the rim (for `ice_crack` and `thunder_far` there)",
        "orlanthe_seal": "Orlanthe's seal gathering and cast on the pack in Bram's duel (`_orlanthe_casts`)",
        "hunter_howl": "far off in the hush before the lightning shows it on the rim (`_far_howl`; Gary's `hound_whine`, slowed, was there)",
    }
    for name, (num, page, title, author, start, end, how) in HUNTER.items():
        fname = name + ".ogg"
        if not only or only == name:
            found = sorted(f for f in glob.glob(os.path.join(src, "*%s*" % num)) if os.path.isfile(f))
            if not found:
                sys.exit("missing: a file with %s in its name in %s (%s)" % (num, src, page))
            x, gain = fr.fit_long(fr.decode(found[0]), start, end, how)
            fname = fr.save_long(out_dir, name, x)
            print("%-20s Freesound %-7s %.2f s  gain %+5.1f dB  loud %.3f  peak %.2f" % (
                fname, num, len(x) / fr.SR, 20 * __import__("numpy").log10(gain), fr.loudest(x),
                float(abs(x).max())))
        notes.append("| `%s` | [%s](%s), by %s | %.2f to %.2f s | %s |" % (fname, title, page, author, start, end, where[name]))
    if os.path.abspath(out_dir).endswith(os.path.join("assets", "sfx")):
        with open(os.path.join(out_dir, "SOURCES_hunter.md"), "w") as f:
            f.write("\n".join(notes) + "\n")


if __name__ == "__main__":
    main()

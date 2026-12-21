#!/usr/bin/env python3
"""Leaves out of an app's pack the Theora copy of every film the app carries
whole (21 December: the Mac app's zip went over GitHub's 2 GB limit for a
release file once its shaders were baked in, 2.27 GB, and the iPhone's
Xcode project was 9 MB under it; the Theora copies of the films the apps
play from their 4K masters, about 110 MB, were in both and never played).

A film's master is on the "films" release and fetched into
addons/native_video/films/ by tools/fetch_native.sh: <film>_4k.mp4 for a
story film (its copy assets/movies/<film>.ogv), <card>_full.mp4 and
<card>_short.mp4 for a summon clip (assets/movies/summons/<card>_full.ogv,
_short.ogv). Only when the native player's libraries were fetched too
(addons/native_video/bin/native_video.gdextension), so an app that can't
play a master keeps the copy. Run by tools/build_mac.sh and
tools/build_ios.sh before the export; prints what it left out.

    python3 tools/skip_theora.py <preset name>
"""
import os
import re
import sys

FILMS = "addons/native_video/films"
PLAYER = "addons/native_video/bin/native_video.gdextension"


def copies() -> list:
    if not os.path.isfile(PLAYER) or not os.path.isdir(FILMS):
        return []
    out = []
    for name in sorted(os.listdir(FILMS)):
        if not name.endswith(".mp4"):
            continue
        stem = name[:-4]
        if stem.endswith("_4k"):
            ogv = "assets/movies/%s.ogv" % stem[:-3]
        elif stem.endswith("_full") or stem.endswith("_short"):
            ogv = "assets/movies/summons/%s.ogv" % stem
        else:
            continue
        if os.path.isfile(ogv):
            out.append(ogv)
    return out


def main() -> None:
    preset = sys.argv[1]
    skip = copies()
    if not skip:
        print("skip_theora: nothing left out of %s (no player, or no masters fetched)" % preset)
        return
    text = open("export_presets.cfg").read()
    lines = text.split("\n")
    current_name = None
    in_preset = False
    for i, line in enumerate(lines):
        if re.match(r"^\[preset\.\d+\]$", line):
            in_preset = True
            current_name = None
            continue
        if line.startswith("["):
            in_preset = False
            continue
        if in_preset and line.startswith("name="):
            current_name = line[len("name="):].strip('"')
        if in_preset and current_name == preset and line.startswith("exclude_filter="):
            have = line[len("exclude_filter="):].strip('"')
            parts = [p.strip() for p in have.split(",") if p.strip()]
            parts += [p for p in skip if p not in parts]
            lines[i] = 'exclude_filter="%s"' % ", ".join(parts)
            open("export_presets.cfg", "w").write("\n".join(lines))
            print("skip_theora: left out of %s: %s" % (preset, ", ".join(skip)))
            return
    raise SystemExit("skip_theora: no exclude_filter for preset %r" % preset)


if __name__ == "__main__":
    main()

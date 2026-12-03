#!/usr/bin/env python3
"""Take the colour out of a model's picture towards silver, in place.

    python3 tools/silver_texture.py <picture.png> [--keep 0.22] [--tint 0.97,1.0,1.06]

Each pixel keeps its lightness; its colour is brought down to `--keep` of
itself (0: grey, 1: as it was), then multiplied by `--tint` (a cool silver by
default). Made 3 December 2026 for the Unspent Hour (Gary's yes to the story
critic's 11, "the Unspent Hour doesn't look like its card"): Tripo made his
clear glass hourglass violet, and close and dark it read as a plum. Its
colour picture was run with the defaults, its glow map with --keep 0.4
--tint 1.0,0.98,0.95. The pictures as they were are in git history (the
commit before "the Unspent Hour silvered"). Import the picture again after
(a side project with the same import settings is quickest when the game's
imports are borrowed: docs/handover/2026-12-03.md).
"""
import argparse

import numpy as np
from PIL import Image


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("picture")
    ap.add_argument("--keep", type=float, default=0.22)
    ap.add_argument("--tint", default="0.97,1.0,1.06")
    a = ap.parse_args()
    tint = np.array([float(v) for v in a.tint.split(",")], np.float32)
    im = Image.open(a.picture).convert("RGB")
    px = np.asarray(im).astype(np.float32) / 255.0
    lum = (px * np.array([0.2126, 0.7152, 0.0722], np.float32)).sum(2, keepdims=True)
    out = np.clip((lum + (px - lum) * a.keep) * tint, 0.0, 1.0)
    Image.fromarray((out * 255.0 + 0.5).astype(np.uint8)).save(a.picture)
    print("%s: mean colour now %s" % (a.picture, (out.reshape(-1, 3).mean(0) * 255).round()))


if __name__ == "__main__":
    main()

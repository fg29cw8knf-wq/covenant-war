#!/usr/bin/env python3
"""Puts each model's walk stills (tests/bram_walk_peek.tscn, run by
tools/cast_sheets.sh) on one sheet: standing and four moments of a stride
from the front, then the side, then behind, each labelled.

    python3 tools/cast_sheets.py <dir> [model ...]
"""
import os, sys
from PIL import Image, ImageDraw

CELL = (200, 320)
CROP = (120, 60, 520, 700)


def sheet(d, m):
    rows = [["stand_front"] + ["front_%d" % k for k in range(4)],
            ["side_%d" % k for k in range(4)],
            ["back_%d" % k for k in range(4)]]
    w = Image.new("RGB", (CELL[0] * 5, CELL[1] * 3 + 30), (24, 24, 28))
    dr = ImageDraw.Draw(w)
    dr.text((8, 8), m, fill=(240, 220, 160))
    for r, row in enumerate(rows):
        for c, nm in enumerate(row):
            p = os.path.join(d, m, "%s_%s.png" % (m, nm))
            if not os.path.exists(p):
                continue
            im = Image.open(p).convert("RGB").crop(CROP).resize(CELL, Image.LANCZOS)
            w.paste(im, (c * CELL[0], 30 + r * CELL[1]))
            dr.text((c * CELL[0] + 4, 30 + r * CELL[1] + 4), nm, fill=(255, 255, 255))
    os.makedirs(os.path.join(d, "sheets"), exist_ok=True)
    out = os.path.join(d, "sheets", m + ".png")
    w.save(out)
    return out


def main():
    d = sys.argv[1]
    models = sys.argv[2:] or sorted(x for x in os.listdir(d) if os.path.isdir(os.path.join(d, x)) and x != "sheets")
    for m in models:
        print("cast_sheets:", sheet(d, m))


if __name__ == "__main__":
    main()

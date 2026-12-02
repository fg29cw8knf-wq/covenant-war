#!/usr/bin/env python3
"""Cutscene strips (2 December, Gary's yes to "every cutscene saved as a strip
of pictures, a few a second, read through like a viewer"): a folder of stills,
in the order they were taken, laid out as pages of frames with each one's name
under it, so a scene can be read through at a glance.

The stills come from the play-throughs' own "every" options, drawn:
    film_test.tscn  -- <dir> <part> <every_n_frames> keys [only]
    p1_v7_test.tscn -- <dir> keys every=<n>
    white_sky_test.tscn -- <dir> <every_s> keys
then
    python3 tools/strips.py <dir> [--cols 5] [--rows 4] [--match f]
writes <dir>/strips/page_01.png and on. --match keeps the stills whose name
has that in it (f: film_test's every-n frames).
"""
import argparse, glob, os
from PIL import Image, ImageDraw

ap = argparse.ArgumentParser()
ap.add_argument("dir")
ap.add_argument("--cols", type=int, default=5)
ap.add_argument("--rows", type=int, default=4)
ap.add_argument("--match", default="")
ap.add_argument("--cell", default="384x216")
a = ap.parse_args()
cw, ch = (int(x) for x in a.cell.split("x"))
files = sorted(f for f in glob.glob(os.path.join(a.dir, "*.png")) if a.match in os.path.basename(f))
out = os.path.join(a.dir, "strips")
os.makedirs(out, exist_ok=True)
per = a.cols * a.rows
pages = 0
for start in range(0, len(files), per):
    page = Image.new("RGB", (a.cols * cw, a.rows * (ch + 16)), (16, 16, 20))
    dr = ImageDraw.Draw(page)
    for i, f in enumerate(files[start:start + per]):
        im = Image.open(f).convert("RGB")
        im.thumbnail((cw, ch), Image.LANCZOS)
        x, y = (i % a.cols) * cw, (i // a.cols) * (ch + 16)
        page.paste(im, (x + (cw - im.width) // 2, y))
        dr.text((x + 4, y + ch + 2), os.path.splitext(os.path.basename(f))[0], fill=(230, 220, 180))
    pages += 1
    page.save(os.path.join(out, "page_%02d.png" % pages))
print("strips: %d stills on %d pages in %s" % (len(files), pages, out))

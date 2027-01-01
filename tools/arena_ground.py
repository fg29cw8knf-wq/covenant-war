"""The ground under an arena piece past its painting's lit edge (1 January
2027): the arena's own cracked stone, from the middle of its floor, darkened
towards the edge as the floor is, in the ragged round of Ashford's lawn patch.

  python3 tools/arena_ground.py       writes assets/art/mats/ground_<arena>_patch.png
"""
import os
import numpy as np
from PIL import Image, ImageFilter

M = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets/art/mats/")
RAG = np.asarray(Image.open(M + "ground_ashford_patch.png").convert("RGBA"))[..., 3].astype(np.float32) / 255
# how lit the stone is under a piece, and the colour the place throws on it
LIT = {"emberforge": (0.62, (1.16, 0.86, 0.7)), "tidegrove": (0.72, (0.86, 1.06, 0.84)), "veilwild": (0.6, (0.92, 0.88, 1.16)),
       "ironstone": (0.66, (1.12, 0.98, 0.8)), "solhaven": (0.95, (1.12, 1.02, 0.86))}
for n, (k, tint) in LIT.items():
    im = Image.open(M + "mat_%s.jpg" % n).convert("RGB"); w = im.width; c = w // 2; r = int(w * 0.16)
    a = np.asarray(im.crop((c - r, c - r, c + r, c + r)).resize((512, 512), Image.LANCZOS)).astype(np.float32)
    a = a / np.maximum(np.asarray(Image.fromarray(a.astype("u1")).filter(ImageFilter.GaussianBlur(70))).astype(np.float32), 8) * a.mean((0, 1))
    y, x = np.mgrid[0:512, 0:512]; d = np.hypot(x - 255.5, y - 255.5) / 256
    fall = np.clip(1.12 - 0.62 * d ** 1.6, 0.3, 1)[..., None]
    out = np.clip(a * k * np.array(tint) * fall, 0, 255).astype("u1")
    Image.fromarray(np.dstack([out, (RAG * 255).astype("u1")]), "RGBA").save(M + "ground_%s_patch.png" % n, optimize=True)
    print(n, out.mean((0, 1)).round())

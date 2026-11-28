#!/usr/bin/env python3
"""Makes the brass on Bram's card box metal and its gems glossy (28 November,
Gary's Tripo box: one painted picture for wood, brass, parchment and gems).

tools/derive_maps.py writes card_box_mr.png from the paint (green: how rough,
0.75 to 1 times the material's 0.78); this adds what it can't know:
  blue  metal where the paint is brass (gold-yellow, saturated, not the pale
        cream of the lining or the parchment), feathered at its edges;
  green smoother there (0.62 times), and much smoother on the gems (the
        turquoise teardrops, the row of coloured stones: 0.4 times).
LevelKit.dress_models puts it on (card_box is in MAPPED, and in IRON so its
blue is read as metal).

    python3 tools/card_box_maps.py [assets/models/ashford/card_box]
"""
import sys
import numpy as np
from PIL import Image, ImageFilter
import matplotlib.colors as mc

stem = sys.argv[1] if len(sys.argv) > 1 else "assets/models/ashford/card_box"
mr = np.asarray(Image.open(stem + "_mr.png").convert("RGB")).astype(np.float64)
size = mr.shape[0]
paint = np.asarray(Image.open(stem + "_atlas.png").convert("RGB").resize((size, size), Image.LANCZOS)).astype(np.float64) / 255
hsv = mc.rgb_to_hsv(paint)
h, s, v = hsv[..., 0] * 360, hsv[..., 1], hsv[..., 2]
brass = ((h > 30) & (h < 56) & (s > 0.45) & (v > 0.38) & (v < 0.95)).astype(np.float64)
gem = ((s > 0.45) & (v > 0.35) & (((h > 150) & (h < 300)) | (h < 10) | (h > 335))).astype(np.float64)
soft = lambda m: np.asarray(Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2))).astype(np.float64) / 255
brass, gem = soft(brass), soft(gem)
g = mr[..., 1] * (1 - brass * 0.38) * (1 - gem * 0.6)
out = np.stack([mr[..., 0], g, brass * 255], -1)
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(stem + "_mr.png")
print("%s_mr.png: brass %.1f%% of the picture (metal), gems %.1f%% (glossy)" % (stem, brass.mean() * 100, gem.mean() * 100))

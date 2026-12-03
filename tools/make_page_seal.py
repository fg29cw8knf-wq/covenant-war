#!/usr/bin/env python3
# Run from the repo: python3 tools/make_page_seal.py
"""Orlanthe's seal (3 December, the critic's 7): a ring written in runes,
like the ring on the stone in Gary's Summon film, not a clock face of tick
marks. Drawn here, white on clear, and tinted in the game."""
import math, random
from PIL import Image, ImageDraw, ImageFilter
S = 2048          # drawn at twice the size, then taken down (smooth edges)
OUT = 1024
img = Image.new("L", (S, S), 0)
d = ImageDraw.Draw(img)
c = S / 2
def ring(r, w):
    d.ellipse([c - r, c - r, c + r, c + r], outline=255, width=w)
def rune(cx, cy, ang, h, rng, w):
    # a stave along the radius, with branches: an older alphabet's letters
    # (Elder Futhark's way of cutting: straight strokes, no curves)
    ux, uy = math.cos(ang), math.sin(ang)        # out along the radius
    vx, vy = -uy, ux                              # along the ring
    def P(a, b):  # a: along the stave (-0.5..0.5 of h), b: across (of h)
        return (cx + ux * a * h + vx * b * h, cy + uy * a * h + vy * b * h)
    kind = rng.randrange(9)
    d.line([P(-0.5, 0), P(0.5, 0)], fill=255, width=w)
    if kind == 0:   # one branch up
        d.line([P(0.5, 0), P(0.15, 0.32)], fill=255, width=w)
    elif kind == 1: # two branches, ᚠ
        d.line([P(0.45, 0), P(0.2, 0.32)], fill=255, width=w)
        d.line([P(0.15, 0), P(-0.1, 0.32)], fill=255, width=w)
    elif kind == 2: # an arrow, ᛏ
        d.line([P(0.5, 0), P(0.2, 0.3)], fill=255, width=w)
        d.line([P(0.5, 0), P(0.2, -0.3)], fill=255, width=w)
    elif kind == 3: # a crossing, ᚾ
        d.line([P(0.15, -0.28), P(-0.15, 0.28)], fill=255, width=w)
    elif kind == 4: # a bow, ᚦ
        d.line([P(0.25, 0), P(0.0, 0.3)], fill=255, width=w)
        d.line([P(0.0, 0.3), P(-0.25, 0)], fill=255, width=w)
    elif kind == 5: # two staves joined, ᛗ
        d.line([P(-0.5, 0.42), P(0.5, 0.42)], fill=255, width=w)
        d.line([P(0.5, 0), P(0.1, 0.42)], fill=255, width=w)
        d.line([P(0.5, 0.42), P(0.1, 0)], fill=255, width=w)
    elif kind == 6: # a diamond on the stave, ᛜ-ish
        d.line([P(0.25, 0), P(0.0, 0.22), P(-0.25, 0), P(0.0, -0.22), P(0.25, 0)], fill=255, width=w)
    elif kind == 7: # a fork, ᛉ
        d.line([P(0.05, 0), P(0.4, 0.28)], fill=255, width=w)
        d.line([P(0.05, 0), P(0.4, -0.28)], fill=255, width=w)
    else:           # ᚱ
        d.line([P(0.5, 0), P(0.28, 0.28)], fill=255, width=w)
        d.line([P(0.28, 0.28), P(0.05, 0)], fill=255, width=w)
        d.line([P(0.05, 0), P(-0.5, 0.3)], fill=255, width=w)
rng = random.Random(1203)
# the outer rings
ring(1000, 6); ring(978, 14)
# the great band of runes
n = 44
for i in range(n):
    a = i / n * math.tau
    r = 895
    rune(c + math.cos(a) * r, c + math.sin(a) * r, a, 120, rng, 10)
ring(808, 12); ring(790, 4)
# a band of small runes, read the other way
m = 34
for i in range(m):
    a = (i + 0.5) / m * math.tau
    r = 712
    rune(c + math.cos(a) * r, c + math.sin(a) * r, a + math.pi, 84, rng, 8)
ring(632, 8)
# the page's own mark at the heart: seven points, one line, unbroken
pts = []
for k in range(7):
    a = -math.pi / 2 + k * 3 * math.tau / 7
    pts.append((c + math.cos(a) * 560, c + math.sin(a) * 560))
pts.append(pts[0])
d.line(pts, fill=255, width=6)
ring(200, 6); ring(120, 3)
alpha = img.resize((OUT, OUT), Image.LANCZOS)
glow = alpha.filter(ImageFilter.GaussianBlur(6)).point(lambda v: int(v * 0.55))
both = Image.eval(Image.merge("L", [alpha]), lambda v: v)
from PIL import ImageChops
a = ImageChops.lighter(alpha, glow)
out = Image.new("RGBA", (OUT, OUT), (255, 255, 255, 0))
out.putalpha(a)
out.save("assets/art/fx/page_seal.png")
bg = Image.new("RGBA", (OUT, OUT), (20, 20, 40, 255)); bg.alpha_composite(out); pass
print("ok")

"""The parts of an arena piece that shine (1 January 2027): <piece>_glow.png,
made from its own colour picture, for DuelField3D._piece_mat. Coals, lava and
runes by their colour; a lantern's glass by its colour and where it is on the
model (a stone in the sun is as yellow). In the piece's own colours, so the
light is the paint's.

  python3 tools/arena_glow.py            (all of them, assets/models/arenas/)
"""
import json, os, struct, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

D = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets/models/arenas/")
S = 2048
ramp = lambda x, lo, hi: np.clip((x - lo) / (hi - lo), 0, 1)


def mesh(n):
    b = open(D + n + ".glb", "rb").read()
    l = struct.unpack("<I", b[12:16])[0]
    j = json.loads(b[20:20 + l]); base = 28 + l
    def acc(i, t, k):
        a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]
        return np.frombuffer(b, t, a["count"] * k, base + v["byteOffset"]).reshape(-1, k)
    p = j["meshes"][0]["primitives"][0]
    return acc(p["attributes"]["POSITION"], "<f4", 3), acc(p["attributes"]["TEXCOORD_0"], "<f4", 2), acc(p["indices"], "<u4", 1).reshape(-1, 3)


def where(n, lo, hi):
    """The picture's part worn by the faces inside a box on the model."""
    P, UV, F = mesh(n)
    c = P[F].mean(1); pick = ((c > lo) & (c < hi)).all(1)
    m = Image.new("L", (S, S)); dr = ImageDraw.Draw(m)
    for t in UV[F[pick]]:
        dr.polygon([(float(u) * S, float(v) * S) for u, v in t], fill=255)
    return np.asarray(m.filter(ImageFilter.MaxFilter(3))) / 255.0


def hsv(a):
    h = np.asarray(Image.fromarray((a * 255).astype("u1")).convert("HSV")).astype(np.float32) / 255
    return h[..., 0] * 360, h[..., 1], h[..., 2]


# piece: how its shining parts are told from the rest
WHAT = {
    "emberforge_rune_monolith": ("fire", 0.45, 0.7), "emberforge_brazier": ("fire", 0.42, 0.75),
    "emberforge_rock_spire": ("fire", 0.28, 0.5), "ironstone_fire_bowl": ("fire", 0.42, 0.75),
    "veilwild_glowing_mushrooms": ("violet", 0.72, 0.98), "veilwild_broken_pillar": ("lantern", 0.55, 0.8),
}
for n, (kind, lo, hi) in WHAT.items():
    im = Image.open(D + n + "_atlas.png").convert("RGB").resize((S, S), Image.LANCZOS)
    a = np.asarray(im).astype(np.float32) / 255; h, s, v = hsv(a)
    if kind == "fire":
        k = ramp(v, lo, hi) * ramp(s, 0.55, 0.75) * ((h < 56) | (h > 350)) * ramp(a[..., 0] - a[..., 2], 0.2, 0.4)
    elif kind == "violet":
        k = ramp(v, lo, hi) * ((h > 225) & (h < 320))
    else:
        k = ramp(v, lo, hi) * ((h > 18) & (h < 62)) * where(n, np.array([0.1, 0.5, -0.2]), np.array([0.3, 0.78, 0.2]))
    k = np.asarray(Image.fromarray((k * 255).astype("u1")).filter(ImageFilter.GaussianBlur(1.0))).astype(np.float32) / 255
    Image.fromarray((a * k[..., None] * 255).astype("u1")).resize((1024, 1024), Image.LANCZOS).save(D + n + "_glow.png", optimize=True)
    print(n, "%.1f%% of its picture shines" % (100 * float((k > 0.3).mean())))
# every picture packed as the creatures' are: the file at Tripo's full size, 2048 in the game (a piece at the
# Circle's edge is a few hundred pixels high), 12 MB of the phone's memory for a whole piece
P = open(D + "../creatures/blazehound_atlas.png.import").read(); P = P[P.index("[params]"):]
for f in sorted(os.listdir(D)):
    if f.endswith(".png"):
        t = P
        if f.endswith("_normal.png"): t = t.replace("compress/normal_map=0", "compress/normal_map=1")
        if f.endswith(("_mr.png", "_glow.png")): t = t.replace("process/size_limit=2048", "process/size_limit=1024")
        g = D + f + ".import"; uid = ""
        if os.path.exists(g):
            uid = next((l + "\n" for l in open(g).read().split("\n") if l.startswith("uid=")), "")
        open(g, "w").write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n%s\n[deps]\n\nsource_file="res://assets/models/arenas/%s"\n\n%s' % (uid, f, t))

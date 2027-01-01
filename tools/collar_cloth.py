#!/usr/bin/env python3
"""The hero's collar done up, made to look like his own shirt done up.

Gary, 1 January 2027: "When he does up the collar it doesn't look right looks
like the shift is magically appearing", "half his neck is a different colour",
"Player looks really weird with the shift inside and it doesn't match his
picture". He was right on all three, and they were one fault. The cloth
tools/make_collar.py cuts was drawn in one flat colour read off a shadowed
edge (greyer and darker than his shirt, with none of its creases), and it was
laid INSIDE his open shirt: his collar's wings still lay flat on his
shoulders and the shirt's two front edges still stood open either side of it.
So it read as a second, grey shirt under the first.

This makes the other two things the cloth needs, into
scripts/world/collar_cloth_data.gd (CollarUp reads it):

1. **The open shirt goes as the closed one comes** (`flap`). His collar's
   wings and the shirt's front edges are found on his model: every
   shirt-coloured triangle round his neck and chest that has something under
   it within 5 cm (a flap lying on him), its underside, and the walls between.
   Each is painted into a picture laid out as his atlas is (FLAP_SIZE square),
   with WHEN it goes (collar_up.gdshader's own when_at, so the open edge is
   taken up exactly as the closing cloth reaches it): character_nm.gdshader
   stops drawing a texel of his skin whose time has come (`flap_when`). With
   them gone his waistcoat's own neckline is what the closed shirt sits in.
   Nothing of his model or its picture is changed, so nothing else that's
   measured off them (his face, his hands, his wet hair) moves.

2. **The cloth is his shirt's** (`swatch`). Two clean pieces of his own
   sleeve in his atlas, the biggest upright rectangles that fit inside one
   island each, and how big each is on him in metres: the cloth's shader
   lays them over it at their true size, turned over at each edge so they
   join, his colours, his creases (the normal map) and his shine with them.
   Two, of different shapes, so the turning over of one never lines up with
   the other's.

    python3 tools/collar_cloth.py [player_a] [--look <dir>]

Run it after tools/make_collar.py, whenever his model or its atlas is remade.
"""
import base64
import math
import os
import sys
import zlib
from collections import defaultdict

import numpy as np
from PIL import Image, ImageDraw

Image.MAX_IMAGE_PIXELS = None
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import make_collar as mc  # noqa: E402

CHARS = os.path.join(ROOT, "assets", "models", "characters")
OUT = os.path.join(ROOT, "scripts", "world", "collar_cloth_data.gd")

FLAP_SIZE_OUT = 2048
SWATCH_IN = 3             # texels kept clear of an island's edge
SWATCHES = 2


def colours(atlas, uv):
    h, w = atlas.shape[:2]
    x = np.clip((uv[:, 0] % 1.0) * w, 0, w - 1).astype(int)
    y = np.clip((uv[:, 1] % 1.0) * h, 0, h - 1).astype(int)
    return atlas[y, x]


def largest_rect(mask):
    """The biggest upright rectangle of True in `mask`: (area, x, y, w, h)."""
    h, w = mask.shape
    best = (0, 0, 0, 0, 0)
    hist = np.zeros(w, int)
    for y in range(h):
        hist = np.where(mask[y], hist + 1, 0)
        st = []
        for x in range(w + 1):
            cur = hist[x] if x < w else 0
            start = x
            while st and st[-1][1] >= cur:
                sx, sh = st.pop()
                a = sh * (x - sx)
                if a > best[0]:
                    best = (a, sx, y - sh + 1, x - sx, sh)
                start = sx
            st.append((start, cur))
    return best


def build(name, look=None):
    import collar_flaps
    fl = collar_flaps.find(name)
    g, tune, atlas, atlas_im = fl["g"], fl["tune"], fl["atlas"], fl["atlas_im"]
    P, T, UV = g["pos"], g["idx"], g["uv"]
    AW, AH = atlas_im.size
    axis, cen, n, area, tc, reg, shirt = fl["axis"], fl["cen"], fl["n"], fl["area"], fl["tc"], fl["reg"], fl["shirt"]
    flap, top, under = fl["flap"], fl["top"], fl["under"]
    # ---- when each goes: the cloth's own time at that height and angle (collar_up.gdshader)
    wipe = (mc.WIPE_Y0, mc.WIPE_Y1, 0.066)
    try:
        import re
        txt = open(os.path.join(ROOT, "scripts", "world", "collar_data.gd")).read()
        m = re.search(r'"wipe":\s*\[([^\]]+)\]', txt)
        if m:
            wipe = tuple(float(x) for x in m.group(1).split(","))
        fm = re.search(r'"front":\s*\[([^\]]+)\]', txt)
        front = tuple(float(x) for x in fm.group(1).split(",")) if fm else (0.0, axis[0])
    except OSError:
        front = (0.0, axis[0])

    def when(p):
        y = p[1]
        ang = math.atan2(p[0] - axis[0], p[2] - axis[2])
        along = p[0] - (front[0] * y + front[1])
        s = min(max((y - wipe[0]) / (wipe[1] - wipe[0]), 0.0), 1.0)
        hw = max(0.004, wipe[2] * s)
        e = min(max(1.0 - abs(along) / hw, 0.0), 1.0)
        bib = 0.5 * s + 0.12 * e
        c = min(max(abs(ang) / 1.2, 0.0), 1.0)
        up = min(max((y - wipe[1]) / 0.105, 0.0), 1.0)
        col = 0.62 + 0.26 * (1.0 - c) + 0.12 * up
        k = min(max((y - (wipe[1] - 0.006)) / 0.012, 0.0), 1.0)
        k = k * k * (3.0 - 2.0 * k)
        return bib + (col - bib) * k

    # each texel that goes, with when: the time of the triangle it's of
    size = fl["size"]
    gone, tri_of = fl["gone"], fl["tri_of"]
    raw_img = np.zeros((size, size), np.uint8)
    wtri = {}
    ys, xs = np.nonzero(gone)
    for y, x in zip(ys, xs):
        ti = int(tri_of[y, x])
        if ti not in wtri:
            wtri[ti] = int(round(min(max(when(cen[ti]) * 0.82, 0.0), 1.0) * 126))   # (a little ahead of the cloth: gone before its edge, never after)
        raw_img[y, x] = 1 + wtri[ti]
    # ... and each that turns to his waistcoat's cloth, 128 on: by where the texel
    # itself is on him, not its triangle's middle, so the line the turning follows
    # up him is as smooth as the cloth's own edge (by the triangle it went in steps)
    turn = fl["turn"]
    for x, y, p3 in zip(fl["tex_px"], fl["tex_py"], fl["tex_pos"]):
        if turn[y, x]:
            raw_img[y, x] = 128 + int(round(min(max(when(p3) * 0.82, 0.0), 1.0) * 126))
    mask = Image.fromarray(raw_img, "L")
    d = ImageDraw.Draw(mask)
    # (and the undersides and walls that go with them, whole; a texel's worth wider, so no rim's left)
    for which, base in ((fl["rest_gone"], 1), (fl["rest_turn"], 128)):
        for ti in np.nonzero(which)[0]:
            val = base + int(round(min(max(when(cen[ti]) * 0.82, 0.0), 1.0) * 126))
            pts = [((uv[0] % 1.0) * size, (uv[1] % 1.0) * size) for uv in UV[T[ti]]]
            d.polygon(pts, fill=val, outline=val)
    # ... and the skin of his chest in the shirt's opening, under where the cloth
    # closes: it turns as well, a little after the cloth has gone over it. (1 January:
    # done up, slivers of pink showed in the gaps between the cloth's edge and his
    # lapels, three or four of them close up. Whatever shows there now is his
    # waistcoat's.) Below the hollow of his throat only: his neck is his neck.
    r_, g_, b_ = tc[:, 0], tc[:, 1], tc[:, 2]
    skinny = (r_ > g_ * 1.1) & (r_ > b_ * 1.22) & (r_ > 0.35) & ~shirt
    chest = skinny & ~flap & (cen[:, 1] > mc.WIPE_Y0 - 0.035) & (cen[:, 1] < mc.WIPE_Y1 - 0.004) & (np.abs(cen[:, 0] - axis[0]) < 0.13) & (n[:, 2] > 0.1) & (cen[:, 2] > axis[2])
    raw_now = np.asarray(mask)
    for ti in np.nonzero(chest)[0]:
        pts = [((uv[0] % 1.0) * size, (uv[1] % 1.0) * size) for uv in UV[T[ti]]]
        cx, cy = int(sum(p[0] for p in pts) / 3.0) % size, int(sum(p[1] for p in pts) / 3.0) % size
        if raw_now[cy, cx] != 0:
            continue
        val = 128 + int(round(min(max(when(cen[ti]) + 0.08, 0.0), 1.0) * 126))
        d.polygon(pts, fill=val, outline=val)
    print("collar_cloth: his chest's skin under the cloth, turned with it: %d triangles, %.0f cm2" % (int(chest.sum()), float(area[chest].sum()) * 1e4))
    # a texel's rim round each top's own texels too: a triangle's edge crosses texels whose middles are outside it
    raw_img = np.asarray(mask).copy()
    grown = raw_img.copy()
    for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
        sh = np.roll(np.roll(raw_img, dy, 0), dx, 1)
        grown = np.where((grown == 0) & (sh > 0), sh, grown)
    mask = Image.fromarray(grown, "L")
    raw = np.asarray(mask)
    packed = base64.b64encode(zlib.compress(raw.tobytes(), 9)).decode()
    print("collar_cloth: flap picture %d texels of %d^2, %d characters" % (int((raw > 0).sum()), size, len(packed)))

    # ---- the swatches: the biggest upright rectangles of plain shirt, one to an island
    parent = np.arange(len(P))

    def pf(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    for a, b, c in T:
        ra, rb, rc = pf(a), pf(b), pf(c)
        parent[rb] = ra
        parent[rc] = ra
    root = np.array([pf(a) for a in T[:, 0]])
    ids, isl = np.unique(root, return_inverse=True)
    uva = 0.5 * np.abs((UV[T][:, 1, 0] - UV[T][:, 0, 0]) * (UV[T][:, 2, 1] - UV[T][:, 0, 1]) - (UV[T][:, 2, 0] - UV[T][:, 0, 0]) * (UV[T][:, 1, 1] - UV[T][:, 0, 1])) * AW * AH
    cand = []
    for i in range(len(ids)):
        m = isl == i
        # (a sleeve, say: all shirt, none of it a flap, and big)
        if area[m].sum() < 0.004 or not shirt[m].all() or flap[m].any():
            continue
        uv = UV[T[m]]
        x0 = int(np.floor(uv[..., 0].min() * AW)) - 2
        y0 = int(np.floor(uv[..., 1].min() * AH)) - 2
        x1 = int(np.ceil(uv[..., 0].max() * AW)) + 2
        y1 = int(np.ceil(uv[..., 1].max() * AH)) + 2
        im = Image.new("L", (x1 - x0, y1 - y0), 0)
        dd = ImageDraw.Draw(im)
        for tri in uv:
            dd.polygon([(p[0] * AW - x0, p[1] * AH - y0) for p in tri], fill=255)
        ok = np.asarray(im) > 0
        for _ in range(SWATCH_IN):
            e = ok.copy()
            e[1:-1, 1:-1] = ok[1:-1, 1:-1] & ok[:-2, 1:-1] & ok[2:, 1:-1] & ok[1:-1, :-2] & ok[1:-1, 2:]
            e[0, :] = e[-1, :] = False
            e[:, 0] = e[:, -1] = False
            ok = e
        a, rx, ry, rw, rh = largest_rect(ok)
        if a <= 0:
            continue
        texel = math.sqrt(area[m].sum() / uva[m].sum())
        sub = np.asarray(atlas_im.crop((x0 + rx, y0 + ry, x0 + rx + rw, y0 + ry + rh))).astype(np.float64) / 255.0
        # (linear light, as the shader has it, for the mean it's evened to)
        lin = np.where(sub <= 0.04045, sub / 12.92, ((sub + 0.055) / 1.055) ** 2.4).mean((0, 1))
        cand.append({"area": a * texel * texel, "rect": (x0 + rx, y0 + ry, rw, rh), "m": (rw * texel, rh * texel), "mean": lin, "wide": rw >= rh})
    cand.sort(key=lambda c: -c["area"])
    picks = []
    if cand:
        picks.append(cand[0])
        # (the second the other way up, if there is one: their joins never line up)
        other = [c for c in cand[1:] if c["wide"] != cand[0]["wide"]]
        picks.append(other[0] if other else (cand[1] if len(cand) > 1 else cand[0]))
    # ... and one of his waistcoat, the same way, for the wings that turn to it
    dark = (tc @ np.array([0.3, 0.59, 0.11])) < 0.33
    wc = []
    for i in range(len(ids)):
        m = isl == i
        if area[m].sum() < 0.01 or not dark[m].all() or fl["all"][m].any() or cen[m][:, 1].min() < 1.0:
            continue
        uv = UV[T[m]]
        x0 = int(np.floor(uv[..., 0].min() * AW)) - 2
        y0 = int(np.floor(uv[..., 1].min() * AH)) - 2
        x1 = int(np.ceil(uv[..., 0].max() * AW)) + 2
        y1 = int(np.ceil(uv[..., 1].max() * AH)) + 2
        im = Image.new("L", (x1 - x0, y1 - y0), 0)
        dd = ImageDraw.Draw(im)
        for tri in uv:
            dd.polygon([(p[0] * AW - x0, p[1] * AH - y0) for p in tri], fill=255)
        ok = np.asarray(im) > 0
        for _ in range(SWATCH_IN):
            e = ok.copy()
            e[1:-1, 1:-1] = ok[1:-1, 1:-1] & ok[:-2, 1:-1] & ok[2:, 1:-1] & ok[1:-1, :-2] & ok[1:-1, 2:]
            e[0, :] = e[-1, :] = False
            e[:, 0] = e[:, -1] = False
            ok = e
        a, rx, ry, rw, rh = largest_rect(ok)
        if a > 0:
            texel = math.sqrt(area[m].sum() / uva[m].sum())
            wc.append({"area": a * texel * texel, "rect": (x0 + rx, y0 + ry, rw, rh), "m": (rw * texel, rh * texel), "texel": texel})
    wc.sort(key=lambda c: -c["area"])
    waist = wc[0] if wc else None
    if waist:
        print("collar_cloth: waistcoat swatch %d x %d texels at (%d, %d): %.1f x %.1f cm" % (
            waist["rect"][2], waist["rect"][3], waist["rect"][0], waist["rect"][1], waist["m"][0] * 100, waist["m"][1] * 100))
    for c in picks:
        print("collar_cloth: swatch %d x %d texels at (%d, %d): %.1f x %.1f cm, mean %s" % (
            c["rect"][2], c["rect"][3], c["rect"][0], c["rect"][1], c["m"][0] * 100, c["m"][1] * 100, np.round(c["mean"], 3)))
    shirt_lin = np.mean([c["mean"] for c in picks], axis=0) if picks else np.array([0.72, 0.49, 0.34])

    if look:
        os.makedirs(look, exist_ok=True)
        for yaw, nm in ((0.0, "front"), (0.9, "right"), (-0.9, "left")):
            cy, sy = math.cos(yaw), math.sin(yaw)
            Rm = np.array([[cy, 0, -sy], [0, 1, 0], [sy, 0, cy]])
            Q = (P - axis) @ Rm.T
            S = 3000
            im = Image.new("RGB", (int(0.5 * S), int(0.36 * S)), (30, 30, 36))
            dd = ImageDraw.Draw(im)
            idx = np.nonzero(reg)[0]
            nz = (n[idx] @ Rm.T)[:, 2]
            for k in np.argsort(Q[T[idx]].mean(1)[:, 2]):
                if nz[k] <= 0:
                    continue
                ti = idx[k]
                if flap[ti] and "gone" in nm + "gone":
                    pass
                pts = [((q[0] + 0.25) * S, (1.62 - q[1]) * S) for q in Q[T[ti]]]
                base = tuple(int(255 * x * (0.55 + 0.45 * nz[k])) for x in tc[ti])
                if fl["all"][ti]:
                    base = (230, 70, 60) if flap[ti] else (240, 200, 60)
                dd.polygon(pts, fill=base)
            im.save(os.path.join(look, "flap_%s.png" % nm))
            # ... and him with the flaps gone: what the closed shirt sits in
            im = Image.new("RGB", (int(0.5 * S), int(0.36 * S)), (30, 30, 36))
            dd = ImageDraw.Draw(im)
            for k in np.argsort(Q[T[idx]].mean(1)[:, 2]):
                ti = idx[k]
                if nz[k] <= 0 or flap[ti]:
                    continue
                pts = [((q[0] + 0.25) * S, (1.62 - q[1]) * S) for q in Q[T[ti]]]
                dd.polygon(pts, fill=tuple(int(255 * x * (0.55 + 0.45 * nz[k])) for x in tc[ti]))
            im.save(os.path.join(look, "gone_%s.png" % nm))
        mask.save(os.path.join(look, "flap_picture.png"))
    global FLAP_SIZE_OUT
    FLAP_SIZE_OUT = size
    return {"flap": packed, "picks": picks, "shirt": shirt_lin, "atlas": (AW, AH), "waist": waist}


def write(models):
    out = ["extends RefCounted",
           "## What the hero's done-up collar needs besides its cloth (CollarData), made by",
           "## tools/collar_cloth.py: don't change it by hand; run the tool again when his model",
           "## or its atlas is remade. For each model:",
           "##   flap       his open collar's wings and his shirt's front edges, as a picture laid",
           "##              out as his atlas is (FLAP_SIZE square, one byte a texel, deflated,",
           "##              base64): 0 not a flap; 1 to 127 it goes, at (value - 1) / 126 of the",
           "##              cloth's closing; 128 to 254 it turns to his waistcoat's cloth, at",
           "##              (value - 128) / 126",
           "##   waist      a clean piece of his waistcoat in his atlas, and how many times the",
           "##              atlas goes across it: what his collar's wings are drawn as, done up",
           "##   swatch     two clean pieces of his own shirt in his atlas [u, v, wide, high] (of",
           "##              the atlas, 0..1) and how big each is on him [m, m]",
           "##   shirt      his shirt's own colour (linear light), the mean of the swatches",
           "",
           "const FLAP_SIZE := %d" % FLAP_SIZE_OUT,
           "",
           "const MODELS := {"]
    for name, m in models.items():
        aw, ah = m["atlas"]
        out.append('\t"%s": {' % name)
        out.append('\t\t"shirt": [%.4f, %.4f, %.4f],' % tuple(m["shirt"]))
        out.append('\t\t"swatch": [%s],' % ", ".join(
            "[%.6f, %.6f, %.6f, %.6f]" % (c["rect"][0] / aw, c["rect"][1] / ah, c["rect"][2] / aw, c["rect"][3] / ah) for c in m["picks"]))
        out.append('\t\t"swatch_m": [%s],' % ", ".join("[%.4f, %.4f]" % c["m"] for c in m["picks"]))
        out.append('\t\t"swatch_mean": [%s],' % ", ".join("[%.4f, %.4f, %.4f]" % tuple(c["mean"]) for c in m["picks"]))
        if m.get("waist"):
            w = m["waist"]
            out.append('\t\t"waist": [%.6f, %.6f, %.6f, %.6f],' % (w["rect"][0] / aw, w["rect"][1] / ah, w["rect"][2] / aw, w["rect"][3] / ah))
            # (how many times his atlas goes across the swatch: a texel of his is the same size everywhere on him)
            out.append('\t\t"waist_scale": [%.4f, %.4f],' % (aw / w["rect"][2], ah / w["rect"][3]))
        out.append('\t\t"flap": "%s",' % m["flap"])
        out.append("\t},")
    out.append("}")
    open(OUT, "w").write("\n".join(out) + "\n")
    print("collar_cloth: wrote", os.path.relpath(OUT, ROOT))


def main():
    args = sys.argv[1:]
    look = None
    if "--look" in args:
        look = args[args.index("--look") + 1]
        del args[args.index("--look"):args.index("--look") + 2]
    names = args or ["player_a"]
    write({nm: build(nm, look) for nm in names})


if __name__ == "__main__":
    main()

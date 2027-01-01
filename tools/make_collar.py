#!/usr/bin/env python3
"""The hero's collar done up: the cloth for it, cut from his own model.

Gary, 26 December: "When player is looking in mirror and talking about collar
he should actually do up his collar". Player A's shirt is modelled open, its
collar lying flat and the neck bare to the chest; the mark is on the right
side of that neck, a finger under the jaw. Done up, the shirt is closed from
the chest to the throat and the collar stands round his neck to the jaw, with
a notch under the chin where it buttons: the mark is under it.

The collar itself is a strip made here (the standing band: a clean ring of
corners every BAND_STEP degrees, measured off his neck), as the model's own
triangles are too uneven to cut a clean edge from. The shirt's front under it
is made from the model itself, so it fits him and moves with him: the bare skin of his neck and chest (told from the shirt by its colour in
the model's picture, and joined to the hollow of his throat), up to a line
that runs under his jaw and dips to the button at the front (TOP), is copied
with the bones that move it, stood OFF off the skin, drawn smooth as cloth is
over the hollows of a neck, and let into the shirt round its edge so no edge
of it shows there. The band's top edge is turned in to the skin (a collar has
a thickness). Three buttons down the front.

    python3 tools/make_collar.py [player_a] [--look <dir>]

Reads assets/models/characters/<model>.glb and <model>_atlas.png and writes
scripts/world/collar_data.gd (CollarData.MODELS[<model>]): the cloth as plain
lists, which CollarUp makes a mesh of on his skeleton. `--look <dir>`:
pictures of it on him from all round, for looking at before the game draws
it. Run it again whenever his model is remade.

Each corner carries, besides its place, its facing and its bones:
  uv      where it is on the weave (m round him, m up him)
  shade   how dark it is drawn (the shadow where it goes under the shirt)
  when    0 to 1: when it's drawn across as he does it up (when_at: the
          shirt's front from the bottom up, then the collar round to his
          throat); the shader works it out again for every pixel
  along   m from the line down his front (the placket's stitching, the
          buttons), and m under the top edge (the hem's)
  kind    0 cloth, 1 the turned-in top edge, 2 a button
"""
import json
import struct
import sys
import os

import numpy as np
from PIL import Image

Image.MAX_IMAGE_PIXELS = None
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
CHARS = os.path.join(ROOT, "assets", "models", "characters")
OUT = os.path.join(ROOT, "scripts", "world", "collar_data.gd")

# ---- how it's cut (m; the model's own space: his left +x, up +y, his front +z)
# The neck's upright axis (x, z) and the line under his jaw the cloth comes up
# to, by how far round from his front (degrees): low at the button, up either
# side of the chin, along under the jaw, level round the back.
TUNE = {
    "player_a": {
        "axis": (0.0034, -0.012),
        # (round the back his own collar stands to his hair, and the skin over
        # it is in tufts between the locks: the line drops under that collar
        # behind his ears, so there's none of this cloth there)
        # (on his right the mark's drawing reaches to 1.535: the line is over
        # it there, as near under the jaw as cloth goes, and the same on his left)
        "top": [(0, 1.4655), (5, 1.4655), (14, 1.474), (30, 1.4985), (45, 1.518), (57, 1.537), (75, 1.549), (95, 1.551), (110, 1.545), (124, 1.50), (180, 1.50)],
        "floor": 1.29,         # nothing below this is looked at
        "seed": (0.0034, 1.455, 0.06),   # the hollow of his throat, near enough
        "buttons": [1.4525, 1.416, 1.378],   # heights of the three, the collar's first
        # the mark's middle (SealMark.AT, from the Neck bone as the model is
        # bound) and how far its drawing reaches from it
        "mark": (-0.0606, 1.5187, 0.0319), "mark_r": 0.018,
    },
}
OFF = 0.0042          # the cloth off the skin
OFF_TOP = 0.0058      # ... at its top edge, standing a little off the neck
OFF_MIN = 0.0026      # nowhere nearer the skin than this, after smoothing
SKIRT = 0.012         # past its border the cloth goes on this far, under the shirt
SKIRT_IN = 0.006      # ... and in towards him by this, out of sight
SKIRT_ROOM = 0.012    # ... where the shirt stands this far off the skin, or more
JAW_DOWN = 0.66       # skin facing further down than this is his jaw's underside
SINK = 0.0028         # the cloth's edge let into the shirt by this
UNDER_SHIRT = 0.0014  # where the shirt lies over it, this far under the shirt
SMOOTH = 7            # passes
PATCH_OFF = 0.0007    # a patch over a skin-coloured triangle of the shirt, off it
RIM_IN = 0.0034       # the top edge turned in by this, and down by RIM_DOWN
RIM_DOWN = 0.0012
EDGE_EVEN = 8         # passes of evening the top edge
# the standing band: a strip of its own round his neck, every STEP degrees to
# ROUND either side of his front, its top on the tune's line and its foot over
# the cloth's cut edge (which wavers, cut from triangles of all sizes)
BAND_OVER = 0.013     # how far the cloth under it goes up behind it, short of the top
BAND_STEP = 3.0
BAND_ROUND = 117.0
BAND_ROWS = (0.0, 0.12, 0.3, 0.5, 0.7, 0.9, 1.0)
# (1 January 2027) a yoke: under its foot, from YOKE_FROM degrees round his front
# (all of it by YOKE_FULL), the band can go on down and out over his shoulders, each
# row [down, out] (m) from the foot, and the last turned in under.
# (made, looked at and not kept: with his wings turned to his waistcoat's lapels
# there's nothing under the foot to cover, and a flared yoke looked like a ruff)
YOKE = ()
PATCHES_OFF = True
YOKE_FROM = 28.0
YOKE_FULL = 46.0
BAND_HIGH = (0.024, 0.040)   # at his front, and from 60 degrees round
BAND_OFF = 0.0050     # off the skin
BAND_MIN = 0.0032
BUTTON_R = 0.0046
BUTTON_T = 0.0016
WEAVE = 1.0           # uv: metres
WIPE_Y0 = 1.335       # the bottom of the shirt's opening
WIPE_Y1 = 1.445       # the hollow of his throat: the shirt's front under it, the collar over


def read_glb(path):
    d = open(path, "rb").read()
    assert d[:4] == b"glTF"
    o = 12
    j = None
    blob = None
    while o < len(d):
        ln, typ = struct.unpack("<II", d[o:o + 8])
        o += 8
        if typ == 0x4E4F534A:
            j = json.loads(d[o:o + ln])
        elif typ == 0x004E4942:
            blob = d[o:o + ln]
        o += ln
    ct = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
    nc = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}

    def acc(i):
        a = j["accessors"][i]
        bv = j["bufferViews"][a["bufferView"]]
        dt = ct[a["componentType"]]
        n = nc[a["type"]]
        off = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
        size = np.dtype(dt).itemsize * n
        stride = bv.get("byteStride", 0) or size
        if stride != size:
            arr = np.stack([np.frombuffer(blob, dt, n, off + k * stride) for k in range(a["count"])])
        else:
            arr = np.frombuffer(blob, dt, a["count"] * n, off).reshape(a["count"], n)
        if a.get("normalized"):
            arr = arr.astype(np.float32) / np.iinfo(dt).max
        return arr

    p = j["meshes"][0]["primitives"][0]
    sk = j["skins"][0]
    return {
        "pos": acc(p["attributes"]["POSITION"]).astype(np.float64),
        "nrm": acc(p["attributes"]["NORMAL"]).astype(np.float64),
        "uv": acc(p["attributes"]["TEXCOORD_0"]).astype(np.float64),
        "joints": acc(p["attributes"]["JOINTS_0"]).astype(np.int64),
        "weights": acc(p["attributes"]["WEIGHTS_0"]).astype(np.float64),
        "idx": acc(p["indices"]).reshape(-1, 3).astype(np.int64),
        "bones": [j["nodes"][n].get("name", "") for n in sk["joints"]],
    }


def top_at(tune, deg):
    """The top line's height at `deg` round from his front (either side):
    through the tune's points, its corners rounded (each degree the mean of
    the 9 degrees about it)."""
    pts = tune["top"]
    dense = np.interp(np.arange(-8, 189), [p[0] for p in pts], [p[1] for p in pts], left=pts[0][1])
    # (mirrored about his front, so the notch's floor stays level across it)
    dense[:8] = dense[9:17][::-1]
    k = np.ones(9) / 9.0
    sm = np.convolve(np.pad(dense, 4, mode="edge"), k, mode="valid")
    return np.interp(np.abs(deg), np.arange(-8, 189), sm)


def when_at(wipe, y, ang, along):
    """When a point of the cloth is drawn across as he does it up, 0 to 1
    (collar_up.gdshader has the same sum: change both). The shirt's front
    closes from the bottom of its opening up, its edges a little before its
    middle; then the collar comes round his neck from the sides to the
    button at his throat, and up to its top edge."""
    y0, y1, hw1 = wipe
    s = np.clip((y - y0) / (y1 - y0), 0.0, 1.0)
    hw = np.maximum(0.004, hw1 * s)
    e = np.clip(1.0 - np.abs(along) / hw, 0.0, 1.0)
    bib = 0.5 * s + 0.12 * e
    c = np.clip(np.abs(ang) / 1.2, 0.0, 1.0)
    up = np.clip((y - y1) / 0.105, 0.0, 1.0)
    col = 0.62 + 0.26 * (1.0 - c) + 0.12 * up
    t = np.clip((y - (y1 - 0.006)) / 0.012, 0.0, 1.0)
    t = t * t * (3.0 - 2.0 * t)
    return bib * (1.0 - t) + col * t


def build(name):
    tune = TUNE[name]
    g = read_glb(os.path.join(CHARS, name + ".glb"))
    pos, nrm, uv, idx = g["pos"], g["nrm"], g["uv"], g["idx"]
    tex = np.asarray(Image.open(os.path.join(CHARS, name + "_atlas.png")).convert("RGB")).astype(np.float32) / 255.0
    th, tw = tex.shape[:2]

    # ---- skin, shirt or neither, each triangle by its colour at its middle
    cuv = uv[idx].mean(1)
    col = tex[np.clip((cuv[:, 1] % 1) * th, 0, th - 1).astype(int), np.clip((cuv[:, 0] % 1) * tw, 0, tw - 1).astype(int)]
    mx, mn = col.max(1), col.min(1)
    sat = (mx - mn) / np.maximum(mx, 1e-6)
    dl = np.maximum(mx - mn, 1e-6)
    r, gg, b = col[:, 0], col[:, 1], col[:, 2]
    hue = np.where(mx == r, ((gg - b) / dl) % 6, np.where(mx == gg, (b - r) / dl + 2, (r - gg) / dl + 4)) * 60
    skin = (sat >= 0.36) & (hue >= 10) & (hue <= 27) & (mx > 0.5)
    shirt = (sat < 0.36) & (mx > 0.6)
    # (skin in the shirt's shadow, at its edges: darker and greyer; taken as
    # skin where it's joined to skin that's sure, below)
    nearly = (sat >= 0.27) & (hue >= 5) & (hue <= 32) & (mx > 0.3) & ~shirt

    # ---- corners at one place are one corner (the model's are split along
    # the seams of its picture)
    key = np.round(pos * 1e5).astype(np.int64)
    _, first, wid = np.unique(key, axis=0, return_index=True, return_inverse=True)
    wid = wid.ravel()
    wpos = pos[first]
    nw = len(first)
    # a welded corner's facing: the mean of its copies'
    wn = np.zeros((nw, 3))
    np.add.at(wn, wid, nrm)
    wn /= np.maximum(np.linalg.norm(wn, axis=1, keepdims=True), 1e-9)
    tri = wid[idx]                                  # triangles, welded corners
    ok = (tri[:, 0] != tri[:, 1]) & (tri[:, 1] != tri[:, 2]) & (tri[:, 0] != tri[:, 2])
    # (1 January 2027: his open collar's wings and his shirt's front edges aren't
    # drawn once this is done up, tools/collar_cloth.py. So they're no part of what
    # it's cut from or let into, and what they were lying on is: the skin under
    # the shirt's fronts, in their shadow, and the strip of shirt beside it. Not
    # his waistcoat, which the closed shirt goes in under.)
    import collar_flaps
    open_shirt = collar_flaps.find(name)
    ok &= ~open_shirt["flap"]                      # (whatever of them is taken away: none, as it's settled)
    skin |= open_shirt["beneath"] & (mx > 0.4) & ok

    ax = np.array([tune["axis"][0], 0.0, tune["axis"][1]])
    rel = wpos - ax
    deg = np.degrees(np.arctan2(rel[:, 0], rel[:, 2]))     # 0 his front, + his left
    # how far under the top line each corner is (+: under it, kept); and
    # under his jaw the line is where the skin turns to face down (the
    # underside of his jaw and chin isn't his neck), whichever comes first:
    # one line, cut clean
    # (and BAND_OVER lower than the collar's top: the standing band goes over it)
    under = np.minimum(top_at(tune, deg) - BAND_OVER - wpos[:, 1], (wn[:, 1] + JAW_DOWN) * 0.03)

    # ---- the bare skin joined to the hollow of his throat, under the line
    c = wpos[tri].mean(1)
    cand = ok & skin & (c[:, 1] > tune["floor"]) & (np.abs(c[:, 0]) < 0.14) & (under[tri].max(1) > 0.0)
    # (joined by a corner, not only by a whole edge: the model's chest is big
    # flat triangles that meet the small ones of his neck part-way along
    # their edges, and by edges alone they were left out, bare)
    by_corner = {}
    for t in np.where(cand)[0]:
        for v in tri[t]:
            by_corner.setdefault(int(v), []).append(int(t))
    seed = np.argmin(np.linalg.norm(c - np.array(tune["seed"]), axis=1) + np.where(cand, 0.0, 9.0))
    taken = {int(seed)}
    todo = [int(seed)]
    while todo:
        t = todo.pop()
        for v in tri[t]:
            for o in by_corner[int(v)]:
                if o not in taken:
                    taken.add(o)
                    todo.append(o)
    region = np.zeros(len(tri), bool)
    region[list(taken)] = True
    # and the nearly-skin joined to it, three triangles deep at most
    okn = ok & nearly & ~region & (c[:, 1] > tune["floor"]) & (np.abs(c[:, 0]) < 0.14) & (under[tri].max(1) > 0.0)
    for _ in range(3):
        have = np.zeros(nw, bool)
        have[tri[region].ravel()] = True
        grow = okn & ~region & (have[tri].sum(1) >= 2)
        if not grow.any():
            break
        region |= grow

    # ---- a ring of the shirt round it, to be let into the shirt
    in_reg = np.zeros(nw, bool)
    in_reg[tri[region].ravel()] = True
    ring = ok & shirt & ~region & in_reg[tri].any(1) & (under[tri].max(1) > 0.0)
    # the ring's own corners (the shirt's side of the join): let into the shirt
    sunk = np.zeros(nw, bool)
    sunk[tri[ring].ravel()] = True
    sunk &= ~in_reg
    both = region | ring
    used = np.unique(tri[both].ravel())
    # the cloth's border: edges with one triangle only (where the bare skin
    # stops under the shirt, or the ring's outside), but not the top line
    count = {}
    for t in np.where(both)[0]:
        a, b2, c2 = tri[t]
        for e in ((a, b2), (b2, c2), (c2, a)):
            k = (min(int(e[0]), int(e[1])), max(int(e[0]), int(e[1])))
            count[k] = count.get(k, 0) + 1
    border = np.zeros(nw, bool)
    for (a, b2), n in count.items():
        if n == 1 and (under[a] > 0.004 or under[b2] > 0.004):
            border[a] = True
            border[b2] = True
    border &= under > 0.0
    # distance over the surface from that border (Dijkstra over the edges)
    import heapq
    nb = {}
    for t in np.where(both)[0]:
        a, b2, c2 = tri[t]
        for p, q in ((a, b2), (b2, c2), (c2, a)):
            w = float(np.linalg.norm(wpos[p] - wpos[q]))
            nb.setdefault(int(p), {})[int(q)] = w
            nb.setdefault(int(q), {})[int(p)] = w
    dist = {int(v): np.inf for v in used}
    heap = []
    for v in np.where(border | sunk)[0]:
        if int(v) in dist:
            dist[int(v)] = 0.0
            heap.append((0.0, int(v)))
    heapq.heapify(heap)
    while heap:
        d0, v = heapq.heappop(heap)
        if d0 > dist[v]:
            continue
        for o, w in nb[v].items():
            if d0 + w < dist[o]:
                dist[o] = d0 + w
                heapq.heappush(heap, (d0 + w, o))
    far = np.zeros(nw)
    for v, d0 in dist.items():
        far[v] = d0 if np.isfinite(d0) else 0.0
    # how far each corner is from the shirt that's there to be seen (straight
    # through the air: to the nearest point of a shirt triangle that isn't
    # this cloth's own), and how much room there is over it under the shirt
    # (straight out from the skin to the first shirt triangle, if there is one)
    seen = ok & shirt & ~both & (c[:, 1] > tune["floor"] - 0.03) & (c[:, 1] < 1.6) & (np.abs(c[:, 0]) < 0.2)
    st = tri[seen]
    A, B, C = wpos[st[:, 0]], wpos[st[:, 1]], wpos[st[:, 2]]
    pts = np.vstack([A, B, C, (A + B + C) / 3.0, (A + B) / 2.0, (B + C) / 2.0, (C + A) / 2.0])
    shirt_d = np.zeros(nw)
    room = np.full(nw, np.inf)
    e1, e2 = B - A, C - A
    for v in used:
        o = wpos[v]
        shirt_d[v] = np.sqrt(((pts - o) ** 2).sum(1).min())
        # a ray out along the skin's facing against every shirt triangle
        dvec = wn[v]
        h = np.cross(dvec, e2)
        det = (e1 * h).sum(1)
        okd = np.abs(det) > 1e-12
        inv = np.where(okd, 1.0 / np.where(okd, det, 1.0), 0.0)
        sv = o - A
        uu = (sv * h).sum(1) * inv
        qv = np.cross(sv, e1)
        vv = (qv @ dvec) * inv
        tt = (qv * e2).sum(1) * inv
        hit = okd & (uu >= -0.02) & (vv >= -0.02) & (uu + vv <= 1.02) & (tt > 0.0002) & (tt < 0.03)
        if hit.any():
            room[v] = tt[hit].min()

    # ---- its corners: the skin's, stood off it; the ring's, let in
    off = np.where(sunk, -SINK, OFF)
    # (standing a little further off towards the top edge)
    lift_top = np.clip(1.0 - under / 0.02, 0.0, 1.0)
    off = np.where(sunk, off, off + (OFF_TOP - OFF) * lift_top)
    # (and under the shirt where the shirt lies close over it, but never so
    # near the skin that the skin shows through it as he moves)
    most = np.where(np.isfinite(room), np.maximum(room - UNDER_SHIRT, OFF_MIN), 1.0)
    off = np.where(sunk, off, np.minimum(off, most))
    p = wpos + wn * off[:, None]
    # smooth, as cloth lies: each corner towards the middle of its neighbours,
    # the let-in ring left where it is; then nowhere nearer the skin than OFF_MIN
    free = np.zeros(nw, bool)
    free[used] = True
    free &= ~sunk
    fl = np.where(free)[0]
    nbl = [np.array(list(nb[int(v)].keys())) for v in fl]
    for _ in range(SMOOTH):
        q = p.copy()
        for k, v in enumerate(fl):
            to = p[nbl[k]].mean(0)
            if border[v]:
                # (a corner on the border only in and out: drawn towards its
                # neighbours it would creep in from the edge, and the skin
                # show beside the cloth)
                q[v] = p[v] + wn[v] * np.dot(to - p[v], wn[v]) * 0.55
            else:
                q[v] = p[v] * 0.45 + to * 0.55
        p = q
        out = ((p - wpos) * wn).sum(1)
        need = np.where(free, OFF_MIN, -9.0)
        need = np.minimum(need, most)
        short = free & (out < need)
        p[short] += wn[short] * (need[short] - out[short])[:, None]
        # (smoothing mustn't lift it through the shirt over it either)
        over = free & (out > most)
        p[over] -= wn[over] * (out[over] - most[over])[:, None]

    # ---- and clear of every triangle of skin it covers: out from each
    # triangle's own face, not only along its corners' facings (a corner on
    # the border faces partly sideways, where the skin folds under the shirt,
    # and the cloth over a big flat triangle of his chest lay through it)
    rt = tri[region]
    rfn = np.cross(wpos[rt[:, 1]] - wpos[rt[:, 0]], wpos[rt[:, 2]] - wpos[rt[:, 0]])
    rfn /= np.maximum(np.linalg.norm(rfn, axis=1, keepdims=True), 1e-12)
    # (facing out, as the corners' own facings say)
    rfn *= np.sign((rfn * wn[rt].mean(1)).sum(1))[:, None]
    for _ in range(4):
        for k in range(3):
            v = rt[:, k]
            d = ((p[v] - wpos[v]) * rfn).sum(1)
            lack = np.maximum(OFF_MIN - d, 0.0)
            push = np.zeros((nw, 3))
            np.maximum.at(push, v, np.abs(rfn * lack[:, None]))
            # (the largest push asked of a corner, along that triangle's face)
            best = np.zeros(nw)
            arg = np.full(nw, -1)
            for i in np.argsort(lack):
                if lack[i] > 0:
                    best[v[i]] = lack[i]
                    arg[v[i]] = i
            has = arg >= 0
            p[has] += rfn[arg[has]] * best[has][:, None]

    # ---- bones: a welded corner has its first copy's
    wj = g["joints"][first]
    ww = g["weights"][first]

    # ---- cut along the top line: triangles across it are cut at it
    verts = {}          # welded corner -> new index
    P, N0, J, W, FAR, UNDER, KIND, SRC = [], [], [], [], [], [], [], []
    far = shirt_d      # (from here on: how far from the shirt that's seen)
    # (the room over a corner: the ring's own corners are in the shirt, none)
    room_w = np.where(sunk, 0.0, np.where(np.isfinite(room), room, 1.0))

    def add(pp, jj, wwt, fr, un, kind=0, src=-1):
        P.append(pp)
        J.append(jj)
        W.append(wwt)
        FAR.append(fr)
        UNDER.append(un)
        KIND.append(kind)
        SRC.append(src)
        return len(P) - 1

    def corner(v):
        if v not in verts:
            verts[v] = add(p[v], wj[v], ww[v], far[v], under[v], 0, v)
        return verts[v]

    cuts = {}

    def cut(a, b2):
        k = (min(a, b2), max(a, b2))
        if k not in cuts:
            ua, ub = under[k[0]], under[k[1]]
            s = ua / (ua - ub)
            pp = p[k[0]] * (1 - s) + p[k[1]] * s
            # bones: both ends', the four heaviest
            acc = {}
            for vv, f in ((k[0], 1 - s), (k[1], s)):
                for jn, wt in zip(wj[vv], ww[vv]):
                    acc[int(jn)] = acc.get(int(jn), 0.0) + float(wt) * f
            top4 = sorted(acc.items(), key=lambda e: -e[1])[:4]
            tot = sum(e[1] for e in top4) or 1.0
            jj = np.array([e[0] for e in top4] + [0] * (4 - len(top4)))
            wt4 = np.array([e[1] / tot for e in top4] + [0.0] * (4 - len(top4)))
            cuts[k] = add(pp, jj, wt4, far[k[0]] * (1 - s) + far[k[1]] * s, 0.0, 0, -1)
        return cuts[k]

    T = []
    top_edges = []       # [a, b] along the top edge, the cloth on the left going a to b
    for t in np.where(both)[0]:
        a, b2, c2 = [int(x) for x in tri[t]]
        ins = [under[a] > 0, under[b2] > 0, under[c2] > 0]
        vs = [a, b2, c2]
        if all(ins):
            T.append([corner(a), corner(b2), corner(c2)])
            continue
        if not any(ins):
            continue
        poly = []
        for i in range(3):
            v0, v1 = vs[i], vs[(i + 1) % 3]
            if ins[i]:
                poly.append(corner(v0))
            if ins[i] != ins[(i + 1) % 3]:
                poly.append(cut(v0, v1))
        for i in range(1, len(poly) - 1):
            T.append([poly[0], poly[i], poly[i + 1]])
        # the edge between the two cut points is on the top line
        cp = [q for q in poly if UNDER[q] == 0.0 and SRC[q] == -1]
        if len(cp) == 2:
            i0, i1 = poly.index(cp[0]), poly.index(cp[1])
            # in the polygon's order the cloth is inside: the top edge runs
            # from the later cut to the earlier (kept the polygon's way round)
            if (i0 + 1) % len(poly) == i1:
                top_edges.append([cp[0], cp[1]])
            else:
                top_edges.append([cp[1], cp[0]])
    ROOM = np.array([room_w[v] if v >= 0 else 1.0 for v in SRC])
    P = np.array(P)
    T = np.array(T)
    # the top edge drawn even: each of its corners towards the middle of its
    # two neighbours along the edge, a few times (cut from triangles of all
    # sizes, it wavers by a millimetre or two, and reads as torn)
    nxt, prv = {}, {}
    for a, b2 in top_edges:
        nxt[a] = b2
        prv[b2] = a
    for _ in range(EDGE_EVEN):
        Q = P.copy()
        for v in nxt:
            if v in prv:
                Q[v] = P[v] * 0.5 + (P[nxt[v]] + P[prv[v]]) * 0.25
        P = Q
    FAR = np.array(FAR)
    UNDER = np.array(UNDER)
    KIND = np.array(KIND)
    J = np.array(J)
    W = np.array(W)

    # ---- facings off the cloth itself (smooth)
    def facings(P, T):
        n = np.zeros_like(P)
        fn = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
        for k in range(3):
            np.add.at(n, T[:, k], fn)
        return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)

    N = facings(P, T)
    # (the model's triangles go the way that faces out: check against the skin's)
    src_ok = np.array([s >= 0 for s in SRC])
    if (N[src_ok] * wn[np.array(SRC)[src_ok]]).sum(1).mean() < 0:
        T = T[:, ::-1]
        N = -N
        top_edges = [[e[1], e[0]] for e in top_edges]

    # ---- past its border the cloth goes on, under the shirt: the bare skin
    # the model has stops in big flat triangles a little way under the
    # shirt's edges, and the shirt stands well off it there, so from the side
    # the skin's edge is seen under the shirt. A strip out from every border
    # edge (not the top edge), away from the cloth and a little in.
    ecount = {}
    for tt in T:
        for a, b2 in ((tt[0], tt[1]), (tt[1], tt[2]), (tt[2], tt[0])):
            k = (min(int(a), int(b2)), max(int(a), int(b2)))
            ecount.setdefault(k, []).append((int(a), int(b2), int(tt[0]) + int(tt[1]) + int(tt[2]) - int(a) - int(b2)))
    tops = set((min(a, b2), max(a, b2)) for a, b2 in top_edges)
    out_dir = {}
    bedges = []
    for k, lst in ecount.items():
        if len(lst) != 1 or k in tops:
            continue
        a, b2, opp = lst[0]
        if UNDER[a] <= 0.0 and UNDER[b2] <= 0.0:
            continue
        # (only where the shirt stands well clear of the skin: where it lies
        # close, the strip would come out through it)
        if ROOM[a] < SKIRT_ROOM or ROOM[b2] < SKIRT_ROOM:
            continue
        e = P[b2] - P[a]
        e /= max(np.linalg.norm(e), 1e-9)
        o = (P[a] + P[b2]) * 0.5 - P[opp]
        o -= e * np.dot(o, e)
        o /= max(np.linalg.norm(o), 1e-9)
        bedges.append((a, b2))
        for v in (a, b2):
            out_dir[v] = out_dir.get(v, np.zeros(3)) + o
    sk_of = {}
    skP, skJ, skW, skFar, skUnder = [], [], [], [], []
    base_sk = len(P)
    for v, o in out_dir.items():
        o = o - N[v] * np.dot(o, N[v])
        ln = np.linalg.norm(o)
        if ln < 1e-6:
            continue
        sk_of[v] = base_sk + len(skP)
        skP.append(P[v] + o / ln * SKIRT - N[v] * SKIRT_IN)
        skJ.append(J[v])
        skW.append(W[v])
        skFar.append(0.0)
        skUnder.append(max(UNDER[v], 0.01))
    skT = []
    for a, b2 in bedges:
        if a in sk_of and b2 in sk_of:
            # (the same way round as the triangle it's on: a to b, then out)
            skT.append([a, sk_of[a], b2])
            skT.append([b2, sk_of[a], sk_of[b2]])
    if skP:
        P = np.vstack([P, np.array(skP)])
        J = np.vstack([J, np.array(skJ)])
        W = np.vstack([W, np.array(skW)])
        FAR = np.concatenate([FAR, np.array(skFar)])
        UNDER = np.concatenate([UNDER, np.array(skUnder)])
        KIND = np.concatenate([KIND, np.zeros(len(skP), int)])
        skT = np.array(skT)
        # (facing out, as the cloth it goes on from does)
        fn = np.cross(P[skT[:, 1]] - P[skT[:, 0]], P[skT[:, 2]] - P[skT[:, 0]])
        ref = N[skT[:, 0]]
        flip = (fn * ref).sum(1) < 0
        skT[flip] = skT[flip][:, ::-1]
        T = np.vstack([T, skT])
        N = facings(P, T)
    n_skirt = len(skP)

    # ---- the top edge turned in: a strip from it in to the skin and a little down
    # (26 December, late: the cut edge is behind the standing band, which has
    # its own; none here)
    top_edges = []
    n_cloth = len(P)
    rim_of = {}
    rimP, rimJ, rimW, rimFar = [], [], [], []
    rimT = []
    for a, b2 in top_edges:
        for v in (a, b2):
            if v not in rim_of:
                rim_of[v] = n_cloth + len(rimP)
                rimP.append(P[v] - N[v] * RIM_IN - np.array([0, RIM_DOWN, 0]))
                rimJ.append(J[v])
                rimW.append(W[v])
                rimFar.append(FAR[v])
    # (its own copies of the edge's corners too, so the turn is a crease)
    edge_copy = {}
    for a, b2 in top_edges:
        for v in (a, b2):
            if v not in edge_copy:
                edge_copy[v] = n_cloth + len(rim_of) + len(edge_copy)
    ecP = [None] * len(edge_copy)
    ecJ = [None] * len(edge_copy)
    ecW = [None] * len(edge_copy)
    ecFar = [None] * len(edge_copy)
    for v, i in edge_copy.items():
        k = i - n_cloth - len(rim_of)
        ecP[k], ecJ[k], ecW[k], ecFar[k] = P[v], J[v], W[v], FAR[v]
    for a, b2 in top_edges:
        ea, eb = edge_copy[a], edge_copy[b2]
        ra, rb = rim_of[a], rim_of[b2]
        rimT.append([ea, ra, eb])
        rimT.append([eb, ra, rb])
    nr = len(rimP) + len(ecP)
    if nr:
        P = np.vstack([P, np.array(rimP), np.array(ecP)])
        J = np.vstack([J, np.array(rimJ), np.array(ecJ)])
        W = np.vstack([W, np.array(rimW), np.array(ecW)])
        FAR = np.concatenate([FAR, np.array(rimFar), np.array(ecFar)])
        UNDER = np.concatenate([UNDER, np.zeros(nr)])
        KIND = np.concatenate([KIND, np.ones(nr, int)])
        rimT = np.array(rimT)
        # (facing up and in: turned so its facing has more up than down)
        fn = np.cross(P[rimT[:, 1]] - P[rimT[:, 0]], P[rimT[:, 2]] - P[rimT[:, 0]])
        flip = fn[:, 1] < 0
        rimT[flip] = rimT[flip][:, ::-1]
        T = np.vstack([T, rimT])
    N = np.vstack([N, np.zeros((len(P) - len(N), 3))])
    Nall = facings(P, T)
    N[n_cloth:] = Nall[n_cloth:]

    # ---- the standing band
    degs = np.arange(-BAND_ROUND, BAND_ROUND + 0.1, BAND_STEP)
    rows = np.array(BAND_ROWS)
    tops_y = top_at(tune, degs)
    highs = np.interp(np.abs(degs), [0, 60], BAND_HIGH)
    Y = tops_y[:, None] - highs[:, None] * rows[None, :]

    def cast(tv0, tv1, tv2, a, y, least):
        """Out from the neck's axis at height y, `a` degrees round: how far to
        the first triangle facing out, which, and where on it."""
        o = np.array([ax[0], y, ax[2]])
        d = np.array([np.sin(np.radians(a)), 0.0, np.cos(np.radians(a))])
        ea, eb = tv1 - tv0, tv2 - tv0
        h = np.cross(d, eb)
        det = (ea * h).sum(1)
        good = np.abs(det) > 1e-13
        inv = np.where(good, 1.0 / np.where(good, det, 1.0), 0.0)
        sv = o - tv0
        uu = (sv * h).sum(1) * inv
        qv = np.cross(sv, ea)
        vv = (qv @ d) * inv
        tt = (qv * eb).sum(1) * inv
        faces_out = np.cross(ea, eb) @ d > 0
        hit = good & (uu >= -1e-4) & (vv >= -1e-4) & (uu + vv <= 1.0001) & (tt > least) & (tt < 0.14) & faces_out
        if not hit.any():
            return np.inf, -1, 0.0, 0.0
        k = np.where(hit)[0][np.argmin(tt[hit])]
        return tt[k], k, uu[k], vv[k]

    # (his triangles run so that ab x ac faces out: checked against the facings)
    way = 1 if (np.cross(wpos[tri[ok][:, 1]] - wpos[tri[ok][:, 0]], wpos[tri[ok][:, 2]] - wpos[tri[ok][:, 0]]) * wn[tri[ok]].mean(1)).sum(1).mean() > 0 else -1
    high = (c[:, 1] > 1.40) & (c[:, 1] < 1.60)
    neck_t = tri[ok & (skin | nearly) & high]
    shirt_t = tri[ok & shirt & high]
    if way < 0:
        neck_t, shirt_t = neck_t[:, ::-1], shirt_t[:, ::-1]
    cT = T if (np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]) * N[T].mean(1)).sum(1).mean() > 0 else T[:, ::-1]
    Rs = np.full(Y.shape, np.nan)
    Rmin = np.zeros(Y.shape)
    Rmax = np.full(Y.shape, np.inf)
    hitJ = {}
    for i, a in enumerate(degs):
        for r in range(len(rows)):
            t0, k, uu, vv = cast(wpos[neck_t[:, 0]], wpos[neck_t[:, 1]], wpos[neck_t[:, 2]], a, Y[i, r], 0.03)
            if k >= 0:
                Rs[i, r] = t0
                hitJ[(i, r)] = (neck_t[k], (1 - uu - vv, uu, vv))
            t1, k1, _, _ = cast(P[cT[:, 0]], P[cT[:, 1]], P[cT[:, 2]], a, Y[i, r], 0.03)
            if k1 >= 0:
                Rmin[i, r] = t1 + 0.0020
            t2, k2, _, _ = cast(wpos[shirt_t[:, 0]], wpos[shirt_t[:, 1]], wpos[shirt_t[:, 2]], a, Y[i, r], 0.03)
            if k2 >= 0 and k >= 0 and t2 > t0:
                Rmax[i, r] = t2 - UNDER_SHIRT
    # (nothing met: from its neighbours round him)
    for r in range(len(rows)):
        g0 = np.isfinite(Rs[:, r])
        Rs[:, r] = np.interp(degs, degs[g0], Rs[g0, r])
    from scipy.ndimage import gaussian_filter
    least = np.maximum(Rs + BAND_MIN, Rmin)
    R = np.maximum(gaussian_filter(Rs, (2.0, 1.0), mode="nearest") + BAND_OFF, least)
    for _ in range(6):
        R = np.maximum(gaussian_filter(R, (1.5, 1.0), mode="nearest"), least)
    R = np.minimum(R, np.maximum(Rmax, Rs + 0.0008))
    nb0 = len(P)
    nR = len(rows) + len(YOKE)
    bdP, bdJ, bdW, bdU, bdS = [], [], [], [], []
    for i, a in enumerate(degs):
        dr = np.array([np.sin(np.radians(a)), 0.0, np.cos(np.radians(a))])
        yk = float(np.clip((abs(a) - YOKE_FROM) / (YOKE_FULL - YOKE_FROM), 0.0, 1.0))
        yk = yk * yk * (3.0 - 2.0 * yk)
        for r in range(nR):
            if r >= len(rows):
                # a row of the yoke: down and out from the foot (and at his front,
                # where there's none, folded away just behind the foot)
                down, outw = YOKE[r - len(rows)]
                foot = np.array([ax[0], Y[i, len(rows) - 1], ax[2]]) + dr * R[i, len(rows) - 1]
                bdP.append(foot + (np.array([0.0, -down, 0.0]) + dr * outw) * yk - dr * 0.004 * (1.0 - yk) - np.array([0.0, 0.002 * (r - len(rows) + 1), 0.0]) * (1.0 - yk))
                key2 = min(hitJ.keys(), key=lambda q: abs(q[0] - i) * 2 + abs(q[1] - (len(rows) - 1)))
                tv, bc = hitJ[key2]
                accw = {}
                for vv0, f in zip(tv, bc):
                    for jn, wt in zip(wj[vv0], ww[vv0]):
                        accw[int(jn)] = accw.get(int(jn), 0.0) + float(wt) * max(f, 0.0)
                t4 = sorted(accw.items(), key=lambda e: -e[1])[:4]
                tot = sum(e[1] for e in t4) or 1.0
                bdJ.append([e[0] for e in t4] + [0] * (4 - len(t4)))
                bdW.append([e[1] / tot for e in t4] + [0.0] * (4 - len(t4)))
                bdU.append(tops_y[i] - Y[i, len(rows) - 1] + down * yk)
                bdS.append(0.93 if r < nR - 1 else 0.8)
                continue
            bdP.append(np.array([ax[0], Y[i, r], ax[2]]) + dr * R[i, r])
            # bones: the skin's under it (the nearest row's or column's that met any)
            key2 = min(hitJ.keys(), key=lambda q: abs(q[0] - i) * 2 + abs(q[1] - r))
            tv, bc = hitJ[key2]
            accw = {}
            for vv0, f in zip(tv, bc):
                for jn, wt in zip(wj[vv0], ww[vv0]):
                    accw[int(jn)] = accw.get(int(jn), 0.0) + float(wt) * max(f, 0.0)
            t4 = sorted(accw.items(), key=lambda e: -e[1])[:4]
            tot = sum(e[1] for e in t4) or 1.0
            bdJ.append([e[0] for e in t4] + [0] * (4 - len(t4)))
            bdW.append([e[1] / tot for e in t4] + [0.0] * (4 - len(t4)))
            bdU.append(tops_y[i] - Y[i, r])
            bdS.append(1.0)
    bdT = []
    for i in range(len(degs) - 1):
        for r in range(nR - 1):
            q0, q1, q2, q3 = i * nR + r, (i + 1) * nR + r, i * nR + r + 1, (i + 1) * nR + r + 1
            bdT += [[q0, q2, q1], [q1, q2, q3]]
    bdP, bdT = np.array(bdP), np.array(bdT)
    bdN = facings(bdP, bdT)
    if (bdN * (bdP - np.array([ax[0], 0, ax[2]]) * [1, 0, 1] - bdP * [0, 1, 0])).sum(1).mean() < 0:
        bdT = bdT[:, ::-1]
        bdN = -bdN
    # its top edge turned in: a clean ring
    n_bd = len(bdP)
    rP, rJ, rW, rN, rT = [], [], [], [], []
    for i in range(len(degs)):
        v = i * nR
        inw = bdN[v] * [1, 0, 1]
        inw = inw / max(np.linalg.norm(inw), 1e-9)
        for pt in (bdP[v], bdP[v] - inw * RIM_IN - np.array([0, RIM_DOWN, 0])):
            rP.append(pt)
            rJ.append(bdJ[v])
            rW.append(bdW[v])
            rN.append(np.array([0, 0.94, 0]) + inw * 0.34)
    for i in range(len(degs) - 1):
        o0, i0, o1, i1 = n_bd + 2 * i, n_bd + 2 * i + 1, n_bd + 2 * i + 2, n_bd + 2 * i + 3
        rT += [[o0, o1, i0], [i0, o1, i1]]
    rT = np.array(rT)
    bothP = np.vstack([bdP, np.array(rP)])
    fnr = np.cross(bothP[rT[:, 1]] - bothP[rT[:, 0]], bothP[rT[:, 2]] - bothP[rT[:, 0]])
    rT[fnr[:, 1] < 0] = rT[fnr[:, 1] < 0][:, ::-1]
    P = np.vstack([P, bothP])
    N = np.vstack([N, bdN, np.array(rN)])
    J = np.vstack([J, np.array(bdJ), np.array(rJ)])
    W = np.vstack([W, np.array(bdW), np.array(rW)])
    FAR = np.concatenate([FAR, [np.sqrt(((pts - q) ** 2).sum(1).min()) for q in bothP]])
    UNDER = np.concatenate([UNDER, bdU, np.zeros(len(rP))])
    KIND = np.concatenate([KIND, np.zeros(n_bd, int), np.ones(len(rP), int)])
    T = np.vstack([T, bdT + nb0, rT + nb0])
    band_shade = np.ones(len(P))
    band_shade[nb0:nb0 + n_bd] = bdS
    band_ix = np.arange(nb0, nb0 + n_bd)

    # ---- patches: a few of the shirt's own triangles by the opening are
    # painted the colour of skin in his picture (the inside of its folds).
    # Against his bare chest nobody sees them; against linen they're pink
    # flecks. Each is covered with the cloth, a hair over it.
    # (told by a dozen points of each triangle, not only its middle: some are
    # half linen, half skin)
    part = np.zeros(len(tri))
    ws = [(i / 5.0, j / 5.0) for i in range(6) for j in range(6 - i)]
    for wa, wb in ws:
        quv = uv[idx[:, 0]] * wa + uv[idx[:, 1]] * wb + uv[idx[:, 2]] * (1 - wa - wb)
        q = tex[np.clip((quv[:, 1] % 1) * th, 0, th - 1).astype(int), np.clip((quv[:, 0] % 1) * tw, 0, tw - 1).astype(int)]
        qx, qn = q.max(1), q.min(1)
        qh = np.where(qx == q[:, 0], ((q[:, 1] - q[:, 2]) / np.maximum(qx - qn, 1e-6)) % 6, 9.0) * 60
        part += ((qx - qn) / np.maximum(qx, 1e-6) >= 0.36) & (qh >= 8) & (qh <= 27) & (qx > 0.45)
    part /= len(ws)
    pink = ok & (skin | (part > 0.15)) & ~region & (c[:, 1] > 1.30) & (c[:, 1] < 1.445) & (np.abs(c[:, 0]) < 0.1) & (c[:, 2] > 0.015)
    # (1 January 2027: done up, his open shirt is drawn as his waistcoat's lapels,
    # most of these flecks with it (tools/collar_flaps.py): a patch of linen over
    # one of those would be a white fleck on a dark lapel. The rest keep theirs.)
    if PATCHES_OFF:
        pink &= ~open_shirt["turned"]
    pk = tri[pink]
    if len(pk):
        pv = np.unique(pk.ravel())
        at_ = {int(v): len(P) + k for k, v in enumerate(pv)}
        pT = np.array([[at_[int(v)] for v in t] for t in pk])
        if way < 0:
            pT = pT[:, ::-1]
        P = np.vstack([P, wpos[pv] + wn[pv] * PATCH_OFF])
        N = np.vstack([N, wn[pv]])
        J = np.vstack([J, wj[pv]])
        W = np.vstack([W, ww[pv]])
        FAR = np.concatenate([FAR, np.full(len(pv), 0.012)])
        UNDER = np.concatenate([UNDER, np.full(len(pv), 0.05)])
        KIND = np.concatenate([KIND, np.zeros(len(pv), int)])
        band_shade = np.concatenate([band_shade, np.full(len(pv), 0.94)])
        T = np.vstack([T, pT])

    # ---- the line down his front: the middle of the cloth at each height
    front = (KIND == 0) & (P[:, 2] > 0.02) & (np.arange(len(P)) < base_sk)   # (not the skirt)
    hs = np.arange(tune["floor"], 1.5, 0.004)
    mid = []
    for h in hs:
        m = front & (np.abs(P[:, 1] - h) < 0.006)
        mid.append((P[m, 0].min() + P[m, 0].max()) * 0.5 if m.sum() > 3 else np.nan)
    mid = np.array(mid)
    good = np.isfinite(mid)
    fit = np.polyfit(hs[good], mid[good], 1)       # a straight line down him
    centre = lambda y: np.polyval(fit, y)
    ALONG = P[:, 0] - centre(P[:, 1])
    ALONG = np.where(P[:, 2] > 0.0, ALONG, 9.0)

    # ---- buttons: little round studs on the cloth at the line
    cloth_ix = np.where(KIND == 0)[0]
    bP, bN, bJ, bW, bT, bFar, bAlong, bUnder = [], [], [], [], [], [], [], []
    base = len(P)
    for h in tune["buttons"]:
        target = np.array([centre(h), h])
        cand_i = cloth_ix[(P[cloth_ix, 2] > 0.02)]
        if h > tune["top"][0][1] - BAND_HIGH[0]:
            cand_i = band_ix      # (the collar's own button is on the band)
        k = cand_i[np.argmin(np.linalg.norm(P[cand_i][:, :2] - target, axis=1))]
        # the cloth's place and facing there (the nearest corner's, moved to the line)
        nn = N[k] / np.linalg.norm(N[k])
        at = P[k] + np.array([target[0] - P[k, 0], target[1] - P[k, 1], 0.0])
        at = at - nn * np.dot(at - P[k], nn)      # onto the cloth's own plane there
        u1 = np.cross([0, 1, 0], nn)
        u1 /= np.linalg.norm(u1)
        u2 = np.cross(nn, u1)
        seg = 10
        c0 = base + len(bP)
        bP.append(at + nn * BUTTON_T)
        bN.append(nn)
        for s in range(seg):
            a = 2 * np.pi * s / seg
            rimdir = u1 * np.cos(a) + u2 * np.sin(a)
            bP.append(at + rimdir * BUTTON_R * 0.82 + nn * BUTTON_T)
            bN.append((nn * 0.9 + rimdir * 0.44) / np.linalg.norm(nn * 0.9 + rimdir * 0.44))
            bP.append(at + rimdir * BUTTON_R - nn * 0.0004)
            bN.append((nn * 0.35 + rimdir * 0.94) / np.linalg.norm(nn * 0.35 + rimdir * 0.94))
        for s in range(seg):
            i0 = c0 + 1 + 2 * s
            i1 = c0 + 1 + 2 * ((s + 1) % seg)
            bT.append([c0, i0, i1])
            bT.append([i0, i0 + 1, i1])
            bT.append([i1, i0 + 1, i1 + 1])
        for _ in range(1 + 2 * seg):
            bJ.append(J[k])
            bW.append(W[k])
            bFar.append(FAR[k])
            bAlong.append(0.0)
            bUnder.append(UNDER[k])
    bT = np.array(bT)
    bPa = np.array(bP)
    fn = np.cross(bPa[bT[:, 1] - base] - bPa[bT[:, 0] - base], bPa[bT[:, 2] - base] - bPa[bT[:, 0] - base])
    cn = (np.array(bN)[bT[:, 0] - base] + np.array(bN)[bT[:, 1] - base] + np.array(bN)[bT[:, 2] - base])
    flip = (fn * cn).sum(1) < 0
    bT[flip] = bT[flip][:, ::-1]
    P = np.vstack([P, bPa])
    N = np.vstack([N, np.array(bN)])
    J = np.vstack([J, np.array(bJ)])
    W = np.vstack([W, np.array(bW)])
    FAR = np.concatenate([FAR, np.array(bFar)])
    UNDER = np.concatenate([UNDER, np.array(bUnder)])
    ALONG = np.concatenate([ALONG, np.array(bAlong)])
    KIND = np.concatenate([KIND, np.full(len(bPa), 2)])
    T = np.vstack([T, bT])

    cl = (KIND == 0) & (np.arange(len(P)) < base_sk)
    # ---- when each corner is drawn across, 0 to 1 (when_at)
    # (the opening's bottom and the hollow of his throat, and how wide the
    # opening is there: half the way between the shirt's edges, read off
    # the cloth's corners nearest the shirt at that height)
    near_top = cl & (np.abs(P[:, 1] - WIPE_Y1) < 0.012) & (FAR < 0.008) & (np.abs(ALONG) < 0.09)
    hw1 = float(np.median(np.abs(ALONG[near_top]))) if near_top.sum() > 2 else 0.05
    wipe = (WIPE_Y0, WIPE_Y1, hw1)
    relq = P - ax
    when = when_at(wipe, P[:, 1], np.arctan2(relq[:, 0], relq[:, 2]), ALONG)
    # ---- how dark: the shadow where it goes under the shirt's edge, and the
    # turned-in top edge in its own shadow
    shade = 0.74 + 0.26 * np.clip(FAR / 0.012, 0.0, 1.0) ** 0.7
    shade = shade * np.concatenate([band_shade, np.ones(len(P) - len(band_shade))])
    shade = np.where(KIND == 1, 0.72, shade)
    shade = np.where(KIND == 2, 1.0, shade)
    # ---- the weave: metres round him and up him
    relp = P - ax
    ang = np.arctan2(relp[:, 0], relp[:, 2])
    UV = np.stack([ang * 0.06 * WEAVE, P[:, 1] * WEAVE], 1)

    # ---- where his hands work: the cloth's front line, how far out it is
    # at each height (the cloth's own corners near the line)
    fy = np.arange(1.33, 1.481, 0.01)
    fz = []
    for h in fy:
        near = cl & (np.abs(ALONG) < 0.02) & (np.abs(P[:, 1] - h) < 0.012)
        fz.append(float(P[near, 2].max()) if near.any() else np.nan)
    fz = np.array(fz)
    okz = np.isfinite(fz)
    fz = np.interp(fy, fy[okz], fz[okz])
    # ---- when each button is drawn (its own corners'), and the mark covered:
    # the last of the cloth over it, and how much of its drawing is under the line
    bwhen = [float(when_at(wipe, h, 0.0, 0.0)) for h in tune["buttons"]]
    mk = np.array(tune["mark"])
    mrel0 = mk - ax
    mark_when = float(when_at(wipe, mk[1] + tune["mark_r"] * 0.6, np.arctan2(mrel0[0], mrel0[2]) + tune["mark_r"] / np.hypot(mrel0[0], mrel0[2]), 9.0))
    covered = 0
    total = 0
    mrel = mk - ax
    mdeg = np.degrees(np.arctan2(mrel[0], mrel[2]))
    mrad = np.hypot(mrel[0], mrel[2])
    for da in np.linspace(-1, 1, 9):
        for dy in np.linspace(-1, 1, 9):
            if da * da + dy * dy > 1.0:
                continue
            total += 1
            dg = mdeg + np.degrees(da * tune["mark_r"] / mrad)
            if top_at(tune, dg) - (mk[1] + dy * tune["mark_r"]) > 0.0:
                covered += 1
    mark_cov = covered / max(total, 1)

    # the bones that are used, by name
    usedj = sorted(set(int(x) for x in J[W > 0.0005].ravel()))
    remap = {jn: i for i, jn in enumerate(usedj)}
    Jn = np.vectorize(lambda x: remap.get(int(x), 0))(J)
    Wn = np.where(W > 0.0005, W, 0.0)
    Wn = Wn / np.maximum(Wn.sum(1, keepdims=True), 1e-9)
    # the shirt's own colour: the middle one of the shirt that's seen round it
    tint = np.median(col[seen & (c[:, 1] > 1.33)], axis=0)
    info = {
        "tint": [round(float(x), 3) for x in tint],
        "buttons drawn at": [round(x, 3) for x in bwhen], "the mark covered at": round(mark_when, 3), "of the mark under the line": round(mark_cov, 3),
        "corners": len(P), "triangles": len(T), "skin triangles": int(region.sum()), "shirt ring": int(ring.sum()),
        "top edge pieces": len(top_edges), "skirt": n_skirt, "band corners": len(band_ix), "patches": int(pink.sum()), "furthest from the shirt (m)": round(float(FAR.max()), 4),
        "under the shirt": int((np.isfinite(room[used])).sum()),
        "front line": [round(float(x), 5) for x in fit],
    }
    return {
        "name": name, "P": P, "N": N, "T": T, "J": Jn, "W": Wn, "UV": UV, "shade": shade, "when": when,
        "along": ALONG, "under": UNDER, "kind": KIND, "bones": [g["bones"][jn] for jn in usedj],
        "region": region, "skin": skin, "ring": ring, "info": info, "g": g, "tex": tex, "centre": fit, "buttons": tune["buttons"], "tint": tint,
        "front_y": fy, "front_z": fz, "button_when": bwhen, "mark_when": mark_when, "mark_cov": mark_cov, "wipe": wipe,
    }


def fmt(arr, nd):
    return ", ".join(("%." + str(nd) + "f") % x for x in np.asarray(arr, float).ravel()).replace("-0.0000,", "0.0000,")


def write(models):
    out = [
        "class_name CollarData",
        "extends RefCounted",
        "## The hero's collar done up, as cut from his model by tools/make_collar.py",
        "## (26 December). Written by that tool: don't change it by hand; run the tool",
        "## again when his model is remade. CollarUp makes the mesh of it.",
        "## For each model: its bones by name; and for each corner its place and",
        "## facing (the model's own space, m), its four bones (into `bones`) and their",
        "## weights, where it is on the weave, and [shade, when, kind] and [along the",
        "## front line, under the top edge] (see the tool); then the triangles",
        "## (clockwise, as Godot has a front face); the shirt's own colour; the line",
        "## down his front (x = front[0] * y + front[1]; front_z: how far out the",
        "## cloth is at each of front_y's heights), the buttons' heights and when",
        "## each is drawn, and when the mark is covered and how much of it is;",
        "## wipe: the bottom of the shirt's opening, the hollow of his throat and half",
        "## the opening's width there, for when each part is drawn across.",
        "",
        "const MODELS := {",
    ]
    for m in models:
        out.append('\t"%s": {' % m["name"])
        out.append('\t\t"bones": [%s],' % ", ".join('"%s"' % b for b in m["bones"]))
        out.append('\t\t"front": [%s],' % fmt(m["centre"], 6))
        out.append('\t\t"buttons": [%s],' % fmt(m["buttons"], 4))
        out.append('\t\t"tint": [%s],' % fmt(m["tint"], 3))
        out.append('\t\t"front_y": [%s],' % fmt(m["front_y"], 3))
        out.append('\t\t"front_z": [%s],' % fmt(m["front_z"], 4))
        out.append('\t\t"wipe": [%s],' % fmt(m["wipe"], 4))
        out.append('\t\t"button_when": [%s],' % fmt(m["button_when"], 3))
        out.append('\t\t"mark_when": %.3f,' % m["mark_when"])
        out.append('\t\t"mark_covered": %.3f,' % m["mark_cov"])
        out.append('\t\t"p": [%s],' % fmt(m["P"], 5))
        out.append('\t\t"n": [%s],' % fmt(m["N"], 3))
        out.append('\t\t"j": [%s],' % ", ".join(str(int(x)) for x in m["J"].ravel()))
        out.append('\t\t"w": [%s],' % fmt(m["W"], 3))
        out.append('\t\t"uv": [%s],' % fmt(m["UV"], 4))
        out.append('\t\t"look": [%s],' % fmt(np.stack([m["shade"], m["when"], m["kind"]], 1), 3))
        out.append('\t\t"along": [%s],' % fmt(np.stack([np.clip(m["along"], -9, 9), m["under"]], 1), 4))
        # (Godot's front faces go clockwise; the model's file's, and these, the other way)
        out.append('\t\t"t": [%s],' % ", ".join(str(int(x)) for x in m["T"][:, ::-1].ravel()))
        out.append("\t},")
    out.append("}")
    open(OUT, "w").write("\n".join(out) + "\n")


def look(m, folder):
    """Pictures of the cloth on him, from all round (flat light)."""
    sys.path.insert(0, HERE)
    os.makedirs(folder, exist_ok=True)
    g = m["g"]
    tex8 = (m["tex"] * 255).astype(np.uint8)
    pos, idx, uv = g["pos"], g["idx"], g["uv"]
    cy = pos[idx].mean(1)[:, 1]
    cx = np.abs(pos[idx].mean(1)[:, 0])
    body = idx[(cy > 1.26) & (cy < 1.68) & (cx < 0.27)]
    cream = np.array([226.0, 205.0, 176.0])
    vcol = cream[None, :] * m["shade"][:, None]
    vcol[m["kind"] == 2] = np.array([200.0, 180.0, 150.0])
    views = {
        "front": [[1, 0, 0], [0, 1, 0], [0, 0, 1]], "right": [[0, 0, 1], [0, 1, 0], [-1, 0, 0]],
        "left": [[0, 0, -1], [0, 1, 0], [1, 0, 0]], "back": [[-1, 0, 0], [0, 1, 0], [0, 0, -1]],
        "right_front": [[0.707, 0, 0.707], [0, 1, 0], [-0.707, 0, 0.707]],
        "left_front": [[0.707, 0, -0.707], [0, 1, 0], [0.707, 0, 0.707]],
    }
    ims = []
    for k, v in views.items():
        for with_cloth in (False, True):
            cv = _Canvas(v, (-0.2, 1.3), (0.2, 1.64), 1400)
            cv.draw(pos, body, uv=uv, tex=tex8)
            if with_cloth:
                cv.draw(m["P"], m["T"], vcol=vcol, nrm=m["N"], light=np.array(v[2]) + np.array([0.3, 0.5, 0.0]))
            ims.append(cv.image())
    w, h = ims[0].size
    sheet = Image.new("RGB", (w * 4, h * 3))
    for i, im in enumerate(ims):
        sheet.paste(im, ((i % 4) * w, (i // 4) * h))
    sheet.save(os.path.join(folder, m["name"] + "_collar.jpg"), quality=90)
    return os.path.join(folder, m["name"] + "_collar.jpg")


class _Canvas:
    """A small flat picture of triangles, nearest in front (for --look)."""

    def __init__(s, view, lo, hi, scale):
        s.R = np.asarray(view, float)
        s.lo, s.hi, s.scale = lo, hi, scale
        s.W = int((hi[0] - lo[0]) * scale)
        s.H = int((hi[1] - lo[1]) * scale)
        s.img = np.zeros((s.H, s.W, 3), np.uint8)
        s.img[:] = (30, 30, 36)
        s.zb = np.full((s.H, s.W), -1e9)

    def draw(s, pos, idx, uv=None, tex=None, vcol=None, nrm=None, light=None):
        q = pos @ s.R.T
        sx = (q[:, 0] - s.lo[0]) * s.scale
        sy = (s.hi[1] - q[:, 1]) * s.scale
        sz = q[:, 2]
        sh = None
        if light is not None and nrm is not None:
            L = np.asarray(light, float)
            L /= np.linalg.norm(L)
            sh = np.clip(nrm @ L, 0, 1) * 0.7 + 0.35
        if tex is not None:
            th, tw = tex.shape[:2]
        for t in idx:
            x, y, z = sx[t], sy[t], sz[t]
            x0, x1 = int(max(0, np.floor(x.min()))), int(min(s.W - 1, np.ceil(x.max())))
            y0, y1 = int(max(0, np.floor(y.min()))), int(min(s.H - 1, np.ceil(y.max())))
            if x1 < x0 or y1 < y0:
                continue
            d = (y[1] - y[2]) * (x[0] - x[2]) + (x[2] - x[1]) * (y[0] - y[2])
            if abs(d) < 1e-12:
                continue
            xs, ys = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
            a = ((y[1] - y[2]) * (xs - x[2]) + (x[2] - x[1]) * (ys - y[2])) / d
            b = ((y[2] - y[0]) * (xs - x[2]) + (x[0] - x[2]) * (ys - y[2])) / d
            c = 1 - a - b
            m = (a >= -1e-6) & (b >= -1e-6) & (c >= -1e-6)
            if not m.any():
                continue
            zz = a * z[0] + b * z[1] + c * z[2]
            sub = s.zb[y0:y1 + 1, x0:x1 + 1]
            m &= zz > sub
            if not m.any():
                continue
            if tex is not None:
                u = a * uv[t[0], 0] + b * uv[t[1], 0] + c * uv[t[2], 0]
                v = a * uv[t[0], 1] + b * uv[t[1], 1] + c * uv[t[2], 1]
                colr = tex[np.clip((v % 1.0) * th, 0, th - 1).astype(int), np.clip((u % 1.0) * tw, 0, tw - 1).astype(int)].astype(float)
            else:
                colr = a[..., None] * vcol[t[0]] + b[..., None] * vcol[t[1]] + c[..., None] * vcol[t[2]]
            if sh is not None:
                colr = colr * (a * sh[t[0]] + b * sh[t[1]] + c * sh[t[2]])[..., None]
            sub[m] = zz[m]
            s.img[y0:y1 + 1, x0:x1 + 1][m] = np.clip(colr[m], 0, 255).astype(np.uint8)

    def image(s):
        return Image.fromarray(s.img)


def main():
    args = [a for a in sys.argv[1:]]
    folder = None
    if "--look" in args:
        folder = args[args.index("--look") + 1]
        del args[args.index("--look"):args.index("--look") + 2]
    names = args or list(TUNE.keys())
    models = []
    for n in names:
        m = build(n)
        print(n, json.dumps(m["info"]))
        models.append(m)
        if folder:
            print("  look:", look(m, folder))
    write(models)
    print("wrote", os.path.relpath(OUT, ROOT), os.path.getsize(OUT), "bytes")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Corin's hands made again, from the hero's.

Gary, 26 and 27 December, of the pictures of Corin's hand on the hero's
collar: "in that image corins hand is deformed", "hands are still deformed in
the images". It was the model and not the pose: his hands were made as lumps,
four fingers fused in a half curl, about 450 triangles each. Player A's right
hand is a good one (fingers apart, bare to the elbow), and the two of them are
of a size. So this takes it, turned over for the left, and gives Corin a pair:

  - his own hands are cut off a little above the wrist (CUT) and the new ones
    set in their place, turned and placed by his forearm and his knuckles;
  - above the wrist the new hand's skin is brought to lie on his own forearm's
    (ON, OFF: it's his arm's shape by the time it meets it), with his arm's
    bones, so there's no ring to see and it bends as he did;
  - its picture is baked again: the hero's skin at Corin's colouring, going
    over into Corin's own arm at the wrist (freckles and all);
  - his finger bones are moved to lie along the new fingers (the rig had them
    in the lump), turned as they were, so his clips curl them properly.

    git show 85fa13f:assets/models/characters/corin.glb > /tmp/corin_was.glb
    python3 tools/make_corin_hands.py /tmp/corin_was.glb [--look <dir>]

Reads that (his model with his old hands: it can't be run on what it made) and
player_a.glb, and writes assets/models/characters/corin.glb, corin_hands.png
and corin_hands_mr.png. `--look`: pictures of both hands, before and after.
Run it again if either model is remade (and then he may not need it).
"""
import json
import os
import struct
import sys

import numpy as np
from PIL import Image
from scipy.spatial import cKDTree

Image.MAX_IMAGE_PIXELS = None
HERE = os.path.dirname(os.path.abspath(__file__))
CHARS = os.path.join(os.path.dirname(HERE), "assets", "models", "characters")
CT = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}

# m along the forearm from the wrist's joint, towards the fingers
CUT = -0.034        # his own triangles past this go
END = -0.058        # the new hand's skin starts here
ON = -0.012         # up to here it lies on his own arm ...
OFF = 0.066         # ... and from here it's all its own shape
LIFT = 0.0004       # off his arm's skin, where the two lie together
TONE_ON, TONE_OFF = 0.012, 0.105   # his arm's own picture, and the hero's at his colouring
SIZE = 1.07         # his hands to the hero's
PAGE = 1024         # each hand's half of the picture (px)


class Glb:
    def __init__(self, path):
        b = open(path, "rb").read()
        n = struct.unpack("<I", b[12:16])[0]
        self.j = json.loads(b[20:20 + n])
        self.b = bytearray(b[20 + n + 8:])
        j = self.j
        self.joints = j["skins"][0]["joints"]
        self.names = [j["nodes"][k]["name"] for k in self.joints]
        self.ibm = self.acc(j["skins"][0]["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1).astype(float)
        self.bone = {n: np.linalg.inv(m) for n, m in zip(self.names, self.ibm)}

    def acc(self, i):
        a = self.j["accessors"][i]
        v = self.j["bufferViews"][a["bufferView"]]
        o = v.get("byteOffset", 0) + a.get("byteOffset", 0)
        c, t = NC[a["type"]], CT[a["componentType"]]
        size = np.dtype(t).itemsize * c
        st = v.get("byteStride", size)
        raw = np.frombuffer(bytes(self.b[o:o + st * (a["count"] - 1) + size]), np.uint8)
        idx = np.arange(a["count"])[:, None] * st + np.arange(size)[None, :]
        return np.frombuffer(raw[idx].tobytes(), t).reshape(a["count"], c)

    def prim(self, k):
        p = self.j["meshes"][0]["primitives"][k]
        a = p["attributes"]
        w = self.acc(a["WEIGHTS_0"]).astype(float)
        w /= np.maximum(w.sum(1, keepdims=True), 1e-9)
        return dict(v=self.acc(a["POSITION"]).astype(float), n=self.acc(a["NORMAL"]).astype(float),
                    uv=self.acc(a["TEXCOORD_0"]).astype(float), J=self.acc(a["JOINTS_0"]).astype(int), W=w,
                    t=self.acc(p["indices"]).reshape(-1, 3).astype(int))

    def add(self, arr, kind, target=None, minmax=False):
        while len(self.b) % 4:
            self.b.append(0)
        ct = {v: k for k, v in CT.items()}[arr.dtype.type]
        self.j["bufferViews"].append({"buffer": 0, "byteOffset": len(self.b), "byteLength": arr.nbytes, **({"target": target} if target else {})})
        self.b += arr.tobytes()
        a = {"bufferView": len(self.j["bufferViews"]) - 1, "componentType": ct, "count": len(arr), "type": kind}
        if minmax:
            a["min"], a["max"] = [float(x) for x in arr.min(0)], [float(x) for x in arr.max(0)]
        self.j["accessors"].append(a)
        return len(self.j["accessors"]) - 1

    def save(self, path):
        while len(self.b) % 4:
            self.b.append(0)
        self.j["buffers"][0]["byteLength"] = len(self.b)
        s = json.dumps(self.j, separators=(",", ":")).encode()
        s += b" " * (-len(s) % 4)
        with open(path, "wb") as f:
            f.write(struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(s) + 8 + len(self.b)))
            f.write(struct.pack("<II", len(s), 0x4E4F534A) + s)
            f.write(struct.pack("<II", len(self.b), 0x004E4942) + bytes(self.b))


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def frame(g, side):
    """The arm's frame at the wrist: columns along it, across the knuckles
    (little finger to first), and the third; and the wrist's joint."""
    w, e = g.bone[side + "Hand"][:3, 3], g.bone[side + "ForeArm"][:3, 3]
    f = (w - e) / np.linalg.norm(w - e)
    a = g.bone[side + "HandIndex1"][:3, 3] - g.bone[side + "HandPinky1"][:3, 3]
    a = a - f * (a @ f)
    a /= np.linalg.norm(a)
    return np.stack([f, a, np.cross(f, a)], 1), w


def piece(v, t, seed_far, at, reach):
    """The triangles of the one skin that holds the fingertips."""
    u, inv = np.unique(np.round(v, 5), axis=0, return_inverse=True)
    inv = inv.ravel()
    near = np.linalg.norm(u - at, axis=1) < reach
    par = np.arange(len(u))

    def top(x):
        while par[x] != x:
            par[x] = par[par[x]]
            x = par[x]
        return x
    T = inv[t]
    ok = near[T].all(1)
    for q in T[ok]:
        r = top(q[0])
        par[top(q[1])] = r
        par[top(q[2])] = r
    ix = np.where(near)[0]
    tip = ix[np.argmax((u[ix] - at) @ seed_far)]
    r = top(tip)
    return ok & np.array([top(q[0]) == r for q in T])


class Arm:
    """How far his arm's skin is from a line down the middle of it, by how
    far along and round, and what's there."""
    def __init__(self, p, t, m, o):
        self.q = (p["v"] - o) @ m
        self.t, self.p = t, p
        self.ss = np.arange(-0.075, 0.021, 0.0025)
        self.th = np.linspace(-np.pi, np.pi, 97)[:-1]
        self.c, self.r = [], []
        for s in self.ss:
            segs = self._cut(s)
            pts = segs.reshape(-1, 2)
            ln = np.linalg.norm(segs[:, 0] - segs[:, 1], axis=1)
            c = (segs.mean(1) * ln[:, None]).sum(0) / ln.sum() if len(segs) else np.zeros(2)
            self.c.append(c)
            self.r.append(self._round(segs, c))
        self.c = np.array(self.c)
        for k in range(2):   # (the middle a smooth line: his arm's slices are few and rough)
            self.c[:, k] = np.convolve(np.pad(self.c[:, k], 4, mode="edge"), np.ones(9) / 9, "valid")
        self.r = np.array([self._round(self._cut(s), c) for s, c in zip(self.ss, self.c)])

    def _cut(self, s):
        q = self.q[self.t]
        d = q[:, :, 0] - s
        hit = (d.min(1) < 0) & (d.max(1) >= 0)
        out = []
        for tri, e in zip(q[hit], d[hit]):
            pts = []
            for a, b in ((0, 1), (1, 2), (2, 0)):
                if (e[a] < 0) != (e[b] < 0):
                    k = e[a] / (e[a] - e[b])
                    pts.append((tri[a] + (tri[b] - tri[a]) * k)[1:])
            out.append(pts)
        return np.array(out).reshape(-1, 2, 2)

    def _round(self, segs, c):
        r = np.full(len(self.th), np.nan)
        for i, a in enumerate(self.th):
            d = np.array([np.cos(a), np.sin(a)])
            p, e = segs[:, 0] - c, segs[:, 1] - segs[:, 0]
            den = d[0] * e[:, 1] - d[1] * e[:, 0]
            with np.errstate(all="ignore"):
                k = (p[:, 0] * e[:, 1] - p[:, 1] * e[:, 0]) / den
                u = (p[:, 0] * d[1] - p[:, 1] * d[0]) / den
            ok = (np.abs(den) > 1e-9) & (u >= 0) & (u <= 1) & (k > 0)
            if ok.any():
                r[i] = k[ok].max()
        bad = np.isnan(r)
        if bad.all():
            return np.zeros(len(r))
        if bad.any():
            r[bad] = np.interp(self.th[bad], self.th[~bad], r[~bad], period=2 * np.pi)
        return r

    def middle(self, s):
        return np.stack([np.interp(s, self.ss, self.c[:, k]) for k in range(2)], 1)

    def radius(self, s, a):
        i = np.clip((s - self.ss[0]) / 0.0025, 0, len(self.ss) - 1.001)
        k = ((a + np.pi) / (2 * np.pi) * 96) % 96
        i0, k0 = i.astype(int), k.astype(int)
        fi, fk = i - i0, k - k0
        k1 = (k0 + 1) % 96
        r = self.r
        return (r[i0, k0] * (1 - fi) + r[i0 + 1, k0] * fi) * (1 - fk) + (r[i0, k1] * (1 - fi) + r[i0 + 1, k1] * fi) * fk


def spread(p, t, tex, step=0.0012):
    """His arm's skin as points close together: place, facing, bones, colour."""
    T = np.asarray(tex, float)
    h, w = T.shape[:2]
    P, N, C, A, B = [], [], [], [], []
    for k, tri in enumerate(t):
        v = p["v"][tri]
        n = int(np.ceil(max(np.linalg.norm(v[0] - v[1]), np.linalg.norm(v[1] - v[2]), np.linalg.norm(v[2] - v[0])) / step)) + 1
        i, j = np.meshgrid(np.arange(n + 1), np.arange(n + 1))
        m = (i + j) <= n
        b = np.stack([i[m], j[m], n - i[m] - j[m]], 1) / n
        uv = b @ p["uv"][tri]
        P.append(b @ v)
        N.append(b @ p["n"][tri])
        C.append(T[np.clip((uv[:, 1] % 1 * h).astype(int), 0, h - 1), np.clip((uv[:, 0] % 1 * w).astype(int), 0, w - 1), :3])
        A.append(np.full(len(b), k))
        B.append(b)
    return np.concatenate(P), np.concatenate(N), np.concatenate(C), np.concatenate(A), np.concatenate(B)


def halve(v, n, uv, W, t, which):
    """Each of the chosen triangles made four (their edges' middles); and the
    ones beside them cut to meet those middles, so no crack's left between
    (joined by where their corners are: the picture's seams part them)."""
    v, n, uv, W, t = list(v), list(n), list(uv), list(W), [tuple(x) for x in t]
    at = np.unique(np.round(np.array(v), 6), axis=0, return_inverse=True)[1].ravel()
    mid = {}

    def m(a, b):
        k = (min(a, b), max(a, b))
        if k not in mid:
            mid[k] = len(v)
            v.append((v[a] + v[b]) / 2)
            q = n[a] + n[b]
            n.append(q / max(np.linalg.norm(q), 1e-9))
            uv.append((uv[a] + uv[b]) / 2)
            W.append((W[a] + W[b]) / 2)
        return mid[k]
    edge = lambda a, b: (min(at[a], at[b]), max(at[a], at[b]))
    cut = {edge(*e) for (a, b, c), w in zip(t, which) if w for e in ((a, b), (b, c), (c, a))}
    out = []
    for (a, b, c) in t:
        k = [edge(a, b) in cut, edge(b, c) in cut, edge(c, a) in cut]
        while sum(k) in (1, 2) and not (k[0] and not k[2]):   # (turned till the first is cut and the last isn't)
            a, b, c, k = b, c, a, [k[1], k[2], k[0]]
        if sum(k) == 0:
            out.append((a, b, c))
        elif sum(k) == 3:
            x, y, z = m(a, b), m(b, c), m(c, a)
            out += [(a, x, z), (x, b, y), (z, y, c), (x, y, z)]
        elif sum(k) == 1:
            x = m(a, b)
            out += [(a, x, c), (x, b, c)]
        else:
            x, y = m(a, b), m(b, c)
            out += [(x, b, y), (a, x, y), (a, y, c)]
    return np.array(v), np.array(n), np.array(uv), np.array(W), np.array(out)


def lab(c):
    c = np.asarray(c, float) / 255
    l = np.where(c > 0.04045, ((c + 0.055) / 1.055) ** 2.4, c / 12.92)
    x = l @ np.array([[0.4124, 0.2126, 0.0193], [0.3576, 0.7152, 0.1192], [0.1805, 0.0722, 0.9505]]) / np.array([0.95047, 1.0, 1.08883])
    f = np.where(x > 0.008856, np.cbrt(x), 7.787 * x + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)


def unlab(q):
    y = (q[..., 0] + 16) / 116
    f = np.stack([y + q[..., 1] / 500, y, y - q[..., 2] / 200], -1)
    x = np.where(f ** 3 > 0.008856, f ** 3, (f - 16 / 116) / 7.787) * np.array([0.95047, 1.0, 1.08883])
    l = x @ np.array([[3.2406, -0.9689, 0.0557], [-1.5372, 1.8758, -0.2040], [-0.4986, 0.0415, 1.0570]])
    l = np.clip(l, 0, 1)
    return np.clip(np.where(l > 0.0031308, 1.055 * l ** (1 / 2.4) - 0.055, 12.92 * l) * 255, 0, 255)


def charts(uv, t):
    """The picture's islands: triangles joined corner to corner in it."""
    key = np.unique(np.round(uv, 6), axis=0, return_inverse=True)[1].ravel()
    par = np.arange(key.max() + 1)

    def top(x):
        while par[x] != x:
            par[x] = par[par[x]]
            x = par[x]
        return x
    for q in key[t]:
        r = top(q[0])
        par[top(q[1])] = r
        par[top(q[2])] = r
    return np.unique([top(k) for k in key[t][:, 0]], return_inverse=True)[1].ravel()


def pack(boxes, page, gap):
    """Shelves, tallest first, at the largest size they all go in."""
    order = np.argsort([-b[1] for b in boxes])
    lo, hi = 0.0, 1e6
    best = None
    for _ in range(40):
        k = (lo + hi) / 2 if hi < 1e6 else (lo * 2 if lo else 1.0)
        x = y = gap
        shelf = 0.0
        at, ok = {}, True
        for i in order:
            w, h = boxes[i][0] * k, boxes[i][1] * k
            if x + w + gap > page:
                x, y, shelf = gap, y + shelf + gap, 0.0
            if x + w + gap > page or y + h + gap > page:
                ok = False
                break
            at[i] = (x, y)
            x += w + gap
            shelf = max(shelf, h)
        if ok:
            lo, best = k, at
        else:
            hi = k
    return lo, best


def hand(c, cp, h, hp, side, tone, htex):
    """One new hand, in Corin's own space."""
    mc, oc = frame(c, side)
    mh, oh = frame(h, "Right")
    flip = side == "Left"
    old = piece(cp["v"], cp["t"], mc[:, 0], oc, 0.24)
    arm = Arm(cp, cp["t"][old], mc, oc)
    # the hero's hand, along his own arm; and its middle at the wrist on Corin's
    got = piece(hp["v"], hp["t"], mh[:, 0], oh, 0.21)
    q = (hp["v"] - oh) @ mh
    harm = Arm(hp, hp["t"][got], mh, oh)
    got &= (q[hp["t"]][:, :, 0] > END - 0.006).all(1)
    used, t = np.unique(hp["t"][got], return_inverse=True)
    t = t.reshape(-1, 3)
    q, n, uv = q[used], hp["n"][used] @ mh, hp["uv"][used]
    at0 = np.array([0.0])
    off = arm.middle(at0)[0] * [1, 1]
    hoff = harm.middle(at0)[0]
    names = c.names
    W = np.zeros((len(used), len(names)))
    for k in range(4):
        for i, (b, w) in enumerate(zip(hp["J"][used][:, k], hp["W"][used][:, k])):
            nm = h.names[b].replace("Right", side)
            if nm.endswith("4"):
                nm = nm[:-1] + "3"
            W[i, names.index(nm if nm in names else side + "Hand")] += w
    # (mirrored, the third way is turned over: along x across is a left hand's)
    # frame() gives a right hand's third axis out of the back or the palm by
    # which side it is, so turning it over is that axis's sign
    s3 = -1.0 if flip else 1.0

    def put(x, turn=False):
        y = x.copy()
        if not turn:
            y[:, 1:] -= hoff
            y *= SIZE
        y[:, 2] *= s3
        if not turn:
            y[:, 1:] += off
        return y
    q, n = put(q), put(n, True)
    if flip:
        t = t[:, ::-1]
    # finer where it's to be laid on his arm
    for _ in range(2):
        q, n, uv, W, t = halve(q, n, uv, W, t, (q[t][:, :, 0] < OFF + 0.01).all(1))
    P, N, C, A, B = spread(cp, cp["t"][old], tone["tex"])
    at = (P - oc) @ mc
    # (his colouring's taken from further down, his old hand's back and all)
    far = at[:, 0] < 0.09
    ctree, C = cKDTree(P[far]), C[far]
    keep = at[:, 0] < 0.03
    P, N, A, B = P[keep], N[keep], A[keep], B[keep]
    tree = cKDTree(P)
    b = 1.0 - smooth(ON, OFF, q[:, 0])
    mid0 = np.repeat(off[None], len(q), 0)
    midc = arm.middle(q[:, 0])
    d = q[:, 1:] - mid0
    ang, r = np.arctan2(d[:, 1], d[:, 0]), np.linalg.norm(d, axis=1)
    r1 = arm.radius(q[:, 0], ang) + LIFT
    mid = mid0 + (midc - mid0) * b[:, None]
    r2 = r + (r1 - r) * b
    q2 = q.copy()
    q2[:, 1:] = mid + np.stack([np.cos(ang), np.sin(ang)], 1) * r2[:, None]
    v = q2 @ mc.T + oc
    # its facing: worked out again where it was moved, and his arm's own on it
    fn = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]])
    key = np.unique(np.round(v, 5), axis=0, return_inverse=True)[1].ravel()
    acc = np.zeros((key.max() + 1, 3))
    for k in range(3):
        np.add.at(acc, key[t[:, k]], fn)
    geo = acc[key]
    geo /= np.maximum(np.linalg.norm(geo, axis=1, keepdims=True), 1e-9)
    nw = n @ mc.T
    if (np.einsum("ij,ij->i", geo, nw)).mean() < 0:
        raise SystemExit("%s: the new hand's inside out" % side)
    moved = np.minimum(1.0, b * 3.0)[:, None]
    nw = nw * (1 - moved) + geo * moved
    dist, near = tree.query(v)
    b3 = (1.0 - smooth(-0.02, 0.012, q[:, 0]))[:, None]
    nw = nw * (1 - b3) + N[near] * b3
    nw /= np.maximum(np.linalg.norm(nw, axis=1, keepdims=True), 1e-9)
    # its bones: his arm's own where it's his arm
    Wc = np.zeros_like(W)
    tri = cp["t"][old][A[near]]
    for k in range(3):
        for m in range(4):
            np.add.at(Wc, (np.arange(len(v)), cp["J"][tri[:, k], m]), cp["W"][tri[:, k], m] * B[near, k])
    bw = (1.0 - smooth(-0.012, 0.03, q[:, 0]))[:, None]
    W = W * (1 - bw) + Wc * bw
    # the finger joints, where the hero's are in it
    joints = {}
    for nm in h.names:
        if nm.startswith("RightHand") and nm != "RightHand" and nm[-1] != "4":
            joints[nm.replace("Right", side)] = (put(((h.bone[nm][:3, 3] - oh) @ mh)[None])[0]) @ mc.T + oc
    cut = old & (((cp["v"] - oc) @ mc)[cp["t"]][:, :, 0] > CUT).all(1)
    return dict(v=v, n=nw, uv=uv, W=W, t=t, s=q[:, 0], joints=joints, cut=cut, tree=ctree, C=C, gap=float(np.median(dist[q[:, 0] < -0.01])))


def paint(hd, tone, htex, page):
    """The hand's own page: the hero's skin at Corin's colouring, and Corin's
    arm at the wrist."""
    isl = charts(hd["uv"], hd["t"])
    H = np.asarray(htex, float)[..., :3]
    hh, hw = H.shape[:2]
    boxes, lows, size = [], [], []
    for k in range(isl.max() + 1):
        p = hd["uv"][np.unique(hd["t"][isl == k])] * [hw, hh]
        lows.append(p.min(0))
        boxes.append(np.maximum(np.ptp(p, axis=0), 1.0))
    k, at = pack(boxes, page, 6)
    # every corner once for each island it's in
    nv, nt = [], np.zeros_like(hd["t"])
    seen = {}
    new = []
    for i, tri in enumerate(hd["t"]):
        for m, x in enumerate(tri):
            key = (int(x), int(isl[i]))
            if key not in seen:
                seen[key] = len(new)
                new.append(x)
                nv.append((hd["uv"][x] * [hw, hh] - lows[isl[i]]) * k + at[isl[i]])
            nt[i, m] = seen[key]
    new, nv = np.array(new), np.array(nv)
    img = np.zeros((page, page, 3))
    got = np.zeros((page, page), bool)
    V, S, UV = hd["v"][new], hd["s"][new], hd["uv"][new]
    for tri in nt:
        x, y = nv[tri, 0], nv[tri, 1]
        x0, x1 = int(max(0, np.floor(x.min() - 1))), int(min(page - 1, np.ceil(x.max() + 1)))
        y0, y1 = int(max(0, np.floor(y.min() - 1))), int(min(page - 1, np.ceil(y.max() + 1)))
        d = (y[1] - y[2]) * (x[0] - x[2]) + (x[2] - x[1]) * (y[0] - y[2])
        if abs(d) < 1e-9:
            continue
        gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        a = ((y[1] - y[2]) * (gx - x[2]) + (x[2] - x[1]) * (gy - y[2])) / d
        b = ((y[2] - y[0]) * (gx - x[2]) + (x[0] - x[2]) * (gy - y[2])) / d
        w = np.stack([a, b, 1 - a - b], -1)
        e = 0.75 / np.sqrt(abs(d))
        m = (w > -e).all(-1) & ~(got[y0:y1 + 1, x0:x1 + 1] & (w < 0).any(-1))
        if not m.any():
            continue
        w = np.clip(w[m], 0, None)
        w /= w.sum(1, keepdims=True)
        uv = w @ UV[tri] * [hw, hh] - 0.5
        i0 = np.floor(uv).astype(int)
        f = uv - i0
        px = lambda i, j: H[np.clip(j, 0, hh - 1), np.clip(i, 0, hw - 1)]
        col = (px(i0[:, 0], i0[:, 1]) * ((1 - f[:, :1]) * (1 - f[:, 1:])) + px(i0[:, 0] + 1, i0[:, 1]) * (f[:, :1] * (1 - f[:, 1:]))
               + px(i0[:, 0], i0[:, 1] + 1) * ((1 - f[:, :1]) * f[:, 1:]) + px(i0[:, 0] + 1, i0[:, 1] + 1) * (f[:, :1] * f[:, 1:]))
        q = (lab(col) - tone["his"][0]) * tone["k"] + tone["corin"][0]
        s = w @ S[tri]
        t = (1.0 - smooth(TONE_ON, TONE_OFF, s))[:, None]
        p = w @ V[tri]
        dist, near = hd["tree"].query(p, k=6)
        wt = 1.0 / (dist + 2e-4)
        own = (lab(hd["C"][near]) * (wt / wt.sum(1, keepdims=True))[..., None]).sum(1)
        q = q * (1 - t) + own * t
        sub = img[y0:y1 + 1, x0:x1 + 1]
        sub[m] = unlab(q)
        got[y0:y1 + 1, x0:x1 + 1] |= m
    # carried on past the islands' edges, so nothing shows at a seam
    from scipy.ndimage import distance_transform_edt
    ix = distance_transform_edt(~got, return_distances=False, return_indices=True)
    img = img[ix[0], ix[1]]
    return new, nt, nv / page, img


def main():
    src = sys.argv[1]
    c, h = Glb(src), Glb(os.path.join(CHARS, "player_a.glb"))
    if any(m["name"] == "Corin_hands" for m in c.j["materials"]):
        raise SystemExit("that's him with the new hands already: give it the model from before (see the top)")
    cp, hp = c.prim(0), h.prim(0)
    ctex = Image.open(os.path.join(CHARS, "corin_atlas.png")).convert("RGB")
    htex = Image.open(os.path.join(CHARS, "player_a_atlas.png")).convert("RGB")
    # the two skins' colouring, off the hands themselves
    tone = {"tex": ctex}
    cols = {}
    for g, p, tex, sides, key in ((c, cp, ctex, ("Left", "Right"), "corin"), (h, hp, htex, ("Right",), "his")):
        got = []
        for side in sides:
            m, o = frame(g, side)
            t = p["t"][piece(p["v"], p["t"], m[:, 0], o, 0.24 if g is c else 0.21)]
            P, _, C, _, _ = spread(p, t, tex, 0.002)
            s = (P - o) @ m
            got.append(lab(C[(s[:, 0] > 0.0) & (s[:, 0] < 0.13)]))
        got = np.concatenate(got)
        tone[key] = (np.median(got, 0), got.std(0))
    tone["k"] = np.clip(tone["corin"][1] / tone["his"][1], 0.75, 1.0)
    print("colouring (Lab): his own %s, the hero's %s" % (tone["corin"][0].round(1), tone["his"][0].round(1)))
    page = np.zeros((PAGE, PAGE * 2, 3))
    out = []
    drop = np.zeros(len(cp["t"]), bool)
    base = 0
    for k, side in enumerate(("Left", "Right")):
        hd = hand(c, cp, h, hp, side, tone, htex)
        new, nt, uv, img = paint(hd, tone, htex, PAGE)
        page[:, k * PAGE:(k + 1) * PAGE] = img
        W = hd["W"][new]
        J = np.argsort(-W, 1)[:, :4]
        w = np.take_along_axis(W, J, 1)
        w /= w.sum(1, keepdims=True)
        out.append((hd["v"][new], hd["n"][new], (uv + [k, 0]) * [0.5, 1], J, w, nt + base))
        base += len(new)
        drop |= hd["cut"]
        for nm, p in hd["joints"].items():
            c.bone[nm][:3, 3] = p
        print("%s: %d corners, %d triangles; %d of his own cut; lies %.2f mm off his arm" % (side, len(new), len(nt), hd["cut"].sum(), hd["gap"] * 1000))
    Image.fromarray(page.astype(np.uint8)).save(os.path.join(CHARS, "corin_hands.png"))
    # (how his own skin takes the light)
    mr = np.asarray(Image.open(os.path.join(CHARS, "corin_mr.png")).convert("RGB"))
    m, o = frame(c, "Left")
    t = cp["t"][piece(cp["v"], cp["t"], m[:, 0], o, 0.24)]
    _, _, R, _, _ = spread(cp, t, Image.fromarray(mr), 0.003)
    Image.new("RGB", (16, 16), tuple(int(x) for x in np.median(R, 0))).save(os.path.join(CHARS, "corin_hands_mr.png"))
    # the finger bones at their new places, turned as they were
    j = c.j
    par = {ch: i for i, n in enumerate(j["nodes"]) for ch in n.get("children", [])}
    of = {n: k for n, k in zip(c.names, c.joints)}
    back = {k: n for n, k in of.items()}
    for nm, k in of.items():
        if "Hand" in nm and not nm.endswith("Hand"):
            up = c.bone[back[par[k]]]
            j["nodes"][k]["translation"] = [float(x) for x in (np.linalg.inv(up) @ c.bone[nm])[:3, 3]]
    ibm = np.stack([np.linalg.inv(c.bone[n]).T for n in c.names]).astype(np.float32)
    j["skins"][0]["inverseBindMatrices"] = c.add(ibm.reshape(-1, 16), "MAT4")
    # his own skin without his hands, and the new pair
    pr = j["meshes"][0]["primitives"]
    pr[0]["indices"] = c.add(cp["t"][~drop].reshape(-1, 1).astype(np.uint32), "SCALAR", 34963)
    cat = [np.concatenate([o[i] for o in out]) for i in range(6)]
    j["images"] += [{"name": "corin_hands", "uri": "corin_hands.png"}, {"name": "corin_hands_mr", "uri": "corin_hands_mr.png"}]
    n = len(j["images"])
    j["textures"] += [{"sampler": 0, "source": n - 2}, {"sampler": 0, "source": n - 1}]
    nt = len(j["textures"])
    j["materials"].append({"name": "Corin_hands", "pbrMetallicRoughness": {"metallicFactor": 1.0, "roughnessFactor": 1.0,
        "baseColorTexture": {"index": nt - 2}, "metallicRoughnessTexture": {"index": nt - 1}}})
    pr.append({"attributes": {
        "POSITION": c.add(cat[0].astype(np.float32), "VEC3", 34962, True), "NORMAL": c.add(cat[1].astype(np.float32), "VEC3", 34962),
        "TEXCOORD_0": c.add(cat[2].astype(np.float32), "VEC2", 34962), "JOINTS_0": c.add(cat[3].astype(np.uint8), "VEC4", 34962),
        "WEIGHTS_0": c.add(cat[4].astype(np.float32), "VEC4", 34962)},
        "indices": c.add(cat[5].reshape(-1, 1).astype(np.uint32), "SCALAR", 34963), "mode": 4, "material": len(j["materials"]) - 1})
    c.save(os.path.join(CHARS, "corin.glb"))
    print("written: %d triangles in his own skin, %d in his hands" % ((~drop).sum(), len(cat[5])))


if __name__ == "__main__":
    main()

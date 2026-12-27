#!/usr/bin/env python3
"""The torn-looking patches on Corin's neck, painted out.

27 December, seen in the pictures of him and the hero close to: under his jaw
his neck was in shards, pale and dark, with hard edges. The shape there is
smooth; it's his picture (the atlas) that isn't: each island of it was painted
from a different side, and they don't agree where they meet. So the skin from
under his jaw to his shirt is painted again: every point of it the colour of
the skin round it (on him, not in the picture; REACH), the odd dark or pale
shard left out of the reckoning, with a little of his own mottling put back,
and going over into his face along his jaw.

    git show 85fa13f:assets/models/characters/corin_atlas.png > /tmp/corin_atlas_was.png
    python3 tools/mend_corin_neck.py /tmp/corin_atlas_was.png

Reads that and his model, and writes assets/models/characters/corin_atlas.png.
"""
import os
import sys

import numpy as np
from PIL import Image
from scipy.spatial import cKDTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_corin_hands import CHARS, Glb, lab, smooth, unlab  # noqa: E402

REACH = 0.013       # how far round each point its colour's taken from (m)
# the underside of his jaw, from behind his ear to his chin: z, y (m)
JAW = [(-0.06, 1.540), (-0.02, 1.522), (0.018, 1.512), (0.06, 1.494), (0.11, 1.478), (0.14, 1.474)]
LOW = 1.40          # nothing under this is looked at
AXIS, WIDE = (0.0, 0.012), 0.085   # the middle of his neck (x, z), and as far out as it's looked at


def main():
    im = Image.open(sys.argv[1]).convert("RGB")
    A = np.asarray(im, float)
    h, w = A.shape[:2]
    p = Glb(os.path.join(CHARS, "corin.glb")).prim(0)
    v, t = p["v"], p["t"]
    mid = v[t].mean(1)
    over = lambda q: q[:, 1] - np.interp(q[:, 2], *zip(*JAW))
    near = (np.hypot(mid[:, 0] - AXIS[0], mid[:, 2] - AXIS[1]) < WIDE + 0.03) & (mid[:, 1] > LOW - 0.02) & (over(mid) < 0.03)
    X, Y, P, K = [], [], [], []
    for k in np.where(near)[0]:
        uv = p["uv"][t[k]] % 1.0 * [w, h]
        x, y = uv[:, 0], uv[:, 1]
        d = (y[1] - y[2]) * (x[0] - x[2]) + (x[2] - x[1]) * (y[0] - y[2])
        if abs(d) < 1e-9:
            continue
        gx, gy = np.meshgrid(np.arange(int(x.min()) - 1, int(x.max()) + 3) + 0.5, np.arange(int(y.min()) - 1, int(y.max()) + 3) + 0.5)
        a = ((y[1] - y[2]) * (gx - x[2]) + (x[2] - x[1]) * (gy - y[2])) / d
        b = ((y[2] - y[0]) * (gx - x[2]) + (x[0] - x[2]) * (gy - y[2])) / d
        q = np.stack([a, b, 1 - a - b], -1)
        m = (q > -1.6 / np.sqrt(abs(d))).all(-1)
        X.append((gx[m] - 0.5).astype(int) % w)
        Y.append((gy[m] - 0.5).astype(int) % h)
        P.append(q[m] @ v[t[k]])
        K.append(np.full(m.sum(), k))
    X, Y, P, K = (np.concatenate(a) for a in (X, Y, P, K))
    L = lab(A[Y, X])
    # his skin from his shirt and his hair: by each triangle's colour, joined
    # to the hollow of his throat
    tri = {k: np.median(L[K == k], 0) for k in np.unique(K)}
    key = np.unique(np.round(v, 5), axis=0, return_inverse=True)[1].ravel()[t]
    skin = lambda c: (c[0] > 38 and c[1] < 27 and c[2] < 36 and c[2] - c[0] * 0.45 < 8)
    ok = {k for k, c in tri.items() if skin(c)}
    seed = min(ok, key=lambda k: np.linalg.norm(mid[k] - [0.0, 1.45, 0.07]))
    by = {}
    for k in ok:
        for c in key[k]:
            by.setdefault(c, []).append(k)
    got, todo = {seed}, [seed]
    while todo:
        k = todo.pop()
        for c in key[k]:
            for n in by[c]:
                if n not in got:
                    got.add(n)
                    todo.append(n)
    on = np.isin(K, list(got)) & (P[:, 1] > LOW)
    # (his shirt's own pixels let alone, and the paint gone by his collarbones)
    on &= (L[:, 1] < 25) & (np.hypot(P[:, 0] - AXIS[0], P[:, 2] - AXIS[1]) < WIDE)
    mask = (1.0 - smooth(-0.009, 0.004, over(P))) * smooth(1.452, 1.474, P[:, 1])
    med = np.median(L[on & (mask > 0.5)], 0)
    # (the shards themselves: well off the skin round them)
    src = on & (np.abs(L[:, 0] - med[0]) < 14) & (np.abs(L[:, 1] - med[1]) < 9) & (over(P) < 0.02)
    tree = cKDTree(P[src][::3])
    S = L[src][::3]
    go = on & (mask > 0.002)
    print("%d triangles of his neck; %d points painted, from %d; his neck's skin %s (Lab)" % (len(got), go.sum(), src.sum(), med.round(1)))
    pts = P[go]
    out = np.zeros((len(pts), 3))
    for i in range(0, len(pts), 4000):
        d, n = tree.query(pts[i:i + 4000], k=400, distance_upper_bound=REACH * 2)
        g = np.where(np.isfinite(d), np.exp(-(np.where(np.isfinite(d), d, 1.0) / (REACH * 0.7)) ** 2), 0.0)
        n = np.minimum(n, len(S) - 1)
        s = g.sum(1, keepdims=True)
        out[i:i + 4000] = np.where(s > 1e-6, (S[n] * g[..., None]).sum(1) / np.maximum(s, 1e-6), L[go][i:i + 4000])
    # a little of what a neck has: mottling, the same all over him
    r = np.random.default_rng(7)
    for f, a in ((150.0, 0.9), (420.0, 0.7)):
        q = pts * f + 100
        i0 = np.floor(q).astype(int)
        u = q - i0
        u = u * u * (3 - 2 * u)
        n3 = r.standard_normal((64, 64, 64))
        val = 0
        for c in range(8):
            o = np.array([c & 1, c >> 1 & 1, c >> 2 & 1])
            val = val + n3[tuple(((i0 + o) % 64).T)] * np.prod(np.where(o, u, 1 - u), 1)
        out[:, 0] += val * a
        out[:, 1] -= val * a * 0.35
    m = mask[go][:, None]
    A[Y[go], X[go]] = unlab(L[go] * (1 - m) + out * m)
    Image.fromarray(A.round().astype(np.uint8)).save(os.path.join(CHARS, "corin_atlas.png"))


if __name__ == "__main__":
    main()

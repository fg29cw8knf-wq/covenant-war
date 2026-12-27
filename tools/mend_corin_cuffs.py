#!/usr/bin/env python3
"""The torn-looking edge where Corin's arms go up into his rolled sleeves,
painted out.

27 December, Gary, of the picture of his hand on the hero's collar: "Arm is
still distorted". Most of that was how he sat (AshfordDay.corin_collar), but
at the elbow there was this as well: his arm and his sleeve are one skin, and
the line between them in his picture (the atlas) is ragged, with a pale fringe
to it. With the arm straight it's hidden under the cuff; bent, it's pulled out
into what looks like a tear. So the odd bits of skin on the cuff are made
cuff, and the other way about (what each point of him is, by the most of what's
round it: ROUND), and his arm goes into shadow as it goes up into the sleeve
(SHADE), as an arm does.

    git show 5c5d619:assets/models/characters/corin_atlas.png > /tmp/corin_atlas_was.png
    python3 tools/mend_corin_cuffs.py /tmp/corin_atlas_was.png

Reads that (his neck is mended in it: tools/mend_corin_neck.py) and his model,
and writes assets/models/characters/corin_atlas.png.
"""
import os
import sys

import numpy as np
from PIL import Image
from scipy.spatial import cKDTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_corin_hands import CHARS, Glb, lab, smooth, unlab  # noqa: E402

ELBOWS = [(0.281, 1.112, -0.048), (-0.270, 1.112, -0.048)]   # (his model, m)
WRISTS = [(0.361, 0.924, 0.012), (-0.344, 0.924, 0.012)]
ROUND = 0.006        # how far round each point it's judged by (m)
SHADE = 0.020        # how far down his arm the shadow goes (m)
DARK = 0.30          # how much of its light is left at the cuff
LIP = 0.009          # and how far out over the cuff's own turned edge (m)


def main():
    A = np.asarray(Image.open(sys.argv[1]).convert("RGB"), float)
    h, w = A.shape[:2]
    p = Glb(os.path.join(CHARS, "corin.glb")).prim(0)
    v, t = p["v"], p["t"]
    mid = v[t].mean(1)
    for e, wr in zip(np.array(ELBOWS), np.array(WRISTS)):
        down = (wr - e) / np.linalg.norm(wr - e)
        far = mid - e
        along = far @ down
        near = (np.linalg.norm(far - along[:, None] * down, axis=1) < 0.075) & (along > -0.06) & (along < 0.10)
        X, Y, P = [], [], []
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
        X, Y, P = (np.concatenate(a) for a in (X, Y, P))
        L = lab(A[Y, X])
        s = (P - e) @ down
        # his shirt's redder than he is; his waistcoat and braces (dark, and
        # grey beside either) are let alone
        chroma = np.hypot(L[:, 1], L[:, 2])
        other = (L[:, 0] < 30) & (chroma < 16)
        cloth = (L[:, 1] > 27) | (L[:, 0] < 44)
        tree = cKDTree(P)
        vote = np.zeros(len(P))
        for i in range(0, len(P), 4000):
            d, n = tree.query(P[i:i + 4000], k=160, distance_upper_bound=ROUND)
            ok = np.isfinite(d)
            n = np.minimum(n, len(P) - 1)
            vote[i:i + 4000] = (cloth[n] * ok).sum(1) / np.maximum(ok.sum(1), 1)
        # (well down the arm it's him, and well up the sleeve it's cloth,
        # whatever the light on it)
        is_cloth = ((vote > 0.5) | (s < -0.01)) & (s < 0.06)
        skin = ~is_cloth & ~other
        out = L.copy()
        for want, have in ((is_cloth & ~cloth & ~other, is_cloth & cloth & ~other), (skin & cloth, skin & ~cloth)):
            if want.any() and have.any():
                d, n = cKDTree(P[have]).query(P[want], k=60)
                g = np.exp(-(d / 0.006) ** 2) + 1e-6
                out[want] = (L[have][n] * g[..., None]).sum(1) / g.sum(1, keepdims=True)
        d = cKDTree(P[is_cloth]).query(P[skin])[0]
        k = DARK + (1 - DARK) * smooth(0.0, SHADE, d)
        rgb = unlab(out)
        warm = np.array([1.0, 0.86, 0.80])
        rgb[skin] *= k[:, None] * (warm + (1 - warm) * k[:, None])
        c = is_cloth & ~other
        k = DARK + 0.05 + (0.95 - DARK) * smooth(0.0, LIP, cKDTree(P[skin]).query(P[c])[0])
        rgb[c] *= k[:, None]
        go = ~other
        A[Y[go], X[go]] = rgb[go]
        print("elbow at %s: %d points; %d of cuff and %d of arm put right; shadow on %d" % (e, len(P), (is_cloth & ~cloth & ~other).sum(), (skin & cloth).sum(), (d < SHADE).sum()))
    Image.fromarray(A.clip(0, 255).round().astype(np.uint8)).save(os.path.join(CHARS, "corin_atlas.png"))


if __name__ == "__main__":
    main()

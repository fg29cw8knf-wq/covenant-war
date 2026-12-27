#!/usr/bin/env python3
"""Player A's face held to his head.

27 December, seen with his eyes shut as Corin leans in: the lids weren't on his
eyes. They were where his head put them; it was his face that wasn't. His rig
(Tripo's) gives the skin of his face to the neck's bone as well as the head's:
a fifth of it at his eyes, half at his mouth, nearly all at his chin. So
whenever he turned his head his chin stayed behind, his mouth came half way and
his face was drawn out of shape between. Corin's is right: all head, down to
the jaw.

So everything over the line of his jaw (JAW) goes with his head now, going over
into the neck as it was across BAND under it. Nothing below that's touched: the
mark on his neck and the cloth of his collar sit on skin that moves as before.

    python3 tools/mend_face_weights.py [player_a]

Mends assets/models/characters/<model>.glb in place (run twice, it changes
nothing the second time).
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_corin_hands import CHARS, Glb, smooth  # noqa: E402

# the underside of the jaw, from behind the ear to the chin: z, y (m, the
# model's own space), and how far under and over it the one goes into the other
JAW = {"player_a": [(-0.04, 1.545), (0.0, 1.542), (0.015, 1.540), (0.03, 1.540), (0.06, 1.516), (0.085, 1.497), (0.11, 1.488), (0.14, 1.488)]}
BAND = (-0.008, 0.020)


def main():
    nm = sys.argv[1] if len(sys.argv) > 1 else "player_a"
    path = os.path.join(CHARS, nm + ".glb")
    g = Glb(path)
    head = g.names.index("Head")
    n = 0
    for pr in g.j["meshes"][0]["primitives"]:
        a = pr["attributes"]
        v = g.acc(a["POSITION"]).astype(float)
        J = g.acc(a["JOINTS_0"]).copy()
        raw = g.acc(a["WEIGHTS_0"])
        top = 1.0 if raw.dtype == np.float32 else float(np.iinfo(raw.dtype).max)
        W = raw.astype(float) / top
        W /= np.maximum(W.sum(1, keepdims=True), 1e-9)
        f = smooth(BAND[0], BAND[1], v[:, 1] - np.interp(v[:, 2], *zip(*JAW[nm])))
        f[np.abs(v[:, 0]) > 0.2] = 0.0
        has = np.where(J == head, W, 0.0).sum(1)
        go = (f > has + 1e-3)
        ix = np.where(go)[0]
        # (his head has at least f of it; the rest keep their shares of what's left)
        for i in ix:
            k = np.where((J[i] == head) & (W[i] > 0))[0]
            if len(k) == 0:
                k = [int(np.argmin(W[i]))]
                W[i, k[0]] = 0.0
                J[i, k[0]] = head
            rest = 1.0 - W[i, k].sum()
            keep = W[i].copy()
            keep[k] = 0.0
            W[i] = keep * ((1.0 - f[i]) / rest if rest > 1e-9 else 0.0)
            W[i, k[0]] += 1.0 - W[i].sum()
        n += len(ix)
        for key, arr in (("JOINTS_0", J), ("WEIGHTS_0", (W * top).round().astype(raw.dtype) if top != 1.0 else W.astype(np.float32))):
            acc = g.j["accessors"][a[key]]
            bv = g.j["bufferViews"][acc["bufferView"]]
            o = bv.get("byteOffset", 0) + acc.get("byteOffset", 0)
            size = arr.dtype.itemsize * 4
            st = bv.get("byteStride", size)
            for i in ix:
                g.b[o + i * st:o + i * st + size] = arr[i].tobytes()
    g.save(path)
    print("%s: %d corners of his face given to his head" % (nm, n))


if __name__ == "__main__":
    main()

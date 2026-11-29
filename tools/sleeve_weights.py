#!/usr/bin/env python3
"""Puts a robed figure's loose scraps of cloth back on its robe (29 November,
Gary: "When hooded figure reaches out his hands they are all distorted in
fact everytime we see the hooded figure its model looks broken with holes in
it").

The hooded figure (assets/models/characters/shard_hunter.glb, Tripo Smart
Mesh, Tripo's own rig) is 274 separate pieces of cloth, and Tripo weighted
them by nearness with the arms hanging inside the robe: small scraps of the
robe that lay near a hand at rest went to the hand. Standing, nothing shows;
the moment an arm is put out (WhiteSky.Hunter.reach_for, for the child) the
scraps go with the hand and hang in the air round it, chips of cloth
floating beside the arm.

Here every piece of SCRAP corners or fewer that lies at rest more than AWAY
from its arm's bones (shoulder, elbow, wrist, knuckles, finger joints) but is
mostly on that arm or hand has its arm's share given to the body bones it's
already partly on, in their own proportions, or, if it has none, to the
nearest bone of the body (the spine, the hips, the legs). A whole piece
moves as one, so nothing in it stretches. The robe itself and the arm are
left as they are (the arm and its sleeve are one piece with the body, and
taking the hand's share off the robe round it tore its cuff into a funnel).
Nothing else changes: JOINTS_0 and WEIGHTS_0 are rewritten in place.

    python3 -I tools/sleeve_weights.py MODEL.glb            # report
    python3 -I tools/sleeve_weights.py MODEL.glb --fix      # rewrite it in place (MODEL.orig.glb kept the first time)
"""
import argparse
import json
import os
import shutil
import struct

import numpy as np

SCRAP = 400       # welded corners: a loose scrap of cloth, not the robe
AWAY = 0.12       # m from the arm's own bones

CT = {5126: np.float32, 5123: np.uint16, 5125: np.uint32, 5121: np.uint8}
NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def read(path):
    d = bytearray(open(path, "rb").read())
    jl = struct.unpack("<I", d[12:16])[0]
    j = json.loads(d[20:20 + jl])
    off = 20 + jl
    bl = struct.unpack("<I", d[off:off + 4])[0]
    return d, j, off + 8, bl


def view(d, j, bin_at, i):
    a = j["accessors"][i]
    bv = j["bufferViews"][a["bufferView"]]
    ct = CT[a["componentType"]]
    n = NC[a["type"]]
    start = bin_at + bv.get("byteOffset", 0) + a.get("byteOffset", 0)
    stride = bv.get("byteStride", 0)
    if stride and stride != np.dtype(ct).itemsize * n:
        raise SystemExit("interleaved attributes aren't handled")
    arr = np.frombuffer(bytes(d[start:start + a["count"] * n * np.dtype(ct).itemsize]), dtype=ct).reshape(a["count"], n)
    return arr.copy(), start


def seg_dist(P, a, b):
    ab = b - a
    t = np.clip(((P - a) @ ab) / max(float(ab @ ab), 1e-12), 0.0, 1.0)
    q = a + t[:, None] * ab
    return np.linalg.norm(P - q, axis=1), t


def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("model")
    ap.add_argument("--fix", action="store_true")
    ap.add_argument("--scrap", type=int, default=SCRAP)
    ap.add_argument("--away", type=float, default=AWAY)
    args = ap.parse_args()
    d, j, bin_at, _ = read(args.model)
    sk = j["skins"][0]
    ibm, _ = view(d, j, bin_at, sk["inverseBindMatrices"])
    ibm = ibm.reshape(-1, 4, 4)
    names = [j["nodes"][n].get("name", "") for n in sk["joints"]]
    at = {nm: np.linalg.inv(ibm[i].T)[:3, 3] for i, nm in enumerate(names)}
    parent = {}
    for i, n in enumerate(sk["joints"]):
        for c in j["nodes"][n].get("children", []):
            if c in sk["joints"]:
                parent[sk["joints"].index(c)] = i
    prim = j["meshes"][0]["primitives"][0]
    P, _ = view(d, j, bin_at, prim["attributes"]["POSITION"])
    J, j_at = view(d, j, bin_at, prim["attributes"]["JOINTS_0"])
    W, w_at = view(d, j, bin_at, prim["attributes"]["WEIGHTS_0"])
    I, _ = view(d, j, bin_at, prim["indices"])
    I = I.reshape(-1, 3)
    nb = len(names)
    M = np.zeros((len(P), nb))
    for k in range(4):
        np.add.at(M, (np.arange(len(P)), J[:, k].astype(int)), W[:, k])
    # the pieces: Tripo's split corners welded, then joined by their triangles
    key = np.round(P / 1e-5).astype(np.int64)
    _, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True)
    inv = inv.reshape(-1)
    nw = len(first)
    par = np.arange(nw)

    def find(x):
        while par[x] != x:
            par[x] = par[par[x]]
            x = par[x]
        return x
    for t in inv[I]:
        for u, v in ((t[0], t[1]), (t[1], t[2])):
            ru, rv = find(u), find(v)
            if ru != rv:
                par[ru] = rv
    piece = np.array([find(x) for x in range(nw)])[inv]
    size = {}
    for r in piece[first]:
        size[r] = size.get(r, 0) + 1
    # the body's bones as segments, for a scrap on nothing else
    body_segs = []
    for ch in (["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head"],
            ["LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase"], ["RightUpLeg", "RightLeg", "RightFoot", "RightToeBase"]):
        ch = [n for n in ch if n in at]
        for a, b in zip(ch[:-1], ch[1:]):
            body_segs.append((names.index(a), at[a], at[b]))
    report = []
    for side in ("Right", "Left"):
        arm_ids = [i for i, nm in enumerate(names) if nm in (side + "Arm", side + "ForeArm") or nm.startswith(side + "Hand")]
        if side + "ForeArm" not in names:
            continue
        segs = [(at[side + "Arm"], at[side + "ForeArm"]), (at[side + "ForeArm"], at[side + "Hand"])]
        for i in arm_ids:
            if i in parent and names[i].startswith(side + "Hand") and names[parent[i]].startswith(side + "Hand"):
                segs.append((at[names[parent[i]]], at[names[i]]))
            elif names[i].startswith(side + "Hand") and names[i] != side + "Hand":
                segs.append((at[side + "Hand"], at[names[i]]))
        dA = np.full(len(P), np.inf)
        for a, b in segs:
            dA = np.minimum(dA, seg_dist(P, a, b)[0])
        share = M[:, arm_ids].sum(1)
        moved_pieces = 0
        moved = 0
        for r, n in size.items():
            if n > args.scrap:
                continue
            vs = np.nonzero(piece == r)[0]
            if share[vs].mean() < 0.5 or dA[vs].min() < args.away:
                continue
            rest = M[vs].copy()
            rest[:, arm_ids] = 0.0
            tot = rest.sum(0)
            if tot.sum() > 1e-6:
                give = tot / tot.sum()
            else:
                c = P[vs].mean(0)
                give = np.zeros(nb)
                give[min(body_segs, key=lambda s_: seg_dist(c[None], s_[1], s_[2])[0][0])[0]] = 1.0
            M[np.ix_(vs, arm_ids)] = 0.0
            M[vs] += share[vs][:, None] * give[None, :]
            moved_pieces += 1
            moved += len(vs)
        report.append("%s arm: %d loose scraps of cloth (%d corners) put back on the robe" % (side, moved_pieces, moved))
    order = np.argsort(-M, axis=1)[:, :4]
    top = np.take_along_axis(M, order, 1)
    top = top / np.maximum(top.sum(1, keepdims=True), 1e-9)
    J2 = order.astype(J.dtype)
    W2 = top.astype(np.float32)
    J2[W2 <= 0.0] = 0
    print("\n".join(report))
    if not args.fix:
        return
    orig = args.model[:-4] + ".orig.glb"
    if not os.path.exists(orig):
        shutil.copyfile(args.model, orig)
    d[j_at:j_at + J2.nbytes] = J2.tobytes()
    d[w_at:w_at + W2.nbytes] = W2.tobytes()
    open(args.model, "wb").write(bytes(d))
    print("written:", args.model)


if __name__ == "__main__":
    main()
